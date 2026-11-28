import 'package:flutter/material.dart';

import '../app/theme/arcade_colors.dart';

/// Neon-bordered arcade card container with adaptive light/dark theming.
class ArcadeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;

  const ArcadeCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveBorderColor =
        borderColor ??
        (isDark ? ArcadeColors.darkBorder : ArcadeColors.lightBorder);

    return Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? ArcadeColors.darkCard : ArcadeColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: effectiveBorderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(80)
                : Colors.black.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}
