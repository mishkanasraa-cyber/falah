import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/falah_ui.dart';
import 'crops/screen_28_crops_list.dart';
import 'home/14_farmer_home_screen.dart';
import 'lands/18_my_lands_screen.dart';
import 'profile/screen_50_profile_settings_help.dart';

class MainShellScreen extends StatefulWidget {
  final int? initialIndex;

  const MainShellScreen({super.key, this.initialIndex});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final AppState _appState = AppState();

  static const List<Widget> _screens = [
    Screen14FarmerHome(),
    Screen18MyLands(),
    Screen28CropsList(),
    Screen50ProfileSettingsHelp(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != null) {
      _appState.setTabIndex(widget.initialIndex!.clamp(0, _screens.length - 1));
    }
    _appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _selectTab(int index) {
    final safeIndex = index.clamp(0, _screens.length - 1);
    if (_appState.currentTabIndex != safeIndex) {
      _appState.setTabIndex(safeIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _appState.currentTabIndex.clamp(0, _screens.length - 1);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: FalahColors.cream,
        body: FalahShellScope(
          onSelectTab: _selectTab,
          child: Stack(
            children: [
              IndexedStack(
                index: currentIndex,
                children: _screens,
              ),
              _buildFloatingBottomNav(currentIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingBottomNav(int currentIndex) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: SafeArea(
        top: false,
        child: Material(
          type: MaterialType.transparency,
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
                  isActive: currentIndex == 0,
                  onTap: () => _selectTab(0),
                ),
                _BottomNavItem(
                  label: 'أراضي',
                  icon: Icons.map_outlined,
                  isActive: currentIndex == 1,
                  onTap: () => _selectTab(1),
                ),
                _BottomNavItem(
                  label: 'المحاصيل',
                  icon: Icons.eco_outlined,
                  isActive: currentIndex == 2,
                  onTap: () => _selectTab(2),
                ),
                _BottomNavItem(
                  label: 'حسابي',
                  icon: Icons.person_outline_rounded,
                  isActive: currentIndex == 3,
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
