local buildElevator=require(script.Elevator)
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local World={}

local SCALE=3
local geometry=require(script.Geometry)
local part,color=geometry.part,geometry.color
local furniture=require(script.Furniture)
local plans,footprints,props=furniture.plans,furniture.footprints,furniture.place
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
 local lift,prompt=buildElevator(root,origin+Vector3.new(0,.25,D/2-2.4),h.level)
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
World.boss=require(script.BossModel)
function World.robot(parent,position)
 local p=part(parent,"RobotVacuum",position,Vector3.new(.7,2.5,2.5),0x6576ed,Enum.PartType.Cylinder,nil,false);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p
end
return World
