import express from 'express';
import fs from 'fs/promises';
import path from 'path';

const router = express.Router();

/**
 * GET /api/sessions
 * Get all sessions for current user
 */
router.get('/', async (req, res, next) => {
  try {
    const dbPath = path.join(process.cwd(), 'databases');
    const files = await fs.readdir(dbPath);
    
    const metaFiles = files.filter(f => f.endsWith('_meta.json'));
    
    const sessions = await Promise.all(
      metaFiles.map(async file => {
        const content = await fs.readFile(path.join(dbPath, file), 'utf-8');
        const metadata = JSON.parse(content);
        
        if (metadata.userId === req.userId) {
          return {
            sessionId: metadata.sessionId,
            fileName: metadata.fileName,
            tables: metadata.tables,
            uploadedAt: metadata.uploadedAt
          };
        }
        return null;
      })
    );
    
    res.json({
      sessions: sessions.filter(s => s !== null)
    });
    
  } catch (error) {
    next(error);
  }
});

/**
 * DELETE /api/sessions/:sessionId
 * Delete a session
 */
router.delete('/:sessionId', async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    
    // Verify ownership before deletion
    const metadataPath = path.join(process.cwd(), 'databases', `${sessionId}_meta.json`);
    const content = await fs.readFile(metadataPath, 'utf-8');
    const metadata = JSON.parse(content);
    
    if (metadata.userId !== req.userId) {
      return res.status(403).json({
        status: 'error',
        message: 'Unauthorized'
      });
    }
    
    // Delete all session files
    const files = [
      `${sessionId}.db`,
      `${sessionId}_vectors.db`,
      `${sessionId}_meta.json`
    ];
    
    await Promise.all(
      files.map(file => 
        fs.unlink(path.join(process.cwd(), 'databases', file)).catch(() => {})
      )
    );
    
    res.json({
      status: 'success',
      message: 'Session deleted'
    });
    
  } catch (error) {
    next(error);
  }
});

export default router;
