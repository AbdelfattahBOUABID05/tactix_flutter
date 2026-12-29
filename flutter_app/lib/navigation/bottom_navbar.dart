import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/l10n/app_localizations.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: <NavigationDestination>[
        NavigationDestination(
          icon: const Icon(Icons.dashboard_outlined),
          label: AppConstants.mainSections[0].tr(context),
        ),
        NavigationDestination(
          icon: const Icon(Icons.sports_soccer_outlined),
          label: AppConstants.mainSections[1].tr(context),
        ),
        NavigationDestination(
          icon: const Icon(Icons.groups_2_outlined),
          label: AppConstants.mainSections[2].tr(context),
        ),
        NavigationDestination(
          icon: const Icon(Icons.fitness_center_outlined),
          label: AppConstants.mainSections[3].tr(context),
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          label: AppConstants.mainSections[4].tr(context),
        ),
      ],
    );
  }
}
