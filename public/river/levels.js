import {B} from './beats.js';
const jungle={sky:'sky-1',far:'far-1',skyP:[2,.1,1.05,.60],sun:[38,44],farT:[.85,1,1],
  col:{sun:[0xfff0cf,1.75],sky:[0x9fc4cf,.95],gnd:[0x3d5a4a,.62],fogA:[0x7db3b6,.50],fogB:[0xdfeed8,.62],deep:0x2f5a42,shal:0x6d8f4e,foam:0xffffff,wake:0x7fd8d2},
  fog:[.0042,.012,9,0],gobo:[.0105,1,.24,1],exp:.92,moss:[1,.12,.22,0],
  tint:{0:[.62,.72,.74],1:[.50,.62,.42],2:[.95,.85,.8],3:[.75,.75,.72],4:[1.05,.95,.85],5:[.78,.86,.80]},ctAll:[.60,.72,.60],ct:{8:[.42,.56,.40],9:[.34,.46,.32],4:[1.1,.95,.8],5:[1.1,.9,.9],11:[1.1,1.05,1.05],13:[.8,.9,.7]},
  grade:{sat:1.1,con:1.08,vig:.22,bloom:.3,lift:[0,.012,.02]},amb:'leaf',rays:1,
  decor:{cliffs:[['cliffA',3],['cliffB',2],['cliffC',2]],top:[['canopy',4],['treeA',2],['treeC',2],['bush',2]],vines:.55,ledge:[['ferns',4],['bromo',2],['broad',2],['bush',2]],edge:[['rockA',2],['rockB',2],['rockC',2],['ferns',5],['broad',3],['bromo',1],['bush',3],['grass',2]],trees:[['treeA',4],['treeB',3],['treeC',3],['bush',2],['palmA',1]],back:[['treeB',3],['canopy',4],['treeA',2]],lean:'treeL',pads:.5,mist:.22}};
// rose sandstone gorge, clear turquoise water
const rose={sky:'sky-6',far:'far-6',skyP:[2,.1,1.1,.60],sun:[-34,40],farT:[1,.95,.95],tiles:{0:'t-sandstone',5:'t-sandstone'},cards:{11:'c-cactus-flower'},
  col:{sun:[0xffe2b0,2.0],sky:[0xb9c6dc,.80],gnd:[0x9a5a40,.62],fogA:[0xe8b08c,.52],fogB:[0xffe0b0,.72],deep:0x0f7f86,shal:0x5fc9b4,wake:0xbff5ea},
  fog:[.0036,.007,8,0],gobo:[.008,.7,.42,.6],exp:.90,moss:[.35,.85,.2,0],ts:[.10,.24,.45,.32,.42,.10,.16,.2],
  tint:{0:[1.25,1.05,.95],1:[.85,.80,.45],2:[1,.9,.8],3:[.9,.8,.7],5:[1.3,1.1,1]},ctAll:[.80,.84,.62],ct:{8:[.6,.7,.45],11:[1.1,1,1]},
  grade:{sat:1.12,con:1.06,vig:.2,bloom:.28,lift:[.012,.004,.012]},amb:'leaf',rays:1,birds:['heron','parrotr'],mistC:[1.15,1.0,.88],
  decor:{cliffs:[['cliffA',3],['cliffB',3],['cliffC',2]],cliffH:1.25,top:[['bush',2],['special',2],['palmB',1]],vines:.12,ledge:[['special',3],['grass',2],['ferns',1]],edge:[['rockA',3],['rockB',3],['rockC',3],['special',3],['grass',3],['ferns',1]],trees:[['palmA',5],['palmB',4],['special',4],['bush',1]],back:[['cliffC',2],['palmA',3]],mist:.10,isl:'palmA'}};
// moonlit river with lanterns, lit huts and glowing mushrooms
const night={sky:'sky-5',far:'far-5',skyP:[2,.40,1.25,.62],sun:[10,30],farT:[1.2,1.2,1.4],cards:{11:'c-mushroom'},
  col:{sun:[0x9fc0ff,.95],sky:[0x4a6ac0,.62],gnd:[0x1c2c50,.60],fogA:[0x24407e,.46],fogB:[0x7f9ede,.55],deep:0x0d2c4c,shal:0x1f5a78,foam:0xcfe4ff,wake:0x6fd8f2},
  fog:[.0040,.010,9,0],gobo:[.0105,1,.35,1],exp:1.12,moss:[1,.15,.22,0],glow:2.6,ce:[1.5,1.4,1.6],lamp:.85,lampC:[1.5,.85,.35],
  tint:{0:[.62,.72,.86],1:[.42,.62,.56],2:[.95,.85,.85],4:[1,.92,.85],5:[.8,.85,.95]},ctAll:[.50,.70,.70],ct:{11:[.9,.9,.95],13:[.6,.9,.8]},
  grade:{sat:1.16,con:1.06,vig:.24,bloom:.75,lift:[.0,.008,.035]},amb:'firefly',birds:['heron'],mistC:[.85,1.0,1.4],
  decor:{cliffs:[['cliffA',3],['cliffB',2],['cliffC',2]],top:[['canopy',4],['treeA',2],['bush',2]],vines:.5,ledge:[['special',5],['ferns',3],['bush',2]],edge:[['rockA',2],['rockC',2],['special',5],['ferns',4],['broad',2],['bush',2]],trees:[['treeA',4],['treeB',3],['treeC',2],['special',3],['palmA',1]],back:[['treeB',3],['canopy',4]],lean:'treeL',pads:.6,mist:.20}};
// glacier river under the aurora
const ice={sky:'sky-7',far:'far-7',skyP:[2,.15,1.5,.66],sun:[-28,36],farT:[1.05,1.08,1.15],tiles:{0:'t-ice',1:'t-snow',5:'t-ice'},cards:{11:'c-pine'},
  col:{sun:[0xffe6d8,1.35],sky:[0x9fc8ff,.92],gnd:[0x4a78b4,.70],fogA:[0x7fb4e0,.54],fogB:[0xe6dcff,.66],deep:0x0b4f7c,shal:0x4fc0d8,wake:0xd8fbff},
  fog:[.0038,.009,9,0],gobo:[.008,.5,.6,.5],exp:.94,moss:[1.05,.02,.16,0],ts:[.12,.15,.45,.32,.42,.12,.16,.2],
  tint:{0:[.80,.92,1.05],1:[1.02,1.05,1.12],2:[.9,.85,.85],5:[.95,1.05,1.15]},ctAll:[.85,.95,1.05],
  grade:{sat:1.08,con:1.05,vig:.2,bloom:.4,lift:[0,.008,.025]},amb:'snow',birds:['heron'],mistC:[1.05,1.12,1.25],
  decor:{cliffs:[['cliffA',3],['cliffB',2],['cliffC',3]],top:[['pine',4],['pine',2]],vines:0,ledge:[['pine',1]],edge:[['rockA',3],['rockB',3],['rockC',3],['crysB',1]],trees:[['pine',9],['rockA',1]],back:[['pine',4],['cliffC',1]],treeStep:3.4,mist:.16,isl:'pine'}};
// a river that runs through the clouds at sunset
const sky={sky:'sky-10',far:'far-10',skyP:[2,.25,1.05,.70],sun:[0,24],farT:[1,1,1],farL:[[250,-46,118,5,0,.25,1]],noBanks:1,sideFalls:0,
  col:{sun:[0xffd6a8,1.65],sky:[0xc4b8ec,.98],gnd:[0xc8868c,.70],fogA:[0xd8b2d8,.62],fogB:[0xffd9a8,.80],deep:0x2a78b8,shal:0x7fd4e8,wake:0xfff0d8},
  fog:[.0027,.0016,9,0],gobo:[.007,.35,.7,.6],exp:.90,moss:[1,.10,.22,0],
  tint:{0:[.95,.85,.85],1:[.70,.80,.50],2:[1,.9,.85],5:[1.05,.95,.9]},ctAll:[.85,.92,.72],ct:{8:[.6,.75,.5]},
  grade:{sat:1.12,con:1.04,vig:.16,bloom:.42,lift:[.02,.006,.02]},amb:'star',birds:['parrot','parrotr','heron','butterfly','butterflyb'],mistC:[1.2,1.05,1.05],cloudC:[1.35,1.12,1.12],
  decor:{pads:.35}};
export const LEVELS=[
 {id:'jungle',ar:'نهر الأدغال',en:'Jungle River',theme:jungle,seed:11,speed:15,script(L){
   B.calm(L,110,{w:9,turn:14,L:1,R:1,amp:2.5});B.rocks(L,105,3,{turn:-26});B.village(L,170,{turn:8});B.dropGlide(L,11,{turn2:-10});B.gate(L,70);
   B.crocs(L,130,3,{turn:22});B.chute(L,4);B.climb(L,8,{});B.village(L,130,{turn:-12});B.cp(L);
   B.logs(L,115,3,{turn:18});B.cave(L,110,{turn:-14});B.cp(L);B.snake(L,140,{turn:10});B.dropGlide(L,14,{turn2:12,glide:115});B.turtles(L,120);B.gate(L,70);B.rocks(L,130,5,{turn:-24});B.climb(L,9,{});B.dropGlide(L,16,{glide:125});B.end(L)}},
 {id:'rose',ar:'الوادي الوردي',en:'Rose Canyon',theme:rose,seed:23,speed:15.8,script(L){
   B.calm(L,100,{w:7.5,turn:-16,L:1,R:1,amp:2.5});B.facade(L,74);const o=B.islands(L,150,{turn:20});B.camels(L,o+16,5);B.whirls(L,125,3,{turn:-20,L:.7,R:.7});B.dropGlide(L,12,{turn2:10});B.cp(L);
   B.chute(L,5,{bend:42});B.rocks(L,130,5,{turn:18});B.climb(L,9,{});const c=B.crocs(L,140,3,{turn:-16});B.camels(L,c+20,5);B.facade(L,74);B.cave(L,100,{turn:14});B.cp(L);
   B.falling(L,140,6,{turn:-20,L:1,R:1});B.dropGlide(L,15,{turn2:-12,glide:118});const g=B.geysers(L,140,4,{turn:16});B.camels(L,g+30,4);B.cp(L);B.chute(L,4,{bend:-44});B.whirls(L,120,3,{turn:16});B.climb(L,10,{});B.facade(L,74);B.dropGlide(L,17,{glide:128});B.end(L)}},
 {id:'night',ar:'ليلة الفوانيس',en:'Lantern Night',theme:night,seed:37,speed:16.4,script(L){
   B.calm(L,90,{w:9,turn:12,amp:3});B.lanterns(L,150,{turn:-16});const v=B.village(L,170,{turn:10});B.strings(L,v+14,v+165);B.boats(L,140,4,{turn:-18,lamp:1});B.dropGlide(L,12,{turn2:10});B.gate(L,70);
   B.crocs(L,140,4,{turn:16});B.lanterns(L,130,{turn:-14});B.logs(L,120,4);B.climb(L,9,{});B.cp(L);B.cave(L,120,{turn:16});B.snake(L,140,{turn:-12});B.cp(L);
   const m=B.boats(L,150,5,{turn:14,lamp:1,w:13,L:.05,R:.05});B.strings(L,m+10,m+145);B.dropGlide(L,15,{turn2:-12,glide:118});B.turtles(L,130);B.gate(L,70);B.rocks(L,130,5,{turn:20});B.lanterns(L,140,{turn:-14});B.climb(L,10,{});B.dropGlide(L,17,{glide:128});const e=B.end(L);B.strings(L,e+6,e+78)}},
 {id:'ice',ar:'نهر الثلج',en:'Ice River',theme:ice,seed:41,speed:17,script(L){
   B.calm(L,90,{w:9.5,turn:-12,amp:3});B.penguins(L,130,{turn:16});B.ice(L,150,5,{turn:-14});const a=B.calm(L,110,{w:12,L:.4,R:.4,amp:4});B.whale(L,a+72,0,1);B.dropGlide(L,13,{turn2:12});B.cp(L);
   B.chute(L,5,{bend:40});B.falling(L,140,6,{turn:-16,L:1,R:1});B.climb(L,9,{});B.islands(L,150,{turn:14});B.cp(L);B.cave(L,120,{turn:-16});B.penguins(L,130,{turn:14});B.ice(L,150,6,{turn:-12});B.dropGlide(L,16,{turn2:12,glide:122});
   B.cp(L);B.geysers(L,140,4,{turn:-14});const b=B.calm(L,110,{w:12.5,L:.3,R:.3,amp:4.5,waves:1.5});B.whale(L,b+70,0,-1);B.rocks(L,135,6,{turn:18});B.climb(L,11,{});B.cp(L);B.chute(L,4,{bend:-42});B.dropGlide(L,18,{glide:134});B.end(L)}},
 {id:'sky',ar:'نهر السماء',en:'Sky River',theme:sky,seed:59,speed:17.6,script(L){
   const s0=B.calm(L,100,{w:8,turn:14,amp:3});B.skywhale(L,s0+60,-26,9,{yaw:.2});B.dropGlide(L,12,{turn2:-12,glide:110});B.rocks(L,130,5,{turn:18,w:9});B.gate(L,70,{w:7});const t=B.turtles(L,130,{turn:-16,w:10});B.skywhale(L,t+50,28,6,{yaw:-.2});B.climb(L,10,{w:9});B.cp(L);
   B.chute(L,5,{bend:36,w:6.4});B.dropGlide(L,16,{turn2:14,glide:124});B.logs(L,130,4,{w:9});B.geysers(L,150,4,{turn:-16,w:11});B.cp(L);B.climb(L,11,{w:9});const u=B.crocs(L,150,4,{w:10});B.skywhale(L,u+70,-24,13,{});B.gate(L,70,{w:7});B.dropGlide(L,18,{turn2:-14,glide:134});B.cp(L);
   B.falling(L,140,6,{turn:14,w:9});B.whirls(L,130,3,{w:9.5});B.snake(L,150,{w:10.5});B.climb(L,12,{w:9});B.cp(L);B.dropGlide(L,20,{glide:146,turn2:16});B.dropGlide(L,16,{glide:128});const e=B.end(L);B.skywhale(L,e+20,-22,8,{});B.skywhale(L,e+34,24,12,{})}}
];
