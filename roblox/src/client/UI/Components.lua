local TweenService = game:GetService("TweenService")
local Components = {
 ink = Color3.fromHex("F0F6FF"),
 paper = Color3.fromHex("DEEBF9"),
 green = Color3.fromHex("82F2C2"),
 gold = Color3.fromHex("FFC978"),
 blue = Color3.fromHex("A2CBFF"),
 mutedText = Color3.fromHex("B6C7DE"),
}

function Components.round(instance,radius)
 local corner = Instance.new("UICorner")
 corner.CornerRadius = UDim.new(0,radius or 13)
 corner.Parent = instance
end

local function stroke(instance,color,transparency)
 local border = Instance.new("UIStroke")
 border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
 border.Color = color
 border.Thickness = 1
 border.Transparency = transparency
 border.Parent = instance
end

local function verticalGradient(instance,top,bottom)
 local gradient = Instance.new("UIGradient")
 gradient.Rotation = 90
 gradient.Color = ColorSequence.new(top,bottom)
 gradient.Parent = instance
end

function Components.panel(parent,position,size)
 local panel = Instance.new("Frame")
 panel.Position = position
 panel.Size = size
 panel.BackgroundColor3 = Color3.new(1,1,1)
 panel.BackgroundTransparency = .045
 panel.BorderSizePixel = 0
 Components.round(panel)
 stroke(panel,Color3.fromHex("86ABD8"),.53)
 verticalGradient(panel,Color3.fromHex("233553"),Color3.fromHex("121C34"))
 panel.Parent = parent
 return panel
end

function Components.label(parent,text,position,size,fontSize,color)
 local label = Instance.new("TextLabel")
 label.BackgroundTransparency = 1
 label.Position = position
 label.Size = size
 label.Text = text
 label.Font = Enum.Font.GothamMedium
 label.TextColor3 = color or Components.ink
 label.TextScaled = true
 label.TextXAlignment = Enum.TextXAlignment.Left
 local limit = Instance.new("UITextSizeConstraint")
 limit.MinTextSize = 8
 limit.MaxTextSize = fontSize
 limit.Parent = label
 label.Parent = parent
 return label
end

function Components.button(parent,text,position,size,color,callback)
 local button = Instance.new("TextButton")
 button.Position = position
 button.Size = size
 button.BackgroundColor3 = color or Components.green
 button.TextColor3 = Color3.fromHex("182642")
 button.Text = text
 button.Font = Enum.Font.GothamBold
 button.TextScaled = true
 button.TextStrokeTransparency = 1
 button.AutoButtonColor = true
 button.BorderSizePixel = 0
 Components.round(button,11)
 stroke(button,Color3.new(1,1,1),.64)
 verticalGradient(button,Color3.new(1,1,1),Color3.fromHex("C3D7EC"))

 local scale = Instance.new("UIScale")
 scale.Parent = button
 local limit = Instance.new("UITextSizeConstraint")
 limit.MinTextSize = 9
 limit.MaxTextSize = 15
 limit.Parent = button
 local pad = Instance.new("UIPadding")
 pad.PaddingLeft = UDim.new(0,6)
 pad.PaddingRight = UDim.new(0,6)
 pad.Parent = button
 local animation
 button.Activated:Connect(function()
  if animation then animation:Cancel() end
  local base = button:GetAttribute("ButtonScale") or 1
  scale.Scale = base*.92
  animation = TweenService:Create(scale,TweenInfo.new(.23,Enum.EasingStyle.Back),{Scale=base})
  animation:Play()
  if callback then callback() end
 end)
 button.Parent = parent
 return button
end

return Components
