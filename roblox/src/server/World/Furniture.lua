local TweenService=game:GetService("TweenService")
local geometry=require(script.Parent.Geometry)
local part,color=geometry.part,geometry.color
local SCALE=3

local plans={
 home={{"sofa",-7,-6},{"table",-7,-3},{"kitchen",5,-7},{"bed",-8,4},{"table",7,4},{"tv",-3,-6}},
 cafe={{"counter",-6,-6},{"table",5,-5},{"table",8,2},{"table",-6,3},{"table",0,5},{"shelf",8,-7}},
 arcade={{"arcade",-9,-6},{"arcade",-6,-6},{"arcade",-3,-6},{"arcade",3,-6},{"arcade",6,-6},{"arcade",9,-6},{"airhockey",-6,3},{"airhockey",6,3}},
 office={{"desk",-7,-4},{"desk",-7,2},{"desk",6,-4},{"desk",6,2},{"shelf",-9,-7},{"shelf",8,-7},{"sofa",0,6}},
 garage={{"car",-6,1},{"car",5,1},{"counter",-6,-6},{"counter",6,-6},{"tires",9,5},{"tires",-9,5}},
 garden={{"planter",-7,-4},{"planter",-7,2},{"planter",6,-4},{"planter",6,2},{"fountain",0,0},{"bench",0,6}},
 gym={{"treadmill",-8,-4},{"treadmill",-4,-4},{"treadmill",0,-4},{"weights",6,-5},{"weights",8,3},{"weights",-7,4},{"bench",2,5}},
 hotel={{"bed",-7,-4},{"bed",7,-4},{"sofa",-7,5},{"sofa",7,5},{"counter",0,-7},{"table",0,3}},
 beach={{"lounge",-7,-4},{"lounge",-7,2},{"lounge",6,-4},{"lounge",6,2},{"counter",0,-7},{"table",0,4},{"umbrella",9,6},{"umbrella",-9,6}},
 museum={{"exhibit",-7,-4},{"exhibit",7,-4},{"exhibit",-7,3},{"exhibit",7,3},{"rocket",0,-5},{"bench",0,5}}
}
local footprints={sofa={3.5,1.7},table={2.8,2.8},kitchen={6.8,1.4},bed={3.2,4},tv={2.2,1},counter={5,1.5},shelf={2.3,1},arcade={1.4,1.5},airhockey={3.2,1.8},desk={3,2.5},car={3.3,5.2},tires={1.5,1.5},planter={2.8,2.2},fountain={2.8,2.8},bench={2.8,1},treadmill={1.8,3.3},weights={2.2,1.5},lounge={1.6,3.2},umbrella={1.4,1.4},exhibit={2.2,2.2},rocket={2.3,2.3},plant={.8,.8}}
local fabrics={sofa=true,bed=true,bench=true,lounge=true}
local woods={table=true,desk=true,shelf=true,kitchen=true,counter=true}
local function props(parent,origin,x,z,kind,c,flip,detail)
 local function b(dx,y,dz,w,h,d,hex,solid,material)
  local mat=material
  if not mat then
   if fabrics[kind] and (hex==nil or hex==0xffeed9 or hex==0xf3d7ad or hex==0xfff8ed or hex==0xffffff) then mat=Enum.Material.Fabric
   elseif woods[kind] and (hex==0xc09b73 or hex==0xd6bb94 or hex==0x9b806a or hex==0x997a64 or kind=="shelf") then mat=Enum.Material.Wood
   elseif kind=="car" and solid~=false then mat=Enum.Material.SmoothPlastic
   elseif kind=="weights" or kind=="treadmill" then mat=Enum.Material.Metal end
  end
  local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(w,h,d)*SCALE,hex or c,nil,mat,solid)
  if detail==false then p.CastShadow=false;p.CanCollide=false;p.CanQuery=false end
  if solid==false and h<.12 then p.CastShadow=false end
  local minDim=math.min(w,h,d);local maxDim=math.max(w,h,d)
  if detail~=false and minDim>=.18 and maxDim/minDim<=8 and (mat==Enum.Material.Fabric or kind=="arcade" or kind=="car") then p:SetAttribute("ArtBevel",true) end
  if solid==false and (minDim<.14 or maxDim<.38) then if detail==false then p:SetAttribute("ArchiveDetail",true) else p:SetAttribute("OptionalArt",true) end end
  return p
 end
 local function ball(dx,y,dz,r,hex) return part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.one*r*2*SCALE,hex or c,Enum.PartType.Ball,nil,false) end
 -- Upholstery uses a central seat and rounded end caps. These are shared primitive shapes,
 -- with shadows restricted to the main collision bodies.
 local function oval(dx,y,dz,ww,hh,dd,col,material)
  local shape=ball(dx,y,dz,.5,col)
  shape.Size=Vector3.new(ww,hh,dd)*SCALE
  shape.Material=material or Enum.Material.Fabric
  return shape
 end
 local function cushion(dx,y,dz,ww,hh,dd,col)
  -- Soft silhouettes use built-in smooth geometry on every device.
  return oval(dx,y,dz,ww,hh,dd,col,Enum.Material.Fabric)
 end
 local function cylinder(dx,y,dz,r,h,hex,solid) local p=part(parent,kind,origin+Vector3.new((x+dx)*SCALE,y*SCALE,(z+dz*flip)*SCALE),Vector3.new(h,r*2,r*2)*SCALE,hex or c,Enum.PartType.Cylinder,nil,solid);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p end
 local function legs(w,d,h) for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do b(a*(w/2-.15),h/2,f*(d/2-.15),.13,h,.13,0x9b806a,false) end end end
 local function screen(dx,y,dz,w,h)
  b(dx,y,dz,w,h,.13,0x26354b,false)
  b(dx,y,dz+.08,w*.87,h*.8,.04,0x315d77,false,Enum.Material.SmoothPlastic)
  b(dx-w*.11,y+h*.13,dz+.105,w*.55,h*.055,.015,0x9ce4eb,false,Enum.Material.Neon)
  if detail~=false then b(dx-w*.19,y-h*.04,dz+.106,w*.39,h*.045,.016,0x7eabc5,false);b(dx+w*.15,y-h*.16,dz+.106,w*.3,h*.045,.016,0xf4c879,false) end
 end
 local function chair(dx,dz) b(dx,.5,dz,.65,.15,.65,c,false);b(dx,.85,dz-.29,.65,.7,.12,c,false);for _,a in ipairs({-.23,.23}) do for _,f in ipairs({-.23,.23}) do b(dx+a,.23,dz+f,.09,.46,.09,0x997a64,false) end end end
 if kind=="sofa" then
  local base=b(0,.46,0,3.05,.55,1.34,0x243f42,true,Enum.Material.Fabric)
  base.Transparency=1
  oval(0,.4,0,3.5,.65,1.65,c)
  for _,side in ipairs({-1,1}) do
   oval(side*1.48,.78,0,.58,.95,1.78,c)
   cylinder(side*1.15,.12,.45,.075,.24,0xb99a68,false)
   cylinder(side*1.15,.12,-.45,.075,.24,0xb99a68,false)
  end
  for i=-1,1 do
   cushion(i*.96,.72,.12,1.04,.32,1.22,0xf4e7ce)
   local back=cushion(i*.97,1.12,-.56,1.17,.92,.5,c)
   back.CFrame*=CFrame.Angles(-.16*flip,0,0)
   if i~=0 then
    local pillow=cushion(i*.99,1.05,-.12,.59,.56,.25,i==1 and 0xd97b54 or 0xe4b965)
    pillow.CFrame*=CFrame.Angles(-.24*flip,0,i*.22)
   end
  end
 elseif kind=="bed" then
  b(0,.25,0,3.12,.45,3.88,0x80624d,true,Enum.Material.Wood)
  oval(0,.66,0,3.12,.65,3.94,0xfff4e2)
  oval(0,.91,.55,3.16,.35,2.85,c)
  for i=-3,3 do cushion(i*.43,1.28,-1.79,.52,1.49,.38,0xb9957c) end
  for _,side in ipairs({-1,1}) do
   cushion(side*.7,.97,-1.2,1.27,.37,.87,0xfff9ea)
   cushion(side*.7,1.11,-.83,.65,.38,.33,0xe6b578)
  end
  cushion(0,1.04,1.05,3.14,.12,.58,0xf8ddab)
 elseif kind=="table" then
  cylinder(0,.84,0,1.01,.16,0xead1ab,true)
  cylinder(0,.4,0,.18,.72,0xa27a52,true)
  cylinder(0,.08,0,.54,.12,0x51433a,false)
  for _,side in ipairs({-1,1}) do
   local zpos=side*1.15
   cushion(0,.51,zpos,.88,.23,.77,c)
   local back=oval(0,.86,zpos+side*.28,.9,.86,.23,c)
   back.CFrame*=CFrame.Angles(side*.15*flip,0,0)
   for _,leg in ipairs({-1,1}) do
    cylinder(leg*.25,.25,zpos,.045,.45,0x816349,false)
   end
  end
  cylinder(0,1.03,0,.16,.22,0xf7efda,false)
  for i=1,3 do
   local leaf=oval(math.sin(i*2.1)*.12,1.27,math.cos(i*2.1)*.12,.17,.45,.08,0x67936a,Enum.Material.SmoothPlastic)
   leaf.CFrame*=CFrame.Angles(.35,i*2.1,.25)
  end
 elseif kind=="bench" then
  for i=-2,2 do b(0,.65,i*.16,2.7,.12,.13,0xba9469,true,Enum.Material.Wood) end
  legs(2.7,.9,.59)
  for i=0,2 do b(0,.87+i*.18,-.39,2.7,.13,.1,0xba9469,false,Enum.Material.Wood) end
 elseif kind=="kitchen" or kind=="counter" then local w=kind=="kitchen" and 6.8 or 5;b(0,.5,0,w,1,1.3);b(0,1.04,0,w+.13,.13,1.4,0xf7eedc,true,Enum.Material.Marble);for i=0,4 do local dx=(i-2)*w/5;b(dx,.5,.68,w/5-.06,.78,.07,0xd9c5a6,false);b(dx,.74,.73,.26,.055,.06,0x647889,false) end;if kind=="kitchen" then b(-1.7,1.13,0,1.1,.06,.7,0x68899b,false);cylinder(-1.7,1.3,-.3,.06,.35,0xc1d0d5,false);b(1.6,1.12,0,1.25,.06,.8,0x384555,false);for _,a in ipairs({1.3,1.9}) do for _,f in ipairs({-.2,.2}) do cylinder(a,1.17,f,.16,.03,0x8795a2,false) end end else b(-1.25,1.35,0,.8,.5,.6,0x4a5d71,false);b(-1.25,1.35,.32,.65,.26,.03,0x81cfbf,false);for i=0,2 do cylinder(.5+i*.45,1.25,0,.15,.25,0xfff1dc,false) end end
 elseif kind=="tv" or kind=="desk" then b(0,.85,0,2.7,.15,1.3,0xd6bb94,true,Enum.Material.Wood);legs(2.7,1.3,.78);screen(-.3,1.48,-.25,kind=="tv" and 1.9 or 1.2,.75);b(-.3,1.03,-.25,.2,.25,.2,0x526778,false);b(-.3,.96,.25,.7,.05,.27,0xf4f2e8,false);if kind=="desk" then chair(0,1) end
 elseif kind=="shelf" then for _,a in ipairs({-1,1}) do b(a*1.05,1.1,0,.16,2.2,.75,c) end;for i=0,3 do b(0,.15+i*.58,0,2.25,.12,.73);for j=0,6 do b(-.8+j*.22,.4+i*.58,0,.17,.42+(j%2)*.09,.3,({0xe7a18c,0x93b5cc,0xe3c477})[j%3+1],false) end end
 elseif kind=="arcade" then b(0,.96,0,1.35,1.92,1.25);screen(0,1.5,.65,1.12,.75);b(0,2.05,0,1.35,.25,1.15,0xffd576,false);b(0,.95,.8,1.2,.13,.5,0x43516a);cylinder(-.3,1.1,.85,.06,.22,0xefd47d,false);ball(-.3,1.22,.85,.09,0xf28c92);for i=0,2 do cylinder(.12+i*.2,1.05,.86,.07,.055,0x80d8f5,false) end
 elseif kind=="airhockey" then b(0,.86,0,3.1,.15,1.7,0xf0f3ff);legs(3,1.6,.78);for _,a in ipairs({-1,1}) do b(a*1.45,.98,0,.14,.2,1.7,c);b(0,.98,a*.8,3.1,.2,.12,c) end;b(0,.96,0,.035,.02,1.4,0xe87c8e,false);cylinder(-.8,1.03,.2,.18,.15,0x75bde9,false);cylinder(.8,1.03,-.2,.18,.15,0xf18791,false)
 elseif kind=="car" then b(0,.48,0,2.8,.75,4.8);b(0,1.16,-.25,2.1,.75,2.5,0x4e7288);b(0,1.61,-.25,2.1,.15,1.85,c);for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do local p=cylinder(a*1.38,.52,f*1.5,.48,.3,0x354152);p.CFrame*=CFrame.Angles(0,0,math.pi/2) end;b(a*.95,.65,2.42,.55,.2,.12,0xffedac,false,Enum.Material.Neon) end
 elseif kind=="tires" then for i=0,2 do cylinder(0,.18+i*.31,0,.65,.29,0x3d4856);cylinder(0,.34+i*.31,0,.35,.03,0x83919b,false) end
 elseif kind=="planter" or kind=="plant" then
  local large=kind=="planter"
  if large then
   b(0,.27,0,2.7,.54,2.1,0xb78668,true,Enum.Material.Wood)
   b(0,.55,0,2.48,.05,1.88,0x48392e,false,Enum.Material.Ground)
  else
   cylinder(0,.3,0,.34,.6,0xd4b59b,true)
   cylinder(0,.6,0,.36,.08,0xe9ceb2,false)
   cylinder(0,.645,0,.29,.025,0x49372e,false)
  end
  for stem=1,(large and 5 or 3) do
   local angle=stem*2.399
   local dx=large and math.sin(angle)*.75 or math.sin(angle)*.1
   local dz=large and math.cos(angle)*.58 or math.cos(angle)*.1
   local height=.95+(stem%3)*.17
   cylinder(dx,height*.5+.45,dz,.025,height-.5,0x547044,false)
   for branch=1,3 do
    local theta=angle+branch*2.1
    local leaf=oval(dx+math.sin(theta)*.2,height-branch*.12,dz+math.cos(theta)*.2,.22,.65,.09,branch%2==0 and 0x769e62 or 0x3f785c,Enum.Material.SmoothPlastic)
    leaf.CFrame*=CFrame.Angles(.65,theta,.4)
   end
  end
 elseif kind=="fountain" then cylinder(0,.2,0,1.35,.3,0x9eafbd);cylinder(0,.4,0,1.13,.07,0x6dbdc9,false,Enum.Material.SmoothPlastic);cylinder(0,.76,0,.24,.75,0xc5d5df);local water=ball(0,1.35,0,.18,0xb1f3ff);if detail~=false then TweenService:Create(water,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=water.Position+Vector3.new(0,1,0)}):Play() end
 elseif kind=="treadmill" then b(0,.15,0,1.8,.3,3.3,0x697d8f);b(0,.34,0,1.5,.08,2.8,0x35495e);for i=0,6 do b(0,.39,-1.2+i*.4,1.4,.02,.04,0x758795,false) end;for _,a in ipairs({-1,1}) do b(a*.74,.9,-1.15,.13,1.2,.13,c) end;b(0,1.5,-1.12,1.65,.2,.4,0x91a6b6);b(0,1.62,-1.12,.75,.04,.29,0x93e2d5,false,Enum.Material.Neon)
 elseif kind=="weights" then b(0,.15,0,2.1,.25,1.3,0x68798c);for i=-1,1 do b(i*.66,.45,0,.12,.7,.13,0x7a8897);local bar=cylinder(i*.66,.8,0,.075,.65,0xaebdca);bar.CFrame*=CFrame.Angles(0,0,math.pi/2);for _,a in ipairs({-1,1}) do local disk=cylinder(i*.66+a*.25,.8,0,.22,.14,0x394c60);disk.CFrame*=CFrame.Angles(0,0,math.pi/2) end end
 elseif kind=="lounge" then b(0,.22,0,1.55,.44,3.2,0xb58b65);b(0,.48,.45,1.42,.2,2.1);local back=b(0,.72,-.97,1.42,.2,1.22);back.CFrame*=CFrame.Angles(-.36*flip,0,0);for i=0,4 do b(0,.59,-.3+i*.35,1.35,.025,.08,0xfff1d0,false) end
 elseif kind=="umbrella" then cylinder(0,.1,0,.65,.18,0xa79779);cylinder(0,1.55,0,.065,2.9,0xb3906d);cylinder(0,2.95,0,1.6,.25,c,false);ball(0,3.12,0,.14,0xffe7a9)
 elseif kind=="exhibit" then b(0,.28,0,2.2,.56,2.2,0xa7b5c8);local globe=ball(0,1.2,0,.53,c);local ring=cylinder(0,1.2,0,.77,.06,0xf1d58a,false);ring.CFrame*=CFrame.Angles(.35,0,0);if detail~=false then TweenService:Create(globe,TweenInfo.new(1.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=globe.Position+Vector3.new(0,.6,0)}):Play() end
 elseif kind=="rocket" then cylinder(0,1.25,0,.57,1.9,0xe7eff4);ball(0,2.26,0,.57,c);cylinder(0,.23,0,.72,.35,0x8397b7);ball(0,1.7,.52,.22,0x7bdcf3);for _,a in ipairs({-1,1}) do b(a*.62,.65,0,.22,.95,.6,c) end
 end
end
return {plans=plans,footprints=footprints,place=props}
