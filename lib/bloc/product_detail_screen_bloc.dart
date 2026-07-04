import 'package:product_list/models/product.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';

/// Logic for the product detail screen.
///
/// Same shape as `SplashScreenBloc`: a thin [BaseBloc] over an injected
/// service. Loading / error state lives in the view.
class ProductDetailScreenBloc extends BaseBloc {
  ProductDetailScreenBloc(this._service);

  final ProductServices _service;

  /// Fetches a single product by id via `/products/{id}`.
  Future<Product> getProduct(int productId) {
    return _service.getProductById(productId);
  }
}
