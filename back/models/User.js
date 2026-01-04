const mongoose = require('mongoose');
const CartItemSchema = require('./CartItem');

const userSchema = new mongoose.Schema({
  username: { type: String, required: true, unique: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  favorites: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Product' }],
  cart: [CartItemSchema]
}, { timestamps: true });

module.exports = mongoose.model('User', userSchema);
