export const HOUSES=[
{name:'Messy Starter Home',count:24,hp:1,pay:8,bonus:80,unlock:0,color:0xffe0ae},
{name:'Suburban Disaster',count:38,hp:1.8,pay:18,bonus:200,unlock:2,color:0xc8e9ff},
{name:'Luxury Pigsty',count:54,hp:3.2,pay:40,bonus:550,unlock:5,color:0xf3d8ff},
{name:'Millionaire Mansion',count:72,hp:5.4,pay:95,bonus:1600,unlock:9,color:0xffefad}
];
export const UPGRADES=[
{key:'power',icon:'🧹',name:'Mega mop',desc:'Clean dirt faster',base:35,growth:1.65},
{key:'speed',icon:'👟',name:'Speedy shoes',desc:'Run around faster',base:50,growth:1.7},
{key:'range',icon:'🫧',name:'Big bubbles',desc:'Clean from farther away',base:65,growth:1.8},
{key:'pay',icon:'💸',name:'Better tips',desc:'Earn more per mess',base:90,growth:1.85},
{key:'bot',icon:'🤖',name:'Robot vacuum',desc:'Automatically cleans messes',base:150,growth:1.95}
];
export const fresh=()=>({cash:0,cleaned:0,jobs:0,house:0,serial:0,levels:{power:0,speed:0,range:0,pay:0,bot:0},remaining:null});
export const cost=(u,l)=>Math.floor(u.base*Math.pow(u.growth,l));
export const stats=l=>({power:1.5*Math.pow(1.48,l.power),speed:4.5+Math.min(7,l.speed*.6),range:1.7+Math.min(5,l.range*.45),pay:1+l.pay*.35,bot:l.bot? .55*Math.pow(1.55,l.bot-1):0});
export const money=n=>Math.floor(n).toLocaleString('en-US');
export function load(){try{const x=JSON.parse(localStorage.getItem('clean-house-v1'));if(x&&Number.isFinite(x.cash)&&x.levels&&Number.isInteger(x.house)&&HOUSES[x.house])return {...fresh(),...x,levels:{...fresh().levels,...x.levels}}}catch{}return fresh()}
export function save(s){try{localStorage.setItem('clean-house-v1',JSON.stringify(s))}catch{}}
export function random(seed){let n=seed>>>0;return()=>{n=(Math.imul(n,1664525)+1013904223)>>>0;return n/4294967296}}
export function purchase(s,key){const u=UPGRADES.find(x=>x.key===key);if(!u||s.cash<cost(u,s.levels[key])||s.levels[key]>=40)return false;s.cash-=cost(u,s.levels[key]);s.levels[key]++;return true}
