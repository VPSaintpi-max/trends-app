const express = require('express');
const router = express.Router();

router.post('/stripe', (req, res) => res.json({ received: true }));

module.exports = router;
