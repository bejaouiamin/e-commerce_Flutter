// controllers/notificationController.js
const Notification = require('../models/Notification');

// Get all notifications for user
exports.getNotifications = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { page = 1, limit = 20, unreadOnly = false } = req.query;
    
    const query = { userId };
    
    // Filter by unread if requested
    if (unreadOnly === 'true') {
      query.read = false;
    }
    
    const skip = (parseInt(page) - 1) * parseInt(limit);
    
    const notifications = await Notification.find(query)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(parseInt(limit));
    
    // Get counts
    const total = await Notification.countDocuments({ userId });
    const unreadCount = await Notification.countDocuments({ 
      userId, 
      read: false 
    });
    
    res.json({
      success: true,
      notifications,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / parseInt(limit))
      },
      unreadCount
    });
  } catch (err) {
    console.error('Get notifications error:', err);
    res.status(500).json({ 
      success: false, 
      message: 'Server error while fetching notifications.' 
    });
  }
};

// Mark notification as read
exports.markAsRead = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { id } = req.params;
    
    const notification = await Notification.findOneAndUpdate(
      { _id: id, userId },
      { 
        read: true,
        readAt: new Date()
      },
      { new: true }
    );
    
    if (!notification) {
      return res.status(404).json({ 
        success: false, 
        message: 'Notification not found' 
      });
    }
    
    res.json({
      success: true,
      message: 'Notification marked as read',
      notification
    });
  } catch (err) {
    console.error('Mark as read error:', err);
    
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ 
        success: false, 
        message: 'Invalid notification ID' 
      });
    }
    
    res.status(500).json({ 
      success: false, 
      message: 'Server error.' 
    });
  }
};

// Mark all notifications as read
exports.markAllAsRead = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    
    const result = await Notification.updateMany(
      { userId, read: false },
      { 
        read: true,
        readAt: new Date()
      }
    );
    
    res.json({
      success: true,
      message: `Marked ${result.modifiedCount} notifications as read`
    });
  } catch (err) {
    console.error('Mark all as read error:', err);
    res.status(500).json({ 
      success: false, 
      message: 'Server error.' 
    });
  }
};

// Delete a notification
exports.deleteNotification = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { id } = req.params;
    
    const notification = await Notification.findOneAndDelete({ 
      _id: id, 
      userId 
    });
    
    if (!notification) {
      return res.status(404).json({ 
        success: false, 
        message: 'Notification not found' 
      });
    }
    
    res.json({
      success: true,
      message: 'Notification deleted'
    });
  } catch (err) {
    console.error('Delete notification error:', err);
    
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ 
        success: false, 
        message: 'Invalid notification ID' 
      });
    }
    
    res.status(500).json({ 
      success: false, 
      message: 'Server error.' 
    });
  }
};

// Delete all notifications
exports.deleteAllNotifications = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    
    const result = await Notification.deleteMany({ userId });
    
    res.json({
      success: true,
      message: `Deleted ${result.deletedCount} notifications`
    });
  } catch (err) {
    console.error('Delete all notifications error:', err);
    res.status(500).json({ 
      success: false, 
      message: 'Server error.' 
    });
  }
};

// Get unread count
exports.getUnreadCount = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    
    const count = await Notification.countDocuments({ 
      userId, 
      read: false 
    });
    
    res.json({
      success: true,
      unreadCount: count
    });
  } catch (err) {
    console.error('Get unread count error:', err);
    res.status(500).json({ 
      success: false, 
      message: 'Server error.' 
    });
  }
};