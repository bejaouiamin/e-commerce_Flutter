const express = require('express');
const router = express.Router();
const Cart = require('../models/Cart');
const authMiddleware = require('../middleware/authMiddleware'); // Add this line

// Apply auth middleware to all cart routes
router.use(authMiddleware);

// Helper function to get or create cart for a specific user
const getOrCreateCart = async (userId) => {
  if (!userId) {
    throw new Error('User ID is required to access cart');
  }
  
  let cart = await Cart.findOne({ userId: userId });
  
  if (!cart) {
    cart = new Cart({
      userId: userId,
      items: []
    });
    await cart.save();
    console.log('Created new cart for user:', userId);
  }
  
  return cart;
};

// GET cart - Get all cart items for authenticated user
router.get('/', async (req, res) => {
  try {
    const userId = req.user.id; // Get user ID from auth middleware
    const cart = await getOrCreateCart(userId);
    
    console.log(`GET /cart - User: ${userId}, Items:`, cart.items);
    res.json(cart.items);
    
  } catch (error) {
    console.error('GET cart error:', error);
    res.status(500).json({ error: 'Server error', details: error.message });
  }
});

// POST add to cart - Add or update item for authenticated user
router.post('/', async (req, res) => {
  try {
    const userId = req.user.id; // Get user ID from auth middleware
    const { productId, quantity } = req.body;
    
    console.log(`POST /cart - User: ${userId}, Request body:`, req.body);
    
    // Validation
    if (!productId) {
      return res.status(400).json({ error: 'productId is required' });
    }
    
    const qty = Number(quantity) || 1;
    if (isNaN(qty) || qty < 1) {
      return res.status(400).json({ error: 'Quantity must be a positive number' });
    }
    
    const cart = await getOrCreateCart(userId);
    
    // Check if product already exists in cart
    const existingItemIndex = cart.items.findIndex(
      item => item.productId === productId
    );
    
    if (existingItemIndex >= 0) {
      // Update quantity if item exists
      cart.items[existingItemIndex].quantity += qty;
      console.log(`Updated quantity for ${productId}: ${cart.items[existingItemIndex].quantity}`);
    } else {
      // Add new item
      cart.items.push({
        productId: productId,
        quantity: qty
      });
      console.log(`Added new product: ${productId} with quantity: ${qty}`);
    }
    
    await cart.save();
    
    console.log('Updated cart:', cart.items);
    res.status(201).json(cart.items);
    
  } catch (error) {
    console.error('POST cart error:', error);
    res.status(500).json({ error: 'Server error', details: error.message });
  }
});

// PUT update quantity - Update specific item quantity for authenticated user
router.put('/:productId', async (req, res) => {
  try {
    const userId = req.user.id; // Get user ID from auth middleware
    const { productId } = req.params;
    const { quantity } = req.body;
    
    console.log(`PUT /cart/${productId} - User: ${userId}`, req.body);
    
    // Validation
    const qty = Number(quantity);
    if (isNaN(qty) || qty < 1) {
      return res.status(400).json({ error: 'Quantity must be a positive number' });
    }
    
    const cart = await getOrCreateCart(userId);
    
    // Find the item
    const itemIndex = cart.items.findIndex(
      item => item.productId === productId
    );
    
    if (itemIndex === -1) {
      return res.status(404).json({ error: 'Product not found in cart' });
    }
    
    // Update quantity
    cart.items[itemIndex].quantity = qty;
    await cart.save();
    
    console.log(`Updated ${productId} quantity to: ${qty}`);
    console.log('Cart after update:', cart.items);
    res.json(cart.items);
    
  } catch (error) {
    console.error('PUT cart error:', error);
    res.status(500).json({ error: 'Server error', details: error.message });
  }
});

// DELETE remove item - Remove specific item from cart for authenticated user
router.delete('/:productId', async (req, res) => {
  try {
    const userId = req.user.id; // Get user ID from auth middleware
    const { productId } = req.params;
    
    console.log(`DELETE /cart/${productId} - User: ${userId}`);
    
    const cart = await getOrCreateCart(userId);
    
    // Check if item exists
    const itemExists = cart.items.some(item => item.productId === productId);
    if (!itemExists) {
      return res.status(404).json({ error: 'Product not found in cart' });
    }
    
    // Remove the item
    cart.items = cart.items.filter(item => item.productId !== productId);
    await cart.save();
    
    console.log(`Removed ${productId} from cart`);
    console.log('Cart after removal:', cart.items);
    res.json(cart.items);
    
  } catch (error) {
    console.error('DELETE cart error:', error);
    res.status(500).json({ error: 'Server error', details: error.message });
  }
});

// DELETE clear cart - Remove all items from cart for authenticated user
router.delete('/', async (req, res) => {
  try {
    const userId = req.user.id; // Get user ID from auth middleware
    console.log(`DELETE /cart - Clearing cart for user: ${userId}`);
    
    const cart = await getOrCreateCart(userId);
    cart.items = [];
    await cart.save();
    
    console.log('Cart cleared');
    res.json([]);
    
  } catch (error) {
    console.error('Clear cart error:', error);
    res.status(500).json({ error: 'Server error', details: error.message });
  }
});

module.exports = router;