#!/usr/bin/env python3
"""
Build B1 Unit 34: Goethe-Zertifikat B1 Prüfung
Grammar: B1-Strukturen kompakt (exam review)
4 vocab lessons, 1 grammar lesson, 1 text lesson, 1 level_test (gate)
"""

import json
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
from b1_unit34_words import UNIT34_WORDS
from b1_unit34_content import (
    GRAMMAR_LESSONS, TEXT_LESSONS, LEVEL_TEST_LESSON
)

# IDs
UNIT_ID = 50030
LESSON_START = 21202  # After Unit 33 (21191-21201)
WORD_START = 2999     # After Unit 33 words (2887-2998)
EXERCISE_START = 61377
CARD_START = 21202


def clean_lemma(lemma: str) -> str:
    """Strip article and 'sich' for dedup checking."""
    lemma = lemma.lower()
    for art in ['der ', 'die ', 'das ', 'den ', 'dem ', 'des ',
                'ein ', 'eine ', 'einen ', 'einem ', 'einer ']:
        if lemma.startswith(art):
            lemma = lemma[len(art):]
    if lemma.startswith('sich '):
        lemma = lemma[5:]
    return lemma.strip()


def build_lesson(
    lesson_id: int,
    unit_id: int,
    lesson_type: str,
    title_de: str,
    title_en: str,
    title_ar: str,
    title_es: str,
    content_json: dict = None,
    sort_order: int = 0,
    level: str = "B1",
) -> dict:
    lesson = {
        "id": lesson_id,
        "unit_id": unit_id,
        "lesson_type": lesson_type,
        "level": level,
        "title_de": title_de,
        "title_en": title_en,
        "title_ar": title_ar,
        "title_es": title_es,
        "sort_order": sort_order,
    }
    if content_json:
        lesson["content_json"] = json.dumps(content_json, ensure_ascii=False)
    return lesson


def iso_ar(s):
    """Wrap Arabic text in U+2066/U+2069 isolates if not already wrapped."""
    if not s:
        return s
    LRI = "⁦"
    PDI = "⁩"
    if LRI in s:
        return s
    return LRI + s + PDI


def conjugation_to_string(conj):
    """Convert {praesens: [...], praeteritum: [...], partizip_ii: str}
    to the app's string format 'pres / pret / hat partizip'."""
    if not conj:
        return None
    if isinstance(conj, str):
        return conj
    pres = conj.get("praesens") or []
    pret = conj.get("praeteritum") or []
    pp = conj.get("partizip_ii") or ""
    # third-person singular = index 2 (er/sie/es)
    pres3 = pres[2] if len(pres) > 2 else (pres[0] if pres else "")
    pret3 = pret[2] if len(pret) > 2 else (pret[0] if pret else "")
    # strip leading pronoun
    for p in ("ich ", "du ", "er ", "sie ", "es ", "wir ", "ihr "):
        if pres3.startswith(p):
            pres3 = pres3[len(p):]
        if pret3.startswith(p):
            pret3 = pret3[len(p):]
    return f"{pres3} / {pret3} / hat {pp}".strip(" /")


def build_card(card_id: int, word_id: int, lesson_id: int, lemma: str,
               gender, pos, plural, ex_de, ex_en, ex_ar, ex_es,
               trans_en, trans_ar, trans_es) -> dict:
    return {
        "id": f"card_b1_{lesson_id}_{card_id}",
        "lesson_id": lesson_id,
        "card_type": "concept",
        "sort_order": card_id,
        "word_id": word_id,
        "custom_prompt_de": lemma,
        "data_json": {
            "chunk_de": lemma,
            "translation_en": trans_en,
            "translation_ar": trans_ar,
            "translation_es": trans_es,
            "example_sentence_de": ex_de,
            "example_sentence_en": ex_en,
            "example_sentence_ar": ex_ar,
            "example_sentence_es": ex_es,
            "sentence_en": ex_en,
            "sentence_ar": ex_ar,
            "sentence_es": ex_es,
            "word_translations": {
                "en": trans_en,
                "ar": trans_ar,
                "es": trans_es,
            },
        }
    }


def generate_exercise(ex_id: int, lesson_id: int, word: dict,
                      ex_type: str, index: int,
                      is_test_pool: int = 0) -> dict:
    lemma = word["lemma"]
    trans_en = word["translation_en"]
    trans_ar = word["translation_ar"]
    trans_es = word["translation_es"]
    ex_de = word["example_sentence_de"]

    base = {
        "id": ex_id,
        "lesson_id": lesson_id,
        "exercise_type": ex_type,
        "sort_order": index,
        "audio_text": ex_de,
        "skill": "vocabulary",
        "prompt": f"What does '{lemma}' mean?",
        "correct_answer": trans_en,
        "options": [trans_en, "incorrect option 1",
                    "incorrect option 2", "incorrect option 3"],
        "is_graded": 1,
        "is_test_pool": is_test_pool,
        "passage_id": None,
    }

    if ex_type == "choice":
        base["prompt_json"] = json.dumps({
            "de": lemma,
            "question_en": f"What does '{lemma}' mean?",
            "question_ar": f"\u2066ما معنى '{lemma}'؟\u2069",
            "question_es": f"¿Qué significa '{lemma}'?",
            "options": [trans_en, "incorrect option 1",
                        "incorrect option 2", "incorrect option 3"],
            "correct_index": 0,
        }, ensure_ascii=False)
    elif ex_type == "match_pairs":
        base["prompt_json"] = json.dumps({
            "pairs": [
                {"de": lemma, "en": trans_en},
                {"de": "Wort 2", "en": "Word 2"},
                {"de": "Wort 3", "en": "Word 3"},
                {"de": "Wort 4", "en": "Word 4"},
            ]
        }, ensure_ascii=False)
    elif ex_type in ("fill_blank", "type_fill_blank"):
        words = ex_de.split()
        if len(words) >= 3:
            gap_idx = len(words) // 2
            words[gap_idx] = "______"
            prompt_de = " ".join(words)
            answer = ex_de.split()[gap_idx]
        else:
            prompt_de = ex_de.replace(lemma, "______")
            answer = lemma
        base["prompt"] = "Fill in the blank"
        base["correct_answer"] = answer
        base["options"] = None
        base["prompt_json"] = json.dumps({
            "de": prompt_de,
            "question_en": f"Fill in the blank: {trans_en}",
            "question_ar": f"\u2066أكمل الفراغ: {trans_ar}\u2069",
            "question_es": f"Completa el espacio: {trans_es}",
            "answer": answer,
        }, ensure_ascii=False)
    elif ex_type == "repeat_prompt":
        base["prompt"] = "Repeat this sentence:"
        base["correct_answer"] = ex_de
        base["options"] = None
        base["prompt_json"] = json.dumps({
            "de": ex_de,
            "question_en": "Repeat this sentence:",
            "question_ar": "\u2066كرر هذه الجملة:\u2069",
            "question_es": "Repite esta frase:",
        }, ensure_ascii=False)

    return base


def hw_exercise(ex_id, lesson_id, ex_type, skill, prompt_json,
                audio, answer, options, is_test_pool=0):
    """Hand-written exercise with structured prompt_json."""
    return {
        "id": ex_id,
        "lesson_id": lesson_id,
        "exercise_type": ex_type,
        "sort_order": 0,
        "audio_text": audio,
        "skill": skill,
        "prompt": json.dumps(prompt_json, ensure_ascii=False),
        "correct_answer": answer,
        "options": json.dumps(options, ensure_ascii=False) if options else None,
        "is_graded": 1,
        "is_test_pool": is_test_pool,
        "passage_id": None,
        "prompt_json": json.dumps(prompt_json, ensure_ascii=False),
    }


def main():
    b1_path = os.path.join(os.path.dirname(__file__), "..", "..",
                           "assets", "curriculum", "level_b1.json")
    with open(b1_path, "r", encoding="utf-8") as f:
        b1_data = json.load(f)

    existing_lemmas = {clean_lemma(w["lemma"]): w["id"]
                       for w in b1_data.get("words", [])}

    # Determine next free exercise id dynamically
    ex_counter = max((e["id"] for e in b1_data.get("exercises", [])),
                     default=EXERCISE_START - 1) + 1
    card_counter = CARD_START

    all_words = UNIT34_WORDS
    new_words, new_cards, new_lessons, new_exercises = [], [], [], []

    words_by_lesson = {}
    for w in all_words:
        words_by_lesson.setdefault(w["lesson_id"], []).append(w)

    vocab_lesson_ids = [21202, 21203, 21204, 21205]
    lesson_titles = {
        21202: ("Prüfung & Organisation", "Exam & Organisation",
                "الامتحان والتنظيم", "Examen y organización"),
        21203: ("Aufgaben & Bewertung", "Tasks & Assessment",
                "المهام والتقييم", "Tareas y evaluación"),
        21204: ("Hören, Lesen & Aufgabentypen", "Listening, Reading & Task Types",
                "الاستماع والقراءة وأنواع المهام", "Escucha, lectura y tipos de tareas"),
        21205: ("Schreiben, Sprechen & Ergebnisse", "Writing, Speaking & Results",
                "الكتابة والتحدث والنتائج", "Escritura, expresión y resultados"),
    }

    # ---- Vocabulary lessons ----
    for idx, lesson_id in enumerate(vocab_lesson_ids):
        lesson_words = words_by_lesson.get(lesson_id, [])
        t = lesson_titles[lesson_id]
        new_lessons.append(build_lesson(
            lesson_id=lesson_id, unit_id=UNIT_ID,
            lesson_type="vocabulary",
            title_de=t[0], title_en=t[1], title_ar=t[2], title_es=t[3],
            sort_order=idx + 1,
        ))

        for w in lesson_words:
            wid, lemma = w["id"], w["lemma"]
            clean = clean_lemma(lemma)
            if clean in existing_lemmas:
                print(f"WARNING: collision '{lemma}' -> {clean} "
                      f"(existing {existing_lemmas[clean]})")
                continue

            new_words.append({
                "id": wid,
                "lemma": lemma,
                "gender": w.get("gender") if w.get("gender") != "-" else None,
                "pos": w.get("pos", "noun"),
                "plural": w.get("plural", "") or None,
                "conjugation": conjugation_to_string(w.get("conjugation")),
                "topic": "b1_unit_50030",
                "level": "B1",
                "translation_en": w["translation_en"],
                "translation_ar": iso_ar(w["translation_ar"]),
                "translation_es": w["translation_es"],
                "is_ai_ar": 0,
                "frequency_rank": wid,
                "example_sentence_de": w["example_sentence_de"],
                "example_sentence_en": w["example_sentence_en"],
                "example_sentence_ar": iso_ar(w["example_sentence_ar"]),
                "example_sentence_es": w["example_sentence_es"],
            })
            existing_lemmas[clean] = wid

            new_cards.append(build_card(
                card_id=card_counter, word_id=wid, lesson_id=lesson_id,
                lemma=lemma, gender=w.get("gender"), pos=w.get("pos"),
                plural=w.get("plural"),
                ex_de=w["example_sentence_de"], ex_en=w["example_sentence_en"],
                ex_ar=iso_ar(w["example_sentence_ar"]),
                ex_es=w["example_sentence_es"],
                trans_en=w["translation_en"], trans_ar=iso_ar(w["translation_ar"]),
                trans_es=w["translation_es"]))
            card_counter += 1

        # Exercises: ~1.5 per word
        ex_types = ["choice", "match_pairs", "fill_blank", "repeat_prompt"]
        for i, w in enumerate(lesson_words):
            ex_type = ex_types[i % len(ex_types)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter, lesson_id=lesson_id, word=w,
                ex_type=ex_type, index=i))
            ex_counter += 1
            if i % 2 == 0:
                new_exercises.append(generate_exercise(
                    ex_id=ex_counter, lesson_id=lesson_id, word=w,
                    ex_type="choice", index=i + 100))
                ex_counter += 1

    # ---- Grammar lesson (21206): B1-Strukturen kompakt ----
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
             "question_ar": "\u2066أكمل الأداة التي تجعل الفعل في نهاية الجملة.\u2069",
             "question_es": "Completa la conjunción que lleva el verbo al final.",
             "answer": "weil"},
            "Ich bleibe zu Hause, weil ich krank bin.", "weil", None),
        hw_exercise(ex_counter + 1, 21206, "choice", "grammar",
            {"de": "___ Sie mir bitte das Formular geben?",
             "question_en": "Choose the polite request form (Konjunktiv II of 'können').",
             "question_ar": "\u2066اختر صيغة الطلب المهذب (Konjunktiv II من können).\u2069",
             "question_es": "Elige la forma de petición cortés (Konjunktiv II de 'können').",
             "options": ["Könnten", "Können", "Konnten", "Könntet"],
             "correct_index": 0},
            "Könnten Sie mir bitte das Formular geben?", "Könnten",
            ["Könnten", "Können", "Konnten", "Könntet"]),
        hw_exercise(ex_counter + 2, 21206, "type_fill_blank", "grammar",
            {"de": "Das Buch ___ gestern gelesen.",
             "question_en": "Fill in the correct auxiliary for the Vorgangspassiv (Präteritum).",
             "question_ar": "\u2066أكمل الفعل المساعد الصحيح للمبني للمجهول (الماضي).\u2069",
             "question_es": "Completa el auxiliar correcto del pasiva (pretérito).",
             "answer": "wurde"},
            "Das Buch wurde gestern gelesen.", "wurde", None),
        hw_exercise(ex_counter + 3, 21206, "choice", "grammar",
            {"de": "Der Film, ___ ich gestern gesehen habe, war toll.",
             "question_en": "Choose the correct relative pronoun (Akkusativ, masculine).",
             "question_ar": "\u2066اختر اسم الموصول الصحيح (مفعول به، مذكر).\u2069",
             "question_es": "Elige el pronombre relativo correcto (acusativo, masculino).",
             "options": ["den", "der", "dem", "des"],
             "correct_index": 0},
            "Der Film, den ich gestern gesehen habe, war toll.", "den",
            ["den", "der", "dem", "des"]),
        hw_exercise(ex_counter + 4, 21206, "type_fill_blank", "grammar",
            {"de": "Ich versuche, mehr Sport ___.",
             "question_en": "Fill in the infinitive marker after 'versuchen'.",
             "question_ar": "\u2066أكمل أداة المصدر بعد versuchen.\u2069",
             "question_es": "Completa la marca del infinitivo tras 'versuchen'.",
             "answer": "zu machen"},
            "Ich versuche, mehr Sport zu machen.", "zu machen", None),
        hw_exercise(ex_counter + 5, 21206, "choice", "grammar",
            {"de": "Wenn ich mehr Zeit ___, würde ich dich besuchen.",
             "question_en": "Choose the correct Konjunktiv II form of 'haben'.",
             "question_ar": "\u2066اختر صيغة Konjunktiv II الصحيحة من haben.\u2069",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'haben'.",
             "options": ["hätte", "habe", "hatte", "würde haben"],
             "correct_index": 0},
            "Wenn ich mehr Zeit hätte, würde ich dich besuchen.", "hätte",
            ["hätte", "habe", "hatte", "würde haben"]),
        hw_exercise(ex_counter + 6, 21206, "type_fill_blank", "grammar",
            {"de": "Die Ware ___ jeden Tag geliefert.",
             "question_en": "Fill in the correct auxiliary for the Vorgangspassiv (Präsens).",
             "question_ar": "\u2066أكمل الفعل المساعد الصحيح للمبني للمجهول (المضارع).\u2069",
             "question_es": "Completa el auxiliar correcto del pasiva (presente).",
             "answer": "wird"},
            "Die Ware wird jeden Tag geliefert.", "wird", None),
        hw_exercise(ex_counter + 7, 21206, "choice", "grammar",
            {"de": "Ich weiß nicht, ___ er kommt.",
             "question_en": "Choose the correct conjunction for an indirect question.",
             "question_ar": "\u2066اختر الأداة الصحيحة للسؤال غير المباشر.\u2069",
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
             "question_ar": "\u2066أكمل الفعل (gehen) في الصيغة الصحيحة.\u2069",
             "question_es": "Completa el verbo (gehen) en la forma correcta.",
             "answer": "gehe"},
            "Obwohl es regnet, gehe ich zur Arbeit.", "gehe", None, 1),
        hw_exercise(ex_counter + 1, ltlj, "choice", "grammar",
            {"de": "Das Paket ___ gestern geliefert.",
             "question_en": "Choose the correct Vorgangspassiv form (Präteritum).",
             "question_ar": "\u2066اختر صيغة المبني للمجهول الصحيحة (الماضي).\u2069",
             "question_es": "Elige la forma correcta del pasiva (pretérito).",
             "options": ["wurde", "wird", "worden", "ist"],
             "correct_index": 0},
            "Das Paket wurde gestern geliefert.", "wurde",
            ["wurde", "wird", "worden", "ist"], 1),
        hw_exercise(ex_counter + 2, ltlj, "type_fill_blank", "grammar",
            {"de": "Ich habe vor, morgen früh ___.",
             "question_en": "Fill in the correct zu-infinitive of 'aufstehen'.",
             "question_ar": "\u2066أكمل مصدر zu الصحيح من aufstehen.\u2069",
             "question_es": "Completa el infinitivo con zu correcto de 'aufstehen'.",
             "answer": "aufzustehen"},
            "Ich habe vor, morgen früh aufzustehen.", "aufzustehen", None, 1),
        hw_exercise(ex_counter + 3, ltlj, "choice", "grammar",
            {"de": "Der Mann, ___ Auto da steht, ist mein Nachbar.",
             "question_en": "Choose the correct relative pronoun (Genitiv).",
             "question_ar": "\u2066اختر اسم الموصول الصحيح (المضاف إليه).\u2069",
             "question_es": "Elige el pronombre relativo correcto (genitivo).",
             "options": ["dessen", "derer", "welcher", "dem"],
             "correct_index": 0},
            "Der Mann, dessen Auto da steht, ist mein Nachbar.", "dessen",
            ["dessen", "derer", "welcher", "dem"], 1),
        hw_exercise(ex_counter + 4, ltlj, "type_fill_blank", "grammar",
            {"de": "Sie ___ gerne mehr Zeit haben.",
             "question_en": "Fill in the polite wish form (Konjunktiv II of 'haben').",
             "question_ar": "\u2066أكمل صيغة الأمنية المهذبة (Konjunktiv II من haben).\u2069",
             "question_es": "Completa la forma de deseo cortés (Konjunktiv II de 'haben').",
             "answer": "hätte"},
            "Sie hätte gerne mehr Zeit haben.", "hätte", None, 1),
        hw_exercise(ex_counter + 5, ltlj, "choice", "grammar",
            {"de": "___ du mir bitte das Salz reichen?",
             "question_en": "Choose the correct polite request form.",
             "question_ar": "\u2066اختر صيغة الطلب المهذب الصحيحة.\u2069",
             "question_es": "Elige la forma correcta de petición cortés.",
             "options": ["Könntest", "Kannst", "Konntest", "Könnt"],
             "correct_index": 0},
            "Könntest du mir bitte das Salz reichen?", "Könntest",
            ["Könntest", "Kannst", "Konntest", "Könnt"], 1),
        hw_exercise(ex_counter + 6, ltlj, "type_fill_blank", "grammar",
            {"de": "Die Briefe ___ jeden Morgen zugestellt.",
             "question_en": "Fill in the correct Vorgangspassiv form (Präsens, plural).",
             "question_ar": "\u2066أكمل صيغة المبني للمجهول الصحيحة (المضارع، جمع).\u2069",
             "question_es": "Completa la forma correcta del pasiva (presente, plural).",
             "answer": "werden"},
            "Die Briefe werden jeden Morgen zugestellt.", "werden", None, 1),
        hw_exercise(ex_counter + 7, ltlj, "choice", "grammar",
            {"de": "Ich weiß nicht, wo ___ Bahnhof ist.",
             "question_en": "Choose the correct verb position in the indirect question.",
             "question_ar": "\u2066اختر موضع الفعل الصحيح في السؤال غير المباشر.\u2069",
             "question_es": "Elige la posición correcta del verbo en la pregunta indirecta.",
             "options": ["der", "ist der", "der ist", "den"],
             "correct_index": 0},
            "Ich weiß nicht, wo der Bahnhof ist.", "der",
            ["der", "ist der", "der ist", "den"], 1),
    ]
    new_exercises.extend(gate_grammar_exs)
    ex_counter += 8

    # ---- Append ----
    b1_data["units"].append({
        "id": UNIT_ID,
        "level": "B1",
        "unit_number": 34,
        "title_de": "Goethe-Zertifikat B1 Prüfung",
        "title_en": "Goethe B1 Exam",
        "title_ar": "⁦امتحان غوته B1⁩",
        "title_es": "Examen Goethe B1",
        "topic_key": "b1_unit_50030",
        "sort_order": 10,
    })
    b1_data["lessons"].extend(new_lessons)
    b1_data["words"].extend(new_words)
    b1_data["learn_cards"].extend(new_cards)
    b1_data["exercises"].extend(new_exercises)

    with open(b1_path, "w", encoding="utf-8") as f:
        json.dump(b1_data, f, ensure_ascii=False, indent=2)

    print("Unit 34 built successfully!")
    print(f"  Lessons: {len(new_lessons)}")
    print(f"  Words: {len(new_words)}")
    print(f"  Cards: {len(new_cards)}")
    print(f"  Exercises: {len(new_exercises)}")
    print(f"  Total B1 now: {len(b1_data['units'])} units, "
          f"{len(b1_data['lessons'])} lessons, {len(b1_data['words'])} words")


if __name__ == "__main__":
    main()
