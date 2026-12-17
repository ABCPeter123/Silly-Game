local Players=game:GetService("Players")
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
