local part=require(script.Parent.Geometry).part

local function buildBoss(parent,position,info)
 local model=Instance.new("Model");model.Name="GrimeBoss";model.Parent=parent
 local body=part(model,"Body",position+Vector3.new(0,3.2,0),Vector3.new(6,6,5),info.color,Enum.PartType.Ball,nil,false);model.PrimaryPart=body
 local function detail(name,offset,size,color,shape,material)
  return part(model,name,body.Position+offset,size,color,shape,material,false)
 end
 for _,a in ipairs({-1,1}) do
  detail("Arm",Vector3.new(a*3.2,-.2,0),Vector3.new(2.5,3.5,2.5),info.color,Enum.PartType.Ball)
  detail("Eye",Vector3.new(a*1.05,.8,-2.25),Vector3.new(.8,.8,.45),0xffe299,Enum.PartType.Ball,Enum.Material.Neon)
  detail("Boot",Vector3.new(a*1.65,-2.8,0),Vector3.new(2,1.1,2.7),0x38495f)
 end
 
 detail("Mouth",Vector3.new(0,-.8,-2.45),Vector3.new(1.7,.28,.18),0x35445d)
 detail("Crown",Vector3.new(0,3.3,0),Vector3.new(2.4,.65,2.4),0xffd877,nil,Enum.Material.Metal)
 local V=Vector3.new
 local metal,glow,orb=Enum.Material.Metal,Enum.Material.Neon,Enum.PartType.Ball
 local ink,gold=0x23233e,0xffb844
 local function jewel(pos,size,c)
  return detail("Gem",pos,V(size,size,size),c,orb,glow)
 end
 for _,a in ipairs({-1,1}) do
  detail("Glove",V(a*3.6,-1,-.5),V(2.7,2.5,2.8),ink,orb,metal)
  detail("Cuff",V(a*3.45,.05,-.35),V(2.6,.48,2.6),gold,nil,metal)
  detail("Mask",V(a*1,.68,-2.19),V(2.1,1.68,.55),ink,orb)
  detail("Iris",V(a*.96,.66,-2.46),V(.42,.8,.24),0xfff5ac,orb,glow)
  local piece=detail("Brow",V(a,1.22,-2.59),V(1.85,.36,.25),ink);piece.CFrame*=CFrame.Angles(0,0,a*.3)
  detail("Fang",V(a*.58,-1,-2.45),V(.32,.48,.21),0xffffeb)
  if info.name=="Dust Titan" then
   for j=1,4 do detail("Mane",V(a*(1+j*.55),2.5-j*.38,.12),V(2,2,2),0xe2b27d,orb) end
  elseif info.name=="Slime Overlord" then
   for j=1,3 do jewel(V(a*(1.6+j*.43),2.1+j*.52,0),1.18-j*.24,0x9fff76) end
   detail("Drip",V(a*1.95,-1.65,-1.12),V(.72,2.7,.8),0x77e794,orb)
  elseif info.name=="Rust Golem" then
   detail("Pauldron",V(a*3.1,1,0),V(2.8,2.2,3.3),0x913f34,nil,metal)
   for j=-1,1 do jewel(V(a*3.1+j*.75,1,-1.68),.32,0xff9c35) end
  elseif info.name=="Neon Wraith" then
   for j=1,3 do
    local piece=detail("Fin",V(a*(2+j),2.5-j*.7,1),V(.45,4,1),j==2 and 0x67ffff or 0xde79ff,nil,glow);piece.CFrame*=CFrame.Angles(0,0,-a*.58)
   end
  else
   for j=1,5 do jewel(V(a*(2.5+j*.57),1+j*.26,math.sin(j)*2),j==4 and 1.2 or .43, j==4 and gold or 0x90f5ff) end
  end
 end
 for j=-1,1 do
  detail("Crest",V(j,3.94,0),V(.43,1.4-math.abs(j)*.4,.5),gold,nil,metal)
  jewel(V(j,4.64-math.abs(j)*.2,0),.48,0xfff09c)
 end
 jewel(V(0,3.36,-1.18),.61,0xff4764)
 local ring=part(parent,"BossWarning",position+Vector3.new(0,.15,0),Vector3.new(.09,info.radius*2,info.radius*2),0xf19b68,Enum.PartType.Cylinder,Enum.Material.Neon,false);ring.CFrame*=CFrame.Angles(0,0,math.pi/2);ring.Transparency=1
 return {model=model,body=body,ring=ring,position=position}
end
return buildBoss
