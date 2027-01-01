import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_locale.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/theme/app_theme.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/app_top_header.dart';
import 'widgets/study_path_map.dart';
import '../data/content_repository.dart';
import '../data/lesson_progress_provider.dart';
import '../domain/curriculum_models.dart';

/// Syllabus metadata for the complete A0-B2 Duolingo-style continuous scroll path.
class _SyllabusUnitDef {
  const _SyllabusUnitDef({
    required this.unitNumber,
    required this.level,
    required this.titleDe,
    required this.titleEn,
    required this.titleAr,
    required this.titleEs,
    required this.icon,
  });

  final int unitNumber;
  final String level;
  final String titleDe;
  final String titleEn;
  final String titleAr;
  final String titleEs;
  final IconData icon;

  String localizedTitle(String languageCode) {
    if (languageCode == 'ar') return titleAr;
    if (languageCode == 'es') return titleEs;
    return titleEn;
  }
}

class _SyllabusLevelDef {
  const _SyllabusLevelDef({
    required this.level,
    required this.sectionNumber,
    required this.titleDe,
    required this.titleEn,
    required this.titleAr,
    required this.titleEs,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.subtitleEs,
    required this.cardBgColor,
    required this.cardDarkBgColor,
    required this.textColor,
    required this.accentColor,
    this.badgeAsset,
    this.badgeIcon,
    required this.units,
  });

  final String level;
  final int sectionNumber;
  final String titleDe;
  final String titleEn;
  final String titleAr;
  final String titleEs;
  final String subtitleEn;
  final String subtitleAr;
  final String subtitleEs;
  final Color cardBgColor;
  final Color cardDarkBgColor;
  final Color textColor;
  final Color accentColor;
  final String? badgeAsset;
  final IconData? badgeIcon;
  final List<_SyllabusUnitDef> units;

  String localizedTitle(String languageCode) {
    if (languageCode == 'ar') return titleAr;
    if (languageCode == 'es') return titleEs;
    return titleDe;
  }

  String localizedSubtitle(String languageCode) {
    if (languageCode == 'ar') return subtitleAr;
    if (languageCode == 'es') return subtitleEs;
    return subtitleEn;
  }

  String get descriptionEn => subtitleEn;
  String get descriptionAr => subtitleAr;
  List<Color> get gradient => [cardBgColor, cardBgColor];
}

const List<_SyllabusLevelDef> _syllabusLevels = [
  // SECTION 1: Intro
  _SyllabusLevelDef(
    level: 'Intro',
    sectionNumber: 1,
    titleDe: 'Einführung',
    titleEn: 'Intro',
    titleAr: 'المقدمة',
    titleEs: 'Introducción',
    subtitleEn: 'Alphabet, pronunciation, first words & greetings',
    subtitleAr: 'الأبجدية وقواعد النطق والكلمات الأولى والتحيات',
    subtitleEs: 'Alfabeto, pronunciación, primeras palabras y saludos',
    cardBgColor: Color(0xFFFDE8E4), // Warm soft rose/peach like template card 1
    cardDarkBgColor: Color(0xFF2C1E1B),
    textColor: Color(0xFFC0392B), // Deep reddish/rust tone
    accentColor: Color(0xFFE74C3C),
    badgeAsset: 'assets/brand/intro.png',
    units: [
      _SyllabusUnitDef(
        unitNumber: 1,
        level: 'Intro',
        titleDe: 'Das Alphabet & Aussprache',
        titleEn: 'Alphabet & Pronunciation',
        titleAr: 'الأبجدية وقواعد النطق',
        titleEs: 'El alfabeto y la pronunciación',
        icon: Icons.abc_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 2,
        level: 'Intro',
        titleDe: 'Erste Wörter & Zahlen',
        titleEn: 'First Words & Numbers',
        titleAr: 'الكلمات الأولى والأرقام',
        titleEs: 'Primeras palabras y números',
        icon: Icons.pin_outlined,
      ),
      _SyllabusUnitDef(
        unitNumber: 3,
        level: 'Intro',
        titleDe: 'Begrüßung, Verben & Fragestellung',
        titleEn: 'Greetings, Verbs & Syntax',
        titleAr: 'التحيات، تصريف الأفعال والأسئلة',
        titleEs: 'Saludos, verbos y preguntas',
        icon: Icons.waving_hand_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 4,
        level: 'Intro',
        titleDe: 'Persönliche Angaben, Formulare & möchten',
        titleEn: 'Personal Data, Forms & Polite Requests',
        titleAr: 'البيانات الشخصية، الاستمارات والطلب بأدب',
        titleEs: 'Datos personales, formularios y peticiones',
        icon: Icons.assignment_ind_rounded,
      ),
    ],
  ),

  // SECTION 2: A1
  _SyllabusLevelDef(
    level: 'A1',
    sectionNumber: 2,
    titleDe: 'A1 · Anfänger',
    titleEn: 'A1 · Beginner',
    titleAr: 'A1 · المستوى المبتدئ',
    titleEs: 'A1 · Principiante',
    subtitleEn: 'Daily life, family, food & routine',
    subtitleAr: 'الحياة اليومية، العائلة، الطعام والروتين',
    subtitleEs: 'Vida diaria, familia, comida y rutina',
    cardBgColor: Color(0xFFE3EDFD), // Soft baby blue like template card 2
    cardDarkBgColor: Color(0xFF1B2333),
    textColor: Color(0xFF2962FF), // Deep vibrant blue
    accentColor: Color(0xFF3D5AFE),
    badgeIcon: Icons.translate_rounded,
    units: [
      _SyllabusUnitDef(
        unitNumber: 5,
        level: 'A1',
        titleDe: 'Familie & Leute',
        titleEn: 'Family & People',
        titleAr: 'العائلة والناس',
        titleEs: 'Familia y personas',
        icon: Icons.people_alt_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 6,
        level: 'A1',
        titleDe: 'Zuhause & Wohnen',
        titleEn: 'Home & Living',
        titleAr: 'المنزل والسكن',
        titleEs: 'Hogar y vivienda',
        icon: Icons.home_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 7,
        level: 'A1',
        titleDe: 'Essen & Trinken',
        titleEn: 'Food & Drinks',
        titleAr: 'الطعام والشراب',
        titleEs: 'Comida y bebidas',
        icon: Icons.restaurant_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 8,
        level: 'A1',
        titleDe: 'Tagesablauf & Zeit',
        titleEn: 'Daily Routine & Time',
        titleAr: 'الروتين اليومي والوقت',
        titleEs: 'Rutina diaria y la hora',
        icon: Icons.access_time_filled_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 9,
        level: 'A1',
        titleDe: 'Schule & Beruf',
        titleEn: 'School & Work',
        titleAr: 'الدراسة والعمل',
        titleEs: 'Estudios y profesión',
        icon: Icons.work_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 10,
        level: 'A1',
        titleDe: 'Einkaufen & Geld',
        titleEn: 'Shopping & Money',
        titleAr: 'التسوق والمال',
        titleEs: 'Compras y dinero',
        icon: Icons.shopping_bag_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 11,
        level: 'A1',
        titleDe: 'Körper & Gesundheit',
        titleEn: 'Body & Health',
        titleAr: 'الجسم والصحة',
        titleEs: 'Cuerpo y salud',
        icon: Icons.favorite_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 12,
        level: 'A1',
        titleDe: 'Wetter & Jahreszeiten',
        titleEn: 'Weather & Seasons',
        titleAr: 'الطقس وفصول السنة',
        titleEs: 'Clima y estaciones del año',
        icon: Icons.wb_sunny_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 13,
        level: 'A1',
        titleDe: 'Weg & Verkehr',
        titleEn: 'Directions & Transport',
        titleAr: 'الاتجاهات والمواصلات',
        titleEs: 'Direcciones y transporte',
        icon: Icons.directions_transit_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 14,
        level: 'A1',
        titleDe: 'Goethe A1 Prüfungstraining',
        titleEn: 'Goethe A1 Exam Practice',
        titleAr: 'التدريب على امتحان غوته A1',
        titleEs: 'Práctica de examen Goethe A1',
        icon: Icons.school_rounded,
      ),
    ],
  ),

  // SECTION 3: A2
  _SyllabusLevelDef(
    level: 'A2',
    sectionNumber: 3,
    titleDe: 'A2 · Grundstufe',
    titleEn: 'A2 · Elementary',
    titleAr: 'A2 · المستوى الأساسي',
    titleEs: 'A2 · Elemental',
    subtitleEn: 'Travel, past tense & hobbies',
    subtitleAr: 'السفر، زمن الماضي، والهوايات والمشاعر',
    subtitleEs: 'Viajes, tiempo pasado y aficiones',
    cardBgColor: Color(0xFFFDF0D5), // Soft pastel amber/sand like template card 3
    cardDarkBgColor: Color(0xFF2C2415),
    textColor: Color(0xFFB76E00), // Rich amber brown
    accentColor: Color(0xFFD97706),
    badgeIcon: Icons.explore_rounded,
    units: [
      _SyllabusUnitDef(
        unitNumber: 15,
        level: 'A2',
        titleDe: 'Alltag & Routine',
        titleEn: 'Daily Routine & Habits',
        titleAr: 'الروتين اليومي والعادات',
        titleEs: 'Rutina diaria y hábitos',
        icon: Icons.schedule_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 16,
        level: 'A2',
        titleDe: 'Vergangenheit: Das Perfekt',
        titleEn: 'Talking About the Past',
        titleAr: 'التحدث عن الماضي (Perfekt)',
        titleEs: 'Hablar del pasado (Perfekt)',
        icon: Icons.history_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 17,
        level: 'A2',
        titleDe: 'Gefühle & Meinungen',
        titleEn: 'Feelings & Opinions',
        titleAr: 'المشاعر وإبداء الرأي',
        titleEs: 'Emociones y opiniones',
        icon: Icons.sentiment_satisfied_alt_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 18,
        level: 'A2',
        titleDe: 'Medien & Kommunikation',
        titleEn: 'Media & Communication',
        titleAr: 'الإعلام والتواصل',
        titleEs: 'Medios y comunicación',
        icon: Icons.phone_android_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 19,
        level: 'A2',
        titleDe: 'Reisen & Verkehr',
        titleEn: 'Travel & Directions',
        titleAr: 'السفر والمواصلات والاتجاهات',
        titleEs: 'Viajes y transporte',
        icon: Icons.flight_takeoff_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 20,
        level: 'A2',
        titleDe: 'Wohnen & Haushalt',
        titleEn: 'Housing & Moving',
        titleAr: 'السكن والمنزل',
        titleEs: 'Vivienda y hogar',
        icon: Icons.home_work_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 21,
        level: 'A2',
        titleDe: 'Kleidung & Mode',
        titleEn: 'Clothing & Shopping',
        titleAr: 'الملابس والتسوق',
        titleEs: 'Ropa y compras',
        icon: Icons.checkroom_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 22,
        level: 'A2',
        titleDe: 'Gesundheit & Fitness',
        titleEn: 'Health & Fitness',
        titleAr: 'الصحة واللياقة',
        titleEs: 'Salud y bienestar',
        icon: Icons.favorite_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 23,
        level: 'A2',
        titleDe: 'Feste, Essen & Kultur',
        titleEn: 'Celebrations, Food & Culture',
        titleAr: 'الأعياد والطعام والثقافة',
        titleEs: 'Fiestas, comida y cultura',
        icon: Icons.celebration_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 24,
        level: 'A2',
        titleDe: 'Goethe-Zertifikat A2 Prüfung',
        titleEn: 'Goethe A2 Exam Practice',
        titleAr: 'التدريب على امتحان غوته A2',
        titleEs: 'Práctica de examen Goethe A2',
        icon: Icons.school_rounded,
      ),
    ],
  ),

  // SECTION 4: B1
  _SyllabusLevelDef(
    level: 'B1',
    sectionNumber: 4,
    titleDe: 'B1 · Mittelstufe',
    titleEn: 'B1 · Intermediate',
    titleAr: 'B1 · المستوى المتوسط',
    titleEs: 'B1 · Intermedio',
    subtitleEn: 'Ausbildung ready, work & fluent discussions',
    subtitleAr: 'جاهزية الأوسبيلدونغ، العمل والحوارات المتقدمة',
    subtitleEs: 'Listo para formación, trabajo y charlas fluidas',
    cardBgColor: Color(0xFFE8F5E9), // Soft fresh mint green
    cardDarkBgColor: Color(0xFF17291B),
    textColor: Color(0xFF2E7D32), // Deep forest green
    accentColor: Color(0xFF43A047),
    badgeIcon: Icons.psychology_rounded,
    units: [
      _SyllabusUnitDef(
        unitNumber: 25,
        level: 'B1',
        titleDe: 'Arbeitswelt & Bewerbung',
        titleEn: 'Work & Job Applications',
        titleAr: 'عالم العمل والتقديم للوظائف',
        titleEs: 'Mundo laboral y solicitudes',
        icon: Icons.badge_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 26,
        level: 'B1',
        titleDe: 'Ausbildung, Studium & Weiterbildung',
        titleEn: 'Education, University & Training',
        titleAr: 'التعليم والتدريب المهني والتطوير',
        titleEs: 'Formación, universidad y especialización',
        icon: Icons.school_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 27,
        level: 'B1',
        titleDe: 'Gesellschaft, Politik & Medien',
        titleEn: 'Society, Politics & Media',
        titleAr: 'المجتمع والسياسة ووسائل الإعلام',
        titleEs: 'Sociedad, política y medios',
        icon: Icons.account_balance_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 28,
        level: 'B1',
        titleDe: 'Wirtschaft, Finanzen & Verträge',
        titleEn: 'Economy, Finance & Contracts',
        titleAr: 'الاقتصاد والمال والعقود',
        titleEs: 'Economía, finanzas y contratos',
        icon: Icons.account_balance_wallet_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 29,
        level: 'B1',
        titleDe: 'Umwelt, Klima & Nachhaltigkeit',
        titleEn: 'Environment, Climate & Sustainability',
        titleAr: 'البيئة والمناخ والاستدامة',
        titleEs: 'Medio ambiente, clima y sostenibilidad',
        icon: Icons.eco_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 30,
        level: 'B1',
        titleDe: 'Gesundheit, Medizin & Wohlbefinden',
        titleEn: 'Health, Medicine & Well-being',
        titleAr: 'الصحة والطب والرفاهية',
        titleEs: 'Salud, medicina y bienestar',
        icon: Icons.medical_services_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 31,
        level: 'B1',
        titleDe: 'Technik, Internet & Digitale Welt',
        titleEn: 'Technology, Internet & Digital World',
        titleAr: 'التكنولوجيا والإنترنت والعالم الرقمي',
        titleEs: 'Tecnología, internet y mundo digital',
        icon: Icons.devices_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 32,
        level: 'B1',
        titleDe: 'Beziehungen, Gefühle & Kommunikation',
        titleEn: 'Relationships, Feelings & Communication',
        titleAr: 'العلاقات والمشاعر والتواصل',
        titleEs: 'Relaciones, sentimientos y comunicación',
        icon: Icons.favorite_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 33,
        level: 'B1',
        titleDe: 'Kultur, Reisen & Freizeit',
        titleEn: 'Culture, Travel & Leisure',
        titleAr: 'الثقافة والسفر ووقت الفراغ',
        titleEs: 'Cultura, viajes y tiempo libre',
        icon: Icons.flight_takeoff_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 34,
        level: 'B1',
        titleDe: 'Goethe-Zertifikat B1 Prüfung',
        titleEn: 'Goethe B1 Exam',
        titleAr: 'امتحان غوته B1',
        titleEs: 'Examen Goethe B1',
        icon: Icons.workspace_premium_rounded,
      ),
    ],
  ),

  // SECTION 5: B2
  _SyllabusLevelDef(
    level: 'B2',
    sectionNumber: 5,
    titleDe: 'B2 · Fortgeschritten',
    titleEn: 'B2 · Upper Intermediate',
    titleAr: 'B2 · المستوى المتقدم',
    titleEs: 'B2 · Avanzado',
    subtitleEn: 'University, professional & academic fluency',
    subtitleAr: 'الدراسة الجامعية، المصطلحات التخصصية والطلاقة',
    subtitleEs: 'Fluidez universitaria, profesional y académica',
    cardBgColor: Color(0xFFF3E8FF), // Soft lavender purple
    cardDarkBgColor: Color(0xFF261A35),
    textColor: Color(0xFF7E22CE), // Rich royal purple
    accentColor: Color(0xFF9333EA),
    badgeIcon: Icons.school_rounded,
    units: [
      _SyllabusUnitDef(
        unitNumber: 35,
        level: 'B2',
        titleDe: 'Wirtschaft & Finanzen',
        titleEn: 'Economy & Finance',
        titleAr: 'الاقتصاد والمالية',
        titleEs: 'Economía y finanzas',
        icon: Icons.account_balance_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 36,
        level: 'B2',
        titleDe: 'Wissenschaft & Forschung',
        titleEn: 'Science & Research',
        titleAr: 'العلوم والبحث العلمي',
        titleEs: 'Ciencia e investigación',
        icon: Icons.biotech_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 37,
        level: 'B2',
        titleDe: 'Politik, Demokratie & Gesellschaft',
        titleEn: 'Politics, Democracy & Society',
        titleAr: 'السياسة والديمقراطية والمجتمع',
        titleEs: 'Política, democracia y sociedad',
        icon: Icons.gavel_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 38,
        level: 'B2',
        titleDe: 'Umwelt, Energie & Klimapolitik',
        titleEn: 'Environment, Energy & Climate Policy',
        titleAr: 'البيئة والطاقة وسياسة المناخ',
        titleEs: 'Medio ambiente, energía y clima',
        icon: Icons.eco_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 39,
        level: 'B2',
        titleDe: 'Recht, Justiz & Bürgerrechte',
        titleEn: 'Law, Justice & Civil Rights',
        titleAr: 'القانون والقضاء وحقوق المواطن',
        titleEs: 'Derecho, justicia y derechos civiles',
        icon: Icons.balance_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 40,
        level: 'B2',
        titleDe: 'Digitalisierung, KI & Datenschutz',
        titleEn: 'Digitalization, AI & Data Protection',
        titleAr: 'التحوّل الرقمي والذكاء الاصطناعي وحماية البيانات',
        titleEs: 'Digitalización, IA y protección de datos',
        icon: Icons.memory_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 41,
        level: 'B2',
        titleDe: 'Medizin, Psychologie & Public Health',
        titleEn: 'Medicine, Psychology & Public Health',
        titleAr: 'الطب وعلم النفس والصحة العامة',
        titleEs: 'Medicina, psicología y salud pública',
        icon: Icons.medical_services_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 42,
        level: 'B2',
        titleDe: 'Kultur, Medien & Journalismus',
        titleEn: 'Culture, Media & Journalism',
        titleAr: 'الثقافة والإعلام والصحافة',
        titleEs: 'Cultura, medios y periodismo',
        icon: Icons.newspaper_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 43,
        level: 'B2',
        titleDe: 'Karriere, Führung & Arbeitsrecht',
        titleEn: 'Career, Leadership & Labor Law',
        titleAr: 'المسيرة المهنية والقيادة وقانون العمل',
        titleEs: 'Carrera, liderazgo y derecho laboral',
        icon: Icons.business_center_rounded,
      ),
      _SyllabusUnitDef(
        unitNumber: 44,
        level: 'B2',
        titleDe: 'Goethe-Zertifikat B2 Prüfung',
        titleEn: 'Goethe B2 Exam Preparation',
        titleAr: 'التحضير لامتحان Goethe B2',
        titleEs: 'Preparación al examen Goethe B2',
        icon: Icons.workspace_premium_rounded,
      ),
    ],
  ),
];

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key});

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = ref.watch(appLocaleProvider);
    final isArabic = locale.languageCode == 'ar';
    final contentInit = ref.watch(contentInitProvider);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF141313) : Colors.white,
      body: SafeArea(
        child: contentInit.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (err, _) => Center(
            child: Text('Error loading curriculum: $err'),
          ),
          data: (_) => _buildContinuousPath(context, isDark, isArabic, locale.languageCode),
        ),
      ),
    );
  }

  IconData _lucideForLessonType(LessonType type) {
    switch (type) {
      case LessonType.grammar:
        return LucideIcons.bookOpenCheck;
      case LessonType.review:
        return LucideIcons.rotateCcw;
      case LessonType.unitTest:
        return LucideIcons.clipboardCheck;
      case LessonType.levelTest:
        return LucideIcons.trophy;
      case LessonType.vocabulary:
        return LucideIcons.languages;
      case LessonType.text:
        return LucideIcons.fileText;
      case LessonType.story:
        return LucideIcons.bookOpen;
      case LessonType.writing:
        return LucideIcons.penLine;
    }
  }

  /// Full-bleed continuous vertical scroll map showing all CEFR levels (Intro -> B2)
  /// without boxed containers or pastel level banner cards.
  Widget _buildContinuousPath(BuildContext context, bool isDark, bool isArabic, String languageCode) {
    final repo = ref.watch(contentRepositoryProvider);
    final completedLessonIds = ref.watch(lessonProgressProvider);
    const playableTypes = {
      LessonType.grammar,
      LessonType.text,
      LessonType.story,
      LessonType.unitTest,
      LessonType.levelTest,
    };

    final stations = <StudyMapStation>[];
    bool assignedGlobalNext = false;

    for (final section in _syllabusLevels) {
      for (var uIdx = 0; uIdx < section.units.length; uIdx++) {
        final unitDef = section.units[uIdx];
        final isFirstUnitOfLevel = uIdx == 0;
        final realLessons = repo
            .getLessonsForUnit(unitDef.unitNumber)
            .where((l) =>
                playableTypes.contains(l.type) ||
                repo.getExercisesForLesson(l.id).isNotEmpty ||
                repo.getLearnCardsForLesson(l.id).isNotEmpty)
            .toList();
        final nextIdx =
            realLessons.indexWhere((l) => !completedLessonIds.contains(l.id));
        final completedInUnit =
            realLessons.where((l) => completedLessonIds.contains(l.id)).length;

        final nodes = <StudyMapLessonNode>[];
        if (realLessons.isEmpty) {
          nodes.add(
            StudyMapLessonNode(
              id: 'locked-unit-${unitDef.unitNumber}',
              title: t(context, Str.lessonsComingSoon),
              icon: LucideIcons.lock,
              accentColor: DS.textSecondary(context),
              isCompleted: false,
              isNext: false,
              isLocked: true,
              stepNumber: 1,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t(context, Str.lessonsComingSoon)),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          );
        } else {
          for (var j = 0; j < realLessons.length; j++) {
            final lesson = realLessons[j];
            final isCompleted = completedLessonIds.contains(lesson.id);
            final isGlobalNext =
                !assignedGlobalNext && !isCompleted && j == nextIdx;
            if (isGlobalNext) {
              assignedGlobalNext = true;
            }
            const nodeColors = [
              DS.primary, // Vibrant Orange
              Color(0xFF2563EB), // Royal Blue
              Color(0xFF7C3AED), // Violet
              Color(0xFF0D9488), // Teal
              Color(0xFFE11D48), // Rose
              Color(0xFFF59E0B), // Amber
              Color(0xFF4F46E5), // Indigo
              Color(0xFF059669), // Emerald
            ];
            const vocabIcons = [
              LucideIcons.languages,
              LucideIcons.messageSquare,
              LucideIcons.sparkles,
              LucideIcons.compass,
              LucideIcons.headphones,
              LucideIcons.bookOpen,
              LucideIcons.lightbulb,
              LucideIcons.mic,
            ];
            final colorIdx = (unitDef.unitNumber * 3 + j) % nodeColors.length;
            final nodeColor =
                (lesson.type == LessonType.unitTest ||
                        lesson.type == LessonType.levelTest)
                    ? const Color(0xFFEA580C)
                    : nodeColors[colorIdx];
            final nodeIcon = lesson.type == LessonType.vocabulary
                ? vocabIcons[(unitDef.unitNumber + j) % vocabIcons.length]
                : _lucideForLessonType(lesson.type);

            nodes.add(
              StudyMapLessonNode(
                id: '${lesson.id}',
                title: lesson.titleDe,
                icon: nodeIcon,
                accentColor: nodeColor,
                isCompleted: isCompleted,
                isNext: isGlobalNext,
                isLocked: false,
                stepNumber: j + 1,
                onTap: () => context.push('/study/lesson/${lesson.id}'),
              ),
            );
          }
        }

        stations.add(
          StudyMapStation(
            unitNumber: unitDef.unitNumber,
            label: '${section.level} · ${unitDef.titleDe}',
            completedCount: completedInUnit,
            totalCount: realLessons.length,
            nodes: nodes,
            levelBadge: isFirstUnitOfLevel ? section.level : null,
            levelTitle: isFirstUnitOfLevel
                ? section.localizedTitle(languageCode)
                : null,
            levelBrief: isFirstUnitOfLevel
                ? section.localizedSubtitle(languageCode)
                : null,
          ),
        );
      }
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopHeader(
            backgroundColor: isDark ? const Color(0xFF141313) : Colors.white,
          ),
          StudyPathMap(
            levelKey: 'all-levels',
            stations: stations,
          ),
        ],
      ),
    );
  }
}
