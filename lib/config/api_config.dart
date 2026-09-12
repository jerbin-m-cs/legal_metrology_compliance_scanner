/// Central configuration for all backend API access.
///
/// IMPORTANT: The `useMock` flag controls whether the app talks to a mock
/// (in-app) API or the real FastAPI backend. Flip it to `false` only after
/// you have updated `baseUrl` to a reachable address.
class ApiConfig {
  ApiConfig._();

  /// Set to `true` to use the in-app mock. Set to `false` to call the real
  /// backend at [baseUrl].
  ///
  /// Keep this `true` until your teammate's FastAPI is deployed and
  /// reachable from your phone.
  static const bool useMock = true;

  /// Base URL of the real backend. Only used when [useMock] is `false`.
  ///
  /// Examples:
  ///   Local LAN (same WiFi):  'http://192.168.1.42:8000'
  ///   Android emulator:        'http://10.0.2.2:8000'
  ///   Cloud Run:               'https://lmcs-backend-xxxxx.run.app'
  ///   ngrok tunnel:            'https://abcd-1234.ngrok-free.app'
  static const String baseUrl = 'http://10.0.2.2:8000';

  /// Request timeout for API calls.
  static const Duration requestTimeout = Duration(seconds: 30);
}