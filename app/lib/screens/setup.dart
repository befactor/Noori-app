import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../widgets/age.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';

/// First run: the parent gives the name, the age and a code, then the child picks a character and a world.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.onDone, this.step = 0});
  final VoidCallback onDone;
  final int step;
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late int _step = widget.step;
  late final TextEditingController _name;
  String _pin = '', _first = '';
  bool _again = false, _differs = false, _ageOk = true;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: App.read(context).store.name)..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next() {
    final app = App.read(context);
    FocusScope.of(context).unfocus();
    setState(() => _step++);
    if (_step == 1 && app.store.pin != null) setState(() => _step++);
    if (_step == 2) app.teacher.say(['السلام عليكم', 'أهلا']);
    if (_step > 3) widget.onDone();
  }

  void _setPin(String v) {
    setState(() {
      _pin = v;
      _differs = false;
    });
    if (v.length < 4) return;
    if (!_again) {
      setState(() {
        _first = v;
        _pin = '';
        _again = true;
      });
    } else if (v == _first) {
      App.read(context).store.pin = v;
      _next();
    } else {
      setState(() {
        _pin = _first = '';
        _again = false;
        _differs = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 9,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: i < _step
                                  ? good
                                  : i == _step
                                  ? sun
                                  : Colors.white.withValues(alpha: .54),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: switch (_step) {
                        0 => _about(app),
                        1 => _code(app),
                        2 => _character(app),
                        _ => _world(app),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page({required String title, String? sub, required String icon, required List<Widget> children, Widget? action}) => Column(
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            // fills the screen; it can only scroll while the keyboard covers half of it
            child: SizedBox(
              height: box.maxHeight < 330 ? 420 : box.maxHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: isShort(context) ? 64 : 86,
                      child: Panel(
                        radius: 22,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        child: Row(
                          children: [
                            Image.asset(img(icon), width: 52, height: 52),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(flex: 3, child: FitText(title, lines: 1, max: 28, style: (z) => disp(z, h: 1.2))),
                                  if (sub != null)
                                    Expanded(
                                      flex: 3,
                                      child: FitText(
                                        sub,
                                        lines: 2,
                                        max: 17,
                                        min: 9,
                                        style: (z) => disp(z, color: mute, w: FontWeight.w600, h: 1.2),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      if (action != null) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), child: action),
    ],
  );

  Widget _about(App app) {
    final t = app.t, s = app.store;
    return _page(
      title: t('من سيتعلم معنا؟', 'Who will learn with us?'),
      sub: t('يملؤها أحد الوالدين', 'A parent fills this in'),
      icon: 'n/ic-parents',
      children: [
        TextField(
          controller: _name,
          textInputAction: TextInputAction.done,
          maxLength: 16,
          textAlign: TextAlign.center,
          style: disp(26),
          decoration: InputDecoration(
            hintText: t('اسم الطفل', 'Child\'s name'),
            hintStyle: disp(24, color: mute, w: FontWeight.w600),
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.all(isShort(context) ? 6 : 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: app.world.line, width: 3),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: app.world.pri, width: 3),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              for (final g in [false, true])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _Pick(
                      on: s.girl == g,
                      label: g ? t('بنت', 'Girl') : t('ولد', 'Boy'),
                      onTap: () => s.setChild(girl: g, look: 1),
                      child: Image.asset(img(g ? 'r/ch-g1' : 'r/ch-b1')),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AgePick(onReady: (x) => setState(() => _ageOk = x)),
      ],
      action: BigButton(
        text: t('التالي', 'Next'),
        picture: 'r/ui-play',
        height: isShort(context) ? 58 : 78,
        onTap: _name.text.trim().isEmpty || !_ageOk
            ? null
            : () {
                s.setChild(name: _name.text);
                _next();
              },
      ),
    );
  }

  Widget _code(App app) {
    final t = app.t;
    return _page(
      title: _again ? t('أعيدوا كتابة الرمز', 'Repeat the code') : t('ضعوا رمزا للوالدين', 'Set a parents\' code'),
      sub: _differs
          ? t('الرمزان مختلفان، ابدؤوا من جديد', 'The codes differ, start again')
          : t(
              'يطلبه التطبيق حتى لا يترك الطفل درسه أو يغير الإعدادات. ويمكنكم الاستغناء عنه.',
              'It keeps the child in the lesson and out of the settings. You can go without it.',
            ),
      icon: 'r/ui-lock',
      children: [
        Expanded(
          child: Center(
            child: Panel(
              child: PinPad(value: _pin, onChanged: _setPin),
            ),
          ),
        ),
      ],
      // the parents can go without one, and change their mind in the settings
      action: BigButton(
        text: t('المتابعة بلا رمز', 'Go on without a PIN'),
        height: isShort(context) ? 48 : 58,
        color: paper,
        textColor: ink,
        onTap: () {
          app.store.pinOff();
          _next();
        },
      ),
    );
  }

  Widget _character(App app) {
    final s = app.store, t = app.t;
    return Column(
      children: [
        const SizedBox(height: 10),
        Text(t('${s.bg('اختر', 'اختاري')} شخصيتك يا ${s.name}', 'Pick your character, ${s.name}'), textAlign: TextAlign.center, style: white(28)),
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) => Center(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: RadialGradient(colors: [Color(0xffffefbc), Color(0x00ffefbc)], radius: .62)),
                  ),
                  const Twinkles(count: 10),
                  Center(
                    child: _BigLook(key: ValueKey(s.look), look: s.look, height: c.maxHeight * .92),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              for (var i = 1; i <= 4; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _Pick(
                      on: s.lookNo == i,
                      semantic: s.num(i),
                      onTap: () => s.setChild(look: i),
                      child: Image.asset(img('r/ch-${s.girl ? 'g' : 'b'}$i-h'), height: 66),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: BigButton(text: t('هذا أنا', 'This is me'), picture: 'r/ui-check', onTap: _next),
        ),
      ],
    );
  }

  Widget _world(App app) {
    final s = app.store, t = app.t;
    return _page(
      title: t(s.bg('اختر عالمك', 'اختاري عالمك'), 'Choose your world'),
      icon: 'r/ui-spark',
      children: [
        for (final row in [World.all.sublist(0, 1), World.all.sublist(1, 3), World.all.sublist(3)])
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final w in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _Pick(
                        on: World.of(s.world).key == w.key,
                        color: Color.lerp(w.bg1, Colors.white, .2)!,
                        label: t(w.ar, w.en),
                        onTap: () => s.world = w.key,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                img(
                                  'r/${switch (w.key) {
                                    'space' => 'sc-space',
                                    'football' => 'br-pitch',
                                    'garden' => 'sc-farm',
                                    'beads' => 'sc-sea',
                                    _ => 'sc-mosque',
                                  }}',
                                ),
                                fit: BoxFit.cover,
                              ),
                              Center(child: FractionallySizedBox(heightFactor: .86, child: Image.asset(img(w.icon)))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
      action: BigButton(
        text: t('هيا نبدأ', 'Let\'s begin'),
        picture: 'r/ui-play',
        onTap: () {
          s.world ??= 'noor';
          _next();
        },
      ),
    );
  }
}

class _BigLook extends StatelessWidget {
  const _BigLook({super.key, required this.look, required this.height});
  final String look;
  final double height;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .7, end: 1),
    duration: const Duration(milliseconds: 600),
    curve: Curves.elasticOut,
    builder: (_, v, c) => Transform.scale(scale: v, alignment: Alignment.bottomCenter, child: c),
    child: Hero3(look: look, height: height),
  );
}

class _Pick extends StatelessWidget {
  const _Pick({required this.on, required this.child, required this.onTap, this.label, this.semantic, this.color = paper});
  final bool on;
  final Widget child;
  final VoidCallback onTap;
  final String? label, semantic;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final w = App.of(context).world;
    return Press(
      onTap: onTap,
      label: label ?? semantic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: on ? const Color(0xfffff0b7) : color,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: on ? w.pri : goldLine, width: 3),
          boxShadow: [BoxShadow(color: on ? w.pri : wood, offset: const Offset(0, 3))],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: label == null ? MainAxisSize.min : MainAxisSize.max,
              children: [
                label == null ? child : Expanded(child: child),
                if (label != null) SizedBox(height: 30, child: FitText(label!, lines: 1, max: 20, min: 11, style: (z) => disp(z, h: 1.3))),
              ],
            ),
            if (on) PositionedDirectional(top: 2, end: 2, child: Image.asset(img('r/ui-check'), width: 24, height: 24)),
          ],
        ),
      ),
    );
  }
}
