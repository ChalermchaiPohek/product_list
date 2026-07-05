import 'package:product_list/models/product.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';
import 'package:rxdart/rxdart.dart';

/// The detail state recombined into one snapshot for the view.
typedef ProductDetailState = ({
  Product? product,
  bool isLoading,
  Object? error,
});

/// Logic for the product detail screen.
///
/// Each piece of state is its own [BehaviorSubject], recombined into a single
/// [state] stream. The fetch and its race guard live here, so the view only
/// renders [state] and forwards the retry — no `setState`.
class ProductDetailScreenBloc extends BaseBloc {
  ProductDetailScreenBloc(this._service);

  final ProductServices _service;

  final _product = BehaviorSubject<Product?>.seeded(null);
  final _isLoading = BehaviorSubject<bool>.seeded(true);
  final _error = BehaviorSubject<Object?>.seeded(null);

  /// Monotonic token so a slow in-flight request can't overwrite the result of
  /// a newer one (retry).
  int _requestId = 0;

  /// True once [dispose] has closed the subjects — guards async continuations
  /// that resolve after the view (and this bloc) are gone.
  bool get _closed => _isLoading.isClosed;

  /// The whole screen state as one snapshot.
  Stream<ProductDetailState> get state =>
      Rx.combineLatest3<Product?, bool, Object?, ProductDetailState>(
        _product,
        _isLoading,
        _error,
        (product, isLoading, error) =>
            (product: product, isLoading: isLoading, error: error),
      ).distinct();

  /// Fetches the product by id via `/products/{id}` — also the retry handler.
  Future<void> load(int? productId) async {
    final requestId = ++_requestId;
    if (productId == null) {
      _error.add('Missing product id');
      _isLoading.add(false);
      return;
    }
    _isLoading.add(true);
    _error.add(null);
    try {
      final product = await _service.getProductById(productId);
      if (_closed || requestId != _requestId) return;
      _product.add(product);
      _isLoading.add(false);
    } catch (e) {
      if (_closed || requestId != _requestId) return;
      _error.add(e);
      _isLoading.add(false);
    }
  }

  @override
  void dispose() {
    _product.close();
    _isLoading.close();
    _error.close();
    super.dispose();
  }
}
