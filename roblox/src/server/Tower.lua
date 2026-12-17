local World=require(script.Parent:WaitForChild("World"))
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
 structural("TowerPodium",Vector3.new(base.X,-4,base.Z),Vector3.new(83,8,67),0x8195a5)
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
 local function box(name,pos,size,hex,mat)
  local o=p(model,name,pos,size,hex,nil,mat,false);o.CastShadow=false;return o
 end
 box("CityGround",Vector3.new(0,-10,0),Vector3.new(1800,1,1800),0xc8d5c3,Enum.Material.Grass)
 for i=-4,4 do
  box("Road",Vector3.new(i*150,-9.3,0),Vector3.new(19,.2,1400),0x6b7d8a)
  box("Road",Vector3.new(0,-9.3,i*150),Vector3.new(1400,.2,19),0x6b7d8a)
 end
 for i=1,28 do
  local angle=i*math.pi*2/28;local dist=265+rng:NextNumber(0,135);local height=rng:NextNumber(30,145);local x=math.cos(angle)*dist;local z=math.sin(angle)*dist;local w=rng:NextNumber(16,31);local d=rng:NextNumber(16,28)
  box("Building",Vector3.new(x,height/2-9,z),Vector3.new(w,height,d),({0xb0c5d2,0xd1dce0,0x8ea5b8,0xadc0b6})[i%4+1],Enum.Material.Concrete)
  box("Roof",Vector3.new(x,height-8.6,z),Vector3.new(w+1,.8,d+1),0xe4e8e7)
  -- Opaque window bands keep the skyline cheap to render.
  for _,a in ipairs({-1,1}) do
   local band=box("WindowBand",Vector3.new(x+a*(w/2+.08),height*.48-9,z),Vector3.new(.14,height*.76,d*.72),0x6989a3)
   local front=box("WindowBand",Vector3.new(x,height*.48-9,z+a*(d/2+.08)),Vector3.new(w*.72,height*.76,.14),0x6989a3)
  end
  if i%3==0 then box("Penthouse",Vector3.new(x,height-5,z),Vector3.new(w*.48,6,d*.48),0xdbe4e6) end
 end
end
return Tower
