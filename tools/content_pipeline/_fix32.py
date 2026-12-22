# Patch build_b1_unit_32.py unit metadata + print message
p = 'build_b1_unit_32.py'
s = open(p, encoding='utf-8').read()

old = '''        "unit_number": 31,
        "title_de": "Technik, Internet & Digitale Welt",
        "title_en": "Technology, Internet & Digital World",
        "title_ar": "\\u2066التكنولوجيا والإنترنت والعالم الرقمي\\u2069",
        "title_es": "Tecnología, internet y mundo digital",
        "topic_key": "b1_unit_50027",
        "sort_order": 7,
    })'''
new = '''        "unit_number": 32,
        "title_de": "Beziehungen, Gefühle & Kommunikation",
        "title_en": "Relationships, Feelings & Communication",
        "title_ar": "\\u2066العلاقات والمشاعر والتواصل\\u2069",
        "title_es": "Relaciones, sentimientos y comunicación",
        "topic_key": "b1_unit_50028",
        "sort_order": 8,
    })'''
assert old in s, 'unit block not found'
s = s.replace(old, new)

s = s.replace('print("Unit 31 built successfully!")', 'print("Unit 32 built successfully!")')

open(p, 'w', encoding='utf-8', newline='').write(s)
print('patched')
