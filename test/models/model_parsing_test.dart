import 'package:flutter_test/flutter_test.dart';
import 'package:product_list/models/category.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/models/product_list.dart';

void main() {
  group('Product.fromJson', () {
    test('maps scalar fields and coerces price/rating to double', () {
      final product = Product.fromJson({
        'id': 7,
        'title': 'Phone',
        'category': 'smartphones',
        'price': 100, // int in JSON
        'discountPercentage': 12.5,
        'rating': 4, // int in JSON
        'thumbnail': 'http://x/t.png',
      });

      expect(product.id, 7);
      expect(product.title, 'Phone');
      expect(product.category, 'smartphones');
      expect(product.price, 100.0);
      expect(product.price, isA<double>());
      expect(product.rating, 4.0);
      expect(product.discountPercentage, 12.5);
      expect(product.thumbnail, 'http://x/t.png');
    });

    test('defaults missing list fields to empty rather than null', () {
      final product = Product.fromJson({'id': 1, 'title': 'x'});

      expect(product.reviews, isEmpty);
      expect(product.images, isEmpty);
      expect(product.tags, isEmpty);
    });

    test('parses nested reviews', () {
      final product = Product.fromJson({
        'id': 1,
        'reviews': [
          {
            'rating': 5,
            'comment': 'Great',
            'reviewerName': 'Ada',
            'date': '2026-01-02T03:04:05.000Z',
          }
        ],
      });

      expect(product.reviews, hasLength(1));
      final review = product.reviews!.first;
      expect(review.rating, 5);
      expect(review.comment, 'Great');
      expect(review.reviewerName, 'Ada');
      expect(review.date, DateTime.parse('2026-01-02T03:04:05.000Z'));
    });
  });

  group('ProductList.fromJson', () {
    test('maps paging fields and the product list', () {
      final list = ProductList.fromJson({
        'products': [
          {'id': 1, 'title': 'A'},
          {'id': 2, 'title': 'B'},
        ],
        'total': 42,
        'skip': 10,
        'limit': 20,
      });

      expect(list.products, hasLength(2));
      expect(list.products!.map((p) => p.title), ['A', 'B']);
      expect(list.total, 42);
      expect(list.skip, 10);
      expect(list.limit, 20);
    });

    test('defaults a missing product list to empty', () {
      final list = ProductList.fromJson({'total': 0});
      expect(list.products, isEmpty);
    });
  });

  group('Category.fromJson', () {
    test('maps slug, name and url', () {
      final category = Category.fromJson({
        'slug': 'mens-watches',
        'name': 'Mens Watches',
        'url': 'http://x/mens-watches',
      });

      expect(category.slug, 'mens-watches');
      expect(category.name, 'Mens Watches');
      expect(category.url, 'http://x/mens-watches');
    });
  });
}
