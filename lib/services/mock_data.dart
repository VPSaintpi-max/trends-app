import '../models/product.dart';

class MockData {
  static List<Product> get products => [
        Product(
          id: '1',
          title: 'Magnetic Phone Holder for Car',
          description:
              'Ultra-strong magnetic mount. Compatible with all smartphones. 360° rotation. Easy one-hand operation.',
          price: 24.99,
          sourceUrl: 'https://temu.com/product/1',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=800',
            'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=800',
          ],
          videoUrl: null,
          trendScore: 94,
          rating: 4.8,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '2',
          title: 'LED Strip Lights 10M RGB',
          description:
              'Smart LED strip with app control. 16 million colors. Music sync mode. Easy DIY installation.',
          price: 19.99,
          sourceUrl: 'https://aliexpress.com/item/2',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
            'https://images.unsplash.com/photo-1565814329452-e1efa11c5b89?w=800',
          ],
          videoUrl: null,
          trendScore: 88,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '3',
          title: 'Portable Blender USB Rechargeable',
          description:
              'Make smoothies anywhere. 400ml capacity. 6 sharp blades. USB-C charging. BPA free.',
          price: 34.99,
          sourceUrl: 'https://amazon.com/dp/3',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1570222094114-d054a817e56b?w=800',
            'https://images.unsplash.com/photo-1553361371-9b22f78e8b1d?w=800',
          ],
          videoUrl: null,
          trendScore: 81,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '4',
          title: 'Wireless Earbuds Pro Max',
          description:
              'Active noise cancellation. 30h battery life. IPX5 waterproof. Premium sound quality.',
          price: 49.99,
          sourceUrl: 'https://temu.com/product/4',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800',
            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
          ],
          videoUrl: null,
          trendScore: 76,
          rating: 4.4,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '5',
          title: 'Mini Projector 1080P HD',
          description:
              'Home cinema in your pocket. 150" display. Built-in speaker. HDMI + USB. 4h battery.',
          price: 89.99,
          sourceUrl: 'https://aliexpress.com/item/5',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800',
            'https://images.unsplash.com/photo-1524712245354-2c4e5e7121c0?w=800',
          ],
          videoUrl: null,
          trendScore: 72,
          rating: 4.3,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '6',
          title: 'Smart Watch Fitness Tracker',
          description:
              'Heart rate + SpO2 monitor. 7-day battery. 100+ sport modes. IP68 waterproof.',
          price: 59.99,
          sourceUrl: 'https://temu.com/product/6',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
            'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=800',
          ],
          videoUrl: null,
          trendScore: 65,
          rating: 4.2,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '7',
          title: 'Aromatherapy Diffuser Wood Grain',
          description:
              'Ultrasonic cool mist. 7 LED colors. Auto shut-off. Covers 300 sq ft. Ultra-quiet.',
          price: 29.99,
          sourceUrl: 'https://amazon.com/dp/7',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1602928298849-325cec8771c1?w=800',
            'https://images.unsplash.com/photo-1545295673-0bb9f6c9c0b2?w=800',
          ],
          videoUrl: null,
          trendScore: 58,
          rating: 4.7,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '8',
          title: 'Posture Corrector Adjustable',
          description:
              'Relieves back pain instantly. Breathable material. Fits all sizes. Doctor recommended.',
          price: 22.99,
          sourceUrl: 'https://temu.com/product/8',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
            'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800',
          ],
          videoUrl: null,
          trendScore: 45,
          rating: 4.1,
          scoredAt: DateTime.now(),
        ),
      ];

  static Product getById(String id) =>
      products.firstWhere((p) => p.id == id, orElse: () => products.first);
}
