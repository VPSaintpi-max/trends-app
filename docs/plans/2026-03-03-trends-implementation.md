# Trends App — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a full e-commerce Flutter app where AI finds trending products from Amazon/AliExpress, generates video ads, and customers buy directly in the app.

**Architecture:** Flutter mobile app (Android first) communicates with a Node.js backend on Railway. Backend runs TrendService (Amazon + AliExpress + Google Trends), VideoFactory (FFmpeg), and OrderService (Stripe). Supabase handles Auth, PostgreSQL DB, and media Storage.

**Tech Stack:** Flutter 3.x, Riverpod, go_router, dio, Node.js + Express, fluent-ffmpeg, Supabase, Stripe, Amazon PA API, AliExpress Affiliate API, Google Trends (unofficial)

---

## PHASE 1: Flutter Project Structure

### Task 1: Setup pubspec.yaml dependencies

**Files:**
- Modify: `pubspec.yaml`

**Step 1: Replace pubspec.yaml contents**

```yaml
name: trends
description: AI-powered trend shopping app
publish_to: none
version: 1.0.0+1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # State & Navigation
  flutter_riverpod: ^2.6.1
  go_router: ^14.6.3

  # Networking
  dio: ^5.7.0

  # Supabase
  supabase_flutter: ^2.8.4

  # Payments
  flutter_stripe: ^11.1.0

  # Media
  video_player: ^2.9.2
  cached_network_image: ^3.4.1
  image_picker: ^1.1.2

  # UI
  shimmer: ^3.0.0
  flutter_animate: ^4.5.0

  # Utils
  shared_preferences: ^2.3.3
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  mocktail: ^1.0.4

flutter:
  uses-material-design: true
```

**Step 2: Install dependencies**

```bash
flutter pub get
```

Expected: All packages resolved, no errors.

**Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add Flutter dependencies for Trends app"
```

---

### Task 2: Create Flutter folder structure

**Files:**
- Create: `lib/core/`, `lib/features/`, `lib/models/`, `lib/services/`

**Step 1: Create folder structure**

```bash
mkdir -p lib/core/theme
mkdir -p lib/core/router
mkdir -p lib/core/constants
mkdir -p lib/features/home
mkdir -p lib/features/product
mkdir -p lib/features/cart
mkdir -p lib/features/checkout
mkdir -p lib/features/orders
mkdir -p lib/features/profile
mkdir -p lib/features/auth
mkdir -p lib/models
mkdir -p lib/services
```

**Step 2: Create `lib/core/constants/app_constants.dart`**

```dart
class AppConstants {
  static const String backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://10.0.2.2:3000', // Android emulator localhost
  );

  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
}
```

**Step 3: Commit**

```bash
git add lib/
git commit -m "chore: scaffold Flutter folder structure"
```

---

### Task 3: Setup app theme and router

**Files:**
- Create: `lib/core/theme/app_theme.dart`
- Create: `lib/core/router/app_router.dart`
- Modify: `lib/main.dart`

**Step 1: Create `lib/core/theme/app_theme.dart`**

```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF3B5C),
          secondary: Color(0xFF00F0FF),
          surface: Color(0xFF1A1A1A),
        ),
        fontFamily: 'SF Pro Display',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0A0A),
          elevation: 0,
        ),
      );
}
```

**Step 2: Create `lib/core/router/app_router.dart`**

```dart
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/home/home_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/auth/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/product/:id',
      builder: (_, state) => ProductDetailScreen(
        productId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
    GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
  ],
);
```

**Step 3: Update `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  runApp(const ProviderScope(child: TrendsApp()));
}

class TrendsApp extends StatelessWidget {
  const TrendsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Trends',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

**Step 4: Create placeholder screens so router compiles**

Create empty placeholder for each screen (example for home):

```dart
// lib/features/home/home_screen.dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Home')),
    );
  }
}
```

Repeat for: `product_detail_screen.dart`, `cart_screen.dart`, `checkout_screen.dart`, `orders_screen.dart`, `profile_screen.dart`, `splash_screen.dart`

**Step 5: Run the app to verify it builds**

```bash
flutter run
```

Expected: App launches showing "Home" text on dark background.

**Step 6: Commit**

```bash
git add lib/
git commit -m "feat: setup theme, router, and app shell"
```

---

## PHASE 2: Data Models

### Task 4: Create Dart models

**Files:**
- Create: `lib/models/product.dart`
- Create: `lib/models/order.dart`
- Create: `lib/models/cart_item.dart`

**Step 1: Create `lib/models/product.dart`**

```dart
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String sourceUrl;
  final List<String> images;
  final String? videoUrl;
  final int trendScore;
  final double rating;
  final DateTime scoredAt;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.sourceUrl,
    required this.images,
    this.videoUrl,
    required this.trendScore,
    required this.rating,
    required this.scoredAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        sourceUrl: json['source_url'] as String,
        images: List<String>.from(json['images'] as List),
        videoUrl: json['video_url'] as String?,
        trendScore: json['trend_score'] as int,
        rating: (json['rating'] as num).toDouble(),
        scoredAt: DateTime.parse(json['scored_at'] as String),
      );

  String get scoreTier {
    if (trendScore >= 86) return '🚀';
    if (trendScore >= 61) return '🟢';
    if (trendScore >= 31) return '🟡';
    return '🔴';
  }
}
```

**Step 2: Create `lib/models/cart_item.dart`**

```dart
import 'product.dart';

class CartItem {
  final String id;
  final Product product;
  final int quantity;

  const CartItem({
    required this.id,
    required this.product,
    required this.quantity,
  });

  double get total => product.price * quantity;
}
```

**Step 3: Create `lib/models/order.dart`**

```dart
class Order {
  final String id;
  final List<Map<String, dynamic>> items;
  final double total;
  final String status;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        items: List<Map<String, dynamic>>.from(json['items'] as List),
        total: (json['total'] as num).toDouble(),
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
```

**Step 4: Write unit tests for models**

Create `test/models/product_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:trends/models/product.dart';

void main() {
  group('Product', () {
    final json = {
      'id': '1',
      'title': 'Test Product',
      'description': 'Desc',
      'price': 29.99,
      'source_url': 'https://amazon.com/test',
      'images': ['https://img.com/1.jpg'],
      'video_url': null,
      'trend_score': 90,
      'rating': 4.5,
      'scored_at': '2026-03-03T00:00:00.000Z',
    };

    test('parses from JSON correctly', () {
      final product = Product.fromJson(json);
      expect(product.id, '1');
      expect(product.trendScore, 90);
      expect(product.price, 29.99);
    });

    test('scoreTier returns 🚀 for score >= 86', () {
      final product = Product.fromJson(json); // score = 90
      expect(product.scoreTier, '🚀');
    });

    test('scoreTier returns 🟢 for score 61-85', () {
      final product = Product.fromJson({...json, 'trend_score': 75});
      expect(product.scoreTier, '🟢');
    });

    test('scoreTier returns 🔴 for score <= 30', () {
      final product = Product.fromJson({...json, 'trend_score': 20});
      expect(product.scoreTier, '🔴');
    });
  });
}
```

**Step 5: Run tests**

```bash
flutter test test/models/product_test.dart -v
```

Expected: All 4 tests PASS.

**Step 6: Commit**

```bash
git add lib/models/ test/models/
git commit -m "feat: add Product, CartItem, Order models with tests"
```

---

## PHASE 3: Node.js Backend

### Task 5: Initialize Node.js backend project

**Files:**
- Create: `backend/package.json`
- Create: `backend/src/index.js`
- Create: `backend/.env.example`

**Step 1: Create backend folder and package.json**

```bash
mkdir -p backend/src/services
mkdir -p backend/src/routes
mkdir -p backend/tests
```

Create `backend/package.json`:

```json
{
  "name": "trends-backend",
  "version": "1.0.0",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "dev": "nodemon src/index.js",
    "test": "jest --testEnvironment node"
  },
  "dependencies": {
    "express": "^4.19.2",
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "fluent-ffmpeg": "^2.1.3",
    "ffmpeg-static": "^5.2.0",
    "axios": "^1.7.7",
    "googleapis": "^144.0.0",
    "stripe": "^17.3.1",
    "@supabase/supabase-js": "^2.46.1",
    "node-cron": "^3.0.3",
    "sharp": "^0.33.5"
  },
  "devDependencies": {
    "nodemon": "^3.1.7",
    "jest": "^29.7.0"
  }
}
```

**Step 2: Create `backend/.env.example`**

```env
PORT=3000
SUPABASE_URL=your_supabase_url
SUPABASE_SERVICE_KEY=your_service_key
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
AMAZON_ACCESS_KEY=your_key
AMAZON_SECRET_KEY=your_secret
AMAZON_ASSOCIATE_TAG=your_tag
ALIEXPRESS_APP_KEY=your_key
ALIEXPRESS_APP_SECRET=your_secret
```

**Step 3: Create `backend/src/index.js`**

```javascript
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const cron = require('node-cron');

const productsRouter = require('./routes/products');
const ordersRouter = require('./routes/orders');
const webhooksRouter = require('./routes/webhooks');
const { TrendService } = require('./services/TrendService');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use('/webhooks', express.raw({ type: 'application/json' }));
app.use(express.json());

app.use('/products', productsRouter);
app.use('/orders', ordersRouter);
app.use('/webhooks', webhooksRouter);

app.get('/health', (req, res) => res.json({ status: 'ok' }));

// Run trend detection every 6 hours
cron.schedule('0 */6 * * *', async () => {
  console.log('Running TrendService...');
  const trendService = new TrendService();
  await trendService.run();
});

app.listen(PORT, () => {
  console.log(`Trends backend running on port ${PORT}`);
});
```

**Step 4: Install dependencies**

```bash
cd backend && npm install
```

**Step 5: Start server and verify health endpoint**

```bash
npm run dev
# In another terminal:
curl http://localhost:3000/health
```

Expected: `{"status":"ok"}`

**Step 6: Commit**

```bash
git add backend/
git commit -m "feat: initialize Node.js backend with Express"
```

---

### Task 6: Build TrendService — Trend Score Algorithm

**Files:**
- Create: `backend/src/services/TrendService.js`
- Create: `backend/tests/TrendService.test.js`

**Step 1: Write failing tests first**

Create `backend/tests/TrendService.test.js`:

```javascript
const { TrendService } = require('../src/services/TrendService');

describe('TrendService - calculateScore', () => {
  let service;

  beforeEach(() => {
    service = new TrendService();
  });

  test('returns 100 for perfect scores', () => {
    const score = service.calculateScore({
      salesGrowth: 100,
      reviewVelocity: 100,
      searchInterest: 100,
      rating: 5,
    });
    expect(score).toBe(100);
  });

  test('returns 0 for zero scores', () => {
    const score = service.calculateScore({
      salesGrowth: 0,
      reviewVelocity: 0,
      searchInterest: 0,
      rating: 0,
    });
    expect(score).toBe(0);
  });

  test('weights salesGrowth at 35%', () => {
    const score = service.calculateScore({
      salesGrowth: 100,
      reviewVelocity: 0,
      searchInterest: 0,
      rating: 0,
    });
    expect(score).toBe(35);
  });

  test('filters out products with score below 31', () => {
    const products = [
      { salesGrowth: 10, reviewVelocity: 5, searchInterest: 5, rating: 2 },
      { salesGrowth: 80, reviewVelocity: 70, searchInterest: 75, rating: 4.5 },
    ];
    const filtered = service.filterByScore(products);
    expect(filtered).toHaveLength(1);
  });
});
```

**Step 2: Run tests — verify they FAIL**

```bash
cd backend && npm test
```

Expected: FAIL — `Cannot find module './services/TrendService'`

**Step 3: Implement `backend/src/services/TrendService.js`**

```javascript
const axios = require('axios');
const { createClient } = require('@supabase/supabase-js');
const { VideoFactory } = require('./VideoFactory');

class TrendService {
  constructor() {
    this.supabase = createClient(
      process.env.SUPABASE_URL,
      process.env.SUPABASE_SERVICE_KEY
    );
    this.videoFactory = new VideoFactory();
  }

  // Core scoring formula:
  // SCORE = (salesGrowth * 0.35) + (reviewVelocity * 0.25) +
  //         (searchInterest * 0.25) + (ratingScore * 0.15)
  calculateScore({ salesGrowth, reviewVelocity, searchInterest, rating }) {
    const ratingScore = (rating / 5) * 100;
    const raw =
      salesGrowth * 0.35 +
      reviewVelocity * 0.25 +
      searchInterest * 0.25 +
      ratingScore * 0.15;
    return Math.min(100, Math.max(0, Math.round(raw)));
  }

  filterByScore(products) {
    return products
      .map((p) => ({ ...p, score: this.calculateScore(p) }))
      .filter((p) => p.score >= 31)
      .sort((a, b) => b.score - a.score)
      .slice(0, 50);
  }

  async fetchAmazonTrending() {
    // Amazon Product Advertising API - Movers & Shakers
    // Returns normalized product data
    try {
      // TODO: Implement with amazon-paapi package after API approval
      // For now returns mock data for development
      return this._getMockProducts('amazon');
    } catch (err) {
      console.error('Amazon API error:', err.message);
      return [];
    }
  }

  async fetchAliExpressTrending() {
    try {
      const response = await axios.get(
        'https://eco.aliexpress.ru/api/product/hotProducts',
        {
          params: {
            appKey: process.env.ALIEXPRESS_APP_KEY,
            pageSize: 50,
          },
        }
      );
      return this._normalizeAliExpress(response.data);
    } catch (err) {
      console.error('AliExpress API error:', err.message);
      return this._getMockProducts('aliexpress');
    }
  }

  async fetchGoogleTrends(keyword) {
    try {
      // Uses unofficial google-trends-api
      const googleTrends = require('google-trends-api');
      const result = await googleTrends.interestOverTime({
        keyword,
        startTime: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000),
      });
      const data = JSON.parse(result);
      const values = data.default.timelineData.map((d) => d.value[0]);
      const avg = values.reduce((a, b) => a + b, 0) / values.length;
      return Math.min(100, avg);
    } catch {
      return 50; // Default mid-range if API fails
    }
  }

  _normalizeAliExpress(data) {
    if (!data?.result?.mods?.itemList?.content) return [];
    return data.result.mods.itemList.content.map((item) => ({
      title: item.title?.displayTitle || '',
      price: parseFloat(item.prices?.salePrice?.minPrice || 0),
      sourceUrl: `https://www.aliexpress.com/item/${item.itemId}.html`,
      images: [item.image?.imgUrl || ''],
      salesGrowth: Math.random() * 100, // Replace with real data
      reviewVelocity: item.evaluation?.starRating * 20 || 0,
      rating: item.evaluation?.starRating || 0,
    }));
  }

  _getMockProducts(source) {
    return Array.from({ length: 5 }, (_, i) => ({
      title: `${source} Trending Product ${i + 1}`,
      price: 19.99 + i * 10,
      sourceUrl: `https://${source}.com/product/${i + 1}`,
      images: ['https://picsum.photos/400/400'],
      salesGrowth: 60 + Math.random() * 40,
      reviewVelocity: 50 + Math.random() * 50,
      searchInterest: 40 + Math.random() * 60,
      rating: 4 + Math.random(),
    }));
  }

  async run() {
    console.log('Fetching trending products...');
    const [amazonProducts, aliProducts] = await Promise.all([
      this.fetchAmazonTrending(),
      this.fetchAliExpressTrending(),
    ]);

    const allProducts = [...amazonProducts, ...aliProducts];

    for (const product of allProducts) {
      product.searchInterest = await this.fetchGoogleTrends(
        product.title.split(' ').slice(0, 3).join(' ')
      );
    }

    const topProducts = this.filterByScore(allProducts);
    console.log(`Found ${topProducts.length} trending products`);

    for (const product of topProducts) {
      await this._saveProduct(product);
    }
  }

  async _saveProduct(product) {
    const { data, error } = await this.supabase
      .from('products')
      .upsert({
        title: product.title,
        description: product.title,
        price: product.price * 1.4, // 40% markup
        source_url: product.sourceUrl,
        images: product.images,
        trend_score: product.score,
        sales_growth: product.salesGrowth,
        review_velocity: product.reviewVelocity,
        search_interest: product.searchInterest,
        rating: product.rating,
        scored_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (error) {
      console.error('Error saving product:', error);
      return;
    }

    // Generate video in background
    if (product.images.length > 0) {
      this.videoFactory.generate(data.id, product.images).catch(console.error);
    }
  }
}

module.exports = { TrendService };
```

**Step 4: Run tests — verify they PASS**

```bash
cd backend && npm test
```

Expected: All 4 tests PASS.

**Step 5: Commit**

```bash
git add backend/src/services/TrendService.js backend/tests/
git commit -m "feat: implement TrendService with score algorithm (1-100)"
```

---

### Task 7: Build VideoFactory — FFmpeg Ken Burns

**Files:**
- Create: `backend/src/services/VideoFactory.js`
- Create: `backend/tests/VideoFactory.test.js`

**Step 1: Write failing test**

Create `backend/tests/VideoFactory.test.js`:

```javascript
const { VideoFactory } = require('../src/services/VideoFactory');
const path = require('path');
const fs = require('fs');

describe('VideoFactory', () => {
  test('instantiates without error', () => {
    const factory = new VideoFactory();
    expect(factory).toBeDefined();
  });

  test('buildFFmpegFilter returns a string with zoompan', () => {
    const factory = new VideoFactory();
    const filter = factory.buildFFmpegFilter(0);
    expect(filter).toContain('zoompan');
  });

  test('generateOutputPath returns .mp4 path', () => {
    const factory = new VideoFactory();
    const outputPath = factory.generateOutputPath('product-123');
    expect(outputPath).toContain('product-123');
    expect(outputPath).toEndWith('.mp4');
  });
});
```

**Step 2: Run tests — verify they FAIL**

```bash
cd backend && npm test -- --testPathPattern=VideoFactory
```

Expected: FAIL — `Cannot find module './services/VideoFactory'`

**Step 3: Implement `backend/src/services/VideoFactory.js`**

```javascript
const ffmpeg = require('fluent-ffmpeg');
const ffmpegStatic = require('ffmpeg-static');
const axios = require('axios');
const sharp = require('sharp');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { createClient } = require('@supabase/supabase-js');

ffmpeg.setFfmpegPath(ffmpegStatic);

class VideoFactory {
  constructor() {
    this.supabase = createClient(
      process.env.SUPABASE_URL,
      process.env.SUPABASE_SERVICE_KEY
    );
    this.tmpDir = os.tmpdir();
  }

  // Ken Burns zoom/pan filter — each image gets a slightly different direction
  buildFFmpegFilter(index) {
    const directions = [
      'zoompan=z=\'zoom+0.001\':x=\'iw/2-(iw/zoom/2)\':y=\'ih/2-(ih/zoom/2)\':d=250:s=1280x720',
      'zoompan=z=\'zoom+0.001\':x=0:y=0:d=250:s=1280x720',
      'zoompan=z=\'zoom+0.001\':x=\'iw-(iw/zoom)\':y=\'ih-(ih/zoom)\':d=250:s=1280x720',
    ];
    return directions[index % directions.length];
  }

  generateOutputPath(productId) {
    return path.join(this.tmpDir, `${productId}-${Date.now()}.mp4`);
  }

  async downloadImage(url, destPath) {
    const response = await axios.get(url, { responseType: 'arraybuffer' });
    // Normalize image to 1280x720 with sharp
    await sharp(Buffer.from(response.data))
      .resize(1280, 720, { fit: 'cover' })
      .jpeg({ quality: 90 })
      .toFile(destPath);
  }

  async generate(productId, imageUrls) {
    const images = imageUrls.slice(0, 5);
    const localPaths = [];

    // Download and resize images
    for (let i = 0; i < images.length; i++) {
      const localPath = path.join(this.tmpDir, `${productId}-img-${i}.jpg`);
      await this.downloadImage(images[i], localPath);
      localPaths.push(localPath);
    }

    const outputPath = this.generateOutputPath(productId);

    await new Promise((resolve, reject) => {
      const cmd = ffmpeg();

      localPaths.forEach((p) => cmd.input(p));

      // Apply Ken Burns to each image, concatenate
      const filterParts = localPaths.map(
        (_, i) => `[${i}:v]${this.buildFFmpegFilter(i)},setpts=PTS-STARTPTS[v${i}]`
      );
      const concatInputs = localPaths.map((_, i) => `[v${i}]`).join('');
      const filterComplex = [
        ...filterParts,
        `${concatInputs}concat=n=${localPaths.length}:v=1:a=0[outv]`,
      ].join('; ');

      cmd
        .complexFilter(filterComplex, ['outv'])
        .outputOptions(['-t 10', '-r 30', '-pix_fmt yuv420p'])
        .output(outputPath)
        .on('end', resolve)
        .on('error', reject)
        .run();
    });

    // Upload to Supabase Storage
    const videoBuffer = fs.readFileSync(outputPath);
    const storagePath = `videos/${productId}.mp4`;

    const { error } = await this.supabase.storage
      .from('product-media')
      .upload(storagePath, videoBuffer, {
        contentType: 'video/mp4',
        upsert: true,
      });

    if (error) throw error;

    const { data } = this.supabase.storage
      .from('product-media')
      .getPublicUrl(storagePath);

    // Update product with video URL
    await this.supabase
      .from('products')
      .update({ video_url: data.publicUrl })
      .eq('id', productId);

    // Cleanup temp files
    localPaths.forEach((p) => fs.unlinkSync(p));
    fs.unlinkSync(outputPath);

    console.log(`Video generated for product ${productId}`);
    return data.publicUrl;
  }
}

module.exports = { VideoFactory };
```

**Step 4: Run tests — verify they PASS**

```bash
cd backend && npm test -- --testPathPattern=VideoFactory
```

Expected: All 3 tests PASS.

**Step 5: Commit**

```bash
git add backend/src/services/VideoFactory.js backend/tests/VideoFactory.test.js
git commit -m "feat: implement VideoFactory with Ken Burns FFmpeg effect"
```

---

### Task 8: Build OrderService + Stripe + API Routes

**Files:**
- Create: `backend/src/services/OrderService.js`
- Create: `backend/src/routes/products.js`
- Create: `backend/src/routes/orders.js`
- Create: `backend/src/routes/webhooks.js`

**Step 1: Create `backend/src/services/OrderService.js`**

```javascript
const Stripe = require('stripe');
const { createClient } = require('@supabase/supabase-js');

class OrderService {
  constructor() {
    this.stripe = new Stripe(process.env.STRIPE_SECRET_KEY);
    this.supabase = createClient(
      process.env.SUPABASE_URL,
      process.env.SUPABASE_SERVICE_KEY
    );
  }

  async createPaymentIntent(items, userId) {
    const total = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
    const totalCents = Math.round(total * 100);

    const paymentIntent = await this.stripe.paymentIntents.create({
      amount: totalCents,
      currency: 'usd',
      metadata: { userId, items: JSON.stringify(items) },
    });

    return { clientSecret: paymentIntent.client_secret, total };
  }

  async confirmOrder(paymentIntentId) {
    const intent = await this.stripe.paymentIntents.retrieve(paymentIntentId);
    if (intent.status !== 'succeeded') return null;

    const items = JSON.parse(intent.metadata.items);
    const { data } = await this.supabase
      .from('orders')
      .insert({
        user_id: intent.metadata.userId,
        items,
        total: intent.amount / 100,
        status: 'paid',
        stripe_id: paymentIntentId,
      })
      .select()
      .single();

    return data;
  }
}

module.exports = { OrderService };
```

**Step 2: Create `backend/src/routes/products.js`**

```javascript
const express = require('express');
const { createClient } = require('@supabase/supabase-js');
const router = express.Router();

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_KEY
);

// GET /products - trending products sorted by score
router.get('/', async (req, res) => {
  const { data, error } = await supabase
    .from('products')
    .select('*')
    .gte('trend_score', 31)
    .order('trend_score', { ascending: false })
    .limit(50);

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// GET /products/:id
router.get('/:id', async (req, res) => {
  const { data, error } = await supabase
    .from('products')
    .select('*')
    .eq('id', req.params.id)
    .single();

  if (error) return res.status(404).json({ error: 'Not found' });
  res.json(data);
});

module.exports = router;
```

**Step 3: Create `backend/src/routes/orders.js`**

```javascript
const express = require('express');
const { OrderService } = require('../services/OrderService');
const router = express.Router();
const orderService = new OrderService();

// POST /orders/payment-intent
router.post('/payment-intent', async (req, res) => {
  const { items, userId } = req.body;
  try {
    const result = await orderService.createPaymentIntent(items, userId);
    res.json(result);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /orders/:userId
router.get('/:userId', async (req, res) => {
  const { createClient } = require('@supabase/supabase-js');
  const supabase = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_SERVICE_KEY
  );
  const { data } = await supabase
    .from('orders')
    .select('*')
    .eq('user_id', req.params.userId)
    .order('created_at', { ascending: false });
  res.json(data || []);
});

module.exports = router;
```

**Step 4: Create `backend/src/routes/webhooks.js`**

```javascript
const express = require('express');
const Stripe = require('stripe');
const { OrderService } = require('../services/OrderService');
const router = express.Router();
const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);
const orderService = new OrderService();

router.post('/stripe', async (req, res) => {
  const sig = req.headers['stripe-signature'];
  let event;

  try {
    event = stripe.webhooks.constructEvent(
      req.body,
      sig,
      process.env.STRIPE_WEBHOOK_SECRET
    );
  } catch (err) {
    return res.status(400).send(`Webhook error: ${err.message}`);
  }

  if (event.type === 'payment_intent.succeeded') {
    await orderService.confirmOrder(event.data.object.id);
  }

  res.json({ received: true });
});

module.exports = router;
```

**Step 5: Commit**

```bash
git add backend/src/
git commit -m "feat: add OrderService, Stripe webhook, and API routes"
```

---

## PHASE 4: Supabase Setup

### Task 9: Create Supabase database schema

**Step 1: Go to Supabase Dashboard → SQL Editor, run this SQL:**

```sql
-- Users table (extends Supabase auth.users)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  full_name TEXT,
  address JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Products table
CREATE TABLE public.products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL,
  source_url TEXT NOT NULL,
  images TEXT[] DEFAULT '{}',
  video_url TEXT,
  trend_score INTEGER DEFAULT 0 CHECK (trend_score BETWEEN 0 AND 100),
  sales_growth DECIMAL(5,2),
  review_velocity DECIMAL(5,2),
  search_interest DECIMAL(5,2),
  rating DECIMAL(3,2),
  scored_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Orders table
CREATE TABLE public.orders (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  items JSONB NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status TEXT DEFAULT 'pending'
    CHECK (status IN ('pending', 'paid', 'shipped', 'delivered', 'cancelled')),
  stripe_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Cart items table
CREATE TABLE public.cart_items (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
  quantity INTEGER DEFAULT 1 CHECK (quantity > 0),
  UNIQUE(user_id, product_id)
);

-- Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users see own profile" ON public.profiles
  FOR ALL USING (auth.uid() = id);

CREATE POLICY "Users see own orders" ON public.orders
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users manage own cart" ON public.cart_items
  FOR ALL USING (auth.uid() = user_id);

-- Products are public (read only)
CREATE POLICY "Products are publicly readable" ON public.products
  FOR SELECT USING (true);
```

**Step 2: Create Storage bucket in Supabase Dashboard**

- Go to Storage → Create bucket
- Name: `product-media`
- Public: Yes

**Step 3: Add indexes for performance**

```sql
CREATE INDEX idx_products_trend_score ON products(trend_score DESC);
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_cart_items_user_id ON cart_items(user_id);
```

**Step 4: Commit (document only — schema lives in Supabase)**

```bash
# Save schema as reference file
mkdir -p supabase
# Copy the SQL above into supabase/schema.sql
git add supabase/schema.sql
git commit -m "docs: add Supabase schema reference"
```

---

## PHASE 5: Flutter Screens

### Task 10: Splash Screen with trend loading

**Files:**
- Modify: `lib/features/auth/splash_screen.dart`
- Create: `lib/services/product_service.dart`

**Step 1: Create `lib/services/product_service.dart`**

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../core/constants/app_constants.dart';

class ProductService {
  final Dio _dio;

  ProductService() : _dio = Dio(BaseOptions(baseUrl: AppConstants.backendUrl));

  Future<List<Product>> fetchTrending() async {
    final response = await _dio.get('/products');
    final List data = response.data as List;
    return data.map((j) => Product.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Product> fetchById(String id) async {
    final response = await _dio.get('/products/$id');
    return Product.fromJson(response.data as Map<String, dynamic>);
  }
}

final productServiceProvider = Provider((_) => ProductService());

final trendingProductsProvider = FutureProvider<List<Product>>((ref) {
  return ref.read(productServiceProvider).fetchTrending();
});
```

**Step 2: Update `lib/features/auth/splash_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/product_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _loadAndNavigate();
  }

  Future<void> _loadAndNavigate() async {
    // Preload trending products
    await ref.read(trendingProductsProvider.future);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'TRENDS',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: const Color(0xFFFF3B5C),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3),
            const SizedBox(height: 24),
            const CircularProgressIndicator(
              color: Color(0xFFFF3B5C),
              strokeWidth: 2,
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 16),
            Text(
              'Finding trending products...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white38,
                  ),
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }
}
```

**Step 3: Commit**

```bash
git add lib/
git commit -m "feat: splash screen with async trend loading"
```

---

### Task 11: Home Screen — TikTok-style product feed

**Files:**
- Modify: `lib/features/home/home_screen.dart`
- Create: `lib/features/home/widgets/product_card.dart`

**Step 1: Create `lib/features/home/widgets/product_card.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          CachedNetworkImage(
            imageUrl: product.images.first,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: const Color(0xFF1A1A1A)),
          ),

          // Gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
                stops: [0.5, 1.0],
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score badge
                Align(
                  alignment: Alignment.topRight,
                  child: _ScoreBadge(product: product),
                ),

                const Spacer(),

                // Product info
                Text(
                  product.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFF3B5C),
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    _AddToCartButton(product: product),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final Product product;
  const _ScoreBadge({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        '${product.scoreTier} ${product.trendScore}',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  final Product product;
  const _AddToCartButton({required this.product});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // TODO: Add to cart (Task 13)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to cart!')),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFF3B5C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: const Text('Add to Cart'),
    );
  }
}
```

**Step 2: Update `lib/features/home/home_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/product_service.dart';
import 'widgets/product_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(trendingProductsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'TRENDS',
          style: TextStyle(
            color: Color(0xFFFF3B5C),
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () => context.push('/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: productsAsync.when(
        data: (products) => PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(product: products[i]),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF3B5C)),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e', style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
```

**Step 3: Run app and verify feed works**

```bash
flutter run
```

Expected: TikTok-style vertical feed with product cards.

**Step 4: Commit**

```bash
git add lib/features/home/
git commit -m "feat: TikTok-style home feed with product cards and score badges"
```

---

### Task 12: Product Detail Screen

**Files:**
- Modify: `lib/features/product/product_detail_screen.dart`
- Create: `lib/features/product/widgets/video_player_widget.dart`

**Step 1: Create `lib/features/product/widgets/video_player_widget.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ProductVideoPlayer extends StatefulWidget {
  final String videoUrl;
  const ProductVideoPlayer({super.key, required this.videoUrl});

  @override
  State<ProductVideoPlayer> createState() => _ProductVideoPlayerState();
}

class _ProductVideoPlayerState extends State<ProductVideoPlayer> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        _controller.play();
        _controller.setLooping(true);
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator(color: Color(0xFFFF3B5C))),
      );
    }
    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: VideoPlayer(_controller),
    );
  }
}
```

**Step 2: Update `lib/features/product/product_detail_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/product_service.dart';
import 'widgets/video_player_widget.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(
      FutureProvider((ref) => ref.read(productServiceProvider).fetchById(productId)).future,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: FutureBuilder(
        future: productAsync,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF3B5C)));
          }
          final product = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: product.videoUrl != null
                      ? ProductVideoPlayer(videoUrl: product.videoUrl!)
                      : Image.network(product.images.first, fit: BoxFit.cover),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${product.scoreTier} Trend Score: ${product.trendScore}/100',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        Row(children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          Text(' ${product.rating.toStringAsFixed(1)}',
                              style: const TextStyle(color: Colors.white)),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(product.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(product.description,
                        style: const TextStyle(color: Colors.white60)),
                    const SizedBox(height: 24),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Color(0xFFFF3B5C),
                          fontSize: 32,
                          fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF3B5C),
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => context.push('/cart'),
                      child: const Text('Buy Now',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

**Step 3: Commit**

```bash
git add lib/features/product/
git commit -m "feat: product detail screen with video player and buy button"
```

---

### Task 13: Cart + Checkout with Stripe

**Files:**
- Create: `lib/services/cart_service.dart`
- Modify: `lib/features/cart/cart_screen.dart`
- Modify: `lib/features/checkout/checkout_screen.dart`

**Step 1: Create `lib/services/cart_service.dart`**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(Product product) {
    final existing = state.where((i) => i.product.id == product.id);
    if (existing.isNotEmpty) return; // Already in cart
    state = [...state, CartItem(id: product.id, product: product, quantity: 1)];
  }

  void removeItem(String productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void clear() => state = [];

  double get total => state.fold(0, (sum, item) => sum + item.total);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (_) => CartNotifier(),
);
```

**Step 2: Update `lib/features/cart/cart_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/cart_service.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('Cart')),
      body: cart.isEmpty
          ? const Center(
              child: Text('Your cart is empty', style: TextStyle(color: Colors.white54)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (_, i) {
                      final item = cart[i];
                      return ListTile(
                        leading: Image.network(item.product.images.first,
                            width: 60, height: 60, fit: BoxFit.cover),
                        title: Text(item.product.title,
                            style: const TextStyle(color: Colors.white),
                            maxLines: 1),
                        subtitle: Text('\$${item.product.price.toStringAsFixed(2)}',
                            style: const TextStyle(color: Color(0xFFFF3B5C))),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white54),
                          onPressed: () => notifier.removeItem(item.product.id),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total',
                              style: TextStyle(color: Colors.white, fontSize: 18)),
                          Text('\$${notifier.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  color: Color(0xFFFF3B5C),
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF3B5C),
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => context.push('/checkout'),
                        child: const Text('Checkout',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
```

**Step 3: Update `lib/features/checkout/checkout_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../services/cart_service.dart';
import '../../core/constants/app_constants.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _loading = false;

  Future<void> _pay() async {
    setState(() => _loading = true);
    try {
      final cart = ref.read(cartProvider);
      final dio = Dio(BaseOptions(baseUrl: AppConstants.backendUrl));

      // Create payment intent
      final response = await dio.post('/orders/payment-intent', data: {
        'items': cart.map((i) => {
          'productId': i.product.id,
          'title': i.product.title,
          'price': i.product.price,
          'quantity': i.quantity,
        }).toList(),
        'userId': 'user-id', // Replace with actual Supabase user ID
      });

      final clientSecret = response.data['clientSecret'] as String;

      // Initialize Stripe payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Trends',
          style: ThemeMode.dark,
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      // Success
      ref.read(cartProvider.notifier).clear();
      if (mounted) {
        context.go('/orders');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).total;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${cart.length} items',
                style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total',
                    style: TextStyle(color: Colors.white, fontSize: 20)),
                Text('\$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Color(0xFFFF3B5C),
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B5C),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _loading ? null : _pay,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Pay Now',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 4: Commit**

```bash
git add lib/services/cart_service.dart lib/features/cart/ lib/features/checkout/
git commit -m "feat: cart management and Stripe checkout"
```

---

### Task 14: Orders and Profile Screens

**Files:**
- Modify: `lib/features/orders/orders_screen.dart`
- Modify: `lib/features/profile/profile_screen.dart`

**Step 1: Update `lib/features/orders/orders_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<List<Order>> _fetchOrders() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];
    final data = await Supabase.instance.client
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((j) => Order.fromJson(j)).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'paid': return Colors.green;
      case 'shipped': return Colors.blue;
      case 'delivered': return const Color(0xFFFF3B5C);
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('My Orders')),
      body: FutureBuilder<List<Order>>(
        future: _fetchOrders(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final orders = snap.data!;
          if (orders.isEmpty) {
            return const Center(
                child: Text('No orders yet', style: TextStyle(color: Colors.white54)));
          }
          return ListView.builder(
            itemCount: orders.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (_, i) {
              final order = orders[i];
              return Card(
                color: const Color(0xFF1A1A1A),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('Order #${order.id.substring(0, 8)}',
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text('\$${order.total.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white54)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(order.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _statusColor(order.status)),
                    ),
                    child: Text(order.status,
                        style: TextStyle(color: _statusColor(order.status))),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

**Step 2: Update `lib/features/profile/profile_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFF1A1A1A),
              child: Icon(Icons.person, color: Colors.white54, size: 40),
            ),
            const SizedBox(height: 16),
            Text(user?.email ?? 'Guest',
                style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: Colors.white54),
              title: const Text('My Orders', style: TextStyle(color: Colors.white)),
              onTap: () => context.push('/orders'),
            ),
            const Divider(color: Colors.white12),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFFF3B5C)),
              title: const Text('Sign Out', style: TextStyle(color: Color(0xFFFF3B5C))),
              onTap: () async {
                await Supabase.instance.client.auth.signOut();
                if (context.mounted) context.go('/');
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 3: Run full app and test all screens**

```bash
flutter run
```

Expected: All screens navigate correctly, cart works, orders display.

**Step 4: Commit**

```bash
git add lib/features/orders/ lib/features/profile/
git commit -m "feat: orders history and profile screens"
```

---

## PHASE 6: Deploy Backend

### Task 15: Deploy Node.js to Railway

**Step 1: Create `backend/Procfile`**

```
web: node src/index.js
```

**Step 2: Push backend to Railway**

```bash
cd backend
# Install Railway CLI: npm i -g @railway/cli
railway login
railway init
railway up
```

**Step 3: Set environment variables in Railway dashboard**

Add all variables from `.env.example` with real values.

**Step 4: Update Flutter app with Railway URL**

In `lib/core/constants/app_constants.dart`, update defaultValue to your Railway URL.

**Step 5: Commit**

```bash
git add backend/Procfile
git commit -m "chore: add Railway Procfile for backend deployment"
```

---

## Summary

| Phase | What's built |
|-------|-------------|
| 1 | Flutter project structure, theme, router |
| 2 | Product, CartItem, Order models |
| 3 | Node.js backend: TrendService, VideoFactory, OrderService |
| 4 | Supabase DB schema with RLS |
| 5 | All Flutter screens (Splash, Home, Detail, Cart, Checkout, Orders, Profile) |
| 6 | Railway deployment |

**Test command (Flutter):** `flutter test`
**Test command (Backend):** `cd backend && npm test`
