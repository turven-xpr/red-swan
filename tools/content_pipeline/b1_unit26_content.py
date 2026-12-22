# Unit 26 - Education, University & Training - Hand-written content
# Grammar: Adjektivdeklination (4 lessons)
# Texts: reading + listening
# Writing: essay prompt

GRAMMAR_LESSONS = {
    21116: {  # Nominative & Accusative after articles
        "title_de": "Adjektivdeklination I: Nominativ & Akkusativ mit Artikel",
        "title_en": "Adjective Declension I: Nominative & Accusative with Articles",
        "title_ar": "\u2066تصريف الصفات I: المبتدأ والمفعول به مع أدوات التعريف\u2069",
        "title_es": "Declinación de adjetivos I: Nominativo y acusativo con artículos",
        "content_json": {
            "sections": [
                {
                    "title_de": "Bestimmter Artikel (definite article)",
                    "title_en": "Definite Article",
                    "title_ar": "\u2066أداة التعريف\u2069",
                    "title_es": "Artículo definido",
                    "conjugation_table": {
                        "headers": ["Kasus", "Maskulinum", "Femininum", "Neutrum", "Plural"],
                        "rows": [
                            ["Nominativ", "der neue Student", "die neue Studentin", "das neue Buch", "die neuen Studenten"],
                            ["Akkusativ", "den neuen Studenten", "die neue Studentin", "das neue Buch", "die neuen Studenten"]
                        ]
                    },
                    "tips_de": "Nach dem bestimmten Artikel steht das Adjektiv fast immer auf -e oder -en.",
                    "tips_en": "After the definite article, the adjective almost always ends in -e or -en.",
                    "tips_ar": "\u2066بعد أداة التعريف، تنتهي الصفة دائماً تقريباً بـ -e أو -en.\u2069",
                    "tips_es": "Después del artículo definido, el adjetivo casi siempre termina en -e o -en."
                },
                {
                    "title_de": "Unbestimmter Artikel (indefinite article)",
                    "title_en": "Indefinite Article",
                    "title_ar": "\u2066أداة النكرة\u2069",
                    "title_es": "Artículo indefinido",
                    "conjugation_table": {
                        "headers": ["Kasus", "Maskulinum", "Femininum", "Neutrum", "Plural"],
                        "rows": [
                            ["Nominativ", "ein neuer Student", "eine neue Studentin", "ein neues Buch", "neue Studenten"],
                            ["Akkusativ", "einen neuen Studenten", "eine neue Studentin", "ein neues Buch", "neue Studenten"]
                        ]
                    },
                    "tips_de": "Im Plural gibt es keinen unbestimmten Artikel. Das Adjektiv hat die Endung -e.",
                    "tips_en": "In plural, there is no indefinite article. The adjective has the ending -e.",
                    "tips_ar": "\u2066في الجمع، لا توجد أداة نكرة. تنتهي الصفة بـ -e.\u2069",
                    "tips_es": "En plural, no hay artículo indefinido. El adjetivo tiene la terminación -e."
                }
            ],
            "examples": [
                {"de": "Der gute Professor hilft den Studenten.", "en": "The good professor helps the students.", "ar": "\u2066الأستاذ الجيد يساعد الطلاب.\u2069", "es": "El buen profesor ayuda a los estudiantes."},
                {"de": "Ich sehe einen interessanten Vortrag.", "en": "I see an interesting presentation.", "ar": "\u2066أرى عرضاً تقديمياً ممتعاً.\u2069", "es": "Veo una presentación interesante."},
                {"de": "Die großen Universitäten sind bekannt.", "en": "The large universities are well known.", "ar": "\u2066الجامعات الكبيرة معروفة.\u2069", "es": "Las grandes universidades son conocidas."}
            ]
        }
    },
    21117: {  # Dative
        "title_de": "Adjektivdeklination II: Dativ",
        "title_en": "Adjective Declension II: Dative",
        "title_ar": "\u2066تصريف الصفات II: المجرور\u2069",
        "title_es": "Declinación de adjetivos II: Dativo",
        "content_json": {
            "sections": [
                {
                    "title_de": "Dativ mit Artikel",
                    "title_en": "Dative with Articles",
                    "title_ar": "\u2066المجرور مع الأدوات\u2069",
                    "title_es": "Dativo con artículos",
                    "conjugation_table": {
                        "headers": ["Kasus", "Maskulinum", "Femininum", "Neutrum", "Plural"],
                        "rows": [
                            ["Dativ", "dem neuen Studenten", "der neuen Studentin", "dem neuen Buch", "den neuen Studenten"]
                        ]
                    },
                    "tips_de": "Im Dativ steht das Adjektiv IMMER auf -en nach dem Artikel.",
                    "tips_en": "In dative, the adjective ALWAYS ends in -en after the article.",
                    "tips_ar": "\u2066في المجرور، تنتهي الصفة دائماً بـ -en بعد الأداة.\u2069",
                    "tips_es": "En dativo, el adjetivo SIEMPRE termina en -en después del artículo."
                },
                {
                    "title_de": "Typische Dativ-Verben",
                    "title_en": "Typical Dative Verbs",
                    "title_ar": "\u2066أفعال المجرور النموذجية\u2069",
                    "title_es": "Verbos típicos de dativo",
                    "bracket_diagram": "SUBJEKT + VERB (DATIV)",
                    "tips_de": "Verben wie helfen, danken, gefallen stehen mit dem Dativ.",
                    "tips_en": "Verbs like helfen, danken, gefallen take the dative.",
                    "tips_ar": "\u2066الأفعال مثل helfen و danken و gefallen تأخذ المجرور.\u2069",
                    "tips_es": "Verbos como helfen, danken, gefallen llevan el dativo."
                }
            ],
            "examples": [
                {"de": "Ich helfe dem jungen Studenten.", "en": "I help the young student.", "ar": "\u2066أساعد الطالب الشاب.\u2069", "es": "Ayudo al estudiante joven."},
                {"de": "Sie dankt der netten Professorin.", "en": "She thanks the nice professor.", "ar": "\u2066تشكر الأستاذة اللطيفة.\u2069", "es": "Ella agradece a la profesora amable."},
                {"de": "Das gefällt den fleißigen Studenten.", "en": "That pleases the diligent students.", "ar": "\u2066ذلك يعجب الطلاب المجتهدين.\u2069", "es": "Eso agrada a los estudiantes diligentes."}
            ]
        }
    },
    21118: {  # No-article + plural
        "title_de": "Adjektivdeklination III: Nullartikel & Plural",
        "title_en": "Adjective Declension III: No Article & Plural",
        "title_ar": "\u2066تصريف الصفات III: بدون أداة والجمع\u2069",
        "title_es": "Declinación de adjetivos III: Sin artículo y plural",
        "content_json": {
            "sections": [
                {
                    "title_de": "Nullartikel (ohne Artikel)",
                    "title_en": "No Article",
                    "title_ar": "\u2066بدون أداة\u2069",
                    "title_es": "Sin artículo",
                    "conjugation_table": {
                        "headers": ["Kasus", "Maskulinum", "Femininum", "Neutrum", "Plural"],
                        "rows": [
                            ["Nominativ", "neuer Student", "neue Studentin", "neues Buch", "neue Studenten"],
                            ["Akkusativ", "neuen Studenten", "neue Studentin", "neues Buch", "neue Studenten"],
                            ["Dativ", "neuem Studenten", "neuer Studentin", "neuem Buch", "neuen Studenten"]
                        ]
                    },
                    "tips_de": "Ohne Artikel trägt das Adjektiv selbst die Endung des Artikels.",
                    "tips_en": "Without an article, the adjective itself carries the article's ending.",
                    "tips_ar": "\u2066بدون أداة، تحمل الصفة نفسها نهاية الأداة.\u2069",
                    "tips_es": "Sin artículo, el adjetivo lleva la terminación del artículo."
                },
                {
                    "title_de": "Starke Deklination (ohne Artikel)",
                    "title_en": "Strong Declension (no article)",
                    "title_ar": "\u2066التصريف القوي (بدون أداة)\u2069",
                    "title_es": "Declinación fuerte (sin artículo)",
                    "tips_de": "Die Endungen: -er, -e, -es, -e, -en, -e, -em, -en",
                    "tips_en": "The endings: -er, -e, -es, -e, -en, -e, -em, -en",
                    "tips_ar": "\u2066النهايات: -er, -e, -es, -e, -en, -e, -em, -en\u2069",
                    "tips_es": "Las terminaciones: -er, -e, -es, -e, -en, -e, -em, -en"
                }
            ],
            "examples": [
                {"de": "Frischer Kaffee schmeckt gut.", "en": "Fresh coffee tastes good.", "ar": "\u2066القهوة الطازجة طعمها جيد.\u2069", "es": "El café fresco sabe bien."},
                {"de": "Wir sprechen mit interessanten Leuten.", "en": "We speak with interesting people.", "ar": "\u2066نتحدث مع أشخاص ممتعين.\u2069", "es": "Hablamos con personas interesantes."},
                {"de": "Gute Bildung ist wichtig.", "en": "Good education is important.", "ar": "\u2066التعليم الجيد مهم.\u2069", "es": "La buena educación es importante."}
            ]
        }
    },
    21119: {  # Comparatives & superlatives
        "title_de": "Adjektivdeklination IV: Komparativ & Superlativ",
        "title_en": "Adjective Declension IV: Comparative & Superlative",
        "title_ar": "\u2066تصريف الصفات IV: التفضيل والمبالغة\u2069",
        "title_es": "Declinación de adjetivos IV: Comparativo y superlativo",
        "content_json": {
            "sections": [
                {
                    "title_de": "Komparativ (comparative)",
                    "title_en": "Comparative",
                    "title_ar": "\u2066التفضيل\u2069",
                    "title_es": "Comparativo",
                    "tips_de": "Komparativ: Adjektiv + -er (bei: teuer -> teurer, gut -> besser)",
                    "tips_en": "Comparative: adjective + -er (exceptions: teuer -> teurer, gut -> besser)",
                    "tips_ar": "\u2066التفضيل: الصفة + -er (استثناءات: teuer -> teurer, gut -> besser)\u2069",
                    "tips_es": "Comparativo: adjetivo + -er (excepciones: teuer -> teurer, gut -> besser)"
                },
                {
                    "title_de": "Superlativ (superlative)",
                    "title_en": "Superlative",
                    "title_ar": "\u2066المبالغة\u2069",
                    "title_es": "Superlativo",
                    "tips_de": "Superlativ: am + Adjektiv + -sten (bei: gut -> am besten)",
                    "tips_en": "Superlative: am + adjective + -sten (exceptions: gut -> am besten)",
                    "tips_ar": "\u2066المبالغة: am + الصفة + -sten (استثناءات: gut -> am besten)\u2069",
                    "tips_es": "Superlativo: am + adjetivo + -sten (excepciones: gut -> am besten)"
                },
                {
                    "title_de": "Deklination im Komparativ",
                    "title_en": "Declension in Comparative",
                    "title_ar": "\u2066التصريف في التفضيل\u2069",
                    "title_es": "Declinación en comparativo",
                    "tips_de": "Der Komparativ wird normalerweise wie das Adjektiv auf -en dekliniert.",
                    "tips_en": "The comparative is usually declined like the adjective ending in -en.",
                    "tips_ar": "\u2066يُصرف التفضيل عادة مثل الصفة المنتهية بـ -en.\u2069",
                    "tips_es": "El comparativo suele declinarse como el adjetivo terminado en -en."
                }
            ],
            "examples": [
                {"de": "Dieses Buch ist interessanter als jenes.", "en": "This book is more interesting than that one.", "ar": "\u2066هذا الكتاب أكثر إثارة من ذاك.\u2069", "es": "Este libro es más interesante que aquel."},
                {"de": "Sie ist die beste Studentin im Kurs.", "en": "She is the best student in the course.", "ar": "\u2066هي أفضل طالبة في الدورة.\u2069", "es": "Ella es la mejor estudiante del curso."},
                {"de": "Ein schwierigeres Thema erfordert mehr Zeit.", "en": "A more difficult topic requires more time.", "ar": "\u2066موضوع أصعب يتطلب وقتاً أكثر.\u2069", "es": "Un tema más difícil requiere más tiempo."}
            ]
        }
    }
}

TEXT_LESSONS = {
    21120: {  # Reading: University life
        "title_de": "Das Leben an der Universität",
        "title_en": "Life at the University",
        "title_ar": "\u2066الحياة في الجامعة\u2069",
        "title_es": "La vida en la universidad",
        "content_json": {
            "sentences": [
                {"de": "Das Universitätsleben beginnt mit der Immatrikulation.", "en": "University life begins with enrollment.", "ar": "\u2066تبدأ الحياة الجامعية بالتسجيل.\u2069", "es": "La vida universitaria comienza con la matriculación."},
                {"de": "Die Studenten gehen in die Vorlesungen und Seminare.", "en": "The students attend lectures and seminars.", "ar": "\u2066يحضر الطلاب المحاضرات والندوات.\u2069", "es": "Los estudiantes asisten a conferencias y seminarios."},
                {"de": "In der Bibliothek lernen sie für die Prüfungen.", "en": "In the library, they study for the exams.", "ar": "\u2066في المكتبة، يدرسون للامتحانات.\u2069", "es": "En la biblioteca estudian para los exámenes."},
                {"de": "Das Mensaessen ist günstig und schmeckt gut.", "en": "The cafeteria food is cheap and tastes good.", "ar": "\u2066طعام مطعم الجامعة رخيص ولذيذ.\u2069", "es": "La comida del comedor es barata y sabe bien."},
                {"de": "Viele Studenten wohnen in WGs oder Wohnheimen.", "en": "Many students live in shared flats or dormitories.", "ar": "\u2066يعيش العديد من الطلاب في شقق مشتركة أو سكن جامعي.\u2069", "es": "Muchos estudiantes viven en pisos compartidos o residencias."},
                {"de": "Die Prüfungszeit ist stressig, aber wichtig.", "en": "The exam period is stressful but important.", "ar": "\u2066فترة الامتحانات مرهقة لكنها مهمة.\u2069", "es": "El periodo de exámenes es estresante pero importante."},
                {"de": "Nach dem Studium beginnt die berufliche Laufbahn.", "en": "After graduation, the professional career begins.", "ar": "\u2066بعد التخرج تبدأ المسيرة المهنية.\u2069", "es": "Después de la graduación comienza la carrera profesional."}
            ]
        }
    },
    21121: {  # Listening-style: Career guidance
        "title_de": "Berufliche Perspektiven",
        "title_en": "Career Perspectives",
        "title_ar": "\u2066الآفاق المهنية\u2069",
        "title_es": "Perspectivas profesionales",
        "content_json": {
            "sentences": [
                {"de": "Eine gute Ausbildung ist der Schlüssel zum Erfolg.", "en": "Good education is the key to success.", "ar": "\u2066التعليم الجيد هو مفتاح النجاح.\u2069", "es": "Una buena educación es la clave del éxito."},
                {"de": "Praktika helfen bei der Berufswahl.", "en": "Internships help with career choice.", "ar": "\u2066التدريب العملي يساعد في اختيار المهنة.\u2069", "es": "Las prácticas ayudan en la elección profesional."},
                {"de": "Weiterbildung ist im modernen Berufsleben wichtig.", "en": "Further education is important in modern professional life.", "ar": "\u2066التعليم المستمر مهم في الحياة المهنية الحديثة.\u2069", "es": "La formación continua es importante en la vida profesional moderna."},
                {"de": "Kompetenzen und Erfahrungen entscheiden über den Job.", "en": "Competences and experiences decide the job.", "ar": "\u2066تحدد الكفاءات والخبرات الوظيفة.\u2069", "es": "Las competencias y experiencias deciden el trabajo."},
                {"de": "Netzwerke sind für die Karriere entscheidend.", "en": "Networks are decisive for the career.", "ar": "\u2066الشبكات حاسمة للمسيرة المهنية.\u2069", "es": "Las redes son decisivas para la carrera."},
                {"de": "Die Arbeitswelt verändert sich ständig.", "en": "The working world changes constantly.", "ar": "\u2066عالم العمل يتغير باستمرار.\u2069", "es": "El mundo laboral cambia constantemente."},
                {"de": "Flexibilität ist eine wichtige Fähigkeit.", "en": "Flexibility is an important ability.", "ar": "\u2066المرونة قدرة مهمة.\u2069", "es": "La flexibilidad es una habilidad importante."}
            ]
        }
    }
}

WRITING_LESSON = {
    21122: {
        "title_de": "Mein Studium",
        "title_en": "My Studies",
        "title_ar": "\u2066دراستي\u2069",
        "title_es": "Mis estudios",
        "content_json": {
            "prompt_de": "Schreiben Sie einen kurzen Text (ca. 80-100 Wörter) über Ihr Studium. Beschreiben Sie: Ihr Fach, die Universität, wie Sie lernen, und Ihre Ziele für die Zukunft.",
            "prompt_en": "Write a short text (about 80-100 words) about your studies. Describe: your subject, the university, how you study, and your goals for the future.",
            "prompt_ar": "\u2066اكتب نصاً قصيراً (حوالي 80-100 كلمة) عن دراستك. صف: تخصصك، الجامعة، كيف تدرس، وأهدافك للمستقبل.\u2069",
            "prompt_es": "Escribe un texto corto (aproximadamente 80-100 palabras) sobre tus estudios. Describe: tu asignatura, la universidad, cómo estudias, y tus metas para el futuro.",
            "tips_de": "Nutzen Sie Adjektive mit der richtigen Deklination. Beispiel: 'Die große Universität', 'dem interessanten Fach'.",
            "tips_en": "Use adjectives with the correct declension. Example: 'The large university', 'the interesting subject'.",
            "tips_ar": "\u2066استخدم الصفات مع التصريف الصحيح. مثال: 'الجامعة الكبيرة'، 'المادة المثيرة'.\u2069",
            "tips_es": "Usa adjetivos con la declinación correcta. Ejemplo: 'La gran universidad', 'la asignatura interesante'."
        }
    }
}

REVIEW_LESSON = {
    21123: {
        "title_de": "Wiederholung: Ausbildung & Studium",
        "title_en": "Review: Education & Studies",
        "title_ar": "\u2066مراجعة: التعليم والدراسة\u2069",
        "title_es": "Repaso: Educación y estudios",
        "content_json": {
            "prompt_de": "Wiederholung der Vokabeln und der Adjektivdeklination aus dieser Einheit.",
            "prompt_en": "Review of vocabulary and adjective declension from this unit.",
            "prompt_ar": "\u2066مراجعة المفردات وتصريف الصفات من هذه الوحدة.\u2069",
            "prompt_es": "Repaso del vocabulario y la declinación de adjetivos de esta unidad."
        }
    }
}

UNIT_TEST_LESSON = {
    21124: {
        "title_de": "Einheitstest: Ausbildung, Studium & Weiterbildung",
        "title_en": "Unit Test: Education, University & Training",
        "title_ar": "\u2066اختبار الوحدة: التعليم والدراسة والتدريب\u2069",
        "title_es": "Prueba de unidad: Educación, universidad y formación",
        "content_json": {
            "prompt_de": "Testen Sie Ihr Wissen über Vokabeln, Adjektivdeklination und Bildungssysteme.",
            "prompt_en": "Test your knowledge of vocabulary, adjective declension, and education systems.",
            "prompt_ar": "\u2066اختبر معرفتك بالمفردات وتصريف الصفات وأنظمة التعليم.\u2069",
            "prompt_es": "Pon a prueba tu conocimiento de vocabulario, declinación de adjetivos y sistemas educativos."
        }
    }
}
