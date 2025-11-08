import express from 'express';
import multer from 'multer';
import { v4 as uuidv4 } from 'uuid';
import path from 'path';
import fs from 'fs/promises';
import SQLiteManager from '../utils/sqlite.js';
import EmbeddingsService from '../services/embeddings.js';

const router = express.Router();

// Configure multer
const upload = multer({
  dest: 'uploads/',
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
  fileFilter: (req, file, cb) => {
    if (file.originalname.endsWith('.sql')) {
      cb(null, true);
    } else {
      cb(new Error('Only .sql files are allowed'));
    }
  }
});

/**
 * POST /api/upload-sql
 * Upload SQL file and create database
 */
router.post('/', upload.single('file'), async (req, res, next) => {
  let sessionId;
  let filePath;
  
  try {
    if (!req.file) {
      return res.status(400).json({
        status: 'error',
        message: 'No SQL file uploaded'
      });
    }
    
    sessionId = uuidv4();
    filePath = req.file.path;
    const fileName = req.body.name || req.file.originalname;
    
    // Read SQL content
    const sqlContent = await fs.readFile(filePath, 'utf-8');
    
    // Step 1: Parse SQL and create database
    const sqlManager = new SQLiteManager(sessionId);
    await sqlManager.createFromSQL(sqlContent);
    
    // Step 2: Extract schema
    const schema = sqlManager.extractSchema(3);
    
    // Step 3: Generate embeddings and index
    const embeddingsService = new EmbeddingsService(sessionId);
    const snippetCount = await embeddingsService.indexSchema(schema);
    
    // Step 4: Store session metadata
    await storeSessionMetadata(sessionId, req.userId, {
      fileName,
      tables: schema.map(t => t.name),
      uploadedAt: new Date().toISOString()
    });
    
    // Cleanup uploaded file
    await fs.unlink(filePath);
    
    res.json({
      status: 'indexed',
      sessionId,
      tables: schema.map(t => t.name),
      message: `Indexed ${snippetCount} snippets from ${schema.length} tables`
    });
    
  } catch (error) {
    // Cleanup on error
    if (filePath) {
      await fs.unlink(filePath).catch(() => {});
    }
    if (sessionId) {
      const sqlManager = new SQLiteManager(sessionId);
      sqlManager.cleanup();
    }
    
    next(error);
  }
});

/**
 * Store session metadata
 */
async function storeSessionMetadata(sessionId, userId, metadata) {
  const metadataPath = path.join(process.cwd(), 'databases', `${sessionId}_meta.json`);
  await fs.writeFile(metadataPath, JSON.stringify({
    sessionId,
    userId,
    ...metadata
  }, null, 2));
}

export default router;
