import { Client as PGClient } from 'pg';
import SQLValidator from '../utils/sqlValidator.js';

export default class PostgresManager {
  constructor(config) {
    this.config = config;
    this.client = new PGClient(this.config);
    this.connected = false;
  }

  getSQLValidator() {
    return new SQLValidator();
  }
  async connect() {
    if (!this.connected) {
      await this.client.connect();
      this.connected = true;
    }
    return this.client;
  }

  async createFromSQL(sqlContent) {
    const client = await this.connect();
    const statements = sqlContent.split(/;\s*$/m);
    for (const stmt of statements) {
      if (stmt.trim()) {
        await client.query(stmt);
      }
    }
  }

  async extractSchema() {
    const client = await this.connect();
    const res = await client.query(`
      SELECT table_name FROM information_schema.tables 
      WHERE table_schema='public' AND table_type='BASE TABLE'
    `);

    const schema = [];

    for (const row of res.rows) {
      const tableName = row.table_name;
      const columnsRes = await client.query(`
        SELECT column_name, data_type, is_nullable, column_default
        FROM information_schema.columns
        WHERE table_name = $1
      `, [tableName]);

      schema.push({
        name: tableName,
        columns: columnsRes.rows.map(col => ({
          name: col.column_name,
          type: col.data_type?.toUpperCase() || 'TEXT',
          notNull: col.is_nullable === 'NO',
          defaultValue: col.column_default,
          pk: false, // Add logic separately if needed
        }))
      });
    }

    return schema;
  }

  async executeQuery(sql) {
    const client = await this.connect();
    const res = await client.query(sql);
    return { rows: res.rows, changes: 0, executionTime: 0 };
  }

  
}
