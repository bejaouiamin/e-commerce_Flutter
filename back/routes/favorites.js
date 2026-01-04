const express = require('express');
const router = express.Router();
const User = require('../models/User');

// Get user favorites
router.get('/', async (req, res) => {
  const user = await User.findById(req.user.id).populate('favorites');
  res.json(user.favorites);
});

// Add favorite
router.post('/', async (req, res) => {
  const { productId } = req.body;
  const user = await User.findById(req.user.id);
  if (!user.favorites.includes(productId)) {
    user.favorites.push(productId);
    await user.save();
  }
  res.json(user.favorites);
});

// Remove favorite
router.delete('/:productId', async (req, res) => {
  const user = await User.findById(req.user.id);
  user.favorites = user.favorites.filter(id => id != req.params.productId);
  await user.save();
  res.json(user.favorites);
});

module.exports = router;
