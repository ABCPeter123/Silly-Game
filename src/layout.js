import {random} from './game.js';
// Every theme has its own furniture plan. Each cycle mirrors the arrangement and
// selects extra props from a deterministic seed; all positions stay within open aisles.
export function layoutFor(h){
 const a=h.accent,kind=h.kind;const p=[];const put=(type,x,z,c=a)=>p.push({type,x,z,c});
 const row=(type,points,c=a)=>points.forEach(([x,z])=>put(type,x,z,c));
 switch(kind){
 case 'home':row('sofa',[[-7,-6]],a);row('coffee',[[-7,-3.2]]);row('kitchen',[[5,-7]]);row('bed',[[-8,4]],0x91a6eb);row('dining',[[7,4.3]]);row('tv',[[-3.8,-6.3]]);break;
 case 'cafe':row('counter',[[-6.5,-6.4]]);row('cafeTable',[[5,-5],[8,2],[-6,3],[0,5]],a);row('fridge',[[-10,-4]],0xa9c8d4);row('shelf',[[7,-7.1]],0xc6a27c);break;
 case 'arcade':row('arcade',[[-9,-6],[-6.5,-6],[-4,-6],[3,-6],[5.5,-6],[8,-6]],a);row('airhockey',[[-6,3.5],[6,3.5]],0x4e9fca);row('counter',[[0,-7.1]],0x846cc5);break;
 case 'office':row('desk',[[-7,-4],[-7,2],[6,-4],[6,2]],a);row('shelf',[[-9,-7],[8,-7]],0xb4b5bd);row('sofa',[[1,6]],0x7e9eb8);break;
 case 'garage':row('car',[[-6,1],[5,1]],a);row('workbench',[[-6,-6.5],[6,-6.5]],0x7897a4);row('tires',[[9,5],[-9,5]],0x48515c);break;
 case 'garden':row('planter',[[-7,-4],[-7,2],[6,-4],[6,2]],a);row('bench',[[0,-6],[0,6]],0xc69b71);row('fountain',[[0,0]],0x87c7cf);break;
 case 'gym':row('treadmill',[[-8,-4],[-5,-4],[-2,-4]],a);row('weights',[[6,-5],[8,3],[-7,4]],0x56677d);row('bench',[[2,5]],0xe48578);break;
 case 'hotel':row('bed',[[-7,-4],[7,-4]],a);row('sofa',[[-7,5],[7,5]],0xa98cc7);row('counter',[[0,-7]],0xc4a27a);row('coffee',[[0,3]]);break;
 case 'beach':row('lounge',[[-7,-4],[-7,2],[6,-4],[6,2]],a);row('counter',[[0,-7]],0xe4b775);row('cafeTable',[[0,4]],0x55b6bc);row('umbrella',[[9,6],[-9,6]],0xf4aa64);break;
 case 'museum':row('exhibit',[[-7,-4],[7,-4],[-7,3],[7,3]],a);row('rocket',[[0,-5]],0x9baae0);row('bench',[[0,5]],0x95a5bf);break;
 }
 const r=random(h.seed),mx=h.tier%2?-1:1,mz=Math.floor(h.tier/2)%2?-1:1;
 // Shift props slightly within each zone and stretch layouts on larger stages.
 const sx=h.width/24,sz=h.depth/18;
 for(const item of p){item.x=(item.x+(h.tier?(r()-.5)*.45:0))*mx*sx;item.z=(item.z+(h.tier?(r()-.5)*.35:0))*mz*sz;item.flip=mz}
 for(const [x,z] of [[-10,6.8],[10,6.8],[-10,-6.8],[10,-6.8]]){const xx=x*mx*sx,zz=z*mz*sz;if(p.every(v=>Math.hypot(v.x-xx,v.z-zz)>2.6))put('plant',xx,zz,0x65ad77)}
 return p;
}
