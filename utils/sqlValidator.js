import pkg from 'node-sql-parser';
const { Parser } = pkg;

class SQLValidator {
  constructor() {
    this.parser = new Parser();
  }

  validate(sql, database = 'sqlite') {
    try {
      // Supported dialects: 'mysql', 'postgresql', 'sqlite'
      const dialect = this._normalizeDialect(database);
      const ast = this.parser.astify(sql, { database: dialect });
      return { valid: true, ast };
    } catch (error) {
      return {
        valid: false,
        error: error.message,
      };
    }
  }

  isReadOnly(sql, database = 'sqlite') {
    try {
      const dialect = this._normalizeDialect(database);
      const ast = this.parser.astify(sql, { database: dialect });
      const statements = Array.isArray(ast) ? ast : [ast];
      return statements.every((stmt) => stmt.type && stmt.type.toLowerCase() === 'select');
    } catch (error) {
      return false;
    }
  }

  getTables(sql, database = 'sqlite') {
    try {
      const dialect = this._normalizeDialect(database);
      const tableList = this.parser.tableList(sql, { database: dialect });
      return tableList.map((table) => {
        const parts = table.split('::');
        return {
          type: parts[0],
          tableName: parts[parts.length - 1],
        };
      });
    } catch (error) {
      return [];
    }
  }

  toSQL(ast, database = 'sqlite') {
    try {
      const dialect = this._normalizeDialect(database);
      return this.parser.sqlify(ast, { database: dialect });
    } catch (error) {
      throw new Error(`SQL generation failed: ${error.message}`);
    }
  }

  ensureLimit(sql, limit = 100, database = 'sqlite') {
    try {
      const dialect = this._normalizeDialect(database);
      const ast = this.parser.astify(sql, { database: dialect });
      const statements = Array.isArray(ast) ? ast : [ast];
      statements.forEach((stmt) => {
        if (stmt.type === 'select' && !stmt.limit) {
          stmt.limit = {
            separator: '',
            value: [{ type: 'number', value: limit }],
          };
        }
      });
      return this.parser.sqlify(statements.length === 1 ? statements[0] : statements, { database: dialect });
    } catch (error) {
      if (!sql.toLowerCase().includes('limit')) {
        return `${sql.trim()} LIMIT ${limit}`;
      }
      return sql;
    }
  }

  // Normalize user input dialect to values accepted by node-sql-parser
  _normalizeDialect(database) {
    const db = database?.toLowerCase();
    switch (db) {
      case 'mysql':
        return 'mysql';
      case 'postgres':
      case 'postgresql':
        return 'postgresql';
      case 'sqlite':
      default:
        return 'sqlite';
    }
  }
}

export default SQLValidator;
