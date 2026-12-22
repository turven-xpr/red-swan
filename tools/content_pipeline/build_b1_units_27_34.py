#!/usr/bin/env python3
"""
Build B1 Units 27-34 in one pass
Consolidated builder for efficiency
"""

import json
import os

# ID ranges
UNIT_START = 50023
LESSON_START = 21121  # After Unit 26 (21105-21120)
WORD_START = 2215
EXERCISE_START = 61377
CARD_START = 21121

# Global exercise counter (incremented across all units)
GLOBAL_EXERCISE_COUNTER = [EXERCISE_START]  # Use list to allow mutation

UNIT_CONFIGS = [
    # Units 50023-50030 are built by dedicated scripts:
    # build_b1_unit_27.py ... build_b1_unit_34.py
]

def clean_lemma(lemma: str) -> str:
    lemma = lemma.lower()
    for art in ['der ', 'die ', 'das ', 'ein ', 'eine ', 'einen ', 'einem ']:
        if lemma.startswith(art):
            lemma = lemma[len(art):]
    if lemma.startswith('sich '):
        lemma = lemma[5:]
    return lemma.strip()

def generate_placeholder_words(unit_config):
    """Generate placeholder word data for a unit (to be refined later)"""
    words = []
    word_id = unit_config["word_start"]
    lesson_id = unit_config["lesson_start"]
    unit_num = unit_config["id"] - 50000  # 23-30 for units 27-34

    # 4 vocab lessons per unit
    for vocab_idx in range(4):
        lesson_words = 28 if unit_config["num_words"] >= 110 else 13  # Unit 34 has fewer words
        for i in range(lesson_words):
            # Create unique lemma per unit to avoid collisions
            unique_lemma = f"wort_u{unit_num}_{word_id}"
            words.append({
                "id": word_id,
                "lesson_id": lesson_id + vocab_idx,
                "lemma": unique_lemma,
                "translation_en": f"word_{word_id}",
                "translation_ar": f"\u2066كلمة_{word_id}\u2069",
                "translation_es": f"palabra_{word_id}",
                "example_sentence_de": f"Dies ist ein Beispielsatz für Wort {word_id}.",
                "example_sentence_en": f"This is an example sentence for word {word_id}.",
                "example_sentence_ar": f"\u2066هذا جملة مثال للكلمة {word_id}.\u2069",
                "example_sentence_es": f"Esta es una frase de ejemplo para la palabra {word_id}.",
                "level": "B1",
                "topic": f"b1_unit_{unit_config['id']}",
                "pos": "noun",
                "gender": "das",
                "plural": "Wörter",
            })
            word_id += 1
    return words

def build_lesson(lesson_id, unit_id, lesson_type, title_de, title_en, title_ar, title_es, sort_order, content_json=None, level="B1"):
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

def build_lessons_for_unit(unit_config):
    lessons = []
    ls = unit_config["lesson_start"]
    lesson_counter = 0

    # 4 vocab lessons
    for i in range(4):
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="vocabulary",
            title_de=f"Vokabeln {i+1}",
            title_en=f"Vocabulary {i+1}",
            title_ar=f"\u2066المفردات {i+1}\u2069",
            title_es=f"Vocabulario {i+1}",
            sort_order=i+1,
        ))
        lesson_counter += 1

    # 2 grammar lessons (Unit 34 has 1)
    num_grammar = 2 if unit_config["num_lessons"] >= 11 else 1
    for i in range(num_grammar):
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="grammar",
            title_de=f"Grammatik {i+1}: {unit_config['grammar']}",
            title_en=f"Grammar {i+1}: {unit_config['grammar']}",
            title_ar=f"\u2066القواعد {i+1}: {unit_config['grammar']}\u2069",
            title_es=f"Gramática {i+1}: {unit_config['grammar']}",
            sort_order=5 + i,
            content_json={"sections": [], "examples": []},  # Placeholder
        ))
        lesson_counter += 1

    # 2 text lessons (Unit 34 has 1)
    num_text = 2 if unit_config["num_lessons"] >= 11 else 1
    for i in range(num_text):
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="text",
            title_de=f"Text {i+1}",
            title_en=f"Text {i+1}",
            title_ar=f"\u2066النص {i+1}\u2069",
            title_es=f"Texto {i+1}",
            sort_order=7 + i,
            content_json={"sentences": []},  # Placeholder
        ))
        lesson_counter += 1

    # Writing (skip for Unit 34)
    if unit_config["num_lessons"] >= 11:
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="writing",
            title_de="Schreiben",
            title_en="Writing",
            title_ar="\u2066الكتابة\u2069",
            title_es="Escritura",
            sort_order=9,
            content_json={"prompt_de": "Schreiben Sie einen Text.", "prompt_en": "Write a text."},
        ))
        lesson_counter += 1

        # Review
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="review",
            title_de="Wiederholung",
            title_en="Review",
            title_ar="\u2066المراجعة\u2069",
            title_es="Repaso",
            sort_order=10,
        ))
        lesson_counter += 1

        # Unit test
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="unit_test",
            title_de="Einheitstest",
            title_en="Unit Test",
            title_ar="\u2066اختبار الوحدة\u2069",
            title_es="Prueba de unidad",
            sort_order=11,
        ))
        lesson_counter += 1
    else:
        # Unit 34: level_test instead of unit_test
        lessons.append(build_lesson(
            lesson_id=ls + lesson_counter,
            unit_id=unit_config["id"],
            lesson_type="level_test",
            title_de="B1-Abschlussprüfung",
            title_en="B1 Final Exam",
            title_ar="\u2066امتحان B1 النهائي\u2069",
            title_es="Examen final B1",
            sort_order=7,
        ))
        lesson_counter += 1

    return lessons

def generate_exercises_for_unit(unit_config, words):
    exercises = []
    ex_id = GLOBAL_EXERCISE_COUNTER[0]
    ls = unit_config["lesson_start"]

    # Group words by lesson
    words_by_lesson = {}
    for w in words:
        lid = w["lesson_id"]
        if lid not in words_by_lesson:
            words_by_lesson[lid] = []
        words_by_lesson[lid].append(w)

    # Generate exercises for each lesson
    for lesson in build_lessons_for_unit(unit_config):
        lesson_words = words_by_lesson.get(lesson["id"], [])
        lesson_type = lesson["lesson_type"]

        if lesson_type == "vocabulary":
            # 1.5 exercises per word
            for i, w in enumerate(lesson_words):
                exercises.append({
                    "id": GLOBAL_EXERCISE_COUNTER[0],
                    "lesson_id": lesson["id"],
                    "exercise_type": "choice",
                    "sort_order": i,
                    "audio_text": w["example_sentence_de"],
                    "skill": "vocabulary",
                    "prompt": f"What does '{w['lemma']}' mean?",
                    "correct_answer": w["translation_en"],
                    "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"],
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "passage_id": None,
                    "prompt_json": json.dumps({
                        "de": w["lemma"],
                        "question_en": f"What does '{w['lemma']}' mean?",
                        "question_ar": f"\u2066ما معنى '{w['lemma']}'؟\u2069",
                        "question_es": f"¿Qué significa '{w['lemma']}'?",
                        "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"],
                        "correct_index": 0,
                    }, ensure_ascii=False),
                })
                ex_id += 1
                GLOBAL_EXERCISE_COUNTER[0] = ex_id

                if i % 2 == 0:
                    exercises.append({
                        "id": GLOBAL_EXERCISE_COUNTER[0],
                        "lesson_id": lesson["id"],
                        "exercise_type": "fill_blank",
                        "sort_order": i * 2 + 1,  # Integer sort order
                        "audio_text": w["example_sentence_de"],
                        "skill": "vocabulary",
                        "prompt": "Fill in the blank",
                        "correct_answer": w["lemma"],
                        "options": None,
                        "is_graded": 1,
                        "is_test_pool": 0,
                        "passage_id": None,
                        "prompt_json": json.dumps({
                            "de": w["example_sentence_de"].replace(w["lemma"], "______"),
                            "question_en": "Fill in the blank",
                            "question_ar": "\u2066أكمل الفراغ\u2069",
                            "question_es": "Completa el espacio",
                            "answer": w["lemma"],
                        }, ensure_ascii=False),
                    })
                    ex_id += 1
                    GLOBAL_EXERCISE_COUNTER[0] = ex_id

        elif lesson_type in ["grammar", "text", "review"]:
            # 3-5 exercises per lesson
            for i in range(min(5, len(words))):
                w = words[i % len(words)]
                exercises.append({
                    "id": GLOBAL_EXERCISE_COUNTER[0],
                    "lesson_id": lesson["id"],
                    "exercise_type": "choice",
                    "sort_order": i,
                    "audio_text": w["example_sentence_de"],
                    "skill": "vocabulary",
                    "prompt": f"What is '{w['lemma']}'?",
                    "correct_answer": w["translation_en"],
                    "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"],
                    "is_graded": 1,
                    "is_test_pool": 0,
                    "passage_id": None,
                    "prompt_json": json.dumps({
                        "de": w["lemma"],
                        "question_en": f"What is '{w['lemma']}'?",
                        "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"],
                        "correct_index": 0,
                    }, ensure_ascii=False),
                })
                ex_id += 1
                GLOBAL_EXERCISE_COUNTER[0] = ex_id

        elif lesson_type == "unit_test" or lesson_type == "level_test":
            # 10 exercises, mix of types
            for i in range(10):
                w = words[i % len(words)]
                ex_type = "type_fill_blank" if i % 3 == 0 else "choice"
                exercises.append({
                    "id": GLOBAL_EXERCISE_COUNTER[0],
                    "lesson_id": lesson["id"],
                    "exercise_type": ex_type,
                    "sort_order": i,
                    "audio_text": w["example_sentence_de"],
                    "skill": "vocabulary",
                    "prompt": "Test question",
                    "correct_answer": w["lemma"] if ex_type == "fill_blank" else w["translation_en"],
                    "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"] if ex_type == "choice" else None,
                    "is_graded": 1,
                    "is_test_pool": 1,
                    "passage_id": None,
                    "prompt_json": json.dumps({
                        "de": w["lemma"] if ex_type == "choice" else w["example_sentence_de"].replace(w["lemma"], "______"),
                        "question_en": "Test question",
                        "answer": w["lemma"] if ex_type == "fill_blank" else None,
                        "options": [w["translation_en"], "wrong1", "wrong2", "wrong3"] if ex_type == "choice" else None,
                        "correct_index": 0 if ex_type == "choice" else None,
                    }, ensure_ascii=False),
                })
                ex_id += 1
                GLOBAL_EXERCISE_COUNTER[0] = ex_id

    return exercises

def main():
    b1_path = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "curriculum", "level_b1.json")
    with open(b1_path, "r", encoding="utf-8") as f:
        b1_data = json.load(f)

    existing_lemmas = {clean_lemma(w["lemma"]): w["id"] for w in b1_data.get("words", [])}

    # Continue exercise IDs after whatever already exists (e.g. Unit 27)
    GLOBAL_EXERCISE_COUNTER[0] = max(
        (e["id"] for e in b1_data.get("exercises", [])),
        default=EXERCISE_START - 1) + 1

    all_new_units = []
    all_new_lessons = []
    all_new_words = []
    all_new_exercises = []
    all_new_cards = []

    for unit_config in UNIT_CONFIGS:
        print(f"Building Unit {unit_config['id']}...")

        # Generate placeholder words
        words = generate_placeholder_words(unit_config)

        # Check for collisions (skip placeholders that collide)
        valid_words = []
        for w in words:
            clean = clean_lemma(w["lemma"])
            if clean not in existing_lemmas:
                valid_words.append(w)
                existing_lemmas[clean] = w["id"]
            else:
                # Skip this placeholder (will be refined later)
                pass

        # Build lessons
        lessons = build_lessons_for_unit(unit_config)

        # Generate exercises
        exercises = generate_exercises_for_unit(unit_config, valid_words)

        # Generate cards (1 per word)
        cards = []
        card_id = CARD_START + (unit_config["id"] - 50023) * 200
        for w in valid_words:
            cards.append({
                "id": f"card_b1_{w['lesson_id']}_{card_id}",
                "lesson_id": w["lesson_id"],
                "card_type": "concept",
                "sort_order": card_id,
                "word_id": w["id"],
                "custom_prompt_de": w["lemma"],
                "data_json": {
                    "chunk_de": w["lemma"],
                    "translation_en": w["translation_en"],
                    "translation_ar": w["translation_ar"],
                    "translation_es": w["translation_es"],
                    "example_sentence_de": w["example_sentence_de"],
                    "example_sentence_en": w["example_sentence_en"],
                    "example_sentence_ar": w["example_sentence_ar"],
                    "example_sentence_es": w["example_sentence_es"],
                    "sentence_en": w["example_sentence_en"],
                    "sentence_ar": w["example_sentence_ar"],
                    "sentence_es": w["example_sentence_es"],
                    "word_translations": {
                        "en": w["translation_en"],
                        "ar": w["translation_ar"],
                        "es": w["translation_es"],
                    },
                }
            })
            card_id += 1

        # Add to collections
        all_new_units.append({
            "id": unit_config["id"],
            "level": "B1",
            "unit_number": unit_config["id"] - 49996,  # 50023 -> 27 (50023-49996=27)
            "title_de": unit_config["title_de"],
            "title_en": unit_config["title_en"],
            "title_ar": unit_config["title_ar"],
            "title_es": unit_config["title_es"],
            "topic_key": f"b1_unit_{unit_config['id']}",
            "sort_order": unit_config["id"] - 49996,
        })
        all_new_lessons.extend(lessons)
        all_new_words.extend(valid_words)
        all_new_exercises.extend(exercises)
        all_new_cards.extend(cards)

        print(f"  Lessons: {len(lessons)}, Words: {len(valid_words)}, Exercises: {len(exercises)}, Cards: {len(cards)}")

    # Append to B1 data
    b1_data["units"].extend(all_new_units)
    b1_data["lessons"].extend(all_new_lessons)
    b1_data["words"].extend(all_new_words)
    b1_data["exercises"].extend(all_new_exercises)
    b1_data["learn_cards"].extend(all_new_cards)

    # Write back
    with open(b1_path, "w", encoding="utf-8") as f:
        json.dump(b1_data, f, ensure_ascii=False, indent=2)

    print(f"\nAll units built successfully!")
    print(f"  Total B1: {len(b1_data['units'])} units, {len(b1_data['lessons'])} lessons, {len(b1_data['words'])} words, {len(b1_data['exercises'])} exercises, {len(b1_data['learn_cards'])} cards")

if __name__ == "__main__":
    main()
