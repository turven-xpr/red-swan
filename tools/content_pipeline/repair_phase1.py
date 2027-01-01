"""Phase 1 Curriculum Repair Script (isolated, deterministic, scalable).

Fixes verified data quality issues without hardcoded per-item overrides:
1. B1 (`assets/curriculum/level_b1.json`):
   - Converts plain-string `prompt` fields to the standard localized JSON schema
     (`de` / `gender` / `sentence_de`, `question_en`, `question_ar`, `question_es`).
   - Replaces placeholder distractor options ("incorrect option 1..3") with real
     translations sampled deterministically from the curriculum `words` table
     (preferring same unit/topic and same part of speech).
   - Reclassifies mislabeled `type_fill_blank` items whose prompt is a vocabulary
     meaning question to `choice`.
2. A1 (`assets/deutschy_content.json`):
   - Backfills missing `question_es` using canonical prompt templates.
   - Populates empty review lessons (`L10004`, `L10008`) by selecting balanced
     review exercises from their immediately preceding vocabulary lessons.

Usage:
    python tools/content_pipeline/repair_phase1.py --dry-run
    python tools/content_pipeline/repair_phase1.py
"""

from __future__ import annotations

import argparse
import collections
import copy
import json
import os
import random
import re
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[2]
DEUTSCHY_CONTENT_PATH = REPO_ROOT / "assets" / "deutschy_content.json"
LEVEL_B1_PATH = REPO_ROOT / "assets" / "curriculum" / "level_b1.json"

# Canonical localized prompt templates matching B1 Unit 25 and A1 schema.
SPANISH_PROMPT_TEMPLATES: dict[str, str] = {
    "What does this word mean?": "¿Qué significa esta palabra?",
    "Listen and choose the correct sentence.": "Escucha y elige la oración correcta.",
    "Type the missing word.": "Escribe la palabra que falta.",
    "Listen and repeat the sentence aloud.": "Escucha y repite la oración en voz alta.",
}

REPEAT_PROMPT_I18N: dict[str, str] = {
    "question_en": "Listen and repeat the sentence aloud.",
    "question_ar": "\u2066استمع ثم كرّر الجملة بصوت عالٍ.\u2069",
    "question_es": "Escucha y repite la oración en voz alta.",
}

FILL_BLANK_PROMPT_I18N: dict[str, str] = {
    "question_en": "Type the missing word.",
    "question_ar": "\u2066اكتب الكلمة الناقصة.\u2069",
    "question_es": "Escribe la palabra que falta.",
}

MEANING_RE = re.compile(r"^What does '(.+)' mean\?$")
ARTICLE_RE = re.compile(r"^(der|die|das)\s+", re.IGNORECASE)
PLACEHOLDER_RE = re.compile(
    r"\b(incorrect option|wrong option|placeholder|dummy)\b", re.IGNORECASE
)

# Review lessons in A1 mapped to the vocabulary lessons they consolidate.
A1_REVIEW_SOURCES: dict[int, list[int]] = {
    10004: [10001, 10002, 10003],
    10008: [10005, 10006, 10007],
}
REVIEW_TARGET_COUNT = 8


def _parse_json_obj(raw: Any) -> dict[str, Any] | None:
    if isinstance(raw, dict):
        return raw
    if isinstance(raw, str):
        try:
            parsed = json.loads(raw)
            return parsed if isinstance(parsed, dict) else None
        except (ValueError, TypeError):
            return None
    return None


def _parse_options(raw: Any) -> list[str]:
    if isinstance(raw, list):
        return [str(x) for x in raw]
    if isinstance(raw, str):
        try:
            parsed = json.loads(raw)
            if isinstance(parsed, list):
                return [str(x) for x in parsed]
        except (ValueError, TypeError):
            pass
    return []


def _extract_gender(german: str) -> str | None:
    match = ARTICLE_RE.match(german.strip())
    return match.group(1).lower() if match else None


def _is_placeholder_option(option: str) -> bool:
    return bool(PLACEHOLDER_RE.search(option))


def _replace_blank(sentence: str, answer: str) -> str:
    if not sentence or not answer:
        return sentence
    pattern = re.compile(rf"(?<!\w){re.escape(answer)}(?!\w)", re.IGNORECASE)
    replaced, count = pattern.subn("___", sentence, count=1)
    if count > 0:
        return replaced
    # Fallback for hyphenated or embedded compounds.
    idx = sentence.lower().find(answer.lower())
    if idx >= 0:
        return sentence[:idx] + "___" + sentence[idx + len(answer) :]
    return sentence


def _build_word_indexes(
    words: list[dict[str, Any]],
) -> tuple[
    dict[str, dict[str, Any]],
    dict[tuple[str, str], list[str]],
    dict[str, list[str]],
    dict[str, list[str]],
    list[str],
]:
    by_lemma: dict[str, dict[str, Any]] = {}
    by_topic_pos: dict[tuple[str, str], list[str]] = collections.defaultdict(list)
    by_topic: dict[str, list[str]] = collections.defaultdict(list)
    by_pos: dict[str, list[str]] = collections.defaultdict(list)
    all_en: list[str] = []
    seen_all: set[str] = set()

    for w in words:
        lemma = str(w.get("lemma") or "").strip()
        en = str(w.get("translation_en") or "").strip()
        topic = str(w.get("topic") or "").strip().lower()
        pos = str(w.get("pos") or "").strip().lower()
        if lemma:
            by_lemma[lemma.lower()] = w
            bare = ARTICLE_RE.sub("", lemma).strip().lower()
            if bare and bare not in by_lemma:
                by_lemma[bare] = w
        if not en:
            continue
        if topic and pos:
            by_topic_pos[(topic, pos)].append(en)
        if topic:
            by_topic[topic].append(en)
        if pos:
            by_pos[pos].append(en)
        if en not in seen_all:
            seen_all.add(en)
            all_en.append(en)

    return by_lemma, by_topic_pos, by_topic, by_pos, all_en


def _pick_distractors(
    *,
    seed: int,
    correct: str,
    word_entry: dict[str, Any] | None,
    by_topic_pos: dict[tuple[str, str], list[str]],
    by_topic: dict[str, list[str]],
    by_pos: dict[str, list[str]],
    all_en: list[str],
    count: int = 3,
) -> list[str]:
    rng = random.Random(seed)
    correct_norm = correct.strip().lower()
    chosen: list[str] = []
    used: set[str] = {correct_norm}

    candidate_pools: list[list[str]] = []
    if word_entry:
        topic = str(word_entry.get("topic") or "").strip().lower()
        pos = str(word_entry.get("pos") or "").strip().lower()
        if topic and pos:
            candidate_pools.append(by_topic_pos.get((topic, pos), []))
        if topic:
            candidate_pools.append(by_topic.get(topic, []))
        if pos:
            candidate_pools.append(by_pos.get(pos, []))
    candidate_pools.append(all_en)

    for pool in candidate_pools:
        if len(chosen) >= count:
            break
        unique_pool = [x for x in dict.fromkeys(pool) if x.strip().lower() not in used]
        rng.shuffle(unique_pool)
        for item in unique_pool:
            if len(chosen) >= count:
                break
            norm = item.strip().lower()
            if norm not in used:
                used.add(norm)
                chosen.append(item)

    options = [correct, *chosen]
    rng.shuffle(options)
    return options


def _meaning_prompt_obj(term: str) -> dict[str, Any]:
    obj: dict[str, Any] = {
        "de": term,
        "question_en": f"What does '{term}' mean?",
        "question_ar": f"\u2066ما معنى '{term}'؟\u2069",
        "question_es": f"¿Qué significa '{term}'?",
    }
    gender = _extract_gender(term)
    if gender:
        obj["gender"] = gender
    return obj


def _build_b1_hint_lookup(
    learn_cards: list[dict[str, Any]],
) -> dict[str, tuple[str, str]]:
    """Map German example sentence -> (hint_en, hint_ar) when available."""
    hints: dict[str, tuple[str, str]] = {}
    for card in learn_cards:
        data = _parse_json_obj(card.get("data_json"))
        if not data:
            continue
        for de_key, en_key, ar_key in (
            ("example_de", "example_en", "example_ar"),
            ("sentence_de", "sentence_en", "sentence_ar"),
        ):
            de_val = str(data.get(de_key) or "").strip()
            if not de_val:
                continue
            en_val = str(data.get(en_key) or "").strip()
            ar_val = str(data.get(ar_key) or "").strip()
            if en_val or ar_val:
                hints[de_val] = (en_val, ar_val)
    return hints


def repair_b1(data: dict[str, Any]) -> dict[str, int]:
    stats = {
        "prompts_converted": 0,
        "options_repaired": 0,
        "types_reclassified": 0,
        "prompts_unresolved": 0,
    }
    by_lemma, by_topic_pos, by_topic, by_pos, all_en = _build_word_indexes(
        data.get("words", [])
    )
    hint_lookup = _build_b1_hint_lookup(data.get("learn_cards", []))

    for ex in data.get("exercises", []):
        ex_id = int(ex.get("id", 0))
        et = str(ex.get("exercise_type") or "")
        raw_prompt = ex.get("prompt")
        parsed_prompt = _parse_json_obj(raw_prompt)
        audio_text = str(ex.get("audio_text") or "").strip()
        correct_answer = str(ex.get("correct_answer") or "").strip()

        matched_word: dict[str, Any] | None = None

        if parsed_prompt is None:
            prompt_str = str(raw_prompt or "").strip()
            meaning_match = MEANING_RE.match(prompt_str)

            if meaning_match:
                term = meaning_match.group(1).strip()
                matched_word = by_lemma.get(term.lower()) or by_lemma.get(
                    ARTICLE_RE.sub("", term).strip().lower()
                )
                ex["prompt"] = json.dumps(
                    _meaning_prompt_obj(term), ensure_ascii=False
                )
                stats["prompts_converted"] += 1
                if et == "type_fill_blank":
                    ex["exercise_type"] = "choice"
                    et = "choice"
                    stats["types_reclassified"] += 1

            elif prompt_str == "Fill in the blank" and et == "type_fill_blank":
                sentence_de = _replace_blank(audio_text, correct_answer)
                prompt_obj: dict[str, Any] = {
                    "sentence_de": sentence_de,
                    **FILL_BLANK_PROMPT_I18N,
                }
                hint_pair = hint_lookup.get(audio_text)
                if hint_pair:
                    if hint_pair[0]:
                        prompt_obj["hint_en"] = hint_pair[0]
                    if hint_pair[1]:
                        prompt_obj["hint_ar"] = hint_pair[1]
                ex["prompt"] = json.dumps(prompt_obj, ensure_ascii=False)
                stats["prompts_converted"] += 1

            elif prompt_str == "Repeat this sentence:" and et == "repeat_prompt":
                prompt_obj = {
                    "sentence_de": audio_text,
                    **REPEAT_PROMPT_I18N,
                }
                hint_pair = hint_lookup.get(audio_text)
                if hint_pair:
                    if hint_pair[0]:
                        prompt_obj["hint_en"] = hint_pair[0]
                    if hint_pair[1]:
                        prompt_obj["hint_ar"] = hint_pair[1]
                ex["prompt"] = json.dumps(prompt_obj, ensure_ascii=False)
                stats["prompts_converted"] += 1

            else:
                stats["prompts_unresolved"] += 1
        else:
            de_term = str(parsed_prompt.get("de") or "").strip()
            if de_term:
                matched_word = by_lemma.get(de_term.lower()) or by_lemma.get(
                    ARTICLE_RE.sub("", de_term).strip().lower()
                )

        # Replace placeholder distractor options with real translations.
        opts = _parse_options(ex.get("options"))
        if opts and any(_is_placeholder_option(o) for o in opts):
            if matched_word is None:
                parsed_now = _parse_json_obj(ex.get("prompt")) or {}
                de_term = str(parsed_now.get("de") or "").strip()
                if de_term:
                    matched_word = by_lemma.get(de_term.lower()) or by_lemma.get(
                        ARTICLE_RE.sub("", de_term).strip().lower()
                    )
            new_opts = _pick_distractors(
                seed=ex_id,
                correct=correct_answer,
                word_entry=matched_word,
                by_topic_pos=by_topic_pos,
                by_topic=by_topic,
                by_pos=by_pos,
                all_en=all_en,
                count=3,
            )
            ex["options"] = (
                json.dumps(new_opts, ensure_ascii=False)
                if isinstance(ex.get("options"), str)
                else new_opts
            )
            stats["options_repaired"] += 1

    return stats


def repair_a1(data: dict[str, Any]) -> dict[str, int]:
    stats = {
        "es_backfilled": 0,
        "review_lessons_populated": 0,
        "review_exercises_added": 0,
    }
    a1_unit_ids = {u["id"] for u in data.get("units", []) if u.get("level") == "A1"}
    a1_lesson_ids = {
        l["id"] for l in data.get("lessons", []) if l.get("unit_id") in a1_unit_ids
    }

    exercises = data.setdefault("exercises", [])
    by_lesson: dict[int, list[dict[str, Any]]] = collections.defaultdict(list)
    for ex in exercises:
        by_lesson[int(ex.get("lesson_id", -1))].append(ex)
        if ex.get("lesson_id") in a1_lesson_ids:
            prompt_obj = _parse_json_obj(ex.get("prompt"))
            if prompt_obj and not str(prompt_obj.get("question_es") or "").strip():
                q_en = str(prompt_obj.get("question_en") or "").strip()
                template_es = SPANISH_PROMPT_TEMPLATES.get(q_en)
                if template_es:
                    prompt_obj["question_es"] = template_es
                    ex["prompt"] = json.dumps(prompt_obj, ensure_ascii=False)
                    stats["es_backfilled"] += 1

    next_id = max((int(e.get("id", 0)) for e in exercises), default=40000) + 1
    existing_lesson_ids = {int(l["id"]) for l in data.get("lessons", [])}

    for review_id, source_ids in sorted(A1_REVIEW_SOURCES.items()):
        if review_id not in existing_lesson_ids or by_lesson.get(review_id):
            continue

        # Round-robin across preceding lessons and exercise types for balanced review.
        candidates: list[dict[str, Any]] = []
        source_lists = [
            sorted(by_lesson.get(sid, []), key=lambda x: x.get("sort_order", 0))
            for sid in source_ids
        ]
        max_len = max((len(lst) for lst in source_lists), default=0)
        seen_signatures: set[tuple[str, str, str]] = set()
        for idx in range(max_len):
            for lst in source_lists:
                if idx >= len(lst):
                    continue
                item = lst[idx]
                sig = (
                    str(item.get("exercise_type") or ""),
                    str(item.get("audio_text") or "").strip().lower(),
                    str(item.get("correct_answer") or "").strip().lower(),
                )
                if sig not in seen_signatures:
                    seen_signatures.add(sig)
                    candidates.append(item)

        # Prefer a mix of exercise types instead of taking only the first type.
        by_type: dict[str, list[dict[str, Any]]] = collections.defaultdict(list)
        for item in candidates:
            by_type[str(item.get("exercise_type") or "")].append(item)
        picked: list[dict[str, Any]] = []
        type_order = sorted(by_type.keys())
        round_idx = 0
        while len(picked) < REVIEW_TARGET_COUNT and type_order:
            progressed = False
            for et in type_order:
                bucket = by_type[et]
                if round_idx < len(bucket) and len(picked) < REVIEW_TARGET_COUNT:
                    picked.append(bucket[round_idx])
                    progressed = True
            if not progressed:
                break
            round_idx += 1

        if not picked:
            continue

        for sort_order, src in enumerate(picked, start=1):
            cloned = copy.deepcopy(src)
            cloned["id"] = next_id
            next_id += 1
            cloned["lesson_id"] = review_id
            cloned["sort_order"] = sort_order
            cloned["is_graded"] = 1
            cloned["is_test_pool"] = 0
            exercises.append(cloned)
            by_lesson[review_id].append(cloned)
            stats["review_exercises_added"] += 1

        stats["review_lessons_populated"] += 1

    return stats


def validate(dc_data: dict[str, Any], b1_data: dict[str, Any]) -> None:
    # 1. Duplicate IDs across both datasets.
    all_ex_ids = [e["id"] for e in dc_data["exercises"]] + [
        e["id"] for e in b1_data["exercises"]
    ]
    if len(all_ex_ids) != len(set(all_ex_ids)):
        raise AssertionError("Duplicate exercise IDs detected after repair!")

    # 2. B1: zero invalid JSON prompts, zero placeholder options.
    invalid_b1 = 0
    placeholder_b1 = 0
    for e in b1_data["exercises"]:
        if _parse_json_obj(e.get("prompt")) is None:
            invalid_b1 += 1
        opts = _parse_options(e.get("options"))
        if any(_is_placeholder_option(o) for o in opts):
            placeholder_b1 += 1
    if invalid_b1 or placeholder_b1:
        raise AssertionError(
            f"B1 validation failed: invalid_prompts={invalid_b1}, placeholders={placeholder_b1}"
        )

    # 3. A1: review lessons populated and zero missing question_es.
    ex_counts = collections.Counter(e["lesson_id"] for e in dc_data["exercises"])
    for rid in A1_REVIEW_SOURCES:
        if ex_counts[rid] < REVIEW_TARGET_COUNT:
            raise AssertionError(
                f"A1 review lesson {rid} has only {ex_counts[rid]} exercises"
            )

    a1_units = {u["id"] for u in dc_data["units"] if u.get("level") == "A1"}
    a1_lessons = {l["id"] for l in dc_data["lessons"] if l["unit_id"] in a1_units}
    missing_es = 0
    for e in dc_data["exercises"]:
        if e["lesson_id"] in a1_lessons:
            p = _parse_json_obj(e.get("prompt"))
            if not p or not str(p.get("question_es") or "").strip():
                missing_es += 1
    if missing_es:
        raise AssertionError(f"A1 still has {missing_es} exercises missing question_es")


def main() -> None:
    parser = argparse.ArgumentParser(description="Repair Phase 1 curriculum issues.")
    parser.add_argument("--dry-run", action="store_true", help="Validate without saving.")
    args = parser.parse_args()

    dc_data = json.loads(DEUTSCHY_CONTENT_PATH.read_text(encoding="utf-8"))
    b1_data = json.loads(LEVEL_B1_PATH.read_text(encoding="utf-8"))

    b1_stats = repair_b1(b1_data)
    a1_stats = repair_a1(dc_data)

    validate(dc_data, b1_data)

    print("B1 repair stats:", json.dumps(b1_stats))
    print("A1 repair stats:", json.dumps(a1_stats))

    if args.dry_run:
        print("DRY RUN OK — no files written.")
        return

    DEUTSCHY_CONTENT_PATH.write_text(
        json.dumps(dc_data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    LEVEL_B1_PATH.write_text(
        json.dumps(b1_data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print("Saved repaired files:")
    print(f"  - {DEUTSCHY_CONTENT_PATH}")
    print(f"  - {LEVEL_B1_PATH}")


if __name__ == "__main__":
    main()
