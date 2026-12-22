# Unit 29 (50025): Umwelt, Klima & Nachhaltigkeit - Hand-written content
# Grammar: Passiv Präsens (2 lessons)
# Texts: reading + listening | Writing | Review | Unit test

GRAMMAR_LESSONS = {
    21151: {  # Passiv Präsens I: formation
        "title_de": "Passiv Präsens I: Bildung",
        "title_en": "Present Passive I: Formation",
        "title_ar": "⁦المبني للمجهول في المضارع I: التكوين⁩",
        "title_es": "Pasiva en presente I: formación",
        "content_json": {
            "sections": [
                {
                    "title_de": "Passiv Präsens: werden + Partizip II",
                    "title_en": "Present passive: werden + past participle",
                    "title_ar": "⁦المبني للمجهول: werden + Partizip II⁩",
                    "title_es": "Pasiva en presente: werden + participio II",
                    "bracket_diagram": "SUBJEKT + wird/werden + PARTIZIP II (+ von + DATIV)",
                    "tips_de": "Im Passiv steht 'werden' an Position 2 und das Partizip II am Ende.",
                    "tips_en": "In passive, 'werden' goes to position 2 and the past participle to the end.",
                    "tips_ar": "⁦في المبني للمجهول يأتي werden في الموقع 2 والاسم المفعول في النهاية.⁩",
                    "tips_es": "En pasiva, 'werden' va en posición 2 y el participio II al final."
                },
                {
                    "title_de": "Konjugation von 'werden'",
                    "title_en": "Conjugation of 'werden'",
                    "title_ar": "⁦تصريف werden⁩",
                    "title_es": "Conjugación de 'werden'",
                    "conjugation_table": {
                        "headers": ["Person", "werden", "Beispiel"],
                        "rows": [
                            ["ich", "werde", "Ich werde gefragt."],
                            ["du", "wirst", "Du wirst gefragt."],
                            ["er/sie/es", "wird", "Er wird gefragt."],
                            ["wir", "werden", "Wir werden gefragt."],
                            ["ihr", "werdet", "Ihr werdet gefragt."],
                            ["sie/Sie", "werden", "Sie werden gefragt."]
                        ]
                    },
                    "tips_de": "Achtung: 'wird' (er) vs. 'werden' (wir/sie) - oft verwechselt!",
                    "tips_en": "Careful: 'wird' (he) vs. 'werden' (we/they) - often confused!",
                    "tips_ar": "⁦انتبه: wird (هو) مقابل werden (نحن/هم) - غالباً ما يُخلطان!⁩",
                    "tips_es": "¡Cuidado: 'wird' (él) vs. 'werden' (nosotros/ellos) - ¡a menudo confundidos!"
                },
                {
                    "title_de": "Aktiv → Passiv (Beispiel)",
                    "title_en": "Active → Passive (example)",
                    "title_ar": "⁦المبني للمعلوم → المبني للمجهول (مثال)⁩",
                    "title_es": "Activa → Pasiva (ejemplo)",
                    "tips_de": "Aktiv: Man produziert Plastik. → Passiv: Plastik wird produziert.",
                    "tips_en": "Active: People produce plastic. → Passive: Plastic is produced.",
                    "tips_ar": "⁦معلوم: الناس ينتجون البلاستيك. → مجهول: البلاستيك يُنتج.⁩",
                    "tips_es": "Activa: La gente produce plástico. → Pasiva: El plástico es producido."
                }
            ],
            "examples": [
                {"de": "Der Müll wird getrennt.", "en": "The waste is separated.", "ar": "⁦يتم فصل النفايات.⁩", "es": "Los residuos se separan."},
                {"de": "Das Plastik wird recycelt.", "en": "The plastic is recycled.", "ar": "⁦يتم تدوير البلاستيك.⁩", "es": "El plástico es reciclado."},
                {"de": "Strom wird aus Solarenergie erzeugt.", "en": "Electricity is generated from solar energy.", "ar": "⁦تُولَّد الكهرباء من الطاقة الشمسية.⁩", "es": "La electricidad se genera de energía solar."},
                {"de": "Die Umwelt wird durch Fabriken verschmutzt.", "en": "The environment is polluted by factories.", "ar": "⁦البيئة تُلوث من قبل المصانع.⁩", "es": "El medio ambiente es contaminado por fábricas."}
            ]
        }
    },
    21152: {  # Passiv Präsens II: usage + agents
        "title_de": "Passiv Präsens II: Gebrauch & Agent",
        "title_en": "Present Passive II: Usage & Agent",
        "title_ar": "⁦المبني للمجهول في المضارع II: الاستخدام والفاعل⁩",
        "title_es": "Pasiva en presente II: uso y agente",
        "content_json": {
            "sections": [
                {
                    "title_de": "Passiv mit 'von' + Dativ",
                    "title_en": "Passive with 'von' + dative",
                    "title_ar": "⁦المبني للمجهول مع von + Dativ⁩",
                    "title_es": "Pasiva con 'von' + dativo",
                    "bracket_diagram": "SUBJEKT + wird/werden + PARTIZIP II + von + AGENT (Dativ)",
                    "tips_de": "'Von' zeigt den Handelnden: Das Auto wird von ihm gefahren.",
                    "tips_en": "'Von' shows the doer: Das Auto wird von ihm gefahren.",
                    "tips_ar": "⁦von تُظهر الفاعل: Das Auto wird von ihm gefahren.⁩",
                    "tips_es": "'Von' muestra el agente: Das Auto wird von ihm gefahren."
                },
                {
                    "title_de": "Passiv ohne Nennung des Handelnden",
                    "title_en": "Passive without naming the doer",
                    "title_ar": "⁦المبني للمجهول بدون ذكر الفاعل⁩",
                    "title_es": "Pasiva sin mencionar al agente",
                    "tips_de": "Oft ist der Handelnde unwichtig oder unbekannt: Die Rechnung wird bezahlt.",
                    "tips_en": "Often the doer is unimportant or unknown: Die Rechnung wird bezahlt.",
                    "tips_ar": "⁦غالباً يكون الفاعل غير مهم أو مجهول: Die Rechnung wird bezahlt.⁩",
                    "tips_es": "A menudo el agente es irrelevante o desconocido: Die Rechnung wird bezahlt."
                },
                {
                    "title_de": "Passiv im Alltag: Regeln & Hinweise",
                    "title_en": "Passive in everyday life: rules & hints",
                    "title_ar": "⁦المبني للمجهول في الحياة اليومية: قواعد ونصائح⁩",
                    "title_es": "Pasiva en la vida cotidiana: reglas y consejos",
                    "tips_de": "Passiv wird oft in Anleitungen, Schildern und Nachrichten verwendet.",
                    "tips_en": "Passive is often used in instructions, signs, and news.",
                    "tips_ar": "⁦يُستخدم المبني للمجهول كثيراً في التعليمات واللافتات والأخبار.⁩",
                    "tips_es": "La pasiva se usa a menudo en instrucciones, señales y noticias."
                }
            ],
            "examples": [
                {"de": "Die Ware wird vom Kunden bestellt.", "en": "The goods are ordered by the customer.", "ar": "⁦تُطلب البضاعة من قبل العميل.⁩", "es": "La mercancía es pedida por el cliente."},
                {"de": "Die Rechnung wird von der Firma bezahlt.", "en": "The bill is paid by the company.", "ar": "⁦تُدفع الفاتورة من قبل الشركة.⁩", "es": "La factura es pagada por la empresa."},
                {"de": "Der Vertrag wird von beiden Seiten unterschrieben.", "en": "The contract is signed by both sides.", "ar": "⁦يُوقع العقد من قبل الطرفين.⁩", "es": "El contrato es firmado por ambas partes."},
                {"de": "Der Abfall wird getrennt entsorgt.", "en": "The waste is disposed of separately.", "ar": "⁦تُتخلص النفايات على حدة.⁩", "es": "Los residuos se eliminan por separado."}
            ]
        }
    }
}

TEXT_LESSONS = {
    21153: {  # Reading: Environment & climate
        "title_de": "Klimawandel und was wir tun können",
        "title_en": "Climate Change and What We Can Do",
        "title_ar": "⁦تغير المناخ وما يمكننا فعله⁩",
        "title_es": "Cambio climático y qué podemos hacer",
        "content_json": {
            "sentences": [
                {"de": "Der Klimawandel ist das größte Problem unserer Zeit.", "en": "Climate change is the biggest problem of our time.", "ar": "⁦تغير المناخ أكبر مشكلة في عصرنا.⁩", "es": "El cambio climático es el mayor problema de nuestro tiempo."},
                {"de": "CO2 wird vor allem durch Autos, Fabriken und Heizung produziert.", "en": "CO2 is produced mainly by cars, factories and heating.", "ar": "⁦يُنتج CO2 أساساً من السيارات والمصانع والتدفئة.⁩", "es": "El CO2 lo producen sobre todo coches, fábricas y calefacción."},
                {"de": "Erneuerbare Energien werden immer wichtiger.", "en": "Renewable energies are becoming increasingly important.", "ar": "⁦الطاقات المتجددة تزداد أهمية.⁩", "es": "Las energías renovables son cada vez más importantes."},
                {"de": "Der Müll wird in Deutschland getrennt.", "en": "Waste is separated in Germany.", "ar": "⁦يُفصل النفايات في ألمانيا.⁩", "es": "Los residuos se separan en Alemania."},
                {"de": "Plastik wird oft nicht richtig entsorgt.", "en": "Plastic is often not disposed of correctly.", "ar": "⁦غالباً لا يُتخلص من البلاستيك بشكل صحيح.⁩", "es": "El plástico a menudo no se desecha correctamente."},
                {"de": "Jeder kann etwas für die Umwelt tun.", "en": "Everyone can do something for the environment.", "ar": "⁦يمكن لكل شخص أن يفعل شيئاً للبيئة.⁩", "es": "Cada uno puede hacer algo por el medio ambiente."},
                {"de": "Kleine Maßnahmen machen einen großen Unterschied.", "en": "Small measures make a big difference.", "ar": "⁦الإجراءات الصغيرة تصنع فرقاً كبيراً.⁩", "es": "Las medidas pequeñas marcan una gran diferencia."}
            ]
        }
    },
    21154: {  # Listening-style: News about environment
        "title_de": "Umweltnews",
        "title_en": "Environmental News",
        "title_ar": "⁦أخبار البيئة⁩",
        "title_es": "Noticias ambientales",
        "content_json": {
            "sentences": [
                {"de": "Die Regierung hat ein neues Klimagesetz beschlossen.", "en": "The government has passed a new climate law.", "ar": "⁦أقرت الحكومة قانون مناخ جديد.⁩", "es": "El gobierno ha aprobado una nueva ley climática."},
                {"de": "Der CO2-Ausstoß soll bis 2030 um 55 Prozent sinken.", "en": "CO2 emissions should fall by 55 percent by 2030.", "ar": "⁦يجب أن تنخفض انبعاثات CO2 بنسبة 55% بحلول 2030.⁩", "es": "Las emisiones de CO2 deben bajar un 55% antes de 2030."},
                {"de": "Viele Fabriken werden auf erneuerbare Energien umgestellt.", "en": "Many factories are being switched to renewable energies.", "ar": "⁦تُحوَّل مصانع كثيرة إلى الطاقات المتجددة.⁩", "es": "Muchas fábricas se están cambiando a energías renovables."},
                {"de": "Der Wald wird vor Bränden geschützt.", "en": "The forest is protected from fires.", "ar": "⁦تُحمي الغابة من الحرائق.⁩", "es": "El bosque se protege de incendios."},
                {"de": "Neue Windparks werden an der Küste gebaut.", "en": "New wind farms are being built on the coast.", "ar": "⁦تُبنى مزارع رياح جديدة على الساحل.⁩", "es": "Se construyen nuevos parques eólicos en la costa."},
                {"de": "Die Bürger werden über das neue Gesetz informiert.", "en": "Citizens are informed about the new law.", "ar": "⁦يُعلم المواطنون بالقانون الجديد.⁩", "es": "Los ciudadanos son informados sobre la nueva ley."},
                {"de": "Die Maßnahme gilt ab nächstem Jahr.", "en": "The measure applies from next year.", "ar": "⁦يسري الإجراء اعتباراً من العام القادم.⁩", "es": "La medida entra en vigor el año que viene."}
            ]
        }
    }
}

WRITING_LESSON = {
    21155: {
        "title_de": "Umwelt und Passiv",
        "title_en": "Environment and Passive",
        "title_ar": "⁦البيئة والمبني للمجهول⁩",
        "title_es": "Medio ambiente y pasiva",
        "content_json": {
            "prompt_de": "Schreiben Sie einen kurzen Text (ca. 80-100 Wörter) über Umweltschutz. Beschreiben Sie, was in Ihrer Stadt oder Ihrem Land für die Umwelt getan wird. Verwenden Sie mindestens drei Passiv-Formen (wird/werden + Partizip II).",
            "prompt_en": "Write a short text (about 80-100 words) about environmental protection. Describe what is being done for the environment in your city or country. Use at least three passive forms (wird/werden + participle II).",
            "prompt_ar": "⁦اكتب نصاً قصيراً (حوالي 80-100 كلمة) عن حماية البيئة. صِف ما يُفعل من أجل البيئة في مدينتك أو بلدك. استخدم ثلاث صيغ مبني للمجهول على الأقل (wird/werden + Partizip II).⁩",
            "prompt_es": "Escribe un texto corto (aproximadamente 80-100 palabras) sobre la protección ambiental. Describe lo que se hace por el medio ambiente en tu ciudad o país. Usa al menos tres formas pasivas (wird/werden + participio II).",
            "tips_de": "Denken Sie an: wird/werden + Partizip II (z.B. wird produziert, werden geschützt).",
            "tips_en": "Think of: wird/werden + participle II (e.g. wird produziert, werden geschützt).",
            "tips_ar": "⁦فكر في: wird/werden + Partizip II (مثال: wird produziert، werden geschützt).⁩",
            "tips_es": "Piensa en: wird/werden + participio II (p. ej. wird produziert, werden geschützt)."
        }
    }
}

REVIEW_LESSON = {
    21156: {
        "title_de": "Wiederholung: Umwelt, Klima & Passiv",
        "title_en": "Review: Environment, Climate & Passive",
        "title_ar": "⁦مراجعة: البيئة والمناخ والمبني للمجهول⁩",
        "title_es": "Repaso: Medio ambiente, clima y pasiva",
        "content_json": {
            "prompt_de": "Wiederholung der Vokabeln und der Passiv-Formen aus dieser Einheit.",
            "prompt_en": "Review of vocabulary and passive forms from this unit.",
            "prompt_ar": "⁦مراجعة المفردات وصيغ المبني للمجهول من هذه الوحدة.⁩",
            "prompt_es": "Repaso del vocabulario y las formas pasivas de esta unidad."
        }
    }
}

UNIT_TEST_LESSON = {
    21157: {
        "title_de": "Einheitstest: Umwelt, Klima & Passiv",
        "title_en": "Unit Test: Environment, Climate & Passive",
        "title_ar": "⁦اختبار الوحدة: البيئة والمناخ والمبني للمجهول⁩",
        "title_es": "Prueba de unidad: Medio ambiente, clima y pasiva",
        "content_json": {
            "prompt_de": "Testen Sie Ihr Wissen über Vokabeln, Passiv-Formen und Umweltthemen.",
            "prompt_en": "Test your knowledge of vocabulary, passive forms, and environmental topics.",
            "prompt_ar": "⁦اختبر معرفتك بالمفردات وصيغ المبني للمجهول والمواضيع البيئية.⁩",
            "prompt_es": "Pon a prueba tu conocimiento de vocabulario, formas pasivas y temas ambientales."
        }
    }
}
