import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Minimal example: load an AI Connect chat page inside a Flutter WebView.
///
/// Pass your own AI Connect page at run time:
///   flutter run --dart-define=AICONNECT_URL=https://your-page.example/chat
const String _aiConnectUrl = String.fromEnvironment(
  'AICONNECT_URL',
  defaultValue: 'https://example.com',
);

void main() => runApp(const AiConnectExampleApp());

class AiConnectExampleApp extends StatelessWidget {
  const AiConnectExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Connect Flutter WebView Example',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AiConnectPage(),
    );
  }
}

class AiConnectPage extends StatefulWidget {
  const AiConnectPage({super.key});

  @override
  State<AiConnectPage> createState() => _AiConnectPageState();
}

class _AiConnectPageState extends State<AiConnectPage> {
  late final WebViewController _controller;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      // AI Connect chat pages need JavaScript to run.
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) => setState(() => _progress = value),
          onPageStarted: (_) => setState(() => _error = null),
          onWebResourceError: (error) {
            // Only surface main-frame failures; subresource errors
            // (favicons, trackers) should not blank the chat.
            if (error.isForMainFrame ?? false) {
              setState(() => _error = error.description);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_aiConnectUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Connect in Flutter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100)
            LinearProgressIndicator(value: _progress / 100),
          Expanded(
            child: _error == null
                ? WebViewWidget(controller: _controller)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not load the AI Connect page.\n$_error',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
