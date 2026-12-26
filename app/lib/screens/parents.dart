import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/kid.dart';

/// Settings behind the parents' code.
class ParentsScreen extends StatelessWidget {
  const ParentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Row(
                  children: [
                    RoundPic(picture: 'r/ui-back', flip: s.isAr, label: t('رجوع', 'Back'), onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(t('للوالدين', 'For parents'), style: disp(28))),
                  ],
                ),
                const SizedBox(height: 12),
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
