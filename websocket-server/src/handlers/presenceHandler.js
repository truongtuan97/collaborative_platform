const redisService = require("../services/redisService");

class PresenceHandler {
  setup(io, socket) {
    // User joins workspace
    socket.on("presence:join", async (data) => {
      const { workspaceId } = data;

      socket.join(`workspace:${workspaceId}`);

      // Set user presence in Redis (30 second TTL)
      await redisService.setUserPresence(
        socket.userId,
        {
          socketId: socket.id,
          workspaceId,
          email: socket.userEmail,
          joinedAt: new Date().toISOString(),
        },
        30,
      );

      // Get all online users
      const presence = await redisService.getWorkspacePresence(workspaceId);

      // Broadcast to all users in workspace
      io.to(`workspace:${workspaceId}`).emit("presence:updated", {
        users: presence,
        timestamp: new Date().toISOString(),
      });

      // Send current user the synced list
      socket.emit("presence:synced", { users: presence });
    });

    // User viewing a specific task
    socket.on("task:viewing", async (data) => {
      const { taskId, workspaceId } = data;

      // Update presence with current task
      const presenceData = {
        socketId: socket.id,
        workspaceId,
        taskId,
        email: socket.userEmail,
        viewingTask: true,
        timestamp: new Date().toISOString(),
      };

      await redisService.setUserPresence(socket.userId, presenceData, 30);

      // Notify others in workspace
      const presence = await redisService.getWorkspacePresence(workspaceId);
      io.to(`workspace:${workspaceId}`).emit("presence:updated", {
        users: presence,
      });
    });

    // User stops viewing task
    socket.on("task:stop-viewing", async (data) => {
      const { workspaceId } = data;

      const presenceData = {
        socketId: socket.id,
        workspaceId,
        email: socket.userEmail,
        viewingTask: false,
      };

      await redisService.setUserPresence(socket.userId, presenceData, 30);

      const presence = await redisService.getWorkspacePresence(workspaceId);
      io.to(`workspace:${workspaceId}`).emit("presence:updated", {
        users: presence,
      });
    });
  }

  async handleDisconnect(io, socket) {
    // Clean up presence
    await redisService.removeUserPresence(socket.userId);
  }
}

module.exports = new PresenceHandler();
