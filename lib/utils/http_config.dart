import 'dart:io';

import 'package:dio/io.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:product_list/utils/constants.dart';

class HttpConfig extends DioForNative {
  HttpConfig() {
    Map<String, dynamic> headers = <String, dynamic>{};
    this
      ..options.baseUrl = Constants.baseUrl
      ..options.followRedirects = false
      ..options.headers = headers
      ..interceptors.add(PrettyDioLogger(
        requestHeader: false,
        requestBody: false,
        responseBody: false,
        responseHeader: false,
        compact: true,
      ));
  }
}
