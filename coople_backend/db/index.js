const { DatabaseSync } = require('node:sqlite');
const path = require('node:path');
const fs = require('node:fs');

const dataDir = path.join(__dirname, '..', 'data');
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

const dbPath = path.join(dataDir, 'coople.db');
const db = new DatabaseSync(dbPath);

// Enable WAL mode and foreign keys
db.exec('PRAGMA journal_mode = WAL;');
db.exec('PRAGMA foreign_keys = ON;');

// Run schema setup
const schemaPath = path.join(__dirname, 'schema.sql');
const schemaSql = fs.readFileSync(schemaPath, 'utf8');
db.exec(schemaSql);

console.log(`[Database] Connected to SQLite database at: ${dbPath}`);

module.exports = {
  db,
  query: (sql, ...params) => {
    return db.prepare(sql).all(...params);
  },
  getOne: (sql, ...params) => {
    return db.prepare(sql).get(...params);
  },
  run: (sql, ...params) => {
    return db.prepare(sql).run(...params);
  }
};
