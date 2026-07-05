import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_list/bloc/search_screen_bloc.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/services/product_services.dart';

class _MockProductServices extends Mock implements ProductServices {}

void main() {
  late _MockProductServices service;
  late SearchScreenBloc bloc;

  final product = Product(
    id: 1,
    title: 'Wireless Headphones',
    category: 'audio',
    price: 129.99,
    rating: 4.6,
  );

  setUp(() {
    service = _MockProductServices();
    bloc = SearchScreenBloc(service);
  });

  tearDown(() => bloc.dispose());

  test('starts in the idle state', () async {
    await expectLater(bloc.query, emits(''));
    await expectLater(bloc.results, emits(<Product>[]));
    await expectLater(bloc.isLoading, emits(false));
    await expectLater(bloc.error, emits(null));
  });

  test('searchNow emits loading, then the results', () async {
    when(() => service.searchProductBy(name: any(named: 'name')))
        .thenAnswer((_) async => ProductList(products: [product], total: 1));

    final loading = expectLater(bloc.isLoading, emitsInOrder([false, true, false]));
    final results = expectLater(bloc.results, emitsInOrder([<Product>[], [product]]));

    bloc.searchNow('phone');

    await loading;
    await results;
    verify(() => service.searchProductBy(name: 'phone')).called(1);
  });

  test('a failed search surfaces on the error stream and stops loading', () async {
    final failure = Exception('network down');
    when(() => service.searchProductBy(name: any(named: 'name')))
        .thenThrow(failure);

    // _runSearch clears the error (add(null)) before the failure lands, so use
    // emitsThrough rather than a strict sequence.
    final error = expectLater(bloc.error, emitsThrough(failure));
    final loading = expectLater(bloc.isLoading, emitsInOrder([false, true, false]));

    bloc.searchNow('phone');

    await error;
    await loading;
  });

  test('a blank query resets to idle without hitting the service', () async {
    when(() => service.searchProductBy(name: any(named: 'name')))
        .thenAnswer((_) async => ProductList(products: [product], total: 1));

    bloc.onQueryChanged('   ');
    await Future<void>.delayed(Duration.zero);

    await expectLater(bloc.query, emits(''));
    await expectLater(bloc.results, emits(<Product>[]));
    verifyNever(() => service.searchProductBy(name: any(named: 'name')));
  });

  test('clear() returns the bloc to idle after a search', () async {
    when(() => service.searchProductBy(name: any(named: 'name')))
        .thenAnswer((_) async => ProductList(products: [product], total: 1));

    bloc.searchNow('phone');
    await expectLater(bloc.results, emitsThrough([product]));

    bloc.clear();
    await expectLater(bloc.query, emits(''));
    await expectLater(bloc.results, emits(<Product>[]));
  });

  test('searchNow with a blank query resets without hitting the service', () async {
    bloc.searchNow('   ');
    await expectLater(bloc.query, emits(''));
    verifyNever(() => service.searchProductBy(name: any(named: 'name')));
  });

  test('onQueryChanged searches only after the debounce window', () async {
    when(() => service.searchProductBy(name: any(named: 'name')))
        .thenAnswer((_) async => ProductList(products: [product], total: 1));

    bloc.onQueryChanged('phone');
    verifyNever(() => service.searchProductBy(name: any(named: 'name')));

    await Future<void>.delayed(const Duration(milliseconds: 450));
    verify(() => service.searchProductBy(name: 'phone')).called(1);
  });

  test('a stale in-flight search cannot overwrite newer results', () async {
    final oldReq = Completer<ProductList>();
    final newReq = Completer<ProductList>();
    final oldProduct = Product(id: 10, title: 'Old');
    final newProduct = Product(id: 20, title: 'New');

    when(() => service.searchProductBy(name: any(named: 'name'))).thenAnswer((inv) {
      final name = inv.namedArguments[const Symbol('name')] as String;
      return name == 'old' ? oldReq.future : newReq.future;
    });

    bloc.searchNow('old'); // request A — slow
    bloc.searchNow('new'); // request B — supersedes A

    newReq.complete(ProductList(products: [newProduct]));
    await expectLater(bloc.results, emitsThrough([newProduct]));

    // The stale request resolves late; it must be discarded.
    oldReq.complete(ProductList(products: [oldProduct]));
    await Future<void>.delayed(Duration.zero);
    expect(await bloc.results.first, [newProduct]);
  });
}
