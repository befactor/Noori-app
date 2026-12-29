# Sources of the religious text added on Dec 26 (evening notes)
Numbers follow the common editions (Bukhari: Fath al-Bari numbering, Muslim: Abd al-Baqi). The wording in the app is simplified for children.
- Ramadan benefits, routine and Eid sunnahs: the source stands beside each line in `public/ramadan.js` and is shown in the app.
- Meanings of the surahs (`public/tafsir.js`): at-Tafsir al-Muyassar (King Fahd Complex) and Kalimat al-Quran by Makhluf, simplified. 45 of the harder words were compared with the text of al-Muyassar on Dec 26.
- Prayer (`public/prayer.js`): opening dua Abu Dawud 775 and at-Tirmidhi 243; bowing and prostration Muslim 772; rising al-Bukhari 796; between prostrations Abu Dawud 874; tashahhud al-Bukhari 831 and Muslim 402; prayers upon the Prophet al-Bukhari 3370; salam Abu Dawud 996. Dua after wudu: Muslim 234.
- Stories of the Companions (`public/companions.js`): the source is shown on the last page of each story.

# Added on Dec 27 (English)
- The forty hadiths in English (`public/en.js`, `HE`): our own simple wording for children, not a quotation. The meaning of each was compared with two published translations: Ezzeddin Ibrahim and Denys Johnson-Davies, "An-Nawawi's Forty Hadith", and sunnah.com/nawawi40. Hadith 8 shows a part of its words and its meaning; the full text (al-Bukhari 25, Muslim 22; wording compared with ara-bukhari 25 and ara-nawawi 8 of github.com/fawazahmed0/hadith-api) opens with the parents' code. Hadith 14 shows its opening words and its meaning; the full text (al-Bukhari 6878, Muslim 1676, wording compared with kalemtayeb.com/ahadeeth/sub/3225) opens with the parents' code.
- The twenty stories and the stories of the Companions in English are translations of our Arabic text; the sources of the Companions' stories stand on their last page in both languages.
- Said between the steps of the prayer (`public/prayer.js`): "Allahu akbar" at every bowing, prostration, sitting and rising, and "Sami Allahu liman hamidah" when rising from bowing: al-Bukhari 785 and 789, Muslim 392.

# Added on Dec 27 (fourth set)
- Morning and evening adhkar, two added (`index.html`, `SHD`): "Allahumma inni asbahtu ushhiduk" four times, Hisn al-Muslim 80 (sunnah.com/hisn:80, Abu Dawud 4/317, chain graded good by Ibn Baz); "Allahumma ma asbaha bi min ni'mah", Hisn al-Muslim 81 (sunnah.com/hisn:81, Abu Dawud 4/318, graded good by Ibn Baz). In the evening "amsaytu" and "ma amsa bi". Compared word by word with the page on Dec 27.

# Added on Dec 27 (additions: `public/additions.js`)
The source stands beside every item in the app. Hadith wording and numbers were looked up in the Arabic texts of the six books (sunnah.com numbering, github.com/fawazahmed0/hadith-api) on Dec 27; the Quran references were checked by script: every verse named contains the name or its indefinite form.
- Adhkar after the prayer: Muslim 591 and 592 (with "ya dhal-jalal"), Muslim 597; Ayat al-Kursi: an-Nasa'i, al-Kubra 9928, graded sahih by Ibn Hibban (dorar.net/hadith/sharh/111295, Hisn al-Muslim 71); al-Ikhlas, al-Falaq, an-Nas: Abu Dawud 1523, an-Nasa'i 1336 (sahih, al-Albani).
- Friday sunnahs: al-Bukhari 877, 880, 881, 934; Muslim 846, 850, 851; Abu Dawud 343 (hasan), 1047, 1048 (sahih); an-Nasa'i 1389; Surat al-Kahf: al-Hakim 3392, al-Bayhaqi 6209, Sahih al-Jami 6470 (sahih, al-Albani; dorar.net/hadith/sharh/146478).
- Names of Allah: the list of Ibn Uthaymeen in al-Qawaid al-Muthla, 81 from the Quran and 18 from the Sunnah (compared with ittibaa.com/wp-content/uploads/2018/02/the-99-names-of-allaah-kt.pdf). The list is his ijtihad; the names of Allah are not limited to these. Al-Jawad: Sahih al-Jami 1744 (islamqa.info/ar/89763); al-Muhsin: Sahih al-Jami 1824 (islamqa.info/ar/155382). The meanings are our own simple wording, after as-Sadi and al-Muyassar.

## Surah facts (public/quran.js, 29 Dec 2026)
- Makki or Madani, number of ayahs and number in the mushaf: quranpedia.net/surah-info, compared with the ayah counts of our own text. Of the 38 surahs only 98, 99 and 110 are marked Madani there. Scholars differ on a few (83, 97, 99, 107, 112 to 114); we follow the printed heading.
- Why it was revealed, only where a well-known report exists: al-Wahidi, Asbab al-Nuzul (text read at github.com/spa5k/tafsir_api, en-asbab-al-nuzul-by-al-wahidi) for 80, 93, 96, 108, 111, 112; he gives 93 and 111 from al-Bukhari and Muslim. Told in children's words, not quoted. Left out on purpose because the reports are weak or disputed: 83, 97, 102, 107, 109, 113, 114.
- Reciter Khalifa Al-Tunaiji: everyayah.com/data/khalefa_al_tunaiji_64kbps, one file for each ayah, as for the other reciters.
