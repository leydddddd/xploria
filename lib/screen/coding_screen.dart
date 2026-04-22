import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../function/js_bridge.dart';
import '../function/python_syntax_checker.dart';
import '../function/upload_service.dart';
import '../function/download_helper.dart';

/// Programming/Coding Screen - Visual programming editor with blocks and Python code
class CodingScreen extends StatefulWidget {
  final bool enableWebView;

  const CodingScreen({super.key, this.enableWebView = true});

  @override
  State<CodingScreen> createState() => _CodingScreenState();
}

class _CodingScreenState extends State<CodingScreen> {
  late final WebViewController _controller;
  bool _isVisualProgramming = true; // true = visual, false = Python CODE
  String _currentPythonCode = '';
  bool _isUploading = false;
  bool _isCheckingSyntax = false;

  @override
  void initState() {
    super.initState();
    // ONLY initialize WebView if NOT on web platform
    if (widget.enableWebView && !kIsWeb) {
      _initializeWebView();
    }
  }

  void _initializeWebView() {
    final WebViewController controller = WebViewController();

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            _setupJavaScriptBridge(controller);
          },
        ),
      )
      ..loadFlutterAsset('assets/web/index.html');

    setState(() {
      _controller = controller;
    });
  }

  void _setupJavaScriptBridge(WebViewController controller) {
    // Inject shared JS bridge
    controller.runJavaScript(jsBridgeScript);

    controller.addJavaScriptChannel(
      'FlutterBridge',
      onMessageReceived: (JavaScriptMessage message) {
        final msg = parseJsMessage(message.message);
        if (msg == null) return;
        final handler = msg['handler'] ?? msg['type'];
        final data = msg['data'];
        if (handler == 'pythonCodeChanged' && data is String) {
          if (!mounted) return;
          setState(() {
            _currentPythonCode = data;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    if (!kIsWeb && widget.enableWebView) {
      try {
        _controller.clearCache();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // ========== WEB PLATFORM FALLBACK ==========
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Programming',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.computer,
                  size: 100,
                  color: colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 24),
                Text(
                  'Visual Code Editor',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'WebView is not supported on web platform.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please run this app on Android, iOS, Windows, macOS, or Linux to use the visual code editor.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Code editor available on mobile/desktop platforms',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Learn More'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ========== NORMAL BUILD (Non-Web) ==========
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programming',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        actions: [
          // Visual/Python Toggle
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToggleButton('Visual', _isVisualProgramming, () {
                  setState(() {
                    _isVisualProgramming = true;
                  });
                }),
                _buildToggleButton('Python', !_isVisualProgramming, () {
                  _switchToPython();
                }),
              ],
            ),
          ),
          // Save Button
          IconButton.filledTonal(
            onPressed: _saveCode,
            icon: const Icon(Icons.save_outlined),
            tooltip: 'Save',
          ),
          // Syntax check button
          IconButton.filled(
            onPressed: _isCheckingSyntax ? null : _checkSyntax,
            icon: _isCheckingSyntax
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.spellcheck),
            tooltip: 'Check syntax',
          ),
          // Run Button
          IconButton.filled(
            onPressed: _runCode,
            icon: const Icon(Icons.play_arrow),
            tooltip: 'Run',
          ),
          // Upload Button
          IconButton.filled(
            onPressed: _isUploading ? null : _uploadCode,
            icon: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            tooltip: 'Upload',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isVisualProgramming
          ? _buildVisualProgrammingLayout(colorScheme)
          : _buildPythonCodeLayout(colorScheme),
    );
  }

  Future<void> _switchToPython() async {
    // Attempt to fetch Python code from the WebView before switching
    if (widget.enableWebView && !kIsWeb) {
      try {
        // runJavaScriptReturningResult returns the JS result (may be quoted)
        final result = await _controller.runJavaScriptReturningResult(
          'generatePythonCode()',
        );
        String code = '';
        code = result.toString();
        // strip surrounding quotes if present
        if (code.length >= 2 &&
            ((code.startsWith('"') && code.endsWith('"')) ||
                (code.startsWith("'") && code.endsWith("'")))) {
          code = code.substring(1, code.length - 1);
        }
        if (!mounted) return;
        setState(() {
          _currentPythonCode = code;
          _isVisualProgramming = false;
        });
        return;
      } catch (e) {
        // fallback: just switch view and rely on JS bridge to push updates
        if (!mounted) return;
        setState(() {
          _isVisualProgramming = false;
        });
        return;
      }
    }

    // non-webview/test mode
    setState(() {
      _isVisualProgramming = false;
    });
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildVisualProgrammingLayout(ColorScheme colorScheme) {
    return Row(
      children: [
        // Center: Canvas/Editor
        Expanded(
          child: widget.enableWebView && !kIsWeb
              ? WebViewWidget(controller: _controller)
              : Container(
                  alignment: Alignment.center,
                  child: Text(
                    'Editor disabled (test mode)',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
        ),
        // Right: Device Preview
        Container(
          width: 120,
          color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Text(
                'Device Preview',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.devices,
                          color: colorScheme.primary,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Raspberry Pi',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPythonCodeLayout(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Python Code',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outline),
              ),
              child: SelectableText(
                _currentPythonCode.isEmpty
                    ? '# No code generated yet\n# Switch to Visual Programming to create blocks'
                    : _currentPythonCode,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveCode() {
    if (!validatePythonCode(_currentPythonCode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No code to save'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final sanitized = sanitizePythonCode(_currentPythonCode);
    DownloadHelper.downloadPythonCode(context, sanitized);
  }

  void _runCode() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Running code on device...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _checkSyntax() async {
    if (!validatePythonCode(_currentPythonCode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No code to check'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isCheckingSyntax = true;
    });

    try {
      final result = await checkPythonSyntax(_currentPythonCode);
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(result.success ? 'Syntax OK' : 'Syntax Error'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(result.message),
                if (result.stdout != null &&
                    result.stdout!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('stdout:'),
                  SelectableText(result.stdout!),
                ],
                if (result.stderr != null &&
                    result.stderr!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('stderr:'),
                  SelectableText(result.stderr!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Syntax check failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingSyntax = false;
        });
      }
    }
  }

  Future<void> _uploadCode() async {
    if (!validatePythonCode(_currentPythonCode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No code to upload'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final uploadService = UploadService();
      final sanitized = sanitizePythonCode(_currentPythonCode);
      final result = await uploadService.uploadPythonCode(
        pythonCode: sanitized,
      );

      if (mounted) {
        if (result.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Code uploaded successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upload: ${result.message}'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
}
