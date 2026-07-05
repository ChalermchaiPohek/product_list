import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/search_screen_bloc.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/routes/app_routes.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/theme/wm_colors.dart';
import 'package:product_list/ui/widgets/product_row.dart';
import 'package:product_list/ui/widgets/wm_icon_button.dart';
import 'package:product_list/ui/widgets/wm_search_pill.dart';
import 'package:product_list/ui/widgets/wm_states.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

/// The four search streams recombined into one snapshot for the body builder.
typedef _Snapshot = ({
  String query,
  List<Product> results,
  bool isLoading,
  Object? error,
});

/// Search + results screen, built from the "Warm Market" design and wired to
/// DummyJSON's `/products/search`.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) => SearchScreenBloc(Provider.of<ProductServices>(context, listen: false)),
      dispose: (context, bloc) => bloc.dispose(),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  SearchScreenBloc get _bloc => Provider.of<SearchScreenBloc>(context, listen: false);

  @override
  void initState() {
    super.initState();
    // Open the keyboard as the screen arrives, matching the design.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _bloc.clear();
    _focusNode.requestFocus();
  }

  void _searchFor(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _bloc.searchNow(term);
  }

  void _openProduct(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.productDetail,
      arguments: product.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WmColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _SearchField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _bloc.onQueryChanged,
              onClear: _clear,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: StreamBuilder<_Snapshot>(
                stream: Rx.combineLatest4<String, List<Product>, bool, Object?,
                    _Snapshot>(
                  _bloc.query,
                  _bloc.results,
                  _bloc.isLoading,
                  _bloc.error,
                  (query, results, isLoading, error) => (
                    query: query,
                    results: results,
                    isLoading: isLoading,
                    error: error,
                  ),
                ).distinct(),
                builder: (context, snapshot) {
                  final snap = snapshot.data;
                  if (snap == null) return const _SearchIdle();
                  return _buildBody(snap);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(_Snapshot snap) {
    if (snap.query.isEmpty) return const _SearchIdle();
    if (snap.isLoading) {
      return const Center(child: WmSpinner());
    }
    if (snap.error != null) {
      return WmErrorState(
        dense: true,
        icon: Icons.wifi_off_rounded,
        title: 'Search failed',
        message: 'Check your connection and try again.',
        onRetry: () => _bloc.searchNow(snap.query),
      );
    }
    if (snap.results.isEmpty) {
      return WmEmptyState(
        title: 'No matches found',
        message: 'We couldn’t find anything for “${snap.query}”. Try another '
            'keyword or browse a category.',
        footer: _CategoryShortcuts(onTap: _searchFor),
      );
    }

    final results = snap.results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 2),
          child: Text(
            '${results.length} result${results.length == 1 ? '' : 's'} for “${snap.query}”',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: WmColors.ink,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final product = results[index];
              return ProductRow(
                product: product,
                showDiscount: false,
                onTap: () => _openProduct(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ===================== SEARCH FIELD =====================

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          WmIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: onBack,
            iconSize: 16,
            shadow: const [
              BoxShadow(
                color: WmColors.shadowCard,
                offset: Offset(0, 3),
                blurRadius: 10,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: WmSearchPill(
              iconColor: WmColors.coral,
              iconSize: 19,
              verticalPadding: 0,
              trailing: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return GestureDetector(
                    onTap: onClear,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: WmColors.clearBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          size: 11, color: WmColors.muted),
                    ),
                  );
                },
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                cursorColor: WmColors.coral,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: WmColors.ink,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: InputBorder.none,
                  hintText: 'Search products',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: WmColors.faint,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== IDLE =====================

class _SearchIdle extends StatelessWidget {
  const _SearchIdle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 0, 36, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search, size: 46, color: WmColors.faint),
            const SizedBox(height: 16),
            Text(
              'Search the catalog',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: WmColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== CATEGORY SHORTCUTS =====================

/// Quick category chips offered under the empty-search state, so a dead-end
/// query still has somewhere to go.
class _CategoryShortcuts extends StatelessWidget {
  const _CategoryShortcuts({required this.onTap});

  final ValueChanged<String> onTap;

  static const List<String> _shortcuts = [
    'Beauty',
    'Laptops',
    'Furniture',
    'Watches',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 9,
      runSpacing: 9,
      children: [
        for (final label in _shortcuts)
          GestureDetector(
            onTap: () => onTap(label),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              decoration: BoxDecoration(
                color: WmColors.card,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: WmColors.shadowSoft,
                    offset: Offset(0, 3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: WmColors.body,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
