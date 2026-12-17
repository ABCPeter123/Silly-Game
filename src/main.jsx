import React,{useEffect,useRef,useState} from 'react';
import {createRoot} from 'react-dom/client';
import {getHouse,UPGRADES,load,cost,stats,money,passiveRate} from './game.js';
import {createGame} from './scene.js';
import './style.css';

function App(){
 const host=useRef(null),engine=useRef(null),initial=useRef(null),input=useRef({auto:true,turn:0,zoom:0}),drag=useRef(null),toastTimer=useRef(null);
 if(!initial.current)initial.current=load();
 const [view,setView]=useState(()=>({...initial.current,left:getHouse(initial.current.level).count,total:getHouse(initial.current.level).count,done:false,combo:0,target:null}));
 const [shop,setShop]=useState(false),[auto,setAuto]=useState(true),[toast,setToast]=useState(''),[error,setError]=useState(''),[offlineOpen,setOfflineOpen]=useState(()=>initial.current.offlineEarned>=1);
 function notify(message){setToast(message);clearTimeout(toastTimer.current);toastTimer.current=setTimeout(()=>setToast(''),1700)}
 useEffect(()=>{
 const keys={KeyW:'w',KeyA:'a',KeyS:'s',KeyD:'d',ArrowUp:'up',ArrowDown:'down',ArrowLeft:'left',ArrowRight:'right',Space:'space',KeyQ:'q',KeyE:'e'};
 const down=e=>{engine.current?.unlockAudio();if(keys[e.code]){e.preventDefault();input.current[keys[e.code]]=true}if(e.code==='KeyB'&&!e.repeat)setShop(v=>!v)};
 const up=e=>{if(keys[e.code])input.current[keys[e.code]]=false};
 const blur=()=>{for(const key of Object.values(keys))input.current[key]=false;input.current.clean=false};
 window.addEventListener('keydown',down);window.addEventListener('keyup',up);window.addEventListener('blur',blur);
 try{engine.current=createGame(host.current,initial.current,setView,notify,input)}catch(e){setError('3D could not start. Enable WebGL / hardware acceleration and reload. '+e.message)}
 return()=>{engine.current?.destroy();window.removeEventListener('keydown',down);window.removeEventListener('keyup',up);window.removeEventListener('blur',blur);clearTimeout(toastTimer.current)}
 },[]);
 const h=getHouse(view.level),s=stats(view.levels),progress=view.total?Math.round(100*(view.total-view.left)/view.total):0;
 const toggleAuto=()=>{input.current.auto=!input.current.auto;setAuto(input.current.auto)};
 const hold=(key)=>({onPointerDown:e=>{e.preventDefault();e.currentTarget.setPointerCapture(e.pointerId);input.current[key]=true},onPointerUp:()=>input.current[key]=false,onPointerCancel:()=>input.current[key]=false,onLostPointerCapture:()=>input.current[key]=false});
 return <main onPointerDownCapture={()=>engine.current?.unlockAudio()}>
 <div className="world" ref={host} onContextMenu={e=>e.preventDefault()} onPointerDown={e=>{if(e.button===2){drag.current=e.clientX;e.currentTarget.setPointerCapture(e.pointerId)}else{input.current.clean=true;e.currentTarget.setPointerCapture(e.pointerId)}}} onPointerMove={e=>{if(drag.current!==null){input.current.turn=(input.current.turn||0)+(drag.current-e.clientX)*.009;drag.current=e.clientX}}} onPointerUp={()=>{drag.current=null;input.current.clean=false}} onPointerCancel={()=>{drag.current=null;input.current.clean=false}} onPointerLeave={()=>{input.current.clean=false}} onWheel={e=>{input.current.zoom=(input.current.zoom||0)+e.deltaY*.0006}}/>
 <header className="brand"><div className="logo">🧽</div><div><strong>CLEAN THE HOUSE!</strong><small>SIMULATOR • LEVEL {view.level}</small></div></header>
 <section className="wallet panel"><span>💵 CASH</span><b>${money(view.cash)}</b><small>⭐ {money(view.cleaned)} messes cleaned</small><div className="passive">+$ {(view.rate??passiveRate(view)).toFixed(2)}/sec <span>PASSIVE</span></div></section>
 <section className="job panel"><div className="eyebrow">LEVEL {view.level} / ∞</div><h2>{h.name}</h2><div className="progress"><i style={{width:progress+'%'}}/></div><div className="progress-label"><b>{progress}% CLEAN</b><span>{view.total-view.left}/{view.total} messes</span></div><small>Completion bonus: ${money(Math.ceil(h.bonus*s.pay))}</small></section>
 <div className="actions"><button className="shop-button" onClick={()=>setShop(v=>!v)}>🛒 <b>UPGRADES</b><small> B</small></button><button className={'auto-button '+(auto?'on':'')} onClick={toggleAuto}>🧹 AUTO CLEAN: {auto?'ON':'OFF'}</button><div className="mini panel">🏆 {view.jobs} jobs done</div><button className="sound-button" onClick={()=>engine.current?.toggleAudio()}>{view.sound===false?'🔇 SOUND OFF':'🔊 SOUND ON'}</button><div className="graphics panel"><label htmlFor="quality">GRAPHICS</label><select id="quality" value={view.quality||'auto'} onChange={e=>engine.current?.quality(e.target.value)}><option value="auto">Auto</option><option value="high">High quality</option><option value="fast">Performance</option></select><small>{view.fps??'–'} FPS · {view.calls??'–'} draw calls</small></div></div>
 {offlineOpen&&<aside className="offline panel" role="status"><div className="eyebrow">WELCOME BACK!</div><b>+$ {money(initial.current.offlineEarned)}</b><small>Your cleaning company earned this while you were away. Cash has already been added.</small><button onClick={()=>setOfflineOpen(false)}>NICE!</button></aside>}
 {view.combo>=2&&<div className="combo">🔥 {view.combo} CLEAN STREAK!</div>}
 {toast&&<div className="toast" role="status">{toast}</div>}
 <div className="bottom"><div className="help panel"><b>WASD / ARROWS</b> Move <span>·</span> <b>SPACE</b> Clean <span>·</span> <b>Q / E</b> Rotate <span>·</span> <b>SCROLL</b> Zoom</div>{view.target!==null&&!view.done&&<div className="target panel"><b>🫧 CLEANING TARGET</b><div className="progress"><i style={{width:(1-view.target)*100+'%'}}/></div></div>}</div>
 <div className="touch"><div className="dpad"><button className="up" {...hold('w')}>▲</button><button className="left" {...hold('a')}>◀</button><button className="down" {...hold('s')}>▼</button><button className="right" {...hold('d')}>▶</button></div><div className="touch-right"><button {...hold('q')}>↶</button><button {...hold('e')}>↷</button><button className="clean-touch" {...hold('space')}>🧹 CLEAN</button></div></div>
 {shop&&<aside className="shop panel"><div className="shop-head"><div><div className="eyebrow">GET RICH CLEANING</div><h2>Upgrade Shop</h2></div><button className="close" onClick={()=>setShop(false)}>×</button></div><div className="shop-list">{UPGRADES.map(u=>{const l=view.levels[u.key],price=cost(u,l);return <article key={u.key}><div className="upgrade-icon">{u.icon}</div><div className="upgrade-copy"><b>{u.name}</b><small>{u.desc}</small><span>LEVEL {l}</span></div><button disabled={view.cash<price} onClick={()=>engine.current?.buy(u.key)}>{'$'+money(price)}</button></article>})}</div><div className="shop-foot">Cleaning {s.power.toFixed(1)}/s · Tips ×{s.pay.toFixed(2)} · Robot {s.bot.toFixed(1)}/s · Passive ${(view.rate??passiveRate(view)).toFixed(2)}/s</div></aside>}
 {view.done&&<div className="modal-back"><section className="complete panel"><div className="trophy">🏆</div><h1>LEVEL {view.level} COMPLETE!</h1><p>You've cleaned {h.name}. Your cleaning company keeps earning while you're away.</p><div className="next-preview"><div className="eyebrow">NEXT UP • LEVEL {view.level+1}</div><h2>{getHouse(view.level+1).name}</h2><span>{getHouse(view.level+1).count} messes · ${money(getHouse(view.level+1).pay)} per mess</span></div><button className="next-level" onClick={()=>{setShop(false);engine.current?.job()}}>NEXT LEVEL ➜</button><button className="upgrade-link" onClick={()=>setShop(v=>!v)}>🛒 Buy upgrades before the next job</button></section></div>}
 {error&&<div className="error panel"><h2>Unable to load the 3D world</h2><p>{error}</p><button onClick={()=>location.reload()}>Reload</button></div>}
 </main>
}
createRoot(document.getElementById('root')).render(<App/>);
