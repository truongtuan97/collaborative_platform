const jwt = require('jsonwebtoken');

class AuthMiddleware {
  authenticateSocket(socket, next) {
    const token = socket.handshake.auth.token || socket.handshake.query.token;

    if (!token) {
      return next(new Error('No token provided'));
    }

    try {
      const decoded = jwt.verify(
        token,
        process.env.JWT_SECRET_KEY
      );
      socket.userId = decoded.user_id;
      socket.userEmail = decoded.email;
      next();
    } catch (error) {
      console.error('Auth error:', error.message);
      next(new Error('Invalid token'));
    }
  }
}

module.exports = new AuthMiddleware();