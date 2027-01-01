"""Modular, schema-strict builder for Level B2 (`assets/curriculum/level_b2.json`).

Emits Units 35 & 36 matching `study_screen.dart`'s `_syllabusLevels` definition:
- Unit 35 (`50031`): Wirtschaft & Finanzen (Economy & Finance)
- Unit 36 (`50032`): Wissenschaft & Forschung (Science & Research)

ID ranges (non-overlapping with Intro/A1/A2/B1):
- units:       50031..
- lessons:     22101..
- words:       4001..
- learn_cards: card_b2_<lesson_id>_<idx>
- exercises:   70001..

Usage:
    python tools/content_pipeline/build_b2.py --dry-run
    python tools/content_pipeline/build_b2.py
"""

from __future__ import annotations

import argparse
import json
import random
import re
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[2]
LEVEL_B2_PATH = REPO_ROOT / "assets" / "curriculum" / "level_b2.json"

ARTICLE_RE = re.compile(r"^(der|die|das)\s+", re.IGNORECASE)
RLI = "\u2066"
PDI = "\u2069"


def _bidi(text: str) -> str:
    return f"{RLI}{text}{PDI}" if text else text


def _replace_blank(sentence: str, target: str) -> str:
    pat = re.compile(rf"(?<!\w){re.escape(target)}(?!\w)", re.IGNORECASE)
    out, n = pat.subn("___", sentence, count=1)
    if n > 0:
        return out
    idx = sentence.lower().find(target.lower())
    return sentence[:idx] + "___" + sentence[idx + len(target) :] if idx >= 0 else sentence


def _pick_options(correct: str, pool: list[str], seed: int, count: int = 4) -> list[str]:
    rng = random.Random(seed)
    used = {correct.strip().lower()}
    distractors = [x for x in dict.fromkeys(pool) if x.strip().lower() not in used]
    rng.shuffle(distractors)
    opts = [correct, *distractors[: count - 1]]
    rng.shuffle(opts)
    return opts


# Tuple format: (lemma, gender, pos, en, ar, es, ex_de, ex_en, ex_ar, ex_es, blank)
B2_UNITS_SPEC: list[dict[str, Any]] = [
    {
        "id": 50031,
        "unit_number": 35,
        "level": "B2",
        "title_de": "Wirtschaft & Finanzen",
        "title_en": "Economy & Finance",
        "title_ar": "الاقتصاد والمالية",
        "title_es": "Economía y finanzas",
        "topic_key": "economy_finance_b2",
        "vocab_lessons": [
            {
                "id": 22101,
                "title_de": "Wortschatz 1: Konjunktur, Banken & Märkte",
                "title_en": "Vocabulary 1: Economy, Banks & Markets",
                "words": [
                    ("die Konjunktur", "die", "noun", "economic trend / cycle", "الوضع الاقتصادي / الدورة الاقتصادية", "la coyuntura económica", "Die Konjunktur erholt sich nach der Krise langsam.", "The economy is slowly recovering after the crisis.", "يتعافى الوضع الاقتصادي ببطء بعد الأزمة.", "La coyuntura se recupera lentamente tras la crisis.", "Konjunktur"),
                    ("die Inflation", "die", "noun", "inflation", "التضخّم", "la inflación", "Eine hohe Inflation verringert die Kaufkraft der Verbraucher.", "High inflation reduces consumers' purchasing power.", "يقلّل التضخّم المرتفع من القوة الشرائية للمستهلكين.", "Una inflación alta reduce el poder adquisitivo.", "Inflation"),
                    ("der Zinssatz", "der", "noun", "interest rate", "سعر الفائدة", "el tipo de interés", "Die Zentralbank hat den Zinssatz erneut angehoben.", "The central bank has raised the interest rate again.", "رفع البنك المركزي سعر الفائدة مجدداً.", "El banco central volvió a subir el tipo de interés.", "Zinssatz"),
                    ("die Investition", "die", "noun", "investment", "الاستثمار", "la inversión", "Nachhaltige Investitionen lohnen sich langfristig.", "Sustainable investments pay off in the long term.", "الاستثمارات المستدامة تؤتي ثمارها على المدى الطويل.", "Las inversiones sostenibles resultan rentables a largo plazo.", "Investitionen"),
                    ("der Haushalt", "der", "noun", "budget", "الميزانية", "el presupuesto", "Die Regierung verabschiedet den neuen Haushalt.", "The government adopts the new budget.", "تُقرّ الحكومة الميزانية الجديدة.", "El gobierno aprueba el nuevo presupuesto.", "Haushalt"),
                    ("die Verschuldung", "die", "noun", "indebtedness / debt level", "المديونية", "el endeudamiento", "Die steigende Verschuldung belastet künftige Generationen.", "Rising debt burdens future generations.", "المديونية المتزايدة تثقل كاهل الأجيال القادمة.", "El endeudamiento creciente pesa sobre futuras generaciones.", "Verschuldung"),
                    ("die Nachfrage", "die", "noun", "demand", "الطلب", "la demanda", "Die Nachfrage nach erneuerbarer Energie wächst stetig.", "Demand for renewable energy is growing steadily.", "ينمو الطلب على الطاقة المتجددة باستمرار.", "La demanda de energía renovable crece constantemente.", "Nachfrage"),
                    ("das Angebot", "das", "noun", "supply", "العرض", "la oferta", "Das Angebot übersteigt derzeit die Nachfrage deutlich.", "Supply currently clearly exceeds demand.", "يتجاوز العرض حالياً الطلب بشكل واضح.", "La oferta supera claramente la demanda actualmente.", "Angebot"),
                    ("anlegen", None, "verb", "to invest (money)", "يستثمر مالاً", "invertir", "Viele Sparer legen ihr Geld breit gestreut an.", "Many savers invest their money broadly.", "يستثمر كثير من المدّخرين أموالهم بشكل متنوع.", "Muchos ahorradores invierten su dinero de forma diversificada.", "legen"),
                    ("subventionieren", None, "verb", "to subsidize", "يدعم مالياً", "subvencionar", "Der Staat subventioniert moderne Technologien gezielt.", "The state specifically subsidizes modern technologies.", "تدعم الدولة التقنيات الحديثة بشكل موجّه.", "El Estado subvenciona tecnologías modernas de forma específica.", "subventioniert"),
                ],
            },
            {
                "id": 22102,
                "title_de": "Wortschatz 2: Unternehmen, Verträge & Handel",
                "title_en": "Vocabulary 2: Companies, Contracts & Trade",
                "words": [
                    ("der Umsatz", "der", "noun", "revenue / turnover", "الإيرادات / حجم المبيعات", "la facturación", "Das Unternehmen konnte seinen Umsatz deutlich steigern.", "The company managed to increase its revenue significantly.", "تمكنت الشركة من زيادة إيراداتها بشكل ملحوظ.", "La empresa logró aumentar su facturación notablemente.", "Umsatz"),
                    ("der Gewinn", "der", "noun", "profit", "الربح", "el beneficio", "Trotz hoher Kosten blieb ein stabiler Gewinn.", "Despite high costs, a stable profit remained.", "رغم التكاليف المرتفعة بقي الربح مستقراً.", "A pesar de los altos costes, quedó un beneficio estable.", "Gewinn"),
                    ("die Rendite", "die", "noun", "yield / return on investment", "العائد الاستثماري", "la rentabilidad", "Langfristige Anleihen bieten oft eine sichere Rendite.", "Long-term bonds often offer a safe return.", "تقدّم السندات طويلة الأجل غالباً عائداً آمناً.", "Los bonos a largo plazo suelen ofrecer una rentabilidad segura.", "Rendite"),
                    ("die Wettbewerbsfähigkeit", "die", "noun", "competitiveness", "القدرة التنافسية", "la competitividad", "Digitalisierung stärkt die Wettbewerbsfähigkeit der Betriebe.", "Digitalization strengthens the competitiveness of businesses.", "يعزّز التحوّل الرقمي القدرة التنافسية للمؤسسات.", "La digitalización fortalece la competitividad de las empresas.", "Wettbewerbsfähigkeit"),
                    ("der Export", "der", "noun", "export", "التصدير", "la exportación", "Der Export spielt für die deutsche Industrie eine Schlüsselrolle.", "Export plays a key role for German industry.", "يلعب التصدير دوراً محورياً في الصناعة الألمانية.", "La exportación juega un papel clave para la industria alemana.", "Export"),
                    ("die Insolvenz", "die", "noun", "insolvency / bankruptcy", "الإفلاس / الإعسار المالي", "la insolvencia", "Das kleine Unternehmen musste leider Insolvenz anmelden.", "The small company unfortunately had to file for insolvency.", "اضطرت الشركة الصغيرة للأسف إلى إعلان إفلاسها.", "La pequeña empresa lamentablemente tuvo que declararse insolvente.", "Insolvenz"),
                    ("der Vertragspartner", "der", "noun", "contractual partner", "الطرف المتعاقد", "el socio contractual", "Beide Vertragspartner haben die Bedingungen akzeptiert.", "Both contractual partners accepted the terms.", "وافق الطرفان المتعاقدان على الشروط.", "Ambos socios contractuales aceptaron las condiciones.", "Vertragspartner"),
                    ("verhandeln", None, "verb", "to negotiate", "يتفاوض", "negociar", "Die Gewerkschaft verhandelt über höhere Löhne.", "The union is negotiating for higher wages.", "تتفاوض النقابة من أجل أجور أعلى.", "El sindicato negocia salarios más altos.", "verhandelt"),
                    ("kündigen", None, "verb", "to terminate / cancel", "يُنهي عقداً", "rescindir", "Der Vertrag lässt sich nur schriftlich kündigen.", "The contract can only be terminated in writing.", "لا يمكن إنهاء العقد إلا كتابياً.", "El contrato solo se puede rescindir por escrito.", "kündigen"),
                    ("nachhaltig", None, "adjective", "sustainable", "مستدام", "sostenible", "Verbraucher achten zunehmend auf nachhaltige Produkte.", "Consumers increasingly pay attention to sustainable products.", "يهتم المستهلكون بشكل متزايد بالمنتجات المستدامة.", "Los consumidores se fijan cada vez más en productos sostenibles.", "nachhaltig"),
                ],
            },
        ],
        "grammar_lesson": {
            "id": 22103,
            "title_de": "Grammatik: Passiv & Passiversatzformen",
            "title_en": "Grammar: Passive Voice & Alternatives",
            "summary_en": "At B2 level, formal economic and business texts frequently use passive voice and passive substitutes like 'sein + zu + Infinitiv' and 'sich lassen + Infinitiv'.",
            "summary_ar": "في مستوى B2 تكثر النصوص الاقتصادية والرسمية من استخدام المبني للمجهول وبدائله مثل sein + zu و sich lassen.",
            "summary_es": "En el nivel B2, los textos económicos y formales usan con frecuencia la voz pasiva y sustitutos como 'sein + zu' y 'sich lassen'.",
            "exercises": [
                ("Der Vertrag ___ noch heute unterschrieben werden.", "muss", ["muss", "wird", "ist", "hat"], "Choose the correct modal verb for passive necessity.", "اختر الفعل المساعد الصحيح للمبني للمجهول.", "Elige el verbo modal correcto para la pasiva.", "Der Vertrag muss noch heute unterschrieben werden."),
                ("Diese Kosten lassen ___ leicht reduzieren.", "sich", ["sich", "sie", "zu", "werden"], "Complete the passive substitute 'sich lassen'.", "أكمل بديل المبني للمجهول sich lassen.", "Completa el sustituto de pasiva 'sich lassen'.", "Diese Kosten lassen sich leicht reduzieren."),
                ("Der Bericht ist bis Freitag ___.", "abzugeben", ["abzugeben", "abgegeben", "abgeben", "abgibt"], "Complete 'sein + zu + Infinitiv'.", "أكمل صيغة sein + zu + المصدر.", "Completa la forma 'sein + zu + infinitivo'.", "Der Bericht ist bis Freitag abzugeben."),
                ("Die Steuern ___ jedes Jahr neu berechnet.", "werden", ["werden", "sind", "haben", "lassen"], "Choose the correct auxiliary for process passive.", "اختر الفعل المساعد الصحيح لصيغة المبني للمجهول.", "Elige el auxiliar correcto para la pasiva de proceso.", "Die Steuern werden jedes Jahr neu berechnet."),
                ("Das Problem ___ sich durch Gespräche lösen.", "lässt", ["lässt", "wird", "muss", "soll"], "Complete the passive substitute expressing possibility.", "أكمل بديل المبني للمجهول الذي يعبر عن الإمكانية.", "Completa el sustituto de pasiva que expresa posibilidad.", "Das Problem lässt sich durch Gespräche lösen."),
            ],
        },
        "review_lesson": {
            "id": 22104,
            "title_de": "Wiederholung: Wirtschaft & Finanzen",
            "title_en": "Review: Economy & Finance",
        },
        "unit_test": {
            "id": 22105,
            "title_de": "Einheitstest 35: Wirtschaft & Finanzen",
            "title_en": "Unit Test 35: Economy & Finance",
        },
    },
    {
        "id": 50032,
        "unit_number": 36,
        "level": "B2",
        "title_de": "Wissenschaft & Forschung",
        "title_en": "Science & Research",
        "title_ar": "العلوم والبحث العلمي",
        "title_es": "Ciencia e investigación",
        "topic_key": "science_research_b2",
        "vocab_lessons": [
            {
                "id": 22201,
                "title_de": "Wortschatz 1: Forschung, Methoden & Daten",
                "title_en": "Vocabulary 1: Research, Methods & Data",
                "words": [
                    ("die Hypothese", "die", "noun", "hypothesis", "الفرضية", "la hipótesis", "Die Studie prüft eine neue Hypothese zum Schlaf.", "The study tests a new hypothesis about sleep.", "تختبر الدراسة فرضية جديدة حول النوم.", "El estudio comprueba una nueva hipótesis sobre el sueño.", "Hypothese"),
                    ("die Studie", "die", "noun", "study / research paper", "الدراسة العلمية", "el estudio", "Eine aktuelle Studie belegt diesen Zusammenhang.", "A recent study confirms this connection.", "تؤكد دراسة حديثة هذه العلاقة.", "Un estudio reciente confirma esta relación.", "Studie"),
                    ("der Versuch", "der", "noun", "experiment / trial", "التجربة العلمية", "el experimento", "Der Versuch wurde unter strengen Bedingungen durchgeführt.", "The experiment was conducted under strict conditions.", "أُجريت التجربة تحت شروط صارمة.", "El experimento se realizó bajo condiciones estrictas.", "Versuch"),
                    ("das Ergebnis", "das", "noun", "result / finding", "النتيجة", "el resultado", "Das Ergebnis der Messung hat alle überrascht.", "The result of the measurement surprised everyone.", "فاجأت نتيجة القياس الجميع.", "El resultado de la medición sorprendió a todos.", "Ergebnis"),
                    ("die Daten", "die", "noun", "data", "البيانات", "los datos", "Alle Daten wurden anonym ausgewertet.", "All data were evaluated anonymously.", "تم تحليل جميع البيانات بشكل مجهول الهوية.", "Todos los datos se analizaron de forma anónima.", "Daten"),
                    ("die Quelle", "die", "noun", "source", "المصدر العلمي", "la fuente", "Jede wissenschaftliche Arbeit nennt zuverlässige Quellen.", "Every academic paper cites reliable sources.", "يذكر كل بحث علمي مصادر موثوقة.", "Todo trabajo académico cita fuentes fiables.", "Quelle"),
                    ("die Stichprobe", "die", "noun", "sample (statistics)", "العيّنة الإحصائية", "la muestra", "Die Stichprobe umfasst zweitausend Befragte.", "The sample includes two thousand respondents.", "تضم العينة ألفي مشارك.", "La muestra incluye a dos mil encuestados.", "Stichprobe"),
                    ("belegen", None, "verb", "to prove / substantiate", "يثبت بالدليل", "demostrar", "Neue Messungen belegen den Temperaturanstieg eindeutig.", "New measurements clearly prove the rise in temperature.", "تثبت القياسات الجديدة ارتفاع الحرارة بوضوح.", "Nuevas mediciones demuestran claramente el aumento térmico.", "belegen"),
                    ("auswerten", None, "verb", "to evaluate / analyze", "يحلّل / يقيّم", "analizar", "Die Forscher werten die Umfrage derzeit aus.", "The researchers are currently analyzing the survey.", "يحلّل الباحثون الاستبيان حالياً.", "Los investigadores analizan la encuesta actualmente.", "werten"),
                    ("empirisch", None, "adjective", "empirical", "تجريبي", "empírico", "Die Theorie muss empirisch überprüft werden.", "The theory must be verified empirically.", "يجب التحقق من النظرية تجريبياً.", "La teoría debe verificarse empíricamente.", "empirisch"),
                ],
            },
            {
                "id": 22202,
                "title_de": "Wortschatz 2: Innovation, Ethik & Studium",
                "title_en": "Vocabulary 2: Innovation, Ethics & Academia",
                "words": [
                    ("der Fortschritt", "der", "noun", "progress", "التقدّم العلمي", "el progreso", "Der medizinische Fortschritt rettet Millionen Leben.", "Medical progress saves millions of lives.", "ينقذ التقدم الطبي ملايين الأرواح.", "El progreso médico salva millones de vidas.", "Fortschritt"),
                    ("die Erkenntnis", "die", "noun", "insight / discovery", "الاكتشاف / المعرفة", "el hallazgo", "Diese Erkenntnis verändert unser Bild vom Universum.", "This finding changes our picture of the universe.", "يغيّر هذا الاكتشاف صورتنا عن الكون.", "Este hallazgo cambia nuestra imagen del universo.", "Erkenntnis"),
                    ("die Ethik", "die", "noun", "ethics", "الأخلاقيات", "la ética", "In der Gentechnik spielt die Ethik eine zentrale Rolle.", "Ethics plays a central role in genetic engineering.", "تلعب الأخلاقيات دوراً محورياً في الهندسة الوراثية.", "La ética juega un papel central en la ingeniería genética.", "Ethik"),
                    ("die Veröffentlichung", "die", "noun", "publication", "النشر العلمي", "la publicación", "Vor der Veröffentlichung prüfen Fachleute den Artikel.", "Before publication, experts review the article.", "قبل النشر يراجع المختصون المقال.", "Antes de la publicación, expertos revisan el artículo.", "Veröffentlichung"),
                    ("das Labor", "das", "noun", "laboratory", "المختبر", "el laboratorio", "Die Probe wird sofort im Labor untersucht.", "The sample is examined immediately in the laboratory.", "يُفحص النموذج فوراً في المختبر.", "La muestra se analiza de inmediato en el laboratorio.", "Labor"),
                    ("der Beweis", "der", "noun", "proof / evidence", "الدليل / البرهان", "la prueba", "Für diese Behauptung fehlt bislang ein klarer Beweis.", "So far, clear proof is lacking for this claim.", "ينقص هذا الادعاء حتى الآن دليل واضح.", "Hasta ahora falta una prueba clara para esta afirmación.", "Beweis"),
                    ("forschen", None, "verb", "to conduct research", "يجري بحثاً", "investigar", "Sie forscht seit fünf Jahren an neuen Batterien.", "She has been researching new batteries for five years.", "تجري أبحاثاً منذ خمس سنوات حول بطاريات جديدة.", "Investiga desde hace cinco años sobre nuevas baterías.", "forscht"),
                    ("widerlegen", None, "verb", "to refute / disprove", "يدحض / يفنّد", "refutar", "Die alte Annahme wurde durch neue Daten widerlegt.", "The old assumption was refuted by new data.", "دُحض الافتراض القديم عبر بيانات جديدة.", "La antigua suposición fue refutada por nuevos datos.", "widerlegt"),
                    ("veröffentlichen", None, "verb", "to publish", "ينشر بحثاً", "publicar", "Das Institut wird den Bericht im Herbst veröffentlichen.", "The institute will publish the report in autumn.", "سينشر المعهد التقرير في الخريف.", "El instituto publicará el informe en otoño.", "veröffentlichen"),
                    ("zuverlässig", None, "adjective", "reliable", "موثوق", "fiable", "Für gute Prognosen braucht man zuverlässige Modelle.", "For good forecasts you need reliable models.", "نحتاج إلى نماذج موثوقة للحصول على توقعات جيدة.", "Para buenos pronósticos se necesitan modelos fiables.", "zuverlässig"),
                ],
            },
        ],
        "grammar_lesson": {
            "id": 22203,
            "title_de": "Grammatik: Indirekte Rede & Partizipialattribute",
            "title_en": "Grammar: Indirect Speech & Participial Attributes",
            "summary_en": "Academic and news German uses Konjunktiv I for neutral reporting and extended participial attributes to pack information concisely before a noun.",
            "summary_ar": "تستخدم الألمانية الأكاديمية صيغة Konjunktiv I لنقل الكلام بشكل محايد والصفات المبنية من اسم الفاعل/المفعول لاختصار الجمل.",
            "summary_es": "El alemán académico usa el Konjunktiv I para reportar de forma neutra y los atributos participiales para condensar información.",
            "exercises": [
                ("Die Forscherin erklärt, die Studie ___ abgeschlossen.", "sei", ["sei", "ist", "wäre", "hat"], "Choose the correct Konjunktiv I form of 'sein'.", "اختر صيغة Konjunktiv I الصحيحة للفعل sein.", "Elige la forma correcta de Konjunktiv I de 'sein'.", "Die Forscherin erklärt, die Studie sei abgeschlossen."),
                ("Der Bericht betont, er ___ neue Daten gefunden.", "habe", ["habe", "hat", "hätte", "sei"], "Choose the correct Konjunktiv I form of 'haben'.", "اختر صيغة Konjunktiv I الصحيحة للفعل haben.", "Elige la forma correcta de Konjunktiv I de 'haben'.", "Der Bericht betont, er habe neue Daten gefunden."),
                ("Die gestern ___ Ergebnisse sind vielversprechend.", "veröffentlichten", ["veröffentlichten", "veröffentlichenden", "veröffentlicht", "veröffentlichen"], "Choose the passive past participle before a noun.", "اختر اسم المفعول الصحيح قبل الاسم.", "Elige el participio pasado correcto antes del sustantivo.", "Die gestern veröffentlichten Ergebnisse sind vielversprechend."),
                ("Ein schnell ___ Markt erfordert gute Forschung.", "wachsender", ["wachsender", "gewachsener", "wachsen", "wachsende"], "Choose the active present participle.", "اختر اسم الفاعل الصحيح.", "Elige el participio presente activo correcto.", "Ein schnell wachsender Markt erfordert gute Forschung."),
                ("Der Professor sagte, er ___ morgen darüber sprechen.", "werde", ["werde", "wird", "wurde", "sei"], "Choose Konjunktiv I of 'werden' for indirect speech.", "اختر صيغة Konjunktiv I للفعل werden في الكلام غير المباشر.", "Elige Konjunktiv I de 'werden' para el estilo indirecto.", "Der Professor sagte, er werde morgen darüber sprechen."),
            ],
        },
        "review_lesson": {
            "id": 22204,
            "title_de": "Wiederholung: Wissenschaft & Forschung",
            "title_en": "Review: Science & Research",
        },
        "unit_test": {
            "id": 22205,
            "title_de": "Einheitstest 36: Wissenschaft & Forschung",
            "title_en": "Unit Test 36: Science & Research",
        },
    },
]


def _word_entry(word_id: int, topic: str, spec: tuple[Any, ...]) -> dict[str, Any]:
    lemma, gender, pos, en, ar, es, *_ = spec
    return {
        "id": word_id,
        "lemma": lemma,
        "gender": gender,
        "pos": pos,
        "plural": None,
        "conjugation": None,
        "topic": topic,
        "level": "B2",
        "translation_en": en,
        "translation_ar": _bidi(ar),
        "translation_es": es,
        "is_ai_ar": 0,
        "frequency_rank": word_id,
    }


def _learn_card(
    lesson_id: int, sort_order: int, word_id: int, spec: tuple[Any, ...]
) -> dict[str, Any]:
    lemma, gender, pos, en, ar, es, ex_de, ex_en, ex_ar, ex_es, _ = spec
    bare = ARTICLE_RE.sub("", lemma).strip()
    return {
        "id": f"card_b2_{lesson_id}_{sort_order}",
        "lesson_id": lesson_id,
        "card_type": "concept",
        "sort_order": sort_order,
        "word_id": word_id,
        "custom_prompt_de": lemma,
        "data_json": {
            "chunk_de": lemma,
            "translation_en": en,
            "translation_ar": _bidi(ar),
            "translation_es": es,
            "example_sentence_de": ex_de,
            "example_sentence_en": ex_en,
            "example_sentence_ar": _bidi(ex_ar),
            "example_sentence_es": ex_es,
            "sentence_en": ex_en,
            "sentence_ar": _bidi(ex_ar),
            "sentence_es": ex_es,
            "word_translations": {
                bare: {
                    "de": lemma,
                    "lemma": bare.lower(),
                    "gender": gender,
                    "pos": pos,
                    "en": en,
                    "ar": _bidi(ar),
                    "es": es,
                }
            },
        },
    }


def _build_vocab_exercises(
    lesson_id: int, specs: list[tuple[Any, ...]], next_ex_id: int
) -> tuple[list[dict[str, Any]], int]:
    en_pool = [s[3] for s in specs]
    de_pool = [s[0] for s in specs]
    out: list[dict[str, Any]] = []
    sort_order = 1

    for idx, spec in enumerate(specs):
        lemma, gender, _pos, en, _ar, _es, ex_de, ex_en, ex_ar, _ex_es, blank = spec
        mp: dict[str, Any] = {
            "de": lemma,
            "question_en": f"What does '{lemma}' mean?",
            "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
            "question_es": f"¿Qué significa '{lemma}'?",
        }
        if gender:
            mp["gender"] = gender
        out.append(
            {
                "id": next_ex_id,
                "lesson_id": lesson_id,
                "passage_id": None,
                "skill": "reading",
                "exercise_type": "match_pairs",
                "prompt": json.dumps(mp, ensure_ascii=False),
                "audio_text": lemma,
                "correct_answer": en,
                "options": json.dumps(_pick_options(en, en_pool, next_ex_id), ensure_ascii=False),
                "is_graded": 1,
                "is_test_pool": 0,
                "sort_order": sort_order,
            }
        )
        next_ex_id += 1
        sort_order += 1

        mode = idx % 3
        if mode == 0:
            out.append(
                {
                    "id": next_ex_id,
                    "lesson_id": lesson_id,
                    "passage_id": None,
                    "skill": "listening",
                    "exercise_type": "listen_choose",
                    "prompt": json.dumps(
                        {
                            "de": ex_de,
                            "question_en": "Listen and choose the matching word.",
                            "question_ar": _bidi("استمع واختر الكلمة المطابقة."),
                            "question_es": "Escucha y elige la palabra correcta.",
                        },
                        ensure_ascii=False,
                    ),
                    "audio_text": lemma,
                    "correct_answer": lemma,
                    "options": json.dumps(_pick_options(lemma, de_pool, next_ex_id), ensure_ascii=False),
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "sort_order": sort_order,
                }
            )
        elif mode == 1:
            out.append(
                {
                    "id": next_ex_id,
                    "lesson_id": lesson_id,
                    "passage_id": None,
                    "skill": "writing",
                    "exercise_type": "type_fill_blank",
                    "prompt": json.dumps(
                        {
                            "sentence_de": _replace_blank(ex_de, blank),
                            "hint_en": ex_en,
                            "hint_ar": _bidi(ex_ar),
                            "question_en": "Type the missing word.",
                            "question_ar": _bidi("اكتب الكلمة الناقصة."),
                            "question_es": "Escribe la palabra que falta.",
                        },
                        ensure_ascii=False,
                    ),
                    "audio_text": ex_de,
                    "correct_answer": blank,
                    "options": None,
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "sort_order": sort_order,
                }
            )
        else:
            out.append(
                {
                    "id": next_ex_id,
                    "lesson_id": lesson_id,
                    "passage_id": None,
                    "skill": "speaking",
                    "exercise_type": "repeat_prompt",
                    "prompt": json.dumps(
                        {
                            "sentence_de": ex_de,
                            "hint_en": ex_en,
                            "hint_ar": _bidi(ex_ar),
                            "question_en": "Listen and repeat the sentence aloud.",
                            "question_ar": _bidi("استمع ثم كرّر الجملة بصوت عالٍ."),
                            "question_es": "Escucha y repite la oración en voz alta.",
                        },
                        ensure_ascii=False,
                    ),
                    "audio_text": ex_de,
                    "correct_answer": ex_de,
                    "options": None,
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "sort_order": sort_order,
                }
            )
        next_ex_id += 1
        sort_order += 1

    return out, next_ex_id


def build_b2() -> dict[str, Any]:
    units: list[dict[str, Any]] = []
    lessons: list[dict[str, Any]] = []
    words: list[dict[str, Any]] = []
    learn_cards: list[dict[str, Any]] = []
    exercises: list[dict[str, Any]] = []

    next_word_id = 4001
    next_ex_id = 70001

    from b2_units_extra import B2_EXTRA_UNITS_SPEC
    from b2_units_batch1 import B2_BATCH1_EXTRAS
    from b2_units_batch2 import B2_BATCH2_EXTRAS
    from b2_units_batch3 import B2_BATCH3_EXTRAS
    all_units_spec = [*B2_UNITS_SPEC, *B2_EXTRA_UNITS_SPEC]
    all_extras = {**B2_BATCH1_EXTRAS, **B2_BATCH2_EXTRAS, **B2_BATCH3_EXTRAS}

    for u in all_units_spec:
        units.append(
            {
                "id": u["id"],
                "unit_number": u["unit_number"],
                "level": "B2",
                "title_de": u["title_de"],
                "title_en": u["title_en"],
                "title_ar": _bidi(u["title_ar"]),
                "title_es": u["title_es"],
                "topic_key": u["topic_key"],
            }
        )

        unit_words: list[tuple[Any, ...]] = []
        sort_order = 1

        # Vocabulary lessons
        for vl in u["vocab_lessons"]:
            lid = vl["id"]
            lessons.append(
                {
                    "id": lid,
                    "unit_id": u["id"],
                    "level": "B2",
                    "title_de": vl["title_de"],
                    "title_en": vl["title_en"],
                    "sort_order": sort_order,
                    "lesson_type": "vocabulary",
                    "pass_threshold": 0.7,
                    "grammar_content": None,
                    "content_json": None,
                }
            )
            sort_order += 1
            for w_idx, wspec in enumerate(vl["words"], start=1):
                words.append(_word_entry(next_word_id, u["topic_key"], wspec))
                learn_cards.append(_learn_card(lid, w_idx, next_word_id, wspec))
                unit_words.append(wspec)
                next_word_id += 1
            exs, next_ex_id = _build_vocab_exercises(lid, vl["words"], next_ex_id)
            exercises.extend(exs)

        # Grammar lesson
        gl = u["grammar_lesson"]
        lessons.append(
            {
                "id": gl["id"],
                "unit_id": u["id"],
                "level": "B2",
                "title_de": gl["title_de"],
                "title_en": gl["title_en"],
                "sort_order": sort_order,
                "lesson_type": "grammar",
                "pass_threshold": 0.7,
                "grammar_content": json.dumps(
                    {
                        "summary_en": gl["summary_en"],
                        "summary_ar": _bidi(gl["summary_ar"]),
                        "summary_es": gl["summary_es"],
                    },
                    ensure_ascii=False,
                ),
                "content_json": None,
            }
        )
        sort_order += 1
        for g_idx, (de_blank, ans, opts, q_en, q_ar, q_es, audio_de) in enumerate(
            gl["exercises"], start=1
        ):
            exercises.append(
                {
                    "id": next_ex_id,
                    "lesson_id": gl["id"],
                    "passage_id": None,
                    "skill": "grammar",
                    "exercise_type": "choice",
                    "prompt": json.dumps(
                        {
                            "de": de_blank,
                            "question_en": q_en,
                            "question_ar": _bidi(q_ar),
                            "question_es": q_es,
                        },
                        ensure_ascii=False,
                    ),
                    "audio_text": audio_de,
                    "correct_answer": ans,
                    "options": json.dumps(opts, ensure_ascii=False),
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "sort_order": g_idx,
                }
            )
            next_ex_id += 1

        # Extra modular batch lessons (vocab 3, grammar 2, reading text, writing)
        extra = all_extras.get(u["id"])
        if extra:
            for vl in extra.get("extra_vocab_lessons", []):
                lid = vl["id"]
                lessons.append(
                    {
                        "id": lid,
                        "unit_id": u["id"],
                        "level": "B2",
                        "title_de": vl["title_de"],
                        "title_en": vl["title_en"],
                        "sort_order": sort_order,
                        "lesson_type": "vocabulary",
                        "pass_threshold": 0.7,
                        "grammar_content": None,
                        "content_json": None,
                    }
                )
                sort_order += 1
                for w_idx, wspec in enumerate(vl["words"], start=1):
                    words.append(_word_entry(next_word_id, u["topic_key"], wspec))
                    learn_cards.append(_learn_card(lid, w_idx, next_word_id, wspec))
                    unit_words.append(wspec)
                    next_word_id += 1
                exs, next_ex_id = _build_vocab_exercises(lid, vl["words"], next_ex_id)
                exercises.extend(exs)

            for glx in extra.get("extra_grammar_lessons", []):
                lessons.append(
                    {
                        "id": glx["id"],
                        "unit_id": u["id"],
                        "level": "B2",
                        "title_de": glx["title_de"],
                        "title_en": glx["title_en"],
                        "sort_order": sort_order,
                        "lesson_type": "grammar",
                        "pass_threshold": 0.7,
                        "grammar_content": json.dumps(
                            {
                                "summary_en": glx["summary_en"],
                                "summary_ar": _bidi(glx["summary_ar"]),
                                "summary_es": glx["summary_es"],
                            },
                            ensure_ascii=False,
                        ),
                        "content_json": None,
                    }
                )
                sort_order += 1
                for g_idx, (de_blank, ans, opts, q_en, q_ar, q_es, audio_de) in enumerate(
                    glx["exercises"], start=1
                ):
                    exercises.append(
                        {
                            "id": next_ex_id,
                            "lesson_id": glx["id"],
                            "passage_id": None,
                            "skill": "grammar",
                            "exercise_type": "choice",
                            "prompt": json.dumps(
                                {
                                    "de": de_blank,
                                    "question_en": q_en,
                                    "question_ar": _bidi(q_ar),
                                    "question_es": q_es,
                                },
                                ensure_ascii=False,
                            ),
                            "audio_text": audio_de,
                            "correct_answer": ans,
                            "options": json.dumps(opts, ensure_ascii=False),
                            "is_graded": 1,
                            "is_test_pool": 0,
                            "sort_order": g_idx,
                        }
                    )
                    next_ex_id += 1

            tlx = extra.get("text_lesson")
            if tlx:
                lessons.append(
                    {
                        "id": tlx["id"],
                        "unit_id": u["id"],
                        "level": "B2",
                        "title_de": tlx["title_de"],
                        "title_en": tlx["title_en"],
                        "sort_order": sort_order,
                        "lesson_type": "text",
                        "pass_threshold": 0.7,
                        "grammar_content": None,
                        "content_json": json.dumps(tlx["content_json"], ensure_ascii=False),
                    }
                )
                sort_order += 1
                for t_idx, (q_de, ans, opts, h_en, h_ar, h_es, audio_de) in enumerate(
                    tlx.get("exercises", []), start=1
                ):
                    exercises.append(
                        {
                            "id": next_ex_id,
                            "lesson_id": tlx["id"],
                            "passage_id": None,
                            "skill": "reading",
                            "exercise_type": "choice",
                            "prompt": json.dumps(
                                {
                                    "de": q_de,
                                    "question_en": h_en,
                                    "question_ar": _bidi(h_ar),
                                    "question_es": h_es,
                                },
                                ensure_ascii=False,
                            ),
                            "audio_text": audio_de,
                            "correct_answer": ans,
                            "options": json.dumps(opts, ensure_ascii=False),
                            "is_graded": 1,
                            "is_test_pool": 0,
                            "sort_order": t_idx,
                        }
                    )
                    next_ex_id += 1

            wlx = extra.get("writing_lesson")
            if wlx:
                lessons.append(
                    {
                        "id": wlx["id"],
                        "unit_id": u["id"],
                        "level": "B2",
                        "title_de": wlx["title_de"],
                        "title_en": wlx["title_en"],
                        "sort_order": sort_order,
                        "lesson_type": "writing",
                        "pass_threshold": 0.7,
                        "grammar_content": None,
                        "content_json": json.dumps(wlx["content_json"], ensure_ascii=False),
                    }
                )
                sort_order += 1

        # Review lesson (balanced across unit words)
        rl = u["review_lesson"]
        lessons.append(
            {
                "id": rl["id"],
                "unit_id": u["id"],
                "level": "B2",
                "title_de": rl["title_de"],
                "title_en": rl["title_en"],
                "sort_order": sort_order,
                "lesson_type": "review",
                "pass_threshold": 0.7,
                "grammar_content": None,
                "content_json": None,
            }
        )
        sort_order += 1
        en_pool = [s[3] for s in unit_words]
        for r_idx in range(6):
            lemma, gender, _pos, en, _ar, _es, ex_de, ex_en, ex_ar, _ex_es, blank = unit_words[r_idx * 3]
            if r_idx % 2 == 0:
                p: dict[str, Any] = {
                    "de": lemma,
                    "question_en": f"What does '{lemma}' mean?",
                    "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
                    "question_es": f"¿Qué significa '{lemma}'?",
                }
                if gender:
                    p["gender"] = gender
                exercises.append(
                    {
                        "id": next_ex_id,
                        "lesson_id": rl["id"],
                        "passage_id": None,
                        "skill": "reading",
                        "exercise_type": "choice",
                        "prompt": json.dumps(p, ensure_ascii=False),
                        "audio_text": lemma,
                        "correct_answer": en,
                        "options": json.dumps(_pick_options(en, en_pool, next_ex_id), ensure_ascii=False),
                        "is_graded": 1,
                        "is_test_pool": 0,
                        "sort_order": r_idx + 1,
                    }
                )
            else:
                exercises.append(
                    {
                        "id": next_ex_id,
                        "lesson_id": rl["id"],
                        "passage_id": None,
                        "skill": "writing",
                        "exercise_type": "type_fill_blank",
                        "prompt": json.dumps(
                            {
                                "sentence_de": _replace_blank(ex_de, blank),
                                "hint_en": ex_en,
                                "hint_ar": _bidi(ex_ar),
                                "question_en": "Type the missing word.",
                                "question_ar": _bidi("اكتب الكلمة الناقصة."),
                                "question_es": "Escribe la palabra que falta.",
                            },
                            ensure_ascii=False,
                        ),
                        "audio_text": ex_de,
                        "correct_answer": blank,
                        "options": None,
                        "is_graded": 1,
                        "is_test_pool": 0,
                        "sort_order": r_idx + 1,
                    }
                )
            next_ex_id += 1

        # Unit test
        tl = u["unit_test"]
        lessons.append(
            {
                "id": tl["id"],
                "unit_id": u["id"],
                "level": "B2",
                "title_de": tl["title_de"],
                "title_en": tl["title_en"],
                "sort_order": sort_order,
                "lesson_type": "unit_test",
                "pass_threshold": 0.75,
                "grammar_content": None,
                "content_json": None,
            }
        )
        for t_idx in range(8):
            lemma, gender, _pos, en, _ar, _es, ex_de, ex_en, ex_ar, _ex_es, blank = unit_words[(t_idx * 2 + 1) % len(unit_words)]
            if t_idx % 2 == 0:
                p = {
                    "de": lemma,
                    "question_en": f"What does '{lemma}' mean?",
                    "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
                    "question_es": f"¿Qué significa '{lemma}'?",
                }
                if gender:
                    p["gender"] = gender
                exercises.append(
                    {
                        "id": next_ex_id,
                        "lesson_id": tl["id"],
                        "passage_id": None,
                        "skill": "reading",
                        "exercise_type": "choice",
                        "prompt": json.dumps(p, ensure_ascii=False),
                        "audio_text": lemma,
                        "correct_answer": en,
                        "options": json.dumps(_pick_options(en, en_pool, next_ex_id), ensure_ascii=False),
                        "is_graded": 1,
                        "is_test_pool": 1,
                        "sort_order": t_idx + 1,
                    }
                )
            else:
                exercises.append(
                    {
                        "id": next_ex_id,
                        "lesson_id": tl["id"],
                        "passage_id": None,
                        "skill": "writing",
                        "exercise_type": "type_fill_blank",
                        "prompt": json.dumps(
                            {
                                "sentence_de": _replace_blank(ex_de, blank),
                                "hint_en": ex_en,
                                "hint_ar": _bidi(ex_ar),
                                "question_en": "Type the missing word.",
                                "question_ar": _bidi("اكتب الكلمة الناقصة."),
                                "question_es": "Escribe la palabra que falta.",
                            },
                            ensure_ascii=False,
                        ),
                        "audio_text": ex_de,
                        "correct_answer": blank,
                        "options": None,
                        "is_graded": 1,
                        "is_test_pool": 1,
                        "sort_order": t_idx + 1,
                    }
                )
            next_ex_id += 1

    # Add B2 level gate test (`level_test`) attached to Unit 44 sampling all 10 B2 units.
    gate_id = 23010
    lessons.append(
        {
            "id": gate_id,
            "unit_id": 50040,
            "level": "B2",
            "title_de": "Abschlussprüfung B2: Kompletttest",
            "title_en": "B2 Final Gate Exam",
            "sort_order": 99,
            "lesson_type": "level_test",
            "pass_threshold": 0.75,
            "grammar_content": None,
            "content_json": None,
        }
    )
    all_en_pool = [w["translation_en"] for w in words]
    step = max(1, len(words) // 20)
    gate_words = words[::step][:20]
    for g_idx, w in enumerate(gate_words, start=1):
        lemma = w["lemma"]
        gender = w.get("gender")
        p_gate: dict[str, Any] = {
            "de": lemma,
            "question_en": f"What does '{lemma}' mean?",
            "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
            "question_es": f"¿Qué significa '{lemma}'?",
        }
        if gender:
            p_gate["gender"] = gender
        exercises.append(
            {
                "id": next_ex_id,
                "lesson_id": gate_id,
                "passage_id": None,
                "skill": "reading",
                "exercise_type": "choice",
                "prompt": json.dumps(p_gate, ensure_ascii=False),
                "audio_text": lemma,
                "correct_answer": w["translation_en"],
                "options": json.dumps(
                    _pick_options(w["translation_en"], all_en_pool, next_ex_id),
                    ensure_ascii=False,
                ),
                "is_graded": 1,
                "is_test_pool": 1,
                "sort_order": g_idx,
            }
        )
        next_ex_id += 1

    return {
        "version": "1.0.0",
        "units": units,
        "lessons": lessons,
        "words": words,
        "learn_cards": learn_cards,
        "exercises": exercises,
        "reading_passages": [],
    }


def validate(data: dict[str, Any]) -> None:
    for key in ("units", "lessons", "words", "learn_cards", "exercises"):
        ids = [x["id"] for x in data[key]]
        if len(ids) != len(set(ids)):
            raise AssertionError(f"Duplicate IDs in B2 {key}!")
    for e in data["exercises"]:
        p = json.loads(e["prompt"])
        for req in ("question_en", "question_ar", "question_es"):
            if not str(p.get(req) or "").strip():
                raise AssertionError(f"B2 exercise {e['id']} missing {req}")
        if not str(e.get("audio_text") or "").strip():
            raise AssertionError(f"B2 exercise {e['id']} missing audio_text")
        if e["exercise_type"] in ("match_pairs", "listen_choose", "choice"):
            opts = json.loads(e["options"])
            if len(opts) < 4:
                raise AssertionError(f"B2 exercise {e['id']} has <4 options")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build Level B2 curriculum JSON.")
    parser.add_argument("--dry-run", action="store_true", help="Validate without writing.")
    args = parser.parse_args()

    data = build_b2()
    validate(data)
    print(
        f"B2 built: units={len(data['units'])}, lessons={len(data['lessons'])}, "
        f"words={len(data['words'])}, learn_cards={len(data['learn_cards'])}, "
        f"exercises={len(data['exercises'])}"
    )

    if args.dry_run:
        print("DRY RUN OK — no files written.")
        return

    LEVEL_B2_PATH.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Saved: {LEVEL_B2_PATH}")


if __name__ == "__main__":
    main()
