const axios = require('axios');
const { createClient } = require('@supabase/supabase-js');

class TrendService {
  constructor() {
    if (process.env.SUPABASE_URL && process.env.SUPABASE_SERVICE_KEY) {
      this.supabase = createClient(
        process.env.SUPABASE_URL,
        process.env.SUPABASE_SERVICE_KEY
      );
    }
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
      .filter((p) => p.score >= 50 && p.score <= 78) // emerging only
      .sort((a, b) => b.score - a.score)
      .slice(0, 100);
  }

  async fetchAmazonTrending() {
    // Amazon Product Advertising API - Movers & Shakers
    // TODO: Implement with amazon-paapi package after API approval
    // For now returns mock data for development
    try {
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
          timeout: 5000,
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
      salesGrowth: Math.random() * 100,
      reviewVelocity: item.evaluation?.starRating * 20 || 0,
      searchInterest: 50,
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

    if (this.supabase) {
      for (const product of topProducts) {
        await this._saveProduct(product);
      }
      console.log(`Saved ${topProducts.length} products to Supabase`);
    }
  }

  async _saveProduct(product) {
    const { data, error } = await this.supabase
      .from('products')
      .upsert({
        title: product.title,
        description: product.description || product.title,
        price: product.price * 1.4, // 40% markup
        source_url: product.sourceUrl,
        source: product.source || 'unknown',
        images: product.images,
        trend_score: product.score,
        sales_growth: product.salesGrowth,
        review_velocity: product.reviewVelocity,
        search_interest: product.searchInterest,
        rating: Math.min(5, product.rating),
        scored_at: new Date().toISOString(),
        batch_date: new Date().toISOString().split('T')[0],
      })
      .select()
      .single();

    if (error) {
      console.error('Error saving product:', error);
      return;
    }

    // Generate video in background
    if (product.images.length > 0) {
      const { VideoFactory } = require('./VideoFactory');
      const videoFactory = new VideoFactory();
      videoFactory.generate(data.id, product.images).catch(console.error);
    }
  }
}

module.exports = { TrendService };
