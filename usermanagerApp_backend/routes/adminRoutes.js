const express = require('express');
const router = express.Router();
const Admin = require('../models/Admin');

// 🧩 API thêm admin (dùng để test trong MongoDB Compass)
router.post('/add', async (req, res) => {
  try {
    const { name, password } = req.body;
    const newAdmin = new Admin({ name, password });
    await newAdmin.save();
    res.status(201).json({ message: 'Admin created successfully', admin: newAdmin });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 🔐 API đăng nhập admin
router.post('/login', async (req, res) => {
  try {
    const { name, password } = req.body;
    const admin = await Admin.findOne({ name });

    if (!admin) {
      return res.status(401).json({ message: 'Admin not found' });
    }

    if (admin.password !== password) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    res.json({ message: 'Admin login successful' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
