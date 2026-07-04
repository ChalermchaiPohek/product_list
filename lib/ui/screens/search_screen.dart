import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/search_screen_bloc.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/routes/app_routes.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/theme/wm_colors.dart';
import 'package:product_list/ui/widgets/product_row.dart';
import 'package:provider/provider.dart';

/// Search + results screen, built from the "Warm Market" design and wired to
/// DummyJSON's `/products/search`.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) => SearchScreenBloc(context.read<ProductServices>()),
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
  static const Duration _debounce = Duration(milliseconds: 350);

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _debounceTimer;

  /// Monotonic token so a slow in-flight request can't overwrite the results
  /// of a newer query.
  int _requestId = 0;

  String _query = '';
  List<Product> _results = [];
  bool _isLoading = false;
  Object? _error;

  SearchScreenBloc get _bloc => context.read<SearchScreenBloc>();

  @override
  void initState() {
    super.initState();
    // Open the keyboard as the screen arrives, matching the design.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _query = '';
        _results = [];
        _isLoading = false;
        _error = null;
      });
      return;
    }
    _debounceTimer = Timer(_debounce, () => _runSearch(trimmed));
  }

  Future<void> _runSearch(String query) async {
    final requestId = ++_requestId;
    setState(() {
      _query = query;
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await _bloc.search(query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = page.products ?? [];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  void _clear() {
    _debounceTimer?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _results = [];
      _isLoading = false;
      _error = null;
    });
    _focusNode.requestFocus();
  }

  void _searchFor(String term) {
    _debounceTimer?.cancel();
    _controller.text = term;
    _controller.selection =
        TextSelection.collapsed(offset: term.length);
    _runSearch(term);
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
              onChanged: _onQueryChanged,
              onClear: _clear,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_query.isEmpty) return const _SearchIdle();
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 3, color: WmColors.coral),
        ),
      );
    }
    if (_error != null) {
      return _SearchError(onRetry: () => _runSearch(_query));
    }
    if (_results.isEmpty) {
      return _SearchEmpty(query: _query, onCategoryTap: _searchFor);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 2),
          child: Text(
            '${_results.length} result${_results.length == 1 ? '' : 's'} for “$_query”',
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
            itemCount: _results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final product = _results[index];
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
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WmColors.card,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(43, 38, 34, 0.06),
                    offset: Offset(0, 3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  size: 16, color: WmColors.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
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
                  const Icon(Icons.search, size: 19, color: WmColors.coral),
                  const SizedBox(width: 10),
                  Expanded(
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
                  ValueListenableBuilder<TextEditingValue>(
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
                            color: Color(0xFFE7DDD1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close,
                              size: 11, color: WmColors.muted),
                        ),
                      );
                    },
                  ),
                ],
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

// ===================== EMPTY =====================

class _SearchEmpty extends StatelessWidget {
  const _SearchEmpty({required this.query, required this.onCategoryTap});

  final String query;
  final ValueChanged<String> onCategoryTap;

  static const List<String> _shortcuts = [
    'Beauty',
    'Laptops',
    'Furniture',
    'Watches',
  ];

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
              child: const Icon(Icons.search_off,
                  size: 58, color: Color(0xFFC6B7A8)),
            ),
            const SizedBox(height: 26),
            Text(
              'No matches found',
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: WmColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We couldn’t find anything for “$query”. Try another keyword or '
              'browse a category.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.55,
                color: WmColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final label in _shortcuts)
                  GestureDetector(
                    onTap: () => onCategoryTap(label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 9),
                      decoration: BoxDecoration(
                        color: WmColors.card,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(43, 38, 34, 0.05),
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
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== ERROR =====================

class _SearchError extends StatelessWidget {
  const _SearchError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 90),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 46, color: WmColors.coral),
            const SizedBox(height: 16),
            Text(
              'Search failed',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: WmColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: WmColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                decoration: BoxDecoration(
                  color: WmColors.coral,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Try again',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
