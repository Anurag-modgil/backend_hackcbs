import mysql from 'mysql2/promise';
import SQLValidator from '../utils/sqlValidator.js';

export default class MySQLManager {
  constructor(config) {
    this.config = config;
    this.connection = null;
  }
  getSQLValidator() {
    return new SQLValidator();
  }

  async connect() {
    if (!this.connection) {
      this.connection = await mysql.createConnection(this.config);
    }
    return this.connection;
  }

  async createFromSQL(sqlContent) {
    const conn = await this.connect();
    await conn.query('SET FOREIGN_KEY_CHECKS=0;');
    const statements = sqlContent.split(/;\s*$/m);
    for (const stmt of statements) {
      if (stmt.trim()) {
        await conn.query(stmt);
      }
    }
    await conn.query('SET FOREIGN_KEY_CHECKS=1;');
  }

  async extractSchema() {
    const conn = await this.connect();
    const [tables] = await conn.query(`SHOW TABLES`);
    const schema = [];

    for (const row of tables) {
      const tableName = Object.values(row)[0];
      const [columns] = await conn.query(`DESCRIBE \`${tableName}\``);
      schema.push({
        name: tableName,
        columns: columns.map(col => ({
          name: col.Field,
          type: col.Type.toUpperCase(),
          notNull: col.Null === 'NO',
          defaultValue: col.Default,
          pk: col.Key === 'PRI',
        }))
      });
    }

    return schema;
  }

  async executeQuery(sql) {
    const conn = await this.connect();
    const [rows] = await conn.query(sql);
    return { rows, changes: 0, executionTime: 0 };
  }

  
}
