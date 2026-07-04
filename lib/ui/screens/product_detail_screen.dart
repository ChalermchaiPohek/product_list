import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/product_detail_screen_bloc.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/theme/wm_colors.dart';
import 'package:provider/provider.dart';

/// Product detail screen, built from the "Warm Market" design and wired to
/// DummyJSON's `/products/{id}`. The product id arrives as the route argument.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)?.settings.arguments;
    return Provider(
      create: (context) =>
          ProductDetailScreenBloc(context.read<ProductServices>()),
      dispose: (context, bloc) => bloc.dispose(),
      child: _DetailView(productId: productId is int ? productId : null),
    );
  }
}

class _DetailView extends StatefulWidget {
  const _DetailView({required this.productId});

  final int? productId;

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  Product? _product;
  bool _isLoading = true;
  Object? _error;

  ProductDetailScreenBloc get _bloc => context.read<ProductDetailScreenBloc>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.productId;
    if (id == null) {
      setState(() {
        _error = 'Missing product id';
        _isLoading = false;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final product = await _bloc.getProduct(id);
      if (!mounted) return;
      setState(() {
        _product = product;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WmColors.cream,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SafeArea(
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child:
                CircularProgressIndicator(strokeWidth: 3, color: WmColors.coral),
          ),
        ),
      );
    }
    if (_error != null || _product == null) {
      return SafeArea(child: _DetailError(onRetry: _load));
    }
    return _DetailContent(product: _product!);
  }
}

// ===================== CONTENT =====================

class _DetailContent extends StatefulWidget {
  const _DetailContent({required this.product});

  final Product product;

  @override
  State<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends State<_DetailContent> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> get _images {
    final images = widget.product.images ?? [];
    if (images.isNotEmpty) return images;
    final thumb = widget.product.thumbnail;
    return thumb == null || thumb.isEmpty ? const [] : [thumb];
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = _images;
    final discount = product.discountPercentage ?? 0;
    final price = product.price ?? 0;
    final original = discount > 0 ? price / (1 - discount / 100) : null;
    final reviewCount = product.reviews?.length ?? 0;
    final inStock = (product.stock ?? 0) > 0;
    final availability = product.availabilityStatus ??
        (inStock ? 'In stock' : 'Out of stock');

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(
                  images: images,
                  page: _page,
                  controller: _pageController,
                  onPageChanged: (p) => setState(() => _page = p),
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: WmColors.cream,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _titleRow(product, price, original),
                        const SizedBox(height: 12),
                        _ratingRow(product, reviewCount, availability, inStock),
                        if ((product.description ?? '').isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            product.description!,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.6,
                              color: WmColors.body,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _specCards(product),
                        ..._reviews(product),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _AddToCartBar(
          onAdd: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: WmColors.ink,
                content: Text('Added ${product.title ?? 'item'} to cart'),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _titleRow(Product product, double price, double? original) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (product.category ?? '').toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  height: 1,
                  letterSpacing: 0.8,
                  color: WmColors.coral,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                product.title ?? '',
                style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w700,
                  fontSize: 25,
                  height: 1.1,
                  color: WmColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${_money(price)}',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            if (original != null)
              Text(
                '\$${_money(original)}',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: WmColors.faint,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _ratingRow(
      Product product, int reviewCount, String availability, bool inStock) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3EE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('★', style: TextStyle(color: WmColors.star, fontSize: 13)),
              const SizedBox(width: 5),
              Text(
                (product.rating ?? 0).toStringAsFixed(1),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: WmColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$reviewCount reviews',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: WmColors.muted,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: inStock ? WmColors.discountBg : const Color(0xFFFBEDE6),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            availability,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: inStock ? WmColors.discountText : WmColors.coral,
            ),
          ),
        ),
      ],
    );
  }

  Widget _specCards(Product product) {
    return Row(
      children: [
        _SpecCard(label: 'Brand', value: product.brand ?? '—'),
        const SizedBox(width: 10),
        _SpecCard(
          label: 'Warranty',
          value: _short(product.warrantyInformation) ?? '—',
        ),
        const SizedBox(width: 10),
        _SpecCard(
          label: 'Ships',
          value: _short(product.shippingInformation) ?? '—',
        ),
      ],
    );
  }

  List<Widget> _reviews(Product product) {
    final reviews = product.reviews ?? [];
    if (reviews.isEmpty) return const [];

    return [
      const SizedBox(height: 20),
      Text(
        'Reviews (${reviews.length})',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: WmColors.ink,
        ),
      ),
      const SizedBox(height: 8),
      for (final review in reviews)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ReviewCard(review: review),
        ),
    ];
  }
}

/// A single real review pulled from the product's `reviews` data.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final name = review.reviewerName ?? 'Anonymous';
    final int stars = (review.rating ?? 0).clamp(0, 5).toInt();
    final date = _formatDate(review.date);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: WmColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(43, 38, 34, 0.05),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: WmColors.avatar,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initials(name),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: WmColors.avatarText,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: WmColors.ink,
                      ),
                    ),
                    if (date != null)
                      Text(
                        date,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                          color: WmColors.faint,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '★' * stars,
                style: const TextStyle(
                  color: WmColors.star,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          if ((review.comment ?? '').isNotEmpty) ...[
            const SizedBox(height: 9),
            Text(
              '“${review.comment}”',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                height: 1.55,
                color: WmColors.body,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ===================== HERO / GALLERY =====================

class _Hero extends StatelessWidget {
  const _Hero({
    required this.images,
    required this.page,
    required this.controller,
    required this.onPageChanged,
    required this.onBack,
  });

  final List<String> images;
  final int page;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      color: WmColors.hero,
      padding: EdgeInsets.fromLTRB(20, topInset + 8, 20, 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _RoundButton(icon: Icons.arrow_back_ios_new, onTap: onBack),
              Row(
                children: [
                  _RoundButton(icon: Icons.favorite_border, onTap: () {}),
                  const SizedBox(width: 10),
                  _RoundButton(icon: Icons.more_horiz, onTap: () {}),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 240,
            child: images.isEmpty
                ? const Center(
                    child: Icon(Icons.image_outlined,
                        size: 64, color: WmColors.faint),
                  )
                : PageView.builder(
                    controller: controller,
                    onPageChanged: onPageChanged,
                    itemCount: images.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => const Icon(
                            Icons.broken_image_outlined, color: WmColors.faint),
                      ),
                    ),
                  ),
          ),
          if (images.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == page ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == page ? WmColors.coral : const Color(0xFFD8CABB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: WmColors.ink),
      ),
    );
  }
}

// ===================== SPEC CARD =====================

class _SpecCard extends StatelessWidget {
  const _SpecCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: WmColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(43, 38, 34, 0.05),
              offset: Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: WmColors.faint,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: WmColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== ADD TO CART BAR =====================

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + (bottomInset > 0 ? bottomInset : 16)),
      decoration: const BoxDecoration(
        color: WmColors.cream,
        border: Border(
          top: BorderSide(color: Color.fromRGBO(43, 38, 34, 0.06)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: WmColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WmColors.hairline, width: 1.5),
            ),
            child: const Icon(Icons.favorite_border, size: 22, color: WmColors.coral),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: WmColors.coral,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(236, 94, 61, 0.32),
                      offset: Offset(0, 8),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined,
                        size: 20, color: Colors.white),
                    const SizedBox(width: 9),
                    Text(
                      'Add to cart',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== ERROR =====================

class _DetailError extends StatelessWidget {
  const _DetailError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFFBEDE6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  size: 46, color: WmColors.coral),
            ),
            const SizedBox(height: 24),
            Text(
              "Couldn't load this product",
              textAlign: TextAlign.center,
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                decoration: BoxDecoration(
                  color: WmColors.coral,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh, size: 18, color: Colors.white),
                    const SizedBox(width: 9),
                    Text(
                      'Try again',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== HELPERS =====================

/// Formats a price with thousands separators, two decimals, no intl dep.
String _money(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '$buffer.${parts[1]}';
}

/// First line / clause of a longer info string, for compact spec cards.
String? _short(String? value) {
  if (value == null || value.isEmpty) return null;
  return value.split(RegExp(r'[.,\n]')).first.trim();
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Compact review date, e.g. "5 Jul 2026" — no intl dependency.
String? _formatDate(DateTime? date) {
  if (date == null) return null;
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}
