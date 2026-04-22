/// Cross-platform entrypoint for checking Python syntax.
///
/// On web, this is a no-op stub (no `dart:io` access).
/// On native platforms, it tries to run `python -m py_compile` on a temp file.
///
/// Note: this is best-effort. It requires a Python executable available on the
/// underlying system (e.g. `python` / `python3`). On Android/iOS this will typically
/// be unavailable, and the result will explain that.

library python_syntax_checker;

export 'python_syntax_checker_io.dart'
    if (dart.library.html) 'python_syntax_checker_web.dart';
