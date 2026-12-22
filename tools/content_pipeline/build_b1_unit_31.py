#!/usr/bin/env python3
"""
Build B1 Unit 31: Technik, Internet & Digitale Welt
Grammar: Relativsätze + indirekte Fragen
4 vocab lessons, 2 grammar lessons, 2 text lessons, 1 writing, 1 review, 1 unit_test
"""

import json
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
from b1_unit31_words import UNIT31_WORDS
from b1_unit31_content import (
    GRAMMAR_LESSONS, TEXT_LESSONS, WRITING_LESSON,
    REVIEW_LESSON, UNIT_TEST_LESSON
)

# IDs
UNIT_ID = 50027
LESSON_START = 21169  # After Unit 30 (21158-21168)
WORD_START = 2663     # After Unit 30 words (2551-2662)
EXERCISE_START = 61377
CARD_START = 21169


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

    all_words = UNIT31_WORDS
    new_words, new_cards, new_lessons, new_exercises = [], [], [], []

    words_by_lesson = {}
    for w in all_words:
        words_by_lesson.setdefault(w["lesson_id"], []).append(w)

    vocab_lesson_ids = [21169, 21170, 21171, 21172]
    lesson_titles = {
        21169: ("Hardware & Geräte", "Hardware & Devices",
                "الأجهزة والعتاد", "Hardware y dispositivos"),
        21170: ("Software & Programmierung", "Software & Programming",
                "البرمجيات والبرمجة", "Software y programación"),
        21171: ("Soziale Medien & Datenschutz", "Social Media & Data Protection",
                "وسائل التواصل الاجتماعي وحماية البيانات", "Redes sociales y protección de datos"),
        21172: ("Digitale Welt & Sicherheit", "Digital World & Security",
                "العالم الرقمي والأمان", "Mundo digital y seguridad"),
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
                "topic": "b1_unit_50027",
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

    # ---- Grammar lessons (21173, 21174) ----
    grammar_ids = [21173, 21174]
    for i, glid in enumerate(grammar_ids):
        content = GRAMMAR_LESSONS[glid]
        new_lessons.append(build_lesson(
            lesson_id=glid, unit_id=UNIT_ID, lesson_type="grammar",
            title_de=content["title_de"], title_en=content["title_en"],
            title_ar=content["title_ar"], title_es=content["title_es"],
            content_json=content["content_json"], sort_order=5 + i))

    # Hand-written Relativsatz exercises for lesson 21173
    rel_exs = [
        hw_exercise(ex_counter, 21173, "choice", "grammar",
            {"de": "Der Computer, ___ ich gekauft habe, ist sehr schnell.",
             "question_en": "Choose the correct relative pronoun (accusative, masculine).",
             "question_ar": "⁦اختر ضمير الوصل الصحيح (منصوب، مذكر).⁩",
             "question_es": "Elige el pronombre relativo correcto (acusativo, masculino).",
             "options": ["den", "der", "dem", "des"],
             "correct_index": 0},
            "Der Computer, den ich gekauft habe, ist sehr schnell.", "den",
            ["den", "der", "dem", "des"]),
        hw_exercise(ex_counter + 1, 21173, "choice", "grammar",
            {"de": "Die App, ___ ich nutze, ist kostenlos.",
             "question_en": "Choose the correct relative pronoun (nominative, feminine).",
             "question_ar": "⁦اختر ضمير الوصل الصحيح (مرفوع، مؤنث).⁩",
             "question_es": "Elige el pronombre relativo correcto (nominativo, femenino).",
             "options": ["die", "den", "dem", "der"],
             "correct_index": 0},
            "Die App, die ich nutze, ist kostenlos.", "die",
            ["die", "den", "dem", "der"]),
        hw_exercise(ex_counter + 2, 21173, "type_fill_blank", "grammar",
            {"de": "Der Hacker, ___ die Daten gestohlen hat, wurde gefasst.",
             "question_en": "Fill in the relative pronoun (nominative, masculine).",
             "question_ar": "⁦أكمل ضمير الوصل (مرفوع، مذكر).⁩",
             "question_es": "Completa el pronombre relativo (nominativo, masculino).",
             "answer": "der"},
            "Der Hacker, der die Daten gestohlen hat, wurde gefasst.", "der", None),
        hw_exercise(ex_counter + 3, 21173, "choice", "grammar",
            {"de": "Das Kind, ___ spielt, ist sehr süß.",
             "question_en": "Choose the correct relative pronoun (nominative, neuter).",
             "question_ar": "⁦اختر ضمير الوصل الصحيح (مرفوع، محايد).⁩",
             "question_es": "Elige el pronombre relativo correcto (nominativo, neutro).",
             "options": ["das", "der", "die", "den"],
             "correct_index": 0},
            "Das Kind, das spielt, ist sehr süß.", "das",
            ["das", "der", "die", "den"]),
    ]
    new_exercises.extend(rel_exs)
    ex_counter += 4

    # Hand-written indirekte Fragen exercises for lesson 21174
    ind_exs = [
        hw_exercise(ex_counter, 21174, "type_fill_blank", "grammar",
            {"de": "Ich weiß nicht, ___ er kommt.",
             "question_en": "Complete the indirect yes/no question.",
             "question_ar": "⁦أكمل السؤال غير المباشر بنعم/لا.⁩",
             "question_es": "Completa la pregunta indirecta de sí/no.",
             "answer": "ob"},
            "Ich weiß nicht, ob er kommt.", "ob", None),
        hw_exercise(ex_counter + 1, 21174, "type_fill_blank", "grammar",
            {"de": "Sie fragte, ___ der Bahnhof ist.",
             "question_en": "Complete the indirect wh-question.",
             "question_ar": "⁦أكمل السؤال غير المباشر بـ WH.⁩",
             "question_es": "Completa la pregunta indirecta WH.",
             "answer": "wo"},
            "Sie fragte, wo der Bahnhof ist.", "wo", None),
        hw_exercise(ex_counter + 2, 21174, "choice", "grammar",
            {"de": "___ weiß ich nicht, wann der Film anfängt.",
             "question_en": "Choose the correct question word for indirect question.",
             "question_ar": "⁦اختر أداة السؤال الصحيحة للسؤال غير المباشر.⁩",
             "question_es": "Elige la palabra interrogativa correcta.",
             "options": ["Ich", "Wer", "Was", "Wie"],
             "correct_index": 0},
            "Ich weiß nicht, wann der Film anfängt.", "Ich",
            ["Ich", "Wer", "Was", "Wie"]),
        hw_exercise(ex_counter + 3, 21174, "choice", "grammar",
            {"de": "Which is the correct indirect question?",
             "question_en": "Choose the correct indirect question.",
             "question_ar": "⁦اختر السؤال غير المباشر الصحيح.⁩",
             "question_es": "Elige la pregunta indirecta correcta.",
             "options": [
                 "Ich weiß nicht, ob er kommt.",
                 "Ich weiß nicht, kommt er ob.",
                 "Ich ob weiß nicht er kommt.",
                 "Ich weiß ob nicht er kommt."],
             "correct_index": 0},
            "Ich weiß nicht, ob er kommt.",
            "Ich weiß nicht, ob er kommt.",
            ["Ich weiß nicht, ob er kommt.",
             "Ich weiß nicht, kommt er ob.",
             "Ich ob weiß nicht er kommt.",
             "Ich weiß ob nicht er kommt."]),
    ]
    new_exercises.extend(ind_exs)
    ex_counter += 4

    # ---- Text lessons (21175, 21176) ----
    for i, (tlid, content) in enumerate(TEXT_LESSONS.items()):
        new_lessons.append(build_lesson(
            lesson_id=tlid, unit_id=UNIT_ID, lesson_type="text",
            title_de=content["title_de"], title_en=content["title_en"],
            title_ar=content["title_ar"], title_es=content["title_es"],
            content_json=content["content_json"], sort_order=7 + i))
        # Comprehension exercises drawn from unit words
        for j in range(3):
            w = all_words[(tlid + j) % len(all_words)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter, lesson_id=tlid, word=w,
                ex_type="choice", index=j))
            ex_counter += 1

    # ---- Writing lesson (21177) ----
    wlid, wcontent = list(WRITING_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=wlid, unit_id=UNIT_ID, lesson_type="writing",
        title_de=wcontent["title_de"], title_en=wcontent["title_en"],
        title_ar=wcontent["title_ar"], title_es=wcontent["title_es"],
        content_json=wcontent["content_json"], sort_order=9))

    # ---- Review lesson (21178) ----
    rlid, rcontent = list(REVIEW_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=rlid, unit_id=UNIT_ID, lesson_type="review",
        title_de=rcontent["title_de"], title_en=rcontent["title_en"],
        title_ar=rcontent["title_ar"], title_es=rcontent["title_es"],
        content_json=rcontent["content_json"], sort_order=10))
    for j in range(5):
        w = all_words[j % len(all_words)]
        new_exercises.append(generate_exercise(
            ex_id=ex_counter, lesson_id=rlid, word=w,
            ex_type="choice", index=j))
        ex_counter += 1

    # ---- Unit test (21179) ----
    utlid, utcontent = list(UNIT_TEST_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=utlid, unit_id=UNIT_ID, lesson_type="unit_test",
        title_de=utcontent["title_de"], title_en=utcontent["title_en"],
        title_ar=utcontent["title_ar"], title_es=utcontent["title_es"],
        content_json=utcontent["content_json"], sort_order=11))
    for j in range(10):
        w = all_words[j % len(all_words)]
        ex_type = "type_fill_blank" if j % 3 == 0 else "choice"
        new_exercises.append(generate_exercise(
            ex_id=ex_counter, lesson_id=utlid, word=w,
            ex_type=ex_type, index=j, is_test_pool=1))
        ex_counter += 1

    # ---- Append ----
    b1_data["units"].append({
        "id": UNIT_ID,
        "level": "B1",
        "unit_number": 31,
        "title_de": "Technik, Internet & Digitale Welt",
        "title_en": "Technology, Internet & Digital World",
        "title_ar": "\u2066التكنولوجيا والإنترنت والعالم الرقمي\u2069",
        "title_es": "Tecnología, internet y mundo digital",
        "topic_key": "b1_unit_50027",
        "sort_order": 7,
    })
    b1_data["lessons"].extend(new_lessons)
    b1_data["words"].extend(new_words)
    b1_data["learn_cards"].extend(new_cards)
    b1_data["exercises"].extend(new_exercises)

    with open(b1_path, "w", encoding="utf-8") as f:
        json.dump(b1_data, f, ensure_ascii=False, indent=2)

    print("Unit 31 built successfully!")
    print(f"  Lessons: {len(new_lessons)}")
    print(f"  Words: {len(new_words)}")
    print(f"  Cards: {len(new_cards)}")
    print(f"  Exercises: {len(new_exercises)}")
    print(f"  Total B1 now: {len(b1_data['units'])} units, "
          f"{len(b1_data['lessons'])} lessons, {len(b1_data['words'])} words")


if __name__ == "__main__":
    main()
