import 'package:material_ui/material_ui.dart';

/// Colours of the five worlds a child can choose (same values as the web app).
class World {
  const World(this.key, this.ar, this.en, this.bg1, this.bg2, this.pri, this.acc, this.line, this.icon);
  final String key, ar, en, icon;
  final Color bg1, bg2, pri, acc, line;

  static const all = [
    World('noor', 'عالم ربيع', 'Rabee World', Color(0xFFDDF7FA), Color(0xFFFFF8E9), Color(0xFF006761), Color(0xFFFFCA48), Color(0xFFE3EEF5), 'mascot'),
    World('space', 'عالم الفضاء', 'Space World', Color(0xFFE6E3FF), Color(0xFFF7F3FF), Color(0xFF4C3FB8), Color(0xFFFFCA48), Color(0xFFE4DEFA), 'r/ui-star'),
    World(
      'football',
      'ملعب الأبطال',
      'Champions Field',
      Color(0xFFDDF5E2),
      Color(0xFFF6FFF4),
      Color(0xFF126B41),
      Color(0xFFFFD23F),
      Color(0xFFD9EEDC),
      'n/badge-trophy',
    ),
    World(
      'garden',
      'حديقة الفراشات',
      'Butterfly Garden',
      Color(0xFFFFE6F0),
      Color(0xFFFFF8FB),
      Color(0xFFA22D63),
      Color(0xFFFF9CC2),
      Color(0xFFF6DCE7),
      'r/sk-butterfly',
    ),
    World('beads', 'ورشة الخرز', 'Bead Workshop', Color(0xFFEFE6FF), Color(0xFFFFF7EE), Color(0xFF6A45C2), Color(0xFF5FE0D0), Color(0xFFE6DDF6), 'r/sk-heart'),
  ];
  static World of(String? key) => all.firstWhere((w) => w.key == key, orElse: () => all.first);
}

const ink = Color(0xFF182550);

/// The courtyard: warm paper, one gold action, indigo bands over a painted place (public/rabee-look.css).
const paper = Color(0xFFFFF8E7);
const sun = Color(0xFFFFCE44);
const goldLine = Color(0xFFFFDA79);
const wood = Color(0xFF9A4F3C);
const indigo = Color(0xFF30276B);
const teal = Color(0xFF00685C);
const onScene = [Shadow(color: Color(0xCC201848), blurRadius: 7, offset: Offset(0, 2))];
const mute = Color(0xFF45617A);
const good = Color(0xFF5FD6B5);
const goodInk = Color(0xFF084835);
const mushaf = Color(0xFFFFF8E9);
const mushafEdge = Color(0xFFE9DDB5);
const gold = Color(0xFFB3862A);
const star = Color(0xFFF5A800);

const display = 'Baloo';
const body = 'Readex';
const quran = 'RabeeQuran';

TextStyle disp(double size, {Color color = ink, FontWeight w = FontWeight.w800, double h = 1.35}) =>
    TextStyle(fontFamily: display, fontSize: size, color: color, fontWeight: w, height: h);

/// A title or a few words straight on the painted place.
TextStyle white(double size, {FontWeight w = FontWeight.w800, double h = 1.35}) => disp(size, color: Colors.white, w: w, h: h).copyWith(shadows: onScene);
TextStyle txt(double size, {Color color = ink, FontWeight w = FontWeight.w400, double h = 1.55}) =>
    TextStyle(fontFamily: body, fontSize: size, color: color, fontWeight: w, height: h);
TextStyle ayah(double size, {Color color = ink}) => TextStyle(fontFamily: quran, fontSize: size, color: color, height: 2.1);

/// Pictures and sounds come from ../public and are copied by tool/sync_assets.py.
String img(String name) => 'assets/web/img/$name.webp';
