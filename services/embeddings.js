import { GoogleGenerativeAI } from '@google/generative-ai';
import path from 'path';
import { fileURLToPath } from 'url';
import { QdrantClient } from "@qdrant/js-client-rest";
import { v4 as uuidv4 } from 'uuid';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const client = new QdrantClient({ host: "localhost", port: 6333 });

const gemini = 'AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc'
  ? new GoogleGenerativeAI('AIzaSyAVVZTVckZvjQkQVDl0YOXnf5_UsL06hCc')
  : null;

class EmbeddingsService {
  constructor(sessionId) {
    if (!gemini) {
      throw new Error('Gemini API key not configured. Please set GEMINI_API_KEY in .env file');
    }

    this.sessionId = sessionId;
    this.collectionName = `session_${sessionId}`;
    this.collectionReady = false;
  }

  // Ensure collection exists in Qdrant
  async ensureCollection(size) {
    const existingCollections = await client.getCollections();
    if (!existingCollections.collections.some(c => c.name === this.collectionName)) {
      await client.createCollection(this.collectionName, {
        vectors: { size, distance: "Cosine" },
      });
    }
    this.collectionReady = true;
  }

  // Generate embedding for text using Gemini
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

  async storeEmbedding(id, type, content, embedding, metadata = {}) {
    if (!this.collectionReady) {
      await this.ensureCollection(embedding.length);
    }
  
    // Convert ID to a valid UUID or number string
    const safeId = uuidv4();
  
    await client.upsert(this.collectionName, {
      points: [{
        id: safeId,                      // UUID string generated here
        vector: embedding,
        payload: {
          original_id: id,               // Preserve original descriptive ID in payload
          type,
          content,
          ...metadata
        }
      }]
    });
  }

  // Calculate cosine similarity (optional as Qdrant handles search)
  cosineSimilarity(vecA, vecB) {
    let dotProduct = 0,
      normA = 0,
      normB = 0;
    for (let i = 0; i < vecA.length; i++) {
      dotProduct += vecA[i] * vecB[i];
      normA += vecA[i] * vecA[i];
      normB += vecB[i] * vecB[i];
    }
    return dotProduct / (Math.sqrt(normA) * Math.sqrt(normB));
  }

  // Search similar embeddings in Qdrant
  async searchSimilar(queryEmbedding, topK = 4) {
    if (!this.collectionReady) {
      throw new Error(`Collection ${this.collectionName} does not exist`);
    }
    try {
      const searchResult = await client.search(this.collectionName, {
        vector: queryEmbedding,
        limit: topK,
      });

      return searchResult.map(item => ({
        id: item.id,
        type: item.payload.type,
        text: item.payload.content,
        score: item.score,
        meta: item.payload,
      }));
    } catch (error) {
      throw new Error(`Qdrant search failed: ${error.message}`);
    }
  }

  // Index schema for retrieval augmented generation
  async indexSchema(schema) {
    const snippets = [];

    for (const table of schema) {
      // Table definition snippet
      const tableSnippet = {
        id: `schema_${table.name}`,
        type: 'schema',
        content: `TABLE ${table.name} (${table.columns.map(c =>
          `${c.name} ${c.type}${c.pk ? ' PRIMARY KEY' : ''}${c.notNull ? ' NOT NULL' : ''}`
        ).join(', ')})`,
        metadata: { table: table.name, rowCount: table.rowCount }
      };
      snippets.push(tableSnippet);

      // Sample row snippets
      table.sampleRows.forEach((row, idx) => {
        snippets.push({
          id: `row_${table.name}_${idx}`,
          type: 'sample',
          content: `SAMPLE from ${table.name}: ${JSON.stringify(row)}`,
          metadata: { table: table.name }
        });
      });
    }

    // Generate and store embeddings in Qdrant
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
