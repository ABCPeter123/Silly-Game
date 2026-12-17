local part=require(script.Parent.Geometry).part
local finishes=require(script.Parent.Finishes)

local function buildArchitecture(parent,origin,house,archive)
 local w,d=house.width*3,house.depth*3
 local palette=finishes(house.kind)
 local woodFloor=house.kind=="home" or house.kind=="cafe" or house.kind=="hotel"
 local floorColor=woodFloor and palette.wood:Lerp(palette.cream,.35) or palette.cream:Lerp(palette.glass,.3)
 local wall=palette.cream:Lerp(palette.fabric,.12)
 local trim=palette.dark
 local function piece(name,x,y,z,sx,sy,sz,color,material,collide,shape)
  local p=part(parent,name,origin+Vector3.new(x,y,z),Vector3.new(sx,sy,sz),color,shape,material,collide)
  if collide==false then p.CastShadow=false end
  return p
 end
 piece("Foundation",0,-1.05,0,w+1.3,1.1,d+1.3,trim,Enum.Material.Concrete,true)
 piece("Floor",0,-.35,0,w,.7,d,floorColor,woodFloor and Enum.Material.WoodPlanks or Enum.Material.Marble,true)
 if not archive then
  -- Subtle staggered boards or stone joints keep the surface continuous.
  local rng=Random.new(193)
  local rows=woodFloor and math.ceil(d/2.8) or math.ceil(d/7)
  local rowDepth=d/rows
  local length=woodFloor and 12 or 7
  for row=0,rows-1 do
   local z=-d/2+(row+.5)*rowDepth
   local left=-w/2
   local nextX=left+length*(row%3+1)/3
   while left<w/2-.01 do
    local right=math.min(w/2,nextX)
    local shade=floorColor:Lerp(rng:NextNumber()<.5 and palette.cream or palette.wood,rng:NextNumber(.015,.065))
    piece("FloorFinish",(left+right)/2,.012,z,right-left-.025,.024,rowDepth-.025,shade,
     woodFloor and Enum.Material.Wood or Enum.Material.SmoothPlastic,false)
    left=right;nextX=right+length
   end
  end
 end
 -- Open front and low side rails keep the playable room visible from the camera.
 for _,side in ipairs({-1,1}) do
  piece("SideSill",side*(w/2-.18),.21,0,.36,.42,d,wall,Enum.Material.Wood,true)
  piece("SillCap",side*(w/2-.18),.45,0,.48,.12,d,palette.brass,Enum.Material.Metal,false)
  piece("FrontThreshold",0,-.04,side*d/2,w,.12,.24,palette.brass,Enum.Material.Metal,false)
 end
 local bays=3
 local bay=w/bays
 for i=0,bays-1 do
  local x=-w/2+(i+.5)*bay
  local z=-d/2
  local opening=bay*.74
  local pier=(bay-opening)/2
  piece("Wainscot",x,1.05,z,bay,2.1,.72,wall,Enum.Material.Plaster,true)
  piece("Baseboard",x,.22,z+.38,bay,.38,.16,trim,Enum.Material.Wood,false)
  piece("Sill",x,2.12,z+.15,opening+.5,.23,1.02,palette.cream,Enum.Material.Marble,false)
  piece("Lintel",x,7.55,z,bay,1.05,.72,wall,Enum.Material.Plaster,true)
  for _,side in ipairs({-1,1}) do
   piece("Pier",x+side*(opening/2+pier/2),4.7,z,pier,5.15,.72,wall,Enum.Material.Plaster,true)
   piece("WindowFrame",x+side*opening/2,4.7,z+.21,.19,5.1,.35,trim,Enum.Material.Metal,false)
  end
  piece("WindowHead",x,7.01,z+.18,opening,.21,.38,trim,Enum.Material.Metal,false)
  piece("WindowMullion",x,4.7,z+.15,.13,4.8,.27,trim,Enum.Material.Metal,false)
  piece("WindowTransom",x,5.95,z+.16,opening,.12,.28,trim,Enum.Material.Metal,false)
  piece("Cornice",x,8.12,z,bay,.27,1.02,palette.cream,Enum.Material.Wood,false)
  if not archive then
   -- Framed inset panels sit below the windows.
   for panel=1,3 do
    local px=x+(panel-2)*bay/3
    piece("PanelFrame",px,1.13,z+.38,bay/3-.2,1.32,.12,palette.wood,Enum.Material.Wood,false)
    piece("PanelInset",px,1.13,z+.46,bay/3-.37,1.12,.08,wall,Enum.Material.Plaster,false)
   end
   local lampX=x+bay/2-pier/2
   piece("SconcePlate",lampX,4.7,z+.43,.5,1.25,.16,palette.brass,Enum.Material.Metal,false)
   piece("SconceShade",lampX,4.9,z+.71,.39,.88,.35,palette.cream,Enum.Material.Neon,false,Enum.PartType.Ball)
  end
 end
end
return buildArchitecture
