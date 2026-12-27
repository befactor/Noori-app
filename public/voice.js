/* Rabee: the room and the boys' day guided for a child who does not read yet: what to do now, in short lines said in Sara's voice.
<<<<<<< HEAD
   "We" sentences, so the same recording suits a girl and a boy. A line that has no recording yet is simply not said; the moving
   hand shows the same step. To record: every text in RV, in this order, then add them to LINES in sara.js. */
=======
   "We" sentences, so the same recording suits a girl and a boy. The moving hand shows the
   same step. The recordings are sara/155-201.mp3; a line added here without a recording is simply not said. */
>>>>>>> af3e9ed8b8e9bdb61d7a023d2f131051fdeec7a1
(function(){
'use strict';
const HAVE=new Set((window.RB_HAVE||'').split(' ')),RM=window.ROOM,K=window.DAY&&DAY.K;if(!RM||!K)return;
const RV={takbir:'الله أكبر',tasmi:'سمع الله لمن حمده',
 pray0:'حان وقت الصلاة، هيا نتوضأ',pray1:'نلبس ثوب الصلاة',pray2:'هيا نصلي',
 meal0:'نغسل اليدين بالصابون',meal0b:'نجفف اليدين بالمنشفة',meal1:'نقول بسم الله',meal2:'نأكل لقمة لقمة',meal3:'الحمد لله',
 teeth0:'ننظف الأسنان بالفرشاة',teeth1:'نتمضمض بالماء',
 sleep0:'نقول دعاء النوم',sleep1:'نطفئ المصباح',sleep2:'تصبحون على خير',
 cook0:'نضع المقادير في الوعاء',cook1:'نخلط العجين',cook2:'ندخل العجين إلى الفرن',cook4:'نزين الكعكة',
 plant0:'نحفر حفرة بالمجرفة',plant1:'نضع البذور في الحفرة',plant2:'نغطي البذور بالتراب',plant3:'نسقي البذور بالماء',plant4:'نضع الشمس في السماء',
 swim:'نسبح إلى نجوم البحر',closet:'نعيد كل شيء إلى مكانه',dress:'هيا نلبس ملابسنا',
 comb:'نمشط الشعر',wash0:'نضع الملابس في الغسالة',wash1:'نضيف الصابون',wash3:'ننشر الملابس لتجف',wash4:'نكوي الفستان',sky:'ماذا نلبس لهذا الجو',
 gift0:'نختار هدية لجدتي',gift1:'نضع الهدية في العلبة',gift2:'نختار ورق التغليف',tea:'نصب الشاي لجدتي',rab:'نطعم الأرنب ونسقيه',deco:'نزين الغرفة',box:'نختار هدية هذا الأسبوع',
 wake:'طلع الصباح، هيا نستيقظ',soap:'نضع الصابون على الوجه',dry:'نجفف الوجه بالمنشفة',bag:'نجهز حقيبة المدرسة',dua:'نقول بسم الله توكلت على الله',school:'نمشي إلى المدرسة',ball:'ندفع الكرة إلى المرمى'};
/* which line belongs to what is on the screen */
const line=m=>{const s=m.s||0;if(m.end)return 'أحسنت';switch(m.k){
 case'meal':return s===0?(m.w?RV.meal0b:RV.meal0):s===1?RV.meal1:RV.meal2;
 case'bwake':return s>1?RV.meal3:RV.wake;case'bwash':return[ 'أغسل وجهي',RV.soap,'أغسل وجهي',RV.dry,RV.comb][s];case'bdress':return RV.dress;case'bbag':return RV.bag;case'bschool':return s?RV.school:RV.dua;case'bball':return RV.ball;
 case'comb':return s?'':RV.comb;case'cook':case'plant':case'pray':case'teeth':case'sleep':case'wash':case'gift':return RV[m.k+s]||'';default:return RV[m.k]||''}};
/* the pictures of the later steps are fetched when a game opens, so no step waits for its picture */
const PRE={plant:['ho-hole','ho-mound','ho-sprout','ho-bud','ho-flower','dy-sun','gd-sun'],cook:['ho-bowl','ho-whisk','ho-oven','ho-cake','ho-cake2','ho-cherry','ho-strawberry','ho-blueberry','ho-choco','ho-sprinkles'],closet:['ty-box'],bwash:['br-bath','br-tap','br-comb','dy-soap','dy-towel','bo-f-open'],bwake:['br-bed-up','br-room-am'],meal:['dy-soap','dy-towel']},GOT={};
let LAST='';
const _r=render;render=function(){_r();if(V.v!=='games'||V.sub!=='room'){LAST='';return}const m=RM.m;if(!m){LAST='';return}
  if(PRE[m.k]&&!GOT[m.k]){GOT[m.k]=PRE[m.k].filter(x=>HAVE.has(x)||x.startsWith('ho-')).map(x=>{const i=new Image();i.src='img/r/'+x+'.webp';return i})}
  const l=line(m),k=m.k+':'+(m.s||0)+(m.w||'')+(m.end||'');if(k===LAST)return;LAST=k;if(S.lang==='ar'&&l&&window.saraHas&&saraHas(l))setTimeout(()=>{if(RM.m===m&&LAST===k)sayL(l,'ar',()=>{})},350);
<<<<<<< HEAD
=======
  if(S.lang==='ar'&&l&&window.SARA)[l,line({k:m.k,s:(m.s||0)+1}),'أحسنت'].forEach(x=>x&&SARA.pre(x));
>>>>>>> af3e9ed8b8e9bdb61d7a023d2f131051fdeec7a1
  /* steps that are pressed, not dragged: the hand shows the button */
  if(!document.querySelector('#app .dy-i[data-i],#dyTool'))K.hand(()=>document.querySelector('.dy-st.nx,.dy-ok,.dy-lamp,.dy-gb,.bo-nx,.dy-pk button,.dy-w.go'),null,2600)};
window.RVOICE={RV,line};
})();
