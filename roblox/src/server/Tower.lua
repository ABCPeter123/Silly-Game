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
