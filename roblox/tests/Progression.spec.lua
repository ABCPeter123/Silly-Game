local E=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local types={}
for floor=1,1000 do
 local a,b=E.offer(floor)
 assert(a~=b and E.perks[a] and E.perks[b])
 local s=E.fresh(1);s.level=floor;s.perk=b;s.bossWins=math.floor(floor/5)
 assert(E.normalize(s,1).perk==b)
 s.perk=8;assert(E.normalize(s,1).perk==nil)
 assert(E.house(floor+1).hp>E.house(floor).hp)
 assert(E.armor(floor)>=0 and E.armor(floor)<=.52)
 if floor%5==0 then
  assert(E.boss(floor+5).hp>E.boss(floor).hp)
  for turn=1,12 do
   for _,rage in ipairs({true,false}) do
    local pattern,delay,rest=E.attack(floor,turn,rage)
    assert(delay>=1.05 and rest>=1.45)
    types[pattern]=true
   end
  end
 end
end
assert(types.lane and types.cross and types.mark and types.blast)
local s=E.fresh(1);s.tokens=300
for i=1,100 do assert(E.roll(s,i)) end
for _,weapon in ipairs(E.Weapons) do if weapon.weight>0 then assert(s.inventory[weapon.id]==weapon.weight) end end
assert(s.tokens==0 and not E.roll(s,1))
print("Progression 1000 floors, 4800 attacks, save normalization, 100 roll outcomes OK")
