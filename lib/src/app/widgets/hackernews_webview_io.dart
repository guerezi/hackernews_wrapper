import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HackerNewsWebViewImpl extends StatefulWidget {
  final String url;

  const HackerNewsWebViewImpl({super.key, required this.url});

  @override
  State<HackerNewsWebViewImpl> createState() => _HackerNewsWebViewImplState();
}

class _HackerNewsWebViewImplState extends State<HackerNewsWebViewImpl> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
