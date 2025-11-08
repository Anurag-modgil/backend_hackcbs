import { GoogleGenerativeAI } from '@google/generative-ai';
import Database from 'better-sqlite3';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Initialize Gemini with API key check
const gemini = 'AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc'
  ? new GoogleGenerativeAI('AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc')
  : null;

class EmbeddingsService {
  constructor(sessionId) {
    if (!gemini) {
      throw new Error('Gemini API key not configured. Please set GEMINI_API_KEY in .env file');
    }
    
    this.sessionId = sessionId;
    this.vectorDbPath = path.join(__dirname, '..', 'databases', `${sessionId}_vectors.db`);
    this.initVectorDB();
  }

  // Initialize vector database
  initVectorDB() {
    const db = new Database(this.vectorDbPath);
    
    db.exec(`
      CREATE TABLE IF NOT EXISTS embeddings (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        content TEXT NOT NULL,
        embedding BLOB NOT NULL,
        metadata TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      );
      
      CREATE INDEX IF NOT EXISTS idx_type ON embeddings(type);
    `);
    
    db.close();
  }

  // Generate embedding for text
  async generateEmbedding(text) {
    try {
      const model = gemini.getGenerativeModel({ model: 'text-embedding-004' });
      const response = await model.embedContent(text);
      const embedding = response?.embedding?.values;

      if (!Array.isArray(embedding) || embedding.length === 0) {
        throw new Error('Received empty embedding from Gemini');
      }

      return embedding;
    } catch (error) {
      throw new Error(`Embedding generation failed: ${error.message}`);
    }
  }

  // Store embedding
  async storeEmbedding(id, type, content, embedding, metadata = {}) {
    const db = new Database(this.vectorDbPath);
    
    try {
      const embeddingArray = embedding instanceof Float32Array ? embedding : new Float32Array(embedding);
      const embeddingBuffer = Buffer.from(embeddingArray.buffer);
      
      const stmt = db.prepare(`
        INSERT OR REPLACE INTO embeddings (id, type, content, embedding, metadata)
        VALUES (?, ?, ?, ?, ?)
      `);
      
      stmt.run(
        id,
        type,
        content,
        embeddingBuffer,
        JSON.stringify(metadata)
      );
      
      db.close();
    } catch (error) {
      db.close();
      throw new Error(`Failed to store embedding: ${error.message}`);
    }
  }

  // Calculate cosine similarity
  cosineSimilarity(vecA, vecB) {
    let dotProduct = 0;
    let normA = 0;
    let normB = 0;
    
    for (let i = 0; i < vecA.length; i++) {
      dotProduct += vecA[i] * vecB[i];
      normA += vecA[i] * vecA[i];
      normB += vecB[i] * vecB[i];
    }
    
    return dotProduct / (Math.sqrt(normA) * Math.sqrt(normB));
  }

  // Search similar embeddings
  async searchSimilar(queryEmbedding, topK = 4) {
    const db = new Database(this.vectorDbPath);
    
    try {
      const allEmbeddings = db.prepare('SELECT * FROM embeddings').all();
      
      const results = allEmbeddings.map(row => {
        const storedEmbedding = new Float32Array(row.embedding.buffer);
        const similarity = this.cosineSimilarity(queryEmbedding, storedEmbedding);
        
        return {
          id: row.id,
          type: row.type,
          text: row.content,
          score: similarity,
          meta: JSON.parse(row.metadata || '{}')
        };
      });
      
      // Sort by similarity and return top K
      results.sort((a, b) => b.score - a.score);
      
      db.close();
      return results.slice(0, topK);
    } catch (error) {
      db.close();
      throw new Error(`Search failed: ${error.message}`);
    }
  }

  // Index schema for RAG
  async indexSchema(schema) {
    const snippets = [];
    
    for (const table of schema) {
      // Index table definition
      const tableSnippet = {
        id: `schema_${table.name}`,
        type: 'schema',
        content: `TABLE ${table.name} (${table.columns.map(c => 
          `${c.name} ${c.type}${c.pk ? ' PRIMARY KEY' : ''}${c.notNull ? ' NOT NULL' : ''}`
        ).join(', ')})`,
        metadata: { table: table.name, rowCount: table.rowCount }
      };
      snippets.push(tableSnippet);
      
      // Index sample rows
      table.sampleRows.forEach((row, idx) => {
        snippets.push({
          id: `row_${table.name}_${idx}`,
          type: 'sample',
          content: `SAMPLE from ${table.name}: ${JSON.stringify(row)}`,
          metadata: { table: table.name }
        });
      });
    }
    
    // Generate and store embeddings
    for (const snippet of snippets) {
      const embedding = await this.generateEmbedding(snippet.content);
      await this.storeEmbedding(
        snippet.id,
        snippet.type,
        snippet.content,
        embedding,
        snippet.metadata
      );
    }
    
    return snippets.length;
  }
}

export default EmbeddingsService;
