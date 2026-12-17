// Tiny original synthesized sound effects, no downloads or audio dependencies.
export function createAudio(){
 let ctx=null,enabled=true,lastSweep=0,lastStep=0;
 try{enabled=localStorage.getItem('clean-sound')!=='off'}catch{}
 function unlock(){if(!enabled)return;try{if(!ctx){const C=window.AudioContext||window.webkitAudioContext;if(!C)return;ctx=new C()}if(ctx.state==='suspended')ctx.resume().catch(()=>{})}catch{}}
 function tone(freq,duration,volume=.035,type='sine',delay=0,end=freq){if(!enabled||!ctx||ctx.state!=='running')return;const t=ctx.currentTime+delay,o=ctx.createOscillator(),g=ctx.createGain();o.type=type;o.frequency.setValueAtTime(freq,t);o.frequency.exponentialRampToValueAtTime(Math.max(25,end),t+duration);g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(volume,t+.012);g.gain.exponentialRampToValueAtTime(.0001,t+duration);o.connect(g);g.connect(ctx.destination);o.start(t);o.stop(t+duration+.02)}
 function sound(name){if(!enabled||!ctx)return;const t=ctx.currentTime;if(name==='step'){if(t-lastStep<.25)return;lastStep=t;tone(125,.09,.018,'triangle',0,64)}else if(name==='sweep'){if(t-lastSweep<.24)return;lastSweep=t;tone(410,.15,.012,'triangle',0,160)}else if(name==='coin'){tone(880,.13,.055);tone(1320,.18,.04,'sine',.065)}else if(name==='upgrade'){[440,550,660,880].forEach((f,i)=>tone(f,.16,.045,'triangle',i*.065))}else if(name==='level'){[523,659,784,1047,1319].forEach((f,i)=>tone(f,.28,.05,'triangle',i*.12))}else if(name==='click')tone(480,.09,.025,'triangle',0,330)}
 return {unlock,sound,get enabled(){return enabled},toggle(){enabled=!enabled;try{localStorage.setItem('clean-sound',enabled?'on':'off')}catch{}if(enabled){unlock();sound('click')}return enabled},destroy(){if(ctx)ctx.close().catch(()=>{})}};
}
