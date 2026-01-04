const mongoose = require('mongoose');
const CartItemSchema = require('./CartItem');

const ShippingSchema = new mongoose.Schema({
  fullName: { type: String, required: true },
  addressLine1: { type: String, required: true },
  addressLine2: { type: String, default: '' },
  city: { type: String, default: '' },
  state: { type: String, default: '' },
  postalCode: { type: String, default: '' },
  country: { type: String, default: '' },
  phone: { type: String }
}, { _id: false });

const orderSchema = new mongoose.Schema({
  userId: { type: String, required: true },
  items: [CartItemSchema],
  total: { 
    type: Number, 
    required: true,
    min: [0, 'Total must be a positive number']
  },
  shippingAddress: ShippingSchema,
  status: { 
    type: String, 
    enum: ['pending', 'processing', 'shipped', 'delivered', 'cancelled'], 
    default: 'pending' 
  },
  paymentMethod: { 
    type: String, 
    enum: ['card', 'cash', 'paypal', 'stripe', 'bank_transfer'], 
    default: 'card' 
  }
}, { 
  timestamps: true 
});

module.exports = mongoose.model('Order', orderSchema);