local TweenService = game:GetService("TweenService")
local part = require(script.Parent.Geometry).part

local metal = Enum.Material.Metal
local neon = Enum.Material.Neon
local ivory = Color3.fromHex("FFF4DD")
local readyColor = Color3.fromHex("7CFFCB")
local lockedColor = Color3.fromHex("FFAB65")

local function buildElevator(parent, position, level)
 local model = Instance.new("Model")
 model.Name = "SkylineLift"
 model.Parent = parent

 local function piece(name, x, y, z, width, height, depth, color, material)
  return part(model, name, position + Vector3.new(x, y, z), Vector3.new(width, height, depth), color, nil, material, false)
 end

 local floor = piece("Platform", 0, -.10, 0, 9.4, .18, 4.7, 0x27334d, Enum.Material.DiamondPlate)
 local header = piece("DepartureBoard", 0, 6.65, 1.38, 9.6, 1.45, .72, 0x141a32, metal)
 piece("HeaderTrim", 0, 7.43, 1.38, 10.1, .18, .82, 0xb78555, metal)
 piece("Footlight", 0, .02, -2.21, 8.8, .06, .12, readyColor, neon)
 piece("CabinWall", 0, 2.92, 2.1, 8.7, 5.9, .36, 0x334466, metal)
 piece("CabinMirror", 0, 3.3, 1.88, 5.95, 3.25, .065, 0x87a9b6, Enum.Material.Glass)
 piece("CabinRail", 0, 1.82, 1.72, 6.25, .12, .16, 0xb78555, metal)
 piece("CabinLight", 0, 5.66, 1.42, 8.05, .12, .65, ivory, neon)
 local doors, indicators = {}, {}
 for _, side in ipairs({-1,1}) do
  piece("Pillar",side*4.59,3.0,1.13,.8,6.1,1.26,0x202940,metal)
  piece("BrassTrim",side*4.16,3.0,.58,.11,6.1,.16,0xd2a371,metal)
  indicators[side] = piece("StatusLight",side*4.59,3.72,.43,.27,1.15,.065,lockedColor,neon)
  local door = piece("Door",side*2.05,2.95,.97,4.1,5.8,.22,0x3c4e6d,metal)
  local handle = piece("Handle",side*.36,2.7,.78,.13,1.65,.18,0xd0a172,metal)
  local inlay = piece("DoorInlay",side*2.35,3.67,.79,2.89,.07,.075,0x7596af,metal)
  doors[side] = {door,handle,inlay}
 end

 local board = Instance.new("SurfaceGui")
 board.Face = Enum.NormalId.Front
 board.LightInfluence = 0
 board.MaxDistance = 120
 board.CanvasSize = Vector2.new(800,120)
 board.Parent = header
 local backdrop = Instance.new("Frame")
 backdrop.Size = UDim2.fromScale(1,1)
 backdrop.BorderSizePixel = 0
 backdrop.BackgroundColor3 = Color3.fromHex("131A30")
 backdrop.Parent = board
 local function text(name,value,x,width,color)
  local label = Instance.new("TextLabel")
  label.Name = name
  label.Text = value
  label.TextColor3 = color
  label.Font = Enum.Font.GothamBold
  label.TextScaled = true
  label.BackgroundTransparency = 1
  label.Position = UDim2.fromScale(x,.21)
  label.Size = UDim2.fromScale(width,.58)
  label.Parent = backdrop
  return label
 end
 text("Floor",string.format("%02d",level),.02,.2,ivory)
 local display = text("Status","CLEAN IN PROGRESS",.25,.72,lockedColor)

 local prompt = Instance.new("ProximityPrompt")
 prompt.ActionText = "Ascend"
 prompt.ObjectText = "Elevator"
 prompt.KeyboardKeyCode = Enum.KeyCode.F
 prompt.MaxActivationDistance = 12
 prompt.RequiresLineOfSight = false
 prompt.Enabled = false
 prompt.Parent = floor
 prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
  if not prompt.Enabled then return end
  display.Text = "READY TO ASCEND"
  display.TextColor3 = readyColor
  for side, panels in pairs(doors) do
   indicators[side].Color = readyColor
   for _, panel in ipairs(panels) do
    -- Two thin doors slide far enough to reveal the illuminated cabin.
    TweenService:Create(panel,TweenInfo.new(.65,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
     Position = panel.Position + Vector3.new(side*3.72,0,0),
    }):Play()
   end
  end
 end)
 return floor,prompt
end

return buildElevator
