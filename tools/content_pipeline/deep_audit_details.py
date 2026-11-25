#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
deep_audit_details.py
Detailed analysis of exercises, words, and test structure for Intro and A1.
"""

import json
from collections import Counter

with open('assets/deutschy_content.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

units = data.get('units', [])
lessons = data.get('lessons', [])
words = data.get('words', [])
exercises = data.get('exercises', [])
cards = data.get('learn_cards', [])

print("EXERCISE FIELD KEYS:", list(exercises[0].keys()) if exercises else [])

# Check exercise types
intro_lesson_ids = {l['id'] for l in lessons if l.get('unit_id') in [1, 2, 3, 4]}
a1_lesson_ids = {l['id'] for l in lessons if l.get('unit_id') not in [1, 2, 3, 4]}

intro_ex = [e for e in exercises if e['lesson_id'] in intro_lesson_ids]
a1_ex = [e for e in exercises if e['lesson_id'] in a1_lesson_ids]

print("\n--- INTRO EXERCISES ---")
print(f"Total: {len(intro_ex)}")
intro_types = Counter(e.get('exercise_type') or e.get('type') for e in intro_ex)
print("Types:", dict(intro_types))

# Check localizations of intro exercises
intro_prompts_ar = sum(1 for e in intro_ex if e.get('prompt_ar') or e.get('instruction_ar'))
intro_prompts_es = sum(1 for e in intro_ex if e.get('prompt_es') or e.get('instruction_es'))
intro_prompts_en = sum(1 for e in intro_ex if e.get('prompt_en') or e.get('instruction_en'))
print(f"Prompts translated: EN={intro_prompts_en}, AR={intro_prompts_ar}, ES={intro_prompts_es}")

print("\n--- A1 EXERCISES ---")
print(f"Total: {len(a1_ex)}")
a1_types = Counter(e.get('exercise_type') or e.get('type') for e in a1_ex)
print("Types:", dict(a1_types))
a1_prompts_ar = sum(1 for e in a1_ex if e.get('prompt_ar') or e.get('instruction_ar'))
a1_prompts_es = sum(1 for e in a1_ex if e.get('prompt_es') or e.get('instruction_es'))
a1_prompts_en = sum(1 for e in a1_ex if e.get('prompt_en') or e.get('instruction_en'))
print(f"Prompts translated: EN={a1_prompts_en}, AR={a1_prompts_ar}, ES={a1_prompts_es}")

# Check words by level
print("\n--- WORDS AUDIT ---")
words_intro = [w for w in words if w.get('level') == 'Intro']
words_a1 = [w for w in words if w.get('level') == 'A1']
print(f"Words total: {len(words)}")
print(f"Words Intro: {len(words_intro)}")
print(f"Words A1: {len(words_a1)}")

# Check translations of A1 words
a1_words_en = sum(1 for w in words_a1 if w.get('translation_en'))
a1_words_ar = sum(1 for w in words_a1 if w.get('translation_ar'))
a1_words_es = sum(1 for w in words_a1 if w.get('translation_es'))
print(f"A1 words translated: EN={a1_words_en}/{len(words_a1)}, AR={a1_words_ar}/{len(words_a1)}, ES={a1_words_es}/{len(words_a1)}")

# Check test / exam lessons
print("\n--- UNIT TESTS / EXAMS IN CURRICULUM ---")
test_lessons = [l for l in lessons if 'test' in l.get('title_en', '').lower() or 'prüfung' in l.get('title_de', '').lower() or 'einheitstest' in l.get('title_de', '').lower()]
for tl in test_lessons:
    print(f"  Lesson {tl['id']} (Unit {tl['unit_id']}): {tl['title_de']} / {tl['title_en']} -> {len([e for e in exercises if e['lesson_id'] == tl['id']])} questions")

# Check reading passages / stories
passages = data.get('reading_passages', [])
print(f"\n--- READING PASSAGES --- Total: {len(passages)}")
for p in passages:
    print(f"  Passage Unit {p.get('unit_id')}: {p.get('title_de')} ({p.get('title_en')})")

