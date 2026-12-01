import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../screens/notifications/17_notifications_screen.dart';
import '../screens/profile/screen_50_profile_settings_help.dart';
import '../services/app_state.dart';
import 'app_logo.dart';
import 'falah_dropdown_menu.dart';
import 'falah_ui.dart';

enum FalahAppBarStyle { gradient, cream, darkGreen }

class FalahAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? customActions;
  final bool showDropdownMenu;
  final bool showLogo;
  final FalahAppBarStyle style;

  const FalahAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.customActions,
    this.showDropdownMenu = true,
  })  : style = FalahAppBarStyle.gradient,
        showLogo = false;

  const FalahAppBar.cream({
    super.key,
    this.title = 'فلاح',
    this.subtitle = 'الرئيسية',
    this.customActions,
    this.showLogo = true,
  })  : showDropdownMenu = false,
        style = FalahAppBarStyle.cream;

  const FalahAppBar.darkGreen({
    super.key,
    required this.title,
    this.subtitle,
    this.customActions,
    this.showLogo = true,
  })  : showDropdownMenu = false,
        style = FalahAppBarStyle.darkGreen;

  @override
  Size get preferredSize =>
      Size.fromHeight(style == FalahAppBarStyle.gradient ? kToolbarHeight + 24 : 68);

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
    if (style != FalahAppBarStyle.gradient) {
      return _buildStyledAppBar(
        context,
        appState,
        isDark: style == FalahAppBarStyle.darkGreen,
      );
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

  Widget _buildStyledAppBar(
    BuildContext context,
    AppState appState, {
    required bool isDark,
  }) {
    final bgColor = isDark ? AppColors.forestDark : FalahColors.cream;
    final titleColor = isDark ? Colors.white : FalahColors.darkGreen;
    final subtitleColor =
        isDark ? Colors.white.withValues(alpha: 0.85) : FalahColors.textMuted;
    final bellBg =
        isDark ? Colors.white.withValues(alpha: 0.14) : FalahColors.blobLighter;
    final bellIconColor = isDark ? Colors.white : FalahColors.darkGreen;
    final avatarBg =
        isDark ? Colors.white.withValues(alpha: 0.18) : FalahColors.darkGreen;
    final avatarBorder =
        isDark ? Colors.white.withValues(alpha: 0.45) : FalahColors.blobLight;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final unreadCount =
            appState.notifications.where((n) => !n.isRead).length;
        final initials = appState.currentUser.avatarInitials;

        return AppBar(
          backgroundColor: bgColor,
          foregroundColor: titleColor,
          iconTheme: IconThemeData(color: titleColor),
          systemOverlayStyle:
              isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: isDark,
          toolbarHeight: 68,
          titleSpacing: 16,
          title: Row(
            children: [
              if (showLogo) ...[
                if (isDark)
                  Container(
                    width: 38,
                    height: 38,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: FalahColors.cream,
                      shape: BoxShape.circle,
                    ),
                    child: const AppLogo(size: 28),
                  )
                else
                  const AppLogo(size: 38),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: bellBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: bellIconColor,
                        size: 22,
                      ),
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 7,
                      right: 8,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: FalahColors.errorSoft,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? bgColor : Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Center(
              child: InkWell(
                onTap: () {
                  final shell = FalahShellScope.maybeOf(context);
                  if (shell != null) {
                    shell.onSelectTab(3);
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Screen50ProfileSettingsHelp(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: avatarBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: avatarBorder, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: initials.trim().isNotEmpty && initials.trim() != '؟'
                      ? Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : const Icon(
                          Icons.person_outline_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
        );
      },
    );
  }
}
