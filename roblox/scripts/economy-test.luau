local E=require("../src/shared/Economy")
local s=E.fresh(0)
assert(E.FloorHeight==13)
assert(E.floorY(2)-E.floorY(1)==13)
for i=2,10000 do assert(E.house(i).hp>E.house(i-1).hp) end
assert(E.roll(s,1)==nil)
s.tokens=30
for _,v in ipairs({{1,"foam"},{50,"foam"},{51,"vortex"},{80,"vortex"},{81,"plasma"},{95,"plasma"},{96,"solar"},{99,"solar"},{100,"nova"}}) do assert(E.roll(s,v[1]).id==v[2]) end
assert(s.tokens==3 and s.inventory.foam==2)
s.equipped="foam";assert(math.abs(E.weaponPower(s)-1.35*1.12)<.0001)
assert(E.roll(s,101)==nil and s.tokens==3)
local m=E.normalize(s,10);assert(m.tokens==3 and m.equipped=="foam" and m.inventory.nova==1)
assert(E.boss(10).hp>E.boss(5).hp)
assert(E.rate(s)==.25)
print("Economy and equipment checks passed")

local s = E.fresh(100)
assert(E.accrue(s, 104) == 1)
assert(E.accrue(s, 102) == 0 and s.updatedAt == 104)
local power = E.Upgrades[1]
assert(not E.purchase(s, power.key, 104))
s.cash = E.cost(power, 0)
assert(E.purchase(s, power.key, 104))
assert(s.levels.power == 1 and s.cash == 0)
assert(E.stats(s.levels).power > E.stats(E.fresh(104).levels).power)
for level = 0, 30 do
    assert(E.cost(power, level + 1) > E.cost(power, level))
end
s.bossWins = 3
s.pet = "mint"
assert(E.pet(s).id == "mint")
s.bossWins = 0
assert(E.pet(s) == nil)
print("Economy purchases, passive income, scaling and pet checks OK")
