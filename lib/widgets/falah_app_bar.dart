import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../screens/notifications/17_notifications_screen.dart';
import '../screens/profile/screen_50_profile_settings_help.dart';
import '../services/app_state.dart';
import 'app_logo.dart';
import 'falah_dropdown_menu.dart';
import 'falah_ui.dart';

class FalahAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? customActions;
  final bool showDropdownMenu;
  final bool isCreamHeader;

  const FalahAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.customActions,
    this.showDropdownMenu = true,
  }) : isCreamHeader = false;

  const FalahAppBar.cream({
    super.key,
    this.title = 'فلاح',
    this.subtitle = 'الرئيسية',
    this.customActions,
  })  : showDropdownMenu = false,
        isCreamHeader = true;

  @override
  Size get preferredSize => Size.fromHeight(isCreamHeader ? 68 : kToolbarHeight + 24);

  void _openDropdownMenu(BuildContext context, GlobalKey buttonKey) {
    final renderBox = buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final screenSize = MediaQuery.of(context).size;

    // Calculate anchor rectangle for the popup menu
    final position = RelativeRect.fromLTRB(
      offset.dx,
      offset.dy + size.height + 4,
      screenSize.width - (offset.dx + size.width),
      screenSize.height - (offset.dy + size.height),
    );

    FalahDropdownMenu.show(context, position);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState();
    if (isCreamHeader) {
      return _buildCreamAppBar(context, appState);
    }
    final GlobalKey menuButtonKey = GlobalKey();

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.forestHeroGradient,

      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // Top-right anchored dropdown menu button (In RTL, this is at the start = Right)
              if (showDropdownMenu)
                InkWell(
                  key: menuButtonKey,
                  onTap: () => _openDropdownMenu(context, menuButtonKey),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.limeBright,
                          child: Text(
                            appState.currentUser.avatarInitials,
                            style: const TextStyle(
                              color: AppColors.forestDarkest,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(width: 12),

              // Title & Tagline / Subtitle
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.limeLight.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),

              // Custom actions (e.g. notifications pill or filter)
              ...?customActions,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreamAppBar(BuildContext context, AppState appState) {
    final unreadCount = appState.notifications.where((n) => !n.isRead).length;
    final initials = appState.currentUser.avatarInitials;

    return AppBar(
      backgroundColor: FalahColors.cream,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 68,
      titleSpacing: 16,
      title: Row(
        children: [
          const AppLogo(size: 38),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: FalahColors.darkGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: FalahColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        ...?customActions,
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Screen17Notifications(),
                  ),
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
        ),
        const SizedBox(width: 10),
        Center(
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const Screen50ProfileSettingsHelp(),
              ),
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
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}
