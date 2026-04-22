/*
  App configuration file

  This file contains all configurable settings for the Xploria app.
  Update these values according to your deployment environment.
*/

class AppConfig {
  // API Configuration
  /// The base URL for the API endpoint where Python files will be uploaded.
  ///
  /// For remote server uploads, use an HTTP or HTTPS URL.
  /// For local simulation targets (e.g. shared folder mounted into VirtualBox),
  /// use a local directory path or a file URI like:
  ///   file:///C:/Users/Shared/RaspberryUploads
  static const String apiBaseUrl = 'http://192.168.1.11:5000/upload';

  /// API timeout duration in seconds
  static const int apiTimeoutSeconds = 30;

  /// Enable saving uploaded Python files to a local folder instead of HTTP.
  ///
  /// Use this only when you want local folder simulation. If you are using
  /// a Flask/HTTP endpoint, keep this false.
  static const bool enableLocalSimulationUpload = false;

  /// Optional local shared directory for Raspberry OS simulation.
  /// When configured and local simulation is enabled, the app writes Python
  /// files directly into this shared folder.
  static const String raspberryOsSharedDirectory =
      r'C:\Users\barak\Documents\sharedwork';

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
