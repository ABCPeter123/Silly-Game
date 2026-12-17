local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local World={}

local SCALE=3
local function color(hex) return Color3.fromRGB(bit32.extract(hex,16,8),bit32.extract(hex,8,8),bit32.extract(hex,0,8)) end
local function part(parent,name,pos,size,c,shape,material,collide)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=typeof(c)=="Color3" and c or color(c);p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.CanCollide=collide~=false;p.CanTouch=false;p.CanQuery=collide~=false;p.CastShadow=collide~=false;if shape then p.Shape=shape end;p.Parent=parent;return p
end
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
World.part=part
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
 local function cushion(dx,y,dz,ww,hh,dd,col)
  return b(dx,y,dz,ww,hh,dd,col,false,Enum.Material.Fabric)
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
  b(0,.19,0,3.42,.38,1.55,0x94775e,true,Enum.Material.Wood)
  b(0,.52,0,3.5,.45,1.6,c,true,Enum.Material.Fabric);b(0,.97,-.65,3.5,.82,.35,c,true,Enum.Material.Fabric)
  for _,a in ipairs({-1,1}) do b(a*1.55,.75,0,.36,.65,1.6,c,true,Enum.Material.Fabric) end
  for i=-1,1 do cushion(i,.8,.08,.94,.21,1.05,0xf5e9d6);local pillow=b(i,1.07,-.36,.62,.51,.24,i==0 and 0xd9ab70 or 0xf3d7ad,false,Enum.Material.Fabric);pillow.CFrame*=CFrame.Angles(-.16*flip,0,i*.12) end
 elseif kind=="bed" then b(0,.25,0,3.2,.5,4,0xb18a66);b(0,.72,0,3,.46,3.85,0xfff8ed);b(0,.99,.6,3,.2,2.6,c,false,Enum.Material.Fabric);b(0,1.10,.92,2.97,.045,.55,0xf5e4c9,false,Enum.Material.Fabric);b(0,1.15,-1.91,3.2,1.1,.2,0x94765e);for _,a in ipairs({-.7,.7}) do b(a,1,-1.25,1.18,.25,.8,0xffffff,false) end
 elseif kind=="table" or kind=="bench" then local bench=kind=="bench";local d=bench and .9 or 1.5;local h=bench and .6 or .85;b(0,h,0,2.7,.16,d,0xc09b73,true,Enum.Material.Wood);legs(2.7,d,h-.08);if bench then b(0,.94,-.38,2.7,.6,.14,c) else chair(0,-1.1);chair(0,1.1);cylinder(0,1.1,0,.17,.25,0xf8f1df,false);ball(0,1.28,0,.15,0x86bd8b) end
 elseif kind=="kitchen" or kind=="counter" then local w=kind=="kitchen" and 6.8 or 5;b(0,.5,0,w,1,1.3);b(0,1.04,0,w+.13,.13,1.4,0xf7eedc,true,Enum.Material.Marble);for i=0,4 do local dx=(i-2)*w/5;b(dx,.5,.68,w/5-.06,.78,.07,0xd9c5a6,false);b(dx,.74,.73,.26,.055,.06,0x647889,false) end;if kind=="kitchen" then b(-1.7,1.13,0,1.1,.06,.7,0x68899b,false);cylinder(-1.7,1.3,-.3,.06,.35,0xc1d0d5,false);b(1.6,1.12,0,1.25,.06,.8,0x384555,false);for _,a in ipairs({1.3,1.9}) do for _,f in ipairs({-.2,.2}) do cylinder(a,1.17,f,.16,.03,0x8795a2,false) end end else b(-1.25,1.35,0,.8,.5,.6,0x4a5d71,false);b(-1.25,1.35,.32,.65,.26,.03,0x81cfbf,false);for i=0,2 do cylinder(.5+i*.45,1.25,0,.15,.25,0xfff1dc,false) end end
 elseif kind=="tv" or kind=="desk" then b(0,.85,0,2.7,.15,1.3,0xd6bb94,true,Enum.Material.Wood);legs(2.7,1.3,.78);screen(-.3,1.48,-.25,kind=="tv" and 1.9 or 1.2,.75);b(-.3,1.03,-.25,.2,.25,.2,0x526778,false);b(-.3,.96,.25,.7,.05,.27,0xf4f2e8,false);if kind=="desk" then chair(0,1) end
 elseif kind=="shelf" then for _,a in ipairs({-1,1}) do b(a*1.05,1.1,0,.16,2.2,.75,c) end;for i=0,3 do b(0,.15+i*.58,0,2.25,.12,.73);for j=0,6 do b(-.8+j*.22,.4+i*.58,0,.17,.42+(j%2)*.09,.3,({0xe7a18c,0x93b5cc,0xe3c477})[j%3+1],false) end end
 elseif kind=="arcade" then b(0,.96,0,1.35,1.92,1.25);screen(0,1.5,.65,1.12,.75);b(0,2.05,0,1.35,.25,1.15,0xffd576,false);b(0,.95,.8,1.2,.13,.5,0x43516a);cylinder(-.3,1.1,.85,.06,.22,0xefd47d,false);ball(-.3,1.22,.85,.09,0xf28c92);for i=0,2 do cylinder(.12+i*.2,1.05,.86,.07,.055,0x80d8f5,false) end
 elseif kind=="airhockey" then b(0,.86,0,3.1,.15,1.7,0xf0f3ff);legs(3,1.6,.78);for _,a in ipairs({-1,1}) do b(a*1.45,.98,0,.14,.2,1.7,c);b(0,.98,a*.8,3.1,.2,.12,c) end;b(0,.96,0,.035,.02,1.4,0xe87c8e,false);cylinder(-.8,1.03,.2,.18,.15,0x75bde9,false);cylinder(.8,1.03,-.2,.18,.15,0xf18791,false)
 elseif kind=="car" then b(0,.48,0,2.8,.75,4.8);b(0,1.16,-.25,2.1,.75,2.5,0x4e7288);b(0,1.61,-.25,2.1,.15,1.85,c);for _,a in ipairs({-1,1}) do for _,f in ipairs({-1,1}) do local p=cylinder(a*1.38,.52,f*1.5,.48,.3,0x354152);p.CFrame*=CFrame.Angles(0,0,math.pi/2) end;b(a*.95,.65,2.42,.55,.2,.12,0xffedac,false,Enum.Material.Neon) end
 elseif kind=="tires" then for i=0,2 do cylinder(0,.18+i*.31,0,.65,.29,0x3d4856);cylinder(0,.34+i*.31,0,.35,.03,0x83919b,false) end
 elseif kind=="planter" or kind=="plant" then local large=kind=="planter";b(0,.28,0,large and 2.8 or .7,.55,large and 2.2 or .7,0xbd8d70);for i=0,(large and 5 or 2) do local dx=large and (i%3-1)*.82 or (i-1)*.13;local dz=large and (math.floor(i/3)-.5)*.8 or 0;cylinder(dx,.92,dz,.055,.7,0x75935e,false);ball(dx,1.24,dz,.31,0x68ad76);ball(dx+.13,1.48,dz,.15,({0xf4a2a5,0xf4d071,0xe2b8e8})[i%3+1]) end
 elseif kind=="fountain" then cylinder(0,.2,0,1.35,.3,0x9eafbd);cylinder(0,.4,0,1.13,.07,0x6dbdc9,false,Enum.Material.SmoothPlastic);cylinder(0,.76,0,.24,.75,0xc5d5df);local water=ball(0,1.35,0,.18,0xb1f3ff);if detail~=false then TweenService:Create(water,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=water.Position+Vector3.new(0,1,0)}):Play() end
 elseif kind=="treadmill" then b(0,.15,0,1.8,.3,3.3,0x697d8f);b(0,.34,0,1.5,.08,2.8,0x35495e);for i=0,6 do b(0,.39,-1.2+i*.4,1.4,.02,.04,0x758795,false) end;for _,a in ipairs({-1,1}) do b(a*.74,.9,-1.15,.13,1.2,.13,c) end;b(0,1.5,-1.12,1.65,.2,.4,0x91a6b6);b(0,1.62,-1.12,.75,.04,.29,0x93e2d5,false,Enum.Material.Neon)
 elseif kind=="weights" then b(0,.15,0,2.1,.25,1.3,0x68798c);for i=-1,1 do b(i*.66,.45,0,.12,.7,.13,0x7a8897);local bar=cylinder(i*.66,.8,0,.075,.65,0xaebdca);bar.CFrame*=CFrame.Angles(0,0,math.pi/2);for _,a in ipairs({-1,1}) do local disk=cylinder(i*.66+a*.25,.8,0,.22,.14,0x394c60);disk.CFrame*=CFrame.Angles(0,0,math.pi/2) end end
 elseif kind=="lounge" then b(0,.22,0,1.55,.44,3.2,0xb58b65);b(0,.48,.45,1.42,.2,2.1);local back=b(0,.72,-.97,1.42,.2,1.22);back.CFrame*=CFrame.Angles(-.36*flip,0,0);for i=0,4 do b(0,.59,-.3+i*.35,1.35,.025,.08,0xfff1d0,false) end
 elseif kind=="umbrella" then cylinder(0,.1,0,.65,.18,0xa79779);cylinder(0,1.55,0,.065,2.9,0xb3906d);cylinder(0,2.95,0,1.6,.25,c,false);ball(0,3.12,0,.14,0xffe7a9)
 elseif kind=="exhibit" then b(0,.28,0,2.2,.56,2.2,0xa7b5c8);local globe=ball(0,1.2,0,.53,c);local ring=cylinder(0,1.2,0,.77,.06,0xf1d58a,false);ring.CFrame*=CFrame.Angles(.35,0,0);if detail~=false then TweenService:Create(globe,TweenInfo.new(1.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=globe.Position+Vector3.new(0,.6,0)}):Play() end
 elseif kind=="rocket" then cylinder(0,1.25,0,.57,1.9,0xe7eff4);ball(0,2.26,0,.57,c);cylinder(0,.23,0,.72,.35,0x8397b7);ball(0,1.7,.52,.22,0x7bdcf3);for _,a in ipairs({-1,1}) do b(a*.62,.65,0,.22,.95,.6,c) end
 end
end
function World.build(parent,origin,h,remaining,archive)
 local root=Instance.new("Model");root.Name="Level_"..h.level;root:SetAttribute("Floor",h.level);root:SetAttribute("Archived",archive==true);root.Parent=parent
 local rng=Random.new(h.seed);local w,d=h.width,h.depth;local obs={};local dirt={}
 local palettes={
 home={0xe6c8a4,0xe9dfce,0xc9ddd7,0xe1d6eb},cafe={0xd9b9a0,0xf1e3d4,0xe6c8c4,0xe6d5b9},arcade={0x4b4566,0x5a5478,0x655c85,0x504d70},office={0xd0d9df,0xe7e9e7,0xbecdd9,0xd7e0e4},garage={0x89929a,0xa8aeb2,0x9ea4a5,0xb4b4ad},garden={0xc9dec0,0xdce8c9,0xe3c59c,0xc5d5b8},gym={0x7d8fa0,0xa7b6c5,0x97a7b6,0xbac5cd},hotel={0xe6d3b2,0xf0e3cc,0xd6c6b5,0xe4d3bd},beach={0xf0d9aa,0xe5ca96,0xb9d8d8,0xd1e6de},museum={0x9eaec4,0xd7e2ed,0xb9c6d8,0xcad6e4}}
 local floorColors=palettes[h.kind] or palettes.home
 -- One dominant surface with secondary zones instead of four unrelated flat colors.
 local dominant=floorColors[1];local secondary=floorColors[2]
 floorColors={dominant,dominant,secondary,secondary}
 local floorMaterial=({home=Enum.Material.WoodPlanks,cafe=Enum.Material.WoodPlanks,arcade=Enum.Material.Fabric,office=Enum.Material.Marble,garage=Enum.Material.Concrete,garden=Enum.Material.Slate,gym=Enum.Material.Rubber,hotel=Enum.Material.Marble,beach=Enum.Material.Sand,museum=Enum.Material.Marble})[h.kind] or Enum.Material.SmoothPlastic
 for ix=0,1 do for iz=0,1 do part(root,"Floor",origin+Vector3.new((ix-.5)*w*SCALE/2,-.5,(iz-.5)*d*SCALE/2),Vector3.new(w*SCALE/2,1,d*SCALE/2),floorColors[ix*2+iz+1],nil,floorMaterial) end end
 for _,a in ipairs({-1,1}) do part(root,"Rim",origin+Vector3.new(a*w*SCALE/2,.65,0),Vector3.new(.7,1.3,d*SCALE),h.color);part(root,"Rim",origin+Vector3.new(0,.65,a*d*SCALE/2),Vector3.new(w*SCALE,1.3,.7),h.color) end
 -- Architectural details use lightweight anchored primitives.
 local trim=0x293d50;local W,D=w*SCALE,d*SCALE
 part(root,"Slab",origin+Vector3.new(0,-1.15,0),Vector3.new(W+2,1.05,D+2),trim,nil,Enum.Material.Concrete)
 for _,a in ipairs({-1,1}) do
  -- Open railings avoid expensive layers of transparent glass and preserve sightlines.
  for _,fraction in ipairs({-.33,0,.33}) do
   part(root,"RailPost",origin+Vector3.new(a*W/2,2.15,fraction*D),Vector3.new(.28,2.8,.28),trim,nil,Enum.Material.Metal,false)
   part(root,"RailPost",origin+Vector3.new(fraction*W,2.15,a*D/2),Vector3.new(.28,2.8,.28),trim,nil,Enum.Material.Metal,false)
  end
  part(root,"RailCap",origin+Vector3.new(a*W/2,3.65,0),Vector3.new(.5,.25,D),trim,nil,Enum.Material.Metal,false)
  part(root,"RailCap",origin+Vector3.new(0,3.65,a*D/2),Vector3.new(W,.25,.5),trim,nil,Enum.Material.Metal,false)
  for _,z in ipairs({-D/2,D/2}) do part(root,"CornerColumn",origin+Vector3.new(a*W/2,4,z),Vector3.new(1.1,8,1.1),trim,nil,Enum.Material.Metal,false) end
 end
 -- Patterned flooring and rugs. Thin strips avoid z-fighting.
 for i=-2,2 do
  part(root,"FloorInlay",origin+Vector3.new(i*W/6,.022,0),Vector3.new(.065,.035,D-2),0xc0b8a5,nil,nil,false)
 end
 for _,z in ipairs({-D/4,D/4}) do
  part(root,"AccentRug",origin+Vector3.new(0,.035,z),Vector3.new(13,.055,8),h.accent,nil,Enum.Material.Fabric,false)
  part(root,"RugInset",origin+Vector3.new(0,.067,z),Vector3.new(12,.02,7),Color3.fromRGB(244,232,210):Lerp(color(h.accent),.45),nil,Enum.Material.Fabric,false)
 end
 -- Short open walls preserve the overhead camera and native avatar movement.
 -- Tall picture windows built into real openings, not glass stuck on an opaque wall.
 local wallColor=color(h.color):Lerp(Color3.fromRGB(247,239,223),.42)
 for i=-1,1 do
  local x=i*W/3;local span=W/3;local window=math.min(15,span*.69);local side=(span-window)/2
  part(root,"WallBase",origin+Vector3.new(x,1.05,-D/2),Vector3.new(span,2.1,.65),wallColor,nil,Enum.Material.SmoothPlastic)
  part(root,"WallHeader",origin+Vector3.new(x,6.75,-D/2),Vector3.new(span,1.0,.65),wallColor,nil,Enum.Material.Plaster)
  for _,a in ipairs({-1,1}) do
   part(root,"WallPier",origin+Vector3.new(x+a*(window/2+side/2),4.15,-D/2),Vector3.new(side,4.15,.65),wallColor,nil,Enum.Material.Plaster)
   part(root,"WindowJamb",origin+Vector3.new(x+a*window/2,4.15,-D/2+.18),Vector3.new(.25,4.3,.85),trim,nil,Enum.Material.Metal,false)
  end
  part(root,"WindowSill",origin+Vector3.new(x,2.16,-D/2+.25),Vector3.new(window+.4,.25,1.05),0xe6ddc9,nil,Enum.Material.Marble,false)
  part(root,"WindowLintel",origin+Vector3.new(x,6.19,-D/2+.1),Vector3.new(window,.28,.9),trim,nil,Enum.Material.Metal,false)
  part(root,"WindowMullion",origin+Vector3.new(x,4.15,-D/2),Vector3.new(.25,4.0,.6),trim,nil,Enum.Material.Metal,false)
 end
 local mx=h.tier%2==1 and -1 or 1;local mz=math.floor(h.tier/2)%2==1 and -1 or 1
 local function add(kind,x,z)
  local f=footprints[kind];table.insert(obs,{x=x,z=z,w=f[1],d=f[2]});props(root,origin,x,z,kind,h.accent,mz,not archive)
 end
 for _,p in ipairs(plans[h.kind]) do local jitter=h.tier>0 and rng:NextNumber(-.18,.18) or 0;add(p[1],(p[2]+jitter)*mx*w/24,(p[3]+jitter)*mz*d/18) end
 local function blocked(x,z,pad)
  if math.abs(x)>w/2-.4-pad or math.abs(z)>d/2-.4-pad then return true end
  for _,o in ipairs(obs) do if math.abs(x-o.x)<o.w/2+pad and math.abs(z-o.z)<o.d/2+pad then return true end end;return false
 end
 for _,x in ipairs({-w/2+1.5,w/2-1.5}) do for _,z in ipairs({-d/2+1.7,d/2-1.7}) do if not blocked(x,z,.6) then add("plant",x,z) end end end
 -- A restrained finish pass. Decorations are visual only and never consume the gameplay RNG.
 local function decor(name,x,y,z,ww,hh,dd,col,mat)
  local p=part(root,name,origin+Vector3.new(x,y,z),Vector3.new(ww,hh,dd),col,nil,mat,false);if name=="SideBaseboard" or name=="SideCap" then p:SetAttribute("OptionalArt",true) end;return p
 end
 for _,a in ipairs({-1,1}) do
  decor("BrassBelt",a*(W/2+.3),-.85,0,.26,.23,D+1.5,0xc8a46c,Enum.Material.Metal)
  decor("BrassBelt",0,-.85,a*(D/2+.3),W+1.5,.23,.26,0xc8a46c,Enum.Material.Metal)
 end
 -- Side architectural frame gives depth to the cutaway, leaving the front open.
 for _,a in ipairs({-1,1}) do
  decor("SideBaseboard",a*(W/2-.28),.38,0,.26,.55,D,0xf3e9d8,Enum.Material.Wood)
  decor("SideCap",a*(W/2-.2),6.9,-D*.32,.5,.3,D*.34,trim,Enum.Material.Metal)
 end
 if not archive then
  -- Two warm practical lamps per room; no shadow-casting local lights.
  for _,a in ipairs({-1,1}) do
   local lamp=decor("Sconce",a*W*.17,5.15,-D/2+.65,1.05,1.7,.48,0xffdfad,Enum.Material.Neon)
   local light=Instance.new("PointLight");light.Name="ArtFill";light.Color=Color3.fromRGB(255,214,164);light.Brightness=.65;light.Range=17;light.Shadows=false;light.Parent=lamp
  end
 end
 -- Archive rooms retain the original deterministic furniture arrangement, without dirt, lights or interactive objects.
 if archive then
  for _,obj in ipairs(root:GetDescendants()) do if obj:IsA("BasePart") then obj.CastShadow=false;obj.CanCollide=false;obj.CanQuery=false;if obj:GetAttribute("ArchiveDetail") then obj:Destroy() end end end
  return {root=root,origin=origin,width=W,depth=D}
 end
 -- Premium stylized interior details, no new dynamic lights.
 for _,a in ipairs({-1,1}) do
  part(root,"FacadeTrim",origin+Vector3.new(a*(W/2+.2),-.78,0),Vector3.new(.36,.24,D+1.5),0xe7c895,nil,Enum.Material.Metal,false)
  part(root,"FacadeTrim",origin+Vector3.new(0,-.78,a*(D/2+.2)),Vector3.new(W+1.5,.24,.36),0xe7c895,nil,Enum.Material.Metal,false)
 end
 for i=-1,1 do
  local x=i*W/3
  part(root,"WallPanel",origin+Vector3.new(x+W/7,3.6,-D/2+.45),Vector3.new(3.1,3.4,.22),h.accent,nil,Enum.Material.SmoothPlastic,false)
  part(root,"PanelInset",origin+Vector3.new(x+W/7,3.6,-D/2+.59),Vector3.new(2.65,2.9,.06),0xf0e7d9,nil,nil,false)
 end
 -- Architectural lighting, acoustic panels and decorative artwork do not alter the dirt RNG.
 for i=-1,1 do
  local x=i*W/3
  part(root,"WallTrim",origin+Vector3.new(x,6.65,-D/2+.3),Vector3.new(W/3-.3,.26,.55),0xf8e9d0,nil,nil,false)
  part(root,"WallSconce",origin+Vector3.new(x+W/10,4.75,-D/2+.65),Vector3.new(.7,1.6,.45),0xffe7ae,nil,Enum.Material.Neon,false)
 end
 for _,z in ipairs({-D*.19,D*.19}) do
  part(root,"RugBorder",origin+Vector3.new(0,.06,z),Vector3.new(12,.04,.15),0xf5e7cc,nil,nil,false)
 end
 local armorRng=Random.new(h.seed+517)
 local points={};for i=1,h.count do
  local x,z,found;for _=1,1000 do x=rng:NextNumber(-w/2+1,w/2-1);z=rng:NextNumber(-d/2+1,d/2-1);found=not blocked(x,z,.65);if found then for _,p in ipairs(points) do if (x-p[1])^2+(z-p[2])^2<.72^2 then found=false;break end end end;if found then break end end
  local hp=h.hp*rng:NextNumber(.75,1.25);local kind=rng:NextInteger(1,4)
  local rare=(i%13==0);local stubborn=(i%7==0 and not rare)
  if found then
   table.insert(points,{x,z});local left=remaining and remaining[i];if type(left)~="number" or left<0 then left=hp end;left=math.clamp(left,0,hp)
   local position=origin+Vector3.new(x*SCALE,.15,z*SCALE);local model=Instance.new("Model");model.Name="Mess_"..i;model.Parent=root
   local stain=part(model,"Stain",position,Vector3.new(.07,2.35,2.35),0x9b765b,Enum.PartType.Cylinder,nil,false);stain.CFrame*=CFrame.Angles(0,0,math.pi/2)
   local mesh=part(model,"Trash",position+Vector3.new(0,.55,0),kind==2 and Vector3.new(.8,1.2,.8) or Vector3.new(1.25,.85,1.1),({0x947657,0x75abe8,0xffe6ba,0x48596a})[kind],(kind==1 or kind==4) and Enum.PartType.Ball or nil,kind==3 and Enum.Material.Fabric or Enum.Material.SmoothPlastic,false)
   if rare then
    local tag=Instance.new("BillboardGui");tag.Name="GoldTag";tag.Size=UDim2.fromOffset(75,22);tag.StudsOffset=Vector3.new(0,1.65,0);tag.MaxDistance=36;tag.AlwaysOnTop=false;tag.Parent=mesh
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="4x CASH";label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextColor3=Color3.fromRGB(255,218,83);label.TextStrokeTransparency=.25;label.Parent=tag
    mesh.Color=Color3.fromRGB(255,200,60);mesh.Material=Enum.Material.Neon
    -- Neon gold needs no dynamic point light.
   elseif stubborn then mesh.Color=Color3.fromRGB(115,82,150);mesh.Material=Enum.Material.Slate end
   if kind==2 then
    local cap=part(model,"BottleCap",mesh.Position+Vector3.new(0,.69,0),Vector3.new(.48,.25,.48),0xf4f5fa,nil,nil,false)
   elseif kind==3 then
    mesh.CFrame*=CFrame.Angles(0,i*.71,.2);part(model,"Paper",mesh.Position+Vector3.new(.45,-.15,.1),Vector3.new(.9,.14,.8),0xfff4d6,nil,nil,false)
   elseif kind==4 then
    part(model,"BagTie",mesh.Position+Vector3.new(0,.58,0),Vector3.new(.3,.3,.3),0x344356,nil,nil,false)
   end
   local armored=not rare and not stubborn and armorRng:NextNumber()<Economy.armor(h.level)
   if armored then
    stain.Color=color(0xf25c49)
    mesh.Material=Enum.Material.DiamondPlate
    mesh.Color=color(0x455572)
    local band=part(model,"Armor",position+Vector3.new(0,.62,0),Vector3.new(.18,1.55,1.55),0xff8654,Enum.PartType.Cylinder,Enum.Material.Neon,false)
    band.CFrame*=CFrame.Angles(0,0,math.pi/2)
   elseif not rare then
    stain.Color=color(stubborn and 0x6e4497 or ({0xa36c42,0x468fac,0xcb9869,0x53546b})[kind])
   end
   stain.Transparency=.22
   model:SetAttribute("Gold",rare)
   if left<=0 then model:Destroy() end
   dirt[i]={hp=left,max=hp,position=position,model=left>0 and model or nil,mesh=mesh,rare=rare,stubborn=stubborn,armored=armored,baseSize=mesh.Size,lastVisual=left/hp}
  else dirt[i]={hp=0,max=hp,position=origin} end
 end
 local sx,sz=0,d/2-1.7;for _=1,150 do if not blocked(sx,sz,.75) then break end;sx=rng:NextNumber(-w/2+1,w/2-1);sz=rng:NextNumber(-d/2+1,d/2-1) end
 -- Lift access and a physical floor-number sign.
 local liftPos=origin+Vector3.new(0,.25,D/2-2.4)
 local lift=part(root,"LiftPad",liftPos,Vector3.new(8,.5,4),0x51c5a2,nil,Enum.Material.Neon,false)
 for _,a in ipairs({-1,1}) do part(root,"LiftFrame",liftPos+Vector3.new(a*4.1,3,1.6),Vector3.new(.65,6,.65),0x334e65,nil,Enum.Material.Metal,false) end
 part(root,"LiftHeader",liftPos+Vector3.new(0,6.1,1.6),Vector3.new(8.8,.45,.65),0x334e65,nil,Enum.Material.Metal,false)
 local lamp=part(root,"LiftLight",liftPos+Vector3.new(0,5.7,1.6),Vector3.new(7,.16,.4),0x80f6ce,nil,Enum.Material.Neon,false)
 local sign=part(root,"LiftSign",liftPos+Vector3.new(0,3,1.8),Vector3.new(7,2,.3),0x243b55,nil,nil,false)
 local board=Instance.new("SurfaceGui");board.Face=Enum.NormalId.Front;board.LightInfluence=0;board.MaxDistance=95;board.CanvasSize=Vector2.new(420,120);board.Parent=sign
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.Font=Enum.Font.GothamBold;text.TextScaled=true;text.TextColor3=Color3.new(1,1,1);text.Text="FLOOR "..h.level; text.Parent=board
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Ascend";prompt.ObjectText="Elevator";prompt.KeyboardKeyCode=Enum.KeyCode.F;prompt.HoldDuration=0;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Enabled=false;prompt.Parent=lift
 return {root=root,dirt=dirt,spawn=origin+Vector3.new(sx*SCALE,5,sz*SCALE),origin=origin,width=w*SCALE,depth=d*SCALE,lift=lift,prompt=prompt}
end
function World.progress(d)
 if d.model and d.mesh then local ratio=math.clamp(d.hp/d.max,0,1);if math.abs(ratio-(d.lastVisual or 1))>=.12 then d.lastVisual=ratio;d.mesh.Size=d.baseSize*(.35+.65*ratio) end end
end
function World.clean(d)
 if not d.model then return end
 -- Cleaning particles are client-local. No temporary replicated instances.
 d.model:Destroy();d.model=nil
end
function World.sweep(parent,position,radius)
 local p=part(parent,"SweepWave",position+Vector3.new(0,.3,0),Vector3.new(.1,1,1),0x73f2dd,Enum.PartType.Cylinder,Enum.Material.Neon,false);p.CFrame*=CFrame.Angles(0,0,math.pi/2);p.Transparency=.6
 TweenService:Create(p,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(.1,radius*2,radius*2),Transparency=1}):Play();Debris:AddItem(p,.5)
end
function World.boss(parent,position,info)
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
function World.robot(parent,position)
 local p=part(parent,"RobotVacuum",position,Vector3.new(.7,2.5,2.5),0x6576ed,Enum.PartType.Cylinder,nil,false);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p
end
return World
