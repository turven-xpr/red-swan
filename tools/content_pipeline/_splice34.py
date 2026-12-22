# -*- coding: utf-8 -*-
lines = open('build_b1_unit_34.py', encoding='utf-8').read().split('\n')
head = lines[:325]
tail = lines[471:]

new_section = '''    # ---- Grammar lesson (21206): B1-Strukturen kompakt ----
    glid = 21206
    content = GRAMMAR_LESSONS[glid]
    new_lessons.append(build_lesson(
        lesson_id=glid, unit_id=UNIT_ID, lesson_type="grammar",
        title_de=content["title_de"], title_en=content["title_en"],
        title_ar=content["title_ar"], title_es=content["title_es"],
        content_json=content["content_json"], sort_order=5))

    # Hand-written B1 grammar review exercises for lesson 21206
    review_exs = [
        hw_exercise(ex_counter, 21206, "type_fill_blank", "grammar",
            {"de": "Ich bleibe zu Hause, ___ ich krank bin.",
             "question_en": "Fill in the conjunction that puts the verb at the end.",
             "question_ar": "\\u2066أكمل الأداة التي تجعل الفعل في نهاية الجملة.\\u2069",
             "question_es": "Completa la conjunción que lleva el verbo al final.",
             "answer": "weil"},
            "Ich bleibe zu Hause, weil ich krank bin.", "weil", None),
        hw_exercise(ex_counter + 1, 21206, "choice", "grammar",
            {"de": "___ Sie mir bitte das Formular geben?",
             "question_en": "Choose the polite request form (Konjunktiv II of 'können').",
             "question_ar": "\\u2066اختر صيغة الطلب المهذب (Konjunktiv II من können).\\u2069",
             "question_es": "Elige la forma de petición cortés (Konjunktiv II de 'können').",
             "options": ["Könnten", "Können", "Konnten", "Könntet"],
             "correct_index": 0},
            "Könnten Sie mir bitte das Formular geben?", "Könnten",
            ["Könnten", "Können", "Konnten", "Könntet"]),
        hw_exercise(ex_counter + 2, 21206, "type_fill_blank", "grammar",
            {"de": "Das Buch ___ gestern gelesen.",
             "question_en": "Fill in the correct auxiliary for the Vorgangspassiv (Präteritum).",
             "question_ar": "\\u2066أكمل الفعل المساعد الصحيح للمبني للمجهول (الماضي).\\u2069",
             "question_es": "Completa el auxiliar correcto del pasiva (pretérito).",
             "answer": "wurde"},
            "Das Buch wurde gestern gelesen.", "wurde", None),
        hw_exercise(ex_counter + 3, 21206, "choice", "grammar",
            {"de": "Der Film, ___ ich gestern gesehen habe, war toll.",
             "question_en": "Choose the correct relative pronoun (Akkusativ, masculine).",
             "question_ar": "\\u2066اختر اسم الموصول الصحيح (مفعول به، مذكر).\\u2069",
             "question_es": "Elige el pronombre relativo correcto (acusativo, masculino).",
             "options": ["den", "der", "dem", "des"],
             "correct_index": 0},
            "Der Film, den ich gestern gesehen habe, war toll.", "den",
            ["den", "der", "dem", "des"]),
        hw_exercise(ex_counter + 4, 21206, "type_fill_blank", "grammar",
            {"de": "Ich versuche, mehr Sport ___.",
             "question_en": "Fill in the infinitive marker after 'versuchen'.",
             "question_ar": "\\u2066أكمل أداة المصدر بعد versuchen.\\u2069",
             "question_es": "Completa la marca del infinitivo tras 'versuchen'.",
             "answer": "zu machen"},
            "Ich versuche, mehr Sport zu machen.", "zu machen", None),
        hw_exercise(ex_counter + 5, 21206, "choice", "grammar",
            {"de": "Wenn ich mehr Zeit ___, würde ich dich besuchen.",
             "question_en": "Choose the correct Konjunktiv II form of 'haben'.",
             "question_ar": "\\u2066اختر صيغة Konjunktiv II الصحيحة من haben.\\u2069",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'haben'.",
             "options": ["hätte", "habe", "hatte", "würde haben"],
             "correct_index": 0},
            "Wenn ich mehr Zeit hätte, würde ich dich besuchen.", "hätte",
            ["hätte", "habe", "hatte", "würde haben"]),
        hw_exercise(ex_counter + 6, 21206, "type_fill_blank", "grammar",
            {"de": "Die Ware ___ jeden Tag geliefert.",
             "question_en": "Fill in the correct auxiliary for the Vorgangspassiv (Präsens).",
             "question_ar": "\\u2066أكمل الفعل المساعد الصحيح للمبني للمجهول (المضارع).\\u2069",
             "question_es": "Completa el auxiliar correcto del pasiva (presente).",
             "answer": "wird"},
            "Die Ware wird jeden Tag geliefert.", "wird", None),
        hw_exercise(ex_counter + 7, 21206, "choice", "grammar",
            {"de": "Ich weiß nicht, ___ er kommt.",
             "question_en": "Choose the correct conjunction for an indirect question.",
             "question_ar": "\\u2066اختر الأداة الصحيحة للسؤال غير المباشر.\\u2069",
             "question_es": "Elige la conjunción correcta para pregunta indirecta.",
             "options": ["ob", "dass", "weil", "wenn"],
             "correct_index": 0},
            "Ich weiß nicht, ob er kommt.", "ob",
            ["ob", "dass", "weil", "wenn"]),
    ]
    new_exercises.extend(review_exs)
    ex_counter += 8

    # ---- Text lesson (21207) ----
    for i, (tlid, content) in enumerate(TEXT_LESSONS.items()):
        new_lessons.append(build_lesson(
            lesson_id=tlid, unit_id=UNIT_ID, lesson_type="text",
            title_de=content["title_de"], title_en=content["title_en"],
            title_ar=content["title_ar"], title_es=content["title_es"],
            content_json=content["content_json"], sort_order=6 + i))
        for j in range(3):
            w = all_words[(tlid + j) % len(all_words)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter, lesson_id=tlid, word=w,
                ex_type="choice", index=j))
            ex_counter += 1

    # ---- Level test (21208): B1-Abschlussprüfung ----
    ltlj, ltcontent = list(LEVEL_TEST_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=ltlj, unit_id=UNIT_ID, lesson_type="level_test",
        title_de=ltcontent["title_de"], title_en=ltcontent["title_en"],
        title_ar=ltcontent["title_ar"], title_es=ltcontent["title_es"],
        content_json=ltcontent["content_json"], sort_order=7))

    # 20 test-pool exercises: 12 vocab (choice/fill_blank) + 8 grammar review
    vocab_sample = [all_words[i] for i in
                    (0, 7, 13, 19, 25, 31, 37, 43, 49, 4, 16, 28)]
    for i, w in enumerate(vocab_sample):
        ex_type = "type_fill_blank" if i % 3 == 0 else "choice"
        new_exercises.append(generate_exercise(
            ex_id=ex_counter, lesson_id=ltlj, word=w,
            ex_type=ex_type, index=i, is_test_pool=1))
        ex_counter += 1

    gate_grammar_exs = [
        hw_exercise(ex_counter, ltlj, "type_fill_blank", "grammar",
            {"de": "Obwohl es regnet, ___ ich zur Arbeit.",
             "question_en": "Fill in the verb (gehen) in the correct form.",
             "question_ar": "\\u2066أكمل الفعل (gehen) في الصيغة الصحيحة.\\u2069",
             "question_es": "Completa el verbo (gehen) en la forma correcta.",
             "answer": "gehe"},
            "Obwohl es regnet, gehe ich zur Arbeit.", "gehe", None),
        hw_exercise(ex_counter + 1, ltlj, "choice", "grammar",
            {"de": "Das Paket ___ gestern geliefert.",
             "question_en": "Choose the correct Vorgangspassiv form (Präteritum).",
             "question_ar": "\\u2066اختر صيغة المبني للمجهول الصحيحة (الماضي).\\u2069",
             "question_es": "Elige la forma correcta del pasiva (pretérito).",
             "options": ["wurde", "wird", "worden", "ist"],
             "correct_index": 0},
            "Das Paket wurde gestern geliefert.", "wurde",
            ["wurde", "wird", "worden", "ist"]),
        hw_exercise(ex_counter + 2, ltlj, "type_fill_blank", "grammar",
            {"de": "Ich habe vor, morgen früh ___.",
             "question_en": "Fill in the correct zu-infinitive of 'aufstehen'.",
             "question_ar": "\\u2066أكمل مصدر zu الصحيح من aufstehen.\\u2069",
             "question_es": "Completa el infinitivo con zu correcto de 'aufstehen'.",
             "answer": "aufzustehen"},
            "Ich habe vor, morgen früh aufzustehen.", "aufzustehen", None),
        hw_exercise(ex_counter + 3, ltlj, "choice", "grammar",
            {"de": "Der Mann, ___ Auto da steht, ist mein Nachbar.",
             "question_en": "Choose the correct relative pronoun (Genitiv).",
             "question_ar": "\\u2066اختر اسم الموصول الصحيح (المضاف إليه).\\u2069",
             "question_es": "Elige el pronombre relativo correcto (genitivo).",
             "options": ["dessen", "derer", "welcher", "dem"],
             "correct_index": 0},
            "Der Mann, dessen Auto da steht, ist mein Nachbar.", "dessen",
            ["dessen", "derer", "welcher", "dem"]),
        hw_exercise(ex_counter + 4, ltlj, "type_fill_blank", "grammar",
            {"de": "Sie ___ gerne mehr Zeit haben.",
             "question_en": "Fill in the polite wish form (Konjunktiv II of 'haben').",
             "question_ar": "\\u2066أكمل صيغة الأمنية المهذبة (Konjunktiv II من haben).\\u2069",
             "question_es": "Completa la forma de deseo cortés (Konjunktiv II de 'haben').",
             "answer": "hätte"},
            "Sie hätte gerne mehr Zeit haben.", "hätte", None),
        hw_exercise(ex_counter + 5, ltlj, "choice", "grammar",
            {"de": "___ du mir bitte das Salz reichen?",
             "question_en": "Choose the correct polite request form.",
             "question_ar": "\\u2066اختر صيغة الطلب المهذب الصحيحة.\\u2069",
             "question_es": "Elige la forma correcta de petición cortés.",
             "options": ["Könntest", "Kannst", "Konntest", "Könnt"],
             "correct_index": 0},
            "Könntest du mir bitte das Salz reichen?", "Könntest",
            ["Könntest", "Kannst", "Konntest", "Könnt"]),
        hw_exercise(ex_counter + 6, ltlj, "type_fill_blank", "grammar",
            {"de": "Die Briefe ___ jeden Morgen zugestellt.",
             "question_en": "Fill in the correct Vorgangspassiv form (Präsens, plural).",
             "question_ar": "\\u2066أكمل صيغة المبني للمجهول الصحيحة (المضارع، جمع).\\u2069",
             "question_es": "Completa la forma correcta del pasiva (presente, plural).",
             "answer": "werden"},
            "Die Briefe werden jeden Morgen zugestellt.", "werden", None),
        hw_exercise(ex_counter + 7, ltlj, "choice", "grammar",
            {"de": "Ich weiß nicht, wo ___ Bahnhof ist.",
             "question_en": "Choose the correct verb position in the indirect question.",
             "question_ar": "\\u2066اختر موضع الفعل الصحيح في السؤال غير المباشر.\\u2069",
             "question_es": "Elige la posición correcta del verbo en la pregunta indirecta.",
             "options": ["der", "ist der", "der ist", "den"],
             "correct_index": 0},
            "Ich weiß nicht, wo der Bahnhof ist.", "der",
            ["der", "ist der", "der ist", "den"]),
    ]
    new_exercises.extend(gate_grammar_exs)
    ex_counter += 8
'''

out = '\n'.join(head) + '\n' + new_section + '\n' + '\n'.join(tail)
open('build_b1_unit_34.py', 'w', encoding='utf-8').write(out)
print('spliced ok')
