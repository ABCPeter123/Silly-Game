local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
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
 return {module(ReplicatedStorage:FindFirstChild("CleanShared"),"Economy"),module(script.Parent,"Data"),module(script.Parent,"World")}
end)
if not ok then status.Value="Startup error: "..tostring(modules);warn(status.Value);return end
local Economy,Data,World=table.unpack(modules)
local plots=Instance.new("Folder");plots.Name="CleaningPlots";plots.Parent=Workspace
local sessions,slots={},{}
-- The edit-time demo is removed only after the scripts have initialized.
local preview=Workspace:FindFirstChild("StudioPreview");if preview then preview:Destroy() end
status.Value="Loading your room..."
Lighting.ClockTime=14;Lighting.Brightness=2.5;Lighting.GlobalShadows=true;Lighting.Ambient=Color3.fromRGB(115,125,145);Lighting.OutdoorAmbient=Color3.fromRGB(150,161,179)
local atmosphere=Instance.new("Atmosphere");atmosphere.Density=.18;atmosphere.Haze=.8;atmosphere.Color=Color3.fromRGB(211,230,255);atmosphere.Parent=Lighting
local correction=Instance.new("ColorCorrectionEffect");correction.Saturation=.09;correction.Contrast=.04;correction.Parent=Lighting
local bloom=Instance.new("BloomEffect");bloom.Intensity=.15;bloom.Size=18;bloom.Threshold=1.4;bloom.Parent=Lighting
local function now() return Data.now() end
local function allocate()
 local i=1;while slots[i] do i+=1 end;slots[i]=true;return i
end
local function notify(p,kind,amount) update:FireClient(p,{event=kind,amount=amount}) end
local function send(p,v)
 if not v.world then return end
 local s=v.state;local h=v.house;local upgrades={}
 for _,u in ipairs(Economy.Upgrades) do table.insert(upgrades,{key=u.key,name=u.name,desc=u.desc,level=s.levels[u.key],price=Economy.cost(u,s.levels[u.key])}) end
 update:FireClient(p,{cash=s.cash,level=s.level,house=h.name,jobs=s.jobs,cleaned=s.cleaned,left=v.left,total=v.total,done=s.completed==true,rate=Economy.rate(s),auto=v.auto,combo=v.combo,upgrades=upgrades,nextHouse=Economy.house(s.level+1).name,bonus=math.ceil(h.bonus*v.stats.pay),target=v.target,studio=v.studio,offline=v.offline})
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
 equipMop(character);character:PivotTo(CFrame.new(v.world.spawn));local root=character:FindFirstChild("HumanoidRootPart");if root then root.AssemblyLinearVelocity=Vector3.zero end
end
local function build(p,v)
 if v.world then v.world.root:Destroy() end
 local s=v.state;v.house=Economy.house(s.level);v.stats=Economy.stats(s.levels)
 local origin=Vector3.new(((v.slot-1)%8)*170,25,math.floor((v.slot-1)/8)*170)
 v.world=World.build(plots,origin,v.house,s.remaining)
 v.left=0;v.total=0;v.combo=0;v.lastClean=0;v.target=nil;v.robot=nil
 s.remaining={}
 for i,d in ipairs(v.world.dirt) do s.remaining[i]=d.hp;if d.max>0 and d.position~=origin then v.total+=1 end;if d.hp>0 then v.left+=1 end end
 if v.stats.bot>0 then v.robot=World.robot(v.world.root,v.world.spawn-Vector3.new(0,4.5,0)) end
 if v.left==0 and not s.completed then s.completed=true;s.jobs+=1;s.cash+=math.ceil(v.house.bonus*v.stats.pay) end
 teleport(p,v);send(p,v)
end
local function nearest(v,pos,range)
 local best,index;local min=range*range
 for i,d in ipairs(v.world.dirt) do if d.hp>0 then local delta=d.position-pos;local ds=delta.X*delta.X+delta.Z*delta.Z;if ds<min then min=ds;best=d;index=i end end end
 return best,index
end
local function clean(p,v,d,index,amount,t)
 if not d or d.hp<=0 or v.state.completed then return end
 d.hp=math.max(0,d.hp-amount);v.state.remaining[index]=d.hp
 if d.hp>0 then return end
 World.clean(d);v.left-=1;v.combo=t-v.lastClean<3.2 and v.combo+1 or 1;v.lastClean=t
 local s=v.state;local gain=math.ceil(v.house.pay*v.stats.pay*(1+math.min(.5,(v.combo-1)*.025)));s.cash+=gain;s.cleaned+=1;notify(p,"coin",gain)
 if v.left==0 then Economy.accrue(s,now());s.completed=true;s.jobs+=1;local bonus=math.ceil(v.house.bonus*v.stats.pay);s.cash+=bonus;notify(p,"complete",bonus);task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end) end
end
local function step(p,v,dt,t)
 if not v.world or v.closing then return end
 if v.lost or (not v.studio and v.lease<now()) then p:Kick("Save session expired. Please rejoin.");return end
 local s=v.state;Economy.accrue(s,now())
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
 v.target=nil
 if root and hum and hum.Health>0 then
  local delta=root.Position-v.world.origin
  if math.abs(delta.X)>v.world.width/2+2 or math.abs(delta.Z)>v.world.depth/2+2 or delta.Y< -8 or delta.Y>30 then teleport(p,v)
  elseif not s.completed then
   local d,i=nearest(v,root.Position,v.stats.range);if d then v.target=d.hp/d.max;if v.auto or t<v.manualUntil then clean(p,v,d,i,v.stats.power*dt,t) end end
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
local function joined(p)
 local ok,v,err=pcall(Data.load,p);if not ok then status.Value='Save load error: '..tostring(v);warn(status.Value);return end;if not v then if p.Parent then p:Kick(err) end;return end
 if not p.Parent then Data.save(v,true);return end
 v.slot=allocate();v.auto=true;v.manualUntil=0;v.lastAction=0;v.lastSave=now();sessions[p]=v
 p.CharacterAdded:Connect(function(char) char:WaitForChild("HumanoidRootPart",10);task.defer(function() if sessions[p]==v then teleport(p,v) end end) end)
 local ok,err=pcall(build,p,v)
 if not ok then status.Value="Room generation error: "..tostring(err);warn(status.Value);v.closing=true;return end
 status.Value="Ready"
 if p.Character then task.defer(function() if sessions[p]==v then teleport(p,v) end end) end
end
local function leaving(p)
 local v=sessions[p];if not v or v.closing then return end;v.closing=true
 Economy.accrue(v.state,now());local start=os.clock()
 while v.saving and os.clock()-start<10 do task.wait(.1) end
 Data.save(v,true);sessions[p]=nil;slots[v.slot]=nil;if v.world then v.world.root:Destroy() end
end
action.OnServerEvent:Connect(function(p,kind,key)
 local v=sessions[p];if not v or v.closing or v.lost or type(kind)~="string" then return end
 local t=os.clock();if t-v.lastAction<.075 then return end;v.lastAction=t
 if kind=="ready" then send(p,v);return end
 if kind=="auto" then v.auto=not v.auto
 elseif kind=="clean" then v.manualUntil=t+.45
 elseif kind=="buy" and type(key)=="string" then
  if Economy.purchase(v.state,key,now()) then v.stats=Economy.stats(v.state.levels);local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if hum then hum.WalkSpeed=v.stats.speed end;notify(p,"upgrade",0) end
 elseif kind=="next" and v.state.completed then v.state.level+=1;v.state.remaining=nil;v.state.completed=false;build(p,v)
 elseif kind=="return" then teleport(p,v)
 else return end
 send(p,v)
end)
Players.PlayerAdded:Connect(joined);Players.PlayerRemoving:Connect(leaving)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(joined,p) end
task.spawn(function()
 local last=os.clock();local elapsed=0
 while true do task.wait(.12);local t=os.clock();local dt=math.min(.25,t-last);last=t;elapsed+=dt
  for p,v in pairs(sessions) do if not v.closing then local ok,err=pcall(step,p,v,dt,t);if not ok then status.Value='Gameplay error: '..tostring(err);warn(status.Value);v.closing=true end;if elapsed>=.24 and not v.closing then send(p,v) end;if now()-v.lastSave>=40 and not v.saving then v.lastSave=now();task.spawn(function() if sessions[p]==v and not v.closing then Data.save(v,false) end end) end end end
  if elapsed>=.24 then elapsed=0 end
 end
end)
game:BindToClose(function()
 for p in pairs(sessions) do task.spawn(leaving,p) end
 local start=os.clock();while next(sessions) and os.clock()-start<25 do task.wait(.1) end
end)
