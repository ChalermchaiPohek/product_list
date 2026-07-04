import 'package:product_list/models/category.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/utils/base_service.dart';
import 'package:product_list/utils/constants.dart';

class ProductServices extends BaseService {
  ProductServices(super.http);

  //region Product
  Future<ProductList> getTotalProduct({int? skip, int? limit}) async {
    final response = await http.get(
      "${Constants.baseUrl}/products",
      queryParameters: {
        "limit": ?limit,
        "skip": ?skip,
      },
    );
    return ProductList.fromJson(response.data);
  }

  Future<ProductList> searchProductBy({String? name, String? categoryName}) async {
    if (categoryName != null && categoryName.isNotEmpty) {
      final response = await http.get(
        "${Constants.baseUrl}/products/category/$categoryName",
      );
      return ProductList.fromJson(response.data);
    }

    final response = await http.get(
      "${Constants.baseUrl}/products/search",
      queryParameters: {"q": name ?? ""},
    );
    return ProductList.fromJson(response.data);
  }

  Future<Product> getProductById(int productId) async {
    final response = await http.get(
      "${Constants.baseUrl}/products/$productId",
    );
    return Product.fromJson(response.data);
  }
  //endregion

  //region Categories
  Future<List<Category>> getAllCategory() async {
    final response = await http.get(
      "${Constants.baseUrl}/products/categories",
    );
    return List<Category>.from(
      (response.data as List).map((x) => Category.fromJson(x)),
    );
  }
  //endregion
}
