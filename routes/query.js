import express from 'express';
import SQLiteManager from '../utils/sqlite.js';
import MySQLManager from '../managers/MySQLManager.js';
import PostgresManager from '../managers/PostgresManager.js';
import QueryGenerator from '../services/queryGenerator.js';
import SQLValidator from '../utils/sqlValidator.js';
import fs from 'fs/promises';
import path from 'path';

const router = express.Router();

router.post('/:sessionId', async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { query, dbType: requestedDbType } = req.body;

    if (!query) return res.status(400).json({ status: 'error', message: 'Query is required' });

    const metadata = await verifySessionOwnership(sessionId, req.userId);
    const metadataDbType = metadata.dbType;
    const normalizedRequestedType = requestedDbType?.toLowerCase();
    let dbType = normalizedRequestedType || metadataDbType || 'sqlite';

    let dbManager;

    const hasExternalConfig = Boolean(metadata.dbConfig);

    if (dbType === 'mysql' && hasExternalConfig) {
      dbManager = new MySQLManager(metadata.dbConfig);
    } else if ((dbType === 'postgres' || dbType === 'postgresql') && hasExternalConfig) {
      dbType = 'postgres';
      dbManager = new PostgresManager(metadata.dbConfig);
    } else {
      dbType = 'sqlite';
      dbManager = new SQLiteManager(sessionId);
    }

    let schema = Array.isArray(metadata.schema) ? metadata.schema : [];
    if (!schema.length) {
      schema = await dbManager.extractSchema();
    }

    const queryGenerator = new QueryGenerator();
    let { sql, explanation, confidence, tables_used } = await queryGenerator.generateSQL(
      query,
      [],
      schema
    );

    // Pass dbType for validation to handle dialect-specific syntax
    const validator = dbManager.getSQLValidator();
    const validation = validator.validate(sql, dbType);
    if (!validation.valid) throw new Error(`Generated SQL is invalid: ${validation.error}`);
    if (!validator.isReadOnly(sql, dbType)) throw new Error('Only SELECT queries are allowed');

    sql = validator.ensureLimit(sql, 100, dbType);

    const result = await dbManager.executeQuery(sql);

    res.json({
      sql,
      explanation,
      confidence,
      tables_used,
      rows: result.rows,
      executionTime: result.executionTime,
      changes: result.changes,
    });
  } catch (error) {
    next(error);
  }
});

async function verifySessionOwnership(sessionId, userId) {
  const metadataPath = path.join(process.cwd(), 'databases', `${sessionId}_meta.json`);
  try {
    const content = await fs.readFile(metadataPath, 'utf-8');
    const metadata = JSON.parse(content);
    if (metadata.userId !== userId) throw new Error('Unauthorized access to session');
    return metadata;
  } catch (error) {
    throw new Error(`Session not found or unauthorized: ${error.message}`);
  }
}

export default router;
