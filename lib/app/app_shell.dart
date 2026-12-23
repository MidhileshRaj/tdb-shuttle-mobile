import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';

/// One tab of the bottom navigation bar.
final class AppTab {
  const AppTab({
    required this.key,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final Key key;

  /// The tab's name in the current language.
  final String Function(AppLocalizations l10n) label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The app's main menu: a bottom navigation bar over one navigator per tab.
///
/// Each tab keeps its own screen and scroll position (indexed stack). Back
/// on another tab returns to the first tab, as Android users expect; on the
/// first tab, back is left to the trip search (earlier selections), then
/// leaves the app.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<AppTab> tabs;

  @override
  Widget build(BuildContext context) {
    final index = shell.currentIndex;
    final l10n = context.l10n;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          // Tapping the open tab again returns it to its first screen.
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == index),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                key: tab.key,
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: tab.label(l10n),
              ),
          ],
        ),
      ),
    );
  }
}
