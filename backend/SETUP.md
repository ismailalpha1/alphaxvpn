# Backend Server Setup & Configuration Guide

## Quick Start

```bash
cd backend
npm install
npm run dev
```

The server will start on `http://localhost:5000`

## Environment Variables

Create a `.env` file in the backend directory (copy from `.env.example`):

```env
# Server Configuration
PORT=5000
NODE_ENV=development

# CORS Configuration
CORS_ORIGIN=*

# Cache Configuration (in seconds)
CACHE_TTL=600
CACHE_CHECK_PERIOD=120
```

## API Documentation

### 1. Get VPN Servers
Fetches VPN server list from VPNGate with caching.

**Endpoint:** `GET /api/vpn-servers`

**Response:** CSV format VPN server data

**Headers:**
- `X-Cache-Status: HIT` - Served from cache
- `X-Cache-Status: MISS` - Fresh data from VPNGate

**Example:**
```bash
curl http://localhost:5000/api/vpn-servers
```

### 2. Health Check
Returns server health and cache statistics.

**Endpoint:** `GET /health`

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

### 3. Clear Cache
Manually clears all cached data.

**Endpoint:** `POST /api/cache/clear`

**Response:**
```json
{
  "message": "Cache cleared",
  "clearedKeys": 1
}
```

### 4. Cache Statistics
Detailed cache statistics and performance metrics.

**Endpoint:** `GET /api/cache/stats`

**Response:**
```json
{
  "keys": ["vpn_servers"],
  "stats": {
    "hits": 42,
    "misses": 3,
    "keys": 1,
    "ksize": 1024,
    "vsize": 102400
  }
}
```

## Error Handling

The server implements comprehensive error handling:

### Retry Logic
- **Max Retries:** 3 attempts
- **Retry Delay:** 1 second (increases with each retry)
- **Timeout:** 20 seconds per request

### Error Responses

**503 Service Unavailable** - VPNGate API failure:
```json
{
  "error": "Failed to fetch VPN servers",
  "message": "timeout of 20000ms exceeded",
  "timestamp": "2023-11-23T12:00:00.000Z"
}
```

**404 Not Found** - Invalid endpoint:
```json
{
  "error": "Not found",
  "path": "/invalid"
}
```

**500 Internal Server Error** - Unexpected error:
```json
{
  "error": "Internal server error",
  "message": "Something went wrong"
}
```

## Monitoring

### View Logs
```bash
# Development mode (console output)
npm run dev

# Production with PM2
pm2 logs vpn-proxy

# Follow logs
pm2 logs vpn-proxy --lines 100
```

### Monitor Cache Performance
```bash
# Real-time cache stats
watch -n 5 'curl -s http://localhost:5000/api/cache/stats | json_pp'

# Health check
curl http://localhost:5000/health
```

## Production Deployment

### Option 1: PM2 (Recommended)

```bash
# Install PM2 globally
npm install -g pm2

# Start the server
cd backend
pm2 start server.js --name vpn-proxy

# Save PM2 configuration
pm2 save

# Setup PM2 to start on boot
pm2 startup
```

**PM2 Commands:**
```bash
pm2 list              # List all processes
pm2 stop vpn-proxy    # Stop the server
pm2 restart vpn-proxy # Restart the server
pm2 delete vpn-proxy  # Remove from PM2
pm2 logs vpn-proxy    # View logs
pm2 monit             # Monitor resources
```

### Option 2: Docker

**Create Dockerfile:**
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 5000

CMD ["node", "server.js"]
```

**Build and Run:**
```bash
cd backend
docker build -t vpn-proxy .
docker run -d -p 5000:5000 --name vpn-proxy --env-file .env vpn-proxy
```

**Docker Commands:**
```bash
docker logs vpn-proxy       # View logs
docker stop vpn-proxy       # Stop container
docker start vpn-proxy      # Start container
docker restart vpn-proxy    # Restart container
```

### Option 3: Systemd Service

**Create `/etc/systemd/system/vpn-proxy.service`:**
```ini
[Unit]
Description=VPN Proxy Server
After=network.target

[Service]
Type=simple
User=your-user
WorkingDirectory=/path/to/backend
Environment=NODE_ENV=production
ExecStart=/usr/bin/node server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

**Enable and Start:**
```bash
sudo systemctl enable vpn-proxy
sudo systemctl start vpn-proxy
sudo systemctl status vpn-proxy
```

## Security Best Practices

### 1. CORS Configuration
In production, restrict CORS origins:
```env
CORS_ORIGIN=https://yourdomain.com,https://app.yourdomain.com
```

### 2. Reverse Proxy (nginx)
Use nginx for HTTPS and additional security:

```nginx
server {
    listen 443 ssl http2;
    server_name api.yourdomain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

### 3. Rate Limiting
Install and configure express-rate-limit:
```bash
npm install express-rate-limit
```

Add to `server.js`:
```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});

app.use('/api/', limiter);
```

### 4. Environment Variables
Never commit `.env` files. Use environment management tools in production.

## Performance Tuning

### Cache Configuration
Adjust cache TTL based on your needs:

```env
# Short TTL for frequently updated data
CACHE_TTL=300  # 5 minutes

# Long TTL for stable data
CACHE_TTL=1800  # 30 minutes
```

### Node.js Memory
For high-traffic scenarios:
```bash
NODE_OPTIONS="--max-old-space-size=4096" node server.js
```

### Clustering
Utilize multiple CPU cores:
```bash
pm2 start server.js -i max --name vpn-proxy
```

## Troubleshooting

### Server won't start
```bash
# Check if port is already in use
lsof -i :5000
netstat -ano | findstr :5000  # Windows

# Kill the process
kill -9 <PID>
```

### High memory usage
```bash
# Monitor memory
pm2 monit

# Restart with memory limit
pm2 start server.js --max-memory-restart 500M
```

### VPNGate API timeout
- Check internet connectivity
- Verify VPNGate.net is accessible: `curl https://www.vpngate.net/api/iphone/`
- Increase timeout in server.js if needed

### Cache not working
```bash
# Check cache stats
curl http://localhost:5000/api/cache/stats

# Clear and restart
curl -X POST http://localhost:5000/api/cache/clear
pm2 restart vpn-proxy
```

## Maintenance

### Update Dependencies
```bash
# Check for outdated packages
npm outdated

# Update packages
npm update

# Audit security
npm audit
npm audit fix
```

### Backup Configuration
Regularly backup your `.env` and any custom configurations.

### Log Rotation
Configure PM2 log rotation:
```bash
pm2 install pm2-logrotate
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 7
```

## Support & Contributing

For issues and questions, please refer to the main project README.
