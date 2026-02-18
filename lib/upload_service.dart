import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';

/// Service for uploading Python files to a remote server
class UploadService {
  /// Current API endpoint URL
  String _apiUrl;

  UploadService({String? apiUrl}) : _apiUrl = apiUrl ?? AppConfig.apiBaseUrl;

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
            Duration(seconds: AppConfig.apiTimeoutSeconds),
            onTimeout: () {
              throw UploadException('Request timed out');
            },
          );

      // Handle response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);
        return UploadResult.success(
          message: responseData['message'] ?? 'Upload successful',
          data: responseData,
        );
      } else {
        return UploadResult.failure(
          message: 'Upload failed with status ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      return UploadResult.failure(message: 'Network error: ${e.message}');
    } on UploadException catch (e) {
      return UploadResult.failure(message: e.message);
    } catch (e) {
      return UploadResult.failure(message: 'Unexpected error: ${e.toString()}');
    }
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
