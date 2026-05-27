const redis = require("redis");

class RedisService {
  constructor() {
    this.client = null;
    this.subscriber = null;
  }

  async connect() {
    this.client = redis.createClient({
      host: process.env.REDIS_HOST || "localhost",
      port: process.env.REDIS_PORT || 6379,
      db: process.env.REDIS_DB || 1,
    });

    this.subscriber = this.client.duplicate();

    await this.client.connect();
    await this.subscriber.connect();

    console.log("✓ Redis connected");
  }

  // Presence tracking
  async setUserPresence(userId, data, ttl = 30) {
    const key = `presence:${userId}`;
    const value = JSON.stringify({
      userId,
      socketId: data.socketId,
      lastSeen: new Date().toISOString(),
      taskId: data.taskId || null,
      workspaceId: data.workspaceId || null,
    });
    await this.client.setEx(key, ttl, value);
  }

  async removeUserPresence(userId) {
    await this.client.del(`presence:${userId}`);
  }

  async getUserPresence(userId) {
    const data = await this.client.get(`presence:${userId}`);
    return data ? JSON.parse(data) : null;
  }

  async getWorkspacePresence(workspaceId) {
    const keys = await this.client.keys('presence:*');
    const users = [];
    
    for (const key of keys) {
      const data = await this.client.get(key);
      const presence = JSON.parse(data);
      if (presence.workspaceId === workspaceId) {
        users.push(presence);
      }
    }
    
    return users;
  }

  // Pub/Sub for cross-server communication
  initPubSub(io) {
    this.subscriber.subscribe('task:updates', (message) => {
      const event = JSON.parse(message);
      io.to(`project:${event.projectId}`).emit('task:updated', event);
    });

    this.subscriber.subscribe('task:created', (message) => {
      const event = JSON.parse(message);
      io.to(`project:${event.projectId}`).emit('task:created', event);
    });

    this.subscriber.subscribe('comment:created', (message) => {
      const event = JSON.parse(message);
      io.to(`task:${event.taskId}`).emit('comment:created', event);
    });
  }

  async publishTaskUpdate(event) {
    await this.client.publish('task:updates', JSON.stringify(event));
  }

  async publishTaskCreated(event) {
    await this.client.publish('task:created', JSON.stringify(event));
  }

  async publishCommentCreated(event) {
    await this.client.publish('comment:created', JSON.stringify(event));
  }

  async disconnect() {
    if (this.client) {
      await this.client.quit();
      await this.subscriber.quit();
    }
  }
}

module.exports = new RedisService();
