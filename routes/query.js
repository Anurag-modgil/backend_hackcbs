import express from 'express';
import SQLiteManager from '../utils/sqlite.js';
import QueryGenerator from '../services/queryGenerator.js';
import fs from 'fs/promises';
import path from 'path';

const router = express.Router();

/**
 * POST /api/query/:sessionId
 * Execute natural language query
 */
router.post('/:sessionId', async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { query } = req.body;
    
    if (!query) {
      return res.status(400).json({
        status: 'error',
        message: 'Query is required'
      });
    }
    
    // Verify ownership
    const metadata = await verifySessionOwnership(sessionId, req.userId);
    
    // Step 1: Get full schema
    const sqlManager = new SQLiteManager(sessionId);
    let schema = Array.isArray(metadata.schema) ? metadata.schema : [];

    if (!schema.length) {
      try {
        schema = sqlManager.extractSchema(0);
      } catch (schemaError) {
        throw new Error(`Schema extraction failed: ${schemaError.message}`);
      }
    }
    
    // Step 2: Generate SQL using LLM
    const queryGenerator = new QueryGenerator();
    const { sql, explanation, confidence, tables_used } = await queryGenerator.generateSQL(
      query,
      [],
      schema
    );
    
    res.json({
      sql,
      explanation,
      confidence,
      tables_used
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
    return metadata;
  } catch (error) {
    throw new Error(`Session not found or unauthorized: ${error.message}`);
  }
}

export default router;

