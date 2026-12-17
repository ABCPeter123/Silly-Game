local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local ui=require(script.Parent.Components)
local panel,label,button,round=ui.panel,ui.label,ui.button,ui.round
local green,gold,blue,paper,mutedText=ui.green,ui.gold,ui.blue,ui.paper,ui.mutedText

local function createWorkshop(gui,action)
 local armory=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.93,0,.88,0));armory.AnchorPoint=Vector2.new(.5,.5);armory.Visible=false;armory.ZIndex=12
 local armoryLimit=Instance.new("UISizeConstraint");armoryLimit.MaxSize=Vector2.new(490,610);armoryLimit.Parent=armory
 label(armory,"EQUIPMENT WORKSHOP",UDim2.fromOffset(12,8),UDim2.new(1,-65,0,30),22)
 button(armory,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,32),paper,function() armory.Visible=false end)
 local tokenText=label(armory,"0 salvage",UDim2.fromOffset(12,43),UDim2.new(1,-24,0,23),16)
 local rollBtn=button(armory,"RECYCLE 3 SALVAGE",UDim2.fromOffset(12,73),UDim2.new(1,-24,0,38),green,function() action:FireServer("roll") end)
 local odds=label(armory,"Foam 50% | Vortex 30% | Plasma 15% | Solar 4% | Nova 1%",UDim2.fromOffset(12,116),UDim2.new(1,-24,0,30),12,mutedText);odds.TextWrapped=true
 local resultText=label(armory,"Earn salvage by finishing floors and bosses.",UDim2.fromOffset(12,149),UDim2.new(1,-24,0,23),13,mutedText)
 local weaponList=Instance.new("ScrollingFrame");weaponList.BackgroundTransparency=1;weaponList.BorderSizePixel=0;weaponList.Position=UDim2.fromOffset(10,180);weaponList.Size=UDim2.new(1,-20,1,-190);weaponList.CanvasSize=UDim2.new();weaponList.AutomaticCanvasSize=Enum.AutomaticSize.Y;weaponList.ScrollBarThickness=4;weaponList.Parent=armory
 local wlLayout=Instance.new("UIListLayout");wlLayout.Padding=UDim.new(0,7);wlLayout.Parent=weaponList
 local evolution=label(weaponList,"",UDim2.new(),UDim2.new(1,-6,0,48),14)
 evolution.TextWrapped=true
 local petButtons={}
 for _,pet in ipairs(Economy.Pets) do
  local id=pet.id
  petButtons[id]=button(weaponList,pet.name,UDim2.new(),UDim2.new(1,-6,0,44),blue,function() action:FireServer("pet",id) end)
 end
 local weaponRows={};local craftCosts={foam=5,vortex=8,plasma=14,solar=22,nova=35}
 for _,w in ipairs(Economy.Weapons) do
  local f=panel(weaponList,UDim2.new(),UDim2.new(1,-6,0,68))
  local swatch=Instance.new("Frame");swatch.BackgroundColor3=Color3.fromRGB(bit32.extract(w.color,16,8),bit32.extract(w.color,8,8),bit32.extract(w.color,0,8));swatch.Size=UDim2.fromOffset(8,52);swatch.Position=UDim2.fromOffset(7,8);swatch.Parent=f;round(swatch,4)
  label(f,w.name,UDim2.fromOffset(23,4),UDim2.new(1,-210,0,24),16)
  local details=label(f,w.rarity.." | x"..w.power,UDim2.fromOffset(23,30),UDim2.new(1,-210,0,31),12,mutedText);details.TextWrapped=true
  local id=w.id;local equip=button(f,"EQUIP",UDim2.new(1,-182,0,16),UDim2.fromOffset(79,36),green,function() action:FireServer("equip",id) end)
  local craft=nil;if craftCosts[id] then craft=button(f,"CRAFT "..craftCosts[id],UDim2.new(1,-95,0,16),UDim2.fromOffset(87,36),blue,function() action:FireServer("craft",id) end) end
  weaponRows[id]={details=details,equip=equip,craft=craft}
 end
 local store=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.88,0,0,260));store.AnchorPoint=Vector2.new(.5,.5);store.Visible=false;store.ZIndex=13
 local storeLimit=Instance.new("UISizeConstraint");storeLimit.MaxSize=Vector2.new(400,260);storeLimit.Parent=store
 label(store,"COSMETIC SHOP",UDim2.fromOffset(12,10),UDim2.new(1,-65,0,30),22)
 button(store,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,32),paper,function() store.Visible=false end)
 label(store,"Permanent cosmetics. No random paid items.",UDim2.fromOffset(12,46),UDim2.new(1,-24,0,27),13,mutedText)
 local passRows={}
 for i,p in ipairs({{key="gold",name="Golden equipment"},{key="trail",name="Rainbow trail"}}) do
  local f=panel(store,UDim2.fromOffset(12,78+(i-1)*76),UDim2.new(1,-24,0,64))
  label(f,p.name,UDim2.fromOffset(9,5),UDim2.new(1,-130,0,25),16)
  label(f,"One-time unlock",UDim2.fromOffset(9,31),UDim2.new(1,-130,0,20),12,mutedText)
  local key=p.key;passRows[key]=button(f,"UNAVAILABLE",UDim2.new(1,-118,0,13),UDim2.fromOffset(110,37),gold,function() action:FireServer("pass",key) end)
 end

 local function refresh(v)
  local tier,name,nextLevel=Economy.evolution(v.powerLevel or 0)
  evolution.Text="TOOL "..name.." / Tier "..tier..(nextLevel and (" / Next at Power "..nextLevel) or " / Fully evolved")
  for _,pet in ipairs(Economy.Pets) do
   local b=petButtons[pet.id]
   local unlocked=(v.bossWins or 0)>=pet.wins
   b.Active=unlocked
   b.Text=pet.name.." / "..pet.desc.." / "..(unlocked and (v.pet==pet.id and "EQUIPPED" or "EQUIP") or (pet.wins.." boss wins"))
   b.BackgroundColor3=unlocked and green or paper
  end
  tokenText.Text=tostring(v.tokens or 0).." salvage | "..tostring(v.bossWins or 0).." bosses defeated";rollBtn.Active=(v.tokens or 0)>=3;rollBtn.BackgroundColor3=rollBtn.Active and green or paper
  for _,weapon in ipairs(Economy.Weapons) do local row=weaponRows[weapon.id];local n=(v.inventory or {})[weapon.id] or 0;row.details.Text=weapon.rarity.." | x"..string.format("%.2f",weapon.power*(1+.12*math.max(0,n-1))).." | Owned: "..n;row.equip.Text=v.equipped==weapon.id and "EQUIPPED" or n>0 and "EQUIP" or "LOCKED";row.equip.Active=n>0 and v.equipped~=weapon.id;row.equip.BackgroundColor3=row.equip.Active and green or paper;if row.craft then row.craft.Active=(v.tokens or 0)>=craftCosts[weapon.id];row.craft.BackgroundColor3=row.craft.Active and blue or paper end end
  for _,pass in ipairs(v.passes or {}) do local b=passRows[pass.key];if b then b.Text=pass.owned and "OWNED" or pass.available and ("R$ "..tostring(pass.price)) or "UNAVAILABLE";b.Active=pass.available and not pass.owned;b.BackgroundColor3=b.Active and gold or paper end end
 end
 local function showReward(reward)
  resultText.TextColor3=green
  resultText.Text=reward.rarity.." | "..reward.name.." added to inventory"
 end
 return armory,store,refresh,showReward
end

return createWorkshop
