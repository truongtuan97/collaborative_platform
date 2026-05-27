const redisService = require("../services/redisService");

const axios = require("axios");

class TaskHandler {
  setup(io, socket) {
    // Join project room
    socket.on("join:project", async (data) => {
      const { projectId, taskId, workspaceId } = data;

      socket.join(`project:${projectId}`);
      socket.join(`task:${taskId}`);

      // Update presence
      await redisService.setUserPresence(socket.userId, {
        socketId: socket.id,
        taskId,
        workspaceId,
        joinedAt: new Date().toISOString(),
      });

      // Broadcast presence update
      const presence = await redisService.getWorkspacePresence(workspaceId);
      io.to(`workspace:${workspaceId}`).emit("presence:updated", {
        users: presence,
        timestamp: new Date().toISOString(),
      });

      socket.emit("presence:synced", {
        users: presence,
      });
    });

    // Leave project
    socket.on("leave:project", async (data) => {
      const { projectId, taskId, workspaceId } = data;
      socket.leave(`project:${projectId}`);
      socket.leave(`task:${taskId}`);

      await redisService.removeUserPresence(socket.userId);

      const presence = await redisService.getWorkspacePresence(workspaceId);
      io.to(`workspace:${workspaceId}`).emit("presence:updated", {
        users: presence,
      });
    });

    // Task update from client (optimistic update)
    socket.on("task:update", async (data) => {
      const { taskId, updates } = data;

      try {
        // Update via Rails API
        const response = await axios.patch(
          `${process.env.RAILS_API_URL}/api/tasks/${taskId}`,
          { task: updates },
          {
            headers: {
              Authorization: `Bearer ${socket.handshake.auth.token}`,
              "Content-Type": "application/json",
            },
            timeout: process.env.RAILS_API_TIMEOUT,
          },
        );

        const updatedTask = response.data;

        // Broadcast to all clients in project
        const projectId = updatedTask.project_id;
        io.to(`project:${projectId}`).emit("task:updated", {
          task: updatedTask,
          updatedBy: socket.userId,
          timestamp: new Date().toISOString(),
        });

        // Publish to Redis for other servers
        await redisService.publishTaskUpdate({
          taskId,
          task: updatedTask,
          updatedBy: socket.userId,
          projectId,
          timestamp: new Date().toISOString(),
        });

        socket.emit("task:update:success", {
          taskId,
          task: updatedTask,
        });
      } catch (error) {
        console.error("Task update error:", error.message);
        socket.emit("task:update:error", {
          taskId,
          error: error.response?.data?.error || error.message,
        });
      }
    });

    // Comment created
    socket.on("comment:create", async (data) => {
      const { taskId, content } = data;

      try {
        const response = await axios.post(
          `${process.env.RAILS_API_URL}/api/tasks/${taskId}/comments`,
          { comment: { content } },
          {
            headers: {
              Authorization: `Bearer ${socket.handshake.auth.token}`,
            },
          },
        );

        const comment = response.data;

        io.to(`task:${taskId}`).emit("comment:created", {
          comment,
          createdBy: socket.userId,
          timestamp: new Date().toISOString(),
        });

        await redisService.publishCommentCreated({
          taskId,
          comment,
          createdBy: socket.userId,
          timestamp: new Date().toISOString(),
        });

        socket.emit("comment:create:success", { comment });
      } catch (error) {
        console.error("Comment create error:", error.message);
        socket.emit("comment:create:error", {
          taskId,
          error: error.message,
        });
      }
    });
  }
}

module.exports = new TaskHandler();
