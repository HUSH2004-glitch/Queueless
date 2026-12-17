import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_bottom_nav.dart';

class CustomerShell extends StatelessWidget {
  const CustomerShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  int get _selectedIndex {
    if (location == ticketsPath || location.startsWith('$ticketsPath/')) {
      return 1;
    }
    if (location == profilePath) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          NeuSpacing.s16,
          NeuSpacing.s8,
          NeuSpacing.s16,
          NeuSpacing.s12,
        ),
        child: NeuBottomNav(
          selectedIndex: _selectedIndex,
          onTap: (index) {
            switch (index) {
              case 0:
                context.go(discoverPath);
              case 1:
                context.go(ticketsPath);
              case 2:
                context.go(profilePath);
            }
          },
          items: [
            NeuBottomNavItem(
              label: strings.discoverTab,
              icon: Icons.explore_outlined,
              activeIcon: Icons.explore,
            ),
            NeuBottomNavItem(
              label: strings.ticketsTab,
              icon: Icons.confirmation_number_outlined,
              activeIcon: Icons.confirmation_number,
            ),
            NeuBottomNavItem(
              label: strings.profileTab,
              icon: Icons.person_outline,
              activeIcon: Icons.person,
            ),
          ],
        ),
      ),
    );
  }
}
