import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../widgets/kid.dart';

/// The opening dua: heard in full once a day, then the app opens by itself.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _playing = false, _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  Future<void> _play() async {
    if (_playing || _done) return;
    setState(() => _playing = true);
    final ok = await App.read(context).sound.voice('assets/web/dua.mp3');
    if (!mounted) return;
    setState(() {
      _playing = false;
      _done = ok;
    });
    if (ok) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), parts = app.content.dua.split('، ');
    return Scaffold(
      body: Sky(
        scene: true,
        child: SafeArea(
          child: Column560(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(colors: [Color(0xaaffefab), Color(0x00ffefab)], center: Alignment(0, -.35), radius: .65),
                          ),
                        ),
                        const Twinkles(),
                        FittedBox(
                          child: Column(
                            children: [
                              Floaty(child: Image.asset(img('mascot'), width: 210, height: 210)),
                              Text('ربيع', style: white(64, h: 1.1)),
                              Text(app.t('تعلم والعب', 'Learn and Play'), style: white(24, w: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    flex: 6,
                    child: Panel(
                      edge: goldLine,
                      padding: const EdgeInsets.all(10),
                      child: Center(
                        child: FittedBox(
                          child: SizedBox(
                            width: 330,
                            child: ValueListenableBuilder<double>(
                              valueListenable: app.sound.progress,
                              builder: (_, v, _) {
                                final total = app.content.dua.length;
                                var before = 0;
                                return Text.rich(
                                  TextSpan(
                                    children: [
                                      for (final (i, p) in parts.indexed)
                                        () {
                                          final lit = _done || (_playing && v * total >= before);
                                          before += p.length + 2;
                                          return TextSpan(
                                            text: i == parts.length - 1 ? p : '$p، ',
                                            style: TextStyle(color: lit ? const Color(0xFF006761) : const Color(0xff5c728c)),
                                          );
                                        }(),
                                    ],
                                  ),
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.center,
                                  style: ayah(23),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: isShort(context) ? 68 : 88,
                    child: _playing || _done
                        ? ValueListenableBuilder<double>(
                            valueListenable: app.sound.progress,
                            builder: (_, v, _) {
                              final progress = _done ? 1.0 : v.clamp(0.0, 1.0);
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(value: progress, minHeight: 11, backgroundColor: indigo, color: sun),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      for (var i = 0; i < 5; i++)
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 250),
                                          width: 36,
                                          height: 36,
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: progress >= i / 4 ? paper : indigo,
                                            border: Border.all(color: goldLine, width: 2),
                                          ),
                                          child: Opacity(opacity: progress >= i / 4 ? 1 : .28, child: Image.asset(img('r/ui-star'))),
                                        ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          )
                        : Floaty(
                            amount: 3,
                            tilt: 0,
                            scale: .03,
                            child: BigButton(text: app.t('استمع للدعاء', 'Hear the dua'), picture: 'r/ui-play', onTap: _play),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
