import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Result of a syntax check.
class PythonSyntaxCheckResult {
  final bool success;
  final String message;
  final String? stdout;
  final String? stderr;

  PythonSyntaxCheckResult({
    required this.success,
    required this.message,
    this.stdout,
    this.stderr,
  });
}

/// Attempts to verify the syntax of the given Python source.
///
/// This writes the code to a temporary file and runs `python -m py_compile`.
/// Returns a [PythonSyntaxCheckResult] describing whether compilation succeeded.
Future<PythonSyntaxCheckResult> checkPythonSyntax(String pythonCode) async {
  // Ensure Python is installed on the host.
  // We'll try `python` first, then `python3`.
  final candidates = ['python', 'python3'];
  String? availablePython;

  for (final exe in candidates) {
    try {
      final proc = await Process.start(exe, ['--version'], runInShell: true);
      final exitCode = await proc.exitCode;
      if (exitCode == 0) {
        availablePython = exe;
        break;
      }
    } catch (_) {
      // ignore, try next candidate
    }
  }

  if (availablePython == null) {
    return PythonSyntaxCheckResult(
      success: false,
      message:
          'No Python runtime detected. Install Python (python or python3) and try again.',
    );
  }

  final tempDir = await Directory.systemTemp.createTemp(
    'xploria_python_syntax_',
  );
  final tempFile = File('${tempDir.path}${Platform.pathSeparator}code.py');

  try {
    await tempFile.writeAsString(pythonCode, encoding: Utf8Codec());

    final result = await Process.run(availablePython, [
      '-m',
      'py_compile',
      tempFile.path,
    ], runInShell: true);

    if (result.exitCode == 0) {
      return PythonSyntaxCheckResult(
        success: true,
        message: 'Python syntax is valid.',
        stdout: result.stdout?.toString(),
        stderr: result.stderr?.toString(),
      );
    }

    return PythonSyntaxCheckResult(
      success: false,
      message: 'Syntax check failed.',
      stdout: result.stdout?.toString(),
      stderr: result.stderr?.toString(),
    );
  } finally {
    try {
      await tempFile.delete();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Ignore cleanup failures.
    }
  }
}
