import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:share_plus/share_plus.dart';
import 'config.dart';
import 'upload_service.dart';
import 'python_code_preview_screen.dart';
import 'download_helper.dart';

class PxtEditorScreen extends StatefulWidget {
  const PxtEditorScreen({super.key});

  @override
  State<PxtEditorScreen> createState() => _PxtEditorScreenState();
}

class _PxtEditorScreenState extends State<PxtEditorScreen> {
  late final WebViewController _controller;
  final UploadService _uploadService = UploadService();

  bool _isLoading = true;
  String? _errorMessage;
  String _currentPythonCode = '';
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    late final PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: AppConfig.allowInlineMediaPlayback,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);

    controller
      ..setJavaScriptMode(
        AppConfig.enableJavaScript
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
        AppConfig.enableWebViewDebugging,
      );
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller = controller;
  }

  void _injectJsBridge() {
    _controller.runJavaScript('''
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
      final data = jsonDecode(msg.message) as Map<String, dynamic>;
      final type = data['type'] as String? ?? '';
      final payload = data['data'] as Map<String, dynamic>?;
      if (type == 'pythonCodeGenerated') {
        setState(() => _currentPythonCode = payload?['code'] as String? ?? '');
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
    final result = await _uploadService.uploadPythonCode(
      pythonCode: code,
      filename: 'program_${DateTime.now().millisecondsSinceEpoch}.py',
    );
    setState(() {
      _isUploading = false;
    });
    if (mounted) {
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
    }
  }

  Future<void> _downloadPythonCode() async {
    final code = await _getPythonCode();
    if (code.isEmpty) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No code to download'),
            backgroundColor: Colors.orange,
          ),
        );
      return;
    }
    await DownloadHelper.downloadPythonCode(context, code);
  }

  Future<void> _sharePythonCode() async {
    final code = await _getPythonCode();
    if (code.isEmpty) {
      if (mounted)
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
