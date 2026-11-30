import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';

/// Opens a game link (Wordwall, Kahoot, Quizizz, ...) inside the app.
class GameWebViewPage extends StatefulWidget {
  final String url;
  final String? title;

  const GameWebViewPage({super.key, required this.url, this.title});

  @override
  State<GameWebViewPage> createState() => _GameWebViewPageState();
}

class _GameWebViewPageState extends State<GameWebViewPage> {
  InAppWebViewController? _controller;
  double _progress = 0;

  /// Back first navigates inside the game page, then leaves the screen.
  Future<void> _handleBack() async {
    final controller = _controller;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(widget.url);
    final isValid = uri != null && uri.hasScheme && uri.host.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title ?? 'لعبة'),
          actions: [
            if (isValid)
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => _controller?.reload(),
              ),
          ],
          bottom: isValid && _progress < 1
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress,
                    minHeight: 2,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
        body: !isValid
            ? const EmptyState(
                message: 'رابط اللعبة غير صالح',
                icon: Icons.link_off_rounded,
              )
            : InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(widget.url)),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  domStorageEnabled: true,
                  mediaPlaybackRequiresUserGesture: false,
                  allowsInlineMediaPlayback: true,
                ),
                onWebViewCreated: (controller) => _controller = controller,
                onProgressChanged: (_, progress) {
                  if (mounted) setState(() => _progress = progress / 100);
                },
              ),
      ),
    );
  }
}
