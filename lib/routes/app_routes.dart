import 'package:flutter/material.dart';
import 'package:product_list/ui/screens/product_detail_screen.dart';
import 'package:product_list/ui/screens/product_list_screen.dart';
import 'package:product_list/ui/screens/search_screen.dart';
import 'package:product_list/ui/screens/splash_screen.dart';

/// Central registry of the app's named routes.
///
/// Names live in the constants below; [onGenerateRoute] maps each one to its
/// screen. Register it on `MaterialApp.onGenerateRoute` and navigate with the
/// constants, e.g. `Navigator.pushNamed(context, AppRoutes.productDetail)`.
abstract class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String productList = '/products';
  static const String productDetail = '/product-detail';
  static const String search = '/search';

  /// Resolves a [RouteSettings] to the screen it names.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _page(settings, const SplashScreen());
      case productList:
        return _page(settings, const ProductListScreen());
      case productDetail:
        return _page(settings, const ProductDetailScreen());
      case search:
        return _page(settings, const SearchScreen());
      default:
        return _page(settings, _unknown(settings.name));
    }
  }

  static MaterialPageRoute<dynamic> _page(
    RouteSettings settings,
    Widget child,
  ) {
    return MaterialPageRoute(settings: settings, builder: (_) => child);
  }

  static Widget _unknown(String? name) {
    return Scaffold(body: Center(child: Text('No route defined for "$name"')));
  }
}
