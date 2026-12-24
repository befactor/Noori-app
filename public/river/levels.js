import {B} from './beats.js';
const jungle={sky:'sky-1',far:'far-1',skyP:[2,.1,1.05,.60],sun:[38,44],farT:[.85,1,1],
  col:{sun:[0xfff0cf,1.75],sky:[0x9fc4cf,.95],gnd:[0x3d5a4a,.62],fogA:[0x7db3b6,.50],fogB:[0xdfeed8,.62],deep:0x2f5a42,shal:0x6d8f4e,foam:0xffffff,wake:0x7fd8d2},
  fog:[.0042,.012,9,0],gobo:[.0105,1,.24,1],exp:.92,moss:[1,.12,.22,0],
  tint:{0:[.62,.72,.74],1:[.50,.62,.42],2:[.95,.85,.8],3:[.75,.75,.72],4:[1.05,.95,.85],5:[.78,.86,.80]},ctAll:[.60,.72,.60],ct:{8:[.42,.56,.40],9:[.34,.46,.32],4:[1.1,.95,.8],5:[1.1,.9,.9],11:[1.1,1.05,1.05],13:[.8,.9,.7]},
  grade:{sat:1.1,con:1.08,vig:.22,bloom:.3,lift:[0,.012,.02]},amb:'leaf',rays:1,
  decor:{cliffs:[['cliffA',3],['cliffB',2],['cliffC',2]],top:[['canopy',4],['treeA',2],['treeC',2],['bush',2]],vines:.55,ledge:[['ferns',4],['bromo',2],['broad',2],['bush',2]],edge:[['rockA',2],['rockB',2],['rockC',2],['ferns',5],['broad',3],['bromo',1],['bush',3],['grass',2]],trees:[['treeA',4],['treeB',3],['treeC',3],['bush',2],['palmA',1]],back:[['treeB',3],['canopy',4],['treeA',2]],lean:'treeL',pads:.5,mist:.22}};
export const LEVELS=[
 {id:'jungle',ar:'نهر الأدغال',en:'Jungle River',theme:jungle,seed:11,speed:15,script(L){
   B.calm(L,110,{w:9,turn:14,L:1,R:1,amp:2.5});B.rocks(L,105,3,{turn:-26});B.village(L,170,{turn:8});B.dropGlide(L,11,{turn2:-10});B.gate(L,70);
   B.crocs(L,130,3,{turn:22});B.chute(L,4);B.climb(L,8,{});B.village(L,130,{turn:-12});B.cp(L);
   B.logs(L,115,3,{turn:18});B.cave(L,110,{turn:-14});B.cp(L);B.snake(L,140,{turn:10});B.dropGlide(L,14,{turn2:12,glide:115});B.turtles(L,120);B.gate(L,70);B.rocks(L,130,5,{turn:-24});B.climb(L,9,{});B.dropGlide(L,16,{glide:125});B.end(L)}}
];
