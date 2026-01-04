const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const auth = require('../middleware/auth'); 

// Apply authentication middleware to all order routes
router.use(auth);

// Create a new order
router.post('/', orderController.createOrder);

// Get all orders for the authenticated user
router.get('/', orderController.getOrders);

// Get a specific order by ID
router.get('/:id', async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { id } = req.params;
    const Order = require('../models/Order');
    
    const order = await Order.findOne({ _id: id, userId });
    
    if (!order) {
      return res.status(404).json({ message: 'Order not found' });
    }
    
    res.json(order);
  } catch (err) {
    console.error('Get order by ID error:', err);
    
    // Handle invalid ObjectId
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ message: 'Invalid order ID' });
    }
    
    res.status(500).json({ message: 'Server error.' });
  }
});

// Update order status (for admin or specific use cases)
router.patch('/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    const userId = req.user.id || req.userId;
    const Order = require('../models/Order');
    
    // Validate status
    const validStatuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ 
        message: 'Invalid status', 
        validStatuses 
      });
    }
    
    // Find and update the order
    const order = await Order.findOneAndUpdate(
      { _id: id, userId },
      { status },
      { new: true, runValidators: true }
    );
    
    if (!order) {
      return res.status(404).json({ message: 'Order not found' });
    }
    
    res.json({ message: 'Order status updated', order });
  } catch (err) {
    console.error('Update order status error:', err);
    
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ message: 'Invalid order ID' });
    }
    
    res.status(500).json({ message: 'Server error.' });
  }
});

router.patch('/:id/status', orderController.updateOrderStatus);

// Cancel an order (user can cancel if status is pending)
router.post('/:id/cancel', async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id || req.userId;
    const Order = require('../models/Order');
    
    const order = await Order.findOne({ _id: id, userId });
    
    if (!order) {
      return res.status(404).json({ message: 'Order not found' });
    }
    
    // Only allow cancellation if order is pending
    if (order.status !== 'pending') {
      return res.status(400).json({ 
        message: `Cannot cancel order with status: ${order.status}. Only pending orders can be cancelled.` 
      });
    }
    
    order.status = 'cancelled';
    await order.save();
    
    res.json({ message: 'Order cancelled', order });
  } catch (err) {
    console.error('Cancel order error:', err);
    
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ message: 'Invalid order ID' });
    }
    
    res.status(500).json({ message: 'Server error.' });
  }
});

module.exports = router;