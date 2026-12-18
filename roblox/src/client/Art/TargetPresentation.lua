local RunService=game:GetService("RunService")
local player=game:GetService("Players").LocalPlayer

local function startTargetPresentation(parent,marker,getView,isOverview,isFast)
 local glow=Instance.new("Highlight")
 glow.Name="CleaningFocus";glow.DepthMode=Enum.HighlightDepthMode.Occluded
 glow.FillTransparency=.93;glow.OutlineTransparency=.32;glow.Enabled=false;glow.Parent=parent
 local light=Instance.new("PointLight")
 light.Name="TargetLight";light.Color=Color3.fromRGB(122,241,205)
 light.Brightness=.55;light.Range=8;light.Shadows=false;light.Enabled=false;light.Parent=marker
 local aim,locked,level,index
 RunService:BindToRenderStep("CleanTargetPresentation",Enum.RenderPriority.Camera.Value+2,function(dt)
  local v=getView()
  if not v or not v.targetPosition or isOverview() then
   aim=nil;locked=nil;level=nil;index=nil
   glow.Enabled=false;glow.Adornee=nil;light.Enabled=false;marker.Transparency=1
   return
  end
  local desired=v.targetPosition
  if not aim or level~=v.level or (aim-desired).Magnitude>24 then aim=desired end
  aim=aim:Lerp(desired,1-math.exp(-math.min(dt,.1)*18))
  marker.CFrame=CFrame.new(aim+Vector3.new(0,.07,0))*CFrame.Angles(0,0,math.pi/2)
  marker.Transparency=v.bossHp and 1 or .82+.035*math.sin(os.clock()*5)
  local active=v.auto or v.firing
  light.Enabled=active and not isFast()
  if level~=v.level or index~=v.targetIndex or (locked and not locked.Parent) then
   locked=nil;level=v.level;index=v.targetIndex
  end
  if not locked and index then
   local plots=workspace:FindFirstChild("CleaningPlots")
   local tower=plots and plots:FindFirstChild("Tower_"..player.UserId)
   local floor=tower and tower:FindFirstChild("Level_"..level)
   locked=floor and floor:FindFirstChild("Mess_"..index)
  end
  glow.Adornee=locked
  glow.Enabled=active and locked~=nil
  if locked then
   local color=locked:GetAttribute("Gold") and Color3.fromRGB(255,211,102) or Color3.fromRGB(118,239,203)
   glow.OutlineColor=color;glow.FillColor=color
   glow.FillTransparency=.92-(v.target and (1-v.target)*.08 or 0)
   light.Color=color
  end
 end)
end
return startTargetPresentation
