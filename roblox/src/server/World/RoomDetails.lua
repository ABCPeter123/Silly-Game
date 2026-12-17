local part=require(script.Parent.Geometry).part
local finishes=require(script.Parent.Finishes)

local function decorate(parent,origin,house,mx,mz)
 local p=finishes(house.kind)
 local function piece(name,pos,size,c,mat,shape)
  local obj=part(parent,name,origin+pos,size,c,shape,mat,false)
  obj.CastShadow=false
  return obj
 end
 local function disc(name,x,y,z,diameter,height,c,mat)
  local obj=piece(name,Vector3.new(x,y,z),Vector3.new(height,diameter,diameter),c,mat,Enum.PartType.Cylinder)
  obj.CFrame*=CFrame.Angles(0,0,math.pi/2)
  return obj
 end
 -- A woven rug anchors the seating area in residential rooms.
 if house.kind=="home" or house.kind=="hotel" or house.kind=="cafe" or house.kind=="beach" then
  local x,z=-7*mx*house.width/24*3,-4.5*mz*house.depth/18*3
  local rug=piece("WovenRug",Vector3.new(x,.041,z),Vector3.new(12,.035,9),p.fabric,Enum.Material.Fabric)
  piece("RugField",Vector3.new(x,.062,z),Vector3.new(11.3,.025,8.3),p.seat,Enum.Material.Fabric)
  for _,side in ipairs({-1,1}) do
   piece("WovenBorder",Vector3.new(x+side*5.45,.08,z),Vector3.new(.09,.012,8.0),p.cream,Enum.Material.Fabric)
   piece("WovenBorder",Vector3.new(x,.08,z+side*3.95),Vector3.new(10.9,.012,.09),p.cream,Enum.Material.Fabric)
  end
  for a=-2,2 do
   for b=-1,1 do
    local motif=piece("WovenDiamond",Vector3.new(x+a*1.9,.081,z+b*2.15),Vector3.new(.62,.012,.62),p.fabric,Enum.Material.Fabric)
    motif.CFrame*=CFrame.Angles(0,math.pi/4,0)
   end
  end
 else
  -- Inlaid floor medallions identify the public rooms from above.
  local radius=house.kind=="gym" and 4.1 or 4.8
  disc("InlayRim",0,.045,0,radius*2,.024,p.wood,Enum.Material.Metal)
  disc("InlayField",0,.061,0,radius*2-.27,.022,p.cream:Lerp(p.seat,.3),Enum.Material.SmoothPlastic)
  disc("InlayCenter",0,.076,0,radius*1.35,.016,p.glass:Lerp(p.cream,.45),Enum.Material.SmoothPlastic)
  for i=0,7 do
   local angle=i*math.pi/4
   local mark=piece("InlayMark",Vector3.new(math.sin(angle)*radius*.82,.078,math.cos(angle)*radius*.82),Vector3.new(.19,.018,.54),p.brass,Enum.Material.Metal)
   mark.CFrame*=CFrame.Angles(0,angle,0)
  end
 end
 -- Wall prints use layered shapes and gradients on a framed canvas.
 local width,depth=house.width*3,house.depth*3
 for bay=0,2 do
  local x=-width/2+(bay+.5)*width/3
  local z=-depth/2+.49
  local frame=piece("ArtFrame",Vector3.new(x,1.14,z+.08),Vector3.new(4.8,1.45,.19),p.brass,Enum.Material.Metal)
  local canvas=Instance.new("SurfaceGui")
  canvas.Face=Enum.NormalId.Back
  canvas.CanvasSize=Vector2.new(480,145)
  canvas.LightInfluence=.25
  canvas.MaxDistance=90
  canvas.Parent=frame
  local function layer(x,y,w,h,color,rotation,round)
   local f=Instance.new("Frame")
   f.BorderSizePixel=0
   f.Position=UDim2.fromScale(x,y)
   f.Size=UDim2.fromScale(w,h)
   f.BackgroundColor3=color
   f.Rotation=rotation or 0
   f.Parent=canvas
   if round then
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(1,0)
    corner.Parent=f
   end
   return f
  end
  local sky=layer(0,0,1,1,p.glass)
  sky.ClipsDescendants=true
  local gradient=Instance.new("UIGradient")
  gradient.Color=ColorSequence.new(p.glass,p.cream)
  gradient.Rotation=90
  gradient.Parent=sky
  if house.kind=="arcade" then
   for col=0,5 do for row=0,2 do
    if (col+row+bay)%3~=0 then
     layer(.045+col*.155,.09+row*.27,.12,.21,(col+row)%2==0 and p.seat or p.accent)
    end
   end end
  elseif house.kind=="museum" or house.kind=="office" then
   layer(.12,.14,.28,.62,p.accent,-12,true)
   layer(.37,.3,.28,.55,p.seat,12,true)
   layer(.62,.12,.27,.55,p.fabric,0,true)
   layer(0,.87,1,.13,p.dark)
  else
   layer(.63-bay*.17,.12,.095,.32,p.cream,0,true)
   layer(.03,.64,.5,.4,p.seat,-8,true)
   layer(.39,.58,.6,.48,p.fabric,7,true)
   layer(0,.86,1,.14,p.dark)
  end
 end
 -- Brass floor lamps sit at the rear corners, clear of the central path.
 for _,side in ipairs({-1,1}) do
  local x=side*(width/2-2.5)
  local z=-depth/2+2.4
  disc("LampFoot",x,.13,z,1.25,.19,p.dark,Enum.Material.Metal)
  disc("LampStem",x,2.3,z,.14,4.3,p.brass,Enum.Material.Metal)
  local shade=piece("FrostedShade",Vector3.new(x,4.4,z),Vector3.new(1.55,.9,1.55),p.cream,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  disc("ShadeRim",x,4.17,z,1.5,.1,p.brass,Enum.Material.Metal)
  local light=Instance.new("PointLight")
  light.Color=Color3.fromRGB(255,219,169)
  light.Brightness=.65
  light.Range=15
  light.Shadows=false
  light.Parent=shade
 end
end
return decorate
