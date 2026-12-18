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
 local W,D=w*SCALE,d*SCALE
 require(script.Architecture)(root,origin,h,archive)
 require(script.Exterior).trim(root,origin,W,D)
 if not archive then require(script.WindowDetails)(root,origin,h) end
 local mx=h.tier%2==1 and -1 or 1;local mz=math.floor(h.tier/2)%2==1 and -1 or 1
 local function add(kind,x,z)
  local f=footprints[kind];table.insert(obs,{x=x,z=z,w=f[1],d=f[2]});props(root,origin,x,z,kind,h.kind,mz,not archive)
 end
 for _,p in ipairs(plans[h.kind]) do local jitter=h.tier>0 and rng:NextNumber(-.18,.18) or 0;add(p[1],(p[2]+jitter)*mx*w/24,(p[3]+jitter)*mz*d/18) end
 local function blocked(x,z,pad)
  if math.abs(x)>w/2-.4-pad or math.abs(z)>d/2-.4-pad then return true end
  for _,o in ipairs(obs) do if math.abs(x-o.x)<o.w/2+pad and math.abs(z-o.z)<o.d/2+pad then return true end end;return false
 end
 for _,x in ipairs({-w/2+1.5,w/2-1.5}) do for _,z in ipairs({-d/2+1.7,d/2-1.7}) do if not blocked(x,z,.6) then add("plant",x,z) end end end
 if archive then
  for _,obj in ipairs(root:GetDescendants()) do
   if obj:IsA("BasePart") then obj.CastShadow=false;obj.CanCollide=false;obj.CanQuery=false end
  end
  return {root=root,origin=origin,width=W,depth=D}
 end
 if not archive then require(script.RoomDetails)(root,origin,h,mx,mz) end
 local armorRng=Random.new(h.seed+517)
 local points={};for i=1,h.count do
  local x,z,found;for _=1,1000 do x=rng:NextNumber(-w/2+1,w/2-1);z=rng:NextNumber(-d/2+1,d/2-1);found=not blocked(x,z,.65);if found then for _,p in ipairs(points) do if (x-p[1])^2+(z-p[2])^2<.72^2 then found=false;break end end end;if found then break end end
  local hp=h.hp*rng:NextNumber(.75,1.25);local kind=rng:NextInteger(1,4)
  local rare=(i%13==0);local stubborn=(i%7==0 and not rare)
  if found then
   table.insert(points,{x,z});local left=remaining and remaining[i];if type(left)~="number" or left<0 then left=hp end;left=math.clamp(left,0,hp)
   local position=origin+Vector3.new(x*SCALE,.15,z*SCALE);local model=Instance.new("Model");model.Name="Mess_"..i;model.Parent=root
   local stain=part(model,"Stain",position,Vector3.new(.07,2.35,2.35),0x9b765b,Enum.PartType.Cylinder,nil,false);stain.CFrame*=CFrame.Angles(0,0,math.pi/2)
   local armored=not rare and not stubborn and armorRng:NextNumber()<Economy.armor(h.level)
   local mesh=require(script.MessModels)(model,position,kind,i,rare,stubborn,armored)
   if rare then
    local tag=Instance.new("BillboardGui");tag.Name="GoldTag";tag.Size=UDim2.fromOffset(75,22);tag.StudsOffset=Vector3.new(0,1.65,0);tag.MaxDistance=36;tag.Parent=mesh
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="4x CASH";label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextColor3=Color3.fromRGB(255,218,83);label.TextStrokeTransparency=.25;label.Parent=tag
   end
   if armored then
    stain.Color=color(0xf25c49)
    local band=part(model,"Armor",position+Vector3.new(0,.62,0),Vector3.new(.18,1.02,1.02),0xff8654,Enum.PartType.Cylinder,Enum.Material.Neon,false)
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
 if d.model and d.mesh then local ratio=math.clamp(d.hp/d.max,0,1);if math.abs(ratio-(d.lastVisual or 1))>=.06 then d.lastVisual=ratio;d.mesh.Size=d.baseSize*(.35+.65*ratio) end end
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
