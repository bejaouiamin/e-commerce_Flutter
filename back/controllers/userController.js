const User = require('../models/User');

exports.getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: 'Server error.' });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const userId = req.user.id || req.userId;
    const { username, email, password } = req.body;

    // Basic validation
    if (!username && !email && !password) {
      return res.status(400).json({ message: 'At least one field is required to update.' });
    }

    const updates = {};

    // If email provided, ensure not used by another user
    if (email) {
      const existingEmail = await User.findOne({ email, _id: { $ne: userId } });
      if (existingEmail) {
        return res.status(400).json({ message: 'Email already in use by another account.' });
      }
      updates.email = email;
    }

    // If username provided, ensure not used by another user
    if (username) {
      const existingUsername = await User.findOne({ username, _id: { $ne: userId } });
      if (existingUsername) {
        return res.status(400).json({ message: 'Username already taken.' });
      }
      updates.username = username;
    }

    // If password provided, hash it
    if (password) {
      const bcrypt = require('bcryptjs');
      const hashed = await bcrypt.hash(password, 10);
      updates.password = hashed;
    }

    const user = await User.findByIdAndUpdate(userId, { $set: updates }, { new: true }).select('-password');

    res.json({ message: 'Profile updated successfully.', user });
  } catch (err) {
    console.error('Update profile error:', err);
    res.status(500).json({ message: 'Server error.' });
  }
};
