# AlphaX VPN

Simple, Decent & Free VPN Application based on OpenVPN Protocol.

## Features

- 🌍 Many Free Public Servers (From: https://www.vpngate.net/en/)
- 🔒 Secure OpenVPN Protocol
- ✅ No Signing Required
- 🌐 IP Address Test
- 💾 Data Caching with Fallback Support
- 📱 Decent UI with Material Design
- ⚡ Backend Proxy Server with Retry Logic

## Architecture

This project consists of two components:

### 1. Flutter Mobile App
- Cross-platform VPN client (Android/iOS)
- OpenVPN integration via native platform channels
- State management with Provider
- Local caching with Hive
- Automatic fallback to direct API if backend unavailable

### 2. Node.js Backend Server
- Proxy server for VPNGate API
- Response caching (10-minute TTL)
- Retry logic with exponential backoff
- CORS support for mobile app
- Health monitoring endpoints

## Setup Instructions

### Prerequisites

- Flutter SDK (>=3.0.2)
- Node.js (>=14.0.0)
- Android Studio / Xcode for mobile development

### Backend Server Setup

1. Navigate to the backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Configure environment (optional):
```bash
cp .env.example .env
# Edit .env if needed
```

4. Start the server:
```bash
# Development mode with auto-reload
npm run dev

# Production mode
npm start
```

The server will run on `http://localhost:5000`

**Backend API Endpoints:**
- `GET /api/vpn-servers` - Get VPN server list
- `GET /health` - Health check and cache stats
- `POST /api/cache/clear` - Clear cache
- `GET /api/cache/stats` - Get cache statistics

### Flutter App Setup

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
# Android
flutter run

# iOS
flutter run -d ios

# Specific device
flutter run -d <device-id>
```

## Configuration

### Backend Configuration (`backend/.env`)

```env
PORT=5000
NODE_ENV=development
CORS_ORIGIN=*
CACHE_TTL=600
CACHE_CHECK_PERIOD=120
```

### Flutter App Configuration

By default, the app requests the server list directly from
`https://www.vpngate.net/api/iphone/`; it does not require the backend.
To use a deployed HTTPS backend, pass its URL when building or running:

```bash
flutter run --dart-define=BACKEND_URL=https://your-host/api/vpn-servers
```

If the backend fails, the app falls back to VPN Gate. `localhost` on a phone
refers to the phone itself, not the development computer.

The Android VPN settings menu opens the system settings, where users can enable
Always-on VPN and "Block connections without VPN" if supported. The app does
not enable or verify these settings automatically; test them on the device.

## Error Handling

The app implements robust error handling:

Server-list failures show a retry option and retain cached servers when
available. Cached and volunteer-operated servers may no longer be reachable.

## Project Structure

```
alphaxvpn/
├── backend/                 # Node.js proxy server
│   ├── server.js           # Main server file
│   ├── package.json        # Dependencies
│   ├── .env.example        # Environment template
│   └── README.md           # Backend documentation
├── lib/                    # Flutter app source
│   ├── Controller/
│   │   ├── Api/
│   │   │   └── apis.dart   # API client with fallback
│   │   └── services/
│   │       └── vpn_engine.dart
│   ├── Models/             # Data models
│   ├── Views/              # UI screens
│   └── main.dart           # App entry point
├── android/                # Android native code
├── ios/                    # iOS native code
├── assets/                 # Images, animations
└── pubspec.yaml           # Flutter dependencies
```

## Development

### Testing Backend Server

```bash
# Check server health
curl http://localhost:5000/health

# Test VPN servers endpoint
curl http://localhost:5000/api/vpn-servers

# View cache statistics
curl http://localhost:5000/api/cache/stats

# Clear cache
curl -X POST http://localhost:5000/api/cache/clear
```

### Flutter Development

```bash
# Run with hot reload
flutter run

# Build APK
flutter build apk

# Build iOS
flutter build ios

# Analyze code
flutter analyze

# Format code
flutter format lib/
```

## Deployment

### Backend Deployment

**Using PM2 (recommended):**
```bash
cd backend
npm install -g pm2
pm2 start server.js --name vpn-proxy
pm2 save
pm2 startup
```

**Using Docker:**
```bash
cd backend
docker build -t vpn-proxy .
docker run -p 5000:5000 --env-file .env vpn-proxy
```

### Mobile App Deployment

**Android:**
```bash
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

**iOS:**
```bash
flutter build ios --release
# Open ios/Runner.xcworkspace in Xcode for signing and publishing
```

## Troubleshooting

### Backend not connecting
- Ensure backend server is running: `curl http://localhost:5000/health`
- Check firewall settings
- The app will automatically fallback to direct API

### VPN connection issues
- Verify OpenVPN configuration in native code
- Check device VPN permissions
- Review logs: `flutter logs`

### Build errors
- Run `flutter clean && flutter pub get`
- Update Flutter SDK: `flutter upgrade`
- Check platform-specific requirements

## License

MIT

## Credits

- VPN servers provided by [VPNGate.net](https://www.vpngate.net/)
- Built with Flutter and OpenVPN
