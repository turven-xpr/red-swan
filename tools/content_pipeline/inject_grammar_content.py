#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
inject_grammar_content.py
Injects rich trilingual structured content_json into Lesson 10315 (and other grammar lessons).
Syncs to build/flutter_assets and build/web/assets.
"""

import json
import shutil
import os

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", ".."))

CONTENT_PATH = os.path.join(PROJECT_ROOT, "assets", "deutschy_content.json")
BUILD_FLUTTER_PATH = os.path.join(PROJECT_ROOT, "build", "flutter_assets", "assets", "deutschy_content.json")
BUILD_WEB_PATH = os.path.join(PROJECT_ROOT, "build", "web", "assets", "assets", "deutschy_content.json")

def iso(latin: str) -> str:
    """Isolates Latin text inside Arabic RTL strings using Unicode LRI and PDI."""
    clean = latin.replace('\u2066', '').replace('\u2069', '').strip()
    return f"\u2066{clean}\u2069"

GRAMMAR_10315 = {
    "title_de": "Der Wunsch: möchten & Satzklammer",
    "title_en": "Polite Requests: möchten & Sentence Bracket",
    "title_ar": f"الطلب بأدب: {iso('möchten')} وقوس الجملة {iso('(Satzklammer)')}",
    "title_es": "Peticiones corteses: möchten y la estructura Satzklammer",
    "explanation_de": "Wir verwenden das Modalverb möchten, um Wünsche und Bitten im Alltag besonders höflich auszudrücken. Es ist zentral für die Goethe A1 Prüfung (z. B. im Café bestellen oder sich zu einem Kurs anmelden).",
    "explanation_en": "We use the modal verb möchten to express wishes and requests with great politeness ('would like'). It is central to the Goethe A1 exam (e.g. ordering in a café, shopping, or registering for a course).",
    "explanation_ar": f"نستخدم الفعل {iso('möchten')} للتعبير عن الرغبة والطلب بأدب شديد ('أود / أرغب')، وهو من أهم الأفعال في اختبار {iso('Goethe A1')} (مثل طلب شيء في مقهى أو التسجيل في دورة).",
    "explanation_es": "Usamos el verbo modal möchten para expresar deseos y peticiones con gran cortesía ('me gustaría / quisiera'). Es fundamental para el examen Goethe A1 (por ejemplo, pedir en una cafetería, comprar o inscribirse en un curso).",
    "conjugation_table": {
        "verb": "möchten",
        "title_en": "Conjugation of möchten",
        "title_ar": f"تصريف الفعل {iso('möchten')}",
        "title_es": "Conjugación de möchten",
        "rows": [
            {
                "pronoun": "ich",
                "form": "möchte",
                "stem": "möcht",
                "ending": "e",
                "translation_en": "I would like",
                "translation_ar": "أود / أرغب",
                "translation_es": "quisiera / me gustaría",
                "highlight": True
            },
            {
                "pronoun": "du",
                "form": "möchtest",
                "stem": "möcht",
                "ending": "est",
                "translation_en": "you would like",
                "translation_ar": "تود / ترغب",
                "translation_es": "quisieras / te gustaría",
                "highlight": False
            },
            {
                "pronoun": "er / sie / es",
                "form": "möchte",
                "stem": "möcht",
                "ending": "e",
                "translation_en": "he/she/it would like",
                "translation_ar": "هو / هي تود",
                "translation_es": "él / ella quisiera",
                "highlight": True
            },
            {
                "pronoun": "wir",
                "form": "möchten",
                "stem": "möcht",
                "ending": "en",
                "translation_en": "we would like",
                "translation_ar": "نود / نرغب",
                "translation_es": "quisiéramos / nos gustaría",
                "highlight": False
            },
            {
                "pronoun": "ihr",
                "form": "möchtet",
                "stem": "möcht",
                "ending": "et",
                "translation_en": "you (pl.) would like",
                "translation_ar": "تودون / ترغبون",
                "translation_es": "quisierais / os gustaría",
                "highlight": False
            },
            {
                "pronoun": "Sie / sie",
                "form": "möchten",
                "stem": "möcht",
                "ending": "en",
                "translation_en": "you (formal) / they would like",
                "translation_ar": "حضرتك تود / هم يودون",
                "translation_es": "usted quisiera / ellos quisieran",
                "highlight": False
            }
        ]
    },
    "tips": [
        {
            "title_en": "Golden Rule: Matching Forms",
            "title_ar": "قاعدة ذهبية: تطابق التصريف",
            "title_es": "Regla de oro: Formas idénticas",
            "body_en": "Notice that the conjugation for 'ich' is always identical to 'er / sie / es' (both end in -e: ich möchte / er möchte)!",
            "body_ar": f"لاحظ أن تصريف {iso('ich')} يساوي دائماً تصريف {iso('er / sie / es')} (كلاهما ينتهي بـ {iso('-e')}: {iso('ich möchte / er möchte')})!",
            "body_es": "¡Observa que la conjugación de 'ich' es siempre idéntica a la de 'er / sie / es' (ambas terminan en -e: ich möchte / er möchte)!",
            "icon_name": "lightbulb"
        }
    ],
    "bracket_diagram": {
        "title_en": "The Sentence Bracket (Satzklammer)",
        "title_ar": f"قاعدة القوس الجملي {iso('(Satzklammer)')}",
        "title_es": "La estructura de corchete (Satzklammer)",
        "explanation_en": "When a second verb is used, the conjugated auxiliary verb (möchte) stands in Position 2, while the main action verb moves to the very end of the sentence in the infinitive (Infinitiv):",
        "explanation_ar": f"عندما يأتي فعل آخر في الجملة، يقف الفعل المساعد {iso('(möchte)')} في الموقع 2، بينما يذهب الفعل الأساسي إلى نهاية الجملة في صيغة المصدر {iso('(Infinitiv)')}:",
        "explanation_es": "Cuando se utiliza un segundo verbo, el verbo auxiliar conjugado (möchte) se coloca en la Posición 2, mientras que el verbo principal va al final de la oración en infinitivo (Infinitiv):",
        "formula": "Position 2 [möchte] ... Satzende [Infinitiv]",
        "examples": [
            {
                "position_1": "Ich",
                "position_2": "möchte",
                "mittelfeld": "Deutsch",
                "satzende": "lernen",
                "audio": "Ich möchte Deutsch lernen.",
                "translation_en": "I would like to learn German.",
                "translation_ar": "أود أن أتعلم الألمانية.",
                "translation_es": "Quisiera aprender alemán."
            },
            {
                "position_1": "Ich",
                "position_2": "möchte",
                "mittelfeld": "bitte ein Formular",
                "satzende": "ausfüllen",
                "audio": "Ich möchte bitte ein Formular ausfüllen.",
                "translation_en": "I would like to fill out a form, please.",
                "translation_ar": "أود من فضلك أن أملأ استمارة.",
                "translation_es": "Quisiera rellenar un formulario, por favor."
            },
            {
                "position_1": "Ich",
                "position_2": "möchte",
                "mittelfeld": "einen Kaffee",
                "satzende": "trinken",
                "audio": "Ich möchte einen Kaffee trinken.",
                "translation_en": "I would like to drink a coffee.",
                "translation_ar": "أود أن أشرب قهوة.",
                "translation_es": "Quisiera tomar un café."
            }
        ]
    },
    "sections": [
        {
            "title_de": "Bestellung ohne zweites Verb",
            "title_en": "Ordering without a second verb",
            "title_ar": "الطلب مع اسم فقط (بدون فعل ثانٍ)",
            "title_es": "Petición directa con sustantivo (sin segundo verbo)",
            "content_en": "If there is no second action verb, simply use the noun in the accusative case as the direct object of your request:",
            "content_ar": f"إذا لم يوجد فعل ثانٍ، يكتفى بذكر الاسم (في حالة النصب {iso('Akkusativ')}) كهدف مباشر للطلب:",
            "content_es": "Si no hay un segundo verbo de acción, simplemente se usa el sustantivo en caso acusativo como objeto directo de la petición:",
            "examples": [
                {
                    "german": "Ich möchte einen Kaffee, bitte.",
                    "highlight_token": "einen Kaffee",
                    "translation_en": "I would like a coffee, please.",
                    "translation_ar": "أود قهوة من فضلك.",
                    "translation_es": "Quisiera un café, por favor."
                },
                {
                    "german": "Wir möchten die Rechnung, bitte.",
                    "highlight_token": "die Rechnung",
                    "translation_en": "We would like the bill, please.",
                    "translation_ar": "نود الفاتورة من فضلك.",
                    "translation_es": "Quisiéramos la cuenta, por favor."
                }
            ]
        }
    ]
}

def main():
    with open(CONTENT_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)

    updated = False
    for lesson in data.get("lessons", []):
        if lesson.get("id") == 10315:
            lesson["content_json"] = json.dumps(GRAMMAR_10315, ensure_ascii=False)
            updated = True
            print("Updated Lesson 10315 content_json!")
            break

    if not updated:
        print("ERROR: Lesson 10315 not found!")
        return

    with open(CONTENT_PATH, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"Saved to {CONTENT_PATH}")

    # Sync to build directories
    for path in [BUILD_FLUTTER_PATH, BUILD_WEB_PATH]:
        if os.path.exists(os.path.dirname(path)):
            shutil.copy2(CONTENT_PATH, path)
            print(f"Synced to {path}")

if __name__ == "__main__":
    main()
