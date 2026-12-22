# Unit 27 (50023): Gesellschaft, Politik & Medien - Hand-written content
# Grammar: Konnektoren (2 lessons)
#   - Lesson 21129: obwohl/weil/damit/während (verb-final group)
#   - Lesson 21130: trotzdem/deshalb/dennoch (V2 + inversion group)
# Texts: reading + listening
# Writing: essay prompt

GRAMMAR_LESSONS = {
    21129: {  # Verb-final connectors
        "title_de": "Konnektoren I: obwohl, weil, damit, während",
        "title_en": "Connectors I: obwohl, weil, damit, während",
        "title_ar": "\u2066أدوات الربط I: obwohl وweil وdamit وwährend\u2069",
        "title_es": "Conectores I: obwohl, weil, damit, während",
        "content_json": {
            "sections": [
                {
                    "title_de": "Kausale Konnektoren: weil",
                    "title_en": "Causal connectors: weil",
                    "title_ar": "\u2066أدوات السبب: weil\u2069",
                    "title_es": "Conectores causales: weil",
                    "bracket_diagram": "HAUPTSATZ, weil + SUBJEKT + ... + VERB (ENDE)",
                    "tips_de": "Nach 'weil' steht das konjugierte Verb IMMER am Ende des Nebensatzes.",
                    "tips_en": "After 'weil' the conjugated verb ALWAYS goes to the end of the clause.",
                    "tips_ar": "\u2066بعد weil يأتي الفعل المصرف دائماً في نهاية الجملة الفرعية.\u2069",
                    "tips_es": "Después de 'weil' el verbo conjugado SIEMPRE va al final de la oración."
                },
                {
                    "title_de": "Konzessive Konnektoren: obwohl",
                    "title_en": "Concessive connectors: obwohl",
                    "title_ar": "\u2066أدوات التنازل: obwohl\u2069",
                    "title_es": "Conectores concesivos: obwohl",
                    "bracket_diagram": "HAUPTSATZ, obwohl + SUBJEKT + ... + VERB (ENDE)",
                    "tips_de": "'Obwohl' bedeutet 'trotz' - ein Gegensatz. Das Verb steht am Ende.",
                    "tips_en": "'Obwohl' means 'although' - a contrast. The verb goes to the end.",
                    "tips_ar": "\u2066obwohl تعني 'بالرغم من' - تناقض. والفعل يأتي في النهاية.\u2069",
                    "tips_es": "'Obwohl' significa 'aunque' - un contraste. El verbo va al final."
                },
                {
                    "title_de": "Finale Konnektoren: damit",
                    "title_en": "Final connectors: damit",
                    "title_ar": "\u2066أدوات الغاية: damit\u2069",
                    "title_es": "Conectores finales: damit",
                    "bracket_diagram": "HAUPTSATZ, damit + SUBJEKT + ... + VERB (ENDE)",
                    "tips_de": "'Damit' bedeutet 'damit/um...zu' - Ziel oder Zweck. Verb am Ende.",
                    "tips_en": "'Damit' expresses purpose - 'in order to'. Verb at the end.",
                    "tips_ar": "\u2066damit تعبر عن الغاية - 'لكي'. والفعل في النهاية.\u2069",
                    "tips_es": "'Damit' expresa finalidad - 'para que'. Verbo al final."
                },
                {
                    "title_de": "Temporale Konnektoren: während",
                    "title_en": "Temporal connectors: während",
                    "title_ar": "\u2066أدوات الزمان: während\u2069",
                    "title_es": "Conectores temporales: während",
                    "bracket_diagram": "HAUPTSATZ, während + SUBJEKT + ... + VERB (ENDE)",
                    "tips_de": "'Während' bedeutet 'während/indem' - zeitgleiche Handlung. Verb am Ende.",
                    "tips_en": "'Während' means 'while' - simultaneous action. Verb at the end.",
                    "tips_ar": "\u2066während تعني 'بينما/أثناء' - فعل متزامن. والفعل في النهاية.\u2069",
                    "tips_es": "'Während' significa 'mientras' - acción simultánea. Verbo al final."
                }
            ],
            "examples": [
                {"de": "Ich bleibe zu Hause, weil es regnet.", "en": "I stay at home because it is raining.", "ar": "\u2066أبقى في البيت لأن المطر ينزل.\u2069", "es": "Me quedo en casa porque llueve."},
                {"de": "Obwohl er müde ist, arbeitet er weiter.", "en": "Although he is tired, he keeps working.", "ar": "\u2066بالرغم من أنه متعب، يواصل العمل.\u2069", "es": "Aunque está cansado, sigue trabajando."},
                {"de": "Sie lernt fleißig, damit sie die Prüfung besteht.", "en": "She studies hard so that she passes the exam.", "ar": "\u2066تدرس بجد لكي تنجح في الامتحان.\u2069", "es": "Estudia mucho para aprobar el examen."},
                {"de": "Während ich koche, hört mein Mann Musik.", "en": "While I cook, my husband listens to music.", "ar": "\u2066بينما أطبخ، يستمع زوجي إلى الموسيقى.\u2069", "es": "Mientras cocino, mi marido escucha música."}
            ]
        }
    },
    21130: {  # V2 + inversion connectors
        "title_de": "Konnektoren II: trotzdem, deshalb, dennoch",
        "title_en": "Connectors II: trotzdem, deshalb, dennoch",
        "title_ar": "\u2066أدوات الربط II: trotzdem وdeshalb وdennoch\u2069",
        "title_es": "Conectores II: trotzdem, deshalb, dennoch",
        "content_json": {
            "sections": [
                {
                    "title_de": "Adversative Konnektoren: trotzdem, dennoch",
                    "title_en": "Adversative connectors: trotzdem, dennoch",
                    "title_ar": "\u2066أدوات التناقض: trotzdem وdennoch\u2069",
                    "title_es": "Conectores adversativos: trotzdem, dennoch",
                    "bracket_diagram": "HAUPTSATZ. Trotzdem/Dennoch + VERB + SUBJEKT + ...",
                    "tips_de": "Nach 'trotzdem/dennoch' folgt IMMER das Verb, DANN das Subjekt (Inversion!).",
                    "tips_en": "After 'trotzdem/dennoch' the VERB comes first, THEN the subject (inversion!).",
                    "tips_ar": "\u2066بعد trotzdem/dennoch يأتي الفعل أولاً، ثم الفاعل (القلب!).\u2069",
                    "tips_es": "Después de 'trotzdem/dennoch' el VERBO va primero, LUEGO el sujeto (¡inversión!)."
                },
                {
                    "title_de": "Kausale Konnektoren: deshalb, deswegen",
                    "title_en": "Causal connectors: deshalb, deswegen",
                    "title_ar": "\u2066أدوات السبب: deshalb وdeswegen\u2069",
                    "title_es": "Conectores causales: deshalb, deswegen",
                    "bracket_diagram": "HAUPTSATZ. Deshalb/Deswegen + VERB + SUBJEKT + ...",
                    "tips_de": "'Deshalb/deswegen' stehen am Satzanfang - dann Inversion: Verb vor Subjekt!",
                    "tips_en": "'Deshalb/deswegen' start the sentence - then inversion: verb before subject!",
                    "tips_ar": "\u2066deshalb/deswegen تأتي في بداية الجملة - ثم القلب: الفعل قبل الفاعل!\u2069",
                    "tips_es": "'Deshalb/deswegen' inician la oración - luego inversión: ¡verbo antes del sujeto!"
                },
                {
                    "title_de": "Der Unterschied",
                    "title_en": "The Difference",
                    "title_ar": "\u2066الفرق\u2069",
                    "title_es": "La diferencia",
                    "tips_de": "obwohl/weil/damit/während: Verb AM ENDE. trotzdem/deshalb: VERB an Position 2, Subjekt nach dem Verb.",
                    "tips_en": "obwohl/weil/damit/während: verb at END. trotzdem/deshalb: verb at position 2, subject after verb.",
                    "tips_ar": "\u2066obwohl/weil/damit/während: الفعل في النهاية. trotzdem/deshalb: الفعل في الموقع 2، الفاعل بعد الفعل.\u2069",
                    "tips_es": "obwohl/weil/damit/während: verbo al FINAL. trotzdem/deshalb: verbo en posición 2, sujeto después del verbo."
                }
            ],
            "examples": [
                {"de": "Er war müde, trotzdem arbeitete er weiter.", "en": "He was tired, nevertheless he kept working.", "ar": "\u2066كان متعباً، ومع ذلك واصل العمل.\u2069", "es": "Estaba cansado, sin embargo siguió trabajando."},
                {"de": "Es regnete stark, deshalb blieb ich zu Hause.", "en": "It was raining heavily, therefore I stayed at home.", "ar": "\u2066كانت تمطر بغزارة، لذلك بقيت في البيت.\u2069", "es": "Llovía mucho, por eso me quedé en casa."},
                {"de": "Sie hat wenig Zeit, dennoch hilft sie immer.", "en": "She has little time, nevertheless she always helps.", "ar": "\u2066لديها وقت قليل، ومع ذلك تساعد دائماً.\u2069", "es": "Tiene poco tiempo, sin embargo siempre ayuda."},
                {"de": "Die Preise sind hoch, deswegen kaufen wir weniger.", "en": "Prices are high, therefore we buy less.", "ar": "\u2066الأسعار مرتفعة، لذلك نشتري أقل.\u2069", "es": "Los precios son altos, por eso compramos menos."}
            ]
        }
    }
}

TEXT_LESSONS = {
    21131: {  # Reading: Media & society
        "title_de": "Medien und ihre Verantwortung",
        "title_en": "Media and Their Responsibility",
        "title_ar": "\u2066وسائل الإعلام ومسؤوليتها\u2069",
        "title_es": "Los medios y su responsabilidad",
        "content_json": {
            "sentences": [
                {"de": "Die Medien spielen eine wichtige Rolle in der Gesellschaft.", "en": "The media play an important role in society.", "ar": "\u2066تلعب وسائل الإعلام دوراً مهماً في المجتمع.\u2069", "es": "Los medios juegan un papel importante en la sociedad."},
                {"de": "Sie informieren die Bürger über wichtige Ereignisse.", "en": "They inform citizens about important events.", "ar": "\u2066تُعلم المواطنين عن الأحداث المهمة.\u2069", "es": "Informan a los ciudadanos sobre eventos importantes."},
                {"de": "Gute Journalisten prüfen ihre Quellen sorgfältig.", "en": "Good journalists check their sources carefully.", "ar": "\u2066يتحقق الصحفيون الجيدون من مصادرهم بعناية.\u2069", "es": "Los buenos periodistas verifican sus fuentes con cuidado."},
                {"de": "Fake News sind ein ernstes Problem.", "en": "Fake news is a serious problem.", "ar": "\u2066الأخبار الكاذبة مشكلة جدية.\u2069", "es": "Las noticias falsas son un problema serio."},
                {"de": "Die Meinungsfreiheit ist ein Grundrecht.", "en": "Freedom of speech is a basic right.", "ar": "\u2066حرية الرأي حق أساسي.\u2069", "es": "La libertad de expresión es un derecho fundamental."},
                {"de": "Trotzdem muss man Fakten von Meinungen unterscheiden.", "en": "Nevertheless, one must distinguish facts from opinions.", "ar": "\u2066ومع ذلك، يجب التمييز بين الحقائق والآراء.\u2069", "es": "Sin embargo, hay que distinguir hechos de opiniones."},
                {"de": "Verantwortungsvolle Berichterstattung ist wichtig für die Demokratie.", "en": "Responsible reporting is important for democracy.", "ar": "\u2066التغطية الإخبارية المسؤولة مهمة للديمقراطية.\u2069", "es": "La información responsable es importante para la democracia."}
            ]
        }
    },
    21132: {  # Listening-style: Political debate
        "title_de": "Eine politische Debatte",
        "title_en": "A Political Debate",
        "title_ar": "\u2066مناظرة سياسية\u2069",
        "title_es": "Un debate político",
        "content_json": {
            "sentences": [
                {"de": "Die Debatte war sehr kontrovers.", "en": "The debate was very controversial.", "ar": "\u2066كانت المناظرة مثيرة للجدل جداً.\u2069", "es": "El debate fue muy controvertido."},
                {"de": "Der erste Kandidat sprach über die Wirtschaft.", "en": "The first candidate talked about the economy.", "ar": "\u2066تحدث المرشح الأول عن الاقتصاد.\u2069", "es": "El primer candidato habló de la economía."},
                {"de": "Der zweite Kandidat kritisierte die Steuerpolitik.", "en": "The second candidate criticized tax policy.", "ar": "\u2066انتقد المرشح الثاني السياسة الضريبية.\u2069", "es": "El segundo candidato criticó la política fiscal."},
                {"de": "Die Zuhörer stellten viele Fragen.", "en": "The audience asked many questions.", "ar": "\u2066طرح الجمهور العديد من الأسئلة.\u2069", "es": "El público hizo muchas preguntas."},
                {"de": "Beide Kandidaten versprachen Verbesserungen.", "en": "Both candidates promised improvements.", "ar": "\u2066وعد كلا المرشحين بالتحسينات.\u2069", "es": "Ambos candidatos prometieron mejoras."},
                {"de": "Am Ende blieb die Frage offen.", "en": "In the end, the question remained open.", "ar": "\u2066في النهاية بقي السؤال مفتوحاً.\u2069", "es": "Al final, la pregunta quedó abierta."},
                {"de": "Die Wahl wird in zwei Wochen stattfinden.", "en": "The election will take place in two weeks.", "ar": "\u2066ستُجرى الانتخابات بعد أسبوعين.\u2069", "es": "Las elecciones se celebrarán en dos semanas."}
            ]
        }
    }
}

WRITING_LESSON = {
    21133: {
        "title_de": "Meinungen in der Gesellschaft",
        "title_en": "Opinions in Society",
        "title_ar": "\u2066الآراء في المجتمع\u2069",
        "title_es": "Opiniones en la sociedad",
        "content_json": {
            "prompt_de": "Schreiben Sie einen kurzen Text (ca. 80-100 Wörter) über ein soziales Problem in Ihrer Stadt oder Ihrem Land. Beschreiben Sie das Problem und schlagen Sie eine Lösung vor. Verwenden Sie mindestens zwei Konnektoren (obwohl, trotzdem, deshalb).",
            "prompt_en": "Write a short text (about 80-100 words) about a social problem in your city or country. Describe the problem and suggest a solution. Use at least two connectors (obwohl, trotzdem, deshalb).",
            "prompt_ar": "\u2066اكتب نصاً قصيراً (حوالي 80-100 كلمة) عن مشكلة اجتماعية في مدينتك أو بلدك. صِف المشكلة واقترح حلاً. استخدم أدوات ربط واحدة على الأقل (obwohl، trotzdem، deshalb).\u2069",
            "prompt_es": "Escribe un texto corto (aproximadamente 80-100 palabras) sobre un problema social en tu ciudad o país. Describe el problema y sugiere una solución. Usa al menos dos conectores (obwohl, trotzdem, deshalb).",
            "tips_de": "Denken Sie an: obwohl (Gegensatz), trotzdem (trotzdem weiter), deshalb (Grund-Folge).",
            "tips_en": "Think of: obwohl (contrast), trotzdem (nevertheless), deshalb (cause-effect).",
            "tips_ar": "\u2066فكر في: obwohl (تناقض)، trotzdem (ومع ذلك)، deshalb (سبب-نتيجة).\u2069",
            "tips_es": "Piensa en: obwohl (contraste), trotzdem (sin embargo), deshalb (causa-efecto)."
        }
    }
}

REVIEW_LESSON = {
    21134: {
        "title_de": "Wiederholung: Gesellschaft, Politik & Medien",
        "title_en": "Review: Society, Politics & Media",
        "title_ar": "\u2066مراجعة: المجتمع والسياسة ووسائل الإعلام\u2069",
        "title_es": "Repaso: Sociedad, política y medios",
        "content_json": {
            "prompt_de": "Wiederholung der Vokabeln und der Konnektoren aus dieser Einheit.",
            "prompt_en": "Review of vocabulary and connectors from this unit.",
            "prompt_ar": "\u2066مراجعة المفردات وأدوات الربط من هذه الوحدة.\u2069",
            "prompt_es": "Repaso del vocabulario y los conectores de esta unidad."
        }
    }
}

UNIT_TEST_LESSON = {
    21135: {
        "title_de": "Einheitstest: Gesellschaft, Politik & Medien",
        "title_en": "Unit Test: Society, Politics & Media",
        "title_ar": "\u2066اختبار الوحدة: المجتمع والسياسة ووسائل الإعلام\u2069",
        "title_es": "Prueba de unidad: Sociedad, política y medios",
        "content_json": {
            "prompt_de": "Testen Sie Ihr Wissen über Vokabeln, Konnektoren und gesellschaftliche Themen.",
            "prompt_en": "Test your knowledge of vocabulary, connectors, and social topics.",
            "prompt_ar": "\u2066اختبر معرفتك بالمفردات وأدوات الربط والمواضيع الاجتماعية.\u2069",
            "prompt_es": "Pon a prueba tu conocimiento de vocabulario, conectores y temas sociales."
        }
    }
}
