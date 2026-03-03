# Trends App — Design Document
**Date:** 2026-03-03
**Status:** Approved

## 1. Concept

A full e-commerce mobile app where the owner acts as a middleman.
At startup, AI finds trending products from Amazon, AliExpress, and Temu, generates video ads, and presents them in a TikTok-style feed. Customers browse, pay, and order directly in the app.

## 2. Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile App | Flutter + Dart |
| Navigation | go_router |
| State Management | flutter_riverpod |
| HTTP | dio |
| Backend | Node.js + Express on Railway |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| Media Storage | Supabase Storage |
| Video Generation | FFmpeg (fluent-ffmpeg on Node.js) |
| Payments | Stripe |
| Trend Sources | Amazon PA API + AliExpress Affiliate API + Temu Affiliate API + Wildberries API + Google Trends |

## 3. App Screens

```
1. Splash Screen
   └─ Loading animation + background trend fetch

2. Home Screen (TikTok-style feed)
   └─ Vertical scroll of trending products
   └─ Auto-play video cards
   └─ Price, title, "Add to Cart" button
   └─ 🚀 badge for score 86-100

3. Product Detail Screen
   └─ Video + photo gallery
   └─ Description, price, availability
   └─ "Buy Now" / "Add to Cart"

4. Search Screen
   └─ Search product catalog

5. Cart Screen
   └─ Product list, total

6. Checkout Screen
   └─ Delivery address + Stripe payment

7. Orders Screen
   └─ Order history and status

8. Profile Screen
   └─ Account, settings
```

## 4. Backend — Node.js on Railway

### TrendService (runs every 6 hours)
- **Amazon Product Advertising API** — Bestsellers + Movers & Shakers by category
- **AliExpress Affiliate API** — Hot products / top sales
- **Temu Affiliate API** — Viral/trending products (ultra-low source price = high margin)
- **Wildberries API** — Popular products from Russia/CIS market (wildberries.ru)
- **Google Trends API** — Search interest for product keywords
- Scores top 50 products and saves to Supabase

### VideoFactory
- Takes 3-5 product images
- FFmpeg: Ken Burns effect (zoom/pan) → 10 sec video
- Uploads to Supabase Storage

### OrderService
- Receives order from Flutter app
- Stripe webhook → payment confirmation
- Notifies owner (email/Telegram)

## 5. Trend Score Algorithm (1–100)

```
TREND SCORE = (A × 0.35) + (B × 0.25) + (C × 0.25) + (D × 0.15)
```

| Factor | Source | Weight |
|--------|--------|--------|
| A — Sales Growth | Amazon Movers & Shakers + AliExpress + Temu | 35% |
| B — Review Velocity | Amazon PA API + AliExpress + Temu | 25% |
| C — Search Interest | Google Trends | 25% |
| D — Rating | Amazon + AliExpress + Temu average | 15% |

If a product exists on multiple platforms, the score is averaged for higher accuracy.
**Temu bonus:** +5 points if product is in Temu Top-100 (viral signal).

### Score Tiers

| Score | Action |
|-------|--------|
| 🔴 1–30 | Skip. Weak or declining trend. |
| 🟡 31–60 | Watch. Take carefully, small volume. |
| 🟢 61–85 | Take. Good growing trend. |
| 🚀 86–100 | Priority! Hot trend, maximum feed visibility. |

## 6. Database Schema (Supabase)

```sql
users
  id, email, name, address, created_at

products
  id, title, description, price, source_url
  images[]         -- array of image URLs
  video_url        -- generated video in Supabase Storage
  trend_score      -- 1-100
  sales_growth     -- % growth
  review_velocity  -- new reviews per day
  search_interest  -- Google Trends index
  rating           -- average rating
  scored_at        -- last score calculation time
  created_at

orders
  id, user_id, items (JSONB), total
  status           -- pending / paid / shipped / delivered
  stripe_id
  created_at

cart_items
  id, user_id, product_id, quantity
```

## 7. Business Model

- Customer pays full price in the app (Stripe)
- Owner fulfills order from the cheapest source platform

| Source | Avg. Margin | Speed |
|--------|------------|-------|
| Amazon | 20–40% | Fast (Prime) |
| AliExpress | 40–70% | Medium (7–21d) |
| Temu | 50–80% | Medium (7–14d) |
| Wildberries | 30–60% | Fast in RU/CIS (1–5d) |

- Profit = App price - Source price - Delivery costs
- **Best strategy:** source from Temu (cheapest), sell at AliExpress price = max margin
