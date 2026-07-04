import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

abstract class BaseService {
  @protected
  final DioMixin http;
  BaseService(this.http);
}