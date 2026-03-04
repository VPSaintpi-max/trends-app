const express = require('express');
const Stripe = require('stripe');
const { OrderService } = require('../services/OrderService');
const router = express.Router();
const orderService = new OrderService();

router.post('/stripe', async (req, res) => {
  const sig = req.headers['stripe-signature'];
  const stripe = new Stripe(process.env.STRIPE_SECRET_KEY || 'sk_test_placeholder');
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
