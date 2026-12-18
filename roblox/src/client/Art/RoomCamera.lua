local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")

local function startRoomCamera(isOverview)
 local player=Players.LocalPlayer
 local yawGoal,pitchGoal,zoomGoal=.38,.40,42
 local yaw,pitch,zoom=yawGoal,pitchGoal,zoomGoal
 local focus,collisionDistance,lastCharacter
 local dragging,previousMouseBehavior=false,nil
 local touch,previousTouch
 local kick=0
 local rayParams=RaycastParams.new()
 rayParams.FilterType=Enum.RaycastFilterType.Exclude
 rayParams.IgnoreWater=true
 local function stopDragging()
  if dragging then
   dragging=false
   Input.MouseBehavior=previousMouseBehavior or Enum.MouseBehavior.Default
   previousMouseBehavior=nil
  end
 end
 Input.InputBegan:Connect(function(input,processed)
  if processed then return end
  if input.UserInputType==Enum.UserInputType.MouseButton2 and not isOverview() then
   dragging=true;previousMouseBehavior=Input.MouseBehavior
   Input.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
  elseif input.UserInputType==Enum.UserInputType.Touch then
   local camera=workspace.CurrentCamera
   if camera and input.Position.X>camera.ViewportSize.X*.55 and not touch then
    touch=input;previousTouch=input.Position
   end
  end
 end)
 Input.InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton2 then stopDragging() end
  if input==touch then touch=nil;previousTouch=nil end
 end)
 Input.WindowFocusReleased:Connect(stopDragging)
 Input.InputChanged:Connect(function(input,processed)
  if isOverview() then return end
  if input.UserInputType==Enum.UserInputType.MouseMovement and dragging then
   yawGoal-=input.Delta.X*.005
   pitchGoal=math.clamp(pitchGoal+input.Delta.Y*.004,.27,1.18)
  elseif input.UserInputType==Enum.UserInputType.MouseWheel and not processed then
   zoomGoal=math.clamp(zoomGoal-input.Position.Z*3,17,58)
  elseif input==touch and previousTouch then
   local delta=input.Position-previousTouch
   yawGoal-=delta.X*.006
   pitchGoal=math.clamp(pitchGoal+delta.Y*.005,.27,1.18)
   previousTouch=input.Position
  end
 end)
 RunService:BindToRenderStep("CleanRoomCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
  if isOverview() then focus=nil;collisionDistance=nil;stopDragging();return end
  local camera=workspace.CurrentCamera
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if not camera or not root then return end
  dt=math.min(dt,.1)
  local function blend(rate) return 1-math.exp(-dt*rate) end
  yaw+=(yawGoal-yaw)*blend(18)
  pitch+=(pitchGoal-pitch)*blend(18)
  zoom+=(zoomGoal-zoom)*blend(12)
  local velocity=root.AssemblyLinearVelocity
  local lead=Vector3.new(velocity.X,0,velocity.Z)*.10
  if lead.Magnitude>2.5 then lead=lead.Unit*2.5 end
  local target=root.Position+Vector3.new(0,1.6,0)+lead
  if not focus or (focus-target).Magnitude>25 then focus=target end
  local planar=Vector3.new(target.X,focus.Y,target.Z)
  focus=Vector3.new(focus.X+(planar.X-focus.X)*blend(15),focus.Y+(target.Y-focus.Y)*blend(8),focus.Z+(planar.Z-focus.Z)*blend(15))
  local direction=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),math.cos(yaw)*math.cos(pitch))
  if character~=lastCharacter then
   lastCharacter=character;rayParams.FilterDescendantsInstances={character}
  end
  local hit=workspace:Raycast(focus,direction*zoom,rayParams)
  local allowed=hit and math.max(3.5,hit.Distance-.7) or zoom
  collisionDistance=collisionDistance and math.min(allowed,collisionDistance+(allowed-collisionDistance)*blend(7)) or allowed
  kick*=math.exp(-dt*11)
  camera.CameraType=Enum.CameraType.Scriptable
  camera.FieldOfView=68+kick*2
  camera.CFrame=CFrame.lookAt(focus+direction*collisionDistance,focus)*CFrame.Angles(-kick*.018,0,kick*.012)
  camera.Focus=CFrame.new(focus)
 end)
 return function(amount) kick=math.min(1,kick+(amount or 1)) end
end
return startRoomCamera
