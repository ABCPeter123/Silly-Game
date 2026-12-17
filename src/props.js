// Static prop recipes for the themed levels, with a few lightweight animated details.
export function decorate(item,{world,box,cyl,sphere,furniture,animate}){
 const {x,z,c,type,flip=1}=item;
 const b=(dx,y,dz,w,h,d,col=c)=>box(world,x+dx,y,z+dz*flip,w,h,d,col);
 const cy=(dx,y,dz,r1,r2,h,col=c)=>cyl(world,x+dx,y,z+dz*flip,r1,r2,h,col);
 const sp=(dx,y,dz,r,col=c)=>sphere(world,x+dx,y,z+dz*flip,r,col);
 const solid=(w,d,h,col=c)=>furniture(x,z,w,d,h,col);
 const legs=(w,d,h,col=0x95795e)=>{for(const dx of [-w/2+.18,w/2-.18])for(const dz of [-d/2+.18,d/2-.18])b(dx,h/2,dz,.14,h,.14,col)};
 const screen=(dx,y,dz,w,h)=>{b(dx,y,dz,w,h,.12,0x35445c);b(dx,y,dz+.08,w*.86,h*.76,.035,0x83c9e8);b(dx-.13,y+.08,dz+.105,w*.4,.025,.015,0xd9f7ff)};
 const chair=(dx,dz)=>{b(dx,.46,dz,.65,.12,.68,c);b(dx,.8,dz-.3,.65,.65,.13,c);for(const a of [-.24,.24])for(const f of [-.25,.25])b(dx+a,.22,dz+f,.09,.44,.09,0x9f8b79)};
 const anim=(dx,y,dz,kind)=>animate(x+dx,y,z+dz*flip,kind);
 switch(type){
 case 'sofa':solid(3.5,1.6,.55);b(0,.99,-.63,3.5,.84,.38);for(const a of [-1,1])b(a*1.56,.72,0,.35,.68,1.6);for(const a of [-1,0,1]){b(a,.64,.05,.93,.18,1.08,0xf9efdb);b(a,.91,-.37,.65,.48,.16,a===0?0xe1b879:0xf5e7d7)}legs(3.2,1.4,.12);break;
 case 'coffee':solid(2.2,1.2,.17,0x9c7658).position.y=.55;legs(2.1,1.1,.5);b(-.35,.69,0,.7,.065,.43,0xe1ac76);b(-.35,.74,0,.65,.05,.4,0x617d9a);cy(.55,.73,.12,.13,.10,.2,0xf9f0d7);break;
 case 'kitchen':solid(6.8,1.25,.94,0x82aab4);b(0,.99,0,6.95,.13,1.39,0xf8f2e5);for(let i=0;i<6;i++){b(-2.7+i*1.08,.49,.66,1.02,.75,.07,0x91b8c3);b(-2.7+i*1.08,.72,.72,.27,.055,.06,0x657887)}b(-1.6,1.07,0,1.1,.06,.75,0x718a9b);cy(-1.6,1.24,-.32,.055,.055,.32,0xb7c6ca);b(1.6,1.08,0,1.22,.04,.77,0x394957);for(const dx of [1.3,1.9])for(const dz of [-.2,.2])cy(dx,1.12,dz,.15,.15,.025,0x6d818b);break;
 case 'bed':solid(3.15,4,.45,0x9e785f);b(0,.71,0,3,.48,3.86,0xf8f5ed);b(0,.91,.57,3,.23,2.65,c);b(0,1.17,-1.89,3.2,1.15,.2,0x9a795f);for(const dx of [-.7,.7])b(dx,1,-1.26,1.18,.26,.8,0xfffaf0);b(0,1.04,.96,3,.07,.55,0xe2c6a5);break;
 case 'dining':case 'cafeTable':{const round=type==='cafeTable';solid(round?2.7:3.5,round?2.7:3.5,.05,0xd2c5a6).position.y=.035;if(round){cy(0,.88,0,.88,.88,.15,0xf7e1b6);cy(0,.43,0,.13,.2,.82,0x867966);chair(0,-1);chair(0,1)}else{b(0,.87,0,2.6,.17,1.5,0xb78e67);legs(2.5,1.4,.8);for(const dx of [-.8,.8])for(const dz of [-1.25,1.25])chair(dx,dz)}cy(0,1.07,0,.18,.13,.25,0xfaf5e8);sp(0,1.26,0,.15,0x79bca0);break}
 case 'tv':solid(2.2,.8,.55,0xb39172);screen(0,1.24,0,1.8,.95);b(0,.73,0,.3,.24,.27,0x536172);break;
 case 'counter':solid(5,1.4,1.04,c);b(0,1.09,0,5.15,.12,1.52,0xf9edd6);for(let i=0;i<5;i++)b(-2+i,.56,.72,.88,.79,.06,0xe3c6a5);b(-1.5,1.39,0,.85,.5,.58,0x536375);b(-1.5,1.41,.31,.68,.28,.035,0xa4dbce);for(let i=0;i<3;i++){cy(.65+i*.46,1.28,0,.16,.13,.25,0xf5efe2);cy(.65+i*.46,1.43,0,.17,.17,.04,0xbba182)}break;
 case 'fridge':solid(1.45,1.3,2.45,0xe5eef2);b(0,1.7,.66,1.38,1.3,.07,c);b(0,.6,.66,1.38,.85,.07,c);b(.49,1.6,.74,.08,.58,.07,0x536c7f);b(.49,.61,.74,.08,.31,.07,0x536c7f);break;
 case 'shelf':solid(2.3,.75,.13,0x9f846c);for(const a of [-1,1])b(a*1.05,1.1,0,.16,2.2,.75,c);for(let i=0;i<4;i++){b(0,.15+i*.58,0,2.25,.12,.73,c);for(let j=0;j<4;j++)b(-.8+j*.18,.42+i*.58+(j%2)*.05,0,.14,.43+(j%2)*.1,.31,[0xe68e79,0xe6c26d,0x77a8a6,0x91a1d8][j]);cy(.65,.32+i*.58,0,.16,.12,.28,0xe4ba91)}break;
 case 'arcade':{solid(1.35,1.25,1.95,c);b(0,1.51,.66,1.13,.78,.13,0x26324d);b(0,1.52,.75,.9,.58,.04,0x62ddce);b(0,.94,.76,1.2,.13,.42,0x3b4662);cy(-.25,1.1,.82,.06,.06,.23,0xe6d383);sp(-.25,1.23,.82,.09,0xee7888);for(let i=0;i<3;i++)cy(.12+i*.18,1.04,.87,.07,.07,.055,[0xf6c85c,0xec8b97,0x75c7e6][i]);b(0,2.05,.36,1.28,.25,.58,0xffd57a);const g=anim(0,1.53,.79,'screen');box(g,0,0,0,.7,.045,.018,0xf9f5bd);box(g,.2,.12,0,.14,.14,.02,0xeffaff);break}
 case 'airhockey':solid(3.1,1.65,.12,0xf1f4fa).position.y=.86;legs(3,1.5,.8,0x657991);for(const dx of [-1.45,1.45])b(dx,.95,0,.14,.2,1.6,c);for(const dz of [-.77,.77])b(0,.95,dz,3,.2,.12,c);b(0,.95,0,.035,.025,1.4,0xe88499);cy(-.8,1.03,.2,.15,.18,.16,0x53b5e2);cy(.8,1.03,-.2,.15,.18,.16,0xf29a89);break;
 case 'desk':solid(2.9,2.4,.1,0xd5be9f).position.y=.85;legs(2.8,1.45,.8,0x71849b);screen(-.35,1.45,-.25,1.2,.72);b(-.35,1,-.25,.11,.25,.1,0x415064);b(-.35,.93,.12,.75,.055,.28,0xf7f3e7);b(.8,.93,.15,.5,.08,.4,0xe9d17b);chair(0,1);break;
 case 'car':solid(3.1,5,.68,c);b(0,.75,-.35,2.7,.55,4.6,c);b(0,1.26,-.25,2.15,.75,2.5,0x425e76);b(0,1.65,-.25,2.1,.13,1.85,c);for(const dx of [-1.36,1.36])for(const dz of [-1.5,1.5]){const wheel=cy(dx,.52,dz,.48,.48,.3,0x354152);wheel.rotation.z=Math.PI/2;const hub=cy(dx*1.04,.52,dz,.24,.24,.32,0xb1bec8);hub.rotation.z=Math.PI/2}for(const dx of [-.95,.95]){b(dx,.68,2.42,.55,.21,.12,0xffefb3);b(dx,.68,-2.42,.55,.17,.12,0xe7797d)}break;
 case 'workbench':solid(4,1.3,.85,0x8797a5);b(0,.93,0,4.12,.15,1.4,0xc49b73);b(0,1.55,-.5,4,1.2,.14,0xb2a08b);for(let i=0;i<5;i++){b(-1.4+i*.68,1.54+(i%2)*.12,-.38,.09,.42,.06,0x677d8e);b(-1.4+i*.68,1.77+(i%2)*.12,-.37,.21,.11,.07,0xe6b66d)}break;
 case 'tires':solid(1.5,1.5,.1,0x455366);for(let i=0;i<3;i++){cy(0,.22+i*.31,0,.65,.65,.28,0x3d4856);cy(0,.37+i*.31,0,.35,.35,.025,0x84919b)}break;
 case 'planter':solid(2.8,2.2,.55,0xba8c6d);b(0,.6,0,2.65,.08,2.05,0x80664f);for(let i=0;i<6;i++){const dx=(i%3-1)*.82,dz=(Math.floor(i/3)-.5)*.8;cy(dx,.95,dz,.045,.075,.7,0x77935c);sp(dx,1.25,dz,.34,0x67ae71);sp(dx+.18,1.51,dz,.17,[0xf7a0a4,0xf1c970,0xe1b5e8][i%3])}break;
 case 'bench':solid(2.8,.95,.13,c).position.y=.58;legs(2.65,.85,.51);b(0,.9,-.38,2.8,.5,.13,c);break;
 case 'fountain':{solid(2.75,2.75,.13,0x9daebc);cy(0,.22,0,1.3,1.35,.29,0x9baebc);cy(0,.39,0,1.12,1.12,.08,0x76d5e4);cy(0,.72,0,.2,.35,.65,0xc6d6df);const g=anim(0,1.15,0,'water');for(let i=0;i<5;i++){const a=i*1.256;sphere(g,Math.sin(a)*.23,i*.09,Math.cos(a)*.23,.075,0xb9f4ff)}break}
 case 'treadmill':solid(1.8,3.3,.22,0x66798b);b(0,.24,0,1.5,.07,2.8,0x35485b);for(let i=0;i<7;i++)b(0,.285,-1.2+i*.4,1.4,.015,.04,0x6c7d8a);for(const dx of [-.74,.74])b(dx,.84,-1.15,.13,1.2,.13,c);b(0,1.46,-1.12,1.65,.2,.4,0x8199ab);b(0,1.58,-1.12,.75,.07,.29,0x9be7d5);break;
 case 'weights':solid(2.1,1.3,.13,0x68798c);for(let i=0;i<3;i++){const dx=(i-1)*.66;b(dx,.45,0,.12,.78,.11,0x6d7d8b);const bar=cy(dx,.8,0,.075,.075,.66,0xb4c1ca);bar.rotation.z=Math.PI/2;for(const side of [-1,1]){const disk=cy(dx+side*.25,.8,0,.21,.21,.14,0x394b60);disk.rotation.z=Math.PI/2}}break;
 case 'lounge':{solid(1.55,3.2,.35,0xa67c57);b(0,.45,.45,1.42,.2,2.1,c);const back=b(0,.72,-.97,1.42,.2,1.22,c);back.rotation.x=-.36*flip;for(let i=0;i<4;i++)b(0,.56,-.25+i*.42,1.35,.02,.08,0xfff0cf);break}
 case 'umbrella':solid(1.25,1.25,.15,0x9f8b70);cy(0,1.45,0,.065,.085,2.9,0xb58a62);cy(0,2.95,0,.04,1.65,.65,c);cy(0,3.3,0,.12,.12,.12,0xfaf1da);break;
 case 'exhibit':{solid(2.2,2.2,.55,0xa6b4c8);b(0,.62,0,1.9,.13,1.9,0xe5e8f0);const g=anim(0,1.2,0,'spin');const globe=sphere(g,0,.15,0,.53,c);globe.scale.set(1,.9,1);const ring=cyl(g,0,.15,0,.76,.76,.055,0xeac77b);ring.rotation.z=.28;for(let i=0;i<3;i++)sphere(g,Math.cos(i*2.1)*.76,.15,Math.sin(i*2.1)*.76,.07,0xfbf4dc);break}
 case 'rocket':solid(2.3,2.3,.25,0x91a0b8);cy(0,1.2,0,.48,.64,1.9,0xe6edf3);cy(0,2.55,0,.02,.48,.9,c);cy(0,.28,0,.5,.7,.25,0x697d9c);sp(0,1.75,.46,.21,0x6acbe7);for(const dx of [-.62,.62])b(dx,.66,0,.22,.95,.6,0x788dcc);break;
 case 'plant':solid(.7,.7,.55,0xc18c72);cy(0,.85,0,.055,.08,.7,0x799363);for(let i=0;i<5;i++){const a=i*2.4;const leaf=sp(Math.cos(a)*.29,1.06+i*.08,Math.sin(a)*.29,.25,c);leaf.scale.set(1,1.45,.7)}break;
 }
}
