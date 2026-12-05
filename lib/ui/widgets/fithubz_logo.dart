import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';

/// The FitHubz logo: a teal dumbbell and the name with a teal "z".
class FitHubzLogo extends StatelessWidget {
  const FitHubzLogo({super.key, this.showText = true});

  final bool showText;

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.fitness_center, size: 28, color: AppColors.accentBright);
    if (!showText) return icon;

    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(width: 8),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
            children: [
              TextSpan(text: 'FitHub'),
              TextSpan(text: 'z', style: TextStyle(color: AppColors.accentBright)),
            ],
          ),
        ),
      ],
    );
  }
}
