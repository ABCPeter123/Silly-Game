local part=require(script.Parent.Geometry).part
local Exterior={}
local trim=0xb6a48b
local frame=0x526977
local glass=0x678d9b

local function make(parent,name,pos,size,color,material,shape)
 local p=part(parent,name,pos,size,color,shape,material,false)
 p.CastShadow=false;p.CanQuery=false
 return p
end

-- Thin fascia follows the slab perimeter and leaves the rooms below visible.
function Exterior.trim(parent,origin,w,d)
 local metal=Enum.Material.Metal
 for _,side in ipairs({-1,1}) do
  make(parent,"Fascia",origin+Vector3.new(side*(w/2+.56),-1.02,0),Vector3.new(.24,.45,d+1.4),frame,metal)
  make(parent,"Fascia",origin+Vector3.new(0,-1.02,side*(d/2+.56)),Vector3.new(w+1.4,.45,.24),frame,metal)
  make(parent,"EdgeInlay",origin+Vector3.new(side*(w/2+.69),-.79,0),Vector3.new(.08,.12,d+1.5),trim,metal)
  make(parent,"EdgeInlay",origin+Vector3.new(0,-.79,side*(d/2+.69)),Vector3.new(w+1.5,.12,.08),trim,metal)
 end
end

-- The enclosed lower building ends exactly beneath the visible cutaway floors.
function Exterior.envelope(parent,base,w,d,top)
 local bottom=-8
 local y=bottom
 while y<top-.01 do
  local h=math.min(900,top-y)
  local center=y+h/2
  local function box(name,x,yy,z,sx,sy,sz,c,mat)
   return make(parent,name,Vector3.new(base.X+x,yy,base.Z+z),Vector3.new(sx,sy,sz),c,mat)
  end
  box("BuildingEnvelope",0,center,0,w+1,h,d+1,frame,Enum.Material.Concrete)
  for _,side in ipairs({-1,1}) do
   box("GlazedFacade",side*(w/2+.55),center,0,.12,h-.8,d*.88,glass,Enum.Material.SmoothPlastic)
   box("GlazedFacade",0,center,side*(d/2+.55),w*.88,h-.8,.12,glass,Enum.Material.SmoothPlastic)
   -- Narrow window mullions sit on the facade.
   for i=-2,2 do
    box("Mullion",side*(w/2+.65),center,i*d*.16,.15,h,.23,trim,Enum.Material.Metal)
    box("Mullion",i*w*.16,center,side*(d/2+.65),.23,h,.15,trim,Enum.Material.Metal)
   end
  end
  local stride=math.max(1,math.ceil(h/(13*16)))
  local band=13*stride
  local yy=y+band
  while yy<y+h-.5 do
   for _,side in ipairs({-1,1}) do
    box("Spandrel",side*(w/2+.68),yy,0,.22,.32,d+1,frame,Enum.Material.Metal)
    box("Spandrel",0,yy,side*(d/2+.68),w+1,.32,.22,frame,Enum.Material.Metal)
   end
   yy+=band
  end
  y+=h
 end
end

function Exterior.plaza(parent,base)
 local function box(name,x,y,z,w,h,d,c,mat,shape)
  return make(parent,name,base+Vector3.new(x,y,z),Vector3.new(w,h,d),c,mat,shape)
 end
 box("IslandFoundation",0,-11,0,150,4,150,frame,Enum.Material.Concrete)
 box("Plaza",0,-9.1,0,150,.45,150,0xd9cbb2,Enum.Material.Concrete)
 for _,x in ipairs({-60,60}) do
  box("GardenBed",x,-8.73,0,15,.24,117,0x759a65,Enum.Material.Grass)
  for z=-48,48,24 do
   box("TreeTrunk",x,-6.9,z,.7,3.5,.7,0x896347,Enum.Material.Wood)
   box("TreeCrown",x,-4.1,z,6.5,6,6.5,0x739d65,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   box("LeafCluster",x+1.8,-4.6,z+1.4,4.4,4.6,4.4,0x8eaf76,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  end
 end
 for _,z in ipairs({-61,61}) do
  box("GardenBed",0,-8.73,z,99,.24,12,0x759a65,Enum.Material.Grass)
  box("Walkway",0,-8.56,z,10,.13,13,0xe8dbc3,Enum.Material.Concrete)
  for _,x in ipairs({-39,-25,25,39}) do
   box("Shrub",x,-7.55,z,4,2.1,4,0x80a76e,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  end
 end
 box("Podium",0,-4,0,83,8,67,frame,Enum.Material.Concrete)
 box("PodiumCap",0,.15,0,85,.65,69,trim,Enum.Material.Concrete)
 box("Entrance",0,-3,33.7,15,6,.4,glass,Enum.Material.SmoothPlastic)
 box("Canopy",0,.8,35,20,.55,6,trim,Enum.Material.Metal)
end
return Exterior
