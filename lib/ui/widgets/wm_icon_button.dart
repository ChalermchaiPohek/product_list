import 'package:flutter/material.dart';
import 'package:product_list/ui/theme/wm_colors.dart';

/// The 40×40 rounded-square icon button from the "Warm Market" design.
///
/// Two variants share this chrome: the search screen's back button (a white
/// card with a [shadow], sitting on the cream background) and the detail hero's
/// back button (a translucent [background] over the product image, no shadow).
class WmIconButton extends StatelessWidget {
  const WmIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.background = WmColors.card,
    this.iconColor = WmColors.ink,
    this.iconSize = 18,
    this.shadow,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color background;
  final Color iconColor;
  final double iconSize;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: shadow,
        ),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
  }
}
