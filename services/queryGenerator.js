import { GoogleGenerativeAI } from '@google/generative-ai';
import SQLValidator from '../utils/sqlValidator.js';

// Initialize Gemini with API key check
const gemini = 'AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc'
  ? new GoogleGenerativeAI('AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc')
  : null;

class QueryGenerator {
  constructor() {
    if (!gemini) {
      throw new Error('Gemini API key not configured. Please set GEMINI_API_KEY in .env file');
    }
    this.validator = new SQLValidator();
  }

  async generateSQL(userQuery, relevantContext, schema) {
    try {
      const systemPrompt = this.buildSystemPrompt(schema, relevantContext);
      // New (Correct)
const model = gemini.getGenerativeModel({ model: 'gemini-2.5-flash' });

      const response = await model.generateContent({
        contents: [
          {
            role: 'user',
            parts: [
              {
                text: `${systemPrompt}\n\nUSER QUESTION:\n${userQuery}`,
              },
            ],
          },
        ],
        generationConfig: {
          temperature: 0,
          responseMimeType: 'application/json',
        },
      });

      const responseText = response?.response?.text();
      if (!responseText) {
        throw new Error('No response returned from Gemini');
      }

      const result = JSON.parse(responseText);
      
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
1. Generate a valid SQLite query that answers the user's question.
2. Use ONLY tables and columns that exist in the schema.
3. Add LIMIT clause if not specified (default to 100).
4. Provide a clear explanation of what the query does.
5. Estimate confidence (0-1) based on schema match.
6. List all tables used in the query.

OUTPUT FORMAT (JSON):
{
  "sql": "SELECT ... FROM ...",
  "explanation": "This query retrieves...",
  "confidence": 0.95,
  "tables_used": ["users", "orders"]
}

SAFETY RULES:
- Never use DROP, DELETE, UPDATE, or INSERT.
- Only generate SELECT queries.
- Validate column and table names against schema.`;
  }
}

export default QueryGenerator;
