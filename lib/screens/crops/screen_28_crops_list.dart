import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_models.dart';
import '../../services/app_state.dart';
import '../../widgets/falah_app_bar.dart';
import '../../widgets/falah_ui.dart';

class Screen28CropsList extends StatelessWidget {
  final LandRecord? landRecord;

  const Screen28CropsList({super.key, this.landRecord});

  @override
  Widget build(BuildContext context) {
    final appState = AppState();
    final selectedLandId = landRecord?.id;
    final bottomPadding = 110.0 + MediaQuery.paddingOf(context).bottom;

    return AnimatedBuilder(
      animation: appState,
      builder: (context, child) {
        final records = appState.lands.where((land) {
          return selectedLandId == null || land.id == selectedLandId;
        }).toList();

        return Scaffold(
          backgroundColor: FalahColors.cream,
          appBar: const FalahAppBar.darkGreen(
            title: 'المحاصيل',
            subtitle: 'المحاصيل المسجلة',
            showLogo: true,
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: records.isEmpty
                ? Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding),
                    child: const Center(
                      child: Text(
                        'لا توجد سجلات أراضٍ لعرض محاصيلها.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      return _buildLandCard(records[index]);
                    },
                  ),
          ),
        );
      },
    );
  }

  Widget _buildLandCard(LandRecord land) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              land.landName,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.forestDarkest,
              ),
            ),
            const SizedBox(height: 6),
            Text('${land.recordNumber} • ${land.municipality}'),
            const SizedBox(height: 6),
            Text(
              'عدد المحاصيل: ${land.crops.length}  •  إجمالي الأشجار: ${land.totalTreesCount} شجرة',
            ),
            const Divider(height: 24),
            if (land.crops.isEmpty)
              const Text('لا توجد محاصيل مسجلة لهذه الأرض.')
            else
              ...land.crops.map(_buildCropTile),
          ],
        ),
      ),
    );
  }

  Widget _buildCropTile(CropItem crop) {
    final notes = crop.notes?.trim() ?? '';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.grass_rounded, color: AppColors.forestPrimary),
      title: Text(
        crop.cropType,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('الموسم: ${crop.season}'),
          Text(
            'المساحة المزروعة: '
            '${crop.cultivatedAreaHectares} هكتار',
          ),
          if (crop.treesCount > 0)
            Text('عدد الأشجار: ${crop.treesCount} شجرة'),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('ملاحظات: $notes'),
          ],
        ],
      ),
    );
  }
}
