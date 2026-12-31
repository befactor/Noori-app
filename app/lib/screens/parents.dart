import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/reminders.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import 'day.dart' show weekHabits;
import 'printables.dart';
import '../widgets/age.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/gear.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'draw.dart' show artFiles;
import 'own.dart' show fieldLook, rewardPicture;
import 'setup.dart';

/// Settings behind the parents' code: pictures on one screen, each opens one subject.
/// The page of plans shows prices that cannot be paid yet, and the stores refuse that. It comes back with the
/// payment itself, or in a trial build with --dart-define=PLANS=true.
const _showPlans = bool.fromEnvironment('PLANS');
const _policy = 'noori-my-light.vercel.app/privacy.html';

class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key, this.tab});
  final int? tab;
  static const count = 16;
  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  late int? _tab = widget.tab;
  int _box = 0;
  int? _leaving;
  bool _refused = false;
  String _pin = '', _first = '', _pinSays = '';

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    final subjects = <(String, String, List<Widget> Function())>[
      ('r/${s.parentPic}', s.parentName.isEmpty ? t('ملفي', 'My profile') : s.parentName, () => _me(app)),
      ('n/badge-star', t('تقرير الأسبوع', 'This week'), () => _report(app)),
      ('n/ic-quran', t('الورد', 'Portion'), () => _portion(app)),
      ('r/ui-headphones', t('القارئ', 'Reciter'), () => _reciter(app)),
      ('n/ic-games', t('الألعاب', 'Games'), () => _games(app)),
      ('r/tm-am', t('وقت الشاشة', 'Screen time'), () => _time(app)),
      ('r/ed-gift', t('المكافآت', 'Rewards'), () => _rewards(app)),
      ('n/ic-habits', t('جدول الأسبوع', 'Weekly chart'), () => _chart(app)),
      ('r/ui-flag', t('التذكير', 'Reminder'), () => _reminder(app)),
      ('r/ch-${s.look}-h', t('الأطفال', 'Children'), () => _children(app)),
      ('r/ui-spark', t('العالم', 'World'), () => _world(app)),
      ('r/ui-ear', t('الصوت واللغة', 'Sound and language'), () => _sound(app)),
      ('r/ui-lock', t('الرمز السري', 'The code'), () => _code(app)),
      if (_showPlans) ('r/ui-gift', t('الاشتراك', 'Plans'), () => _plans(app)),
      ('r/ui-mic', t('الميكروفون', 'Microphone'), () => _microphone(app)),
      ('n/ic-parents', t('الخصوصية', 'Privacy'), () => _privacy(app)),
      ('n/ic-print', t('المطبوعات', 'Printables'), () => const []),
    ];
    final at = _tab;
    // four boxes, as on the web: today, the week, the family, and what is safe
    const boxes = [
      ['n/ic-quran', 'n/ic-games', 'r/tm-am', 'r/ui-headphones'],
      ['n/badge-star', 'r/ed-gift', 'n/ic-habits', 'r/ui-flag'],
      ['me', 'kids', 'r/ui-spark', 'r/ui-ear'],
      ['r/ui-lock', 'r/ui-mic', 'n/ic-parents', 'n/ic-print', 'r/ui-gift'],
    ];
    String key(int i) => i == 0 ? 'me' : (subjects[i].$1.startsWith('r/ch-') ? 'kids' : subjects[i].$1);
    final box = [
      for (final k in boxes[_box])
        for (var i = 0; i < subjects.length; i++)
          if (key(i) == k) i,
    ];
    return PopScope(
      canPop: at == null || widget.tab != null,
      onPopInvokedWithResult: (done, _) {
        if (!done) setState(() => _tab = null);
      },
      child: Scaffold(
        body: Sky(
          child: SafeArea(
            child: Column560(
              child: Column(
                children: [
                  TopBar(
                    title: at == null ? t('الإعدادات', 'Settings') : subjects[at].$2,
                    end: at == null ? Gear(size: isShort(context) ? 44 : 52) : null,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: at == null
                          ? Column(
                              children: [
                                Picks(
                                  at: _box,
                                  onPick: (i) => setState(() => _box = i),
                                  items: [
                                    ('n/ic-home', t('اليوم', 'Today')),
                                    ('n/badge-star', t('الأسبوع', 'Week')),
                                    ('r/rt-family', t('العائلة', 'Family')),
                                    ('n/ic-parents', t('الأمان', 'Safety')),
                                  ],
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                                    child: Column(
                                      key: ValueKey(_box),
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        for (final (position, id) in box.indexed)
                                          Expanded(
                                            flex: position == 0 ? 4 : 3,
                                            child: Center(
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(maxHeight: position == 0 ? 148 : 110),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                                  child: _subject(
                                                    subjects[id].$1,
                                                    subjects[id].$2,
                                                    position == 0,
                                                    () => subjects[id].$1 == 'n/ic-print'
                                                        ? Navigator.push(context, rise<void>(const PrintablesScreen(parents: true)))
                                                        : setState(() => _tab = id),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : CustomMultiChildLayout(
                              key: ValueKey(at),
                              delegate: _SettingsLayout(),
                              children: [
                                LayoutId(
                                  id: _Part.art,
                                  child: Image.asset(img(subjects[at].$1 == 'r/ui-ear' ? 'r/tch-wave' : subjects[at].$1), excludeFromSemantics: true),
                                ),
                                LayoutId(
                                  id: _Part.controls,
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                                    child: Panel(
                                      padding: EdgeInsets.all(isShort(context) ? 12 : 18),
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: subjects[at].$3()),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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

  Widget _subject(String picture, String title, bool primary, VoidCallback open) => Press(
    label: title,
    onTap: open,
    child: Panel(
      color: primary ? sun : paper,
      edge: primary ? const Color(0xffffef99) : goldLine,
      radius: primary ? 30 : 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          SizedBox(width: primary ? 78 : 60, height: double.infinity, child: Image.asset(img(picture))),
          const SizedBox(width: 10),
          Expanded(
            child: FitText(title, lines: 2, max: primary ? 26 : 21, min: 12, style: (z) => disp(z, h: 1.2)),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 20, color: indigo),
        ],
      ),
    ),
  );

  bool get _roomy => MediaQuery.sizeOf(context).height >= 760 && MediaQuery.sizeOf(context).width >= 360;

  Widget _note(String x) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(x, style: txt(_roomy ? 17 : 15, color: mute)),
  );

  Widget _choice(App app, String text, bool on, VoidCallback f) => ChoiceChip(
    padding: _roomy ? const EdgeInsets.symmetric(vertical: 12, horizontal: 8) : null,
    label: Text(text, style: disp(_roomy ? 19 : 17, w: FontWeight.w600)),
    selected: on,
    selectedColor: sun,
    backgroundColor: Colors.white,
    side: BorderSide(color: on ? goldLine : app.world.line, width: 1.5),
    onSelected: (_) => f(),
  );

  TextEditingController? _name;

  static const _roles = [('father', 'أب', 'Father'), ('mother', 'أم', 'Mother'), ('guardian', 'ولي أمر', 'Guardian')];
  static const _pics = ['rt-family', 'tch-wave', 'rt-garden', 'sk-flower', 'sk-sun', 'sk-moon', 'sk-star'];

  /// The parent's own card, and the week of every child at a glance.
  List<Widget> _me(App app) {
    final s = app.store, t = app.t, short = isShort(context);
    Widget small(String pic, String n) => Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(img(pic), width: short ? 18 : 24, height: short ? 18 : 24),
          const SizedBox(width: 3),
          Flexible(
            child: FittedBox(
              child: Text(n, style: disp(short ? 14 : 16, w: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
    return [
      Row(
        children: [
          for (final r in _roles)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Press(
                  label: t(r.$2, r.$3),
                  onTap: () => s.setParent(role: r.$1),
                  child: Container(
                    height: _roomy ? 60 : 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: s.parentRole == r.$1 ? sun : app.world.bg1, borderRadius: BorderRadius.circular(16)),
                    child: FittedBox(
                      child: Text(t(r.$2, r.$3), style: disp(17, w: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _name ??= TextEditingController(text: s.parentName),
        maxLength: 20,
        onChanged: (x) => s.setParent(name: x),
        style: disp(19),
        decoration: fieldLook(app, t('اسمك كما يناديك أطفالك', 'Your name, as your children call you')).copyWith(counterText: ''),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (final p in _pics)
            Expanded(
              child: Press(
                label: p,
                onTap: () => s.setParent(pic: p),
                child: Container(
                  height: short
                      ? 40
                      : _roomy
                      ? 66
                      : 52,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: app.world.bg1,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: s.parentPic == p ? good : app.world.bg1, width: 3),
                  ),
                  child: Image.asset(img('r/$p')),
                ),
              ),
            ),
        ],
      ),
      const Divider(height: 18),
      Text(t('هذا الأسبوع', 'This week'), style: disp(18)),
      for (final id in s.childIds)
        s.ofChild(id, () {
          final w = s.weekReport, n = s.memorizedCount(app.content), name = s.nameOf(id);
          return Container(
            margin: const EdgeInsets.only(top: 6),
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: _roomy ? 12 : 5),
            decoration: BoxDecoration(color: app.world.bg1, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: short
                      ? 20
                      : _roomy
                      ? 34
                      : 26,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage(img(s.headOf(id))),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: disp(short ? 15 : 18, h: 1.3)),
                          ),
                          Text(t('${s.num(w.ayahs)} آية', '${s.num(w.ayahs)} ayahs'), style: disp(short ? 14 : 16, color: app.world.pri, h: 1.3)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          small('n/ic-quran', s.of(w.portions, 7)),
                          small('n/ic-adhkar', s.of(w.adhkar, 7)),
                          small('r/rt-pray', s.of(w.prayers, 35)),
                          small('n/badge-trophy', s.num(n)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
    ];
  }

  List<Widget> _report(App app) {
    final s = app.store, t = app.t, w = s.weekReport, days = s.week, most = days.map(s.ayahsOn).fold(s.goal, (a, b) => a > b ? a : b);
    final names = s.isAr ? ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'] : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final long = [...app.content.surahs]..sort((a, b) => s.spentWith(b.id) - s.spentWith(a.id));
    String minutes(int seconds) => t('${s.num((seconds / 60).ceil())} د', '${(seconds / 60).ceil()} min');
    final short = isShort(context);
    final iconSize = short
        ? 28.0
        : _roomy
        ? 44.0
        : 34.0;
    final barHeight = days.every((d) => s.ayahsOn(d) == 0)
        ? 0.0
        : short
        ? 28.0
        : _roomy
        ? 110.0
        : 74.0;
    Widget line(String pic, String text, String n) => Padding(
      padding: EdgeInsets.symmetric(
        vertical: short
            ? 1
            : _roomy
            ? 8
            : 4,
      ),
      child: Row(
        children: [
          Image.asset(img(pic), width: iconSize, height: iconSize),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: txt(17))),
          const SizedBox(width: 5),
          Text(n, style: disp(20)),
        ],
      ),
    );
    return [
      Text(t('آيات ${s.name} هذا الأسبوع', '${s.name}\'s ayahs this week'), style: disp(20)),
      const SizedBox(height: 8),
      SizedBox(
        height: 56 + barHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, d) in days.indexed)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(s.num(s.ayahsOn(d)), style: disp(15, w: FontWeight.w600)),
                    Container(
                      height: 6 + barHeight * s.ayahsOn(d) / most,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(color: s.ayahsOn(d) >= s.goal ? good : app.world.acc, borderRadius: BorderRadius.circular(9)),
                    ),
                    SizedBox(
                      height: 24,
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(names[i], style: disp(14, w: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const Divider(height: 18),
      line('n/ic-quran', t('أيام أتم فيها الورد', 'Days with the whole portion'), s.of(w.portions, 7)),
      line('n/ic-hadith', t('أيام الحديث', 'Days with a hadith'), s.of(w.hadiths, 7)),
      line('n/ic-adhkar', t('أيام الأذكار', 'Days with adhkar'), s.of(w.adhkar, 7)),
      line('r/rt-pray', t('الصلوات المسجلة', 'Prayers recorded'), s.of(w.prayers, 35)),
      line('n/badge-trophy', t('سور حفظها كلها', 'Surahs memorized'), s.num(s.memorizedCount(app.content))),
      line('r/tm-am', t('وقت التطبيق هذا الأسبوع', 'Time in the app this week'), minutes(days.fold(0, (a, d) => a + s.spentOn(d)))),
      if (s.spentWith(long.first.id) > 0)
        _note(
          t(
            'وقت الحفظ: ${[for (final x in long.take(3).where((x) => s.spentWith(x.id) > 0)) '${x.ar} ${minutes(s.spentWith(x.id))}'].join('، ')}',
            'Memorizing: ${[for (final x in long.take(3).where((x) => s.spentWith(x.id) > 0)) '${x.en} ${minutes(s.spentWith(x.id))}'].join(', ')}',
          ),
        ),
    ];
  }

  List<Widget> _portion(App app) {
    final s = app.store, t = app.t;
    return [
      Text(t('كم آية يحفظ ${s.name} في اليوم؟', 'How many ayahs a day for ${s.name}?'), textAlign: TextAlign.center, style: disp(_roomy ? 26 : 22)),
      SizedBox(height: _roomy ? 30 : 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _round(Icons.remove, t('أقل', 'Less'), s.goal > 1 ? () => s.goal-- : null),
          Expanded(
            child: SizedBox(
              height: _roomy ? 68 : 54,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  child: Text(
                    '${s.num(s.goal)} ${t(s.goal > 2 && s.goal < 11 ? 'آيات' : 'آية', 'ayahs')}',
                    textAlign: TextAlign.center,
                    style: disp(36, h: 1.2),
                  ),
                ),
              ),
            ),
          ),
          _round(Icons.add, t('أكثر', 'More'), s.goal < 30 ? () => s.goal++ : null),
        ],
      ),
    ];
  }

  List<Widget> _reciter(App app) => [
    for (final r in app.content.reciters)
      _row(
        context,
        on: r.key == app.reciter.key,
        text: app.t(r.ar, r.en),
        onTap: () {
          app.store.reciter = r.key;
          _hear(app, r);
        },
      ),
  ];

  List<Widget> _games(App app) {
    final s = app.store, t = app.t;
    return [
      Text(
        s.playOpen
            ? t('مفتوحة الآن', 'Open now')
            : s.closedByParent
            ? t('أغلقتها حتى نهاية اليوم', 'You closed them until the end of today')
            : t('تفتح بعد الحفظ والحديث والأذكار', 'They open after Quran, hadith and adhkar'),
        textAlign: TextAlign.center,
        style: disp(_roomy ? 25 : 21, h: 1.4),
      ),
      SizedBox(height: _roomy ? 28 : 16),
      BigButton(
        text: s.playOpen ? t('أغلقها اليوم', 'Lock them today') : t('افتحها اليوم', 'Open them today'),
        height: _roomy ? 86 : 68,
        picture: s.playOpen ? 'r/ui-lock' : 'r/ui-unlock',
        onTap: () => s.openToday(!s.playOpen),
      ),
    ];
  }

  List<Widget> _time(App app) {
    final s = app.store, t = app.t;
    return [
      Text(t('كم دقيقة للعب في اليوم؟', 'Minutes a day for play'), style: disp(19)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in [0, 15, 20, 30, 45, 60])
            _choice(app, m == 0 ? t('بلا حد', 'No limit') : t('${s.num(m)} دقيقة', '$m min'), s.limit == m, () => s.limit = m),
        ],
      ),
      const SizedBox(height: 8),
      Text(t('ما الذي يحسب؟', 'What counts?'), style: disp(19)),
      Wrap(
        spacing: 8,
        children: [
          for (final (k, ar, en) in const [('games', 'الألعاب', 'Games'), ('draw', 'الرسم', 'Drawing'), ('stories', 'القصص', 'Stories')])
            _choice(app, t(ar, en), s.counts(k), () => s.setCounts(k, !s.counts(k))),
        ],
      ),
      _note(t('القرآن والحديث والأذكار والعادات لا تحسب، وتبقى مفتوحة.', 'Quran, hadith, adhkar and habits do not count and stay open.')),
      if (s.usedToday >= 60) _note(t('استعمل اليوم ${s.num(s.usedToday ~/ 60)} دقيقة.', 'Used today: ${s.usedToday ~/ 60} min.')),
    ];
  }

  /// The goal of the weekly chart, and which habits are in it.
  List<Widget> _chart(App app) {
    final s = app.store, t = app.t;
    return [
      Text(t('كم دائرة في الأسبوع تكفي للمكافأة؟', 'How many circles a week bring the reward?'), style: disp(19)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final n in const [20, 30, 40, 50]) _choice(app, s.num(n), s.weekGoal == n, () => s.weekGoal = n),
        ],
      ),
      const Divider(height: 18),
      Text(t('العادات في الجدول', 'Habits in the chart'), style: disp(19)),
      for (final h in weekHabits) _row(context, on: !s.habitHidden(h.$1), text: t(h.$3, h.$4), onTap: () => s.hideHabit(h.$1, !s.habitHidden(h.$1))),
      _note(t('ما أنجزه الطفل يبقى محفوظا عند إخفاء العادة.', 'What the child has done stays saved when a habit is hidden.')),
    ];
  }

  List<Widget> _microphone(App app) {
    final s = app.store, t = app.t;
    return [
      _row(context, on: s.mic, text: t('نسمح بالميكروفون لفحص التلاوة', 'Allow the microphone to check recitation'), onTap: () => s.mic = !s.mic),
      _note(
        t(
          'يعمل فقط عند الضغط على «اسمع تلاوتي»، ولا نحفظ التسجيل ولا يصل إلينا.',
          'It works only after “Hear me recite” is pressed. We keep no recording and none reaches us.',
        ),
      ),
      _note(
        t(
          'إن لم يستطع الهاتف فهم الصوت وحده، ترسله خدمة الكلام فيه إلى Apple أو Google لتحويله إلى كلمات.',
          'If the phone cannot do this alone, its speech service sends the sound to Apple or Google to turn it into words.',
        ),
      ),
    ];
  }

  final _reward = TextEditingController();

  @override
  void dispose() {
    _name?.dispose();
    _reward.dispose();
    super.dispose();
  }

  List<Widget> _rewards(App app) {
    final s = app.store, t = app.t, list = s.rewards, waits = s.rewardWaits;
    void add() {
      final x = _reward.text.trim();
      if (x.isEmpty || list.contains(x)) return;
      s.rewards = [...list, x];
      _reward.clear();
      FocusManager.instance.primaryFocus?.unfocus();
    }

    return [
      Text(
        t('يختار ${s.name} واحدة كل أسبوع بعد أن ينجز خطوة من يومه', '${s.name} chooses one every week after a finished step'),
        textAlign: TextAlign.center,
        style: disp(18, w: FontWeight.w600),
      ),
      if (waits != null)
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFFFF1C9), borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              Expanded(child: Text(t('اختار: $waits', 'Chosen: $waits'), style: disp(18))),
              TextButton(
                onPressed: s.rewardGiven,
                child: Text(t('أعطيناها', 'Given'), style: disp(18, color: app.world.pri)),
              ),
            ],
          ),
        ),
      const SizedBox(height: 6),
      for (final r in list)
        SizedBox(
          height: isShort(context)
              ? 38
              : _roomy
              ? 68
              : 48,
          child: Row(
            children: [
              Image.asset(img(rewardPicture(app, r)), width: _roomy ? 50 : 32),
              const SizedBox(width: 10),
              Expanded(child: FitText(r, lines: 1, max: 19, min: 10, style: (z) => txt(z, h: 1.4))),
              if (list.length > 1)
                TextButton(
                  onPressed: () => s.rewards = [
                    for (final x in list)
                      if (x != r) x,
                  ],
                  child: Text(t('حذف', 'Remove'), style: disp(16, color: const Color(0xFFB3261E))),
                ),
            ],
          ),
        ),
      if (list.length < 6)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _reward,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => add(),
                style: disp(18),
                decoration: fieldLook(app, t('مكافأة جديدة', 'A new reward'), pad: 6),
              ),
            ),
            const SizedBox(width: 8),
            _round(Icons.add, t('أضف', 'Add'), add),
          ],
        ),
    ];
  }

  Future<void> _remind(App app, int? at) async {
    final s = app.store;
    if (at != null && s.reminder == null && !await reminders.allow()) {
      if (mounted) setState(() => _refused = true);
      return;
    }
    if (mounted) setState(() => _refused = false);
    s.reminder = at;
    await reminders.sync(s);
  }

  List<Widget> _reminder(App app) {
    final s = app.store, t = app.t, at = s.reminder;
    String clock(int m) {
      final h = m ~/ 60, x = '${h % 12 == 0 ? 12 : h % 12}:${(m % 60).toString().padLeft(2, '0')}';
      return '${s.num(x)} ${t(h < 12 ? 'صباحا' : 'مساء', h < 12 ? 'AM' : 'PM')}';
    }

    return [
      _row(context, on: at != null, text: t('تذكير يومي بالورد', 'A daily reminder'), onTap: () => _remind(app, at == null ? 17 * 60 : null)),
      if (at != null) SizedBox(height: _roomy ? 26 : 12),
      if (at != null)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _round(Icons.remove, t('أبكر', 'Earlier'), () => _remind(app, (at - 30) % 1440)),
            Expanded(
              child: SizedBox(
                height: _roomy ? 62 : 42,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: FittedBox(child: Text(clock(at), style: disp(26))),
                ),
              ),
            ),
            _round(Icons.add, t('أبعد', 'Later'), () => _remind(app, (at + 30) % 1440)),
          ],
        ),
      if (_refused)
        _note(
          t(
            'الهاتف لا يسمح بالإشعارات لهذا التطبيق. يمكن السماح بها من إعدادات الهاتف.',
            'This phone does not allow notifications for the app. You can allow them in its settings.',
          ),
        ),
      if (kIsWeb) _note(t('التذكير يعمل في التطبيق نفسه، لا في نسخة المتصفح.', 'Reminders work in the app, not in this browser copy.')),
    ];
  }

  List<Widget> _children(App app) {
    final s = app.store, t = app.t, ids = s.childIds;
    return [
      for (final id in ids)
        Padding(
          padding: EdgeInsets.symmetric(vertical: _roomy ? 10 : 5),
          child: Row(
            children: [
              CircleAvatar(radius: _roomy ? 38 : 28, backgroundColor: app.world.bg1, backgroundImage: AssetImage(img(s.headOf(id)))),
              const SizedBox(width: 12),
              Expanded(child: Text(s.nameOf(id), style: disp(21))),
              if (id == s.currentId)
                TextButton(
                  onPressed: () => Navigator.push(context, rise<void>(Builder(builder: (c) => SetupScreen(onDone: () => Navigator.pop(c))))),
                  child: Text(t('تعديل', 'Edit'), style: disp(18, color: app.world.pri)),
                )
              else
                TextButton(
                  onPressed: () {
                    if (_leaving != id) return setState(() => _leaving = id);
                    setState(() => _leaving = null);
                    s.removeChild(id);
                    artFiles.forget(id).catchError((_) {});
                  },
                  child: Text(_leaving == id ? t('نعم، احذف', 'Yes, delete') : t('حذف', 'Delete'), style: disp(18, color: const Color(0xFFB3261E))),
                ),
            ],
          ),
        ),
      if (_leaving != null)
        _note(
          t(
            'يحذف كل ما حفظه ${s.nameOf(_leaving!)} ورسوماته من هذا الهاتف، ولا يمكن التراجع.',
            'This removes all of ${s.nameOf(_leaving!)}\'s progress and drawings from this phone. It can\'t be undone.',
          ),
        ),
      if (_leaving == null) ...[const Divider(height: 16), AgePick(key: ValueKey(s.currentId), title: t('عمر ${s.name}', '${s.name}\'s age'))],
      _note(t('أضيفوا طفلا آخر من صورة الطفل في الصفحة الرئيسية.', 'Add another child from the picture on the home page.')),
    ];
  }

  List<Widget> _world(App app) => [
    for (final w in World.all) _row(context, on: app.world.key == w.key, text: app.t(w.ar, w.en), picture: w.icon, onTap: () => app.store.world = w.key),
  ];

  List<Widget> _sound(App app) {
    final s = app.store, t = app.t;
    return [
      _row(context, on: !s.muted, text: t('صوت المعلمة', 'Teacher\'s voice'), onTap: () => s.muted = !s.muted),
      _row(context, on: s.isAr, text: 'العربية', onTap: () => s.lang = 'ar'),
      _row(context, on: !s.isAr, text: 'English', onTap: () => s.lang = 'en'),
    ];
  }

  /// The new code is being written for the first time, after going without one.
  bool _wantsPin = false;

  List<Widget> _code(App app) {
    final t = app.t, pad = app.store.asksPin || _wantsPin;
    Widget way(String text, bool on, VoidCallback f) => Expanded(
      child: Press(
        label: text,
        onTap: f,
        child: Container(
          height: _roomy ? 62 : 50,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? sun : app.world.bg1, borderRadius: BorderRadius.circular(18)),
          child: FittedBox(
            child: Text(text, style: disp(19, w: FontWeight.w600)),
          ),
        ),
      ),
    );
    void turn(bool on) => setState(() {
      _wantsPin = on;
      _pin = _first = _pinSays = '';
      if (!on) app.store.pinOff();
    });
    return [
      Row(children: [way(t('برمز سري', 'With a PIN'), pad, () => pad ? null : turn(true)), way(t('بلا رمز', 'No PIN'), !pad, () => turn(false))]),
      const SizedBox(height: 10),
      if (!pad)
        _note(
          t(
            'لا يطلب التطبيق رمزا، فيستطيع الطفل الرجوع وفتح الإعدادات بنفسه.',
            'The app asks for no PIN, so the child can go back and open the settings alone.',
          ),
        ),
      if (pad) ..._codePad(app),
    ];
  }

  List<Widget> _codePad(App app) {
    final t = app.t;
    return [
      Text(
        _pinSays.isNotEmpty
            ? _pinSays
            : _first.isEmpty
            ? t('اكتبوا رمزا جديدا من أربعة أرقام', 'Enter a new code of four digits')
            : t('اكتبوه مرة ثانية', 'Enter it again'),
        textAlign: TextAlign.center,
        style: disp(20),
      ),
      const SizedBox(height: 12),
      PinPad(
        value: _pin,
        onChanged: (v) => setState(() {
          _pin = v;
          _pinSays = '';
          if (v.length < 4) return;
          if (_first.isEmpty) {
            _first = v;
          } else if (_first == v) {
            app.store.pin = v;
            _pinSays = _wantsPin ? t('حفظنا الرمز', 'The code is saved') : t('تغير الرمز', 'The code was changed');
            _wantsPin = false;
            _first = '';
          } else {
            _pinSays = t('الرمزان مختلفان، جربوا من جديد', 'They differ, try again');
            _first = '';
          }
          _pin = '';
        }),
      ),
    ];
  }

  List<Widget> _plans(App app) {
    final s = app.store, t = app.t;
    return [
      Text(t('أسبوع مجاني أولا، ثم اختاروا ما يناسبكم', 'One free week first, then choose what suits you'), textAlign: TextAlign.center, style: disp(20)),
      const SizedBox(height: 10),
      for (final (n, ar, unit, en) in const [
        (5, 'كل شهر', 'دنانير', 'a month'),
        (25, 'كل سنة', 'دينارا', 'a year'),
        (50, 'مدى الحياة، دفعة واحدة', 'دينارا', 'for life, paid once'),
      ])
        Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(color: n == 25 ? app.world.acc : app.world.bg1, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              Text(t('${s.num(n)} $unit', '$n JD'), style: disp(26)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  t(ar, en),
                  textAlign: TextAlign.end,
                  style: disp(18, w: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      _note(
        t(
          'السور القصيرة مجانية دائما. الدفع غير مفعل في هذه النسخة، وكل شيء مفتوح.',
          'Short surahs are always free. Payment is not active in this version, and everything is open.',
        ),
      ),
    ];
  }

  List<Widget> _privacy(App app) {
    final t = app.t, low = MediaQuery.sizeOf(context).height < 700;
    return [
      for (final (pic, ar, en) in const [
        ('r/ui-lock', 'اسم الطفل وتقدمه ورسوماته محفوظة على هذا الهاتف فقط.', 'The child\'s name, progress and drawings stay on this phone only.'),
        ('r/ui-check', 'لا حسابات ولا إعلانات ولا تتبع.', 'No accounts, no ads and no tracking.'),
        (
          'r/ui-headphones',
          'يستعمل ربيع الإنترنت لتنزيل تلاوة القارئ فقط، ولا يرسل معها شيئا عن الطفل.',
          'Rabee uses the internet only to download the reciter\'s voice, and sends nothing about the child.',
        ),
        (
          'n/ic-draw',
          'تحفظ الرسمة في صور الهاتف عندما يضغط طفلكم زر الحفظ فقط، ولا يرى التطبيق صوركم.',
          'A drawing goes to the phone\'s photos only when your child presses the save button, and the app cannot see your photos.',
        ),
        ('r/ui-flag', 'التذكير يصنعه الهاتف نفسه إذا اخترتموه.', 'The reminder is made by the phone itself, if you choose it.'),
      ])
        Padding(
          padding: EdgeInsets.symmetric(vertical: low ? 3 : 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(img(pic), width: low ? 28 : 38, height: low ? 28 : 38),
              const SizedBox(width: 12),
              Expanded(child: Text(t(ar, en), style: txt(low ? 14 : 17))),
            ],
          ),
        ),
      const SizedBox(height: 6),
      BigButton(
        text: t('اقرأ السياسة كاملة', 'Read the full policy'),
        height: 54,
        onTap: () => launchUrl(
          Uri.https(_policy.split('/').first, _policy.split('/').last, null).replace(fragment: app.store.isAr ? null : 'en'),
          mode: LaunchMode.externalApplication,
        ),
      ),
    ];
  }

  Future<void> _hear(App app, Reciter r) async {
    try {
      await app.sound.reciteAyah(r, 112, 1);
    } on AudioUnavailable {
      // offline: the choice is saved, only the sample is not heard
    }
  }

  Widget _round(IconData i, String label, VoidCallback? f) =>
      IconButton.filled(onPressed: f, tooltip: label, iconSize: _roomy ? 38 : 30, padding: EdgeInsets.all(_roomy ? 18 : 12), icon: Icon(i));

  Widget _row(BuildContext context, {String? picture, required bool on, required String text, required VoidCallback onTap}) => Press(
    label: text,
    onTap: onTap,
    child: Container(
      margin: EdgeInsets.symmetric(vertical: _roomy ? 5 : 2),
      padding: EdgeInsets.symmetric(vertical: _roomy ? 13 : 5, horizontal: _roomy ? 12 : 8),
      decoration: BoxDecoration(color: on ? const Color(0xffdaf6eb) : Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          if (picture != null) ...[Image.asset(img(picture), width: _roomy ? 56 : 42, height: _roomy ? 56 : 42), const SizedBox(width: 10)],
          Expanded(
            child: Text(text, style: txt(_roomy ? 21 : 18, w: on ? FontWeight.w600 : FontWeight.w400)),
          ),
          on
              ? Image.asset(img('r/ui-check'), width: _roomy ? 42 : 34, height: _roomy ? 42 : 34)
              : Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: App.of(context).world.line, width: 4),
                  ),
                ),
        ],
      ),
    ),
  );
}

// Measure the controls first. The illustration yields its space to a long
// family list, the keyboard, or larger type without shrinking any controls.
enum _Part { art, controls }

class _SettingsLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final controls = layoutChild(_Part.controls, BoxConstraints(maxHeight: size.height, minWidth: size.width, maxWidth: size.width));
    final spare = size.height - controls.height;
    final art = spare < 64 ? 0.0 : spare.clamp(0.0, size.shortestSide * .60);
    final top = (spare - art) * .46;
    layoutChild(_Part.art, BoxConstraints.tight(Size(size.width, art)));
    positionChild(_Part.art, Offset(0, top));
    positionChild(_Part.controls, Offset(0, top + art));
  }

  @override
  bool shouldRelayout(_SettingsLayout oldDelegate) => false;
}
