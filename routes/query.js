import express from 'express';
import SQLiteManager from '../utils/sqlite.js';
import EmbeddingsService from '../services/embeddings.js';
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
    const { query, topK = 4 } = req.body;
    
    if (!query) {
      return res.status(400).json({
        status: 'error',
        message: 'Query is required'
      });
    }
    
    // Verify ownership
    await verifySessionOwnership(sessionId, req.userId);
    
    // Step 1: Generate query embedding and retrieve context
    const embeddingsService = new EmbeddingsService(sessionId);
    const queryEmbedding = await embeddingsService.generateEmbedding(query);
    const sources = await embeddingsService.searchSimilar(queryEmbedding, topK);
    
    // Step 2: Get full schema
    const sqlManager = new SQLiteManager(sessionId);
    const schema = sqlManager.extractSchema(0);
    
    // Step 3: Generate SQL using LLM
    const queryGenerator = new QueryGenerator();
    const { sql, explanation, confidence, tables_used } = await queryGenerator.generateSQL(
      query,
      sources,
      schema
    );
    
    // Step 4: Execute SQL
    const { rows, executionTime } = sqlManager.executeQuery(sql);
    
    // Step 5: Generate chart data
    const chartData = generateChartData(rows);
    
    res.json({
      sql,
      explanation,
      rows: rows.slice(0, 1000), // Limit to 1000 rows
      totalRows: rows.length,
      executionTime,
      chartData,
      sources,
      confidence,
      tables_used
    });
    
  } catch (error) {
    next(error);
  }
});

/**
 * Generate chart configuration from query results
 */
function generateChartData(rows) {
  if (!rows || rows.length === 0) {
    return null;
  }
  
  const columns = Object.keys(rows[0]);
  
  // Simple heuristic: find numeric and string columns
  const numericCols = columns.filter(col => 
    rows.every(row => typeof row[col] === 'number' || row[col] === null)
  );
  
  const stringCols = columns.filter(col => 
    rows.every(row => typeof row[col] === 'string' || row[col] === null)
  );
  
  if (numericCols.length > 0 && stringCols.length > 0) {
    return {
      type: 'bar',
      xKey: stringCols[0],
      yKey: numericCols[0],
      data: rows.slice(0, 20) // Limit to 20 data points
    };
  }
  
  if (numericCols.length >= 2) {
    return {
      type: 'line',
      xKey: numericCols[0],
      yKey: numericCols[1],
      data: rows.slice(0, 20)
    };
  }
  
  return null;
}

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

