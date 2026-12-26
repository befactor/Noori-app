import 'content.dart';
import 'sound.dart';
import 'store.dart';

/// The teacher (Sara). She says only lines that were recorded; anything else stays as text.
class Teacher {
  Teacher(this.content, this.sound, this.store);
  final Content content;
  final Sound sound;
  final AppStore store;

  Future<void> say(List<String> lines) async {
    if (store.muted || !store.isAr) return;
    for (final l in lines) {
      final file = content.sara[l], part = content.teacher[l];
      if (file != null) {
        if (!await sound.voice('assets/web/sara/$file.mp3')) return;
      } else if (part != null) {
        if (!await sound.voice('assets/web/teacher.mp3', from: part.$1, to: part.$2)) return;
      }
    }
  }

  int _n = 0;
  Future<void> praise() {
    final l = ['أحسنت', 'ممتاز', 'رائع', 'ما شاء الله', 'بارك الله فيك', store.bg('أنت بطل', 'أنت بطلة')];
    return say([l[_n++ % l.length]]);
  }

  Future<void> yourTurn() => say([store.bg('دورك الآن كرر', 'دورك الآن كرري')]);
  Future<void> tryAgain() => say([store.bg('حاول مرة أخرى أنت تستطيع', 'حاولي مرة أخرى أنت تستطيعين')]);
}
