#!/usr/bin/env python3
"""
Build B1 Unit 26: Ausbildung, Studium & Weiterbildung
4 grammar lessons (Adjektivdeklination: nom/akk, dativ, nullartikel, komparativ)
4 vocab lessons, 2 text lessons, 1 writing, 1 review, 1 unit_test
"""

import json
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
from b1_unit26_words_a import WORDS_A
from b1_unit26_words_b import WORDS_B
from b1_unit26_content import (
    GRAMMAR_LESSONS, TEXT_LESSONS, WRITING_LESSON,
    REVIEW_LESSON, UNIT_TEST_LESSON
)

# IDs
UNIT_ID = 50022
LESSON_START = 21112  # After Unit 25 (21101-21111)
WORD_START = 2103
EXERCISE_START = 61184
CARD_START = 21112

def clean_lemma(lemma: str) -> str:
    """Strip article and 'sich' for dedup checking."""
    lemma = lemma.lower()
    for art in ['der ', 'die ', 'das ', 'ein ', 'eine ', 'einen ', 'einem ']:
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

def build_card(card_id: int, word_id: int, lesson_id: int, lemma: str, gender: str, pos: str, plural: str, ex_de: str, ex_en: str, ex_ar: str, ex_es: str, trans_en: str, trans_ar: str, trans_es: str) -> dict:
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

def generate_exercise(ex_id: int, lesson_id: int, word: dict, ex_type: str, index: int, is_test_pool: int = 0) -> dict:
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
        "options": [trans_en, "incorrect option 1", "incorrect option 2", "incorrect option 3"],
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
            "options": [trans_en, "incorrect option 1", "incorrect option 2", "incorrect option 3"],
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
    elif ex_type == "fill_blank":
        # Create a simple gap in the example sentence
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

def main():
    # Load existing level_b1.json
    b1_path = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "curriculum", "level_b1.json")
    with open(b1_path, "r", encoding="utf-8") as f:
        b1_data = json.load(f)

    # Get current max IDs
    existing_words = {w["id"] for w in b1_data.get("words", [])}
    existing_lessons = {l["id"] for l in b1_data.get("lessons", [])}
    existing_exercises = {e["id"] for e in b1_data.get("exercises", [])}
    existing_cards = {c["id"] for c in b1_data.get("learn_cards", [])}

    # Check for lemma collisions
    existing_lemmas = {clean_lemma(w["lemma"]): w["id"] for w in b1_data.get("words", [])}

    all_words = WORDS_A + WORDS_B
    new_words = []
    new_cards = []
    new_lessons = []
    new_exercises = []

    ex_counter = EXERCISE_START
    card_counter = CARD_START

    # Group words by lesson
    words_by_lesson = {}
    for w in all_words:
        lid = w["lesson_id"]
        if lid not in words_by_lesson:
            words_by_lesson[lid] = []
        words_by_lesson[lid].append(w)

    # Create vocab lessons
    for lesson_id in [21112, 21113, 21114, 21115]:
        lesson_words = words_by_lesson.get(lesson_id, [])
        lesson_sort = (lesson_id - LESSON_START) + 1

        new_lessons.append(build_lesson(
            lesson_id=lesson_id,
            unit_id=UNIT_ID,
            lesson_type="vocabulary",
            title_de=f"Vokabeln {lesson_id - 21104}",
            title_en=f"Vocabulary {lesson_id - 21104}",
            title_ar=f"\u2066المفردات {lesson_id - 21104}\u2069",
            title_es=f"Vocabulario {lesson_id - 2114}",
            sort_order=lesson_sort,
        ))

        # Create words and cards
        for w in lesson_words:
            wid = w["id"]
            lemma = w["lemma"]
            clean = clean_lemma(lemma)

            if clean in existing_lemmas:
                print(f"WARNING: Lemma collision: '{lemma}' (clean: '{clean}') with existing word {existing_lemmas[clean]}")
                continue

            # Determine pos and gender from lemma
            lemma_lower = lemma.lower()
            if lemma_lower.startswith('der '):
                gender = 'der'
                pos = 'noun'
                plural = ''
            elif lemma_lower.startswith('die '):
                gender = 'die'
                pos = 'noun'
                plural = ''
            elif lemma_lower.startswith('das '):
                gender = 'das'
                pos = 'noun'
                plural = ''
            else:
                gender = None
                pos = 'verb'
                plural = ''

            new_words.append({
                "id": wid,
                "lemma": lemma,
                "gender": gender,
                "pos": pos,
                "plural": plural,
                "conjugation": None,
                "topic": "b1_unit_50022",
                "level": "B1",
                "translation_en": w["translation_en"],
                "translation_ar": w["translation_ar"],
                "translation_es": w["translation_es"],
                "is_ai_ar": 0,
                "frequency_rank": wid,
                "example_sentence_de": w["example_sentence_de"],
                "example_sentence_en": w["example_sentence_en"],
                "example_sentence_ar": w["example_sentence_ar"],
                "example_sentence_es": w["example_sentence_es"],
            })
            existing_lemmas[clean] = wid

            # Learn card
            new_cards.append(build_card(
                card_id=card_counter,
                word_id=wid,
                lesson_id=lesson_id,
                lemma=lemma,
                gender=gender,
                pos=pos,
                plural=plural,
                ex_de=w["example_sentence_de"],
                ex_en=w["example_sentence_en"],
                ex_ar=w["example_sentence_ar"],
                ex_es=w["example_sentence_es"],
                trans_en=w["translation_en"],
                trans_ar=w["translation_ar"],
                trans_es=w["translation_es"],
            ))
            card_counter += 1

        # Generate exercises (1.5 per word target)
        ex_types = ["choice", "match_pairs", "fill_blank", "repeat_prompt"]
        for i, w in enumerate(lesson_words):
            # Primary exercise
            ex_type = ex_types[i % len(ex_types)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter,
                lesson_id=lesson_id,
                word=w,
                ex_type=ex_type,
                index=i,
            ))
            ex_counter += 1

            # Meaning check for half the words
            if i % 2 == 0:
                new_exercises.append(generate_exercise(
                    ex_id=ex_counter,
                    lesson_id=lesson_id,
                    word=w,
                    ex_type="choice",
                    index=i * 2 + 1,  # Integer sort order
                ))
                ex_counter += 1

    # Grammar lessons (4 lessons)
    grammar_lessons = [21116, 21117, 21118, 21119]
    for i, glid in enumerate(grammar_lessons):
        content = GRAMMAR_LESSONS[glid]
        new_lessons.append(build_lesson(
            lesson_id=glid,
            unit_id=UNIT_ID,
            lesson_type="grammar",
            title_de=content["title_de"],
            title_en=content["title_en"],
            title_ar=content["title_ar"],
            title_es=content["title_es"],
            content_json=content["content_json"],
            sort_order=5 + i,
        ))

        # Generate grammar exercises (hand-written would go here; for now generate from adjacent vocab)
        # Using last few words for grammar context
        if i < len(all_words):
            w = all_words[-(i+1)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter,
                lesson_id=glid,
                word=w,
                ex_type="fill_blank",
                index=0,
            ))
            ex_counter += 1

    # Text lessons
    for i, (tlid, content) in enumerate(TEXT_LESSONS.items()):
        new_lessons.append(build_lesson(
            lesson_id=tlid,
            unit_id=UNIT_ID,
            lesson_type="text",
            title_de=content["title_de"],
            title_en=content["title_en"],
            title_ar=content["title_ar"],
            title_es=content["title_es"],
            content_json=content["content_json"],
            sort_order=9 + i,
        ))

        # Text comprehension exercises
        for j in range(3):
            w = all_words[j % len(all_words)]
            new_exercises.append(generate_exercise(
                ex_id=ex_counter,
                lesson_id=tlid,
                word=w,
                ex_type="choice",
                index=j,
            ))
            ex_counter += 1

    # Writing lesson
    wlid, wcontent = list(WRITING_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=wlid,
        unit_id=UNIT_ID,
        lesson_type="writing",
        title_de=wcontent["title_de"],
        title_en=wcontent["title_en"],
        title_ar=wcontent["title_ar"],
        title_es=wcontent["title_es"],
        content_json=wcontent["content_json"],
        sort_order=11,
    ))

    # Review lesson
    rlid, rcontent = list(REVIEW_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=rlid,
        unit_id=UNIT_ID,
        lesson_type="review",
        title_de=rcontent["title_de"],
        title_en=rcontent["title_en"],
        title_ar=rcontent["title_ar"],
        title_es=rcontent["title_es"],
        content_json=rcontent["content_json"],
        sort_order=12,
    ))

    # Review exercises
    for j in range(5):
        w = all_words[j % len(all_words)]
        new_exercises.append(generate_exercise(
            ex_id=ex_counter,
            lesson_id=rlid,
            word=w,
            ex_type="choice",
            index=j,
        ))
        ex_counter += 1

    # Unit test
    utlid, utcontent = list(UNIT_TEST_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=utlid,
        unit_id=UNIT_ID,
        lesson_type="unit_test",
        title_de=utcontent["title_de"],
        title_en=utcontent["title_en"],
        title_ar=utcontent["title_ar"],
        title_es=utcontent["title_es"],
        content_json=utcontent["content_json"],
        sort_order=13,
    ))

    # Unit test exercises (mix of types, includes fill_blank)
    for j in range(10):
        w = all_words[j % len(all_words)]
        ex_type = "type_fill_blank" if j % 3 == 0 else "choice"
        new_exercises.append(generate_exercise(
            ex_id=ex_counter,
            lesson_id=utlid,
            word=w,
            ex_type=ex_type,
            index=j,
            is_test_pool=1,  # Mark as test pool for unit test
        ))
        ex_counter += 1

    # Append to existing data
    b1_data["units"].append({
        "id": UNIT_ID,
        "level": "B1",
        "unit_number": 26,
        "title_de": "Ausbildung, Studium & Weiterbildung",
        "title_en": "Education, University & Training",
        "title_ar": "\u2066التعليم والتدريب المهني والتطوير\u2069",
        "title_es": "Formación, universidad y especialización",
        "topic_key": "b1_unit_50022",
        "sort_order": 2,
    })
    b1_data["lessons"].extend(new_lessons)
    b1_data["words"].extend(new_words)
    b1_data["learn_cards"].extend(new_cards)
    b1_data["exercises"].extend(new_exercises)

    # Write back
    with open(b1_path, "w", encoding="utf-8") as f:
        json.dump(b1_data, f, ensure_ascii=False, indent=2)

    print(f"Unit 26 built successfully!")
    print(f"  Lessons: {len(new_lessons)}")
    print(f"  Words: {len(new_words)}")
    print(f"  Cards: {len(new_cards)}")
    print(f"  Exercises: {len(new_exercises)}")
    print(f"  Total B1 now: {len(b1_data['units'])} units, {len(b1_data['lessons'])} lessons, {len(b1_data['words'])} words")

if __name__ == "__main__":
    main()
