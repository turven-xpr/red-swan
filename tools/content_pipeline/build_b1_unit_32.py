#!/usr/bin/env python3
"""
Build B1 Unit 32: Beziehungen, Gefühle & Kommunikation
Grammar: Konjunktiv II Formen
4 vocab lessons, 2 grammar lessons, 2 text lessons, 1 writing, 1 review, 1 unit_test
"""

import json
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
from b1_unit32_words import UNIT32_WORDS
from b1_unit32_content import (
    GRAMMAR_LESSONS, TEXT_LESSONS, WRITING_LESSON,
    REVIEW_LESSON, UNIT_TEST_LESSON
)

# IDs
UNIT_ID = 50028
LESSON_START = 21180  # After Unit 31 (21169-21179)
WORD_START = 2775     # After Unit 31 words (2663-2774)
EXERCISE_START = 61377
CARD_START = 21180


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

    all_words = UNIT32_WORDS
    new_words, new_cards, new_lessons, new_exercises = [], [], [], []

    words_by_lesson = {}
    for w in all_words:
        words_by_lesson.setdefault(w["lesson_id"], []).append(w)

    vocab_lesson_ids = [21180, 21181, 21182, 21183]
    lesson_titles = {
        21180: ("Beziehungen & Partnerschaft", "Relationships & Partnership",
                "العلاقات والشراكة", "Relaciones y pareja"),
        21181: ("Gefühle & Emotionen", "Feelings & Emotions",
                "المشاعر والانفعالات", "Sentimientos y emociones"),
        21182: ("Kommunikation & Konflikte", "Communication & Conflicts",
                "التواصل والنزاعات", "Comunicación y conflictos"),
        21183: ("Zusammenleben & Nachbarschaft", "Living Together & Neighborhood",
                "العيش المشترك والحي", "Convivencia y vecindario"),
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

    # ---- Grammar lessons (21184, 21185) ----
    grammar_ids = [21184, 21185]
    for i, glid in enumerate(grammar_ids):
        content = GRAMMAR_LESSONS[glid]
        new_lessons.append(build_lesson(
            lesson_id=glid, unit_id=UNIT_ID, lesson_type="grammar",
            title_de=content["title_de"], title_en=content["title_en"],
            title_ar=content["title_ar"], title_es=content["title_es"],
            content_json=content["content_json"], sort_order=5 + i))

    # Hand-written Konjunktiv II (würde) exercises for lesson 21184
    conj1_exs = [
        hw_exercise(ex_counter, 21184, "choice", "grammar",
            {"de": "Ich ___ dich gerne einladen.",
             "question_en": "Choose the correct Konjunktiv II form of 'werden'.",
             "question_ar": "⁦اختر صيغة Konjunktiv II الصحيحة من werden.⁩",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'werden'.",
             "options": ["würde", "wird", "worde", "werde"],
             "correct_index": 0},
            "Ich würde dich gerne einladen.", "würde",
            ["würde", "wird", "worde", "werde"]),
        hw_exercise(ex_counter + 1, 21184, "type_fill_blank", "grammar",
            {"de": "Wir ___ uns über Hilfe freuen.",
             "question_en": "Fill in the Konjunktiv II form of 'werden' (wir).",
             "question_ar": "⁦أكمل صيغة Konjunktiv II من werden (wir).⁩",
             "question_es": "Completa la forma de Konjunktiv II de 'werden' (wir).",
             "answer": "würden"},
            "Wir würden uns über Hilfe freuen.", "würden", None),
        hw_exercise(ex_counter + 2, 21184, "choice", "grammar",
            {"de": "Du ___ mehr Zeit haben, wenn du nicht arbeitest.",
             "question_en": "Choose the correct Konjunktiv II form of 'werden' (du).",
             "question_ar": "⁦اختر صيغة Konjunktiv II الصحيحة من werden (du).⁩",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'werden' (du).",
             "options": ["würdest", "würde", "werdest", "würdet"],
             "correct_index": 0},
            "Du würdest mehr Zeit haben, wenn du nicht arbeitest.", "würdest",
            ["würdest", "würde", "werdest", "würdet"]),
        hw_exercise(ex_counter + 3, 21184, "type_fill_blank", "grammar",
            {"de": "Er ___ gerne mitkommen, aber er ist krank.",
             "question_en": "Fill in the Konjunktiv II form of 'werden' (er).",
             "question_ar": "⁦أكمل صيغة Konjunktiv II من werden (er).⁩",
             "question_es": "Completa la forma de Konjunktiv II de 'werden' (er).",
             "answer": "würde"},
            "Er würde gerne mitkommen, aber er ist krank.", "würde", None),
    ]
    new_exercises.extend(conj1_exs)
    ex_counter += 4

    # Hand-written Konjunktiv II (irregular forms) exercises for lesson 21185
    conj2_exs = [
        hw_exercise(ex_counter, 21185, "choice", "grammar",
            {"de": "Ich ___ dir helfen.",
             "question_en": "Choose the correct Konjunktiv II form of 'können'.",
             "question_ar": "⁦اختر صيغة Konjunktiv II الصحيحة من können.⁩",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'können'.",
             "options": ["könnte", "kann", "konnte", "würde"],
             "correct_index": 0},
            "Ich könnte dir helfen.", "könnte",
            ["könnte", "kann", "konnte", "würde"]),
        hw_exercise(ex_counter + 1, 21185, "type_fill_blank", "grammar",
            {"de": "Wir ___ früher losfahren.",
             "question_en": "Fill in the Konjunktiv II form of 'müssen' (wir).",
             "question_ar": "⁦أكمل صيغة Konjunktiv II من müssen (wir).⁩",
             "question_es": "Completa la forma de Konjunktiv II de 'müssen' (wir).",
             "answer": "müssten"},
            "Wir müssten früher losfahren.", "müssten", None),
        hw_exercise(ex_counter + 2, 21185, "choice", "grammar",
            {"de": "Ich ___ nicht, was ich tun soll.",
             "question_en": "Choose the correct Konjunktiv II form of 'wissen'.",
             "question_ar": "⁦اختر صيغة Konjunktiv II الصحيحة من wissen.⁩",
             "question_es": "Elige la forma correcta de Konjunktiv II de 'wissen'.",
             "options": ["wüsste", "weiß", "wusste", "wisse"],
             "correct_index": 0},
            "Ich wüsste nicht, was ich tun soll.", "wüsste",
            ["wüsste", "weiß", "wusste", "wisse"]),
        hw_exercise(ex_counter + 3, 21185, "type_fill_blank", "grammar",
            {"de": "Wenn ich reich ___, würde ich reisen.",
             "question_en": "Fill in the Konjunktiv II form of 'sein'.",
             "question_ar": "⁦أكمل صيغة Konjunktiv II من sein.⁩",
             "question_es": "Completa la forma de Konjunktiv II de 'sein'.",
             "answer": "wäre"},
            "Wenn ich reich wäre, würde ich reisen.", "wäre", None),
    ]
    new_exercises.extend(conj2_exs)
    ex_counter += 4

    # ---- Text lessons (21186, 21187) ----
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

    # ---- Writing lesson (21188) ----
    wlid, wcontent = list(WRITING_LESSON.items())[0]
    new_lessons.append(build_lesson(
        lesson_id=wlid, unit_id=UNIT_ID, lesson_type="writing",
        title_de=wcontent["title_de"], title_en=wcontent["title_en"],
        title_ar=wcontent["title_ar"], title_es=wcontent["title_es"],
        content_json=wcontent["content_json"], sort_order=9))

    # ---- Review lesson (21189) ----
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

    # ---- Unit test (21190) ----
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
        "unit_number": 32,
        "title_de": "Beziehungen, Gefühle & Kommunikation",
        "title_en": "Relationships, Feelings & Communication",
        "title_ar": "\u2066العلاقات والمشاعر والتواصل\u2069",
        "title_es": "Relaciones, sentimientos y comunicación",
        "topic_key": "b1_unit_50028",
        "sort_order": 8,
    })
    b1_data["lessons"].extend(new_lessons)
    b1_data["words"].extend(new_words)
    b1_data["learn_cards"].extend(new_cards)
    b1_data["exercises"].extend(new_exercises)

    with open(b1_path, "w", encoding="utf-8") as f:
        json.dump(b1_data, f, ensure_ascii=False, indent=2)

    print("Unit 32 built successfully!")
    print(f"  Lessons: {len(new_lessons)}")
    print(f"  Words: {len(new_words)}")
    print(f"  Cards: {len(new_cards)}")
    print(f"  Exercises: {len(new_exercises)}")
    print(f"  Total B1 now: {len(b1_data['units'])} units, "
          f"{len(b1_data['lessons'])} lessons, {len(b1_data['words'])} words")


if __name__ == "__main__":
    main()
