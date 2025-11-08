import express from 'express';
import SQLiteManager from '../utils/sqlite.js';
import fs from 'fs/promises';
import path from 'path';

const router = express.Router();

/**
 * GET /api/schema/:sessionId
 * Get schema for a session
 */
router.get('/:sessionId', async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    
    // Verify session belongs to user
    await verifySessionOwnership(sessionId, req.userId);
    
    const sqlManager = new SQLiteManager(sessionId);
    const schema = sqlManager.extractSchema(3);
    
    res.json({
      sessionId,
      tables: schema
    });
    
  } catch (error) {
    next(error);
  }
});

/**
 * Verify session ownership
 */
async function verifySessionOwnership(sessionId, userId) {
  const metadataPath = path.join(process.cwd(), 'databases', `${sessionId}_meta.json`);
  
  try {
    const content = await fs.readFile(metadataPath, 'utf-8');
    const metadata = JSON.parse(content);
    
    if (metadata.userId !== userId) {
      throw new Error('Unauthorized access to session');
    }
  } catch (error) {
    throw new Error(`Session not found or unauthorized: ${error.message}`);
  }
}

export default router;
