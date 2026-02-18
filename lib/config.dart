/// App configuration file
///
/// This file contains all configurable settings for the Xploria app.
/// Update these values according to your deployment environment.

class AppConfig {
  // API Configuration
  /// The base URL for the API endpoint where Python files will be uploaded
  /// Update this with your actual server URL
  static const String apiBaseUrl = 'https://api.restful-api.dev/objects';

  /// API timeout duration in seconds
  static const int apiTimeoutSeconds = 30;

  // WebView Configuration
  /// Enable JavaScript in WebView (required for PXT editor)
  static const bool enableJavaScript = true;

  /// Enable debugging for WebView (useful for development)
  static const bool enableWebViewDebugging = true;

  /// Allow inline media playback in WebView
  static const bool allowInlineMediaPlayback = true;

  // Editor Configuration
  /// Enable automatic code generation when blocks change
  static const bool autoGenerateCode = true;

  /// Debounce delay in milliseconds for code generation
  static const int codeGenerationDebounceMs = 500;

  // UI Configuration
  /// App title
  static const String appTitle = 'Xploria - Visual Programming';

  /// Enable dark mode support
  static const bool enableDarkMode = true;

  // Feature Flags
  /// Enable upload functionality
  static const bool enableUpload = true;

  /// Enable local file saving
  static const bool enableLocalSave = false;

  /// Enable project sharing
  static const bool enableSharing = false;
}
