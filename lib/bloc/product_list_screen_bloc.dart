import 'package:product_list/models/category.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';

/// Logic for the product catalog list screen.
///
/// Follows the same shape as `SplashScreenBloc`: a thin [BaseBloc] that exposes
/// async methods over an injected service. State (loading / paging / errors) is
/// owned by the view.
class ProductListScreenBloc extends BaseBloc {
  ProductListScreenBloc(this._service);

  final ProductServices _service;

  /// Products fetched per page via the `limit`/`skip` DummyJSON parameters.
  static const int pageSize = 20;

  /// Fetches a single page of the full catalog.
  Future<ProductList> getProducts({required int skip, int limit = pageSize}) {
    return _service.getTotalProduct(skip: skip, limit: limit);
  }

  /// Fetches every product in [categorySlug] (the category endpoint is not
  /// paginated, so the response holds the full set).
  Future<ProductList> getProductsByCategory(String categorySlug) {
    return _service.searchProductBy(categoryName: categorySlug);
  }

  /// Category chips shown above the list.
  Future<List<Category>> getCategories() {
    return _service.getAllCategory();
  }
}
