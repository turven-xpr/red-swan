"""Isolated, idempotent A2 Units 18-24 expansion builder.

Brings thin A2 units (U50014-U50020) closer to U50011-U50012 depth by adding:
- 1 new `vocabulary` lesson ("Wortschatz 2: ...") per unit (7 lessons total)
- 10 new A2 words + 10 learn_cards per unit (70 words, 70 learn cards total)
- Balanced exercises per new lesson (`match_pairs`, `listen_choose`,
  `repeat_prompt`, `type_fill_blank`, `choice`)
- Extra practice items appended to each unit's `unit_test`

All generated prompts follow the canonical localized JSON schema
(`de`/`sentence_de`, `question_en`, `question_ar`, `question_es`) and sample
distractors deterministically from the unit's own vocabulary pool.

Usage:
    python tools/content_pipeline/expand_a2_units.py --dry-run
    python tools/content_pipeline/expand_a2_units.py
"""

from __future__ import annotations

import argparse
import collections
import json
import random
import re
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[2]
LEVEL_A2_PATH = REPO_ROOT / "assets" / "curriculum" / "level_a2.json"

ARTICLE_RE = re.compile(r"^(der|die|das)\s+", re.IGNORECASE)
RLI = "\u2066"
PDI = "\u2069"

# Data spec: 7 thin A2 units (U50014..U50020), each with 10 curated A2 words.
# Tuple format:
#   (lemma, gender, pos, en, ar, es, ex_de, ex_en, ex_ar, ex_es, blank_word)
A2_EXPANSION_SPEC: list[dict[str, Any]] = [
    {
        "unit_id": 50014,
        "topic": "media_dativ_a2",
        "lesson_id": 20406,
        "unit_test_id": 20405,
        "title_de": "Wortschatz 2: Nachrichten & Online-Alltag",
        "title_en": "Vocabulary 2: Messages & Online Life",
        "words": [
            ("die Nachricht", "die", "noun", "message", "رسالة", "el mensaje", "Ich habe dir eine Nachricht geschickt.", "I sent you a message.", "أرسلت لك رسالة.", "Te envié un mensaje.", "Nachricht"),
            ("das Passwort", "das", "noun", "password", "كلمة المرور", "la contraseña", "Mein Passwort ist sehr sicher.", "My password is very secure.", "كلمة مروري آمنة جداً.", "Mi contraseña es muy segura.", "Passwort"),
            ("der Bildschirm", "der", "noun", "screen", "الشاشة", "la pantalla", "Der Bildschirm ist zu hell.", "The screen is too bright.", "الشاشة ساطعة جداً.", "La pantalla está demasiado brillante.", "Bildschirm"),
            ("der Akku", "der", "noun", "battery", "البطارية", "la batería", "Mein Akku ist fast leer.", "My battery is almost empty.", "بطاريتي شبه فارغة.", "Mi batería está casi vacía.", "Akku"),
            ("die Datei", "die", "noun", "file", "الملف", "el archivo", "Kannst du mir die Datei senden?", "Can you send me the file?", "هل يمكنك إرسال الملف لي؟", "¿Puedes enviarme el archivo?", "Datei"),
            ("der Link", "der", "noun", "link", "الرابط", "el enlace", "Klick bitte auf den Link.", "Please click on the link.", "من فضلك اضغط على الرابط.", "Haz clic en el enlace, por favor.", "Link"),
            ("herunterladen", None, "verb", "to download", "يُحمّل / ينزّل", "descargar", "Ich möchte die App herunterladen.", "I want to download the app.", "أريد تنزيل التطبيق.", "Quiero descargar la aplicación.", "herunterladen"),
            ("speichern", None, "verb", "to save", "يحفظ", "guardar", "Vergiss nicht, das Dokument zu speichern.", "Do not forget to save the document.", "لا تنسَ حفظ المستند.", "No olvides guardar el documento.", "speichern"),
            ("löschen", None, "verb", "to delete", "يحذف", "borrar", "Ich habe das alte Foto gelöscht.", "I deleted the old photo.", "لقد حذفت الصورة القديمة.", "Borré la foto antigua.", "gelöscht"),
            ("teilen", None, "verb", "to share", "يشارك", "compartir", "Sie teilt das Video mit Freunden.", "She shares the video with friends.", "هي تشارك الفيديو مع الأصدقاء.", "Ella comparte el video con amigos.", "teilt"),
        ],
    },
    {
        "unit_id": 50015,
        "topic": "travel_prepositions_a2",
        "lesson_id": 20506,
        "unit_test_id": 20505,
        "title_de": "Wortschatz 2: Bahnhof, Flughafen & Gepäck",
        "title_en": "Vocabulary 2: Station, Airport & Luggage",
        "words": [
            ("der Bahnsteig", "der", "noun", "platform", "رصيف القطار", "el andén", "Der Zug fährt auf Bahnsteig vier ab.", "The train departs from platform four.", "يغادر القطار من الرصيف الرابع.", "El tren sale del andén cuatro.", "Bahnsteig"),
            ("die Verspätung", "die", "noun", "delay", "التأخير", "el retraso", "Der Bus hat zehn Minuten Verspätung.", "The bus is ten minutes late.", "الحافلة متأخرة عشر دقائق.", "El autobús tiene diez minutos de retraso.", "Verspätung"),
            ("das Gepäck", "das", "noun", "luggage", "الأمتعة", "el equipaje", "Mein Gepäck ist sehr schwer.", "My luggage is very heavy.", "أمتعتي ثقيلة جداً.", "Mi equipaje es muy pesado.", "Gepäck"),
            ("der Koffer", "der", "noun", "suitcase", "حقيبة السفر", "la maleta", "Ich packe meinen Koffer für Berlin.", "I am packing my suitcase for Berlin.", "أجهّز حقيبتي إلى برلين.", "Estoy haciendo la maleta para Berlín.", "Koffer"),
            ("die Abfahrt", "die", "noun", "departure", "المغادرة", "la salida", "Die Abfahrt ist um acht Uhr.", "Departure is at eight o'clock.", "المغادرة في الساعة الثامنة.", "La salida es a las ocho.", "Abfahrt"),
            ("die Ankunft", "die", "noun", "arrival", "الوصول", "la llegada", "Die Ankunft in München ist pünktlich.", "Arrival in Munich is on time.", "الوصول إلى ميونخ في موعده.", "La llegada a Múnich es puntual.", "Ankunft"),
            ("der Anschluss", "der", "noun", "connecting train", "القطار التالي / التبديل", "la conexión", "Wir müssen den Anschluss erreichen.", "We have to catch the connection.", "يجب أن نلحق بالرحلة التالية.", "Tenemos que tomar la conexión.", "Anschluss"),
            ("umsteigen", None, "verb", "to transfer / change trains", "يبدّل المواصلات", "hacer transbordo", "In Köln müssen wir umsteigen.", "We have to change trains in Cologne.", "يجب أن نبدّل القطار في كولن.", "Tenemos que hacer transbordo en Colonia.", "umsteigen"),
            ("buchen", None, "verb", "to book", "يحجز", "reservar", "Wir buchen zwei Zimmer online.", "We book two rooms online.", "نحجز غرفتين عبر الإنترنت.", "Reservamos dos habitaciones en línea.", "buchen"),
            ("einchecken", None, "verb", "to check in", "يسجّل الدخول", "registrarse", "Ab vierzehn Uhr können Sie einchecken.", "You can check in from two p.m.", "يمكنكم تسجيل الدخول من الساعة الثانية.", "Puede registrarse a partir de las dos.", "einchecken"),
        ],
    },
    {
        "unit_id": 50016,
        "topic": "housing_adjectives_a2",
        "lesson_id": 20606,
        "unit_test_id": 20605,
        "title_de": "Wortschatz 2: Möbel, Miete & Nachbarschaft",
        "title_en": "Vocabulary 2: Furniture, Rent & Neighborhood",
        "words": [
            ("der Vermieter", "der", "noun", "landlord", "صاحب المنزل / المؤجّر", "el casero", "Der Vermieter wohnt im Erdgeschoss.", "The landlord lives on the ground floor.", "يسكن المؤجّر في الطابق الأرضي.", "El casero vive en la planta baja.", "Vermieter"),
            ("die Nebenkosten", "die", "noun", "utility costs", "المصاريف الجانبية", "los gastos adicionales", "Die Nebenkosten sind im Preis enthalten.", "The utility costs are included in the price.", "المصاريف الجانبية مشمولة في السعر.", "Los gastos adicionales están incluidos.", "Nebenkosten"),
            ("die Kaution", "die", "noun", "security deposit", "التأمين / الضمان", "la fianza", "Die Kaution beträgt zwei Monatsmieten.", "The deposit is two months' rent.", "مبلغ التأمين يساوي إيجار شهرين.", "La fianza equivale a dos meses de alquiler.", "Kaution"),
            ("der Aufzug", "der", "noun", "elevator", "المصعد", "el ascensor", "Zum Glück hat das Haus einen Aufzug.", "Luckily the building has an elevator.", "لحسن الحظ يوجد مصعد في المبنى.", "Por suerte el edificio tiene ascensor.", "Aufzug"),
            ("der Keller", "der", "noun", "basement", "القبو / المخزن", "el sótano", "Mein Fahrrad steht im Keller.", "My bicycle is in the basement.", "دراجتي موجودة في القبو.", "Mi bicicleta está en el sótano.", "Keller"),
            ("der Flur", "der", "noun", "hallway", "الممر", "el pasillo", "Die Schuhe stehen im Flur.", "The shoes are in the hallway.", "الأحذية موجودة في الممر.", "Los zapatos están en el pasillo.", "Flur"),
            ("der Umzug", "der", "noun", "move / relocation", "الانتقال إلى سكن جديد", "la mudanza", "Der Umzug findet am Samstag statt.", "The move takes place on Saturday.", "سيتم الانتقال يوم السبت.", "La mudanza es el sábado.", "Umzug"),
            ("renovieren", None, "verb", "to renovate", "يرمّم / يجدّد", "renovar", "Wir möchten die alte Küche renovieren.", "We would like to renovate the old kitchen.", "نرغب في تجديد المطبخ القديم.", "Queremos renovar la cocina antigua.", "renovieren"),
            ("gemütlich", None, "adjective", "cozy", "مريح / دافئ", "acogedor", "Das Wohnzimmer ist sehr gemütlich.", "The living room is very cozy.", "غرفة المعيشة مريحة جداً.", "La sala de estar es muy acogedora.", "gemütlich"),
            ("zentral", None, "adjective", "central", "مركزي / وسط المدينة", "céntrico", "Die Wohnung liegt sehr zentral.", "The apartment is very central.", "تقع الشقة في موقع مركزي جداً.", "El apartamento está muy céntrico.", "zentral"),
        ],
    },
    {
        "unit_id": 50017,
        "topic": "clothing_comparison_a2",
        "lesson_id": 20706,
        "unit_test_id": 20705,
        "title_de": "Wortschatz 2: Größen, Preise & Reklamation",
        "title_en": "Vocabulary 2: Sizes, Prices & Returns",
        "words": [
            ("die Größe", "die", "noun", "size", "المقاس", "la talla", "Haben Sie diese Jacke in Größe M?", "Do you have this jacket in size M?", "هل لديكم هذه السترة بمقاس M؟", "¿Tiene esta chaqueta en talla M?", "Größe"),
            ("die Umkleidekabine", "die", "noun", "fitting room", "غرفة القياس", "el probador", "Die Umkleidekabine ist hinten links.", "The fitting room is at the back left.", "غرفة القياس في الخلف على اليسار.", "El probador está al fondo a la izquierda.", "Umkleidekabine"),
            ("der Kassenbon", "der", "noun", "receipt", "الإيصال / الفاتورة", "el recibo", "Bitte behalten Sie den Kassenbon.", "Please keep the receipt.", "من فضلك احتفظ بالإيصال.", "Por favor guarde el recibo.", "Kassenbon"),
            ("das Sonderangebot", "das", "noun", "special offer", "عرض خاص", "la oferta especial", "Die Schuhe sind heute im Sonderangebot.", "The shoes are on special offer today.", "الأحذية عليها عرض خاص اليوم.", "Los zapatos están en oferta hoy.", "Sonderangebot"),
            ("der Rabatt", "der", "noun", "discount", "الخصم", "el descuento", "Studenten bekommen zehn Prozent Rabatt.", "Students get a ten percent discount.", "يحصل الطلاب على خصم عشرة بالمئة.", "Los estudiantes tienen diez por ciento de descuento.", "Rabatt"),
            ("die Baumwolle", "die", "noun", "cotton", "القطن", "el algodón", "Dieses Hemd ist aus reiner Baumwolle.", "This shirt is made of pure cotton.", "هذا القميص مصنوع من القطن الخالص.", "Esta camisa es de algodón puro.", "Baumwolle"),
            ("anprobieren", None, "verb", "to try on", "يجرّب / يقيس", "probarse", "Ich möchte die Hose kurz anprobieren.", "I would like to try on the trousers.", "أريد قياس البنطال قليلاً.", "Quiero probarme los pantalones.", "anprobieren"),
            ("umtauschen", None, "verb", "to exchange", "يستبدل", "cambiar", "Kann ich den Pullover umtauschen?", "Can I exchange the sweater?", "هل يمكنني استبدال السترة الصوفية؟", "¿Puedo cambiar el suéter?", "umtauschen"),
            ("bequem", None, "adjective", "comfortable", "مريح", "cómodo", "Diese Sportschuhe sind sehr bequem.", "These sneakers are very comfortable.", "هذه الأحذية الرياضية مريحة جداً.", "Estas zapatillas son muy cómodas.", "bequem"),
            ("gestreift", None, "adjective", "striped", "مخطّط", "a rayas", "Er trägt ein blau gestreiftes T-Shirt.", "He wears a blue striped T-shirt.", "هو يرتدي قميصاً أزرق مخططاً.", "Él lleva una camiseta azul a rayas.", "gestreift"),
        ],
    },
    {
        "unit_id": 50018,
        "topic": "health_past_modals_a2",
        "lesson_id": 20806,
        "unit_test_id": 20805,
        "title_de": "Wortschatz 2: Apotheke, Symptome & Termin",
        "title_en": "Vocabulary 2: Pharmacy, Symptoms & Appointment",
        "words": [
            ("das Rezept", "das", "noun", "prescription", "الوصفة الطبية", "la receta", "Das Rezept bekommen Sie vom Arzt.", "You get the prescription from the doctor.", "تحصل على الوصفة الطبية من الطبيب.", "La receta se obtiene del médico.", "Rezept"),
            ("die Apotheke", "die", "noun", "pharmacy", "الصيدلية", "la farmacia", "Die Apotheke ist bis acht Uhr geöffnet.", "The pharmacy is open until eight.", "الصيدلية مفتوحة حتى الساعة الثامنة.", "La farmacia está abierta hasta las ocho.", "Apotheke"),
            ("das Fieber", "das", "noun", "fever", "الحمّى / الحرارة", "la fiebre", "Das Kind hat seit gestern hohes Fieber.", "The child has had a high fever since yesterday.", "الطفل يعاني من حمى شديدة منذ أمس.", "El niño tiene fiebre alta desde ayer.", "Fieber"),
            ("der Husten", "der", "noun", "cough", "السعال", "la tos", "Gegen den Husten nehme ich einen Tee.", "I drink a tea for the cough.", "أشرب شاياً من أجل السعال.", "Tomo un té para la tos.", "Husten"),
            ("die Tablette", "die", "noun", "tablet / pill", "القرص / الحبة الدوائية", "la pastilla", "Nehmen Sie morgens eine Tablette ein.", "Take one tablet in the morning.", "تناول قرصاً واحداً في الصباح.", "Tome una pastilla por la mañana.", "Tablette"),
            ("die Sprechstunde", "die", "noun", "office hours (doctor)", "ساعات الاستقبال الطبي", "el horario de consulta", "Die Sprechstunde beginnt um neun Uhr.", "Office hours begin at nine o'clock.", "تبدأ ساعات الاستقبال في الساعة التاسعة.", "La consulta empieza a las nueve.", "Sprechstunde"),
            ("die Krankenkasse", "die", "noun", "health insurance", "التأمين الصحي", "el seguro médico", "Bitte bringen Sie die Karte der Krankenkasse mit.", "Please bring your health insurance card.", "من فضلك أحضر بطاقة التأمين الصحي.", "Por favor traiga su tarjeta del seguro médico.", "Krankenkasse"),
            ("untersuchen", None, "verb", "to examine", "يفحص", "examinar", "Die Ärztin muss mein Knie untersuchen.", "The doctor has to examine my knee.", "يجب أن تفحص الطبيبة ركبتي.", "La doctora debe examinar mi rodilla.", "untersuchen"),
            ("sich ausruhen", None, "verb", "to rest", "يستريح", "descansar", "Du sollst dich heute zu Hause ausruhen.", "You should rest at home today.", "ينبغي أن تستريح في المنزل اليوم.", "Debes descansar hoy en casa.", "ausruhen"),
            ("erkältet", None, "adjective", "having a cold", "مصاب بالبرد", "resfriado", "Ich bin leider stark erkältet.", "Unfortunately I have a bad cold.", "للأسف أنا مصاب بنزلة برد قوية.", "Lamentablemente estoy muy resfriado.", "erkältet"),
        ],
    },
    {
        "unit_id": 50019,
        "topic": "culture_konjunktiv_a2",
        "lesson_id": 20907,
        "unit_test_id": 20906,
        "title_de": "Wortschatz 2: Gastfreundschaft & Feier",
        "title_en": "Vocabulary 2: Hospitality & Celebrations",
        "words": [
            ("die Einladung", "die", "noun", "invitation", "الدعوة", "la invitación", "Vielen Dank für die nette Einladung.", "Thank you very much for the kind invitation.", "شكراً جزيلاً على الدعوة اللطيفة.", "Muchas gracias por la amable invitación.", "Einladung"),
            ("das Geschenk", "das", "noun", "gift / present", "الهدية", "el regalo", "Wir suchen noch ein schönes Geschenk.", "We are still looking for a nice gift.", "ما زلنا نبحث عن هدية جميلة.", "Todavía buscamos un buen regalo.", "Geschenk"),
            ("der Gastgeber", "der", "noun", "host", "المضيف", "el anfitrión", "Der Gastgeber begrüßt alle Freunde herzlich.", "The host greets all friends warmly.", "يرحّب المضيف بجميع الأصدقاء بحرارة.", "El anfitrión saluda cordialmente a todos.", "Gastgeber"),
            ("die Tradition", "die", "noun", "tradition", "التقليد", "la tradición", "Diese Tradition gibt es seit vielen Jahren.", "This tradition has existed for many years.", "هذا التقليد موجود منذ سنوات عديدة.", "Esta tradición existe desde hace muchos años.", "Tradition"),
            ("die Stimmung", "die", "noun", "mood / atmosphere", "الأجواء / المزاج", "el ambiente", "Die Stimmung auf dem Fest war fantastisch.", "The atmosphere at the party was fantastic.", "كانت الأجواء في الحفل رائعة.", "El ambiente en la fiesta fue fantástico.", "Stimmung"),
            ("der Feiertag", "der", "noun", "public holiday", "عطلة رسمية", "el día festivo", "Morgen ist ein gesetzlicher Feiertag.", "Tomorrow is a public holiday.", "غداً عطلة رسمية.", "Mañana es día festivo.", "Feiertag"),
            ("gratulieren", None, "verb", "to congratulate", "يهنّئ", "felicitar", "Ich möchte dir zum Geburtstag gratulieren.", "I would like to congratulate you on your birthday.", "أود أن أهنئك بعيد ميلادك.", "Quisiera felicitarte por tu cumpleaños.", "gratulieren"),
            ("mitbringen", None, "verb", "to bring along", "يحضر معه", "traer consigo", "Darf ich einen Kuchen zur Party mitbringen?", "May I bring a cake to the party?", "هل يمكنني إحضار كعكة إلى الحفلة؟", "¿Puedo traer un pastel a la fiesta?", "mitbringen"),
            ("absagen", None, "verb", "to cancel / decline", "يعتذر / يلغي", "cancelar", "Leider muss ich für Freitag absagen.", "Unfortunately I have to cancel for Friday.", "للأسف يجب أن أعتذر عن يوم الجمعة.", "Lamentablemente tengo que cancelar el viernes.", "absagen"),
            ("höflich", None, "adjective", "polite", "مهذّب / مؤدّب", "educado", "Er stellt seine Frage sehr höflich.", "He asks his question very politely.", "هو يطرح سؤاله بأدب شديد.", "Él hace su pregunta muy educadamente.", "höflich"),
        ],
    },
    {
        "unit_id": 50020,
        "topic": "exam_a2_modellsatz",
        "lesson_id": 21007,
        "unit_test_id": 21006,
        "title_de": "Wortschatz 2: Aufgaben, Zeiten & Tipps",
        "title_en": "Vocabulary 2: Tasks, Timing & Exam Tips",
        "words": [
            ("die Aufgabe", "die", "noun", "task / exercise", "المهمة / السؤال", "la tarea", "Lesen Sie jede Aufgabe sehr genau.", "Read every task very carefully.", "اقرأ كل سؤال بدقة شديدة.", "Lea cada tarea con mucha atención.", "Aufgabe"),
            ("die Lösung", "die", "noun", "solution / answer", "الحل / الإجابة", "la solución", "Die richtige Lösung steht im Heft.", "The correct solution is in the booklet.", "الحل الصحيح موجود في الكتيّب.", "La solución correcta está en el cuaderno.", "Lösung"),
            ("der Antwortbogen", "der", "noun", "answer sheet", "ورقة الإجابة", "la hoja de respuestas", "Schreiben Sie alles auf den Antwortbogen.", "Write everything on the answer sheet.", "اكتب كل شيء على ورقة الإجابة.", "Escriba todo en la hoja de respuestas.", "Antwortbogen"),
            ("die Zeitgrenze", "die", "noun", "time limit", "الحد الزمني", "el límite de tiempo", "Beachten Sie die Zeitgrenze beim Schreiben.", "Observe the time limit when writing.", "انتبه إلى الوقت المحدد عند الكتابة.", "Respete el límite de tiempo al escribir.", "Zeitgrenze"),
            ("die Durchsage", "die", "noun", "announcement", "الإعلان الصوتي", "el anuncio", "Sie hören jede Durchsage zweimal.", "You hear every announcement twice.", "تسمع كل إعلان صوتي مرتين.", "Escucha cada anuncio dos veces.", "Durchsage"),
            ("das Beispiel", "das", "noun", "example", "المثال", "el ejemplo", "Zuerst sehen Sie ein kurzes Beispiel.", "First you see a short example.", "أولاً ترى مثالاً قصيراً.", "Primero ve un breve ejemplo.", "Beispiel"),
            ("ankreuzen", None, "verb", "to tick / mark with X", "يضع علامة X", "marcar con X", "Bitte kreuzen Sie nur eine Antwort an.", "Please tick only one answer.", "من فضلك اختر إجابة واحدة فقط.", "Por favor marque solo una respuesta.", "kreuzen"),
            ("vergleichen", None, "verb", "to compare", "يقارن", "comparar", "Wir vergleichen danach die Ergebnisse.", "We compare the results afterwards.", "نقارن النتائج بعد ذلك.", "Luego comparamos los resultados.", "vergleichen"),
            ("erklären", None, "verb", "to explain", "يشرح", "explicar", "Können Sie das Wort kurz erklären?", "Can you briefly explain the word?", "هل يمكنك شرح الكلمة باختصار؟", "¿Puede explicar brevemente la palabra?", "erklären"),
            ("deutlich", None, "adjective", "clear / distinct", "واضح", "claro", "Sprechen Sie im Test langsam und deutlich.", "Speak slowly and clearly in the test.", "تحدّث ببطء ووضوح في الاختبار.", "Hable despacio y claro en el examen.", "deutlich"),
        ],
    },
]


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


def _build_word_entry(word_id: int, topic: str, spec: tuple[Any, ...]) -> dict[str, Any]:
    lemma, gender, pos, en, ar, es, *_ = spec
    return {
        "id": word_id,
        "lemma": lemma,
        "gender": gender,
        "pos": pos,
        "plural": None,
        "conjugation": None,
        "topic": topic,
        "level": "A2",
        "translation_en": en,
        "translation_ar": _bidi(ar),
        "translation_es": es,
        "is_ai_ar": 0,
        "frequency_rank": word_id,
    }


def _build_learn_card(
    lesson_id: int, sort_order: int, word_id: int, spec: tuple[Any, ...]
) -> dict[str, Any]:
    lemma, gender, pos, en, ar, es, ex_de, ex_en, ex_ar, ex_es, _ = spec
    bare = ARTICLE_RE.sub("", lemma).strip()
    return {
        "id": f"card_a2_{lesson_id}_{sort_order}",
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


def _build_lesson_exercises(
    lesson_id: int,
    specs: list[tuple[Any, ...]],
    next_ex_id: int,
) -> tuple[list[dict[str, Any]], int]:
    en_pool = [s[3] for s in specs]
    de_pool = [s[0] for s in specs]
    created: list[dict[str, Any]] = []
    sort_order = 1

    for idx, spec in enumerate(specs):
        lemma, gender, _pos, en, _ar, _es, ex_de, ex_en, ex_ar, ex_es, blank = spec

        # 1. Vocabulary meaning (match_pairs) for every word
        prompt_mp: dict[str, Any] = {
            "de": lemma,
            "question_en": f"What does '{lemma}' mean?",
            "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
            "question_es": f"¿Qué significa '{lemma}'?",
        }
        if gender:
            prompt_mp["gender"] = gender
        created.append(
            {
                "id": next_ex_id,
                "lesson_id": lesson_id,
                "passage_id": None,
                "skill": "reading",
                "exercise_type": "match_pairs",
                "prompt": json.dumps(prompt_mp, ensure_ascii=False),
                "audio_text": lemma,
                "correct_answer": en,
                "options": json.dumps(
                    _pick_options(en, en_pool, next_ex_id), ensure_ascii=False
                ),
                "is_graded": 1,
                "is_test_pool": 0,
                "sort_order": sort_order,
            }
        )
        next_ex_id += 1
        sort_order += 1

        # 2. Rotate listening / speaking / fill-blank for rich variety (3 exercises per word -> 30/lesson? Keep 2/word = 20/lesson)
        mode = idx % 3
        if mode == 0:
            created.append(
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
                    "options": json.dumps(
                        _pick_options(lemma, de_pool, next_ex_id), ensure_ascii=False
                    ),
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "sort_order": sort_order,
                }
            )
        elif mode == 1:
            created.append(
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
            created.append(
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

    return created, next_ex_id


def _build_unit_test_bonus(
    unit_test_id: int,
    existing_sort_max: int,
    specs: list[tuple[Any, ...]],
    next_ex_id: int,
    count: int = 5,
) -> tuple[list[dict[str, Any]], int]:
    en_pool = [s[3] for s in specs]
    created: list[dict[str, Any]] = []
    sort_order = existing_sort_max + 1
    for i in range(count):
        lemma, gender, _pos, en, _ar, _es, ex_de, ex_en, ex_ar, _ex_es, blank = specs[i * 2]
        if i % 2 == 0:
            p: dict[str, Any] = {
                "de": lemma,
                "question_en": f"What does '{lemma}' mean?",
                "question_ar": _bidi(f"ما معنى '{lemma}'؟"),
                "question_es": f"¿Qué significa '{lemma}'?",
            }
            if gender:
                p["gender"] = gender
            created.append(
                {
                    "id": next_ex_id,
                    "lesson_id": unit_test_id,
                    "passage_id": None,
                    "skill": "reading",
                    "exercise_type": "choice",
                    "prompt": json.dumps(p, ensure_ascii=False),
                    "audio_text": lemma,
                    "correct_answer": en,
                    "options": json.dumps(
                        _pick_options(en, en_pool, next_ex_id), ensure_ascii=False
                    ),
                    "is_graded": 1,
                    "is_test_pool": 1,
                    "sort_order": sort_order,
                }
            )
        else:
            created.append(
                {
                    "id": next_ex_id,
                    "lesson_id": unit_test_id,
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
                    "sort_order": sort_order,
                }
            )
        next_ex_id += 1
        sort_order += 1
    return created, next_ex_id


def expand_a2(data: dict[str, Any]) -> dict[str, int]:
    existing_lesson_ids = {l["id"] for l in data["lessons"]}
    next_word_id = max((w["id"] for w in data["words"]), default=1140) + 1
    next_ex_id = max((e["id"] for e in data["exercises"]), default=60237) + 1

    stats = {
        "lessons_added": 0,
        "words_added": 0,
        "learn_cards_added": 0,
        "exercises_added": 0,
        "unit_test_bonus_added": 0,
    }

    for spec in A2_EXPANSION_SPEC:
        lesson_id = spec["lesson_id"]
        if lesson_id in existing_lesson_ids:
            continue

        unit_id = spec["unit_id"]
        unit_test_id = spec["unit_test_id"]

        # Place Wortschatz 2 right before the unit test (keep unit test last).
        unit_lessons = [l for l in data["lessons"] if l["unit_id"] == unit_id]
        unit_test_lesson = next((l for l in unit_lessons if l["id"] == unit_test_id), None)
        insert_sort = unit_test_lesson["sort_order"] if unit_test_lesson else len(unit_lessons) + 1
        if unit_test_lesson:
            unit_test_lesson["sort_order"] = insert_sort + 1

        data["lessons"].append(
            {
                "id": lesson_id,
                "unit_id": unit_id,
                "level": "A2",
                "title_de": spec["title_de"],
                "title_en": spec["title_en"],
                "sort_order": insert_sort,
                "lesson_type": "vocabulary",
                "pass_threshold": 0.7,
                "grammar_content": None,
                "content_json": None,
            }
        )
        stats["lessons_added"] += 1

        for idx, wspec in enumerate(spec["words"], start=1):
            w_entry = _build_word_entry(next_word_id, spec["topic"], wspec)
            data["words"].append(w_entry)
            data["learn_cards"].append(_build_learn_card(lesson_id, idx, next_word_id, wspec))
            next_word_id += 1
            stats["words_added"] += 1
            stats["learn_cards_added"] += 1

        new_exs, next_ex_id = _build_lesson_exercises(lesson_id, spec["words"], next_ex_id)
        data["exercises"].extend(new_exs)
        stats["exercises_added"] += len(new_exs)

        existing_test_sort = max(
            (e.get("sort_order", 0) for e in data["exercises"] if e["lesson_id"] == unit_test_id),
            default=0,
        )
        bonus_exs, next_ex_id = _build_unit_test_bonus(
            unit_test_id, existing_test_sort, spec["words"], next_ex_id, count=5
        )
        data["exercises"].extend(bonus_exs)
        stats["exercises_added"] += len(bonus_exs)
        stats["unit_test_bonus_added"] += len(bonus_exs)

    return stats


def validate(data: dict[str, Any]) -> None:
    for key in ("units", "lessons", "words", "learn_cards", "exercises"):
        ids = [x["id"] for x in data[key]]
        if len(ids) != len(set(ids)):
            raise AssertionError(f"Duplicate IDs in A2 {key}!")

    for e in data["exercises"]:
        p = json.loads(e["prompt"])
        for req in ("question_en", "question_ar", "question_es"):
            if not str(p.get(req) or "").strip():
                raise AssertionError(f"A2 exercise {e['id']} missing {req}")
        if not str(e.get("audio_text") or "").strip():
            raise AssertionError(f"A2 exercise {e['id']} missing audio_text")
        if e["exercise_type"] in ("match_pairs", "listen_choose", "choice"):
            opts = json.loads(e["options"]) if isinstance(e["options"], str) else e["options"]
            if not opts or len(opts) < 4:
                raise AssertionError(f"A2 exercise {e['id']} has <4 options")


def main() -> None:
    parser = argparse.ArgumentParser(description="Expand thin A2 Units 18-24.")
    parser.add_argument("--dry-run", action="store_true", help="Validate without writing.")
    args = parser.parse_args()

    data = json.loads(LEVEL_A2_PATH.read_text(encoding="utf-8"))
    stats = expand_a2(data)
    validate(data)

    print("A2 expansion stats:", json.dumps(stats))
    print(
        f"New totals: lessons={len(data['lessons'])}, words={len(data['words'])}, "
        f"learn_cards={len(data['learn_cards'])}, exercises={len(data['exercises'])}"
    )

    if args.dry_run:
        print("DRY RUN OK — no files written.")
        return

    LEVEL_A2_PATH.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Saved: {LEVEL_A2_PATH}")


if __name__ == "__main__":
    main()
