// Written by tool/pack_sheets.py from the web app: do not edit.

/// Pages to print: Arabic, English, what to do in both.
const sheetPages = <String, List<(String, String, String, String)>>{
  'pc': [
    ('أسقي الزهور', 'I water the flowers', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الطائرة الورقية', 'The kite', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الجمل والخيمة', 'The camel and the tent', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('تحت البحر', 'Under the sea', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('المزرعة', 'The farm', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الصاروخ والكواكب', 'The rocket and planets', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('مائدة رمضان', 'The Ramadan table', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('حديقة المسجد', 'The mosque garden', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الفانوس', 'The lantern', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الهلال والنجوم', 'Crescent and stars', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('المسجد', 'The mosque', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الكعبة', 'The Kaaba', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('المصحف', 'The Quran', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('هدية العيد', 'The Eid gift', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('السيارة', 'The car', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('القارب', 'The boat', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الفراشة', 'The butterfly', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('السمكة', 'The fish', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('الأزهار', 'Flowers', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
    ('البيت', 'The house', 'اطبعها ولونها كما تحب.', 'Print it and colour it as you like.'),
  ],
  'pl': [
    ('خطوط قصيرة', 'Short snips', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('خطوط مستقيمة', 'Straight lines', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('خطوط متعرجة', 'Zigzags', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('أمواج', 'Waves', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('درجات', 'Steps', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('أقواس', 'Arches', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('دوامة', 'A spiral', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
    ('دائرة ومربع ومثلث', 'Circle, square, triangle', 'قص على الخط المتقطع من المقص إلى النجمة.', 'Cut along the dashed line from the scissors to the star.'),
  ],
  'pf': [
    ('القطة', 'The cat', 'لون الشكل، ثم قص على الخط المتقطع.', 'Colour it, then cut along the dashed line.'),
    ('أقص الشعر', 'A haircut', 'قص شعره شريطا شريطا مثل الحلاق.', 'Give him a haircut, strip by strip.'),
    ('الديناصور', 'The dinosaur', 'لون الشكل، ثم قص على الخط المتقطع.', 'Colour it, then cut along the dashed line.'),
    ('السمكة', 'The fish', 'لون الشكل، ثم قص على الخط المتقطع.', 'Colour it, then cut along the dashed line.'),
    ('الفراشة', 'The butterfly', 'لون الشكل، ثم قص على الخط المتقطع.', 'Colour it, then cut along the dashed line.'),
    ('الهلال والنجمة', 'Crescent and star', 'لون الشكل، ثم قص على الخط المتقطع.', 'Colour it, then cut along the dashed line.'),
    ('الأسد', 'The lion', 'قص خصلات شعر الأسد على الخطوط.', 'Snip the lion\'s mane along the lines.'),
    ('الحلزون', 'The snail', 'قص بيت الحلزون على الخط الدائر.', 'Cut round and round the snail\'s shell.'),
  ],
  'pg': [
    ('القطار', 'The train', 'قص القطع من الأسفل والصقها في مكانها في الأعلى.', 'Cut out the pieces below and paste them in their places above.'),
    ('المسجد', 'The mosque', 'قص القطع من الأسفل والصقها في مكانها في الأعلى.', 'Cut out the pieces below and paste them in their places above.'),
    ('القارب', 'The boat', 'قص القطع من الأسفل والصقها في مكانها في الأعلى.', 'Cut out the pieces below and paste them in their places above.'),
    ('سلة الفاكهة', 'The fruit bowl', 'لون الفاكهة، ثم قصها والصقها في السلة.', 'Colour the fruit, cut it out and paste it in the bowl.'),
  ],
};

/// Letters and numbers to trace.
const sheetLetters = <String, String>{'ar': 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي', 'en': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'num': '0123456789'};
