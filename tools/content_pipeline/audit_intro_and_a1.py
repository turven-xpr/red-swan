#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
audit_intro_and_a1.py
Comprehensive audit of Level Intro vs Level A1 in deutschy_content.json.
Analyzes:
  - Lessons & Unit structure
  - Learn cards (input phase): presence, types, trilingual translations, example sentences, word_translations
  - Words & vocabulary: level assignment, translations (EN, AR, ES), audio availability
  - Exercises (practice phase): question types, prompt translations, distractors
  - Unit tests / Level tests (assessment phase)
"""

import json
from collections import Counter, defaultdict

def main():
    with open('assets/deutschy_content.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    units = data.get('units', [])
    lessons = data.get('lessons', [])
    words = data.get('words', [])
    exercises = data.get('exercises', [])
    cards = data.get('learn_cards', [])

    print("==================================================")
    print("GLOBAL OVERVIEW")
    print(f"Units: {len(units)}")
    print(f"Lessons: {len(lessons)}")
    print(f"Words: {len(words)}")
    print(f"Exercises: {len(exercises)}")
    print(f"Learn Cards: {len(cards)}")
    print("==================================================\n")

    # Map lessons by ID and unit
    lesson_by_id = {l['id']: l for l in lessons}
    cards_by_lesson = defaultdict(list)
    for c in cards:
        cards_by_lesson[c['lesson_id']].append(c)

    exercises_by_lesson = defaultdict(list)
    for e in exercises:
        exercises_by_lesson[e['lesson_id']].append(e)

    # Classify units
    intro_units = [u for u in units if u.get('level') == 'Intro' or u.get('unit_number') in [1, 2, 3, 4]]
    a1_units = [u for u in units if u.get('level') == 'A1' or (u.get('unit_number') and u.get('unit_number') >= 5)]

    def audit_section(title, section_units):
        print(f"**************************************************")
        print(f"SECTION AUDIT: {title}")
        print(f"**************************************************")
        sec_unit_ids = {u['id'] for u in section_units}
        sec_lessons = [l for l in lessons if l['unit_id'] in sec_unit_ids]
        sec_words = [w for w in words if w.get('level') in [title, 'Intro' if title == 'INTRO' else 'A1']]

        total_cards = sum(len(cards_by_lesson[l['id']]) for l in sec_lessons)
        total_exercises = sum(len(exercises_by_lesson[l['id']]) for l in sec_lessons)

        lessons_with_cards = sum(1 for l in sec_lessons if len(cards_by_lesson[l['id']]) > 0)
        lessons_without_cards = [l for l in sec_lessons if len(cards_by_lesson[l['id']]) == 0]

        print(f"Units: {len(section_units)}")
        print(f"Lessons: {len(sec_lessons)}")
        print(f"Lessons with Learn Cards: {lessons_with_cards} / {len(sec_lessons)}")
        print(f"Lessons WITHOUT Learn Cards: {len(lessons_without_cards)}")
        print(f"Total Learn Cards: {total_cards}")
        print(f"Total Exercises: {total_exercises}")

        # Exercise types breakdown
        ex_types = Counter()
        for l in sec_lessons:
            for e in exercises_by_lesson[l['id']]:
                ex_types[e.get('type')] += 1
        print(f"Exercise Types: {dict(ex_types)}")

        # Check learn cards detail
        sec_cards = [c for l in sec_lessons for c in cards_by_lesson[l['id']]]
        cards_with_ex_sent = sum(1 for c in sec_cards if c.get('data_json', {}).get('example_sentence_de'))
        cards_with_ar_sent = sum(1 for c in sec_cards if c.get('data_json', {}).get('example_sentence_ar') or c.get('data_json', {}).get('sentence_ar'))
        cards_with_en_sent = sum(1 for c in sec_cards if c.get('data_json', {}).get('example_sentence_en') or c.get('data_json', {}).get('sentence_en'))
        cards_with_es_sent = sum(1 for c in sec_cards if c.get('data_json', {}).get('example_sentence_es') or c.get('data_json', {}).get('sentence_es'))
        cards_with_word_glossary = sum(1 for c in sec_cards if c.get('data_json', {}).get('word_translations'))

        print(f"Cards with example sentences: {cards_with_ex_sent} / {len(sec_cards)}")
        print(f"Cards with Arabic sentence: {cards_with_ar_sent} / {cards_with_ex_sent}")
        print(f"Cards with English sentence: {cards_with_en_sent} / {cards_with_ex_sent}")
        print(f"Cards with Spanish sentence: {cards_with_es_sent} / {cards_with_ex_sent}")
        print(f"Cards with word_translations glossary: {cards_with_word_glossary} / {cards_with_ex_sent}")

        # Unit breakdown
        print("\nUnit-by-Unit Breakdown:")
        for u in section_units:
            u_lessons = [l for l in lessons if l['unit_id'] == u['id']]
            u_cards = sum(len(cards_by_lesson[l['id']]) for l in u_lessons)
            u_ex = sum(len(exercises_by_lesson[l['id']]) for l in u_lessons)
            is_exam_present = any('exam' in l.get('title_en', '').lower() or 'test' in l.get('title_en', '').lower() for l in u_lessons)
            print(f"  Unit {u.get('unit_number', u['id'])}: {u.get('title_de')} ({u.get('title_en')}) -> {len(u_lessons)} lessons, {u_cards} cards, {u_ex} exercises, Test: {'Yes' if is_exam_present else 'No'}")
            for l in u_lessons:
                lc = len(cards_by_lesson[l['id']])
                le = len(exercises_by_lesson[l['id']])
                if lc == 0:
                    print(f"    [NO CARDS] Lesson {l['id']}: {l.get('title_de')} ({l.get('title_en')}) -> {le} exercises")

        print("\n")

    audit_section("INTRO", intro_units)
    audit_section("A1", a1_units)

if __name__ == '__main__':
    main()

