import pkg from 'node-sql-parser';
const { Parser } = pkg;

class SQLValidator {
  constructor() {
    this.parser = new Parser();
  }

  /**
   * Validate SQL syntax
   */
  validate(sql, database = 'sqlite') {
    try {
      const ast = this.parser.astify(sql, { database });
      return { valid: true, ast };
    } catch (error) {
      return { 
        valid: false, 
        error: error.message 
      };
    }
  }

  /**
   * Check if SQL is SELECT only (read-only)
   */
  isReadOnly(sql, database = 'sqlite') {
    try {
      const ast = this.parser.astify(sql, { database });
      const statements = Array.isArray(ast) ? ast : [ast];
      
      return statements.every(stmt => 
        stmt.type && stmt.type.toLowerCase() === 'select'
      );
    } catch (error) {
      return false;
    }
  }

  /**
   * Get list of tables used in query
   */
  getTables(sql, database = 'sqlite') {
    try {
      const tableList = this.parser.tableList(sql, { database });
      return tableList.map(table => {
        const parts = table.split('::');
        return { 
          type: parts[0], 
          tableName: parts[parts.length - 1] 
        };
      });
    } catch (error) {
      return [];
    }
  }

  /**
   * Convert AST back to SQL
   */
  toSQL(ast, database = 'sqlite') {
    try {
      return this.parser.sqlify(ast, { database });
    } catch (error) {
      throw new Error(`SQL generation failed: ${error.message}`);
    }
  }

  /**
   * Add LIMIT clause if not present
   */
  ensureLimit(sql, limit = 100, database = 'sqlite') {
    try {
      const ast = this.parser.astify(sql, { database });
      const statements = Array.isArray(ast) ? ast : [ast];
      
      statements.forEach(stmt => {
        if (stmt.type === 'select' && !stmt.limit) {
          stmt.limit = {
            separator: '',
            value: [{ type: 'number', value: limit }]
          };
        }
      });
      
      return this.parser.sqlify(statements.length === 1 ? statements[0] : statements, { database });
    } catch (error) {
      // If parsing fails, append LIMIT manually
      if (!sql.toLowerCase().includes('limit')) {
        return `${sql.trim()} LIMIT ${limit}`;
      }
      return sql;
    }
  }
}

export default SQLValidator;
