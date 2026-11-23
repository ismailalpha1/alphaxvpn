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

The app automatically handles backend connectivity:
- **Primary**: Backend server at `http://localhost:5000/api/vpn-servers`
- **Fallback**: Direct VPNGate API at `https://www.vpngate.net/api/iphone/`
- **Retry Logic**: 2 retries with 2-second delay between attempts

Configuration constants are in [`lib/Controller/Api/apis.dart`](lib/Controller/Api/apis.dart):

```dart
static const String _backendUrl = 'http://localhost:5000/api/vpn-servers';
static const String _fallbackUrl = 'https://www.vpngate.net/api/iphone/';
static const int _maxRetries = 2;
static const Duration _retryDelay = Duration(seconds: 2);
```

## Error Handling

The app implements robust error handling:

1. **Backend Connection**: Attempts to connect to local backend server
2. **Automatic Fallback**: Falls back to direct VPNGate API on backend failure
3. **Retry Logic**: Retries failed requests up to 2 times
4. **User Feedback**: Logs all connection attempts and errors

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
