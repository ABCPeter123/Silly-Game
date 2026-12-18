local RunService=game:GetService("RunService")

-- Client-only scenery. Keep it outside the playable plots and free of physics.
local function startScenery(getView,isFast)
 local scene,clouds,underClouds,detail
 local plotX,plotZ,cloudY,underY,lastLevel,ready,lastFast
 local function clear()
  if scene then scene:Destroy();scene=nil end
  if underClouds and not underClouds.Parent then underClouds:Destroy() end
  clouds=nil;underClouds=nil;detail=nil;lastLevel=nil;cloudY=nil;underY=nil;ready=false;lastFast=nil
 end
 local function build(origin)
  clear()
  plotX,plotZ=origin.X,origin.Z
  scene=Instance.new("Model");scene.Name="LocalHorizon"
  local generation=scene
  local city=Instance.new("Model");city.Name="City";city.Parent=scene
  detail=Instance.new("Model");detail.Name="FacadeDetails";detail.Parent=scene
  clouds=Instance.new("Model");clouds.Name="Clouds";clouds.Parent=scene
  underClouds=Instance.new("Model");underClouds.Name="CloudSea"
  local rng=Random.new(1846)
  local center=Vector3.new(plotX,0,plotZ)
  local function piece(parent,name,frame,size,color,material,shape)
   local p=Instance.new("Part")
   p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
   p.CastShadow=false;p.Size=size;p.Color=Color3.fromHex(color)
   p.Material=material or Enum.Material.SmoothPlastic
   if shape==Enum.PartType.Ball then
    local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Scale=Vector3.one;mesh.Parent=p
   elseif shape then p.Shape=shape end
   p.CFrame=frame;p.Parent=parent
   return p
  end
  local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
  piece(city,"Water",C(center+V(0,-10.05,0))*A(0,0,math.pi/2),V(1.2,1500,1500),"528F9B",Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
  for i=1,36 do
   local angle=rng:NextNumber(0,math.pi*2)
   local r=rng:NextNumber(100,470)
   local pos=center+V(math.sin(angle)*r,-9.42,math.cos(angle)*r)
   piece(city,"WaterGlint",C(pos)*A(0,.2,0),V(rng:NextNumber(5,19),.025,rng:NextNumber(.35,1.1)),"81AFB2",nil,Enum.PartType.Ball)
  end
  local function facing(x,y,z)
   local pos=center+V(x,y,z)
   return CFrame.lookAt(pos,V(center.X,y,center.Z))
  end
  -- Broad, stepped buildings form two separated districts around the tower.
  local facades={"D1BFA8","A7B8B7","C5B7A8","91A9B2","D8C8AE"}
  local glazing={"789BA6","708D9E","839FA4"}
  local function building(base,w,d,h,index)
   local stone=facades[(index-1)%#facades+1]
   local glass=glazing[(index-1)%#glazing+1]
   local function body(name,offset,size,col,mat,shape)
    return piece(city,name,base*C(offset),size,col,mat,shape)
   end
   local mainH=index%3==0 and h*.72 or h
   body("StreetLevel",V(0,2,0),V(w+3,4,d+3),"A99C8B",Enum.Material.Concrete)
   body("Shopfront",V(0,1.9,-d/2-1.56),V(w*.76,2.4,.12),glass)
   body("ShopCanopy",V(0,3.55,-d/2-1.8),V(w*.83,.25,1.5),"D8C8AE",Enum.Material.Metal)
   body("Building",V(0,4+mainH/2,0),V(w,mainH,d),stone,Enum.Material.Concrete)
   -- Glazed bays run across the front and both sides.
   body("FrontGlass",V(0,4+mainH*.52,-d/2-.06),V(w*.82,mainH*.84,.12),glass)
   for _,side in ipairs({-1,1}) do
    body("SideGlass",V(side*(w/2+.06),4+mainH*.52,0),V(.12,mainH*.84,d*.76),glass)
   end
   for floor=1,3 do
    local y=4+mainH*floor/4
    piece(detail,"FloorBand",base*C(0,y,-d/2-.15),V(w*.85,.28,.18),stone,Enum.Material.Metal)
    for _,side in ipairs({-1,1}) do
     piece(detail,"FloorBand",base*C(side*(w/2+.15),y,0),V(.18,.28,d*.79),stone,Enum.Material.Metal)
    end
   end
   for i=-1,1,2 do
    piece(detail,"WindowFrame",base*C(i*w*.22,4+mainH*.52,-d/2-.16),V(.23,mainH*.84,.18),stone,Enum.Material.Metal)
   end
   body("RoofCap",V(0,4+mainH+.3,0),V(w+1.2,.6,d+1.2),"E2D5BF",Enum.Material.Concrete)
   if index%3==0 then
    local upper=h-mainH
    body("Setback",V(w*.08,4+mainH+upper/2,0),V(w*.68,upper,d*.74),stone,Enum.Material.Concrete)
    body("SetbackGlass",V(w*.08,4+mainH+upper*.54,-d*.37-.06),V(w*.55,upper*.7,.12),glass)
    body("SetbackCap",V(w*.08,4+h+.35,0),V(w*.72,.7,d*.78),"E2D5BF",Enum.Material.Concrete)
    body("TerraceGarden",V(-w*.4,4+mainH+.8,0),V(w*.12,.7,d*.7),"759578",Enum.Material.Grass)
   elseif index%3==1 then
    body("RoofGarden",V(0,4+h+1,0),V(w*.72,1,d*.7),"759578",Enum.Material.Grass)
    body("RoofPavilion",V(0,4+h+2.2,0),V(w*.32,2.4,d*.4),stone,Enum.Material.Concrete)
   else
    body("RoofDome",V(0,4+h,0),V(w*.73,7,d*.77),glass,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   end
  end
  local index=0
  for district=1,12 do
   local angle=(district-.25)*math.pi*2/12
   local r=rng:NextNumber(245,268)
   local base=facing(math.sin(angle)*r,-9,math.cos(angle)*r)
   piece(city,"DistrictBase",base*C(0,-1.1,0),V(126,1.8,54),"8B9D9D",Enum.Material.Concrete)
   piece(city,"DistrictPaving",base*C(0,-.1,0),V(124,.4,52),"D0C3AB",Enum.Material.Concrete)
   if district%3==1 then
    local length=r-101
    local z=-26-length/2
    piece(city,"BridgeDeck",base*C(0,-.5,z),V(12,1,length),"B7B4A4",Enum.Material.Concrete)
    for _,edge in ipairs({-1,1}) do
     piece(city,"BridgeParapet",base*C(edge*5.7,.22,z),V(.45,.44,length),"D0C3AB",Enum.Material.Concrete)
     piece(city,"BridgeInlay",base*C(edge*4.9,.015,z),V(.2,.03,length),"78959B",Enum.Material.Metal)
    end
   end
   for _,edge in ipairs({-1,1}) do
    piece(city,"TreeStem",base*C(edge*53,1.3,-19),V(.55,2.6,.55),"886549",Enum.Material.Wood)
    piece(city,"TreeCrown",base*C(edge*53,3.6,-19),V(4.7,4.8,4.7),"789A70",nil,Enum.PartType.Ball)
   end
   for side=-1,1 do
    index+=1
    local w=rng:NextNumber(30,34)
    local d=rng:NextNumber(24,31)
    local h=rng:NextNumber(12,26)+(side==0 and 9 or 0)
    building(base*C(side*36,0,0),w,d,h,index)
   end
   if district%2==0 then task.wait();if scene~=generation then return end end
  end
  for district=1,7 do
   local angle=(district+.35)*math.pi*2/7
   local r=rng:NextNumber(405,445)
   index+=1
   building(facing(math.sin(angle)*r,-9,math.cos(angle)*r),rng:NextNumber(40,52),30,rng:NextNumber(22,45),index)
  end
  -- Rounded, overlapping ridgelines frame the distant city.
  for i=1,18 do
   local angle=i*math.pi*2/18
   local r=rng:NextNumber(590,640)
   local base=facing(math.sin(angle)*r,-10,math.cos(angle)*r)
   piece(city,"FarRidge",base,V(rng:NextNumber(250,340),rng:NextNumber(125,205),150),"78939B",Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   piece(city,"Foothill",base*C(0,-2,-68),V(rng:NextNumber(200,270),rng:NextNumber(55,85),110),"718E83",Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   piece(city,"Foothill",base*C(65,-7,-55),V(120,52,95),"809A88",Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   if i%6==0 then task.wait();if scene~=generation then return end end
  end
  -- Clouds are a separate model so the layer can rise with the tower.
  for i=1,12 do
   local angle=(i+.3)*math.pi*2/12
   local r=rng:NextNumber(220,390)
   local base=facing(math.sin(angle)*r,0,math.cos(angle)*r)
   piece(clouds,"CloudBase",base,V(65,5,23),"E3E8DF",nil,Enum.PartType.Ball)
   for j=-1,1 do
    piece(clouds,"CloudPuff",base*C(j*17,3+((j+2)%3)*1.3,0),V(29,10+((j+2)%3)*3,19),"EEF0E6",nil,Enum.PartType.Ball)
   end
  end
  for i=1,10 do
   local angle=(i+.5)*math.pi*2/10
   local r=rng:NextNumber(155,330)
   local base=facing(math.sin(angle)*r,0,math.cos(angle)*r)
   piece(underClouds,"CloudBank",base,V(85,6,35),"DDE6E1",nil,Enum.PartType.Ball)
   for j=-1,1 do
    piece(underClouds,"CloudBankPuff",base*C(j*21,4,0),V(37,13,26),"E9EEE8",nil,Enum.PartType.Ball)
   end
  end
  scene.Parent=workspace
  ready=true
 end
 local check=0
 RunService.Heartbeat:Connect(function(dt)
  check+=dt
  if check<.5 then return end
  check=0
  local v=getView()
  if not v or not v.origin then return end
  local o=v.origin
  if not scene or plotX~=o.X or plotZ~=o.Z then task.spawn(build,o);return end
  if not ready then return end
  if lastLevel~=v.level then
   lastLevel=v.level
   -- PivotTo uses the original model pivot, set explicitly at creation below.
   local y=math.max(58,o.Y+25)
   if cloudY then clouds:PivotTo(clouds:GetPivot()+Vector3.new(0,y-cloudY,0))
   else clouds:PivotTo(clouds:GetPivot()+Vector3.new(0,y,0)) end
   cloudY=y
   if o.Y>110 then
    underClouds.Parent=scene
    local yBelow=o.Y-75
    underClouds:PivotTo(underClouds:GetPivot()+Vector3.new(0,yBelow-(underY or 0),0))
    underY=yBelow
   else underClouds.Parent=nil end
  end
  local fast=isFast()
  if fast~=lastFast then
   lastFast=fast
   for _,p in ipairs(detail:GetChildren()) do p.LocalTransparencyModifier=fast and 1 or 0 end
  end
 end)
end
return startScenery
