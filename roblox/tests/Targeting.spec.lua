local Targeting=require("../src/shared/Targeting")
local function item(x,z,hp)
 return {position={X=x,Z=z},hp=hp or 1}
end
local pos={X=0,Z=0}
local items={item(4,0),item(4.1,0),item(20,0)}
local _,i=Targeting.choose(items,pos,10,2)
assert(i==2,"retain a nearby target when distances are similar")
items[1]=item(3,0)
_,i=Targeting.choose(items,pos,10,2)
assert(i==1,"switch when a new target is substantially closer")
items[1].hp=0;items[2].hp=0
local target
target,i=Targeting.choose(items,pos,10,2)
assert(target==nil and i==nil,"ignore cleaned and out-of-range targets")
items[3]=item(7,0)
target,i=Targeting.choose(items,pos,math.huge)
assert(target==items[3] and i==3,"unbounded robot search")
items[1]=item(0,0)
_,i=Targeting.choose(items,pos,10,1)
assert(i==1,"retain a target at zero distance")
print("Target lock, switching and range checks passed")
