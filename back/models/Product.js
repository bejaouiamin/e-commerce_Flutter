const mongoose = require('mongoose');

const ProductSchema = new mongoose.Schema({
  name: { type: String, required: true },
  description: String,
  price: { type: Number, required: true },
  imageUrl: String,
  category: String,
  rating: { type: Number, default: 0 },
  reviewCount: { type: Number, default: 0 },
  features: [String],
  dimensions: String,
  material: String,
  imageUrls: [String]
});

module.exports = mongoose.model('Product', ProductSchema);
