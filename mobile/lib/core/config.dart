/// Build-time configuration.
///
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
library;

/// 10.0.2.2 is the host computer as seen from the Android emulator.
const String defaultApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000');

const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String appUserAgent = 'pk.agrioptima.agrioptima';
