import Database from 'better-sqlite3';
import path from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

class SQLiteManager {
  constructor(sessionId) {
    this.sessionId = sessionId;
    this.dbPath = path.join(__dirname, '..', 'databases', `${sessionId}.db`);
    this.vectorDbPath = path.join(__dirname, '..', 'databases', `${sessionId}_vectors.db`);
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

    // Remove MySQL specific syntax like ALGORITHM, DEFINER, AUTO_INCREMENT
    let sanitized = trimmed.replace(/algorithm\s*=\s*\w+/gi, '');
    sanitized = sanitized.replace(/auto_increment\s*=\s*\d+/gi, '');
    sanitized = sanitized.replace(/auto_increment/gi, '');
    sanitized = sanitized.replace(/character set\s*=\s*\w+/gi, '');

    return sanitized.trim() || null;
  }

  // Extract schema from database
  extractSchema(sampleLimit = 3) {
    const db = new Database(this.dbPath);
    
    try {
      // Get all tables
      const tables = db.prepare(`
        SELECT name FROM sqlite_master 
        WHERE type='table' AND name NOT LIKE 'sqlite_%'
        ORDER BY name
      `).all();

      const schema = tables.map(table => {
        const tableName = table.name;
        
        // Get columns
        const columns = db.prepare(`PRAGMA table_info(${tableName})`).all();
        
        // Get row count
        const countResult = db.prepare(`SELECT COUNT(*) as count FROM ${tableName}`).get();
        const rowCount = countResult.count;
        
        // Get sample rows
        const sampleRows = db.prepare(
          `SELECT * FROM ${tableName} LIMIT ${sampleLimit}`
        ).all();

        return {
          name: tableName,
          columns: columns.map(col => ({
            name: col.name,
            type: col.type,
            pk: col.pk === 1,
            notNull: col.notnull === 1,
            defaultValue: col.dflt_value
          })),
          rowCount,
          sampleRows
        };
      });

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
