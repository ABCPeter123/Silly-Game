local Economy = {}
Economy.Themes = {
 {"Cozy Cottage","home",0xffe0b8,0x58bba8},{"Bubble Café","cafe",0xffd5d8,0xe78b91},
 {"Pixel Arcade","arcade",0x665ca0,0x7469ec},{"Sunny Office","office",0xc8e8f2,0x6c9abf},
 {"Greasy Garage","garage",0xa6b8c1,0xecad51},{"Garden Conservatory","garden",0xc1e4bf,0x6bb77b},
 {"Power Gym","gym",0xb9d6ee,0xef776a},{"Grand Hotel","hotel",0xf9e4b5,0xa38bd0},
 {"Beach Club","beach",0xfce2b4,0x36b8c6},{"Space Museum","museum",0xb6c8eb,0x7586eb}
}
Economy.FloorHeight=22
Economy.SectorFloors=256
function Economy.floorY(level) return 25+((level-1)%Economy.SectorFloors)*Economy.FloorHeight end
function Economy.milestone(level) return level%5==0 end
function Economy.contract(level,count)
 local target=math.max(1,math.floor(count*.5))
 return {target=target, reward=math.ceil(30*(1+(level-1)*.1)^2.25)}
end
Economy.Upgrades = {
 {key="power",name="Mega mop",desc="Clean faster",base=35,step=1.5,curve=2.1},
 {key="speed",name="Speedy shoes",desc="Move faster",base=50,step=1.35,curve=2.2},
 {key="range",name="Big bubbles",desc="Wider cleaning radius",base=65,step=1.4,curve=2.2},
 {key="pay",name="Better tips",desc="More cash per mess",base=90,step=1.6,curve=2.25},
 {key="bot",name="Robot vacuum",desc="Automatically cleans",base=150,step=1.7,curve=2.25},
 {key="business",name="Cleaning company",desc="Earn even while offline",base=120,step=1.9,curve=2.35},
 {key="sweep",name="Power sweep",desc="Stronger charged area clean",base=75,step=1.45,curve=2.1}
}
function Economy.house(level)
 local l=math.max(1,math.floor(level));local tier=math.floor((l-1)/#Economy.Themes);local t=Economy.Themes[(l-1)%#Economy.Themes+1];local scale=1+(l-1)*.10
 return {level=l,tier=tier,name=t[1]..(tier>0 and " - "..(tier+1) or ""),kind=t[2],color=t[3],accent=t[4],count=math.min(108,24+math.floor((l-1)*3.2)),hp=scale^1.65,pay=math.ceil(8*scale^2.25),bonus=math.ceil(80*scale^2.65),width=24+math.min(8,math.floor((l-1)/5)*2),depth=18+math.min(6,math.floor((l-1)/7)*2),seed=(l%2147483647)*7919%2147483647}
end
function Economy.fresh(now)
 return {version=1,cash=0,cleaned=0,jobs=0,level=1,levels={power=0,speed=0,range=0,pay=0,bot=0,business=0,sweep=0},updatedAt=now,passiveEarned=0,charge=0,contractPaid=false,bestCombo=0}
end
function Economy.cost(u,l) return math.ceil(u.base*(1+u.step*l)^u.curve) end
function Economy.stats(l)
 return {power=2.2*(1+.52*l.power)^1.6,speed=19+18*(1-math.exp(-l.speed*.11)),range=(1.7+6*(1-math.exp(-l.range*.085)))*3,pay=1+l.pay*.35,bot=l.bot>0 and .55*(1+.65*(l.bot-1))^1.65 or 0,sweep=2.2*(1+.42*(l.sweep or 0))^1.6,sweepRadius=12+math.min(16,(l.sweep or 0)*.7)}
end
function Economy.rate(s) return .25+s.jobs*.18+1.1*s.levels.business^1.45 end
function Economy.accrue(s,now)
 local dt=math.max(0,now-s.updatedAt);local gain=Economy.rate(s)*dt
 s.cash+=gain;s.passiveEarned+=gain;s.updatedAt=math.max(s.updatedAt,now);return gain
end
function Economy.purchase(s,key,now)
 Economy.accrue(s,now)
 for _,u in ipairs(Economy.Upgrades) do
  if u.key==key then local cost=Economy.cost(u,s.levels[key]);if s.cash<cost or cost==math.huge then return false end;s.cash-=cost;s.levels[key]+=1;return true end
 end
 return false
end
function Economy.normalize(raw,now)
 local s=Economy.fresh(now)
 local function num(v,default,min) if type(v)~="number" or v~=v or math.abs(v)==math.huge then return default end;return math.max(min,v) end
 if type(raw)~="table" then return s end
 for _,k in ipairs({"cash","passiveEarned"}) do s[k]=num(raw[k],0,0) end
 for _,k in ipairs({"cleaned","jobs","level"}) do s[k]=math.floor(num(raw[k],s[k],s[k])) end
 if type(raw.levels)=="table" then for k in pairs(s.levels) do s.levels[k]=math.floor(num(raw.levels[k],0,0)) end end
 s.updatedAt=num(raw.updatedAt,now,0)
 if type(raw.remaining)=="table" then s.remaining={};for i=1,Economy.house(s.level).count do s.remaining[i]=num(raw.remaining[i],-1,-1) end end
 s.completed=raw.completed==true;s.contractPaid=raw.contractPaid==true;s.charge=math.clamp(num(raw.charge,0,0),0,100);s.bestCombo=math.floor(num(raw.bestCombo,0,0))
 return s
end
return Economy
