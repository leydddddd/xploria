import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart' as config;
import 'package:xplorias/function/logger.dart';

/// Service for uploading Python files to a remote server
class UploadService {
  /// Current API endpoint URL
  String _apiUrl;

  UploadService({String? apiUrl})
    : _apiUrl = apiUrl ?? config.AppConfig.apiBaseUrl;

  /// Update the API endpoint URL
  void setApiUrl(String url) {
    _apiUrl = url;
  }

  /// Upload Python code to the server
  ///
  /// [pythonCode] - The Python code as a string
  /// [filename] - Optional filename for the uploaded file
  /// [metadata] - Optional metadata to include with the upload
  ///
  /// Returns a [Future<UploadResult>] containing the upload status and response
  Future<UploadResult> uploadPythonCode({
    required String pythonCode,
    String? filename,
    Map<String, dynamic>? metadata,
  }) async {
    // Basic validation
    if (pythonCode.trim().isEmpty) {
      Logger.warn('upload aborted: empty pythonCode');
      Metrics.increment('upload_empty_requests');
      return UploadResult.failure(message: 'No code provided');
    }

    Logger.info('Starting upload to $_apiUrl', tag: 'upload');
    Logger.info('payload size: ${pythonCode.length}', tag: 'upload');

    const int maxRetries = 3;
    const Duration initialBackoff = Duration(seconds: 1);

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        // Prepare the request body
        final Map<String, dynamic> body = {
          'code': pythonCode,
          'language': 'python',
          'timestamp': DateTime.now().toIso8601String(),
        };

        if (filename != null) {
          body['filename'] = filename;
        }

        if (metadata != null) {
          body['metadata'] = metadata;
        }

        // Send POST request
        final response = await http
            .post(
              Uri.parse(_apiUrl),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode(body),
            )
            .timeout(
              Duration(seconds: config.AppConfig.apiTimeoutSeconds),
              onTimeout: () {
                throw UploadException('Request timed out');
              },
            );

        // Handle response
        if (response.statusCode >= 200 && response.statusCode < 300) {
          Map<String, dynamic>? responseData;
          try {
            responseData = jsonDecode(response.body) as Map<String, dynamic>?;
          } catch (_) {
            responseData = null;
          }
          final message = responseData != null
              ? (responseData['message'] as String? ?? 'Upload successful')
              : (response.body.isNotEmpty ? response.body : 'Upload successful');
          Logger.info('Upload successful (attempt $attempt)', tag: 'upload');
          Metrics.increment('upload_success');
          Metrics.increment('upload_attempts_total', attempt);
          return UploadResult.success(message: message, data: responseData);
        } else {
          String serverMessage = response.body;
          try {
            final decoded = jsonDecode(response.body) as Map<String, dynamic>?;
            if (decoded != null && decoded['message'] != null) {
              serverMessage = decoded['message'].toString();
            }
          } catch (_) {}
          Logger.warn('Upload returned ${response.statusCode}: $serverMessage', tag: 'upload');
          Metrics.increment('upload_failure_http_${response.statusCode}');
          return UploadResult.failure(
            message:
                'Upload failed (status ${response.statusCode}): ${serverMessage.isNotEmpty ? serverMessage : 'No server message'}',
            statusCode: response.statusCode,
          );
        }
      } on http.ClientException catch (e) {
        Logger.warn('Network error on upload attempt $attempt: ${e.toString()}', tag: 'upload');
        Metrics.increment('upload_retry');
        if (attempt == maxRetries) {
          Logger.error('Network error final attempt: ${e.toString()}', error: e, tag: 'upload');
          return UploadResult.failure(message: 'Network error: ${e.toString()}');
        }
      } on UploadException catch (e) {
        Logger.error('Upload exception: ${e.message}', error: e, tag: 'upload');
        return UploadResult.failure(message: e.message);
      } catch (e, st) {
        Logger.warn('Unexpected error on upload attempt $attempt: ${e.toString()}', tag: 'upload');
        Metrics.increment('upload_retry');
        if (attempt == maxRetries) {
          Logger.error('Unexpected error final attempt: ${e.toString()}', error: e, stackTrace: st, tag: 'upload');
          return UploadResult.failure(message: 'Unexpected error: ${e.toString()}');
        }
      }

      // backoff before retrying
      await Future.delayed(initialBackoff * (1 << (attempt - 1)));
    }

    Logger.error('Upload failed after $maxRetries retries', tag: 'upload');
    Metrics.increment('upload_failed');
    return UploadResult.failure(message: 'Upload failed after retries');
  }

  /// Upload multiple Python files
  Future<List<UploadResult>> uploadMultiplePythonCodes({
    required List<PythonFile> files,
  }) async {
    final List<UploadResult> results = [];

    for (final file in files) {
      final result = await uploadPythonCode(
        pythonCode: file.code,
        filename: file.filename,
        metadata: file.metadata,
      );
      results.add(result);
    }

    return results;
  }
}

/// Data class representing a Python file to upload
class PythonFile {
  final String code;
  final String filename;
  final Map<String, dynamic>? metadata;

  PythonFile({required this.code, required this.filename, this.metadata});
}

/// Result of an upload operation
class UploadResult {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final int? statusCode;

  UploadResult._({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });

  factory UploadResult.success({
    required String message,
    Map<String, dynamic>? data,
  }) {
    return UploadResult._(success: true, message: message, data: data);
  }

  factory UploadResult.failure({required String message, int? statusCode}) {
    return UploadResult._(
      success: false,
      message: message,
      statusCode: statusCode,
    );
  }
}

/// Exception thrown during upload operations
class UploadException implements Exception {
  final String message;

  UploadException(this.message);

  @override
  String toString() => 'UploadException: $message';
}
