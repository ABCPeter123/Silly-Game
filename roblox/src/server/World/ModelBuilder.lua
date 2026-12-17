local geometry=require(script.Parent.Geometry)
local catalog=require(script.Parent.ModelCatalog)
local finishes=require(script.Parent.Finishes)

local materials={
 fabric=Enum.Material.Fabric,seat=Enum.Material.Fabric,wood=Enum.Material.Wood,
 brass=Enum.Material.Metal,metal=Enum.Material.Metal,glass=Enum.Material.SmoothPlastic,
 water=Enum.Material.SmoothPlastic,screen=Enum.Material.Neon,light=Enum.Material.Neon,
 leaf=Enum.Material.SmoothPlastic,leafLight=Enum.Material.SmoothPlastic,soil=Enum.Material.Ground,
 cream=Enum.Material.SmoothPlastic,dark=Enum.Material.SmoothPlastic,
 accent=Enum.Material.SmoothPlastic,
}
local scale=3
local function place(parent,origin,x,z,kind,theme,flip,detail)
 local parts=catalog[kind]
 if not parts then return end
 local palette=finishes(theme)
 local frame=CFrame.new(origin+Vector3.new(x*scale,0,z*scale))*CFrame.Angles(0,flip<0 and math.pi or 0,0)
 local model=Instance.new("Model")
 model.Name=kind
 model.Parent=parent
 local function create(name,cf,size,color,material,shape)
  local p=geometry.part(model,name,Vector3.zero,size*scale,color,shape,material,false)
  -- Catalog positions and dimensions both use furniture units.
  p.CFrame=frame*CFrame.new(cf.Position*scale)*cf.Rotation
  p.CastShadow=detail and (name=="Upholstery" or name=="Surface" or name=="Round" or name=="Contour") and material~=Enum.Material.Neon
  return p
 end
 for _,item in ipairs(parts) do
  if detail or not item.detail then
   local pos=Vector3.new(table.unpack(item.pos))
   local size=Vector3.new(table.unpack(item.size))
   local cf=CFrame.new(pos)*CFrame.Angles(table.unpack(item.rot))
   local color=palette[item.color]
   local material=materials[item.color]
   if item.kind=="orb" then
    create("Contour",cf,size,color,material,Enum.PartType.Ball)
   elseif item.kind=="round" then
    create("Round",cf*CFrame.Angles(0,0,math.pi/2),Vector3.new(size.Y,size.X,size.Z),color,material,Enum.PartType.Cylinder)
   elseif item.kind=="slab" and detail then
    -- A rounded rectangle, with non-overlapping sides and quarter-circle corners.
    local r=math.min(item.radius,size.X*.49,size.Z*.49)
    local w,h,d=size.X,size.Y,size.Z
    create("Upholstery",cf,Vector3.new(w-2*r,h,d),color,material)
    for _,side in ipairs({-1,1}) do
     create("Edge",cf*CFrame.new(side*(w-r)/2,0,0),Vector3.new(r,h,d-2*r),color,material)
     for _,endSide in ipairs({-1,1}) do
      local corner=cf*CFrame.new(side*(w/2-r),0,endSide*(d/2-r))*CFrame.Angles(0,0,math.pi/2)
      create("Corner",corner,Vector3.new(h+.002,2*r,2*r),color,material,Enum.PartType.Cylinder)
     end
    end
   else
    create("Surface",cf,size,color,material)
   end
  end
 end
 -- Keep furniture solid for movement while the shaped pieces remain decorative.
 local bounds={
  sofa={3.25,1.3,1.48},bed={3.05,1.3,3.8},table={1.7,.87,2.8},
  bench={2.65,1,.85},kitchen={6.7,1.1,1.3},counter={4.9,1.1,1.3},
  desk={2.65,.9,1.3},tv={2.65,.9,1.3},shelf={2.2,2.15,.72},
  arcade={1.3,2,1.2},airhockey={3.05,.95,1.6},car={2.8,1.35,4.65},
  tires={1.25,.95,1.25},planter={2.65,.6,2.05},plant={.65,.6,.65},
  fountain={2.6,.4,2.6},treadmill={1.7,.35,3.2},weights={2,.3,1.25},
  lounge={1.48,.55,3.1},umbrella={1.1,.18,1.1},exhibit={2.1,.5,2.1},rocket={1.4,.35,1.4},
 }
 local bound=bounds[kind]
 if detail and bound then
  local size=Vector3.new(table.unpack(bound))
  local collider=create("FurnitureCollision",CFrame.new(0,size.Y/2,0),size,Color3.new(1,1,1),Enum.Material.SmoothPlastic)
  collider.Transparency=1
  collider.CanCollide=true
  collider.CanQuery=true
  collider.CastShadow=false
 end
 return model
end
return place
