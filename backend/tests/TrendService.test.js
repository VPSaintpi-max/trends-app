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
