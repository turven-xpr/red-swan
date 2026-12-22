# Builds assets/curriculum/level_b1.json — B1 Unit 25 (Arbeitswelt & Bewerbung).
# Pilot unit: exercises are GENERATED from word data (match_pairs /
# listen_choose / type_fill_blank / repeat_prompt); grammar, text,
# writing, review and unit_test content is hand-written.
#
# ID allocation (fresh ranges — no collisions with Intro/A1/A2):
#   unit_id 50021 · lessons 21101-21111 · words 2001+ · exercises 61001+ ·
#   learn cards card_b1_<lesson>_<n>
#
# Run:  python tools/content_pipeline/build_b1_unit_25.py

import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from b1_unit25_words_a import WORDS_A
from b1_unit25_words_b import WORDS_B
from b1_unit25_content import (
    GRAMMAR_21105, GRAMMAR_21106, TEXT_21107, TEXT_21108,
)

OUT = Path(__file__).parent.parent.parent / "assets" / "curriculum" / "level_b1.json"

UNIT_ID = 50021
LEVEL = "B1"
TOPIC = "work_application_b1"
WORD_ID_START = 2001
EX_ID_START = 61001

# ---------- split word tuples into the four vocabulary lessons ----------
# WORDS_A: first 26 -> 21101, rest -> 21102
# WORDS_B: first 26 -> 21103, rest -> 21104
LESSON_WORDS = {
    21101: WORDS_A[:26],
    21102: WORDS_A[26:],
    21103: WORDS_B[:26],
    21104: WORDS_B[26:],
}
assert sum(len(v) for v in LESSON_WORDS.values()) == 102

ALL_WORDS = [w for ws in LESSON_WORDS.values() for w in ws]


def ar(text: str) -> str:
    """Wrap Arabic in U+2066/U+2069 isolates (LTR-embedding), matching
    the convention used across the existing curriculum files."""
    return "⁦" + text + "⁩"


def _strip_article(lemma: str) -> str:
    for art in ("die ", "der ", "das "):
        if lemma.startswith(art):
            return lemma[len(art):]
    return lemma


def _headword(lemma: str) -> str:
    """Surface form used for cloze generation."""
    lw = lemma.lower()
    if lw.startswith("sich "):
        lw = lw[5:]
    return _strip_article(lw)


# ---------- exercise generators (deterministic, seeded) ----------

def _q(en: str, ar_text: str, es: str) -> str:
    return json.dumps({
        "question_en": en,
        "question_ar": ar(ar_text),
        "question_es": es,
    }, ensure_ascii=False)


def ex_match_pairs(word, lesson_words, ex_id, sort_order):
    lemma, gender, pos, _plural, en, ar_t, es, *_rest = word
    # Distractors: translations of other words in the same lesson.
    others = [w[4] for w in lesson_words if w[0] != lemma]
    rng = random.Random(ex_id)
    distract = rng.sample(others, min(3, len(others)))
    options = [en] + distract
    rng.shuffle(options)
    prompt = {"de": lemma}
    if gender in ("der", "die", "das"):
        prompt["gender"] = gender
    prompt.update(json.loads(_q(f"What does '{lemma}' mean?",
                                f"ما معنى '{lemma}'؟",
                                f"¿Qué significa '{lemma}'?")))
    return {
        "id": ex_id, "lesson_id": None, "passage_id": None,
        "skill": "reading", "exercise_type": "match_pairs",
        "prompt": json.dumps(prompt, ensure_ascii=False),
        "audio_text": lemma, "correct_answer": en,
        "options": json.dumps(options, ensure_ascii=False),
        "is_graded": 1, "is_test_pool": 0, "sort_order": sort_order,
    }


def ex_listen_choose(word, lesson_words, ex_id, sort_order):
    lemma, _g, _p, _pl, _en, _ar, _es, de_s, en_s, ar_s, es_s = word
    # Distractor sentences: other example sentences from the same lesson.
    others = [w[7] for w in lesson_words if w[0] != lemma]
    rng = random.Random(ex_id + 7)
    distract = rng.sample(others, min(3, len(others)))
    options = [de_s] + distract
    rng.shuffle(options)
    return {
        "id": ex_id, "lesson_id": None, "passage_id": None,
        "skill": "listening", "exercise_type": "listen_choose",
        "prompt": json.dumps(json.loads(_q(
            "Listen and choose the correct sentence.",
            "استمع واختر الجملة الصحيحة.",
            "Escucha y elige la oración correcta.")), ensure_ascii=False),
        "audio_text": de_s, "correct_answer": de_s,
        "options": json.dumps(options, ensure_ascii=False),
        "is_graded": 1, "is_test_pool": 0, "sort_order": sort_order,
    }


def ex_type_fill_blank(word, lesson_words, ex_id, sort_order):
    lemma, _g, _p, _pl, en, ar_t, es, de_s, en_s, ar_s, es_s = word
    head = _headword(lemma)
    idx = de_s.lower().find(head)
    if idx < 0:
        # Fallback: blank the first noun-ish capitalized token after position 0
        return None
    # Blank the matched surface form (preserve original casing length).
    surface = de_s[idx:idx + len(head)]
    cloze = de_s[:idx] + "___" + de_s[idx + len(surface):]
    return {
        "id": ex_id, "lesson_id": None, "passage_id": None,
        "skill": "writing", "exercise_type": "type_fill_blank",
        "prompt": json.dumps({
            "sentence_de": cloze,
            "hint_en": en_s,
            "hint_ar": ar_s,
            "question_en": "Type the missing word.",
            "question_ar": ar("اكتب الكلمة الناقصة."),
            "question_es": "Escribe la palabra que falta.",
        }, ensure_ascii=False),
        "audio_text": de_s,
        "correct_answer": surface,
        "options": None,
        "is_graded": 1, "is_test_pool": 0, "sort_order": sort_order,
    }


def ex_repeat_prompt(word, lesson_words, ex_id, sort_order):
    _lemma, _g, _p, _pl, _en, _ar, _es, de_s, en_s, ar_s, es_s = word
    return {
        "id": ex_id, "lesson_id": None, "passage_id": None,
        "skill": "speaking", "exercise_type": "repeat_prompt",
        "prompt": json.dumps({
            "sentence_de": de_s,
            "hint_en": en_s,
            "hint_ar": ar_s,
            "question_en": "Listen and repeat the sentence aloud.",
            "question_ar": ar("استمع ثم كرّر الجملة بصوت عالٍ."),
            "question_es": "Escucha y repite la oración en voz alta.",
        }, ensure_ascii=False),
        "audio_text": de_s, "correct_answer": de_s,
        "options": None,
        "is_graded": 0, "is_test_pool": 0, "sort_order": sort_order,
    }


def gen_vocab_exercises(lesson_id, words, ex_id_start):
    """Generate ~1.5 exercises per word:
    every word -> one primary exercise rotating through
    match_pairs / listen_choose / type_fill_blank / repeat_prompt;
    every second word -> an extra match_pairs meaning check."""
    exs = []
    eid = ex_id_start
    sort = 0
    generators = [ex_match_pairs, ex_listen_choose,
                  ex_type_fill_blank, ex_repeat_prompt]
    for i, w in enumerate(words):
        sort += 1
        gen = generators[i % 4]
        e = gen(w, words, eid, sort)
        if e is None:  # fill_blank fallback when lemma not in sentence
            e = ex_match_pairs(w, words, eid, sort)
        exs.append(e); eid += 1
        if i % 2 == 0:
            sort += 1
            exs.append(ex_match_pairs(w, words, eid, sort)); eid += 1
    for e in exs:
        e["lesson_id"] = lesson_id
    return exs, eid


# ---------- hand-written exercise helpers ----------

def hw(lesson_id, skill, etype, prompt_obj, audio, answer, options,
       graded, pool, sort):
    return {
        "id": EX_ID_START, "lesson_id": lesson_id, "passage_id": None,
        "skill": skill, "exercise_type": etype,
        "prompt": json.dumps(prompt_obj, ensure_ascii=False),
        "audio_text": audio, "correct_answer": answer,
        "options": json.dumps(options, ensure_ascii=False) if options else None,
        "is_graded": graded, "is_test_pool": pool, "sort_order": sort,
        "_hw": True,
    }


# ---------- assemble ----------

def main():
    words_out = []
    cards_out = []
    exercises_out = []
    lessons_out = []
    wid = WORD_ID_START

    # --- vocabulary lessons ---
    vocab_meta = {
        21101: ("Wortschatz 1: Bewerbung & Stellenanzeigen",
                "Vocabulary 1: Applications & Job Ads",
                "⁦المفردات 1: التقديم والإعلانات الوظيفية⁩",
                "Vocabulario 1: Solicitudes y anuncios"),
        21102: ("Wortschatz 2: Gehalt & Arbeitsvertrag",
                "Vocabulary 2: Salary & Employment Contract",
                "⁦المفردات 2: الراتب وعقد العمل⁩",
                "Vocabulario 2: Salario y contrato"),
        21103: ("Wortschatz 3: Kompetenzen & Soft Skills",
                "Vocabulary 3: Competencies & Soft Skills",
                "⁦المفردات 3: الكفاءات والمهارات الشخصية⁩",
                "Vocabulario 3: Competencias y habilidades"),
        21104: ("Wortschatz 4: Vorstellungsgespräch & Eignung",
                "Vocabulary 4: Job Interview & Suitability",
                "⁦المفردات 4: مقابلة العمل والملاءمة⁩",
                "Vocabulario 4: Entrevista e idoneidad"),
    }
    vocab_sort = {21101: 1, 21102: 2, 21103: 3, 21104: 4}

    ex_cursor = EX_ID_START
    for lid in (21101, 21102, 21103, 21104):
        words = LESSON_WORDS[lid]
        t_de, t_en, t_ar, t_es = vocab_meta[lid]
        lessons_out.append({
            "id": lid, "unit_id": UNIT_ID, "level": LEVEL,
            "lesson_type": "vocabulary",
            "title_de": t_de, "title_en": t_en,
            "title_ar": t_ar, "title_es": t_es,
            "sort_order": vocab_sort[lid], "pass_threshold": 0.7,
            "grammar_content": None, "content_json": None,
        })
        for i, w in enumerate(words):
            lemma, gender, pos, plural, en, ar_t, es, de_s, en_s, ar_s, es_s = w
            words_out.append({
                "id": wid, "lemma": lemma, "gender": gender if gender != "-" else None,
                "pos": pos, "plural": plural if plural != "-" else None,
                "conjugation": plural if pos == "verb" else None,
                "topic": TOPIC, "level": LEVEL,
                "translation_en": en, "translation_ar": ar(ar_t),
                "translation_es": es, "is_ai_ar": 0,
                "frequency_rank": wid,
            })
            # learn card — 1 per word (A2 convention)
            cards_out.append({
                "id": f"card_b1_{lid}_{i + 1}", "lesson_id": lid,
                "card_type": "concept", "sort_order": i + 1,
                "word_id": wid, "custom_prompt_de": lemma,
                "data_json": {
                    "chunk_de": lemma,
                    "translation_en": en,
                    "translation_ar": ar(ar_t),
                    "translation_es": es,
                    "example_sentence_de": de_s,
                    "example_sentence_en": en_s,
                    "example_sentence_ar": ar(ar_s) if not ar_s.startswith("⁦") else ar_s,
                    "example_sentence_es": es_s,
                    "sentence_en": en_s,
                    "sentence_ar": ar(ar_s) if not ar_s.startswith("⁦") else ar_s,
                    "sentence_es": es_s,
                    "word_translations": {
                        _strip_article(lemma).lower(): {
                            "de": lemma,
                            "lemma": _strip_article(lemma).lower(),
                            "gender": gender if gender != "-" else None,
                            "pos": pos, "en": en,
                            "ar": ar(ar_t), "es": es,
                        }
                    },
                },
            })
            wid += 1
        gen, ex_cursor = gen_vocab_exercises(lid, words, ex_cursor)
        exercises_out.extend(gen)

    # --- grammar lessons ---
    grammar_meta = {
        21105: ("Grammatik 1: Das Präteritum — storytelling in the past",
                "Grammar 1: Präteritum — narrating the past",
                "⁦القواعد 1: الماضي البسيط — السرد في الماضي⁩",
                "Gramática 1: Präteritum — narrar el pasado", 5),
        21106: ("Grammatik 2: Erzählen mit als & wenn",
                "Grammar 2: Telling stories with als & wenn",
                "⁦القواعد 2: السرد باستخدام als & wenn⁩",
                "Gramática 2: Narrar con als & wenn", 6),
    }
    grammar_content = {21105: GRAMMAR_21105, 21106: GRAMMAR_21106}
    for lid, (t_de, t_en, t_ar, t_es, so) in grammar_meta.items():
        lessons_out.append({
            "id": lid, "unit_id": UNIT_ID, "level": LEVEL,
            "lesson_type": "grammar",
            "title_de": t_de, "title_en": t_en,
            "title_ar": t_ar, "title_es": t_es,
            "sort_order": so, "pass_threshold": 0.7,
            "grammar_content": None,
            "content_json": json.dumps(grammar_content[lid], ensure_ascii=False),
        })

    # grammar exercises (hand-written)
    hw_ex = []
    def gex(lid, sort, de_prompt, q_en, q_ar, q_es, audio, answer, options):
        return hw(lid, "reading", "match_pairs",
                  {"de": de_prompt, "question_en": q_en,
                   "question_ar": ar(q_ar), "question_es": q_es},
                  audio, answer, options, 1, 0, sort)

    gex_list = [
        (21105, 1, "arbeiten → Präteritum (ich)", "What is the Präteritum of 'arbeiten' (ich)?",
         "ما هي صيغة Präteritum للفعل 'arbeiten' مع ich؟",
         "¿Cuál es el Präteritum de 'arbeiten' (ich)?",
         "ich arbeitete", "arbeitete", ["arbeitete", "arbeiteten", "habe gearbeitet", "arbeite"]),
        (21105, 2, "gehen → Präteritum (er)", "What is the Präteritum of 'gehen' (er)?",
         "ما هي صيغة Präteritum للفعل 'gehen' مع er؟",
         "¿Cuál es el Präteritum de 'gehen' (er)?",
         "er ging", "ging", ["ging", "gegangen", "geht", "gingst"]),
        (21105, 3, "sein → Präteritum (wir)", "What is the Präteritum of 'sein' (wir)?",
         "ما هي صيغة Präteritum للفعل 'sein' مع wir؟",
         "¿Cuál es el Präteritum de 'sein' (wir)?",
         "wir waren", "waren", ["waren", "war", "wären", "seid"]),
        (21105, 4, "Ich ___ gestern eine E-Mail geschrieben.", "Fill the gap with the Präteritum of 'schreiben'.",
         "املأ الفراغ بصيغة Präteritum للفعل 'schreiben'.",
         "Completa con el Präteritum de 'schreiben'.",
         "Ich schrieb gestern eine E-Mail.", "schrieb", ["schrieb", "schreibt", "geschrieben", "schreiben"]),
        (21105, 5, "Er ___ letztes Jahr nach Deutschland.", "Fill the gap with the Präteritum of 'umziehen'.",
         "املأ الفراغ بصيغة Präteritum للفعل 'umziehen'.",
         "Completa con el Präteritum de 'umziehen'.",
         "Er zog letztes Jahr nach Deutschland um.", "zog ... um", ["zog ... um", "zieht ... um", "ist umgezogen", "umzog"]),
        (21105, 6, "Präteritum vs. Perfekt", "In a formal Lebenslauf, which past tense is preferred?",
         "في السيرة الذاتية الرسمية، أي زمن ماضٍ يُفضَّل؟",
         "En un currículum formal, ¿qué pasado se prefiere?",
         "Formal texts prefer Präteritum.", "Präteritum", ["Präteritum", "Perfekt", "Futur I", "Präsens"]),
        (21106, 1, "als vs. wenn", "Which conjunction fits a single past event?",
         "أي حرف ربط يناسب حدثاً ماضياً واحداً؟",
         "¿Qué conjunción corresponde a un evento pasado único?",
         "Als ich zehn war, ...", "als", ["als", "wenn", "ob", "dass"]),
        (21106, 2, "Als ich Kind ___ , spielte ich viel.", "Conjugate 'sein' in Präteritum.",
         "صرّف الفعل 'sein' في الماضي البسيط.",
         "Conjuga 'sein' en Präteritum.",
         "Als ich Kind war, spielte ich viel.", "war", ["war", "ist", "wäre", "gewesen"]),
        (21106, 3, "Wenn ich müde ___ , trinke ich Kaffee.", "Conjugate 'sein' in Präsens.",
         "صرّف الفعل 'sein' في المضارع.",
         "Conjuga 'sein' en presente.",
         "Wenn ich müde bin, trinke ich Kaffee.", "bin", ["bin", "war", "bist", "sei"]),
        (21106, 4, "Er bewarb sich, ___ er die Anzeige las.", "Choose the correct conjunction.",
         "اختر أداة الربط الصحيحة.",
         "Elige la conjunción correcta.",
         "Er bewarb sich, als er die Anzeige las.", "als", ["als", "wenn", "obwohl", "damit"]),
        (21106, 5, "Verb position", "After 'als'/'wenn', where does the verb go?",
         "بعد 'als'/'wenn'، أين يأتي الفعل؟",
         "Después de 'als'/'wenn', ¿dónde va el verbo?",
         "The verb goes to the end of the clause.", "end of clause", ["end of clause", "position 2", "position 1", "before the subject"]),
        (21106, 6, "Ich lernte Deutsch, ___ ich in Berlin wohnte.", "Choose the correct conjunction.",
         "اختر أداة الربط الصحيحة.",
         "Elige la conjunción correcta.",
         "Ich lernte Deutsch, als ich in Berlin wohnte.", "als", ["als", "wenn", "weil", "dass"]),
    ]
    for args in gex_list:
        lid, sort, dp, qe, qa, qs, audio, ans, opts = args
        hw_ex.append(gex(lid, sort, dp, qe, qa, qs, audio, ans, opts))

    # text comprehension exercises
    text_ex = [
        hw(21107, "reading", "match_pairs",
           {"de": "unbefristet", "question_en": "What does 'unbefristet' mean in the ad?",
            "question_ar": "⁦ما معنى 'unbefristet' في الإعلان؟⁩",
            "question_es": "¿Qué significa 'unbefristet' en el anuncio?"},
           "unbefristet", "permanent", ["permanent", "fixed-term", "part-time", "temporary"], 1, 0, 1),
        hw(21107, "reading", "match_pairs",
           {"de": "Homeoffice", "question_en": "How many days per week is home office possible?",
            "question_ar": "⁦كم يوماً في الأسبوع يمكن العمل من المنزل؟⁩",
            "question_es": "¿Cuántos días por semana es posible teletrabajar?"},
           "Homeoffice", "two days a week", ["two days a week", "five days a week", "never", "one day a month"], 1, 0, 2),
        hw(21107, "reading", "match_pairs",
           {"de": "Bewerbungsfrist", "question_en": "What is the application deadline?",
            "question_ar": "⁦ما هو الموعد النهائي للتقديم؟⁩",
            "question_es": "¿Cuál es el plazo de solicitud?"},
           "deadline", "September 15th", ["September 15th", "October 1st", "August 30th", "no deadline"], 1, 0, 3),
        hw(21108, "listening", "listen_choose",
           {"question_en": "How long did Ms. Yilmaz work in administration?",
            "question_ar": "⁦كم سنة عملت السيدة يلماز في الإدارة؟⁩",
            "question_es": "¿Cuánto tiempo trabajó la Sra. Yilmaz en administración?"},
           "Ich habe zehn Jahre in der Verwaltung gearbeitet.",
           "Ich habe zehn Jahre in der Verwaltung gearbeitet.",
           ["Ich habe zehn Jahre in der Verwaltung gearbeitet.",
            "Ich habe fünf Jahre in der Verwaltung gearbeitet.",
            "Ich habe drei Jahre in der Verwaltung gearbeitet.",
            "Ich habe zwanzig Jahre in der Verwaltung gearbeitet."], 1, 0, 4),
        hw(21108, "listening", "listen_choose",
           {"question_en": "Why does Ms. Yilmaz want a new job?",
            "question_ar": "⁦لماذا تريد السيدة يلماز وظيفة جديدة؟⁩",
            "question_es": "¿Por qué quiere la Sra. Yilmaz un trabajo nuevo?"},
           "Weil ich wieder Vollzeit arbeiten möchte.",
           "Weil ich wieder Vollzeit arbeiten möchte und mich fachlich weiterentwickeln will.",
           ["Weil ich wieder Vollzeit arbeiten möchte und mich fachlich weiterentwickeln will.",
            "Weil ich mehr Geld verdienen möchte.",
            "Weil ich in eine andere Stadt ziehen möchte.",
            "Weil ich keine Arbeit mehr habe."], 1, 0, 5),
    ]
    hw_ex += text_ex

    # writing lesson exercises
    writing_ex = [
        hw(21109, "speaking", "repeat_prompt",
           {"sentence_de": "Ich habe drei Jahre Erfahrung in der Buchhaltung.",
            "hint_en": "I have three years of experience in accounting.",
            "hint_ar": "⁦لدي ثلاث سنوات خبرة في المحاسبة.⁩",
            "question_en": "Say this sentence about yourself aloud.",
            "question_ar": "⁦قل هذه الجملة عن نفسك بصوت عالٍ.⁩",
            "question_es": "Di esta frase sobre ti en voz alta."},
           "Ich habe drei Jahre Erfahrung in der Buchhaltung.",
           "Ich habe drei Jahre Erfahrung in der Buchhaltung.", None, 0, 0, 1),
        hw(21109, "writing", "type_fill_blank",
           {"sentence_de": "Ich bewerbe mich um die Stelle als ___.",
            "hint_en": "I am applying for the position as a ___.",
            "hint_ar": "⁦أتقدم لوظيفة كـ ___.⁩",
            "question_en": "Complete with a profession (e.g. Verkäuferin).",
            "question_ar": "⁦أكمل بمهنة (مثلاً:Bayerin).⁩",
            "question_es": "Completa con una profesión."},
           "Ich bewerbe mich um die Stelle als Verkäuferin.",
           "Verkäuferin", ["Verkäuferin"], 1, 0, 2),
        hw(21109, "speaking", "repeat_prompt",
           {"sentence_de": "Meine größte Stärke ist meine Zuverlässigkeit.",
            "hint_en": "My greatest strength is my reliability.",
            "hint_ar": "⁦أكبر نقاط قوتي هي موثوقيتي.⁩",
            "question_en": "Say this sentence aloud.",
            "question_ar": "⁦قل هذه الجملة بصوت عالٍ.⁩",
            "question_es": "Di esta frase en voz alta."},
           "Meine größte Stärke ist meine Zuverlässigkeit.",
           "Meine größte Stärke ist meine Zuverlässigkeit.", None, 0, 0, 3),
    ]
    hw_ex += writing_ex

    # review lesson exercises — recycled unit words
    review_ex = [
        hw(21110, "reading", "match_pairs",
           {"de": "die Einarbeitung", "question_en": "What does 'die Einarbeitung' mean?",
            "question_ar": "⁦ما معنى 'die Einarbeitung'؟⁩",
            "question_es": "¿Qué significa 'die Einarbeitung'?"},
           "die Einarbeitung", "onboarding", ["onboarding", "salary", "contract", "interview"], 1, 0, 1),
        hw(21110, "reading", "match_pairs",
           {"de": "die Kündigungsfrist", "question_en": "What does 'die Kündigungsfrist' mean?",
            "question_ar": "⁦ما معنى 'die Kündigungsfrist'؟⁩",
            "question_es": "¿Qué significa 'die Kündigungsfrist'?"},
           "die Kündigungsfrist", "notice period", ["notice period", "probation", "overtime", "leave"], 1, 0, 2),
        hw(21110, "reading", "match_pairs",
           {"de": "die Anforderung", "question_en": "What does 'die Anforderung' mean?",
            "question_ar": "⁦ما معنى 'die Anforderung'؟⁩",
            "question_es": "¿Qué significa 'die Anforderung'?"},
           "die Anforderung", "requirement", ["requirement", "benefit", "question", "answer"], 1, 0, 3),
        hw(21110, "reading", "match_pairs",
           {"de": "sich bewerben", "question_en": "What does 'sich bewerben' mean?",
            "question_ar": "⁦ما معنى 'sich bewerben'؟⁩",
            "question_es": "¿Qué significa 'sich bewerben'?"},
           "sich bewerben", "to apply (for a job)", ["to apply (for a job)", "to reject", "to hire", "to resign"], 1, 0, 4),
        hw(21110, "reading", "match_pairs",
           {"de": "die Gleitzeit", "question_en": "What does 'die Gleitzeit' mean?",
            "question_ar": "⁦ما معنى 'die Gleitzeit'؟⁩",
            "question_es": "¿Qué significa 'die Gleitzeit'?"},
           "die Gleitzeit", "flextime", ["flextime", "shift work", "part-time", "overtime"], 1, 0, 5),
        hw(21110, "writing", "type_fill_blank",
           {"sentence_de": "Das Vorstellungsgespräch ___ etwa eine Stunde.",
            "hint_en": "The job interview lasts about an hour.",
            "hint_ar": "⁦مقابلة العمل تستغرق نحو ساعة.⁩",
            "question_en": "Conjugate 'dauern' in Präteritum.",
            "question_ar": "⁦صرّف الفعل 'dauern' في الماضي البسيط.⁩",
            "question_es": "Conjuga 'dauern' en Präteritum."},
           "Das Vorstellungsgespräch dauerte etwa eine Stunde.",
           "dauerte", ["dauerte"], 1, 0, 6),
    ]
    hw_ex += review_ex

    # unit test exercises — is_test_pool=1, includes fill_blank
    test_ex = [
        hw(21111, "reading", "match_pairs",
           {"de": "Präteritum probe", "question_en": "Choose the correct Präteritum of 'machen' (wir).",
            "question_ar": "⁦اختر صيغة Präteritum الصحيحة لـ 'machen' (wir).⁩",
            "question_es": "Elige el Präteritum correcto de 'machen' (wir)."},
           "wir", "machten", ["machten", "machtest", "gemacht", "machen"], 1, 1, 1),
        hw(21111, "reading", "match_pairs",
           {"de": "als vs. wenn probe", "question_en": "Which fits a repeated event?",
            "question_ar": "⁦أي أداة تناسب حدثاً متكرراً؟⁩",
            "question_es": "¿Cuál corresponde a un evento repetido?"},
           "habit", "wenn", ["wenn", "als", "ob", "damit"], 1, 1, 2),
        hw(21111, "writing", "type_fill_blank",
           {"sentence_de": "Er ___ sich gestern um die Stelle.",
            "hint_en": "He applied for the position yesterday.",
            "hint_ar": "⁦تقدم بطلب الوظيفة بالأمس.⁩",
            "question_en": "Conjugate 'sich bewerben' in Präteritum.",
            "question_ar": "⁦صرّف الفعل 'sich bewerben' في الماضي البسيط.⁩",
            "question_es": "Conjuga 'sich bewerben' en Präteritum."},
           "Er bewarb sich gestern um die Stelle.",
           "bewarb", ["bewarb"], 1, 1, 3),
        hw(21111, "listening", "listen_choose",
           {"question_en": "Choose the correct Präteritum sentence.",
            "question_ar": "⁦اختر جملة الماضي البسيط الصحيحة.⁩",
            "question_es": "Elige la oración correcta en Präteritum."},
           "Sie arbeitete drei Jahre bei dieser Firma.",
           "Sie arbeitete drei Jahre bei dieser Firma.",
           ["Sie arbeitete drei Jahre bei dieser Firma.",
            "Sie arbeitet drei Jahre bei dieser Firma.",
            "Sie hat drei Jahre bei dieser Firma.",
            "Sie würde drei Jahre bei dieser Firma."], 1, 1, 4),
    ]
    hw_ex += test_ex

    # assign ids + lesson_ids
    for i, e in enumerate(hw_ex):
        e["id"] = ex_cursor + i
        e.pop("_hw", None)
    exercises_out.extend(hw_ex)
    ex_cursor += len(hw_ex)

    # --- remaining lessons: grammar/text/writing/review/unit_test entries ---
    lessons_out += [
        {"id": 21107, "unit_id": UNIT_ID, "level": LEVEL,
         "lesson_type": "text",
         "title_de": "Lestext: Eine Stellenanzeige verstehen",
         "title_en": "Reading: Understanding a Job Ad",
         "title_ar": "⁦نص: فهم إعلان وظيفة⁩",
         "title_es": "Texto: Entender un anuncio de trabajo",
         "sort_order": 7, "pass_threshold": 0.7,
         "grammar_content": None,
         "content_json": json.dumps(TEXT_21107, ensure_ascii=False)},
        {"id": 21108, "unit_id": UNIT_ID, "level": LEVEL,
         "lesson_type": "text",
         "title_de": "Hörtext: Ein Vorstellungsgespräch",
         "title_en": "Listening: A Job Interview",
         "title_ar": "⁦استماع: مقابلة عمل⁩",
         "title_es": "Escucha: Una entrevista de trabajo",
         "sort_order": 8, "pass_threshold": 0.7,
         "grammar_content": None,
         "content_json": json.dumps(TEXT_21108, ensure_ascii=False)},
        {"id": 21109, "unit_id": UNIT_ID, "level": LEVEL,
         "lesson_type": "writing",
         "title_de": "Produktion: Meine Bewerbung & Stärken",
         "title_en": "Production: My Application & Strengths",
         "title_ar": "⁦إنتاج: طلبي ونقاط قوتي⁩",
         "title_es": "Producción: Mi solicitud y fortalezas",
         "sort_order": 9, "pass_threshold": 0.7,
         "grammar_content": None, "content_json": None},
        {"id": 21110, "unit_id": UNIT_ID, "level": LEVEL,
         "lesson_type": "review",
         "title_de": "Wiederholung: Arbeitswelt & Präteritum",
         "title_en": "Review: Work World & Präteritum",
         "title_ar": "⁦مراجعة: عالم العمل والماضي البسيط⁩",
         "title_es": "Repaso: Mundo laboral y Präteritum",
         "sort_order": 10, "pass_threshold": 0.7,
         "grammar_content": None, "content_json": None},
        {"id": 21111, "unit_id": UNIT_ID, "level": LEVEL,
         "lesson_type": "unit_test",
         "title_de": "Einheitstest 25: Arbeitswelt & Bewerbung",
         "title_en": "Unit Test 25: Work & Applications",
         "title_ar": "⁦اختبار الوحدة 25: العمل والتقديم⁩",
         "title_es": "Examen de la unidad 25: Trabajo y solicitudes",
         "sort_order": 11, "pass_threshold": 0.8,
         "grammar_content": None, "content_json": None},
    ]
    lessons_out.sort(key=lambda l: l["sort_order"])

    data = {
        "version": "b1-u25-v1",
        "units": [{
            "id": UNIT_ID, "unit_number": 25, "level": LEVEL,
            "title_de": "Arbeitswelt & Bewerbung",
            "title_en": "Work & Job Applications",
            "title_ar": "⁦عالم العمل والتقديم للوظائف⁩",
            "title_es": "Mundo laboral y solicitudes de trabajo",
            "topic_key": TOPIC,
        }],
        "lessons": lessons_out,
        "words": words_out,
        "learn_cards": cards_out,
        "exercises": exercises_out,
        "reading_passages": [],
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"Wrote {OUT}")
    print(f"  units: {len(data['units'])} | lessons: {len(lessons_out)} | "
          f"words: {len(words_out)} | cards: {len(cards_out)} | "
          f"exercises: {len(exercises_out)}")


if __name__ == "__main__":
    main()
