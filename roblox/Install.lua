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
 local state=table.clone(session.state);state.levels=table.clone(state.levels);if state.remaining then state.remaining=table.clone(state.remaining) end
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
local function props(parent,origin,x,z,kind,c,flip,detail)
 local function b(dx,y,dz,w,h,d,hex,solid,material)
  local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(w,h,d)*SCALE,hex or c,nil,material,solid)
  if detail==false then p.CastShadow=false;p.CanCollide=false;p.CanQuery=false end
  if solid==false and h<.12 then p.CastShadow=false end
  return p
 end
 local function ball(dx,y,dz,r,hex) return part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.one*r*2*SCALE,hex or c,Enum.PartType.Ball,nil,false) end
 local function cylinder(dx,y,dz,r,h,hex,solid) local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(h,r*2,r*2)*SCALE,hex or c,Enum.PartType.Cylinder,nil,solid);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p end
 local function legs(w,d,h) for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do b(a*(w/2-.15),h/2,f*(d/2-.15),.13,h,.13,0x9b806a,false) end end end
 local function screen(dx,y,dz,w,h) b(dx,y,dz,w,h,.13,0x344259,false);b(dx,y,dz+.08,w*.83,h*.76,.04,0x80d4e9,false,Enum.Material.Neon) end
 local function chair(dx,dz) b(dx,.5,dz,.65,.15,.65,c,false);b(dx,.85,dz-.29,.65,.7,.12,c,false);for _,a in ipairs({-.23,.23}) do for _,f in ipairs({-.23,.23}) do b(dx+a,.23,dz+f,.09,.46,.09,0x997a64,false) end end end
 if kind=="sofa" then b(0,.3,0,3.5,.6,1.6);b(0,.97,-.65,3.5,.82,.35);for _,a in ipairs({-1,1}) do b(a*1.55,.75,0,.36,.65,1.6) end;for i=-1,1 do b(i,.65,.08,.92,.18,1.05,0xffeed9,false);b(i,.94,-.4,.65,.45,.18,0xf3d7ad,false) end
 elseif kind=="bed" then b(0,.25,0,3.2,.5,4,0xb18a66);b(0,.72,0,3,.46,3.85,0xfff8ed);b(0,.99,.6,3,.2,2.6,c,false);b(0,1.15,-1.91,3.2,1.1,.2,0x94765e);for _,a in ipairs({-.7,.7}) do b(a,1,-1.25,1.18,.25,.8,0xffffff,false) end
 elseif kind=="table" or kind=="bench" then local bench=kind=="bench";local d=bench and .9 or 1.5;local h=bench and .6 or .85;b(0,h,0,2.7,.16,d,0xc09b73);legs(2.7,d,h-.08);if bench then b(0,.94,-.38,2.7,.6,.14,c) else chair(0,-1.1);chair(0,1.1);cylinder(0,1.1,0,.17,.25,0xf8f1df,false);ball(0,1.28,0,.15,0x86bd8b) end
 elseif kind=="kitchen" or kind=="counter" then local w=kind=="kitchen" and 6.8 or 5;b(0,.5,0,w,1,1.3);b(0,1.04,0,w+.13,.13,1.4,0xf7eedc);for i=0,4 do local dx=(i-2)*w/5;b(dx,.5,.68,w/5-.06,.78,.07,0xd9c5a6,false);b(dx,.74,.73,.26,.055,.06,0x647889,false) end;if kind=="kitchen" then b(-1.7,1.13,0,1.1,.06,.7,0x68899b,false);cylinder(-1.7,1.3,-.3,.06,.35,0xc1d0d5,false);b(1.6,1.12,0,1.25,.06,.8,0x384555,false);for _,a in ipairs({1.3,1.9}) do for _,f in ipairs({-.2,.2}) do cylinder(a,1.17,f,.16,.03,0x8795a2,false) end end else b(-1.25,1.35,0,.8,.5,.6,0x4a5d71,false);b(-1.25,1.35,.32,.65,.26,.03,0x81cfbf,false);for i=0,2 do cylinder(.5+i*.45,1.25,0,.15,.25,0xfff1dc,false) end end
 elseif kind=="tv" or kind=="desk" then b(0,.85,0,2.7,.15,1.3,0xd6bb94);legs(2.7,1.3,.78);screen(-.3,1.48,-.25,kind=="tv" and 1.9 or 1.2,.75);b(-.3,1.03,-.25,.2,.25,.2,0x526778,false);b(-.3,.96,.25,.7,.05,.27,0xf4f2e8,false);if kind=="desk" then chair(0,1) end
 elseif kind=="shelf" then for _,a in ipairs({-1,1}) do b(a*1.05,1.1,0,.16,2.2,.75,c) end;for i=0,3 do b(0,.15+i*.58,0,2.25,.12,.73);for j=0,6 do b(-.8+j*.22,.4+i*.58,0,.17,.42+(j%2)*.09,.3,({0xe7a18c,0x93b5cc,0xe3c477})[j%3+1],false) end end
 elseif kind=="arcade" then b(0,.96,0,1.35,1.92,1.25);screen(0,1.5,.65,1.12,.75);b(0,2.05,0,1.35,.25,1.15,0xffd576,false);b(0,.95,.8,1.2,.13,.5,0x43516a);cylinder(-.3,1.1,.85,.06,.22,0xefd47d,false);ball(-.3,1.22,.85,.09,0xf28c92);for i=0,2 do cylinder(.12+i*.2,1.05,.86,.07,.055,0x80d8f5,false) end
 elseif kind=="airhockey" then b(0,.86,0,3.1,.15,1.7,0xf0f3ff);legs(3,1.6,.78);for _,a in ipairs({-1,1}) do b(a*1.45,.98,0,.14,.2,1.7,c);b(0,.98,a*.8,3.1,.2,.12,c) end;b(0,.96,0,.035,.02,1.4,0xe87c8e,false);cylinder(-.8,1.03,.2,.18,.15,0x75bde9,false);cylinder(.8,1.03,-.2,.18,.15,0xf18791,false)
 elseif kind=="car" then b(0,.48,0,2.8,.75,4.8);b(0,1.16,-.25,2.1,.75,2.5,0x4e7288);b(0,1.61,-.25,2.1,.15,1.85,c);for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do local p=cylinder(a*1.38,.52,f*1.5,.48,.3,0x354152);p.CFrame*=CFrame.Angles(0,0,math.pi/2) end;b(a*.95,.65,2.42,.55,.2,.12,0xffedac,false,Enum.Material.Neon) end
 elseif kind=="tires" then for i=0,2 do cylinder(0,.18+i*.31,0,.65,.29,0x3d4856);cylinder(0,.34+i*.31,0,.35,.03,0x83919b,false) end
 elseif kind=="planter" or kind=="plant" then local large=kind=="planter";b(0,.28,0,large and 2.8 or .7,.55,large and 2.2 or .7,0xbd8d70);for i=0,(large and 5 or 2) do local dx=large and (i%3-1)*.82 or (i-1)*.13;local dz=large and (math.floor(i/3)-.5)*.8 or 0;cylinder(dx,.92,dz,.055,.7,0x75935e,false);ball(dx,1.24,dz,.31,0x68ad76);ball(dx+.13,1.48,dz,.15,({0xf4a2a5,0xf4d071,0xe2b8e8})[i%3+1]) end
 elseif kind=="fountain" then cylinder(0,.2,0,1.35,.3,0x9eafbd);cylinder(0,.4,0,1.13,.07,0x7ed8e4,false,Enum.Material.Glass);cylinder(0,.76,0,.24,.75,0xc5d5df);local water=ball(0,1.35,0,.18,0xb1f3ff);if detail~=false then TweenService:Create(water,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=water.Position+Vector3.new(0,1,0)}):Play() end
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
 for ix=0,1 do for iz=0,1 do part(root,"Floor",origin+Vector3.new((ix-.5)*w*SCALE/2,-.5,(iz-.5)*d*SCALE/2),Vector3.new(w*SCALE/2,1,d*SCALE/2),floorColors[ix*2+iz+1],nil,(h.kind=="home" or h.kind=="cafe" or h.kind=="hotel") and ix==0 and Enum.Material.WoodPlanks or (h.kind=="garage" and Enum.Material.Concrete or Enum.Material.SmoothPlastic)) end end
 for _,a in ipairs({-1,1}) do part(root,"Rim",origin+Vector3.new(a*w*SCALE/2,.65,0),Vector3.new(.7,1.3,d*SCALE),h.color);part(root,"Rim",origin+Vector3.new(0,.65,a*d*SCALE/2),Vector3.new(w*SCALE,1.3,.7),h.color) end
 -- Architectural details use lightweight anchored primitives.
 local trim=0x344f67;local W,D=w*SCALE,d*SCALE
 part(root,"Slab",origin+Vector3.new(0,-1.15,0),Vector3.new(W+2,.7,D+2),trim)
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
 for _,z in ipairs({-D/4,D/4}) do part(root,"AccentRug",origin+Vector3.new(0,.035,z),Vector3.new(11,.05,7),h.accent,nil,Enum.Material.Fabric,false) end
 -- Short open walls preserve the overhead camera and native avatar movement.
 for i=-1,1 do local x=i*w*SCALE/3;part(root,"Wall",origin+Vector3.new(x,3.25,-d*SCALE/2),Vector3.new(w*SCALE/3-.12,6.5,.5),h.color);part(root,"Window",origin+Vector3.new(x,4,-d*SCALE/2+.3),Vector3.new(7,3,.2),0x98d9ef,nil,Enum.Material.Glass,false) end
 for _,x in ipairs({-W/3,0,W/3}) do
  part(root,"WindowFrame",origin+Vector3.new(x,5.7,-D/2+.45),Vector3.new(8,.24,.45),trim,nil,nil,false)
  part(root,"WindowFrame",origin+Vector3.new(x,2.3,-D/2+.45),Vector3.new(8,.24,.45),trim,nil,nil,false)
  part(root,"WindowMullion",origin+Vector3.new(x,4,-D/2+.55),Vector3.new(.2,3.4,.35),0xf0f6f9,nil,nil,false)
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
 -- Archive rooms retain the original deterministic furniture arrangement, without dirt, lights or interactive objects.
 if archive then
  for _,obj in ipairs(root:GetDescendants()) do if obj:IsA("BasePart") then obj.CastShadow=false;obj.CanCollide=false;obj.CanQuery=false end end
  return {root=root,origin=origin,width=W,depth=D}
 end
 -- Architectural lighting, acoustic panels and decorative artwork do not alter the dirt RNG.
 for i=-1,1 do
  local x=i*W/3
  part(root,"WallTrim",origin+Vector3.new(x,6.65,-D/2+.3),Vector3.new(W/3-.3,.26,.55),0xf8e9d0,nil,nil,false)
  part(root,"WallSconce",origin+Vector3.new(x+W/8,4.75,-D/2+.65),Vector3.new(.7,1.6,.45),0xffe7ae,nil,Enum.Material.Neon,false)
 end
 for _,z in ipairs({-D*.19,D*.19}) do
  part(root,"RugBorder",origin+Vector3.new(0,.06,z),Vector3.new(12,.04,.15),0xf5e7cc,nil,nil,false)
 end
 local points={};for i=1,h.count do
  local x,z,found;for _=1,1000 do x=rng:NextNumber(-w/2+1,w/2-1);z=rng:NextNumber(-d/2+1,d/2-1);found=not blocked(x,z,.65);if found then for _,p in ipairs(points) do if (x-p[1])^2+(z-p[2])^2<.72^2 then found=false;break end end end;if found then break end end
  local hp=h.hp*rng:NextNumber(.75,1.25);local kind=rng:NextInteger(1,4)
  local rare=(i%13==0);local stubborn=(i%7==0 and not rare)
  if found then
   table.insert(points,{x,z});local left=remaining and remaining[i];if type(left)~="number" or left<0 then left=hp end;left=math.clamp(left,0,hp)
   local position=origin+Vector3.new(x*SCALE,.15,z*SCALE);local model=Instance.new("Model");model.Name="Mess_"..i;model.Parent=root
   local stain=part(model,"Stain",position,Vector3.new(.10,2.6,2.6),0xa67a53,Enum.PartType.Cylinder,nil,false);stain.CFrame*=CFrame.Angles(0,0,math.pi/2)
   local mesh=part(model,"Trash",position+Vector3.new(0,.55,0),kind==2 and Vector3.new(.8,1.2,.8) or Vector3.new(1.25,.85,1.1),({0x947657,0x75abe8,0xffe6ba,0x48596a})[kind],(kind==1 or kind==4) and Enum.PartType.Ball or nil,nil,false)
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
   model:SetAttribute("Gold",rare)
   if left<=0 then model:Destroy() end
   dirt[i]={hp=left,max=hp,position=position,model=left>0 and model or nil,mesh=mesh,rare=rare,stubborn=stubborn,baseSize=mesh.Size,lastVisual=left/hp}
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
 local board=Instance.new("SurfaceGui");board.Face=Enum.NormalId.Front;board.CanvasSize=Vector2.new(420,120);board.Parent=sign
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
  for _,b in ipairs({-1,1}) do box("Column",a*w/2,10,b*d/2,1.1,20,1.1,0x5d7488,Enum.Material.Metal) end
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
 structural("TowerPodium",Vector3.new(base.X,-4,base.Z),Vector3.new(83,8,67),0x8195a5)
 local h=Economy.house(level);local dz=h.depth*1.5+5
 structural("LiftShaft",Vector3.new(base.X,y-35,base.Z+dz),Vector3.new(8,85,5),0x344c65)
 structural("LiftBeacon",Vector3.new(base.X,y+7,base.Z+dz),Vector3.new(7,.4,5),0x7bd8bf)
end
function Tower.skyline(parent)
 if parent:FindFirstChild("Skyline") then return end
 local model=Instance.new("Folder");model.Name="Skyline";model.Parent=parent
 local rng=Random.new(883)
 local function box(name,pos,size,hex,mat)
  local o=p(model,name,pos,size,hex,nil,mat,false);o.CastShadow=false;return o
 end
 box("CityGround",Vector3.new(0,-10,0),Vector3.new(1800,1,1800),0xadc4b2,Enum.Material.Grass)
 for i=-4,4 do
  box("Road",Vector3.new(i*150,-9.3,0),Vector3.new(19,.2,1400),0x6b7d8a)
  box("Road",Vector3.new(0,-9.3,i*150),Vector3.new(1400,.2,19),0x6b7d8a)
 end
 for i=1,42 do
  local angle=i*math.pi*2/42;local dist=265+rng:NextNumber(0,135);local height=rng:NextNumber(30,145);local x=math.cos(angle)*dist;local z=math.sin(angle)*dist;local w=rng:NextNumber(16,31);local d=rng:NextNumber(16,28)
  box("Building",Vector3.new(x,height/2-9,z),Vector3.new(w,height,d),({0xb0c5d2,0xd1dce0,0x8ea5b8,0xadc0b6})[i%4+1],Enum.Material.Concrete)
  box("Roof",Vector3.new(x,height-8.6,z),Vector3.new(w+1,.8,d+1),0xe4e8e7)
  for _,a in ipairs({-1,1}) do box("WindowBand",Vector3.new(x+a*(w/2+.08),height*.48-9,z),Vector3.new(.14,height*.76,d*.72),0x718fa6);box("WindowBand",Vector3.new(x,height*.48-9,z+a*(d/2+.08)),Vector3.new(w*.72,height*.76,.14),0x718fa6) end
  if i%3==0 then box("Penthouse",Vector3.new(x,height-5,z),Vector3.new(w*.48,6,d*.48),0xdbe4e6) end
 end
end
return Tower
]])
add(server,"Script","Main",[[local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local TweenService=game:GetService("TweenService")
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
Lighting.ClockTime=14.4;Lighting.Brightness=2.4;Lighting.GlobalShadows=true;Lighting.Ambient=Color3.fromRGB(135,145,163);Lighting.OutdoorAmbient=Color3.fromRGB(169,181,198);Lighting.EnvironmentDiffuseScale=.35;Lighting.EnvironmentSpecularScale=.25;Lighting.ShadowSoftness=.35
local atmosphere=Instance.new("Atmosphere");atmosphere.Density=.13;atmosphere.Haze=.65;atmosphere.Color=Color3.fromRGB(211,230,255);atmosphere.Parent=Lighting
local correction=Instance.new("ColorCorrectionEffect");correction.Saturation=.05;correction.Contrast=.025;correction.Parent=Lighting
local bloom=Instance.new("BloomEffect");bloom.Intensity=.08;bloom.Size=12;bloom.Threshold=1.8;bloom.Parent=Lighting
local function now() return Data.now() end
local function allocate()
 local i=1;while slots[i] do i+=1 end;slots[i]=true;return i
end
local function notify(p,kind,amount,position) update:FireClient(p,{event=kind,amount=amount,position=position}) end
local ascend
local function send(p,v)
 if not v.world then return end
 local s=v.state;local h=v.house;local upgrades={}
 if not v.upgrades or v.upgradeDirty then
  for _,u in ipairs(Economy.Upgrades) do table.insert(upgrades,{key=u.key,name=u.name,desc=u.desc,level=s.levels[u.key],price=Economy.cost(u,s.levels[u.key])}) end
  v.upgrades=upgrades;v.upgradeDirty=false
 end
 if v.floorStat then v.floorStat.Value=s.level;v.cashStat.Value=math.floor(s.cash) end
 update:FireClient(p,{cash=s.cash,level=s.level,house=h.name,jobs=s.jobs,cleaned=s.cleaned,left=v.left,total=v.total,done=s.completed==true,rate=Economy.rate(s),auto=v.auto,combo=v.combo,upgrades=v.upgrades,origin=v.world.origin,width=v.world.width,depth=v.world.depth,targetPosition=v.targetPosition,nextHouse=Economy.house(s.level+1).name,bonus=math.ceil(h.bonus*v.stats.pay*(Economy.milestone(s.level) and 2 or 1)),target=v.target,studio=v.studio,offline=v.offline,charge=s.charge,bestCombo=s.bestCombo,contract=v.contract,contractPaid=s.contractPaid, milestone=Economy.milestone(s.level),ascending=v.ascending==true,altitude=(s.level-1)*Economy.FloorHeight})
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
local function teleport(p,v)
 local character=p.Character;if not character or not v.world then return end
 local hum=character:FindFirstChildOfClass("Humanoid");if hum then hum.WalkSpeed=v.stats.speed end
 equipMop(character);local mop=character:FindFirstChild("CleaningMop");if mop then local head=mop:FindFirstChild("MopHead");if head then head.Color=Color3.fromHSV((.49+v.state.levels.power*.037)%1,.7,.96) end end;character:PivotTo(CFrame.new(v.world.spawn));local root=character:FindFirstChild("HumanoidRootPart");if root then root.AssemblyLinearVelocity=Vector3.zero end
end
local function build(p,v,ride)
 local previous=v.world
 local s=v.state;v.house=Economy.house(s.level);v.stats=Economy.stats(s.levels)
 local base=Vector3.new(((v.slot-1)%8)*170,0,math.floor((v.slot-1)/8)*170)
 if not v.tower then v.tower=Instance.new("Folder");v.tower.Name="Tower_"..p.UserId;v.tower.Parent=plots end
 local origin=base+Vector3.new(0,Economy.floorY(s.level),0)
 v.world=World.build(v.tower,origin,v.house,s.remaining)
 Tower.build(v.tower,base,s.level)
 if previous then previous.root:Destroy() end
 v.left=0;v.total=0;v.combo=0;v.lastClean=0;v.target=nil;v.robot=nil;v.marked=nil
 s.remaining={}
 for i,d in ipairs(v.world.dirt) do s.remaining[i]=d.hp;if d.max>0 and d.position~=origin then v.total+=1 end;if d.hp>0 then v.left+=1 end end
 if v.stats.bot>0 then v.robot=World.robot(v.world.root,v.world.spawn-Vector3.new(0,4.5,0)) end
 v.contract=Economy.contract(s.level,v.total)
 if v.total-v.left>=v.contract.target then s.contractPaid=true end
 if v.left==0 and not s.completed then s.completed=true;s.jobs+=1;s.cash+=math.ceil(v.house.bonus*v.stats.pay) end
 v.world.prompt.Enabled=s.completed==true;v.world.prompt.Triggered:Connect(function(who) if who==p then ascend(p,v) end end)
 if not ride then teleport(p,v) end;send(p,v)
end
local function nearest(v,pos,range)
 local best,index;local min=range*range
 for i,d in ipairs(v.world.dirt) do if d.hp>0 then local delta=d.position-pos;local ds=delta.X*delta.X+delta.Z*delta.Z;if ds<min then min=ds;best=d;index=i end end end
 return best,index
end
local function clean(p,v,d,index,amount,t)
 if not d or d.hp<=0 or v.state.completed then return end
 d.hp=math.max(0,d.hp-amount*(d.stubborn and .65 or 1));v.state.remaining[index]=d.hp
 if d.hp>0 then World.progress(d);return end
 World.clean(d);v.left-=1;v.combo=t-v.lastClean<3.2 and v.combo+1 or 1;v.lastClean=t
 local s=v.state;local gain=math.ceil(v.house.pay*v.stats.pay*(1+math.min(1,(v.combo-1)*.04))*(d.rare and 4 or d.stubborn and 1.5 or 1));s.cash+=gain;s.cleaned+=1;s.charge=math.min(100,s.charge+(d.rare and 25 or 14));s.bestCombo=math.max(s.bestCombo,v.combo);notify(p,d.rare and "gold" or "coin",gain,d.position)
 if not s.contractPaid and v.total-v.left>=v.contract.target then s.contractPaid=true;s.cash+=v.contract.reward;notify(p,"contract",v.contract.reward) end
 if v.left==0 then Economy.accrue(s,now());s.completed=true;s.jobs+=1;local bonus=math.ceil(v.house.bonus*v.stats.pay*(Economy.milestone(s.level) and 2 or 1));s.cash+=bonus;v.world.prompt.Enabled=true;notify(p,"complete",bonus);task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end) end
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
  elseif not s.completed then
   local d,i=nearest(v,root.Position,v.stats.range);if d then v.target=d.hp/d.max;v.targetPosition=d.position;if v.auto or t<v.manualUntil then clean(p,v,d,i,v.stats.power*dt,t) end end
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
 v.ascending=true;local s=v.state;local oldLevel=s.level;local oldRemaining=s.remaining;local oldContract=s.contractPaid
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if root then root.Anchored=true end
 notify(p,"ascend",oldLevel+1)
 s.level+=1;s.remaining=nil;s.completed=false;s.contractPaid=false
 local ok,err=pcall(build,p,v,true)
 if not ok then
  warn("Floor transition failed",err);s.level=oldLevel;s.remaining=oldRemaining;s.completed=true;s.contractPaid=oldContract;v.failed=true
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
 local leaderboard=Instance.new("Folder");leaderboard.Name="leaderstats";leaderboard.Parent=p
 v.floorStat=Instance.new("IntValue");v.floorStat.Name="Floor";v.floorStat.Value=v.state.level;v.floorStat.Parent=leaderboard
 v.cashStat=Instance.new("NumberValue");v.cashStat.Name="Cash";v.cashStat.Value=math.floor(v.state.cash);v.cashStat.Parent=leaderboard
 v.slot=allocate();v.auto=true;v.manualUntil=0;v.lastAction=0;v.lastSave=now();sessions[p]=v
 p.CharacterAdded:Connect(function(char) char:WaitForChild("HumanoidRootPart",10);task.defer(function() if sessions[p]==v then teleport(p,v) end end) end)
 local ok,err=pcall(build,p,v)
 if not ok then status.Value="Room generation error: "..tostring(err);warn(status.Value);v.failed=true;return end
 status.Value="Ready"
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
 if kind=="auto" then v.auto=not v.auto
 elseif kind=="clean" then v.manualUntil=t+.45
 elseif kind=="buy" and type(key)=="string" then
  if Economy.purchase(v.state,key,now()) then v.stats=Economy.stats(v.state.levels);v.upgradeDirty=true;local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if hum then hum.WalkSpeed=v.stats.speed end;local mop=p.Character and p.Character:FindFirstChild("CleaningMop");local head=mop and mop:FindFirstChild("MopHead");if head then head.Color=Color3.fromHSV((.49+v.state.levels.power*.037)%1,.7,.96) end;notify(p,"upgrade",0) end
 elseif kind=="next" and v.state.completed then ascend(p,v);return
 elseif kind=="sweep" and v.state.charge>=100 and not v.state.completed then
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if not root or not hum or hum.Health<=0 then return end
  local delta=root.Position-v.world.origin;if math.abs(delta.X)>v.world.width/2 or math.abs(delta.Z)>v.world.depth/2 or delta.Y<0 or delta.Y>15 then return end
  local found=false;for _,d in ipairs(v.world.dirt) do if d.hp>0 and (Vector3.new(d.position.X-root.Position.X,0,d.position.Z-root.Position.Z)).Magnitude<=v.stats.sweepRadius then found=true;break end end
  if not found then return end
  v.state.charge=0;World.sweep(v.world.root,Vector3.new(root.Position.X,v.world.origin.Y,root.Position.Z),v.stats.sweepRadius);notify(p,"sweep",0)
  for i,d in ipairs(v.world.dirt) do if d.hp>0 and (Vector3.new(d.position.X-root.Position.X,0,d.position.Z-root.Position.Z)).Magnitude<=v.stats.sweepRadius then clean(p,v,d,i,v.stats.sweep,t) end end
 elseif kind=="return" then teleport(p,v)
 else return end
 send(p,v)
end)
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
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("CleanRemotes",10)
if not remotes then
 local g=Instance.new("ScreenGui");g.Name="CleanStartupError";g.Parent=player:WaitForChild("PlayerGui");local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,100);t.Position=UDim2.new(.05,0,.4,0);t.TextWrapped=true;t.TextScaled=true;t.Text="Server did not start. Open the Studio Output or press F9 for diagnostics.";t.Parent=g;return
end
local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local gui=Instance.new("ScreenGui");gui.Name="CleanHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild("PlayerGui")
player.CameraMaxZoomDistance=130
local overview=false;local currentView;local controls;task.spawn(function() local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end);if ok then controls=result;if overview then controls:Disable() end end end);local lowGraphics=false;local viewAngle=.85;local lastFrame=0;local frames=0;local lastFps=os.clock()
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ink=Color3.fromRGB(32,47,64);local paper=Color3.fromRGB(250,252,255);local green=Color3.fromRGB(111,230,171);local gold=Color3.fromRGB(255,215,109);local blue=Color3.fromRGB(164,209,250);local mutedText=Color3.fromRGB(94,114,133)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function stroke(o) local s=Instance.new("UIStroke");s.Color=Color3.fromRGB(121,150,172);s.Thickness=1.5;s.Transparency=.2;s.Parent=o end
local function panel(parent,pos,size)
 local f=Instance.new("Frame");f.Position=pos;f.Size=size;f.BackgroundColor3=paper;f.BorderSizePixel=0;round(f);stroke(f);f.Parent=parent;return f
end
local function label(parent,text,pos,size,fontSize,c)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=pos;l.Size=size;l.Text=text;l.Font=Enum.Font.GothamMedium;l.TextColor3=c or ink;l.TextScaled=true;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.None;l.Parent=parent;local lim=Instance.new("UITextSizeConstraint");lim.MinTextSize=8;lim.MaxTextSize=fontSize;lim.Parent=l;return l
end
local function button(parent,text,pos,size,c,fn)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.BackgroundColor3=c or green;b.TextColor3=ink;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextScaled=true;b.TextSize=14;b.AutoButtonColor=true;round(b,9);stroke(b);b.Parent=parent;local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=9;limit.MaxTextSize=15;limit.Parent=b;local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,6);pad.PaddingRight=UDim.new(0,6);pad.Parent=b;if fn then b.Activated:Connect(fn) end;return b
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
local qualityBtn=button(gui,"GRAPHICS: HIGH",UDim2.new(1,-12,0,216),UDim2.fromOffset(154,31),paper);qualityBtn.AnchorPoint=Vector2.new(1,0)
local perfLabel=label(gui,"",UDim2.new(1,-166,0,251),UDim2.fromOffset(154,20),11,ink);perfLabel.TextXAlignment=Enum.TextXAlignment.Right;perfLabel.TextStrokeColor3=paper;perfLabel.TextStrokeTransparency=.2
local function setOverview(value)
 overview=value;local cam=workspace.CurrentCamera;if not cam then return end
 towerBtn.Text=overview and "PLAY VIEW [V]" or "TOWER VIEW [V]"
 if overview then if controls then controls:Disable() end;cam.CameraType=Enum.CameraType.Scriptable
 else if controls then controls:Enable() end;cam.CameraType=Enum.CameraType.Custom;local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if hum then cam.CameraSubject=hum end end
end
towerBtn.Activated:Connect(function() setOverview(not overview) end)
qualityBtn.Activated:Connect(function()
 lowGraphics=not lowGraphics;qualityBtn.Text=lowGraphics and "GRAPHICS: FAST" or "GRAPHICS: HIGH"
 Lighting.GlobalShadows=not lowGraphics
 for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("BloomEffect") then fx.Enabled=not lowGraphics end end
end)
local localFX=Instance.new("Folder");localFX.Name="LocalCleaningEffects";localFX.Parent=workspace
local marker=Instance.new("Part");marker.Name="CleaningTarget";marker.Shape=Enum.PartType.Cylinder;marker.Size=Vector3.new(.08,3.3,3.3);marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false;marker.CastShadow=false;marker.Material=Enum.Material.Neon;marker.Color=Color3.fromRGB(107,236,187);marker.Transparency=1;marker.Parent=localFX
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
 frames+=1;local now=os.clock();if now-lastFps>=1 then perfLabel.Text=math.floor(frames/(now-lastFps)+.5).." FPS";frames=0;lastFps=now end
 local v=currentView;local cam=workspace.CurrentCamera
 if v and v.targetPosition and not overview then marker.CFrame=CFrame.new(v.targetPosition+Vector3.new(0,.06,0))*CFrame.Angles(0,0,math.pi/2);marker.Transparency=.78+.08*math.sin(now*6) else marker.Transparency=1 end
 if overview and cam and v and v.origin then
  if UserInputService:IsKeyDown(Enum.KeyCode.Left) or UserInputService:IsKeyDown(Enum.KeyCode.A) then viewAngle-=dt*.8 end
  if UserInputService:IsKeyDown(Enum.KeyCode.Right) or UserInputService:IsKeyDown(Enum.KeyCode.D) then viewAngle+=dt*.8 end
  local floors=math.min(4,(v.level-1)%256);local center=v.origin-Vector3.new(0,floors*11,0);local distance=math.max(v.width or 72,v.depth or 54)*1.25+floors*13
  local target=CFrame.lookAt(center+Vector3.new(math.sin(viewAngle)*distance,22+floors*5,math.cos(viewAngle)*distance),center)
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
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,231),UDim2.fromOffset(154,31),paper,function() muted=not muted end)
soundBtn.Activated:Connect(function() soundBtn.Text=muted and "SOUND: OFF" or "SOUND: ON" end)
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
local function play(kind)
 if muted then return end
 local s=Instance.new("Sound");s.SoundId="rbxasset://sounds/electronicpingshort.wav";s.Volume=kind=="coin" and .25 or .45;s.PlaybackSpeed=kind=="upgrade" and .85 or kind=="complete" and 1.4 or kind=="gold" and 1.65 or kind=="contract" and 1.25 or 1.1;s.Parent=SoundService;s:Play();game:GetService("Debris"):AddItem(s,3)
end
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil;local lastPct=-1;local lastFloor=0
local tip=label(gui,"Walk near a mess to clean it. Q unleashes a charged sweep.",UDim2.new(.5,-185,1,-117),UDim2.fromOffset(370,20),12,ink);tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeColor3=paper;tip.TextStrokeTransparency=.1
local liftOverlay=Instance.new("Frame");liftOverlay.Size=UDim2.fromScale(1,1);liftOverlay.BackgroundColor3=Color3.fromRGB(20,38,54);liftOverlay.BackgroundTransparency=1;liftOverlay.Visible=false;liftOverlay.ZIndex=30;liftOverlay.Parent=gui
local liftLabel=label(liftOverlay,"ASCENDING",UDim2.new(.1,0,.43,0),UDim2.new(.8,0,0,52),32,Color3.new(1,1,1));liftLabel.TextXAlignment=Enum.TextXAlignment.Center;liftLabel.ZIndex=31
update.OnClientEvent:Connect(function(v)
 if v.event then
  if v.position and (v.event=="coin" or v.event=="gold") then cleaningFX(v.position,v.event=="gold",v.amount) end
  if v.event=="ascend" then setOverview(false);liftOverlay.Visible=true;liftLabel.Text="FLOOR "..money(v.amount);liftOverlay.BackgroundTransparency=.85;TweenService:Create(liftOverlay,TweenInfo.new(.2),{BackgroundTransparency=.4}):Play();task.delay(1.3,function() TweenService:Create(liftOverlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();task.wait(.26);liftOverlay.Visible=false end) end
  play(v.event);toastId+=1;local id=toastId;local messages={upgrade="UPGRADE PURCHASED!",complete="FLOOR COMPLETE! +$"..money(v.amount),gold="GOLDEN MESS! +$"..money(v.amount),contract="CONTRACT COMPLETE! +$"..money(v.amount),sweep="POWER SWEEP!",ascend="ASCENDING TO FLOOR "..money(v.amount)};toast.Text=messages[v.event] or ("+$"..money(v.amount));toast.TextColor3=v.event=="gold" and gold or green;toast.TextTransparency=0;task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;currentView=v;startup.Visible=false;tip.Visible=v.level==1 and v.cleaned<6 and not v.done;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes | Best x"..tostring(v.bestCombo or 0);level.Text="FLOOR "..v.level..(v.milestone and " / MILESTONE" or "");title.Text=v.house;altitude.Text="Altitude: "..money(v.altitude or 0).." studs"
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;if pct~=lastPct or lastFloor~=v.level then lastPct=pct;lastFloor=v.level;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play() end;progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text="Completion: $"..money(v.bonus);local ct=v.contract;contract.Text=ct and (v.contractPaid and "Contract completed" or ("Contract: "..math.min(v.total-v.left,ct.target).."/"..ct.target.."  +$"..money(ct.reward))) or "";sweepBtn.Text=(v.charge or 0)>=100 and "POWER SWEEP [Q]" or ("POWER SWEEP "..math.floor(v.charge or 0).."%");sweepBtn.BackgroundColor3=(v.charge or 0)>=100 and gold or blue;auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 target.Text=v.target and ('CLEANING '..math.floor((1-v.target)*100)..'%') or '';combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done and not v.ascending;heading.Text="FLOOR "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse;rewardText.Text=v.milestone and "Milestone bonus: 2x reward!" or "Your company keeps earning offline."
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then brand.Text="TYCOON | STUDIO TEST" end
end)
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible elseif input.KeyCode==Enum.KeyCode.E then action:FireServer("clean") elseif input.KeyCode==Enum.KeyCode.Q then action:FireServer("sweep") elseif input.KeyCode==Enum.KeyCode.V then setOverview(not overview) end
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
 if small and height<420 then soundBtn.Visible=false;returnBtn.Visible=false;perfLabel.Visible=false else soundBtn.Visible=true;returnBtn.Visible=true;perfLabel.Visible=true end
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive) end;responsive()
]])
if workspace.CurrentCamera then workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(55,55,65),Vector3.new(0,0,0)) end
pcall(function() workspace.StreamingEnabled=true;workspace.StreamingMinRadius=128;workspace.StreamingTargetRadius=384 end)
print("Installed. Press F5. Studio uses temporary saves by default.")
