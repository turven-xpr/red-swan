import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_locale.dart';
import '../../../core/i18n/bidi_utils.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../../core/theme/app_theme.dart';
import '../data/content_repository.dart';
import '../data/lesson_progress_provider.dart';
import '../data/level_progression.dart';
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
  final Map<String, GlobalKey> _levelKeys = {
    'Intro': GlobalKey(),
    'A1': GlobalKey(),
    'A2': GlobalKey(),
    'B1': GlobalKey(),
    'B2': GlobalKey(),
  };

  final Set<int> _expandedUnits = {3}; // Unit 3 (our prototype) expanded by default

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLevel(String level) {
    final key = _levelKeys[level];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _toggleUnit(int unitNumber) {
    setState(() {
      if (_expandedUnits.contains(unitNumber)) {
        _expandedUnits.remove(unitNumber);
      } else {
        _expandedUnits.add(unitNumber);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = ref.watch(appLocaleProvider);
    final isArabic = locale.languageCode == 'ar';
    final contentInit = ref.watch(contentInitProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            // Quick Jump Level Ribbon
            _buildQuickJumpRibbon(isDark, isArabic),

            // Continuous Duolingo-style learning path
            Expanded(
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
          ],
        ),
      ),
    );
  }

  /// Compact, sticky quick-jump pill ribbon at the top
  Widget _buildQuickJumpRibbon(bool isDark, bool isArabic) {
    final studyingLevel = ref.watch(effectiveStudyingLevelProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            t(context, Str.learningPath),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Intro', 'A1', 'A2', 'B1', 'B2'].map((lvl) {
                  final isStudying = lvl == studyingLevel;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => _scrollToLevel(lvl),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isStudying
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : (isDark ? Colors.white10 : const Color(0xFFF0F2F5)),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isStudying
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          lvl,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: isStudying
                                ? AppColors.primary
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Single continuous scroll view showing Intro -> A1 -> A2 -> B1 -> B2 in one fluid path
  Widget _buildContinuousPath(BuildContext context, bool isDark, bool isArabic, String languageCode) {
    final repo = ref.watch(contentRepositoryProvider);

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        for (final section in _syllabusLevels) ...[
          // Section Level Banner (Intro, A1, A2...)
          Container(
            key: _levelKeys[section.level],
            child: _buildSectionBanner(section, isDark, isArabic, languageCode),
          ),
          const SizedBox(height: 14),

          // Units in this section
          for (final unitDef in section.units) ...[
            _buildUnitNode(context, unitDef, repo, isDark, isArabic, languageCode),
            const SizedBox(height: 12),
          ],

          // End-of-Level Gate Test Checkpoint
          _buildLevelGateCheckpoint(context, section, repo, isDark, isArabic),
          const SizedBox(height: 36),
        ],
      ],
    );
  }

  /// Section Banner styled precisely like the modern Food Delivery card template:
  /// - Soft pastel background matching level theme
  /// - Bold colored title + subtitle
  /// - Meta row: rating, units/time, level badge
  /// - Outer & inner circular "dish" badge on the right (with intro.png for Intro)
  Widget _buildSectionBanner(_SyllabusLevelDef section, bool isDark, bool isArabic, String languageCode) {
    final bgColor = isDark ? section.cardDarkBgColor : section.cardBgColor;
    final primaryTextColor = isDark ? Colors.white : section.textColor;
    final secondaryTextColor = isDark ? Colors.white70 : section.textColor.withValues(alpha: 0.78);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white10 : section.textColor.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black38 : section.textColor.withValues(alpha: 0.08)),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
        children: [
          // Background ambient circular ring accent
          Positioned(
            right: isArabic ? null : -24,
            left: isArabic ? -24 : null,
            top: -24,
            bottom: -24,
            child: Container(
              width: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.white : Colors.white).withValues(alpha: 0.15),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                // Left Column: Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Level Title (Bold & Colored)
                      Text(
                        section.localizedTitle(languageCode),
                        style: TextStyle(
                          color: primaryTextColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Subtitle / Description
                      Text(
                        section.localizedSubtitle(languageCode),
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),

                      // Meta Info Row (Star rating, Unit count, Level pill)
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: isDark ? Colors.amber : section.textColor,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '4.9',
                            style: TextStyle(
                              color: primaryTextColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.layers_rounded,
                            size: 14,
                            color: secondaryTextColor,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            t(context, Str.unitsCount, args: [section.units.length.toString()]),
                            style: TextStyle(
                              color: secondaryTextColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.white12 : Colors.white.withValues(alpha: 0.7)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              section.level,
                              style: TextStyle(
                                color: primaryTextColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 14),

                // Right Column: Circular "Plate" Badge (Template style)
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? const Color(0xFF1F1F24) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: (isDark ? Colors.black26 : section.textColor.withValues(alpha: 0.08)),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? section.cardDarkBgColor
                            : section.cardBgColor.withValues(alpha: 0.55),
                      ),
                      child: Center(
                        child: section.badgeAsset != null
                            ? ClipOval(
                                child: Image.asset(
                                  section.badgeAsset!,
                                  width: 62,
                                  height: 62,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => Icon(
                                    Icons.school_rounded,
                                    size: 34,
                                    color: section.accentColor,
                                  ),
                                ),
                              )
                            : Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: section.accentColor.withValues(alpha: 0.15),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  section.badgeIcon ?? Icons.translate_rounded,
                                  size: 28,
                                  color: section.accentColor,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Unit Card along the path (Expandable to see the lessons inside)
  Widget _buildUnitNode(
    BuildContext context,
    _SyllabusUnitDef unitDef,
    ContentRepository repo,
    bool isDark,
    bool isArabic,
    String languageCode,
  ) {
    // Check if this unit is live in the database (e.g. Unit 1, 2, 3)
    // Lessons with no exercises, no learn cards and no dedicated view
    // (grammar/text/story/tests always render their own content) are
    // hidden — they would dead-end on the "no exercises" screen.
    final playableTypes = const {
      LessonType.grammar,
      LessonType.text,
      LessonType.story,
      LessonType.unitTest,
      LessonType.levelTest,
    };
    final realLessons = repo
        .getLessonsForUnit(unitDef.unitNumber)
        .where((l) =>
            playableTypes.contains(l.type) ||
            repo.getExercisesForLesson(l.id).isNotEmpty ||
            repo.getLearnCardsForLesson(l.id).isNotEmpty)
        .toList();
    final hasRealLessons = realLessons.isNotEmpty;
    final isExpanded = _expandedUnits.contains(unitDef.unitNumber);
    final completedLessonIds = ref.watch(lessonProgressProvider);
    final completedInUnit = realLessons.where((l) => completedLessonIds.contains(l.id)).length;
    final isUnitFullyCompleted = hasRealLessons && completedInUnit == realLessons.length;
    final unitProgressRatio = hasRealLessons ? (completedInUnit / realLessons.length) : 0.0;
    final nextLessonIndex = realLessons.indexWhere((l) => !completedLessonIds.contains(l.id));

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnitFullyCompleted
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Unit Header Bar
          InkWell(
            onTap: () => _toggleUnit(unitDef.unitNumber),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isUnitFullyCompleted
                          ? const Color(0xFF10B981).withValues(alpha: 0.12)
                          : (completedInUnit > 0
                              ? AppColors.primary.withValues(alpha: 0.10)
                              : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05))),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isUnitFullyCompleted ? Icons.check_circle_rounded : unitDef.icon,
                      color: isUnitFullyCompleted
                          ? const Color(0xFF10B981)
                          : (completedInUnit > 0 ? AppColors.primary : Colors.grey),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              t(context, Str.unitLabel, args: [unitDef.unitNumber.toString()]),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                            if (hasRealLessons) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isUnitFullyCompleted
                                      ? const Color(0xFF10B981).withValues(alpha: 0.12)
                                      : (completedInUnit > 0
                                          ? AppColors.primary.withValues(alpha: 0.10)
                                          : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05))),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isUnitFullyCompleted
                                      ? '✓ ${t(context, Str.completedBadge)}'
                                      : '$completedInUnit/${realLessons.length}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isUnitFullyCompleted
                                        ? const Color(0xFF10B981)
                                        : (completedInUnit > 0
                                            ? AppColors.primary
                                            : (isDark ? Colors.white60 : Colors.black54)),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          unitDef.titleDe,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          unitDef.localizedTitle(languageCode),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ],
              ),
            ),
          ),

          if (hasRealLessons && completedInUnit > 0 && !isExpanded)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: LinearProgressIndicator(
                value: unitProgressRatio,
                minHeight: 3,
                backgroundColor: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isUnitFullyCompleted ? const Color(0xFF10B981) : AppColors.primary,
                ),
              ),
            ),

          // Expanded Lessons List
          if (isExpanded) ...[
            Divider(
              height: 1,
              color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
            ),
            if (hasRealLessons)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                itemCount: realLessons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, idx) {
                  final lesson = realLessons[idx];
                  final isCompleted = completedLessonIds.contains(lesson.id);
                  final isNext = !isCompleted && idx == nextLessonIndex;
                  return _buildLessonRow(
                    context,
                    lesson,
                    isDark,
                    isArabic,
                    languageCode,
                    isCompleted: isCompleted,
                    isNext: isNext,
                  );
                },
              )
            else
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t(context, Str.lessonsComingSoon),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonRow(
    BuildContext context,
    CurriculumLesson lesson,
    bool isDark,
    bool isArabic,
    String languageCode, {
    required bool isCompleted,
    required bool isNext,
  }) {
    IconData icon;
    Color iconColor;

    switch (lesson.type) {
      case LessonType.grammar:
        icon = Icons.auto_stories_rounded;
        iconColor = Colors.purple;
        break;
      case LessonType.review:
        icon = Icons.replay_rounded;
        iconColor = Colors.orange;
        break;
      case LessonType.unitTest:
        icon = Icons.military_tech_rounded;
        iconColor = Colors.amber.shade800;
        break;
      case LessonType.levelTest:
        icon = Icons.workspace_premium_rounded;
        iconColor = AppColors.primary;
        break;
      case LessonType.vocabulary:
        icon = Icons.translate_rounded;
        iconColor = Colors.teal;
        break;
      case LessonType.text:
        icon = Icons.menu_book_rounded;
        iconColor = Colors.indigo;
        break;
      case LessonType.story:
        icon = Icons.auto_stories_rounded;
        iconColor = Colors.deepOrange;
        break;
      case LessonType.writing:
        icon = Icons.edit_note_rounded;
        iconColor = Colors.indigo;
        break;
    }

    // 1. Next / Active Step (Highlighted & Game-like)
    if (isNext) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: InkWell(
          onTap: () => context.push('/study/lesson/${lesson.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.primary.withValues(alpha: 0.16) : const Color(0xFFFFF6F3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.20),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GermanText(
                        lesson.titleDe,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        lesson.localizedTitle(languageCode),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t(context, Str.startButton),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Completed / Passed Step (Less shiny, soft muted calm state)
    if (isCompleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: InkWell(
          onTap: () => context.push('/study/lesson/${lesson.id}'),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.015),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GermanText(
                        lesson.titleDe,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        lesson.localizedTitle(languageCode),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        t(context, Str.completedBadge),
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. Upcoming Step (Neutral)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: () => context.push('/study/lesson/${lesson.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? Colors.transparent : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GermanText(
                      lesson.titleDe,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      lesson.localizedTitle(languageCode),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                color: isDark ? Colors.white38 : Colors.black26,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Gate Checkpoint Banner at the end of each CEFR level.
  ///
  /// Resolves the level's canonical gate test from the content
  /// repository — no hardcoded lesson ids.  Three states:
  ///   * gate passed  → completed badge, retake allowed
  ///   * gate exists  → start button routes to the gate lesson
  ///   * no gate yet  → disabled button ("coming soon")
  Widget _buildLevelGateCheckpoint(
    BuildContext context,
    _SyllabusLevelDef section,
    ContentRepository repo,
    bool isDark,
    bool isArabic,
  ) {
    final isIntro = section.level == 'Intro';
    final progression = ref.watch(levelProgressionProvider);
    final passed = progression.isPassed(section.level);
    final gateLesson = repo.getGateTestForLevel(section.level);

    final title = passed
        ? t(context, Str.levelCourseCompleted, args: [section.level])
        : (isIntro
            ? t(context, Str.checkpointIntro)
            : t(context, Str.checkpointGate, args: [section.level]));
    final subtitle = passed
        ? t(context, Str.gatePassedCheckpointSub)
        : (gateLesson == null
            ? t(context, Str.gateTestComingSoon)
            : (isIntro
                ? t(context, Str.checkpointIntroSub)
                : t(context, Str.checkpointGateSub)));
    final buttonLabel = gateLesson == null
        ? t(context, Str.gateTestComingSoon)
        : (isIntro
            ? t(context, Str.startIntroCheckpoint)
            : t(context, Str.startGateTest, args: [section.level]));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (passed ? const Color(0xFF10B981) : AppColors.primary)
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  passed
                      ? Icons.check_circle_rounded
                      : Icons.workspace_premium_rounded,
                  color: passed ? const Color(0xFF10B981) : AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSkillPill(Icons.headphones_rounded, t(context, Str.skillListen, args: ['25%']), Colors.blue),
              _buildSkillPill(Icons.menu_book_rounded, t(context, Str.skillRead, args: ['25%']), Colors.teal),
              _buildSkillPill(Icons.edit_note_rounded, t(context, Str.skillWrite, args: ['25%']), Colors.purple),
              _buildSkillPill(Icons.record_voice_over_rounded, t(context, Str.skillSpeak, args: ['25%']), Colors.orange),
            ],
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: passed
                  ? const Color(0xFF10B981)
                  : AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: isDark
                  ? Colors.white12
                  : Colors.black.withValues(alpha: 0.08),
              disabledForegroundColor: isDark
                  ? Colors.white38
                  : Colors.black38,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: gateLesson == null
                ? null
                : () => context.push('/study/lesson/${gateLesson.id}'),
            child: Text(
              buttonLabel,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillPill(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}
