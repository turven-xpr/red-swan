# Patch b1_unit32_words.py: fix lessons 21181-21183 with diverse real vocabulary
import sys, io, json, re
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
sys.path.insert(0, '.')
from b1_unit32_words import UNIT32_WORDS

def clean(l):
    l = l.strip().lower()
    l = re.sub(r'^(der|die|das|den|dem|des|ein|eine|einen|einem|einer|sich)\s+', '', l)
    return l.split('/')[0].split(',')[0].strip()

existing = set()
for f in ['assets/deutschy_content.json', 'assets/curriculum/level_a2.json', 'assets/curriculum/level_b1.json']:
    d = json.load(open(f, encoding='utf-8'))
    for w in d.get('words', []):
        existing.add(clean(w.get('lemma', '')))

def conj(pre, pret, part):
    return {"praesens": pre, "praeteritum": pret, "partizip_ii": part}

# ---------- new entries: (lesson_id, lemma, gender, pos, plural, en, ar, es, ex_de, ex_en, ex_ar, ex_es, conjugation_or_None)
NEW = [
    # ---- 21180 additions: replace removed das Dating / die Verlobte / die Bekannte ----
    (21180, "der Single", "der", "noun", "Single", "bachelor, single person", "العازب", "el soltero",
     "Der Single sucht eine Partnerin.", "The bachelor is looking for a partner.", "يبحث العازب عن شريكة.", "El soltero busca una pareja.", None),
    (21180, "die Partnersuche", "die", "noun", "Partnersuchen", "partner search, dating", "البحث عن شريك", "la búsqueda de pareja",
     "Die Partnersuche ist heute oft online.", "The partner search is often online today.", "البحث عن شريك أصبح غالباً عبر الإنترنت.", "La búsqueda de pareja hoy es a menudo en línea.", None),

    # ---- 21181 additions: fix duplicate Wut -> add 4 new emotion words ----
    (21181, "der Kummer", "der", "noun", "Kummer", "sorrow, grief", "الحزن الشديد", "la pena, el dolor",
     "Der Kummer war nach der Nachricht groß.", "The sorrow was great after the news.", "كان الحزن الشديد عظيماً بعد الخبر.", "La pena fue grande tras la noticia.", None),
    (21181, "die Scham", "die", "noun", "-", "shame", "الخزي", "la vergüenza",
     "Die Scham hielt ihn zurück.", "Shame held him back.", "أعاقه الخزي.", "La vergüenza lo frenó.", None),
    (21181, "die Enttäuschung", "die", "noun", "Enttäuschungen", "disappointment", "خيبة الأمل", "la decepción",
     "Die Enttäuschung war verständlich.", "The disappointment was understandable.", "كانت خيبة الأمل مفهومة.", "La decepción era comprensible.", None),
    (21181, "die Hoffnung", "die", "noun", "Hoffnungen", "hope", "الأمل", "la esperanza",
     "Die Hoffnung stirbt zuletzt.", "Hope dies last.", "الأمل يموت آخراً.", "La esperanza muere última.", None),

    # ---- 21182: Kommunikation & Konflikte (28) ----
    (21182, "die Kommunikation", "die", "noun", "-", "communication", "التواصل", "la comunicación",
     "Gute Kommunikation verhindert viele Konflikte.", "Good communication prevents many conflicts.", "التواصل الجيد يمنع العديد من النزاعات.", "Una buena comunicación previene muchos conflictos.", None),
    (21182, "kommunizieren", "-", "verb", "", "to communicate", "يتواصل", "comunicar",
     "Sie kommunizieren offen über ihre Gefühle.", "They communicate openly about their feelings.", "يتواصلان بصراحة عن مشاعرهما.", "Comunican abiertamente sobre sus sentimientos.",
     conj(["ich kommuniziere","du kommunizierst","er kommuniziert","wir kommunizieren","ihr kommuniziert","sie kommunizieren"],
          ["ich kommunizierte","du kommuniziertest","er kommunizierte","wir kommunizierten","ihr kommuniziertet","sie kommunizierten"],
          "kommuniziert")),
    (21182, "das Gespräch", "das", "noun", "Gespräche", "conversation", "المحادثة", "la conversación",
     "Das Gespräch dauerte zwei Stunden.", "The conversation lasted two hours.", "استمرت المحادثة ساعتين.", "La conversación duró dos horas.", None),
    (21182, "die Diskussion", "die", "noun", "Diskussionen", "discussion", "النقاش", "la discusión",
     "Die Diskussion war sehr hitzig.", "The discussion was very heated.", "كان النقاش حاداً جداً.", "La discusión fue muy acalorada.", None),
    (21182, "der Streit", "der", "noun", "Streite", "argument, quarrel", "الجدال", "la discusión, la pelea",
     "Der Streit eskalierte schnell.", "The argument escalated quickly.", "تصاعد الجدال بسرعة.", "La discusión escaló rápidamente.", None),
    (21182, "sich zanken", "-", "verb", "", "to bicker, squabble", "يتشاجر", "pelearse, reñir",
     "Die Kinder zanken sich um das Spielzeug.", "The children squabble over the toy.", "يتشاجر الأطفال على اللعبة.", "Los niños pelean por el juguete.",
     conj(["ich zanke mich","du zankst dich","er zankt sich","wir zanken uns","ihr zankt euch","sie zanken sich"],
          ["ich zankte mich","du zanktest dich","er zankte sich","wir zankten uns","ihr zanktet euch","sie zankten sich"],
          "sich gezankt")),
    (21182, "der Kompromiss", "der", "noun", "Kompromisse", "compromise", "التسوية", "el compromiso",
     "Beide Seiten mussten Kompromisse schließen.", "Both sides had to make compromises.", "كان على الطرفين إبرام تسويات.", "Ambas partes tuvieron que hacer compromisos.", None),
    (21182, "sich einigen", "-", "verb", "", "to agree", "يتفق", "ponerse de acuerdo",
     "Sie einigten sich nach langem Streit.", "They agreed after a long argument.", "اتفقا بعد جدال طويل.", "Se pusieron de acuerdo tras una larga discusión.",
     conj(["ich some mich","du einigst dich","er einigt sich","wir einigen uns","ihr einigt euch","sie einigen sich"],
          ["ich einigte mich","du einigtest dich","er einigte sich","wir einigten uns","ihr einigtet euch","sie einigten sich"],
          "sich geeinigt")),
    (21182, "das Missverständnis", "das", "noun", "Missverständnisse", "misunderstanding", "سوء الفهم", "el malentendido",
     "Ein Missverständnis verursachte den Streit.", "A misunderstanding caused the argument.", "تسبب سوء فهم في الجدال.", "Un malentendido causó la discusión.", None),
    (21182, "missverstehen", "-", "verb", "", "to misunderstand", "يسيء الفهم", "malinterpretar",
     "Er missverstand ihre Absichten.", "He misunderstood her intentions.", "أساء فهم نواياها.", "Malinterpretó sus intenciones.",
     conj(["ich missverstehe","du missverstehst","er missversteht","wir missverstehen","ihr missversteht","sie missverstehen"],
          ["ich missverstand","du missverstandest","er missverstand","wir missverstanden","ihr missverstandet","sie missverstanden"],
          "missverstanden")),
    (21182, "die Klarheit", "die", "noun", "-", "clarity", "الوضوح", "la claridad",
     "Klarheit hilft in schwierigen Gesprächen.", "Clarity helps in difficult conversations.", "الوضوح يساعد في المحادثات الصعبة.", "La claridad ayuda en conversaciones difíciles.", None),
    (21182, "klar", "-", "adj", "", "clear", "واضح", "claro",
     "Die Antwort war völlig klar.", "The answer was completely clear.", "كانت الإجابة واضحة تماماً.", "La respuesta era completamente clara.", None),
    (21182, "die Argumentation", "die", "noun", "Argumentationen", "argumentation", "الحجاج", "la argumentación",
     "Seine Argumentation war logisch.", "His argumentation was logical.", "كان حجته منطقية.", "Su argumentación era lógica.", None),
    (21182, "argumentieren", "-", "verb", "", "to argue (reason)", "يجادل", "argumentar",
     "Sie argumentiert mit Fakten.", "She argues with facts.", "تجادل بالحقائق.", "Argumenta con hechos.",
     conj(["ich argumentiere","du argumentierst","er argumentiert","wir argumentieren","ihr argumentiert","sie argumentieren"],
          ["ich argumentierte","du argumentiertest","er argumentierte","wir argumentierten","ihr argumentiertet","sie argumentierten"],
          "argumentiert")),
    (21182, "die Überzeugung", "die", "noun", "Überzeugungen", "conviction", "القناعة", "la convicción",
     "Er handelte aus fester Überzeugung.", "He acted out of firm conviction.", "تصرف بقناعة راسخة.", "Actuó con firme convicción.", None),
    (21182, "überzeugend", "-", "adj", "", "convincing", "مقنع", "convincente",
     "Seine Argumente waren sehr überzeugend.", "His arguments were very convincing.", "كانت حججه مقنعة جداً.", "Sus argumentos eran muy convincentes.", None),
    (21182, "der Dialog", "der", "noun", "Dialoge", "dialogue", "الحوار", "el diálogo",
     "Der Dialog zwischen den Partnern war respektvoll.", "The dialogue between the partners was respectful.", "كان الحوار بين الشريكين محترماً.", "El diálogo entre las parejas fue respetuoso.", None),
    (21182, "die Aussprache", "die", "noun", "Aussprache", "pronunciation", "النطق", "la pronunciación",
     "Die Aussprache war deutlich.", "The pronunciation was clear.", "كان النطق واضحاً.", "La pronunciación era clara.", None),
    (21182, "aussprechen", "-", "verb", "", "to pronounce", "ينطق", "pronunciar",
     "Er spricht das Wort falsch aus.", "He pronounces the word incorrectly.", "ينطق الكلمة بشكل خاطئ.", "Pronuncia la palabra incorrectamente.",
     conj(["ich spreche aus","du sprichst aus","er spricht aus","wir sprechen aus","ihr sprecht aus","sie sprechen aus"],
          ["ich sprach aus","du sprachst aus","er sprach aus","wir sprachen aus","ihr spracht aus","sie sprachen aus"],
          "ausgesprochen")),
    (21182, "die Betonung", "die", "noun", "Betonungen", "emphasis, stress", "التشديد", "el énfasis, el acento",
     "Die Betonung lag auf dem letzten Wort.", "The emphasis was on the last word.", "كان التشديد على الكلمة الأخيرة.", "El énfasis estaba en la última palabra.", None),
    (21182, "betonen", "-", "verb", "", "to emphasize", "يشدد", "enfatizar",
     "Sie betonte die Wichtigkeit des Themas.", "She emphasized the importance of the topic.", "شددت على أهمية الموضوع.", "Enfatizó la importancia del tema.",
     conj(["ich betone","du betonst","er betont","wir betonen","ihr betont","sie betonen"],
          ["ich betonte","du betontest","er betonte","wir betonten","ihr betontet","sie betonten"],
          "betont")),
    (21182, "der Ton", "der", "noun", "Töne", "tone", "النبرة", "el tono",
     "Der Ton im Gespräch war freundlich.", "The tone in the conversation was friendly.", "كانت النبرة في المحادثة ودية.", "El tono en la conversación fue amable.", None),
    (21182, "der Tonfall", "der", "noun", "Tonfälle", "tone of voice", "نبرة الصوت", "el tono de voz",
     "Der Tonfall verriet seine Unsicherheit.", "The tone of voice revealed his insecurity.", "كشفت نبرة الصوت عدم ثقته.", "El tono de voz reveló su inseguridad.", None),
    (21182, "die Mimik", "die", "noun", "-", "facial expressions", "تعبيرات الوجه", "la expresión facial",
     "Die Mimik zeigte ihre Überraschung.", "The facial expressions showed her surprise.", "أظهرت تعابير وجهها دهشتها.", "La expresión facial mostró su sorpresa.", None),
    (21182, "die Gestik", "die", "noun", "-", "gestures", "الإيماءات", "los gestos",
     "Die Gestik war sehr ausdrucksstark.", "The gestures were very expressive.", "كانت الإيماءات معبّرة جداً.", "Los gestos eran muy expresivos.", None),
    (21182, "die Körpersignale", "die", "noun", "-", "body signals", "إشارات الجسم", "las señales corporales",
     "Körpersignale sagen oft mehr als Worte.", "Body signals often say more than words.", "إشارات الجسم تقول غالباً أكثر من الكلمات.", "Las señales corporales a menudo dicen más que las palabras.", None),
    (21182, "die Wortwahl", "die", "noun", "-", "choice of words", "اختيار الكلمات", "la elección de palabras",
     "Die Wortwahl war sehr respektvoll.", "The choice of words was very respectful.", "كان اختيار الكلمات محترماً جداً.", "La elección de palabras fue muy respetuosa.", None),
    (21182, "der Zuhörer", "der", "noun", "Zuhörer", "listener", "المستمع", "el oyente, el escucha",
     "Der Zuhörer nickte zustimmend.", "The listener nodded in agreement.", "أومأ المستمع بالموافقة.", "El oyente asintió.", None),

    # ---- 21183: Zusammenleben & Nachbarschaft (28) ----
    (21183, "die Nachbarschaft", "die", "noun", "Nachbarschaften", "neighborhood", "الحي", "el vecindario",
     "Die Nachbarschaft kennt sich seit Jahren.", "The neighborhood has known each other for years.", "يعرف أهل الحي بعضهم منذ سنوات.", "El vecindario se conoce desde hace años.", None),
    (21183, "die Gemeinde", "die", "noun", "Gemeinden", "municipality", "البلدية", "el municipio",
     "Die Gemeinde organisiert ein Fest.", "The municipality organizes a festival.", "تنظم البلدية مهرجاناً.", "El municipio organiza un festival.", None),
    (21183, "der Verein", "der", "noun", "Vereine", "club, association", "النادي، الجمعية", "el club, la asociación",
     "Der Verein trifft sich jeden Montag.", "The club meets every Monday.", "يجتمع النادي كل يوم اثنين.", "El club se reúne cada lunes.", None),
    (21183, "sich unterhalten", "-", "verb", "", "to converse", "يتحدث", "conversar",
     "Die Nachbarn unterhalten sich am Zaun.", "The neighbors converse at the fence.", "يتحدث الجيران عند السياج.", "Los vecinos conversan en la valla.",
     conj(["ich unterhalte mich","du unterhältst dich","er unterhält sich","wir unterhalten uns","ihr unterhält euch","sie unterhalten sich"],
          ["ich unterhielt mich","du unterhieltest dich","er unterhielt sich","wir unterhielten uns","ihr unterhieltet euch","sie unterhielten sich"],
          "sich unterhalten")),
    (21183, "die Freiwilligenarbeit", "die", "noun", "-", "volunteer work", "العمل التطوعي", "el trabajo voluntario",
     "Freiwilligenarbeit ist in der Gemeinde wichtig.", "Volunteer work is important in the community.", "العمل التطوعي مهم في المجتمع.", "El trabajo voluntario es importante en la comunidad.", None),
    (21183, "die Bürgerinitiative", "die", "noun", "Bürgerinitiativen", "citizens' initiative", "المبادرة المدنية", "la iniciativa ciudadana",
     "Die Bürgerinitiative fightet für den Spielplatz.", "The citizens' initiative fights for the playground.", "تكافح المبادرة المدنية من أجل الملعب.", "La iniciativa ciudadana lucha por el parque infantil.", None),
    (21183, "die Nachbarschaftshilfe", "die", "noun", "-", "neighborhood help", "مساعدة الجيران", "la ayuda vecinal",
     "Nachbarschaftshilfe funktioniert seit Jahren.", "Neighborhood help has worked for years.", "تعمل مساعدة الجيران منذ سنوات.", "La ayuda vecinal funciona desde hace años.", None),
    (21183, "die Wohngemeinschaft", "die", "noun", "Wohngemeinschaften", "shared flat, flatshare", "السكن المشترك", "la vivienda compartida",
     "In der Wohngemeinschaft kochen sie abwechselnd.", "In the flatshare they cook in turns.", "في السكن المشترك يطبخون بالتناوب.", "En la vivienda compartida cocinan por turnos.", None),
    (21183, "die Mitbewohnerin", "die", "noun", "Mitbewohnerinnen", "female flatmate", "زميلة السكن", "la compañera de piso",
     "Die Mitbewohnerin putzt das Bad.", "The flatmate cleans the bathroom.", "تنظف زميلة السكن الحمام.", "La compañera de piso limpia el baño.", None),
    (21183, "der Mitmieter", "der", "noun", "Mitmieter", "co-tenant", "شريك المستأجر", "el coinquilino",
     "Der Mitmieter zahlt die Hälfte der Miete.", "The co-tenant pays half the rent.", "يدفع شريك المستأجر نصف الإيجار.", "El coinquilino paga la mitad del alquiler.", None),
    (21183, "die Hausgemeinschaft", "die", "noun", "Hausgemeinschaften", "housing community", "مجتمع المنزل", "la comunidad de vecinos",
     "Die Hausgemeinschaft trifft sich im Hof.", "The housing community meets in the courtyard.", "يجتمع مجتمع المنزل في الفناء.", "La comunidad de vecinos se reúne en el patio.", None),
    (21183, "der Hausmeister", "der", "noun", "Hausmeister", "caretaker, janitor", "المشرف على المنزل", "el portero, el conserje",
     "Der Hausmeister repariert das Dach.", "The caretaker repairs the roof.", "يصلح المشرف على المنزل السقف.", "El conserje repara el tejado.", None),
    (21183, "die Hausverwaltung", "die", "noun", "Hausverwaltungen", "property management", "إدارة المبنى", "la administración del edificio",
     "Die Hausverwaltung kümmert sich um die Nebenkosten.", "The property management takes care of the ancillary costs.", "تهتم إدارة المبنى بالنفقات الإضافية.", "La administración del edificio se encarga de los gastos.", None),
    (21183, "der Briefkasten", "der", "noun", "Briefkästen", "mailbox", "صندوق البريد", "el buzón",
     "Der Briefkasten ist am Eingang.", "The mailbox is at the entrance.", "صندوق البريد عند المدخل.", "El buzón está en la entrada.", None),
    (21183, "die Klingel", "die", "noun", "Klingeln", "doorbell", "الجرس", "el timbre",
     "Die Klingel läutet plötzlich.", "The doorbell rings suddenly.", "يرن الجرس فجأة.", "El timbre suena de repente.", None),
    (21183, "die Haustür", "die", "noun", "Haustüren", "front door", "الباب الرئيسي", "la puerta principal",
     "Die Haustür wurde nicht abgeschlossen.", "The front door was not locked.", "لم يُقفل الباب الرئيسي.", "La puerta principal no fue cerrada con llave.", None),
    (21183, "das Treppenhaus", "das", "noun", "Treppenhäuser", "stairwell", "بيت السلم", "la escalera, el rellano",
     "Das Treppenhaus ist sehr hell.", "The stairwell is very bright.", "بيت السلم مضاء جداً.", "La escalera es muy luminosa.", None),
    (21183, "die Warmmiete", "die", "noun", "Warmmieten", "warm rent (incl. utilities)", "الإيجار الشامل", "el alquiler con servicios",
     "Die Warmmiete enthält Heizung und Wasser.", "The warm rent includes heating and water.", "يتضمن الإيجار الشامل التدفئة والماء.", "El alquiler con servicios incluye calefacción y agua.", None),
    (21183, "die Bürgschaft", "die", "noun", "Bürgschaften", "surety, guarantee", "الكفالة", "la fianza, la garantía",
     "Der Vermieter verlangt eine Bürgschaft.", "The landlord requires a guarantee.", "يطالب المؤجر بكفالة.", "El casero exige una fianza.", None),
    (21183, "der Vermieter", "der", "noun", "Vermieter", "landlord", "المؤجر", "el casero, el propietario",
     "Der Vermieter erhöhte die Miete.", "The landlord increased the rent.", "زاد المؤجر الإيجار.", "El casero aumentó el alquiler.", None),
    (21183, "der Mieter", "der", "noun", "Mieter", "tenant", "المستأجر", "el inquilino",
     "Der Mieter wohnt seit fünf Jahren hier.", "The tenant has lived here for five years.", "يسكن المستأجر هنا منذ خمس سنوات.", "El inquilino vive aquí desde hace cinco años.", None),
    (21183, "der Untermieter", "der", "noun", "Untermieter", "subtenant", "المستأجر الفرعي", "el subinquilino",
     "Der Untermieter zahlt nur für ein Zimmer.", "The subtenant pays only for one room.", "يدفع المستأجر الفرعي لغرفة واحدة فقط.", "El subinquilino paga solo por una habitación.", None),
    (21183, "der Nachmieter", "der", "noun", "Nachmieter", "successor tenant", "المستأجر اللاحق", "el siguiente inquilino",
     "Der Nachmieter zieht im Herbst ein.", "The successor tenant moves in during autumn.", "ينتقل المستأجر اللاحق في الخريف.", "El siguiente inquilino se muda en otoño.", None),
    (21183, "die Hausordnung", "die", "noun", "Hausordnungen", "house rules", "قواعد المنزل", "las normas de la casa",
     "Die Hausordnung verbietet laute Musik.", "The house rules forbid loud music.", "تحظر قواعد المنزل الموسيقى الصاخبة.", "Las normas de la casa prohíben la música alta.", None),
    (21183, "sich wohlfühlen", "-", "verb", "", "to feel comfortable", "يشعر بالراحة", "sentirse cómodo",
     "Die Gäste fühlen sich in der Wohnung wohl.", "The guests feel comfortable in the apartment.", "يشعر الضيوف بالراحة في الشقة.", "Los invitados se sienten cómodos en el piso.",
     conj(["ich fühle mich wohl","du fühlst dich wohl","er fühlt sich wohl","wir fühlen uns wohl","ihr fühlt euch wohl","sie fühlen sich wohl"],
          ["ich fühlte mich wohl","du fühltest dich wohl","er fühlte sich wohl","wir fühlten uns wohl","ihr fühltet euch wohl","sie fühlten sich wohl"],
          "sich wohlgefühlt")),
    (21183, "der Gärtner", "der", "noun", "Gärtner", "gardener", "البستاني", "el jardinero",
     "Der Gärtner pflegt den Garten.", "The gardener tends the garden.", "يرعى البستاني الحديقة.", "El jardinero cuida el jardín.", None),
    (21183, "der Keller", "der", "noun", "Keller", "basement, cellar", "القبو", "el sótano",
     "Der Keller ist kalt und dunkel.", "The cellar is cold and dark.", "القبو بارد ومظلم.", "El sótano es frío y oscuro.", None),
    (21183, "die Putzhilfe", "die", "noun", "Putzhilfen", "cleaning help", "مساعدة التنظيف", "la ayuda de limpieza",
     "Die Putzhilfe kommt zweimal pro Woche.", "The cleaning help comes twice a week.", "تأتي مساعدة التنظيف مرتين أسبوعياً.", "La ayuda de limpieza viene dos veces por semana.", None),
]

def make_entry(t):
    (lid, lemma, gender, pos, plural, en, ar, es, ex_de, ex_en, ex_ar, ex_es, c) = t
    e = {"lesson_id": lid, "lemma": lemma, "gender": gender, "pos": pos, "plural": plural,
         "translation_en": en, "translation_ar": ar, "translation_es": es,
         "example_sentence_de": ex_de, "example_sentence_en": ex_en,
         "example_sentence_ar": ex_ar, "example_sentence_es": ex_es}
    if c: e["conjugation"] = c
    return e

# Remove broken entries
words = [w for w in UNIT32_WORDS
         if not (w['lesson_id'] == 21181 and w['lemma'] == 'die Wut' and 'schwand' in w['example_sentence_de'])
         and not (w['lesson_id'] == 21180 and w['lemma'] in ('das Dating', 'die Verlobte', 'die Bekannte'))
         and w['lesson_id'] not in (21182, 21183)]

# Remove all duplicate-lemma entries in 21181 (keep first 'die Wut')
seen = set()
clean_words = []
for w in words:
    key = (w['lesson_id'], w['lemma'])
    if key in seen:
        continue
    seen.add(key)
    clean_words.append(w)
words = clean_words

# Append new entries
words.extend(make_entry(t) for t in NEW)

# Collision + self-dup check
coll = [w['lemma'] for w in words if clean(w['lemma']) in existing]
self_dups = [l for l, n in __import__('collections').Counter(clean(w['lemma']) for w in words).items() if n > 1]
print('COLLISIONS:', coll)
print('SELF-DUPS:', self_dups)

# Renumber ids sequentially per lesson
idc = 2775
per_lesson = {}
for w in words:
    per_lesson.setdefault(w['lesson_id'], []).append(w)
for lid in sorted(per_lesson):
    for w in per_lesson[lid]:
        w['id'] = idc
        idc += 1
print('total words:', len(words), 'id range:', words[0]['id'], '-', words[-1]['id'])
for lid in sorted(per_lesson):
    print('lesson', lid, ':', len(per_lesson[lid]), 'words')

if coll or self_dups:
    print('ABORT: fix collisions first')
    sys.exit(1)

# Write file back
import pprint
header = '''# Unit 32 (50028): Beziehungen, Gefühle & Kommunikation
# Grammar: Konjunktiv II Formen
# 4 vocab lessons x 28 words = 112 words, IDs 2775-2886
# Lesson map: 21180 Beziehungen & Partnerschaft | 21181 Gefühle & Emotionen
#             21182 Kommunikation & Konflikte | 21183 Zusammenleben & Nachbarschaft

UNIT32_WORDS = '''
with open('b1_unit32_words.py', 'w', encoding='utf-8') as f:
    f.write(header)
    f.write(pprint.pformat(words, width=110, sort_dicts=False))
    f.write('\n')
print('file rewritten')
