class TrendService {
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

  async run() {
    console.log('TrendService: stub run()');
  }
}

module.exports = { TrendService };
