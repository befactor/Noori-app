import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/album.dart';
import '../core/app.dart';
import '../core/photos.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import 'kid.dart';

/// A sticker cut out of white paper: a white rim follows its shape.
class CutPic extends StatelessWidget {
  const CutPic(this.picture, {super.key, this.size, this.rim = 3});
  final String picture;
  final double? size;
  final double rim;
  @override
  Widget build(BuildContext context) {
    final a = AssetImage(stickerImg(picture));
    Widget pic([Color? c]) => Image(image: a, width: size, height: size, fit: BoxFit.contain, color: c, colorBlendMode: BlendMode.srcIn);
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(offset: Offset(0, rim + 3), child: pic(ink.withValues(alpha: .16))),
        for (var i = 0; i < 8; i++) Transform.translate(offset: Offset(cos(i * pi / 4), sin(i * pi / 4)) * rim, child: pic(Colors.white)),
        pic(),
      ],
    );
  }
}

/// A short friendly word at the bottom of the screen, with a picture. A touch takes it away.
void cheer(BuildContext context, String picture, String text, {int seconds = 3}) {
  final m = ScaffoldMessenger.of(context);
  m.removeCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      padding: EdgeInsets.zero,
      duration: Duration(seconds: seconds),
      content: GestureDetector(
        onTap: m.hideCurrentSnackBar,
        child: Column560(
          max: 460,
          child: Panel(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            edge: good,
            child: Row(
              children: [
                Image.asset(img(picture), width: 52, height: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(text, style: disp(19, w: FontWeight.w600, h: 1.3)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// All cells in the room there is: [cols] in a row, none taller than [tall] times its width.
class FillGrid extends StatelessWidget {
  const FillGrid({super.key, required this.count, required this.cols, required this.item, this.gap = 8, this.tall = 1.25});
  final int count, cols;
  final double gap, tall;
  final Widget Function(int) item;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final rows = (count / cols).ceil(), w = (c.maxWidth - gap * (cols - 1)) / cols;
      final h = min((c.maxHeight - gap * (rows - 1)) / rows, w * tall);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: gap),
              SizedBox(
                height: h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = r * cols; i < min(count, (r + 1) * cols); i++) ...[if (i > r * cols) SizedBox(width: gap), SizedBox(width: w, child: item(i))],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// The name of a girl's or a boy's achievement in the language of the app.
String achieved(App app, Achievement a) => app.t(app.store.girl ? a.arHer : a.ar, a.en);

/// Saves a finished picture among the photos of the phone and tells the child how it went.
Future<Saved> saveToPhotos(BuildContext context, Uint8List png, String name) async {
  final app = App.read(context), r = await photos.save(png, name);
  if (!context.mounted) return r;
  app.sound.fx(r == Saved.yes ? Fx.ok : Fx.no);
  final (pic, text) = switch (r) {
    Saved.yes => ('r/ui-check', app.t('حفظت الصورة في صور الهاتف', 'The picture is in your photos')),
    Saved.refused => (
      'r/ui-lock',
      app.t('اطلب من والديك أن يسمحا بحفظ الصور من إعدادات الهاتف', 'Ask your parents to allow saving photos in the phone settings'),
    ),
    Saved.failed => ('r/ui-repeat', app.t('لم تحفظ الصورة، حاول مرة أخرى', 'The picture was not saved, try again')),
  };
  cheer(context, pic, text, seconds: r == Saved.refused ? 5 : 3);
  return r;
}
