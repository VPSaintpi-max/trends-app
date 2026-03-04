const express = require('express');
const { createClient } = require('@supabase/supabase-js');
const { OrderService } = require('../services/OrderService');
const router = express.Router();
const orderService = new OrderService();

// POST /orders/payment-intent
router.post('/payment-intent', async (req, res) => {
  const { items, userId } = req.body;
  if (!items || !Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ error: 'items array is required' });
  }
  try {
    const result = await orderService.createPaymentIntent(items, userId);
    res.json(result);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /orders/:userId
router.get('/:userId', async (req, res) => {
  try {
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
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
