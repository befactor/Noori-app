import 'content.dart';
import 'store.dart';

/// What is known about a surah: where it was revealed, and why when a sound report says so.
/// The same as in the web app (quran.js); the sources are listed in docs/sources.md.
const _madani = {98, 99, 110};

class Reason {
  const Reason(this.ar, this.en, this.source, this.sourceEn);
  final String ar, en, source, sourceEn;
}

const reasons = <int, Reason>{
  80: Reason(
    'جاء الصحابي الأعمى عبد الله بن أم مكتوم رضي الله عنه يسأل النبي صلى الله عليه وسلم وهو مشغول بدعوة كبار قريش، فنزلت السورة تعلمنا أن نهتم بكل من يريد أن يتعلم.',
    'The blind companion Ibn Umm Maktum came to learn while the Prophet was busy with the chiefs of Quraysh. The surah teaches us to care for everyone who wants to learn.',
    'الترمذي، وأسباب النزول للواحدي',
    'At-Tirmidhi; al-Wahidi',
  ),
  93: Reason(
    'تأخر الوحي أياما، فقال المشركون إن الله ترك محمدا، فنزلت السورة تطمئن النبي صلى الله عليه وسلم أن ربه لم يتركه.',
    'The revelation paused for some days and the idolaters said his Lord had left him. The surah came to comfort the Prophet.',
    'البخاري ومسلم',
    'Al-Bukhari and Muslim',
  ),
  96: Reason(
    'أول ما نزل من القرآن هو أول هذه السورة، في غار حراء. ونزل آخرها في أبي جهل حين نهى النبي صلى الله عليه وسلم عن الصلاة.',
    'Its first ayahs were the first of the Quran to be revealed, in the cave of Hira. Its end is about Abu Jahl, who tried to stop the Prophet from praying.',
    'البخاري ومسلم',
    'Al-Bukhari and Muslim',
  ),
  108: Reason(
    'قال بعض المشركين إن النبي صلى الله عليه وسلم لا ولد له يحمل ذكره، فبشره الله بالكوثر، وهو نهر في الجنة.',
    'Some idolaters said the Prophet had no son to carry his name, so Allah gave him the good news of al-Kawthar, a river in Paradise.',
    'أسباب النزول للواحدي، ووصف الكوثر في صحيح مسلم',
    'Al-Wahidi; the river is described in Muslim',
  ),
  111: Reason(
    'صعد النبي صلى الله عليه وسلم جبل الصفا ودعا قومه إلى الله، فرد عليه أبو لهب بكلام سيئ، فنزلت السورة.',
    'The Prophet called his people to Allah from Mount Safa, and Abu Lahab answered with bad words. Then the surah was revealed.',
    'البخاري ومسلم',
    'Al-Bukhari and Muslim',
  ),
  112: Reason(
    'سأل المشركون النبي صلى الله عليه وسلم أن يصف لهم ربه، فنزلت السورة.',
    'The idolaters asked the Prophet to describe his Lord, and the surah was revealed.',
    'الترمذي، وأسباب النزول للواحدي',
    'At-Tirmidhi; al-Wahidi',
  ),
};

bool madani(Surah s) => _madani.contains(s.id);

/// "6 آيات", "11 آية".
String ayahCount(AppStore s, int n) => s.isAr ? '${s.num(n)} ${n <= 10 ? 'آيات' : 'آية'}' : '$n ayahs';

String revealed(AppStore s, Surah q) => madani(q) ? s.t('مدنية', 'Madani') : s.t('مكية', 'Makki');

/// "مكية · 6 آيات · رقمها 114"
String surahLine(AppStore s, Surah q) => '${revealed(s, q)} · ${ayahCount(s, q.verses.length)} · ${s.t('رقمها ', 'No. ')}${s.num(q.id)}';

/// What the teacher reads aloud, once it is recorded.
String aboutLine(Surah q) => 'سورة ${q.ar}. ${q.sumAr ?? ''}';
