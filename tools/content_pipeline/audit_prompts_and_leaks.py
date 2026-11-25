#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
audit_prompts_and_leaks.py
Inspects prompt format, answer leaks, and missing Spanish translations.
"""

import json
import re

with open('assets/deutschy_content.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

exercises = data.get('exercises', [])
words = data.get('words', [])
lessons = data.get('lessons', [])

print("Sample exercise prompts across Intro:")
intro_lessons = {l['id'] for l in lessons if l.get('unit_id') in [1, 2, 3, 4]}
intro_exs = [e for e in exercises if e['lesson_id'] in intro_lessons]
for e in intro_exs[:10]:
    print(f"  [{e['exercise_type']}] prompt: {repr(e.get('prompt'))} | answer: {repr(e.get('correct_answer'))}")

print("\nSample exercise prompts across A1:")
a1_lessons = {l['id'] for l in lessons if l.get('unit_id') not in [1, 2, 3, 4]}
a1_exs = [e for e in exercises if e['lesson_id'] in a1_lessons]
for e in a1_exs[:10]:
    print(f"  [{e['exercise_type']}] prompt: {repr(e.get('prompt'))} | answer: {repr(e.get('correct_answer'))}")

# Check for answer leaks like "(___)" or answer in parentheses
print("\nChecking for leaked answers in prompts across ALL exercises:")
leaks = []
for e in exercises:
    p = e.get('prompt', '')
    ans = e.get('correct_answer', '')
    if ans and len(str(ans)) > 2:
        # Check if ans appears inside parentheses in prompt, e.g. (ans)
        pattern = re.compile(rf'\(\s*{re.escape(str(ans))}\s*\)', re.IGNORECASE)
        if pattern.search(p):
            leaks.append((e['id'], e['lesson_id'], p, ans))

print(f"Found {len(leaks)} leaked answers in prompts:")
for lid, lsn, p, ans in leaks[:10]:
    print(f"  Ex {lid} (Lesson {lsn}): prompt='{p}' leaks '{ans}'")

# Check A1 words missing Spanish
words_a1_no_es = [w for w in words if w.get('level') == 'A1' and not w.get('translation_es')]
print(f"\nA1 words missing Spanish ({len(words_a1_no_es)}):")
for w in words_a1_no_es[:15]:
    print(f"  id={w['id']}, lemma='{w['lemma']}', en='{w.get('translation_en')}', ar='{w.get('translation_ar')}'")

