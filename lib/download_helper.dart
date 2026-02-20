import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// Helper class for downloading Python code using SAF first, then MediaStore, then direct write.
class DownloadHelper {
  static Future<void> downloadPythonCode(
    BuildContext context,
    String pythonCode,
  ) async {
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
                  'content': pythonCode,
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
              debugPrint('✓ File saved (SAF): ${saveRes.toString()}');
              return;
            }
          } else {
            // User cancelled picker or no folder selected — fall back to MediaStore
            debugPrint('User cancelled SAF picker, falling back to MediaStore');
            try {
              final String fileNameFallback =
                  'student_code_${DateTime.now().millisecondsSinceEpoch}.py';
              final dynamic res = await platform
                  .invokeMethod('saveFileToDownloads', {
                    'filename': fileNameFallback,
                    'content': pythonCode,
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
                debugPrint(
                  '✓ File saved (platform fallback): ${res.toString()}',
                );
                return;
              }
            } catch (e) {
              debugPrint('Platform fallback failed: $e');
            }
          }
        } catch (e) {
          debugPrint('SAF flow failed, falling back: $e');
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
      await file.writeAsString(pythonCode);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to Downloads: $fileName'),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      debugPrint('✓ File saved: $filePath');
    } catch (e) {
      debugPrint('✗ Error: $e');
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
