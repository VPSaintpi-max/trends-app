import 'package:flutter_test/flutter_test.dart';
import 'package:trends/models/product.dart';

void main() {
  final baseJson = {
    'id': '1',
    'title': 'Test Product',
    'description': 'A great product',
    'price': 29.99,
    'source_url': 'https://amazon.com/test',
    'images': ['https://img.com/1.jpg'],
    'video_url': null,
    'trend_score': 90,
    'rating': 4.5,
    'scored_at': '2026-03-03T00:00:00.000Z',
  };

  group('Product.fromJson', () {
    test('parses all fields correctly', () {
      final p = Product.fromJson(baseJson);
      expect(p.id, '1');
      expect(p.title, 'Test Product');
      expect(p.price, 29.99);
      expect(p.trendScore, 90);
      expect(p.rating, 4.5);
      expect(p.videoUrl, isNull);
    });

    test('parses images list', () {
      final p = Product.fromJson(baseJson);
      expect(p.images, ['https://img.com/1.jpg']);
    });
  });

  group('Product.scoreTier', () {
    test('returns 🚀 for score 86-100', () {
      final p = Product.fromJson({...baseJson, 'trend_score': 90});
      expect(p.scoreTier, '🚀');
    });

    test('returns 🟢 for score 61-85', () {
      final p = Product.fromJson({...baseJson, 'trend_score': 75});
      expect(p.scoreTier, '🟢');
    });

    test('returns 🟡 for score 31-60', () {
      final p = Product.fromJson({...baseJson, 'trend_score': 50});
      expect(p.scoreTier, '🟡');
    });

    test('returns 🔴 for score 1-30', () {
      final p = Product.fromJson({...baseJson, 'trend_score': 20});
      expect(p.scoreTier, '🔴');
    });
  });
}
