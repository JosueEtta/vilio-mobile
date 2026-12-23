import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// App bar with a consistent title and optional controls.
class VilioAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VilioAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.centerTitle = false,
  });

  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    leading: leading,
    actions: actions,
    centerTitle: centerTitle,
  );
}

/// Back navigation control with a descriptive tooltip.
class VilioBackButton extends StatelessWidget {
  const VilioBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Go back',
    icon: const Icon(Icons.arrow_back),
    onPressed: onPressed ?? () => Navigator.maybePop(context),
    constraints: const BoxConstraints.tightFor(
      width: VilioSizes.touchTarget,
      height: VilioSizes.touchTarget,
    ),
  );
}

/// Bottom navigation using caller-provided destinations.
class VilioBottomNavigation extends StatelessWidget {
  const VilioBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: currentIndex,
    onDestinationSelected: onDestinationSelected,
    destinations: destinations,
    height: VilioSizes.navigationHeight,
    backgroundColor: VilioColors.surface,
    indicatorColor: VilioColors.primarySoft,
  );
}

/// Tab bar styled with Vilio typography and colours.
class VilioTabBar extends StatelessWidget {
  const VilioTabBar({
    super.key,
    required this.tabs,
    required this.controller,
    this.isScrollable = false,
  });

  final List<Widget> tabs;
  final TabController controller;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) => TabBar(
    controller: controller,
    tabs: tabs,
    isScrollable: isScrollable,
    labelColor: VilioColors.primary,
    unselectedLabelColor: VilioColors.textMuted,
    indicatorColor: VilioColors.primary,
    labelStyle: VilioTypography.textTheme.labelLarge,
    unselectedLabelStyle: VilioTypography.textTheme.labelMedium,
  );
}
