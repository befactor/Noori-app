/* Rabee: Ramadan map of the whole month, Ramadan routine, sunnahs, and the Eid al-Fitr page.
   Every benefit carries its source; the full list is in docs/sources.md. */
(function(){
'use strict';
const {im,RT,UT,D1,dfmt,dy,lg,act}=window.RB,{pic}=window.RB2;
const mn=f=>pic('rm-m'+f,['🌑','🌓','🌔','🌕'][f],'mn'),lk=()=>pic('ui-lock','🔒','mn');
const B='البخاري ',M='مسلم ';
const DAYS=[['في رمضان نزل القرآن الكريم، فنقرأ فيه القرآن أكثر.','The Quran came down in Ramadan, so we read it more.','سورة البقرة 185'],
['صيام رمضان ركن من أركان الإسلام الخمسة.','Fasting Ramadan is one of the five pillars of Islam.',B+'8، '+M+'16'],
['نصوم لنتعلم التقوى: أن نحب ما يحبه الله ونبتعد عما لا يحبه.','We fast to learn taqwa: to love what Allah loves.','سورة البقرة 183'],
['إذا جاء رمضان فتحت أبواب الجنة وأغلقت أبواب النار.','When Ramadan comes, the gates of Paradise are opened.',B+'1899، '+M+'1079'],
['في الجنة باب اسمه الريان، يدخل منه الصائمون.','Paradise has a gate called Ar-Rayyan for those who fast.',B+'1896، '+M+'1152'],
['للصائم فرحتان: فرحة عندما يفطر، وفرحة عندما يلقى ربه.','The one who fasts has two joys: at iftar and when meeting Allah.',B+'1904، '+M+'1151'],
['السحور فيه بركة، فلا تتركه ولو بشربة ماء.','There is blessing in suhoor, even with a sip of water.',B+'1923، '+M+'1095'],
['من السنة أن نفطر فور أذان المغرب ولا نؤخر الفطر.','It is sunnah to break the fast right at Maghrib.',B+'1957، '+M+'1098'],
['كان النبي صلى الله عليه وسلم يفطر على رطب، فإن لم يجد فعلى تمر، فإن لم يجد فعلى ماء.','The Prophet, peace be upon him, broke his fast with fresh dates, or dried dates, or water.','أبو داود 2356، الترمذي 696'],
['الصائم لا يصرخ ولا يشتم. وإن أغضبه أحد قال: إني صائم.','The one who fasts does not shout. If someone upsets him he says: I am fasting.',B+'1904، '+M+'1151'],
['من صام رمضان إيمانا واحتسابا غفر الله له ما تقدم من ذنبه.','Whoever fasts Ramadan with faith and hope is forgiven.',B+'38، '+M+'760'],
['صلاة التراويح من قيام رمضان، ومن قام رمضان إيمانا واحتسابا غفر الله له ما تقدم من ذنبه.','Taraweeh is part of the night prayer of Ramadan, and it brings forgiveness.',B+'37، '+M+'759'],
['إذا نسي الصائم فأكل أو شرب، يكمل صومه، فقد أطعمه الله وسقاه.','If you forget and eat or drink, complete your fast: Allah fed you.',B+'1933، '+M+'1155'],
['كان النبي صلى الله عليه وسلم أكرم الناس، وكان أكرم ما يكون في رمضان. فلنتصدق اليوم.','The Prophet, peace be upon him, was most generous in Ramadan. Let us give today.',B+'6، '+M+'2308'],
['كان جبريل عليه السلام يراجع القرآن مع النبي صلى الله عليه وسلم في كل ليلة من رمضان.','Jibril, peace be upon him, reviewed the Quran with the Prophet every night of Ramadan.',B+'6، '+M+'2308'],
['من كان مريضا أو مسافرا يفطر، ثم يصوم أياما بعد رمضان. ديننا سهل.','The sick and the traveller may eat and fast later. Our religion is easy.','سورة البقرة 185'],
['في رمضان من السنة الثانية للهجرة كانت غزوة بدر، ونصر الله المسلمين وهم قليل.','The battle of Badr was in Ramadan, year 2, and Allah helped the few Muslims.','سورة آل عمران 123، وكتب السيرة'],
['رائحة فم الصائم أطيب عند الله من ريح المسك.','The smell of the fasting person\'s mouth is better to Allah than musk.',B+'1904، '+M+'1151'],
['نقول بعد الإفطار: ذهب الظمأ، وابتلت العروق، وثبت الأجر إن شاء الله.','After iftar we say: The thirst is gone, the veins are moist, and the reward is sure, insha Allah.','أبو داود 2357'],
['في رمضان من السنة الثامنة للهجرة فتح الله مكة للمسلمين.','Allah opened Makkah for the Muslims in Ramadan, year 8.',B+'4275'],
['بدأت العشر الأواخر! كان النبي صلى الله عليه وسلم يجتهد فيها ويوقظ أهله للصلاة.','The last ten nights begin! The Prophet, peace be upon him, worked hard in them and woke his family to pray.',B+'2024، '+M+'1174'],
['في العشر الأواخر ليلة القدر، وهي خير من ألف شهر.','The Night of Decree is in the last ten, better than a thousand months.','سورة القدر 3'],
['نبحث عن ليلة القدر في الليالي الفردية: 21 و23 و25 و27 و29.','We look for the Night of Decree on the odd nights: 21, 23, 25, 27 and 29.',B+'2017'],
['الاعتكاف أن نبقى في المسجد للعبادة، وكان النبي صلى الله عليه وسلم يعتكف العشر الأواخر.','I\'tikaf is staying in the mosque to worship. The Prophet did it in the last ten days.',B+'2026، '+M+'1172'],
['دعاء ليلة القدر: اللهم إنك عفو تحب العفو فاعف عني.','The dua of the Night of Decree: O Allah, You are forgiving and love forgiveness, so forgive me.','الترمذي 3513، ابن ماجه 3850'],
['من قام ليلة القدر إيمانا واحتسابا غفر الله له ما تقدم من ذنبه.','Whoever prays on the Night of Decree with faith and hope is forgiven.',B+'1901، '+M+'760'],
['في ليلة القدر تنزل الملائكة، وهي ليلة سلام حتى يطلع الفجر.','Angels come down on the Night of Decree, and it is peace until dawn.','سورة القدر 4 و5'],
['نخرج زكاة الفطر قبل صلاة العيد، ليفرح الفقراء معنا في العيد.','We give zakat al-fitr before the Eid prayer so the poor are happy with us.',B+'1503، أبو داود 1609'],
['عندما يكتمل رمضان نكبر الله ونشكره: الله أكبر، الله أكبر، لا إله إلا الله.','When Ramadan is complete we say Allahu Akbar and thank Him.','سورة البقرة 185'],
['بعد رمضان نصوم ستة أيام من شوال، فمن صامها مع رمضان كان كمن صام الدهر.','After Ramadan, fasting six days of Shawwal is like fasting always.',M+'1164']];
/* routine of a Ramadan day: key, Arabic, English, emoji, picture, source of the sunnah */
const RD=[['suh','تسحرت','I ate suhoor','🥣','rm-suhoor',B+'1923'],['wat','شربت الماء','I drank water','💧','hb-water',''],['fajr','صليت الفجر','I prayed Fajr','🌅','pr-0',''],['qur','قرأت القرآن','I read Quran','📖','hb-quran',B+'6'],['ton','قلت كلاما طيبا','I spoke kindly','😊','rt-kind',B+'1904'],['help','ساعدت في تحضير الفطور','I helped prepare iftar','🍽️','rm-iftar',''],['dua','دعوت قبل الأذان','I made dua before the adhan','🤲','rm-dua','ابن ماجه 1752'],['dat','أفطرت على تمر أو ماء','I broke my fast with dates or water','🌴','rm-dates','أبو داود 2356'],['tar','صليت التراويح','I prayed taraweeh','🕌','rm-taraweeh',B+'37'],['cha','تصدقت','I gave charity','🪙','rt-charity',B+'6']];
const FL=[['1','إلى الظهر','Until noon','pr-1','☀️'],['2','إلى العصر','Until Asr','pr-2','🌤️'],['3','أتممت الصيام إلى المغرب','The whole day until Maghrib','pr-3','🌇']];
const ES=[['تكبير العيد','Eid takbeer','نقول: الله أكبر، الله أكبر، لا إله إلا الله، والله أكبر، الله أكبر، ولله الحمد.','We say: Allahu Akbar, Allahu Akbar, la ilaha illa Allah, wa Allahu Akbar, Allahu Akbar, wa lillahi al-hamd.','🌙','ed-takbir','سورة البقرة 185، ومصنف ابن أبي شيبة عن ابن مسعود'],
['الاغتسال قبل الصلاة','A bath before the prayer','نستحم ونتطيب قبل أن نذهب إلى صلاة العيد.','We wash and wear perfume before the Eid prayer.','🛁','hb-bath','موطأ مالك عن ابن عمر'],
['أجمل الثياب','Best clothes','نلبس أجمل ثيابنا في العيد.','We wear our best clothes.','👕','ed-clothes',B+'948'],
['تمرات قبل الخروج','Dates before leaving','نأكل تمرات بعدد فردي قبل صلاة عيد الفطر.','We eat an odd number of dates before the prayer of Eid al-Fitr.','🌴','rm-dates',B+'953'],
['صلاة العيد','The Eid prayer','نخرج مع أهلنا إلى صلاة العيد.','We go out with our family to the Eid prayer.','🕌','rt-pray',B+'956، '+M+'889'],
['طريق آخر للعودة','Another way home','نذهب من طريق ونعود من طريق آخر.','We go one way and come back another way.','👟','rt-walk',B+'986'],
['التهنئة','Greetings','نقول: تقبل الله منا ومنكم.','We say: May Allah accept from us and from you.','🤝','rt-kind','عن الصحابة، فتح الباري 2/446']];
const EH=[['أزور جدي وجدتي وأقاربي','I visit my grandparents and relatives','🏡','ed-visit'],['أسلم على الجيران','I greet the neighbours','👋','rt-kind'],['أشكر أمي وأبي وأقبل أيديهما','I thank my mother and father','❤️','rt-family'],['أفرح الصغار بهدية أو حلوى','I make little ones happy with a gift or a sweet','🎁','ed-gift'],['أتصدق من عيديتي','I give charity from my Eid money','🪙','rt-charity'],['أبدأ بصيام الست من شوال مع أهلي','I start the six days of Shawwal with my family','🌙','tm-night']];
/* a look at the month before its time: nothing is written while it is on */
let SIM=null,mem=null;const clean=()=>{Object.keys(S.log).forEach(d=>{if(d>day())delete S.log[d]});delete S.sim;save()};if(S.sim)clean();
const sim=k=>{if(!SIM)mem=JSON.stringify(S.log);SIM=k;S.sim=1;const f=RT.find(x=>UT(x[0])+(x[1]+3)*D1>UT(day()))||RT[0];window.RSIM=new Date(UT(f[0])+(k==='eid'?f[1]:22)*D1).toISOString().slice(0,10)};
const simOff=()=>{if(!SIM)return;S.log=JSON.parse(mem);SIM=null;window.RSIM=null;clean()};
const now=()=>window.RSIM||day(),rec=(d,mk)=>{const l=mk?lg(d):S.log[d]||{};if(mk&&!l.rm)l.rm={};return l};
const start=r=>{const x=RT.find(y=>y[0]===r.key),a=(S.rm||{})[r.key]||{s:0,l:0};return{a:UT(x[0])+a.s*D1,n:Math.max(29,Math.min(30,x[1]+(a.l||0)))}};
const iso=ms=>new Date(ms).toISOString().slice(0,10),fl=d=>{const l=S.log[d];return l?l.fl||(l.fast?3:0):0};
const src=x=>x?'<small class="src">'+t('المصدر: ','Source: ')+x+'</small>':'';
function mapCard(r){const m=start(r),td=now(),pre=r.k==='before';let full=0,part=0;const cs=[...Array(30)].map((_,i)=>{const d=iso(m.a+i*D1),f=fl(d),op=d<=td,x30=i>=m.n;if(x30)return '<button class="rmd last'+(op?' op':'')+'" data-a="rmDay" data-v="'+i+'" aria-label="'+t('يوم ','Day ')+num(30)+'"><b>'+num(30)+'</b><span>'+(op?pic('ed-gift','🎁'):lk())+'</span></button>';if(f===3)full++;else if(f)part++;
    return '<button class="rmd'+(op?' op':'')+(d===td?' td':'')+(i>19?' last':'')+(f?' f'+f:'')+'" data-a="rmDay" data-v="'+i+'" aria-label="'+t('يوم ','Day ')+num(i+1)+'"><b>'+num(i+1)+'</b><span>'+(op?mn(f):lk())+'</span></button>'}).join('');
  return '<div class="card" id="rmMap"><h2>'+t('خريطة رمضان وصيامي','Ramadan map and my fasting')+'</h2><p class="mute rt-m">'+(pre?t('تفتح الأيام واحدا بعد واحد عندما يبدأ رمضان.','The days open one by one when Ramadan starts.'):t('اضغط على اليوم لتعرف فائدته وتسجل صيامك.','Tap a day for its benefit and to record your fast.'))+'</p><div class="rm-map">'+cs+'</div><div class="rm-k"><span>'+mn(3)+' '+t('أتممت الصيام','Whole day')+'</span><span>'+mn(2)+' '+t('إلى العصر','To Asr')+'</span><span>'+mn(1)+' '+t('إلى الظهر','To noon')+'</span></div>'+(pre?'':'<p class="rb-win">'+t('أتممت ','Whole days: ')+num(full)+t(' من ',' of ')+num(m.n)+(part?t('، وصمت جزءا من ',', part of ')+num(part):'')+'</p>')+'</div>'}
function dayModal(i){const r=ramadan(),m=start(r),d=iso(m.a+i*D1),op=d<=now(),x=DAYS[i],f=fl(d);
  modal('<h2>'+t('اليوم ','Day ')+num(i+1)+t(' من رمضان',' of Ramadan')+'</h2>'+(op?'<div class="rm-f">'+pic(i>19?'rm-night':'tm-night','🌙')+'<p>'+t(x[0],x[1])+'</p>'+src(x[2])+'</div>'+(i>=m.n?'<p class="mute">'+t('قد يكون رمضان 29 يوما أو 30 حسب رؤية الهلال.','Ramadan can be 29 or 30 days, by the moon sighting.')+'</p>':'<h3>'+t('هل صمت في هذا اليوم؟','Did you fast on this day?')+'</h3><div class="rm-fl">'+FL.map(y=>'<button class="rt-p '+(f===+y[0]?'on':'')+'" data-a="rmFl" data-v="'+i+'|'+y[0]+'">'+pic(y[3],y[4])+'<b>'+t(y[1],y[2])+'</b></button>').join('')+'</div>'):'<p>'+lk()+' '+t('تفتح فائدة هذا اليوم في يومها إن شاء الله: ','This day opens on: ')+dfmt(m.a+i*D1)+'</p>')+'<button class="btn" data-a="wkEnd">'+t('تم','Done')+'</button>')}
act('rmDay',v=>dayModal(+v));
act('rmFl',v=>{const [i,k]=v.split('|').map(Number),r=ramadan(),d=iso(start(r).a+i*D1),l=rec(d,true),on=fl(d)!==k;l.fl=on?k:0;l.fast=on&&k===3?1:0;save();sfx(on?'ok':'tap');dayModal(i);if(on)say(t('تقبل الله صيامك'+nm(),'May Allah accept your fast'+nm()))});
function routine(){const L=S.log[now()]||{},q=L.rm||{},n=RD.filter(x=>q[x[0]]).length;return '<div class="card"><div class="row"><h2 style="flex:1">'+t('روتين رمضان','Ramadan routine')+'</h2><span class="pill '+(n===RD.length?'ok':'go')+'">'+num(n)+'/'+num(RD.length)+'</span></div><div class="rt-g">'+RD.map(x=>'<div class="rt-c '+(q[x[0]]?'on':'')+'"><button class="rt-b" data-a="rmR" data-v="'+x[0]+'" aria-pressed="'+!!q[x[0]]+'">'+pic(x[4],x[3])+'<b>'+t(x[1],x[2])+'</b>'+(q[x[0]]?'<i class="rt-k">✓</i>':'')+(x[5]?'<small class="src">'+x[5]+'</small>':'')+'</button></div>').join('')+'</div></div>'}
act('rmR',v=>{const l=rec(now(),true);l.rm[v]=l.rm[v]?0:1;if(v==='fajr'){l.p=l.p||[0,0,0,0,0];l.p[0]=l.rm[v]}save();sfx(l.rm[v]?'ok':'tap');const y=scrollY;render();scrollTo(0,y)});
const check=(list,k)=>{const q=(S.log[now()]||{}).rm||{};return list.map((x,i)=>'<button class="ed-r '+(q[k+i]?'on':'')+'" data-a="rmR" data-v="'+k+i+'" aria-pressed="'+!!q[k+i]+'">'+(k==='e'?pic(x[5],x[4]):pic(x[3],x[2]))+'<span><b>'+t(x[0],x[1])+'</b>'+(k==='e'?'<em>'+t(x[2],x[3])+'</em>'+src(x[6]):'')+'</span><i class="ed-c">'+(q[k+i]?'✓':'')+'</i></button>').join('')};
window.rmPage=function(){const r=ramadan(),E=r.k==='eid';let c='';
  if(r.k==='in')c='<div class="rm-n"><small>'+t('اليوم','Today is day')+'</small><b>'+num(r.d)+'</b><small>'+t('من رمضان','of Ramadan')+'</small></div><div class="rm-e">'+(r.left===1?t('العيد المتوقع غدا إن شاء الله','Eid is expected tomorrow, insha Allah'):t('العيد المتوقع بعد ','Eid is expected in ')+dy(r.left))+'</div>';
  else if(E)c='<div class="rm-n eid"><small>'+t('تقبل الله منا ومنكم','May Allah accept from us and you')+'</small><b>'+t('عيد مبارك','Eid Mubarak')+'</b><small>'+esc(S.child.name||'')+'</small></div>';
  else if(r.k==='before')c='<div class="rm-n"><small>'+t('بقي على رمضان','Until Ramadan')+'</small><b>'+num(r.left)+'</b><small>'+(S.lang==='ar'?(r.left>=3&&r.left<=10?'أيام':'يوما'):'days')+'</small></div><div class="rm-e">'+t('أول رمضان المتوقع: ','Expected first day: ')+dfmt(r.date)+'</div>';
  const eid=E?'<div class="card"><h2>'+t('سنن عيد الفطر','Sunnahs of Eid al-Fitr')+'</h2><div class="ed-l">'+check(ES,'e')+'</div></div><div class="card"><h2>'+t('عادات جميلة في العيد','Lovely things to do on Eid')+'</h2><div class="ed-l">'+check(EH,'h')+'</div></div>':'<div class="card rm-g off">'+pic('ed-gift','🎁')+'<span><b>'+t('سنن العيد وعاداته','Eid sunnahs and customs')+'</b><small>'+t('يفتح هذا القسم يوم عيد الفطر','This section opens on Eid al-Fitr')+'</small></span><span class="lkd">'+lk()+'</span></div>';
  const ten=r.k==='in'&&r.d>19?'<div class="card rm-ten"><h2>✨ '+t('العشر الأواخر','The last ten nights')+'</h2><p>'+t('نصلي في الليل، ونقرأ القرآن، ونكثر من قول: اللهم إنك عفو تحب العفو فاعف عني.','We pray at night, read Quran and often say: O Allah, You are forgiving and love forgiveness, so forgive me.')+'</p>'+src('الترمذي 3513')+'</div>':'';
  return '<div class="row"><button class="btn ghost sm" data-a="leave">'+t('رجوع','Back')+'</button><b style="flex:1">'+(E?t('العيد','Eid'):t('رمضان','Ramadan'))+'</b></div>'+(SIM?'<div class="card rm-sim"><b>'+t('هذه تجربة للشكل، ولا يحفظ فيها شيء.','This is a preview; nothing is saved.')+'</b><button class="btn sm" data-a="rmSimX">'+t('أنه التجربة','End preview')+'</button></div>':'')+'<div class="card rm-c">'+c+'</div>'+(E?eid:ten)+(r.k==='in'?routine():'')+(r.key?mapCard(r):'')+
   '<button class="card rm-g" data-a="rmDraw">'+im('ic-ramadan','rm-i')+'<span><b>'+t('ألوان رمضان','Ramadan colours')+'</b><small>'+t('لون الفانوس والهلال والمسجد وغيرها','Colour the lantern, the crescent, the mosque and more')+'</small></span></button>'+(E?'':eid)+
   (r.key?'<button class="btn ghost sm" data-a="rmSet">'+t('للوالدين: تعديل موعد رمضان','Parents: adjust the Ramadan date')+'</button>'+(SIM?'':'<button class="btn ghost sm" data-a="rmTry">'+t('للوالدين: شاهدوا صفحة رمضان والعيد الآن','Parents: see the Ramadan and Eid pages now')+'</button>')+'<p class="mute rm-m">'+t('المواعيد محسوبة، وثبوت الهلال قد يغيرها يوما.','Dates are calculated; the moon sighting can move them by a day.')+'</p>':'')};
act('rmTry',()=>askPin(()=>{modal('<h2>'+t('ماذا تريد أن ترى؟','What would you like to see?')+'</h2><button class="btn" data-a="rmSim" data-v="in">'+t('يوم من العشر الأواخر','A day of the last ten')+'</button><button class="btn" data-a="rmSim" data-v="eid">'+t('يوم عيد الفطر','Eid al-Fitr day')+'</button><button class="btn ghost" data-a="close">'+t('إلغاء','Cancel')+'</button>')}));
act('rmSim',v=>{sim(v);closeModal();render();scrollTo(0,0)});
act('rmSimX',()=>{simOff();render();scrollTo(0,0)});
const _r=render;render=function(){if(SIM&&!(V.v==='home'&&(V.sub==='ramadan')))simOff();_r()};
window.addEventListener('pagehide',simOff,true);
window.RMD={DAYS,RD,ES,start};
if($('splash').hidden)render();
})();
