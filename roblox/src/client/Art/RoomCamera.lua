local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")

local function startRoomCamera(isOverview)
 local player=Players.LocalPlayer
 local yaw=.38
 local pitch=.78
 local distance=44
 local focus
 local dragging=false
 local previousMouseBehavior
 local touch,previousTouch
 local rayParams=RaycastParams.new()
 rayParams.FilterType=Enum.RaycastFilterType.Exclude
 rayParams.IgnoreWater=true
 local lastCharacter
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
   dragging=true
   previousMouseBehavior=Input.MouseBehavior
   Input.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
  end
  if input.UserInputType==Enum.UserInputType.Touch then
   local camera=workspace.CurrentCamera
   if camera and input.Position.X>camera.ViewportSize.X*.55 and not touch then
    touch=input
    previousTouch=input.Position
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
   yaw-=input.Delta.X*.005
   pitch=math.clamp(pitch+input.Delta.Y*.004,.3,1.18)
  elseif input.UserInputType==Enum.UserInputType.MouseWheel and not processed then
   distance=math.clamp(distance-input.Position.Z*3,17,58)
  elseif input==touch and previousTouch then
   local delta=input.Position-previousTouch
   yaw-=delta.X*.006
   pitch=math.clamp(pitch+delta.Y*.005,.3,1.18)
   previousTouch=input.Position
  end
 end)
 RunService:BindToRenderStep("CleanRoomCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
  if isOverview() then focus=nil;stopDragging();return end
  local camera=workspace.CurrentCamera
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if not camera or not root then return end
  local target=root.Position+Vector3.new(0,1.6,0)
  if not focus or (focus-target).Magnitude>30 then focus=target end
  focus=focus:Lerp(target,1-math.exp(-dt*10))
  local direction=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),math.cos(yaw)*math.cos(pitch))
  camera.CameraType=Enum.CameraType.Scriptable
  camera.FieldOfView=55
  if character~=lastCharacter then
   lastCharacter=character
   rayParams.FilterDescendantsInstances={character}
  end
  local obstruction=workspace:Raycast(focus,direction*distance,rayParams)
  local cameraDistance=obstruction and math.max(4,obstruction.Distance-.7) or distance
  camera.CFrame=CFrame.lookAt(focus+direction*cameraDistance,focus)
  camera.Focus=CFrame.new(focus)
 end)
end
return startRoomCamera
