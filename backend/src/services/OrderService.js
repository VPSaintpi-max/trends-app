const Stripe = require('stripe');
const { createClient } = require('@supabase/supabase-js');

class OrderService {
  constructor() {
    this.stripe = new Stripe(process.env.STRIPE_SECRET_KEY || 'sk_test_placeholder');
    if (process.env.SUPABASE_URL && process.env.SUPABASE_SERVICE_KEY) {
      this.supabase = createClient(
        process.env.SUPABASE_URL,
        process.env.SUPABASE_SERVICE_KEY
      );
    }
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
