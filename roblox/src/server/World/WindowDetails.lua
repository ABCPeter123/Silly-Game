local part=require(script.Parent.Geometry).part
local finishes=require(script.Parent.Finishes)

local function dressWindows(parent,origin,house)
 local p=finishes(house.kind)
 local width,depth=house.width*3,house.depth*3
 local function piece(name,cf,size,color,material,shape)
  local obj=part(parent,name,origin+cf.Position,size,color,shape,material,false)
  obj.CFrame=CFrame.new(origin)*cf
  obj.CastShadow=false
  return obj
 end
 local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
 local bay=width/3
 for i=0,2 do
  local x=-width/2+(i+.5)*bay
  local z=-depth/2+.49
  if house.kind=="cafe" or house.kind=="beach" then
   -- Striped fabric shades over the exterior windows.
   local strips=12
   local span=bay*.74
   for j=0,strips-1 do
    local dx=x-span/2+(j+.5)*span/strips
    piece("Awning",C(dx,7.12,z-1.3)*A(.28,0,0),V(span/strips-.015,.13,3.2),j%2==0 and p.cream or p.fabric,Enum.Material.Fabric)
   end
  elseif house.kind=="home" or house.kind=="hotel" then
   -- Brass curtain rods and gathered fabric at the edges of each opening.
   piece("CurtainRod",C(x,7.05,z+.2),V(bay*.79,.16,.16),p.brass,Enum.Material.Metal,Enum.PartType.Cylinder)
   for side=-1,1,2 do
    local edge=x+side*bay*.34
    for fold=0,2 do
     piece("CurtainFold",C(edge-side*fold*.31,4.65,z+.15),V(.46,4.5,.48),fold%2==0 and p.seat or p.fabric,Enum.Material.Fabric,Enum.PartType.Ball)
    end
    piece("CurtainTie",C(edge-side*.3,3.85,z+.34),V(.97,.14,.36),p.brass,Enum.Material.Metal)
   end
  elseif house.kind=="arcade" or house.kind=="museum" then
   -- A luminous header and inset circular markers distinguish the exhibit rooms.
   piece("HeaderInset",C(x,7.58,z),V(bay*.68,.48,.13),p.dark,Enum.Material.Metal)
   for j=-2,2 do
    piece("HeaderLight",C(x+j*bay*.105,7.58,z+.09)*A(math.pi/2,0,0),V(.1,.27,.27),j==0 and p.accent or p.glass,Enum.Material.Neon,Enum.PartType.Ball)
   end
  else
   piece("HeaderInlay",C(x,7.57,z),V(bay*.68,.1,.12),p.brass,Enum.Material.Metal)
  end
 end
end
return dressWindows
