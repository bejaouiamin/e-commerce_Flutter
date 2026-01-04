// backend/seedNotifications.js
const mongoose = require('mongoose');
const Notification = require('./models/Notification');

const seedNotifications = async () => {
  try {
    // Connect to MongoDB
    await mongoose.connect('mongodb://localhost:27017/flutter_backend', {
      useNewUrlParser: true,
      useUnifiedTopology: true,
    });

    // Clear existing notifications
    await Notification.deleteMany({});

    // Create test notifications
    const testNotifications = [
      {
        userId: '694fcc59cfbddab0f6e78c1c', // Use an actual user ID from your database
        title: 'Order Confirmed',
        message: 'Your order #ORD123 has been confirmed and is being processed.',
        type: 'order',
        data: { orderId: new mongoose.Types.ObjectId() },
        read: false,
      },
      {
        userId: '694fcc59cfbddab0f6e78c1c',
        title: 'Order Ready for Pickup',
        message: 'Your order #ORD456 is now ready for pickup!',
        type: 'order',
        data: { orderId: new mongoose.Types.ObjectId() },
        read: false,
      },
      {
        userId: 'test-user-id-123',
        title: 'Special Promotion',
        message: 'Get 20% off on all items this weekend!',
        type: 'promotion',
        read: true,
        readAt: new Date(),
      },
      {
        userId: 'test-user-id-123',
        title: 'System Maintenance',
        message: 'The app will be down for maintenance on Sunday 2 AM to 4 AM.',
        type: 'system',
        read: false,
      },
      {
        userId: 'test-user-id-123',
        title: 'Payment Failed',
        message: 'Your recent payment failed. Please update your payment method.',
        type: 'alert',
        data: { orderId: new mongoose.Types.ObjectId() },
        read: false,
      },
    ];

    await Notification.insertMany(testNotifications);
    console.log('✅ Test notifications seeded successfully!');
    console.log('Total notifications:', testNotifications.length);

    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding notifications:', error);
    process.exit(1);
  }
};

seedNotifications();