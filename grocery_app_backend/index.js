// index.js
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

// Import routes
const authRoutes = require('./routes/auth');
const productRoutes = require('./routes/products');
const cartRoutes = require('./routes/cart');
const Product = require('./models/Product'); // To insert sample data

const app = express();
app.use(cors());
app.use(express.json()); // Middleware to parse JSON bodies

// DB Connection
const MONGO_URI = 'mongodb://localhost:27017/'; // Local MongoDB connection
mongoose.connect(MONGO_URI, { useNewUrlParser: true, useUnifiedTopology: true })
    .then(() => {
        console.log('MongoDB Connected');
        addSampleProducts(); // Function to add sample data
    })
    .catch(err => console.log(err));

// Use Routes
app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/cart', cartRoutes);

// Function to add sample products to the database if they don't exist
const addSampleProducts = async () => {
    try {
        const count = await Product.countDocuments();
        if (count === 0) {
            console.log("No products found, adding sample products...");
            const sampleProducts = [
                { name: 'Apples', price: 1.20, imageUrl: 'https://via.placeholder.com/150/FF0000/FFFFFF?Text=Apple' },
                { name: 'Bananas', price: 0.80, imageUrl: 'https://via.placeholder.com/150/FFFF00/000000?Text=Banana' },
                { name: 'Milk', price: 2.50, imageUrl: 'https://via.placeholder.com/150/FFFFFF/000000?Text=Milk' },
                { name: 'Bread', price: 2.00, imageUrl: 'https://via.placeholder.com/150/DEB887/FFFFFF?Text=Bread' },
                { name: 'Eggs', price: 3.00, imageUrl: 'https://via.placeholder.com/150/F5F5DC/000000?Text=Eggs' },
                { name: 'Apples', price: 1.20, imageUrl: 'https://via.placeholder.com/150/FF0000/FFFFFF?Text=Apple' },
                { name: 'Apples', price: 1.20, imageUrl: 'https://via.placeholder.com/150/FF0000/FFFFFF?Text=Apple' },
            ];
            await Product.insertMany(sampleProducts);
            console.log("Sample products added!");
        }
    } catch (error) {
        console.error("Error adding sample products:", error);
    }
};

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));