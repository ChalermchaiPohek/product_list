import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/product_list_screen_bloc.dart';
import 'package:product_list/models/category.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/routes/app_routes.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/theme/wm_colors.dart';
import 'package:product_list/ui/widgets/product_row.dart';
import 'package:provider/provider.dart';

/// Product catalog list screen — the app's home, built from the
/// "Warm Market · Product Catalog" design and wired to DummyJSON.
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) =>
          ProductListScreenBloc(context.read<ProductServices>()),
      dispose: (context, bloc) => bloc.dispose(),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final ScrollController _scrollController = ScrollController();

  final List<Product> _products = [];
  List<Category> _categories = [];

  /// `null` means the "All" chip — browse the whole catalog with paging.
  String? _selectedCategorySlug;

  int _total = 0;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  Object? _error;

  ProductListScreenBloc get _bloc => context.read<ProductListScreenBloc>();

  bool get _isFiltering => _selectedCategorySlug != null;
  bool get _hasMore => !_isFiltering && _products.length < _total;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadCategories();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoadingMore || _isInitialLoading) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      _loadMore();
    }
  }

  /// Best-effort — the chips are decorative enough that a failure here should
  /// not block the catalog.
  Future<void> _loadCategories() async {
    try {
      final categories = await _bloc.getCategories();
      if (!mounted) return;
      setState(() => _categories = categories);
    } catch (_) {
      // Leave the chip row with just "All".
    }
  }

  Future<ProductList> _fetchPage({required int skip}) {
    final slug = _selectedCategorySlug;
    if (slug != null) return _bloc.getProductsByCategory(slug);
    return _bloc.getProducts(skip: skip);
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _isInitialLoading = true;
      _error = null;
    });
    try {
      final page = await _fetchPage(skip: 0);
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(page.products ?? []);
        _total = page.total ?? _products.length;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    try {
      final page = await _bloc.getProducts(skip: _products.length);
      if (!mounted) return;
      setState(() {
        _products.addAll(page.products ?? []);
        _total = page.total ?? _total;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Stop the footer spinner; the user can scroll to retry.
      setState(() => _isLoadingMore = false);
    }
  }

  void _selectCategory(String? slug) {
    if (slug == _selectedCategorySlug) return;
    setState(() => _selectedCategorySlug = slug);
    _loadFirstPage();
  }

  void _openProduct(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.productDetail,
      arguments: product.id,
    );
  }

  void _openSearch() {
    Navigator.of(context).pushNamed(AppRoutes.search);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WmColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(
              onSearchTap: _openSearch,
              categories: _categories,
              selectedSlug: _selectedCategorySlug,
              onCategorySelected: _selectCategory,
              total: _total,
              showMeta: !_isInitialLoading && _error == null,
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) return const _LoadingList();
    if (_error != null) return _ErrorView(onRetry: _loadFirstPage);
    if (_products.isEmpty) return const _EmptyView();

    return RefreshIndicator(
      color: WmColors.coral,
      onRefresh: _loadFirstPage,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        itemCount: _products.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= _products.length) return const _LoadMoreFooter();
          final product = _products[index];
          return ProductRow(
            product: product,
            onTap: () => _openProduct(product),
          );
        },
      ),
    );
  }
}

// ===================== HEADER =====================

class _Header extends StatelessWidget {
  const _Header({
    required this.onSearchTap,
    required this.categories,
    required this.selectedSlug,
    required this.onCategorySelected,
    required this.total,
    required this.showMeta,
  });

  final VoidCallback onSearchTap;
  final List<Category> categories;
  final String? selectedSlug;
  final ValueChanged<String?> onCategorySelected;
  final int total;
  final bool showMeta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good morning',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: WmColors.faint,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Discover',
                      style: GoogleFonts.bricolageGrotesque(
                        fontWeight: FontWeight.w700,
                        fontSize: 30,
                        height: 1,
                        letterSpacing: -0.3,
                        color: WmColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: WmColors.avatar,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  'JD',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: WmColors.avatarText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SearchBar(onTap: onSearchTap),
          const SizedBox(height: 16),
          _CategoryChips(
            categories: categories,
            selectedSlug: selectedSlug,
            onSelected: onCategorySelected,
          ),
          if (showMeta) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$total products',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: WmColors.ink,
                  ),
                ),
                Text(
                  'Sort · Popular',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: WmColors.coral,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: WmColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(43, 38, 34, 0.05),
              offset: Offset(0, 4),
              blurRadius: 14,
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: WmColors.faint),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Search products',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: WmColors.faint,
                ),
              ),
            ),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFBEDE6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.tune, size: 16, color: WmColors.coral),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selectedSlug,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selectedSlug;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _Chip(
              label: 'All',
              selected: selectedSlug == null,
              onTap: () => onSelected(null),
            );
          }
          final category = categories[index - 1];
          return _Chip(
            label: category.name ?? category.slug ?? '',
            selected: selectedSlug == category.slug,
            onTap: () => onSelected(category.slug),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? WmColors.ink : WmColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 13,
            color: selected ? WmColors.cream : const Color(0xFF6E655D),
          ),
        ),
      ),
    );
  }
}

// ===================== LOAD-MORE FOOTER =====================

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 3, color: WmColors.coral),
          ),
          const SizedBox(width: 10),
          Text(
            'Loading more products…',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: WmColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== LOADING STATE (skeletons) =====================

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const _SkeletonRow(),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: WmColors.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const _Shimmer(width: 76, height: 76, radius: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _Shimmer(width: 60, height: 9, radius: 5),
                SizedBox(height: 9),
                _Shimmer(width: double.infinity, height: 12, radius: 6),
                SizedBox(height: 9),
                _Shimmer(width: 90, height: 10, radius: 5),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const _Shimmer(width: 52, height: 16, radius: 6),
        ],
      ),
    );
  }
}

/// A shimmering placeholder block, matching the design's `wm-shimmer` sweep.
class _Shimmer extends StatefulWidget {
  const _Shimmer({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) {
                final dx = (_controller.value * 2 - 1) * bounds.width * 1.5;
                return LinearGradient(
                  colors: const [
                    WmColors.skeletonBase,
                    WmColors.skeletonHi,
                    WmColors.skeletonBase,
                  ],
                  stops: const [0.25, 0.5, 0.75],
                  transform: _SlideGradient(dx),
                ).createShader(bounds);
              },
              child: const ColoredBox(color: WmColors.skeletonBase),
            );
          },
        ),
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.dx);

  final double dx;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(dx, 0, 0);
  }
}

// ===================== ERROR STATE =====================

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 90),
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
              "Couldn't load products",
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Something went wrong reaching the store. Check your connection '
              'and try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.55,
                color: WmColors.muted,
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
                  boxShadow: const [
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

// ===================== EMPTY STATE =====================

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 90),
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
              child: const Icon(Icons.search_off, size: 58, color: Color(0xFFC6B7A8)),
            ),
            const SizedBox(height: 26),
            Text(
              'No products here',
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'There are no products in this category yet. Try another one.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.55,
                color: WmColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
