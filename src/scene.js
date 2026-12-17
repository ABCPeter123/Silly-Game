import * as T from 'three';
import {mergeGeometries} from 'three/addons/utils/BufferGeometryUtils.js';
import {RoundedBoxGeometry} from 'three/addons/geometries/RoundedBoxGeometry.js';
import {HOUSES,stats,random,purchase,save} from './game.js';

export function createGame(host,state,report,notify,input){
 const scene=new T.Scene();scene.background=new T.Color(0xa8ddf2);scene.fog=new T.Fog(0xa8ddf2,38,95);
 const renderer=new T.WebGLRenderer({antialias:true,powerPreference:'high-performance',alpha:false,stencil:false});
 renderer.setPixelRatio(Math.min(devicePixelRatio,1.25));renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap;renderer.shadowMap.autoUpdate=false;renderer.outputColorSpace=T.SRGBColorSpace;renderer.toneMapping=T.ACESFilmicToneMapping;renderer.toneMappingExposure=1.15;host.appendChild(renderer.domElement);
 let quality='auto',resolution=Math.min(devicePixelRatio,1.25),fps=60,calls=0,frameSum=0,frameCount=0,slowWindows=0,fastWindows=0,qualityDirty=true;
 try{const q=localStorage.getItem('clean-quality');if(['auto','high','fast'].includes(q))quality=q}catch{}
 function applyQuality(mode,initial=false){quality=mode;resolution=Math.min(devicePixelRatio,mode==='high'?1.75:mode==='fast'?.85:1.25);renderer.setPixelRatio(resolution);renderer.shadowMap.enabled=mode!=='fast';renderer.shadowMap.needsUpdate=true;scene.traverse(o=>{if(o.isMesh){const materials=Array.isArray(o.material)?o.material:[o.material];for(const m of materials)m.needsUpdate=true}});slowWindows=fastWindows=0;qualityDirty=true;if(!initial){try{localStorage.setItem('clean-quality',mode)}catch{}}}
 function adapt(raw){if(raw<=0||raw>.25)return;frameSum+=raw;frameCount++;if(frameSum<1.2)return;fps=Math.round(frameCount/frameSum);frameSum=frameCount=0;calls=renderer.info.render.calls;qualityDirty=true;if(quality!=='auto')return;
 if(fps<49){slowWindows++;fastWindows=0}else if(fps>=58){fastWindows++;slowWindows=0}else{slowWindows=fastWindows=0}
 const max=Math.min(devicePixelRatio,1.5),min=Math.min(max,.7);let next=resolution;
 if(slowWindows>=2){next=Math.max(min,resolution-.15);slowWindows=0}
 if(fastWindows>=6){next=Math.min(max,resolution+.1);fastWindows=0}
 if(Math.abs(next-resolution)>.01){resolution=next;renderer.setPixelRatio(resolution)}
 else if(fps<43&&resolution<=min+.01&&renderer.shadowMap.enabled){renderer.shadowMap.enabled=false;scene.traverse(o=>{if(o.isMesh){for(const m of Array.isArray(o.material)?o.material:[o.material])m.needsUpdate=true}})}
 }
 const camera=new T.PerspectiveCamera(43,1,.2,110);
 scene.add(new T.HemisphereLight(0xfff6e9,0x7d9fbc,1.65));
 const sun=new T.DirectionalLight(0xffead1,2.7);sun.position.set(9,19,12);sun.castShadow=true;sun.shadow.mapSize.set(2048,2048);Object.assign(sun.shadow.camera,{left:-18,right:18,top:16,bottom:-16,near:.5,far:45});sun.shadow.normalBias=.035;sun.shadow.bias=-.00015;scene.add(sun);const fill=new T.DirectionalLight(0xb6d9ff,.7);fill.position.set(-9,6,-8);scene.add(fill);
 const world=new T.Group(),scenery=new T.Group(),messWorld=new T.Group(),walls=new T.Group();scene.add(world,scenery,messWorld,walls);const avatar=new T.Group();scene.add(avatar);
 const mats=new Map();const geometries=new Map();
 const mat=c=>{if(!mats.has(c))mats.set(c,new T.MeshStandardMaterial({color:c,roughness:.77,metalness:0}));return mats.get(c)};
 const geo=(kind,a,b,c)=>{const key=[kind,a,b,c].join(':');if(!geometries.has(key))geometries.set(key,kind==='sphere'?new T.SphereGeometry(a,12,8):kind==='cylinder'?new T.CylinderGeometry(a,b,c,12):(Math.min(a,b,c)>.15&&Math.max(a,b,c)<9?new RoundedBoxGeometry(a,b,c,2,Math.min(.085,Math.min(a,b,c)*.18)):new T.BoxGeometry(a,b,c)));return geometries.get(key)};
 function mesh(parent,g,color,x,y,z,shadow=true){const m=new T.Mesh(g,mat(color));m.position.set(x,y,z);m.castShadow=shadow;m.receiveShadow=true;parent.add(m);return m}
 const box=(p,x,y,z,w,h,d,c)=>mesh(p,geo('box',w,h,d),c,x,y,z);
 const sphere=(p,x,y,z,r,c)=>mesh(p,geo('sphere',r),c,x,y,z);
 const cyl=(p,x,y,z,r1,r2,h,c)=>mesh(p,geo('cylinder',r1,r2,h),c,x,y,z);
 box(scenery,0,-.5,0,180,.8,180,0x91bd83);
 for(let i=0;i<12;i++){const r=random(310+i),x=(r()-.5)*65,z=(r()-.5)*65;if(Math.abs(x)<17&&Math.abs(z)<15)continue;cyl(scenery,x,.9,z,.19,.3,2.6,0x9e704b);sphere(scenery,x,2.7,z,1.45,0x45ad79);sphere(scenery,x+.6,3.3,z,1,0x70c85b)}
 // Static geometry batching: one vertex-colored mesh instead of a draw call per prop.
 const staticMaterial=new T.MeshStandardMaterial({vertexColors:true,roughness:.8});
 function mergeStatic(group,cast=true){group.updateMatrixWorld(true);const parts=[];group.traverse(o=>{if(!o.isMesh)return;let g=o.geometry.index?o.geometry.toNonIndexed():o.geometry.clone();g.applyMatrix4(o.matrixWorld);g.deleteAttribute('uv');g.deleteAttribute('uv1');const p=g.attributes.position,n=p.count,colors=new Float32Array(n*3),c=o.material.color;
 for(let i=0;i<n;i++){const normal=g.attributes.normal.getY(i),shade=normal>.65?1:normal<-.65?.76:.91;colors[i*3]=c.r*shade;colors[i*3+1]=c.g*shade;colors[i*3+2]=c.b*shade}g.setAttribute('color',new T.BufferAttribute(colors,3));parts.push(g)});
 group.clear();if(!parts.length)return;const g=mergeGeometries(parts);for(const p of parts)p.dispose();if(!g)throw new Error('Static mesh batch failed');const m=new T.Mesh(g,staticMaterial);m.castShadow=cast;m.receiveShadow=true;group.add(m);return m}
 // Soft, cheap contact shadows work on every quality setting.
 const canvas=document.createElement('canvas');canvas.width=canvas.height=64;const ctx=canvas.getContext('2d');const gradient=ctx.createRadialGradient(32,32,2,32,32,31);gradient.addColorStop(0,'rgba(39,49,60,.40)');gradient.addColorStop(.45,'rgba(39,49,60,.24)');gradient.addColorStop(1,'rgba(39,49,60,0)');ctx.fillStyle=gradient;ctx.fillRect(0,0,64,64);const shadowTexture=new T.CanvasTexture(canvas);const shadowMat=new T.MeshBasicMaterial({map:shadowTexture,transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2});const shadowGeo=new T.PlaneGeometry(1,1);
 const blob=(parent,x,z,w,d)=>{const m=new T.Mesh(shadowGeo,shadowMat);m.rotation.x=-Math.PI/2;m.position.set(x,.052,z);m.scale.set(w,d,1);parent.add(m);return m};
 const avatarShadow=blob(scene,0,0,1.8,1.35),botShadow=blob(scene,0,0,1.3,1.3);
 // A single procedural floor atlas gives each room its own material pattern.
 const floorCanvas=document.createElement('canvas');floorCanvas.width=1024;floorCanvas.height=768;const fc=floorCanvas.getContext('2d'),fr=random(884);
 function wood(x,y,w,h,colors){fc.save();fc.beginPath();fc.rect(x,y,w,h);fc.clip();fc.fillStyle=colors[0];fc.fillRect(x,y,w,h);for(let j=0;j<12;j++){const yy=y+j*h/12;for(let i=-1;i<6;i++){const xx=x+i*w/5+(j%2)*w/10;fc.fillStyle=colors[Math.floor(fr()*colors.length)];fc.fillRect(xx,yy,w/5,h/12);fc.strokeStyle='rgba(87,57,32,.13)';fc.lineWidth=1.3;fc.strokeRect(xx,yy,w/5,h/12);for(let k=0;k<3;k++){const gy=yy+fr()*h/12;fc.strokeStyle='rgba(103,69,39,.055)';fc.beginPath();fc.moveTo(xx+3,gy);fc.bezierCurveTo(xx+w/15,gy+fr()*3,xx+w/8,gy-3,xx+w/5-4,gy);fc.stroke()}}}fc.restore()}
 function tile(x,y,w,h,colors){const n=8,m=6;for(let j=0;j<m;j++)for(let i=0;i<n;i++){const xx=x+i*w/n,yy=y+j*h/m;fc.fillStyle=colors[(i+j)%colors.length];fc.fillRect(xx,yy,w/n,h/m);fc.strokeStyle='rgba(91,115,126,.14)';fc.lineWidth=2;fc.strokeRect(xx,yy,w/n,h/m);fc.fillStyle='rgba(255,255,255,.12)';fc.fillRect(xx+3,yy+3,w/n-6,2)}}
 wood(0,0,512,384,['#e5c18b','#edce9e','#e9c795','#f0d2a8']);tile(512,0,512,384,['#d5e3e5','#e3edeb','#dce8e8']);wood(0,384,512,384,['#e9d6c3','#eddfd0','#e5cdbb','#f3e1d1']);tile(512,384,512,384,['#c9c9dd','#dcdce8','#d4d6e4']);
 const floorTexture=new T.CanvasTexture(floorCanvas);floorTexture.colorSpace=T.SRGBColorSpace;floorTexture.anisotropy=Math.min(4,renderer.capabilities.getMaxAnisotropy());const floorGeo=new T.PlaneGeometry(24,18),floorMat=new T.MeshStandardMaterial({map:floorTexture,roughness:.88});const floor=new T.Mesh(floorGeo,floorMat);floor.rotation.x=-Math.PI/2;floor.position.y=.035;floor.receiveShadow=true;scene.add(floor);
 const sparkleCanvas=document.createElement('canvas');sparkleCanvas.width=sparkleCanvas.height=32;const sc=sparkleCanvas.getContext('2d');const glow=sc.createRadialGradient(16,16,1,16,16,15);glow.addColorStop(0,'rgba(255,255,255,1)');glow.addColorStop(.35,'rgba(255,255,255,.9)');glow.addColorStop(1,'rgba(255,255,255,0)');sc.fillStyle=glow;sc.fillRect(0,0,32,32);const sparkleTexture=new T.CanvasTexture(sparkleCanvas);
 for(let i=0;i<8;i++){const x=-19+i*5;box(scenery,x,-.035,12,4.8,.1,2.4,0xd1c3ae)}
 mergeStatic(scenery,false);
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
 box(avatar,0,1.34,.285,.5,.13,.055,0xf9fbff);box(avatar,0,1.54,-.29,.56,.37,.15,0x1d9486);box(avatar,0,2.24,.32,.77,.11,.27,0x22bfb2);
 const ring=new T.Mesh(new T.RingGeometry(.96,1,48),new T.MeshBasicMaterial({color:0x27d6b4,transparent:true,opacity:.5,side:T.DoubleSide}));ring.rotation.x=-Math.PI/2;ring.position.y=.06;scene.add(ring);
 const bot=new T.Group();scene.add(bot);cyl(bot,0,.19,0,.42,.45,.24,0x5166ff);cyl(bot,0,.34,0,.3,.3,.08,0xd3e4ff);box(bot,0,.22,.41,.24,.08,.04,0x66ffbc);
 let dirt=[],obstacles=[],last=0,frame=0,elapsed=0,reportTime=0,saveTime=0,angle=.65,zoom=1,done=false,combo=0,comboTime=0,dirtySave=false,lastReport='',remainingCount=0,cachedStats=stats(state.levels),wallX,wallZ;
 const particles=[],particleCount=96,particlePos=new Float32Array(particleCount*3),particleColors=new Float32Array(particleCount*3);const particleGeo=new T.BufferGeometry();particleGeo.setAttribute('position',new T.BufferAttribute(particlePos,3).setUsage(T.DynamicDrawUsage));particleGeo.setAttribute('color',new T.BufferAttribute(particleColors,3).setUsage(T.DynamicDrawUsage));particleGeo.setDrawRange(0,0);const particleMat=new T.PointsMaterial({size:.22,vertexColors:true,transparent:true,opacity:.95,depthWrite:false,map:sparkleTexture,alphaTest:.015});const fx=new T.Points(particleGeo,particleMat);fx.frustumCulled=false;scene.add(fx);
 const staticShadows=new T.Group();scene.add(staticShadows);
 const pos=new T.Vector3(0,0,6),cameraTarget=new T.Vector3(),dir=new T.Vector3(),offset=new T.Vector3(),look=new T.Vector3(0,1,3),velocity=new T.Vector3(),desired=new T.Vector3();let renderedAngle=angle,renderedZoom=zoom;const matrix=new T.Matrix4(),scaleMatrix=new T.Matrix4(),translation=new T.Matrix4(),inverseTranslation=new T.Matrix4(),baseBox=new T.BoxGeometry(1,1,1),baseSphere=new T.SphereGeometry(1,12,8),baseCircle=new T.CircleGeometry(1,18),spotGeometry=new T.CircleGeometry(.47,18),messMaterial=new T.MeshStandardMaterial({roughness:.78}),spotMat=new T.MeshBasicMaterial({color:0xffffff,transparent:true,opacity:.58,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2});let batches=[];
 function clearMeshes(group){for(const o of group.children){if(o.isInstancedMesh)o.dispose();else if(o.isMesh&&o.material===staticMaterial)o.geometry.dispose()}group.clear()}
 function batchMess(){const lists={box:[],sphere:[],spot:[]};messWorld.updateMatrixWorld(true);for(const d of dirt){d.instances=[];for(const o of d.g.children){const type=o===d.spot?'spot':o.geometry.type==='SphereGeometry'?'sphere':'box',p=o.geometry.parameters;let x,y,z;if(type==='spot'){x=y=p.radius;z=1}else if(type==='sphere'){x=y=z=p.radius}else{o.geometry.computeBoundingBox();const b=o.geometry.boundingBox;x=b.max.x-b.min.x;y=b.max.y-b.min.y;z=b.max.z-b.min.z}const base=o.matrixWorld.clone().multiply(new T.Matrix4().makeScale(x,y,z));lists[type].push({d,base,color:type==='spot'?new T.Color(0xa77950):o.material.color.clone()});}}
 messWorld.clear();batches=[];for(const [type,list] of Object.entries(lists)){if(!list.length)continue;const batch=new T.InstancedMesh(type==='box'?baseBox:type==='sphere'?baseSphere:baseCircle,type==='spot'?spotMat:messMaterial,list.length);batch.instanceMatrix.setUsage(T.DynamicDrawUsage);batch.frustumCulled=false;batch.receiveShadow=type!=='spot';batch.castShadow=false;messWorld.add(batch);batches.push(batch);list.forEach((v,i)=>{batch.setColorAt(i,v.color);v.d.instances.push({batch,i,base:v.base})});}for(const d of dirt)updateDirt(d);}
 function updateDirt(d){const size=d.hp>0?.45+.55*d.hp/d.max:0;for(const v of d.instances||[]){matrix.copy(translation.makeTranslation(d.x,.06,d.z)).multiply(scaleMatrix.makeScale(size,size,size)).multiply(inverseTranslation.makeTranslation(-d.x,-.06,-d.z)).multiply(v.base);v.batch.setMatrixAt(v.i,matrix);v.batch.instanceMatrix.needsUpdate=true}}
 function blocked(x,z,pad=.48){return Math.abs(x)>11.65-pad||Math.abs(z)>8.65-pad||obstacles.some(o=>Math.abs(x-o.x)<o.w/2+pad&&Math.abs(z-o.z)<o.d/2+pad)}
 function furniture(x,z,w,d,h,c){obstacles.push({x,z,w,d});blob(staticShadows,x,z,w+.7,d+.7);return box(world,x,h/2,z,w,h,d,c)}
 function sofa(x,z,c){furniture(x,z,3.4,1.5,.6,c);box(world,x,.98,z-.57,3.4,.8,.38,c);for(const a of [-1,1])box(world,x+a*1.5,.7,z,.38,.7,1.5,c);for(const a of [-.9,0,.9])box(world,x+a,.68,z+.06,.85,.15,1.1,0xf5f1e9)}
 function plant(x,z){furniture(x,z,.65,.65,.55,0xe78664);cyl(world,x,.83,z,.06,.09,.7,0x7b9d56);for(let i=0;i<5;i++){const a=i*2.4;const leaf=sphere(world,x+Math.cos(a)*.3,1.05+i*.06,z+Math.sin(a)*.3,.27,0x56b86a);leaf.scale.set(1,1.4,.7)}}
 function build(){clearMeshes(world);clearMeshes(messWorld);for(const g of walls.children)clearMeshes(g);walls.clear();clearMeshes(staticShadows);obstacles=[];dirt=[];particles.length=0;particleGeo.setDrawRange(0,0);combo=0;comboTime=0;done=false;const h=HOUSES[state.house];
 box(world,0,-.14,0,24,.28,18,0xfff0cf);
 // Four open-plan rooms with distinct floors and unobstructed aisles.
 for(const [x,z,c] of [[-6,-4.5,0xf4d9a8],[6,-4.5,0xd9e9e8],[-6,4.5,0xf8dcdf],[6,4.5,0xe0dfef]]){box(world,x,.012,z,11.95,.025,8.95,c)}
 for(let x=-11;x<12;x++)box(world,x,.028,-4.5,.018,.008,8.85,0xc9bca1);
 for(let z=-8;z<9;z++)box(world,6,.029,z,11.9,.008,.022,0xc4c8d0);
 wallZ=new T.Group();wallX=new T.Group();walls.add(wallZ,wallX);box(wallZ,0,1.3,-8.94,24,2.6,.25,h.color);box(wallX,-11.94,1.3,0,.25,2.6,18,h.color);box(wallZ,0,.16,-8.77,24,.25,.1,0xfff8e8);box(wallX,-11.77,.16,0,.1,.25,18,0xfff8e8);
 box(world,0,.12,8.92,24,.24,.16,0xffffff);box(world,11.92,.12,0,.16,.24,18,0xffffff);
 for(const x of [-8,0,8]){box(wallZ,x,1.6,-8.78,3.2,1.55,.12,0xffffff);box(wallZ,x,1.6,-8.7,2.9,1.3,.1,0x90d9fb);box(wallZ,x,1.6,-8.62,.09,1.3,.06,0xffffff);box(wallZ,x,1.6,-8.62,2.9,.09,.06,0xffffff)}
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
 // Extra room details, kept inside the static geometry batch.
 for(const x of [-1,1]){box(world,-7+x*.65,.62,-3.3,.42,.07,.5,0xf9e7b8)}
 box(world,-7,1.04,-3.3,.8,.13,.5,0x45637b);box(world,-7,1.13,-3.3,.75,.04,.46,0xadc9db);
 for(let i=0;i<5;i++){box(world,2.3+i*1.12,.53,-6.62,.025,.12,.055,0xf5f9fd);box(world,2.3+i*1.12,.53,-6.64,.24,.055,.09,0x526c7b)}
 box(world,7,.92,4.4,1.45,.055,.5,0xeee1b8);cyl(world,7,1.08,4.4,.25,.19,.25,0xffffff);sphere(world,7,1.31,4.4,.16,0xeaa671);
 for(const x of [-9,-7])box(wallZ,x,2.1,-8.65,.7,.7,.08,0xb79c79);
 for(let i=0;i<7;i++)box(world,1.5,.069,5.15+i*.28,3.3,.008,.018,0xd7efe4);
 mergeStatic(world);mergeStatic(wallZ,false);mergeStatic(wallX,false);staticShadows.updateMatrixWorld(true);const shadows=staticShadows.children.slice();if(shadows.length){const batch=new T.InstancedMesh(shadowGeo,shadowMat,shadows.length);shadows.forEach((o,i)=>batch.setMatrixAt(i,o.matrixWorld));staticShadows.clear();staticShadows.add(batch)}
 const rng=random(12345+state.serial*7919+state.house*129);let points=[];
 for(let i=0;i<h.count;i++){let x,z,attempt=0;do{x=(rng()-.5)*22;z=(rng()-.5)*16;attempt++}while(attempt<300&&(blocked(x,z,.3)||points.some(p=>Math.hypot(p.x-x,p.z-z)<.8)));if(blocked(x,z,.3))continue;points.push({x,z});const type=Math.floor(rng()*4),hp=h.hp*(.75+rng()*.5),g=new T.Group();g.position.set(x,.06,z);messWorld.add(g);
 const spot=new T.Mesh(spotGeometry,spotMat);spot.rotation.x=-Math.PI/2;g.add(spot);
 if(type===0){for(let j=0;j<4;j++){const m=sphere(g,(rng()-.5)*.48,.13+rng()*.12,(rng()-.5)*.48,.13+rng()*.1,0x8d694e);m.scale.y=.62}}
 if(type===1){const m=box(g,0,.17,0,.28,.26,.57,0x77a5eb);m.rotation.z=.3;box(g,0,.32,.19,.25,.09,.15,0xe7f4ff)}
 if(type===2){for(let j=0;j<3;j++){const m=box(g,(rng()-.5)*.4,.08+j*.07,(rng()-.5)*.35,.32,.09,.35,0xfff5d8);m.rotation.y=rng()*6}}
 if(type===3){sphere(g,0,.25,0,.27,0x586070);sphere(g,.04,.49,0,.1,0x394550)}
 const initial=Array.isArray(state.remaining)&&Number.isFinite(state.remaining[i])?Math.max(0,Math.min(hp,state.remaining[i])):hp;
 g.visible=initial>0;dirt.push({g,hp:initial,max:hp,index:i,x,z,spot});
 }
 // Keep placement indexes stable even on an unusually crowded map.
 batchMess();remainingCount=dirt.filter(d=>d.hp>0).length;state.remaining=Array(h.count).fill(0);for(const d of dirt)state.remaining[d.index]=d.hp;pos.set(0,0,6);velocity.set(0,0,0);bot.position.set(1,0,6);done=remainingCount===0;renderer.shadowMap.needsUpdate=true;dirtySave=true;emit(true);
 }
 function emit(force=false){const near=nearest(pos.x,pos.z,cachedStats.range),target=near?Math.round(near.hp/near.max*50)/50:null;const key=[state.cash,state.cleaned,state.jobs,state.serial,remainingCount,done,combo,target,...Object.values(state.levels),quality,fps,calls,resolution.toFixed(2)].join('|');if(!force&&!qualityDirty&&key===lastReport)return;qualityDirty=false;lastReport=key;report({...state,levels:{...state.levels},left:remainingCount,total:dirt.length,done,combo,target,fps,calls,quality,resolution,shadow:renderer.shadowMap.enabled});}
 function flush(){if(dirtySave){save(state);dirtySave=false}}
 function burst(x,z){for(let i=0;i<12&&particles.length<particleCount;i++){particles.push({x,y:.3,z,vx:(Math.random()-.5)*3.8,vy:1.7+Math.random()*2.2,vz:(Math.random()-.5)*3.8,life:.68,color:i%3})}}
 function clean(d,amount){if(!d||d.hp<=0)return;d.hp=Math.max(0,d.hp-amount);state.remaining[d.index]=d.hp;dirtySave=true;updateDirt(d);if(d.hp>0)return;remainingCount--;const h=HOUSES[state.house];combo=comboTime>0?combo+1:1;comboTime=3.2;const gain=Math.ceil(h.pay*cachedStats.pay*(1+Math.min(.5,(combo-1)*.025)));state.cash+=gain;state.cleaned++;burst(d.x,d.z);notify('+$'+gain+(combo>=5?' • '+combo+'x combo!':''));if(remainingCount===0){done=true;state.jobs++;const bonus=Math.ceil(h.bonus*cachedStats.pay);state.cash+=bonus;notify('HOUSE COMPLETE! +$'+bonus);flush()}emit(true)}
 function nearest(x,z,range=Infinity){let best=null,min=range*range;for(const d of dirt){if(d.hp<=0)continue;const dx=d.x-x,dz=d.z-z,dist=dx*dx+dz*dz;if(dist<min){min=dist;best=d}}return best}
 function tick(t){const raw=(t-(last||t))/1000,dt=Math.min(.10,raw);last=t;adapt(raw);elapsed+=dt;const k=input.current,s=cachedStats;
 if(k.q)angle+=dt*1.6;if(k.e)angle-=dt*1.6;angle+=k.turn||0;k.turn=0;zoom=Math.max(.66,Math.min(1.55,zoom+(k.zoom||0)));k.zoom=0;renderedAngle+=(angle-renderedAngle)*(1-Math.exp(-dt*15));renderedZoom+=(zoom-renderedZoom)*(1-Math.exp(-dt*12));
 const f=(k.w||k.up?1:0)-(k.s||k.down?1:0),r=(k.d||k.right?1:0)-(k.a||k.left?1:0);
 dir.set(r*Math.cos(renderedAngle)-f*Math.sin(renderedAngle),0,-r*Math.sin(renderedAngle)-f*Math.cos(renderedAngle));desired.copy(dir).normalize().multiplyScalar(s.speed);velocity.lerp(desired,1-Math.exp(-dt*22));if(velocity.lengthSq()<.01)velocity.set(0,0,0);const walking=velocity.lengthSq()>.03;
 if(walking){const n=Math.max(1,Math.ceil(dt/.0167)),step=dt/n;for(let i=0;i<n;i++){const dx=velocity.x*step,dz=velocity.z*step;if(!blocked(pos.x+dx,pos.z))pos.x+=dx;else velocity.x=0;if(!blocked(pos.x,pos.z+dz))pos.z+=dz;else velocity.z=0}if(dir.lengthSq()>.01){const target=Math.atan2(dir.x,dir.z);avatar.rotation.y+=Math.atan2(Math.sin(target-avatar.rotation.y),Math.cos(target-avatar.rotation.y))*(1-Math.exp(-dt*17))}}
 avatar.position.copy(pos);avatarShadow.position.set(pos.x,.057,pos.z);const swing=walking?Math.sin(elapsed*13)*.48*Math.min(1,velocity.length()/s.speed):0;leftLeg.rotation.x=swing;rightLeg.rotation.x=-swing;leftArm.rotation.x=-swing;avatar.position.y=walking?Math.abs(Math.sin(elapsed*13))*.05:0;
 const d=nearest(pos.x,pos.z,s.range);const cleaning=!done&&d&&(k.auto||k.space||k.clean);rightArm.rotation.x=cleaning?-.65+Math.sin(elapsed*18)*.45:swing*.5;mop.rotation.z=cleaning?Math.sin(elapsed*16)*.22:0;ring.position.set(pos.x,.065,pos.z);ring.scale.setScalar(s.range);ring.material.opacity=cleaning?.75:.25;
 if(cleaning)clean(d,s.power*dt);
 bot.visible=botShadow.visible=s.bot>0;botShadow.position.set(bot.position.x,.057,bot.position.z);if(s.bot&&!done){const target=nearest(bot.position.x,bot.position.z);if(target){const dx=target.x-bot.position.x,dz=target.z-bot.position.z,dist=Math.hypot(dx,dz);if(dist>.5){const move=Math.min(dist,dt*(3+state.levels.bot*.3));bot.position.x+=dx/dist*move;bot.position.z+=dz/dist*move;bot.rotation.y=Math.atan2(dx,dz)}else clean(target,s.bot*dt)}}
 if(comboTime>0){comboTime-=dt;if(comboTime<=0)combo=0}
 for(let i=particles.length-1;i>=0;i--){const p=particles[i];p.life-=dt;p.vy-=dt*6;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;if(p.life<=0){particles[i]=particles[particles.length-1];particles.pop()}}for(let i=0;i<particles.length;i++){const p=particles[i],j=i*3;particlePos[j]=p.x;particlePos[j+1]=Math.max(.1,p.y);particlePos[j+2]=p.z;particleColors[j]=p.color===0?1:.3;particleColors[j+1]=.9;particleColors[j+2]=p.color===0?.25:1}particleGeo.setDrawRange(0,particles.length);if(particles.length){particleGeo.attributes.position.needsUpdate=true;particleGeo.attributes.color.needsUpdate=true}
 cameraTarget.set(pos.x*.84+velocity.x*.12,1.1,pos.z*.84+velocity.z*.12);look.lerp(cameraTarget,1-Math.exp(-dt*10));offset.set(Math.sin(renderedAngle)*14*renderedZoom,16*renderedZoom,Math.cos(renderedAngle)*14*renderedZoom);camera.position.copy(look).add(offset);camera.lookAt(look);wallX.visible=Math.sin(renderedAngle)>-.1;wallZ.visible=Math.cos(renderedAngle)>-.1;
 reportTime+=dt;saveTime+=dt;if(reportTime>.10){reportTime=0;emit()}if(saveTime>2){saveTime=0;flush()}renderer.render(scene,camera);frame=requestAnimationFrame(tick)
 }
 function resize(){const w=host.clientWidth,h=host.clientHeight;if(!w||!h)return;renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix()}
 const observer=new ResizeObserver(resize);observer.observe(host);resize();camera.position.set(11,19,14);build();applyQuality(quality,true);avatar.traverse(o=>{if(o.isMesh)o.castShadow=false});bot.traverse(o=>{if(o.isMesh)o.castShadow=false});window.addEventListener('pagehide',flush);document.addEventListener('visibilitychange',flush);frame=requestAnimationFrame(tick);
 return {quality(mode){if(['auto','high','fast'].includes(mode)){applyQuality(mode);emit(true)}},buy(key){if(purchase(state,key)){cachedStats=stats(state.levels);dirtySave=true;notify('UPGRADE PURCHASED!');emit(true);flush()}},job(i){if(!done||!HOUSES[i]||state.jobs<HOUSES[i].unlock)return;state.house=i;state.serial++;state.remaining=null;build();flush()},destroy(){cancelAnimationFrame(frame);observer.disconnect();window.removeEventListener('pagehide',flush);document.removeEventListener('visibilitychange',flush);flush();clearMeshes(world);clearMeshes(messWorld);clearMeshes(scenery);clearMeshes(staticShadows);for(const group of walls.children)clearMeshes(group);walls.clear();for(const g of geometries.values())g.dispose();for(const m of mats.values())m.dispose();for(const g of [ring.geometry,shadowGeo,baseBox,baseSphere,baseCircle,spotGeometry,particleGeo])g.dispose();for(const m of [ring.material,staticMaterial,shadowMat,messMaterial,spotMat,particleMat])m.dispose();shadowTexture.dispose();sparkleTexture.dispose();floorTexture.dispose();floorGeo.dispose();floorMat.dispose();sun.shadow.dispose();renderer.dispose();renderer.domElement.remove()}}
}
