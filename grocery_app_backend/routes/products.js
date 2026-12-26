// routes/products.js
const express = require('express');
const Product = require('../models/Product');
const requireAuth = require('../middleware/requireAuth');
const router = express.Router();

// Get all products
router.get('/', async (req, res) => {
    try {
        const products = await Product.find();
        res.json(products);
    } catch (error) {
        res.status(500).send('Server error');
    }
});

// --- NEW ROUTE TO ADD A PRODUCT (login required) ---
router.post('/', requireAuth, async (req, res) => {
    const { name, price, imageUrl } = req.body;

    // Basic validation
    if (!name || !price || !imageUrl) {
        return res.status(400).json({ message: 'Please enter all fields' });
    }

    const newProduct = new Product({
        name,
        price,
        imageUrl
    });

    try {
        const product = await newProduct.save();
        res.status(201).json(product); // 201 status means "Created"
    } catch (error) {
        res.status(500).json({ message: 'Server error while adding product' });
    }
});
// --- END OF NEW ROUTE ---

module.exports = router;