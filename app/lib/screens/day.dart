import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'adhkar.dart';
import 'after.dart';
import 'own.dart';

/// The six times of a day. They follow the prayers, not the clock.
const daySlots = [
  ('الصباح', 'Morning', 'r/tm-am'),
  ('الفجر', 'Fajr', 'r/pr-0'),
  ('الظهر', 'Dhuhr', 'r/pr-1'),
  ('العصر', 'Asr', 'r/pr-2'),
  ('المغرب', 'Maghrib', 'r/pr-3'),
  ('العشاء', 'Isha', 'r/pr-4'),
];

/// Shown in this order. The numbers stay as they were saved: 0 is the morning.
const dayOrder = [1, 0, 2, 3, 4, 5];

/// Everything a child can put in a day: key -> (Arabic, English, picture). Same keys as the web app.
const dayItems = {
  'wake': ('أصحو وأقول دعاء الاستيقاظ', 'Wake up and say the dua', 'r/rt-wake'),
  'wudu': ('أتوضأ', 'Make wudu', 'r/rt-wudu'),
  'pray': ('أصلي', 'Pray', 'r/rt-pray'),
  'adh': ('أقول الأذكار', 'Say my adhkar', 'r/rt-adhkar'),
  'quran': ('أقرأ القرآن', 'Read Quran', 'r/hb-quran'),
  'mem': ('أحفظ آيات جديدة', 'Memorize new ayahs', 'r/rt-mem'),
  'sdua': ('أقول دعاء النوم', 'Say the sleep dua', 'r/hb-dua'),
  'charity': ('أتصدق', 'Give charity', 'r/rt-charity'),
  'bed': ('أرتب سريري', 'Make my bed', 'r/hb-bed'),
  'teeth': ('أنظف أسناني', 'Brush my teeth', 'r/hb-teeth'),
  'bath': ('أستحم', 'Take a bath', 'r/hb-bath'),
  'clothes': ('ألبس وأرتب ملابسي', 'Dress and fold clothes', 'r/hb-clothes'),
  'breakfast': ('أتناول فطوري', 'Eat breakfast', 'r/hb-breakfast'),
  'lunch': ('أتناول الغداء', 'Eat lunch', 'r/rt-lunch'),
  'snack': ('آكل فاكهة', 'Eat fruit', 'r/rt-snack'),
  'dinner': ('أتناول العشاء', 'Eat dinner', 'r/rt-dinner'),
  'water': ('أشرب الماء', 'Drink water', 'r/hb-water'),
  'toys': ('أرتب ألعابي', 'Tidy my toys', 'r/hb-toys'),
  'room': ('أنظف غرفتي', 'Clean my room', 'r/rt-room'),
  'nap': ('أرتاح قليلا', 'Rest a little', 'r/rt-nap'),
  'sleep': ('أنام مبكرا', 'Sleep early', 'r/hb-sleep'),
  'bag': ('أجهز حقيبتي', 'Pack my bag', 'r/hb-bag'),
  'school': ('أذهب إلى المدرسة', 'Go to school', 'r/rt-school'),
  'homework': ('أحل واجباتي', 'Do my homework', 'r/hb-homework'),
  'story': ('أقرأ قصة', 'Read a story', 'r/hb-story'),
  'draw': ('أرسم وألون', 'Draw and colour', 'r/rt-draw'),
  'help': ('أساعد والدي', 'Help my parents', 'r/hb-help'),
  'kind': ('أقول كلمة طيبة', 'Say a kind word', 'r/rt-kind'),
  'family': ('أجلس مع عائلتي', 'Sit with my family', 'r/rt-family'),
  'play': ('ألعب', 'Play', 'r/rt-play'),
  'ball': ('ألعب رياضة', 'Play sport', 'r/hb-ball'),
  'walk': ('أمشي في الهواء', 'Go for a walk', 'r/rt-walk'),
  'swim': ('أسبح', 'Swim', 'r/rt-swim'),
  'plant': ('أسقي النبات', 'Water the plant', 'r/hb-plant'),
  'cook': ('أساعد في الطبخ', 'Help with cooking', 'r/rt-cook'),
  'sew': ('أعمل بيدي', 'Make a craft', 'r/rt-sew'),
  'screen': ('وقت الشاشة', 'Screen time', 'r/rt-screen'),
};

const readyDay = [
  ['bed', 'teeth', 'clothes', 'breakfast'],
  ['wake', 'wudu', 'pray', 'adh', 'quran'],
  ['pray', 'lunch', 'homework'],
  ['pray', 'play', 'help'],
  ['pray', 'mem', 'dinner', 'family'],
  ['pray', 'teeth', 'story', 'sdua', 'sleep'],
];

/// The habits of the weekly chart: id, picture, Arabic, English.
const weekHabits = [
  ('d0', 'r/hb-quran', 'القرآن', 'Quran'),
  ('d1', 'r/hb-help', 'أساعد والدي', 'Helping'),
  ('d3', 'r/hb-teeth', 'أسناني', 'Teeth'),
  ('d4', 'r/hb-story', 'قصة', 'A story'),
];

/// The child's day in pictures: choose the time, touch what was done.
class DayScreen extends StatefulWidget {
  const DayScreen({super.key, this.edit = false, this.slot});
  final bool edit;
  final int? slot;
  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late final App _app = App.read(context);
  late bool _edit = widget.edit;
  late int _slot = widget.slot ?? _firstOpen();
  bool _win = false, _week = false;

  /// The first time of the day that still has something to do.
  int _firstOpen() {
    final p = _app.store.plan;
    if (p == null) return dayOrder.first;
    return dayOrder.firstWhere((i) => _left(p, i) > 0, orElse: () => dayOrder.first);
  }

  List<String> _items(List<List<String>> p, int i) =>
      p[i].where((k) => dayItems.containsKey(k) || (k.startsWith('@') && _app.store.ownName(k.substring(1)) != null)).toList();
  int _left(List<List<String>> p, int i) => _items(p, i).where((k) => !_app.store.ticked(i, k)).length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _app.store.plan != null) _app.teacher.say(['ضع علامة على ما أنجزته اليوم']);
    });
  }

  @override
  void dispose() {
    _app.sound.stop();
    super.dispose();
  }

  void _begin(List<List<String>>? p, bool edit) {
    _app.store.plan = p ?? _app.store.plan;
    setState(() {
      _edit = edit;
      _slot = dayOrder.first;
    });
  }

  Future<void> _touch(String k) async {
    final s = _app.store, p = s.plan!;
    if (k == 'adh' && !s.ticked(_slot, k)) {
      await Navigator.push(context, rise<void>(const AdhkarScreen()));
    } else {
      if (k == 'adh' && s.stepDone('a')) return;
      final on = !s.ticked(_slot, k);
      s.tick(_slot, k, on);
      if (!on) return;
    }
    if (!mounted || !s.ticked(_slot, k)) return;
    _app.sound.fx(Fx.ok);
    final left = [for (var i = 0; i < 6; i++) _left(p, i)].fold(0, (a, b) => a + b);
    if (left == 0 && s.log()['rtw'] != 1) {
      s.dayFinished();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => _win = true);
      return;
    }
    k == 'pray' ? _app.teacher.say(['تقبل الله صلاتك']) : _app.teacher.praise();
    if (k == 'pray' && _slot > 0) offerAfterPrayer(context);
    if (_left(p, _slot) == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      if (mounted && _left(p, _slot) == 0) setState(() => _slot = _firstOpen());
    }
  }

  void _put(String k) {
    final p = [
      for (final s in _app.store.plan ?? List.filled(6, const <String>[])) [...s],
    ];
    p[_slot].contains(k) ? p[_slot].remove(k) : p[_slot].add(k);
    _app.store.plan = p;
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, p = s.plan;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Sky(
              place: 'sc-sky',
              child: SafeArea(
                bottom: _edit || _win,
                child: Column560(
                  max: 760,
                  child: _win
                      ? WinView(
                          title: t('أكملت يومك يا ${s.name}', 'You finished your day'),
                          sub: t(s.bg('ما شاء الله، أنجزت كل ما خططت له', 'ما شاء الله، أنجزت كل ما خططت له'), 'You did everything you planned'),
                          lines: ['ما شاء الله', s.bg('أنت بطل', 'أنت بطلة')],
                          button: t('الحمد لله', 'Alhamdulillah'),
                          buttonPicture: 'r/ui-check',
                          onTap: () => Navigator.pop(context),
                        )
                      : _week
                      ? _weekView(app)
                      : p == null && !_edit
                      ? _choose(app)
                      : _day(app, p ?? List.filled(6, const <String>[])),
                ),
              ),
            ),
          ),
          if (!_edit && !_win)
            DockBar(
              at: _week ? 1 : 0,
              onGo: (i) => switch (i) {
                0 || 1 => setState(() => _week = i == 1),
                2 => Navigator.push(context, rise<void>(const GoalsScreen())),
                _ => Navigator.push(context, rise<void>(const AdhkarScreen())),
              },
              items: [
                ('r/rt-wake', t('يومي', 'My day')),
                ('n/ic-habits', t('أسبوعي', 'My week')),
                ('r/tf-goal', t('هدفي', 'My goal')),
                ('r/rt-adhkar', t('أذكاري', 'Adhkar')),
              ],
            ),
        ],
      ),
    );
  }

  Widget _choose(App app) {
    final t = app.t, short = isShort(context);
    return Column(
      children: [
        TopBar(title: t(app.store.bg('كيف تحب أن يكون يومك؟', 'كيف تحبين أن يكون يومك؟'), 'How do you want your day?')),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: const Floaty(tilt: 0, child: Framed('r/tf-day', ratio: 1.12))),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              Pulse(
                child: BigButton(text: t('يوم جاهز', 'A ready day'), picture: 'r/ui-play', height: short ? 66 : 84, onTap: () => _begin(readyDay, false)),
              ),
              const SizedBox(height: 12),
              BigButton(
                text: t('أبني يومي بنفسي', 'Build it myself'),
                picture: 'r/ui-plus',
                height: short ? 60 : 72,
                color: app.world.acc,
                textColor: ink,
                onTap: () => _begin(null, true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _day(App app, List<List<String>> p) {
    final t = app.t, s = app.store, short = isShort(context), items = _items(p, _slot);
    final all = [for (var i = 0; i < 6; i++) _items(p, i).length].fold(0, (a, b) => a + b),
        left = [for (var i = 0; i < 6; i++) _left(p, i)].fold(0, (a, b) => a + b);
    final palette = [
      '+',
      for (final id in s.ownIds) '@$id',
      for (final k in dayItems.keys)
        if (_slot > 0 || k != 'pray') k,
    ];
    return Column(
      children: [
        TopBar(
          title: _edit ? t('ماذا أفعل وقت ${daySlots[_slot].$1}؟', '${daySlots[_slot].$2}: what will I do?') : t('يومي', 'My day'),
          onBack: _edit ? () => setState(() => _edit = false) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              for (final i in dayOrder)
                Expanded(
                  child: Press(
                    label: t(daySlots[i].$1, daySlots[i].$2),
                    onTap: () => setState(() => _slot = i),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: EdgeInsets.all(i == _slot ? 2 : 6),
                          decoration: BoxDecoration(
                            color: i == _slot ? app.world.acc : Colors.white.withValues(alpha: .85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: AspectRatio(
                            aspectRatio: 1.05,
                            child: Stack(
                              fit: StackFit.expand,
                              clipBehavior: Clip.none,
                              children: [
                                Image.asset(img(daySlots[i].$3)),
                                if (!_edit && _items(p, i).isNotEmpty && _left(p, i) == 0)
                                  PositionedDirectional(bottom: -6, end: -6, child: Image.asset(img('r/ui-check'), width: 24, height: 24)),
                                if (_edit && _items(p, i).isNotEmpty)
                                  PositionedDirectional(
                                    bottom: -6,
                                    end: -6,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: app.world.pri,
                                      child: Text(s.num(_items(p, i).length), style: disp(14, color: Colors.white, h: 1.1)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 24,
                          child: FitText(t(daySlots[i].$1, daySlots[i].$2), lines: 1, max: 15, min: 9, style: (z) => white(z, w: FontWeight.w600, h: 1.3)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: KeyedSubtree(
              key: ValueKey('$_slot$_edit'),
              child: _edit
                  ? Pages(
                      count: palette.length,
                      tile: short ? const Size(88, 92) : const Size(106, 118),
                      gap: 6,
                      item: (_, i) => palette[i] == '+'
                          ? _Tile(picture: const _Add(), text: t('شيء جديد', 'Something new'), on: false, onTap: _addOwn)
                          : _Tile(picture: _picture(palette[i]), text: _name(app, palette[i]), on: items.contains(palette[i]), onTap: () => _put(palette[i])),
                    )
                  : items.isEmpty
                  ? Center(
                      child: RoundPic(
                        size: 110,
                        picture: 'r/ui-plus',
                        showLabel: true,
                        label: t('أضف إلى هذا الوقت', 'Add to this time'),
                        onTap: () => setState(() => _edit = true),
                      ),
                    )
                  : Pages(
                      count: items.length,
                      tile: short ? const Size(120, 100) : const Size(140, 130),
                      maxCols: 3,
                      item: (_, i) => _Tile(
                        picture: _picture(items[i]),
                        text: _name(app, items[i]),
                        on: s.ticked(_slot, items[i]),
                        big: true,
                        onTap: () => _touch(items[i]),
                      ),
                    ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 2, 16, short ? 8 : 16),
          child: _edit
              ? BigButton(
                  text: t('يومي جاهز', 'My day is ready'),
                  picture: 'r/ui-check',
                  height: short ? 58 : 76,
                  onTap: all == 0 ? null : () => _begin(null, false),
                )
              : Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        label: '${s.num(all - left)} / ${s.num(all)}',
                        excludeSemantics: true,
                        child: _Bar(done: all - left, all: all),
                      ),
                    ),
                    const SizedBox(width: 12),
                    RoundPic(
                      picture: 'r/ui-plus',
                      size: short ? 52 : 62,
                      label: t(s.bg('غير يومي', 'غيري يومي'), 'Change my day'),
                      onTap: () => setState(() => _edit = true),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _picture(String k) => k.startsWith('@') ? OwnPic(_app.store.ownPicture(k.substring(1))) : Image.asset(img(dayItems[k]!.$3));

  Future<void> _addOwn() async {
    final t = _app.t;
    final x = await Navigator.push(
      context,
      rise<(String, String)>(OwnForm(title: t('شيء جديد في يومي', 'Something new in my day'), hint: t('ماذا أفعل؟', 'What will I do?'))),
    );
    if (x == null || !mounted) return;
    _put('@${_app.store.addOwn(x.$1, x.$2, slot: _slot)}');
    _app.teacher.praise();
  }

  String _name(App app, String k) {
    if (k == 'pray' && _slot > 0) return app.t('أصلي ${daySlots[_slot].$1}', 'Pray ${daySlots[_slot].$2}');
    final x = dayItems[k];
    return x == null ? app.store.ownName(k.substring(1)) ?? '' : app.t(x.$1, x.$2);
  }

  bool _habits = false;

  /// How many weeks ago the chart is.
  int _ago = 0;

  Future<void> _weekWon(App app) async {
    final t = app.t, s = app.store;
    app.sound.fx(Fx.clap);
    app.teacher.say(['ما شاء الله', 'بارك الله فيك']);
    await showDialog<void>(
      context: context,
      barrierColor: ink.withValues(alpha: .5),
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Column560(
          max: 380,
          child: Panel(
            edge: star,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Floaty(child: Image.asset(img('r/ed-gift'), width: 120, height: 120)),
                Text(t('وصلت إلى هدف الأسبوع يا ${s.name}', 'You reached the weekly goal, ${s.name}'), textAlign: TextAlign.center, style: white(24)),
                if (s.reward != null) Text(t('مكافأتك: ${s.reward}', 'Your reward: ${s.reward}'), textAlign: TextAlign.center, style: white(20)),
                const SizedBox(height: 12),
                BigButton(text: t('الحمد لله', 'Alhamdulillah'), height: 60, onTap: () => Navigator.pop(c)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The week: a band for each prayer or habit with its name, and a circle to touch for each day.
  Widget _weekView(App app) {
    final t = app.t, s = app.store, week = s.weekAt(_ago), now = _ago == 0 ? week.indexOf(s.today) : 6, short = isShort(context), plan = s.plan ?? const [];
    const ar = ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'], en = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final prayers = <_Row>[
      for (var i = 0; i < 5; i++)
        (
          picture: Image.asset(img(daySlots[i + 1].$3)),
          name: t('صلاة ${daySlots[i + 1].$1}', '${daySlots[i + 1].$2} prayer'),
          on: (d) => s.prayed(i, d),
          set: (d, v) {
            s.setPrayed(i, v, d);
            if (v && d == s.today) offerAfterPrayer(context);
          },
        ),
      (picture: Image.asset(img('r/tm-night')), name: t('الصيام', 'Fasting'), on: (d) => s.fasted(d) == 3, set: (d, v) => s.setFasted(d, v ? 3 : 0)),
    ];
    final habits = <_Row>[
      for (final r in weekHabits)
        if (!s.habitHidden(r.$1)) (picture: Image.asset(img(r.$2)), name: t(r.$3, r.$4), on: (d) => s.habitOn(r.$1, d), set: (d, v) => s.setHabit(r.$1, v, d)),
      // own things that are planned now or were done this week
      for (final id in s.ownIds)
        if (plan.any((x) => x.contains('@$id')) || week.any((d) => s.habitOn(id, d)))
          (picture: OwnPic(s.ownPicture(id)), name: s.ownName(id) ?? '', on: (d) => s.habitOn(id, d), set: (d, v) => s.setHabit(id, v, d)),
    ];
    final rows = _habits ? habits : prayers;
    int sum() => [
      for (final d in week.take(now + 1)) [...prayers, ...habits].where((r) => r.on(d)).length,
    ].fold(0, (a, b) => a + b);
    final count = sum(), goal = s.weekGoal;

    Widget band(_Row r) => LayoutBuilder(
      builder: (_, c) {
        final z = min(c.maxWidth / 7, c.maxHeight * .66);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(color: const Color(0xFFEFF7FC), borderRadius: BorderRadius.circular(22)),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AspectRatio(aspectRatio: 1, child: Center(child: r.picture)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(r.name, style: disp(18, h: 1.2)),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: z,
                child: Row(
                  children: [
                    for (var d = 0; d < 7; d++)
                      Expanded(
                        child: d > now
                            ? const _Cell(on: false, future: true)
                            : Press(
                                label: '${r.name} ${t(ar[d], en[d])}',
                                fx: r.on(week[d]) ? Fx.tap : Fx.ok,
                                onTap: () {
                                  r.set(week[d], !r.on(week[d]));
                                  if (_ago == 0 && sum() >= goal && s.weekWon()) _weekWon(app);
                                },
                                child: Pulse(
                                  on: _ago == 0 && d == now && !r.on(week[d]),
                                  child: _Cell(on: r.on(week[d]), today: _ago == 0 && d == now),
                                ),
                              ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    return Column(
      children: [
        TopBar(
          title: t('أسبوعي', 'My week'),
          onBack: () => setState(() {
            _week = false;
            _ago = 0;
          }),
          end: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 3, 12, 3),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
            child: Row(
              children: [
                Image.asset(img('r/ui-star'), width: 30, height: 30),
                const SizedBox(width: 4),
                Text(s.of(count, goal), style: disp(18, h: 1.2)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Arrow(next: false, label: t('الأسبوع السابق', 'The week before'), size: short ? 40 : 48, onTap: _ago < 12 ? () => setState(() => _ago++) : null),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: short ? 26 : 32,
                      child: FitText(
                        switch (_ago) {
                          0 when count >= goal => t('وصلت إلى هدف الأسبوع', 'You reached the weekly goal'),
                          0 => t(s.bg('اضغط الدائرة عندما تنجز', 'اضغطي الدائرة عندما تنجزين'), 'Touch the circle when you do it'),
                          1 => t('الأسبوع الماضي', 'Last week'),
                          _ => t('قبل ${s.num(_ago)} أسابيع', '$_ago weeks ago'),
                        },
                        lines: 1,
                        max: 22,
                        style: (z) => white(z, h: 1.3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: LinearProgressIndicator(
                          value: (count / goal).clamp(0, 1),
                          minHeight: short ? 8 : 12,
                          backgroundColor: Colors.white,
                          color: count >= goal ? good : app.world.acc,
                          semanticsLabel: t('هدف الأسبوع', 'Weekly goal'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Arrow(next: true, label: t('الأسبوع التالي', 'The week after'), size: short ? 40 : 48, onTap: _ago > 0 ? () => setState(() => _ago--) : null),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
          child: Row(
            children: [
              for (final h in [false, true]) ...[
                if (h) const SizedBox(width: 10),
                Expanded(
                  child: PicTab(
                    picture: h ? 'n/ic-habits' : 'r/rt-pray',
                    text: h ? t('عاداتي', 'My habits') : t('صلاتي', 'My prayers'),
                    on: _habits == h,
                    onTap: () => setState(() => _habits = h),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 4, 10, short ? 6 : 14),
            child: Panel(
              padding: const EdgeInsets.fromLTRB(2, 6, 2, 2),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        for (var d = 0; d < 7; d++)
                          Expanded(
                            child: Container(
                              height: 28,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(color: _ago == 0 && d == now ? app.world.acc : null, borderRadius: BorderRadius.circular(12)),
                              child: FitText(t(ar[d], en[d]), lines: 1, max: 16, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.3)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Pages(
                      key: ValueKey(_habits),
                      count: rows.length,
                      maxCols: 1,
                      gap: 5,
                      slim: true,
                      tile: Size(200, short ? 58 : 76),
                      item: (_, i) => band(rows[i]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef _Row = ({Widget picture, String name, bool Function(String) on, void Function(String, bool) set});

class _Add extends StatelessWidget {
  const _Add();
  @override
  Widget build(BuildContext context) => Image.asset(img('r/ui-plus'));
}

class _Cell extends StatelessWidget {
  const _Cell({required this.on, this.today = false, this.future = false});
  final bool on, today, future;
  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on
              ? const Color(0xFFFFF1C9)
              : future
              ? const Color(0xFFF3F6F8)
              : Colors.white,
          border: Border.all(
            color: on
                ? star
                : today
                ? App.of(context).world.acc
                : const Color(0xFFDCE5EC),
            width: today || on ? 3 : 2,
          ),
        ),
        child: on ? Image.asset(img('r/ui-star')) : null,
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.done, required this.all});
  final int done, all;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: LayoutBuilder(
      builder: (_, c) {
        final w = 44 + (c.maxWidth - 44) * (all == 0 ? 0 : done / all);
        return Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Container(
              height: 24,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              width: w,
              height: 24,
              decoration: BoxDecoration(color: good, borderRadius: BorderRadius.circular(99)),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              padding: EdgeInsetsDirectional.only(start: w - 44),
              child: Image.asset(img('r/ui-star'), width: 44, height: 44),
            ),
          ],
        );
      },
    ),
  );
}

/// One thing of the day as a picture. A star falls on it when it is done.
class _Tile extends StatelessWidget {
  const _Tile({required this.picture, required this.text, required this.on, required this.onTap, this.big = false});
  final Widget picture;
  final String text;
  final bool on, big;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    label: text,
    onTap: onTap,
    child: Semantics(
      checked: on,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFD9F8EC) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: on ? good : Colors.white, width: 4),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(child: picture),
                  _Check(on: on, size: big ? 44 : 32),
                ],
              ),
            ),
            SizedBox(
              height: big ? 42 : 34,
              child: FitText(
                text,
                lines: 2,
                max: big ? 20 : 15,
                min: 9,
                style: (z) => disp(z, w: FontWeight.w600, h: 1.15),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check({required this.on, required this.size});
  final bool on;
  final double size;
  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.bottomEnd,
    child: AnimatedScale(
      scale: on ? 1 : 0,
      duration: const Duration(milliseconds: 520),
      curve: on ? Curves.elasticOut : Curves.easeIn,
      child: Image.asset(img('r/ui-check'), width: size, height: size),
    ),
  );
}
