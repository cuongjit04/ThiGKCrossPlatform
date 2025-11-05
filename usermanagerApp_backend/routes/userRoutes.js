const express = require('express');
const router = express.Router();
const User = require('../models/User');
const multer = require('multer');

// Multer storage configuration
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, 'uploads/');
  },
  filename: function (req, file, cb) {
    cb(null, Date.now() + '-' + file.originalname);
  }
});

const upload = multer({ storage: storage });

// === CREATE ===
router.post('/', upload.single('image'), async (req, res) => {
  try {
    const { username, email, password } = req.body;
    const image = req.file ? req.file.path : null;
    const user = new User({ username, email, password, image });
    await user.save();
    res.status(201).json(user);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// === READ (GET ALL) ===
router.get('/', async (req, res) => {
  try {
    const users = await User.find();
    res.json(users);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// === READ (GET BY ID) ===
router.get('/:id', async (req, res) => {
  try {
    const user = await User.findById(req.params.id);
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json(user);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// === UPDATE ===
router.put('/:id', upload.single('image'), async (req, res) => {
  try {
    const { username, email, password } = req.body;
    let image;
    if (req.file) {
      image = req.file.path;
    } else {
      const existingUser = await User.findById(req.params.id);
      if (existingUser) {
        image = existingUser.image;
      }
    }

    const updatedUser = await User.findByIdAndUpdate(
      req.params.id,
      { username, email, password, image },
      { new: true }
    );

    if (!updatedUser) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.json(updatedUser);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});


// === DELETE ===
router.delete('/:id', async (req, res) => {
  try {
    const deletedUser = await User.findByIdAndDelete(req.params.id);
    if (!deletedUser) {
        return res.status(404).json({ message: 'User not found' });
    }
    res.json({ message: 'User deleted successfully' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// === LOGIN ===
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email });

    if (!user) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // In a real application, you would hash and compare passwords securely
    if (user.password !== password) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    res.json(user); // Return the user object upon successful login
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
