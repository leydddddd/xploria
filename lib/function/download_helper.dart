import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:xplorias/function/logger.dart';

/// Helper class for downloading Python code using SAF first, then MediaStore, then direct write.
class DownloadHelper {
  static Future<void> downloadPythonCode(
    BuildContext context,
    String pythonCode,
  ) async {
    if (pythonCode.trim().isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No code to save'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
    // Normalize and prepare content for Raspberry Pi execution
    String preparePythonContent(String raw) {
      // Remove BOM if present
      String s = raw.replaceAll('\uFEFF', '');
      // Normalize CRLF to LF
      s = s.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      // Trim trailing spaces on each line but preserve internal spacing
      s = s
          .split('\n')
          .map((l) => l.replaceAll(RegExp(r"[ \t]+$"), ''))
          .join('\n');
      // Ensure file ends with a single newline
      if (!s.endsWith('\n')) s = '$s\n';
      // Add UTF-8 coding comment if not present
      if (!s.startsWith('#') || !s.startsWith('#!')) {
        // no-op here; we'll prepend shebang below
      }
      return s;
    }

    // Ensure shebang + coding header for Python3
    String finalizePythonContent(String raw) {
      String content = preparePythonContent(raw);
      const shebang = '#!/usr/bin/env python3\n';
      const coding = '# -*- coding: utf-8 -*-\n';

      // If shebang already present, keep it
      if (content.startsWith('#!')) return content;

      // Prepend shebang and coding comment
      return '$shebang$coding\n$content';
    }

    try {
      // Primary flow on Android: use SAF picker to let the user choose a folder
      if (Platform.isAndroid) {
        try {
          final String timestamp = DateTime.now().millisecondsSinceEpoch
              .toString();
          final String fileName = 'student_code_$timestamp.py';
          const platform = MethodChannel('com.xplorias/storage');

          final String? treeUri = await platform.invokeMethod<String>(
            'pickDirectory',
          );
          if (treeUri != null && treeUri.isNotEmpty) {
            final dynamic saveRes = await platform
                .invokeMethod('saveFileToTree', {
                  'treeUri': treeUri,
                  'filename': fileName,
                  'content': finalizePythonContent(pythonCode),
                  'mimeType': 'text/x-python',
                });

            if (saveRes != null) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Saved to selected folder: $fileName'),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
              Logger.info(
                'File saved (SAF): ${saveRes.toString()}',
                tag: 'download',
              );
              Metrics.increment('download_success');
              return;
            }
          } else {
            // User cancelled picker or no folder selected — fall back to MediaStore
            Logger.info(
              'User cancelled SAF picker, falling back to MediaStore',
              tag: 'download',
            );
            try {
              final String fileNameFallback =
                  'student_code_${DateTime.now().millisecondsSinceEpoch}.py';
              final dynamic res = await platform
                  .invokeMethod('saveFileToDownloads', {
                    'filename': fileNameFallback,
                    'content': finalizePythonContent(pythonCode),
                    'mimeType': 'text/x-python',
                  });
              if (res != null) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Saved to Downloads: $fileNameFallback'),
                    ),
                  );
                }
                Logger.info(
                  'File saved (platform fallback): ${res.toString()}',
                  tag: 'download',
                );
                Metrics.increment('download_success');
                return;
              }
            } catch (e) {
              Logger.warn('Platform fallback failed: $e', tag: 'download');
              Metrics.increment('download_platform_fallback_failed');
            }
          }
        } catch (e) {
          Logger.warn('SAF flow failed, falling back: $e', tag: 'download');
          Metrics.increment('download_saf_failed');
        }
      }

      final Directory? downloadsDir = await _getDownloadsDirectory();

      if (downloadsDir == null) {
        throw Exception('Cannot access Downloads directory');
      }

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'student_code_$timestamp.py';

      final String filePath = '${downloadsDir.path}/$fileName';

      final File file = File(filePath);
      try {
        await file.writeAsString(
          finalizePythonContent(pythonCode),
          encoding: Utf8Codec(),
        );
      } catch (ioe) {
        Logger.error('File write failed: $ioe', error: ioe, tag: 'download');
        Metrics.increment('download_write_failures');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save file: $ioe'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved to Downloads: $fileName (includes #!/usr/bin/env python3)',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      Logger.info('File saved: $filePath', tag: 'download');
      Metrics.increment('download_success');
    } catch (e) {
      Logger.error('Download failed: $e', error: e, tag: 'download');
      Metrics.increment('download_failures');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<Directory?> _getDownloadsDirectory() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 29) {
        // Android 10+: write directly to public Downloads, no permission needed
        final dir = Directory('/storage/emulated/0/Download');
        if (await dir.exists()) return dir;
      }

      // Fallback for older Android
      final status = await Permission.storage.request();
      if (status.isGranted) {
        final dir = Directory('/storage/emulated/0/Download');
        if (await dir.exists()) return dir;
      }

      return null;
    } else if (Platform.isIOS) {
      return await getApplicationDocumentsDirectory();
    } else {
      return await getDownloadsDirectory();
    }
  }
}
