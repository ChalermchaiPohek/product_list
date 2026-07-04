import 'package:product_list/models/product_list.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';

/// Logic for the search screen.
///
/// Same shape as `SplashScreenBloc`: a thin [BaseBloc] over an injected
/// service. Query state and debouncing live in the view.
class SearchScreenBloc extends BaseBloc {
  SearchScreenBloc(this._service);

  final ProductServices _service;

  /// Full-text product search via `/products/search?q=`.
  Future<ProductList> search(String query) {
    return _service.searchProductBy(name: query);
  }
}
