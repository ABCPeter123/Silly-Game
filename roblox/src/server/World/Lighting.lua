local Lighting=game:GetService("Lighting")

local function configureLighting()
 -- Art direction: warm directional sunlight, cool fill, restrained highlight bloom.
 Lighting.ClockTime=16.1;Lighting.GeographicLatitude=31;Lighting.Brightness=2.15;Lighting.GlobalShadows=true
 Lighting.Ambient=Color3.fromRGB(94,103,124);Lighting.OutdoorAmbient=Color3.fromRGB(132,148,169)
 Lighting.ColorShift_Top=Color3.fromRGB(34,22,9);Lighting.ColorShift_Bottom=Color3.fromRGB(7,13,24)
 Lighting.EnvironmentDiffuseScale=.72;Lighting.EnvironmentSpecularScale=.8;Lighting.ShadowSoftness=.35;Lighting.ExposureCompensation=-.12
 for _,obj in ipairs(Lighting:GetChildren()) do if obj.Name=="CityHaze" or obj.Name=="ArtGrade" or obj.Name=="ArtBloom" then obj:Destroy() end end
 local atmosphere=Instance.new("Atmosphere");atmosphere.Name="CityHaze";atmosphere.Density=.24;atmosphere.Offset=.12;atmosphere.Haze=1.25;atmosphere.Glare=.12;atmosphere.Color=Color3.fromRGB(204,222,244);atmosphere.Decay=Color3.fromRGB(239,190,153);atmosphere.Parent=Lighting
 local correction=Instance.new("ColorCorrectionEffect");correction.Name="ArtGrade";correction.Saturation=.08;correction.Contrast=.075;correction.Brightness=.015;correction.TintColor=Color3.fromRGB(255,248,239);correction.Parent=Lighting
 local bloom=Instance.new("BloomEffect");bloom.Name="ArtBloom";bloom.Intensity=.16;bloom.Size=18;bloom.Threshold=1.7;bloom.Parent=Lighting
end

return configureLighting
