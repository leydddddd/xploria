import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

/// Custom widget for syntax highlighted Python code
class PythonCodeHighlighter extends StatelessWidget {
  final String code;
  final TextStyle? baseStyle;

  const PythonCodeHighlighter({super.key, required this.code, this.baseStyle});

  @override
  Widget build(BuildContext context) {
    return SelectableText.rich(
      TextSpan(
        style:
            baseStyle ?? const TextStyle(fontFamily: 'monospace', fontSize: 14),
        children: _highlightPythonCode(code),
      ),
    );
  }

  List<InlineSpan> _highlightPythonCode(String code) {
    final spans = <InlineSpan>[];
    final lines = code.split('\n');

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lineSpans = _highlightLine(line);

      // Add line number
      spans.add(
        TextSpan(
          text: '${i + 1}'.padLeft(3, ' '),
          style: const TextStyle(
            color: Colors.grey,
            fontFamily: 'monospace',
            fontSize: 14,
          ),
        ),
      );
      spans.add(const TextSpan(text: '  '));

      spans.addAll(lineSpans);

      // Add newline (except for last line)
      if (i < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return spans;
  }

  List<InlineSpan> _highlightLine(String line) {
    final spans = <InlineSpan>[];
    final keywords = {
      'def',
      'class',
      'if',
      'else',
      'elif',
      'for',
      'while',
      'return',
      'import',
      'from',
      'as',
      'try',
      'except',
      'finally',
      'with',
      'True',
      'False',
      'None',
      'and',
      'or',
      'not',
      'in',
      'is',
      'pass',
      'break',
      'continue',
      'raise',
      'assert',
      'lambda',
      'global',
      'nonlocal',
      'del',
      'yield',
      'async',
      'await',
    };

    final builtins = {
      'print',
      'len',
      'range',
      'str',
      'int',
      'float',
      'bool',
      'list',
      'dict',
      'set',
      'tuple',
      'type',
      'isinstance',
      'input',
      'open',
      'abs',
      'all',
      'any',
      'bin',
      'chr',
      'dir',
      'divmod',
      'enumerate',
      'eval',
      'exec',
      'filter',
      'format',
      'frozenset',
      'getattr',
      'globals',
      'hasattr',
      'hash',
      'help',
      'hex',
      'id',
      'isinstance',
      'issubclass',
      'iter',
      'locals',
      'map',
      'max',
      'min',
      'next',
      'object',
      'oct',
      'pow',
      'property',
      'repr',
      'reversed',
      'round',
      'setattr',
      'slice',
      'sorted',
      'staticmethod',
      'sum',
      'super',
      'vars',
      'zip',
    };

    final regex = RegExp(r'''(\w+)|(".*?"|'.*?')|(#.*)|(\d+\.?\d*)|(.+)''');
    final matches = regex.allMatches(line);

    for (final match in matches) {
      final text = match.group(0)!;

      if (text.startsWith('#')) {
        // Comment
        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(
              color: Colors.green,
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      } else if (text.startsWith('"') || text.startsWith("'")) {
        // String
        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Colors.orange),
          ),
        );
      } else if (RegExp(r'^\d+\.?\d*$').hasMatch(text)) {
        // Number
        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Colors.purple),
          ),
        );
      } else if (keywords.contains(text)) {
        // Keyword
        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      } else if (builtins.contains(text)) {
        // Built-in function
        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Colors.teal),
          ),
        );
      } else {
        // Other text
        spans.add(TextSpan(text: text));
      }
    }

    return spans;
  }
}

/// Screen for displaying Python code with Share and Download buttons
class PythonCodePreviewScreen extends StatefulWidget {
  final String pythonCode;

  const PythonCodePreviewScreen({super.key, required this.pythonCode});

  @override
  State<PythonCodePreviewScreen> createState() =>
      _PythonCodePreviewScreenState();
}

class _PythonCodePreviewScreenState extends State<PythonCodePreviewScreen> {
  String? _selectedDirectoryPath;
  Directory? _downloadsDir;

  @override
  void initState() {
    super.initState();
    _initializeDownloadsDir();
  }

  Future<void> _initializeDownloadsDir() async {
    if (Platform.isAndroid) {
      // Android Downloads directory
      _downloadsDir = Directory('/storage/emulated/0/Download');
    } else if (Platform.isIOS) {
      // iOS Files app directory (no direct Downloads access)
      _downloadsDir =
          await getApplicationDocumentsDirectory() ?? Directory('/tmp');
    } else {
      // Desktop Downloads directory
      _downloadsDir = Directory('${Platform.pathSeparator}Downloads');
    }
  }

  Future<void> _downloadPythonCode(BuildContext context) async {
    try {
      if (widget.pythonCode.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No code to download'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Request storage permissions (Android 13+ compatible)
      bool hasPermission = false;
      String permissionType = '';

      if (Platform.isAndroid) {
        // Android 13+ (API 33+) uses granular permissions
        final androidVersion = int.tryParse(Platform.version) ?? 0;

        if (androidVersion >= 33) {
          // For Android 13+, try multiple granular permissions
          // Try manage external storage first (full access)
          final manageStatus = await Permission.manageExternalStorage.request();
          hasPermission = manageStatus.isGranted;
          permissionType = 'Manage External Storage';

          // If not granted, try photos permission (for file access)
          if (!hasPermission) {
            final photosStatus = await Permission.photos.request();
            hasPermission = photosStatus.isGranted;
            permissionType = 'Photos/Media';
          }

          // If still not granted, try videos permission
          if (!hasPermission) {
            final videosStatus = await Permission.videos.request();
            hasPermission = videosStatus.isGranted;
            permissionType = 'Videos';
          }

          // If still not granted, try files permission (Android 11+)
          if (!hasPermission && androidVersion >= 30) {
            final filesStatus = await Permission.manageExternalStorage
                .request();
            hasPermission = filesStatus.isGranted;
            permissionType = 'Files and Media';
          }
        } else {
          // Android 12 and below - use storage permission
          final status = await Permission.storage.request();
          hasPermission = status.isGranted;
          permissionType = 'Storage';
        }
      } else if (Platform.isIOS) {
        // iOS doesn't need explicit storage permission for app documents
        hasPermission = true;
      } else {
        // Other platforms (web, desktop)
        hasPermission = true;
      }

      if (!hasPermission) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Storage permission denied. Please allow $permissionType access to save files.',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Open Settings',
                textColor: Colors.white,
                onPressed: openAppSettings,
              ),
            ),
          );
        }
        return;
      }

      // Use saved directory path or default to Downloads
      Directory directory;
      if (_selectedDirectoryPath != null) {
        // Use Downloads directory by default
        directory =
            _downloadsDir ?? Directory('${Platform.pathSeparator}Downloads');
      } else {
        directory = Directory(_selectedDirectoryPath!);
      }

      // Verify directory exists and is writable
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Generate unique filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${directory.path}/program_$timestamp.py');
      await file.writeAsString(widget.pythonCode);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to ${file.path}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Change Folder',
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  _selectedDirectoryPath = null;
                });
              },
            ),
          ),
        );
      }
    } on FileSystemException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File system error: ${e.message}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _downloadPythonCode(context),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _downloadPythonCode(context),
            ),
          ),
        );
      }
    }
  }

  Future<void> _sharePythonCode(BuildContext context) async {
    try {
      if (widget.pythonCode.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No code to share'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      await Share.share(widget.pythonCode, subject: 'Xploria Python Code');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Code shared successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: widget.pythonCode));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Code copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final codeToDisplay = widget.pythonCode.isEmpty
        ? '# No code generated yet'
        : widget.pythonCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Python Code Preview'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _copyToClipboard(context),
            tooltip: 'Copy to Clipboard',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF1E1E1E),
              child: SingleChildScrollView(
                child: PythonCodeHighlighter(
                  code: codeToDisplay,
                  baseStyle: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.pythonCode.isEmpty
                        ? null
                        : () => _sharePythonCode(context),
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.pythonCode.isEmpty
                        ? null
                        : () => _downloadPythonCode(context),
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
