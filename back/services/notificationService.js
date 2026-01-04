// services/notificationService.js
const Notification = require('../models/Notification');

class NotificationService {
  // Create a notification
  static async createNotification({ userId, title, message, type = 'order', data = {} }) {
    try {
      const notification = new Notification({
        userId,
        title,
        message,
        type,
        data,
        read: false
      });
      
      await notification.save();
      
      // Here you can add real-time notification (Socket.io, Firebase, etc.)
      // Example: this.emitRealTimeNotification(userId, notification);
      
      return notification;
    } catch (err) {
      console.error('Create notification error:', err);
      return null;
    }
  }
  
  // Create order status notification
  static async createOrderStatusNotification(userId, orderId, oldStatus, newStatus) {
    const statusMessages = {
      'pending': 'pending',
      'processing': 'being processed',
      'ready': 'ready for pickup',
      'shipped': 'shipped',
      'delivered': 'delivered',
      'cancelled': 'cancelled'
    };
    
    const title = 'Order Status Update';
    const message = `Your order #${orderId.toString().slice(-6)} has been marked as ${statusMessages[newStatus] || newStatus}.`;
    
    return await this.createNotification({
      userId,
      title,
      message,
      type: 'order',
      data: {
        orderId,
        oldStatus,
        newStatus
      }
    });
  }
  
  // Order ready notification (specific for pending → ready)
  static async createOrderReadyNotification(userId, orderId) {
    const title = 'Order Ready! 🎉';
    const message = `Your order #${orderId.toString().slice(-6)} is now ready for pickup!`;
    
    return await this.createNotification({
      userId,
      title,
      message,
      type: 'order',
      data: {
        orderId,
        status: 'ready',
        action: 'pickup'
      }
    });
  }
  
  // Get user notifications
  static async getUserNotifications(userId, options = {}) {
    const { limit = 50, skip = 0, unreadOnly = false } = options;
    
    const query = { userId };
    if (unreadOnly) {
      query.read = false;
    }
    
    return await Notification.find(query)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit);
  }
  
  // Mark notifications as read
  static async markNotificationsAsRead(userId, notificationIds = []) {
    if (notificationIds.length === 0) {
      // Mark all as read
      return await Notification.updateMany(
        { userId, read: false },
        { read: true, readAt: new Date() }
      );
    }
    
    return await Notification.updateMany(
      { _id: { $in: notificationIds }, userId },
      { read: true, readAt: new Date() }
    );
  }
}

module.exports = NotificationService;