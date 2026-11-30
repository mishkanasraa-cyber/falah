import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../services/app_state.dart';
import '../../services/weather_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/falah_ui.dart';
import '../../widgets/weather_card.dart';
import '../add_land/screen_21_add_land_owner_details.dart';
import '../ai_assistant/ai_assistant_screen.dart';
import '../ai_assistant/crop_disease_scanner_screen.dart';
import '../crops/screen_28_crops_list.dart';
import '../lands/18_my_lands_screen.dart';
import '../lands/screen_20_land_record_details.dart';
import '../notifications/17_notifications_screen.dart';
import '../profile/screen_50_profile_settings_help.dart';
import '../review/38_track_review_status_screen.dart';
import '../supplies/screen_46_agricultural_supplies_catalog.dart';

class Screen14FarmerHome extends StatefulWidget {
  const Screen14FarmerHome({super.key});

  @override
  State<Screen14FarmerHome> createState() => _Screen14FarmerHomeState();
}

class _Screen14FarmerHomeState extends State<Screen14FarmerHome> {
  final AppState _appState = AppState();
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onUpdate);
    _weatherService.addListener(_onUpdate);
  }

  @override
  void dispose() {
    _appState.removeListener(_onUpdate);
    _weatherService.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'مزارعنا';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _formatArea(double hectares) {
    if (hectares == 0) return '0';
    if (hectares == hectares.roundToDouble()) {
      return hectares.toInt().toString();
    }
    return hectares.toStringAsFixed(1);
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'طاب يومك';
    return 'مساء الخير';
  }

  @override
  Widget build(BuildContext context) {
    final lands = _appState.lands;
    final firstName = _firstName(_appState.userName);
    final city = _appState.userMunicipality.trim().isEmpty
        ? 'طرابلس'
        : _appState.userMunicipality.trim();

    final totalHectares = lands.fold<double>(
      0.0,
      (sum, land) => sum + land.estimatedAreaHectares,
    );
    final totalCrops = lands.fold<int>(
      0,
      (sum, land) => sum + land.crops.length,
    );
    final activeTransactions = lands
            .where(
              (l) =>
                  l.status == LandReviewStatus.underReview ||
                  l.status == LandReviewStatus.requiresModification,
            )
            .length +
        _appState.ministryOrders.length;

    final unreadNotifications =
        _appState.notifications.where((n) => !n.isRead).length;

    final firstLandWithCoords = lands.isNotEmpty ? lands.first : null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: FalahColors.cream,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. الهيدر
                    _buildHeader(context, unreadNotifications),
                    const SizedBox(height: 18),

                    // 2. التحية والموقع والشارات
                    _buildGreetingSection(firstName, city),
                    const SizedBox(height: 18),

                    // 3. بطاقة "مزرعتك في مكان واحد"
                    _buildHeroFarmCard(
                      context,
                      landsCount: lands.length,
                      firstLand: firstLandWithCoords,
                    ),
                    const SizedBox(height: 16),

                    // 4. بطاقة الطقس + سطر نصيحة الري
                    _buildWeatherSection(),
                    const SizedBox(height: 22),

                    // 5. نظرة على مزارعك
                    SectionTitle(
                      title: 'نظرة على مزارعك',
                      badgeText: 'مباشر',
                      actionLabel: 'تقرير الحيازة',
                      onActionTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const Screen18MyLands()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatsRow(
                      totalHectares: totalHectares,
                      landsCount: lands.length,
                      totalCrops: totalCrops,
                      activeTransactions: activeTransactions,
                    ),
                    const SizedBox(height: 24),

                    // 6. الخدمات الزراعية الإلكترونية (2×2)
                    const SectionTitle(
                      title: 'الخدمات الزراعية الإلكترونية',
                      subtitle:
                          'إدارة وتوثيق حيازاتك بسهولة عبر منظومة فلاح',
                    ),
                    const SizedBox(height: 12),
                    _buildServicesGrid(context, lands),
                    const SizedBox(height: 20),

                    // 7. بنر مرشد فلاح الذكي
                    _buildAiAssistantBanner(context),
                    const SizedBox(height: 14),

                    // بطاقة مستلزمات الإنتاج المدعومة
                    _buildSuppliesCard(context),
                    const SizedBox(height: 24),

                    // 8. آخر الإجراءات والمستجدات (3 عناصر)
                    SectionTitle(
                      title: 'آخر الإجراءات والمستجدات',
                      actionLabel: 'السجل الشامل',
                      onActionTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const Screen17Notifications()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildRecentActivities(context),
                  ],
                ),
              ),
            ),

            // 9. شريط التنقل السفلي العائم
            _buildFloatingBottomNav(context),
          ],
        ),
      ),
    );
  }

  // ── 1. الهيدر ──────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, int unreadCount) {
    final initials = _appState.currentUser.avatarInitials;
    return Row(
      children: [
        // يمين (RTL start): لوجو فلاح + الاسم
        const AppLogo(size: 38),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'فلاح',
              style: TextStyle(
                color: FalahColors.darkGreen,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            Text(
              'الرئيسية',
              style: TextStyle(
                color: FalahColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const Spacer(),

        // يسار (RTL end): جرس الإشعارات + صورة المستخدم
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const Screen17Notifications()),
              ),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: FalahColors.blobLighter,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: FalahColors.darkGreen,
                  size: 22,
                ),
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 8,
                right: 9,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: FalahColors.errorSoft,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const Screen50ProfileSettingsHelp()),
          ),
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: FalahColors.darkGreen,
              shape: BoxShape.circle,
              border: Border.all(color: FalahColors.blobLight, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── 2. التحية والموقع ──────────────────────────────────────────────────────
  Widget _buildGreetingSection(String firstName, String city) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${_greetingText()}، $firstName',
                      style: const TextStyle(
                        color: FalahColors.textDark,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.eco_rounded,
                    color: FalahColors.midGreen,
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: FalahColors.midGreen,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '$city، ليبيا',
                      style: const TextStyle(
                        color: FalahColors.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: FalahColors.badgeGreenBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'موثّق بالسجل الزراعي',
                style: TextStyle(
                  color: FalahColors.badgeGreenText,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'موسم الحصاد 2027',
              style: TextStyle(
                color: FalahColors.midGreen,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 3. بطاقة "مزرعتك في مكان واحد" ────────────────────────────────────────
  Widget _buildHeroFarmCard(
    BuildContext context, {
    required int landsCount,
    required LandRecord? firstLand,
  }) {
    final coordsText = firstLand != null
        ? 'N ${firstLand.latitude.toStringAsFixed(4)}°  E ${firstLand.longitude.toStringAsFixed(4)}°'
        : null;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF145938),
            FalahColors.darkGreen,
            Color(0xFF0A3A22),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: FalahColors.darkGreen.withValues(alpha: 0.25),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // خطوط طبوغرافية خفيفة في الخلفية
            Positioned.fill(
              child: CustomPaint(painter: _TopographicLinesPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6EE7B7),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'الأقمار الصناعية نشطة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (coordsText != null)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            coordsText,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'مزرعتك في مكان واحد',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'سجّل حيازاتك الزراعية، تابع المؤشرات الحيوية للتربة، ووثّق عقود المحاصيل عبر الربط التحليلي المباشر.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _appState.resetDraft();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const Screen21AddLandOwnerDetails(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 19),
                            label: const Text(
                              'تسجيل أرض جديدة',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FalahColors.goldAccent,
                              foregroundColor: FalahColors.textDark,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const Screen18MyLands()),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.12),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    'استعراض ($landsCount)',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.chevron_right_rounded,
                                    size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 4. بطاقة الطقس + نصيحة الري ───────────────────────────────────────────
  Widget _buildWeatherSection() {
    final reading = _weatherService.currentReading;
    final tipText = reading != null
        ? reading.agriculturalAlert
        : 'اربط محطة الأرصاد القريبة لعرض توصيات الري والتسميد الورقي بدقة لمزرعتك.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WeatherCard(),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: FalahColors.blobLighter,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: FalahColors.blobLight),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.water_drop_outlined,
                color: FalahColors.midGreen,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tipText,
                  style: const TextStyle(
                    color: FalahColors.darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 5. نظرة على مزارعك (3 بطاقات إحصائية) ─────────────────────────────────
  Widget _buildStatsRow({
    required double totalHectares,
    required int landsCount,
    required int totalCrops,
    required int activeTransactions,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.crop_free_rounded,
              iconBgColor: FalahColors.badgeGreenBg,
              iconColor: FalahColors.darkGreen,
              value: _formatArea(totalHectares),
              label: 'هكتار مسجل',
              pillText: '$landsCount قطع أراضي',
              pillBgColor: FalahColors.badgeGreenBg,
              pillTextColor: FalahColors.badgeGreenText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.park_rounded,
              iconBgColor: FalahColors.badgeGreenBg,
              iconColor: FalahColors.midGreen,
              value: totalCrops.toString(),
              label: 'محصول مسجل',
              pillText: totalCrops > 0 ? 'محاصيل نشطة' : 'لا توجد بعد',
              pillBgColor: FalahColors.badgeGreenBg,
              pillTextColor: FalahColors.badgeGreenText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.assignment_outlined,
              iconBgColor: FalahColors.badgeAmberBg,
              iconColor: FalahColors.badgeAmberText,
              value: activeTransactions.toString(),
              label: 'معاملات نشطة',
              pillText: activeTransactions > 0 ? 'معاينة جارية' : 'لا توجد',
              pillBgColor: FalahColors.badgeAmberBg,
              pillTextColor: FalahColors.badgeAmberText,
            ),
          ),
        ],
      ),
    );
  }

  // ── 6. الخدمات الزراعية الإلكترونية (شبكة 2×2) ─────────────────────────────
  Widget _buildServicesGrid(BuildContext context, List<LandRecord> lands) {
    return Column(
      children: [
        SizedBox(
          height: 152,
          child: Row(
            children: [
              Expanded(
                child: ServiceTile(
                  title: 'تسجيل أرض',
                  subtitle: 'رسم الحدود العقارية عبر نظام GPS والقمر الصناعي',
                  icon: Icons.add_location_alt_outlined,
                  iconBgColor: FalahColors.badgeGreenBg,
                  iconColor: FalahColors.darkGreen,
                  onTap: () {
                    _appState.resetDraft();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const Screen21AddLandOwnerDetails()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ServiceTile(
                  title: 'أراضيّ وحيازاتي',
                  subtitle: 'شهادات الحيازة الرقمية، المساحات، وبيانات الطبوغرافيا',
                  icon: Icons.map_outlined,
                  iconBgColor: FalahColors.badgeGreenBg,
                  iconColor: FalahColors.midGreen,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Screen18MyLands()),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 152,
          child: Row(
            children: [
              Expanded(
                child: ServiceTile(
                  title: 'سجل المحاصيل',
                  subtitle: 'مواعيد الري، مكافحة الحشرات، وجداول الموسم الحالي',
                  icon: Icons.grass_rounded,
                  iconBgColor: FalahColors.badgeGreenBg,
                  iconColor: FalahColors.midGreen,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const Screen28CropsList()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ServiceTile(
                  title: 'متابعة المعاملات',
                  subtitle:
                      'تتبع التراخيص الزراعية وحفر الآبار مع الجهات المختصة',
                  icon: Icons.fact_check_outlined,
                  iconBgColor: FalahColors.badgeAmberBg,
                  iconColor: FalahColors.badgeAmberText,
                  onTap: () {
                    if (lands.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              Screen38TrackReviewStatus(record: lands.first),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const Screen18MyLands()),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 7. بنر مرشد فلاح الذكي ─────────────────────────────────────────────────
  Widget _buildAiAssistantBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF1A6340),
            FalahColors.darkGreen,
            Color(0xFF0A3921),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: FalahColors.darkGreen.withValues(alpha: 0.22),
            offset: const Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome,
                        color: FalahColors.goldAccent, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'مرشد فلاح الذكي • الذكاء الاصطناعي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'فوري ومجاني',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'لديك استفسار حول جودة التربة أو آفات الشجر؟',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'صوّر الورقة أو اكتب سؤالك لتشخيص الإصابات الحشرية وتوصيات التسميد العضوي في البيئة الليبية.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AIAssistantScreen()),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded,
                        size: 18),
                    label: const Text(
                      'بدء استشارة زراعية',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: FalahColors.darkGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 48,
                height: 46,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CropDiseaseScannerScreen()),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    side:
                        BorderSide(color: Colors.white.withValues(alpha: 0.28)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Icon(Icons.camera_alt_outlined, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── بطاقة مستلزمات الإنتاج المدعومة ────────────────────────────────────────
  Widget _buildSuppliesCard(BuildContext context) {
    return FalahCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const Screen46AgriculturalSuppliesCatalog()),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: FalahColors.badgeAmberBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: FalahColors.badgeAmberText,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مستلزمات الإنتاج المدعومة',
                  style: TextStyle(
                    color: FalahColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'شبكات ري بالتنقيط، أسمدة عضوية، ومبيدات حيوية',
                  style: TextStyle(
                    color: FalahColors.textMuted,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: FalahColors.badgeGreenBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: FalahColors.darkGreen,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  // ── 8. آخر الإجراءات والمستجدات (3 عناصر من AppState) ───────────────────────
  Widget _buildRecentActivities(BuildContext context) {
    final items = _appState.notifications.take(3).toList();
    if (items.isEmpty) {
      return const FalahCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'لا توجد إجراءات أو مستجدات مسجلة حالياً.',
              style: TextStyle(color: FalahColors.textMuted, fontSize: 13),
            ),
          ),
        ),
      );
    }

    return Column(
      children: items.map((item) {
        final status = item.statusType;
        final isApproved = status == LandReviewStatus.approved;
        final isReturned = status == LandReviewStatus.requiresModification;

        final IconData icon = isApproved
            ? Icons.verified_outlined
            : isReturned
                ? Icons.edit_note_rounded
                : Icons.hourglass_top_rounded;

        final Color iconBg = isApproved
            ? FalahColors.badgeGreenBg
            : isReturned
                ? FalahColors.badgeAmberBg
                : FalahColors.blobLighter;

        final Color iconColor = isApproved
            ? FalahColors.badgeGreenText
            : isReturned
                ? FalahColors.badgeAmberText
                : FalahColors.darkGreen;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ActivityTile(
            title: item.title,
            subtitle: item.body,
            timeLabel: item.dateCategory,
            badgeText: status?.label ?? 'تحديث',
            badgeBgColor: status?.bgColor ?? FalahColors.badgeGreenBg,
            badgeTextColor: status?.color ?? FalahColors.badgeGreenText,
            icon: icon,
            iconBgColor: iconBg,
            iconColor: iconColor,
            onTap: () {
              final relatedId = item.relatedRecordId;
              if (relatedId != null) {
                final match =
                    _appState.lands.where((l) => l.id == relatedId).toList();
                if (match.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          Screen20LandRecordDetails(record: match.first),
                    ),
                  );
                  return;
                }
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const Screen17Notifications()),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  // ── 9. شريط التنقل السفلي العائم ───────────────────────────────────────────
  Widget _buildFloatingBottomNav(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: SafeArea(
        top: false,
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: FalahColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                offset: const Offset(0, 6),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                label: 'الرئيسية',
                icon: Icons.grid_view_rounded,
                isActive: true,
                onTap: () {},
              ),
              _BottomNavItem(
                label: 'أراضي',
                icon: Icons.map_outlined,
                isActive: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Screen18MyLands()),
                ),
              ),
              _BottomNavItem(
                label: 'المحاصيل',
                icon: Icons.eco_outlined,
                isActive: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Screen28CropsList()),
                ),
              ),
              _BottomNavItem(
                label: 'حسابي',
                icon: Icons.person_outline_rounded,
                isActive: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const Screen50ProfileSettingsHelp()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── بطاقة إحصائية داخلية ───────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String value;
  final String label;
  final String pillText;
  final Color pillBgColor;
  final Color pillTextColor;

  const _StatCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.pillText,
    required this.pillBgColor,
    required this.pillTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return FalahCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: FalahColors.textDark,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: FalahColors.textMuted,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: pillBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              pillText,
              style: TextStyle(
                color: pillTextColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── عنصر شريط التنقل السفلي العائم ────────────────────────────────────────────
class _BottomNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? FalahColors.badgeGreenBg : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 21,
              color: isActive ? FalahColors.darkGreen : FalahColors.textMuted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color: isActive ? FalahColors.darkGreen : FalahColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── رسام خطوط طبوغرافية خفيفة لبطاقة المزرعة ──────────────────────────────────
class _TopographicLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < 4; i++) {
      final path = Path();
      final yBase = size.height * (0.2 + i * 0.22);
      path.moveTo(0, yBase);
      path.cubicTo(
        size.width * 0.35,
        yBase - 24 * math.sin(i + 1),
        size.width * 0.65,
        yBase + 24 * math.cos(i + 1),
        size.width,
        yBase - 10,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
