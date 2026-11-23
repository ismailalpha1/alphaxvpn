# Flutter App Configuration Guide

## Overview

The Flutter VPN app automatically handles backend connectivity with built-in fallback and retry mechanisms.

## API Configuration

### Connection Flow

1. **Primary**: Attempts to connect to backend server (`localhost:5000`)
2. **Fallback**: Falls back to direct VPNGate API on failure
3. **Retry**: Retries up to 2 times with 2-second delays

### Configuration File

Edit [`lib/Controller/Api/apis.dart`](lib/Controller/Api/apis.dart):

```dart
class Api {
  // Primary backend server
  static const String _backendUrl = 'http://localhost:5000/api/vpn-servers';

  // Fallback to direct VPNGate API
  static const String _fallbackUrl = 'https://www.vpngate.net/api/iphone/';

  // Retry configuration
  static const int _maxRetries = 2;
  static const Duration _retryDelay = Duration(seconds: 2);
}
```

## Deployment Configurations

### Development (Local Testing)

Backend server on same machine:
```dart
static const String _backendUrl = 'http://localhost:5000/api/vpn-servers';
```

### Production (Remote Backend)

Replace localhost with your server address:
```dart
static const String _backendUrl = 'https://api.yourdomain.com/api/vpn-servers';
```

### No Backend (Direct API Only)

Comment out backend URL to use direct API only:
```dart
// static const String _backendUrl = 'http://localhost:5000/api/vpn-servers';
static const String _fallbackUrl = 'https://www.vpngate.net/api/iphone/';
```

## Network Permissions

### Android

Ensure internet permission in [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml):

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

For HTTP connections (development), add:
```xml
<application
    android:usesCleartextTraffic="true">
    ...
</application>
```

### iOS

For HTTP connections (development), add to [`ios/Runner/Info.plist`](ios/Runner/Info.plist):

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## Error Handling

The app logs all connection attempts:

```dart
log('Attempting to fetch from backend server...');
log('Successfully fetched from backend server');
log('Backend error: ...');
log('Retrying with fallback API (attempt X/2)...');
log('Successfully fetched from fallback API');
```

View logs during development:
```bash
flutter logs
```

## Testing Connectivity

### Test Backend Connection

```dart
// Add to your test code
try {
  final servers = await Api.getVpnServers();
  print('Loaded ${servers.length} servers');
} catch (e) {
  print('Error: $e');
}
```

### Manual Testing

```bash
# Test backend availability
curl http://localhost:5000/health

# Test VPN servers endpoint
curl http://localhost:5000/api/vpn-servers
```

## Build Configurations

### Development Build

```bash
flutter run
```

### Release Build (Android)

```bash
flutter build apk --release
```

Update backend URL for production before building.

### Release Build (iOS)

```bash
flutter build ios --release
```

Then sign and distribute via Xcode.

## Troubleshooting

### Backend not connecting
- Check backend server is running: `curl http://localhost:5000/health`
- Verify network permissions in manifest files
- Check firewall settings
- App will automatically fallback to direct API

### SSL/TLS errors
- Ensure using HTTPS in production
- Remove `usesCleartextTraffic` for production builds
- Check certificate validity

### Timeout errors
- Increase timeout duration in `apis.dart`
- Check network stability
- Verify backend server performance

## Security Notes

### Production Checklist

- [ ] Use HTTPS for backend URLs
- [ ] Remove `usesCleartextTraffic` from Android manifest
- [ ] Remove `NSAllowsArbitraryLoads` from iOS Info.plist
- [ ] Enable certificate pinning (optional)
- [ ] Implement API key authentication (if needed)
- [ ] Enable ProGuard/R8 obfuscation for Android

### Certificate Pinning (Optional)

For enhanced security, implement certificate pinning:

```yaml
# pubspec.yaml
dependencies:
  http_certificate_pinning: ^2.0.0
```

```dart
// In apis.dart
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

static Future<String> _fetchRawData() async {
  final client = HttpCertificatePinning.build(
    sha256: ['YOUR_CERTIFICATE_SHA256'],
    timeout: 15,
  );
  
  final response = await client.get(_backendUrl);
  return response.body;
}
```

## Additional Resources

- [Flutter Networking Documentation](https://flutter.dev/docs/cookbook/networking)
- [VPNGate API Documentation](https://www.vpngate.net/en/api.aspx)
- Main project [README.md](../README.md)
- Backend [SETUP.md](../backend/SETUP.md)
