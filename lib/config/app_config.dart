/// App-wide configuration values.
///
/// This file holds settings that are shared across the entire app,
/// such as the backend API base URL and app identity.
class AppConfig {
  // Private constructor so this class is never instantiated.
  // We only use its static fields.
  AppConfig._();

  /// Display name of the application.
  static const String appName = 'Legal Metrology Compliance Scanner';

  /// Short name shown in the app bar.
  static const String appShortName = 'LMCS';

  /// Version string shown on the login screen.
  static const String appVersion = 'v0.1.0 (prototype)';

  /// Base URL of the FastAPI backend.
  ///
  /// IMPORTANT: This is a placeholder. Your teammate (Part B) will provide
  /// the actual deployed URL. Until then, requests to this URL will fail,
  /// which is expected during early UI development.
  ///
  /// When running on an Android emulator or physical device, "localhost"
  /// refers to the phone itself, NOT your laptop. Your teammate must
  /// provide a reachable URL (or you will use a tool like ngrok).
  static const String apiBaseUrl = 'http://10.0.2.2:8000';

  /// Timeout for API requests in seconds.
  static const int apiTimeoutSeconds = 20;
}