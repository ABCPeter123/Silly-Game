local World=require(script.Parent:WaitForChild("World"))
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Tower={}
local p=World.part
local function shell(parent,origin,level)
 local h=Economy.house(level);local w,d=h.width*3,h.depth*3
 local slab=p(parent,"Floor_"..level,origin+Vector3.new(0,-.6,0),Vector3.new(w+2,1.2,d+2),0x425d76,nil,Enum.Material.Concrete)
 for _,a in ipairs({-1,1}) do
  for _,b in ipairs({-1,1}) do p(parent,"Column",origin+Vector3.new(a*w/2,8,b*d/2),Vector3.new(1.5,16,1.5),0x526e83,nil,Enum.Material.Metal,false) end
  local glass=p(parent,"Facade",origin+Vector3.new(a*w/2,8,0),Vector3.new(.2,14,d),0x78b4ce,nil,Enum.Material.Glass,false);glass.Transparency=.47
  local glass2=p(parent,"Facade",origin+Vector3.new(0,8,a*d/2),Vector3.new(w,14,.2),0x78b4ce,nil,Enum.Material.Glass,false);glass2.Transparency=.47
 end
 -- Lit facade strips distinguish completed floors from the one above.
 for _,x in ipairs({-w/3,0,w/3}) do p(parent,"WindowLight",origin+Vector3.new(x,8,d/2+.2),Vector3.new(w/4,5,.18),0xf6db9c,nil,Enum.Material.Neon,false) end
 return slab
end
function Tower.build(parent,base,level)
 local old=parent:FindFirstChild("TowerShell");if old then old:Destroy() end
 local root=Instance.new("Model");root.Name="TowerShell";root.Parent=parent
 local y=Economy.floorY(level);local sectorStart=level-(level-1)%Economy.SectorFloors
 -- Keep six lower floors and a lightweight shaft instead of every historic room.
 local first=math.max(sectorStart,level-6)
 for l=first,level-1 do shell(root,Vector3.new(base.X,y-(level-l)*Economy.FloorHeight,base.Z),l) end
 local lower=y-(level-first)*Economy.FloorHeight-2
 local bottom=math.max(-15,lower-180)
 if lower>bottom then p(root,"TowerCore",Vector3.new(base.X,(lower+bottom)/2,base.Z),Vector3.new(22,lower-bottom,22),0x405a73,nil,Enum.Material.Metal,false) end
 -- Adjacent architectural core and an elevator shaft rising above the active level.
 local h=Economy.house(level);local dz=h.depth*1.5+5
 p(root,"ElevatorShaft",Vector3.new(base.X,y-18,base.Z+dz),Vector3.new(8,45,5),0x344c65,nil,Enum.Material.Metal,false)
 p(root,"ElevatorBeacon",Vector3.new(base.X,y+6,base.Z+dz),Vector3.new(7,.4,5),0x71ecd0,nil,Enum.Material.Neon,false)
 if level%5==0 then
  for _,a in ipairs({-1,1}) do p(root,"MilestoneBanner",Vector3.new(base.X+a*(h.width*1.5+1),y+3,base.Z),Vector3.new(.35,6,9),0xffd16b,nil,Enum.Material.Neon,false) end
 end
end
function Tower.skyline(parent)
 if parent:FindFirstChild("Skyline") then return end
 local model=Instance.new("Folder");model.Name="Skyline";model.Parent=parent
 local rng=Random.new(883)
 for i=1,28 do
  local angle=i*math.pi*2/28;local dist=230+rng:NextNumber(0,80);local height=rng:NextNumber(25,115);local x=math.cos(angle)*dist;local z=math.sin(angle)*dist
  p(model,"CityBuilding",Vector3.new(x,height/2-8,z),Vector3.new(rng:NextNumber(15,30),height,rng:NextNumber(15,30)),({0x9eb4c5,0xb5c4d2,0x829ab0})[i%3+1],nil,Enum.Material.Concrete,false)
 end
 p(model,"CityGround",Vector3.new(0,-10,0),Vector3.new(1100,1,1100),0x9fbba9,nil,Enum.Material.Grass,false)
end
return Tower
