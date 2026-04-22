import 'dart:async';

/// Web platform stub for syntax checking.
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

Future<PythonSyntaxCheckResult> checkPythonSyntax(String pythonCode) async {
  return PythonSyntaxCheckResult(
    success: false,
    message:
        'Syntax checking is not available on Web. Run the generated code with a real Python interpreter to verify.',
  );
}
