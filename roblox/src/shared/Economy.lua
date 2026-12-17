local Economy = {}
Economy.Themes = {
 {"Cozy Cottage","home",0xffe0b8,0x58bba8},{"Bubble Café","cafe",0xffd5d8,0xe78b91},
 {"Pixel Arcade","arcade",0x665ca0,0x7469ec},{"Sunny Office","office",0xc8e8f2,0x6c9abf},
 {"Greasy Garage","garage",0xa6b8c1,0xecad51},{"Garden Conservatory","garden",0xc1e4bf,0x6bb77b},
 {"Power Gym","gym",0xb9d6ee,0xef776a},{"Grand Hotel","hotel",0xf9e4b5,0xa38bd0},
 {"Beach Club","beach",0xfce2b4,0x36b8c6},{"Space Museum","museum",0xb6c8eb,0x7586eb}
}
Economy.FloorHeight=13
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
 return {level=l,tier=tier,name=t[1]..(tier>0 and " - "..(tier+1) or ""),kind=t[2],color=t[3],accent=t[4],count=math.min(108,24+math.floor((l-1)*3.2)),hp=scale^1.85,pay=math.ceil(8*scale^2.25),bonus=math.ceil(80*scale^2.65),width=24+math.min(8,math.floor((l-1)/5)*2),depth=18+math.min(6,math.floor((l-1)/7)*2),seed=(l%2147483647)*7919%2147483647}
end
Economy.Weapons={
 {id="mop",name="Classic Mop",rarity="Starter",power=1,color=0x57ceb4,weight=0},
 {id="foam",name="Foam Blaster",rarity="Common",power=1.35,color=0x8ad9f4,weight=50},
 {id="vortex",name="Vortex Vacuum",rarity="Uncommon",power=1.8,color=0x68dda2,weight=30},
 {id="plasma",name="Plasma Scrubber",rarity="Rare",power=2.5,color=0xa897f5,weight=15},
 {id="solar",name="Solar Hammer",rarity="Epic",power=3.5,color=0xffae55,weight=4},
 {id="nova",name="Nova Cannon",rarity="Legendary",power=5,color=0xffdf72,weight=1}
}
function Economy.modifier(level)
 if level==1 then return {name="Training floor",power=1.2,pay=1} end
 if level%5==0 then return {name="Boss floor",power=1,pay=1.2} end
 local modes={{name="Deep clean",power=.75,pay=1.5},{name="Quick clean",power=1.45,pay=1},{name="Premium contract",power=1,pay=1.35},{name="Precision work",power=.9,pay=1.25}}
 return modes[(level-2)%#modes+1]
end
function Economy.weapon(id) for _,w in ipairs(Economy.Weapons) do if w.id==id then return w end end;return Economy.Weapons[1] end
Economy.Pets={
 {id="bubble",name="Bubble Buddy",wins=1,color=0x82f2c2,desc="+15% power"},
 {id="mint",name="Mint Fox",wins=3,color=0xffc978,desc="+25% mess cash"},
 {id="spark",name="Spark Bat",wins=5,color=0xc4a2ff,desc="+35% sweep charge"}
}
function Economy.pet(s)
 for _,pet in ipairs(Economy.Pets) do
  if pet.id==(s.pet or "bubble") and s.bossWins>=pet.wins then return pet end
 end
 return nil
end
function Economy.evolution(powerLevel)
 local thresholds={0,3,8,15,25}
 local names={"Apprentice","Twin Brush","Turbo","Arc Reactor","Starforge"}
 local tier=1
 for i,threshold in ipairs(thresholds) do if powerLevel>=threshold then tier=i end end
 return tier,names[tier],thresholds[tier+1]
end
function Economy.weaponPower(s) return (Economy.pet(s) and Economy.pet(s).id=="bubble" and 1.15 or 1)*Economy.weapon(s.equipped).power*(1+.12*math.max(0,(s.inventory[s.equipped] or 1)-1)) end
function Economy.roll(s,value)
 if s.tokens<3 or type(value)~="number" or value<1 or value>100 then return nil end
 s.tokens-=3;local total=0
 for _,w in ipairs(Economy.Weapons) do total+=w.weight;if w.weight>0 and value<=total then s.inventory[w.id]=(s.inventory[w.id] or 0)+1;return w end end
 return nil
end
function Economy.boss(level)
 local names={"Dust Titan","Slime Overlord","Rust Golem","Neon Wraith","Cosmic Grime"}
 local n=math.floor(level/5);return {name=names[(n-1)%#names+1],hp=math.ceil(38*(1+(level-1)*.10)^1.95),reward=math.ceil(140*(1+(level-1)*.10)^2.25),color=({0xa87b62,0x72cf9c,0xd99970,0xa697ef,0x72bce8})[(n-1)%5+1],radius=({9,11,8,13,10})[(n-1)%5+1],windup=({1.1,1.45,.9,1.6,1.2})[(n-1)%5+1],cooldown=({3.4,3.8,2.6,4.1,3.0})[(n-1)%5+1]}
end
-- Repeatable draft. Reconnecting restores the same pair and locked choice.
Economy.perks = {"Jet +35% power","Mint +45% cash","Surge 2x charge","Wide +4 reach","Spark 20% crit"}
function Economy.offer(level)
 local a=(level*7+math.floor(level/3))%5+1
 local b=(a+(level*3+math.floor(level/5))%4)%5+1
 return a,b
end
function Economy.mastery(wins)
 return 1+.08*math.sqrt(wins)
end
function Economy.armor(level)
 return math.min(.52,.018*math.max(0,level-2))
end
function Economy.attack(level,turn,rage)
 local tier=math.floor(level/5)
 local pattern=({"blast","mark","lane","cross","mark"})[(tier-1)%5+1]
 if turn%2==0 then pattern=rage and "cross" or (pattern=="blast" and "mark" or "blast") end
 if rage and turn%3==0 then pattern="lane" end
 local info=Economy.boss(level)
 local speed=math.min(.25,.015*(tier-1))+(rage and .12 or 0)
 return pattern,math.max(1.05,info.windup+.32-speed),math.max(1.45,info.cooldown*(1-speed))
end
function Economy.fresh(now)
 return {version=1,cash=0,cleaned=0,jobs=0,level=1,levels={power=0,speed=0,range=0,pay=0,bot=0,business=0,sweep=0},updatedAt=now,passiveEarned=0,charge=0,contractPaid=false,bestCombo=0,tokens=0,inventory={mop=1},equipped="mop",bossHp=nil,bossWins=0}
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
 s.tokens=math.floor(num(raw.tokens,0,0));s.bossWins=math.floor(num(raw.bossWins,0,0))
 if type(raw.inventory)=="table" then for _,w in ipairs(Economy.Weapons) do local n=math.floor(num(raw.inventory[w.id],0,0));if n>0 then s.inventory[w.id]=n end end end
 if type(raw.equipped)=="string" and s.inventory[raw.equipped] then s.equipped=raw.equipped end
 local a,b=Economy.offer(s.level)
 if raw.perk==a or raw.perk==b then s.perk=raw.perk end
 for _,pet in ipairs(Economy.Pets) do if raw.pet==pet.id and s.bossWins>=pet.wins then s.pet=pet.id end end
 if type(raw.bossHp)=="number" then s.bossHp=num(raw.bossHp,0,0) end
 return s
end
return Economy
