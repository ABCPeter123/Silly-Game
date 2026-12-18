local Targeting={}

-- Keep the current target until another is substantially closer.
function Targeting.choose(items,position,range,preferred)
 local best,index
 local limit=range*range
 local locked=preferred and items[preferred]
 if locked and locked.hp>0 then
  local dx=locked.position.X-position.X
  local dz=locked.position.Z-position.Z
  local distance=dx*dx+dz*dz
  if distance<limit then best=locked;index=preferred;limit=distance*.72 end
 end
 for i,item in ipairs(items) do
  if item.hp>0 and i~=preferred then
   local dx=item.position.X-position.X
   local dz=item.position.Z-position.Z
   local distance=dx*dx+dz*dz
   if distance<limit then best=item;index=i;limit=distance end
  end
 end
 return best,index
end
return Targeting
