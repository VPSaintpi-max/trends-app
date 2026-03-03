import 'package:flutter_test/flutter_test.dart';
import 'package:trends/models/product.dart';
import 'package:trends/models/order.dart';
import 'package:trends/models/delivery_address.dart';

void main() {
  final baseProductJson = {
    'id': '1',
    'title': 'Test Product',
    'description': 'A great product',
    'price': 29.99,
    'source_url': 'https://amazon.com/test',
    'source': 'amazon',
    'images': ['https://img.com/1.jpg'],
    'video_url': null,
    'trend_score': 90,
    'rating': 4.5,
    'scored_at': '2026-03-03T00:00:00.000Z',
  };

  group('Product.fromJson', () {
    test('parses all fields correctly', () {
      final p = Product.fromJson(baseProductJson);
      expect(p.id, '1');
      expect(p.title, 'Test Product');
      expect(p.price, 29.99);
      expect(p.trendScore, 90);
      expect(p.rating, 4.5);
      expect(p.videoUrl, isNull);
    });

    test('parses images list', () {
      final p = Product.fromJson(baseProductJson);
      expect(p.images, ['https://img.com/1.jpg']);
    });

    test('parses amazon source', () {
      final p = Product.fromJson(baseProductJson);
      expect(p.source, ProductSource.amazon);
      expect(p.sourceLabel, '🛒 Amazon');
    });

    test('parses temu source', () {
      final p = Product.fromJson({...baseProductJson, 'source': 'temu'});
      expect(p.source, ProductSource.temu);
      expect(p.sourceLabel, '🛍️ Temu');
    });

    test('parses aliexpress source', () {
      final p = Product.fromJson({...baseProductJson, 'source': 'aliexpress'});
      expect(p.source, ProductSource.aliexpress);
      expect(p.sourceLabel, '🧧 AliExpress');
    });

    test('parses wildberries source', () {
      final p = Product.fromJson({...baseProductJson, 'source': 'wildberries'});
      expect(p.source, ProductSource.wildberries);
      expect(p.sourceLabel, '🫐 Wildberries');
    });

    test('unknown source fallback', () {
      final p = Product.fromJson({...baseProductJson, 'source': null});
      expect(p.source, ProductSource.unknown);
    });
  });

  group('Product.scoreTier', () {
    test('returns 🚀 for score 86-100', () {
      final p = Product.fromJson({...baseProductJson, 'trend_score': 90});
      expect(p.scoreTier, '🚀');
    });

    test('returns 🟢 for score 61-85', () {
      final p = Product.fromJson({...baseProductJson, 'trend_score': 75});
      expect(p.scoreTier, '🟢');
    });

    test('returns 🟡 for score 31-60', () {
      final p = Product.fromJson({...baseProductJson, 'trend_score': 50});
      expect(p.scoreTier, '🟡');
    });

    test('returns 🔴 for score 1-30', () {
      final p = Product.fromJson({...baseProductJson, 'trend_score': 20});
      expect(p.scoreTier, '🔴');
    });
  });

  group('DeliveryAddress', () {
    final addressJson = {
      'full_name': 'John Doe',
      'phone': '+1234567890',
      'country': 'USA',
      'city': 'New York',
      'street': '123 Main St',
      'zip_code': '10001',
    };

    test('parses from JSON', () {
      final a = DeliveryAddress.fromJson(addressJson);
      expect(a.fullName, 'John Doe');
      expect(a.city, 'New York');
    });

    test('formatted returns readable address', () {
      final a = DeliveryAddress.fromJson(addressJson);
      expect(a.formatted, '123 Main St, New York, USA 10001');
    });

    test('toJson roundtrip', () {
      final a = DeliveryAddress.fromJson(addressJson);
      expect(a.toJson()['city'], 'New York');
    });
  });

  group('Order', () {
    final orderJson = {
      'id': 'order-1',
      'items': [],
      'subtotal': 29.99,
      'delivery_cost': 4.99,
      'total': 34.98,
      'status': 'shipped',
      'delivery_address': null,
      'delivery_option': 'standard',
      'created_at': '2026-03-03T00:00:00.000Z',
    };

    test('parses correctly', () {
      final o = Order.fromJson(orderJson);
      expect(o.total, 34.98);
      expect(o.status, 'shipped');
    });

    test('trackingStep is 2 for shipped', () {
      final o = Order.fromJson(orderJson);
      expect(o.trackingStep, 2);
    });

    test('trackingStep is 3 for delivered', () {
      final o = Order.fromJson({...orderJson, 'status': 'delivered'});
      expect(o.trackingStep, 3);
    });
  });

  group('DeliveryOption', () {
    test('has 3 standard options', () {
      expect(DeliveryOption.options.length, 3);
    });

    test('free option has price 0', () {
      final free = DeliveryOption.options.firstWhere((o) => o.id == 'free');
      expect(free.price, 0.0);
    });

    test('express is faster than standard', () {
      final express = DeliveryOption.options.firstWhere((o) => o.id == 'express');
      final standard = DeliveryOption.options.firstWhere((o) => o.id == 'standard');
      expect(express.daysMax, lessThan(standard.daysMin));
    });
  });
}
