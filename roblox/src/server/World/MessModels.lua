local part=require(script.Parent.Geometry).part

local function build(model,position,kind,index,rare,stubborn,armored)
 local gold=0xe8ac38
 local colors={0x9b7963,0x66a7b8,0xd4bb90,0x445668}
 local base=armored and 0x455572 or rare and gold or stubborn and 0x735296 or colors[kind]
 local material=rare and Enum.Material.Neon or armored and Enum.Material.DiamondPlate or Enum.Material.SmoothPlastic
 local function piece(name,cf,size,c,mat,shape)
  local obj=part(model,name,position,size,c,shape,mat,false)
  obj.CFrame=CFrame.new(position)*cf
  obj.CastShadow=false
  return obj
 end
 local C,A=CFrame.new,CFrame.Angles
 local turn=A(0,index*2.399,0)
 local mesh
 if kind==1 or armored then
  -- Gathered sack with a twisted neck and a tied ribbon.
  mesh=piece("Sack",turn*C(0,.48,0),Vector3.new(1.12,.85,1.05),base,material,Enum.PartType.Ball)
  piece("Neck",turn*C(0,.9,0),Vector3.new(.32,.39,.32),base,material,Enum.PartType.Ball)
  piece("Tie",turn*C(0,1.05,0)*A(0,0,math.pi/2),Vector3.new(.12,.36,.36),0xe5b76e,Enum.Material.Metal,Enum.PartType.Cylinder)
  piece("Fold",turn*C(0,1.19,0)*A(.15,0,.2),Vector3.new(.38,.18,.28),base,material,Enum.PartType.Ball)
 elseif kind==2 then
  -- Bottle resting at an angle, with a neck, label and cap.
  local cf=turn*C(0,.52,0)*A(0,0,1.05)
  mesh=piece("Bottle",cf*A(0,0,math.pi/2),Vector3.new(.77,.49,.49),base,material,Enum.PartType.Cylinder)
  piece("Label",cf*A(0,0,math.pi/2),Vector3.new(.29,.505,.505),rare and gold or 0xe8dbc2,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
  piece("Neck",cf*C(0,.47,0)*A(0,0,math.pi/2),Vector3.new(.3,.23,.23),base,material,Enum.PartType.Cylinder)
  piece("Cap",cf*C(0,.65,0)*A(0,0,math.pi/2),Vector3.new(.15,.28,.28),0xe4d4b9,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
 elseif kind==3 then
  mesh=piece("Paper",turn*C(0,.22,0)*A(.09,0,.12),Vector3.new(1.06,.12,.78),base,material)
  piece("Fold",turn*C(.2,.31,.03)*A(.2,0,-.27),Vector3.new(.54,.08,.67),rare and gold or 0xf3e4c7,material)
  piece("Crease",turn*C(-.26,.29,0)*A(0,0,.18),Vector3.new(.08,.06,.72),base,material)
 else
  local cf=turn*C(0,.42,0)*A(0,0,math.pi/2)
  mesh=piece("Can",cf,Vector3.new(.68,.48,.48),base,material,Enum.PartType.Cylinder)
  for _,side in ipairs({-1,1}) do
   piece("CanRim",cf*C(side*.33,0,0),Vector3.new(.045,.5,.5),0xa9b3b8,Enum.Material.Metal,Enum.PartType.Cylinder)
  end
 end
 return mesh
end
return build
