local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local SoundService=game:GetService("SoundService")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("CleanRemotes",10)
if not remotes then
 local g=Instance.new("ScreenGui");g.Name="CleanStartupError";g.Parent=player:WaitForChild("PlayerGui");local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,100);t.Position=UDim2.new(.05,0,.4,0);t.TextWrapped=true;t.TextScaled=true;t.Text="Server did not start. Open the Studio Output or press F9 for diagnostics.";t.Parent=g;return
end
local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local gui=Instance.new("ScreenGui");gui.Name="CleanHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild("PlayerGui")
player.CameraMaxZoomDistance=130
local overview=false;local currentView;local controls;task.spawn(function() local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end);if ok then controls=result;if overview then controls:Disable() end end end);local lowGraphics=false;local viewAngle=.85;local lastFrame=0;local frames=0;local lastFps=os.clock()
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ink=Color3.fromRGB(32,47,64);local paper=Color3.fromRGB(250,252,255);local green=Color3.fromRGB(111,230,171);local gold=Color3.fromRGB(255,215,109);local blue=Color3.fromRGB(164,209,250);local mutedText=Color3.fromRGB(94,114,133)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function stroke(o) local s=Instance.new("UIStroke");s.Color=Color3.fromRGB(121,150,172);s.Thickness=1.5;s.Transparency=.2;s.Parent=o end
local function panel(parent,pos,size)
 local f=Instance.new("Frame");f.Position=pos;f.Size=size;f.BackgroundColor3=paper;f.BorderSizePixel=0;round(f);stroke(f);f.Parent=parent;return f
end
local function label(parent,text,pos,size,fontSize,c)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=pos;l.Size=size;l.Text=text;l.Font=Enum.Font.GothamMedium;l.TextColor3=c or ink;l.TextScaled=true;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.None;l.Parent=parent;local lim=Instance.new("UITextSizeConstraint");lim.MinTextSize=8;lim.MaxTextSize=fontSize;lim.Parent=l;return l
end
local function button(parent,text,pos,size,c,fn)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.BackgroundColor3=c or green;b.TextColor3=ink;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextScaled=true;b.TextSize=14;b.AutoButtonColor=true;round(b,9);stroke(b);b.Parent=parent;local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=9;limit.MaxTextSize=15;limit.Parent=b;local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,6);pad.PaddingRight=UDim.new(0,6);pad.Parent=b;if fn then b.Activated:Connect(fn) end;return b
end
local function money(n)
 if n>=1e15 then return string.format("%.2e",n) elseif n>=1e9 then return string.format("%.2fB",n/1e9) elseif n>=1e6 then return string.format("%.2fM",n/1e6) end
 local s=tostring(math.floor(n));local a=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","");return a
end
local wallet=panel(gui,UDim2.fromOffset(12,10),UDim2.fromOffset(208,119))
local brand=label(wallet,"CLEANING TYCOON",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,20),14,mutedText);brand.Font=Enum.Font.GothamBold
local cash=label(wallet,"$0",UDim2.fromOffset(12,28),UDim2.new(1,-24,0,38),30,Color3.fromRGB(20,155,91));cash.Font=Enum.Font.GothamBold
local income=label(wallet,"+$0.25/sec passive",UDim2.fromOffset(10,65),UDim2.new(1,-20,0,20),12,Color3.fromRGB(26,138,99))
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
local qualityBtn=button(gui,"GRAPHICS: HIGH",UDim2.new(1,-12,0,216),UDim2.fromOffset(154,31),paper);qualityBtn.AnchorPoint=Vector2.new(1,0)
local perfLabel=label(gui,"",UDim2.new(1,-166,0,251),UDim2.fromOffset(154,20),11,ink);perfLabel.TextXAlignment=Enum.TextXAlignment.Right;perfLabel.TextStrokeColor3=paper;perfLabel.TextStrokeTransparency=.2
local function setOverview(value)
 overview=value;local cam=workspace.CurrentCamera;if not cam then return end
 towerBtn.Text=overview and "PLAY VIEW [V]" or "TOWER VIEW [V]"
 if overview then if controls then controls:Disable() end;cam.CameraType=Enum.CameraType.Scriptable
 else if controls then controls:Enable() end;cam.CameraType=Enum.CameraType.Custom;local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if hum then cam.CameraSubject=hum end end
end
towerBtn.Activated:Connect(function() setOverview(not overview) end)
qualityBtn.Activated:Connect(function()
 lowGraphics=not lowGraphics;qualityBtn.Text=lowGraphics and "GRAPHICS: FAST" or "GRAPHICS: HIGH"
 Lighting.GlobalShadows=not lowGraphics
 for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("BloomEffect") then fx.Enabled=not lowGraphics end end
end)
local localFX=Instance.new("Folder");localFX.Name="LocalCleaningEffects";localFX.Parent=workspace
local marker=Instance.new("Part");marker.Name="CleaningTarget";marker.Shape=Enum.PartType.Cylinder;marker.Size=Vector3.new(.08,3.3,3.3);marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false;marker.CastShadow=false;marker.Material=Enum.Material.Neon;marker.Color=Color3.fromRGB(107,236,187);marker.Transparency=1;marker.Parent=localFX
local fxCount=0
local function cleaningFX(position,goldMess,amount)
 if typeof(position)~="Vector3" or fxCount>=8 then return end
 fxCount+=1
 local p=Instance.new("Part");p.Size=Vector3.one*.1;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Position=position+Vector3.new(0,.6,0);p.Parent=localFX
 local em=Instance.new("ParticleEmitter");em.Texture="rbxasset://textures/particles/sparkles_main.dds";em.Rate=0;em.Lifetime=NumberRange.new(.25,.55);em.Speed=NumberRange.new(3,6);em.SpreadAngle=Vector2.new(160,160);em.Color=ColorSequence.new(goldMess and gold or green,Color3.new(1,1,1));em.Parent=p;em:Emit(lowGraphics and 5 or 12)
 local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(100,32);tag.StudsOffset=Vector3.new(0,1.2,0);tag.AlwaysOnTop=true;tag.MaxDistance=60;tag.Parent=p
 local t=label(tag,"+$"..tostring(math.floor(amount)),UDim2.fromScale(0,0),UDim2.fromScale(1,1),19,goldMess and gold or green);t.TextXAlignment=Enum.TextXAlignment.Center;t.TextStrokeTransparency=.25;t.Font=Enum.Font.GothamBold
 TweenService:Create(tag,TweenInfo.new(.65,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffset=Vector3.new(0,3.5,0)}):Play();TweenService:Create(t,TweenInfo.new(.65),{TextTransparency=1,TextStrokeTransparency=1}):Play()
 Debris:AddItem(p,.8);task.delay(.8,function() fxCount=math.max(0,fxCount-1) end)
end
RunService.RenderStepped:Connect(function(dt)
 frames+=1;local now=os.clock();if now-lastFps>=1 then perfLabel.Text=math.floor(frames/(now-lastFps)+.5).." FPS";frames=0;lastFps=now end
 local v=currentView;local cam=workspace.CurrentCamera
 if v and v.targetPosition and not overview then marker.CFrame=CFrame.new(v.targetPosition+Vector3.new(0,.06,0))*CFrame.Angles(0,0,math.pi/2);marker.Transparency=.78+.08*math.sin(now*6) else marker.Transparency=1 end
 if overview and cam and v and v.origin then
  if UserInputService:IsKeyDown(Enum.KeyCode.Left) or UserInputService:IsKeyDown(Enum.KeyCode.A) then viewAngle-=dt*.8 end
  if UserInputService:IsKeyDown(Enum.KeyCode.Right) or UserInputService:IsKeyDown(Enum.KeyCode.D) then viewAngle+=dt*.8 end
  local floors=math.min(4,(v.level-1)%256);local center=v.origin-Vector3.new(0,floors*11,0);local distance=math.max(v.width or 72,v.depth or 54)*1.25+floors*13
  local target=CFrame.lookAt(center+Vector3.new(math.sin(viewAngle)*distance,22+floors*5,math.cos(viewAngle)*distance),center)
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
local muted=false
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,231),UDim2.fromOffset(154,31),paper,function() muted=not muted end)
soundBtn.Activated:Connect(function() soundBtn.Text=muted and "SOUND: OFF" or "SOUND: ON" end)
local returnBtn=button(gui,"RETURN TO FLOOR",UDim2.fromOffset(12,269),UDim2.fromOffset(154,31),paper,function() action:FireServer("return") end)
local clean=button(gui,"CLEAN [E]",UDim2.new(.5,-130,1,-62),UDim2.fromOffset(112,42),green,function() action:FireServer("clean") end)
local sweepBtn=button(gui,"POWER SWEEP 0%",UDim2.new(.5,-8,1,-62),UDim2.fromOffset(145,42),blue,function() action:FireServer("sweep") end)
local target=label(gui,'',UDim2.new(.5,-95,1,-93),UDim2.fromOffset(190,24),13,ink);target.TextXAlignment=Enum.TextXAlignment.Center;target.TextStrokeColor3=paper;target.TextStrokeTransparency=.15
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
local earned=label(welcome,"",UDim2.fromOffset(12,45),UDim2.new(1,-24,0,34),24,Color3.fromRGB(20,155,91));earned.TextXAlignment=Enum.TextXAlignment.Center;earned.ZIndex=9
local nice=button(welcome,"NICE! (Already credited)",UDim2.fromOffset(12,94),UDim2.new(1,-24,0,40),green,function() welcome.Visible=false end);nice.ZIndex=9
local function play(kind)
 if muted then return end
 local s=Instance.new("Sound");s.SoundId="rbxasset://sounds/electronicpingshort.wav";s.Volume=kind=="coin" and .25 or .45;s.PlaybackSpeed=kind=="upgrade" and .85 or kind=="complete" and 1.4 or kind=="gold" and 1.65 or kind=="contract" and 1.25 or 1.1;s.Parent=SoundService;s:Play();game:GetService("Debris"):AddItem(s,3)
end
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil;local lastPct=-1;local lastFloor=0
local tip=label(gui,"Walk near a mess to clean it. Q unleashes a charged sweep.",UDim2.new(.5,-185,1,-117),UDim2.fromOffset(370,20),12,ink);tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeColor3=paper;tip.TextStrokeTransparency=.1
local liftOverlay=Instance.new("Frame");liftOverlay.Size=UDim2.fromScale(1,1);liftOverlay.BackgroundColor3=Color3.fromRGB(20,38,54);liftOverlay.BackgroundTransparency=1;liftOverlay.Visible=false;liftOverlay.ZIndex=30;liftOverlay.Parent=gui
local liftLabel=label(liftOverlay,"ASCENDING",UDim2.new(.1,0,.43,0),UDim2.new(.8,0,0,52),32,Color3.new(1,1,1));liftLabel.TextXAlignment=Enum.TextXAlignment.Center;liftLabel.ZIndex=31
update.OnClientEvent:Connect(function(v)
 if v.event then
  if v.position and (v.event=="coin" or v.event=="gold") then cleaningFX(v.position,v.event=="gold",v.amount) end
  if v.event=="ascend" then setOverview(false);liftOverlay.Visible=true;liftLabel.Text="FLOOR "..money(v.amount);liftOverlay.BackgroundTransparency=.85;TweenService:Create(liftOverlay,TweenInfo.new(.2),{BackgroundTransparency=.4}):Play();task.delay(1.3,function() TweenService:Create(liftOverlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();task.wait(.26);liftOverlay.Visible=false end) end
  play(v.event);toastId+=1;local id=toastId;local messages={upgrade="UPGRADE PURCHASED!",complete="FLOOR COMPLETE! +$"..money(v.amount),gold="GOLDEN MESS! +$"..money(v.amount),contract="CONTRACT COMPLETE! +$"..money(v.amount),sweep="POWER SWEEP!",ascend="ASCENDING TO FLOOR "..money(v.amount)};toast.Text=messages[v.event] or ("+$"..money(v.amount));toast.TextColor3=v.event=="gold" and gold or green;toast.TextTransparency=0;task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;currentView=v;startup.Visible=false;tip.Visible=v.level==1 and v.cleaned<6 and not v.done;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes | Best x"..tostring(v.bestCombo or 0);level.Text="FLOOR "..v.level..(v.milestone and " / MILESTONE" or "");title.Text=v.house;altitude.Text="Altitude: "..money(v.altitude or 0).." studs"
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;if pct~=lastPct or lastFloor~=v.level then lastPct=pct;lastFloor=v.level;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play() end;progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text="Completion: $"..money(v.bonus);local ct=v.contract;contract.Text=ct and (v.contractPaid and "Contract completed" or ("Contract: "..math.min(v.total-v.left,ct.target).."/"..ct.target.."  +$"..money(ct.reward))) or "";sweepBtn.Text=(v.charge or 0)>=100 and "POWER SWEEP [Q]" or ("POWER SWEEP "..math.floor(v.charge or 0).."%");sweepBtn.BackgroundColor3=(v.charge or 0)>=100 and gold or blue;auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 target.Text=v.target and ('CLEANING '..math.floor((1-v.target)*100)..'%') or '';combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done and not v.ascending;heading.Text="FLOOR "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse;rewardText.Text=v.milestone and "Milestone bonus: 2x reward!" or "Your company keeps earning offline."
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then brand.Text="TYCOON | STUDIO TEST" end
end)
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible elseif input.KeyCode==Enum.KeyCode.E then action:FireServer("clean") elseif input.KeyCode==Enum.KeyCode.Q then action:FireServer("sweep") elseif input.KeyCode==Enum.KeyCode.V then setOverview(not overview) end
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
 if small and height<420 then soundBtn.Visible=false;returnBtn.Visible=false;perfLabel.Visible=false else soundBtn.Visible=true;returnBtn.Visible=true;perfLabel.Visible=true end
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive) end;responsive()
