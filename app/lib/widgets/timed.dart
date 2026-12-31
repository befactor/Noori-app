import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import 'kid.dart';
import 'pin.dart';

/// Counts the minutes of games, drawing and stories, and closes them kindly when the day's time is over.
class Timed extends StatefulWidget {
  const Timed(this.section, {super.key, required this.child});

  /// 'games', 'draw' or 'stories'; a parent can take one out of the count.
  final String section;
  final Widget child;
  @override
  State<Timed> createState() => _TimedState();
}

class _TimedState extends State<Timed> with WidgetsBindingObserver {
  static const _step = 10;
  late final App _app = App.read(context);
  late final Timer _t = Timer.periodic(const Duration(seconds: _step), (_) => _tick());
  bool _awake = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _t.isActive;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _app.store.counts(widget.section) && _app.store.timeUp) _app.teacher.say(['انتهى وقت الشاشة اليوم']);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _awake = state == AppLifecycleState.resumed;

  @override
  void dispose() {
    _t.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _tick() {
    final s = _app.store;
    if (!_awake || !mounted || !s.counts(widget.section) || (s.limit > 0 && s.timeUp)) return;
    s.used(_step);
    if (!s.timeUp) return;
    // a game may be open above this screen
    final route = ModalRoute.of(context);
    if (route != null) Navigator.of(context).popUntil((r) => r == route);
    _app.sound.stop().then((_) => _app.teacher.say(['انتهى وقت الشاشة اليوم']));
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    if (!s.timeUp || !s.counts(widget.section)) return widget.child;
    return Scaffold(
      body: Sky(
        scene: true,
        place: 'sc-sky',
        child: SafeArea(
          child: Column560(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const Twinkles(),
                        Floaty(child: Image.asset(img('r/tm-night'))),
                      ],
                    ),
                  ),
                  Panel(
                    child: Column(
                      children: [
                        Text(
                          t('انتهى وقت الشاشة اليوم', 'Screen time is over for today'),
                          textAlign: TextAlign.center,
                          style: disp(isShort(context) ? 23 : 29, h: 1.2),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('القرآن والأذكار والحديث مفتوحة دائما', 'Quran, adhkar and hadith are always open'),
                          textAlign: TextAlign.center,
                          style: disp(isShort(context) ? 17 : 21, color: teal, w: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (final pic in ['n/ic-quran', 'n/ic-adhkar', 'n/ic-hadith']) Image.asset(img(pic), height: isShort(context) ? 48 : 68),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  BigButton(text: t('رجوع', 'Back'), picture: 'r/ui-back', height: isShort(context) ? 60 : 76, onTap: () => Navigator.pop(context)),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    style: TextButton.styleFrom(backgroundColor: paper),
                    icon: Image.asset(img('r/ui-lock'), height: 24),
                    onPressed: () async {
                      if (await askParents(context)) s.moreTime(15);
                    },
                    label: Text(t('للوالدين: ${s.num(15)} دقيقة أخرى', 'Parents: 15 more minutes'), style: disp(16, w: FontWeight.w600)),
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

/// Counts the minutes with the app open, for the parents' report.
class Clock extends StatefulWidget {
  const Clock({super.key, required this.child});
  final Widget child;
  @override
  State<Clock> createState() => _ClockState();
}

class _ClockState extends State<Clock> with WidgetsBindingObserver {
  static const _step = 20;
  late final App _app = App.read(context);
  late final Timer _t;
  bool _awake = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _t = Timer.periodic(const Duration(seconds: _step), (_) {
      if (_awake && mounted) _app.store.spent(_step);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _awake = state == AppLifecycleState.resumed;

  @override
  void dispose() {
    _t.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
