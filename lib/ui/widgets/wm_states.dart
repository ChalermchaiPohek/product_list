import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/ui/theme/wm_colors.dart';

/// The app's coral loading spinner, used wherever a fetch is in flight.
class WmSpinner extends StatelessWidget {
  const WmSpinner({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(
        strokeWidth: 3,
        color: WmColors.coral,
      ),
    );
  }
}

/// Coral "Try again" call-to-action shared by every error state.
///
/// [dense] renders the lighter, shadow-less variant used inline (e.g. search);
/// the default is the prominent button with a refresh icon and drop shadow.
class WmRetryButton extends StatelessWidget {
  const WmRetryButton({
    super.key,
    required this.onTap,
    this.label = 'Try again',
    this.dense = false,
  });

  final VoidCallback onTap;
  final String label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 26, vertical: 12)
            : const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
        decoration: BoxDecoration(
          color: WmColors.coral,
          borderRadius: BorderRadius.circular(dense ? 14 : 16),
          boxShadow: dense
              ? null
              : const [
                  BoxShadow(
                    color: Color.fromRGBO(236, 94, 61, 0.3),
                    offset: Offset(0, 8),
                    blurRadius: 20,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!dense) ...[
              const Icon(Icons.refresh, size: 18, color: Colors.white),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: dense ? 14 : 15,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered error state: an icon, a title, an optional message and a retry
/// button. [dense] gives the lighter treatment (plain icon + smaller type)
/// used on the search screen; the default shows the coral illustration badge.
class WmErrorState extends StatelessWidget {
  const WmErrorState({
    super.key,
    required this.title,
    required this.onRetry,
    this.message,
    this.icon = Icons.warning_amber_rounded,
    this.dense = false,
    this.bottomPadding = 90,
  });

  final String title;
  final VoidCallback onRetry;
  final String? message;
  final IconData icon;
  final bool dense;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(36, 20, 36, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dense)
              Icon(icon, size: 46, color: WmColors.coral)
            else
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: WmColors.coralWash,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 46, color: WmColors.coral),
              ),
            SizedBox(height: dense ? 16 : 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: dense
                  ? GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: WmColors.ink,
                    )
                  : GoogleFonts.bricolageGrotesque(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: WmColors.ink,
                    ),
            ),
            if (message != null) ...[
              SizedBox(height: dense ? 6 : 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.55,
                  color: WmColors.muted,
                ),
              ),
            ],
            SizedBox(height: dense ? 18 : 22),
            WmRetryButton(onTap: onRetry, dense: dense),
          ],
        ),
      ),
    );
  }
}

/// Centered empty state: a rounded icon badge, a title, an optional message and
/// an optional [footer] slot (e.g. category shortcut chips).
class WmEmptyState extends StatelessWidget {
  const WmEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.search_off,
    this.footer,
    this.bottomPadding = 90,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? footer;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(36, 20, 36, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 132,
              height: 132,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WmColors.thumb,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Icon(icon, size: 58, color: WmColors.emptyIcon),
            ),
            const SizedBox(height: 26),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.55,
                  color: WmColors.muted,
                ),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: 20),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
