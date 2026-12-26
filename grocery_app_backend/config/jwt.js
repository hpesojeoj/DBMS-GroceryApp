// config/jwt.js
const crypto = require('crypto');

// Set JWT_SECRET to a long random string to keep users logged in across restarts.
// Without it, a new random secret is used on every start.
let secret = process.env.JWT_SECRET;
if (!secret) {
    console.warn('JWT_SECRET is not set: using a temporary secret, so users must log in again after each restart.');
    secret = crypto.randomBytes(32).toString('hex');
}

module.exports = { JWT_SECRET: secret };
