import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/ui/theme/wm_colors.dart';

/// A single scannable product row — thumbnail, category, title, rating and
/// price — shared by the catalog list and search results.
class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.product,
    required this.onTap,
    this.showDiscount = true,
  });

  final Product product;
  final VoidCallback onTap;

  /// The catalog list shows a discount badge; search results omit it.
  final bool showDiscount;

  @override
  Widget build(BuildContext context) {
    final reviewCount = product.reviews?.length ?? 0;
    final discount = product.discountPercentage ?? 0;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: WmColors.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(43, 38, 34, 0.06),
              offset: Offset(0, 5),
              blurRadius: 18,
            ),
          ],
        ),
        child: Row(
          children: [
            ProductThumbnail(url: product.thumbnail),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    (product.category ?? '').toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                      height: 1,
                      letterSpacing: 0.7,
                      color: WmColors.coral,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.25,
                      color: WmColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text('★',
                          style: TextStyle(color: WmColors.star, fontSize: 12)),
                      const SizedBox(width: 5),
                      Text(
                        (product.rating ?? 0).toStringAsFixed(1),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: WmColors.ink,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '· $reviewCount ${reviewCount == 1 ? 'review' : 'reviews'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            color: WmColors.faint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${(product.price ?? 0).toStringAsFixed(2)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: WmColors.ink,
                  ),
                ),
                if (showDiscount && discount > 0) ...[
                  const SizedBox(height: 3),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: WmColors.discountBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '-${discount.round()}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        color: WmColors.discountText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The rounded, padded product thumbnail with a graceful fallback.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({super.key, required this.url, this.size = 76});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: WmColors.thumb,
        borderRadius: BorderRadius.circular(16),
      ),
      child: url == null || url!.isEmpty
          ? const Icon(Icons.image_outlined, color: WmColors.faint)
          : CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.contain,
              placeholder: (_, _) => const SizedBox.shrink(),
              errorWidget: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined, color: WmColors.faint),
            ),
    );
  }
}
