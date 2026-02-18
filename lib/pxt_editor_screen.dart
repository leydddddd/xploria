import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'config.dart';
import 'upload_service.dart';
import 'python_code_preview_screen.dart';

/// Screen that hosts the PXT visual programming editor in a WebView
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
  String? _currentPythonCode;
  bool _isUploading = false;
  String? _uploadStatus;
  bool _isAiProcessing = false;
  String? _selectedDirectoryPath;
  Directory? _downloadsDir;

  @override
  void initState() {
    super.initState();
    _initializeDownloadsDir();
    _initializeWebView();
  }

  void _initializeDownloadsDir() async {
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

  void _initializeWebView() {
    late final PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: AppConfig.allowInlineMediaPlayback,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final WebViewController controller =
        WebViewController.fromPlatformCreationParams(params);

    controller
      ..setJavaScriptMode(
        AppConfig.enableJavaScript
            ? JavaScriptMode.unrestricted
            : JavaScriptMode.disabled,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading progress if needed
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            // Inject JavaScript bridge after page loads
            _injectJavaScriptBridge();
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _errorMessage = error.description;
              _isLoading = false;
            });
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterBridge',
        onMessageReceived: _handleJavaScriptMessage,
      )
      ..loadRequest(Uri.parse('about:blank'));

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(
        AppConfig.enableWebViewDebugging,
      );
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller = controller;

    // Load PXT editor HTML content
    _loadPxtEditor();
  }

  void _injectJavaScriptBridge() {
    // Inject JavaScript functions that can be called from the web page
    _controller.runJavaScript('''
      // Function to convert blocks to Python
      window.convertBlocksToPython = function() {
        try {
          if (typeof Blockly !== 'undefined' && Blockly.Python) {
            return Blockly.Python.workspaceToCode(window.workspace);
          }
          return '';
        } catch (e) {
          console.error('Error converting blocks to Python:', e);
          return '';
        }
      };

      // Function to get current Python code
      window.getPythonCode = function() {
        try {
          return window.convertBlocksToPython();
        } catch (e) {
          console.error('Error getting Python code:', e);
          return '';
        }
      };

      // Function to send Python code with dialog (manual trigger)
      window.sendPythonCodeWithDialog = function() {
        try {
          if (typeof sendPythonCodeWithDialog === 'function') {
            return sendPythonCodeWithDialog();
          }
          return '';
        } catch (e) {
          console.error('Error sending Python code with dialog:', e);
          return '';
        }
      };

      // Function to get current workspace XML
      window.getWorkspaceXml = function() {
        try {
          if (typeof Blockly !== 'undefined' && window.workspace) {
            return Blockly.Xml.workspaceToDom(window.workspace).outerHTML;
          }
          return '';
        } catch (e) {
          console.error('Error getting workspace XML:', e);
          return '';
        }
      };

      // Function to load workspace from XML
      window.loadWorkspaceFromXml = function(xml) {
        try {
          if (typeof Blockly !== 'undefined' && window.workspace) {
            Blockly.Xml.clearWorkspaceAndLoadFromXml(xml, window.workspace);
            return true;
          }
          return false;
        } catch (e) {
          console.error('Error loading workspace from XML:', e);
          return false;
        }
      };

      console.log('Flutter JavaScript bridge injected successfully');
    ''');
  }

  void _loadPxtEditor() {
    // Load PXT editor from built assets
    // Using loadFlutterAsset to properly load HTML and associated CSS/JS files
    _controller.loadFlutterAsset('assets/web/index.html');
  }

  void _handleJavaScriptMessage(JavaScriptMessage message) {
    try {
      final data = message.message;
      print('Received from JavaScript: $data');

      // Parse the JSON message
      final Map<String, dynamic>? messageData = _parseJsonSafely(data);
      if (messageData == null) return;

      final String type = messageData['type'] ?? '';
      final Map<String, dynamic> dataMap = messageData['data'] ?? {};

      switch (type) {
        case 'editorReady':
          print('PXT Editor is ready');
          break;
        case 'pythonCodeChanged':
          setState(() {
            _currentPythonCode = dataMap['code'] as String?;
          });
          break;
        case 'pythonCodeGenerated':
          setState(() {
            _currentPythonCode = dataMap['code'] as String?;
          });
          _showPythonCodeDialog(dataMap['code'] as String? ?? '');
          break;
        default:
          print('Unknown message type: $type');
      }
    } catch (e) {
      print('Error handling JavaScript message: $e');
    }
  }

  Map<String, dynamic>? _parseJsonSafely(String jsonString) {
    try {
      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (e) {
      print('Error parsing JSON: $e');
      return null;
    }
  }

  void _showPythonCodeDialog(String pythonCode) {
    showDialog(
      context: context,
      builder: (context) => PythonCodeDialog(
        pythonCode: pythonCode,
        onUpload: _uploadPythonCode,
        onDownload: _downloadPythonCode,
        onShare: _sharePythonCode,
        isUploading: _isUploading,
        uploadStatus: _uploadStatus,
      ),
    );
  }

  Future<void> _uploadPythonCode(String pythonCode) async {
    setState(() {
      _isUploading = true;
      _uploadStatus = 'Uploading...';
    });

    final result = await _uploadService.uploadPythonCode(
      pythonCode: pythonCode,
      filename: 'program_${DateTime.now().millisecondsSinceEpoch}.py',
    );

    setState(() {
      _isUploading = false;
      _uploadStatus = result.success
          ? 'Upload successful!'
          : 'Upload failed: ${result.message}';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_uploadStatus!),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _downloadPythonCode() async {
    try {
      final pythonCode = await _getPythonCode();
      if (pythonCode.isEmpty) {
        if (mounted) {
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
        if (mounted) {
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

      // Try multiple save locations with fallback
      List<String> saveLocations = [];

      // Add Downloads directory
      if (_downloadsDir != null) {
        saveLocations.add(
          'Downloads directory (${Platform.isAndroid ? "/storage/emulated/0/Download" : "system Downloads"})',
        );
      }

      // Add app-specific directory as fallback
      if (Platform.isAndroid) {
        final appDocsDir = await getApplicationDocumentsDirectory();
        final appDocsPath =
            appDocsDir?.path ??
            "/data/data/${await getApplicationSupportDirectory()}/files";
        saveLocations.add('App files directory ($appDocsPath)');
      } else if (Platform.isIOS) {
        final appDocsDir = await getApplicationDocumentsDirectory();
        final appDocsPath = appDocsDir?.path ?? "/tmp";
        saveLocations.add('App documents directory ($appDocsPath)');
      } else {
        saveLocations.add('App files directory (${Directory.current.path})');
      }

      // Try each location until one succeeds
      String? savedPath;
      for (final location in saveLocations) {
        try {
          final saveDir = Directory(location.split('(')[0].trim());
          final dirPath = saveDir.path;

          if (!await saveDir.exists()) {
            await saveDir.create(recursive: true);
          }

          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final file = File('$dirPath/program_$timestamp.py');
          await file.writeAsString(pythonCode);

          savedPath = file.path;
          break; // Success, exit loop
        } catch (e) {
          print('Failed to save to $location: $e');
          // Continue to next location
        }
      }

      // Check if any location succeeded
      if (savedPath == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save file. Please try selecting a directory manually.',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Select Directory',
                textColor: Colors.white,
                onPressed: () async {
                  final result = await FilePicker.platform.getDirectoryPath();
                  if (result != null && result.isNotEmpty) {
                    setState(() {
                      _selectedDirectoryPath = result;
                    });
                  }
                },
              ),
            ),
          );
        }
        return;
      }
    } on FileSystemException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File system error: ${e.message}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _downloadPythonCode(),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _downloadPythonCode(),
            ),
          ),
        );
      }
    }
  }

  Future<void> _sharePythonCode() async {
    try {
      final pythonCode = await _getPythonCode();
      if (pythonCode.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No code to share'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      await Share.share(pythonCode, subject: 'Xploria Python Code');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Code shared successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Get Python code from the editor
  Future<String> _getPythonCode() async {
    final result = await _controller.runJavaScriptReturningResult(
      "getPythonCode()",
    );
    return (result as String?) ?? '';
  }

  /// AI Assistance - Send code to AI for verification and suggestions
  Future<void> _requestAiAssistance() async {
    try {
      final pythonCode = await _getPythonCode();
      if (pythonCode.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No code to analyze'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      setState(() {
        _isAiProcessing = true;
      });

      // Show AI assistance dialog
      if (mounted) {
        final result = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (context) => AiAssistanceDialog(
            pythonCode: pythonCode,
            isProcessing: _isAiProcessing,
          ),
        );

        if (result != null) {
          // Apply AI suggestions
          final suggestedCode = result['suggestedCode'] as String?;
          if (suggestedCode != null && suggestedCode.isNotEmpty) {
            await _applyAiSuggestion(suggestedCode);
          }
        }
      }

      setState(() {
        _isAiProcessing = false;
      });
    } catch (e) {
      print('Error requesting AI assistance: $e');
      setState(() {
        _isAiProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI assistance failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Apply AI suggested code to the workspace
  Future<void> _applyAiSuggestion(String suggestedCode) async {
    try {
      // For now, just show the suggested code
      // In a full implementation, this would parse the suggested code
      // and update the Blockly workspace programmatically
      _showPythonCodeDialog(suggestedCode);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI suggestion applied'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error applying AI suggestion: $e');
    }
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
            onPressed: () => _showCodePreviewDialog(),
            tooltip: 'Preview Code',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
            tooltip: 'Reload Editor',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  /// Show code preview modal dialog
  void _showCodePreviewDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => _CodePreviewDialog(
        pythonCode: _currentPythonCode ?? '',
        onRefresh: () async {
          // Store dialog context before async operation
          final ctx = dialogContext;
          final code = await _getPythonCode();
          if (!mounted) return;
          setState(() {
            _currentPythonCode = code;
          });
          if (!mounted) return;
          // ignore: use_build_context_synchronously
          Navigator.of(ctx).pop();
          _showCodePreviewDialog();
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading editor',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _controller.reload(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading Visual Editor...'),
          ],
        ),
      );
    }

    return WebViewWidget(controller: _controller);
  }
}

/// Modal dialog for code preview
class _CodePreviewDialog extends StatefulWidget {
  final String pythonCode;
  final VoidCallback onRefresh;

  const _CodePreviewDialog({required this.pythonCode, required this.onRefresh});

  @override
  State<_CodePreviewDialog> createState() => _CodePreviewDialogState();
}

class _CodePreviewDialogState extends State<_CodePreviewDialog> {
  String _displayedCode = '';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _displayedCode = widget.pythonCode;
    _startAutoRefresh();
  }

  @override
  void didUpdateWidget(_CodePreviewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pythonCode != widget.pythonCode) {
      setState(() {
        _displayedCode = widget.pythonCode;
      });
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    // Refresh every 2 seconds to catch code updates
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      widget.onRefresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final codeToDisplay = _displayedCode.isEmpty
        ? '# No code generated yet'
        : _displayedCode;

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.code, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Python Code Preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: widget.onRefresh,
                    tooltip: 'Refresh Code',
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            // Code content
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.withAlpha(26),
                child: SingleChildScrollView(
                  child: SelectableText(
                    codeToDisplay,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
            // Footer with actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.withAlpha(38), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _displayedCode.isEmpty
                          ? null
                          : () {
                              Clipboard.setData(
                                ClipboardData(text: _displayedCode),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Code copied to clipboard'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Navigate to full preview screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PythonCodePreviewScreen(
                              pythonCode: _displayedCode,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open Full View'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for displaying and managing Python code
class PythonCodeDialog extends StatelessWidget {
  final String pythonCode;
  final Future<void> Function(String) onUpload;
  final Future<void> Function() onDownload;
  final Future<void> Function() onShare;
  final bool isUploading;
  final String? uploadStatus;

  const PythonCodeDialog({
    super.key,
    required this.pythonCode,
    required this.onUpload,
    required this.onDownload,
    required this.onShare,
    required this.isUploading,
    this.uploadStatus,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Text('Python Code'),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: pythonCode));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Code copied to clipboard'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Copy to Clipboard',
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (uploadStatus != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  uploadStatus!,
                  style: TextStyle(
                    color: uploadStatus!.contains('successful')
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    pythonCode.isEmpty ? '# No code generated' : pythonCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          label: const Text('Close'),
        ),
        TextButton.icon(
          onPressed: pythonCode.isEmpty ? null : () => onDownload(),
          icon: const Icon(Icons.download),
          label: const Text('Download'),
        ),
        TextButton.icon(
          onPressed: pythonCode.isEmpty ? null : () => onShare(),
          icon: const Icon(Icons.share),
          label: const Text('Share'),
        ),
        ElevatedButton.icon(
          onPressed: isUploading || pythonCode.isEmpty
              ? null
              : () => onUpload(pythonCode),
          icon: isUploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload),
          label: const Text('Upload'),
        ),
      ],
    );
  }
}

/// Dialog for AI Assistance
class AiAssistanceDialog extends StatefulWidget {
  final String pythonCode;
  final bool isProcessing;

  const AiAssistanceDialog({
    super.key,
    required this.pythonCode,
    required this.isProcessing,
  });

  @override
  State<AiAssistanceDialog> createState() => _AiAssistanceDialogState();
}

class _AiAssistanceDialogState extends State<AiAssistanceDialog> {
  String? _aiResponse;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isProcessing) {
      _analyzeCode();
    }
  }

  Future<void> _analyzeCode() async {
    setState(() {
      _isLoading = true;
      _aiResponse = null;
    });

    try {
      // Simulate AI analysis (replace with actual AI API call)
      await Future.delayed(const Duration(seconds: 2));

      // Placeholder AI response - in production, this would call an actual AI API
      setState(() {
        _aiResponse =
            '''
AI Analysis Complete:

Your code looks good! Here are some suggestions:

1. Consider adding error handling for user input
2. Add comments to explain complex logic
3. Use descriptive variable names for better readability

Optimized code:
```python
${widget.pythonCode}
```

Would you like to apply these suggestions?
''';
      });
    } catch (e) {
      setState(() {
        _aiResponse = 'Error analyzing code: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.psychology, color: Colors.deepPurple),
          const SizedBox(width: 8),
          const Text('AI Assistance'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _aiResponse ?? 'No analysis available',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
        TextButton.icon(
          onPressed: _isLoading
              ? null
              : () {
                  Navigator.of(
                    context,
                  ).pop({'suggestedCode': widget.pythonCode});
                },
          icon: const Icon(Icons.check),
          label: const Text('Apply Suggestions'),
        ),
      ],
    );
  }
}
