import express from 'express';
import cors from 'cors';
import * as dotenv from 'dotenv';
dotenv.config();
import path from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

// Import routes
import uploadRoute from './routes/upload.js';
import schemaRoute from './routes/schema.js';
import queryRoute from './routes/query.js';
import sessionsRoute from './routes/sessions.js';

// Import middleware
import { clerkAuth } from './middleware/auth.js';
import errorHandler from './middleware/errorHandler.js';



const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 5000;

// Create required directories
const dirs = ['uploads', 'databases'];
dirs.forEach(dir => {
  const dirPath = path.join(__dirname, dir);
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
});

// Middleware
app.use(cors({
  origin: process.env.CORS_ORIGIN || 'http://localhost:8080',
  credentials: true
}));
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Logging middleware
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// Health check (no auth required)
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV
  });
});

// Protected routes (require Clerk authentication)
app.use('/api/upload-sql', clerkAuth, uploadRoute);
app.use('/api/schema', clerkAuth, schemaRoute);
app.use('/api/query', clerkAuth, queryRoute);
app.use('/api/sessions', clerkAuth, sessionsRoute);

// Download endpoint for exports
app.get('/api/download/:sessionId/:format', clerkAuth, async (req, res) => {
  const { sessionId, format } = req.params;
  // Implementation in query route
  res.json({ message: 'Download endpoint - implement as needed' });
});

// Error handling
app.use(errorHandler);

// 404 handler
app.use((req, res) => {
  res.status(404).json({ 
    status: 'error', 
    message: 'Route not found' 
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📊 Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`🔐 Clerk authentication enabled`);
  console.log(`🤖 OpenAI integration active`);
});

export default app;
