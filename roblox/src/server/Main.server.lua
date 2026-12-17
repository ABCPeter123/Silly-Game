local Players=game:GetService("Players")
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
