local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local components = require(script.Parent.Parent.UI.Components)
local label,gold,green=components.label,components.gold,components.green

local function startEffects(localFX,isFast)
 local fxCount=0
 local function cleaningFX(position,goldMess,amount)
  if typeof(position)~="Vector3" or fxCount>=8 then return end
  fxCount+=1
  local p=Instance.new("Part");p.Size=Vector3.one*.1;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Position=position+Vector3.new(0,.6,0);p.Parent=localFX
  local em=Instance.new("ParticleEmitter");em.Texture="rbxasset://textures/particles/sparkles_main.dds";em.Rate=0;em.Lifetime=NumberRange.new(.25,.55);em.Speed=NumberRange.new(3,6);em.SpreadAngle=Vector2.new(160,160);em.Color=ColorSequence.new(goldMess and gold or green,Color3.new(1,1,1));em.Parent=p;em:Emit(isFast() and 5 or 12)
  if not isFast() then
   local ripple=Instance.new("Part")
   ripple.Name="CleanRipple";ripple.Shape=Enum.PartType.Cylinder;ripple.Anchored=true
   ripple.CanCollide=false;ripple.CanTouch=false;ripple.CanQuery=false;ripple.CastShadow=false
   ripple.Material=Enum.Material.Neon;ripple.Color=goldMess and gold or green
   ripple.Size=Vector3.new(.035,2.2,2.2);ripple.Transparency=.7
   ripple.CFrame=CFrame.new(position+Vector3.new(0,.04,0))*CFrame.Angles(0,0,math.pi/2)
   ripple.Parent=localFX
   TweenService:Create(ripple,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
    Size=Vector3.new(.035,goldMess and 8 or 5.5,goldMess and 8 or 5.5),Transparency=1
   }):Play()
   Debris:AddItem(ripple,.45)
  end
  local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(100,32);tag.StudsOffset=Vector3.new(0,1.2,0);tag.AlwaysOnTop=true;tag.MaxDistance=60;tag.Parent=p
  local t=label(tag,"+$"..tostring(math.floor(amount)),UDim2.fromScale(0,0),UDim2.fromScale(1,1),19,goldMess and gold or green);t.TextXAlignment=Enum.TextXAlignment.Center;t.TextStrokeTransparency=.25;t.Font=Enum.Font.GothamBold
  TweenService:Create(tag,TweenInfo.new(.65,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffset=Vector3.new(0,3.5,0)}):Play();TweenService:Create(t,TweenInfo.new(.65),{TextTransparency=1,TextStrokeTransparency=1}):Play()
  Debris:AddItem(p,.8);task.delay(.8,function() fxCount=math.max(0,fxCount-1) end)
 end
 return cleaningFX
end

return startEffects
