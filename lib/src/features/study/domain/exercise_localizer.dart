import 'curriculum_models.dart';
import 'feedback_translations_data.dart';

/// Representation of a translated item shown in the feedback card after answering.
class FeedbackTranslation {
  const FeedbackTranslation({
    required this.german,
    required this.translation,
    this.audioText,
  });

  final String german;
  final String translation;
  final String? audioText;
}

/// Comprehensive localization utility for curriculum exercises, question prompts,
/// vocabulary options, sentence hints, and skill badges across English, Arabic, and Spanish.
class ExerciseLocalizer {
  const ExerciseLocalizer._();

  /// Maps English vocabulary translations to Arabic and Spanish
  static const Map<String, ({String ar, String es})> _vocabularyMap = {
    'apartment': (ar: 'شقة', es: 'apartamento'),
    'house': (ar: 'منزل / بيت', es: 'casa'),
    'room': (ar: 'غرفة', es: 'habitación'),
    'kitchen': (ar: 'مطبخ', es: 'cocina'),
    'bathroom': (ar: 'حمام', es: 'baño'),
    'balcony': (ar: 'شرفة', es: 'balcón'),
    'garden': (ar: 'حديقة', es: 'jardín'),
    'table': (ar: 'طاولة', es: 'mesa'),
    'chair': (ar: 'كرسي', es: 'silla'),
    'bed': (ar: 'سرير', es: 'cama'),
    'wardrobe / closet': (ar: 'خزانة', es: 'armario'),
    'sofa / couch': (ar: 'أريكة', es: 'sofá'),
    'lamp': (ar: 'مصباح', es: 'lámpara'),
    'door': (ar: 'باب', es: 'puerta'),
    'window': (ar: 'نافذة', es: 'ventana'),
    'rent': (ar: 'إيجار', es: 'alquiler'),
    'big / large': (ar: 'كبير', es: 'grande'),
    'small': (ar: 'صغير', es: 'pequeño'),
    'bright': (ar: 'مضيء / مشرق', es: 'luminoso'),
    'dark': (ar: 'مظلم', es: 'oscuro'),
    'expensive': (ar: 'غالٍ', es: 'caro'),
    'cheap': (ar: 'رخيص', es: 'barato'),
    'quiet / calm': (ar: 'هادئ', es: 'tranquilo'),
    'to get up': (ar: 'يستيقظ / ينهض', es: 'levantarse'),
    'to tidy up': (ar: 'يرتّب / ينظف', es: 'ordenar'),
    'to watch TV': (ar: 'يشاهد التلفاز', es: 'ver la televisión'),
    'to call (phone)': (ar: 'يتصل هاتفياً', es: 'llamar'),
    'there is / there are': (ar: 'يوجد / هناك', es: 'hay'),

    'Germany': (ar: 'ألمانيا', es: 'Alemania'),
    'Morocco': (ar: 'المغرب', es: 'Marruecos'),
    'Syria': (ar: 'سوريا', es: 'Siria'),
    'Spain': (ar: 'إسبانيا', es: 'España'),
    'Egypt': (ar: 'مصر', es: 'Egipto'),
    'German (language)': (ar: 'الألمانية', es: 'alemán'),
    'Arabic (language)': (ar: 'العربية', es: 'árabe'),
    'English (language)': (ar: 'الإنجليزية', es: 'inglés'),
    'Spanish (language)': (ar: 'الإسبانية', es: 'español'),
    'first name': (ar: 'الاسم الأول', es: 'nombre de pila'),
    'last name': (ar: 'اسم العائلة', es: 'apellido'),
    'last name / surname': (ar: 'اسم العائلة', es: 'apellido'),
    'date of birth': (ar: 'تاريخ الميلاد', es: 'fecha de nacimiento'),
    'place of birth': (ar: 'مكان الميلاد', es: 'lugar de nacimiento'),
    'nationality': (ar: 'الجنسية', es: 'nacionalidad'),
    'marital status': (ar: 'الحالة الاجتماعية', es: 'estado civil'),
    'address': (ar: 'عنوان', es: 'dirección'),
    'street': (ar: 'شارع', es: 'calle'),
    'house number': (ar: 'رقم المنزل', es: 'número de casa'),
    'postal code': (ar: 'الرمز البريدي', es: 'código postal'),
    'place of residence': (ar: 'مكان الإقامة', es: 'lugar de residencia'),
    'residence': (ar: 'مكان الإقامة', es: 'residencia'),
    'telephone': (ar: 'هاتف', es: 'teléfono'),
    'email': (ar: 'بريد إلكتروني', es: 'correo electrónico'),
    'signature': (ar: 'توقيع', es: 'firma'),
    'form': (ar: 'استمارة', es: 'formulario'),
    'single (unmarried)': (ar: 'أعزب', es: 'soltero'),
    'married': (ar: 'متزوج', es: 'casado'),
    'divorced': (ar: 'مطلق', es: 'divorciado'),
    'profession': (ar: 'مهنة', es: 'profesión'),
    'profession / occupation': (ar: 'مهنة', es: 'profesión'),
    'university student': (ar: 'طالب جامعي', es: 'estudiante'),
    'school pupil': (ar: 'تلميذ مدرسي', es: 'alumno'),
    'would like': (ar: 'يرغب / يود', es: 'gustaría'),
    'i would like': (ar: 'أود / أرغب', es: 'me gustaría / quisiera'),
    'we would like': (ar: 'نود / نرغب', es: 'nos gustaría / quisiéramos'),
    'they would like': (ar: 'هم يودون / يرغبون', es: 'les gustaría / ellos quisieran'),
    'you would like': (ar: 'أنت تود / ترغب', es: 'te gustaría / tú quisieras'),
    'he/she/it would like': (ar: 'هو / هي تود', es: 'le gustaría / él quisiera'),
    'you (pl.) would like': (ar: 'أنتم تودون / ترغبون', es: 'os gustaría / quisierais'),
    'you (formal) / they would like': (ar: 'حضرتكم تودون / هم يودون', es: 'les gustaría / ustedes quisieran'),
    'can / to be able to': (ar: 'يستطيع / يقدر على', es: 'poder / ser capaz de'),
    'must / to have to': (ar: 'يجب / يلزم', es: 'deber / tener que'),
    'to want': (ar: 'يريد / يرغب', es: 'querer'),
    'to like': (ar: 'يحب / يروق له', es: 'gustar'),
    'i am': (ar: 'أنا أكون / أنا', es: 'soy / estoy'),
    'i have': (ar: 'عندي / لدي', es: 'tengo'),
    'i know': (ar: 'أعرف', es: 'sé / conozco'),
    'to fill out': (ar: 'يملأ استمارة', es: 'rellenar'),

    'mother': (ar: 'أمّ', es: 'madre'),
    'father': (ar: 'أب', es: 'padre'),
    'parents': (ar: 'والدان', es: 'padres'),
    'child': (ar: 'طفل', es: 'niño'),
    'son': (ar: 'ابن', es: 'hijo'),
    'daughter': (ar: 'ابنة', es: 'hija'),
    'brother': (ar: 'أخ', es: 'hermano'),
    'sister': (ar: 'أخت', es: 'hermana'),
    'grandmother': (ar: 'جدّة', es: 'abuela'),
    'grandfather': (ar: 'جدّ', es: 'abuelo'),
    'uncle': (ar: 'عمّ / خال', es: 'tío'),
    'aunt': (ar: 'عمّة / خالة', es: 'tía'),
    'male cousin': (ar: 'ابن عمّ / ابن خال', es: 'primo'),
    'female cousin': (ar: 'بنت عمّ / بنت خال', es: 'prima'),
    'grandson': (ar: 'حفيد', es: 'nieto'),
    'granddaughter': (ar: 'حفيدة', es: 'nieta'),
    'nephew': (ar: 'ابن الأخ / الأخت', es: 'sobrino'),
    'niece': (ar: 'بنت الأخ / الأخت', es: 'sobrina'),
    'husband': (ar: 'زوج', es: 'esposo'),
    'wife': (ar: 'زوجة', es: 'esposa'),
    'baby': (ar: 'رضيع', es: 'bebé'),
    'family': (ar: 'عائلة', es: 'familia'),
    'person / human': (ar: 'إنسان', es: 'persona'),
    'woman': (ar: 'امرأة', es: 'mujer'),
    'man': (ar: 'رجل', es: 'hombre'),
    'girl': (ar: 'فتاة', es: 'niña'),
    'boy': (ar: 'ولد', es: 'niño'),
    'friend (male)': (ar: 'صديق', es: 'amigo'),
    'friend (female)': (ar: 'صديقة', es: 'amiga'),
    'neighbor (male)': (ar: 'جار', es: 'vecino'),
    'neighbor (female)': (ar: 'جارة', es: 'vecina'),
    'wedding': (ar: 'حفل زفاف', es: 'boda'),
    'birthday': (ar: 'عيد ميلاد', es: 'cumpleaños'),
    'birth': (ar: 'ولادة', es: 'nacimiento'),
    'home': (ar: 'منزل / بيت', es: 'hogar'),
    'name': (ar: 'اسم', es: 'nombre'),
    'age': (ar: 'عمر', es: 'edad'),
    'to love': (ar: 'يُحِبّ', es: 'amar'),
    'to marry': (ar: 'يتزوّج', es: 'casarse'),
    'to know (a person)': (ar: 'يعرف', es: 'conocer'),
    'to visit': (ar: 'يزور', es: 'visitar'),
    'to help': (ar: 'يُساعِد', es: 'ayudar'),
    'to play': (ar: 'يلعب', es: 'jugar'),
    'to live / reside': (ar: 'يسكن', es: 'vivir / residir'),
    'to live / be alive': (ar: 'يعيش', es: 'vivir'),
    'to speak': (ar: 'يتكلّم', es: 'hablar'),
    'to invite': (ar: 'يدعو', es: 'invitar'),
    'to introduce': (ar: 'يُقدِّم', es: 'presentar'),
    'to take care of': (ar: 'يعتني بـ', es: 'cuidar de'),
    'to care / worry': (ar: 'يهتمّ بـ', es: 'preocuparse'),
    'to miss (someone)': (ar: 'يشتاق إلى', es: 'extrañar'),
    'to raise / bring up': (ar: 'يُربّي', es: 'educar / criar'),
    'to argue': (ar: 'يتشاجر', es: 'discutir'),
    'young': (ar: 'شابّ', es: 'joven'),
    'old': (ar: 'كبير في السنّ', es: 'mayor / viejo'),
    'single / unmarried': (ar: 'أعزب', es: 'soltero'),
    'pregnant': (ar: 'حامل', es: 'embarazada'),
    'nice / kind': (ar: 'لطيف', es: 'amable'),
    'friendly': (ar: 'ودود', es: 'amigable'),
    'lieb': (ar: 'حبيب / عزيز', es: 'querido'),
    'dear / sweet': (ar: 'حبيب / عزيز', es: 'querido'),
    'adult / grown-up': (ar: 'بالِغ', es: 'adulto'),
    'related': (ar: 'قريب (عائلي)', es: 'pariente'),
    'together': (ar: 'معاً', es: 'juntos'),
    'alone': (ar: 'وحيداً', es: 'solo'),
    'and': (ar: 'و', es: 'y'),
    'art': (ar: 'فن', es: 'arte'),
    'au (sounds like ow)': (ar: 'au (يُنطق أو)', es: 'au (se pronuncia como au)'),
    'bad.': (ar: 'سيء.', es: 'mal.'),
    'bank': (ar: 'بنك / مصرف', es: 'banco'),
    'beautiful': (ar: 'جميل', es: 'hermoso'),
    'big': (ar: 'كبير', es: 'grande'),
    'black': (ar: 'أسود', es: 'negro'),
    'blue': (ar: 'أزرق', es: 'azul'),
    'book': (ar: 'كتاب', es: 'libro'),
    'brown': (ar: 'بني', es: 'marrón'),
    'but': (ar: 'لكن', es: 'pero'),
    'bye (informal)': (ar: 'وداعاً (غير رسمي)', es: 'adiós (informal)'),
    'café': (ar: 'مقهى', es: 'cafetería'),
    'camera': (ar: 'كاميرا', es: 'cámara'),
    'cinema': (ar: 'سينما', es: 'cine'),
    'clock / watch': (ar: 'ساعة', es: 'reloj'),
    'cloud': (ar: 'سحابة', es: 'nube'),
    'coffee': (ar: 'قهوة', es: 'café'),
    'computer': (ar: 'حاسوب', es: 'computadora'),
    'dance': (ar: 'رقص', es: 'baile'),
    'do you speak english? (formal)': (ar: 'هل تتحدث الإنجليزية؟ (صيغة رسمية)', es: '¿habla inglés? (formal)'),
    'do you speak german?': (ar: 'هل تتحدث الألمانية؟', es: '¿hablas alemán?'),
    'do you understand?': (ar: 'هل تفهم؟', es: '¿entiendes?'),
    'ei (sounds like eye)': (ar: 'ei (يُنطق مثل آي)', es: 'ei (se pronuncia como ai)'),
    'eu (sounds like oy)': (ar: 'eu (يُنطق أوي)', es: 'eu (se pronuncia como oi)'),
    'excuse me / sorry': (ar: 'معذرة / آسف', es: 'disculpe / perdón'),
    'faster, please.': (ar: 'أسرع، من فضلك.', es: 'más rápido, por favor.'),
    'friday': (ar: 'الجمعة', es: 'viernes'),
    'from germany': (ar: 'من ألمانيا', es: 'de Alemania'),
    'from morocco': (ar: 'من المغرب', es: 'de Marruecos'),
    'good day': (ar: 'يوم سعيد', es: 'buen día'),
    'good day / hello': (ar: 'يوم سعيد / أهلاً', es: 'buen día / hola'),
    'good evening': (ar: 'مساء الخير', es: 'buenas tardes'),
    'good morning': (ar: 'صباح الخير', es: 'buenos días'),
    'good night': (ar: 'تصبح على خير', es: 'buenas noches'),
    'good, thanks.': (ar: 'بخير، شكراً.', es: 'bien, gracias.'),
    'goodbye': (ar: 'مع السلامة', es: 'adiós'),
    'goodbye (formal)': (ar: 'إلى اللقاء (صيغة رسمية)', es: 'adiós (formal)'),
    'great.': (ar: 'رائع.', es: 'genial.'),
    'green': (ar: 'أخضر', es: 'verde'),
    'grey': (ar: 'رمادي', es: 'gris'),
    'he is...': (ar: 'هو...', es: 'él es...'),
    'hello': (ar: 'مرحباً', es: 'hola'),
    'hospital': (ar: 'مستشفى', es: 'hospital'),
    'hotel': (ar: 'فندق', es: 'hotel'),
    'how are you?': (ar: 'كيف حالك؟', es: '¿cómo estás?'),
    'how old are you?': (ar: 'كم عمرك؟', es: '¿cuántos años tienes?'),
    'i am a student.': (ar: 'أنا طالب.', es: 'soy estudiante.'),
    'i am from morocco.': (ar: 'أنا من المغرب.', es: 'soy de Marruecos.'),
    'i am...': (ar: 'أنا...', es: 'yo soy...'),
    'i cannot hear.': (ar: 'لا أستطيع السماع.', es: 'no puedo oír.'),
    'i come from germany.': (ar: 'أنا آتي من ألمانيا.', es: 'vengo de Alemania.'),
    'i come from morocco.': (ar: 'أنا آتي من المغرب.', es: 'vengo de Marruecos.'),
    'i do not understand.': (ar: 'أنا لا أفهم.', es: 'no entiendo.'),
    'i don\'t know.': (ar: 'لا أعرف.', es: 'no lo sé.'),
    'i live in berlin.': (ar: 'أعيش في برلين.', es: 'vivo en Berlín.'),
    'i live in morocco.': (ar: 'أعيش في المغرب.', es: 'vivo en Marruecos.'),
    'i speak arabic.': (ar: 'أتحدث العربية.', es: 'hablo árabe.'),
    'i speak english.': (ar: 'أتحدث الإنجليزية.', es: 'hablo inglés.'),
    'i speak german.': (ar: 'أتحدث الألمانية.', es: 'hablo alemán.'),
    'i understand.': (ar: 'أنا أفهم.', es: 'entiendo.'),
    'ie (sounds like ee)': (ar: 'ie (يُنطق ياء ممدودة إي)', es: 'ie (se pronuncia como i larga)'),
    'in berlin': (ar: 'في برلين', es: 'en Berlín'),
    'juice': (ar: 'عصير', es: 'jugo'),
    'library': (ar: 'مكتبة', es: 'biblioteca'),
    'louder, please.': (ar: 'بصوت أعلى، من فضلك.', es: 'más alto, por favor.'),
    'maybe': (ar: 'ربما', es: 'quizás'),
    'mobile': (ar: 'هاتف محمول', es: 'móvil'),
    'monday': (ar: 'الإثنين', es: 'lunes'),
    'moon': (ar: 'قمر', es: 'luna'),
    'music': (ar: 'موسيقى', es: 'música'),
    'my name is karim.': (ar: 'اسمي كريم.', es: 'mi nombre es Karim.'),
    'no': (ar: 'لا', es: 'no'),
    'not so good.': (ar: 'لست بخير.', es: 'no muy bien.'),
    'once again, please.': (ar: 'مرة أخرى، من فضلك.', es: 'otra vez, por favor.'),
    'or': (ar: 'أو', es: 'o'),
    'orange': (ar: 'برتقالي', es: 'naranja'),
    'pen': (ar: 'قلم', es: 'bolígrafo'),
    'phone': (ar: 'هاتف', es: 'teléfono'),
    'pink': (ar: 'وردي', es: 'rosa'),
    'please': (ar: 'من فضلك', es: 'por favor'),
    'please / you\'re welcome': (ar: 'من فضلك / عفواً', es: 'por favor / de nada'),
    'post office': (ar: 'مكتب بريد', es: 'oficina de correos'),
    'pronounced [b]': (ar: 'يُنطق [b] مثل حرف الباء', es: 'se pronuncia [b]'),
    'pronounced [f]': (ar: 'يُنطق [f] مثل حرف الفاء', es: 'se pronuncia [f]'),
    'pronounced [f] in \'vier\'': (ar: 'يُنطق [f] مثل الفاء في كلمة \'vier\'', es: 'se pronuncia [f] como en \'vier\''),
    'pronounced [v] like \'wasser\'': (ar: 'يُنطق [v] مثل حرف V في \'Wasser\'', es: 'se pronuncia [v] como en \'Wasser\''),
    'pronounced [w]': (ar: 'يُنطق [w] مثل الواو', es: 'se pronuncia [w]'),
    'pronounced like \'ts\' in cats': (ar: 'يُنطق \'ts\' مثل التاء والسين معاً', es: 'se pronuncia \'ts\' como en \'cats\''),
    'pronounced like english \'f\'': (ar: 'يُنطق مثل حرف الفاء [f]', es: 'se pronuncia como la \'f\' inglesa'),
    'pronounced like english \'j\'': (ar: 'يُنطق مثل حرف J بالإنجليزية (ج)', es: 'se pronuncia como la \'j\' inglesa'),
    'pronounced like english \'s\'': (ar: 'يُنطق مثل حرف السين [s]', es: 'se pronuncia como la \'s\' inglesa'),
    'pronounced like english \'v\'': (ar: 'يُنطق مثل حرف V بالإنجليزية', es: 'se pronuncia como la \'v\' inglesa'),
    'pronounced like english \'w\'': (ar: 'يُنطق مثل حرف W بالإنجليزية (و)', es: 'se pronuncia como la \'w\' inglesa'),
    'pronounced like english \'z\'': (ar: 'يُنطق مثل حرف Z بالإنجليزية', es: 'se pronuncia como la \'z\' inglesa'),
    'purple': (ar: 'بنفسجي', es: 'púrpura'),
    'red': (ar: 'أحمر', es: 'rojo'),
    'saturday': (ar: 'السبت', es: 'sábado'),
    'school': (ar: 'مدرسة', es: 'escuela'),
    'sea': (ar: 'بحر', es: 'mar'),
    'see you soon': (ar: 'أراك قريباً', es: 'hasta pronto'),
    'sharp double-s sound (ss)': (ar: 'صوت سين مشددة حادة (ss)', es: 'sonido fuerte de doble s (ss)'),
    'silent': (ar: 'صامت', es: 'silencioso'),
    'sky': (ar: 'سماء', es: 'cielo'),
    'slower, please.': (ar: 'أبطأ، من فضلك.', es: 'más despacio, por favor.'),
    'so': (ar: 'لذلك', es: 'así que'),
    'sorry': (ar: 'آسف / معذرة', es: 'lo siento / perdón'),
    'sounds like english \'ay\'': (ar: 'يُنطق إي ممدودة', es: 'se pronuncia como ey'),
    'sounds like english \'ee\'': (ar: 'يُنطق ياء ممدودة', es: 'se pronuncia como i larga'),
    'sounds like english \'eye\'': (ar: 'يُنطق آي', es: 'se pronuncia como ai'),
    'sounds like english \'oo\'': (ar: 'يُنطق واو ممدودة', es: 'se pronuncia como u larga'),
    'sounds like english \'ow\'': (ar: 'يُنطق أو', es: 'se pronuncia como au'),
    'sounds like english \'oy\' in boy': (ar: 'يُنطق أوي', es: 'se pronuncia como oi'),
    'sounds like long english \'ee\'': (ar: 'يُنطق ياء ممدودة طويلة', es: 'se pronuncia como i larga'),
    'source / spring': (ar: 'ينبوع', es: 'manantial'),
    'sport': (ar: 'رياضة', es: 'deporte'),
    'star': (ar: 'نجم', es: 'estrella'),
    'station': (ar: 'محطة', es: 'estación'),
    'stop, please.': (ar: 'توقف، من فضلك.', es: 'alto, por favor.'),
    'sun': (ar: 'شمس', es: 'sol'),
    'sunday': (ar: 'الأحد', es: 'domingo'),
    'supermarket': (ar: 'سوبرماركت', es: 'supermercado'),
    'tea': (ar: 'شاي', es: 'té'),
    'television': (ar: 'تلفاز', es: 'televisión'),
    'thank you': (ar: 'شكراً لك', es: 'gracias'),
    'thank you.': (ar: 'شكراً لك.', es: 'gracias.'),
    'thanks': (ar: 'شكراً', es: 'gracias'),
    'theater': (ar: 'مسرح', es: 'teatro'),
    'theatre': (ar: 'مسرح', es: 'teatro'),
    'there is no difference': (ar: 'لا يوجد فرق', es: 'no hay diferencia'),
    'this is a baby.': (ar: 'هذا رضيع.', es: 'este es un bebé.'),
    'this is a boy.': (ar: 'هذا ولد.', es: 'este es un niño.'),
    'this is a child.': (ar: 'هذا طفل.', es: 'este es un niño.'),
    'this is a girl.': (ar: 'هذه فتاة.', es: 'esta es una niña.'),
    'this is a man.': (ar: 'هذا رجل.', es: 'este es un hombre.'),
    'this is a mother.': (ar: 'هذه أم.', es: 'esta es una madre.'),
    'this is a teacher.': (ar: 'هذا معلم.', es: 'este es un profesor.'),
    'this is a woman.': (ar: 'هذه امرأة.', es: 'esta es una mujer.'),
    'thursday': (ar: 'الخميس', es: 'jueves'),
    'to germany': (ar: 'إلى ألمانيا', es: 'a Alemania'),
    'tree': (ar: 'شجرة', es: 'árbol'),
    'tuesday': (ar: 'الثلاثاء', es: 'martes'),
    'ugly': (ar: 'قبيح', es: 'feo'),
    'use \'du\' for everyone': (ar: 'استخدم "du" مع الجميع', es: 'usa "du" para todos'),
    'use \'sie\' for strangers and officials': (ar: 'استخدم "Sie" مع الغرباء والمسؤولين', es: 'usa "Sie" con desconocidos y cargos formales'),
    'use \'sie\' only for family': (ar: 'استخدم "Sie" مع العائلة فقط', es: 'usa "Sie" solo para la familia'),
    'very good.': (ar: 'جيد جداً.', es: 'muy bien.'),
    'water': (ar: 'ماء', es: 'agua'),
    'we are...': (ar: 'نحن...', es: 'nosotros somos...'),
    'wednesday': (ar: 'الأربعاء', es: 'miércoles'),
    'welcome': (ar: 'أهلاً وسهلاً', es: 'bienvenido'),
    'what do you do?': (ar: 'ماذا تعمل؟', es: '¿a qué te dedicas?'),
    'what is your name?': (ar: 'ما اسمك؟', es: '¿cómo te llamas?'),
    'where are you from?': (ar: 'من أين أنت؟', es: '¿de dónde eres?'),
    'where are you going?': (ar: 'إلى أين تذهب؟', es: '¿adónde vas?'),
    'where do you come from?': (ar: 'من أين تأتي؟', es: '¿de dónde vienes?'),
    'where do you live?': (ar: 'أين تسكن؟', es: '¿dónde vives?'),
    'white': (ar: 'أبيض', es: 'blanco'),
    'who are you?': (ar: 'من أنت؟', es: '¿quién eres?'),
    'yellow': (ar: 'أصفر', es: 'amarillo'),
    'yes': (ar: 'نعم', es: 'sí'),
    'yes, please.': (ar: 'نعم، من فضلك.', es: 'sí, por favor.'),
    'you are...': (ar: 'أنت...', es: 'tú eres...'),

    // Distractors & Curriculum Translation Additions
    'he gives': (ar: 'هو يعطي', es: 'él da'),
    'it goes': (ar: 'يمضي / يسير', es: 'va'),
    'it is coming': (ar: 'يأتي', es: 'viene'),
    'thank you very much': (ar: 'شكراً جزيلاً', es: 'muchas gracias'),
    'karim comes from germany': (ar: 'كريم يأتي من ألمانيا', es: 'Karim viene de Alemania'),
    'karim comes from morocco': (ar: 'كريم يأتي من المغرب', es: 'Karim viene de Marruecos'),
    'karim is german': (ar: 'كريم ألماني', es: 'Karim es alemán'),
    'gladly / with pleasure': (ar: 'بسرور / بكل سرور', es: 'con gusto / con agrado'),
    'rather / prefer': (ar: 'يفضل / بالأحرى', es: 'preferiblemente'),
    'season of the year': (ar: 'فصل من فصول السنة', es: 'estación del año'),
    'weather forecast': (ar: 'النشرة الجوية', es: 'pronóstico del tiempo'),
    'train station': (ar: 'محطة القطار', es: 'estación de tren'),
    'to the left': (ar: 'إلى اليسار', es: 'a la izquierda'),
    'to the right': (ar: 'إلى اليمين', es: 'a la derecha'),
    'am': (ar: 'صباحاً (أو في)', es: 'a.m.'),
    'an': (ar: 'على / عند', es: 'en / junto a'),
    'to arrive': (ar: 'يصل', es: 'llegar'),
    'to buy': (ar: 'يشتري', es: 'comprar'),
    'to buy a ticket': (ar: 'يشتري تذكرة', es: 'comprar un billete'),
    'to call': (ar: 'يتصل هاتفياً', es: 'llamar'),
    'to change trains / buses': (ar: 'يغير وسيلة المواصلات (تحويل)', es: 'hacer transbordo'),
    'to cook': (ar: 'يطبخ', es: 'cocinar'),
    'to delay the exam': (ar: 'تأجيل الاختبار', es: 'posponer el examen'),
    'to depart': (ar: 'يغادر / ينطلق', es: 'partir / salir'),
    'to drink': (ar: 'يشرب', es: 'beber'),
    'to drive': (ar: 'يقود / يسافر بالسيارة', es: 'conducir'),
    'to earn': (ar: 'يكسب (مالاً)', es: 'ganar'),
    'to eat': (ar: 'يأكل', es: 'comer'),
    'to fail the exam': (ar: 'الرسوب في الاختبار', es: 'suspender el examen'),
    'to find': (ar: 'يجد', es: 'encontrar'),
    'to get in': (ar: 'يركب (قطاراً/حافلة)', es: 'subir al transporte'),
    'to get off': (ar: 'ينزل (من قطار/حافلة)', es: 'bajar del transporte'),
    'to go out': (ar: 'يخرج', es: 'salir'),
    'to order': (ar: 'يطلب', es: 'pedir / ordenar'),
    'to pass the exam': (ar: 'اجتياز / النجاح في الاختبار', es: 'aprobar el examen'),
    'to pay': (ar: 'يدفع', es: 'pagar'),
    'to read': (ar: 'يقرأ', es: 'leer'),
    'to register for exam': (ar: 'التسجيل في الاختبار', es: 'inscribirse al examen'),
    'to return': (ar: 'يعود', es: 'regresar / volver'),
    'to search': (ar: 'يبحث', es: 'buscar'),
    'to send': (ar: 'يرسل', es: 'enviar'),
    'to sign': (ar: 'يوقع', es: 'firmar'),
    'to sleep': (ar: 'ينام', es: 'dormir'),
    'to start': (ar: 'يبدأ', es: 'empezar / comenzar'),
    'to stop': (ar: 'يتوقف', es: 'parar / detenerse'),
    'to take': (ar: 'يأخذ', es: 'tomar'),
    'to taste': (ar: 'يتذوق', es: 'probar / saber'),
    'to taste good': (ar: 'طعمه لذيذ', es: 'saber bien'),
    'to wake up': (ar: 'يستيقظ', es: 'despertarse'),
    'to work': (ar: 'يعمل', es: 'trabajar'),
    'sound like ch': (ar: 'يُنطق مثل صوت ch', es: 'se pronuncia como ch'),
    'sound like sh': (ar: 'يُنطق مثل صوت sh (شين)', es: 'se pronuncia como sh'),
    // ── Exam / Forms / Documents ─────────────────────────────────────────────
    'letter': (ar: 'رسالة', es: 'carta'),
    'exam': (ar: 'امتحان / اختبار', es: 'examen'),
    'ticket': (ar: 'تذكرة', es: 'billete / entrada'),
    'certificate': (ar: 'شهادة / وثيقة', es: 'certificado'),
    'answer': (ar: 'جواب / إجابة', es: 'respuesta'),
    'degree': (ar: 'درجة (حرارة / درجة علمية)', es: 'grado'),
    'deposit': (ar: 'وديعة / تأمين', es: 'depósito / fianza'),
    'task / exercise': (ar: 'مهمة / تمرين', es: 'tarea / ejercicio'),
    'date': (ar: 'تاريخ', es: 'fecha'),
    'best regards / many greetings': (ar: 'أطيب التحيات', es: 'saludos cordiales'),
    'head': (ar: 'رأس', es: 'cabeza'),
    'eye': (ar: 'عين', es: 'ojo'),
    'ear': (ar: 'أذن', es: 'oído'),
    'nose': (ar: 'أنف', es: 'nariz'),
    'mouth': (ar: 'فم', es: 'boca'),
    'tooth': (ar: 'سنّ', es: 'diente'),
    'arm': (ar: 'ذراع', es: 'brazo'),
    'hand': (ar: 'يد', es: 'mano'),
    'finger': (ar: 'إصبع', es: 'dedo'),
    'leg': (ar: 'ساق', es: 'pierna'),
    'foot': (ar: 'قدم', es: 'pie'),
    'knee': (ar: 'ركبة', es: 'rodilla'),
    'back': (ar: 'ظهر', es: 'espalda'),
    'stomach': (ar: 'بطن', es: 'barriga'),
    'stomach / belly': (ar: 'بطن', es: 'barriga'),
    'throat': (ar: 'حلق / حنجرة', es: 'garganta'),
    'dress': (ar: 'فستان', es: 'vestido'),
    'trousers / pants': (ar: 'بنطلون', es: 'pantalón'),
    'pants': (ar: 'بنطلون', es: 'pantalón'),
    'pants / trousers': (ar: 'بنطلون', es: 'pantalón'),
    'shirt': (ar: 'قميص', es: 'camisa'),
    'skirt': (ar: 'تنورة', es: 'falda'),
    'shoe': (ar: 'حذاء', es: 'zapato'),
    'hat': (ar: 'قبعة', es: 'sombrero'),
    'bag': (ar: 'حقيبة', es: 'bolso'),
    'size': (ar: 'مقاس', es: 'talla'),
    'color': (ar: 'لون', es: 'color'),
    'cheap / affordable': (ar: 'رخيص / معقول', es: 'barato / asequible'),
    'affordable': (ar: 'بسعر معقول', es: 'asequible'),
    'favorable / affordable': (ar: 'بسعر مناسب', es: 'favorable / asequible'),
    'bad quality': (ar: 'جودة رديئة', es: 'mala calidad'),
    'broken': (ar: 'مكسور / خراب', es: 'roto'),
    'discount': (ar: 'خصم', es: 'descuento'),
    'cash register / checkout': (ar: 'صندوق الدفع', es: 'caja registradora'),
    'checkout': (ar: 'صندوق الدفع', es: 'caja'),
    'customer (m.)': (ar: 'زبون', es: 'cliente'),
    'price': (ar: 'سعر', es: 'precio'),
    'special offer / sale': (ar: 'عرض خاص / تخفيضات', es: 'oferta especial'),
    'full price': (ar: 'السعر الكامل', es: 'precio completo'),
    'more expensive': (ar: 'أغلى سعراً', es: 'más caro'),
    'very expensive': (ar: 'غالٍ جداً', es: 'muy caro'),
    'receipt': (ar: 'إيصال / فاتورة', es: 'recibo'),
    'bedroom': (ar: 'غرفة نوم', es: 'dormitorio'),
    'living room': (ar: 'غرفة معيشة', es: 'sala de estar'),
    'closet': (ar: 'خزانة', es: 'armario'),
    'shelf': (ar: 'رفّ', es: 'estante'),
    'sofa': (ar: 'أريكة', es: 'sofá'),
    'airport': (ar: 'مطار', es: 'aeropuerto'),
    'bus stop': (ar: 'محطة الحافلة', es: 'parada de autobús'),
    'bicycle': (ar: 'دراجة هوائية', es: 'bicicleta'),
    'car': (ar: 'سيارة', es: 'coche / carro'),
    'crossroad': (ar: 'تقاطع / مفترق طرق', es: 'cruce'),
    'traffic light': (ar: 'إشارة المرور', es: 'semáforo'),
    'bridge': (ar: 'جسر', es: 'puente'),
    'corner': (ar: 'زاوية / ناصية', es: 'esquina'),
    'straight ahead': (ar: 'مباشرة إلى الأمام', es: 'todo recto'),
    'backwards': (ar: 'إلى الخلف', es: 'hacia atrás'),
    'upstairs': (ar: 'إلى الطابق العلوي', es: 'arriba'),
    'close / near': (ar: 'قريب', es: 'cerca'),
    'near': (ar: 'قريب', es: 'cerca'),
    'far': (ar: 'بعيد', es: 'lejos'),
    'far away': (ar: 'بعيد جداً', es: 'muy lejos'),
    'subway': (ar: 'مترو الأنفاق', es: 'metro'),
    'train': (ar: 'قطار', es: 'tren'),
    'railway station': (ar: 'محطة السكة الحديدية', es: 'estación de tren'),
    'motorcycle': (ar: 'دراجة نارية', es: 'motocicleta'),
    'plane': (ar: 'طائرة', es: 'avión'),
    'harbor': (ar: 'ميناء', es: 'puerto'),
    'highway': (ar: 'طريق سريع', es: 'autopista'),
    'spring': (ar: 'الربيع', es: 'primavera'),
    'summer': (ar: 'الصيف', es: 'verano'),
    'autumn': (ar: 'الخريف', es: 'otoño'),
    'winter': (ar: 'الشتاء', es: 'invierno'),
    'season': (ar: 'فصل / موسم', es: 'estación'),
    'cloudy': (ar: 'غائم', es: 'nublado'),
    'sunny': (ar: 'مشمس', es: 'soleado'),
    'cold': (ar: 'بارد', es: 'frío'),
    'warm': (ar: 'دافئ', es: 'cálido'),
    'clear': (ar: 'صافٍ / مشمس', es: 'despejado'),
    'rain': (ar: 'مطر', es: 'lluvia'),
    'snow': (ar: 'ثلج', es: 'nieve'),
    'wind': (ar: 'رياح', es: 'viento'),
    'windy': (ar: 'عاصف / شديد الرياح', es: 'ventoso'),
    'weather': (ar: 'الطقس', es: 'tiempo / clima'),
    'clock': (ar: 'ساعة (جهاز)', es: 'reloj'),
    'clock / o\'clock': (ar: 'ساعة (وقت)', es: 'hora en punto'),
    'appointment': (ar: 'موعد', es: 'cita'),
    'invitation': (ar: 'دعوة', es: 'invitación'),
    'day': (ar: 'يوم', es: 'día'),
    'evening': (ar: 'مساء', es: 'tarde / noche'),
    'morning': (ar: 'صباح', es: 'mañana'),
    'noon': (ar: 'ظهر', es: 'mediodía'),
    'night': (ar: 'ليل', es: 'noche'),
    'hour': (ar: 'ساعة', es: 'hora'),
    'minute': (ar: 'دقيقة', es: 'minuto'),
    'week': (ar: 'أسبوع', es: 'semana'),
    'month': (ar: 'شهر', es: 'mes'),
    'year': (ar: 'سنة / عام', es: 'año'),
    'yesterday': (ar: 'أمس', es: 'ayer'),
    'today': (ar: 'اليوم', es: 'hoy'),
    'today\'s date': (ar: 'تاريخ اليوم', es: 'la fecha de hoy'),
    'tomorrow': (ar: 'غداً', es: 'mañana'),
    'now': (ar: 'الآن', es: 'ahora'),
    'always': (ar: 'دائماً', es: 'siempre'),
    'never': (ar: 'أبداً', es: 'nunca'),
    'sometimes': (ar: 'أحياناً', es: 'a veces'),
    'time': (ar: 'وقت', es: 'tiempo'),
    'doctor\'s office': (ar: 'عيادة الطبيب', es: 'consultorio médico'),
    'doctor': (ar: 'طبيب', es: 'médico'),
    'male doctor': (ar: 'طبيب', es: 'médico'),
    'female doctor': (ar: 'طبيبة', es: 'médica'),
    'pharmacy': (ar: 'صيدلية', es: 'farmacia'),
    'prescription': (ar: 'وصفة طبية / روشتة', es: 'receta médica'),
    'medication / medicine': (ar: 'دواء', es: 'medicamento'),
    'tablet / pill': (ar: 'قرص دواء / حبة', es: 'pastilla'),
    'pain': (ar: 'ألم / وجع', es: 'dolor'),
    'fever': (ar: 'حمّى / سخونة', es: 'fiebre'),
    'health': (ar: 'صحة', es: 'salud'),
    'healthy': (ar: 'بصحة جيدة', es: 'sano'),
    'sick': (ar: 'مريض', es: 'enfermo'),
    'tired': (ar: 'تعبان / مرهق', es: 'cansado'),
    'boss': (ar: 'مدير / رئيس العمل', es: 'jefe'),
    'colleague': (ar: 'زميل', es: 'colega'),
    'male colleague': (ar: 'زميل عمل', es: 'compañero de trabajo'),
    'female colleague': (ar: 'زميلة عمل', es: 'compañera de trabajo'),
    'teacher': (ar: 'معلم / أستاذ', es: 'profesor'),
    'male teacher': (ar: 'معلم', es: 'profesor'),
    'female teacher': (ar: 'معلمة', es: 'profesora'),
    'student': (ar: 'طالب', es: 'estudiante'),
    'company': (ar: 'شركة', es: 'empresa'),
    'company name': (ar: 'اسم الشركة', es: 'nombre de empresa'),
    'contract': (ar: 'عقد عمل', es: 'contrato'),
    'break / pause': (ar: 'استراحة', es: 'pausa / descanso'),
    'break': (ar: 'استراحة', es: 'pausa'),
    'employed': (ar: 'موظف / يعمل', es: 'empleado'),
    'unemployed': (ar: 'عاطل عن العمل', es: 'desempleado'),
    'salary': (ar: 'راتب / أجر', es: 'sueldo'),
    'working hours': (ar: 'ساعات العمل', es: 'horas de trabajo'),
    'job / position': (ar: 'وظيفة / منصب', es: 'puesto de trabajo'),
    'internship': (ar: 'تدريب مهني', es: 'pasantía / prácticas'),
    'office': (ar: 'مكتب', es: 'oficina'),
    'salesman': (ar: 'بائع', es: 'vendedor'),
    'hardworking': (ar: 'مجتهد', es: 'trabajador'),
    'surname': (ar: 'اسم العائلة / اللقب', es: 'apellido'),
    'surname / last name': (ar: 'اسم العائلة', es: 'apellido'),
    'nickname': (ar: 'كنية / اسم الشهرة', es: 'apodo'),
    'title': (ar: 'لقب', es: 'título'),
    'street name': (ar: 'اسم الشارع', es: 'nombre de calle'),
    'street number': (ar: 'رقم الشارع', es: 'número de calle'),
    'street sign': (ar: 'لافتة الشارع', es: 'señal de la calle'),
    'phone number': (ar: 'رقم الهاتف', es: 'número de teléfono'),
    'passport': (ar: 'جواز سفر', es: 'pasaporte'),
    'widowed': (ar: 'أرمل / أرملة', es: 'viudo/a'),
    'separated': (ar: 'منفصل', es: 'separado'),
    'single': (ar: 'أعزب / عزباء', es: 'soltero/a'),
    'bread': (ar: 'خبز', es: 'pan'),
    'butter': (ar: 'زبدة', es: 'mantequilla'),
    'cheese': (ar: 'جبن', es: 'queso'),
    'meat': (ar: 'لحم', es: 'carne'),
    'fish': (ar: 'سمك', es: 'pescado'),
    'egg': (ar: 'بيض', es: 'huevo'),
    'milk': (ar: 'حليب', es: 'leche'),
    'sugar': (ar: 'سكر', es: 'azúcar'),
    'salt': (ar: 'ملح', es: 'sal'),
    'food': (ar: 'طعام / أكل', es: 'comida'),
    'hungry': (ar: 'جائع', es: 'hambriento'),
    'menu': (ar: 'قائمة طعام', es: 'menú'),
    'restaurant': (ar: 'مطعم', es: 'restaurante'),
    'bill': (ar: 'فاتورة / حساب', es: 'cuenta'),
    'bill / check': (ar: 'فاتورة', es: 'factura'),
    'order': (ar: 'طلب', es: 'pedido'),
    'exam / test': (ar: 'امتحان / اختبار', es: 'examen / prueba'),
    'test': (ar: 'اختبار', es: 'prueba'),
    'lesson': (ar: 'درس', es: 'lección'),
    'homework': (ar: 'واجب منزلي', es: 'deberes'),
    'question': (ar: 'سؤال', es: 'pregunta'),
    'study': (ar: 'دراسة', es: 'estudio'),
    'university': (ar: 'جامعة', es: 'universidad'),
    'vacation': (ar: 'إجازة / عطلة', es: 'vacaciones'),
    'holiday': (ar: 'عطلة رسمية', es: 'día festivo'),
    'correct': (ar: 'صحيح', es: 'correcto'),
    'easy': (ar: 'سهل', es: 'fácil'),
    'difficult': (ar: 'صعب', es: 'difícil'),
    'important': (ar: 'مهم', es: 'importante'),
    'fast': (ar: 'سريع', es: 'rápido'),
    'slow': (ar: 'بطيء', es: 'lento'),
    'new': (ar: 'جديد', es: 'nuevo'),
    'modern': (ar: 'حديث / عصري', es: 'moderno'),
    'high': (ar: 'مرتفع / عالٍ', es: 'alto'),
    'low': (ar: 'منخفض', es: 'bajo'),
    'weak': (ar: 'ضعيف', es: 'débil'),
    'worse': (ar: 'أسوأ', es: 'peor'),
    'less': (ar: 'أقل', es: 'menos'),
    'money': (ar: 'مال / نقود', es: 'dinero'),
    'city': (ar: 'مدينة', es: 'ciudad'),
    'country': (ar: 'بلد / دولة', es: 'país'),
    'newspaper': (ar: 'جريدة / صحيفة', es: 'periódico'),
    'map': (ar: 'خريطة', es: 'mapa'),
    'party': (ar: 'حفلة', es: 'fiesta'),
    'offer': (ar: 'عرض', es: 'oferta'),
    'radio': (ar: 'مذياع / راديو', es: 'radio'),
    'dear friend': (ar: 'صديقي العزيز', es: 'querido amigo'),
    'excuse me': (ar: 'معذرة / لو سمحت', es: 'disculpe / con permiso'),
    'karim lives in berlin': (ar: 'كريم يعيش في برلين', es: 'Karim vive en Berlín'),
    'english': (ar: 'الإنجليزية', es: 'inglés'),
    'german': (ar: 'الألمانية', es: 'alemán'),
    'spanish': (ar: 'الإسبانية', es: 'español'),
  };

  /// Maps English sentence hints to Spanish
  static const Map<String, String> _spanishHints = {
    'My mother cooks very well.': 'Mi madre cocina muy bien.',
    'The mother is reading a book.': 'La madre está leyendo un libro.',
    'I love my mother.': 'Amo a mi madre.',
    'My father works in Berlin.': 'Mi padre trabaja en Berlín.',
    'The father plays with the child.': 'El padre juega con el niño.',
    'My brother is twelve years old.': 'Mi hermano tiene doce años.',
    'I have a brother.': 'Tengo un hermano.',
    'My sister lives in Munich.': 'Mi hermana vive en Múnich.',
    'The sister is very nice.': 'La hermana es muy agradable.',
    'The child plays in the garden.': 'El niño juega en el jardín.',
    'We have two children.': 'Tenemos dos hijos.',
    'The child is tired.': 'El niño está cansado.',
    'My parents come from Syria.': 'Mis padres vienen de Siria.',
    'The parents are proud.': 'Los padres están orgullosos.',
    'My son goes to school.': 'Mi hijo va a la escuela.',
    'The son helps his father.': 'El hijo ayuda a su padre.',
    'My daughter is learning German.': 'Mi hija está aprendiendo alemán.',
    'The daughter is five years old.': 'La hija tiene cinco años.',
    'My grandmother makes the best cake.': 'Mi abuela hace el mejor pastel.',
    'The grandmother tells a story.': 'La abuela cuenta una historia.',
    'My grandfather reads the newspaper.': 'Mi abuelo lee el periódico.',
    'The grandfather is eighty years old.': 'El abuelo tiene ochenta años.',
    'The baby is sleeping.': 'El bebé está durmiendo.',
    'The baby is crying.': 'El bebé está llorando.',
    'My uncle lives in Hamburg.': 'Mi tío vive en Hamburgo.',
    'The uncle comes to visit.': 'El tío viene de visita.',
    'My aunt has three children.': 'Mi tía tiene tres hijos.',
    'The aunt brings gifts.': 'La tía trae regalos.',
    'My cousin studies medicine.': 'Mi primo estudia medicina.',
    'The cousin comes from Morocco.': 'El primo viene de Marruecos.',
    'My cousin (f.) is a teacher.': 'Mi prima es profesora.',
    'The man drinks coffee.': 'El hombre bebe café.',
    'My husband works a lot.': 'Mi esposo trabaja mucho.',
    'The woman reads a book.': 'La mujer lee un libro.',
    'My wife speaks three languages.': 'Mi esposa habla tres idiomas.',
    'My friend is called Ali.': 'Mi amigo se llama Ali.',
    'I am meeting my friend.': 'Me encuentro con mi amigo.',
    'My friend (f.) is coming today.': 'Mi amiga viene hoy.',
    'My neighbor is very friendly.': 'Mi vecino es muy amable.',
    'The neighbor has a dog.': 'El vecino tiene un perro.',
    'My family is big.': 'Mi familia es grande.',
    'The family eats together.': 'La familia come junta.',
    'Family is important.': 'La familia es importante.',
    'I have three siblings.': 'Tengo tres hermanos.',
    'The siblings play together.': 'Los hermanos juegan juntos.',
    'Her husband is a doctor.': 'Su esposo es médico.',
    'His wife is an engineer.': 'Su esposa es ingeniera.',
    'The couple lives in Cologne.': 'La pareja vive en Colonia.',
    'Every person is different.': 'Cada persona es diferente.',
    'The human needs water.': 'El ser humano necesita agua.',
    'The people are nice here.': 'La gente es agradable aquí.',
    'Many people speak German.': 'Mucha gente habla alemán.',
    'The boy plays football.': 'El niño juega al fútbol.',
    'The girl laughs.': 'La niña se ríe.',
    'The girl likes to read.': 'A la niña le gusta leer.',
    'My name is Deutschy.': 'Mi nombre es Deutschy.',
    'Today is my birthday.': 'Hoy es mi cumpleaños.',
    'Happy birthday!': '¡Feliz cumpleaños!',
    'The wedding is in June.': 'La boda es en junio.',
    'The gift is beautiful.': 'El regalo es hermoso.',
    'I bring a gift.': 'Traigo un regalo.',
    'We take a photo.': 'Tomamos una foto.',
    'We are getting visitors.': 'Vamos a recibir visitas.',
    'The conversation is interesting.': 'La conversación es interesante.',
    'Thank you for the invitation.': 'Gracias por la invitación.',
    'My relatives live in Egypt.': 'Mis parientes viven en Egipto.',
    'I love my family.': 'Amo a mi familia.',
    'She loves chocolate.': 'A ella le encanta el chocolate.',
    'We live in Germany.': 'Vivimos en Alemania.',
    'He lives alone.': 'Él vive solo.',
    'I speak German and Arabic.': 'Hablo alemán y árabe.',
    'Do you speak English?': '¿Hablas inglés?',
    'The children play outside.': 'Los niños juegan afuera.',
    'I visit my grandmother.': 'Visito a mi abuela.',
    'We visit friends.': 'Visitamos amigos.',
    'Can you help me?': '¿Puedes ayudarme?',
    'The daughter helps the mother.': 'La hija ayuda a la madre.',
    'I know this family.': 'Conozco a esta familia.',
    'We celebrate a birthday.': 'Celebramos un cumpleaños.',
    'I invite you.': 'Te invito.',
    'May I introduce myself?': '¿Puedo presentarme?',
    'He tells a story.': 'Él cuenta una historia.',
    'The children laugh loudly.': 'Los niños se ríen fuerte.',
    'The baby cries loudly.': 'El bebé llora fuerte.',
    'They are getting married in summer.': 'Se casan en verano.',
    'I miss my family.': 'Extraño a mi familia.',
    'My grandfather is old.': 'Mi abuelo es mayor.',
    'The mother is still young.': 'La madre todavía es joven.',
    'My brother is very tall.': 'Mi hermano es muy alto.',
    'The child is still small.': 'El niño todavía es pequeño.',
    'The neighbor (f.) is very nice.': 'La vecina es muy agradable.',
    'The people are friendly.': 'La gente es amable.',
    'She is a dear child.': 'Ella es una niña encantadora.',
    'He is married.': 'Él está casado.',
    'She is single.': 'Ella está soltera.',
    'We eat together.': 'Comemos juntos.',
    'We live together.': 'Vivimos juntos.',
    'I like to play with the children.': 'Me gusta jugar con los niños.',
  };

  /// Returns true only when every option in [options] has an entry in
  /// [_vocabularyMap], guaranteeing uniform language presentation (never mixing
  /// German words with localized target-language translations).
  static bool shouldLocalizeOptionList(List<String> options) {
    if (options.isEmpty) return false;
    return options.every((o) {
      final k = o.trim().toLowerCase();
      return _vocabularyMap.containsKey(k) || _dynamicVocabulary.containsKey(k);
    });
  }

  /// Returns true if [exercise]'s options represent translatable target-language
  /// meanings rather than German blanks, listening items, or German form labels.
  static bool shouldLocalizeOptions(CurriculumExercise exercise) {
    if (exercise.exerciseType == 'type_fill_blank' ||
        exercise.exerciseType == 'listen_choose') {
      return false;
    }
    final opts = exercise.options;
    if (opts == null || opts.isEmpty) return false;
    return shouldLocalizeOptionList(opts);
  }

  static final Map<String, ({String ar, String es})> _dynamicVocabulary = {};

  /// Registers curriculum words at runtime so all A2/B1/B2 `match_pairs` options
  /// localize dynamically into Arabic and Spanish without hardcoding.
  static void registerVocabulary(Iterable<CurriculumWord> words) {
    for (final w in words) {
      final key = w.translationEn.trim().toLowerCase();
      if (key.isEmpty) continue;
      final ar = w.translationAr.trim();
      final es = (w.translationEs ?? '').trim();
      if (ar.isEmpty && es.isEmpty) continue;
      _dynamicVocabulary.putIfAbsent(
        key,
        () => (
          ar: ar.isNotEmpty ? ar : w.translationEn,
          es: es.isNotEmpty ? es : w.translationEn,
        ),
      );
    }
  }

  /// Localizes an option for display in multiple-choice exercises
  static String localizeOption(String option, String languageCode) {
    if (languageCode == 'en') return option;
    final cleanKey = option.trim().toLowerCase();
    final entry = _vocabularyMap[cleanKey] ?? _dynamicVocabulary[cleanKey];
    if (entry != null) {
      if (languageCode == 'ar') return entry.ar;
      if (languageCode == 'es') return entry.es;
    }
    return option;
  }

  /// Localizes question prompt titles across English, Arabic, and Spanish
  static String localizeQuestion(
    Map<String, dynamic> promptMap,
    String languageCode,
    String fallback,
  ) {
    if (languageCode == 'ar') {
      final qAr = promptMap['question_ar'] as String?;
      if (qAr != null && qAr.trim().isNotEmpty) return qAr.trim();
      return 'اختر الإجابة الصحيحة';
    }

    if (languageCode == 'es') {
      final qEs = promptMap['question_es'] as String?;
      if (qEs != null && qEs.trim().isNotEmpty) return qEs.trim();

      final qEn = (promptMap['question_en'] as String?)?.trim();
      if (qEn == 'What does this word mean?') return '¿Qué significa esta palabra?';
      if (qEn == 'Listen and choose the correct sentence.') return 'Escucha y elige la frase correcta.';
      if (qEn == 'Type the missing word.') return 'Escribe la palabra que falta.';
      if (qEn == 'Listen and repeat the sentence aloud.') return 'Escucha y repite la frase en voz alta.';
      return 'Elige la respuesta correcta';
    }

    // Default: English
    final qEn = promptMap['question_en'] as String?;
    if (qEn != null && qEn.trim().isNotEmpty) return qEn.trim();
    return fallback;
  }

  /// Localizes exercise hints (e.g. for fill-in-the-blank or speaking)
  static String? localizeHint(Map<String, dynamic> promptMap, String languageCode) {
    if (languageCode == 'ar') {
      final hintAr = promptMap['hint_ar'] as String?;
      if (hintAr != null && hintAr.trim().isNotEmpty) return hintAr.trim();
    }

    if (languageCode == 'es') {
      final hintEs = promptMap['hint_es'] as String?;
      if (hintEs != null && hintEs.trim().isNotEmpty) return hintEs.trim();

      final hintEn = promptMap['hint_en'] as String?;
      if (hintEn != null && _spanishHints.containsKey(hintEn.trim())) {
        return _spanishHints[hintEn.trim()];
      }
    }

    return promptMap['hint_en'] as String?;
  }

  /// Localizes an English sentence to Spanish if available, else returns the original
  static String localizeSentence(String englishSentence) {
    final clean = englishSentence.trim();
    if (_spanishHints.containsKey(clean)) {
      return _spanishHints[clean]!;
    }
    return englishSentence;
  }

  /// Localizes skill badges
  static String localizeSkill(String skill, String languageCode) {
    switch (skill) {
      case 'listening':
        if (languageCode == 'ar') return 'استماع';
        if (languageCode == 'es') return 'Escucha';
        return 'Listening';
      case 'reading':
        if (languageCode == 'ar') return 'قراءة';
        if (languageCode == 'es') return 'Lectura';
        return 'Reading';
      case 'writing':
        if (languageCode == 'ar') return 'كتابة';
        if (languageCode == 'es') return 'Escritura';
        return 'Writing';
      case 'speaking':
        if (languageCode == 'ar') return 'محادثة';
        if (languageCode == 'es') return 'Habla';
        return 'Speaking';
      default:
        if (languageCode == 'ar') return 'تمرين';
        if (languageCode == 'es') return 'Práctica';
        return 'Practice';
    }
  }

  /// Resolves the canonical feedback translation displayed above the continue button.
  static FeedbackTranslation? resolveFeedbackTranslation(
    CurriculumExercise exercise,
    String languageCode,
  ) {
    final promptMap = exercise.promptJson;
    final exType = exercise.exerciseType;

    // 1. type_fill_blank: Complete sentence with the correct answer
    if (exType == 'type_fill_blank') {
      final template = (promptMap['sentence_de'] as String?) ?? '';
      String fullGerman = template;
      if (template.contains('___')) {
        fullGerman = template.replaceAll('___', exercise.correctAnswer);
      }
      if (fullGerman.contains('(') && fullGerman.contains(')')) {
        fullGerman = fullGerman.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
      }
      if (fullGerman.isEmpty) {
        fullGerman = exercise.audioText ?? exercise.correctAnswer;
      }

      String? trans;
      if (languageCode == 'ar') {
        trans = promptMap['hint_ar'] as String?;
      } else if (languageCode == 'es') {
        trans = (promptMap['hint_es'] as String?) ??
            (promptMap['hint_en'] != null ? localizeSentence(promptMap['hint_en'] as String) : null);
      } else {
        trans = promptMap['hint_en'] as String?;
      }

      if (trans == null || trans.trim().isEmpty) {
        final lookup = _lookupGermanTranslation(fullGerman, languageCode);
        if (lookup != null) {
          trans = lookup.translation;
        }
      }

      if (trans != null && trans.trim().isNotEmpty) {
        return FeedbackTranslation(
          german: fullGerman.trim(),
          translation: trans.trim(),
          audioText: exercise.audioText,
        );
      }
    }

    // 2. repeat_prompt: Spoken sentence / phrase
    if (exType == 'repeat_prompt') {
      final fullGerman = exercise.audioText ??
          (promptMap['sentence_de'] as String?) ??
          (promptMap['de'] as String?) ??
          exercise.correctAnswer;

      String? trans;
      if (languageCode == 'ar') {
        trans = promptMap['hint_ar'] as String?;
      } else if (languageCode == 'es') {
        trans = (promptMap['hint_es'] as String?) ??
            (promptMap['hint_en'] != null ? localizeSentence(promptMap['hint_en'] as String) : null);
      } else {
        trans = promptMap['hint_en'] as String?;
      }

      if (trans == null || trans.trim().isEmpty) {
        final lookup = _lookupGermanTranslation(fullGerman, languageCode);
        if (lookup != null) {
          trans = lookup.translation;
        }
      }

      if (trans != null && trans.trim().isNotEmpty) {
        return FeedbackTranslation(
          german: fullGerman.trim(),
          translation: trans.trim(),
          audioText: exercise.audioText ?? fullGerman,
        );
      }
    }

    // 3. match_pairs: Vocabulary or grammar matching
    if (exType == 'match_pairs' &&
        (exercise.options == null ||
            exercise.options!.isEmpty ||
            shouldLocalizeOptions(exercise))) {
      final deTarget = (promptMap['de'] as String?) ?? exercise.audioText ?? '';
      final localizedCorrect = localizeOption(exercise.correctAnswer, languageCode);
      if (deTarget.isNotEmpty) {
        return FeedbackTranslation(
          german: deTarget.trim(),
          translation: localizedCorrect.trim(),
          audioText: exercise.audioText,
        );
      }
    }

    // 4. General lookup (listen_choose, reading, quizzes)
    final candidates = [
      exercise.correctAnswer,
      exercise.audioText,
      promptMap['de'] as String?,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();

    for (final cand in candidates) {
      final lookup = _lookupGermanTranslation(cand, languageCode);
      if (lookup != null) {
        return FeedbackTranslation(
          german: lookup.german,
          translation: lookup.translation,
          audioText: exercise.audioText ?? lookup.german,
        );
      }
    }

    // 5. Fallback: localizeOption for correctAnswer
    final localized = localizeOption(exercise.correctAnswer, languageCode);
    final fallbackGerman = (promptMap['de'] as String?) ?? exercise.audioText ?? exercise.correctAnswer;
    return FeedbackTranslation(
      german: fallbackGerman.trim(),
      translation: localized.trim(),
      audioText: exercise.audioText,
    );
  }

  static ({String german, String translation})? _lookupGermanTranslation(
    String query,
    String languageCode,
  ) {
    final clean = query.trim().toLowerCase();
    final entry = kGermanTranslations[clean];
    if (entry != null) {
      String trans;
      if (languageCode == 'ar') {
        trans = entry.ar;
      } else if (languageCode == 'es') {
        trans = entry.es.isNotEmpty ? entry.es : entry.en;
      } else {
        trans = entry.en;
      }
      return (german: entry.de, translation: trans);
    }
    return null;
  }
}
