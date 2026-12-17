local Economy = require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))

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
  if head then
   local function add(name,size,offset,material)
    local part=Instance.new("Part");part.Name=name;part.Size=size;part.CFrame=head.CFrame*CFrame.new(offset);part.Color=Color3.fromRGB(bit32.extract(weapon.color,16,8),bit32.extract(weapon.color,8,8),bit32.extract(weapon.color,0,8));part.Material=material;part.Massless=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false;part.Parent=form;local weld=Instance.new("WeldConstraint");weld.Part0=head;weld.Part1=part;weld.Parent=part;return part
   end
   local tier=Economy.evolution(v.state.levels.power)
   for stage=2,tier do
    local side=stage%2==0 and -1 or 1
    local offset=Vector3.new(side*(.72+(stage-2)*.18),.18,-.12)
    local housing=add("EvolutionHousing",Vector3.new(.46,.7,1.24),offset,Enum.Material.Metal)
    housing.Color=Color3.fromRGB(28,43,64)
    add("EvolutionCore",Vector3.new(.24,.3,1.35),offset+Vector3.new(0,.25,0),Enum.Material.Neon)
   end
   if tier>=3 then
    add("Reactor",Vector3.new(.58,1.35,.58),Vector3.new(0,.85,.1),Enum.Material.Metal)
    add("ReactorLight",Vector3.new(.32,1.1,.64),Vector3.new(0,.85,.1),Enum.Material.Neon)
   end
   if tier>=4 then
    for side=-1,1,2 do
     add("ArcBlade",Vector3.new(.12,.45,2.1),Vector3.new(side*1.25,.3,0),Enum.Material.Neon)
    end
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

return styleEquipment
