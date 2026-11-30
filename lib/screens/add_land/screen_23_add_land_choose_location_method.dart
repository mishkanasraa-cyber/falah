import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_models.dart';
import '../../services/app_state.dart';
import '../../widgets/falah_ui.dart';
import '../../widgets/interactive_boundary_map.dart';

class Screen23AddLandChooseLocationMethod extends StatefulWidget {
  const Screen23AddLandChooseLocationMethod({super.key});

  @override
  State<Screen23AddLandChooseLocationMethod> createState() =>
      _Screen23AddLandChooseLocationMethodState();
}

class _Screen23AddLandChooseLocationMethodState
    extends State<Screen23AddLandChooseLocationMethod> {
  final _formKey = GlobalKey<FormState>();
  final _appState = AppState();

  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  late final String _draftId;
  late final String _landName;

  List<GeoPoint> _boundaryPoints = [];
  double _areaHectares = 0.0;
  double _areaDunams = 0.0;

  @override
  void initState() {
    super.initState();

    final draft = _appState.activeDraft;
    _draftId = draft.id;
    _landName = draft.landName;
    _boundaryPoints = List.from(draft.boundaryPoints);
    _areaHectares = draft.estimatedAreaHectares;
    _areaDunams = draft.estimatedAreaDunams;

    if (draft.boundaryPoints.isNotEmpty) {
      _latitudeController.text = draft.latitude.toStringAsFixed(6);
      _longitudeController.text = draft.longitude.toStringAsFixed(6);
    }
  }

  @override
  void dispose() {
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  double? _parseCoordinate(String? value) {
    return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  }

  String? _validateOptionalCoordinate(
      String? value, double minimum, double maximum) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty && _boundaryPoints.length >= 3) {
      return null;
    }
    final coordinate = _parseCoordinate(value);
    if (coordinate == null ||
        !coordinate.isFinite ||
        coordinate < minimum ||
        coordinate > maximum) {
      return 'أدخل قيمة بين $minimum و$maximum';
    }
    return null;
  }

  void _saveLocationAndBoundaries() {
    if (_boundaryPoints.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'يرجى وضع 3 نقاط على الأقل على الخريطة لرسم حدود الأرض وحساب مساحتها.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final draft = _appState.activeDraft;

    if (draft.id != _draftId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تغيّرت المسودة الحالية. أغلق الصفحة وافتحها من جديد.',
          ),
        ),
      );
      return;
    }

    if (!draft.isDraft) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذه الصفحة مخصصة للمسودة الحالية فقط.')),
      );
      return;
    }

    final lat = _parseCoordinate(_latitudeController.text) ??
        _boundaryPoints.first.latitude;
    final lng = _parseCoordinate(_longitudeController.text) ??
        _boundaryPoints.first.longitude;

    _appState.updateDraft(
      latitude: lat,
      longitude: lng,
      boundaryPoints: _boundaryPoints,
      estimatedAreaHectares: _areaHectares,
      estimatedAreaDunams: _areaDunams,
      isDraft: true,
      isSynced: false,
    );

    _appState.saveCurrentDraftToRecords();

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'تم حفظ الحدود (${_boundaryPoints.length} نقاط) والمساحة ($_areaHectares هكتار) في المسودة.',
        ),
      ),
    );
  }

  void _showGpsWalkComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'ميزة "تسجيل الحدود بالمشي عبر GPS" مجدولة للمرحلة الثانية. يمكنك رسم الحدود يدوياً على الخريطة الآن.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLandName = _landName.trim().isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: FalahColors.cream,
        appBar: AppBar(
          title: const Text('رسم حدود الأرض وحساب المساحة'),
          backgroundColor: AppColors.forestDarkest,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: !hasLandName
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'ابدأ بإضافة أرض وحفظ بياناتها كمسودة، '
                      'ثم افتح هذه الصفحة لرسم حدودها على الخريطة.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _landName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: FalahColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'اضغط على الخريطة لوضع نقاط حدود الأرض بالترتيب، وسيتم حساب المساحة بالهكتار تلقائياً.',
                          style: TextStyle(
                            color: FalahColors.textMuted,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // الخريطة التفاعلية للرسم باليد
                        InteractiveBoundaryMap(
                          initialPoints: _boundaryPoints,
                          isEditable: true,
                          height: 320,
                          onPointsChanged: (points, hectares, dunams) {
                            setState(() {
                              _boundaryPoints = List.from(points);
                              _areaHectares = hectares;
                              _areaDunams = dunams;
                              if (points.isNotEmpty) {
                                _latitudeController.text =
                                    points.first.latitude.toStringAsFixed(6);
                                _longitudeController.text =
                                    points.first.longitude.toStringAsFixed(6);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        // ملخص النقاط والمساحة
                        FalahCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'المساحة المحسوبة',
                                      style: TextStyle(
                                        color: FalahColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_areaHectares.toStringAsFixed(2)} هكتار (${_areaDunams.toStringAsFixed(1)} دونم)',
                                      style: const TextStyle(
                                        color: FalahColors.darkGreen,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _boundaryPoints.length >= 3
                                      ? FalahColors.badgeGreenBg
                                      : FalahColors.badgeAmberBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_boundaryPoints.length} نقاط',
                                  style: TextStyle(
                                    color: _boundaryPoints.length >= 3
                                        ? FalahColors.badgeGreenText
                                        : FalahColors.badgeAmberText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // زر تسجيل بالمشي بالـ GPS (المرحلة الثانية)
                        OutlinedButton.icon(
                          onPressed: _showGpsWalkComingSoon,
                          icon: const Icon(Icons.directions_walk_rounded),
                          label: const Text(
                              'تسجيل بالمشي (GPS) — المرحلة الثانية'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: FalahColors.darkGreen,
                            side: const BorderSide(
                                color: FalahColors.fieldBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // إحداثيات مرجعية اختيارية/تلقائية
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _latitudeController,
                                textDirection: TextDirection.ltr,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'خط العرض (Lat)',
                                  hintText: '32.435000',
                                ),
                                validator: (value) =>
                                    _validateOptionalCoordinate(value, -90, 90),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _longitudeController,
                                textDirection: TextDirection.ltr,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'خط الطول (Lng)',
                                  hintText: '13.633000',
                                ),
                                validator: (value) =>
                                    _validateOptionalCoordinate(
                                        value, -180, 180),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        PrimaryButton(
                          text: 'حفظ الحدود والمساحة في المسودة',
                          onPressed: _saveLocationAndBoundaries,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
