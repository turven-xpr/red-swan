#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import json

with open('assets/deutschy_content.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

units = data.get('units', [])
lessons = data.get('lessons', [])
words = data.get('words', [])
exercises = data.get('exercises', [])
cards = data.get('learn_cards', [])

a1_units = [u for u in units if u.get('unit_number', 0) >= 5]
print("LEVEL A1 DETAILED UNIT ARCHITECTURE:")
for u in a1_units:
    u_lessons = [l for l in lessons if l['unit_id'] == u['id']]
    u_words = [w for w in words if w.get('topic') and w.get('topic').lower() in u.get('title_en', '').lower()]
    u_cards = [c for c in cards if c['lesson_id'] in {l['id'] for l in u_lessons}]
    u_exs = [e for e in exercises if e['lesson_id'] in {l['id'] for l in u_lessons}]
    print(f"\nUnit {u['unit_number']}: {u['title_de']} / {u['title_en']}")
    print(f"  Description: {u.get('description_de')} | {u.get('description_en')}")
    print(f"  Lessons count: {len(u_lessons)} | Learn cards: {len(u_cards)} | Exercises: {len(u_exs)}")
    for l in u_lessons:
        l_cards = [c for c in cards if c['lesson_id'] == l['id']]
        l_exs = [e for e in exercises if e['lesson_id'] == l['id']]
        print(f"    - Lesson {l['id']} ({l['title_de']} / {l['title_en']}): {len(l_cards)} cards, {len(l_exs)} exercises")

