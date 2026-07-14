import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme.dart';

/// Shows a web page (Privacy Policy / Support) inside a WebView.
///
/// It first tries to load the live [url]. If the device is offline or the page
/// fails to load, the bundled [fallbackHtml] is shown instead, so the page is
/// always available. A small CSS override forces black text on a white
/// background for guaranteed readability.
class WebPageScreen extends StatefulWidget {
  const WebPageScreen({
    super.key,
    required this.title,
    required this.url,
    required this.fallbackHtml,
  });

  final String title;
  final String url;
  final String fallbackHtml;

  @override
  State<WebPageScreen> createState() => _WebPageScreenState();
}

class _WebPageScreenState extends State<WebPageScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _usedFallback = false;

  static const String _forceReadableCss = '''
    (function() {
      try {
        var css = 'html,body{background:#ffffff !important;} '
                + 'body, body *{color:#000000 !important;} '
                + 'a{color:#1a5fb4 !important;}';
        var s = document.createElement('style');
        s.appendChild(document.createTextNode(css));
        document.head.appendChild(s);
      } catch (e) {}
    })();
  ''';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) async {
            await _controller.runJavaScript(_forceReadableCss);
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              _loadFallback();
            }
          },
        ),
      );
    _loadRemote();
  }

  void _loadRemote() {
    _controller.loadRequest(Uri.parse(widget.url));
  }

  void _loadFallback() {
    if (_usedFallback) return;
    _usedFallback = true;
    _controller.loadHtmlString(widget.fallbackHtml);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.deepGold,
        foregroundColor: Colors.white,
        elevation: 2,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const ColoredBox(
              color: Colors.white,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.deepGold),
              ),
            ),
        ],
      ),
    );
  }
}
