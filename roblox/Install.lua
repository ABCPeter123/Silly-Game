-- Run the complete installer in Roblox Studio Command Bar, in edit mode.
assert(not game:GetService("RunService"):IsRunning(),"Stop Play before installing.")
local function folder(parent,name)
 local old=parent:FindFirstChild(name);if old then old:Destroy() end
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local shared=folder(game:GetService("ReplicatedStorage"),"CleanShared")
local server=folder(game:GetService("ServerScriptService"),"CleanServer")
local client=folder(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"),"CleanClient")
local function add(parent,class,name,source)
 local s=Instance.new(class);s.Name=name;s.Source=source;s.Parent=parent
end
local demo=folder(workspace,"StudioPreview")
local function make(parent,class,name,x,y,z,w,h,d,r,g,b)
 local p=Instance.new(class);p.Name=name;p.Anchored=true;p.Position=Vector3.new(x,y,z);p.Size=Vector3.new(w,h,d);p.Color=Color3.fromRGB(r,g,b);p.Parent=parent;return p
end
local lobby=workspace:FindFirstChild("LoadingLobby")
if not lobby then lobby=make(workspace,"SpawnLocation","LoadingLobby",0,12,-180,50,1,50,110,190,150) end
lobby.Neutral=true;lobby.Duration=0
make(demo,"Part","Floor",0,-0.5,0,72,1,54,233,205,167)
make(demo,"Part","BackWall",0,3,-26.8,72,6,0.5,255,224,184)
make(demo,"Part","LeftWall",-35.8,3,0,0.5,6,54,255,224,184)
make(demo,"Part","Rug",0,0.08,4,13,0.15,9,126,203,187)
make(demo,"Part","Sofa",-21,0.9,-18,10.5,1.8,4.8,88,187,168)
make(demo,"Part","SofaBack",-21,2.9,-20,10.5,2.4,1.2,88,187,168)
make(demo,"Part","CoffeeTable",-21,1.4,-10,6.6,0.5,3.6,186,139,102)
make(demo,"Part","Bed",-24,1.3,12,9.6,2.6,12,145,166,235)
make(demo,"Part","Pillows",-24,2.9,8,7.5,0.9,2.5,255,247,232)
make(demo,"Part","Kitchen",15,1.5,-21,20.4,3,4.2,133,179,192)
make(demo,"Part","KitchenTop",15,3.15,-21,20.6,0.3,4.4,255,243,226)
make(demo,"Part","Table",21,2.5,12,7.8,0.6,4.8,180,138,102)
make(demo,"Part","TableLeg",21,1.1,12,1.2,2.2,1.2,180,138,102)
make(demo,"Part","TV",-10,2.7,-20,5.4,2.8,0.5,52,66,89)
make(demo,"Part","TVScreen",-10,2.7,-19.7,4.8,2.3,0.12,138,211,235)
make(demo,"Part","Window",-24,4,-26.4,8,3,0.2,152,217,239)
make(demo,"Part","Window",0,4,-26.4,8,3,0.2,152,217,239)
make(demo,"Part","Window",24,4,-26.4,8,3,0.2,152,217,239)
make(demo,"Part","Mess",-27,0.45,-19,1.25,0.9,1.3,148,118,87)
make(demo,"Part","Mess",-10,0.45,-8,1.25,0.9,1.3,117,171,232)
make(demo,"Part","Mess",7,0.45,3,1.25,0.9,1.3,255,230,186)
make(demo,"Part","Mess",24,0.45,14,1.25,0.9,1.3,72,89,106)
make(demo,"Part","Mess",-14,0.45,-14,1.25,0.9,1.3,148,118,87)
make(demo,"Part","Mess",3,0.45,-3,1.25,0.9,1.3,117,171,232)
make(demo,"Part","Mess",20,0.45,8,1.25,0.9,1.3,255,230,186)
make(demo,"Part","Mess",-18,0.45,19,1.25,0.9,1.3,72,89,106)
make(demo,"Part","Mess",-1,0.45,-9,1.25,0.9,1.3,148,118,87)
make(demo,"Part","Mess",16,0.45,2,1.25,0.9,1.3,117,171,232)
make(demo,"Part","Mess",-22,0.45,13,1.25,0.9,1.3,255,230,186)
make(demo,"Part","Mess",-5,0.45,-15,1.25,0.9,1.3,72,89,106)
add(shared,"ModuleScript","Economy",[[local Economy = {}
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
function Economy.weaponPower(s) return Economy.weapon(s.equipped).power*(1+.12*math.max(0,(s.inventory[s.equipped] or 1)-1)) end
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
 if type(raw.bossHp)=="number" then s.bossHp=num(raw.bossHp,0,0) end
 return s
end
return Economy
]])
add(server,"ModuleScript","Data",[[local DataStoreService=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local RunService=game:GetService("RunService")
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Store
local function getStore()
 if not Store then Store=DataStoreService:GetDataStore("CleanHouseRoblox_v1") end
 return Store
end
local Data={}
local LEASE=180
local function now() return DateTime.now().UnixTimestampMillis/1000 end
local function retry(fn)
 local err
 for i=1,3 do local ok,res=pcall(fn);if ok then return true,res end;err=res;task.wait(i) end
 return false,err
end
function Data.load(player)
 if RunService:IsStudio() and game:GetService('ServerStorage'):GetAttribute('CleanUseDataStore')~=true then return {state=Economy.fresh(now()),offline=0,studio=true} end
 local token=HttpService:GenerateGUID(false);local key="u_"..player.UserId
 local ok,result=retry(function()
  return getStore():UpdateAsync(key,function(old)
   local t=now();local lock=type(old)=="table" and old.lock
   if lock and lock.token~=token and (lock.expires or 0)>t then return nil end
   local s=Economy.normalize(type(old)=="table" and old.state or nil,t)
   local offline=Economy.accrue(s,t)
   return {state=s,lock={token=token,expires=t+LEASE},offline=offline}
  end)
 end)
 if ok and result and result.lock and result.lock.token==token then return {key=key,token=token,state=result.state,offline=result.offline or 0,lease=result.lock.expires,studio=false} end
 if not ok and RunService:IsStudio() then warn("DataStore unavailable in Studio; temporary progress only: ",result);return {state=Economy.fresh(now()),offline=0,studio=true} end
 return nil,ok and "Your save is active in another server. Rejoin shortly." or "Could not load your save. Please rejoin."
end
function Data.save(session,release)
 if session.studio then return true end
 if session.saving then return false end
 session.saving=true
 local state=table.clone(session.state);state.levels=table.clone(state.levels);state.inventory=table.clone(state.inventory);if state.remaining then state.remaining=table.clone(state.remaining) end
 local ok,result=retry(function()
  return getStore():UpdateAsync(session.key,function(old)
   if type(old)~="table" or not old.lock or old.lock.token~=session.token then return nil end
   local value={state=state};if not release then value.lock={token=session.token,expires=now()+LEASE} end;return value
  end)
 end)
 session.saving=false
 if ok and result then
  if release then session.released=true else session.lease=result.lock.expires end
  return true
 end
 if ok and not result then session.lost=true end
 warn("Save failed",session.key,result);return false
end
Data.now=now
return Data
]])
add(server,"ModuleScript","World",[[local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local World={}

local SCALE=3
local function color(hex) return Color3.fromRGB(bit32.extract(hex,16,8),bit32.extract(hex,8,8),bit32.extract(hex,0,8)) end
local function part(parent,name,pos,size,c,shape,material,collide)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=typeof(c)=="Color3" and c or color(c);p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.CanCollide=collide~=false;p.CanTouch=false;p.CanQuery=collide~=false;p.CastShadow=collide~=false;if shape then p.Shape=shape end;p.Parent=parent;return p
end
local plans={
 home={{"sofa",-7,-6},{"table",-7,-3},{"kitchen",5,-7},{"bed",-8,4},{"table",7,4},{"tv",-3,-6}},
 cafe={{"counter",-6,-6},{"table",5,-5},{"table",8,2},{"table",-6,3},{"table",0,5},{"shelf",8,-7}},
 arcade={{"arcade",-9,-6},{"arcade",-6,-6},{"arcade",-3,-6},{"arcade",3,-6},{"arcade",6,-6},{"arcade",9,-6},{"airhockey",-6,3},{"airhockey",6,3}},
 office={{"desk",-7,-4},{"desk",-7,2},{"desk",6,-4},{"desk",6,2},{"shelf",-9,-7},{"shelf",8,-7},{"sofa",0,6}},
 garage={{"car",-6,1},{"car",5,1},{"counter",-6,-6},{"counter",6,-6},{"tires",9,5},{"tires",-9,5}},
 garden={{"planter",-7,-4},{"planter",-7,2},{"planter",6,-4},{"planter",6,2},{"fountain",0,0},{"bench",0,6}},
 gym={{"treadmill",-8,-4},{"treadmill",-4,-4},{"treadmill",0,-4},{"weights",6,-5},{"weights",8,3},{"weights",-7,4},{"bench",2,5}},
 hotel={{"bed",-7,-4},{"bed",7,-4},{"sofa",-7,5},{"sofa",7,5},{"counter",0,-7},{"table",0,3}},
 beach={{"lounge",-7,-4},{"lounge",-7,2},{"lounge",6,-4},{"lounge",6,2},{"counter",0,-7},{"table",0,4},{"umbrella",9,6},{"umbrella",-9,6}},
 museum={{"exhibit",-7,-4},{"exhibit",7,-4},{"exhibit",-7,3},{"exhibit",7,3},{"rocket",0,-5},{"bench",0,5}}
}
local footprints={sofa={3.5,1.7},table={2.8,2.8},kitchen={6.8,1.4},bed={3.2,4},tv={2.2,1},counter={5,1.5},shelf={2.3,1},arcade={1.4,1.5},airhockey={3.2,1.8},desk={3,2.5},car={3.3,5.2},tires={1.5,1.5},planter={2.8,2.2},fountain={2.8,2.8},bench={2.8,1},treadmill={1.8,3.3},weights={2.2,1.5},lounge={1.6,3.2},umbrella={1.4,1.4},exhibit={2.2,2.2},rocket={2.3,2.3},plant={.8,.8}}
World.part=part
local fabrics={sofa=true,bed=true,bench=true,lounge=true}
local woods={table=true,desk=true,shelf=true,kitchen=true,counter=true}
local function props(parent,origin,x,z,kind,c,flip,detail)
 local function b(dx,y,dz,w,h,d,hex,solid,material)
  local mat=material
  if not mat then
   if fabrics[kind] and (hex==nil or hex==0xffeed9 or hex==0xf3d7ad or hex==0xfff8ed or hex==0xffffff) then mat=Enum.Material.Fabric
   elseif woods[kind] and (hex==0xc09b73 or hex==0xd6bb94 or hex==0x9b806a or hex==0x997a64 or kind=="shelf") then mat=Enum.Material.Wood
   elseif kind=="car" and solid~=false then mat=Enum.Material.SmoothPlastic
   elseif kind=="weights" or kind=="treadmill" then mat=Enum.Material.Metal end
  end
  local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(w,h,d)*SCALE,hex or c,nil,mat,solid)
  if detail==false then p.CastShadow=false;p.CanCollide=false;p.CanQuery=false end
  if solid==false and h<.12 then p.CastShadow=false end
  local minDim=math.min(w,h,d);local maxDim=math.max(w,h,d)
  if detail~=false and minDim>=.18 and maxDim/minDim<=8 and (mat==Enum.Material.Fabric or kind=="arcade" or kind=="car") then p:SetAttribute("ArtBevel",true) end
  if solid==false and (minDim<.14 or maxDim<.38) then if detail==false then p:SetAttribute("ArchiveDetail",true) else p:SetAttribute("OptionalArt",true) end end
  return p
 end
 local function ball(dx,y,dz,r,hex) return part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.one*r*2*SCALE,hex or c,Enum.PartType.Ball,nil,false) end
 -- Upholstery uses a central seat and rounded end caps. These are shared primitive shapes,
 -- with shadows restricted to the main collision bodies.
 local function cushion(dx,y,dz,ww,hh,dd,col)
  return b(dx,y,dz,ww,hh,dd,col,false,Enum.Material.Fabric)
 end
 local function cylinder(dx,y,dz,r,h,hex,solid) local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(h,r*2,r*2)*SCALE,hex or c,Enum.PartType.Cylinder,nil,solid);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p end
 local function legs(w,d,h) for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do b(a*(w/2-.15),h/2,f*(d/2-.15),.13,h,.13,0x9b806a,false) end end end
 local function screen(dx,y,dz,w,h)
  b(dx,y,dz,w,h,.13,0x26354b,false)
  b(dx,y,dz+.08,w*.87,h*.8,.04,0x315d77,false,Enum.Material.SmoothPlastic)
  b(dx-w*.11,y+h*.13,dz+.105,w*.55,h*.055,.015,0x9ce4eb,false,Enum.Material.Neon)
  if detail~=false then b(dx-w*.19,y-h*.04,dz+.106,w*.39,h*.045,.016,0x7eabc5,false);b(dx+w*.15,y-h*.16,dz+.106,w*.3,h*.045,.016,0xf4c879,false) end
 end
 local function chair(dx,dz) b(dx,.5,dz,.65,.15,.65,c,false);b(dx,.85,dz-.29,.65,.7,.12,c,false);for _,a in ipairs({-.23,.23}) do for _,f in ipairs({-.23,.23}) do b(dx+a,.23,dz+f,.09,.46,.09,0x997a64,false) end end end
 if kind=="sofa" then
  b(0,.19,0,3.42,.38,1.55,0x94775e,true,Enum.Material.Wood)
  b(0,.52,0,3.5,.45,1.6,c,true,Enum.Material.Fabric);b(0,.97,-.65,3.5,.82,.35,c,true,Enum.Material.Fabric)
  for _,a in ipairs({-1,1}) do b(a*1.55,.75,0,.36,.65,1.6,c,true,Enum.Material.Fabric) end
  for i=-1,1 do cushion(i,.8,.08,.94,.21,1.05,0xf5e9d6);local pillow=b(i,1.07,-.36,.62,.51,.24,i==0 and 0xd9ab70 or 0xf3d7ad,false,Enum.Material.Fabric);pillow.CFrame*=CFrame.Angles(-.16*flip,0,i*.12) end
 elseif kind=="bed" then b(0,.25,0,3.2,.5,4,0xb18a66);b(0,.72,0,3,.46,3.85,0xfff8ed);b(0,.99,.6,3,.2,2.6,c,false,Enum.Material.Fabric);b(0,1.10,.92,2.97,.045,.55,0xf5e4c9,false,Enum.Material.Fabric);b(0,1.15,-1.91,3.2,1.1,.2,0x94765e);for _,a in ipairs({-.7,.7}) do b(a,1,-1.25,1.18,.25,.8,0xffffff,false) end
 elseif kind=="table" or kind=="bench" then local bench=kind=="bench";local d=bench and .9 or 1.5;local h=bench and .6 or .85;b(0,h,0,2.7,.16,d,0xc09b73,true,Enum.Material.Wood);legs(2.7,d,h-.08);if bench then b(0,.94,-.38,2.7,.6,.14,c) else chair(0,-1.1);chair(0,1.1);cylinder(0,1.1,0,.17,.25,0xf8f1df,false);ball(0,1.28,0,.15,0x86bd8b) end
 elseif kind=="kitchen" or kind=="counter" then local w=kind=="kitchen" and 6.8 or 5;b(0,.5,0,w,1,1.3);b(0,1.04,0,w+.13,.13,1.4,0xf7eedc,true,Enum.Material.Marble);for i=0,4 do local dx=(i-2)*w/5;b(dx,.5,.68,w/5-.06,.78,.07,0xd9c5a6,false);b(dx,.74,.73,.26,.055,.06,0x647889,false) end;if kind=="kitchen" then b(-1.7,1.13,0,1.1,.06,.7,0x68899b,false);cylinder(-1.7,1.3,-.3,.06,.35,0xc1d0d5,false);b(1.6,1.12,0,1.25,.06,.8,0x384555,false);for _,a in ipairs({1.3,1.9}) do for _,f in ipairs({-.2,.2}) do cylinder(a,1.17,f,.16,.03,0x8795a2,false) end end else b(-1.25,1.35,0,.8,.5,.6,0x4a5d71,false);b(-1.25,1.35,.32,.65,.26,.03,0x81cfbf,false);for i=0,2 do cylinder(.5+i*.45,1.25,0,.15,.25,0xfff1dc,false) end end
 elseif kind=="tv" or kind=="desk" then b(0,.85,0,2.7,.15,1.3,0xd6bb94,true,Enum.Material.Wood);legs(2.7,1.3,.78);screen(-.3,1.48,-.25,kind=="tv" and 1.9 or 1.2,.75);b(-.3,1.03,-.25,.2,.25,.2,0x526778,false);b(-.3,.96,.25,.7,.05,.27,0xf4f2e8,false);if kind=="desk" then chair(0,1) end
 elseif kind=="shelf" then for _,a in ipairs({-1,1}) do b(a*1.05,1.1,0,.16,2.2,.75,c) end;for i=0,3 do b(0,.15+i*.58,0,2.25,.12,.73);for j=0,6 do b(-.8+j*.22,.4+i*.58,0,.17,.42+(j%2)*.09,.3,({0xe7a18c,0x93b5cc,0xe3c477})[j%3+1],false) end end
 elseif kind=="arcade" then b(0,.96,0,1.35,1.92,1.25);screen(0,1.5,.65,1.12,.75);b(0,2.05,0,1.35,.25,1.15,0xffd576,false);b(0,.95,.8,1.2,.13,.5,0x43516a);cylinder(-.3,1.1,.85,.06,.22,0xefd47d,false);ball(-.3,1.22,.85,.09,0xf28c92);for i=0,2 do cylinder(.12+i*.2,1.05,.86,.07,.055,0x80d8f5,false) end
 elseif kind=="airhockey" then b(0,.86,0,3.1,.15,1.7,0xf0f3ff);legs(3,1.6,.78);for _,a in ipairs({-1,1}) do b(a*1.45,.98,0,.14,.2,1.7,c);b(0,.98,a*.8,3.1,.2,.12,c) end;b(0,.96,0,.035,.02,1.4,0xe87c8e,false);cylinder(-.8,1.03,.2,.18,.15,0x75bde9,false);cylinder(.8,1.03,-.2,.18,.15,0xf18791,false)
 elseif kind=="car" then b(0,.48,0,2.8,.75,4.8);b(0,1.16,-.25,2.1,.75,2.5,0x4e7288);b(0,1.61,-.25,2.1,.15,1.85,c);for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do local p=cylinder(a*1.38,.52,f*1.5,.48,.3,0x354152);p.CFrame*=CFrame.Angles(0,0,math.pi/2) end;b(a*.95,.65,2.42,.55,.2,.12,0xffedac,false,Enum.Material.Neon) end
 elseif kind=="tires" then for i=0,2 do cylinder(0,.18+i*.31,0,.65,.29,0x3d4856);cylinder(0,.34+i*.31,0,.35,.03,0x83919b,false) end
 elseif kind=="planter" or kind=="plant" then local large=kind=="planter";b(0,.28,0,large and 2.8 or .7,.55,large and 2.2 or .7,0xbd8d70);for i=0,(large and 5 or 2) do local dx=large and (i%3-1)*.82 or (i-1)*.13;local dz=large and (math.floor(i/3)-.5)*.8 or 0;cylinder(dx,.92,dz,.055,.7,0x75935e,false);ball(dx,1.24,dz,.31,0x68ad76);ball(dx+.13,1.48,dz,.15,({0xf4a2a5,0xf4d071,0xe2b8e8})[i%3+1]) end
 elseif kind=="fountain" then cylinder(0,.2,0,1.35,.3,0x9eafbd);cylinder(0,.4,0,1.13,.07,0x6dbdc9,false,Enum.Material.SmoothPlastic);cylinder(0,.76,0,.24,.75,0xc5d5df);local water=ball(0,1.35,0,.18,0xb1f3ff);if detail~=false then TweenService:Create(water,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=water.Position+Vector3.new(0,1,0)}):Play() end
 elseif kind=="treadmill" then b(0,.15,0,1.8,.3,3.3,0x697d8f);b(0,.34,0,1.5,.08,2.8,0x35495e);for i=0,6 do b(0,.39,-1.2+i*.4,1.4,.02,.04,0x758795,false) end;for _,a in ipairs({-1,1}) do b(a*.74,.9,-1.15,.13,1.2,.13,c) end;b(0,1.5,-1.12,1.65,.2,.4,0x91a6b6);b(0,1.62,-1.12,.75,.04,.29,0x93e2d5,false,Enum.Material.Neon)
 elseif kind=="weights" then b(0,.15,0,2.1,.25,1.3,0x68798c);for i=-1,1 do b(i*.66,.45,0,.12,.7,.13,0x7a8897);local bar=cylinder(i*.66,.8,0,.075,.65,0xaebdca);bar.CFrame*=CFrame.Angles(0,0,math.pi/2);for _,a in ipairs({-1,1}) do local disk=cylinder(i*.66+a*.25,.8,0,.22,.14,0x394c60);disk.CFrame*=CFrame.Angles(0,0,math.pi/2) end end
 elseif kind=="lounge" then b(0,.22,0,1.55,.44,3.2,0xb58b65);b(0,.48,.45,1.42,.2,2.1);local back=b(0,.72,-.97,1.42,.2,1.22);back.CFrame*=CFrame.Angles(-.36*flip,0,0);for i=0,4 do b(0,.59,-.3+i*.35,1.35,.025,.08,0xfff1d0,false) end
 elseif kind=="umbrella" then cylinder(0,.1,0,.65,.18,0xa79779);cylinder(0,1.55,0,.065,2.9,0xb3906d);cylinder(0,2.95,0,1.6,.25,c,false);ball(0,3.12,0,.14,0xffe7a9)
 elseif kind=="exhibit" then b(0,.28,0,2.2,.56,2.2,0xa7b5c8);local globe=ball(0,1.2,0,.53,c);local ring=cylinder(0,1.2,0,.77,.06,0xf1d58a,false);ring.CFrame*=CFrame.Angles(.35,0,0);if detail~=false then TweenService:Create(globe,TweenInfo.new(1.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=globe.Position+Vector3.new(0,.6,0)}):Play() end
 elseif kind=="rocket" then cylinder(0,1.25,0,.57,1.9,0xe7eff4);ball(0,2.26,0,.57,c);cylinder(0,.23,0,.72,.35,0x8397b7);ball(0,1.7,.52,.22,0x7bdcf3);for _,a in ipairs({-1,1}) do b(a*.62,.65,0,.22,.95,.6,c) end
 end
end
function World.build(parent,origin,h,remaining,archive)
 local root=Instance.new("Model");root.Name="Level_"..h.level;root:SetAttribute("Floor",h.level);root:SetAttribute("Archived",archive==true);root.Parent=parent
 local rng=Random.new(h.seed);local w,d=h.width,h.depth;local obs={};local dirt={}
 local palettes={
 home={0xe6c8a4,0xe9dfce,0xc9ddd7,0xe1d6eb},cafe={0xd9b9a0,0xf1e3d4,0xe6c8c4,0xe6d5b9},arcade={0x4b4566,0x5a5478,0x655c85,0x504d70},office={0xd0d9df,0xe7e9e7,0xbecdd9,0xd7e0e4},garage={0x89929a,0xa8aeb2,0x9ea4a5,0xb4b4ad},garden={0xc9dec0,0xdce8c9,0xe3c59c,0xc5d5b8},gym={0x7d8fa0,0xa7b6c5,0x97a7b6,0xbac5cd},hotel={0xe6d3b2,0xf0e3cc,0xd6c6b5,0xe4d3bd},beach={0xf0d9aa,0xe5ca96,0xb9d8d8,0xd1e6de},museum={0x9eaec4,0xd7e2ed,0xb9c6d8,0xcad6e4}}
 local floorColors=palettes[h.kind] or palettes.home
 -- One dominant surface with secondary zones instead of four unrelated flat colors.
 local dominant=floorColors[1];local secondary=floorColors[2]
 floorColors={dominant,dominant,secondary,secondary}
 local floorMaterial=({home=Enum.Material.WoodPlanks,cafe=Enum.Material.WoodPlanks,arcade=Enum.Material.Fabric,office=Enum.Material.Marble,garage=Enum.Material.Concrete,garden=Enum.Material.Slate,gym=Enum.Material.Rubber,hotel=Enum.Material.Marble,beach=Enum.Material.Sand,museum=Enum.Material.Marble})[h.kind] or Enum.Material.SmoothPlastic
 for ix=0,1 do for iz=0,1 do part(root,"Floor",origin+Vector3.new((ix-.5)*w*SCALE/2,-.5,(iz-.5)*d*SCALE/2),Vector3.new(w*SCALE/2,1,d*SCALE/2),floorColors[ix*2+iz+1],nil,floorMaterial) end end
 for _,a in ipairs({-1,1}) do part(root,"Rim",origin+Vector3.new(a*w*SCALE/2,.65,0),Vector3.new(.7,1.3,d*SCALE),h.color);part(root,"Rim",origin+Vector3.new(0,.65,a*d*SCALE/2),Vector3.new(w*SCALE,1.3,.7),h.color) end
 -- Architectural details use lightweight anchored primitives.
 local trim=0x293d50;local W,D=w*SCALE,d*SCALE
 part(root,"Slab",origin+Vector3.new(0,-1.15,0),Vector3.new(W+2,1.05,D+2),trim,nil,Enum.Material.Concrete)
 for _,a in ipairs({-1,1}) do
  -- Open railings avoid expensive layers of transparent glass and preserve sightlines.
  for _,fraction in ipairs({-.33,0,.33}) do
   part(root,"RailPost",origin+Vector3.new(a*W/2,2.15,fraction*D),Vector3.new(.28,2.8,.28),trim,nil,Enum.Material.Metal,false)
   part(root,"RailPost",origin+Vector3.new(fraction*W,2.15,a*D/2),Vector3.new(.28,2.8,.28),trim,nil,Enum.Material.Metal,false)
  end
  part(root,"RailCap",origin+Vector3.new(a*W/2,3.65,0),Vector3.new(.5,.25,D),trim,nil,Enum.Material.Metal,false)
  part(root,"RailCap",origin+Vector3.new(0,3.65,a*D/2),Vector3.new(W,.25,.5),trim,nil,Enum.Material.Metal,false)
  for _,z in ipairs({-D/2,D/2}) do part(root,"CornerColumn",origin+Vector3.new(a*W/2,4,z),Vector3.new(1.1,8,1.1),trim,nil,Enum.Material.Metal,false) end
 end
 -- Patterned flooring and rugs. Thin strips avoid z-fighting.
 for i=-2,2 do
  part(root,"FloorInlay",origin+Vector3.new(i*W/6,.022,0),Vector3.new(.065,.035,D-2),0xc0b8a5,nil,nil,false)
 end
 for _,z in ipairs({-D/4,D/4}) do
  part(root,"AccentRug",origin+Vector3.new(0,.035,z),Vector3.new(13,.055,8),h.accent,nil,Enum.Material.Fabric,false)
  part(root,"RugInset",origin+Vector3.new(0,.067,z),Vector3.new(12,.02,7),Color3.fromRGB(244,232,210):Lerp(color(h.accent),.45),nil,Enum.Material.Fabric,false)
 end
 -- Short open walls preserve the overhead camera and native avatar movement.
 -- Tall picture windows built into real openings, not glass stuck on an opaque wall.
 local wallColor=color(h.color):Lerp(Color3.fromRGB(247,239,223),.42)
 for i=-1,1 do
  local x=i*W/3;local span=W/3;local window=math.min(15,span*.69);local side=(span-window)/2
  part(root,"WallBase",origin+Vector3.new(x,1.05,-D/2),Vector3.new(span,2.1,.65),wallColor,nil,Enum.Material.SmoothPlastic)
  part(root,"WallHeader",origin+Vector3.new(x,6.75,-D/2),Vector3.new(span,1.0,.65),wallColor,nil,Enum.Material.Plaster)
  for _,a in ipairs({-1,1}) do
   part(root,"WallPier",origin+Vector3.new(x+a*(window/2+side/2),4.15,-D/2),Vector3.new(side,4.15,.65),wallColor,nil,Enum.Material.Plaster)
   part(root,"WindowJamb",origin+Vector3.new(x+a*window/2,4.15,-D/2+.18),Vector3.new(.25,4.3,.85),trim,nil,Enum.Material.Metal,false)
  end
  part(root,"WindowSill",origin+Vector3.new(x,2.16,-D/2+.25),Vector3.new(window+.4,.25,1.05),0xe6ddc9,nil,Enum.Material.Marble,false)
  part(root,"WindowLintel",origin+Vector3.new(x,6.19,-D/2+.1),Vector3.new(window,.28,.9),trim,nil,Enum.Material.Metal,false)
  part(root,"WindowMullion",origin+Vector3.new(x,4.15,-D/2),Vector3.new(.25,4.0,.6),trim,nil,Enum.Material.Metal,false)
 end
 local mx=h.tier%2==1 and -1 or 1;local mz=math.floor(h.tier/2)%2==1 and -1 or 1
 local function add(kind,x,z)
  local f=footprints[kind];table.insert(obs,{x=x,z=z,w=f[1],d=f[2]});props(root,origin,x,z,kind,h.accent,mz,not archive)
 end
 for _,p in ipairs(plans[h.kind]) do local jitter=h.tier>0 and rng:NextNumber(-.18,.18) or 0;add(p[1],(p[2]+jitter)*mx*w/24,(p[3]+jitter)*mz*d/18) end
 local function blocked(x,z,pad)
  if math.abs(x)>w/2-.4-pad or math.abs(z)>d/2-.4-pad then return true end
  for _,o in ipairs(obs) do if math.abs(x-o.x)<o.w/2+pad and math.abs(z-o.z)<o.d/2+pad then return true end end;return false
 end
 for _,x in ipairs({-w/2+1.5,w/2-1.5}) do for _,z in ipairs({-d/2+1.7,d/2-1.7}) do if not blocked(x,z,.6) then add("plant",x,z) end end end
 -- A restrained finish pass. Decorations are visual only and never consume the gameplay RNG.
 local function decor(name,x,y,z,ww,hh,dd,col,mat)
  local p=part(root,name,origin+Vector3.new(x,y,z),Vector3.new(ww,hh,dd),col,nil,mat,false);if name=="SideBaseboard" or name=="SideCap" then p:SetAttribute("OptionalArt",true) end;return p
 end
 for _,a in ipairs({-1,1}) do
  decor("BrassBelt",a*(W/2+.3),-.85,0,.26,.23,D+1.5,0xc8a46c,Enum.Material.Metal)
  decor("BrassBelt",0,-.85,a*(D/2+.3),W+1.5,.23,.26,0xc8a46c,Enum.Material.Metal)
 end
 -- Side architectural frame gives depth to the cutaway, leaving the front open.
 for _,a in ipairs({-1,1}) do
  decor("SideBaseboard",a*(W/2-.28),.38,0,.26,.55,D,0xf3e9d8,Enum.Material.Wood)
  decor("SideCap",a*(W/2-.2),6.9,-D*.32,.5,.3,D*.34,trim,Enum.Material.Metal)
 end
 if not archive then
  -- Two warm practical lamps per room; no shadow-casting local lights.
  for _,a in ipairs({-1,1}) do
   local lamp=decor("Sconce",a*W*.17,5.15,-D/2+.65,1.05,1.7,.48,0xffdfad,Enum.Material.Neon)
   local light=Instance.new("PointLight");light.Name="ArtFill";light.Color=Color3.fromRGB(255,214,164);light.Brightness=.65;light.Range=17;light.Shadows=false;light.Parent=lamp
  end
 end
 -- Archive rooms retain the original deterministic furniture arrangement, without dirt, lights or interactive objects.
 if archive then
  for _,obj in ipairs(root:GetDescendants()) do if obj:IsA("BasePart") then obj.CastShadow=false;obj.CanCollide=false;obj.CanQuery=false;if obj:GetAttribute("ArchiveDetail") then obj:Destroy() end end end
  return {root=root,origin=origin,width=W,depth=D}
 end
 -- Premium stylized interior details, no new dynamic lights.
 for _,a in ipairs({-1,1}) do
  part(root,"FacadeTrim",origin+Vector3.new(a*(W/2+.2),-.78,0),Vector3.new(.36,.24,D+1.5),0xe7c895,nil,Enum.Material.Metal,false)
  part(root,"FacadeTrim",origin+Vector3.new(0,-.78,a*(D/2+.2)),Vector3.new(W+1.5,.24,.36),0xe7c895,nil,Enum.Material.Metal,false)
 end
 for i=-1,1 do
  local x=i*W/3
  part(root,"WallPanel",origin+Vector3.new(x+W/7,3.6,-D/2+.45),Vector3.new(3.1,3.4,.22),h.accent,nil,Enum.Material.SmoothPlastic,false)
  part(root,"PanelInset",origin+Vector3.new(x+W/7,3.6,-D/2+.59),Vector3.new(2.65,2.9,.06),0xf0e7d9,nil,nil,false)
 end
 -- Architectural lighting, acoustic panels and decorative artwork do not alter the dirt RNG.
 for i=-1,1 do
  local x=i*W/3
  part(root,"WallTrim",origin+Vector3.new(x,6.65,-D/2+.3),Vector3.new(W/3-.3,.26,.55),0xf8e9d0,nil,nil,false)
  part(root,"WallSconce",origin+Vector3.new(x+W/10,4.75,-D/2+.65),Vector3.new(.7,1.6,.45),0xffe7ae,nil,Enum.Material.Neon,false)
 end
 for _,z in ipairs({-D*.19,D*.19}) do
  part(root,"RugBorder",origin+Vector3.new(0,.06,z),Vector3.new(12,.04,.15),0xf5e7cc,nil,nil,false)
 end
 local armorRng=Random.new(h.seed+517)
 local points={};for i=1,h.count do
  local x,z,found;for _=1,1000 do x=rng:NextNumber(-w/2+1,w/2-1);z=rng:NextNumber(-d/2+1,d/2-1);found=not blocked(x,z,.65);if found then for _,p in ipairs(points) do if (x-p[1])^2+(z-p[2])^2<.72^2 then found=false;break end end end;if found then break end end
  local hp=h.hp*rng:NextNumber(.75,1.25);local kind=rng:NextInteger(1,4)
  local rare=(i%13==0);local stubborn=(i%7==0 and not rare)
  if found then
   table.insert(points,{x,z});local left=remaining and remaining[i];if type(left)~="number" or left<0 then left=hp end;left=math.clamp(left,0,hp)
   local position=origin+Vector3.new(x*SCALE,.15,z*SCALE);local model=Instance.new("Model");model.Name="Mess_"..i;model.Parent=root
   local stain=part(model,"Stain",position,Vector3.new(.07,2.35,2.35),0x9b765b,Enum.PartType.Cylinder,nil,false);stain.CFrame*=CFrame.Angles(0,0,math.pi/2)
   local mesh=part(model,"Trash",position+Vector3.new(0,.55,0),kind==2 and Vector3.new(.8,1.2,.8) or Vector3.new(1.25,.85,1.1),({0x947657,0x75abe8,0xffe6ba,0x48596a})[kind],(kind==1 or kind==4) and Enum.PartType.Ball or nil,kind==3 and Enum.Material.Fabric or Enum.Material.SmoothPlastic,false)
   if rare then
    local tag=Instance.new("BillboardGui");tag.Name="GoldTag";tag.Size=UDim2.fromOffset(75,22);tag.StudsOffset=Vector3.new(0,1.65,0);tag.MaxDistance=36;tag.AlwaysOnTop=false;tag.Parent=mesh
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="4x CASH";label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextColor3=Color3.fromRGB(255,218,83);label.TextStrokeTransparency=.25;label.Parent=tag
    mesh.Color=Color3.fromRGB(255,200,60);mesh.Material=Enum.Material.Neon
    -- Neon gold needs no dynamic point light.
   elseif stubborn then mesh.Color=Color3.fromRGB(115,82,150);mesh.Material=Enum.Material.Slate end
   if kind==2 then
    local cap=part(model,"BottleCap",mesh.Position+Vector3.new(0,.69,0),Vector3.new(.48,.25,.48),0xf4f5fa,nil,nil,false)
   elseif kind==3 then
    mesh.CFrame*=CFrame.Angles(0,i*.71,.2);part(model,"Paper",mesh.Position+Vector3.new(.45,-.15,.1),Vector3.new(.9,.14,.8),0xfff4d6,nil,nil,false)
   elseif kind==4 then
    part(model,"BagTie",mesh.Position+Vector3.new(0,.58,0),Vector3.new(.3,.3,.3),0x344356,nil,nil,false)
   end
   local armored=not rare and not stubborn and armorRng:NextNumber()<Economy.armor(h.level)
   if armored then
    stain.Color=color(0xf25c49)
    mesh.Material=Enum.Material.DiamondPlate
    mesh.Color=color(0x455572)
    local band=part(model,"Armor",position+Vector3.new(0,.62,0),Vector3.new(.18,1.55,1.55),0xff8654,Enum.PartType.Cylinder,Enum.Material.Neon,false)
    band.CFrame*=CFrame.Angles(0,0,math.pi/2)
   elseif not rare then
    stain.Color=color(stubborn and 0x6e4497 or ({0xa36c42,0x468fac,0xcb9869,0x53546b})[kind])
   end
   stain.Transparency=.22
   model:SetAttribute("Gold",rare)
   if left<=0 then model:Destroy() end
   dirt[i]={hp=left,max=hp,position=position,model=left>0 and model or nil,mesh=mesh,rare=rare,stubborn=stubborn,armored=armored,baseSize=mesh.Size,lastVisual=left/hp}
  else dirt[i]={hp=0,max=hp,position=origin} end
 end
 local sx,sz=0,d/2-1.7;for _=1,150 do if not blocked(sx,sz,.75) then break end;sx=rng:NextNumber(-w/2+1,w/2-1);sz=rng:NextNumber(-d/2+1,d/2-1) end
 -- Lift access and a physical floor-number sign.
 local liftPos=origin+Vector3.new(0,.25,D/2-2.4)
 local lift=part(root,"LiftPad",liftPos,Vector3.new(8,.5,4),0x51c5a2,nil,Enum.Material.Neon,false)
 for _,a in ipairs({-1,1}) do part(root,"LiftFrame",liftPos+Vector3.new(a*4.1,3,1.6),Vector3.new(.65,6,.65),0x334e65,nil,Enum.Material.Metal,false) end
 part(root,"LiftHeader",liftPos+Vector3.new(0,6.1,1.6),Vector3.new(8.8,.45,.65),0x334e65,nil,Enum.Material.Metal,false)
 local lamp=part(root,"LiftLight",liftPos+Vector3.new(0,5.7,1.6),Vector3.new(7,.16,.4),0x80f6ce,nil,Enum.Material.Neon,false)
 local sign=part(root,"LiftSign",liftPos+Vector3.new(0,3,1.8),Vector3.new(7,2,.3),0x243b55,nil,nil,false)
 local board=Instance.new("SurfaceGui");board.Face=Enum.NormalId.Front;board.LightInfluence=0;board.MaxDistance=95;board.CanvasSize=Vector2.new(420,120);board.Parent=sign
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.Font=Enum.Font.GothamBold;text.TextScaled=true;text.TextColor3=Color3.new(1,1,1);text.Text="FLOOR "..h.level; text.Parent=board
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Ascend";prompt.ObjectText="Elevator";prompt.KeyboardKeyCode=Enum.KeyCode.F;prompt.HoldDuration=0;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Enabled=false;prompt.Parent=lift
 return {root=root,dirt=dirt,spawn=origin+Vector3.new(sx*SCALE,5,sz*SCALE),origin=origin,width=w*SCALE,depth=d*SCALE,lift=lift,prompt=prompt}
end
function World.progress(d)
 if d.model and d.mesh then local ratio=math.clamp(d.hp/d.max,0,1);if math.abs(ratio-(d.lastVisual or 1))>=.12 then d.lastVisual=ratio;d.mesh.Size=d.baseSize*(.35+.65*ratio) end end
end
function World.clean(d)
 if not d.model then return end
 -- Cleaning particles are client-local. No temporary replicated instances.
 d.model:Destroy();d.model=nil
end
function World.sweep(parent,position,radius)
 local p=part(parent,"SweepWave",position+Vector3.new(0,.3,0),Vector3.new(.1,1,1),0x73f2dd,Enum.PartType.Cylinder,Enum.Material.Neon,false);p.CFrame*=CFrame.Angles(0,0,math.pi/2);p.Transparency=.6
 TweenService:Create(p,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(.1,radius*2,radius*2),Transparency=1}):Play();Debris:AddItem(p,.5)
end
function World.boss(parent,position,info)
 local model=Instance.new("Model");model.Name="GrimeBoss";model.Parent=parent
 local body=part(model,"Body",position+Vector3.new(0,3.2,0),Vector3.new(6,6,5),info.color,Enum.PartType.Ball,nil,false);model.PrimaryPart=body
 local function detail(name,offset,size,color,shape,material)
  return part(model,name,body.Position+offset,size,color,shape,material,false)
 end
 for _,a in ipairs({-1,1}) do
  detail("Arm",Vector3.new(a*3.2,-.2,0),Vector3.new(2.5,3.5,2.5),info.color,Enum.PartType.Ball)
  detail("Eye",Vector3.new(a*1.05,.8,-2.25),Vector3.new(.8,.8,.45),0xffe299,Enum.PartType.Ball,Enum.Material.Neon)
  detail("Boot",Vector3.new(a*1.65,-2.8,0),Vector3.new(2,1.1,2.7),0x38495f)
 end
 
 detail("Mouth",Vector3.new(0,-.8,-2.45),Vector3.new(1.7,.28,.18),0x35445d)
 detail("Crown",Vector3.new(0,3.3,0),Vector3.new(2.4,.65,2.4),0xffd877,nil,Enum.Material.Metal)
 local V=Vector3.new
 local metal,glow,orb=Enum.Material.Metal,Enum.Material.Neon,Enum.PartType.Ball
 local ink,gold=0x23233e,0xffb844
 local function jewel(pos,size,c)
  return detail("Gem",pos,V(size,size,size),c,orb,glow)
 end
 for _,a in ipairs({-1,1}) do
  detail("Glove",V(a*3.6,-1,-.5),V(2.7,2.5,2.8),ink,orb,metal)
  detail("Cuff",V(a*3.45,.05,-.35),V(2.6,.48,2.6),gold,nil,metal)
  detail("Mask",V(a*1,.68,-2.19),V(2.1,1.68,.55),ink,orb)
  detail("Iris",V(a*.96,.66,-2.46),V(.42,.8,.24),0xfff5ac,orb,glow)
  local piece=detail("Brow",V(a,1.22,-2.59),V(1.85,.36,.25),ink);piece.CFrame*=CFrame.Angles(0,0,a*.3)
  detail("Fang",V(a*.58,-1,-2.45),V(.32,.48,.21),0xffffeb)
  if info.name=="Dust Titan" then
   for j=1,4 do detail("Mane",V(a*(1+j*.55),2.5-j*.38,.12),V(2,2,2),0xe2b27d,orb) end
  elseif info.name=="Slime Overlord" then
   for j=1,3 do jewel(V(a*(1.6+j*.43),2.1+j*.52,0),1.18-j*.24,0x9fff76) end
   detail("Drip",V(a*1.95,-1.65,-1.12),V(.72,2.7,.8),0x77e794,orb)
  elseif info.name=="Rust Golem" then
   detail("Pauldron",V(a*3.1,1,0),V(2.8,2.2,3.3),0x913f34,nil,metal)
   for j=-1,1 do jewel(V(a*3.1+j*.75,1,-1.68),.32,0xff9c35) end
  elseif info.name=="Neon Wraith" then
   for j=1,3 do
    local piece=detail("Fin",V(a*(2+j),2.5-j*.7,1),V(.45,4,1),j==2 and 0x67ffff or 0xde79ff,nil,glow);piece.CFrame*=CFrame.Angles(0,0,-a*.58)
   end
  else
   for j=1,5 do jewel(V(a*(2.5+j*.57),1+j*.26,math.sin(j)*2),j==4 and 1.2 or .43, j==4 and gold or 0x90f5ff) end
  end
 end
 for j=-1,1 do
  detail("Crest",V(j,3.94,0),V(.43,1.4-math.abs(j)*.4,.5),gold,nil,metal)
  jewel(V(j,4.64-math.abs(j)*.2,0),.48,0xfff09c)
 end
 jewel(V(0,3.36,-1.18),.61,0xff4764)
 local ring=part(parent,"BossWarning",position+Vector3.new(0,.15,0),Vector3.new(.09,info.radius*2,info.radius*2),0xf19b68,Enum.PartType.Cylinder,Enum.Material.Neon,false);ring.CFrame*=CFrame.Angles(0,0,math.pi/2);ring.Transparency=1
 return {model=model,body=body,ring=ring,position=position}
end
function World.robot(parent,position)
 local p=part(parent,"RobotVacuum",position,Vector3.new(.7,2.5,2.5),0x6576ed,Enum.PartType.Cylinder,nil,false);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p
end
return World
]])
add(server,"ModuleScript","Tower",[[local World=require(script.Parent:WaitForChild("World"))
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Tower={}
local p=World.part
local function shell(parent,origin,level)
 local h=Economy.house(level);local w,d=h.width*3,h.depth*3
 local function box(name,x,y,z,a,b,c,hex,mat)
  local o=p(parent,name,origin+Vector3.new(x,y,z),Vector3.new(a,b,c),hex,nil,mat,false);o.CastShadow=false;return o
 end
 box("Slab",0,-.55,0,w+2,1.1,d+2,0x526778,Enum.Material.Concrete)
 box("BackWall",0,4,-d/2,w,8,.5,h.color)
 for _,a in ipairs({-1,1}) do
  for _,b in ipairs({-1,1}) do box("Column",a*w/2,6,b*d/2,1.1,12,1.1,0x5d7488,Enum.Material.Metal) end
  box("Rail",a*w/2,2,0,.45,.4,d,0x8ba5b9,Enum.Material.Metal)
  box("Rail",0,2,a*d/2,w,.4,.45,0x8ba5b9,Enum.Material.Metal)
 end
 -- Open cutaway: large recognizable furniture silhouettes rather than opaque glass.
 for _,a in ipairs({-1,1}) do
  box("Furnishing",a*w*.23,1.15,-d*.19,w*.22,2.3,d*.15,h.accent)
  box("Furnishing",a*w*.23,1.1,d*.18,w*.16,2.2,d*.18,h.color)
 end
 box("Rug",0,.02,0,w*.23,.04,d*.28,h.accent)
end
function Tower.build(parent,base,level)
 local root=parent:FindFirstChild("TowerShell")
 if not root then root=Instance.new("Folder");root.Name="TowerShell";root.Parent=parent end
 local sectorStart=level-(level-1)%Economy.SectorFloors;local y=Economy.floorY(level)
 local first=math.max(sectorStart,level-10)
 -- Three nearest completed rooms are exact furnished copies (same seed). Seven farther floors use silhouettes.
 local wanted={}
 for l=first,level-1 do
  local full=l>=level-3;local key="Archive_"..l..(full and "_full" or "_low");wanted[key]=true
  if not root:FindFirstChild(key) then
   local folder=Instance.new("Folder");folder.Name=key;folder.Parent=root
   local origin=Vector3.new(base.X,y-(level-l)*Economy.FloorHeight,base.Z)
   if full then World.build(folder,origin,Economy.house(l),nil,true) else shell(folder,origin,l) end
  end
 end
 for _,child in ipairs(root:GetChildren()) do if not wanted[child.Name] then child:Destroy() end end
 local lower=y-(level-first)*Economy.FloorHeight-2
 local bottom=-8
 local function structural(name,pos,size,c)
  local o=p(root,name,pos,size,c,nil,Enum.Material.Metal,false);o.CastShadow=false;return o
 end
 -- Segmented core reaches the ground without exceeding Roblox's maximum part dimensions.
 local top=lower
 while top>bottom do
  local bottomSegment=math.max(bottom,top-1000)
  structural("TowerCore",Vector3.new(base.X,(top+bottomSegment)/2,base.Z),Vector3.new(32,top-bottomSegment,28),0x536e83)
  top=bottomSegment
 end
 structural("TowerPodium",Vector3.new(base.X,-4,base.Z),Vector3.new(83,8,67),0x85939c)
 structural("PodiumCornice",Vector3.new(base.X,.15,base.Z),Vector3.new(85,.65,69),0xd6c3a1)
 structural("Entrance",Vector3.new(base.X,-3,base.Z+33.7),Vector3.new(15,6,.4),0x33495b)
 structural("EntranceCanopy",Vector3.new(base.X,.8,base.Z+35),Vector3.new(20,.55,6),0xd6c3a1)
 local h=Economy.house(level);local dz=h.depth*1.5+5
 -- Four continuous corner supports connect the slabs without hiding the interiors.
 local span=math.min(10,level-1,(level-1)%Economy.SectorFloors)*Economy.FloorHeight+4
 for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do structural("EdgeSupport",Vector3.new(base.X+a*h.width*1.5,y-span/2+2,base.Z+b*h.depth*1.5),Vector3.new(1.45,span,1.45),0x42576d) end end
 structural("LiftShaft",Vector3.new(base.X,y-35,base.Z+dz),Vector3.new(8,85,5),0x344c65)
 structural("LiftBeacon",Vector3.new(base.X,y+7,base.Z+dz),Vector3.new(7,.4,5),0x7bd8bf)
end
function Tower.skyline(parent)
 if parent:FindFirstChild("Skyline") then return end
 local model=Instance.new("Folder");model.Name="Skyline";model.Parent=parent
 local rng=Random.new(883)
 local function box(name,pos,size,hex,mat,shape)
  local o=p(model,name,pos,size,hex,shape,mat,false);o.CastShadow=false;if name=="FacadePier" or name=="Penthouse" or name=="RoofCornice" then o:SetAttribute("OptionalArt",true) end;return o
 end
 box("CityGround",Vector3.new(0,-10,0),Vector3.new(1800,1,1800),0xb3c6a9,Enum.Material.Grass)
 for i=-4,4 do
  box("Road",Vector3.new(i*170-85,-9.3,0),Vector3.new(18,.2,1500),0x505c68,Enum.Material.Asphalt)
  box("Road",Vector3.new(0,-9.3,i*170-85),Vector3.new(1500,.2,18),0x505c68,Enum.Material.Asphalt)
 end
 -- A real urban grid with stepped rooftops and contrasting window bands.
 for i=1,28 do
  local angle=i*math.pi*2/28;local dist=285+rng:NextNumber(0,145)
  local x=math.cos(angle)*dist;local z=math.sin(angle)*dist
  local height=rng:NextNumber(38,155);local w=rng:NextNumber(24,42);local d=rng:NextNumber(23,37)
  local colors={0xd5d6cd,0xc3cdd1,0x91a6b5,0xb1bdb4};local color=colors[i%4+1]
  box("Building",Vector3.new(x,height/2-9,z),Vector3.new(w,height,d),color,Enum.Material.Concrete)
  box("RoofCornice",Vector3.new(x,height-8.6,z),Vector3.new(w+1.5,.85,d+1.5),0xe4e2d7,Enum.Material.Concrete)
  for _,a in ipairs({-1,1}) do
   box("WindowBand",Vector3.new(x+a*(w/2+.08),height*.49-9,z),Vector3.new(.13,height*.83,d*.73),0x59758b,Enum.Material.SmoothPlastic)
   box("WindowBand",Vector3.new(x,height*.49-9,z+a*(d/2+.08)),Vector3.new(w*.73,height*.83,.13),0x59758b,Enum.Material.SmoothPlastic)
   -- Two vertical mullions per face at near skyline scale.
   box("FacadePier",Vector3.new(x+a*(w/2+.2),height*.49-9,z),Vector3.new(.32,height*.83,.45),color)
   box("FacadePier",Vector3.new(x,height*.49-9,z+a*(d/2+.2)),Vector3.new(.45,height*.83,.32),color)
  end
  if i%3==0 then box("Penthouse",Vector3.new(x,height-5,z),Vector3.new(w*.57,7,d*.57),0xe0e2db,Enum.Material.Concrete) end
 end
 -- Low-poly tree canopies and paved plazas near the first row of player towers.
 for i=0,7 do
  local x=i*170
  box("Plaza",Vector3.new(x,-9.1,0),Vector3.new(130,.45,114),0xdcd4bf,Enum.Material.Concrete)
  for _,a in ipairs({-1,1}) do
   for _,z in ipairs({-45,45}) do
    local tx=x+a*54
    box("Planter",Vector3.new(tx,-8.65,z),Vector3.new(7,1.1,7),0xa2a79c,Enum.Material.Concrete)
    box("Trunk",Vector3.new(tx,-5.4,z),Vector3.new(.7,6,.7),0x9c7757,Enum.Material.Wood)
    box("Canopy",Vector3.new(tx,-1.6,z),Vector3.new(7,7.8,7),0x80ad86,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   end
  end
 end
end
return Tower
]])
add(server,"Script","Main",[[local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local TweenService=game:GetService("TweenService")
local MarketplaceService=game:GetService("MarketplaceService")
local ServerStorage=game:GetService("ServerStorage")
local lobby=Workspace:FindFirstChild("LoadingLobby")
if not lobby then
 lobby=Instance.new("SpawnLocation");lobby.Name="LoadingLobby";lobby.Anchored=true;lobby.Size=Vector3.new(50,1,50);lobby.Position=Vector3.new(0,12,-180);lobby.Neutral=true;lobby.Duration=0;lobby.Parent=Workspace
end
local remotes=Instance.new("Folder");remotes.Name="CleanRemotes";remotes.Parent=ReplicatedStorage
local action=Instance.new("RemoteEvent");action.Name="Action";action.Parent=remotes
local update=Instance.new("RemoteEvent");update.Name="Update";update.Parent=remotes
local status=Instance.new("StringValue");status.Name="StartupStatus";status.Value="Starting cleaning simulator...";status.Parent=remotes
local function module(parent,name)
 local obj=parent and parent:FindFirstChild(name)
 assert(obj and obj:IsA("ModuleScript"),"Missing ModuleScript: "..name)
 return require(obj)
end
local ok,modules=pcall(function()
 return {module(ReplicatedStorage:FindFirstChild("CleanShared"),"Economy"),module(script.Parent,"Data"),module(script.Parent,"World"),module(script.Parent,"Tower")}
end)
if not ok then status.Value="Startup error: "..tostring(modules);warn(status.Value);return end
local Economy,Data,World,Tower=table.unpack(modules)
local plots=Instance.new("Folder");plots.Name="CleaningPlots";plots.Parent=Workspace
local sessions,slots={},{}
Tower.skyline(Workspace)
-- The edit-time demo is removed only after the scripts have initialized.
local preview=Workspace:FindFirstChild("StudioPreview");if preview then preview:Destroy() end
status.Value="Loading your room..."
-- Art direction: warm directional sunlight, cool fill, restrained highlight bloom.
Lighting.ClockTime=16.1;Lighting.GeographicLatitude=31;Lighting.Brightness=2.15;Lighting.GlobalShadows=true
Lighting.Ambient=Color3.fromRGB(94,103,124);Lighting.OutdoorAmbient=Color3.fromRGB(132,148,169)
Lighting.ColorShift_Top=Color3.fromRGB(34,22,9);Lighting.ColorShift_Bottom=Color3.fromRGB(7,13,24)
Lighting.EnvironmentDiffuseScale=.72;Lighting.EnvironmentSpecularScale=.8;Lighting.ShadowSoftness=.35;Lighting.ExposureCompensation=-.12
for _,obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Atmosphere") or obj:IsA("PostEffect") then obj:Destroy() end end
local atmosphere=Instance.new("Atmosphere");atmosphere.Name="CityHaze";atmosphere.Density=.24;atmosphere.Offset=.12;atmosphere.Haze=1.25;atmosphere.Glare=.12;atmosphere.Color=Color3.fromRGB(204,222,244);atmosphere.Decay=Color3.fromRGB(239,190,153);atmosphere.Parent=Lighting
local correction=Instance.new("ColorCorrectionEffect");correction.Name="ArtGrade";correction.Saturation=.08;correction.Contrast=.075;correction.Brightness=.015;correction.TintColor=Color3.fromRGB(255,248,239);correction.Parent=Lighting
local bloom=Instance.new("BloomEffect");bloom.Name="ArtBloom";bloom.Intensity=.16;bloom.Size=18;bloom.Threshold=1.7;bloom.Parent=Lighting
local function now() return Data.now() end
local function allocate()
 local i=1;while slots[i] do i+=1 end;slots[i]=true;return i
end
local function notify(p,kind,amount,position) update:FireClient(p,{event=kind,amount=amount,position=position}) end
local ascend,finish,startBoss
local passes={{key="gold",name="Golden equipment",attribute="GoldMopPassId",suggested=19},{key="trail",name="Rainbow trail",attribute="RainbowTrailPassId",suggested=29}}
local rng=Random.new()
local function passId(pass) local id=ServerStorage:GetAttribute(pass.attribute);return type(id)=="number" and id>0 and math.floor(id) or 0 end
local function send(p,v)
 if not v.world then return end
 local s=v.state;local h=v.house;local upgrades={}
 if not v.upgrades or v.upgradeDirty then
  for _,u in ipairs(Economy.Upgrades) do table.insert(upgrades,{key=u.key,name=u.name,desc=u.desc,level=s.levels[u.key],price=Economy.cost(u,s.levels[u.key])}) end
  v.upgrades=upgrades;v.upgradeDirty=false
 end
 if v.floorStat then v.floorStat.Value=s.level;v.cashStat.Value=math.floor(s.cash) end
 update:FireClient(p,{firing=os.clock()<v.manualUntil,perk=s.perk,warning=v.bossAttack and v.bossAttack.kind,exposed=os.clock()<v.exposed,stunned=os.clock()<v.stunned,
  cash=s.cash,level=s.level,house=h.name,jobs=s.jobs,cleaned=s.cleaned,left=v.left,total=v.total,done=s.completed==true,rate=Economy.rate(s),auto=v.auto,combo=v.combo,upgrades=v.upgrades,tokens=s.tokens,inventory=s.inventory,equipped=s.equipped,bossHp=v.boss and s.bossHp or nil,bossMax=v.boss and v.bossInfo.hp or nil,bossName=v.boss and v.bossInfo.name or nil,bossWins=s.bossWins,modifier=v.modifier.name,passes=v.passView,origin=v.world.origin,width=v.world.width,depth=v.world.depth,targetPosition=v.targetPosition,nextHouse=Economy.house(s.level+1).name,bonus=math.ceil(h.bonus*v.stats.pay*(Economy.milestone(s.level) and 2 or 1)),target=v.target,studio=v.studio,offline=v.offline,charge=s.charge,bestCombo=s.bestCombo,contract=v.contract,contractPaid=s.contractPaid, milestone=Economy.milestone(s.level),ascending=v.ascending==true,altitude=(s.level-1)*Economy.FloorHeight})
end
local function equipMop(character)
 if character:FindFirstChild('CleaningMop') then return end
 local hand=character:FindFirstChild('RightHand') or character:FindFirstChild('Right Arm');if not hand then return end
 local model=Instance.new('Model');model.Name='CleaningMop';model.Parent=character
 local function piece(name,size,c,cf)
  local part=Instance.new('Part');part.Name=name;part.Size=size;part.Color=c;part.Material=Enum.Material.SmoothPlastic;part.Massless=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CFrame=hand.CFrame*cf;part.Parent=model;local weld=Instance.new('WeldConstraint');weld.Part0=hand;weld.Part1=part;weld.Parent=part
 end
 piece('Handle',Vector3.new(.16,3.7,.16),Color3.fromRGB(202,166,112),CFrame.new(0,-1.15,-.35)*CFrame.Angles(.25,0,0))
 piece('MopHead',Vector3.new(1.65,.35,.75),Color3.fromRGB(39,185,222),CFrame.new(0,-2.93,-.8))
 piece('Microfiber',Vector3.new(1.55,.18,.7),Color3.fromRGB(235,248,255),CFrame.new(0,-3.17,-.8))
end
local function styleEquipment(p,v)
 local character=p.Character;if not character then return end
 equipMop(character)
 local mop=character:FindFirstChild("CleaningMop");local head=mop and mop:FindFirstChild("MopHead")
 local weapon=Economy.weapon(v.state.equipped)
 if mop then
  local old=mop:FindFirstChild("WeaponForm");if old then old:Destroy() end
  local form=Instance.new("Folder");form.Name="WeaponForm";form.Parent=mop
  if head and weapon.id~="mop" then
   local function add(name,size,offset,material)
    local part=Instance.new("Part");part.Name=name;part.Size=size;part.CFrame=head.CFrame*CFrame.new(offset);part.Color=Color3.fromRGB(bit32.extract(weapon.color,16,8),bit32.extract(weapon.color,8,8),bit32.extract(weapon.color,0,8));part.Material=material;part.Massless=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false;part.Parent=form;local weld=Instance.new("WeldConstraint");weld.Part0=head;weld.Part1=part;weld.Parent=part;return part
   end
   if weapon.id=="foam" then add("FoamTank",Vector3.new(.65,1.3,.65),Vector3.new(0,.7,0),Enum.Material.SmoothPlastic)
   elseif weapon.id=="vortex" then add("VacuumNozzle",Vector3.new(1.8,.7,1.3),Vector3.new(0,.25,-.3),Enum.Material.Metal)
   elseif weapon.id=="plasma" then for _,a in ipairs({-1,1}) do add("PlasmaBlade",Vector3.new(.3,.35,1.9),Vector3.new(a*.8,.15,0),Enum.Material.Neon) end
   elseif weapon.id=="solar" then add("HammerHead",Vector3.new(2.8,.95,1.1),Vector3.new(0,.5,0),Enum.Material.Metal)
   elseif weapon.id=="nova" then for _,a in ipairs({-1,1}) do add("CannonBarrel",Vector3.new(.65,.65,2.2),Vector3.new(a*.52,.4,-.4),Enum.Material.Neon) end end
  end
 end
 if head then
  head.Color=Color3.fromRGB(bit32.extract(weapon.color,16,8),bit32.extract(weapon.color,8,8),bit32.extract(weapon.color,0,8))
  head.Size=Vector3.new(1.65+.18*(weapon.power-1),.35+.08*(weapon.power-1),.75)
  head.Material=weapon.power>=2.5 and Enum.Material.Neon or Enum.Material.SmoothPlastic
  if v.owned and v.owned.gold then head.Color=Color3.fromRGB(255,209,79);head.Material=Enum.Material.Metal end
 end
 local root=character:FindFirstChild("HumanoidRootPart")
 if root and v.owned and v.owned.trail and not root:FindFirstChild("CosmeticTrail") then
  local a=Instance.new("Attachment");a.Position=Vector3.new(-.7,-1,0);a.Parent=root
  local b=Instance.new("Attachment");b.Position=Vector3.new(.7,-1,0);b.Parent=root
  local trail=Instance.new("Trail");trail.Name="CosmeticTrail";trail.Attachment0=a;trail.Attachment1=b;trail.Lifetime=.35;trail.LightEmission=.6;trail.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,125,160)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(255,220,95)),ColorSequenceKeypoint.new(1,Color3.fromRGB(100,210,255))});trail.Parent=root
 end
end
local function refreshPasses(p,v)
 v.owned=v.owned or {};v.passView={}
 for _,pass in ipairs(passes) do
  local id=passId(pass);local price=nil
  if id>0 then
   local ok,owns=pcall(MarketplaceService.UserOwnsGamePassAsync,MarketplaceService,p.UserId,id);if ok then v.owned[pass.key]=owns end
   local success,info=pcall(MarketplaceService.GetProductInfo,MarketplaceService,id,Enum.InfoType.GamePass);if success and info.IsForSale then price=info.PriceInRobux end
  end
  table.insert(v.passView,{key=pass.key,name=pass.name,price=price,available=id>0 and price~=nil,owned=v.owned[pass.key]==true})
 end
 styleEquipment(p,v)
end
local function teleport(p,v)
 local character=p.Character;if not character or not v.world then return end
 local hum=character:FindFirstChildOfClass("Humanoid");if hum then hum.WalkSpeed=v.stats.speed end
 styleEquipment(p,v);character:PivotTo(CFrame.new(v.world.spawn));local root=character:FindFirstChild("HumanoidRootPart");if root then root.AssemblyLinearVelocity=Vector3.zero end
end
local function build(p,v,ride)
 local previous=v.world
 local s=v.state;v.house=Economy.house(s.level);v.stats=Economy.stats(s.levels);v.modifier=Economy.modifier(s.level)
 local base=Vector3.new(((v.slot-1)%8)*170,0,math.floor((v.slot-1)/8)*170)
 if not v.tower then v.tower=Instance.new("Folder");v.tower.Name="Tower_"..p.UserId;v.tower.Parent=plots end
 local origin=base+Vector3.new(0,Economy.floorY(s.level),0)
 v.world=World.build(v.tower,origin,v.house,s.remaining)
 Tower.build(v.tower,base,s.level)
 if previous then previous.root:Destroy() end
 v.turn=0;v.bossAttack=nil;v.stunned=0;v.exposed=0;v.left=0;v.total=0;v.combo=0;v.lastClean=0;v.target=nil;v.robot=nil;v.marked=nil;v.boss=nil;v.bossInfo=nil
 s.remaining={}
 for i,d in ipairs(v.world.dirt) do s.remaining[i]=d.hp;if d.max>0 and d.position~=origin then v.total+=1 end;if d.hp>0 then v.left+=1 end end
 if v.stats.bot>0 then v.robot=World.robot(v.world.root,v.world.spawn-Vector3.new(0,4.5,0)) end
 v.contract=Economy.contract(s.level,v.total)
 if v.total-v.left>=v.contract.target then s.contractPaid=true end
 if v.left==0 and not s.completed then if Economy.milestone(s.level) then startBoss(p,v) else finish(p,v) end end
 v.world.prompt.Enabled=s.completed==true;v.world.prompt.Triggered:Connect(function(who) if who==p then ascend(p,v) end end)
 if not ride then teleport(p,v) end;send(p,v)
end
local function nearest(v,pos,range)
 local best,index;local min=range*range
 for i,d in ipairs(v.world.dirt) do if d.hp>0 then local delta=d.position-pos;local ds=delta.X*delta.X+delta.Z*delta.Z;if ds<min then min=ds;best=d;index=i end end end
 return best,index
end
finish=function(p,v)
 local s=v.state;if s.completed then return end
 Economy.accrue(s,now());s.completed=true;s.jobs+=1;s.tokens+=1
 local bonus=math.ceil(v.house.bonus*v.stats.pay*(Economy.milestone(s.level) and 2 or 1));s.cash+=bonus;v.world.prompt.Enabled=true;notify(p,"complete",bonus)
 task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end)
end
startBoss=function(p,v)
 if v.boss or v.state.completed then return end
 local info=Economy.boss(v.state.level);v.bossInfo=info
 if v.state.bossHp==nil then v.state.bossHp=info.hp end
 if v.state.bossHp<=0 then finish(p,v);return end
 local pos=v.world.origin+Vector3.new(0,0,0)
 v.boss=World.boss(v.world.root,pos,info);v.bossNext=os.clock()+3;v.bossAttack=nil
 notify(p,"bossStart",0)
end
local function hitBoss(p,v,amount)
 if not v.boss or v.state.completed then return end
 local s=v.state;s.bossHp=math.max(0,s.bossHp-amount)
 if s.bossHp<=0 then
  if v.bossAttack then for _,zone in ipairs(v.bossAttack.parts) do zone:Destroy() end;v.bossAttack=nil end
  v.boss.model:Destroy();v.boss.ring:Destroy();v.boss=nil;s.bossWins+=1;s.tokens+=3;s.cash+=v.bossInfo.reward
  notify(p,"bossWin",v.bossInfo.reward);finish(p,v)
 end
end
local function clean(p,v,d,index,amount,t)
 if not d or d.hp<=0 or v.state.completed then return end
 local s=v.state
 local power=Economy.mastery(s.bossWins)*(s.perk==1 and 1.35 or 1)
 if s.perk==5 and rng:NextNumber()<.2 then power=power*3 end
 d.hp=math.max(0,d.hp-amount*power*(d.stubborn and .65 or 1)*(d.armored and .56 or 1)*v.modifier.power);v.state.remaining[index]=d.hp
 if d.hp>0 then World.progress(d);return end
 World.clean(d);v.left-=1;v.combo=t-v.lastClean<3.2 and v.combo+1 or 1;v.lastClean=t
 local gain=math.ceil(v.house.pay*(s.perk==2 and 1.45 or 1)*(d.armored and 1.8 or 1)*v.stats.pay*v.modifier.pay*(1+math.min(1,(v.combo-1)*.04))*(d.rare and 4 or d.stubborn and 1.5 or 1));s.cash+=gain;s.cleaned+=1;s.charge=math.min(100,s.charge+(s.perk==3 and 2 or 1)*(d.rare and 25 or 14));s.bestCombo=math.max(s.bestCombo,v.combo);notify(p,d.rare and "gold" or "coin",gain,d.position)
 if not s.contractPaid and v.total-v.left>=v.contract.target then s.contractPaid=true;s.cash+=v.contract.reward;notify(p,"contract",v.contract.reward) end
 if v.left==0 then if Economy.milestone(s.level) then startBoss(p,v) else finish(p,v) end end
end
-- Warning footprints are fixed at cast time. Use the same coordinates for hit tests.
local function cast(p,v,root,t)
 local boss=v.boss
 v.turn=v.turn+1
 local rage=v.state.bossHp<=v.bossInfo.hp*.5
 local kind,delay,cooldown=Economy.attack(v.state.level,v.turn,rage)
 local center=boss.position
 local offset=root.Position-center
 local aim=Vector3.new(offset.X,0,offset.Z)
 if aim.Magnitude<.1 then aim=Vector3.new(0,0,1) end
 local cf=CFrame.lookAt(center,center+aim)
 if kind=="mark" then cf=CFrame.new(center+Vector3.new(offset.X,0,offset.Z)) end
 local radius=kind=="mark" and 7 or v.bossInfo.radius
 local lane=kind=="lane" or kind=="cross"
 local width=rage and 4.5 or 3.5
 local length=math.min(v.world.width,v.world.depth)*.48
 local attack={cf=cf,lane=lane,cross=kind=="cross",radius=radius,width=width,length=length,
  impact=t+delay,cooldown=cooldown,parts={},kind=kind}
 v.bossAttack=attack
 for i=1,(attack.cross and 2 or 1) do
  local zone=boss.ring:Clone()
  zone.Name="Danger"
  zone.Shape=lane and Enum.PartType.Block or Enum.PartType.Cylinder
  zone.Size=lane and Vector3.new(width*2,.13,length*2) or Vector3.new(.13,radius*2,radius*2)
  zone.CFrame=cf*CFrame.new(0,.24,0)*(lane and CFrame.Angles(0,(i-1)*math.pi/2,0) or CFrame.Angles(0,0,math.pi/2))
  zone.Transparency=.52
  zone.Color=Color3.fromRGB(255,114,54)
  zone.Parent=v.world.root
  TweenService:Create(zone,TweenInfo.new(delay),{Transparency=.18,Color=Color3.fromRGB(255,46,78)}):Play()
  table.insert(attack.parts,zone)
 end
 notify(p,"bossWarn",0)
end
local function resolve(p,v,root,t)
 local a=v.bossAttack
 local q=a.cf:PointToObjectSpace(root.Position)
 local hit
 if a.lane then
  hit=(math.abs(q.X)<=a.width and math.abs(q.Z)<=a.length) or
   (a.cross and math.abs(q.Z)<=a.width and math.abs(q.X)<=a.length)
 else hit=q.X*q.X+q.Z*q.Z<=a.radius*a.radius end
 for _,zone in ipairs(a.parts) do zone:Destroy() end
 v.bossAttack=nil
 v.bossNext=t+a.cooldown
 if hit then
  local push=(root.Position-v.boss.position)*Vector3.new(1,0,1)
  if push.Magnitude<.1 then push=Vector3.new(1,0,0) end
  root.AssemblyLinearVelocity=push.Unit*38+Vector3.new(0,12,0)
  v.stunned=t+1.05
  notify(p,"bossHit",0)
 else
  v.state.charge=math.min(100,v.state.charge+40)
  v.exposed=t+1.8
  notify(p,"dodge",0)
 end
end
local function step(p,v,dt,t)
 if not v.world or v.closing or v.failed or v.ascending then return end
 if v.lost or (not v.studio and v.lease<now()) then p:Kick("Save session expired. Please rejoin.");return end
 local s=v.state;Economy.accrue(s,now())
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
 v.target=nil
 v.targetPosition=nil
 if root and hum and hum.Health>0 then
  local delta=root.Position-v.world.origin
  if math.abs(delta.X)>v.world.width/2+2 or math.abs(delta.Z)>v.world.depth/2+2 or delta.Y< -8 or delta.Y>30 then teleport(p,v)
  elseif v.boss then
   local boss=v.boss;local dist=(Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(boss.position.X,0,boss.position.Z)).Magnitude
   if v.bossAttack then
    if t>=v.bossAttack.impact then resolve(p,v,root,t) end
   elseif t>=v.bossNext then cast(p,v,root,t) end
   if dist<=math.min(v.bossInfo.radius+1,math.max(7,v.stats.range+(s.perk==4 and 4 or 0))) and t>=v.stunned and (v.auto or t<v.manualUntil) then
    v.targetPosition=boss.position+Vector3.new(0,2.8,0)
    local power=v.stats.power*Economy.weaponPower(s)*Economy.mastery(s.bossWins)*(s.perk==1 and 1.35 or 1)
    if s.perk==5 and rng:NextNumber()<.2 then power=power*3 end
    local limit=v.bossInfo.hp/(13+math.min(10,s.level*.15))
    local damage=math.min(limit,power)*dt*(t<v.exposed and 1.8 or 1)
    s.charge=math.min(100,s.charge+dt*(s.perk==3 and 22 or 11))
    hitBoss(p,v,damage)
   end
  elseif not s.completed then
   local d,i=nearest(v,root.Position,v.stats.range+(s.perk==4 and 4 or 0));if d then v.target=d.hp/d.max;v.targetPosition=d.position;if v.auto or t<v.manualUntil then clean(p,v,d,i,v.stats.power*Economy.weaponPower(s)*dt,t) end end
  end
 end
 if v.stats.bot>0 and not s.completed then
  if not v.robot then v.robot=World.robot(v.world.root,v.world.spawn-Vector3.new(0,4.5,0)) end
  local d,i=nearest(v,v.robot.Position,math.huge);if d then
   local delta=Vector3.new(d.position.X-v.robot.Position.X,0,d.position.Z-v.robot.Position.Z)
   if delta.Magnitude>1.5 then local move=math.min(delta.Magnitude,dt*(9+math.min(12,s.levels.bot*.5)));v.robot.Position+=delta.Unit*move else clean(p,v,d,i,v.stats.bot*dt,t) end
  end
 end
 if t-v.lastClean>3.2 then v.combo=0 end
end
ascend=function(p,v)
 if not v or v.closing or v.failed or v.ascending or not v.state.completed then return end
 v.ascending=true;local s=v.state;local oldPerk=s.perk;s.perk=nil;local oldLevel=s.level;local oldRemaining=s.remaining;local oldContract=s.contractPaid;local oldBossHp=s.bossHp
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if root then root.Anchored=true end
 notify(p,"ascend",oldLevel+1)
 s.level+=1;s.remaining=nil;s.completed=false;s.contractPaid=false;s.bossHp=nil
 local ok,err=pcall(build,p,v,true)
 if not ok then
  warn("Floor transition failed",err);s.perk=oldPerk;s.level=oldLevel;s.remaining=oldRemaining;s.completed=true;s.contractPaid=oldContract;s.bossHp=oldBossHp;v.failed=true
  if root then root.Anchored=false end;v.ascending=false;status.Value="Floor generation error: "..tostring(err);return
 end
 if root and root.Parent and oldLevel%Economy.SectorFloors~=0 then
  local tween=TweenService:Create(root,TweenInfo.new(.85,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=CFrame.new(v.world.spawn)})
  tween:Play();task.wait(.87)
 else task.wait(.35) end
 if root and root.Parent then root.Anchored=false end
 if sessions[p]~=v or v.closing then return end
 teleport(p,v);v.ascending=false;send(p,v)
 task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end)
end
local function joined(p)
 local ok,v,err=pcall(Data.load,p);if not ok then status.Value='Save load error: '..tostring(v);warn(status.Value);return end;if not v then if p.Parent then p:Kick(err) end;return end
 if not p.Parent then Data.save(v,true);return end
 -- Studio-only preview never touches a persistent profile.
 local preview=ServerStorage:GetAttribute("CleanPreviewFloor")
 if v.studio and game:GetService("RunService"):IsStudio() and type(preview)=="number" and preview>=1 and preview<=250 then
  local s=v.state
  s.level=math.floor(preview);s.tokens=40;s.cash=5000;s.charge=100
  s.levels.power=math.ceil(s.level*.7);s.levels.sweep=math.ceil(s.level*.6)
  if Economy.milestone(s.level) and ServerStorage:GetAttribute("CleanPreviewBoss")==true then
   s.remaining=table.create(Economy.house(s.level).count,0)
  end
 end
 local leaderboard=Instance.new("Folder");leaderboard.Name="leaderstats";leaderboard.Parent=p
 v.floorStat=Instance.new("IntValue");v.floorStat.Name="Floor";v.floorStat.Value=v.state.level;v.floorStat.Parent=leaderboard
 v.cashStat=Instance.new("NumberValue");v.cashStat.Name="Cash";v.cashStat.Value=math.floor(v.state.cash);v.cashStat.Parent=leaderboard
 v.owned={};v.slot=allocate();v.auto=true;v.manualUntil=0;v.lastAction=0;v.lastSave=now();sessions[p]=v
 p.CharacterAdded:Connect(function(char) char:WaitForChild("HumanoidRootPart",10);task.defer(function() if sessions[p]==v then teleport(p,v) end end) end)
 local ok,err=pcall(build,p,v)
 if not ok then status.Value="Room generation error: "..tostring(err);warn(status.Value);v.failed=true;return end
 status.Value="Ready"
 task.spawn(function() refreshPasses(p,v);if sessions[p]==v then send(p,v) end end)
 if p.Character then task.defer(function() if sessions[p]==v then teleport(p,v) end end) end
end
local function leaving(p)
 local v=sessions[p];if not v or v.closing then return end;v.closing=true
 Economy.accrue(v.state,now());local start=os.clock()
 while v.saving and os.clock()-start<10 do task.wait(.1) end
 Data.save(v,true);sessions[p]=nil;slots[v.slot]=nil;if v.tower then v.tower:Destroy() elseif v.world then v.world.root:Destroy() end
end
action.OnServerEvent:Connect(function(p,kind,key)
 local v=sessions[p];if not v or v.closing or v.failed or v.lost or type(kind)~="string" then return end
 local t=os.clock();if t-v.lastAction<.075 then return end;v.lastAction=t
 if kind=="ready" then send(p,v);return end
 if v.ascending then return end
 if kind=="perk" and not v.state.perk and not v.state.completed then
  local a,b=Economy.offer(v.state.level)
  if key==a or key==b then v.state.perk=key;notify(p,"perk",0) end
 elseif kind=="auto" then v.auto=not v.auto
 elseif kind=="clean" then v.manualUntil=t+.45
 elseif kind=="buy" and type(key)=="string" then
  if Economy.purchase(v.state,key,now()) then v.stats=Economy.stats(v.state.levels);v.upgradeDirty=true;local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if hum then hum.WalkSpeed=v.stats.speed end;styleEquipment(p,v);notify(p,"upgrade",0) end
 elseif kind=="roll" then
  local weapon=Economy.roll(v.state,rng:NextInteger(1,100));if weapon then update:FireClient(p,{event="equipment",name=weapon.name,rarity=weapon.rarity,amount=0}) end
 elseif kind=="equip" and type(key)=="string" and v.state.inventory[key] then v.state.equipped=key;styleEquipment(p,v)
 elseif kind=="craft" and type(key)=="string" then
  local weapon=Economy.weapon(key);local price=({foam=5,vortex=8,plasma=14,solar=22,nova=35})[key];if price and v.state.tokens>=price then v.state.tokens-=price;v.state.inventory[key]=(v.state.inventory[key] or 0)+1;v.state.equipped=key;styleEquipment(p,v) end
 elseif kind=="pass" and type(key)=="string" then
  if t-(v.lastPass or -10)<3 then return end;v.lastPass=t
  for _,pass in ipairs(passes) do if pass.key==key and not v.owned[pass.key] then local id=passId(pass);if id>0 then for _,offer in ipairs(v.passView or {}) do if offer.key==key and offer.available then pcall(MarketplaceService.PromptGamePassPurchase,MarketplaceService,p,id);break end end end;break end end
 elseif kind=="next" and v.state.completed then ascend(p,v);return
 elseif kind=="sweep" and v.state.charge>=100 and not v.state.completed then
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if not root or not hum or hum.Health<=0 then return end
  local delta=root.Position-v.world.origin;if math.abs(delta.X)>v.world.width/2 or math.abs(delta.Z)>v.world.depth/2 or delta.Y<0 or delta.Y>15 then return end
  if v.boss and t<v.stunned then return end
  if v.boss then local distance=(Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(v.boss.position.X,0,v.boss.position.Z)).Magnitude;if distance<=v.stats.sweepRadius then v.state.charge=0;World.sweep(v.world.root,Vector3.new(root.Position.X,v.world.origin.Y,root.Position.Z),v.stats.sweepRadius);notify(p,"sweep",0);hitBoss(p,v,math.min(v.bossInfo.hp*.22,v.stats.sweep*Economy.weaponPower(v.state)*2*Economy.mastery(v.state.bossWins)));send(p,v) end;return end
  local found=false;for _,d in ipairs(v.world.dirt) do if d.hp>0 and (Vector3.new(d.position.X-root.Position.X,0,d.position.Z-root.Position.Z)).Magnitude<=v.stats.sweepRadius then found=true;break end end
  if not found then return end
  v.state.charge=0;World.sweep(v.world.root,Vector3.new(root.Position.X,v.world.origin.Y,root.Position.Z),v.stats.sweepRadius);notify(p,"sweep",0)
  for i,d in ipairs(v.world.dirt) do if d.hp>0 and (Vector3.new(d.position.X-root.Position.X,0,d.position.Z-root.Position.Z)).Magnitude<=v.stats.sweepRadius then clean(p,v,d,i,v.stats.sweep*Economy.weaponPower(v.state),t) end end
 elseif kind=="return" then teleport(p,v)
 else return end
 send(p,v)
end)
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased) if purchased and sessions[p] then task.spawn(function() local v=sessions[p];if v then refreshPasses(p,v);if sessions[p]==v then send(p,v) end end end) end end)
Players.PlayerAdded:Connect(joined);Players.PlayerRemoving:Connect(leaving)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(joined,p) end
task.spawn(function()
 local last=os.clock();local elapsed=0
 while true do task.wait(.12);local t=os.clock();local dt=math.min(.25,t-last);last=t;elapsed+=dt
  for p,v in pairs(sessions) do if not v.closing and not v.failed then local ok,err=pcall(step,p,v,dt,t);if not ok then status.Value='Gameplay error: '..tostring(err);warn(status.Value);v.failed=true end;if elapsed>=.32 and not v.closing then send(p,v) end;if now()-v.lastSave>=40 and not v.saving and not v.ascending then v.lastSave=now();task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end) end end end
  if elapsed>=.32 then elapsed=0 end
 end
end)
game:BindToClose(function()
 for p in pairs(sessions) do task.spawn(leaving,p) end
 local start=os.clock();while next(sessions) and os.clock()-start<25 do task.wait(.1) end
end)
]])
add(client,"LocalScript","Main",[[local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local SoundService=game:GetService("SoundService")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Debris=game:GetService("Debris")
local StarterGui=game:GetService("StarterGui")
local Economy=require(ReplicatedStorage:WaitForChild("CleanShared"):WaitForChild("Economy"))
task.spawn(function() for _=1,5 do local ok=pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end);if ok then break end;task.wait(.5) end end)
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("CleanRemotes",10)
if not remotes then
 local g=Instance.new("ScreenGui");g.Name="CleanStartupError";g.Parent=player:WaitForChild("PlayerGui");local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,100);t.Position=UDim2.new(.05,0,.4,0);t.TextWrapped=true;t.TextScaled=true;t.Text="Server did not start. Open the Studio Output or press F9 for diagnostics.";t.Parent=g;return
end
local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local gui=Instance.new("ScreenGui");gui.Name="CleanHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild("PlayerGui")
player.CameraMaxZoomDistance=130
local overview=false;local currentView;local controls;task.spawn(function() local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end);if ok then controls=result;if overview then controls:Disable() end end end);local lowGraphics=false;local graphicsMode="AUTO";local slowFrames=0;local fastFrames=0;local viewAngle=.85;local lastFrame=0;local frames=0;local lastFps=os.clock()
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ink=Color3.fromRGB(38,47,58);local paper=Color3.fromRGB(252,249,240);local green=Color3.fromRGB(116,220,175);local gold=Color3.fromRGB(247,204,116);local blue=Color3.fromRGB(173,208,224);local mutedText=Color3.fromRGB(98,111,121)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function stroke(o) local s=Instance.new("UIStroke");s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Color=Color3.fromRGB(121,150,172);s.Thickness=1;s.Transparency=.4;s.Parent=o end
local function panel(parent,pos,size)
 local f=Instance.new("Frame");f.Position=pos;f.Size=size;f.BackgroundColor3=paper;f.BorderSizePixel=0;round(f);stroke(f);f.Parent=parent;return f
end
local function label(parent,text,pos,size,fontSize,c)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=pos;l.Size=size;l.Text=text;l.Font=Enum.Font.GothamMedium;l.TextColor3=c or ink;l.TextScaled=true;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.None;l.Parent=parent;local lim=Instance.new("UITextSizeConstraint");lim.MinTextSize=8;lim.MaxTextSize=fontSize;lim.Parent=l;return l
end
local function button(parent,text,pos,size,c,fn)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.BackgroundColor3=c or green;b.TextColor3=ink;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextScaled=true;b.TextSize=14;b.TextStrokeTransparency=1;b.AutoButtonColor=true;round(b,11);stroke(b)
 local gradient=Instance.new("UIGradient");gradient.Rotation=90;gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(214,231,246));gradient.Parent=b
 local scale=Instance.new("UIScale");scale.Parent=b
 b.Activated:Connect(function() local base=b:GetAttribute("ButtonScale") or 1;scale.Scale=base*.92;TweenService:Create(scale,TweenInfo.new(.23,Enum.EasingStyle.Back),{Scale=base}):Play() end)
 b.Parent=parent;local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=9;limit.MaxTextSize=15;limit.Parent=b;local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,6);pad.PaddingRight=UDim.new(0,6);pad.Parent=b;if fn then b.Activated:Connect(fn) end;return b
end
local function money(n)
 if n>=1e15 then return string.format("%.2e",n) elseif n>=1e9 then return string.format("%.2fB",n/1e9) elseif n>=1e6 then return string.format("%.2fM",n/1e6) end
 local s=tostring(math.floor(n));local a=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","");return a
end
local wallet=panel(gui,UDim2.fromOffset(12,10),UDim2.fromOffset(208,119))
local brand=label(wallet,"CLEANING TYCOON",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,20),14,mutedText);brand.Font=Enum.Font.GothamBold
local cash=label(wallet,"$0",UDim2.fromOffset(12,28),UDim2.new(1,-24,0,38),30,Color3.fromRGB(20,155,91));cash.Font=Enum.Font.GothamBold
local income=label(wallet,"+$0.25/sec passive",UDim2.fromOffset(10,65),UDim2.new(1,-20,0,20),12,Color3.fromRGB(26,138,99))
local count=label(wallet,"Loading save...",UDim2.fromOffset(10,85),UDim2.new(1,-20,0,20),11)
local job=panel(gui,UDim2.new(1,-12,0,10),UDim2.fromOffset(244,151));job.AnchorPoint=Vector2.new(1,0)
local level=label(job,"FLOOR 1",UDim2.fromOffset(10,7),UDim2.new(1,-20,0,18),12)
local title=label(job,"Loading...",UDim2.fromOffset(10,24),UDim2.new(1,-20,0,25),19);title.Font=Enum.Font.GothamBold
local bar=Instance.new("Frame");bar.Position=UDim2.fromOffset(10,53);bar.Size=UDim2.new(1,-20,0,15);bar.BackgroundColor3=Color3.fromRGB(216,227,235);bar.ClipsDescendants=true;bar.Parent=job;round(bar,7)
local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=green;fill.BorderSizePixel=0;fill.Parent=bar;round(fill,7)
local progress=label(job,"0% clean",UDim2.fromOffset(10,70),UDim2.new(1,-20,0,18),11)
local bonus=label(job,"",UDim2.fromOffset(10,89),UDim2.new(1,-20,0,18),12,mutedText)
local contract=label(job,"",UDim2.fromOffset(10,110),UDim2.new(1,-20,0,18),11,mutedText)
local altitude=label(job,"",UDim2.fromOffset(10,130),UDim2.new(1,-20,0,15),10,mutedText)
local towerBtn=button(gui,"TOWER VIEW [V]",UDim2.new(1,-12,0,174),UDim2.fromOffset(154,35),blue);towerBtn.AnchorPoint=Vector2.new(1,0)
local qualityBtn=button(gui,"GRAPHICS: AUTO",UDim2.new(1,-12,0,216),UDim2.fromOffset(154,31),paper);qualityBtn.AnchorPoint=Vector2.new(1,0)
local perfLabel=label(gui,"",UDim2.new(1,-166,0,251),UDim2.fromOffset(154,20),11,ink);perfLabel.TextXAlignment=Enum.TextXAlignment.Right;perfLabel.TextStrokeColor3=paper;perfLabel.TextStrokeTransparency=.2
local function setOverview(value)
 overview=value;local cam=workspace.CurrentCamera;if not cam then return end
 towerBtn.Text=overview and "PLAY VIEW [V]" or "TOWER VIEW [V]"
 if overview then if controls then controls:Disable() end;cam.CameraType=Enum.CameraType.Scriptable
 else if controls then controls:Enable() end;cam.CameraType=Enum.CameraType.Custom;local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if hum then cam.CameraSubject=hum end end
end
towerBtn.Activated:Connect(function() setOverview(not overview) end)
local refreshArt
local optionalArt={}
local function trackOptional(obj)
 if obj:IsA("BasePart") and obj:GetAttribute("OptionalArt")==true then optionalArt[obj]=true;obj.LocalTransparencyModifier=lowGraphics and 1 or 0 end
end
local function refreshOptional()
 for obj in pairs(optionalArt) do if obj.Parent then obj.LocalTransparencyModifier=lowGraphics and 1 or 0 else optionalArt[obj]=nil end end
end
task.defer(function()
 for _,obj in ipairs(workspace:GetDescendants()) do trackOptional(obj) end
 workspace.DescendantAdded:Connect(function(obj) task.defer(function() if obj.Parent then trackOptional(obj) end end) end)
 workspace.DescendantRemoving:Connect(function(obj) optionalArt[obj]=nil end)
end)
local function applyGraphics(low)
 if lowGraphics==low then return end
 lowGraphics=low;Lighting.GlobalShadows=not low
 for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("BloomEffect") then fx.Enabled=not low end end
 refreshOptional();if refreshArt then task.defer(refreshArt) end
end
qualityBtn.Activated:Connect(function()
 graphicsMode=graphicsMode=="AUTO" and "HIGH" or graphicsMode=="HIGH" and "FAST" or "AUTO"
 qualityBtn.Text="GRAPHICS: "..graphicsMode;slowFrames=0;fastFrames=0
 if graphicsMode~="AUTO" then applyGraphics(graphicsMode=="FAST") else applyGraphics(false) end
end)
local localFX=Instance.new("Folder");localFX.Name="LocalCleaningEffects";localFX.Parent=workspace
local marker=Instance.new("Part");marker.Name="CleaningTarget";marker.Shape=Enum.PartType.Cylinder;marker.Size=Vector3.new(.08,3.3,3.3);marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false;marker.CastShadow=false;marker.Material=Enum.Material.Neon;marker.Color=Color3.fromRGB(107,236,187);marker.Transparency=1;marker.Parent=localFX
-- One reusable client-side rounded mesh. Collision stays on the authoritative server parts.
-- If dynamic mesh permissions or memory are unavailable, the regular geometry remains visible.
local roundedTemplate,roundedSource
local visualFolder=Instance.new("Folder");visualFolder.Name="LocalRoundedFurniture";visualFolder.Parent=localFX
local replacements={};local artBusy=false;local artKey="";local artAvailable=true;local pendingArt=false
local function makeRoundedTemplate()
 local assets=game:GetService("AssetService")
 local mesh=assets:CreateEditableMesh();if not mesh then return nil end
 local n=Vector3.new
 local faces={{n(1,0,0),n(0,1,0),n(0,0,1)},{n(-1,0,0),n(0,1,0),n(0,0,-1)},{n(0,1,0),n(0,0,1),n(1,0,0)},{n(0,-1,0),n(0,0,1),n(-1,0,0)},{n(0,0,1),n(1,0,0),n(0,1,0)},{n(0,0,-1),n(-1,0,0),n(0,1,0)}}
 local coords={-.5,-.44,-.38,.38,.44,.5};local core=.38
 for _,face in ipairs(faces) do
  local ids,normals,uvs={},{},{}
  for i,u in ipairs(coords) do for j,v in ipairs(coords) do
   local raw=face[1]*.5+face[2]*u+face[3]*v
   local center=n(math.clamp(raw.X,-core,core),math.clamp(raw.Y,-core,core),math.clamp(raw.Z,-core,core))
   local normal=(raw-center).Unit;local p=center+normal*.12;local k=(i-1)*6+j
   ids[k]=mesh:AddVertex(p);normals[k]=mesh:AddNormal(normal);uvs[k]=mesh:AddUV(Vector2.new(u+.5,v+.5))
  end end
  local function tri(a,b,c)
   local id=mesh:AddTriangle(ids[a],ids[b],ids[c]);mesh:SetFaceNormals(id,{normals[a],normals[b],normals[c]});mesh:SetFaceUVs(id,{uvs[a],uvs[b],uvs[c]})
  end
  for i=1,5 do for j=1,5 do local a=(i-1)*6+j;tri(a,a+6,a+7);tri(a,a+7,a+1) end end
 end
 local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic})
 part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
 roundedSource=mesh;return part
end
local function restoreArt()
 for source,visual in pairs(replacements) do if source.Parent then source.LocalTransparencyModifier=0 end;visual:Destroy() end
 table.clear(replacements)
end
refreshArt=function()
 if artBusy then pendingArt=true;return end;artBusy=true;pendingArt=false
 local ok,err=pcall(function()
  local view=currentView
  if lowGraphics or not view or not artAvailable then restoreArt();return end
  if not roundedTemplate then
   local success,part=pcall(makeRoundedTemplate)
   if not success or not part then artAvailable=false;return end
   roundedTemplate=part
  end
  local plots=workspace:FindFirstChild("CleaningPlots");local own=plots and plots:FindFirstChild("Tower_"..player.UserId)
  local floor=own and own:FindFirstChild("Level_"..view.level)
  if not floor then restoreArt();return end
  for source,visual in pairs(replacements) do if not source:IsDescendantOf(floor) then if source.Parent then source.LocalTransparencyModifier=0 end;visual:Destroy();replacements[source]=nil end end
  local count=0;for _ in pairs(replacements) do count+=1 end
  for _,source in ipairs(floor:GetDescendants()) do
   if count>=36 then break end
   if source:IsA("BasePart") and source:GetAttribute("ArtBevel")==true and not replacements[source] then
    local visual=roundedTemplate:Clone()
    visual.Name="Rounded_"..source.Name;visual.Size=source.Size;visual.CFrame=source.CFrame;visual.Color=source.Color;visual.Material=source.Material;visual.CastShadow=source.CastShadow
    visual.Parent=visualFolder;source.LocalTransparencyModifier=1;replacements[source]=visual;count+=1
   end
  end
 end)
 if not ok then restoreArt();artAvailable=false;warn("Rounded furniture fallback",err) end
 artBusy=false;if pendingArt then task.defer(refreshArt) end
end
task.spawn(function()
 while gui.Parent do task.wait(1.5);if currentView then refreshArt() end end
 restoreArt();visualFolder:Destroy();if roundedTemplate then roundedTemplate:Destroy() end;if roundedSource then roundedSource:Destroy() end
end)
local fxCount=0
local function cleaningFX(position,goldMess,amount)
 if typeof(position)~="Vector3" or fxCount>=8 then return end
 fxCount+=1
 local p=Instance.new("Part");p.Size=Vector3.one*.1;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Position=position+Vector3.new(0,.6,0);p.Parent=localFX
 local em=Instance.new("ParticleEmitter");em.Texture="rbxasset://textures/particles/sparkles_main.dds";em.Rate=0;em.Lifetime=NumberRange.new(.25,.55);em.Speed=NumberRange.new(3,6);em.SpreadAngle=Vector2.new(160,160);em.Color=ColorSequence.new(goldMess and gold or green,Color3.new(1,1,1));em.Parent=p;em:Emit(lowGraphics and 5 or 12)
 local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(100,32);tag.StudsOffset=Vector3.new(0,1.2,0);tag.AlwaysOnTop=true;tag.MaxDistance=60;tag.Parent=p
 local t=label(tag,"+$"..tostring(math.floor(amount)),UDim2.fromScale(0,0),UDim2.fromScale(1,1),19,goldMess and gold or green);t.TextXAlignment=Enum.TextXAlignment.Center;t.TextStrokeTransparency=.25;t.Font=Enum.Font.GothamBold
 TweenService:Create(tag,TweenInfo.new(.65,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffset=Vector3.new(0,3.5,0)}):Play();TweenService:Create(t,TweenInfo.new(.65),{TextTransparency=1,TextStrokeTransparency=1}):Play()
 Debris:AddItem(p,.8);task.delay(.8,function() fxCount=math.max(0,fxCount-1) end)
end
RunService.RenderStepped:Connect(function(dt)
 frames+=1;local now=os.clock();if now-lastFps>=1 then local fps=math.floor(frames/(now-lastFps)+.5);perfLabel.Text=fps.." FPS";frames=0;lastFps=now;if graphicsMode=="AUTO" then if fps<43 then slowFrames+=1;fastFrames=0 elseif fps>57 then fastFrames+=1;slowFrames=0 else slowFrames=0;fastFrames=0 end;if slowFrames>=2 then applyGraphics(true);slowFrames=0 elseif fastFrames>=10 and lowGraphics then fastFrames=0 end;qualityBtn.Text=lowGraphics and "AUTO: FAST" or "AUTO: HIGH" end end
 local v=currentView;local cam=workspace.CurrentCamera
 if v and v.targetPosition and not overview then marker.CFrame=CFrame.new(v.targetPosition+Vector3.new(0,.06,0))*CFrame.Angles(0,0,math.pi/2);marker.Transparency=.78+.08*math.sin(now*6) else marker.Transparency=1 end
 if overview and cam and v and v.origin then
  if UserInputService:IsKeyDown(Enum.KeyCode.Left) or UserInputService:IsKeyDown(Enum.KeyCode.A) then viewAngle-=dt*.8 end
  if UserInputService:IsKeyDown(Enum.KeyCode.Right) or UserInputService:IsKeyDown(Enum.KeyCode.D) then viewAngle+=dt*.8 end
  local floors=math.min(5,(v.level-1)%256);local center=v.origin-Vector3.new(0,floors*Economy.FloorHeight*.5,0);local distance=math.max(v.width or 72,v.depth or 54)*1.15+floors*7
  local target=CFrame.lookAt(center+Vector3.new(math.sin(viewAngle)*distance,38+floors*3,math.cos(viewAngle)*distance),center)
  cam.CFrame=cam.CFrame:Lerp(target,1-math.exp(-dt*9))
 end
end)
local shop=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.88,0,.76,0));shop.AnchorPoint=Vector2.new(.5,.5);shop.Visible=false;shop.ZIndex=5
local shopConstraint=Instance.new("UISizeConstraint");shopConstraint.MaxSize=Vector2.new(430,460);shopConstraint.Parent=shop
label(shop,"UPGRADE SHOP",UDim2.fromOffset(12,9),UDim2.new(1,-65,0,30),20).ZIndex=6
local close=button(shop,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,30),Color3.fromRGB(255,170,170),function() shop.Visible=false end);close.ZIndex=6
local list=Instance.new("ScrollingFrame");list.BackgroundTransparency=1;list.BorderSizePixel=0;list.Position=UDim2.fromOffset(10,49);list.Size=UDim2.new(1,-20,1,-59);list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ScrollBarThickness=5;list.ZIndex=6;list.Parent=shop
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,8);layout.Parent=list
local rows={}
local function rowFor(u)
 local f=panel(list,UDim2.new(),UDim2.new(1,-7,0,65));f.ZIndex=6
 local name=label(f,u.name,UDim2.fromOffset(8,3),UDim2.new(1,-125,0,24),15);name.ZIndex=7
 local desc=label(f,u.desc,UDim2.fromOffset(8,27),UDim2.new(1,-125,0,17),12);desc.ZIndex=7
 local lv=label(f,"LEVEL 0",UDim2.fromOffset(8,45),UDim2.new(1,-125,0,15),11);lv.ZIndex=7
 local key=u.key;local buy=button(f,"$0",UDim2.new(1,-108,0,12),UDim2.fromOffset(98,34),green,function() action:FireServer("buy",key) end);buy.ZIndex=7
 local r={level=lv,buy=buy};rows[key]=r;return r
end
local upgradesBtn=button(gui,"UPGRADES [B]",UDim2.fromOffset(12,143),UDim2.fromOffset(154,38),gold,function() shop.Visible=not shop.Visible end)
local auto=button(gui,"AUTO CLEAN: ON",UDim2.fromOffset(12,189),UDim2.fromOffset(154,35),green,function() action:FireServer("auto") end)
local muted=false
local musicOn=true
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,231),UDim2.fromOffset(154,31),paper,function() if muted then muted=false;musicOn=true elseif musicOn then musicOn=false else muted=true end end)
soundBtn.Activated:Connect(function() soundBtn.Text=muted and "SOUND: OFF" or musicOn and "SOUND: ON" or "FX ONLY" end)
local returnBtn=button(gui,"RETURN TO FLOOR",UDim2.fromOffset(12,269),UDim2.fromOffset(154,31),paper,function() action:FireServer("return") end)
local clean=button(gui,"CLEAN [E]",UDim2.new(.5,-130,1,-62),UDim2.fromOffset(112,42),green,function() action:FireServer("clean") end)
local sweepBtn=button(gui,"POWER SWEEP 0%",UDim2.new(.5,-8,1,-62),UDim2.fromOffset(145,42),blue,function() action:FireServer("sweep") end)
local target=label(gui,'',UDim2.new(.5,-95,1,-93),UDim2.fromOffset(190,24),13,ink);target.TextXAlignment=Enum.TextXAlignment.Center;target.TextStrokeColor3=paper;target.TextStrokeTransparency=.15
local combo=label(gui,"",UDim2.new(.5,-100,0,166),UDim2.fromOffset(200,32),20,gold);combo.TextXAlignment=Enum.TextXAlignment.Center;combo.TextStrokeTransparency=.2
local toast=label(gui,"",UDim2.new(.5,-170,.29,0),UDim2.fromOffset(340,55),24,green);toast.TextXAlignment=Enum.TextXAlignment.Center;toast.TextStrokeTransparency=.2
local complete=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.86,0,0,230));complete.AnchorPoint=Vector2.new(.5,.5);complete.Visible=false;complete.ZIndex=4
local completeConstraint=Instance.new("UISizeConstraint");completeConstraint.MaxSize=Vector2.new(420,230);completeConstraint.Parent=complete
local heading=label(complete,"FLOOR COMPLETE!",UDim2.fromOffset(12,12),UDim2.new(1,-24,0,35),23);heading.TextXAlignment=Enum.TextXAlignment.Center;heading.ZIndex=5
local nextText=label(complete,"Next room",UDim2.fromOffset(12,57),UDim2.new(1,-24,0,28),16);nextText.TextXAlignment=Enum.TextXAlignment.Center;nextText.ZIndex=5
local rewardText=label(complete,"",UDim2.fromOffset(15,88),UDim2.new(1,-30,0,22),13,mutedText);rewardText.TextXAlignment=Enum.TextXAlignment.Center;rewardText.ZIndex=5
local nextBtn=button(complete,"TAKE ELEVATOR",UDim2.fromOffset(15,119),UDim2.new(1,-30,0,46),green,function() action:FireServer("next") end);nextBtn.ZIndex=5
local shopBtn=button(complete,"BUY UPGRADES",UDim2.fromOffset(15,177),UDim2.new(1,-30,0,36),gold,function() shop.Visible=true end);shopBtn.ZIndex=5
local welcome=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.85,0,0,150));welcome.AnchorPoint=Vector2.new(.5,.5);welcome.Visible=false;welcome.ZIndex=8
local welcomeConstraint=Instance.new("UISizeConstraint");welcomeConstraint.MaxSize=Vector2.new(350,150);welcomeConstraint.Parent=welcome
local wl=label(welcome,"WELCOME BACK!",UDim2.fromOffset(12,10),UDim2.new(1,-24,0,28),20);wl.TextXAlignment=Enum.TextXAlignment.Center;wl.ZIndex=9
local earned=label(welcome,"",UDim2.fromOffset(12,45),UDim2.new(1,-24,0,34),24,Color3.fromRGB(20,155,91));earned.TextXAlignment=Enum.TextXAlignment.Center;earned.ZIndex=9
local nice=button(welcome,"NICE! (Already credited)",UDim2.fromOffset(12,94),UDim2.new(1,-24,0,40),green,function() welcome.Visible=false end);nice.ZIndex=9
-- Original step scores. A shared pool bounds polyphony during large sweeps.
local voices={}
local voice=0
local function note(pitch,gain,length,sample)
 if muted then return end
 voice=voice%14+1
 local channel=voices[voice]
 if not channel then
  channel={sound=Instance.new("Sound")}
  channel.sound.Parent=SoundService
  voices[voice]=channel
 end
 if channel.fade then channel.fade:Cancel() end
 local s=channel.sound
 s:Stop()
 s.SoundId="rbxasset://sounds/"..(sample or "electronicpingshort.wav")
 s.PlaybackSpeed=2^(pitch/12);s.Volume=gain;s:Play()
 channel.fade=TweenService:Create(s,TweenInfo.new(length,Enum.EasingStyle.Quad),{Volume=0})
 channel.fade:Play()
end
local scores={
 {0,4,7,12,9,7,4,false,2,5,9,12,11,7,2,false},
 {7,false,10,12,15,12,false,7,5,8,12,8,5,false,3,5},
 {12,7,0,4,9,4,0,false,5,9,12,16,14,9,7,false},
 {0,0,7,false,3,0,10,7,0,0,8,7,5,3,2,-2}
}
local lastCoin=0
local cues={coin={4},gold={7,12,16},contract={0,4,7},equipment={2,7,11,14},
 complete={0,4,7,12,16},bossStart={-12,-5,-9,0},bossWin={0,7,12,16,19},
 bossWarn={-5,-5},bossHit={-7,-14},dodge={7,14},perk={4,9},ascend={0,5,9,12},
 sweep={-7,0,7,12},upgrade={4,7,12}}
local function play(kind)
 if muted then return end
 if kind=="coin" then
  if os.clock()-lastCoin<.1 then return end
  lastCoin=os.clock()
 end
 if kind=="sweep" or kind=="bossHit" then note(kind=="sweep" and 6 or -4,.31,.38,"action_jump.mp3") end
 for i,pitch in ipairs(cues[kind] or {}) do
  task.delay((i-1)*.09,note,pitch,kind=="coin" and .15 or .29,.35)
 end
end
task.spawn(function()
 local beat,index=0,0
 while gui.Parent do
  local v=currentView
  if v and not muted and musicOn then
   local track=v.bossHp and 4 or (v.level-1)%3+1
   if index~=track then beat=0;index=track end
   local n=beat%16+1
   local transpose=({0,-3,2,-5})[math.floor(beat/16)%4+1]
   local pitch=scores[track][n]
   if pitch then note(pitch+transpose-4,.083,.35) end
   if beat%4==0 then note(transpose-16,.105,.54) end
   if beat%4==2 then note(-6,.055,.11,"action_jump.mp3") end
   beat=beat+1
  end
  task.wait(index==4 and (v and v.bossHp and v.bossHp<v.bossMax*.5 and .154 or .19) or .28)
 end
end)
-- Active-floor scenery only. All scenery is anchored, local and non-queryable.
local function buildStage(v,fast)
 local folder=Instance.new("Folder")
 folder.Name="Showroom"
 folder.Parent=localFX
 local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
 local palette={
  {"HONEY HOUSE","F7AE52","F46859","214E57",16.4},
  {"BUBBLE BAR","FF809D","FFCB91","783651",15},
  {"PIXEL CLUB","AD74FF","43F8EE","291F5B",19.3},
  {"SKYLINE","4CC7DE","F7CE76","174964",13},
  {"PIT STOP","FF763E","F8DC69","273446",17},
  {"IN BLOOM","63CC88","FFE382","22605B",14},
  {"POWER UP","F45572","63D9F3","232F57",15.5},
  {"GRAND ROYALE","D7A6FA","FFDB88","422956",17.8},
  {"SUNSET BAY","12CABA","FF8066","174868",16.9},
  {"ORBIT","8594FF","7EFAFF","27204C",19.1}
 }
 local theme=(v.level-1)%10+1
 local data=palette[theme]
 local primary,accent,dark=Color3.fromHex(data[2]),Color3.fromHex(data[3]),Color3.fromHex(data[4])
 local white=Color3.fromRGB(255,246,220)
 local neon,metal,ball=Enum.Material.Neon,Enum.Material.Metal,Enum.PartType.Ball
 local w,d=v.width,v.depth
 local base=C(v.origin)
 local function part(name,cf,size,c,mat,shape)
  local p=Instance.new("Part")
  p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  p.Size=size;p.CFrame=base*cf;p.Color=c;p.Material=mat or Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end
  p.Parent=folder
  return p
 end
 TweenService:Create(Lighting,TweenInfo.new(1.4),{ClockTime=data[5],ExposureCompensation=data[5]>18 and .24 or -.08}):Play()
 local grade=Lighting:FindFirstChild("ArtGrade")
 if grade then TweenService:Create(grade,TweenInfo.new(1),{TintColor=Color3.new(1,1,1):Lerp(primary,.068),Saturation=.17,Contrast=.1}):Play() end
 local sign=part("Marquee",C(0,8.35,-d/2),V(21,2.9,.55),dark,metal)
 local surface=Instance.new("SurfaceGui")
 surface.Face=Enum.NormalId.Back;surface.CanvasSize=Vector2.new(1050,145);surface.LightInfluence=0;surface.MaxDistance=130;surface.Parent=sign
 local title=label(surface,data[1],UDim2.fromScale(.06,.08),UDim2.fromScale(.88,.84),115,white)
 title.Font=Enum.Font.GothamBlack;title.TextXAlignment=Enum.TextXAlignment.Center
 for _,a in ipairs({-1,1}) do
  part("MarqueeEdge",C(0,8.35+a*1.35,-d/2+.33),V(21,.12,.1),accent,neon)
  part("Runway",C(a*(w/2-1),.025,0),V(.14,.04,d-2),primary,neon)
  part("Gate",C(a*4,3.2,d/2-1.32),V(.19,5.7,.18),accent,neon)
  for j=0,2 do
   part("Chevron",C(a*.8,.07,d/2-6-j*1.25)*A(0,-a*.48,0),V(2,.05,.32),j==0 and white or primary,neon)
  end
 end
 if fast then return folder end
 -- Curved festoon across the open skyline with suspended lanterns.
 for i=-10,10 do
  local x=i*w/21
  local y=7.8+2.2*(i/10)^2
  local z=-d/2-1.3
  part("Cable",C(x,y,z)*A(0,0,math.atan(.044*i*21/w)),V(w/21+.12,.07,.08),dark)
  if math.abs(i)>3 then
   part("Lantern",C(x,y-.43,z),V(.65,.93,.65),i%2==0 and primary or white,neon,ball)
  end
 end
 -- Framed triptych. Each panel layers sky, sun, two hills and a foreground.
 for i=-1,1 do
  local frame=C(i*w/3+w/7,3.6,-d/2+.68)
  part("Sky",frame,V(2.52,2.77,.06),primary)
  part("Sun",frame*C(i*.48,.56,.06),V(.86,.86,.08),white,neon,ball)
  for j=-1,1 do
   part("Ridge",frame*C(j*.53,-.54,.14+j*.04)*A(0,0,j*.41),V(1.26,1.1,.07),j==1 and accent or dark)
  end
  part("Horizon",frame*C(0,-1.08,.22),V(2.54,.62,.08),dark)
 end
 -- Architectural motifs change with the destination.
 for _,a in ipairs({-1,1}) do
  local pivot=C(a*w/3,6.92,-d/2+.65)
  if theme==2 or theme==9 then
   for i=-5,5 do
    part("Canopy",pivot*C(i*1.31,-.26,1)*A(.29,0,0),V(1.32,.21,2.72),i%2==0 and primary or white,Enum.Material.Fabric)
    part("Scallop",pivot*C(i*1.31,-.66,2.28),V(1.32,1.04,.26),i%2==0 and primary or white,nil,ball)
   end
  elseif theme==1 or theme==6 then
   for i=-3,3 do
    local f=pivot*C(i*1.9,-4.4,.25)
    part("FlowerBox",f,V(1.92,.55,1),dark,Enum.Material.Wood)
    for j=-1,1 do
     part("Leaf",f*C(j*.4,.55,.06)*A(0,0,-j*.74),V(.48,1.15,.54),Color3.fromRGB(62,161+j*28,111),nil,ball)
    end
    part("Flower",f*C(.14,.98,.33),V(.56,.52,.5),i%2==0 and accent or white,nil,ball)
   end
  elseif theme==10 or theme==8 then
   for i=-2,2 do
    local f=pivot*C(i*2.5,1.3,.2)
    part("Planet",f,V(1.65,1.65,1.65),i%2==0 and primary or accent,nil,ball)
    part("Orbit",f*A(.2,0,1.17),V(.1,2.34,2.34),white,neon,Enum.PartType.Cylinder)
   end
  else
   for i=-6,6 do
    local h=.48+1.72*math.abs(math.sin(i*1.52+theme))
    part("Equalizer",pivot*C(i, h/2+.24,0)*A(0,0,theme==5 and -.45 or 0),V(.61,h,.25),i%3==0 and accent or primary,neon)
   end
  end
 end
 return folder
end

local function animateFloor()
 local stage,key,enemy,handLink,beam,last,previousHp
 local endpoint=Instance.new("Attachment");endpoint.Parent=marker
 RunService.RenderStepped:Connect(function(dt)
  local v=currentView
  if not v then return end
  local id=tostring(v.level)..tostring(lowGraphics)
  if key~=id then
   key=id
   if stage then stage:Destroy() end
   stage=buildStage(v,lowGraphics)
   enemy=nil;previousHp=nil
  end
  local t=os.clock()
  if v.bossHp and (not enemy or not enemy.Parent) then
   local plots=workspace:FindFirstChild("CleaningPlots")
   local own=plots and plots:FindFirstChild("Tower_"..player.UserId)
   local floor=own and own:FindFirstChild("Level_"..v.level)
   enemy=floor and floor:FindFirstChild("GrimeBoss")
  end
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if v.bossHp and enemy and enemy.PrimaryPart and root then
   local pos=v.origin+Vector3.new(0,3.4+.29*math.sin(t*3)+(v.warning and .66 or 0),0)
   local to=Vector3.new(root.Position.X,pos.Y,root.Position.Z)
   if (pos-to).Magnitude>.1 then
    enemy:PivotTo(CFrame.lookAt(pos,to)*CFrame.Angles(v.warning and -.21 or .04*math.sin(t*3),0,.06*math.sin(t*4)))
   end
   if previousHp~=v.bossHp then
    local hit=enemy:FindFirstChild("Impact")
    if not hit then hit=Instance.new("Highlight");hit.Name="Impact";hit.DepthMode=Enum.HighlightDepthMode.Occluded;hit.OutlineTransparency=.24;hit.Parent=enemy end
    hit.OutlineColor=v.warning and Color3.fromRGB(255,91,54) or Color3.fromRGB(65,31,78)
    hit.FillColor=Color3.new(1,1,1);hit.FillTransparency=.71
    TweenService:Create(hit,TweenInfo.new(.16),{FillTransparency=1}):Play()
    previousHp=v.bossHp
   end
  end
  local mop=character and character:FindFirstChild("CleaningMop")
  local head=mop and mop:FindFirstChild("MopHead")
  if head and (not handLink or handLink.Parent~=head) then
   handLink=Instance.new("Attachment");handLink.Parent=head
   beam=Instance.new("Beam");beam.FaceCamera=true;beam.Attachment0=handLink;beam.Attachment1=endpoint
   beam.Width0=.26;beam.Width1=.1;beam.Segments=8;beam.LightEmission=.65;beam.Parent=head
   last=nil
  end
  if beam and beam.Parent then
   beam.Enabled=v.targetPosition~=nil and not overview and (v.auto or v.firing)
   if beam.Enabled then
    if last~=v.equipped then
     last=v.equipped
     local c=Economy.weapon(last).color
     beam.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8)))
    end
    handLink.Position=Vector3.new(.68*math.sin(t*12),.28,0)
    beam.CurveSize0=1.2*math.sin(t*12);beam.CurveSize1=-beam.CurveSize0
    beam.Width0=.28+.1*math.sin(t*21)
   end
  end
 end)
end
animateFloor()
-- A trophy companion changes color with the current weapon.
local function companion()
 local pet,eyes,rotor,orb,last
 local tickTime=0
 RunService.Heartbeat:Connect(function(dt)
  tickTime=tickTime+dt
  if tickTime<(lowGraphics and .067 or .033) then return end
  local elapsed=tickTime;tickTime=0
  local v=currentView
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not v or v.bossWins<1 or not root or overview then
   if pet then pet:Destroy();pet=nil end
   return
  end
  local t=os.clock()
  local aim=root.CFrame*CFrame.new(-2.7,1.6+.4*math.sin(t*3),2.6)
  if not pet then
   pet=Instance.new("Model");pet.Name="Bubble Buddy";pet.Parent=localFX
   local function piece(offset,size,color,material)
    local p=Instance.new("Part");p.Shape=Enum.PartType.Ball;p.Size=size;p.Color=color
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
    p.Material=material or Enum.Material.SmoothPlastic;p.CFrame=aim*CFrame.new(offset);p.Parent=pet
    return p
   end
   local V=Vector3.new
   local white=Color3.new(1,1,1)
   orb=piece(V.zero,V(1.85,1.62,1.65),white)
   pet.PrimaryPart=orb
   piece(V(0,0,-.58),V(1.58,1.08,.69),Color3.fromRGB(24,38,66))
   eyes={}
   for _,a in ipairs({-1,1}) do
    table.insert(eyes,piece(V(a*.29,.03,-.93),V(.16,.4,.1),white,Enum.Material.Neon))
    piece(V(a*.88,.12,0),V(.36,.76,.7),white)
   end
   rotor=piece(V(0,1.03,0),V(2.3,.12,.36),gold,Enum.Material.Neon)
   piece(V(0,.88,0),V(.18,.44,.18),white)
   last=nil
  end
  if last~=v.equipped then
   last=v.equipped
   local c=Economy.weapon(last).color
   orb.Color=Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8))
  end
  local delta=(aim.Position-orb.Position).Magnitude
  pet:PivotTo(orb.CFrame:Lerp(aim,delta>25 and 1 or 1-math.exp(-elapsed*6)))
  rotor.CFrame=orb.CFrame*CFrame.new(0,1.03,0)*CFrame.Angles(0,t*15,0)
  for _,eye in ipairs(eyes) do eye.Size=Vector3.new(.16,t%3.5<.13 and .07 or .4,.1) end
 end)
end
companion()
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil;local lastPct=-1;local lastFloor=0
local armory=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.93,0,.88,0));armory.AnchorPoint=Vector2.new(.5,.5);armory.Visible=false;armory.ZIndex=12
local armoryLimit=Instance.new("UISizeConstraint");armoryLimit.MaxSize=Vector2.new(490,610);armoryLimit.Parent=armory
label(armory,"EQUIPMENT WORKSHOP",UDim2.fromOffset(12,8),UDim2.new(1,-65,0,30),22)
button(armory,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,32),paper,function() armory.Visible=false end)
local tokenText=label(armory,"0 salvage",UDim2.fromOffset(12,43),UDim2.new(1,-24,0,23),16)
local rollBtn=button(armory,"RECYCLE 3 SALVAGE",UDim2.fromOffset(12,73),UDim2.new(1,-24,0,38),green,function() action:FireServer("roll") end)
local odds=label(armory,"Foam 50% | Vortex 30% | Plasma 15% | Solar 4% | Nova 1%",UDim2.fromOffset(12,116),UDim2.new(1,-24,0,30),12,mutedText);odds.TextWrapped=true
local resultText=label(armory,"Earn salvage by finishing floors and bosses.",UDim2.fromOffset(12,149),UDim2.new(1,-24,0,23),13,mutedText)
local weaponList=Instance.new("ScrollingFrame");weaponList.BackgroundTransparency=1;weaponList.BorderSizePixel=0;weaponList.Position=UDim2.fromOffset(10,180);weaponList.Size=UDim2.new(1,-20,1,-190);weaponList.CanvasSize=UDim2.new();weaponList.AutomaticCanvasSize=Enum.AutomaticSize.Y;weaponList.ScrollBarThickness=4;weaponList.Parent=armory
local wlLayout=Instance.new("UIListLayout");wlLayout.Padding=UDim.new(0,7);wlLayout.Parent=weaponList
local weaponRows={};local craftCosts={foam=5,vortex=8,plasma=14,solar=22,nova=35}
for _,w in ipairs(Economy.Weapons) do
 local f=panel(weaponList,UDim2.new(),UDim2.new(1,-6,0,68))
 local swatch=Instance.new("Frame");swatch.BackgroundColor3=Color3.fromRGB(bit32.extract(w.color,16,8),bit32.extract(w.color,8,8),bit32.extract(w.color,0,8));swatch.Size=UDim2.fromOffset(8,52);swatch.Position=UDim2.fromOffset(7,8);swatch.Parent=f;round(swatch,4)
 label(f,w.name,UDim2.fromOffset(23,4),UDim2.new(1,-210,0,24),16)
 local details=label(f,w.rarity.." | x"..w.power,UDim2.fromOffset(23,30),UDim2.new(1,-210,0,31),12,mutedText);details.TextWrapped=true
 local id=w.id;local equip=button(f,"EQUIP",UDim2.new(1,-182,0,16),UDim2.fromOffset(79,36),green,function() action:FireServer("equip",id) end)
 local craft=nil;if craftCosts[id] then craft=button(f,"CRAFT "..craftCosts[id],UDim2.new(1,-95,0,16),UDim2.fromOffset(87,36),blue,function() action:FireServer("craft",id) end) end
 weaponRows[id]={details=details,equip=equip,craft=craft}
end
local store=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.88,0,0,260));store.AnchorPoint=Vector2.new(.5,.5);store.Visible=false;store.ZIndex=13
local storeLimit=Instance.new("UISizeConstraint");storeLimit.MaxSize=Vector2.new(400,260);storeLimit.Parent=store
label(store,"COSMETIC SHOP",UDim2.fromOffset(12,10),UDim2.new(1,-65,0,30),22)
button(store,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,32),paper,function() store.Visible=false end)
label(store,"Permanent cosmetics. No random paid items.",UDim2.fromOffset(12,46),UDim2.new(1,-24,0,27),13,mutedText)
local passRows={}
for i,p in ipairs({{key="gold",name="Golden equipment"},{key="trail",name="Rainbow trail"}}) do
 local f=panel(store,UDim2.fromOffset(12,78+(i-1)*76),UDim2.new(1,-24,0,64))
 label(f,p.name,UDim2.fromOffset(9,5),UDim2.new(1,-130,0,25),16)
 label(f,"One-time unlock",UDim2.fromOffset(9,31),UDim2.new(1,-130,0,20),12,mutedText)
 local key=p.key;passRows[key]=button(f,"UNAVAILABLE",UDim2.new(1,-118,0,13),UDim2.fromOffset(110,37),gold,function() action:FireServer("pass",key) end)
end
local armoryBtn=button(gui,"EQUIPMENT [R]",UDim2.fromOffset(12,307),UDim2.fromOffset(154,34),blue,function() store.Visible=false;armory.Visible=not armory.Visible;shop.Visible=false end)
local storeBtn=button(gui,"ROBUX SHOP",UDim2.fromOffset(12,349),UDim2.fromOffset(154,34),gold,function() armory.Visible=false;store.Visible=not store.Visible;shop.Visible=false end)
storeBtn.Visible=false
local draft=panel(gui,UDim2.new(.5,0,1,-104),UDim2.fromOffset(304,68))
draft.AnchorPoint=Vector2.new(.5,1)
local caption=label(draft,"PICK ONE BOOST FOR THIS FLOOR",UDim2.fromOffset(6,3),UDim2.new(1,-12,0,19),12)
caption.TextXAlignment=Enum.TextXAlignment.Center
local picks={}
for j=1,2 do
 local i=j
 picks[i]=button(draft,"",UDim2.fromOffset(7+(i-1)*148,24),UDim2.fromOffset(142,37),i==1 and green or gold,function()
  if current then
   local a,b=Economy.offer(current.level)
   action:FireServer("perk",i==1 and a or b)
  end
 end)
end
local bossPanel=panel(gui,UDim2.new(.5,0,0,15),UDim2.new(.45,0,0,73));bossPanel.AnchorPoint=Vector2.new(.5,0);bossPanel.Visible=false
local bossLimit=Instance.new("UISizeConstraint");bossLimit.MaxSize=Vector2.new(380,73);bossLimit.Parent=bossPanel
local bossTitle=label(bossPanel,"BOSS",UDim2.fromOffset(10,5),UDim2.new(1,-20,0,24),19);bossTitle.TextXAlignment=Enum.TextXAlignment.Center
local bossBar=Instance.new("Frame");bossBar.Size=UDim2.new(1,-20,0,15);bossBar.Position=UDim2.fromOffset(10,31);bossBar.BackgroundColor3=Color3.fromRGB(218,224,232);bossBar.ClipsDescendants=true;bossBar.Parent=bossPanel;round(bossBar,7)
local bossFill=Instance.new("Frame");bossFill.BackgroundColor3=Color3.fromRGB(235,115,101);bossFill.Size=UDim2.fromScale(1,1);bossFill.BorderSizePixel=0;bossFill.Parent=bossBar;round(bossFill,7)
local bossHelp=label(bossPanel,"Clean at close range. Dodge the orange circle.",UDim2.fromOffset(10,49),UDim2.new(1,-20,0,20),11,mutedText);bossHelp.TextXAlignment=Enum.TextXAlignment.Center
local hints={blast="BLAST  /  Leave the circle",mark="LOCK ON  /  Move off the mark",lane="BEAM  /  Sidestep",cross="CROSS  /  Run diagonally"}
local function paintFight(v)
 draft.Visible=not v.perk and not v.done and not v.ascending and not v.bossHp and not overview
 local a,b=Economy.offer(v.level)
 picks[1].Text=Economy.perks[a];picks[2].Text=Economy.perks[b]
 local available=false
 for _,pass in ipairs(v.passes or {}) do available=available or pass.available==true end
 storeBtn.Visible=available
 if v.bossHp then
  bossTitle.Text=v.bossName..(v.bossHp<=v.bossMax*.5 and "  /  RAGE" or "")
  bossHelp.Text=hints[v.warning] or (v.stunned and "Recovering..." or v.exposed and "OPEN!  1.8x damage" or "Get close to attack. Dodge to charge Q.")
  bossFill.BackgroundColor3=v.warning and Color3.fromRGB(255,92,48) or v.exposed and green or Color3.fromRGB(234,77,121)
  bossFill.Size=UDim2.fromScale(math.clamp(v.bossHp/v.bossMax,0,1),1)
 end
end
local tip=label(gui,"Walk near a mess to clean it. Q unleashes a charged sweep.",UDim2.new(.5,-185,1,-117),UDim2.fromOffset(370,20),12,ink);tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeColor3=paper;tip.TextStrokeTransparency=.1
local liftOverlay=Instance.new("Frame");liftOverlay.Size=UDim2.fromScale(1,1);liftOverlay.BackgroundColor3=Color3.fromRGB(20,38,54);liftOverlay.BackgroundTransparency=1;liftOverlay.Visible=false;liftOverlay.ZIndex=30;liftOverlay.Parent=gui
local liftLabel=label(liftOverlay,"ASCENDING",UDim2.new(.1,0,.43,0),UDim2.new(.8,0,0,52),32,Color3.new(1,1,1));liftLabel.TextXAlignment=Enum.TextXAlignment.Center;liftLabel.ZIndex=31
update.OnClientEvent:Connect(function(v)
 if v.event then
  if v.event=="equipment" then resultText.TextColor3=Color3.fromRGB(21,124,102);resultText.Text=v.rarity.." | "..v.name.." added to inventory" end
  if v.event=="coin" and v.position then cleaningFX(v.position,false,v.amount);play("coin");return end
  if v.position and (v.event=="coin" or v.event=="gold") then cleaningFX(v.position,v.event=="gold",v.amount) end
  if v.event=="ascend" then setOverview(false);liftOverlay.Visible=true;liftLabel.Text="FLOOR "..money(v.amount);liftOverlay.BackgroundTransparency=.85;TweenService:Create(liftOverlay,TweenInfo.new(.2),{BackgroundTransparency=.4}):Play();task.delay(1.3,function() TweenService:Create(liftOverlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();task.wait(.26);liftOverlay.Visible=false end) end
  play(v.event);toastId+=1;local id=toastId;local messages={perk="BOOST EQUIPPED",dodge="DODGED! +40 CHARGE",equipment=v.name or "NEW EQUIPMENT",bossStart="BOSS CHALLENGE!",bossWarn="DODGE THE RED AREA!",bossHit="KNOCKED BACK!",bossWin="BOSS DEFEATED! +$"..money(v.amount),upgrade="UPGRADE PURCHASED!",complete="FLOOR COMPLETE! +$"..money(v.amount),gold="GOLDEN MESS! +$"..money(v.amount),contract="CONTRACT COMPLETE! +$"..money(v.amount),sweep="POWER SWEEP!",ascend="ASCENDING TO FLOOR "..money(v.amount)};toast.Text=messages[v.event] or ("+$"..money(v.amount));toast.TextColor3=v.event=="gold" and gold or green;toast.TextTransparency=0;task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;currentView=v;startup.Visible=false;if artKey~=tostring(v.level) then artKey=tostring(v.level);task.defer(refreshArt) end;
 bossPanel.Visible=v.bossHp~=nil;paintFight(v)
 if bossPanel.Visible and overview then setOverview(false) end
 local hideSide=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X<700 and workspace.CurrentCamera.ViewportSize.Y>=540 and bossPanel.Visible
 if hideSide and overview then setOverview(false) end
 towerBtn.Visible=not hideSide;qualityBtn.Visible=not hideSide
 upgradesBtn.Visible=not hideSide;auto.Visible=not hideSide
 armoryBtn.Visible=not hideSide
 tokenText.Text=tostring(v.tokens or 0).." salvage | "..tostring(v.bossWins or 0).." bosses defeated";rollBtn.Active=(v.tokens or 0)>=3;rollBtn.BackgroundColor3=rollBtn.Active and green or paper
 for _,weapon in ipairs(Economy.Weapons) do local row=weaponRows[weapon.id];local n=(v.inventory or {})[weapon.id] or 0;row.details.Text=weapon.rarity.." | x"..string.format("%.2f",weapon.power*(1+.12*math.max(0,n-1))).." | Owned: "..n;row.equip.Text=v.equipped==weapon.id and "EQUIPPED" or n>0 and "EQUIP" or "LOCKED";row.equip.Active=n>0 and v.equipped~=weapon.id;row.equip.BackgroundColor3=row.equip.Active and green or paper;if row.craft then row.craft.Active=(v.tokens or 0)>=craftCosts[weapon.id];row.craft.BackgroundColor3=row.craft.Active and blue or paper end end
 for _,pass in ipairs(v.passes or {}) do local b=passRows[pass.key];if b then b.Text=pass.owned and "OWNED" or pass.available and ("R$ "..tostring(pass.price)) or "UNAVAILABLE";b.Active=pass.available and not pass.owned;b.BackgroundColor3=b.Active and gold or paper end end
 tip.Visible=v.perk~=nil and v.level==1 and v.cleaned<6 and not v.done;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes | Best x"..tostring(v.bestCombo or 0);level.Text="FLOOR "..v.level..(v.milestone and " / MILESTONE" or "");title.Text=v.house;altitude.Text=v.modifier..(v.perk and "  /  "..Economy.perks[v.perk] or "")
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;if pct~=lastPct or lastFloor~=v.level then lastPct=pct;lastFloor=v.level;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play() end;progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text=v.bossHp and "Defeat the boss to ascend" or ("Completion: $"..money(v.bonus));local ct=v.contract;contract.Text=ct and (v.contractPaid and "Contract completed" or ("Contract: "..math.min(v.total-v.left,ct.target).."/"..ct.target.."  +$"..money(ct.reward))) or "";sweepBtn.Text=(v.charge or 0)>=100 and "POWER SWEEP [Q]" or ("POWER SWEEP "..math.floor(v.charge or 0).."%");sweepBtn.BackgroundColor3=(v.charge or 0)>=100 and gold or blue;auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 target.Text=v.target and ('CLEANING '..math.floor((1-v.target)*100)..'%') or '';combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done and not v.ascending;heading.Text="FLOOR "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse;rewardText.Text=v.milestone and (v.bossWins==1 and "+4 salvage  /  Bubble Buddy unlocked!" or string.format("+4 salvage  /  Mastery x%.2f",Economy.mastery(v.bossWins))) or ("+1 salvage  /  Boss on floor "..(v.level+5-v.level%5))
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then brand.Text="TYCOON | STUDIO TEST" end
end)
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible elseif input.KeyCode==Enum.KeyCode.E then action:FireServer("clean") elseif input.KeyCode==Enum.KeyCode.Q then action:FireServer("sweep") elseif input.KeyCode==Enum.KeyCode.V then setOverview(not overview) elseif input.KeyCode==Enum.KeyCode.R then store.Visible=false;armory.Visible=not armory.Visible;shop.Visible=false end
end)
task.spawn(function() while not current do action:FireServer("ready");task.wait(1) end end)

local holding=false
clean.MouseButton1Down:Connect(function() holding=true end);clean.MouseButton1Up:Connect(function() holding=false end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then holding=false end end)
task.spawn(function() while true do task.wait(.22);if holding or UserInputService:IsKeyDown(Enum.KeyCode.E) then action:FireServer("clean") end end end)
local function responsive()
 local cam=workspace.CurrentCamera;if not cam then return end;local width,height=cam.ViewportSize.X,cam.ViewportSize.Y;local small=width<540 or height<470
 wallet.Size=UDim2.fromOffset(small and math.min(160,width*.45) or 208,119);job.Size=UDim2.fromOffset(small and math.min(185,width*.49) or 244,151)
 upgradesBtn.Size=UDim2.fromOffset(small and 126 or 154,38);auto.Size=UDim2.fromOffset(small and 126 or 154,35);soundBtn.Size=UDim2.fromOffset(small and 126 or 154,31);returnBtn.Size=UDim2.fromOffset(small and 126 or 154,31)
 tip.Size=UDim2.fromOffset(math.min(370,width-20),20);tip.Position=UDim2.new(.5,-math.min(370,width-20)/2,1,-117)
 towerBtn.Size=UDim2.fromOffset(small and 126 or 154,35);qualityBtn.Size=UDim2.fromOffset(small and 126 or 154,31)
 armoryBtn.Size=UDim2.fromOffset(small and 126 or 154,34);storeBtn.Size=armoryBtn.Size
 local compact=height<540
 local narrow=width<820
 local scale=compact and .72 or 1
 for _,item in ipairs({wallet,job,upgradesBtn,auto,soundBtn,returnBtn,armoryBtn,storeBtn,towerBtn,qualityBtn}) do
  local ui=item:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
  ui.Parent=item;ui.Scale=scale;item:SetAttribute("ButtonScale",scale)
 end
 armoryBtn.Position=UDim2.fromOffset(12,compact and 166 or 231)
 storeBtn.Position=UDim2.fromOffset(12,compact and 224 or 349)
 soundBtn.Position=UDim2.fromOffset(12,compact and 195 or 272)
 returnBtn.Position=UDim2.fromOffset(12,312);returnBtn.Visible=not compact
 upgradesBtn.Position=UDim2.fromOffset(12,compact and 101 or 143)
 auto.Position=UDim2.fromOffset(12,compact and 134 or 189)
 towerBtn.Position=UDim2.new(1,-12,0,compact and 122 or 174)
 qualityBtn.Position=UDim2.new(1,-12,0,compact and 153 or 216)
 perfLabel.Visible=not compact
 bossPanel.Position=UDim2.new(.5,0,0,(width<560 or (not compact and width<700)) and (compact and 116 or 169) or 10)
 bossPanel.Size=UDim2.new(0,math.clamp(width-(width<560 and 24 or compact and 302 or 508),160,370),0,73)
 draft.Position=UDim2.new(.5,0,1,compact and -72 or -103)
 combo.Visible=not small
 if narrow and not compact then
  bossPanel.ZIndex=3
 end
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive) end;responsive()
]])
if workspace.CurrentCamera then workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(55,55,65),Vector3.new(0,0,0)) end
pcall(function() workspace.StreamingEnabled=true;workspace.StreamingMinRadius=128;workspace.StreamingTargetRadius=384 end)
pcall(function() local lighting=game:GetService("Lighting");lighting.LightingStyle=Enum.LightingStyle.Realistic;lighting.PrioritizeLightingQuality=true end)
print("Installed. Press F5. Studio uses temporary saves by default.")
