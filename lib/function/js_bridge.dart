import 'dart:convert';

/// Shared JS bridge utilities for WebView <-> Flutter messaging.
/// Provides a JS snippet to inject into the page and a Dart parser helper.
const String jsBridgeScript = r'''
// Flutter bridge helper
window.FlutterBridge = {
  post: function(handler, data) {
    try {
      var msg = { handler: handler, data: data };
      if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
        window.flutter_inappwebview.callHandler(handler, data);
      } else if (window.FlutterChannel && window.FlutterChannel.postMessage) {
        window.FlutterChannel.postMessage(JSON.stringify(msg));
      } else if (window.postMessage) {
        window.postMessage({ type: handler, data: data }, '*');
      }
    } catch (e) {}
  }
};

// Forward generic postMessage pythonCode events to Flutter
window.addEventListener('message', function(event) {
  try {
    if (event.data && event.data.type === 'pythonCode') {
      window.FlutterBridge.post('pythonCodeChanged', event.data.code);
    }
  } catch (e) {}
});
''';

/// Parse a JSON message received from JS channels.
Map<String, dynamic>? parseJsMessage(String message) {
  try {
    final decoded = jsonDecode(message) as Map<String, dynamic>;
    return decoded;
  } catch (e) {
    return null;
  }
}

/// Encode a message to send to the page (not used yet).
String encodeJsMessage(String handler, dynamic data) =>
    jsonEncode({'handler': handler, 'data': data});

// Basic Python code validation / sanitization utilities
const int kMaxPythonCodeLength = 20000;

/// Returns true if the code looks valid (not empty, below max length, no binary control chars).
bool validatePythonCode(String code) {
  if (code.trim().isEmpty) return false;
  if (code.length > kMaxPythonCodeLength) return false;
  // Disallow C0 control characters except tab/newline/carriage return
  final badControl = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]');
  if (badControl.hasMatch(code)) return false;
  return true;
}

/// Sanitize code by removing disallowed control characters and truncating to max length.
String sanitizePythonCode(String code) {
  final cleaned = code.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
  if (cleaned.length <= kMaxPythonCodeLength) return cleaned;
  return cleaned.substring(0, kMaxPythonCodeLength);
}
