// Reads the texts of the web app (surahs, meanings, adhkar, hadiths, stories, voice table) and writes
// them to assets/data/content.json, so the text is kept in one place: ../public.
// Run from a folder that has playwright-core and @sparticuz/chromium installed:
//   (cd ../public && python3 -m http.server 8099) &   node export_content.mjs http://localhost:8099/ <out.json>
import { chromium } from 'playwright-core';
import cr from '@sparticuz/chromium';
import fs from 'fs';
const [url, out] = process.argv.slice(2);
const b = await chromium.launch({ executablePath: await cr.executablePath(), args: cr.args, headless: true });
const p = await b.newPage();
await p.route(/^https:/, r => r.abort());
await p.goto(url, { waitUntil: 'domcontentloaded' });
await p.waitForTimeout(1500);
const o = await p.evaluate(async () => {
  // the heroes' names in English are private to en.js
  const NMS = new Function('return ' + (await (await fetch('en.js')).text()).match(/const NMS=(\{[^}]*\})/)[1])();
  const plain = s => String(s).replace(/<b[^>]*>.*?<\/b>\s*(<br>)?/, '').replace(/<br\s*\/?>/g, '\n').replace(/<[^>]+>/g, '');
  const T = window.TAFSIR || {};
  const adh = l => l.map(m => ({ id: m[0], text: plain(m[1]), n: m[2], audio: (typeof AFF !== 'undefined' && AFF[m[0]]) || (AF[m[0]] ? m[0] : null) }));
  return {
    dua: DUA,
    surahs: Q.map(s => ({ id: s.id, ar: s.ar, en: s.en, v: s.v, sum: T[s.id] ? [T[s.id][0], T[s.id][1]] : null,
      words: T[s.id] && T[s.id][2] ? T[s.id][2].split(';').map(x => { const y = x.split('|'); return [+y[0], y[1], y[2]]; }) : [] })),
    reciters: RECS.map(r => ({ key: r[0], folder: r[1], ar: r[2], en: r[3] })),
    morning: adh(MOR0), evening: adh(EVE0), tasbih: ADH.map(m => ({ id: m[0], text: m[1], n: m[2], audio: null })),
    hadiths: HN.map(h => ({ title: h[0], text: h[1], meaning: h[2] })),
    // hero: [boy, girl]; nar: page times inside st/<i>_b.mp3 and _g.mp3 (gi = which pages the girl's file has)
    stories: STO.map((s, i) => ({ title: s[1], value: s[2], text: s[3], lesson: s[4], hero: HERO[i], nar: NAR[i] })),
    storiesEn: EN20.ST.map((s, i) => ({ title: s[0], value: s[1], text: s[2], lesson: s[3], hero: HERO[i].map(n => NMS[n]), nar: SARA.STPE[i] || {} })),
    companions: COMP.map((s, i) => ({ nar: SARA.CTP[i],  title: s[1], en: s[6], value: s[2], pages: s[3], lesson: s[4], source: s[5] })),
    companionsEn: EN20.CE.map((s, i) => ({ nar: SARA.CTPE[i], title: COMP[i][6], en: COMP[i][6], value: s[0], pages: s[1], lesson: s[2], source: s[3] })),
    hadithsEn: EN20.HE.map(h => ({ title: h[0], text: h[1], meaning: h[2] })),
    teacher: TK.filter(k => !/^يا /.test(k[0])),
    sara: window.SARA && SARA.LINES,
    // fact, English, source / key, Arabic, English, picture, source / title, English, text, English, picture, source
    ramadan: { days: RMD.DAYS, routine: RMD.RD.map(x => [x[0], x[1], x[2], x[4], x[5]]), eid: RMD.ES.map(x => [x[0], x[1], x[2], x[3], x[5], x[6]]) },
    names: RADD.names, after: RADD.after, friday: RADD.friday,
    // picture 1-8, name, English, what is said, times
    // the sticker album: families, achievements, how long, scenes with the pictures that suit them, sizes, paper colours; a picture and a word for each letter
    stickers: window.STK, letters: { ar: LPIC.LA, en: LPIC.LE },
    salah: SALAH.ST, salahFull: Object.fromEntries([2, 3, 4].map(n => [n, SALAH.build(n)])),
  };
});
if (!o.sara || o.storiesEn.length !== 20 || o.companionsEn.length !== 8 || o.hadithsEn.length !== o.hadiths.length || o.surahs.length < 38) throw new Error('content missing: ' + JSON.stringify({ sara: !!o.sara, s: o.surahs.length }));
fs.writeFileSync(out, JSON.stringify(o));
console.log(Object.entries(o).map(([k, v]) => k + ':' + (v.length ?? '')).join(' '));
await b.close();
