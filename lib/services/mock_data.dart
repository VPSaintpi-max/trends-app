import '../models/product.dart';

class MockData {
  static List<Product> get products => [
        // ── Temu ─────────────────────────────────────────────────
        Product(
          id: '1',
          title: 'Magnetic Phone Holder for Car',
          description:
              'Ultra-strong magnetic mount that keeps your phone perfectly positioned while driving. '
              'The 360° rotation allows you to view your phone in portrait or landscape mode. '
              'Compatible with all smartphones from 4" to 7". One-hand operation with secure grip. '
              'No-scratch suction base. Quick release button for easy removal.',
          price: 24.99,
          sourceUrl: 'https://temu.com/product/1',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=800',
            'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=800',
            'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800',
            'https://images.unsplash.com/photo-1605464315542-bda3e2f4e605?w=800',
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
          ],
          videoUrl: null,
          trendScore: 94,
          rating: 4.8,
          scoredAt: DateTime.now(),
        ),
        // ── AliExpress ───────────────────────────────────────────
        Product(
          id: '2',
          title: 'LED Strip Lights 10M RGB',
          description:
              'Transform any room with 16 million vibrant colors at your fingertips. '
              'Control via free smartphone app — set scenes, music sync, or schedules. '
              'Includes remote control for easy access. Strong 3M adhesive backing sticks to any surface. '
              'Cuttable every 3 LEDs for custom lengths. Waterproof rating IP65 for outdoor use. '
              'Includes power adapter and all mounting clips.',
          price: 19.99,
          sourceUrl: 'https://aliexpress.com/item/2',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
            'https://images.unsplash.com/photo-1565814329452-e1efa11c5b89?w=800',
            'https://images.unsplash.com/photo-1549439602-43ebca2327af?w=800',
            'https://images.unsplash.com/photo-1573739022854-abceaeb585dc?w=800',
            'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
          ],
          videoUrl: null,
          trendScore: 88,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),
        // ── Amazon ───────────────────────────────────────────────
        Product(
          id: '3',
          title: 'Portable Blender USB Rechargeable',
          description:
              'Make fresh smoothies, protein shakes, and juices anywhere — gym, office, camping. '
              '400ml BPA-free tritan bottle doubles as a drinking cup. '
              '6 high-performance stainless steel blades crush ice, frozen fruit, and nuts in seconds. '
              'USB-C charging — fully charged in 2 hours, makes 15+ blends per charge. '
              'Self-cleaning: add water + soap, blend for 30 seconds. Compact size fits in cup holders.',
          price: 34.99,
          sourceUrl: 'https://amazon.com/dp/3',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1570222094114-d054a817e56b?w=800',
            'https://images.unsplash.com/photo-1553361371-9b22f78e8b1d?w=800',
            'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=800',
            'https://images.unsplash.com/photo-1609501676725-7186f017a4b7?w=800',
            'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800',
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
              'Studio-quality sound with active noise cancellation that blocks out the world. '
              '30-hour total battery (8h earbuds + 22h case). IPX5 waterproof — sweat and rain proof. '
              'Touch controls: tap to play/pause, swipe to change tracks. '
              'Transparency mode lets in ambient sound when needed. '
              'Premium 13mm dynamic drivers deliver deep bass and crisp highs. Includes 3 ear tip sizes.',
          price: 49.99,
          sourceUrl: 'https://temu.com/product/4',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800',
            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
            'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800',
            'https://images.unsplash.com/photo-1524678606370-a47ad25cb82a?w=800',
            'https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=800',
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
              'Turn any wall into a 150-inch cinema screen. Full HD 1080p native resolution with 9500 lumens brightness. '
              'Built-in stereo speakers with Dolby surround sound. '
              'Connect via HDMI, USB, or wirelessly via screen mirroring. '
              '4-hour built-in battery — no outlet needed. Supports Netflix, YouTube, and all streaming apps. '
              'Auto keystone correction and autofocus for instant perfect image.',
          price: 89.99,
          sourceUrl: 'https://aliexpress.com/item/5',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800',
            'https://images.unsplash.com/photo-1524712245354-2c4e5e7121c0?w=800',
            'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=800',
            'https://images.unsplash.com/photo-1574375927938-d5a98e8ffe85?w=800',
            'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800',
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
              'Your personal health coach on your wrist. Tracks heart rate 24/7, SpO2 blood oxygen, '
              'sleep quality, stress levels, and 100+ sport modes including swimming. '
              '7-day battery life with always-on display option. IP68 waterproof — swim up to 50m deep. '
              'Receive calls, texts, and app notifications. GPS built-in for accurate route tracking. '
              'Compatible with iOS and Android.',
          price: 59.99,
          sourceUrl: 'https://temu.com/product/6',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
            'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=800',
            'https://images.unsplash.com/photo-1434494878577-86c23bcb06b9?w=800',
            'https://images.unsplash.com/photo-1544117519-31a4b719223d?w=800',
            'https://images.unsplash.com/photo-1575311373937-040b8e1fd5b6?w=800',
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
              'Fill your home with calming essential oil mists. Ultrasonic technology creates a fine, cool mist '
              'that preserves the therapeutic properties of your oils. '
              '7 ambient LED color modes from soft white to vibrant rainbow cycling. '
              'Ultra-quiet operation — perfect for bedroom or office. '
              'Covers up to 300 sq ft. Auto shut-off when water runs out. '
              'Includes 3 essential oil samples: lavender, eucalyptus, and peppermint.',
          price: 29.99,
          sourceUrl: 'https://amazon.com/dp/7',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1602928298849-325cec8771c1?w=800',
            'https://images.unsplash.com/photo-1545295673-0bb9f6c9c0b2?w=800',
            'https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=800',
            'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
            'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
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
              'Stop slouching and eliminate back pain in just 2 weeks. '
              'Scientifically designed to gently pull your shoulders back and align your spine naturally. '
              'Breathable mesh material keeps you cool and comfortable all day. '
              'Fully adjustable straps fit chest sizes 28"-50". Wear under or over clothing. '
              'Recommended by physical therapists. Results visible in 7-14 days of consistent use.',
          price: 22.99,
          sourceUrl: 'https://temu.com/product/8',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
            'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800',
            'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=800',
            'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800',
            'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800',
          ],
          videoUrl: null,
          trendScore: 45,
          rating: 4.1,
          scoredAt: DateTime.now(),
        ),
        // ── Wildberries ──────────────────────────────────────────
        Product(
          id: '9',
          title: 'Electric Foot Massager Shiatsu',
          description:
              'Melt away foot pain with deep-kneading shiatsu massage that mimics professional hands. '
              'Built-in heat function (40°C) improves circulation and relaxes muscles faster. '
              '3 intensity levels from gentle relaxation to deep tissue relief. '
              'Fits shoe sizes up to US 12. Removable and washable cover for hygiene. '
              'Auto shut-off after 15 minutes for safety. Perfect for diabetics and plantar fasciitis relief.',
          price: 44.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/9/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?w=800',
            'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
            'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800',
            'https://images.unsplash.com/photo-1579722820308-d74e571900a9?w=800',
            'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
          ],
          videoUrl: null,
          trendScore: 91,
          rating: 4.7,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '10',
          title: 'Silicone Cooking Utensils Set 12pcs',
          description:
              'The complete kitchen toolkit built to last. All 12 utensils are made from food-grade silicone '
              'heat-resistant up to 480°F — safe on all non-stick cookware without scratching. '
              'Ergonomic stainless steel handles stay cool and provide a firm grip even with wet hands. '
              'Dishwasher safe for effortless cleanup. Set includes: spatula, ladle, whisk, tongs, '
              'pasta server, slotted spoon, basting brush, and more. Hangs on any hook.',
          price: 27.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/10/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800',
            'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=800',
            'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800',
            'https://images.unsplash.com/photo-1495521821757-a1efb6729352?w=800',
            'https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?w=800',
          ],
          videoUrl: null,
          trendScore: 83,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '11',
          title: 'Pet Hair Remover Roller',
          description:
              'Finally — a lint roller that never runs out of sheets. Self-cleaning base removes collected hair '
              'with one click into a sealed compartment for mess-free disposal. '
              'Works on clothes, sofas, car seats, bedding, and carpets. '
              'Flexible head adapts to curved surfaces for thorough coverage. '
              'No sticky tape = no waste, no ongoing cost. Eco-friendly and reusable for life. '
              'Works on all pet breeds — dogs, cats, rabbits.',
          price: 16.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/11/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800',
            'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?w=800',
            'https://images.unsplash.com/photo-1450778869180-41d0601e046e?w=800',
            'https://images.unsplash.com/photo-1517423440428-a5a00ad493e8?w=800',
            'https://images.unsplash.com/photo-1537151608828-ea2b11777ee8?w=800',
          ],
          videoUrl: null,
          trendScore: 69,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),
      ];

  static Product getById(String id) =>
      products.firstWhere((p) => p.id == id, orElse: () => products.first);
}
