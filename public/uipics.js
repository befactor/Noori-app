/* Rabee: small drawn icons in place of the last emoji signs, on every screen and window. */
(function(){
'use strict';
const HAVE=new Set((window.RB_HAVE||'').split(' ').filter(Boolean)),R='img/r/';
const M={'🔥':'ui-flame','⭐':'ui-star','🌟':'ui-star','✨':'ui-spark','🏅':'ui-medal','➕':'ui-plus','🔒':'ui-lock','🔓':'ui-unlock','🎧':'ui-headphones','👂':'ui-ear','🧠':'rt-mem','🏁':'ui-flag','💡':'ui-bulb','❓':'ui-question','🙈':'ui-hide','📜':'ui-scroll','✋':'ui-hand','▶':'ui-play','⏸':'ui-pause','⏮':'ui-back','🔁':'ui-repeat','🎁':'ui-gift','✅':'ui-check','🌑':'rm-m0','🌓':'rm-m1','🌔':'rm-m2','🌕':'rm-m3'};
for(const k in M)if(!HAVE.has(M[k]))delete M[k];
const ks=Object.keys(M);if(!ks.length)return;
const re=new RegExp('('+ks.join('|')+')\uFE0F?','gu'),one=new RegExp(re.source,'u');
const SKIP='script,style,textarea,select,option,svg,canvas,.no-ui';
function fix(n){const p=n.parentElement;if(!p||p.closest(SKIP)||!one.test(n.data))return;
  const f=document.createDocumentFragment();let i=0;n.data.replace(re,(m,k,at)=>{if(at>i)f.append(n.data.slice(i,at));const im=new Image();im.src=R+M[k]+'.webp';im.alt='';im.className='ui-e';im.draggable=false;f.append(im);i=at+m.length;return m});if(i<n.data.length)f.append(n.data.slice(i));n.replaceWith(f)}
function walk(r){if(r.nodeType===3)return fix(r);if(r.nodeType!==1||r.closest(SKIP))return;const w=document.createTreeWalker(r,4),l=[];while(w.nextNode())if(one.test(w.currentNode.data))l.push(w.currentNode);l.forEach(fix)}
new MutationObserver(ms=>{for(const m of ms){if(m.type==='characterData')fix(m.target);else m.addedNodes.forEach(walk)}}).observe(document.body,{childList:true,subtree:true,characterData:true});
walk(document.body);
})();
