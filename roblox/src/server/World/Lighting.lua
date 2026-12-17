local Lighting=game:GetService("Lighting")

local function configureLighting()
 Lighting.ClockTime=15.2
 Lighting.GeographicLatitude=32
 Lighting.Brightness=2.1
 Lighting.GlobalShadows=true
 Lighting.Ambient=Color3.fromRGB(92,91,99)
 Lighting.OutdoorAmbient=Color3.fromRGB(135,151,167)
 Lighting.ColorShift_Top=Color3.fromRGB(23,14,5)
 Lighting.ColorShift_Bottom=Color3.fromRGB(0,0,0)
 Lighting.EnvironmentDiffuseScale=1
 Lighting.EnvironmentSpecularScale=1
 Lighting.ShadowSoftness=.3
 Lighting.ExposureCompensation=0
 for _,name in ipairs({"CityHaze","ArtGrade","ArtBloom"}) do
  local old=Lighting:FindFirstChild(name)
  if old then old:Destroy() end
 end
 local atmosphere=Instance.new("Atmosphere")
 atmosphere.Name="CityHaze"
 atmosphere.Density=.19
 atmosphere.Offset=.1
 atmosphere.Haze=.75
 atmosphere.Color=Color3.fromRGB(213,228,243)
 atmosphere.Decay=Color3.fromRGB(242,203,171)
 atmosphere.Parent=Lighting
 local grade=Instance.new("ColorCorrectionEffect")
 grade.Name="ArtGrade"
 grade.Saturation=.04
 grade.Contrast=.055
 grade.Brightness=0
 grade.TintColor=Color3.fromRGB(255,250,244)
 grade.Parent=Lighting
 local bloom=Instance.new("BloomEffect")
 bloom.Name="ArtBloom"
 bloom.Intensity=.12
 bloom.Size=18
 bloom.Threshold=1.8
 bloom.Parent=Lighting
end
return configureLighting
