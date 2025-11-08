import Database from 'better-sqlite3';
import path from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';
import SQLValidator from './sqlValidator.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

function normalizeDefaultValue(value) {
  if (value === null || value === undefined) {
    return null;
  }

  const trimmed = String(value).trim();
  if (!trimmed || trimmed.toUpperCase() === 'NULL') {
    return null;
  }

  const singleQuotedMatch = trimmed.match(/^'(.*)'$/s);
  if (singleQuotedMatch) {
    return singleQuotedMatch[1].replace(/''/g, "'");
  }

  return trimmed;
}

function mapRowValues(row) {
  const mapped = {};
  for (const [key, value] of Object.entries(row)) {
    if (typeof value === 'bigint') {
      const asNumber = Number(value);
      mapped[key] = Number.isSafeInteger(asNumber) ? asNumber : value.toString();
    } else if (Buffer.isBuffer(value)) {
      mapped[key] = value.toString('utf-8');
    } else {
      mapped[key] = value;
    }
  }
  return mapped;
}

function convertMySQLTypes(statement) {
  let converted = statement;

  const replacements = [
    { regex: /\btinyint\s*\(\s*1\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\btinyint\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\bsmallint\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\bmediumint\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\bbigint\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\bint\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\binteger\s*\(\s*\d+\s*\)\b/gi, replacement: 'INTEGER' },
    { regex: /\bdouble\s+precision\b/gi, replacement: 'REAL' },
    { regex: /\bdouble\b/gi, replacement: 'REAL' },
    { regex: /\bfloat\b/gi, replacement: 'REAL' },
    { regex: /\bdecimal\s*\(\s*\d+\s*,\s*\d+\s*\)\b/gi, replacement: 'NUMERIC' },
    { regex: /\bnumeric\s*\(\s*\d+\s*,\s*\d+\s*\)\b/gi, replacement: 'NUMERIC' },
    { regex: /\bvarchar\s*\(\s*\d+\s*\)/gi, replacement: 'TEXT' },
    { regex: /\bchar\s*\(\s*\d+\s*\)/gi, replacement: 'TEXT' },
    { regex: /\bdatetime\b/gi, replacement: 'TEXT' },
    { regex: /\btimestamp\b/gi, replacement: 'TEXT' },
    { regex: /\bdate\b/gi, replacement: 'TEXT' },
    { regex: /\btime\b/gi, replacement: 'TEXT' },
    { regex: /\bboolean\b/gi, replacement: 'INTEGER' },
    { regex: /\bbool\b/gi, replacement: 'INTEGER' },
  ];

  replacements.forEach(({ regex, replacement }) => {
    converted = converted.replace(regex, replacement);
  });

  converted = converted.replace(/enum\s*\((?:[^)(]+|\((?:[^)(]+|\([^)(]*\))*\))*\)/gi, 'TEXT');
  converted = converted.replace(/\bunsigned\b/gi, '');

  return converted;
}

class SQLiteManager {
  constructor(sessionId) {
    this.sessionId = sessionId;
    this.dbPath = path.join(__dirname, '..', 'databases', `${sessionId}.db`);
    this.vectorDbPath = path.join(__dirname, '..', 'databases', `${sessionId}_vectors.db`);
  }

  getSQLValidator() {
    return new SQLValidator();
  }

  // Create database from SQL file
  async createFromSQL(sqlContent) {
    try {
      const db = new Database(this.dbPath);
      
      // Execute SQL statements
      const statements = this.splitSQLStatements(sqlContent);
      
      db.transaction(() => {
        for (const stmt of statements) {
          const sanitized = this.sanitizeStatement(stmt);
          if (!sanitized) {
            continue;
          }

          try {
            db.exec(sanitized);
          } catch (error) {
            console.warn(`Warning: Failed to execute statement: ${error.message}`);
          }
        }
      })();

      db.close();
      return { success: true };
    } catch (error) {
      throw new Error(`Failed to create database: ${error.message}`);
    }
  }

  // Split SQL into individual statements
  splitSQLStatements(sql) {
    // Simple split by semicolon (improve for complex cases)
    return sql
      .split(';')
      .map(s => s.trim())
      .filter(s => s.length > 0 && !s.startsWith('--'));
  }

  sanitizeStatement(statement) {
    const trimmed = statement.trim();
    if (!trimmed) {
      return null;
    }

    const lower = trimmed.toLowerCase();
    const skipPrefixes = [
      'start transaction',
      'commit',
      'rollback',
      'lock tables',
      'unlock tables',
      'delimiter',
      'create definer',
      'use ',
      'set ',
    ];

    if (skipPrefixes.some(prefix => lower.startsWith(prefix))) {
      return null;
    }

    // Remove MySQL specific syntax like ALGORITHM, DEFINER, AUTO_INCREMENT, ENGINE, CHARSET, COLLATE
    let sanitized = trimmed.replace(/algorithm\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/engine\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/default\s+character\s+set\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/default\s+charset\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/character\s+set\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/collate\s*=\s*[\w-]+/gi, '');
    sanitized = sanitized.replace(/auto_increment\s*=\s*\d+/gi, '');
    sanitized = sanitized.replace(/auto_increment/gi, '');

    // Remove ON UPDATE clauses not supported by SQLite
    sanitized = sanitized.replace(/\bON\s+UPDATE\s+CURRENT_TIMESTAMP\s*\(\s*\)\b/gi, '');
    sanitized = sanitized.replace(/\bON\s+UPDATE\s+CURRENT_TIMESTAMP\b/gi, '');

    // Normalize CURRENT_TIMESTAMP defaults
    sanitized = sanitized.replace(/DEFAULT\s+current_timestamp\s*\(\s*\)/gi, 'DEFAULT CURRENT_TIMESTAMP');
    sanitized = sanitized.replace(/DEFAULT\s+CURRENT_TIMESTAMP\s*\(\s*\)/gi, 'DEFAULT CURRENT_TIMESTAMP');

    sanitized = convertMySQLTypes(sanitized);

    return sanitized.trim() || null;
  }

  // Extract schema from database
  extractSchema(sampleLimit = 3) {
    const db = new Database(this.dbPath);
    
    try {
      const tables = db.prepare(`
        SELECT name FROM sqlite_master 
        WHERE type='table' AND name NOT LIKE 'sqlite_%'
        ORDER BY name
      `).all();

      const schema = [];

      for (const table of tables) {
        const tableName = table.name;

        try {
          const columns = db.prepare(`PRAGMA table_info(${tableName})`).all();
          const rowCountResult = db.prepare(`SELECT COUNT(*) as count FROM "${tableName}"`).get();
          const rowCount = typeof rowCountResult?.count === 'number' ? rowCountResult.count : 0;

          let sampleRows = [];
          if (sampleLimit > 0) {
            const rows = db
              .prepare(`SELECT * FROM "${tableName}" LIMIT ${sampleLimit}`)
              .all();
            sampleRows = rows.map((row) => mapRowValues(row));
          }

          schema.push({
            name: tableName,
            columns: columns.map((col) => ({
              name: col.name,
              type: (col.type || 'TEXT').toUpperCase(),
              pk: col.pk === 1,
              notNull: col.notnull === 1,
              defaultValue: normalizeDefaultValue(col.dflt_value),
            })),
            rowCount,
            sampleRows,
          });
        } catch (tableError) {
          console.warn(`Schema extraction warning for table "${tableName}": ${tableError.message}`);
        }
      }

      db.close();
      return schema;
    } catch (error) {
      db.close();
      throw new Error(`Schema extraction failed: ${error.message}`);
    }
  }

  // Execute query
  executeQuery(sql) {
    const db = new Database(this.dbPath);
    
    try {
      const startTime = Date.now();
      
      // Determine if SELECT or other
      const isSelect = sql.trim().toLowerCase().startsWith('select');
      
      let result;
      if (isSelect) {
        result = db.prepare(sql).all();
      } else {
        result = db.prepare(sql).run();
      }
      
      const executionTime = (Date.now() - startTime) / 1000;
      
      db.close();
      
      return {
        rows: isSelect ? result : [],
        changes: isSelect ? 0 : result.changes,
        executionTime
      };
    } catch (error) {
      db.close();
      throw new Error(`Query execution failed: ${error.message}`);
    }
  }

  // Clean up database files
  cleanup() {
    try {
      if (fs.existsSync(this.dbPath)) {
        fs.unlinkSync(this.dbPath);
      }
      if (fs.existsSync(this.vectorDbPath)) {
        fs.unlinkSync(this.vectorDbPath);
      }
    } catch (error) {
      console.error(`Cleanup failed: ${error.message}`);
    }
  }
}

export default SQLiteManager;
