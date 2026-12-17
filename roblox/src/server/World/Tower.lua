local p=require(script.Parent.Geometry).part
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Tower={}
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
 -- Low-detail archive furnishings retain the room palette and open sightlines.
 for _,a in ipairs({-1,1}) do
  box("SeatBase",a*w*.23,.55,-d*.19,w*.22,1.1,d*.15,h.accent)
  box("SeatBack",a*w*.23,1.55,-d*.24,w*.22,1.5,d*.055,h.accent)
  box("Table",a*w*.23,1.6,d*.18,w*.15,.26,d*.16,0xd0b590)
  box("TableBase",a*w*.23,.8,d*.18,w*.035,1.6,d*.045,0x6b6259)
 end
 box("Rug",0,.02,0,w*.23,.04,d*.28,h.accent)
end
local cityBlock
function Tower.build(parent,base,level)
 cityBlock(parent,base)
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
   if full then require(script.Parent).build(folder,origin,Economy.house(l),nil,true) else shell(folder,origin,l) end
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
 if parent:FindFirstChild("CityGround") then return end
 local ground=p(parent,"CityGround",Vector3.new(595,-10,510),Vector3.new(1800,1,1800),0xb3c6a9,nil,Enum.Material.Grass,false)
 ground.CastShadow=false
 ground.CanQuery=false
end

cityBlock=function(parent,base)
 if parent:FindFirstChild("CityBlock") then return end
 local block=Instance.new("Folder")
 block.Name="CityBlock";block.Parent=parent
 local rng=Random.new(math.floor(base.X+base.Z*7+883))
 local function box(name,x,y,z,w,h,d,c,mat,shape)
  local o=p(block,name,Vector3.new(base.X+x,y,base.Z+z),Vector3.new(w,h,d),c,shape,mat,false)
  o.CastShadow=false;o.CanQuery=false
  return o
 end
 box("Plaza",0,-9.1,0,128,.45,114,0xdcd4bf,Enum.Material.Concrete)
 -- Each plot owns its north and east roads. Neighboring plots share them.
 box("Road",85,-9.25,0,18,.2,170,0x505c68,Enum.Material.Asphalt)
 box("Road",0,-9.20,85,170,.2,18,0x505c68,Enum.Material.Asphalt)
 if base.X==0 then box("Road",-85,-9.25,0,18,.2,170,0x505c68,Enum.Material.Asphalt) end
 if base.Z==0 then box("Road",0,-9.20,-85,170,.2,18,0x505c68,Enum.Material.Asphalt) end
 local locations={{-69,-34},{-69,0},{-69,34},{69,-34},{69,0},{69,34},{-29,-69},{29,-69},{-29,69},{29,69}}
 local colors={0xd5d6cd,0xc3cdd1,0x91a6b5,0xb1bdb4}
 for i,loc in ipairs(locations) do
  local x,z=loc[1],loc[2]
  local w,d=rng:NextNumber(13,18),rng:NextNumber(13,18)
  local height=rng:NextNumber(24,58)
  local color=colors[(i-1)%#colors+1]
  box("Building",x,height/2-9,z,w,height,d,color,Enum.Material.Concrete)
  box("RoofCornice",x,height-8.7,z,w+1,.65,d+1,0xe4e2d7,Enum.Material.Concrete)
  for _,side in ipairs({-1,1}) do
   box("WindowBand",x+side*(w/2+.08),height*.49-9,z,.13,height*.81,d*.75,0x59758b,Enum.Material.SmoothPlastic)
   box("WindowBand",x,height*.49-9,z+side*(d/2+.08),w*.75,height*.81,.13,0x59758b,Enum.Material.SmoothPlastic)
   for floor=1,3 do
    local y=-9+height*floor/4
    box("FacadeBand",x+side*(w/2+.18),y,z,.22,.34,d*.77,color,Enum.Material.Metal)
    box("FacadeBand",x,y,z+side*(d/2+.18),w*.77,.34,.22,color,Enum.Material.Metal)
   end
  end
  if i%3==0 then
   box("Penthouse",x,height-5,z,w*.55,7,d*.55,0xe0e2db,Enum.Material.Concrete)
  end
 end
 for _,x in ipairs({-56,56}) do
  for _,z in ipairs({-45,45}) do
   box("Planter",x,-8.65,z,5,1,5,0xa2a79c,Enum.Material.Concrete)
   box("Trunk",x,-6.1,z,.65,4,.65,0x9c7757,Enum.Material.Wood)
   box("Canopy",x,-3.1,z,5.5,5.8,5.5,0x67936c,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   for k=1,3 do
    local angle=k*math.pi*2/3
    box("LeafCluster",x+math.cos(angle)*1.8,-3.5,z+math.sin(angle)*1.8,3.7,4.1,3.7,k==1 and 0x83ad78 or 0x739d70,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   end
  end
 end
end
return Tower
