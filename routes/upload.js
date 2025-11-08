import express from 'express';
import multer from 'multer';
import { v4 as uuidv4 } from 'uuid';
import path from 'path';
import fs from 'fs/promises';
import pkg from 'node-sql-parser';
const { Parser } = pkg;
import SQLiteManager from '../utils/sqlite.js';
import EmbeddingsService from '../services/embeddings.js';

const router = express.Router();
const sqlParser = new Parser({ database: 'MySQL' });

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
    
    // Step 2: Extract schema using SQL parser (with SQLite enrichment when possible)
    const parsedSchema = parseSQLSchema(sqlContent);
    let schema = parsedSchema;

    try {
      const sqliteSchema = sqlManager.extractSchema(3);
      schema = mergeSchemaMetadata(parsedSchema, sqliteSchema);
    } catch (schemaError) {
      console.warn(`SQLite schema enrichment failed: ${schemaError.message}`);
      if (schema.length === 0) {
        schema = parsedSchema;
      }
    }

    if (!schema.length) {
      throw new Error('No tables found in provided SQL file');
    }
    
    // Step 3: Generate embeddings and index
    const embeddingsService = new EmbeddingsService(sessionId);
    const snippetCount = await embeddingsService.indexSchema(schema);
    
    // Step 4: Store session metadata
    await storeSessionMetadata(sessionId, req.userId, {
      fileName,
      tables: schema.map(t => t.name),
      uploadedAt: new Date().toISOString(),
      schema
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

function parseSQLSchema(sqlContent) {
  try {
    const ast = sqlParser.astify(sqlContent, { database: 'MySQL' });
    const statements = Array.isArray(ast) ? ast : [ast];
    const tables = [];

    statements.forEach((statement) => {
      if (statement?.type !== 'create' || statement?.keyword !== 'table') {
        return;
      }

      const tableName = statement.table?.[0]?.table;
      if (!tableName) {
        return;
      }

      const columns = [];
      const columnMap = new Map();

      statement.create_definitions?.forEach((definition) => {
        if (definition.resource === 'column') {
          const columnName = definition.column?.column;
          if (!columnName) {
            return;
          }

          const columnInfo = {
            name: columnName,
            type: formatDataType(definition.definition?.dataType),
            pk: Boolean(definition.definition?.primary_key),
            notNull: isNotNull(definition.definition),
            defaultValue: formatDefaultValue(
              definition.definition?.default_val ?? definition.definition?.default
            ),
          };

          columns.push(columnInfo);
          columnMap.set(columnName, columnInfo);
        }
      });

      statement.create_definitions?.forEach((definition) => {
        if (definition.resource === 'constraint' && definition.constraint_type === 'primary key') {
          definition.definition?.column_list?.forEach((col) => {
            const columnName = col?.column;
            const existing = columnMap.get(columnName);
            if (existing) {
              existing.pk = true;
              existing.notNull = true;
            }
          });
        }
      });

      tables.push({
        name: tableName,
        columns,
        rowCount: 0,
        sampleRows: [],
      });
    });

    return tables;
  } catch (error) {
    console.warn(`SQL parsing failed: ${error.message}`);
    return [];
  }
}

function mergeSchemaMetadata(parsedSchema = [], sqliteSchema = []) {
  if (!parsedSchema.length) {
    return sqliteSchema.map((table) => ({
      ...table,
      columns: table.columns?.map((col) => ({ ...col })) ?? [],
      sampleRows: table.sampleRows ?? [],
      rowCount: table.rowCount ?? 0,
    }));
  }

  const tableMap = new Map(
    parsedSchema.map((table) => [
      table.name,
      {
        ...table,
        columns: table.columns?.map((col) => ({ ...col })) ?? [],
        sampleRows: table.sampleRows ?? [],
        rowCount: table.rowCount ?? 0,
      },
    ])
  );

  sqliteSchema.forEach((sqliteTable) => {
    const existing = tableMap.get(sqliteTable.name);
    if (existing) {
      existing.rowCount = sqliteTable.rowCount ?? existing.rowCount;
      existing.sampleRows = sqliteTable.sampleRows ?? existing.sampleRows;

      const columnMap = new Map(existing.columns.map((col) => [col.name, col]));

      sqliteTable.columns?.forEach((sqliteColumn) => {
        const match = columnMap.get(sqliteColumn.name);
        if (match) {
          match.type = match.type || sqliteColumn.type;
          match.pk = match.pk || sqliteColumn.pk;
          match.notNull = match.notNull || sqliteColumn.notNull;
          match.defaultValue = match.defaultValue ?? sqliteColumn.defaultValue ?? null;
        } else {
          columnMap.set(sqliteColumn.name, { ...sqliteColumn });
        }
      });

      existing.columns = Array.from(columnMap.values());
    } else {
      tableMap.set(sqliteTable.name, {
        name: sqliteTable.name,
        columns: sqliteTable.columns?.map((col) => ({ ...col })) ?? [],
        rowCount: sqliteTable.rowCount ?? 0,
        sampleRows: sqliteTable.sampleRows ?? [],
      });
    }
  });

  return Array.from(tableMap.values());
}

function formatDataType(dataType) {
  if (!dataType) {
    return 'TEXT';
  }

  if (typeof dataType === 'string') {
    return dataType.toUpperCase();
  }

  const baseType = dataType.type ? dataType.type.toUpperCase() : 'TEXT';
  const args = dataType.length || dataType.args;

  if (Array.isArray(args) && args.length > 0) {
    const argString = args
      .map((arg) => {
        if (typeof arg === 'object') {
          if ('value' in arg) return arg.value;
          if ('raw' in arg) return arg.raw;
          if ('column' in arg) return arg.column;
        }
        return arg;
      })
      .filter((val) => val !== undefined && val !== null && val !== '')
      .join(',');

    return argString ? `${baseType}(${argString})` : baseType;
  }

  return baseType;
}

function isNotNull(definition) {
  if (!definition) {
    return false;
  }

  if (definition.null === false || definition.not_null === true || definition.nullable === false) {
    return true;
  }

  if (typeof definition.null === 'string') {
    return definition.null.toLowerCase() === 'not null';
  }

  return false;
}

function formatDefaultValue(defaultVal) {
  if (defaultVal === null || defaultVal === undefined) {
    return null;
  }

  if (typeof defaultVal === 'object') {
    if ('value' in defaultVal) {
      return defaultVal.value;
    }
    if (defaultVal.type === 'function') {
      return defaultVal.name?.toUpperCase() ?? null;
    }
    if (defaultVal.type === 'null') {
      return null;
    }
  }

  return defaultVal;
}

export default router;
