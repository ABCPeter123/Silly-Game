local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local palettes = require(script.Parent.Palettes)
local label = require(script.Parent.Parent.UI.Components).label

-- Active-floor scenery only. All scenery is anchored, local and non-queryable.
local function buildStage(v,fast,localFX)
 local folder=Instance.new("Folder")
 folder.Name="Showroom"
 folder.Parent=localFX
 local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
 local theme=(v.level-1)%10+1
 local data=palettes[theme]
 local primary,accent,dark=Color3.fromHex(data[2]),Color3.fromHex(data[3]),Color3.fromHex(data[4])
 local white=Color3.fromRGB(255,246,220)
 local neon,metal,ball=Enum.Material.Neon,Enum.Material.Metal,Enum.PartType.Ball
 local w,d=v.width,v.depth
 local base=C(v.origin)
 local function part(name,cf,size,c,mat,shape)
  local p=Instance.new("Part")
  p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  p.Size=size;p.CFrame=base*cf;p.Color=c;p.Material=mat or Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end
  p.Parent=folder
  return p
 end
 TweenService:Create(Lighting,TweenInfo.new(1.4),{ClockTime=data[5],ExposureCompensation=data[5]>18 and .24 or -.08}):Play()
 local grade=Lighting:FindFirstChild("ArtGrade")
 if grade then TweenService:Create(grade,TweenInfo.new(1),{TintColor=Color3.new(1,1,1):Lerp(primary,.068),Saturation=.17,Contrast=.1}):Play() end
 -- The window arcade frames the city while leaving the camera side open.
 for _,side in ipairs({-1,1}) do
  part("WindowCornice",C(side*w/4,7.15,-d/2+.16),V(w/2,.22,1.22),dark,metal)
  part("CorniceLine",C(side*w/4,7.07,-d/2+.81),V(w/2,.055,.075),primary,neon)
 end
 local sign=part("Marquee",C(0,8.35,-d/2),V(21,2.9,.55),dark,metal)
 local surface=Instance.new("SurfaceGui")
 surface.Face=Enum.NormalId.Back;surface.CanvasSize=Vector2.new(1050,145);surface.LightInfluence=0;surface.MaxDistance=130;surface.Parent=sign
 local title=label(surface,data[1],UDim2.fromScale(.06,.08),UDim2.fromScale(.88,.84),115,white)
 title.Font=Enum.Font.GothamBlack;title.TextXAlignment=Enum.TextXAlignment.Center
 for _,a in ipairs({-1,1}) do
  part("MarqueeEdge",C(0,8.35+a*1.35,-d/2+.33),V(21,.12,.1),accent,neon)
  part("Runway",C(a*(w/2-1),.025,0),V(.14,.04,d-2),primary,neon)
  for j=0,2 do
   part("Chevron",C(a*.8,.07,d/2-6-j*1.25)*A(0,-a*.48,0),V(2,.05,.32),j==0 and white or primary,neon)
  end
 end
 if fast then return folder end
 -- Curved festoon across the open skyline with suspended lanterns.
 for i=-10,10 do
  local x=i*w/21
  local y=7.8+2.2*(i/10)^2
  local z=-d/2-1.3
  part("Cable",C(x,y,z)*A(0,0,math.atan(.044*i*21/w)),V(w/21+.12,.07,.08),dark)
  if math.abs(i)>3 then
   part("Lantern",C(x,y-.43,z),V(.65,.93,.65),i%2==0 and primary or white,neon,ball)
  end
 end
 -- Framed triptych. Each panel layers sky, sun, two hills and a foreground.
 for i=-1,1 do
  local frame=C(i*w/3+w/7,3.6,-d/2+.68)
  part("Sky",frame,V(2.52,2.77,.06),primary)
  part("Sun",frame*C(i*.48,.56,.06),V(.86,.86,.08),white,neon,ball)
  for j=-1,1 do
   part("Ridge",frame*C(j*.53,-.54,.14+j*.04)*A(0,0,j*.41),V(1.26,1.1,.07),j==1 and accent or dark)
  end
  part("Horizon",frame*C(0,-1.08,.22),V(2.54,.62,.08),dark)
 end
 -- Architectural motifs change with the destination.
 for _,a in ipairs({-1,1}) do
  local pivot=C(a*w/3,6.92,-d/2+.65)
  if theme==2 or theme==9 then
   for i=-5,5 do
    part("Canopy",pivot*C(i*1.31,-.26,1)*A(.29,0,0),V(1.32,.21,2.72),i%2==0 and primary or white,Enum.Material.Fabric)
    part("Scallop",pivot*C(i*1.31,-.66,2.28),V(1.32,1.04,.26),i%2==0 and primary or white,nil,ball)
   end
  elseif theme==1 or theme==6 then
   for i=-3,3 do
    local f=pivot*C(i*1.9,-4.4,.25)
    part("FlowerBox",f,V(1.92,.55,1),dark,Enum.Material.Wood)
    for j=-1,1 do
     part("Leaf",f*C(j*.4,.55,.06)*A(0,0,-j*.74),V(.48,1.15,.54),Color3.fromRGB(62,161+j*28,111),nil,ball)
    end
    part("Flower",f*C(.14,.98,.33),V(.56,.52,.5),i%2==0 and accent or white,nil,ball)
   end
  elseif theme==10 or theme==8 then
   for i=-2,2 do
    local f=pivot*C(i*2.5,1.3,.2)
    part("Planet",f,V(1.65,1.65,1.65),i%2==0 and primary or accent,nil,ball)
    for k=0,9 do
     local angle=k*math.pi/5
     local orbit=f*A(.27,0,.4)*A(0,angle,0)
     part("Orbit",orbit*C(0,0,1.12),V(.74,.065,.08),white,neon)
    end
   end
  else
   for i=-6,6 do
    local h=.48+1.72*math.abs(math.sin(i*1.52+theme))
    part("Equalizer",pivot*C(i, h/2+.24,0)*A(0,0,theme==5 and -.45 or 0),V(.61,h,.25),i%3==0 and accent or primary,neon)
   end
  end
 end
 return folder
end

return buildStage
