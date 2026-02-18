// Web implementation: use an iframe.
// Note: Many sites block iframe embedding via X-Frame-Options/CSP.
// We still render the iframe and provide an explicit fallback action.
import 'dart:html' as html;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HackerNewsWebViewImpl extends StatefulWidget {
  final String url;

  const HackerNewsWebViewImpl({super.key, required this.url});

  @override
  State<HackerNewsWebViewImpl> createState() => _HackerNewsWebViewImplState();
}

class _HackerNewsWebViewImplState extends State<HackerNewsWebViewImpl> {
  late final String _viewType;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _viewType =
        'hn-iframe-${widget.url.hashCode}-${DateTime.now().microsecondsSinceEpoch}';

    // ignore: undefined_prefixed_name
    ui.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..src = widget.url
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..referrerPolicy = 'no-referrer-when-downgrade'
        ..allow = 'fullscreen';

      iframe.onLoad.listen((_) {
        if (!mounted) return;
        setState(() => _loadedOnce = true);
      });

      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(widget.url);

    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    uri?.host ?? widget.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: uri == null
                      ? null
                      : () => launchUrl(uri, webOnlyWindowName: '_blank'),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Open'),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              HtmlElementView(viewType: _viewType),
              if (!_loadedOnce)
                const Center(child: CircularProgressIndicator()),
              // If iframe is blocked, the browser usually shows an error message inside the frame.
              // The Open button remains available as a last-resort fallback.
            ],
          ),
        ),
      ],
    );
  }
}
