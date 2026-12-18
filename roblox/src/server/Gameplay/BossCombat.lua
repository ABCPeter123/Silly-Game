local Economy = require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local TweenService = game:GetService("TweenService")
local World = require(script.Parent.Parent.World)
local rng = Random.new()

local function createBossCombat(notify,finish)
 local function startBoss(p,v)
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
   notify(p,"bossHit",0,push.Unit)
  else
   v.state.charge=math.min(100,v.state.charge+40)
   v.exposed=t+1.8
   notify(p,"dodge",0)
  end
 end

 local function stepBoss(p,v,root,dt,t)
  local s=v.state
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
     s.charge=math.min(100,s.charge+dt*(Economy.pet(s) and Economy.pet(s).id=="spark" and 1.35 or 1)*(s.perk==3 and 22 or 11))
     hitBoss(p,v,damage)
    end
 end
 return startBoss,hitBoss,stepBoss
end

return createBossCombat
