"""Batch 2 B2 depth expansion for Units 37, 38 & 39.

Adds to each unit (without breaking existing IDs):
- `Wortschatz 3` (10 curated B2 words + 10 learn cards + 20 exercises)
- `Grammatik 2` (5 exercises + localized summary)
- `Lesetext` (localized B2 reading text + 4 comprehension exercises)
- `Schreiben` (Goethe B2 writing prompt + localized tips)
"""

from __future__ import annotations

from typing import Any

# Keyed by unit_id (50033 = U37, 50034 = U38, 50035 = U39)
B2_BATCH2_EXTRAS: dict[int, dict[str, Any]] = {
    50033: {
        "extra_vocab_lessons": [
            {
                "id": 22306,
                "title_de": "Wortschatz 3: Medien, Bürger & Ehrenamt",
                "title_en": "Vocabulary 3: Civic Life & Volunteering",
                "words": [
                    ("das Ehrenamt", "das", "noun", "voluntary office / volunteering", "العمل التطوعي", "el voluntariado", "Viele Menschen übernehmen ein Ehrenamt in ihrem Stadtteil.", "Many people take on a volunteer role in their district.", "يتولى كثير من الناس دوراً تطوعياً في حيهم.", "Muchas personas hacen voluntariado en su barrio.", "Ehrenamt"),
                    ("die Initiative", "die", "noun", "initiative", "المبادرة", "la iniciativa", "Eine lokale Initiative sammelt Ideen für mehr Grünflächen.", "A local initiative collects ideas for more green spaces.", "تجمع مبادرة محلية أفكاراً لزيادة المساحات الخضراء.", "Una iniciativa local busca más zonas verdes.", "Initiative"),
                    ("die Mehrheit", "die", "noun", "majority", "الأغلبية", "la mayoría", "Eine klare Mehrheit stimmte für den neuen Vorschlag.", "A clear majority voted in favor of the new proposal.", "صوتت أغلبية واضحة لصالح المقترح الجديد.", "Una clara mayoría votó a favor de la propuesta.", "Mehrheit"),
                    ("die Minderheit", "die", "noun", "minority", "الأقلية", "la minoría", "Auch die Interessen einer Minderheit verdienen Schutz.", "The interests of a minority also deserve protection.", "مصالح الأقلية تستحق الحماية أيضاً.", "Los intereses de la minoría merecen protección.", "Minderheit"),
                    ("die Petition", "die", "noun", "petition", "العريضة", "la petición", "Tausende Bürger unterzeichneten die Online-Petition.", "Thousands of citizens signed the online petition.", "وقّع آلاف المواطنين على العريضة الإلكترونية.", "Miles de ciudadanos firmaron la petición.", "Petition"),
                    ("die Transparenz", "die", "noun", "transparency", "الشفافية", "la transparencia", "Politische Transparenz stärkt das Vertrauen der Bevölkerung.", "Political transparency strengthens public trust.", "تعزز الشفافية السياسية ثقة السكان.", "La transparencia política refuerza la confianza.", "Transparenz"),
                    ("die Meinungsfreiheit", "die", "noun", "freedom of speech", "حرية التعبير", "la libertad de expresión", "Die Meinungsfreiheit zählt zu den wichtigsten Grundrechten.", "Freedom of speech is one of the most important fundamental rights.", "تُعد حرية التعبير من أهم الحقوق الأساسية.", "La libertad de expresión es un derecho clave.", "Meinungsfreiheit"),
                    ("unterzeichnen", None, "verb", "to sign (officially)", "يوقّع رسمياً", "firmar", "Die Parteien unterzeichnen morgen das gemeinsame Abkommen.", "The parties will sign the joint agreement tomorrow.", "توقّع الأحزاب غداً الاتفاقية المشتركة.", "Los partidos firman mañana el acuerdo.", "unterzeichnen"),
                    ("einberufen", None, "verb", "to convene", "يدعو إلى اجتماع", "convocar", "Der Präsident hat eine Sondersitzung einberufen.", "The president convened a special session.", "دعا الرئيس إلى جلسة استثنائية.", "El presidente convocó una sesión especial.", "einberufen"),
                    ("partizipativ", None, "adjective", "participatory", "تشاركي", "participativo", "Die Stadt setzt stärker auf partizipative Projekte.", "The city relies more strongly on participatory projects.", "تعتمد المدينة بشكل أكبر على المشاريع التشاركية.", "La ciudad apuesta por proyectos participativos.", "partizipative"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22307,
                "title_de": "Grammatik 2: Indefinitpronomen & Negation",
                "title_en": "Grammar 2: Indefinite Pronouns & Negation",
                "summary_en": "In political debates, use precise indefinite pronouns ('niemand', 'kaum jemand', 'alle', 'einige', 'keinerlei') to generalize accurately.",
                "summary_ar": "استخدم ضمائر النكرة بدقة في النقاشات السياسية مثل niemand و kaum jemand و keinerlei.",
                "summary_es": "En debates políticos usa pronombres indefinidos precisos como 'niemand', 'einige' y 'keinerlei'.",
                "exercises": [
                    ("In der Debatte hatte ___ eine einfache Lösung parat.", "niemand", ["niemand", "nichts", "keinerlei", "alle"], "Choose the pronoun for 'no one'.", "اختر الضمير بمعنى لا أحد.", "Elige el pronombre para 'nadie'.", "In der Debatte hatte niemand eine einfache Lösung parat."),
                    ("Es gibt ___ Grund, die Verhandlung abzubrechen.", "keinerlei", ["keinerlei", "niemand", "einige", "alle"], "Choose the emphatic negation 'no ... whatsoever'.", "اختر أداة النفي القاطعة.", "Elige la negación enfática.", "Es gibt keinerlei Grund, die Verhandlung abzubrechen."),
                    ("___ Bürger engagieren sich regelmäßig ehrenamtlich.", "Viele", ["Viele", "Nichts", "Keinerlei", "Manches"], "Choose the plural quantifier for countable nouns.", "اختر محدّد الجمع للاسم المعدود.", "Elige el cuantificador plural.", "Viele Bürger engagieren sich regelmäßig ehrenamtlich."),
                    ("Kaum ___ zweifelt an der Bedeutung der Bildung.", "jemand", ["jemand", "etwas", "nichts", "alle"], "Complete 'kaum ___' meaning 'hardly anyone'.", "أكمل التعبير kaum ___ بمعنى قلّما أحد.", "Completa 'kaum ___' ('casi nadie').", "Kaum jemand zweifelt an der Bedeutung der Bildung."),
                    ("Am Ende stimmten ___ Mitglieder für den Kompromiss.", "sämtliche", ["sämtliche", "niemand", "nichts", "keinerlei"], "Choose the formal synonym for 'all' before a plural noun.", "اختر المرادف الرسمي لكلمة جميع.", "Elige el sinónimo formal de 'todos'.", "Am Ende stimmten sämtliche Mitglieder für den Kompromiss."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22308,
            "title_de": "Lesetext: Warum Ehrenamt den Zusammenhalt stärkt",
            "title_en": "Reading: Why Volunteering Strengthens Cohesion",
            "content_json": {
                "title_de": "Lesetext: Warum Ehrenamt den Zusammenhalt stärkt",
                "title_en": "Reading: Why Volunteering Strengthens Cohesion",
                "title_ar": "⁦نص قراءة: لماذا يعزز العمل التطوعي التماسك الاجتماعي⁩",
                "title_es": "Lectura: Por qué el voluntariado fortalece la cohesión",
                "sentences": [
                    {
                        "de": "Millionen Menschen in Deutschland engagieren sich freiwillig in Vereinen, Schulen oder sozialen Projekten.",
                        "en": "Millions of people in Germany volunteer in clubs, schools, or social projects.",
                        "ar": "⁦يتطوع ملايين الأشخاص في ألمانيا في الجمعيات والمدارس والمشاريع الاجتماعية.⁩",
                        "es": "Millones de personas en Alemania hacen voluntariado en clubes y proyectos.",
                    },
                    {
                        "de": "Durch dieses Ehrenamt begegnen sich Generationen und Kulturen auf Augenhöhe.",
                        "en": "Through this volunteering, generations and cultures meet as equals.",
                        "ar": "⁦بفضل هذا العمل التطوعي تلتقي الأجيال والثقافات على قدم المساواة.⁩",
                        "es": "Gracias al voluntariado, distintas generaciones se encuentran en igualdad.",
                    },
                    {
                        "de": "So werden Vorurteile abgebaut und das gegenseitige Vertrauen in der Nachbarschaft wächst.",
                        "en": "Thus prejudices are reduced and mutual trust in the neighborhood grows.",
                        "ar": "⁦وبذلك تتلاشى الأحكام المسبقة ويزداد الترابط والثقة المتبادلة في الحي.⁩",
                        "es": "Así se reducen prejuicios y crece la confianza vecinal.",
                    },
                    {
                        "de": "Städte, die solche Initiativen unterstützen, profitieren langfristig von stabileren Gemeinschaften.",
                        "en": "Cities that support such initiatives benefit long-term from more stable communities.",
                        "ar": "⁦تستفيد المدن التي تدعم هذه المبادرات على المدى الطويل من مجتمعات أكثر استقراراً.⁩",
                        "es": "Las ciudades que apoyan estas iniciativas ganan comunidades estables.",
                    },
                ],
            },
            "exercises": [
                ("Wo engagieren sich viele Menschen freiwillig?", "In Vereinen, Schulen und sozialen Projekten.", ["In Vereinen, Schulen und sozialen Projekten.", "Nur im Ausland.", "Nur in großen Banken.", "Gar nicht."], "Sieh dir den ersten Satz an.", "انظر إلى الجملة الأولى.", "Mira la primera frase.", "In Vereinen, Schulen und sozialen Projekten."),
                ("Was passiert laut Text durch die Begegnung im Ehrenamt?", "Vorurteile werden abgebaut.", ["Vorurteile werden abgebaut.", "Die Steuern steigen.", "Die Wahlbeteiligung sinkt.", "Weniger Menschen sprechen."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Vorurteile werden abgebaut."),
                ("Wie treffen sich Generationen und Kulturen?", "Auf Augenhöhe.", ["Auf Augenhöhe.", "Nur online.", "Mit großem Abstand.", "Ohne Gespräch."], "Lies den zweiten Satz.", "اقرأ الجملة الثانية.", "Lee la segunda frase.", "Auf Augenhöhe."),
                ("Wovon profitieren Städte langfristig?", "Von stabileren Gemeinschaften.", ["Von stabileren Gemeinschaften.", "Von höheren Preisen.", "Von mehr Verkehr.", "Von weniger Vereinen."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Von stabileren Gemeinschaften."),
            ],
        },
        "writing_lesson": {
            "id": 22309,
            "title_de": "Schreiben: Bürgerbeteiligung in Ihrer Stadt",
            "title_en": "Writing: Civic Participation in Your City",
            "content_json": {
                "prompt_de": "Schreiben Sie einen Beitrag (ca. 150 Wörter) über Bürgerbeteiligung. Erklären Sie, wie Bürger Entscheidungen vor Ort mitgestalten können und warum das wichtig ist.",
                "prompt_en": "Write a post (approx. 150 words) on civic participation. Explain how citizens can shape local decisions and why this matters.",
                "prompt_ar": "⁦اكتب مشاركة (حوالي 150 كلمة) حول المشاركة المدنية وكيف يساهم المواطنون في القرارات المحلية.⁩",
                "prompt_es": "Escribe una entrada (aprox. 150 palabras) sobre participación ciudadana y su importancia local.",
                "tips_de": "Verwenden Sie Nomen-Verb-Verbindungen wie 'einen Beitrag leisten', 'Stellung nehmen' und 'in Betracht ziehen'.",
                "tips_en": "Use noun-verb expressions such as 'einen Beitrag leisten', 'Stellung nehmen', and 'in Betracht ziehen'.",
                "tips_ar": "⁦استخدم تعبيرات الاسم والفعل مثل einen Beitrag leisten و Stellung nehmen.⁩",
                "tips_es": "Usa expresiones nominales como 'einen Beitrag leisten' y 'Stellung nehmen'.",
            },
        },
    },
    50034: {
        "extra_vocab_lessons": [
            {
                "id": 22406,
                "title_de": "Wortschatz 3: Mobilität, Stadt & Nachhaltigkeit",
                "title_en": "Vocabulary 3: Mobility, Cities & Sustainability",
                "words": [
                    ("der Nahverkehr", "der", "noun", "public transit", "النقل العام المحلي", "el transporte público", "Ein attraktiver Nahverkehr entlastet überfüllte Straßen.", "Attractive public transit relieves congested roads.", "يخفف النقل العام الجذاب الضغط عن الطرق المزدحمة.", "Un buen transporte público alivia el tráfico.", "Nahverkehr"),
                    ("die Fernwärme", "die", "noun", "district heating", "التدفئة المركزية للمدينة", "la calefacción urbana", "Immer mehr Neubauten nutzen klimafreundliche Fernwärme.", "More and more new buildings use climate-friendly district heating.", "تستخدم مبانٍ جديدة أكثر فأكثر التدفئة المركزية الصديقة للمناخ.", "Más edificios nuevos usan calefacción urbana.", "Fernwärme"),
                    ("der Verbrauch", "der", "noun", "consumption", "الاستهلاك", "el consumo", "Der Verbrauch von Strom lässt sich durch Dämmung senken.", "Electricity consumption can be lowered through insulation.", "يمكن خفض استهلاك الكهرباء عبر العزل الحراري.", "El consumo baja mediante buen aislamiento.", "Verbrauch"),
                    ("die Grünfläche", "die", "noun", "green space", "المساحة الخضراء", "la zona verde", "Zusätzliche Grünflächen kühlen dichte Innenstädte im Sommer.", "Additional green spaces cool dense inner cities in summer.", "تبرّد المساحات الخضراء الإضافية مراكز المدن صيفاً.", "Las zonas verdes enfrían los centros urbanos.", "Grünflächen"),
                    ("die Emission", "die", "noun", "emission", "الانبعاث", "la emisión", "Strenge Grenzwerte reduzieren schädliche Emissionen im Verkehr.", "Strict limits reduce harmful transport emissions.", "تخفض الحدود الصارمة الانبعاثات الضارة في النقل.", "Los límites reducen emisiones del transporte.", "Emissionen"),
                    ("die Speicherung", "die", "noun", "storage (energy)", "تخزين الطاقة", "el almacenamiento", "Die Speicherung von Solarstrom bleibt eine technische Aufgabe.", "Storing solar power remains a technical task.", "يبقى تخزين الطاقة الشمسية مهمة تقنية.", "Almacenar energía solar sigue siendo un reto.", "Speicherung"),
                    ("dämmen", None, "verb", "to insulate", "يعزل حرارياً", "aislar", "Wer sein Haus gut dämmt, spart deutlich Heizkosten.", "Whoever insulates their house well saves noticeably on heating.", "من يعزل منزله جيداً يوفر كثيراً في التدفئة.", "Aislar bien la casa ahorra calefacción.", "dämmt"),
                    ("sanieren", None, "verb", "to renovate / retrofit", "يرمّم / يحدّث", "rehabilitar", "Viele alte Gebäude müssen energetisch saniert werden.", "Many old buildings need energy-efficiency renovations.", "تحتاج مبانٍ قديمة كثيرة إلى ترميم طاقي.", "Muchos edificios antiguos requieren rehabilitación.", "saniert"),
                    ("reduzieren", None, "verb", "to reduce", "يقلّص / يخفض", "reducir", "Durch Carsharing lässt sich der Platzbedarf stark reduzieren.", "Carsharing can greatly reduce space requirements.", "يمكن عبر مشاركة السيارات تقليص المساحة المطلوبة كثيراً.", "Compartir coche reduce el espacio necesario.", "reduzieren"),
                    ("klimafreundlich", None, "adjective", "climate-friendly", "صديق للمناخ", "ecológico / climático", "Die Bahn gilt als besonders klimafreundliches Verkehrsmittel.", "Rail is considered a particularly climate-friendly mode of transport.", "يُعد القطار وسيلة نقل صديقة للمناخ بشكل خاص.", "El tren es un transporte muy ecológico.", "klimafreundliches"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22407,
                "title_de": "Grammatik 2: Modalpartikeln & Konsekutive Sätze",
                "title_en": "Grammar 2: Consecutive Clauses & Nuance",
                "summary_en": "Link climate causes and consequences precisely using 'sodass', 'infolgedessen', 'folglich', and 'demzufolge'.",
                "summary_ar": "اربط أسباب المناخ بنتائجها بدقة باستخدام روابط مثل sodass و folglich و infolgedessen.",
                "summary_es": "Conecta causas y consecuencias climáticas con 'sodass', 'folglich' e 'infolgedessen'.",
                "exercises": [
                    ("Es regnete kaum, ___ die Ernte geringer ausfiel.", "sodass", ["sodass", "obwohl", "damit", "falls"], "Choose the subordinating connector for consequence.", "اختر الرابط التابع للنتيجة.", "Elige el conector subordinante de consecuencia.", "Es regnete kaum, sodass die Ernte geringer ausfiel."),
                    ("Die Preise fielen stark; ___ stieg die Nachfrage.", "folglich", ["folglich", "obwohl", "während", "damit"], "Choose the formal adverb meaning 'consequently'.", "اختر الظرف الرسمي بمعنى وبالتالي.", "Elige el adverbio formal 'por consiguiente'.", "Die Preise fielen stark; folglich stieg die Nachfrage."),
                    ("Der Filter wurde modernisiert, ___ weniger Schadstoffe austreten.", "sodass", ["sodass", "weil", "obwohl", "trotzdem"], "Link technical action to its resulting effect.", "اربط الإجراء التقني بنتيجته.", "Conecta la acción con su resultado.", "Der Filter wurde modernisiert, sodass weniger Schadstoffe austreten."),
                    ("Die Stadt baute Radwege aus; ___ fahren mehr Menschen Rad.", "infolgedessen", ["infolgedessen", "trotzdem", "obwohl", "falls"], "Choose the formal consecutive adverb.", "اختر رابط النتيجة الرسمي.", "Elige el adverbio consecutivo formal.", "Die Stadt baute Radwege aus; infolgedessen fahren mehr Menschen Rad."),
                    ("Die Wärmedämmung spart so viel Energie, ___ sich die Kosten lohnen.", "dass", ["dass", "obwohl", "damit", "weil"], "Complete 'so ..., ___ ...'.", "أكمل صيغة النتيجة so ... dass.", "Completa 'so ..., ___ ...'.", "Die Wärmedämmung spart so viel Energie, dass sich die Kosten lohnen."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22408,
            "title_de": "Lesetext: Die grüne Stadt der Zukunft",
            "title_en": "Reading: The Green City of the Future",
            "content_json": {
                "title_de": "Lesetext: Die grüne Stadt der Zukunft",
                "title_en": "Reading: The Green City of the Future",
                "title_ar": "⁦نص قراءة: المدينة الخضراء في المستقبل⁩",
                "title_es": "Lectura: La ciudad verde del futuro",
                "sentences": [
                    {
                        "de": "Immer mehr Städte planen Viertel mit kurzen Wegen, Parks und gut ausgebautem Nahverkehr.",
                        "en": "More and more cities are planning districts with short distances, parks, and well-developed public transit.",
                        "ar": "⁦تخطط مدن أكثر فأكثر لأحياء بمسافات قصيرة وحدائق ونقل عام متطور.⁩",
                        "es": "Más ciudades diseñan barrios con parques y buen transporte público.",
                    },
                    {
                        "de": "Dächer mit Solarmodulen und begrünte Fassaden verbessern das Mikroklima spürbar.",
                        "en": "Roofs with solar panels and green facades noticeably improve the microclimate.",
                        "ar": "⁦تحسّن الأسطح المزودة بألواح شمسية والواجهات الخضراء المناخ المحلي بشكل ملحوظ.⁩",
                        "es": "Los tejados solares y fachadas verdes mejoran el microclima.",
                    },
                    {
                        "de": "Dadurch sinkt nicht nur der Energieverbrauch, sondern auch der Straßenlärm nimmt ab.",
                        "en": "As a result, not only does energy consumption fall, but street noise also decreases.",
                        "ar": "⁦وبذلك لا ينخفض استهلاك الطاقة فحسب، بل يتراجع ضجيج الشوارع أيضاً.⁩",
                        "es": "Así baja tanto el consumo energético como el ruido urbano.",
                    },
                    {
                        "de": "Die Lebensqualität steigt für alle Bewohnerinnen und Bewohner nachhaltig.",
                        "en": "Quality of life rises sustainably for all residents.",
                        "ar": "⁦ترتفع جودة الحياة بشكل مستدام لجميع السكان.⁩",
                        "es": "La calidad de vida sube de forma sostenible para todos.",
                    },
                ],
            },
            "exercises": [
                ("Was verbessert das Mikroklima in der Stadt?", "Solarmodule und begrünte Fassaden.", ["Solarmodule und begrünte Fassaden.", "Mehr Parkplätze.", "Längere Autofahrten.", "Weniger Bäume."], "Lies den zweiten Satz.", "اقرأ الجملة الثانية.", "Lee la segunda frase.", "Solarmodule und begrünte Fassaden."),
                ("Was sinkt laut drittem Satz neben dem Energieverbrauch?", "Der Straßenlärm.", ["Der Straßenlärm.", "Die Lebensqualität.", "Die Zahl der Parks.", "Der Nahverkehr."], "Sieh dir den dritten Satz an.", "انظر إلى الجملة الثالثة.", "Mira la tercera frase.", "Der Straßenlärm."),
                ("Was planen viele moderne Städte?", "Viertel mit kurzen Wegen und Parks.", ["Viertel mit kurzen Wegen und Parks.", "Größere Fabriken im Zentrum.", "Weniger Radwege.", "Teurere Tickets."], "Sieh dir den ersten Satz an.", "انظر إلى الجملة الأولى.", "Mira la primera frase.", "Viertel mit kurzen Wegen und Parks."),
                ("Was steigt nachhaltig für alle Bewohner?", "Die Lebensqualität.", ["Die Lebensqualität.", "Der Lärm.", "Der Abfall.", "Der Verbrauch."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Die Lebensqualität."),
            ],
        },
        "writing_lesson": {
            "id": 22409,
            "title_de": "Schreiben: Klimaschutz im Alltag",
            "title_en": "Writing: Everyday Climate Action",
            "content_json": {
                "prompt_de": "Schreiben Sie eine Stellungnahme (ca. 150 Wörter): Wie wirksam sind persönliche Entscheidungen beim Klimaschutz im Vergleich zu staatlichen Gesetzen?",
                "prompt_en": "Write a statement (approx. 150 words): How effective are personal choices in climate protection compared to government laws?",
                "prompt_ar": "⁦اكتب رأياً (حوالي 150 كلمة): ما مدى فعالية القرارات الفردية في حماية المناخ مقارنة بالقوانين الحكومية؟⁩",
                "prompt_es": "Redacta una postura (aprox. 150 palabras) comparando hábitos personales y leyes climáticas.",
                "tips_de": "Nutzen Sie zweiteilige Konnektoren: 'sowohl … als auch', 'nicht nur … sondern auch', 'je … desto'.",
                "tips_en": "Use paired connectors: 'sowohl … als auch', 'nicht nur … sondern auch', 'je … desto'.",
                "tips_ar": "⁦استخدم الروابط المزدوجة مثل sowohl ... als auch و je ... desto.⁩",
                "tips_es": "Usa conectores dobles como 'sowohl … als auch' y 'je … desto'.",
            },
        },
    },
    50035: {
        "extra_vocab_lessons": [
            {
                "id": 22506,
                "title_de": "Wortschatz 3: Verträge, Haftung & Fairness",
                "title_en": "Vocabulary 3: Contracts, Liability & Fairness",
                "words": [
                    ("die Haftung", "die", "noun", "liability", "المسؤولية القانونية", "la responsabilidad", "Die Haftung für grobe Fehler lässt sich nicht ausschließen.", "Liability for gross errors cannot be excluded.", "لا يمكن استبعاد المسؤولية عن الأخطاء الجسيمة.", "La responsabilidad por fallos graves no se excluye.", "Haftung"),
                    ("der Anspruch", "der", "noun", "claim / entitlement", "الحق / المطالبة", "el derecho / reclamación", "Bei Verspätungen haben Reisende Anspruch auf Entschädigung.", "In case of delays, travelers are entitled to compensation.", "يحق للمسافرين عند التأخير الحصول على تعويض.", "En caso de retraso existe derecho a indemnización.", "Anspruch"),
                    ("die Entschädigung", "die", "noun", "compensation", "التعويض", "la indemnización", "Die Airline zahlte rasch eine angemessene Entschädigung.", "The airline quickly paid appropriate compensation.", "دفعت شركة الطيران بسرعة تعويضاً مناسباً.", "La aerolínea pagó una indemnización adecuada.", "Entschädigung"),
                    ("das Widerrufsrecht", "das", "noun", "right of withdrawal", "حق الإلغاء / التراجع", "el derecho de desistimiento", "Beim Online-Kauf gilt ein gesetzliches Widerrufsrecht.", "A statutory right of withdrawal applies to online purchases.", "يسري حق التراجع القانوني على الشراء عبر الإنترنت.", "En compras en línea existe derecho de desistimiento.", "Widerrufsrecht"),
                    ("der Nachweis", "der", "noun", "proof / documentation", "الإثبات / المستند", "el comprobante", "Bitte heben Sie den Nachweis der Zahlung sicher auf.", "Please keep the proof of payment safely.", "يرجى الاحتفاظ بإثبات الدفع بأمان.", "Guarde bien el comprobante de pago.", "Nachweis"),
                    ("die Einigung", "die", "noun", "agreement / settlement", "التسوية / الاتفاق", "el acuerdo", "Nach langen Gesprächen fanden beide Seiten eine faire Einigung.", "After long talks both sides found a fair settlement.", "توصل الطرفان بعد محادثات طويلة إلى تسوية عادلة.", "Ambas partes alcanzaron un acuerdo justo.", "Einigung"),
                    ("einfordern", None, "verb", "to claim / demand", "يطالب بحقه", "reclamar", "Verbraucher dürfen ihre gesetzlichen Rechte selbstbewusst einfordern.", "Consumers may confidently claim their statutory rights.", "يحق للمستهلكين المطالبة بحقوقهم القانونية بثقة.", "Los consumidores pueden reclamar sus derechos.", "einfordern"),
                    ("einhalten", None, "verb", "to comply with / observe", "يلتزم بـ", "cumplir", "Alle Beteiligten müssen die vereinbarte Frist einhalten.", "All parties must observe the agreed deadline.", "يجب على جميع الأطراف الالتزام بالمهلة المتفق عليها.", "Todas las partes deben cumplir el plazo.", "einhalten"),
                    ("unwirksam", None, "adjective", "invalid / void", "باطل قانونياً", "inválido / nulo", "Überraschende Klauseln im Kleingedruckten sind oft unwirksam.", "Surprising clauses in fine print are often invalid.", "غالباً ما تكون البنود المفاجئة في النص الصغير باطلة.", "Las cláusulas abusivas suelen ser nulas.", "unwirksam"),
                    ("angemessen", None, "adjective", "appropriate / reasonable", "مناسب / عادل", "razonable", "Das Gericht legte eine angemessene Frist für die Reparatur fest.", "The court set a reasonable deadline for the repair.", "حددت المحكمة مهلة عادلة للإصلاح.", "El tribunal fijó un plazo razonable.", "angemessene"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22507,
                "title_de": "Grammatik 2: Genitiv-Präpositionen im Recht",
                "title_en": "Grammar 2: Genitive Prepositions in Law",
                "summary_en": "Master formal B2 prepositions taking the genitive: 'aufgrund', 'innerhalb', 'außerhalb', 'infolge', and 'trotz'.",
                "summary_ar": "أتقن حروف الجر الرسمية التي تأتي مع Genitiv مثل aufgrund و innerhalb و infolge.",
                "summary_es": "Domina preposiciones formales con genitivo: 'aufgrund', 'innerhalb', 'außerhalb' e 'infolge'.",
                "exercises": [
                    ("___ der Frist muss die Beschwerde eingegangen sein.", "Innerhalb", ["Innerhalb", "Weil", "Obwohl", "Trotzdem"], "Choose 'within' taking genitive.", "اختر حرف الجر بمعنى خلال.", "Elige 'dentro de' con genitivo.", "Innerhalb der Frist muss die Beschwerde eingegangen sein."),
                    ("___ neuer Gesetze verbessert sich der Verbraucherschutz.", "Aufgrund", ["Aufgrund", "Obwohl", "Während", "Damit"], "Choose 'due to / because of' taking genitive.", "اختر حرف الجر بمعنى بسبب.", "Elige 'debido a' con genitivo.", "Aufgrund neuer Gesetze verbessert sich der Verbraucherschutz."),
                    ("___ der Öffnungszeiten erreichen Sie uns per E-Mail.", "Außerhalb", ["Außerhalb", "Innerhalb", "Weil", "Sodass"], "Choose 'outside of'.", "اختر حرف الجر بمعنى خارج.", "Elige 'fuera de'.", "Außerhalb der Öffnungszeiten erreichen Sie uns per E-Mail."),
                    ("___ eines Fehlers wurde der Vertrag korrigiert.", "Infolge", ["Infolge", "Obwohl", "Damit", "Trotzdem"], "Choose 'as a result of'.", "اختر حرف الجر بمعنى نتيجة لـ.", "Elige 'a consecuencia de'.", "Infolge eines Fehlers wurde der Vertrag korrigiert."),
                    ("___ guter Beweise wurde der Streit schnell gelöst.", "Mithilfe", ["Mithilfe", "Obwohl", "Weil", "Ohne"], "Choose 'with the help of'.", "اختر حرف الجر بمعنى بمساعدة.", "Elige 'con ayuda de'.", "Mithilfe guter Beweise wurde der Streit schnell gelöst."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22508,
            "title_de": "Lesetext: Verbraucherrechte beim Online-Einkauf",
            "title_en": "Reading: Consumer Rights in Online Shopping",
            "content_json": {
                "title_de": "Lesetext: Verbraucherrechte beim Online-Einkauf",
                "title_en": "Reading: Consumer Rights in Online Shopping",
                "title_ar": "⁦نص قراءة: حقوق المستهلك عند الشراء عبر الإنترنت⁩",
                "title_es": "Lectura: Derechos del consumidor en compras online",
                "sentences": [
                    {
                        "de": "Wer im Internet bestellt, ist durch klare europäische Regeln gut geschützt.",
                        "en": "Anyone ordering online is well protected by clear European rules.",
                        "ar": "⁦كل من يطلب عبر الإنترنت محمي جيداً بقواعد أوروبية واضحة.⁩",
                        "es": "Quien compra por internet está protegido por normas europeas claras.",
                    },
                    {
                        "de": "In der Regel können Kundinnen und Kunden ihre Bestellung innerhalb von vierzehn Tagen widerrufen.",
                        "en": "As a rule, customers can cancel their order within fourteen days.",
                        "ar": "⁦يمكن للعملاء عادةً التراجع عن طلبهم خلال أربعة عشر يوماً.⁩",
                        "es": "Por lo general se puede cancelar el pedido en catorce días.",
                    },
                    {
                        "de": "Ist ein geliefertes Produkt defekt, besteht zudem ein Anspruch auf Reparatur oder Ersatz.",
                        "en": "If a delivered product is defective, there is also a right to repair or replacement.",
                        "ar": "⁦إذا كان المنتج المستلَم تالفاً، فهناك حق في الإصلاح أو الاستبدال.⁩",
                        "es": "Si el producto llega defectuoso, hay derecho a reparación o reemplazo.",
                    },
                    {
                        "de": "Wichtig ist, Belege und E-Mails als Nachweis sorgfältig aufzubewahren.",
                        "en": "It is important to keep receipts and emails carefully as proof.",
                        "ar": "⁦من المهم الاحتفاظ بالإيصالات والرسائل بعناية كإثبات.⁩",
                        "es": "Es importante guardar recibos y correos como comprobante.",
                    },
                ],
            },
            "exercises": [
                ("Wie lange gilt das übliche Widerrufsrecht online?", "Vierzehn Tage.", ["Vierzehn Tage.", "Einen Tag.", "Zwei Monate.", "Gar nicht."], "Sieh dir den zweiten Satz an.", "انظر إلى الجملة الثانية.", "Mira la segunda frase.", "Vierzehn Tage."),
                ("Was gilt, wenn ein Produkt defekt ankommt?", "Anspruch auf Reparatur oder Ersatz.", ["Anspruch auf Reparatur oder Ersatz.", "Keine Rückmeldung.", "Zusätzliche Strafe.", "Verlust der Garantie."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Anspruch auf Reparatur oder Ersatz."),
                ("Was sollte man als Nachweis aufbewahren?", "Belege und E-Mails.", ["Belege und E-Mails.", "Nur die Verpackung.", "Alte Zeitungen.", "Nichts."], "Lies den letzten Satz.", "اقرأ الجملة الأخيرة.", "Lee la última frase.", "Belege und E-Mails."),
                ("Durch welche Regeln sind Online-Käufer geschützt?", "Durch klare europäische Regeln.", ["Durch klare europäische Regeln.", "Nur durch Werbung.", "Nur durch Zufall.", "Gar nicht."], "Sieh dir den ersten Satz an.", "انظر إلى الجملة الأولى.", "Mira la primera frase.", "Durch klare europäische Regeln."),
            ],
        },
        "writing_lesson": {
            "id": 22509,
            "title_de": "Schreiben: Formelle Beschwerde an einen Online-Shop",
            "title_en": "Writing: Formal Complaint to an Online Shop",
            "content_json": {
                "prompt_de": "Schreiben Sie eine formelle E-Mail (ca. 150 Wörter) an einen Online-Shop: Ein bestelltes Gerät kam beschädigt an. Schildern Sie den Fall sachlich, nennen Sie eine angemessene Frist und fordern Sie Ersatz oder Rückerstattung.",
                "prompt_en": "Write a formal email (approx. 150 words) to an online shop: an ordered device arrived damaged. Describe the case objectively, set a reasonable deadline, and request replacement or refund.",
                "prompt_ar": "⁦اكتب رسالة رسمية (حوالي 150 كلمة) إلى متجر إلكتروني حول جهاز وصل تالفاً مع تحديد مهلة وطلب استبدال أو استرداد.⁩",
                "prompt_es": "Escribe un correo formal (aprox. 150 palabras) reclamando un aparato dañado y fijando un plazo.",
                "tips_de": "Verwenden Sie Genitiv-Präpositionen wie 'aufgrund des Schadens', 'innerhalb von 14 Tagen' und 'gemäß meinem Anspruch'.",
                "tips_en": "Use genitive prepositions like 'aufgrund des Schadens', 'innerhalb von 14 Tagen', and 'gemäß meinem Anspruch'.",
                "tips_ar": "⁦استخدم حروف الجر الرسمية مثل aufgrund و innerhalb von و gemäß.⁩",
                "tips_es": "Usa preposiciones formales con genitivo como 'aufgrund', 'innerhalb' y 'gemäß'.",
            },
        },
    },
}
