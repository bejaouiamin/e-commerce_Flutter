const express = require('express');
const router = express.Router();
const Product = require('../models/Product');

// Search products
router.get('/', async (req, res) => {
  const { q } = req.query;
  const products = await Product.find({
    $or: [
      { name: { $regex: q, $options: 'i' } },
      { description: { $regex: q, $options: 'i' } },
      { category: { $regex: q, $options: 'i' } }
    ]
  });
  res.json(products);
});

module.exports = router;
