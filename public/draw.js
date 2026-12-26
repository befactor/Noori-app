/* Rabee: one drawing board for the drawing section and the Ramadan colouring game.
   State lives in DR (index.html). Layers: colour below, the picture's lines, stickers on top.
   A page is drawn from img/r/<picture>.webp; lines are walls for the bucket. */
const DR_ART=1000,DR_STK=['star','moon','heart','flower','sun','butterfly'],DR_IMG={};
const DR_STN={star:['نجمة','Star'],moon:['هلال','Crescent'],heart:['قلب','Heart'],flower:['زهرة','Flower'],sun:['شمس','Sun'],butterfly:['فراشة','Butterfly']};
const DR_SVG={
 star:'<path d="M50 6l13 28 31 4-23 21 6 31-27-15-27 15 6-31L6 38l31-4z" fill="#FFC928" stroke="#E08A00" stroke-width="4" stroke-linejoin="round"/><path d="M50 18l8 19 12 2" fill="none" stroke="#fff6" stroke-width="5" stroke-linecap="round"/>',
 moon:'<path d="M66 8A44 44 0 1 0 92 66 36 36 0 0 1 66 8z" fill="#FFD75A" stroke="#D99100" stroke-width="4" stroke-linejoin="round"/>',
 heart:'<path d="M50 90C12 62 6 44 6 30A22 22 0 0 1 50 24 22 22 0 0 1 94 30c0 14-6 32-44 60z" fill="#FF5D8F" stroke="#C9285E" stroke-width="4"/><path d="M20 32q2-10 12-11" fill="none" stroke="#ffffffb0" stroke-width="6" stroke-linecap="round"/>',
 flower:'<g fill="#FF9BC8" stroke="#D65A94" stroke-width="3"><circle cx="50" cy="22" r="17"/><circle cx="77" cy="41" r="17"/><circle cx="67" cy="73" r="17"/><circle cx="33" cy="73" r="17"/><circle cx="23" cy="41" r="17"/></g><circle cx="50" cy="51" r="15" fill="#FFD34D" stroke="#D99100" stroke-width="3"/>',
 sun:'<g stroke="#FF9F1C" stroke-width="7" stroke-linecap="round"><path d="M50 4v12M50 84v12M4 50h12M84 50h12M17 17l9 9M74 74l9 9M83 17l-9 9M26 74l-9 9"/></g><circle cx="50" cy="50" r="26" fill="#FFD23F" stroke="#FF9F1C" stroke-width="4"/>',
 butterfly:'<g stroke="#5A3FA8" stroke-width="3"><path d="M48 46C34 10 4 12 8 36c3 18 24 20 40 14zM52 46C66 10 96 12 92 36c-3 18-24 20-40 14z" fill="#8E7BEF"/><path d="M48 52C28 50 14 66 24 82c10 12 24-6 24-24zM52 52c20-2 34 14 24 30-10 12-24-6-24-24z" fill="#4FC3F7"/></g><path d="M50 34v44M50 34l-8-14M50 34l8-14" stroke="#33276B" stroke-width="5" stroke-linecap="round" fill="none"/>'};
const drSvg=k=>'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="200" height="200">'+DR_SVG[k]+'</svg>';
function drImg(src,ok,no){const c=DR_IMG[src];if(c&&c.naturalWidth)return ok(c);const i=new Image();i.onload=()=>{DR_IMG[src]=i;ok(i)};i.onerror=()=>no&&no();i.src=src}
function drInit(){if(DR.stage)return;const st=document.createElement('div');st.id='dstage';
  const mk=w=>{const c=document.createElement('canvas');c.width=c.height=w;st.appendChild(c);return c};
  DR.stage=st;DR.pc=mk(DW);DR.lc=mk(DR_ART);DR.sc=mk(DW);DR.px=DR.pc.getContext('2d',{willReadFrequently:true});DR.lx=DR.lc.getContext('2d');DR.sx=DR.sc.getContext('2d',{willReadFrequently:true});DR.lc.style.pointerEvents=DR.sc.style.pointerEvents='none';
  DR_STK.forEach(k=>drImg('data:image/svg+xml,'+encodeURIComponent(drSvg(k)),i=>{DR_IMG[k]=i}));
  drPage(DR.page);
  const c=DR.pc,pos=e=>{const r=c.getBoundingClientRect();return[(e.clientX-r.left)*DW/r.width,(e.clientY-r.top)*DW/r.height]};let last=null,pid=null;
  const line=(x,a,b)=>{x.globalCompositeOperation=DR.tool==='erase'?'destination-out':'source-over';x.strokeStyle=DR.col;x.lineCap=x.lineJoin='round';x.lineWidth=DR.sz;x.beginPath();x.moveTo(a[0],a[1]);x.lineTo(b[0],b[1]);x.stroke();x.globalCompositeOperation='source-over'};
  const seg=(a,b)=>{line(DR.px,a,b);if(DR.tool==='erase'&&DR.stuck)line(DR.sx,a,b)};
  c.onpointerdown=e=>{if(pid!=null||!DR.ready)return;e.preventDefault();const p=pos(e);
    if(DR.tool==='fill'){const u=drSnap();if(drFill(Math.round(p[0]),Math.round(p[1]))){drPush(u);sfx('tap')}drTouched();return}
    drPush(drSnap());drTouched();
    if(DR.tool==='st'){const i=DR_IMG[DR_STK[DR.stk||0]],z=56+DR.sz*2.4;if(i){DR.stuck=1;DR.sx.drawImage(i,p[0]-z/2,p[1]-z/2,z,z);sfx('tap')}return}
    pid=e.pointerId;try{c.setPointerCapture(pid)}catch(z){}last=p;seg(p,[p[0]+.01,p[1]])};
  c.onpointermove=e=>{if(!last||e.pointerId!==pid)return;const ev=e.getCoalescedEvents?e.getCoalescedEvents():[];(ev.length?ev:[e]).forEach(q=>{const p=pos(q);seg(last,p);last=p})};
  c.onpointerup=c.onpointercancel=e=>{if(e.pointerId===pid){last=null;pid=null}}}
function drTouched(){DR.touched=1;const h=document.querySelector('.dr-hand');if(h)h.remove();const d=document.querySelector('#dcard [data-a=dDone]');if(d)d.classList.remove('wait')}
const drSnap=()=>({p:DR.px.getImageData(0,0,DW,DW),s:DR.stuck?DR.sx.getImageData(0,0,DW,DW):null});
function drPush(u){try{DR.undo.push(u||drSnap());if(DR.undo.length>10)DR.undo.shift()}catch(e){}}
function drUndo(){const u=DR.undo.pop();if(!u)return;DR.px.putImageData(u.p,0,0);DR.sx.clearRect(0,0,DW,DW);if(u.s)DR.sx.putImageData(u.s,0,0);DR.stuck=u.s?1:0}
function drClear(){drPush();DR.px.clearRect(0,0,DW,DW);DR.sx.clearRect(0,0,DW,DW);DR.stuck=0}
function drPage(id){const p=DPG.find(x=>x[0]===id),art=/^rd-\d$/.test(id)?id:p&&p[0]!=='free'?'cp-'+p[0]:'';DR.page=art||p?id:'free';DR.undo=[];DR.touched=0;DR.stuck=0;DR.ready=false;if(!DR.stage)return;
  const my=DR.job=(DR.job||0)+1,x=DR.lx,Z=DR_ART;DR.px.clearRect(0,0,DW,DW);DR.sx.clearRect(0,0,DW,DW);x.clearRect(0,0,Z,Z);DR.stage.classList.toggle('load',!!art);
  const wall=()=>{const c=document.createElement('canvas');c.width=c.height=DW;const y=c.getContext('2d');y.drawImage(DR.lc,0,0,DW,DW);const a=y.getImageData(0,0,DW,DW).data,w=DR.wall=new Uint8Array(DW*DW);for(let i=0;i<w.length;i++)w[i]=a[i*4+3]>70?1:0;DR.ready=true;DR.stage.classList.remove('load')};
  if(!art)return wall();
  drImg('img/r/'+art+'.webp',i=>{if(my!==DR.job)return;x.drawImage(i,0,0,Z,Z);wall()},()=>{if(my!==DR.job)return;if(p){x.save();x.scale(Z/DW,Z/DW);x.strokeStyle='#22305A';x.lineWidth=7;x.lineCap=x.lineJoin='round';p[4].forEach(d=>x.stroke(new Path2D(d)));x.restore()}wall()})}
/* bucket: fills the closed shape under the finger, and slips under its outline. true when something changed */
function drFill(sx,sy){if(sx<0||sy<0||sx>=DW||sy>=DW)return false;const w=DR.wall;
  if(w[sy*DW+sx]){let f=null;for(let r=1;r<9&&!f;r++)for(let k=0;k<16&&!f;k++){const X=Math.round(sx+r*Math.cos(k*Math.PI/8)),Y=Math.round(sy+r*Math.sin(k*Math.PI/8));if(X>=0&&Y>=0&&X<DW&&Y<DW&&!w[Y*DW+X])f=[X,Y]}if(!f)return false;[sx,sy]=f}
  const im=DR.px.getImageData(0,0,DW,DW),d=im.data,s0=(sy*DW+sx)*4,r0=d[s0],g0=d[s0+1],b0=d[s0+2],a0=d[s0+3],h=DR.col,R=parseInt(h.slice(1,3),16),G2=parseInt(h.slice(3,5),16),B=parseInt(h.slice(5,7),16);
  if(a0>200&&Math.abs(r0-R)+Math.abs(g0-G2)+Math.abs(b0-B)<12)return false;
  const seen=new Uint8Array(DW*DW),st=[sy*DW+sx],edge=[];seen[st[0]]=1;
  const same=i=>{const k=i*4,a=d[k+3];if(a0<40)return a<110;return a>=40&&Math.abs(d[k]-r0)+Math.abs(d[k+1]-g0)+Math.abs(d[k+2]-b0)<90};
  const put=i=>{const k=i*4;d[k]=R;d[k+1]=G2;d[k+2]=B;d[k+3]=255};
  const nbs=i=>{const x=i%DW,y=(i-x)/DW;return[x>0?i-1:-1,x<DW-1?i+1:-1,y>0?i-DW:-1,y<DW-1?i+DW:-1]};
  while(st.length){const i=st.pop();put(i);for(const j of nbs(i)){if(j<0||seen[j])continue;seen[j]=1;if(w[j])edge.push(j);else if(same(j))st.push(j);else edge.push(j)}}
  let e2=edge;for(let pass=0;pass<2;pass++){const nx=[];for(const i of e2){put(i);for(const j of nbs(i)){if(j<0||seen[j]||!w[j])continue;seen[j]=1;nx.push(j)}}e2=nx}
  DR.px.putImageData(im,0,0);return true}
function drFlat(z){const c=document.createElement('canvas');c.width=c.height=z;const x=c.getContext('2d');x.fillStyle='#fff';x.fillRect(0,0,z,z);x.imageSmoothingQuality='high';[DR.pc,DR.lc,DR.sc].forEach(l=>x.drawImage(l,0,0,z,z));return c}
const drThumb=()=>drFlat(260).toDataURL('image/jpeg',.82);
function drSave(){drFlat(DR_ART).toBlob(b=>{if(!b)return;if(caps.dl){caps.dl.save({filename:'rabee-drawing.png',data:b}).catch(()=>{});return}const u=URL.createObjectURL(b),a=document.createElement('a');a.href=u;a.download='rabee-drawing.png';document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(u),4000)},'image/png')}
const drI={brush:'<path d="M58 6c4 3 5 8 2 12L37 45l-10-9L50 8c2-3 5-4 8-2z" fill="#F4A340"/><path d="M27 36l10 9c1 10-9 16-25 14 6-4 4-9 6-15 2-5 5-7 9-8z" fill="V"/>',fill:'<path d="M28 8l26 25-20 20c-3 3-7 3-10 0L9 38c-3-3-3-7 0-10z" fill="#9FB4D8"/><path d="M12 32h41L34 53c-3 3-7 3-10 0L9 38c-2-2-1-4 3-6z" fill="V"/><path d="M56 38c5 7 7 10 7 14a7 7 0 0 1-14 0c0-4 2-7 7-14z" fill="V"/>',erase:'<path d="M37 8l19 18c2 2 2 5 0 7L36 53H20L8 42c-2-2-2-5 0-7z" fill="#FF9BB5"/><path d="M22 21l21 20-12 12H20L8 42c-2-2-2-5 0-7z" fill="#fff" stroke="#C9CEE2" stroke-width="2"/><path d="M14 58h40" stroke="#C9CEE2" stroke-width="4" stroke-linecap="round"/>'};
function drBar(){const game=V.v==='game',T=[['brush',t('فرشاة','Brush')],['fill',t('تعبئة','Fill')],['erase',t('ممحاة','Eraser')]],er=DR.tool==='erase'||DR.tool==='st';
  return (game?'':'<div class="dr-pages">'+DPG.map(p=>'<button class="'+(DR.page===p[0]?'on':'')+'" data-a="dPage" data-v="'+p[0]+'">'+(p[0]==='free'?'<i></i>':'<img src="img/r/cp-'+p[0]+'.webp" alt="" loading="lazy" onerror="this.outerHTML=\'<em>'+p[1]+'</em>\'">')+'<b>'+t(p[2],p[3])+'</b></button>').join('')+'</div>')+
  '<div id="dwrap"></div>'+
  '<div class="dpal">'+DCOL.map(c=>'<button class="sw '+(DR.col===c&&!er?'on':'')+'" style="background:'+c+'" data-a="dCol" data-v="'+c+'" aria-label="'+c+'"></button>').join('')+'</div>'+
  '<div class="dr-tools">'+T.map(x=>'<button class="dtool '+(DR.tool===x[0]?'on':'')+'" data-a="dTool" data-v="'+x[0]+'" aria-label="'+x[1]+'" title="'+x[1]+'"><svg viewBox="0 0 64 64">'+drI[x[0]].replaceAll('"V"','"'+DR.col+'"')+'</svg></button>').join('')+'<s></s>'+[8,18,34].map(z=>'<button class="dsz '+(DR.sz===z?'on':'')+'" data-a="dSz" data-v="'+z+'" aria-label="'+t('حجم ','Size ')+z+'"><i style="width:'+(z*.7+4)+'px;height:'+(z*.7+4)+'px"></i></button>').join('')+'</div>'+
  '<div class="dr-stk">'+DR_STK.map((k,i)=>'<button class="'+(DR.tool==='st'&&(DR.stk||0)===i?'on':'')+'" data-a="dStk" data-v="'+i+'" aria-label="'+t(DR_STN[k][0],DR_STN[k][1])+'">'+drSvg(k)+'</button>').join('')+'</div>'+
  '<div class="dr-act"><button class="btn ghost sm" data-a="dUndo">↩ '+t('تراجع','Undo')+'</button><button class="btn ghost sm" data-a="dClr">'+t('امسح الكل','Clear')+'</button><button class="btn ghost sm" data-a="dSave">'+t('احفظ الصورة','Save picture')+'</button><button class="btn sm'+(game&&!DR.touched?' wait':'')+'" data-a="dDone">'+t('انتهيت','Done')+'</button></div>'}
function drShow(){const card=$('dcard');if(!card)return;drInit();const pg=card.querySelector('.dr-pages'),sl=pg?pg.scrollLeft:null;card.innerHTML=drBar();$('dwrap').appendChild(DR.stage);if(sl!=null)card.querySelector('.dr-pages').scrollLeft=sl;if(!DR.touched)drHint()}
/* a hand that shows the way: pick a colour, then touch the picture. It leaves with the first touch. */
function drHint(again){const w=$('dcard');if(!w||(DR.page==='free'))return;const o=w.querySelector('.dr-hand');if(o){if(!again)return;o.remove()}
  w.insertAdjacentHTML('beforeend','<svg class="dr-hand" viewBox="0 0 64 80" aria-hidden="true"><path d="M24 6c5 0 8 3 8 8v20l18 4c7 2 10 6 9 13l-3 16c-1 6-5 9-11 9H30c-5 0-8-2-11-6L6 52c-3-4-2-7 1-9s6-1 9 2V14c0-5 3-8 8-8z" fill="#FFE0C2" stroke="#8A4B2A" stroke-width="3.5" stroke-linejoin="round"/></svg>')}
