import OpenAI from 'openai';
import SQLValidator from '../utils/sqlValidator.js';

// Initialize OpenAI with API key check
const openai = process.env.OPENAI_API_KEY 
  ? new OpenAI({ apiKey: process.env.OPENAI_API_KEY })
  : null;

class QueryGenerator {
  constructor() {
    if (!openai) {
      throw new Error('OpenAI API key not configured. Please set OPENAI_API_KEY in .env file');
    }
    this.validator = new SQLValidator();
  }

  async generateSQL(userQuery, relevantContext, schema) {
    try {
      const systemPrompt = this.buildSystemPrompt(schema, relevantContext);
      
      const response = await openai.chat.completions.create({
        model: 'gpt-4o',
        temperature: 0,
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userQuery }
        ],
        response_format: { type: 'json_object' }
      });
      
      const result = JSON.parse(response.choices[0].message.content);
      
      // Validate generated SQL
      const validation = this.validator.validate(result.sql);
      if (!validation.valid) {
        throw new Error(`Generated SQL is invalid: ${validation.error}`);
      }
      
      // Ensure it's read-only
      if (!this.validator.isReadOnly(result.sql)) {
        throw new Error('Only SELECT queries are allowed');
      }
      
      // Ensure LIMIT clause
      const safeSql = this.validator.ensureLimit(result.sql, 100);
      
      return {
        sql: safeSql,
        explanation: result.explanation,
        confidence: result.confidence || 0.8,
        tables_used: this.validator.getTables(safeSql).map(t => t.tableName)
      };
    } catch (error) {
      throw new Error(`SQL generation failed: ${error.message}`);
    }
  }

  buildSystemPrompt(schema, context) {
    const schemaDescription = schema.map(table => 
      `Table: ${table.name} (${table.rowCount} rows)\nColumns: ${
        table.columns.map(c => `${c.name} ${c.type}`).join(', ')
      }`
    ).join('\n\n');
    
    const contextSnippets = context.map(c => c.text).join('\n');

    return `You are an expert SQL query generator for SQLite databases. 

DATABASE SCHEMA:
${schemaDescription}

RELEVANT CONTEXT:
${contextSnippets}

INSTRUCTIONS:
1. Generate a valid SQLite query that answers the user's question
2. Use ONLY tables and columns that exist in the schema
3. Add LIMIT clause if not specified (default to 100)
4. Provide a clear explanation of what the query does
5. Estimate confidence (0-1) based on schema match
6. List all tables used in the query

OUTPUT FORMAT (JSON):
{
  "sql": "SELECT ... FROM ...",
  "explanation": "This query retrieves...",
  "confidence": 0.95,
  "tables_used": ["users", "orders"]
}

SAFETY RULES:
- Never use DROP, DELETE, UPDATE, or INSERT
- Only generate SELECT queries
- Validate column and table names against schema`;
  }
}

export default QueryGenerator;
