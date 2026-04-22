import '../function/js_bridge.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
// platform-specific wkwebview import removed (not required / not in pubspec)
import 'package:share_plus/share_plus.dart';
import '../function/config.dart' as config;
import '../function/upload_service.dart';
// removed unused import
import '../function/download_helper.dart';

class PxtEditorScreen extends StatefulWidget {
  const PxtEditorScreen({super.key});

  @override
  State<PxtEditorScreen> createState() => _PxtEditorScreenState();
}

class _PxtEditorScreenState extends State<PxtEditorScreen> {
  late final WebViewController _controller;
  late final UploadService _uploadService;

  bool _isLoading = true;
  String? _errorMessage;
  String _currentPythonCode = '';
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _uploadService = UploadService();
    _initWebView();
  }

  void _initWebView() {
    // Use default platform params. Platform-specific controller params
    // (WebKit) are not referenced to keep the implementation compatible
    // with the project's current pubspec and avoid conditional imports.
    final params = const PlatformWebViewControllerCreationParams();

    final controller = WebViewController.fromPlatformCreationParams(params);

    controller
      ..setJavaScriptMode(
        config.AppConfig.enableJavaScript
            ? JavaScriptMode.unrestricted
            : JavaScriptMode.disabled,
      )
      ..addJavaScriptChannel('FlutterBridge', onMessageReceived: _onJsMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) {
            setState(() => _isLoading = false);
            _injectJsBridge();
          },
          onWebResourceError: (err) => setState(() {
            _errorMessage = err.description;
            _isLoading = false;
          }),
        ),
      )
      ..loadFlutterAsset('assets/web/index.html');

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(
        config.AppConfig.enableWebViewDebugging,
      );
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller = controller;
  }

  void _injectJsBridge() {
    // Inject shared bridge first, then helper to extract Python code
    _controller.runJavaScript('''$jsBridgeScript
      window.getPythonCode = function() {
        try {
          if (typeof Blockly !== 'undefined' && Blockly.Python) {
            return Blockly.Python.workspaceToCode(window.workspace);
          }
          return '';
        } catch (e) {
          return '';
        }
      };
    ''');
  }

  void _onJsMessage(JavaScriptMessage msg) {
    try {
      final parsed = parseJsMessage(msg.message);
      if (parsed == null) return;
      final type = parsed['type'] ?? parsed['handler'];
      final payload = parsed['data'];
      if (type == 'pythonCodeGenerated' && payload is Map) {
        setState(() => _currentPythonCode = payload['code'] as String? ?? '');
        _showCodeDialog(_currentPythonCode);
      }
    } catch (_) {}
  }

  Future<String> _getPythonCode() async {
    final res = await _controller.runJavaScriptReturningResult(
      'getPythonCode()',
    );
    return (res as String?) ?? '';
  }

  Future<void> _uploadPythonCode(String code) async {
    setState(() {
      _isUploading = true;
    });
    if (!validatePythonCode(code)) {
      setState(() => _isUploading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid or empty code — upload cancelled'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final sanitized = sanitizePythonCode(code);
      final result = await _uploadService.uploadPythonCode(
        pythonCode: sanitized,
        filename: 'program_${DateTime.now().millisecondsSinceEpoch}.py',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Upload successful'
                : 'Upload failed: ${result.message}',
          ),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _downloadPythonCode() async {
    final code = await _getPythonCode();
    if (!validatePythonCode(code)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No code to download'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (!mounted) return;
    await DownloadHelper.downloadPythonCode(context, sanitizePythonCode(code));
  }

  Future<void> _sharePythonCode() async {
    final code = await _getPythonCode();
    if (code.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No code to share'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    await Share.share(code, subject: 'Xploria Python Code');
  }

  void _showCodeDialog(String code) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Python Code'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              code.isEmpty ? '# No code' : code,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _sharePythonCode();
            },
            child: const Text('Share'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _downloadPythonCode();
            },
            child: const Text('Download'),
          ),
          ElevatedButton(
            onPressed: _isUploading
                ? null
                : () {
                    Navigator.of(ctx).pop();
                    _uploadPythonCode(code);
                  },
            child: _isUploading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Upload'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visual Programming Editor'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.preview),
            onPressed: () async {
              final code = await _getPythonCode();
              if (!mounted) return;
              _showCodeDialog(code);
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: _errorMessage != null
          ? Center(child: Text('Error: $_errorMessage'))
          : (_isLoading
                ? const Center(child: CircularProgressIndicator())
                : WebViewWidget(controller: _controller)),
    );
  }
}
