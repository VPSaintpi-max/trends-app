const { OrderService } = require('../src/services/OrderService');

// Mock Stripe
jest.mock('stripe', () => {
  return jest.fn().mockImplementation(() => ({
    paymentIntents: {
      create: jest.fn().mockResolvedValue({
        client_secret: 'pi_test_secret_123',
        id: 'pi_test_123',
      }),
      retrieve: jest.fn().mockResolvedValue({
        status: 'succeeded',
        amount: 4999,
        metadata: {
          userId: 'user-1',
          items: JSON.stringify([{ productId: 'p1', price: 29.99, quantity: 1 }]),
        },
      }),
    },
  }));
});

describe('OrderService', () => {
  let service;

  beforeEach(() => {
    service = new OrderService();
  });

  test('createPaymentIntent returns clientSecret and total', async () => {
    const items = [
      { productId: 'p1', price: 29.99, quantity: 2 },
      { productId: 'p2', price: 9.99, quantity: 1 },
    ];
    const result = await service.createPaymentIntent(items, 'user-1');
    expect(result.clientSecret).toBeDefined();
    expect(result.total).toBeCloseTo(69.97, 1);
  });

  test('createPaymentIntent calculates correct amount in cents', async () => {
    const items = [{ productId: 'p1', price: 10.00, quantity: 3 }];
    const result = await service.createPaymentIntent(items, 'user-1');
    // total = 30.00, clientSecret from mock
    expect(result.total).toBeCloseTo(30.00, 2);
    expect(result.clientSecret).toBe('pi_test_secret_123');
  });
});
