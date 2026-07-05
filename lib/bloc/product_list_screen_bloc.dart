import 'package:product_list/models/category.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';
import 'package:rxdart/rxdart.dart';

/// The catalog state recombined into one snapshot for the view.
typedef ProductListState = ({
  List<Product> products,
  List<Category> categories,
  String? selectedSlug,
  int total,
  bool isInitialLoading,
  bool isLoadingMore,
  Object? error,
  bool hasMore,
});

/// Logic for the product catalog list screen.
///
/// Each piece of state is its own [BehaviorSubject], recombined into a single
/// [state] stream. Paging, category filtering and the race guards all live
/// here, so the view only renders [state] and forwards user input — no
/// `setState`.
class ProductListScreenBloc extends BaseBloc {
  ProductListScreenBloc(this._service);

  final ProductServices _service;

  /// Products fetched per page via the `limit`/`skip` DummyJSON parameters.
  static const int pageSize = 20;

  final _products = BehaviorSubject<List<Product>>.seeded(const []);
  final _categories = BehaviorSubject<List<Category>>.seeded(const []);
  final _selectedSlug = BehaviorSubject<String?>.seeded(null);
  final _total = BehaviorSubject<int>.seeded(0);
  final _isInitialLoading = BehaviorSubject<bool>.seeded(true);
  final _isLoadingMore = BehaviorSubject<bool>.seeded(false);
  final _error = BehaviorSubject<Object?>.seeded(null);

  /// Monotonic token so a slow in-flight request can't overwrite the results
  /// of a newer one (category switch or refresh).
  int _requestId = 0;

  /// The whole screen state as one snapshot.
  Stream<ProductListState> get state =>
      Rx.combineLatest7<List<Product>, List<Category>, String?, int, bool,
          bool, Object?, ProductListState>(
        _products,
        _categories,
        _selectedSlug,
        _total,
        _isInitialLoading,
        _isLoadingMore,
        _error,
        (products, categories, selectedSlug, total, isInitialLoading,
                isLoadingMore, error) =>
            (
          products: products,
          categories: categories,
          selectedSlug: selectedSlug,
          total: total,
          isInitialLoading: isInitialLoading,
          isLoadingMore: isLoadingMore,
          error: error,
          hasMore: _hasMore,
        ),
      ).distinct();

  bool get _isFiltering => _selectedSlug.value != null;

  /// The full catalog is paginated; a filtered category is fetched whole.
  bool get _hasMore => !_isFiltering && _products.value.length < _total.value;

  /// True once [dispose] has closed the subjects — guards async continuations
  /// that resolve after the view (and this bloc) are gone.
  bool get _closed => _isInitialLoading.isClosed;

  /// Kicks off the first load — call once when the view mounts.
  void start() {
    _loadCategories();
    loadFirstPage();
  }

  /// Category chips shown above the list. Best-effort: a failure here just
  /// leaves the row with the "All" chip rather than blocking the catalog.
  Future<void> _loadCategories() async {
    try {
      final categories = await _service.getAllCategory();
      if (_closed) return;
      _categories.add(categories);
    } catch (_) {
      // Leave the chip row with just "All".
    }
  }

  Future<ProductList> _fetchPage({required int skip}) {
    final slug = _selectedSlug.value;
    if (slug != null) return _service.searchProductBy(categoryName: slug);
    return _service.getTotalProduct(skip: skip, limit: pageSize);
  }

  /// (Re)loads the first page for the current selection — also the pull-to-
  /// refresh and error-retry handler.
  Future<void> loadFirstPage() async {
    final requestId = ++_requestId;
    _isInitialLoading.add(true);
    _isLoadingMore.add(false);
    _error.add(null);
    try {
      final page = await _fetchPage(skip: 0);
      if (_closed || requestId != _requestId) return;
      final products = page.products ?? const [];
      _products.add(products);
      _total.add(page.total ?? products.length);
      _isInitialLoading.add(false);
    } catch (e) {
      if (_closed || requestId != _requestId) return;
      _error.add(e);
      _isInitialLoading.add(false);
    }
  }

  /// Appends the next page. Safe to call freely — it self-guards on the current
  /// state, so extra scroll triggers are ignored.
  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore.value || _isInitialLoading.value) return;
    final requestId = _requestId;
    _isLoadingMore.add(true);
    try {
      final page = await _service.getTotalProduct(
        skip: _products.value.length,
        limit: pageSize,
      );
      // Bail if a category switch / refresh started while we were waiting.
      if (_closed || requestId != _requestId) return;
      _products.add([..._products.value, ...?page.products]);
      _total.add(page.total ?? _total.value);
      _isLoadingMore.add(false);
    } catch (_) {
      if (_closed || requestId != _requestId) return;
      // Stop the footer spinner; the user can scroll to retry.
      _isLoadingMore.add(false);
    }
  }

  /// Selects a category (`null` ⇒ the "All" chip) and reloads.
  void selectCategory(String? slug) {
    if (slug == _selectedSlug.value) return;
    _selectedSlug.add(slug);
    loadFirstPage();
  }

  @override
  void dispose() {
    _products.close();
    _categories.close();
    _selectedSlug.close();
    _total.close();
    _isInitialLoading.close();
    _isLoadingMore.close();
    _error.close();
    super.dispose();
  }
}
