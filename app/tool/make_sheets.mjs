// Draws the pages to print of the web app (../public/sheets.js and the dotted letters of index.html) as A4 pictures, 1240x1754,
// without the line at the top: the app writes the child's name and the instruction there itself, in either language.
// The list of pages goes to sheets.json. Then tool/pack_sheets.py makes them small. Run like export_content.mjs:
//   node make_sheets.mjs http://localhost:8099/ <app/assets/fonts> <folder for the png files>
import { chromium } from 'playwright-core';
import cr from '@sparticuz/chromium';
import fs from 'fs';
const drawn = ['pc', 'pl', 'pf', 'pg', 'fa', 'mt', 'tl', 'pt']; // the kinds with a list of pages in sheets.js
const [url, fonts, out] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const b = await chromium.launch({ executablePath: await cr.executablePath(), args: cr.args, headless: true });
const p = await b.newPage();
await p.route(/^https:/, r => r.abort());
await p.goto(url, { waitUntil: 'domcontentloaded' });
await p.waitForTimeout(1500);
for (const w of [400, 600]) {
  await p.evaluate(async ([w, f]) => {
    const x = new FontFace('Readex Pro', `url(data:font/ttf;base64,${f})`, { weight: String(w) });
    document.fonts.add(await x.load());
  }, [w, fs.readFileSync(`${fonts}/ReadexPro-${w}.ttf`).toString('base64')]);
}
const list = await p.evaluate(drawn => {
  const f = CanvasRenderingContext2D.prototype.fillText;
  CanvasRenderingContext2D.prototype.fillText = function (s, x, y) { if (y > 160) f.call(this, s, x, y); }; // not the line at the top
  V.v = 'print'; render();
  const n = {};
  for (const ty of drawn) {
    P.type = ty; P.i = 0; render();
    n[ty] = [...document.querySelectorAll('.sh-g b')].map(x => x.textContent);
  }
  n.ar = AR; n.en = EN; n.num = '0123456789'.split('');
  return n;
}, drawn);
const text = async lang => p.evaluate(([lang, drawn]) => {
  S.lang = lang; const o = {};
  for (const ty of drawn) {
    P.type = ty; P.i = 0; render();
    const n = document.querySelectorAll('.sh-g b').length; o[ty] = [];
    for (let i = 0; i < n; i++) { P.i = i; render(); o[ty].push([document.querySelector('.sh-h').textContent, document.querySelector('.sh-m').textContent]); }
  }
  return o;
}, [lang, drawn]);
const ar = await text('ar'), en = await text('en');
const js = {};
for (const ty of drawn) js[ty] = ar[ty].map((x, i) => [x[0], en[ty][i][0], x[1], en[ty][i][1]]);
for (const ty of ['ar', 'en', 'num']) js[ty] = list[ty];
fs.writeFileSync(`${out}/sheets.json`, JSON.stringify(js));
for (const ty of Object.keys(list)) {
  for (let i = 0; i < list[ty].length; i++) {
    const u = await p.evaluate(async ([ty, i]) => {
      P.type = ty; P.i = i;
      const el = document.getElementById('sheet'); el.removeAttribute('src');
      await drawSheet();
      return el.src;
    }, [ty, i]);
    fs.writeFileSync(`${out}/${ty}${i}.png`, Buffer.from(u.split(',')[1], 'base64'));
  }
}
console.log(Object.entries(list).map(([k, v]) => k + ':' + v.length).join(' '));
await b.close();
