import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../core/web_game.dart';
import '../widgets/kid.dart';

/// Funk and Funk's river: the 3D games of the web app, full screen, from the files inside the app.
class WebGameScreen extends StatefulWidget {
  const WebGameScreen.funk({super.key}) : game = 'funk';
  const WebGameScreen.river({super.key}) : game = 'river';
  final String game;
  @override
  State<WebGameScreen> createState() => _WebGameState();
}

class _WebGameState extends State<WebGameScreen> {
  final _files = GameFiles();
  WebViewController? _c;
  bool _ready = false, _failed = false;

  @override
  void initState() {
    super.initState();
    // on Android hiding the bars brings up a notice in English over the game
    if (defaultTargetPlatform == TargetPlatform.iOS) SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final app = App.read(context), s = app.store;
    try {
      final url = await _files.open('${widget.game}/index.html', {
        'l': s.lang,
        'p': s.name.isEmpty ? 'me' : s.name,
        // only the water is heard: no surah is recited while a child plays
        if (widget.game == 'river') 'snd': 'water',
      });
      final c = WebViewController.fromPlatformCreationParams(
        WebViewPlatform.instance is WebKitWebViewPlatform
            ? WebKitWebViewControllerCreationParams(allowsInlineMediaPlayback: true, mediaTypesRequiringUserAction: const {})
            : const PlatformWebViewControllerCreationParams(),
      );
      if (c.platform case final AndroidWebViewController a) await a.setMediaPlaybackRequiresUserGesture(false);
      await c.setJavaScriptMode(JavaScriptMode.unrestricted);
      await c.setBackgroundColor(const Color(0xFF0B3C45));
      await c.setNavigationDelegate(
        NavigationDelegate(
          // the game never leaves the app
          onNavigationRequest: (q) => Uri.tryParse(q.url)?.host == '127.0.0.1' ? NavigationDecision.navigate : NavigationDecision.prevent,
          onPageFinished: (_) {
            if (mounted) setState(() => _ready = true);
          },
          onWebResourceError: (e) {
            if (mounted && e.isForMainFrame == true) setState(() => _failed = true);
          },
        ),
      );
      await c.loadRequest(url);
      if (mounted) setState(() => _c = c);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    unawaited(_c?.loadRequest(Uri.parse('about:blank')).catchError((_) {}));
    unawaited(_files.close());
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    return Scaffold(
      backgroundColor: const Color(0xFF0B3C45),
      body: Stack(
        children: [
          if (_c != null) Positioned.fill(child: WebViewWidget(controller: _c!)),
          if (!_ready || _failed)
            Positioned.fill(
              child: Sky(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Floaty(
                        child: ClipRRect(borderRadius: BorderRadius.circular(34), child: Image.asset(img('r/cv-${widget.game}'), width: 230)),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _failed ? t('لم تفتح اللعبة. جرب مرة أخرى', 'The game did not open. Try again') : t('فنك قادم...', 'Funk is coming...'),
                        style: disp(26),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 56, 10, 10),
                child: RoundPic(picture: 'r/ui-back', size: 48, label: t('رجوع', 'Back'), onTap: () => Navigator.pop(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
