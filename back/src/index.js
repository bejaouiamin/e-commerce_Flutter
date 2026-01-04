require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const authRoutes = require('../routes/auth');
const userRoutes = require('../routes/user');
const productRoutes = require('../routes/product');
const cartRoutes = require('../routes/cart');
const favoritesRoutes = require('../routes/favorites');
const reviewRoutes = require('../routes/review');
const searchRoutes = require('../routes/search');
const ordersRoutes = require('../routes/orders');
const notificationRoutes = require('../routes/notification');
const app = express();

app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/user', userRoutes);
app.use('/api/products', productRoutes);
app.use('/api/cart', cartRoutes);
app.use('/api/favorites', favoritesRoutes);
app.use('/api/reviews', reviewRoutes);
app.use('/api/search', searchRoutes);
app.use('/api/orders', ordersRoutes);
app.use('/api/notifications', notificationRoutes);


const PORT = process.env.PORT || 5000;

mongoose.connect(process.env.MONGO_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true
}).then(() => {
  app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
}).catch(err => console.error(err));
