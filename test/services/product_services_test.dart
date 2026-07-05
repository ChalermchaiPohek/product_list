import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_list/services/product_services.dart';

class _MockDio extends Mock implements DioMixin {}

Response<dynamic> _emptyList() => Response<dynamic>(
      requestOptions: RequestOptions(path: ''),
      data: const {'products': [], 'total': 0, 'skip': 0, 'limit': 0},
    );

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  late _MockDio http;
  late ProductServices service;

  setUp(() {
    http = _MockDio();
    service = ProductServices(http);
    when(() => http.get(any(), queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => _emptyList());
  });

  test('searchProductBy(name:) queries the /products/search endpoint', () async {
    await service.searchProductBy(name: 'phone');

    verify(() => http.get('/products/search', queryParameters: {'q': 'phone'}))
        .called(1);
  });

  test('searchProductBy(categoryName:) hits the /products/category endpoint',
      () async {
    await service.searchProductBy(categoryName: 'smartphones');

    verify(() => http.get('/products/category/smartphones')).called(1);
    verifyNever(() => http.get('/products/search',
        queryParameters: any(named: 'queryParameters')));
  });

  test('an empty categoryName falls through to name search', () async {
    await service.searchProductBy(categoryName: '');

    verify(() => http.get('/products/search', queryParameters: {'q': ''}))
        .called(1);
  });
}
