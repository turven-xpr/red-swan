# B1 Unit 25 — hand-written content: grammar lessons + text lessons.
# Grammar content_json follows GrammarLessonData.fromJson schema:
#   title_*, explanation_*, conjugation_table, tips, bracket_diagram,
#   sections, examples.

GRAMMAR_21105 = {
    "title_de": "Grammatik 1: Das Präteritum — erzählen in der Vergangenheit",
    "title_en": "Grammar 1: Präteritum — Narrating the Past",
    "title_ar": "⁦القواعد 1: الماضي البسيط Präteritum — السرد في الماضي⁩",
    "title_es": "Gramática 1: Präteritum — Narrar en pasado",
    "explanation_de": (
        "Das Präteritum ist die geschriebene Form der Vergangenheit. In Bewerbungen, "
        "Lebensläufen und formellen Texten wird es der Perfekt-Form vorgezogen. "
        "Regelmäßige Verben bilden das Präteritum mit dem Stamm + -(t)e-Endungen. "
        "Die wichtigsten unregelmäßigen Formen (war, hatte, ging, kam, sah, sprach) "
        "musst du als feste Formen lernen."
    ),
    "explanation_en": (
        "The Präteritum is the written form of the past tense. In job applications, "
        "CVs and formal texts it is preferred over the Perfekt. Regular verbs form "
        "the Präteritum with stem + -(t)e endings. The most important irregular "
        "forms (war, hatte, ging, kam, sah, sprach) must be learned as fixed forms."
    ),
    "explanation_ar": (
        "⁦الماضي البسيط Präteritum هو الصيغة المكتوبة للماضي. في طلبات التوظيف والسير "
        "الذاتية والنصوص الرسمية يُفضَّل على Perfekt. الأفعال المنتظمة تُصاغ بجذع "
        "الفعل + لاحقات -(t)e. أما الصيغ الشاذة المهمة (war, hatte, ging, kam, sah, "
        "sprach) فيجب حفظها كصيغ ثابتة.⁩"
    ),
    "explanation_es": (
        "El Präteritum es la forma escrita del pasado. En solicitudes de trabajo, "
        "currículos y textos formales se prefiere al Perfekt. Los verbos regulares "
        "forman el Präteritum con raíz + terminaciones -(t)e. Las formas irregulares "
        "más importantes (war, hatte, ging, kam, sah, sprach) deben memorizarse."
    ),
    "conjugation_table": {
        "verb": "arbeiten (regelmäßig)",
        "title_en": "Präteritum of arbeiten",
        "title_ar": "⁦تصريف Präteritum للفعل arbeiten⁩",
        "title_es": "Präteritum de arbeiten",
        "rows": [
            {"pronoun": "ich", "form": "arbeitete", "stem": "arbeit", "ending": "ete",
             "translation_en": "I worked", "translation_ar": "⁦عملت⁩", "translation_es": "trabajé"},
            {"pronoun": "du", "form": "arbeitetest", "stem": "arbeit", "ending": "etest",
             "translation_en": "you worked", "translation_ar": "⁦عملتَ⁩", "translation_es": "trabajaste"},
            {"pronoun": "er/sie/es", "form": "arbeitete", "stem": "arbeit", "ending": "ete",
             "translation_en": "he/she/it worked", "translation_ar": "⁦عمل⁩", "translation_es": "trabajó"},
            {"pronoun": "wir", "form": "arbeiteten", "stem": "arbeit", "ending": "eten",
             "translation_en": "we worked", "translation_ar": "⁦عملنا⁩", "translation_es": "trabajamos"},
            {"pronoun": "ihr", "form": "arbeitetet", "stem": "arbeit", "ending": "etet",
             "translation_en": "you all worked", "translation_ar": "⁦عملتم⁩", "translation_es": "trabajasteis"},
            {"pronoun": "sie/Sie", "form": "arbeiteten", "stem": "arbeit", "ending": "eten",
             "translation_en": "they/you worked", "translation_ar": "⁦عملوا / عملتم⁩", "translation_es": "trabajaron"},
        ],
    },
    "tips": [
        {"title_en": "Regular vs. irregular",
         "title_ar": "⁦المنتظم والشاذ⁩", "title_es": "Regular vs. irregular",
         "body_en": "Most verbs add -(t)e to the stem: mach-te, lern-te, wohn-te. Verbs ending in -d/-t need -ete: arbeit-ete, red-ete.",
         "body_ar": "⁦معظم الأفعال تضيف -(t)e إلى الجذر: mach-te, lern-te. الأفعال المنتهية بـ -d/-t تحتاج -ete: arbeit-ete.⁩",
         "body_es": "La mayoría de los verbos añaden -(t)e a la raíz: mach-te, lern-te. Los verbos en -d/-t necesitan -ete: arbeit-ete."},
        {"title_en": "High-frequency irregulars",
         "title_ar": "⁦الشواذ عالية التكرار⁩", "title_es": "Irregulares frecuentes",
         "body_en": "sein → war/waren, haben → hatte/hatten, gehen → ging, kommen → kam, sehen → sah, sprechen → sprach. Learn these as chunks.",
         "body_ar": "⁦sein → war/waren، haben → hatte/hatten، gehen → ging، kommen → kam، sehen → sah، sprechen → sprach. احفظها كوحدات.⁩",
         "body_es": "sein → war/waren, haben → hatte/hatten, gehen → ging, kommen → kam, sehen → sah, sprechen → sprach. Apréndelas como bloques."},
    ],
    "examples": [
        {"german": "Ich bewarb mich gestern um die Stelle.",
         "translationEn": "I applied for the position yesterday.",
         "translationAr": "⁦تقدمت بطلب الوظيفة بالأمس.⁩",
         "translationEs": "Ayer solicité el puesto."},
        {"german": "Sie arbeitete drei Jahre bei dieser Firma.",
         "translationEn": "She worked at this company for three years.",
         "translationAr": "⁦عملت في هذه الشركة ثلاث سنوات.⁩",
         "translationEs": "Trabajó en esta empresa tres años."},
        {"german": "Der Arbeitgeber rief mich am Montag an.",
         "translationEn": "The employer called me on Monday.",
         "translationAr": "⁦اتصل بي صاحب العمل يوم الاثنين.⁩",
         "translationEs": "El empleador me llamó el lunes."},
        {"german": "Wir hatten ein erfolgreiches Vorstellungsgespräch.",
         "translationEn": "We had a successful job interview.",
         "translationAr": "⁦أجرينا مقابلة عمل ناجحة.⁩",
         "translationEs": "Tuvimos una entrevista de trabajo exitosa."},
    ],
}

GRAMMAR_21106 = {
    "title_de": "Grammatik 2: Erzählen mit als & wenn — Präteritum im Kontext",
    "title_en": "Grammar 2: Telling Stories with als & wenn",
    "title_ar": "⁦القواعد 2: السرد باستخدام als & wenn — الماضي في السياق⁩",
    "title_es": "Gramática 2: Narrar con als & wenn",
    "explanation_de": (
        "Beim Erzählen in der Vergangenheit steht das Verb im Präteritum. "
        "'als' leitet einen einmaligen, abgeschlossenen Zeitpunkt in der Vergangenheit ein "
        "(als ich Kind war). 'wenn' bezeichnet wiederholte oder gegenwärtige Gelegenheiten "
        "(wenn ich müde bin). In beiden Fällen steht das konjugierte Verb am Satzende des "
        "Nebensatzes."
    ),
    "explanation_en": (
        "When narrating the past, the verb goes in Präteritum. 'als' introduces a single, "
        "completed past point in time (als ich Kind war). 'wenn' marks repeated or present "
        "occasions (wenn ich müde bin). In both cases the conjugated verb moves to the end "
        "of the subordinate clause."
    ),
    "explanation_ar": (
        "⁦عند السرد في الماضي يأتي الفعل بصيغة Präteritum. حرف 'als' يدخل نقطة زمنية "
        "ماضية واحدة مكتملة (als ich Kind war)، بينما 'wenn' للظروف المتكررة أو الحالية "
        "(wenn ich müde bin). في كلتا الحالتين ينتقل الفعل التصريفي إلى نهاية الجملة "
        "التابعة.⁩"
    ),
    "explanation_es": (
        "Al narrar el pasado, el verbo va en Präteritum. 'als' introduce un momento "
        "pasado único y cerrado (als ich Kind war); 'wenn' marca ocasiones repetidas o "
        "presentes (wenn ich müde bin). En ambos casos el verbo conjugado va al final "
        "de la oración subordinada."
    ),
    "conjugation_table": {
        "verb": "gehen (unregelmäßig)",
        "title_en": "Präteritum of gehen",
        "title_ar": "⁦تصريف Präteritum للفعل gehen⁩",
        "title_es": "Präteritum de gehen",
        "rows": [
            {"pronoun": "ich", "form": "ging", "stem": "geh", "ending": "ing",
             "translation_en": "I went", "translation_ar": "⁦ذهبت⁩", "translation_es": "fui"},
            {"pronoun": "du", "form": "gingst", "stem": "geh", "ending": "ingst",
             "translation_en": "you went", "translation_ar": "⁦ذهبتَ⁩", "translation_es": "fuiste"},
            {"pronoun": "er/sie/es", "form": "ging", "stem": "geh", "ending": "ing",
             "translation_en": "he/she/it went", "translation_ar": "⁦ذهب⁩", "translation_es": "fue"},
            {"pronoun": "wir", "form": "gingen", "stem": "geh", "ending": "ingen",
             "translation_en": "we went", "translation_ar": "⁦ذهبنا⁩", "translation_es": "fuimos"},
            {"pronoun": "ihr", "form": "gingt", "stem": "geh", "ending": "ingt",
             "translation_en": "you all went", "translation_ar": "⁦ذهبتم⁩", "translation_es": "fuisteis"},
            {"pronoun": "sie/Sie", "form": "gingen", "stem": "geh", "ending": "ingen",
             "translation_en": "they/you went", "translation_ar": "⁦ذهبوا / ذهبتم⁩", "translation_es": "fueron"},
        ],
    },
    "tips": [
        {"title_en": "als = once / wenn = whenever",
         "title_ar": "⁦als = مرة واحدة / wenn = كلما⁩", "title_es": "als = una vez / wenn = cuando",
         "body_en": "Als ich zehn Jahre alt war, zog ich nach Berlin. (one-time past event) — Wenn ich heute keine Zeit habe, arbeite ich von zu Hause. (repeated/habitual)",
         "body_ar": "⁦Als ich zehn Jahre alt war — حدث ماضٍ لمرة واحدة. Wenn ich heute keine Zeit habe — عادة متكررة.⁩",
         "body_es": "Als ich zehn Jahre alt war — evento pasado único. Wenn ich heute keine Zeit habe — hábito repetido."},
        {"title_en": "Verb at the end",
         "title_ar": "⁦الفعل في النهاية⁩", "title_es": "Verbo al final",
         "body_en": "After als/wenn the conjugated verb always goes to the end of the clause: Als ich das Formular ausfüllte, fiel mir ein Fehler auf.",
         "body_ar": "⁦بعد als/wenn ينتقل الفعل إلى نهاية الجملة التابعة دائماً.⁩",
         "body_es": "Después de als/wenn el verbo conjugado siempre va al final de la subordinada."},
    ],
    "examples": [
        {"german": "Als ich meinen ersten Job suchte, war der Markt schwierig.",
         "translationEn": "When I was looking for my first job, the market was difficult.",
         "translationAr": "⁦عندما كنت أبحث عن أول وظيفة لي، كانت السوق صعبة.⁩",
         "translationEs": "Cuando buscaba mi primer trabajo, el mercado era difícil."},
        {"german": "Wenn ich müde bin, trinke ich einen Kaffee.",
         "translationEn": "When I am tired, I drink a coffee.",
         "translationAr": "⁦عندما أكون متعباً أشرب القهوة.⁩",
         "translationEs": "Cuando estoy cansado, tomo un café."},
        {"german": "Er bewarb sich, als er die Anzeige las.",
         "translationEn": "He applied when he read the ad.",
         "translationAr": "⁦تقدم بطلب عندما قرأ الإعلان.⁩",
         "translationEs": "Se postuló cuando leyó el anuncio."},
    ],
}

TEXT_21107 = {
    "title_de": "Lestext: Eine Stellenanzeige verstehen",
    "title_en": "Reading Text: Understanding a Job Ad",
    "title_ar": "⁦نص قراءة: فهم إعلان وظيفة⁩",
    "title_es": "Texto de lectura: Entender un anuncio de trabajo",
    "sentences": [
        {"de": "Die Firma 'Tech Solutions' sucht eine Bürokauffrau für 30 Stunden pro Woche.",
         "en": "The company 'Tech Solutions' is looking for an office clerk for 30 hours per week.",
         "ar": "⁦شركة 'Tech Solutions' تبحث عن موظفة مكتبية لدوام 30 ساعة أسبوعياً.⁩",
         "es": "La empresa 'Tech Solutions' busca una administrativa para 30 horas semanales."},
        {"de": "Sie sollte eine abgeschlossene kaufmännische Ausbildung haben und sicher im Umgang mit MS Office sein.",
         "en": "She should have a completed commercial apprenticeship and be confident with MS Office.",
         "ar": "⁦يجب أن تكون حاصلة على تعليم مهني تجاري وأن تتقن Office.⁩",
         "es": "Debe tener un ciclo formativo comercial completado y manejar bien MS Office."},
        {"de": "Wichtig sind außerdem Teamfähigkeit, Zuverlässigkeit und eine freundliche Art im Umgang mit Kunden.",
         "en": "Also important are teamwork, reliability and a friendly manner with customers.",
         "ar": "⁦مهم أيضاً العمل الجماعي والموثوقية والأسلوب الودود مع العملاء.⁩",
         "es": "También son importantes el trabajo en equipo, la fiabilidad y una actitud amable con los clientes."},
        {"de": "Die Stelle ist unbefristet und bietet ein Gehalt von 2.400 Euro brutto monatlich.",
         "en": "The position is permanent and offers a salary of 2,400 euros gross per month.",
         "ar": "⁦الوظيفة دائمة ويبلغ الراتب 2400 يورو إجمالاً شهرياً.⁩",
         "es": "El puesto es indefinido y ofrece un salario de 2.400 euros brutos al mes."},
        {"de": "Homeoffice ist zwei Tage pro Woche möglich, und der Arbeitsbeginn ist nach der Probezeit am 1. Oktober.",
         "en": "Home office is possible two days a week, and work starts after the probation period on October 1st.",
         "ar": "⁦العمل من المنزل متاح يومين أسبوعياً، ويبدأ العمل بعد فترة التجربة في الأول من أكتوبر.⁩",
         "es": "El teletrabajo es posible dos días por semana y el inicio es tras el período de prueba, el 1 de octubre."},
        {"de": "Bewerbungen mit Lebenslauf und Zeugnissen sind bis zum 15. September an die Personalabteilung zu richten.",
         "en": "Applications with CV and certificates should be sent to the HR department by September 15th.",
         "ar": "⁦تُرسل الطلبات مع السيرة الذاتية والشهادات إلى قسم الموارد البشرية حتى 15 سبتمبر.⁩",
         "es": "Las solicitudes con currículum y certificados deben enviarse a RRHH antes del 15 de septiembre."},
    ],
}

TEXT_21108 = {
    "title_de": "Hörtext: Ein Vorstellungsgespräch",
    "title_en": "Listening Text: A Job Interview",
    "title_ar": "⁦نص استماع: مقابلة عمل⁩",
    "title_es": "Texto auditivo: Una entrevista de trabajo",
    "sentences": [
        {"de": "Personalreferentin: Guten Morgen, Frau Yilmaz. Schön, dass Sie da sind. Bitte nehmen Sie Platz.",
         "en": "HR officer: Good morning, Ms. Yilmaz. Nice that you're here. Please have a seat.",
         "ar": "⁦مسؤولة الموارد البشرية: صباح الخير، السيدة يلماز. سعيد بوجودك هنا. تفضلي بالجلوس.⁩",
         "es": "RRHH: Buenos días, señora Yilmaz. Me alegra que esté aquí. Siéntese, por favor."},
        {"de": "Frau Yilmaz: Vielen Dank. Ich habe mich sehr auf das Gespräch mit Ihnen gefreut.",
         "en": "Ms. Yilmaz: Thank you very much. I really looked forward to this interview.",
         "ar": "⁦السيدة يلماز: شكراً جزيلاً. كنت أتطلع كثيراً لهذه المقابلة.⁩",
         "es": "Sra. Yilmaz: Muchas gracias. Esperaba con muchas ganas esta entrevista."},
        {"de": "Personalreferentin: Erzählen Sie uns doch etwas über sich und Ihre bisherige Erfahrung.",
         "en": "HR officer: Tell us something about yourself and your previous experience.",
         "ar": "⁦مسؤولة الموارد البشرية: حدثينا عن نفسك وعن خبرتك السابقة.⁩",
         "es": "RRHH: Cuéntenos algo sobre usted y su experiencia anterior."},
        {"de": "Frau Yilmaz: Ich habe zehn Jahre in der Verwaltung gearbeitet, die letzten drei in Teilzeit.",
         "en": "Ms. Yilmaz: I worked in administration for ten years, the last three part-time.",
         "ar": "⁦السيدة يلماز: عملت في الإدارة عشر سنوات، آخر ثلاث بدوام جزئي.⁩",
         "es": "Sra. Yilmaz: Trabajé diez años en administración, los últimos tres a tiempo parcial."},
        {"de": "Personalreferentin: Warum möchten Sie gerade jetzt eine neue Stelle suchen?",
         "en": "HR officer: Why do you want to look for a new position now?",
         "ar": "⁦مسؤولة الموارد البشرية: لماذا تريدين البحث عن وظيفة جديدة الآن؟⁩",
         "es": "RRHH: ¿Por qué quiere buscar un puesto nuevo ahora?"},
        {"de": "Frau Yilmaz: Weil ich wieder Vollzeit arbeiten möchte und mich fachlich weiterentwickeln will.",
         "en": "Ms. Yilmaz: Because I want to work full-time again and develop professionally.",
         "ar": "⁦السيدة يلماز: لأنني أريد العمل بدوام كامل مجدداً وأتطور مهنياً.⁩",
         "es": "Sra. Yilmaz: Porque quiero volver a trabajar a tiempo completo y desarrollarme profesionalmente."},
        {"de": "Personalreferentin: Gut. Haben Sie noch Fragen an uns?",
         "en": "HR officer: Good. Do you have any questions for us?",
         "ar": "⁦مسؤولة الموارد البشرية: جيد. هل لديكِ أسئلة لنا؟⁩",
         "es": "RRHH: Bien. ¿Tiene alguna pregunta para nosotros?"},
        {"de": "Frau Yilmaz: Ja, wie sieht die Einarbeitung in der ersten Zeit aus?",
         "en": "Ms. Yilmaz: Yes, what does the onboarding look like in the first period?",
         "ar": "⁦السيدة يلماز: نعم، كيف تبدو فترة التأهيل في البداية؟⁩",
         "es": "Sra. Yilmaz: Sí, ¿cómo es la incorporación en el primer tiempo?"},
    ],
}
