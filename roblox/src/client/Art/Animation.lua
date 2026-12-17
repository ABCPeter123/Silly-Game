local Economy = require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local buildStage = require(script.Parent.Showroom)
local player = game:GetService("Players").LocalPlayer

local function animateFloor(localFX,marker,getView,isFast,isOverview)
 local stage,key,enemy,handLink,beam,last,previousHp
 local endpoint=Instance.new("Attachment");endpoint.Parent=marker
 RunService.RenderStepped:Connect(function(dt)
  local v=getView()
  if not v then return end
  local id=tostring(v.level)..tostring(isFast())
  if key~=id then
   key=id
   if stage then stage:Destroy() end
   stage=buildStage(v,isFast(),localFX)
   enemy=nil;previousHp=nil
  end
  local t=os.clock()
  if v.bossHp and (not enemy or not enemy.Parent) then
   local plots=workspace:FindFirstChild("CleaningPlots")
   local own=plots and plots:FindFirstChild("Tower_"..player.UserId)
   local floor=own and own:FindFirstChild("Level_"..v.level)
   enemy=floor and floor:FindFirstChild("GrimeBoss")
  end
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if v.bossHp and enemy and enemy.PrimaryPart and root then
   local pos=v.origin+Vector3.new(0,3.4+.29*math.sin(t*3)+(v.warning and .66 or 0),0)
   local to=Vector3.new(root.Position.X,pos.Y,root.Position.Z)
   if (pos-to).Magnitude>.1 then
    enemy:PivotTo(CFrame.lookAt(pos,to)*CFrame.Angles(v.warning and -.21 or .04*math.sin(t*3),0,.06*math.sin(t*4)))
   end
   if previousHp~=v.bossHp then
    local hit=enemy:FindFirstChild("Impact")
    if not hit then hit=Instance.new("Highlight");hit.Name="Impact";hit.DepthMode=Enum.HighlightDepthMode.Occluded;hit.OutlineTransparency=.24;hit.Parent=enemy end
    hit.OutlineColor=v.warning and Color3.fromRGB(255,91,54) or Color3.fromRGB(65,31,78)
    hit.FillColor=Color3.new(1,1,1);hit.FillTransparency=.71
    TweenService:Create(hit,TweenInfo.new(.16),{FillTransparency=1}):Play()
    previousHp=v.bossHp
   end
  end
  local mop=character and character:FindFirstChild("CleaningMop")
  local head=mop and mop:FindFirstChild("MopHead")
  if head and (not handLink or handLink.Parent~=head) then
   handLink=Instance.new("Attachment");handLink.Parent=head
   beam=Instance.new("Beam");beam.FaceCamera=true;beam.Attachment0=handLink;beam.Attachment1=endpoint
   beam.Width0=.26;beam.Width1=.1;beam.Segments=8;beam.LightEmission=.65;beam.Parent=head
   last=nil
  end
  if beam and beam.Parent then
   beam.Enabled=v.targetPosition~=nil and not isOverview() and (v.auto or v.firing)
   if beam.Enabled then
    if last~=v.equipped then
     last=v.equipped
     local c=Economy.weapon(last).color
     beam.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8)))
    end
    handLink.Position=Vector3.new(.68*math.sin(t*12),.28,0)
    beam.CurveSize0=1.2*math.sin(t*12);beam.CurveSize1=-beam.CurveSize0
    beam.Width0=.28+.1*math.sin(t*21)
   end
  end
 end)
end
return animateFloor
