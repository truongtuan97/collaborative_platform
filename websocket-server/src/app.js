const express = require("express");
const { createServer } = require("http");
const { Server } = require("socket.io");
const cors = require("cors");

require("dotenv").config();

const redisServer = require("./services/redisService.js");
const auth = require("./middleware/auth.js");
const taskHandler = require("./handlers/taskHandler.js");
const presenceHandler = require("./handlers/presenceHandler.js");
const typingHandler = require("./handlers/typingHandler.js");

const app = express();
const httpServer = createServer(app);
const io = new Server(httpServer, {
  cosrs: {
    origin: process.env.CORS_ORIGIN || "*",
    methods: ["GET", "POST"],
  },
  transports: ["websocket", "polling"],
  pingInterval: 25000,
  pingTimeout: 60000,
});

// Middleware
app.use(cors());
app.use(express.json());

// Health check
app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
  });
});

// Socket.io middleware for authentication
io.use(auth.authenticateSocket);

// Connection handling
io.on("connection", (socket) => {
  console.log(`User ${socket.userId} connected: ${socket.id}`);

  // Setup handlers for each socket
  taskHandler.setup(io, socket);
  presenceHandler.setup(io, socket);
  typingHandler.setup(io, socket);

  // Disconnect handling
  socket.on("disconnect", async () => {
    console.log(`User ${socket.userId} disconnected: ${socket.id}`);
    await presenceHandler.handleDisconnect(io, socket);
  });
});

// Initialize Redis Pub/Sub for cross-server messaging
redisService.initPubSub(io);

const PORT = process.env.PORT || 4000;
httpServer.listen(PORT, () => {
  console.log(`WebSocket server listening on port ${PORT}`);
});

module.exports = { app, io };
