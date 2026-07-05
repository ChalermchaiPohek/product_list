import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/product_list_screen_bloc.dart';
import 'package:product_list/models/category.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/routes/app_routes.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/theme/wm_colors.dart';
import 'package:product_list/ui/widgets/product_row.dart';
import 'package:product_list/ui/widgets/wm_search_pill.dart';
import 'package:product_list/ui/widgets/wm_states.dart';
import 'package:provider/provider.dart';

/// Product catalog list screen — the app's home, built from the
/// "Warm Market · Product Catalog" design and wired to DummyJSON.
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) =>
          ProductListScreenBloc(Provider.of<ProductServices>(context, listen: false)),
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

  ProductListScreenBloc get _bloc => Provider.of<ProductListScreenBloc>(context, listen: false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _bloc.start();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      // The bloc self-guards on paging state, so calling freely is safe.
      _bloc.loadMore();
    }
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
        child: StreamBuilder<ProductListState>(
          stream: _bloc.state,
          builder: (context, snapshot) {
            final state = snapshot.data ?? _initialState;
            return Column(
              children: [
                _Header(
                  onSearchTap: _openSearch,
                  categories: state.categories,
                  selectedSlug: state.selectedSlug,
                  onCategorySelected: _bloc.selectCategory,
                  total: state.total,
                  showMeta: !state.isInitialLoading && state.error == null,
                ),
                Expanded(child: _buildBody(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Placeholder used for the first frame, before the [ProductListState] stream
  /// delivers its seeded snapshot.
  static const ProductListState _initialState = (
    products: <Product>[],
    categories: <Category>[],
    selectedSlug: null,
    total: 0,
    isInitialLoading: true,
    isLoadingMore: false,
    error: null,
    hasMore: false,
  );

  Widget _buildBody(ProductListState state) {
    if (state.isInitialLoading) return const _LoadingList();
    if (state.error != null) {
      return WmErrorState(
        title: "Couldn't load products",
        message: 'Something went wrong reaching the store. Check your '
            'connection and try again.',
        onRetry: _bloc.loadFirstPage,
      );
    }
    if (state.products.isEmpty) {
      return const WmEmptyState(
        title: 'No products here',
        message: 'There are no products in this category yet. Try another one.',
      );
    }

    final products = state.products;
    return RefreshIndicator(
      color: WmColors.coral,
      onRefresh: _bloc.loadFirstPage,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        itemCount: products.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= products.length) return const _LoadMoreFooter();
          final product = products[index];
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
            Text(
              '$total products',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: WmColors.ink,
              ),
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
    return WmSearchPill(
      onTap: onTap,
      child: Text(
        'Search products',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: WmColors.faint,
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
            color: selected ? WmColors.cream : WmColors.body,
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
          const WmSpinner(size: 22),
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

