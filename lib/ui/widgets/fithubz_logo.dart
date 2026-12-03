import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';

/// The FitHubz logo: a gradient bolt icon, optionally with the name.
class FitHubzLogo extends StatelessWidget {
  const FitHubzLogo({super.key, this.showText = true});

  final bool showText;

  @override
  Widget build(BuildContext context) {
    final icon = ShaderMask(
      shaderCallback: (bounds) => AppColors.accentGradient.createShader(bounds),
      child: const Icon(Icons.bolt, size: 30, color: Colors.white),
    );

    if (!showText) return icon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 4),
        const Text(
          'FitHubz',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
