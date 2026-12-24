const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const NodeCache = require('node-cache');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Cache setup: 10 minutes TTL, check every 2 minutes
const cache = new NodeCache({
  stdTTL: 600,
  checkperiod: 120,
  useClones: false
});

// Middleware
app.use(helmet());
app.use(compression());
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  methods: ['GET']
}));
app.use(rateLimit);
app.use(express.json());

// Minimal in-memory per-IP rate limit (60 requests/minute)
const hits = new Map();
function rateLimit(req, res, next) {
  const now = Date.now();
  const entry = hits.get(req.ip);
  if (!entry || now > entry.reset) {
    hits.set(req.ip, { count: 1, reset: now + 60000 });
    return next();
  }
  if (++entry.count > 60) {
    return res.status(429).json({ error: 'Too many requests' });
  }
  next();
}
setInterval(() => {
  const now = Date.now();
  for (const [ip, e] of hits) if (now > e.reset) hits.delete(ip);
}, 60000).unref();

// Admin endpoints require ADMIN_TOKEN (disabled when unset)
function requireAdmin(req, res, next) {
  const token = process.env.ADMIN_TOKEN;
  if (!token || req.get('Authorization') !== `Bearer ${token}`) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  next();
}

// VPNGate API endpoint
const VPNGATE_API_URL = 'https://www.vpngate.net/api/iphone/';

// Request retry configuration
const MAX_RETRIES = 3;
const RETRY_DELAY = 1000; // 1 second

/**
 * Fetch data from VPNGate API with retry logic
 */
async function fetchVPNGateData(retryCount = 0) {
  try {
    const response = await axios.get(VPNGATE_API_URL, {
      timeout: 20000,
      headers: {
        'User-Agent': 'VPN-Proxy-Server/1.0'
      }
    });

    if (response.status === 200 && response.data) {
      return response.data;
    }

    throw new Error(`Invalid response: ${response.status}`);
  } catch (error) {
    if (retryCount < MAX_RETRIES) {
      console.log(`Retry ${retryCount + 1}/${MAX_RETRIES} after error:`, error.message);
      await new Promise(resolve => setTimeout(resolve, RETRY_DELAY * (retryCount + 1)));
      return fetchVPNGateData(retryCount + 1);
    }
    throw error;
  }
}

/**
 * Get VPN servers from cache or fetch new data
 */
async function getVPNServers() {
  const cacheKey = 'vpn_servers';

  // Check cache first
  const cachedData = cache.get(cacheKey);
  if (cachedData) {
    console.log('Serving from cache');
    return { data: cachedData, fromCache: true };
  }

  // Fetch fresh data
  console.log('Fetching from VPNGate API...');
  const data = await fetchVPNGateData();

  // Store in cache
  cache.set(cacheKey, data);
  console.log('Data cached successfully');

  return { data, fromCache: false };
}

// Health check endpoint
app.get('/health', (req, res) => {
  const cacheStats = cache.getStats();
  res.json({
    status: 'healthy',
    uptime: process.uptime(),
    cache: {
      keys: cache.keys().length,
      hits: cacheStats.hits,
      misses: cacheStats.misses
    }
  });
});

// Main API endpoint: Get VPN servers
app.get('/api/vpn-servers', async (req, res) => {
  try {
    const { data, fromCache } = await getVPNServers();

    res.set({
      'X-Cache-Status': fromCache ? 'HIT' : 'MISS',
      'Content-Type': 'text/plain; charset=utf-8'
    });

    res.send(data);
  } catch (error) {
    console.error('Error fetching VPN servers:', error.message);

    res.status(503).json({
      error: 'Failed to fetch VPN servers',
      timestamp: new Date().toISOString()
    });
  }
});

// Cache management endpoint
app.post('/api/cache/clear', requireAdmin, (req, res) => {
  const keys = cache.keys();
  cache.flushAll();
  res.json({
    message: 'Cache cleared',
    clearedKeys: keys.length
  });
});

// Get cache statistics
app.get('/api/cache/stats', requireAdmin, (req, res) => {
  const stats = cache.getStats();
  res.json({
    keys: cache.keys(),
    stats: {
      hits: stats.hits,
      misses: stats.misses,
      keys: stats.keys,
      ksize: stats.ksize,
      vsize: stats.vsize
    }
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not found',
    path: req.path
  });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({
    error: 'Internal server error',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Something went wrong'
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`\n🚀 VPN Proxy Server running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/health`);
  console.log(`🔌 VPN API: http://localhost:${PORT}/api/vpn-servers`);
  console.log(`💾 Cache TTL: ${cache.options.stdTTL}s\n`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received, closing server...');
  cache.flushAll();
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('\nSIGINT received, closing server...');
  cache.flushAll();
  process.exit(0);
});
