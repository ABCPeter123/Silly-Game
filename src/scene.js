import * as T from 'three';
import {HOUSES,stats,random,purchase,save} from './game.js';

export function createGame(host,state,report,notify,input){
 const scene=new T.Scene();scene.background=new T.Color(0x99ddfa);scene.fog=new T.Fog(0x99ddfa,48,100);
 const renderer=new T.WebGLRenderer({antialias:true});renderer.setPixelRatio(Math.min(devicePixelRatio,1.8));renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap;renderer.outputColorSpace=T.SRGBColorSpace;host.appendChild(renderer.domElement);
 const camera=new T.PerspectiveCamera(48,1,.1,150);
 scene.add(new T.HemisphereLight(0xffffff,0x8796b1,2.1));
 const sun=new T.DirectionalLight(0xfff3d9,2.6);sun.position.set(7,16,10);sun.castShadow=true;sun.shadow.mapSize.set(1024,1024);Object.assign(sun.shadow.camera,{left:-21,right:21,top:21,bottom:-21,near:.5,far:55});sun.shadow.bias=-.0004;scene.add(sun);
 const world=new T.Group();scene.add(world);const avatar=new T.Group();scene.add(avatar);
 const mats=new Map();const geometries=new Map();
 const mat=c=>{if(!mats.has(c))mats.set(c,new T.MeshStandardMaterial({color:c,roughness:.8}));return mats.get(c)};
 const geo=(kind,a,b,c)=>{const key=[kind,a,b,c].join(':');if(!geometries.has(key))geometries.set(key,kind==='sphere'?new T.SphereGeometry(a,12,8):kind==='cylinder'?new T.CylinderGeometry(a,b,c,12):new T.BoxGeometry(a,b,c));return geometries.get(key)};
 function mesh(parent,g,color,x,y,z,shadow=true){const m=new T.Mesh(g,mat(color));m.position.set(x,y,z);m.castShadow=shadow;m.receiveShadow=true;parent.add(m);return m}
 const box=(p,x,y,z,w,h,d,c)=>mesh(p,geo('box',w,h,d),c,x,y,z);
 const sphere=(p,x,y,z,r,c)=>mesh(p,geo('sphere',r),c,x,y,z);
 const cyl=(p,x,y,z,r1,r2,h,c)=>mesh(p,geo('cylinder',r1,r2,h),c,x,y,z);
 box(scene,0,-.5,0,180,.8,180,0x8fd48c);
 for(let i=0;i<12;i++){const r=random(310+i),x=(r()-.5)*65,z=(r()-.5)*65;if(Math.abs(x)<17&&Math.abs(z)<15)continue;cyl(scene,x,.9,z,.19,.3,2.6,0x9e704b);sphere(scene,x,2.7,z,1.45,0x45ad79);sphere(scene,x+.6,3.3,z,1,0x70c85b)}
 // Chunky toy-like avatar, facing local +Z.
 const leftLeg=new T.Group(),rightLeg=new T.Group(),leftArm=new T.Group(),rightArm=new T.Group();
 leftLeg.position.set(-.24,.79,0);rightLeg.position.set(.24,.79,0);leftArm.position.set(-.55,1.53,0);rightArm.position.set(.55,1.53,0);
 avatar.add(leftLeg,rightLeg,leftArm,rightArm);
 for(const leg of [leftLeg,rightLeg]){box(leg,0,-.31,0,.36,.62,.4,0x354b8d);box(leg,0,-.64,.08,.39,.23,.55,0xffffff)}
 box(avatar,0,1.16,0,.82,.77,.48,0x26c7a0);box(avatar,0,1.16,.25,.42,.52,.045,0xffe278);
 box(avatar,0,1.92,0,.67,.65,.64,0xffcb94);box(avatar,0,2.28,0,.74,.16,.71,0x735039);
 box(avatar,-.13,1.96,.327,.07,.085,.02,0x243448);box(avatar,.13,1.96,.327,.07,.085,.02,0x243448);box(avatar,0,1.81,.329,.19,.035,.02,0x805233);
 for(const arm of [leftArm,rightArm]){box(arm,0,-.17,0,.3,.39,.36,0x26c7a0);box(arm,0,-.47,0,.28,.27,.31,0xffcb94)}
 const mop=new T.Group();rightArm.add(mop);mop.position.set(.12,-.44,.22);mop.rotation.x=-.55;
 cyl(mop,0,-.42,0,.055,.055,1.5,0xf0b66c);box(mop,0,-1.16,0,.8,.18,.37,0x1ba8e9);box(mop,0,-1.29,0,.75,.12,.35,0xeaf7ff);
 const ring=new T.Mesh(new T.RingGeometry(.96,1,48),new T.MeshBasicMaterial({color:0x27d6b4,transparent:true,opacity:.5,side:T.DoubleSide}));ring.rotation.x=-Math.PI/2;ring.position.y=.06;scene.add(ring);
 const bot=new T.Group();scene.add(bot);cyl(bot,0,.19,0,.42,.45,.24,0x5166ff);cyl(bot,0,.34,0,.3,.3,.08,0xd3e4ff);box(bot,0,.22,.41,.24,.08,.04,0x66ffbc);
 let dirt=[],obstacles=[],particles=[],last=0,frame=0,elapsed=0,reportTime=0,saveTime=0,angle=.65,zoom=1,done=false,combo=0,comboTime=0;
 const pos=new T.Vector3(0,0,6),cameraTarget=new T.Vector3(),dir=new T.Vector3(),offset=new T.Vector3();
 function blocked(x,z,pad=.48){return Math.abs(x)>11.65-pad||Math.abs(z)>8.65-pad||obstacles.some(o=>Math.abs(x-o.x)<o.w/2+pad&&Math.abs(z-o.z)<o.d/2+pad)}
 function furniture(x,z,w,d,h,c){obstacles.push({x,z,w,d});return box(world,x,h/2,z,w,h,d,c)}
 function sofa(x,z,c){furniture(x,z,3.4,1.5,.6,c);box(world,x,.98,z-.57,3.4,.8,.38,c);for(const a of [-1,1])box(world,x+a*1.5,.7,z,.38,.7,1.5,c);for(const a of [-.9,0,.9])box(world,x+a,.68,z+.06,.85,.15,1.1,0xf5f1e9)}
 function plant(x,z){furniture(x,z,.65,.65,.55,0xe78664);cyl(world,x,.83,z,.06,.09,.7,0x7b9d56);for(let i=0;i<5;i++){const a=i*2.4;const leaf=sphere(world,x+Math.cos(a)*.3,1.05+i*.06,z+Math.sin(a)*.3,.27,0x56b86a);leaf.scale.set(1,1.4,.7)}}
 function build(){world.clear();obstacles=[];dirt=[];for(const p of particles)scene.remove(p.m);particles=[];combo=0;comboTime=0;done=false;const h=HOUSES[state.house];
 box(world,0,-.14,0,24,.28,18,0xfff0cf);
 // Four open-plan rooms with distinct floors and unobstructed aisles.
 for(const [x,z,c] of [[-6,-4.5,0xf4d9a8],[6,-4.5,0xd9e9e8],[-6,4.5,0xf8dcdf],[6,4.5,0xe0dfef]]){box(world,x,.012,z,11.95,.025,8.95,c)}
 for(let x=-11;x<12;x++)box(world,x,.028,-4.5,.018,.008,8.85,0xc9bca1);
 for(let z=-8;z<9;z++)box(world,6,.029,z,11.9,.008,.022,0xc4c8d0);
 box(world,0,1.3,-8.94,24,2.6,.25,h.color);box(world,-11.94,1.3,0,.25,2.6,18,h.color);
 box(world,0,.12,8.92,24,.24,.16,0xffffff);box(world,11.92,.12,0,.16,.24,18,0xffffff);
 for(const x of [-8,0,8]){box(world,x,1.6,-8.78,3.2,1.55,.12,0xffffff);box(world,x,1.6,-8.7,2.9,1.3,.1,0x90d9fb);box(world,x,1.6,-8.62,.09,1.3,.06,0xffffff);box(world,x,1.6,-8.62,2.9,.09,.06,0xffffff)}
 sofa(-7,-6,state.house%2?0x8c85e8:0x59b9aa);furniture(-7,-3.3,2.1,1.15,.55,0xc18e63);box(world,-7,.87,-3.3,.55,.05,.4,0xeeeeff);
 furniture(5,-7.3,6.8,1.25,.95,0x7eb9d8);box(world,5,1,-7.3,6.95,.12,1.38,0xffffff);
 furniture(9.6,-4,1.2,4,.95,0x7eb9d8);box(world,9.6,1,-4,1.38,.12,4.1,0xffffff);
 box(world,3.4,1.09,-7.3,1.1,.07,.75,0x748d9c);cyl(world,3.4,1.22,-7.55,.05,.05,.34,0xb0bdc7);
 furniture(-8,4,3.15,4,.47,0xa7795e);box(world,-8,.75,4,3,.52,3.9,0xa8b8ff);box(world,-8,1,2.62,2.8,.24,.9,0xffffff);box(world,-8,1.05,4.65,3,.16,2.45,0x89a2f2);
 furniture(-4.8,2.8,1.0,1,.65,0xe5ad74);cyl(world,-4.8,.86,2.8,.25,.17,.28,0xffedab);
 furniture(7,4.4,2.65,1.55,.85,0xc49368);
 for(const x of [5.5,8.5])for(const z of [3,5.8]){furniture(x,z,.8,.8,.45,0x77b6a8);box(world,x,.88,z+(z<4?-.33:.33),.8,.75,.15,0x77b6a8)}
 plant(-10,-6.9);plant(10.5,7);plant(-10.5,7);
 box(world,1.5,.045,6,3.5,.04,2,0x91d9bd);
 const rng=random(12345+state.serial*7919+state.house*129);let points=[];
 for(let i=0;i<h.count;i++){let x,z,attempt=0;do{x=(rng()-.5)*22;z=(rng()-.5)*16;attempt++}while(attempt<300&&(blocked(x,z,.3)||points.some(p=>Math.hypot(p.x-x,p.z-z)<.8)));if(blocked(x,z,.3))continue;points.push({x,z});const type=Math.floor(rng()*4),hp=h.hp*(.75+rng()*.5),g=new T.Group();g.position.set(x,.06,z);world.add(g);
 const spot=new T.Mesh(new T.CircleGeometry(.47,18),new T.MeshBasicMaterial({color:0x9b6b44,transparent:true,opacity:.52}));spot.rotation.x=-Math.PI/2;g.add(spot);
 if(type===0){for(let j=0;j<4;j++){const m=sphere(g,(rng()-.5)*.48,.13+rng()*.12,(rng()-.5)*.48,.13+rng()*.1,0x8d694e);m.scale.y=.62}}
 if(type===1){const m=box(g,0,.17,0,.28,.26,.57,0x77a5eb);m.rotation.z=.3;box(g,0,.32,.19,.25,.09,.15,0xe7f4ff)}
 if(type===2){for(let j=0;j<3;j++){const m=box(g,(rng()-.5)*.4,.08+j*.07,(rng()-.5)*.35,.32,.09,.35,0xfff5d8);m.rotation.y=rng()*6}}
 if(type===3){sphere(g,0,.25,0,.27,0x586070);sphere(g,.04,.49,0,.1,0x394550)}
 const initial=Array.isArray(state.remaining)&&Number.isFinite(state.remaining[i])?Math.max(0,Math.min(hp,state.remaining[i])):hp;
 g.visible=initial>0;dirt.push({g,hp:initial,max:hp,index:i,x,z,spot});
 }
 // Keep placement indexes stable even on an unusually crowded map.
 pos.set(0,0,6);bot.position.set(1,0,6);if(dirt.every(d=>d.hp<=0))done=true;emit();
 }
 function emit(){const h=HOUSES[state.house];state.remaining=Array(h.count).fill(0);for(const d of dirt)state.remaining[d.index]=d.hp;const active=dirt.filter(d=>d.hp>0);const near=active.reduce((best,d)=>Math.hypot(d.x-pos.x,d.z-pos.z)<(best?Math.hypot(best.x-pos.x,best.z-pos.z):Infinity)?d:best,null);report({...state,levels:{...state.levels},left:active.length,total:dirt.length,done,combo,target:near&&Math.hypot(near.x-pos.x,near.z-pos.z)<=stats(state.levels).range?Math.max(0,near.hp/near.max):null});}
 function burst(x,z){for(let i=0;i<7;i++){const m=sphere(scene,x,.25,z,.085,i%2?0xffdf5f:0x9df5ff);particles.push({m,life:.55,v:new T.Vector3((Math.random()-.5)*3,1+Math.random()*2,(Math.random()-.5)*3)})}}
 function clean(d,amount){if(!d||d.hp<=0)return;d.hp=Math.max(0,d.hp-amount);d.g.scale.setScalar(.45+.55*d.hp/d.max);if(d.hp>0)return;d.g.visible=false;const h=HOUSES[state.house];combo=comboTime>0?combo+1:1;comboTime=3.2;const gain=Math.ceil(h.pay*stats(state.levels).pay*(1+Math.min(.5,(combo-1)*.025)));state.cash+=gain;state.cleaned++;burst(d.x,d.z);notify('+$'+gain+(combo>=5?' • '+combo+'x combo!':''));if(dirt.every(a=>a.hp<=0)){done=true;state.jobs++;const bonus=Math.ceil(h.bonus*stats(state.levels).pay);state.cash+=bonus;notify('HOUSE COMPLETE! +$'+bonus);emit();save(state)}else{emit();save(state)}}
 function nearest(x,z,range=Infinity){let best=null,min=range;for(const d of dirt){if(d.hp<=0)continue;const dist=Math.hypot(d.x-x,d.z-z);if(dist<min){min=dist;best=d}}return best}
 function tick(t){const dt=Math.min(.045,(t-(last||t))/1000);last=t;elapsed+=dt;const k=input.current,s=stats(state.levels);
 if(k.q)angle+=dt*1.6;if(k.e)angle-=dt*1.6;angle+=k.turn||0;k.turn=0;zoom=Math.max(.68,Math.min(1.65,zoom+(k.zoom||0)));k.zoom=0;
 const f=(k.w||k.up?1:0)-(k.s||k.down?1:0),r=(k.d||k.right?1:0)-(k.a||k.left?1:0);
 dir.set(r*Math.cos(angle)-f*Math.sin(angle),0,-r*Math.sin(angle)-f*Math.cos(angle));const walking=dir.lengthSq()>0;
 if(walking){dir.normalize();const step=s.speed*dt;if(!blocked(pos.x+dir.x*step,pos.z))pos.x+=dir.x*step;if(!blocked(pos.x,pos.z+dir.z*step))pos.z+=dir.z*step;const target=Math.atan2(dir.x,dir.z);avatar.rotation.y+=Math.atan2(Math.sin(target-avatar.rotation.y),Math.cos(target-avatar.rotation.y))*Math.min(1,dt*14)}
 avatar.position.copy(pos);const swing=walking?Math.sin(elapsed*13)*.48:0;leftLeg.rotation.x=swing;rightLeg.rotation.x=-swing;leftArm.rotation.x=-swing;avatar.position.y=walking?Math.abs(Math.sin(elapsed*13))*.05:0;
 const d=nearest(pos.x,pos.z,s.range);const cleaning=!done&&d&&(k.auto||k.space||k.clean);rightArm.rotation.x=cleaning?-.65+Math.sin(elapsed*18)*.45:swing*.5;mop.rotation.z=cleaning?Math.sin(elapsed*16)*.22:0;ring.position.set(pos.x,.065,pos.z);ring.scale.setScalar(s.range);ring.material.opacity=cleaning?.75:.25;
 if(cleaning)clean(d,s.power*dt);
 bot.visible=s.bot>0;if(s.bot&&!done){const target=nearest(bot.position.x,bot.position.z);if(target){const dx=target.x-bot.position.x,dz=target.z-bot.position.z,dist=Math.hypot(dx,dz);if(dist>.5){const move=Math.min(dist,dt*(3+state.levels.bot*.3));bot.position.x+=dx/dist*move;bot.position.z+=dz/dist*move;bot.rotation.y=Math.atan2(dx,dz)}else clean(target,s.bot*dt)}}
 if(comboTime>0){comboTime-=dt;if(comboTime<=0)combo=0}
 for(let i=particles.length-1;i>=0;i--){const p=particles[i];p.life-=dt;p.v.y-=dt*6;p.m.position.addScaledVector(p.v,dt);p.m.scale.setScalar(Math.max(.01,p.life/.55));if(p.life<=0){scene.remove(p.m);particles.splice(i,1)}}
 cameraTarget.set(pos.x*.64,1,pos.z*.64);offset.set(Math.sin(angle)*17*zoom,19*zoom,Math.cos(angle)*17*zoom);camera.position.lerp(cameraTarget.clone().add(offset),1-Math.exp(-dt*9));camera.lookAt(cameraTarget);
 reportTime+=dt;saveTime+=dt;if(reportTime>.12){reportTime=0;emit()}if(saveTime>2){saveTime=0;save(state)}renderer.render(scene,camera);frame=requestAnimationFrame(tick)
 }
 function resize(){const w=host.clientWidth,h=host.clientHeight;if(!w||!h)return;renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix()}
 const observer=new ResizeObserver(resize);observer.observe(host);resize();camera.position.set(11,19,14);build();frame=requestAnimationFrame(tick);
 return {buy(key){if(purchase(state,key)){notify('UPGRADE PURCHASED!');emit();save(state)}},job(i){if(!done||!HOUSES[i]||state.jobs<HOUSES[i].unlock)return;state.house=i;state.serial++;state.remaining=null;build();save(state)},destroy(){cancelAnimationFrame(frame);observer.disconnect();save(state);for(const g of geometries.values())g.dispose();for(const m of mats.values())m.dispose();ring.geometry.dispose();ring.material.dispose();world.traverse(o=>{if(o.isMesh&&!Array.from(geometries.values()).includes(o.geometry))o.geometry.dispose();if(o.isMesh&&!Array.from(mats.values()).includes(o.material))o.material.dispose()});renderer.dispose();renderer.domElement.remove()}}
}
