const express = require('express');
const router = express.Router();

router.post('/payment-intent', (req, res) => res.status(501).json({ error: 'Not implemented' }));
router.get('/:userId', (req, res) => res.json([]));

module.exports = router;
