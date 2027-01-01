"""Batch 1 B2 depth expansion for Units 35 & 36.

Adds to each unit (without breaking existing IDs):
- 1 additional vocabulary lesson (`Wortschatz 3`, 10 words + 10 learn cards + 20 ex)
- 1 additional grammar lesson (`Grammatik 2`, 5 ex)
- 1 reading lesson (`Lesetext`, B1/B2 `content_json` schema + 4 comprehension ex)
- 1 writing lesson (`Schreiben`, Goethe B2 prompt + localized tips)
"""

from __future__ import annotations

from typing import Any

# Keyed by unit_id (50031 = U35, 50032 = U36)
B2_BATCH1_EXTRAS: dict[int, dict[str, Any]] = {
    50031: {
        "extra_vocab_lessons": [
            {
                "id": 22106,
                "title_de": "Wortschatz 3: Geldpolitik & Globalisierung",
                "title_en": "Vocabulary 3: Monetary Policy & Globalization",
                "words": [
                    ("die Geldpolitik", "die", "noun", "monetary policy", "السياسة النقدية", "la política monetaria", "Die Geldpolitik beeinflusst Kredite und Sparguthaben direkt.", "Monetary policy directly affects loans and savings.", "تؤثر السياسة النقدية مباشرة في القروض والمدخرات.", "La política monetaria influye en préstamos y ahorros.", "Geldpolitik"),
                    ("die Lieferkette", "die", "noun", "supply chain", "سلسلة التوريد", "la cadena de suministro", "Stabile Lieferketten sind für die Industrie unverzichtbar.", "Stable supply chains are indispensable for industry.", "سلاسل التوريد المستقرة ضرورية للصناعة.", "Las cadenas de suministro estables son clave.", "Lieferketten"),
                    ("der Binnenmarkt", "der", "noun", "single / domestic market", "السوق الداخلية", "el mercado interior", "Der europäische Binnenmarkt erleichtert den freien Handel.", "The European single market facilitates free trade.", "يسهّل السوق الأوروبي المشترك التجارة الحرة.", "El mercado interior facilita el libre comercio.", "Binnenmarkt"),
                    ("die Kaufkraft", "die", "noun", "purchasing power", "القوة الشرائية", "el poder adquisitivo", "Steigende Löhne stärken die Kaufkraft der Haushalte.", "Rising wages strengthen households' purchasing power.", "تعزز الأجور المرتفعة القوة الشرائية للأسر.", "Los salarios más altos refuerzan el poder adquisitivo.", "Kaufkraft"),
                    ("der Rohstoff", "der", "noun", "raw material", "المادة الخام", "la materia prima", "Viele Produkte hängen von importierten Rohstoffen ab.", "Many products depend on imported raw materials.", "تعتمد منتجات كثيرة على المواد الخام المستوردة.", "Muchos productos dependen de materias primas.", "Rohstoffen"),
                    ("die Rezession", "die", "noun", "recession", "الركود الاقتصادي", "la recesión", "Ökonomen warnen vor einer möglichen Rezession im Winter.", "Economists warn of a possible recession in winter.", "يحذر الاقتصاديون من ركود محتمل في الشتاء.", "Los economistas advierten de una recesión.", "Rezession"),
                    ("die Steuerlast", "die", "noun", "tax burden", "العبء الضريبي", "la carga fiscal", "Eine Reform soll die Steuerlast für Familien senken.", "A reform aims to lower the tax burden for families.", "يهدف الإصلاح إلى خفض العبء الضريبي للأسر.", "Una reforma busca bajar la carga fiscal.", "Steuerlast"),
                    ("diversifizieren", None, "verb", "to diversify", "ينوّع", "diversificar", "Unternehmen sollten ihre Märkte frühzeitig diversifizieren.", "Companies should diversify their markets early on.", "ينبغي على الشركات تنويع أسواقها مبكراً.", "Las empresas deben diversificar sus mercados.", "diversifizieren"),
                    ("ausgleichen", None, "verb", "to balance / offset", "يوازن / يعوّض", "compensar", "Starke Exporte können schwächere Binnenumsätze ausgleichen.", "Strong exports can offset weaker domestic sales.", "يمكن للصادرات القوية تعويض المبيعات المحلية.", "Las exportaciones compensan bajas ventas locales.", "ausgleichen"),
                    ("rentabel", None, "adjective", "profitable / viable", "مربح / مجدٍ", "rentable", "Das neue Werk arbeitet bereits im zweiten Jahr rentabel.", "The new plant is already operating profitably in its second year.", "يعمل المصنع الجديد بربحية منذ عامه الثاني.", "La planta ya es rentable en su segundo año.", "rentabel"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22107,
                "title_de": "Grammatik 2: Konjunktiv I in Wirtschaftsberichten",
                "title_en": "Grammar 2: Indirect Speech in Economic Reports",
                "summary_en": "Use Konjunktiv I ('sei', 'habe', 'werde', 'steige') when summarizing analyst statements or news reports neutrally.",
                "summary_ar": "استخدم صيغة Konjunktiv I عند تلخيص تقارير المحللين والأخبار الاقتصادية بحياد.",
                "summary_es": "Usa el Konjunktiv I para resumir informes económicos de forma neutra.",
                "exercises": [
                    ("Der Bericht schreibt, die Inflation ___ leicht gesunken.", "sei", ["sei", "ist", "wäre", "hat"], "Choose Konjunktiv I of 'sein'.", "اختر Konjunktiv I للفعل sein.", "Elige Konjunktiv I de 'sein'.", "Der Bericht schreibt, die Inflation sei leicht gesunken."),
                    ("Die Bank erklärt, sie ___ die Zinsen unverändert.", "lasse", ["lasse", "lässt", "ließ", "ließe"], "Choose Konjunktiv I of 'lassen'.", "اختر Konjunktiv I للفعل lassen.", "Elige Konjunktiv I de 'lassen'.", "Die Bank erklärt, sie lasse die Zinsen unverändert."),
                    ("Der Chef betont, das Unternehmen ___ expandieren.", "wolle", ["wolle", "will", "wollte", "werde"], "Choose Konjunktiv I of 'wollen'.", "اختر Konjunktiv I للفعل wollen.", "Elige Konjunktiv I de 'wollen'.", "Der Chef betont, das Unternehmen wolle expandieren."),
                    ("Laut Prognose ___ die Nachfrage im Sommer steigen.", "werde", ["werde", "wird", "wurde", "würde"], "Choose Konjunktiv I of 'werden'.", "اختر Konjunktiv I للفعل werden.", "Elige Konjunktiv I de 'werden'.", "Laut Prognose werde die Nachfrage im Sommer steigen."),
                    ("Analysten meinen, die Firma ___ gute Reserven.", "habe", ["habe", "hat", "hätte", "sei"], "Choose Konjunktiv I of 'haben'.", "اختر Konjunktiv I للفعل haben.", "Elige Konjunktiv I de 'haben'.", "Analysten meinen, die Firma habe gute Reserven."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22108,
            "title_de": "Lesetext: Wie Unternehmen auf Inflation reagieren",
            "title_en": "Reading: How Companies Respond to Inflation",
            "content_json": {
                "title_de": "Lesetext: Wie Unternehmen auf Inflation reagieren",
                "title_en": "Reading: How Companies Respond to Inflation",
                "title_ar": "⁦نص قراءة: كيف تتعامل الشركات مع التضخّم⁩",
                "title_es": "Lectura: Cómo reaccionan las empresas ante la inflación",
                "sentences": [
                    {
                        "de": "Steigende Energiepreise und teurere Rohstoffe stellen viele Betriebe vor große Herausforderungen.",
                        "en": "Rising energy prices and more expensive raw materials pose major challenges for many businesses.",
                        "ar": "⁦تطرح أسعار الطاقة المرتفعة والمواد الخام الأغلى تحديات كبيرة أمام شركات كثيرة.⁩",
                        "es": "El aumento de la energía y las materias primas supone grandes retos para muchas empresas.",
                    },
                    {
                        "de": "Um die Wettbewerbsfähigkeit zu erhalten, investieren manche Firmen gezielt in effizientere Prozesse.",
                        "en": "To maintain competitiveness, some firms invest specifically in more efficient processes.",
                        "ar": "⁦للحفاظ على القدرة التنافسية تستثمر بعض الشركات بشكل موجه في عمليات أكثر كفاءة.⁩",
                        "es": "Para mantener la competitividad, algunas empresas invierten en procesos más eficientes.",
                    },
                    {
                        "de": "Andere diversifizieren ihre Lieferketten, damit ein einzelner Ausfall nicht den gesamten Betrieb stoppt.",
                        "en": "Others diversify their supply chains so that a single disruption does not halt the entire operation.",
                        "ar": "⁦وتنوّع شركات أخرى سلاسل التوريد حتى لا يوقف عطل واحد كامل العمل.⁩",
                        "es": "Otras diversifican sus cadenas de suministro para evitar que un fallo detenga todo.",
                    },
                    {
                        "de": "Experten betonen, dass langfristige Planung meist wirksamer ist als kurzfristige Preiserhöhungen.",
                        "en": "Experts emphasize that long-term planning is usually more effective than short-term price hikes.",
                        "ar": "⁦يؤكد الخبراء أن التخطيط طويل الأمد غالباً أكثر فعالية من رفع الأسعار السريع.⁩",
                        "es": "Los expertos destacan que planificar a largo plazo suele ser más eficaz.",
                    },
                ],
            },
            "exercises": [
                ("Warum investieren Firmen laut Text in effizientere Prozesse?", "Um ihre Wettbewerbsfähigkeit zu erhalten.", ["Um ihre Wettbewerbsfähigkeit zu erhalten.", "Um alle Lieferketten zu schließen.", "Um die Steuern sofort zu erhöhen.", "Um keine Mitarbeiter mehr zu brauchen."], "Die Wettbewerbsfähigkeit steht im zweiten Satz.", "القدرة التنافسية مذكورة في الجملة الثانية.", "La competitividad aparece en la segunda frase.", "Um ihre Wettbewerbsfähigkeit zu erhalten."),
                ("Was verhindert eine diversifizierte Lieferkette?", "Dass ein einzelner Ausfall alles stoppt.", ["Dass ein einzelner Ausfall alles stoppt.", "Dass Produkte exportiert werden.", "Dass Energiepreise sinken.", "Dass Gewinne entstehen."], "Schau auf den dritten Satz im Text.", "انظر إلى الجملة الثالثة في النص.", "Mira la tercera frase del texto.", "Dass ein einzelner Ausfall alles stoppt."),
                ("Was ist laut Experten meist wirksamer als schnelle Preiserhöhungen?", "Langfristige Planung.", ["Langfristige Planung.", "Höhere Verschuldung.", "Weniger Forschung.", "Streichung aller Investitionen."], "Lies den letzten Satz sorgfältig.", "اقرأ الجملة الأخيرة بعناية.", "Lee la última frase con atención.", "Langfristige Planung."),
                ("Welche zwei Kostenfaktoren nennt der erste Satz?", "Energiepreise und Rohstoffe.", ["Energiepreise und Rohstoffe.", "Mieten und Werbung.", "Zinsen und Steuern.", "Urlaub und Fortbildung."], "Sieh dir den ersten Satz an.", "راجع الجملة الأولى.", "Revisa la primera frase.", "Energiepreise und Rohstoffe."),
            ],
        },
        "writing_lesson": {
            "id": 22109,
            "title_de": "Schreiben: Stellungnahme zur Preisentwicklung",
            "title_en": "Writing: Statement on Price Trends",
            "content_json": {
                "prompt_de": "Verfassen Sie eine sachliche Stellungnahme (ca. 150 Wörter) zum Thema 'Steigende Lebenshaltungskosten'. Nennen Sie Ursachen, Folgen für Haushalte und einen konkreten Lösungsvorschlag.",
                "prompt_en": "Write an objective position statement (approx. 150 words) on 'Rising Cost of Living'. Mention causes, effects on households, and one concrete proposal.",
                "prompt_ar": "⁦اكتب بيان رأي موضوعي (حوالي 150 كلمة) حول موضوع ارتفاع تكاليف المعيشة: الأسباب، الآثار على الأسر، ومقترح حل عملي.⁩",
                "prompt_es": "Redacta una postura objetiva (aprox. 150 palabras) sobre el aumento del coste de vida: causas, efectos y una propuesta concreta.",
                "tips_de": "Nutzen Sie Passiv ('Es wird erwartet, dass …') sowie Konnektoren wie 'einerseits … andererseits', 'zudem' und 'zusammenfassend'.",
                "tips_en": "Use passive voice ('Es wird erwartet, dass …') and connectors such as 'einerseits … andererseits', 'zudem', and 'zusammenfassend'.",
                "tips_ar": "⁦استخدم المبني للمجهول وروابط مثل einerseits ... andererseits و zudem و zusammenfassend.⁩",
                "tips_es": "Usa la voz pasiva y conectores como 'einerseits … andererseits', 'zudem' y 'zusammenfassend'.",
            },
        },
    },
    50032: {
        "extra_vocab_lessons": [
            {
                "id": 22206,
                "title_de": "Wortschatz 3: Methodik & Wissenschaftssprache",
                "title_en": "Vocabulary 3: Methodology & Academic Language",
                "words": [
                    ("die Auswertung", "die", "noun", "evaluation / analysis", "التحليل / التقييم", "el análisis", "Die Auswertung der Befragung dauerte mehrere Wochen.", "The analysis of the survey took several weeks.", "استغرق تحليل الاستبيان عدة أسابيع.", "El análisis de la encuesta duró varias semanas.", "Auswertung"),
                    ("die Genauigkeit", "die", "noun", "accuracy / precision", "الدقة", "la precisión", "Hohe Genauigkeit ist bei medizinischen Messungen entscheidend.", "High accuracy is crucial in medical measurements.", "الدقة العالية ضرورية في القياسات الطبية.", "La alta precisión es clave en medicina.", "Genauigkeit"),
                    ("die Theorie", "die", "noun", "theory", "النظرية", "la teoría", "Eine gute Theorie erklärt bekannte Beobachtungen logisch.", "A good theory logically explains known observations.", "تفسّر النظرية الجيدة الملاحظات المعروفة منطقياً.", "Una buena teoría explica observaciones.", "Theorie"),
                    ("der Zusammenhang", "der", "noun", "connection / correlation", "العلاقة / الارتباط", "la relación", "Die Studie untersucht den Zusammenhang zwischen Schlaf und Fokus.", "The study examines the link between sleep and focus.", "تبحث الدراسة العلاقة بين النوم والتركيز.", "El estudio analiza la relación entre sueño y atención.", "Zusammenhang"),
                    ("die Langzeitstudie", "die", "noun", "long-term study", "دراسة طويلة الأمد", "el estudio a largo plazo", "Erst eine Langzeitstudie zeigt dauerhafte Effekte sicher.", "Only a long-term study reliably shows lasting effects.", "تُظهر الدراسة طويلة الأمد الآثار الدائمة بوضوح.", "Solo un estudio largo muestra efectos duraderos.", "Langzeitstudie"),
                    ("der Befund", "der", "noun", "finding / result", "النتيجة / الكشف", "el hallazgo", "Der neueste Befund bestätigt frühere Laborergebnisse.", "The latest finding confirms earlier lab results.", "تؤكد النتيجة الأحدث نتائج المختبر السابقة.", "El hallazgo confirma resultados previos.", "Befund"),
                    ("nachweisen", None, "verb", "to demonstrate / prove", "يثبت / يبرهن", "comprobar", "Forscher konnten den Effekt zweifelsfrei nachweisen.", "Researchers proved the effect beyond doubt.", "أثبت الباحثون الأثر بما لا يدع مجالاً للشك.", "Los investigadores comprobaron el efecto.", "nachweisen"),
                    ("überprüfen", None, "verb", "to verify / test", "يتحقق من", "verificar", "Unabhängige Teams müssen jedes Ergebnis erneut überprüfen.", "Independent teams must verify every result again.", "يجب أن تتحقق فرق مستقلة من كل نتيجة مجدداً.", "Equipos independientes deben verificar los datos.", "überprüfen"),
                    ("abweichen", None, "verb", "to deviate", "ينحرف / يختلف", "desviarse", "Die Messwerte weichen kaum vom Durchschnitt ab.", "The measured values hardly deviate from the average.", "تختلف القيم المقاسة قليلاً فقط عن المتوسط.", "Los valores apenas se desvían de la media.", "weichen"),
                    ("objektiv", None, "adjective", "objective", "موضوعي", "objetivo", "Wissenschaftliche Texte sollen stets sachlich und objektiv bleiben.", "Academic texts should always remain factual and objective.", "ينبغي للنصوص العلمية أن تبقى موضوعية دائماً.", "Los textos científicos deben ser objetivos.", "objektiv"),
                ],
            }
        ],
        "extra_grammar_lessons": [
            {
                "id": 22207,
                "title_de": "Grammatik 2: Erweiterte Partizipialattribute",
                "title_en": "Grammar 2: Extended Participial Attributes",
                "summary_en": "In academic German, distinguish active present participles ('wachsend') from passive past participles ('veröffentlicht') before nouns.",
                "summary_ar": "في الألمانية الأكاديمية ميّز بين اسم الفاعل (النشط) واسم المفعول (المبني للمجهول) قبل الأسماء.",
                "summary_es": "En alemán académico distingue el participio presente activo del participio pasado pasivo.",
                "exercises": [
                    ("Die im Labor ___ Probe liefert klare Daten.", "untersuchte", ["untersuchte", "untersuchende", "untersuchen", "untersuchten"], "Passive past participle (the sample that was examined).", "اسم مفعول (العينة التي فُحصت).", "Participio pasado pasivo.", "Die im Labor untersuchte Probe liefert klare Daten."),
                    ("Ein weltweit ___ Forschungsinstitut veröffentlicht den Bericht.", "führendes", ["führendes", "geführtes", "führen", "führende"], "Active present participle (a leading institute).", "اسم فاعل (معهد رائد).", "Participio presente activo.", "Ein weltweit führendes Forschungsinstitut veröffentlicht den Bericht."),
                    ("Die genau ___ Methode spart viel Zeit.", "beschriebene", ["beschriebene", "beschreibende", "beschreiben", "beschrieben"], "Passive past participle (the method described).", "اسم مفعول (الطريقة الموصوفة).", "Participio pasado pasivo.", "Die genau beschriebene Methode spart viel Zeit."),
                    ("Die schnell ___ Technologie verändert den Alltag.", "wachsende", ["wachsende", "gewachsene", "wachsen", "wachsender"], "Active present participle (rapidly growing technology).", "اسم فاعل (التقنية سريعة النمو).", "Participio presente activo.", "Die schnell wachsende Technologie verändert den Alltag."),
                    ("Das von Fachleuten ___ Modell ist zuverlässig.", "geprüfte", ["geprüfte", "prüfende", "prüfen", "geprüften"], "Passive past participle (tested by experts).", "اسم مفعول (النموذج المختبَر).", "Participio pasado pasivo.", "Das von Fachleuten geprüfte Modell ist zuverlässig."),
                ],
            }
        ],
        "text_lesson": {
            "id": 22208,
            "title_de": "Lesetext: Warum offene Wissenschaft wichtig ist",
            "title_en": "Reading: Why Open Science Matters",
            "content_json": {
                "title_de": "Lesetext: Warum offene Wissenschaft wichtig ist",
                "title_en": "Reading: Why Open Science Matters",
                "title_ar": "⁦نص قراءة: لماذا يُعدّ العلم المفتوح مهماً⁩",
                "title_es": "Lectura: Por qué importa la ciencia abierta",
                "sentences": [
                    {
                        "de": "Immer mehr Universitäten veröffentlichen ihre Forschungsdaten frei im Internet.",
                        "en": "More and more universities publish their research data freely on the internet.",
                        "ar": "⁦تنشر جامعات أكثر فأكثر بيانات أبحاثها بحرية على الإنترنت.⁩",
                        "es": "Cada vez más universidades publican sus datos de investigación en abierto.",
                    },
                    {
                        "de": "Durch diesen offenen Zugang können andere Teams Ergebnisse schneller überprüfen und weiterentwickeln.",
                        "en": "Through this open access, other teams can verify and further develop results more quickly.",
                        "ar": "⁦بفضل هذا الوصول المفتوح تستطيع فرق أخرى التحقق من النتائج وتطويرها بسرعة أكبر.⁩",
                        "es": "Con este acceso abierto, otros equipos verifican y mejoran resultados más rápido.",
                    },
                    {
                        "de": "Gleichzeitig verhindert Transparenz, dass teure Studien unnötig doppelt durchgeführt werden.",
                        "en": "At the same time, transparency prevents expensive studies from being unnecessarily duplicated.",
                        "ar": "⁦وفي الوقت نفسه تمنع الشفافية تكرار الدراسات المكلفة دون داعٍ.⁩",
                        "es": "Al mismo tiempo, la transparencia evita duplicar estudios costosos.",
                    },
                    {
                        "de": "Dennoch bleibt die sorgfältige Prüfung durch Fachleute eine unverzichtbare Grundlage für Qualität.",
                        "en": "Nevertheless, careful peer review by experts remains an indispensable basis for quality.",
                        "ar": "⁦مع ذلك تبقى المراجعة الدقيقة من المختصين أساساً لا غنى عنه للجودة.⁩",
                        "es": "Sin embargo, la revisión por expertos sigue siendo clave para la calidad.",
                    },
                ],
            },
            "exercises": [
                ("Was ermöglicht der offene Zugang zu Forschungsdaten?", "Ergebnisse schneller prüfen und weiterentwickeln.", ["Ergebnisse schneller prüfen und weiterentwickeln.", "Studien geheim halten.", "Labore schließen.", "Daten löschen."], "Sieh dir den zweiten Satz an.", "انظر إلى الجملة الثانية.", "Mira la segunda frase.", "Ergebnisse schneller prüfen und weiterentwickeln."),
                ("Was verhindert Transparenz laut drittem Satz?", "Unnötige doppelte Studien.", ["Unnötige doppelte Studien.", "Neue Theorien.", "Internationale Kooperation.", "Schnelle Veröffentlichungen."], "Lies den dritten Satz.", "اقرأ الجملة الثالثة.", "Lee la tercera frase.", "Unnötige doppelte Studien."),
                ("Was bleibt laut letztem Satz unverzichtbar?", "Die Prüfung durch Fachleute.", ["Die Prüfung durch Fachleute.", "Hohe Gebühren.", "Kurze Zusammenfassungen.", "Weniger Daten."], "Sieh dir den letzten Satz an.", "راجع الجملة الأخيرة.", "Revisa la última frase.", "Die Prüfung durch Fachleute."),
                ("Wo veröffentlichen viele Universitäten ihre Daten?", "Frei im Internet.", ["Frei im Internet.", "Nur auf Papier.", "Nur im Radio.", "Gar nicht."], "Lies den ersten Satz.", "اقرأ الجملة الأولى.", "Lee la primera frase.", "Frei im Internet."),
            ],
        },
        "writing_lesson": {
            "id": 22209,
            "title_de": "Schreiben: Diskussion über KI in der Forschung",
            "title_en": "Writing: Essay on AI in Research",
            "content_json": {
                "prompt_de": "Schreiben Sie einen kurzen Forumsbeitrag (ca. 150 Wörter) zur Frage: 'Sollte künstliche Intelligenz wissenschaftliche Studien auswerten dürfen?' Wägen Sie Chancen und Risiken ab.",
                "prompt_en": "Write a short forum post (approx. 150 words) on: 'Should AI be allowed to evaluate scientific studies?' Weigh the opportunities and risks.",
                "prompt_ar": "⁦اكتب مشاركة قصيرة (حوالي 150 كلمة) حول سؤال: هل ينبغي السماح للذكاء الاصطناعي بتحليل الدراسات العلمية؟ وازن بين الفرص والمخاطر.⁩",
                "prompt_es": "Escribe una entrada de foro (aprox. 150 palabras) sobre si la IA debe analizar estudios científicos. Sopesa riesgos y ventajas.",
                "tips_de": "Verwenden Sie Redemittel wie 'Ein Vorteil besteht darin, dass …', 'Auf der anderen Seite birgt dies das Risiko …' und 'Abschließend lässt sich festhalten …'.",
                "tips_en": "Use phrases like 'Ein Vorteil besteht darin, dass …', 'Auf der anderen Seite birgt dies das Risiko …', and 'Abschließend lässt sich festhalten …'.",
                "tips_ar": "⁦استخدم تعبيرات أكاديمية مثل Ein Vorteil besteht darin, dass ... و Abschließend lässt sich festhalten ...⁩",
                "tips_es": "Usa expresiones formales para contrastar ventajas, riesgos y concluir.",
            },
        },
    },
}
