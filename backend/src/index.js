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
