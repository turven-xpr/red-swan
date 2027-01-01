"""Batch 3 B2 depth expansion for Units 40, 41, 42, 43 & 44.

Adds to each unit (without breaking existing IDs):
- `Wortschatz 3` (10 curated B2 words + 10 learn cards + 20 exercises)
- `Grammatik 2` (5 exercises + localized summary)
- `Lesetext` (localized B2 reading text + 4 comprehension exercises)
- `Schreiben` (Goethe B2 writing prompt + localized tips)
"""

from __future__ import annotations

from typing import Any

# Keyed by unit_id (50036 = U40 .. 50040 = U44)
B2_BATCH3_EXTRAS: dict[int, dict[str, Any]] = {
    50036: {
        "extra_vocab_lessons": [
            {
                "id": 22606,
                "title_de": "Wortschatz 3: Medienkompetenz & Cloud-Welt",
                "title_en": "Vocabulary 3: Media Literacy & Cloud World",
                "words": [
                    ("die Medienkompetenz", "die", "noun", "media literacy", "الكفاءة الإعلامية", "la alfabetización mediática", "Schulen sollten digitale Medienkompetenz frühzeitig fördern.", "Schools should foster digital media literacy early on.", "ينبغي للمدارس تعزيز الكفاءة الإعلامية مبكراً.", "Las escuelas deben fomentar la competencia mediática.", "Medienkompetenz"),
                    ("die Datensicherheit", "die", "noun", "data security", "أمن البيانات", "la seguridad de datos", "Regelmäßige Backups erhöhen die Datensicherheit deutlich.", "Regular backups significantly increase data security.", "ترفع النسخ الاحتياطية المنتظمة أمن البيانات بوضوح.", "Las copias aumentan la seguridad de datos.", "Datensicherheit"),
                    ("die Plattform", "die", "noun", "platform", "المنصة", "la plataforma", "Die neue Plattform bündelt alle Kursunterlagen zentral.", "The new platform bundles all course materials centrally.", "تجمع المنصة الجديدة جميع مواد الدورة في مكان واحد.", "La plataforma reúne todo el material.", "Plattform"),
                    ("die Fernarbeit", "die", "noun", "remote work", "العمل عن بُعد", "el teletrabajo", "Durch die Fernarbeit sparen Pendler täglich wertvolle Zeit.", "Remote work saves commuters valuable time every day.", "يوفر العمل عن بُعد وقتاً ثميناً يومياً.", "El teletrabajo ahorra tiempo cada día.", "Fernarbeit"),
                    ("die Übertragung", "die", "noun", "transmission / transfer", "نقل البيانات", "la transmisión", "Die verschlüsselte Übertragung schützt sensible Inhalte.", "Encrypted transmission protects sensitive content.", "يحمي النقل المشفر المحتويات الحساسة.", "La transmisión cifrada protege datos.", "Übertragung"),
                    ("der Zugriff", "der", "noun", "access", "الوصول / النفاذ", "el acceso", "Nur befugte Personen erhalten Zugriff auf dieses Archiv.", "Only authorized people receive access to this archive.", "يقتصر الوصول إلى هذا الأرشيف على المخولين فقط.", "Solo personas autorizadas tienen acceso.", "Zugriff"),
                    ("synchronisieren", None, "verb", "to synchronize", "يزامن", "sincronizar", "Die App synchronisiert alle Notizen automatisch.", "The app automatically synchronizes all notes.", "يزامن التطبيق جميع الملاحظات تلقائياً.", "La aplicación sincroniza las notas.", "synchronisiert"),
                    ("automatisieren", None, "verb", "to automate", "يؤتمت", "automatizar", "Einfache Berichte lassen sich heute zuverlässig automatisieren.", "Simple reports can now be reliably automated.", "يمكن اليوم أتمتة التقارير البسيطة بموثوقية.", "Los informes simples se automatizan.", "automatisieren"),
                    ("hinterfragen", None, "verb", "to question critically", "يشكّك / يمحّص", "cuestionar", "Man sollte automatische Empfehlungen stets kritisch hinterfragen.", "One should always question automated recommendations critically.", "يجب تمحيص التوصيات التلقائية دائماً بعين ناقدة.", "Conviene cuestionar recomendaciones automáticas.", "hinterfragen"),
                    ("intuitiv", None, "adjective", "intuitive", "بديهي / سهل الاستخدام", "intuitivo", "Die Benutzeroberfläche ist klar und äußerst intuitiv.", "The user interface is clear and extremely intuitive.", "واجهة المستخدم واضحة وسهلة الاستخدام جداً.", "La interfaz es clara e intuitiva.", "intuitiv"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22607,
                "title_de": "Grammatik 2: Futur II & Vermutung in der Vergangenheit",
                "title_en": "Grammar 2: Future Perfect & Past Assumptions",
                "summary_en": "Use Futur II ('wird ... haben / sein') to express completed future actions or assumptions about the past.",
                "summary_ar": "استخدم زمن Futur II للتعبير عن فعل سينتهي في المستقبل أو افتراض حول الماضي.",
                "summary_es": "Usa el Futur II para acciones futuras terminadas o suposiciones del pasado.",
                "exercises": [
                    ("Bis morgen ___ das Team das Update veröffentlicht haben.", "wird", ["wird", "hat", "ist", "wurde"], "Choose the auxiliary for Futur II.", "اختر الفعل المساعد لزمن Futur II.", "Elige el auxiliar para Futur II.", "Bis morgen wird das Team das Update veröffentlicht haben."),
                    ("Er ___ sein Passwort vermutlich schon geändert haben.", "wird", ["wird", "hat", "sei", "wäre"], "Express a likely assumption about the past.", "عبّر عن افتراض مرجّح في الماضي.", "Expresa una suposición sobre el pasado.", "Er wird sein Passwort vermutlich schon geändert haben."),
                    ("Die Daten werden bis Abend sicher gespeichert ___.", "sein", ["sein", "haben", "werden", "wurden"], "Complete the passive Futur II.", "أكمل المبني للمجهول في زمن Futur II.", "Completa el Futur II pasivo.", "Die Daten werden bis Abend sicher gespeichert sein."),
                    ("Bis 2030 werden sich viele Arbeitsplätze verändert ___.", "haben", ["haben", "sein", "werden", "hatten"], "Choose the verb completing reflexive Futur II.", "اختر الفعل المكمّل لصيغة Futur II.", "Elige el verbo para el Futur II.", "Bis 2030 werden sich viele Arbeitsplätze verändert haben."),
                    ("Der Fehler ___ wahrscheinlich schon gestern aufgetreten sein.", "wird", ["wird", "ist", "hat", "wurde"], "Express an assumption about when the bug appeared.", "عبّر عن افتراض لوقت ظهور الخطأ.", "Expresa cuándo surgió el error.", "Der Fehler wird wahrscheinlich schon gestern aufgetreten sein."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22608,
            "title_de": "Lesetext: Chancen und Grenzen künstlicher Intelligenz",
            "title_en": "Reading: Opportunities and Limits of AI",
            "content_json": {
                "title_de": "Lesetext: Chancen und Grenzen künstlicher Intelligenz",
                "title_en": "Reading: Opportunities and Limits of AI",
                "title_ar": "⁦نص قراءة: فرص وحدود الذكاء الاصطناعي⁩",
                "title_es": "Lectura: Oportunidades y límites de la IA",
                "sentences": [
                    {
                        "de": "Künstliche Intelligenz übernimmt in vielen Branchen zeitraubende Routineaufgaben.",
                        "en": "Artificial intelligence takes over time-consuming routine tasks in many industries.",
                        "ar": "⁦يتولى الذكاء الاصطناعي في قطاعات عديدة مهام روتينية تستغرق وقتاً طويلاً.⁩",
                        "es": "La IA asume tareas rutinarias en muchos sectores.",
                    },
                    {
                        "de": "Dadurch gewinnen Fachkräfte mehr Raum für Kreativität, Beratung und komplexe Entscheidungen.",
                        "en": "As a result, professionals gain more room for creativity, consulting, and complex decisions.",
                        "ar": "⁦بفضل ذلك يحصل المختصون على مساحة أكبر للإبداع والقرارات المعقدة.⁩",
                        "es": "Así los profesionales tienen más espacio para la creatividad.",
                    },
                    {
                        "de": "Trotzdem bleiben Transparenz und Datenschutz entscheidend, damit Systeme fair arbeiten.",
                        "en": "Nevertheless, transparency and data protection remain crucial so that systems operate fairly.",
                        "ar": "⁦مع ذلك تبقى الشفافية وحماية البيانات حاسمتين لضمان عمل الأنظمة بعدالة.⁩",
                        "es": "Sin embargo, la transparencia y los datos siguen siendo clave.",
                    },
                    {
                        "de": "Die Verantwortung für kritische Ergebnisse liegt weiterhin beim Menschen.",
                        "en": "Responsibility for critical outcomes continues to rest with humans.",
                        "ar": "⁦تبقى المسؤولية عن النتائج الحساسة دائماً على عاتق الإنسان.⁩",
                        "es": "La responsabilidad final sigue recayendo en las personas.",
                    },
                ],
            },
            "exercises": [
                ("Welche Aufgaben übernimmt KI laut erstem Satz?", "Zeitraubende Routineaufgaben.", ["Zeitraubende Routineaufgaben.", "Alle politischen Ämter.", "Nur Sportunterricht.", "Keine Aufgaben."], "Lies den ersten Satz.", "اقرأ الجملة الأولى.", "Lee la primera frase.", "Zeitraubende Routineaufgaben."),
                ("Wofür gewinnen Fachkräfte mehr Raum?", "Für Kreativität und komplexe Entscheidungen.", ["Für Kreativität und komplexe Entscheidungen.", "Für mehr Papierkram.", "Für längere Staus.", "Für weniger Schutz."], "Sieh dir den zweiten Satz an.", "انظر إلى الجملة الثانية.", "Mira la segunda frase.", "Für Kreativität und komplexe Entscheidungen."),
                ("Was bleibt laut drittem Satz entscheidend?", "Transparenz und Datenschutz.", ["Transparenz und Datenschutz.", "Hohe Preise.", "Unklare Regeln.", "Alte Geräte."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Transparenz und Datenschutz."),
                ("Bei wem liegt die Verantwortung für kritische Ergebnisse?", "Beim Menschen.", ["Beim Menschen.", "Bei niemandem.", "Nur bei der Werbung.", "Bei alten Servern."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Beim Menschen."),
            ],
        },
        "writing_lesson": {
            "id": 22609,
            "title_de": "Schreiben: Datenschutz in sozialen Netzwerken",
            "title_en": "Writing: Privacy on Social Networks",
            "content_json": {
                "prompt_de": "Verfassen Sie eine Stellungnahme (ca. 150 Wörter): Wie können Nutzer ihre Privatsphäre im Internet wirksam schützen, ohne auf digitale Vorteile zu verzichten?",
                "prompt_en": "Write a statement (approx. 150 words): How can users protect their online privacy effectively without giving up digital benefits?",
                "prompt_ar": "⁦اكتب رأياً (حوالي 150 كلمة) حول كيفية حماية الخصوصية على الإنترنت دون التخلي عن المزايا الرقمية.⁩",
                "prompt_es": "Redacta una postura (aprox. 150 palabras) sobre cómo proteger la privacidad online.",
                "tips_de": "Verwenden Sie 'um … zu', 'ohne … zu' und 'anstatt … zu' für klare Argumente.",
                "tips_en": "Use 'um … zu', 'ohne … zu', and 'anstatt … zu' for crisp arguments.",
                "tips_ar": "⁦استخدم تراكيب um ... zu و ohne ... zu و anstatt ... zu.⁩",
                "tips_es": "Usa 'um … zu', 'ohne … zu' y 'anstatt … zu'.",
            },
        },
    },
    50037: {
        "extra_vocab_lessons": [
            {
                "id": 22706,
                "title_de": "Wortschatz 3: Gesundheitssystem & Pflege",
                "title_en": "Vocabulary 3: Healthcare System & Care",
                "words": [
                    ("die Pflegekraft", "die", "noun", "caregiver / nurse", "الممرض / مقدّم الرعاية", "el personal de enfermería", "Qualifizierte Pflegekräfte leisten täglich unverzichtbare Arbeit.", "Qualified caregivers perform indispensable work every day.", "يؤدي مقدمو الرعاية المؤهلون عملاً لا غنى عنه يومياً.", "El personal sanitario realiza una labor vital.", "Pflegekräfte"),
                    ("die Krankenversicherung", "die", "noun", "health insurance", "التأمين الصحي", "el seguro médico", "Die Krankenversicherung übernimmt viele wichtige Vorsorgeleistungen.", "Health insurance covers many important preventive services.", "يغطي التأمين الصحي كثيراً من خدمات الوقاية المهمة.", "El seguro cubre muchos servicios preventivos.", "Krankenversicherung"),
                    ("die Rehabilitation", "die", "noun", "rehabilitation", "إعادة التأهيل", "la rehabilitación", "Nach der Operation folgte eine erfolgreiche Rehabilitation.", "Successful rehabilitation followed after the surgery.", "أعقب العملية إعادة تأهيل ناجحة.", "Tras la cirugía siguió una buena rehabilitación.", "Rehabilitation"),
                    ("die Ernährung", "die", "noun", "nutrition / diet", "التغذية", "la alimentación", "Eine bewusste Ernährung beugt zahlreichen Erkrankungen vor.", "A conscious diet prevents numerous illnesses.", "تقي التغذية الواعية من أمراض عديدة.", "Una alimentación consciente previene enfermedades.", "Ernährung"),
                    ("die Schlafqualität", "die", "noun", "sleep quality", "جودة النوم", "la calidad del sueño", "Feste Abendroutinen verbessern die Schlafqualität spürbar.", "Fixed evening routines noticeably improve sleep quality.", "تحسّن العادات المسائية الثابتة جودة النوم بوضوح.", "Las rutinas nocturnas mejoran el sueño.", "Schlafqualität"),
                    ("die Bewegung", "die", "noun", "physical activity / exercise", "الحركة / النشاط البدني", "la actividad física", "Tägliche Bewegung stärkt das gesamte Herz-Kreislauf-System.", "Daily exercise strengthens the entire cardiovascular system.", "تقوي الحركة اليومية الجهاز القلبي الوعائي.", "El ejercicio diario fortalece el corazón.", "Bewegung"),
                    ("beraten", None, "verb", "to advise / counsel", "يستشير / ينصح", "asesorar", "Ärzte beraten Patienten ausführlich über alle Optionen.", "Doctors advise patients thoroughly on all options.", "ينصح الأطباء المرضى بالتفصيل حول جميع الخيارات.", "Los médicos asesoran sobre las opciones.", "beraten"),
                    ("stärken", None, "verb", "to strengthen", "يقوّي / يعزز", "fortalecer", "Soziale Kontakte stärken unsere mentale Gesundheit.", "Social contacts strengthen our mental health.", "تعزز الروابط الاجتماعية صحتنا النفسية.", "Los lazos sociales fortalecen la mente.", "stärken"),
                    ("überfordern", None, "verb", "to overwhelm / overstrain", "يرهق / يفوق الطاقة", "sobrecargar", "Dauerhafter Zeitdruck kann selbst erfahrene Teams überfordern.", "Constant time pressure can overwhelm even experienced teams.", "يمكن للضغط المستمر أن يرهق حتى الفرق الخبيرة.", "La presión constante puede sobrecargar.", "überfordern"),
                    ("nachweislich", None, "adjective", "demonstrably", "بشكل مثبت علمياً", "comprobablemente", "Regelmäßiges Laufen senkt nachweislich das Stressniveau.", "Regular running demonstrably lowers stress levels.", "يخفض الجري المنتظم مستوى التوتر بشكل مثبت.", "Correr baja de forma probada el estrés.", "nachweislich"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22707,
                "title_de": "Grammatik 2: Vergleichssätze mit 'als ob' & 'wie'",
                "title_en": "Grammar 2: Comparisons with 'als ob' & 'je ... desto'",
                "summary_en": "Use 'als ob + Konjunktiv II' to describe impressions and 'je ..., desto ...' to relate health factors proportionally.",
                "summary_ar": "استخدم als ob + Konjunktiv II لوصف الانطباعات و je ... desto للمقارنة.",
                "summary_es": "Usa 'als ob + Konjunktiv II' para impresiones y 'je … desto' para relaciones proporcionales.",
                "exercises": [
                    ("Er sieht aus, ___ ob er tagelang nicht geschlafen hätte.", "als", ["als", "wie", "wenn", "dass"], "Complete the unreal comparison '___ ob'.", "أكمل صيغة المقارنة غير الواقعية.", "Completa la comparación irreal '___ ob'.", "Er sieht aus, als ob er tagelang nicht geschlafen hätte."),
                    ("Je regelmäßiger man schläft, ___ erholter wacht man auf.", "desto", ["desto", "als", "wie", "ob"], "Complete 'je ..., ___ ...'.", "أكمل الرابط je ... desto.", "Completa 'je ..., ___ ...'.", "Je regelmäßiger man schläft, desto erholter wacht man auf."),
                    ("Die Therapie wirkte schneller, ___ wir erwartet hatten.", "als", ["als", "wie", "ob", "desto"], "Use 'als' after a comparative adjective.", "استخدم als بعد صيغة المقارنة.", "Usa 'als' tras un comparativo.", "Die Therapie wirkte schneller, als wir erwartet hatten."),
                    ("Sie sprach so ruhig, als ___ die Lage völlig entspannt.", "wäre", ["wäre", "ist", "sei", "war"], "Choose Konjunktiv II of 'sein' after 'als'.", "اختر صيغة Konjunktiv II للفعل sein.", "Elige Konjunktiv II de 'sein'.", "Sie sprach so ruhig, als wäre die Lage völlig entspannt."),
                    ("Die Pause war genauso wichtig ___ die eigentliche Übung.", "wie", ["wie", "als", "desto", "ob"], "Use 'wie' for equal comparison.", "استخدم wie للمساواة.", "Usa 'wie' para igualdad.", "Die Pause war genauso wichtig wie die eigentliche Übung."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22708,
            "title_de": "Lesetext: Stressprävention im modernen Arbeitsalltag",
            "title_en": "Reading: Stress Prevention at Work",
            "content_json": {
                "title_de": "Lesetext: Stressprävention im modernen Arbeitsalltag",
                "title_en": "Reading: Stress Prevention at Work",
                "title_ar": "⁦نص قراءة: الوقاية من التوتر في العمل الحديث⁩",
                "title_es": "Lectura: Prevención del estrés laboral",
                "sentences": [
                    {
                        "de": "Ständige Erreichbarkeit per Handy erhöht bei vielen Menschen den psychischen Druck.",
                        "en": "Constant availability by phone increases psychological pressure for many people.",
                        "ar": "⁦يرفع التواجد الدائم عبر الهاتف الضغط النفسي لدى كثيرين.⁩",
                        "es": "Estar siempre disponible aumenta la presión mental.",
                    },
                    {
                        "de": "Fachleute empfehlen klare Grenzen zwischen Arbeitszeit und privater Erholung.",
                        "en": "Experts recommend clear boundaries between working hours and private rest.",
                        "ar": "⁦يوصي المختصون بحدود واضحة بين وقت العمل والراحة الشخصية.⁩",
                        "es": "Los expertos recomiendan límites claros entre trabajo y descanso.",
                    },
                    {
                        "de": "Schon kurze Pausen mit Bewegung helfen, Konzentration und Wohlbefinden zu stabilisieren.",
                        "en": "Even short breaks with movement help stabilize concentration and well-being.",
                        "ar": "⁦تساعد الاستراحات القصيرة مع الحركة في تثبيت التركيز والراحة النفسية.⁩",
                        "es": "Breves pausas activas mejoran la concentración.",
                    },
                    {
                        "de": "Betriebe, die Gesundheit ernst nehmen, senken langfristig Fehlzeiten deutlich.",
                        "en": "Companies that take health seriously significantly reduce absenteeism in the long run.",
                        "ar": "⁦تخفض الشركات التي تأخذ الصحة بجدية نسبة الغياب بوضوح على المدى الطويل.⁩",
                        "es": "Las empresas que cuidan la salud reducen el absentismo.",
                    },
                ],
            },
            "exercises": [
                ("Was erhöht laut erstem Satz den psychischen Druck?", "Ständige Erreichbarkeit per Handy.", ["Ständige Erreichbarkeit per Handy.", "Regelmäßiger Urlaub.", "Sport am Abend.", "Kurze Pausen."], "Lies den ersten Satz.", "اقرأ الجملة الأولى.", "Lee la primera frase.", "Ständige Erreichbarkeit per Handy."),
                ("Was empfehlen Fachleute?", "Klare Grenzen zwischen Arbeit und Erholung.", ["Klare Grenzen zwischen Arbeit und Erholung.", "Mehr Überstunden.", "Keinen Schlaf.", "Weniger Pausen."], "Sieh dir den zweiten Satz an.", "انظر إلى الجملة الثانية.", "Mira la segunda frase.", "Klare Grenzen zwischen Arbeit und Erholung."),
                ("Was stabilisieren kurze Pausen mit Bewegung?", "Konzentration und Wohlbefinden.", ["Konzentration und Wohlbefinden.", "Den Straßenlärm.", "Die Steuerlast.", "Die Büromiete."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Konzentration und Wohlbefinden."),
                ("Was senken gesundheitsbewusste Betriebe langfristig?", "Fehlzeiten.", ["Fehlzeiten.", "Produktivität.", "Zufriedenheit.", "Teamgeist."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Fehlzeiten."),
            ],
        },
        "writing_lesson": {
            "id": 22709,
            "title_de": "Schreiben: Gesund bleiben im digitalen Alltag",
            "title_en": "Writing: Staying Healthy in Digital Life",
            "content_json": {
                "prompt_de": "Schreiben Sie einen Beitrag (ca. 150 Wörter) über mentale Gesundheit im digitalen Alltag. Nennen Sie typische Belastungen und praktische Wege zur Entlastung.",
                "prompt_en": "Write a post (approx. 150 words) on mental health in digital daily life. Name typical strains and practical ways to relieve stress.",
                "prompt_ar": "⁦اكتب مقالاً قصيراً (حوالي 150 كلمة) عن الصحة النفسية في الحياة الرقمية وطرق تخفيف التوتر.⁩",
                "prompt_es": "Redacta una entrada (aprox. 150 palabras) sobre salud mental digital y alivio del estrés.",
                "tips_de": "Nutzen Sie subjektive Modalverben ('dürfte', 'könnte') und klare Absatzübergänge.",
                "tips_en": "Use subjective modals ('dürfte', 'könnte') and clear paragraph transitions.",
                "tips_ar": "⁦استخدم أفعال الاحتمال مثل dürfte و könnte وانتقالات واضحة بين الفقرات.⁩",
                "tips_es": "Usa modales de probabilidad y buenas transiciones.",
            },
        },
    },
    50038: {
        "extra_vocab_lessons": [
            {
                "id": 22806,
                "title_de": "Wortschatz 3: Film, Bühne & Debattenkultur",
                "title_en": "Vocabulary 3: Film, Stage & Debate Culture",
                "words": [
                    ("das Drehbuch", "das", "noun", "screenplay / script", "السيناريو", "el guion", "Das spannende Drehbuch überzeugt durch natürliche Dialoge.", "The gripping screenplay convinces with natural dialogues.", "يقنع السيناريو المشوق بحواراته الطبيعية.", "El guion convence por sus diálogos.", "Drehbuch"),
                    ("die Rezension", "die", "noun", "review (book/film)", "المراجعة النقدية", "la reseña", "Eine faire Rezension hebt Stärken und Schwächen hervor.", "A fair review highlights both strengths and weaknesses.", "تبرز المراجعة العادلة نقاط القوة والضعف معاً.", "Una reseña justa muestra pros y contras.", "Rezension"),
                    ("die Redaktion", "die", "noun", "editorial team / newsroom", "هيئة التحرير", "la redacción", "Die Redaktion prüft jede Meldung aus mehreren Quellen.", "The newsroom verifies every report from multiple sources.", "تتحقق هيئة التحرير من كل خبر من عدة مصادر.", "La redacción verifica cada noticia.", "Redaktion"),
                    ("das Publikum", "das", "noun", "audience", "الجمهور", "el público", "Das begeisterte Publikum applaudierte fast zehn Minuten lang.", "The enthusiastic audience applauded for nearly ten minutes.", "صفق الجمهور المتحمس لقرابة عشر دقائق.", "El público aplaudió durante diez minutos.", "Publikum"),
                    ("die Perspektive", "die", "noun", "perspective", "المنظور", "la perspectiva", "Gute Reportagen beleuchten ein Thema aus verschiedenen Perspektiven.", "Good reports illuminate a topic from different perspectives.", "تسلط التقارير الجيدة الضوء على الموضوع من زوايا متعددة.", "Los buenos reportajes muestran varias perspectivas.", "Perspektiven"),
                    ("der Podcast", "der", "noun", "podcast", "البودكاست", "el pódcast", "Dieser Podcast erklärt komplexe Politik verständlich.", "This podcast explains complex politics clearly.", "يشرح هذا البودكاست السياسة المعقدة بوضوح.", "Este pódcast explica política con claridad.", "Podcast"),
                    ("einordnen", None, "verb", "to contextualize", "يضع في سياقه", "contextualizar", "Journalisten helfen dabei, aktuelle Ereignisse sachlich einzuordnen.", "Journalists help contextualize current events objectively.", "يساعد الصحفيون في وضع الأحداث الراهنة في سياقها.", "Los periodistas contextualizan la actualidad.", "einzuordnen"),
                    ("verfilmen", None, "verb", "to adapt into a film", "يحوّل إلى فيلم", "adaptar al cine", "Der beliebte Roman soll im kommenden Jahr verfilmt werden.", "The popular novel is set to be adapted into a film next year.", "سيحوّل الرواية الشهيرة إلى فيلم العام القادم.", "La novela será adaptada al cine.", "verfilmt"),
                    ("kommentieren", None, "verb", "to comment on", "يعلّق على", "comentar", "Viele Leser kommentieren die Kolumne sehr sachlich.", "Many readers comment on the column very factually.", "يعلق كثير من القراء على المقال بموضوعية.", "Muchos lectores comentan con respeto.", "kommentieren"),
                    ("ausgewogen", None, "adjective", "balanced / impartial", "متوازن", "equilibrado", "Eine ausgewogene Diskussion lässt alle Stimmen zu Wort kommen.", "A balanced discussion lets all voices be heard.", "يتيح النقاش المتوازن لجميع الأصوات التعبير عن رأيها.", "Un debate equilibrado escucha todas las voces.", "ausgewogene"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22807,
                "title_de": "Grammatik 2: Konjunktiv I vs. Indikativ in Medien",
                "title_en": "Grammar 2: Reported Speech in Media",
                "summary_en": "When Konjunktiv I equals the indicative, switch to Konjunktiv II ('hätten', 'würden') to keep reported speech unambiguous.",
                "summary_ar": "عندما يتطابق Konjunktiv I مع المضارع العادي، استخدم Konjunktiv II ليبقى الكلام غير المباشر واضحاً.",
                "summary_es": "Si Konjunktiv I coincide con indicativo, usa Konjunktiv II para evitar ambigüedad.",
                "exercises": [
                    ("Die Zeugen gaben an, sie ___ nichts gesehen.", "hätten", ["hätten", "haben", "sind", "werden"], "Use Konjunktiv II (since Konjunktiv I 'haben' matches indicative).", "استخدم Konjunktiv II لتمييز الكلام المنقول.", "Usa Konjunktiv II para evitar ambigüedad.", "Die Zeugen gaben an, sie hätten nichts gesehen."),
                    ("Die Autorin sagte, sie ___ bald ein neues Buch planen.", "würde", ["würde", "plant", "war", "hat"], "Use 'würde + Infinitiv' when ambiguous.", "استخدم würde + المصدر عند التباس الصيغة.", "Usa 'würde + infinitivo'.", "Die Autorin sagte, sie würde bald ein neues Buch planen."),
                    ("Der Sprecher erklärte, die Premiere ___ ausverkauft.", "sei", ["sei", "ist", "war", "wäre"], "Use unambiguous Konjunktiv I 'sei'.", "استخدم صيغة Konjunktiv I الواضحة sei.", "Usa 'sei' en estilo indirecto.", "Der Sprecher erklärte, die Premiere sei ausverkauft."),
                    ("Viele Gäste meinten, sie ___ gerne wiedergekommen.", "wären", ["wären", "sind", "haben", "wurden"], "Use Konjunktiv II of 'sein' in plural.", "استخدم Konjunktiv II للفعل sein للجمع.", "Usa 'wären' en plural.", "Viele Gäste meinten, sie wären gerne wiedergekommen."),
                    ("Der Redakteur betont, die Quelle ___ geprüft worden.", "sei", ["sei", "ist", "hat", "wird"], "Passive indirect speech with 'sei'.", "المبني للمجهول في الكلام المنقول مع sei.", "Voz pasiva en estilo indirecto.", "Der Redakteur betont, die Quelle sei geprüft worden."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22808,
            "title_de": "Lesetext: Qualitätsjournalismus im Zeitalter der Clips",
            "title_en": "Reading: Quality Journalism in the Clip Era",
            "content_json": {
                "title_de": "Lesetext: Qualitätsjournalismus im Zeitalter der Clips",
                "title_en": "Reading: Quality Journalism in the Clip Era",
                "title_ar": "⁦نص قراءة: الصحافة الجادة في عصر المقاطع السريعة⁩",
                "title_es": "Lectura: Periodismo de calidad en la era digital",
                "sentences": [
                    {
                        "de": "Kurze Videos informieren heute Millionen Menschen schneller als klassische Zeitungen.",
                        "en": "Short videos now inform millions of people faster than traditional newspapers.",
                        "ar": "⁦تُخبر الفيديوهات القصيرة اليوم ملايين الأشخاص أسرع من الصحف التقليدية.⁩",
                        "es": "Los videos cortos informan más rápido que los diarios.",
                    },
                    {
                        "de": "Doch komplexe Hintergründe lassen sich selten in wenigen Sekunden vollständig erklären.",
                        "en": "Yet complex backgrounds can rarely be fully explained in just a few seconds.",
                        "ar": "⁦لكن الخلفيات المعقدة نادراً ما يمكن شرحها بالكامل في بضع ثوانٍ.⁩",
                        "es": "Pero los contextos complejos no caben en segundos.",
                    },
                    {
                        "de": "Deshalb schätzen viele Leser weiterhin fundierte Analysen und geprüfte Fakten.",
                        "en": "Therefore, many readers still value well-founded analyses and verified facts.",
                        "ar": "⁦لذلك لا يزال كثير من القراء يقدّرون التحليلات الرصينة والحقائق الموثقة.⁩",
                        "es": "Por eso muchos lectores valoran análisis y hechos.",
                    },
                    {
                        "de": "Wer verschiedene Quellen vergleicht, bildet sich leichter ein eigenes Urteil.",
                        "en": "Those who compare different sources form their own judgment more easily.",
                        "ar": "⁦من يقارن بين مصادر مختلفة يكوّن رأيه الخاص بسهولة أكبر.⁩",
                        "es": "Quien compara fuentes forma su propio juicio.",
                    },
                ],
            },
            "exercises": [
                ("Was lässt sich selten in wenigen Sekunden erklären?", "Komplexe Hintergründe.", ["Komplexe Hintergründe.", "Das Wetter.", "Ein einzelner Name.", "Die Uhrzeit."], "Lies den zweiten Satz.", "اقرأ الجملة الثانية.", "Lee la segunda frase.", "Komplexe Hintergründe."),
                ("Was schätzen viele Leser laut drittem Satz?", "Fundierte Analysen und geprüfte Fakten.", ["Fundierte Analysen und geprüfte Fakten.", "Ungeprüfte Gerüchte.", "Laute Werbung.", "Fehlerhafte Texte."], "Sieh dir den dritten Satz an.", "انظر إلى الجملة الثالثة.", "Mira la tercera frase.", "Fundierte Analysen und geprüfte Fakten."),
                ("Wie bildet man sich leichter ein eigenes Urteil?", "Indem man verschiedene Quellen vergleicht.", ["Indem man verschiedene Quellen vergleicht.", "Indem man nur eine Quelle liest.", "Indem man nichts prüft.", "Indem man sofort teilt."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Indem man verschiedene Quellen vergleicht."),
                ("Was informiert heute schneller als klassische Zeitungen?", "Kurze Videos.", ["Kurze Videos.", "Alte Briefe.", "Dicke Lexika.", "Postkarten."], "Sieh dir den ersten Satz an.", "انظر إلى الجملة الأولى.", "Mira la primera frase.", "Kurze Videos."),
            ],
        },
        "writing_lesson": {
            "id": 22809,
            "title_de": "Schreiben: Kritik eines Films oder Buches",
            "title_en": "Writing: Film or Book Review",
            "content_json": {
                "prompt_de": "Schreiben Sie eine sachliche Rezension (ca. 150 Wörter) zu einem Film, Buch oder Podcast. Beschreiben Sie kurz den Inhalt und begründen Sie Ihre Empfehlung.",
                "prompt_en": "Write an objective review (approx. 150 words) of a film, book, or podcast. Briefly describe its content and justify your recommendation.",
                "prompt_ar": "⁦اكتب مراجعة نقدية (حوالي 150 كلمة) لفيلم أو كتاب أو بودكاست مع توضيح رأيك وتبريره.⁩",
                "prompt_es": "Escribe una reseña objetiva (aprox. 150 palabras) de una película, libro o pódcast.",
                "tips_de": "Nutzen Sie 'obwohl', 'sodass' und 'zumal' sowie Konjunktiv I für Zitate.",
                "tips_en": "Use 'obwohl', 'sodass', and 'zumal' plus Konjunktiv I for citations.",
                "tips_ar": "⁦استخدم روابط obwohl و sodass و zumal مع صيغة الكلام غير المباشر.⁩",
                "tips_es": "Usa 'obwohl', 'sodass' y 'zumal'.",
            },
        },
    },
    50039: {
        "extra_vocab_lessons": [
            {
                "id": 22906,
                "title_de": "Wortschatz 3: New Work & Weiterbildung",
                "title_en": "Vocabulary 3: New Work & Upskilling",
                "words": [
                    ("die Weiterbildung", "die", "noun", "further training / upskilling", "التدريب المستمر", "la formación continua", "Gezielte Weiterbildung eröffnet langfristig neue Karrierewege.", "Targeted training opens up new career paths long-term.", "يفتح التدريب المستمر مسارات مهنية جديدة.", "La formación abre nuevos caminos laborales.", "Weiterbildung"),
                    ("die Teilzeit", "die", "noun", "part-time work", "العمل بدوام جزئي", "el tiempo parcial", "Viele Eltern entscheiden sich zeitweise für Teilzeit.", "Many parents temporarily choose part-time work.", "يختار كثير من الآباء العمل بدوام جزئي مؤقتاً.", "Muchos padres eligen tiempo parcial.", "Teilzeit"),
                    ("die Kernzeit", "die", "noun", "core working hours", "ساعات العمل الأساسية", "el horario núcleo", "Während der Kernzeit sind alle Teams gut erreichbar.", "During core hours, all teams are easily reachable.", "خلال ساعات العمل الأساسية يسهل الوصول لجميع الفرق.", "En el horario núcleo todos están disponibles.", "Kernzeit"),
                    ("das Zeugnis", "das", "noun", "reference / certificate", "شهادة العمل / الخبرة", "el certificado laboral", "Ein wohlwollendes Zeugnis hilft bei der nächsten Bewerbung.", "A favorable reference helps with the next application.", "تساعد شهادة العمل الجيدة في التقديم القادم.", "Un buen certificado ayuda a postular.", "Zeugnis"),
                    ("die Belastbarkeit", "die", "noun", "resilience under pressure", "القدرة على تحمّل الضغط", "la resistencia al estrés", "Hohe Belastbarkeit ist in Projektphasen besonders gefragt.", "High resilience is especially sought during project phases.", "القدرة على تحمّل الضغط مطلوبة بشدة في المشاريع.", "La resistencia es clave en proyectos.", "Belastbarkeit"),
                    ("der Aufstieg", "der", "noun", "advancement / career rise", "التدرج / الصعود الوظيفي", "el ascenso profesional", "Flache Hierarchien ermöglichen trotzdem beruflichen Aufstieg.", "Flat hierarchies still allow professional advancement.", "تسمح الهياكل المرنة أيضاً بالتطور الوظيفي.", "Las jerarquías planas permiten crecer.", "Aufstieg"),
                    ("kündigen", None, "verb", "to resign / terminate", "يستقيل / ينهي عقداً", "dimitir / rescindir", "Sie hat ihre Stelle fristgerecht zum Monatsende gekündigt.", "She resigned on time effective the end of the month.", "قدمت استقالتها ضمن المهلة لنهاية الشهر.", "Renunció a tiempo para fin de mes.", "gekündigt"),
                    ("einarbeiten", None, "verb", "to onboard / train in", "يدرّب الموظف الجديد", "incorporar / formar", "Neue Kolleginnen werden bei uns strukturiert eingearbeitet.", "New colleagues are onboarded in a structured way here.", "يتم تدريب الزملاء الجدد لدينا بشكل منظم.", "Los nuevos colegas se forman con orden.", "eingearbeitet"),
                    ("vereinbaren", None, "verb", "to agree upon / arrange", "يتفق على", "acordar", "Wir haben heute ein klares Jahresziel vereinbart.", "Today we agreed upon a clear annual goal.", "اتفقنا اليوم على هدف سنوي واضح.", "Hoy acordamos un objetivo anual claro.", "vereinbart"),
                    ("zukunftsorientiert", None, "adjective", "future-oriented", "متطلع للمستقبل", "orientado al futuro", "Eine zukunftsorientierte Firma investiert stark in Talente.", "A future-oriented company invests heavily in talent.", "تستثمر الشركة المتطلعة للمستقبل في المواهب.", "Una empresa moderna invierte en talento.", "zukunftsorientierte"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22907,
                "title_de": "Grammatik 2: Irreale Bedingungssätze ohne 'wenn'",
                "title_en": "Grammar 2: Inverted Unreal Conditionals",
                "summary_en": "Drop 'wenn' in formal B2 German by placing the finite verb first: 'Hätte ich das gewusst, ...' / 'Wäre er geblieben, ...'.",
                "summary_ar": "احذف wenn في الأسلوب الرسمي بوضع الفعل أولاً: Hätte ich das gewusst.",
                "summary_es": "Omite 'wenn' en alemán formal poniendo el verbo en primera posición.",
                "exercises": [
                    ("___ wir früher begonnen, wären wir längst fertig.", "Hätten", ["Hätten", "Wären", "Haben", "Wenn"], "Inverted past conditional with 'haben'.", "جملة شرط بدون wenn مع haben.", "Condicional invertida con 'haben'.", "Hätten wir früher begonnen, wären wir längst fertig."),
                    ("___ das Team besser informiert gewesen, hätte es geklappt.", "Wäre", ["Wäre", "Hätte", "Ist", "Wurde"], "Inverted past conditional with 'sein'.", "جملة شرط بدون wenn مع sein.", "Condicional invertida con 'sein'.", "Wäre das Team besser informiert gewesen, hätte es geklappt."),
                    ("___ ich mehr Erfahrung, würde ich mich bewerben.", "Hätte", ["Hätte", "Wäre", "Habe", "Werde"], "Inverted present unreal conditional.", "شرط غير واقعي في المضارع بدون wenn.", "Condicional irreal presente.", "Hätte ich mehr Erfahrung, würde ich mich bewerben."),
                    ("___ sie die Frist verpasst, hätte sie anrufen müssen.", "Hätte", ["Hätte", "Wäre", "Hat", "Sei"], "Choose the auxiliary for 'verpassen'.", "اختر الفعل المساعد للفعل verpassen.", "Elige el auxiliar para 'verpassen'.", "Hätte sie die Frist verpasst, hätte sie anrufen müssen."),
                    ("___ er rechtzeitig gekommen, hätten wir alles besprochen.", "Wäre", ["Wäre", "Hätte", "Kam", "War"], "Choose the auxiliary for 'kommen'.", "اختر الفعل المساعد للفعل kommen.", "Elige el auxiliar para 'kommen'.", "Wäre er rechtzeitig gekommen, hätten wir alles besprochen."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22908,
            "title_de": "Lesetext: Moderne Führung auf Augenhöhe",
            "title_en": "Reading: Modern Leadership on Equal Footing",
            "content_json": {
                "title_de": "Lesetext: Moderne Führung auf Augenhöhe",
                "title_en": "Reading: Modern Leadership on Equal Footing",
                "title_ar": "⁦نص قراءة: القيادة الحديثة على قدم المساواة⁩",
                "title_es": "Lectura: Liderazgo moderno en igualdad",
                "sentences": [
                    {
                        "de": "Erfolgreiche Unternehmen setzen heute immer seltener auf starre Kontrollen.",
                        "en": "Successful companies today rely increasingly rarely on rigid controls.",
                        "ar": "⁦تعتمد الشركات الناجحة اليوم بشكل أقل على الرقابة الصارمة.⁩",
                        "es": "Las empresas exitosas usan menos controles rígidos.",
                    },
                    {
                        "de": "Stattdessen fördern Führungskräfte Eigenverantwortung, klare Ziele und ehrliches Feedback.",
                        "en": "Instead, leaders promote personal responsibility, clear goals, and honest feedback.",
                        "ar": "⁦بدلاً من ذلك يعزز القادة المسؤولية الذاتية والأهداف الواضحة والتغذية الراجعة الصادقة.⁩",
                        "es": "En cambio fomentan autonomía y feedback honesto.",
                    },
                    {
                        "de": "Mitarbeitende bringen sich stärker ein, wenn ihre Vorschläge ernst genommen werden.",
                        "en": "Employees engage more strongly when their suggestions are taken seriously.",
                        "ar": "⁦يشارك الموظفون بقوة أكبر عندما تؤخذ مقترحاتهم بجدية.⁩",
                        "es": "Los empleados se implican más si se les escucha.",
                    },
                    {
                        "de": "So entstehen resilientere Teams, die auch schwierige Phasen gemeinsam meistern.",
                        "en": "This creates more resilient teams that also master difficult phases together.",
                        "ar": "⁦وبذلك تتشكل فرق أكثر مرونة تتجاوز المراحل الصعبة معاً.⁩",
                        "es": "Así surgen equipos resilientes ante los retos.",
                    },
                ],
            },
            "exercises": [
                ("Worauf setzen erfolgreiche Firmen immer seltener?", "Auf starre Kontrollen.", ["Auf starre Kontrollen.", "Auf klares Feedback.", "Auf Eigenverantwortung.", "Auf Teamgeist."], "Lies den ersten Satz.", "اقرأ الجملة الأولى.", "Lee la primera frase.", "Auf starre Kontrollen."),
                ("Was fördern moderne Führungskräfte stattdessen?", "Eigenverantwortung und ehrliches Feedback.", ["Eigenverantwortung und ehrliches Feedback.", "Nur Druck.", "Schweigen.", "Verwirrung."], "Sieh dir den zweiten Satz an.", "انظر إلى الجملة الثانية.", "Mira la segunda frase.", "Eigenverantwortung und ehrliches Feedback."),
                ("Wann bringen sich Mitarbeitende stärker ein?", "Wenn ihre Vorschläge ernst genommen werden.", ["Wenn ihre Vorschläge ernst genommen werden.", "Wenn niemand zuhört.", "Bei unklaren Zielen.", "Nie."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Wenn ihre Vorschläge ernst genommen werden."),
                ("Was entsteht durch diesen Führungsstil?", "Resilientere Teams.", ["Resilientere Teams.", "Mehr Konflikte.", "Höhere Kündigungsraten.", "Weniger Vertrauen."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Resilientere Teams."),
            ],
        },
        "writing_lesson": {
            "id": 22909,
            "title_de": "Schreiben: Bewerbung auf eine Führungsstelle",
            "title_en": "Writing: Cover Letter for a Leadership Role",
            "content_json": {
                "prompt_de": "Verfassen Sie ein kurzes Anschreiben (ca. 150 Wörter) für eine Teamleitungsstelle. Nennen Sie Ihre Erfahrung, Ihren Führungsstil und Ihre Motivation.",
                "prompt_en": "Write a short cover letter (approx. 150 words) for a team lead role. Mention your experience, leadership style, and motivation.",
                "prompt_ar": "⁦اكتب خطاب تقديم قصيراً (حوالي 150 كلمة) لوظيفة قيادة فريق مع ذكر الخبرة وأسلوب القيادة والدافع.⁩",
                "prompt_es": "Redacta una carta de presentación (aprox. 150 palabras) para un puesto de liderazgo.",
                "tips_de": "Nutzen Sie Konjunktiv II für Höflichkeit ('Ich würde mich freuen …') und starke Handlungsverben.",
                "tips_en": "Use Konjunktiv II for polite closing and strong action verbs.",
                "tips_ar": "⁦استخدم صيغة التأدب في الخاتمة وأفعال عمل قوية.⁩",
                "tips_es": "Usa Konjunktiv II para cortesía y verbos de acción.",
            },
        },
    },
    50040: {
        "extra_vocab_lessons": [
            {
                "id": 23006,
                "title_de": "Wortschatz 3: Präsentieren & Redemittel B2",
                "title_en": "Vocabulary 3: Presenting & B2 Discourse Markers",
                "words": [
                    ("der Vortrag", "der", "noun", "presentation / talk", "العرض التقديمي", "la presentación", "Ein klar strukturierter Vortrag überzeugt sofort.", "A clearly structured presentation convinces immediately.", "يقنع العرض المنظم بوضوح على الفور.", "Una presentación clara convence al instante.", "Vortrag"),
                    ("die Folie", "die", "noun", "slide", "شريحة العرض", "la diapositiva", "Auf dieser Folie sehen Sie die wichtigsten Zahlen.", "On this slide you see the most important figures.", "على هذه الشريحة ترى أهم الأرقام.", "En esta diapositiva ve las cifras clave.", "Folie"),
                    ("die Grafik", "die", "noun", "chart / graphic", "الرسم البياني", "el gráfico", "Die Grafik verdeutlicht einen stabilen Aufwärtstrend.", "The chart illustrates a steady upward trend.", "يوضح الرسم البياني اتجاهاً صاعداً مستقراً.", "El gráfico muestra una tendencia al alza.", "Grafik"),
                    ("der Einwand", "der", "noun", "objection", "الاعتراض", "la objeción", "Das ist ein berechtigter Einwand, den wir prüfen sollten.", "That is a valid objection that we should examine.", "هذا اعتراض وجيه ينبغي دراسته.", "Es una objeción válida que conviene revisar.", "Einwand"),
                    ("die Erwiderung", "die", "noun", "reply / counter-argument", "الرد / الحجة المضادة", "la réplica", "Ihre ruhige Erwiderung überzeugte auch kritische Zuhörer.", "Her calm reply convinced even critical listeners.", "أقنع ردّها الهادئ حتى المستمعين الناقدين.", "Su calma réplica convenció al público.", "Erwiderung"),
                    ("das Fazit", "das", "noun", "conclusion / takeaway", "الخلاصة", "la conclusión final", "Mein Fazit lautet: Qualität lohnt sich auf Dauer immer.", "My conclusion is: quality always pays off in the long run.", "خلاصتي هي أن الجودة تجدي دائماً على المدى الطويل.", "Mi conclusión: la calidad siempre vale.", "Fazit"),
                    ("verdeutlichen", None, "verb", "to illustrate / clarify", "يوضح / يبيّن", "ilustrar", "Dieses Beispiel soll den Kernpunkt klar verdeutlichen.", "This example is meant to clearly illustrate the core point.", "يهدف هذا المثال لتوضيح النقطة الأساسية بوضوح.", "Este ejemplo aclara el punto central.", "verdeutlichen"),
                    ("entgegnen", None, "verb", "to reply / counter", "يردّ على اعتراض", "responder", "Darauf möchte ich zwei konkrete Fakten entgegnen.", "To that I would like to reply with two concrete facts.", "على ذلك أود أن أرد بحقيقتين ملموستين.", "A eso quisiera responder con hechos.", "entgegnen"),
                    ("zusammenfassen", None, "verb", "to summarize", "يلخّص", "resumir", "Am Ende fasse ich die zentralen Ergebnisse kurz zusammen.", "At the end I briefly summarize the central results.", "في النهاية ألخص النتائج الرئيسية باختصار.", "Al final resumo los puntos clave.", "fasse"),
                    ("differenziert", None, "adjective", "nuanced", "دقيق ومتوازن", "matizado", "Auf B2-Niveau argumentiert man klar und differenziert.", "At B2 level one argues clearly and with nuance.", "في مستوى B2 يناقش المرء بوضوح وتوازن.", "En B2 se argumenta con matices.", "differenziert"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 23007,
                "title_de": "Grammatik 2: Komplexe Satzbau-Checkliste B2",
                "title_en": "Grammar 2: B2 Sentence Structure Review",
                "summary_en": "Review word order across main clauses, connectors ('obwohl', 'deshalb', 'trotzdem'), and formal nominal phrases.",
                "summary_ar": "راجع ترتيب الكلمات بين الجمل الرئيسية والفرعية والتعبيرات الرسمية لمستوى B2.",
                "summary_es": "Repasa el orden de palabras en oraciones principales, subordinadas y estilo nominal B2.",
                "exercises": [
                    ("___ das Thema schwierig ist, bleibt es spannend.", "Obwohl", ["Obwohl", "Trotzdem", "Deshalb", "Denn"], "Verb-final concessive connector.", "رابط تناقض يضع الفعل في النهاية.", "Conector concesivo con verbo final.", "Obwohl das Thema schwierig ist, bleibt es spannend."),
                    ("Das Argument überzeugt; ___ stimme ich zu.", "deshalb", ["deshalb", "weil", "obwohl", "damit"], "Position-1 adverb causing inversion.", "ظرف في الموضع الأول يسبب قلب الفعل.", "Adverbio en posición 1 con inversión.", "Das Argument überzeugt; deshalb stimme ich zu."),
                    ("Er war müde, ___ hielt er einen klaren Vortrag.", "dennoch", ["dennoch", "weil", "obwohl", "sodass"], "Formal adverb meaning 'nevertheless'.", "ظرف رسمي بمعنى ومع ذلك.", "Adverbio formal 'sin embargo'.", "Er war müde, dennoch hielt er einen klaren Vortrag."),
                    ("Die Grafik zeigt, ___ die Zahl stabil geblieben ist.", "dass", ["dass", "ob", "weil", "obwohl"], "Standard 'that'-clause after 'zeigen'.", "جملة أن القياسية بعد zeigen.", "Cláusula subordinada con 'dass'.", "Die Grafik zeigt, dass die Zahl stabil geblieben ist."),
                    ("___ einer guten Vorbereitung verlief die Prüfung ruhig.", "Dank", ["Dank", "Weil", "Obwohl", "Damit"], "Formal genitive/dative preposition meaning 'thanks to'.", "حرف جر رسمي بمعنى بفضل.", "Preposición formal 'gracias a'.", "Dank einer guten Vorbereitung verlief die Prüfung ruhig."),
                ],
            }
        ],
        "text_lesson": {
            "id": 23008,
            "title_de": "Lesetext: Tipps für eine erfolgreiche B2-Prüfung",
            "title_en": "Reading: Tips for a Successful B2 Exam",
            "content_json": {
                "title_de": "Lesetext: Tipps für eine erfolgreiche B2-Prüfung",
                "title_en": "Reading: Tips for a Successful B2 Exam",
                "title_ar": "⁦نص قراءة: نصائح للنجاح في امتحان B2⁩",
                "title_es": "Lectura: Consejos para aprobar el examen B2",
                "sentences": [
                    {
                        "de": "Eine strukturierte Vorbereitung nimmt am Prüfungstag viel unnötigen Stress.",
                        "en": "Structured preparation removes a lot of unnecessary stress on exam day.",
                        "ar": "⁦يزيل التحضير المنظم الكثير من التوتر غير الضروري يوم الامتحان.⁩",
                        "es": "Una preparación organizada reduce el estrés del examen.",
                    },
                    {
                        "de": "Im Teil Schreiben lohnt es sich, fünf Minuten für eine kurze Gliederung zu nutzen.",
                        "en": "In the Writing section, it pays to spend five minutes on a brief outline.",
                        "ar": "⁦في قسم الكتابة يستحق الأمر تخصيص خمس دقائق لوضع هيكل مختصر.⁩",
                        "es": "En escritura conviene dedicar cinco minutos al esquema.",
                    },
                    {
                        "de": "Beim Sprechen zählen nicht nur Fehlerfreiheit, sondern auch Flüssigkeit und Klarheit.",
                        "en": "In Speaking, not only accuracy counts, but also fluency and clarity.",
                        "ar": "⁦في المحادثة لا تهم الدقة فقط، بل الطلاقة والوضوح أيضاً.⁩",
                        "es": "En expresión oral cuentan también fluidez y claridad.",
                    },
                    {
                        "de": "Wer regelmäßig unter Zeitdruck übt, gewinnt rasch Sicherheit.",
                        "en": "Anyone who practices regularly under time pressure quickly gains confidence.",
                        "ar": "⁦من يتدرّب بانتظام تحت ضغط الوقت يكتسب الثقة بسرعة.⁩",
                        "es": "Practicar con tiempo controlado aporta seguridad.",
                    },
                ],
            },
            "exercises": [
                ("Wie viele Minuten sollte man für die Gliederung nutzen?", "Fünf Minuten.", ["Fünf Minuten.", "Eine Stunde.", "Keine Zeit.", "Zwanzig Minuten."], "Lies den zweiten Satz.", "اقرأ الجملة الثانية.", "Lee la segunda frase.", "Fünf Minuten."),
                ("Was zählt beim Sprechen neben Fehlerfreiheit?", "Flüssigkeit und Klarheit.", ["Flüssigkeit und Klarheit.", "Schnelles Schreien.", "Schweigen.", "Komplizierte Fehler."], "Sieh dir den dritten Satz an.", "انظر إلى الجملة الثالثة.", "Mira la tercera frase.", "Flüssigkeit und Klarheit."),
                ("Was nimmt eine strukturierte Vorbereitung?", "Unnötigen Stress.", ["Unnötigen Stress.", "Das Wissen.", "Die Zeit.", "Die Motivation."], "Lies den ersten Satz.", "اقرأ الجملة الأولى.", "Lee la primera frase.", "Unnötigen Stress."),
                ("Wie gewinnt man rasch Sicherheit?", "Durch Üben unter Zeitdruck.", ["Durch Üben unter Zeitdruck.", "Ohne jede Übung.", "Nur durch Lesen.", "Durch Raten."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Durch Üben unter Zeitdruck."),
            ],
        },
        "writing_lesson": {
            "id": 23009,
            "title_de": "Schreiben: Goethe B2 Modellsatz (Forumsbeitrag)",
            "title_en": "Writing: Goethe B2 Mock Exam (Forum Post)",
            "content_json": {
                "prompt_de": "Wählen Sie ein aktuelles B2-Thema (z. B. Homeoffice, KI im Unterricht oder autofreie Innenstädte) und schreiben Sie einen gegliederten Beitrag (ca. 180 Wörter) mit Einleitung, Argumenten, Gegenargument und Fazit.",
                "prompt_en": "Choose a current B2 topic (e.g., remote work, AI in class, or car-free city centers) and write a structured post (approx. 180 words) with intro, arguments, counter-argument, and conclusion.",
                "prompt_ar": "⁦اختر موضوع B2 واكتب مقالاً منظماً (حوالي 180 كلمة): مقدمة، حجج، حجة مضادة، وخاتمة.⁩",
                "prompt_es": "Elige un tema B2 y escribe un texto estructurado (aprox. 180 palabras).",
                "tips_de": "Achten Sie auf 'einerseits … andererseits', 'darüber hinaus', 'zusammenfassend' und eine klare Absatzstruktur.",
                "tips_en": "Watch for 'einerseits … andererseits', 'darüber hinaus', 'zusammenfassend', and clear paragraphing.",
                "tips_ar": "⁦انتبه لاستخدام الروابط الرسمية وتنظيم الفقرات بوضوح.⁩",
                "tips_es": "Usa conectores formales y párrafos claros.",
            },
        },
    },
}
