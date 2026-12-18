local startRoomCamera=require(script.Parent.Art.RoomCamera)
local startScenery=require(script.Parent.Art.Scenery)
local startTargetPresentation=require(script.Parent.Art.TargetPresentation)
local createWorkshop = require(script.Parent.UI.Workshop)
local Components = require(script.Parent.UI.Components)
local startAudio = require(script.Parent.Audio.Score)
local animateFloor = require(script.Parent.Art.Animation)
local startCompanion = require(script.Parent.Art.Companion)
local startEffects = require(script.Parent.Art.CleaningEffects)
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local StarterGui=game:GetService("StarterGui")
local Economy=require(ReplicatedStorage:WaitForChild("CleanShared"):WaitForChild("Economy"))
task.spawn(function() for _=1,5 do local ok=pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end);if ok then break end;task.wait(.5) end end)
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("CleanRemotes",10)
if not remotes then
 local g=Instance.new("ScreenGui");g.Name="CleanStartupError";g.Parent=player:WaitForChild("PlayerGui");local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,100);t.Position=UDim2.new(.05,0,.4,0);t.TextWrapped=true;t.TextScaled=true;t.Text="Server did not start. Open the Studio Output or press F9 for diagnostics.";t.Parent=g;return
end
local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local gui=Instance.new("ScreenGui");gui.Name="CleanHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild("PlayerGui")
player.CameraMaxZoomDistance=130
local overview=false;local currentView;local controls;task.spawn(function() local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end);if ok then controls=result;if overview then controls:Disable() end end end);local lowGraphics=false;local graphicsMode="AUTO";local slowFrames=0;local fastFrames=0;local viewAngle=.85;local lastFrame=0;local frames=0;local lastFps=os.clock()
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ink,paper,green,gold,blue,mutedText=Components.ink,Components.paper,Components.green,Components.gold,Components.blue,Components.mutedText
local round,panel,label,button=Components.round,Components.panel,Components.label,Components.button
local function money(n)
 if n>=1e15 then return string.format("%.2e",n) elseif n>=1e9 then return string.format("%.2fB",n/1e9) elseif n>=1e6 then return string.format("%.2fM",n/1e6) end
 local s=tostring(math.floor(n));local a=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","");return a
end
local wallet=panel(gui,UDim2.fromOffset(12,10),UDim2.fromOffset(208,119))
local brand=label(wallet,"CLEANING TYCOON",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,20),14,mutedText);brand.Font=Enum.Font.GothamBold
local cash=label(wallet,"$0",UDim2.fromOffset(12,28),UDim2.new(1,-24,0,38),30,green);cash.Font=Enum.Font.GothamBold
local income=label(wallet,"+$0.25/sec passive",UDim2.fromOffset(10,65),UDim2.new(1,-20,0,20),12,mutedText)
local count=label(wallet,"Loading save...",UDim2.fromOffset(10,85),UDim2.new(1,-20,0,20),11)
local job=panel(gui,UDim2.new(1,-12,0,10),UDim2.fromOffset(244,151));job.AnchorPoint=Vector2.new(1,0)
local level=label(job,"FLOOR 1",UDim2.fromOffset(10,7),UDim2.new(1,-20,0,18),12)
local title=label(job,"Loading...",UDim2.fromOffset(10,24),UDim2.new(1,-20,0,25),19);title.Font=Enum.Font.GothamBold
local bar=Instance.new("Frame");bar.Position=UDim2.fromOffset(10,53);bar.Size=UDim2.new(1,-20,0,15);bar.BackgroundColor3=Color3.fromRGB(216,227,235);bar.ClipsDescendants=true;bar.Parent=job;round(bar,7)
local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=green;fill.BorderSizePixel=0;fill.Parent=bar;round(fill,7)
local progress=label(job,"0% clean",UDim2.fromOffset(10,70),UDim2.new(1,-20,0,18),11)
local bonus=label(job,"",UDim2.fromOffset(10,89),UDim2.new(1,-20,0,18),12,mutedText)
local contract=label(job,"",UDim2.fromOffset(10,110),UDim2.new(1,-20,0,18),11,mutedText)
local altitude=label(job,"",UDim2.fromOffset(10,130),UDim2.new(1,-20,0,15),10,mutedText)
local towerBtn=button(gui,"TOWER VIEW [V]",UDim2.new(1,-12,0,174),UDim2.fromOffset(154,35),blue);towerBtn.AnchorPoint=Vector2.new(1,0)
local qualityBtn=button(gui,"GRAPHICS: AUTO",UDim2.new(1,-12,0,216),UDim2.fromOffset(154,31),paper);qualityBtn.AnchorPoint=Vector2.new(1,0)
local perfLabel=label(gui,"",UDim2.new(1,-166,0,251),UDim2.fromOffset(154,20),11,ink);perfLabel.TextXAlignment=Enum.TextXAlignment.Right;perfLabel.TextStrokeColor3=Color3.fromHex("182642");perfLabel.TextStrokeTransparency=.2
local cameraKick=startRoomCamera(function() return overview end)
local function setOverview(value)
 overview=value;local cam=workspace.CurrentCamera;if not cam then return end
 towerBtn.Text=overview and "PLAY VIEW [V]" or "TOWER VIEW [V]"
 if overview then if controls then controls:Disable() end;cam.CameraType=Enum.CameraType.Scriptable
 else if controls then controls:Enable() end;cam.CameraType=Enum.CameraType.Custom;cam.FieldOfView=68;local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if hum then cam.CameraSubject=hum end end
end
towerBtn.Activated:Connect(function() setOverview(not overview) end)
local lastQualityChange=0
local function applyGraphics(low)
 if lowGraphics==low then return end
 lowGraphics=low;lastQualityChange=os.clock()
 for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("BloomEffect") then fx.Enabled=not low end end
end
qualityBtn.Activated:Connect(function()
 graphicsMode=graphicsMode=="AUTO" and "HIGH" or graphicsMode=="HIGH" and "FAST" or "AUTO"
 qualityBtn.Text="GRAPHICS: "..graphicsMode;slowFrames=0;fastFrames=0
 if graphicsMode~="AUTO" then applyGraphics(graphicsMode=="FAST") else applyGraphics(false) end
end)
local localFX=Instance.new("Folder");localFX.Name="LocalCleaningEffects";localFX.Parent=workspace
local marker=Instance.new("Part");marker.Name="CleaningTarget";marker.Shape=Enum.PartType.Cylinder;marker.Size=Vector3.new(.08,3.3,3.3);marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false;marker.CastShadow=false;marker.Material=Enum.Material.Neon;marker.Color=Color3.fromRGB(107,236,187);marker.Transparency=1;marker.Parent=localFX
local function getView() return currentView end
local function isFast() return lowGraphics end
local cleaningFX=startEffects(localFX,isFast)
startScenery(getView,isFast)
startTargetPresentation(localFX,marker,getView,function() return overview end,isFast)
RunService.RenderStepped:Connect(function(dt)
 frames+=1;local now=os.clock();if now-lastFps>=1 then local fps=math.floor(frames/(now-lastFps)+.5);perfLabel.Text=fps.." FPS";frames=0;lastFps=now;if graphicsMode=="AUTO" then if fps<43 then slowFrames+=1;fastFrames=0 elseif fps>57 then fastFrames+=1;slowFrames=0 else slowFrames=0;fastFrames=0 end;if slowFrames>=2 then applyGraphics(true);slowFrames=0 elseif fastFrames>=15 and lowGraphics and now-lastQualityChange>30 then applyGraphics(false);fastFrames=0 end;qualityBtn.Text=lowGraphics and "AUTO: FAST" or "AUTO: HIGH" end end
 local v=currentView;local cam=workspace.CurrentCamera
 if overview and cam and v and v.origin then
  if UserInputService:IsKeyDown(Enum.KeyCode.Left) or UserInputService:IsKeyDown(Enum.KeyCode.A) then viewAngle-=dt*.8 end
  if UserInputService:IsKeyDown(Enum.KeyCode.Right) or UserInputService:IsKeyDown(Enum.KeyCode.D) then viewAngle+=dt*.8 end
  local floors=math.min(5,(v.level-1)%256);local center=v.origin-Vector3.new(0,floors*Economy.FloorHeight*.5,0);local distance=math.max(v.width or 72,v.depth or 54)*1.15+floors*7
  local target=CFrame.lookAt(center+Vector3.new(math.sin(viewAngle)*distance,38+floors*3,math.cos(viewAngle)*distance),center)
  cam.CFrame=cam.CFrame:Lerp(target,1-math.exp(-dt*9))
 end
end)
local shop=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.88,0,.76,0));shop.AnchorPoint=Vector2.new(.5,.5);shop.Visible=false;shop.ZIndex=5
local shopConstraint=Instance.new("UISizeConstraint");shopConstraint.MaxSize=Vector2.new(430,460);shopConstraint.Parent=shop
label(shop,"UPGRADE SHOP",UDim2.fromOffset(12,9),UDim2.new(1,-65,0,30),20).ZIndex=6
local close=button(shop,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,30),Color3.fromRGB(255,170,170),function() shop.Visible=false end);close.ZIndex=6
local list=Instance.new("ScrollingFrame");list.BackgroundTransparency=1;list.BorderSizePixel=0;list.Position=UDim2.fromOffset(10,49);list.Size=UDim2.new(1,-20,1,-59);list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ScrollBarThickness=5;list.ZIndex=6;list.Parent=shop
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,8);layout.Parent=list
local rows={}
local function rowFor(u)
 local f=panel(list,UDim2.new(),UDim2.new(1,-7,0,65));f.ZIndex=6
 local name=label(f,u.name,UDim2.fromOffset(8,3),UDim2.new(1,-125,0,24),15);name.ZIndex=7
 local desc=label(f,u.desc,UDim2.fromOffset(8,27),UDim2.new(1,-125,0,17),12);desc.ZIndex=7
 local lv=label(f,"LEVEL 0",UDim2.fromOffset(8,45),UDim2.new(1,-125,0,15),11);lv.ZIndex=7
 local key=u.key;local buy=button(f,"$0",UDim2.new(1,-108,0,12),UDim2.fromOffset(98,34),green,function() action:FireServer("buy",key) end);buy.ZIndex=7
 local r={level=lv,buy=buy};rows[key]=r;return r
end
local upgradesBtn=button(gui,"UPGRADES [B]",UDim2.fromOffset(12,143),UDim2.fromOffset(154,38),gold,function() shop.Visible=not shop.Visible end)
local auto=button(gui,"AUTO CLEAN: ON",UDim2.fromOffset(12,189),UDim2.fromOffset(154,35),green,function() action:FireServer("auto") end)

local play,cycleAudio = startAudio(gui,getView)
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,231),UDim2.fromOffset(154,31),paper)
soundBtn.Activated:Connect(function() soundBtn.Text=cycleAudio() end)
local returnBtn=button(gui,"RETURN TO FLOOR",UDim2.fromOffset(12,269),UDim2.fromOffset(154,31),paper,function() action:FireServer("return") end)
local clean=button(gui,"CLEAN [E]",UDim2.new(.5,-130,1,-62),UDim2.fromOffset(112,42),green,function() action:FireServer("clean") end)
local sweepBtn=button(gui,"POWER SWEEP 0%",UDim2.new(.5,-8,1,-62),UDim2.fromOffset(145,42),blue,function() action:FireServer("sweep") end)
local target=label(gui,'',UDim2.new(.5,-95,1,-93),UDim2.fromOffset(190,24),13,ink);target.TextXAlignment=Enum.TextXAlignment.Center;target.TextStrokeColor3=Color3.fromHex("182642");target.TextStrokeTransparency=.15
local combo=label(gui,"",UDim2.new(.5,-100,0,166),UDim2.fromOffset(200,32),20,gold);combo.TextXAlignment=Enum.TextXAlignment.Center;combo.TextStrokeTransparency=.2
local toast=label(gui,"",UDim2.new(.5,-170,.29,0),UDim2.fromOffset(340,55),24,green);toast.TextXAlignment=Enum.TextXAlignment.Center;toast.TextStrokeTransparency=.2
local complete=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.86,0,0,230));complete.AnchorPoint=Vector2.new(.5,.5);complete.Visible=false;complete.ZIndex=4
local completeConstraint=Instance.new("UISizeConstraint");completeConstraint.MaxSize=Vector2.new(420,230);completeConstraint.Parent=complete
local heading=label(complete,"FLOOR COMPLETE!",UDim2.fromOffset(12,12),UDim2.new(1,-24,0,35),23);heading.TextXAlignment=Enum.TextXAlignment.Center;heading.ZIndex=5
local nextText=label(complete,"Next room",UDim2.fromOffset(12,57),UDim2.new(1,-24,0,28),16);nextText.TextXAlignment=Enum.TextXAlignment.Center;nextText.ZIndex=5
local rewardText=label(complete,"",UDim2.fromOffset(15,88),UDim2.new(1,-30,0,22),13,mutedText);rewardText.TextXAlignment=Enum.TextXAlignment.Center;rewardText.ZIndex=5
local nextBtn=button(complete,"TAKE ELEVATOR",UDim2.fromOffset(15,119),UDim2.new(1,-30,0,46),green,function() action:FireServer("next") end);nextBtn.ZIndex=5
local shopBtn=button(complete,"BUY UPGRADES",UDim2.fromOffset(15,177),UDim2.new(1,-30,0,36),gold,function() shop.Visible=true end);shopBtn.ZIndex=5
local welcome=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.85,0,0,150));welcome.AnchorPoint=Vector2.new(.5,.5);welcome.Visible=false;welcome.ZIndex=8
local welcomeConstraint=Instance.new("UISizeConstraint");welcomeConstraint.MaxSize=Vector2.new(350,150);welcomeConstraint.Parent=welcome
local wl=label(welcome,"WELCOME BACK!",UDim2.fromOffset(12,10),UDim2.new(1,-24,0,28),20);wl.TextXAlignment=Enum.TextXAlignment.Center;wl.ZIndex=9
local earned=label(welcome,"",UDim2.fromOffset(12,45),UDim2.new(1,-24,0,34),24,green);earned.TextXAlignment=Enum.TextXAlignment.Center;earned.ZIndex=9
local nice=button(welcome,"NICE! (Already credited)",UDim2.fromOffset(12,94),UDim2.new(1,-24,0,40),green,function() welcome.Visible=false end);nice.ZIndex=9
local getOverview = function() return overview end
animateFloor(localFX,marker,getView,isFast,getOverview)
startCompanion(localFX,getView,isFast,getOverview)
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil;local lastPct=-1;local lastFloor=0
local armory,store,refreshWorkshop,showReward=createWorkshop(gui,action)
local armoryBtn=button(gui,"EQUIPMENT [R]",UDim2.fromOffset(12,307),UDim2.fromOffset(154,34),blue,function() store.Visible=false;armory.Visible=not armory.Visible;shop.Visible=false end)
local storeBtn=button(gui,"ROBUX SHOP",UDim2.fromOffset(12,349),UDim2.fromOffset(154,34),gold,function() armory.Visible=false;store.Visible=not store.Visible;shop.Visible=false end)
storeBtn.Visible=false
local draft=panel(gui,UDim2.new(.5,0,1,-104),UDim2.fromOffset(304,68))
draft.AnchorPoint=Vector2.new(.5,1);draft.Visible=false
local caption=label(draft,"PICK ONE BOOST FOR THIS FLOOR",UDim2.fromOffset(6,3),UDim2.new(1,-12,0,19),12)
caption.TextXAlignment=Enum.TextXAlignment.Center
local picks={}
for j=1,2 do
 local i=j
 picks[i]=button(draft,"",UDim2.fromOffset(7+(i-1)*148,24),UDim2.fromOffset(142,37),i==1 and green or gold,function()
  if current then
   local a,b=Economy.offer(current.level)
   action:FireServer("perk",i==1 and a or b)
  end
 end)
end
local bossPanel=panel(gui,UDim2.new(.5,0,0,15),UDim2.new(.45,0,0,73));bossPanel.AnchorPoint=Vector2.new(.5,0);bossPanel.Visible=false
local bossLimit=Instance.new("UISizeConstraint");bossLimit.MaxSize=Vector2.new(380,73);bossLimit.Parent=bossPanel
local bossTitle=label(bossPanel,"BOSS",UDim2.fromOffset(10,5),UDim2.new(1,-20,0,24),19);bossTitle.TextXAlignment=Enum.TextXAlignment.Center
local bossBar=Instance.new("Frame");bossBar.Size=UDim2.new(1,-20,0,15);bossBar.Position=UDim2.fromOffset(10,31);bossBar.BackgroundColor3=Color3.fromRGB(218,224,232);bossBar.ClipsDescendants=true;bossBar.Parent=bossPanel;round(bossBar,7)
local bossFill=Instance.new("Frame");bossFill.BackgroundColor3=Color3.fromRGB(235,115,101);bossFill.Size=UDim2.fromScale(1,1);bossFill.BorderSizePixel=0;bossFill.Parent=bossBar;round(bossFill,7)
local bossHelp=label(bossPanel,"Clean at close range. Dodge the orange circle.",UDim2.fromOffset(10,49),UDim2.new(1,-20,0,20),11,mutedText);bossHelp.TextXAlignment=Enum.TextXAlignment.Center
local hints={blast="BLAST  /  Leave the circle",mark="LOCK ON  /  Move off the mark",lane="BEAM  /  Sidestep",cross="CROSS  /  Run diagonally"}
local function paintFight(v)
 draft.Visible=not v.perk and not v.done and not v.ascending and not v.bossHp and not overview
 local a,b=Economy.offer(v.level)
 picks[1].Text=Economy.perks[a];picks[2].Text=Economy.perks[b]
 local available=false
 for _,pass in ipairs(v.passes or {}) do available=available or pass.available==true end
 storeBtn.Visible=available
 if v.bossHp then
  bossTitle.Text=v.bossName..(v.bossHp<=v.bossMax*.5 and "  /  RAGE" or "")
  bossHelp.Text=hints[v.warning] or (v.stunned and "Recovering..." or v.exposed and "OPEN!  1.8x damage" or "Get close to attack. Dodge to charge Q.")
  bossFill.BackgroundColor3=v.warning and Color3.fromRGB(255,92,48) or v.exposed and green or Color3.fromRGB(234,77,121)
 end
end
local tip=label(gui,"Walk near a mess to clean it. Q unleashes a charged sweep.",UDim2.new(.5,-185,1,-117),UDim2.fromOffset(370,20),12,ink);tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeColor3=Color3.fromHex("182642");tip.TextStrokeTransparency=.1
local liftOverlay=Instance.new("Frame");liftOverlay.Size=UDim2.fromScale(1,1);liftOverlay.BackgroundColor3=Color3.fromRGB(20,38,54);liftOverlay.BackgroundTransparency=1;liftOverlay.Visible=false;liftOverlay.ZIndex=30;liftOverlay.Parent=gui
local liftLabel=label(liftOverlay,"ASCENDING",UDim2.new(.1,0,.43,0),UDim2.new(.8,0,0,52),32,Color3.new(1,1,1));liftLabel.TextXAlignment=Enum.TextXAlignment.Center;liftLabel.ZIndex=31
update.OnClientEvent:Connect(function(v)
 if v.event then
  if v.event=="bossHit" then
   cameraKick(.85)
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   if root and typeof(v.position)=="Vector3" and v.position.Magnitude>.5 then
    local velocity=root.AssemblyLinearVelocity
    local push=Vector3.new(v.position.X,0,v.position.Z).Unit
    if velocity:Dot(push)<23 then root.AssemblyLinearVelocity=push*30+Vector3.new(0,math.max(velocity.Y,10),0) end
   end
  elseif v.event=="sweep" then cameraKick(.3) end
  if v.event=="equipment" then showReward(v) end
  if v.event=="coin" and v.position then cleaningFX(v.position,false,v.amount);play("coin");return end
  if v.position and (v.event=="coin" or v.event=="gold") then cleaningFX(v.position,v.event=="gold",v.amount) end
  if v.event=="ascend" then setOverview(false);liftOverlay.Visible=true;liftLabel.Text="FLOOR "..money(v.amount);liftOverlay.BackgroundTransparency=.85;TweenService:Create(liftOverlay,TweenInfo.new(.2),{BackgroundTransparency=.4}):Play();task.delay(1.3,function() TweenService:Create(liftOverlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();task.wait(.26);liftOverlay.Visible=false end) end
  play(v.event);toastId+=1;local id=toastId;local messages={perk="BOOST EQUIPPED",dodge="DODGED! +40 CHARGE",equipment=v.name or "NEW EQUIPMENT",bossStart="BOSS CHALLENGE!",bossWarn="DODGE THE RED AREA!",bossHit="KNOCKED BACK!",bossWin="BOSS DEFEATED! +$"..money(v.amount),upgrade="UPGRADE PURCHASED!",complete="FLOOR COMPLETE! +$"..money(v.amount),gold="GOLDEN MESS! +$"..money(v.amount),contract="CONTRACT COMPLETE! +$"..money(v.amount),sweep="POWER SWEEP!",ascend="ASCENDING TO FLOOR "..money(v.amount)};toast.Text=messages[v.event] or ("+$"..money(v.amount));toast.TextColor3=v.event=="gold" and gold or green;toast.TextTransparency=0;task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;currentView=v;startup.Visible=false;
 bossPanel.Visible=v.bossHp~=nil;paintFight(v)
 if bossPanel.Visible and overview then setOverview(false) end
 local hideSide=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X<700 and workspace.CurrentCamera.ViewportSize.Y>=540 and bossPanel.Visible
 if hideSide and overview then setOverview(false) end
 towerBtn.Visible=not hideSide;qualityBtn.Visible=not hideSide
 upgradesBtn.Visible=not hideSide;auto.Visible=not hideSide
 armoryBtn.Visible=not hideSide
 refreshWorkshop(v)
 tip.Visible=v.perk~=nil and v.level==1 and v.cleaned<6 and not v.done;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes | Best x"..tostring(v.bestCombo or 0);level.Text="FLOOR "..v.level..(v.milestone and " / MILESTONE" or "");title.Text=v.house;altitude.Text=v.modifier..(v.perk and "  /  "..Economy.perks[v.perk] or "")
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;if pct~=lastPct or lastFloor~=v.level then lastPct=pct;lastFloor=v.level;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play() end;progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text=v.bossHp and "Defeat the boss to ascend" or ("Completion: $"..money(v.bonus));local ct=v.contract;contract.Text=ct and (v.contractPaid and "Contract completed" or ("Contract: "..math.min(v.total-v.left,ct.target).."/"..ct.target.."  +$"..money(ct.reward))) or "";sweepBtn.Text=(v.charge or 0)>=100 and "POWER SWEEP [Q]" or ("POWER SWEEP "..math.floor(v.charge or 0).."%");sweepBtn.BackgroundColor3=(v.charge or 0)>=100 and gold or blue;auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done and not v.ascending;heading.Text="FLOOR "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse;rewardText.Text=v.milestone and (v.bossWins==1 and "+4 salvage  /  Bubble Buddy unlocked!" or string.format("+4 salvage  /  Mastery x%.2f",Economy.mastery(v.bossWins))) or ("+1 salvage  /  Boss on floor "..(v.level+5-v.level%5))
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then brand.Text="TYCOON | STUDIO TEST" end
end)
local shownTarget,shownIndex,shownLevel,shownBoss
RunService.RenderStepped:Connect(function(dt)
 local v=currentView
 if not v then return end
 local blend=1-math.exp(-math.min(dt,.1)*16)
 if v.target then
  if not shownTarget or shownIndex~=v.targetIndex or shownLevel~=v.level then shownTarget=v.target end
  shownTarget+=(v.target-shownTarget)*blend
  shownIndex=v.targetIndex;shownLevel=v.level
  target.Text="CLEANING "..math.clamp(math.floor((1-shownTarget)*100+.5),0,100).."%"
 else shownTarget=nil;target.Text="" end
 if v.bossHp and v.bossMax then
  local ratio=math.clamp(v.bossHp/v.bossMax,0,1)
  shownBoss=shownBoss and shownBoss+(ratio-shownBoss)*blend or ratio
  bossFill.Size=UDim2.fromScale(shownBoss,1)
 else shownBoss=nil end
end)
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible elseif input.KeyCode==Enum.KeyCode.E then action:FireServer("clean") elseif input.KeyCode==Enum.KeyCode.Q then action:FireServer("sweep") elseif input.KeyCode==Enum.KeyCode.V then setOverview(not overview) elseif input.KeyCode==Enum.KeyCode.R then store.Visible=false;armory.Visible=not armory.Visible;shop.Visible=false end
end)
task.spawn(function() while not current do action:FireServer("ready");task.wait(1) end end)

local holding=false
clean.MouseButton1Down:Connect(function() holding=true end);clean.MouseButton1Up:Connect(function() holding=false end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then holding=false end end)
task.spawn(function() while true do task.wait(.22);if holding or UserInputService:IsKeyDown(Enum.KeyCode.E) then action:FireServer("clean") end end end)
local function responsive()
 local cam=workspace.CurrentCamera;if not cam then return end;local width,height=cam.ViewportSize.X,cam.ViewportSize.Y;local small=width<540 or height<470
 wallet.Size=UDim2.fromOffset(small and math.min(160,width*.45) or 208,119);job.Size=UDim2.fromOffset(small and math.min(185,width*.49) or 244,151)
 upgradesBtn.Size=UDim2.fromOffset(small and 126 or 154,38);auto.Size=UDim2.fromOffset(small and 126 or 154,35);soundBtn.Size=UDim2.fromOffset(small and 126 or 154,31);returnBtn.Size=UDim2.fromOffset(small and 126 or 154,31)
 tip.Size=UDim2.fromOffset(math.min(370,width-20),20);tip.Position=UDim2.new(.5,-math.min(370,width-20)/2,1,-117)
 towerBtn.Size=UDim2.fromOffset(small and 126 or 154,35);qualityBtn.Size=UDim2.fromOffset(small and 126 or 154,31)
 armoryBtn.Size=UDim2.fromOffset(small and 126 or 154,34);storeBtn.Size=armoryBtn.Size
 local compact=height<540
 local narrow=width<820
 local scale=compact and .72 or 1
 for _,item in ipairs({wallet,job,upgradesBtn,auto,soundBtn,returnBtn,armoryBtn,storeBtn,towerBtn,qualityBtn}) do
  local ui=item:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
  ui.Parent=item;ui.Scale=scale;item:SetAttribute("ButtonScale",scale)
 end
 armoryBtn.Position=UDim2.fromOffset(12,compact and 166 or 231)
 storeBtn.Position=UDim2.fromOffset(12,compact and 224 or 349)
 soundBtn.Position=UDim2.fromOffset(12,compact and 195 or 272)
 returnBtn.Position=UDim2.fromOffset(12,312);returnBtn.Visible=not compact
 upgradesBtn.Position=UDim2.fromOffset(12,compact and 101 or 143)
 auto.Position=UDim2.fromOffset(12,compact and 134 or 189)
 towerBtn.Position=UDim2.new(1,-12,0,compact and 122 or 174)
 qualityBtn.Position=UDim2.new(1,-12,0,compact and 153 or 216)
 perfLabel.Visible=not compact
 bossPanel.Position=UDim2.new(.5,0,0,(width<560 or (not compact and width<700)) and (compact and 116 or 169) or 10)
 bossPanel.Size=UDim2.new(0,math.clamp(width-(width<560 and 24 or compact and 302 or 508),160,370),0,73)
 draft.Position=UDim2.new(.5,0,1,compact and -72 or -103)
 combo.Visible=not small
 if narrow and not compact then
  bossPanel.ZIndex=3
 end
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive) end;responsive()
