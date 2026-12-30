import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sound.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';

/// Pictures to choose from for a thing of the child's own (the web app's list).
const ownPictures = [
  'sk:star',
  'sk:moon',
  'sk:heart',
  'sk:flower',
  'sk:sun',
  'sk:butterfly',
  'p:rt-pray',
  'p:rt-wudu',
  'p:hb-quran',
  'p:rt-adhkar', //
  'p:rt-charity',
  'p:rt-wake',
  'p:hb-bed',
  'p:hb-teeth',
  'p:hb-bath',
  'p:hb-clothes',
  'p:hb-breakfast',
  'p:rt-lunch',
  'p:rt-snack',
  'p:rt-dinner',
  'p:hb-water',
  'p:hb-toys',
  'p:rt-room',
  'p:rt-nap',
  'p:hb-sleep',
  'p:hb-bag',
  'p:rt-school',
  'p:hb-homework',
  'p:hb-story',
  'p:rt-draw',
  'p:hb-help',
  'p:rt-kind',
  'p:rt-family',
  'p:rt-play',
  'p:hb-ball',
  'p:rt-walk',
  'p:rt-gym',
  'p:rt-swim',
  'p:hb-plant',
  'p:rt-garden',
  'p:rt-cook', 'p:rt-sew', 'p:rt-screen', 'p:ed-gift', 'p:ed-visit',
];

/// The picture of an own thing: one of the app's pictures, or an emoji from the web app.
class OwnPic extends StatelessWidget {
  const OwnPic(this.e, {super.key});
  final String e;
  @override
  Widget build(BuildContext context) {
    final name = RegExp(r'^(p|sk):([a-z0-9-]+)$').firstMatch(e);
    if (name == null) return FittedBox(child: Text(e, style: const TextStyle(fontSize: 60)));
    return Image.asset(img('r/${name[1] == 'sk' ? 'sk-' : ''}${name[2]}'), errorBuilder: (_, _, _) => Image.asset(img('r/ui-star')));
  }
}

InputDecoration fieldLook(App app, String hint, {double pad = 10}) {
  OutlineInputBorder edge(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: BorderSide(color: c, width: 3),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: disp(20, color: const Color(0xFF7D93A5), w: FontWeight.w600),
    counterText: '',
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: pad),
    enabledBorder: edge(app.world.line),
    focusedBorder: edge(app.world.pri),
  );
}

/// A tile with a picture and a name under it.
class NameTile extends StatelessWidget {
  const NameTile({super.key, required this.child, required this.text, required this.onTap, this.on = false, this.max = 18});
  final Widget child;
  final String text;
  final VoidCallback onTap;
  final bool on;
  final double max;
  @override
  Widget build(BuildContext context) => Press(
    label: text,
    fx: Fx.pop,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
      decoration: BoxDecoration(
        color: on ? const Color(0xFFD9F8EC) : paper,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: on ? good : goldLine, width: 2.5),
        boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Expanded(child: Center(child: child)),
          if (text.isNotEmpty)
            SizedBox(
              height: isShort(context) ? 36 : 46,
              child: FitText(
                text,
                lines: 2,
                max: max,
                min: 9,
                style: (z) => disp(z, w: FontWeight.w600, h: 1.15),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The page of all these small screens.
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child, this.action, this.onBack, this.end});
  final String title;
  final Widget child;
  final Widget? action, end;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => Scaffold(
    // the keyboard covers the lower part only while a name is written
    resizeToAvoidBottomInset: false,
    body: Sky(
      place: 'sc-sky',
      child: SafeArea(
        child: Column560(
          max: 700,
          child: Column(
            children: [
              TopBar(title: title, onBack: onBack, end: end),
              Expanded(child: child),
              if (action != null) Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, isShort(context) ? 8 : 16), child: action),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A name and a picture for a new thing. Gives back both, or nothing.
class OwnForm extends StatefulWidget {
  const OwnForm({super.key, required this.title, required this.hint});
  final String title, hint;
  @override
  State<OwnForm> createState() => _OwnFormState();
}

class _OwnFormState extends State<OwnForm> {
  final _name = TextEditingController();
  String _pic = ownPictures.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), ready = _name.text.trim().isNotEmpty;
    return _Page(
      title: widget.title,
      action: BigButton(
        text: t('أضف', 'Add'),
        picture: 'r/ui-check',
        height: short ? 58 : 76,
        onTap: ready ? () => Navigator.pop(context, (_name.text.trim(), _pic)) : null,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
            child: Row(
              children: [
                Container(
                  width: short ? 64 : 84,
                  height: short ? 64 : 84,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1C9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: app.world.acc, width: 4),
                  ),
                  child: OwnPic(_pic),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _name,
                    maxLength: 30,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    style: disp(short ? 20 : 24),
                    decoration: fieldLook(app, widget.hint, pad: short ? 8 : 14),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: short ? 28 : 36,
            child: FitText(t('اختر صورة', 'Choose a picture'), lines: 1, max: 22, style: (z) => white(z, h: 1.3)),
          ),
          Expanded(
            child: Pages(
              count: ownPictures.length,
              tile: short ? const Size(64, 64) : const Size(82, 82),
              gap: 6,
              slim: true,
              maxCols: 6,
              item: (_, i) => Press(
                label: t('صورة ${i + 1}', 'Picture ${i + 1}'),
                onTap: () => setState(() => _pic = ownPictures[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _pic == ownPictures[i] ? const Color(0xFFFFF1C9) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _pic == ownPictures[i] ? app.world.acc : Colors.white, width: 4),
                  ),
                  child: OwnPic(ownPictures[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Goals that are ready to choose (the web app's list).
const readyGoals = [
  ('p:hb-quran', 'أقرأ سورة البقرة كاملة', 'Read all of Surat al-Baqarah'),
  ('p:pr-0', 'أصلي الفجر في وقته', 'Pray Fajr on time'),
  ('p:rt-adhkar', 'أقول أذكار الصباح والمساء', 'Say morning and evening adhkar'),
  ('p:rt-pray', 'أحفظ سورة جديدة', 'Memorize a new surah'),
  ('p:rt-kind', 'أتكلم بلطف ولا أصرخ', 'Speak gently'),
  ('p:hb-story', 'أقرأ كل يوم قصة', 'Read a story every day'),
  ('p:rt-room', 'أرتب غرفتي كل يوم', 'Tidy my room every day'),
  ('p:hb-water', 'أشرب الماء بدل العصير', 'Drink water'),
];

/// One thing to keep doing: a board of days with a gift at its end. A day that was missed is only an empty dot.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});
  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  int _at = 0;
  bool _new = false, _open = false;
  (String, String)? _chosen;

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, goals = s.goals;
    if (_chosen != null) return _days(app);
    if (goals.isEmpty || _new) return _choose(app, goals.isNotEmpty);
    final g = goals[_at.clamp(0, goals.length - 1)];
    return _open ? _won(app, g) : _board(app, goals, g);
  }

  Widget _choose(App app, bool back) {
    final t = app.t, s = app.store;
    return _Page(
      title: t(s.bg('ما هدفك؟', 'ما هدفك؟'), 'What is your goal?'),
      onBack: back ? () => setState(() => _new = false) : null,
      child: Pages(
        count: readyGoals.length + 1,
        maxCols: 3,
        tile: isShort(context) ? const Size(92, 116) : const Size(110, 140),
        item: (_, i) => i == readyGoals.length
            ? NameTile(
                text: t(s.bg('أكتب هدفي', 'أكتب هدفي'), 'Write my own'),
                onTap: () async {
                  final x = await Navigator.push(
                    context,
                    rise<(String, String)>(OwnForm(title: t('هدفي', 'My goal'), hint: t('ما الهدف؟', 'What is the goal?'))),
                  );
                  if (x != null && mounted) setState(() => _chosen = x);
                },
                child: Image.asset(img('r/ui-plus')),
              )
            : NameTile(
                text: t(readyGoals[i].$2, readyGoals[i].$3),
                onTap: () => setState(() => _chosen = (t(readyGoals[i].$2, readyGoals[i].$3), readyGoals[i].$1)),
                child: OwnPic(readyGoals[i].$1),
              ),
      ),
    );
  }

  Widget _days(App app) {
    final t = app.t;
    final (name, pic) = _chosen!;
    return _Page(
      title: t('كم يوما؟', 'How many days?'),
      onBack: () => setState(() => _chosen = null),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Floaty(child: OwnPic(pic)),
            ),
          ),
          SizedBox(height: 44, child: FitText(name, lines: 1, max: 26, min: 12, style: (z) => white(z, h: 1.3))),
          Expanded(
            flex: 5,
            child: Pages(
              count: 4,
              maxCols: 2,
              tile: const Size(120, 110),
              item: (_, i) {
                final d = const [7, 14, 21, 30][i];
                return NameTile(
                  text: t(d > 10 ? 'يوما' : 'أيام', 'days'),
                  max: 24,
                  onTap: () {
                    app.store.addGoal(name, pic, d);
                    app.teacher.praise();
                    setState(() {
                      _at = app.store.goals.length - 1;
                      _chosen = null;
                      _new = false;
                    });
                  },
                  child: FittedBox(
                    child: Text(app.store.num(d), style: disp(90, color: Color(const [0xFF11BAB1, 0xFFFF902D, 0xFF8B5BD6, 0xFFF0524F][i]), h: 1.1)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _mark(App app, Goal g, int day) async {
    final on = !g.did(day), whole = app.store.markGoal(g, day);
    if (!on) return;
    app.sound.fx(Fx.ok);
    app.teacher.praise();
    if (!whole) return;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _open = true);
  }

  Future<void> _prize(App app, Goal g) async {
    if (!await askParents(context) || !mounted) return;
    final x = await Navigator.push(context, rise<String>(PrizeScreen(now: g.prize ?? '')));
    if (x != null) app.store.setPrize(g, x);
  }

  Widget _board(App app, List<Goal> goals, Goal g) {
    final t = app.t, s = app.store, short = isShort(context), today = g.at < g.days && g.did(g.at);
    return _Page(
      title: g.name,
      end: goals.length < AppStore.maxGoals
          ? RoundPic(picture: 'r/ui-plus', size: short ? 48 : 56, label: t('هدف جديد', 'A new goal'), onTap: () => setState(() => _new = true))
          : null,
      action: g.complete
          ? Pulse(
              child: BigButton(
                text: t('افتح الهدية', 'Open the gift'),
                picture: 'r/ui-gift',
                height: short ? 60 : 80,
                onTap: () => setState(() => _open = true),
              ),
            )
          : g.ended
          ? BigButton(text: t('نبدأ من جديد', 'Start again'), picture: 'r/ui-repeat', height: short ? 60 : 80, onTap: () => s.endGoal(g, again: true))
          : Pulse(
              on: !today,
              child: BigButton(
                text: today ? t('أنجزته اليوم', 'Done today') : t('أنجزته اليوم', 'I did it today'),
                picture: today ? 'r/ui-check' : 'r/ui-star',

                height: short ? 60 : 80,
                onTap: today ? app.teacher.praise : () => _mark(app, g, g.at),
              ),
            ),
      child: Column(
        children: [
          if (goals.length > 1)
            SizedBox(
              height: short ? 52 : 66,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, x) in goals.indexed)
                    Press(
                      label: x.name,
                      onTap: () => setState(() => _at = i),
                      child: Container(
                        width: short ? 48 : 60,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: x.id == g.id ? sun : paper,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Center(child: OwnPic(x.picture)),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Panel(
                color: paper,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          Expanded(child: Floaty(amount: 3, child: OwnPic(g.picture))),
                          SizedBox(height: 26, child: FitText(s.of(g.done, g.days), lines: 1, max: 21, style: (z) => disp(z, h: 1.2))),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(value: g.done / g.days, minHeight: 7, color: good, backgroundColor: goldLine.withValues(alpha: .5)),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 20, indent: 6, endIndent: 6, color: goldLine),
                    Expanded(
                      flex: 2,
                      child: Press(
                        label: g.prize == null
                            ? t('الجائزة: يختارها الوالدان', 'The prize: parents choose it')
                            : t('الجائزة: ${g.prize}', 'The prize: ${g.prize}'),
                        onTap: () => _prize(app, g),
                        child: Column(
                          children: [
                            Expanded(
                              child: Pulse(on: g.prize != null, child: Image.asset(img('r/ui-gift'))),
                            ),
                            SizedBox(
                              height: 30,
                              child: FitText(
                                g.prize ?? t('يختارها الوالدان', 'Parents choose it'),
                                lines: 1,
                                max: 20,
                                min: 9,
                                style: (z) => disp(z, w: FontWeight.w600, h: 1.2),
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
          if (g.ended && !g.complete)
            SizedBox(
              height: 34,
              child: FitText(
                t('أحسنت، أنجزت ${s.num(g.done)} من ${s.num(g.days)}', 'Well done, ${s.num(g.done)} of ${s.num(g.days)}'),
                lines: 1,
                max: 22,
                style: (z) => white(z, h: 1.3),
              ),
            ),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Panel(
                color: indigo.withValues(alpha: .86),
                edge: goldLine,
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (_, c) {
                    // the largest circles that show all days at once
                    var best = 0.0, cols = 7;
                    for (var k = 3; k <= 10; k++) {
                      final z = min(c.maxWidth / k, c.maxHeight / (g.days / k).ceil());
                      if (z > best + .5) (best, cols) = (z, k);
                    }
                    final z = min(best, 92.0).floorToDouble();
                    return Center(
                      child: SizedBox(
                        width: z * cols,
                        child: Wrap(
                          children: [for (var i = 0; i < g.days; i++) SizedBox(width: z, height: z, child: _day(app, g, i, z))],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _day(App app, Goal g, int i, double z) {
    final on = g.did(i), now = i == g.at, past = i < g.at;
    return Press(
      label: app.t('اليوم ${i + 1}', 'Day ${i + 1}'),
      onTap: i > g.at ? null : () => _mark(app, g, i),
      child: Pulse(
        on: now && !on,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          margin: EdgeInsets.all(z * .06),
          padding: EdgeInsets.all(z * .08),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on
                ? const Color(0xFFFFF1C9)
                : now
                ? sun
                : past
                ? const Color(0xff817da8)
                : const Color(0xfff0ecff),
            border: Border.all(
              color: on
                  ? star
                  : now
                  ? Colors.white
                  : const Color(0xffbbb5db),
              width: now || on ? 4 : 2,
            ),
          ),
          child: on
              ? Image.asset(img('r/ui-star'))
              : past
              ? null
              : FittedBox(
                  child: Text(app.store.num(i + 1), style: disp(24, color: now ? ink : mute, h: 1.2)),
                ),
        ),
      ),
    );
  }

  Widget _won(App app, Goal g) {
    final t = app.t, s = app.store;
    return Scaffold(
      body: Sky(
        place: 'sc-sky',
        child: SafeArea(
          child: Column560(
            child: WinView(
              title: t('حققت هدفك يا ${s.name}', 'You kept your goal'),
              sub: g.prize == null ? t('هديتك عند والديك', 'Your parents have a gift for you') : t('هديتك: ${g.prize}', 'Your gift: ${g.prize}'),
              picture: 'r/ui-gift',
              lines: ['ما شاء الله', s.bg('أنت بطل', 'أنت بطلة')],
              button: t('الحمد لله', 'Alhamdulillah'),
              buttonPicture: 'r/ui-check',
              onTap: () {
                s.endGoal(g);
                setState(() {
                  _open = false;
                  _at = 0;
                });
                if (s.goals.isEmpty) Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
    );
  }
}

String rewardPicture(App app, String r) => switch (r) {
  'نزهة مع الوالدين' || 'A trip with my parents' => 'r/ed-visit',
  'لعبة من اختيارك' || 'A game of your choice' => 'r/rt-play',
  'قصة قبل النوم' || 'A bedtime story' => 'r/hb-story',
  _ => 'r/ui-gift',
};

/// The parents write the prize of a goal, or take one of their rewards.
class PrizeScreen extends StatefulWidget {
  const PrizeScreen({super.key, this.now = ''});
  final String now;
  @override
  State<PrizeScreen> createState() => _PrizeScreenState();
}

class _PrizeScreenState extends State<PrizeScreen> {
  late final _name = TextEditingController(text: widget.now);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), list = app.store.rewards;
    return _Page(
      title: t('جائزة الهدف', 'The prize for the goal'),
      action: BigButton(
        text: t('تم', 'Done'),
        picture: 'r/ui-check',
        height: short ? 58 : 76,
        onTap: _name.text.trim().isEmpty ? null : () => Navigator.pop(context, _name.text.trim()),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: TextField(
              controller: _name,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              onChanged: (_) => setState(() {}),
              style: disp(short ? 20 : 24),
              decoration: fieldLook(app, t('اكتبوا الجائزة', 'Write the prize'), pad: short ? 8 : 14),
            ),
          ),
          Expanded(
            child: Pages(
              count: list.length,
              maxCols: 3,
              tall: 1.35,
              tile: short ? const Size(92, 110) : const Size(104, 130),
              item: (_, i) => NameTile(
                text: list[i],
                on: _name.text == list[i],
                onTap: () => setState(() => _name.text = list[i]),
                child: Image.asset(img(rewardPicture(app, list[i]))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Once a week, after a step of the day is done, the child chooses one of the parents' rewards.
class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, mine = s.reward, list = s.rewards;
    if (mine != null) {
      return Scaffold(
        body: Sky(
          place: 'sc-sky',
          child: SafeArea(
            child: Column560(
              child: WinView(
                title: t('مكافأتك هذا الأسبوع', 'Your reward this week'),
                sub: mine,
                picture: rewardPicture(app, mine),
                button: t('الحمد لله', 'Alhamdulillah'),
                buttonPicture: 'r/ui-check',
                onTap: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      );
    }
    return _Page(
      title: t(s.bg('اختر مكافأتك', 'اختاري مكافأتك'), 'Choose your reward'),
      child: Pages(
        count: list.length,
        maxCols: 2,
        tall: 1.25,
        tile: isShort(context) ? const Size(120, 130) : const Size(140, 160),
        item: (_, i) => Pulse(
          child: NameTile(text: list[i], max: 24, onTap: () => s.chooseReward(list[i]), child: Image.asset(img(rewardPicture(app, list[i])))),
        ),
      ),
    );
  }
}
