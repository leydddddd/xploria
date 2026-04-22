import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xplorias/function/upload_service.dart';

void main() {
  test('UploadService saves Python file to local shared folder', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'xploria_upload_test_',
    );
    try {
      final service = UploadService(apiUrl: tempDir.path);
      final result = await service.uploadPythonCode(
        pythonCode: 'print("hello from Xploria")\n',
        filename: 'xploria_test_upload.py',
      );

      expect(result.success, isTrue);
      expect(result.data, isNotNull);
      final filePath = result.data?['path'] as String?;
      expect(filePath, isNotNull);
      expect(await File(filePath!).exists(), isTrue);
      expect(
        await File(filePath).readAsString(),
        contains('print("hello from Xploria")'),
      );
    } finally {
      await tempDir.delete(recursive: true);
    }
  });
}
