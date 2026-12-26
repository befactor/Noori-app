import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

/// Settings behind the parents' code.
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key, this.tab = 0});
  final int tab;
  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  late int _tab = widget.tab;

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    final tabs = [
      ('n/ic-quran', t('الورد', 'Portion')),
      ('r/ui-headphones', t('القارئ', 'Reciter')),
      ('n/ic-games', t('الألعاب', 'Games')),
      ('r/ui-spark', t('العالم', 'World')),
      ('r/ui-ear', t('الصوت', 'Sound')),
    ];
    // one subject at a time, so nothing needs scrolling
    final boxes = [
      _box(t('ورد ${s.name} اليوم', '${s.name}\'s daily portion'), 'n/ic-quran', [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _round(Icons.remove, t('أقل', 'Less'), s.goal > 1 ? () => s.goal-- : null),
            SizedBox(
              width: 150,
              child: Text('${s.num(s.goal)} ${t('آيات', 'ayahs')}', textAlign: TextAlign.center, style: disp(26)),
            ),
            _round(Icons.add, t('أكثر', 'More'), s.goal < 30 ? () => s.goal++ : null),
          ],
        ),
      ]),
      _box(t('القارئ', 'Reciter'), 'r/ui-headphones', [
        for (final r in app.content.reciters)
          _row(
            context,
            on: r.key == app.reciter.key,
            text: t(r.ar, r.en),
            onTap: () {
              s.reciter = r.key;
              _hear(app, r);
            },
          ),
      ]),
      _box(t('الألعاب اليوم', 'Games today'), 'n/ic-games', [
        Text(s.playOpen ? t('مفتوحة الآن', 'Open now') : t('تفتح بعد خطوات اليوم الثلاث', 'They open after today\'s three steps'), style: txt(16, color: mute)),
        const SizedBox(height: 8),
        BigButton(
          text: s.playOpen ? t('أغلقها اليوم', 'Lock them today') : t('افتحها اليوم', 'Open them today'),
          height: 60,
          picture: s.playOpen ? 'r/ui-lock' : 'r/ui-unlock',
          onTap: () => s.openToday(!s.playOpen),
        ),
      ]),
      _box(t('عالم الطفل', 'The child\'s world'), 'r/ui-spark', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final w in World.all)
              ChoiceChip(
                label: Text(t(w.ar, w.en), style: disp(17, w: FontWeight.w600)),
                selected: app.world.key == w.key,
                selectedColor: app.world.acc,
                backgroundColor: app.world.bg1,
                side: BorderSide.none,
                onSelected: (_) => s.world = w.key,
              ),
          ],
        ),
      ]),
      _box(t('الصوت واللغة', 'Sound and language'), 'r/ui-ear', [
        _row(context, on: !s.muted, text: t('صوت المعلمة', 'Teacher\'s voice'), onTap: () => s.muted = !s.muted),
        _row(context, on: s.isAr, text: 'العربية', onTap: () => s.lang = 'ar'),
        _row(context, on: !s.isAr, text: 'English', onTap: () => s.lang = 'en'),
      ]),
    ];
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                TopBar(title: t('للوالدين', 'For parents'), onBack: () => Navigator.pop(context)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      for (final (i, x) in tabs.indexed)
                        Expanded(
                          child: Press(
                            label: x.$2,
                            onTap: () => setState(() => _tab = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                              decoration: BoxDecoration(
                                color: i == _tab ? app.world.acc : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: Column(
                                children: [
                                  Image.asset(img(x.$1), width: 40, height: 40),
                                  SizedBox(
                                    height: 24,
                                    child: FitText(x.$2, lines: 1, max: 16, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.3)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: Align(
                      key: ValueKey(_tab),
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 14), child: boxes[_tab]),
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

  Future<void> _hear(App app, Reciter r) async {
    try {
      await app.sound.reciteAyah(r, 112, 1);
    } on AudioUnavailable {
      // offline: the choice is saved, only the sample is not heard
    }
  }

  Widget _box(String title, String icon, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(img(icon), width: 40, height: 40),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: disp(22))),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );

  Widget _round(IconData i, String label, VoidCallback? f) =>
      IconButton.filled(onPressed: f, tooltip: label, iconSize: 30, padding: const EdgeInsets.all(12), icon: Icon(i));

  Widget _row(BuildContext context, {required bool on, required String text, required VoidCallback onTap}) => Press(
    label: text,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: txt(18, w: on ? FontWeight.w600 : FontWeight.w400)),
          ),
          on
              ? Image.asset(img('r/ui-check'), width: 34, height: 34)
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
