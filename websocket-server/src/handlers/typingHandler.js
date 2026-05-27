const redisService = require('../services/redisService');

class TypingHandler {
  constructor() {
    this.typingTimers = new Map();
  }

  setup(io, socket) {
    // User started typing
    socket.on('typing:start', async (data) => {
      const { taskId, workspaceId } = data;

      // Set typing indicator with 3 second TTL
      const key = `typing:${taskId}:${socket.userId}`;
      await redisService.setUserPresence(
        `typing:${taskId}:${socket.userId}`,
        {
          userId: socket.userId,
          email: socket.userEmail,
          taskId,
          startedAt: new Date().toISOString()
        },
        3  // 3 second TTL
      );

      // Emit to other users in task
      socket.to(`task:${taskId}`).emit('typing:active', {
        userId: socket.userId,
        email: socket.userEmail,
        taskId
      });

      // Clear existing timer for this socket
      if (this.typingTimers.has(socket.id)) {
        clearTimeout(this.typingTimers.get(socket.id));
      }

      // Auto-clear after inactivity
      const timer = setTimeout(() => {
        socket.emit('typing:stop');
      }, 3000);

      this.typingTimers.set(socket.id, timer);
    });

    // User stopped typing
    socket.on('typing:stop', async (data) => {
      const { taskId } = data;

      // Clear timer
      if (this.typingTimers.has(socket.id)) {
        clearTimeout(this.typingTimers.get(socket.id));
        this.typingTimers.delete(socket.id);
      }

      // Emit to others
      socket.to(`task:${taskId}`).emit('typing:inactive', {
        userId: socket.userId,
        taskId
      });
    });
  }
}

module.exports = new TypingHandler();