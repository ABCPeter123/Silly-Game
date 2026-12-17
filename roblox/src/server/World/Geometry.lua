local function color(hex) return Color3.fromRGB(bit32.extract(hex,16,8),bit32.extract(hex,8,8),bit32.extract(hex,0,8)) end
local function part(parent,name,pos,size,c,shape,material,collide)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=typeof(c)=="Color3" and c or color(c);p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.CanCollide=collide~=false;p.CanTouch=false;p.CanQuery=collide~=false;p.CastShadow=collide~=false;if shape then p.Shape=shape end;p.Parent=parent;return p
end

return {part=part,color=color}
