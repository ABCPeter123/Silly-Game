local Economy = require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local gold = require(script.Parent.Parent.UI.Components).gold

-- A trophy companion changes color with the current weapon.
local function companion(localFX,getView,isFast,isOverview)
 local pet,eyes,rotor,orb,last
 local species
 local tickTime=0
 RunService.Heartbeat:Connect(function(dt)
  tickTime=tickTime+dt
  if tickTime<(isFast() and .067 or .033) then return end
  local elapsed=tickTime;tickTime=0
  local v=getView()
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not v or v.bossWins<1 or not root or isOverview() then
   if pet then pet:Destroy();pet=nil end
   return
  end
  if species~=v.pet then
   if pet then pet:Destroy();pet=nil end
   species=v.pet
  end
  local t=os.clock()
  local aim=root.CFrame*CFrame.new(-2.7,1.6+.4*math.sin(t*3),2.6)
  if not pet then
   pet=Instance.new("Model");pet.Name="Bubble Buddy";pet.Parent=localFX
   local function piece(offset,size,color,material)
    local p=Instance.new("Part");p.Size=size;p.Color=color
    local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Scale=Vector3.one;mesh.Parent=p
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
   if species=="mint" then
    for side=-1,1,2 do
     local ear=piece(V(side*.59,.88,-.15),V(.46,.98,.4),gold)
     ear.CFrame=ear.CFrame*CFrame.Angles(0,0,-side*.27)
    end
   elseif species=="spark" then
    for side=-1,1,2 do
     for feather=1,3 do
      piece(V(side*(.8+feather*.33),.3-feather*.16,.2),V(.75,.22,.85),Color3.fromRGB(178,139,255))
     end
    end
   end
   last=nil
  end
  if last~=species then
   last=species
   local selected=Economy.pet(v)
   local c=selected and selected.color or 0x82f2c2
   orb.Color=Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8))
  end
  local delta=(aim.Position-orb.Position).Magnitude
  pet:PivotTo(orb.CFrame:Lerp(aim,delta>25 and 1 or 1-math.exp(-elapsed*6)))
  rotor.CFrame=orb.CFrame*CFrame.new(0,1.03,0)*CFrame.Angles(0,t*15,0)
  for _,eye in ipairs(eyes) do eye.Size=Vector3.new(.16,t%3.5<.13 and .07 or .4,.1) end
 end)
end
return companion
