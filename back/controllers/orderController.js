const Order = require('../models/Order');
const Cart = require('../models/Cart');
const Product = require('../models/Product');
const Notification = require('../models/Notification');

exports.updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    
    // Validate status
    const validStatuses = ['pending', 'processing', 'ready', 'shipped', 'delivered', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ 
        message: 'Invalid status', 
        validStatuses 
      });
    }
    
    const order = await Order.findById(id);
    if (!order) {
      return res.status(404).json({ message: 'Order not found' });
    }
    
    const oldStatus = order.status;
    order.status = status;
    await order.save();
    
    // Create notification for user
    if (oldStatus !== status) {
      const notification = new Notification({
        userId: order.userId,
        title: 'Order Status Update',
        message: `Your order #${order._id.toString().slice(-6)} has been updated to ${status}.`,
        type: 'order',
        data: {
          orderId: order._id,
          oldStatus,
          newStatus: status
        },
        read: false
      });
      
      await notification.save();
    }
    
    res.json({ message: 'Order status updated', order });
  } catch (err) {
    console.error('Update order status error:', err);
    res.status(500).json({ message: 'Server error.' });
  }
};

exports.createOrder = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { items, shippingAddress, paymentMethod = 'card', total } = req.body; // Added destructuring

    let orderItems = items;
    
    // If no items provided in request body, try to use the cart
    if (!Array.isArray(orderItems) || orderItems.length === 0) {
      const cart = await Cart.findOne({ userId });
      if (!cart || !cart.items.length) {
        return res.status(400).json({ message: 'No items to order' });
      }
      orderItems = cart.items;
      
      // Calculate total from cart if not provided
      if (!total && cart.total) {
        total = cart.total;
      }
    }

    // If we still have no items and user exists, try cart again
    if ((!orderItems || orderItems.length === 0) && userId) {
      const cart = await Cart.findOne({ userId });
      if (cart && cart.items.length > 0) {
        orderItems = cart.items;
        
        // Calculate total from cart if not provided
        if (!total && cart.total) {
          total = cart.total;
        }
      }
    }

    // Validate we have items
    if (!orderItems || orderItems.length === 0) {
      return res.status(400).json({ message: 'No items to order' });
    }

    // Calculate total if not provided
    let calculatedTotal = total;
    if (typeof calculatedTotal !== 'number' || calculatedTotal <= 0) {
      // Calculate total from items
      calculatedTotal = orderItems.reduce((sum, item) => {
        const price = item.price || item.product?.price || 0;
        const quantity = item.quantity || 1;
        return sum + (price * quantity);
      }, 0);
    }

    // Ensure shippingAddress shape is compatible with schema
    const shipping = {};
    if (shippingAddress && typeof shippingAddress === 'object') {
      shipping.fullName = shippingAddress.fullName || shippingAddress.name || '';
      shipping.addressLine1 = shippingAddress.addressLine1 || shippingAddress.address || '';
      shipping.addressLine2 = shippingAddress.addressLine2 || '';
      shipping.city = shippingAddress.city || '';
      shipping.state = shippingAddress.state || '';
      shipping.postalCode = shippingAddress.postalCode || shippingAddress.zipCode || '';
      shipping.country = shippingAddress.country || '';
      if (shippingAddress.phone) shipping.phone = shippingAddress.phone;
    } else {
      // If no shipping address provided, return error
      return res.status(400).json({ message: 'Shipping address is required' });
    }

    // Validate required shipping fields
    if (!shipping.fullName || !shipping.addressLine1) {
      return res.status(400).json({ 
        message: 'Full name and address line 1 are required in shipping address' 
      });
    }

    const order = new Order({
      userId,
      items: orderItems,
      total: calculatedTotal,
      shippingAddress: shipping,
      paymentMethod: paymentMethod || 'card',
      status: 'pending'
    });

    await order.save();

    // Clear user's cart after successful order
    if (userId) {
      await Cart.findOneAndDelete({ userId });
    }

    res.status(201).json({ 
      message: 'Order created successfully', 
      order: {
        id: order._id,
        total: order.total,
        status: order.status,
        items: order.items,
        shippingAddress: order.shippingAddress,
        paymentMethod: order.paymentMethod,
        createdAt: order.createdAt
      }
    });
  } catch (err) {
    console.error('Create order error:', err);
    
    // Handle validation errors
    if (err.name === 'ValidationError') {
      return res.status(400).json({ 
        message: 'Validation error', 
        errors: Object.values(err.errors).map(e => e.message) 
      });
    }
    
    res.status(500).json({ message: 'Server error while creating order.' });
  }
};

exports.getOrders = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const orders = await Order.find({ userId }).sort({ createdAt: -1 });
    
    res.json({
      count: orders.length,
      orders: orders.map(order => ({
        id: order._id,
        total: order.total,
        status: order.status,
        items: order.items,
        shippingAddress: order.shippingAddress,
        paymentMethod: order.paymentMethod,
        createdAt: order.createdAt,
        updatedAt: order.updatedAt
      }))
    });
  } catch (err) {
    console.error('Get orders error:', err);
    res.status(500).json({ message: 'Server error while fetching orders.' });
  }
};