import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// Trigger for the side navigation drawer (SEVA polish sprint).
/// Replaces the old white PopupMenu with a slide-in drawer.
class ThreeDotMenu extends StatelessWidget {
  const ThreeDotMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.more_vert, color: AppColors.primaryNavy),
      tooltip: 'Open navigation',
      onPressed: () {
        HapticFeedback.selectionClick();
        Scaffold.of(context).openDrawer(); // opens from LEFT (SEVA UX fix)
      },
    );
  }
}
