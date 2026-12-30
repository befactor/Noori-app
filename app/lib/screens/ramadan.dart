import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/ramadan.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'draw.dart';

/// Lovely things to do at Eid (customs, so they carry no source).
const eidCustoms = [
  Good('h0', 'أزور جدي وجدتي وأقاربي', 'I visit my grandparents and relatives', picture: 'r/ed-visit'),
  Good('h1', 'أسلم على الجيران', 'I greet the neighbours', picture: 'r/rt-kind'),
  Good('h2', 'أشكر أمي وأبي وأقبل أيديهما', 'I thank my mother and father', picture: 'r/rt-family'),
  Good('h3', 'أفرح الصغار بهدية أو حلوى', 'I make little ones happy with a gift or a sweet', picture: 'r/ed-gift'),
  Good('h4', 'أتصدق من عيديتي', 'I give charity from my Eid money', picture: 'r/rt-charity'),
  Good('h5', 'أبدأ بصيام الست من شوال مع أهلي', 'I start the six days of Shawwal with my family', picture: 'r/tm-night'),
];

/// Ramadan: the days left, the map of the month, the child's fasting and routine, then Eid.
class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key, this.preview});

  /// A parent can look at a day of the month or at Eid before its time. Nothing is saved then.
  final Season? preview;
  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  int _tab = 0;
  final _tried = <String>{};
  final _fast = <String, int>{};

  bool get _try => widget.preview != null;

  Ramadan _now(App app) {
    final r = app.store.ramadan;
    return switch (widget.preview) {
      null => r,
      Season.eid => Ramadan.of(r.day(r.length), moved: (k, w) => w == 's' ? app.store.ramadanMoved(k) : 0),
      _ => Ramadan.of(r.day(22), moved: (k, w) => w == 's' ? app.store.ramadanMoved(k) : 0),
    };
  }

  bool _on(App app, String k) => _try ? _tried.contains(k) : app.store.rmDone(k);
  void _tick(App app, String k) {
    final on = !_on(app, k);
    app.sound.fx(on ? Fx.ok : Fx.tap);
    if (on && !_try) app.teacher.praise();
    setState(() => _try ? (on ? _tried.add(k) : _tried.remove(k)) : app.store.setRm(k, on));
  }

  int _fasted(App app, String day) => _try ? _fast[day] ?? 0 : app.store.fasted(day);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, r = _now(app), short = isShort(context);
    final tabs = [
      if (r.season == Season.eid) ('r/ed-takbir', t('سنن العيد', 'Eid sunnahs')),
      if (r.season == Season.eid) ('r/ed-gift', t('عادات العيد', 'Eid customs')),
      ('r/rm-m3', t(r.season == Season.before ? 'خريطة رمضان' : 'صيامي', r.season == Season.before ? 'The month' : 'My fasting')),
      if (r.season == Season.fasting) ('r/rm-iftar', t('يومي في رمضان', 'My day')),
    ];
    final at = _tab.clamp(0, tabs.length - 1);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: r.season == Season.eid ? t('العيد', 'Eid') : t('رمضان', 'Ramadan'),
                  end: _try ? null : RoundPic(picture: 'n/ic-parents', label: t('للوالدين', 'For parents'), onTap: () => _parents(app)),
                ),
                if (_try)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(t('هذه تجربة للشكل، ولا يحفظ فيها شيء', 'This is a preview; nothing is saved'), style: white(15)),
                  ),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: _head(app, r, short)),
                if (tabs.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                    child: Row(
                      children: [
                        for (final (i, x) in tabs.indexed)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: PicTab(picture: x.$1, text: x.$2, on: i == at, onTap: () => setState(() => _tab = i)),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: switch (tabs[at].$1) {
                    'r/ed-takbir' => GoodCards(app.content.eid, key: const ValueKey('eid'), on: (k) => _on(app, k), onTick: (k) => _tick(app, k)),
                    'r/ed-gift' => GoodCards(eidCustoms, key: const ValueKey('customs'), on: (k) => _on(app, k), onTick: (k) => _tick(app, k)),
                    'r/rm-iftar' => _routine(app),
                    _ => _map(app, r),
                  },
                ),
                if (r.season == Season.fasting && at == 0)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, short ? 8 : 14),
                    child: BigButton(
                      text: _dayLabel(app, r.n),
                      picture: 'r/rm-m${_fasted(app, r.day(r.n - 1))}',
                      height: short ? 54 : 70,
                      onTap: () => _day(app, r, r.n - 1, true),
                    ),
                  ),
                if (r.season == Season.before)
                  Padding(
                    padding: EdgeInsets.fromLTRB(18, 4, 18, short ? 10 : 16),
                    child: BigButton(
                      text: t('ألوان رمضان', 'Ramadan colours'),
                      picture: 'n/ic-draw',
                      height: short ? 60 : 76,
                      onTap: () => Navigator.push(context, rise<void>(const DrawingsScreen())),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String daysLeft(App app, int n) {
    final s = app.store;
    if (!s.isAr) return n == 1 ? 'day' : 'days';
    return n >= 3 && n <= 10 ? 'أيام' : 'يوما';
  }

  Widget _head(App app, Ramadan r, bool short) {
    final t = app.t, s = app.store;
    final (small, big, under) = switch (r.season) {
      Season.fasting => (t('اليوم', 'Day'), s.num(r.n), r.n > 19 ? t('من العشر الأواخر', 'in the last ten') : t('من رمضان', 'of Ramadan')),
      Season.eid => (t('تقبل الله منا ومنكم', 'May Allah accept from us and you'), t('عيد مبارك', 'Eid Mubarak'), s.name),
      _ => (t('بقي على رمضان', 'Until Ramadan'), s.num(r.left), daysLeft(app, r.left)),
    };
    return Container(
      height: short ? 90 : 132,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: goldLine, width: 2),
        boxShadow: const [BoxShadow(color: Color(0xff673c70), offset: Offset(0, 4))],
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1B2A6B), Color(0xFF5B3FA6)]),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: Twinkles()),
          Positioned.fill(
            child: Row(
              children: [
                const SizedBox(width: 10),
                Floaty(child: Image.asset(img(r.season == Season.eid ? 'r/ed-gift' : 'r/ic-ramadan'), width: short ? 60 : 88)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      child: Column(
                        children: [
                          Text(small, style: disp(20, color: Colors.white, h: 1.3)),
                          Text(big, style: disp(r.season == Season.eid ? 44 : 60, color: const Color(0xFFFFD75E), h: 1.15)),
                          Text(under, style: disp(20, color: Colors.white, h: 1.3)),
                        ],
                      ),
                    ),
                  ),
                ),
                Image.asset(img(r.season == Season.eid ? 'r/ed-takbir' : 'r/rm-night'), width: short ? 60 : 88),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(App app, int day) => app.t('يوم ${app.store.num(day)}', 'Day $day');

  /// All thirty days on one screen. A day shows how much of it was fasted, like a moon that fills.
  Widget _map(App app, Ramadan r) {
    final s = app.store, today = r.season == Season.fasting ? r.n - 1 : (r.season == Season.eid ? 30 : -1);
    return LayoutBuilder(
      builder: (_, c) {
        final gap = c.maxHeight < 320 ? 3.0 : 6.0;
        var cols = 5, best = 0.0;
        for (final k in [5, 6, 10]) {
          final z = min((c.maxWidth - 24) / k - gap, (c.maxHeight - 12) / (30 / k) - gap);
          if (z > best) (best, cols) = (z, k);
        }
        final w = (c.maxWidth - 24) / cols - gap, h = (c.maxHeight - 12) / (30 / cols) - gap;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Column(
            children: [
              for (var y = 0; y < 30 ~/ cols; y++)
                Row(
                  children: [
                    for (var i = y * cols; i < (y + 1) * cols; i++)
                      Padding(
                        padding: EdgeInsets.all(gap / 2),
                        child: SizedBox(
                          width: w,
                          height: h,
                          child: Press(
                            label: _dayLabel(app, i + 1),
                            onTap: () => _day(app, r, i, i <= today),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(2, 2, 2, 4),
                              decoration: BoxDecoration(
                                color: i == today
                                    ? sun
                                    : i > today
                                    ? const Color(0xffece8fa)
                                    : i > 19
                                    ? const Color(0xffffe8a6)
                                    : paper,
                                borderRadius: BorderRadius.circular(min(18, h * .34)),
                                border: Border.all(
                                  color: i == today
                                      ? Colors.white
                                      : i > today
                                      ? const Color(0xffc8c5e9)
                                      : goldLine,
                                  width: i == today ? 3 : 1.5,
                                ),
                                boxShadow: const [BoxShadow(color: Color(0x994a285d), offset: Offset(0, 2))],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: FittedBox(child: Text(s.num(i + 1), style: disp(24, h: 1.2))),
                                  ),
                                  Expanded(child: Image.asset(img(i > today ? 'r/ui-lock' : 'r/rm-m${_fasted(app, r.day(i))}'), fit: BoxFit.contain)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _day(App app, Ramadan r, int i, bool open) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (c) => StatefulBuilder(
      builder: (c, again) {
        final t = app.t, s = app.store, d = r.day(i), f = app.content.ramadanDays[i], v = _fasted(app, d);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Panel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t('اليوم ${s.num(i + 1)} من رمضان', 'Day ${i + 1} of Ramadan'), style: disp(24)),
                  const SizedBox(height: 8),
                  if (!open) ...[
                    Image.asset(img('r/ui-lock'), width: 90),
                    Text(
                      t('تفتح فائدة هذا اليوم في يومها إن شاء الله', 'This day opens when it comes, insha Allah'),
                      textAlign: TextAlign.center,
                      style: disp(20, w: FontWeight.w600),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Image.asset(img(i > 19 ? 'r/rm-night' : 'r/tm-night'), width: 84),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t(f.ar, f.en), style: disp(20, w: FontWeight.w600, h: 1.45)),
                              Text(t('المصدر: ${f.source}', 'Source: ${f.source}'), style: txt(13, color: mute)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (i >= r.length)
                      Text(t('قد يكون رمضان 29 يوما أو 30 حسب رؤية الهلال', 'Ramadan has 29 or 30 days, by the new moon'), style: txt(15, color: mute))
                    else ...[
                      Text(t(s.bg('كم صمت في هذا اليوم؟', 'كم صمت في هذا اليوم؟'), 'How long did you fast?'), style: disp(20)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final (k, ar, en) in const [(1, 'إلى الظهر', 'Until noon'), (2, 'إلى العصر', 'Until Asr'), (3, 'إلى المغرب', 'Until Maghrib')])
                            Expanded(
                              child: Press(
                                label: t(ar, en),
                                fx: Fx.pop,
                                onTap: () {
                                  final to = v == k ? 0 : k;
                                  _try ? _fast[d] = to : s.setFasted(d, to);
                                  if (to > 0) app.teacher.praise();
                                  setState(() {});
                                  again(() {});
                                },
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: v == k ? const Color(0xFFD9F8EC) : app.world.bg1,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(color: v == k ? good : Colors.transparent, width: 4),
                                  ),
                                  child: Column(
                                    children: [
                                      Image.asset(img('r/rm-m$k'), width: 56, height: 56),
                                      SizedBox(
                                        height: 28,
                                        child: FitText(t(ar, en), lines: 1, max: 18, min: 10, style: (z) => disp(z, w: FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  BigButton(text: t('تم', 'Done'), height: 62, onTap: () => Navigator.pop(c)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _routine(App app) {
    final l = app.content.ramadanRoutine, short = isShort(context);
    return Pages(
      count: l.length,
      tile: short ? const Size(88, 92) : const Size(100, 112),
      maxCols: 5,
      item: (_, i) {
        final x = l[i], on = _on(app, x.key);
        return Press(
          label: app.t(x.ar, x.en),
          onTap: () => _tick(app, x.key),
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
            decoration: BoxDecoration(
              color: on ? const Color(0xFFD9F8EC) : paper,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: on ? good : goldLine, width: 2),
              boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      Image.asset(img(x.picture)),
                      if (on) Align(alignment: AlignmentDirectional.bottomEnd, child: Image.asset(img('r/ui-check'), width: 30)),
                    ],
                  ),
                ),
                SizedBox(
                  height: short ? 32 : 40,
                  child: FitText(app.t(x.ar, x.en), lines: 2, max: 17, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.15)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _parents(App app) async {
    if (!await askParents(context) || !mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (c) => StatefulBuilder(
        builder: (c, again) {
          final t = app.t, s = app.store, r = s.ramadan, d = r.first;
          const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
          const en = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
          void move(int by) {
            s.moveRamadan(r.key, first: s.ramadanMoved(r.key) + by);
            again(() {});
          }

          void look(Season p) {
            Navigator.pop(c);
            Navigator.push(context, rise<void>(RamadanScreen(preview: p)));
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Panel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t('أول أيام رمضان', 'First day of Ramadan'), style: disp(22)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filled(
                          tooltip: t('قبل بيوم', 'A day earlier'),
                          onPressed: r.key.isEmpty ? null : () => move(-1),
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(
                          width: 190,
                          child: Text(
                            '${s.num(d.day)} ${t(months[d.month - 1], en[d.month - 1])} ${s.num(d.year)}',
                            textAlign: TextAlign.center,
                            style: disp(22),
                          ),
                        ),
                        IconButton.filled(tooltip: t('بعد بيوم', 'A day later'), onPressed: r.key.isEmpty ? null : () => move(1), icon: const Icon(Icons.add)),
                      ],
                    ),
                    Text(
                      t('المواعيد محسوبة، وثبوت الهلال قد يغيرها يوما.', 'Dates are calculated; the new moon can move them by a day.'),
                      textAlign: TextAlign.center,
                      style: txt(14, color: mute),
                    ),
                    const SizedBox(height: 12),
                    BigButton(text: t('شاهد يوما من رمضان', 'See a day of Ramadan'), height: 58, picture: 'r/rm-night', onTap: () => look(Season.fasting)),
                    const SizedBox(height: 10),
                    BigButton(text: t('شاهد يوم العيد', 'See the day of Eid'), height: 52, color: paper, picture: 'r/ed-gift', onTap: () => look(Season.eid)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One good thing at a time, large, with its source; the child ticks what was done.
class GoodCards extends StatefulWidget {
  const GoodCards(this.list, {super.key, required this.on, required this.onTick, this.wait});
  final List<Good> list;
  final bool Function(String key) on;
  final void Function(String key) onTick;

  /// Said in place of the button when it is not the time to tick.
  final String? wait;
  @override
  State<GoodCards> createState() => _GoodCardsState();
}

class _GoodCardsState extends State<GoodCards> {
  late int _card = max(0, widget.wait != null ? 0 : widget.list.indexWhere((x) => !widget.on(x.key)));

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), l = widget.list, x = l[_card], t = app.t, on = widget.on(x.key), short = isShort(context);
    final more = x.more == null ? null : t(x.more!, x.moreEn!), from = t(x.source, x.sourceEn ?? x.source);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Panel(
                key: ValueKey(x.key),
                edge: on ? good : null,
                child: Column(
                  children: [
                    Expanded(flex: 4, child: Floaty(amount: 3, child: Image.asset(img(x.picture)))),
                    Expanded(
                      flex: more == null ? 2 : 4,
                      child: Column(
                        children: [
                          Expanded(flex: 2, child: FitText(t(x.ar, x.en), lines: 2, max: 28, min: 13, style: (z) => disp(z, h: 1.25))),
                          if (more != null)
                            Expanded(
                              flex: 4,
                              child: FitText(more, max: 22, min: 9, style: (z) => disp(z, w: FontWeight.w500, h: 1.5)),
                            ),
                          if (from.isNotEmpty)
                            SizedBox(
                              height: 24,
                              child: FitText('${t('المصدر', 'Source')}: $from', lines: 1, max: 13, min: 6, style: (z) => txt(z, color: mute)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Arrow(next: false, size: short ? 54 : 64, onTap: _card > 0 ? () => setState(() => _card--) : null),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: widget.wait != null
                      ? SizedBox(
                          height: short ? 58 : 70,
                          child: FitText(widget.wait!, lines: 3, max: 17, min: 9, style: (z) => white(z, w: FontWeight.w600, h: 1.3)),
                        )
                      : BigButton(
                          text: on ? t('فعلتها', 'Done') : t('فعلت هذا', 'I did this'),
                          picture: on ? 'r/ui-check' : 'r/ui-star',
                          height: short ? 58 : 70,
                          onTap: () => widget.onTick(x.key),
                        ),
                ),
              ),
              Arrow(next: true, size: short ? 54 : 64, onTap: _card < l.length - 1 ? () => setState(() => _card++) : null),
            ],
          ),
        ],
      ),
    );
  }
}
