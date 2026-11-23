# VPN Proxy Server

A lightweight Node.js/Express proxy server that caches VPNGate API responses for the Flutter VPN mobile application.

## Features

- ✅ **Caching**: 10-minute cache to reduce API load
- ✅ **Retry Logic**: Automatic retry with exponential backoff
- ✅ **CORS Support**: Configured for mobile app access
- ✅ **Health Monitoring**: Built-in health check and cache stats endpoints
- ✅ **Security**: Helmet middleware for security headers
- ✅ **Compression**: Gzip compression for responses

## Installation

```bash
cd backend
npm install
```

## Configuration

Copy `.env.example` to `.env` and configure:

```bash
cp .env.example .env
```

Environment variables:
- `PORT`: Server port (default: 5000)
- `NODE_ENV`: Environment (development/production)
- `CORS_ORIGIN`: CORS allowed origins (* for development)
- `CACHE_TTL`: Cache time-to-live in seconds (default: 600)
- `CACHE_CHECK_PERIOD`: Cache cleanup interval in seconds (default: 120)

## Running the Server

### Development mode (with auto-reload):
```bash
npm run dev
```

### Production mode:
```bash
npm start
```

## API Endpoints

### Get VPN Servers
```
GET /api/vpn-servers
```

Returns the VPNGate CSV data. Response includes `X-Cache-Status` header (HIT/MISS).

**Example:**
```bash
curl http://localhost:5000/api/vpn-servers
```

### Health Check
```
GET /health
```

Returns server health status and cache statistics.

**Response:**
```json
{
  "status": "healthy",
  "uptime": 123.456,
  "cache": {
    "keys": 1,
    "hits": 42,
    "misses": 3
  }
}
```

### Clear Cache
```
POST /api/cache/clear
```

Manually clears all cached data.

**Example:**
```bash
curl -X POST http://localhost:5000/api/cache/clear
```

### Cache Statistics
```
GET /api/cache/stats
```

Returns detailed cache statistics.

## Error Handling

The server implements:
- **Retry Logic**: Up to 3 retries with exponential backoff (1s, 2s, 3s)
- **Timeout**: 20-second request timeout
- **Graceful Errors**: Returns proper HTTP status codes and error messages

**Error Response Format:**
```json
{
  "error": "Failed to fetch VPN servers",
  "message": "timeout of 20000ms exceeded",
  "timestamp": "2023-11-23T12:00:00.000Z"
}
```

## Deployment

### Using PM2 (recommended for production):

```bash
npm install -g pm2
pm2 start server.js --name vpn-proxy
pm2 save
pm2 startup
```

### Using Docker:

```bash
docker build -t vpn-proxy .
docker run -p 5000:5000 --env-file .env vpn-proxy
```

## Monitoring

Monitor the server using:

```bash
# Watch logs in development
npm run dev

# PM2 logs in production
pm2 logs vpn-proxy

# Check health
curl http://localhost:5000/health
```

## Security Considerations

- Use specific CORS origins in production (not `*`)
- Set `NODE_ENV=production` in production
- Use HTTPS with a reverse proxy (nginx/Apache)
- Implement rate limiting for public deployments
- Monitor and set appropriate cache TTL values

## License

MIT
