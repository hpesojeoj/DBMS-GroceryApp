// middleware/requireAuth.js
const jwt = require('jsonwebtoken');
const { JWT_SECRET } = require('../config/jwt');

// Only lets a request through if it has a valid "Authorization: Bearer <token>" header.
// The logged-in user's ID is then available as req.userId.
module.exports = (req, res, next) => {
    const [scheme, token] = (req.headers.authorization || '').split(' ');
    if (scheme.toLowerCase() !== 'bearer' || !token) {
        return res.status(401).json({ message: 'Please log in' });
    }

    try {
        req.userId = jwt.verify(token, JWT_SECRET, { algorithms: ['HS256'] }).userId;
    } catch (error) {
        return res.status(401).json({ message: 'Your session is no longer valid, please log in again' });
    }
    next();
};
