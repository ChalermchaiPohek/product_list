import 'package:flutter/material.dart';
import 'package:product_list/ui/theme/wm_colors.dart';

/// The rounded "search products" pill from the "Warm Market" design.
///
/// Shared by two call sites that look identical but behave differently:
/// * the catalog header, where it is a read-only tappable preview that opens
///   the search screen (pass [onTap] and a hint [child]);
/// * the search screen itself, where it wraps a live `TextField` and a trailing
///   clear button (pass the field as [child], the clear button as [trailing],
///   and `verticalPadding: 0` since the field supplies its own).
class WmSearchPill extends StatelessWidget {
  const WmSearchPill({
    super.key,
    required this.child,
    this.onTap,
    this.trailing,
    this.iconColor = WmColors.faint,
    this.iconSize = 20,
    this.verticalPadding = 13,
  });

  final Widget child;

  /// When set, the whole pill becomes tappable (the read-only catalog variant).
  final VoidCallback? onTap;

  /// Optional slot after the [child], e.g. the search field's clear button.
  final Widget? trailing;

  final Color iconColor;
  final double iconSize;

  /// Vertical padding around the row. The live-field variant passes `0` and
  /// leans on the `TextField`'s own `contentPadding` instead.
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: verticalPadding),
      decoration: BoxDecoration(
        color: WmColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: WmColors.shadowSoft,
            offset: Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: iconSize, color: iconColor),
          const SizedBox(width: 10),
          Expanded(child: child),
          ?trailing,
        ],
      ),
    );

    if (onTap == null) return pill;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: pill,
    );
  }
}
