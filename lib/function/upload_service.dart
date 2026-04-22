import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'config.dart' as config;
import 'package:xplorias/function/logger.dart';

/// Service for uploading Python files to a remote server or local simulation folder.
class UploadService {
  /// Current API endpoint URL or local upload directory path.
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

    // Local directory upload simulation
    final localResult = await _attemptLocalSave(
      pythonCode: pythonCode,
      filename: filename,
      metadata: metadata,
    );
    if (localResult != null) {
      return localResult;
    }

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
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;

          // Build a human-readable summary for the UI
          final fixes =
              (responseData['fixes_applied'] as List?)?.cast<String>() ?? [];
          final deps = responseData['dependencies'] as Map<String, dynamic>?;
          final installed = (deps?['installed'] as List?)?.cast<String>() ?? [];
          final unavailable =
              (deps?['unavailable'] as List?)?.cast<String>() ?? [];

          final summary = StringBuffer('Upload successful.');
          if (fixes.isNotEmpty)
            summary.write(' ${fixes.length} auto-fix(es) applied.');
          if (installed.isNotEmpty)
            summary.write(' Installed: ${installed.join(', ')}.');
          if (unavailable.isNotEmpty)
            summary.write(' ⚠ Could not install: ${unavailable.join(', ')}.');

          return UploadResult.success(
            message: summary.toString(),
            data: responseData,
          );
        } else {
          Logger.warn(
            'Upload failed with status ${response.statusCode} on attempt $attempt: ${response.body}',
            tag: 'upload',
          );
          Metrics.increment('upload_retry');
          if (attempt == maxRetries) {
            Logger.error(
              'Upload failed final attempt with status ${response.statusCode}: ${response.body}',
              tag: 'upload',
            );
            return UploadResult.failure(
              message:
                  'Upload failed with status ${response.statusCode}: ${response.body}',
              statusCode: response.statusCode,
            );
          }
        }
      } on http.ClientException catch (e) {
        Logger.warn(
          'Network error on upload attempt $attempt: ${e.toString()}',
          tag: 'upload',
        );
        Metrics.increment('upload_retry');
        if (attempt == maxRetries) {
          Logger.error(
            'Network error final attempt: ${e.toString()}',
            error: e,
            tag: 'upload',
          );
          return UploadResult.failure(
            message: 'Network error: ${e.toString()}',
          );
        }
      } on UploadException catch (e) {
        Logger.error('Upload exception: ${e.message}', error: e, tag: 'upload');
        return UploadResult.failure(message: e.message);
      } catch (e, st) {
        Logger.warn(
          'Unexpected error on upload attempt $attempt: ${e.toString()}',
          tag: 'upload',
        );
        Metrics.increment('upload_retry');
        if (attempt == maxRetries) {
          Logger.error(
            'Unexpected error final attempt: ${e.toString()}',
            error: e,
            stackTrace: st,
            tag: 'upload',
          );
          return UploadResult.failure(
            message: 'Unexpected error: ${e.toString()}',
          );
        }
      }

      // backoff before retrying
      await Future.delayed(initialBackoff * (1 << (attempt - 1)));
    }

    Logger.error('Upload failed after $maxRetries retries', tag: 'upload');
    Metrics.increment('upload_failed');
    return UploadResult.failure(message: 'Upload failed after retries');
  }

  Future<UploadResult?> _attemptLocalSave({
    required String pythonCode,
    String? filename,
    Map<String, dynamic>? metadata,
  }) async {
    final bool apiIsLocalPath =
        _apiUrl.isNotEmpty &&
        (_apiUrl.startsWith('file://') ||
            (Platform.isWindows &&
                RegExp(r'^[A-Za-z]:[\\/]').hasMatch(_apiUrl)) ||
            (!Platform.isWindows && _apiUrl.startsWith('/')));

    final String localPath = apiIsLocalPath
        ? _apiUrl
        : (config.AppConfig.enableLocalSimulationUpload
              ? config.AppConfig.raspberryOsSharedDirectory
              : '');

    if (localPath.isEmpty) {
      return null;
    }

    // Local path target may be configured as a file URI or plain directory path.
    Directory? folder;
    try {
      final uri = Uri.tryParse(localPath);
      if (uri != null && uri.scheme == 'file') {
        folder = Directory(uri.toFilePath(windows: Platform.isWindows));
      } else if (Platform.isWindows &&
          RegExp(r'^[A-Za-z]:[\\/]').hasMatch(localPath)) {
        folder = Directory(localPath);
      } else if (!Platform.isWindows && localPath.startsWith('/')) {
        folder = Directory(localPath);
      }
    } catch (_) {
      folder = null;
    }

    if (folder == null) {
      return null;
    }

    try {
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final String fileName =
          filename ?? 'program_${DateTime.now().millisecondsSinceEpoch}.py';
      final File file = File(
        '${folder.path}${Platform.pathSeparator}$fileName',
      );
      await file.writeAsString(pythonCode, encoding: Utf8Codec());

      Logger.info('Local upload saved to ${file.path}', tag: 'upload');
      Metrics.increment('upload_local_success');
      return UploadResult.success(
        message: 'Saved to local simulation folder: ${file.path}',
        data: {'path': file.path},
      );
    } catch (e) {
      Logger.warn('Local upload failed: ${e.toString()}', tag: 'upload');
      Metrics.increment('upload_local_failure');
      return UploadResult.failure(
        message: 'Local save failed: ${e.toString()}',
      );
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
