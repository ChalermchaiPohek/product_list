import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_list/bloc/product_detail_screen_bloc.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/services/product_services.dart';

class _MockProductServices extends Mock implements ProductServices {}

void main() {
  late _MockProductServices service;
  late ProductDetailScreenBloc bloc;

  final product = Product(
    id: 1,
    title: 'Phone',
    category: 'smartphones',
    price: 100,
  );

  setUp(() {
    service = _MockProductServices();
    bloc = ProductDetailScreenBloc(service);
  });

  tearDown(() => bloc.dispose());

  test('load() emits the product and clears loading on success', () async {
    when(() => service.getProductById(any())).thenAnswer((_) async => product);

    final settled = expectLater(
      bloc.state,
      emitsThrough(predicate<ProductDetailState>(
        (s) => s.product == product && !s.isLoading && s.error == null,
      )),
    );

    bloc.load(1);

    await settled;
    verify(() => service.getProductById(1)).called(1);
  });

  test('load() surfaces an error and clears loading on failure', () async {
    final failure = Exception('boom');
    when(() => service.getProductById(any())).thenThrow(failure);

    final settled = expectLater(
      bloc.state,
      emitsThrough(predicate<ProductDetailState>(
        (s) => s.error == failure && !s.isLoading,
      )),
    );

    bloc.load(1);

    await settled;
  });

  test('a null id errors without calling the service', () async {
    final settled = expectLater(
      bloc.state,
      emitsThrough(predicate<ProductDetailState>(
        (s) => s.error == 'Missing product id' && !s.isLoading,
      )),
    );

    bloc.load(null);

    await settled;
    verifyNever(() => service.getProductById(any()));
  });

  test('a stale in-flight load cannot overwrite a newer one', () async {
    final firstReq = Completer<Product>();
    final secondReq = Completer<Product>();
    final oldProduct = Product(id: 1, title: 'Old');
    final newProduct = Product(id: 2, title: 'New');

    when(() => service.getProductById(1)).thenAnswer((_) => firstReq.future);
    when(() => service.getProductById(2)).thenAnswer((_) => secondReq.future);

    bloc.load(1); // slow request
    bloc.load(2); // supersedes the first

    secondReq.complete(newProduct);
    await expectLater(
      bloc.state,
      emitsThrough(predicate<ProductDetailState>((s) => s.product == newProduct)),
    );

    // The stale request resolves late; it must be discarded.
    firstReq.complete(oldProduct);
    await Future<void>.delayed(Duration.zero);
    final latest = await bloc.state.first;
    expect(latest.product, newProduct);
  });
}
