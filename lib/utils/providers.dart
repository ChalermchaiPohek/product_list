import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/http_config.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

abstract class Providers {
  static List<SingleChildWidget> getServiceProviders() {

    final List<SingleChildWidget> basedProviders = [
      Provider(create: (context) => HttpConfig(),)
    ];

    final List<SingleChildWidget> webServiceProviders = [
      ProxyProvider<HttpConfig, ProductServices>(
          update: (context, HttpConfig http, previous) => ProductServices(http),
      )
    ];

    return [
      ...basedProviders,
      ...webServiceProviders,
    ];
  }
}