import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../services/app_state.dart';
import '../../widgets/falah_app_bar.dart';
import '../../widgets/falah_ui.dart';
import '../../widgets/interactive_boundary_map.dart';
import '../add_land/screen_21_add_land_owner_details.dart';
import 'screen_20_land_record_details.dart';

class Screen18MyLands extends StatefulWidget {
  const Screen18MyLands({super.key});

  @override
  State<Screen18MyLands> createState() => _Screen18MyLandsState();
}

class _Screen18MyLandsState extends State<Screen18MyLands> {
  final AppState _appState = AppState();

  /// null = "الكل", LandReviewStatus.approved = "موثقة",
  /// LandReviewStatus.underReview = "قيد المراجعة" (يشمل requiresModification أيضاً)
  LandReviewStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onUpdate);
  }

  @override
  void dispose() {
    _appState.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  List<LandRecord> get _allLands => _appState.lands;

  List<LandRecord> get _filteredLands {
    if (_filterStatus == null) return _allLands;
    if (_filterStatus == LandReviewStatus.approved) {
      return _allLands.where((l) => l.status == LandReviewStatus.approved).toList();
    }
    // "قيد المراجعة" covers both underReview & requiresModification
    return _allLands
        .where((l) =>
            l.status == LandReviewStatus.underReview ||
            l.status == LandReviewStatus.requiresModification)
        .toList();
  }

  int get _approvedCount =>
      _allLands.where((l) => l.status == LandReviewStatus.approved).length;

  int get _reviewCount => _allLands
      .where((l) =>
          l.status == LandReviewStatus.underReview ||
          l.status == LandReviewStatus.requiresModification)
      .length;

  double get _totalHectares =>
      _allLands.fold(0.0, (sum, l) => sum + l.estimatedAreaHectares);

  List<GeoPoint> get _mapPoints {
    final filtered = _filteredLands;
    if (filtered.isEmpty) return [];
    // Combine all boundary points from filtered lands
    final points = <GeoPoint>[];
    for (final land in filtered) {
      points.addAll(land.boundaryPoints);
    }
    // Fall back to lat/lng pin if no boundary drawn
    if (points.isEmpty) {
      for (final land in filtered) {
        if (land.latitude != 0 || land.longitude != 0) {
          points.add(GeoPoint(land.latitude, land.longitude));
        }
      }
    }
    return points;
  }

  void _openAddLand() {
    _appState.resetDraft();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Screen21AddLandOwnerDetails()),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final lands = _filteredLands;
    final mapPoints = _mapPoints;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: FalahColors.cream,
        appBar: FalahAppBar.cream(
          title: 'فلاح',
          subtitle: 'أراضيّ',
        ),
        body: Column(
          children: [
            // ── Filter Chips ───────────────────────────────────────────────
            _buildFilterRow(),

            // ── MAP ────────────────────────────────────────────────────────
            _buildMap(mapPoints),

            // ── Section Header ─────────────────────────────────────────────
            _buildSectionHeader(),

            // ── Land List / Empty State ────────────────────────────────────
            Expanded(
              child: lands.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: lands.length,
                      itemBuilder: (context, index) =>
                          _buildLandCard(lands[index]),
                    ),
            ),
          ],
        ),

        // ── FAB: تسجيل أرض ────────────────────────────────────────────────
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 72),
          child: FloatingActionButton.extended(
            backgroundColor: FalahColors.darkGreen,
            foregroundColor: Colors.white,
            elevation: 3,
            onPressed: _openAddLand,
            icon: const Icon(Icons.add_location_alt_rounded, size: 20),
            label: const Text(
              'تسجيل أرض',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

        // ── Bottom Nav ─────────────────────────────────────────────────────
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────────────────

  Widget _buildFilterRow() {
    return Container(
      color: FalahColors.cream,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip(
              label: 'الكل (${_allLands.length})',
              selected: _filterStatus == null,
              onTap: () => setState(() => _filterStatus = null),
            ),
            const SizedBox(width: 8),
            _chip(
              label: 'موثقة ($_approvedCount)',
              selected: _filterStatus == LandReviewStatus.approved,
              onTap: () =>
                  setState(() => _filterStatus = LandReviewStatus.approved),
            ),
            const SizedBox(width: 8),
            _chip(
              label: 'قيد المراجعة ($_reviewCount)',
              selected: _filterStatus == LandReviewStatus.underReview,
              onTap: () =>
                  setState(() => _filterStatus = LandReviewStatus.underReview),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? FalahColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? FalahColors.darkGreen : FalahColors.cardBorder,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: FalahColors.darkGreen.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : FalahColors.textDark,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ── Map ───────────────────────────────────────────────────────────────────

  Widget _buildMap(List<GeoPoint> points) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InteractiveBoundaryMap(
        initialPoints: points,
        isEditable: false,
        height: 230,
        showSatelliteToggle: true,
        showControls: true,
      ),
    );
  }

  // ── Section Header ────────────────────────────────────────────────────────

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الأراضي المسجلة — ${_allLands.length} قطع',
            style: const TextStyle(
              color: FalahColors.textDark,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          Text(
            'إجمالي ${_totalHectares.toStringAsFixed(1)} هكتار',
            style: const TextStyle(
              color: FalahColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Land Card ─────────────────────────────────────────────────────────────

  Widget _buildLandCard(LandRecord land) {
    final isApproved = land.status == LandReviewStatus.approved;
    final isUnderReview = land.status == LandReviewStatus.underReview ||
        land.status == LandReviewStatus.requiresModification;
    final trees = land.totalTreesCount;
    final cropNames =
        land.crops.map((c) => c.cropType.split('(').first.trim()).join(' وزيتون ');
    final treesLabel = cropNames.isNotEmpty
        ? '$trees شجرة $cropNames'
        : '$trees شجرة';

    return FalahCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () {
        _appState.setSelectedRecord(land);
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => Screen20LandRecordDetails(record: land)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: name + status badge ─────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      land.landName,
                      style: const TextStyle(
                        color: FalahColors.textDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${land.estimatedAreaHectares.toStringAsFixed(1)} هكتار  •  قطعة رقم ${land.recordNumber}',
                      style: const TextStyle(
                        color: FalahColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(land.status),
            ],
          ),

          const SizedBox(height: 10),

          // ── Bottom row: trees / review status ────────────────────────
          if (isApproved && trees > 0)
            Row(
              children: [
                const Icon(Icons.park_outlined,
                    size: 15, color: FalahColors.darkGreen),
                const SizedBox(width: 6),
                Text(
                  treesLabel,
                  style: const TextStyle(
                    color: FalahColors.darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            )
          else if (isUnderReview)
            Row(
              children: [
                Icon(land.status.icon, size: 15, color: land.status.color),
                const SizedBox(width: 6),
                Text(
                  land.status == LandReviewStatus.requiresModification
                      ? 'بانتظار مراجعة الملاحظات'
                      : 'بانتظار مطابقة الإحداثيات',
                  style: TextStyle(
                    color: land.status.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 10),

          // ── Link ──────────────────────────────────────────────────────
          const Text(
            'عرض الحدود والتفاصيل ←',
            style: TextStyle(
              color: FalahColors.darkGreen,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(LandReviewStatus status) {
    final isApproved = status == LandReviewStatus.approved;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isApproved ? FalahColors.badgeGreenBg : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isApproved
              ? FalahColors.badgeGreenText.withValues(alpha: 0.4)
              : const Color(0xFFD97706).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.icon,
            size: 12,
            color: isApproved ? FalahColors.badgeGreenText : const Color(0xFFD97706),
          ),
          const SizedBox(width: 4),
          Text(
            isApproved ? 'موثقة بالسجل' : 'قيد التدقيق المساحي',
            style: TextStyle(
              color: isApproved
                  ? FalahColors.badgeGreenText
                  : const Color(0xFFD97706),
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FalahColors.blobLighter,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.landscape_outlined,
                  size: 54, color: FalahColors.darkGreen),
            ),
            const SizedBox(height: 20),
            const Text(
              'لا توجد أراضٍ مسجلة بعد',
              style: TextStyle(
                color: FalahColors.textDark,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'ابدأ بتوثيق حيازتك الزراعية\nوتحديد حدودها على الخريطة.',
              style: TextStyle(color: FalahColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: FalahColors.darkGreen,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _openAddLand,
              icon: const Icon(Icons.add_rounded),
              label: const Text('تسجيل أرض',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Bottom Nav ────────────────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'الرئيسية', false, onTap: () {
                Navigator.pop(context);
              }),
              _navItem(Icons.map_outlined, 'أراضي', true),
              _navItem(Icons.grass_rounded, 'المحاصيل', false, onTap: () {
                // TODO: navigate to crops screen
              }),
              _navItem(Icons.person_outline_rounded, 'حسابي', false, onTap: () {
                // TODO: navigate to profile screen
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool active,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 24,
                color: active ? FalahColors.darkGreen : FalahColors.textMuted),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color:
                    active ? FalahColors.darkGreen : FalahColors.textMuted,
                fontWeight:
                    active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
