export const THEMES=[
 {name:'Cozy Cottage',kind:'home',color:0xffe0b8,accent:0x58bba8,floor:['#e5c18b','#edce9e','#e9c795','#f0d2a8'],tile:['#d5e3e5','#e3edeb','#dce8e8'],sky:0xa8ddf2},
 {name:'Bubble Café',kind:'cafe',color:0xffd5d8,accent:0xe78b91,floor:['#e8c8a8','#f3d7bb','#e0b995','#edd0ae'],tile:['#f2d9d8','#fff0e4','#e8c6c8'],sky:0xffe4c7},
 {name:'Pixel Arcade',kind:'arcade',color:0x665ca0,accent:0x7469ec,floor:['#555477','#626187','#514e70','#64618c'],tile:['#727398','#66658b','#797a9b'],sky:0xb3b9ed},
 {name:'Sunny Office',kind:'office',color:0xc8e8f2,accent:0x6c9abf,floor:['#c6c5b8','#d6d3c4','#d0cdc0','#e0dcd0'],tile:['#dbe2eb','#cdd8e4','#e6edf2'],sky:0xc0e3f8},
 {name:'Greasy Garage',kind:'garage',color:0xa6b8c1,accent:0xecad51,floor:['#b3b0a6','#bdb9b1','#aaa89e','#c7c5ba'],tile:['#9babb2','#aebcc0','#bcc6c7'],sky:0xc6d8df},
 {name:'Garden Conservatory',kind:'garden',color:0xc1e4bf,accent:0x6bb77b,floor:['#d2b88a','#dfc79d','#e7d3af','#d5bd91'],tile:['#c9d9be','#dce6cc','#bccfb5'],sky:0xc5efd5},
 {name:'Power Gym',kind:'gym',color:0xb9d6ee,accent:0xef776a,floor:['#8fa1b7','#9bacc0','#8495ad','#a8b8ca'],tile:['#d1d8e0','#bac7d4','#dbe1e8'],sky:0xbbe4f8},
 {name:'Grand Hotel',kind:'hotel',color:0xf9e4b5,accent:0xa38bd0,floor:['#d4b18c','#e0c39c','#e8d0ac','#cdaa84'],tile:['#f4e8d3','#ebdcc2','#fff3df'],sky:0xffe5cb},
 {name:'Beach Club',kind:'beach',color:0xfce2b4,accent:0x36b8c6,floor:['#f3dcac','#e9ca99','#f7e5be','#eecfa0'],tile:['#bde6e5','#d8f2ec','#a9d8df'],sky:0x9ee4f4},
 {name:'Space Museum',kind:'museum',color:0xb6c8eb,accent:0x7586eb,floor:['#9aa7bb','#adb8c9','#8b9bb4','#b9c4d0'],tile:['#d4dcf1','#bfcdeb','#e3e8f6'],sky:0xa9b9ed}
];
export function getHouse(level=1){
 const l=Math.max(1,Math.floor(Number(level)||1)),tier=Math.floor((l-1)/THEMES.length),theme=THEMES[(l-1)%THEMES.length],scale=1+(l-1)*.10;
 const count=Math.min(108,24+Math.floor((l-1)*3.2));
 return {...theme,level:l,name:theme.name+(tier?' • '+(tier+1):''),tier,count,hp:Math.pow(scale,1.65),pay:Math.ceil(8*Math.pow(scale,2.25)),bonus:Math.ceil(80*Math.pow(scale,2.65)),width:24+Math.min(8,Math.floor((l-1)/5)*2),depth:18+Math.min(6,Math.floor((l-1)/7)*2),seed:Math.imul(l,2654435761)>>>0};
}
export const UPGRADES=[
 {key:'power',icon:'🧹',name:'Mega mop',desc:'Clean dirt faster',base:35,step:1.5,curve:2.1},
 {key:'speed',icon:'👟',name:'Speedy shoes',desc:'Run around faster',base:50,step:1.35,curve:2.2},
 {key:'range',icon:'🫧',name:'Big bubbles',desc:'Clean from farther away',base:65,step:1.4,curve:2.2},
 {key:'pay',icon:'💸',name:'Better tips',desc:'Earn more per mess',base:90,step:1.6,curve:2.25},
 {key:'bot',icon:'🤖',name:'Robot vacuum',desc:'Automatically cleans messes',base:150,step:1.7,curve:2.25},
 {key:'business',icon:'🏪',name:'Cleaning company',desc:'Permanent income, even offline',base:120,step:1.9,curve:2.35}
];
export const fresh=(now=Date.now())=>({version:2,cash:0,cleaned:0,jobs:0,level:1,serial:0,levels:{power:0,speed:0,range:0,pay:0,bot:0,business:0},remaining:null,updatedAt:now,passiveEarned:0,offlineEarned:0});
export const cost=(u,l)=>Math.ceil(u.base*Math.pow(1+u.step*l,u.curve));
export const stats=l=>({power:1.5*Math.pow(1+.52*l.power,1.6),speed:4.5+8*(1-Math.exp(-l.speed*.11)),range:1.7+6*(1-Math.exp(-l.range*.085)),pay:1+l.pay*.35,bot:l.bot?.55*Math.pow(1+.65*(l.bot-1),1.65):0});
export const passiveRate=s=>.25+Math.max(0,s.jobs)*.18+1.1*Math.pow(Math.max(0,s.levels.business||0),1.45);
export function accrue(s,now=Date.now()){const previous=Number.isFinite(s.updatedAt)?s.updatedAt:now;const dt=Math.max(0,now-previous)/1000;const gain=passiveRate(s)*dt;if(Number.isFinite(gain)&&gain>0){s.cash+=gain;s.passiveEarned=(s.passiveEarned||0)+gain} s.updatedAt=Math.max(previous,now);return gain;}
export function nextLevel(s){if(!Array.isArray(s.remaining)||s.remaining.some(n=>n>0))return false;s.level++;s.serial++;s.remaining=null;return true}
export const money=n=>{if(n>=1e15)return n.toExponential(2);if(n>=1e9)return (n/1e9).toFixed(2)+'B';if(n>=1e6)return (n/1e6).toFixed(2)+'M';return Math.floor(n).toLocaleString('en-US')};
export function migrate(x,now=Date.now()){const s=fresh(now);if(!x||!Number.isFinite(x.cash)||!x.levels)return s;const current=x.version===2;const levels=Object.fromEntries(Object.keys(s.levels).map(k=>[k,Math.max(0,Math.floor(Number(x.levels[k])||0))]));const jobs=Math.max(0,Math.floor(Number(x.jobs)||0));const result={...s,...x,version:2,levels,jobs,level:current?Math.max(1,Math.floor(Number(x.level)||1)):jobs+1,remaining:current&&Array.isArray(x.remaining)?x.remaining:null,updatedAt:current&&Number.isFinite(x.updatedAt)?x.updatedAt:now,offlineEarned:0};result.offlineEarned=accrue(result,now);return result}
export function load(){try{const x=JSON.parse(localStorage.getItem('clean-house-v1'));const s=migrate(x);save(s);return s}catch{}return fresh()}
export function save(s){try{localStorage.setItem('clean-house-v1',JSON.stringify({...s,offlineEarned:0}))}catch{}}
export function random(seed){let n=seed>>>0;return()=>{n=(Math.imul(n,1664525)+1013904223)>>>0;return n/4294967296}}
export function purchase(s,key,now=Date.now()){const u=UPGRADES.find(x=>x.key===key);if(!u)return false;accrue(s,now);const c=cost(u,s.levels[key]);if(!Number.isFinite(c)||s.cash<c)return false;s.cash-=c;s.levels[key]++;return true}
