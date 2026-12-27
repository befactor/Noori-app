import 'content.dart';
import 'sound.dart';
import 'store.dart';

/// The teacher (Sara). She says only lines that were recorded; anything else stays as text.
class Teacher {
  Teacher(this.content, this.sound, this.store);
  final Content content;
  final Sound sound;
  final AppStore store;

  /// The number of the recording of a line; a full stop at its end is not part of it.
  int? _file(String l) => content.sara[l] ?? content.sara[l.replaceFirst(RegExp(r'\.$'), '')];

  /// [always]: also when the app is in English, for the words of the prayer.
  Future<void> say(List<String> lines, {bool always = false}) async {
    if (store.muted || !(store.isAr || always)) return;
    for (final l in lines) {
      final file = _file(l), part = content.teacher[l];
      if (file != null) {
        if (!await sound.voice('assets/web/sara/$file.mp3')) return;
      } else if (part != null) {
        if (!await sound.voice('assets/web/teacher.mp3', from: part.$1, to: part.$2)) return;
      }
    }
  }

  /// Whether a line is recorded and will be heard now.
  bool hears(String line, {bool always = false}) => !store.muted && (store.isAr || always) && (_file(line) != null || content.teacher.containsKey(line));

  int _n = 0;
  Future<void> praise() {
    final l = ['أحسنت', 'ممتاز', 'رائع', 'ما شاء الله', 'بارك الله فيك', store.bg('أنت بطل', 'أنت بطلة')];
    return say([l[_n++ % l.length]]);
  }

  Future<void> yourTurn() => say([store.bg('دورك الآن كرر', 'دورك الآن كرري')]);
  Future<void> tryAgain() => say([store.bg('حاول مرة أخرى أنت تستطيع', 'حاولي مرة أخرى أنت تستطيعين')]);
}

/// "My room": what to do now, for a child who does not read yet. "We" sentences, so one recording suits a girl and a boy.
/// The keys and lines are those of ../public/voice.js.
const roomLines = <String, String>{
  'takbir': 'الله أكبر',
  'tasmi': 'سمع الله لمن حمده',
  'pray0': 'حان وقت الصلاة، هيا نتوضأ',
  'pray1': 'نلبس ثوب الصلاة',
  'pray2': 'هيا نصلي',
  'meal0': 'نغسل اليدين بالصابون',
  'meal0b': 'نجفف اليدين بالمنشفة',
  'meal1': 'نقول بسم الله',
  'meal2': 'نأكل لقمة لقمة',
  'meal3': 'الحمد لله',
  'teeth0': 'ننظف الأسنان بالفرشاة',
  'teeth1': 'نتمضمض بالماء',
  'sleep0': 'نقول دعاء النوم',
  'sleep1': 'نطفئ المصباح',
  'sleep2': 'تصبحون على خير',
  'cook0': 'نضع المقادير في الوعاء',
  'cook1': 'نخلط العجين',
  'cook2': 'ندخل العجين إلى الفرن',
  'cook4': 'نزين الكعكة',
  'plant0': 'نحفر حفرة بالمجرفة',
  'plant1': 'نضع البذور في الحفرة',
  'plant2': 'نغطي البذور بالتراب',
  'plant3': 'نسقي البذور بالماء',
  'plant4': 'نضع الشمس في السماء',
  'swim': 'نسبح إلى نجوم البحر',
  'closet': 'نعيد كل شيء إلى مكانه',
  'dress': 'هيا نلبس ملابسنا',
  'comb': 'نمشط الشعر',
  'wash0': 'نضع الملابس في الغسالة',
  'wash1': 'نضيف الصابون',
  'wash3': 'ننشر الملابس لتجف',
  'wash4': 'نكوي الفستان',
  'sky': 'ماذا نلبس لهذا الجو',
  'gift0': 'نختار هدية لجدتي',
  'gift1': 'نضع الهدية في العلبة',
  'gift2': 'نختار ورق التغليف',
  'tea': 'نصب الشاي لجدتي',
  'rab': 'نطعم الأرنب ونسقيه',
  'deco': 'نزين الغرفة',
  'box': 'نختار هدية هذا الأسبوع',
  'wake': 'طلع الصباح، هيا نستيقظ',
  'soap': 'نضع الصابون على الوجه',
  'dry': 'نجفف الوجه بالمنشفة',
  'bag': 'نجهز حقيبة المدرسة',
  'dua': 'نقول بسم الله توكلت على الله',
  'school': 'نمشي إلى المدرسة',
  'ball': 'ندفع الكرة إلى المرمى',
};
