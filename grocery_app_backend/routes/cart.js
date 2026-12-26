// routes/cart.js
const express = require('express');
const Cart = require('../models/Cart');
const requireAuth = require('../middleware/requireAuth');
const router = express.Router();

// Every cart route needs a login, and only ever touches the logged-in user's own cart
router.use(requireAuth);

// Get the logged-in user's cart
router.get('/', async (req, res) => {
    try {
        const cart = await Cart.findOne({ userId: req.userId }).populate('items.productId');
        if (!cart) return res.json({ items: [] });
        res.json(cart);
    } catch (error) {
        res.status(500).send('Server Error');
    }
});

// Add item to cart
router.post('/add', async (req, res) => {
    const { userId } = req;
    const { productId, quantity } = req.body;
    try {
        let cart = await Cart.findOne({ userId });

        if (cart) {
            // Cart exists for user
            const itemIndex = cart.items.findIndex(p => p.productId == productId);

            if (itemIndex > -1) {
                // Product exists in the cart, update the quantity
                let productItem = cart.items[itemIndex];
                productItem.quantity += quantity;
                cart.items[itemIndex] = productItem;
            } else {
                // Product does not exist in cart, add new item
                cart.items.push({ productId, quantity });
            }
            cart = await cart.save();
            return res.status(201).send(cart);
        } else {
            // No cart for user, create new cart
            const newCart = await Cart.create({
                userId,
                items: [{ productId, quantity }]
            });
            return res.status(201).send(newCart);
        }
    } catch (err) {
        res.status(500).send("Something went wrong");
    }
});


// Remove item from cart
router.post('/remove', async (req, res) => {
    const { userId } = req;
    const { productId } = req.body;
    try {
        let cart = await Cart.findOne({ userId });
        if (!cart) return res.status(404).send("Cart not found");

        cart.items = cart.items.filter(item => item.productId.toString() !== productId);
        await cart.save();
        res.status(200).send(cart);
    } catch (error) {
        res.status(500).send("Something went wrong");
    }
});


module.exports = router;