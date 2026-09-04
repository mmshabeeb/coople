const express = require('express');
const cors = require('cors');
const path = require('node:path');
require('./db'); // Initializes SQLite DB & WAL mode

const app = express();
const PORT = process.env.PORT || 5000;

// Enable CORS for web and mobile frontends
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logger
app.use((req, res, next) => {
  console.log(`[API] ${req.method} ${req.originalUrl} - ${new Date().toISOString()}`);
  next();
});

// Health check endpoint
app.get('/api/v1/health', (req, res) => {
  res.json({
    status: 'healthy',
    service: 'Coople Backend Engine',
    timestamp: new Date().toISOString(),
    database: 'SQLite (WAL Mode Enabled)'
  });
});

// Mount Routes
app.use('/api/v1/venues', require('./routes/venues'));
app.use('/api/v1/meets', require('./routes/meets'));
app.use('/api/v1/users', require('./routes/users'));
app.use('/api/v1/proximity', require('./routes/proximity'));

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ success: false, error: 'Endpoint not found' });
});

// Error Handler
app.use((err, req, res, next) => {
  console.error('[Error]', err);
  res.status(500).json({ success: false, error: 'Internal server error' });
});

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`
  🚀 ===================================================
     COOPLE BACKEND SERVER LIVE
     "Meet First, Match Later" Proximity Engine
  ======================================================
     URL:      http://127.0.0.1:${PORT}
     Health:   http://127.0.0.1:${PORT}/api/v1/health
     Meets:    http://127.0.0.1:${PORT}/api/v1/meets
     Venues:   http://127.0.0.1:${PORT}/api/v1/venues
     Users:    http://127.0.0.1:${PORT}/api/v1/users
     Database: SQLite WAL Persistent Store
  ======================================================
  `);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('Received SIGTERM, shutting down...');
  server.close(() => process.exit(0));
});

module.exports = app;
