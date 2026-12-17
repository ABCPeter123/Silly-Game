local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local SoundService=game:GetService("SoundService")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("CleanRemotes",10)
if not remotes then
 local g=Instance.new("ScreenGui");g.Name="CleanStartupError";g.Parent=player:WaitForChild("PlayerGui");local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,100);t.Position=UDim2.new(.05,0,.4,0);t.TextWrapped=true;t.TextScaled=true;t.Text="Server did not start. Open the Studio Output or press F9 for diagnostics.";t.Parent=g;return
end
local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local gui=Instance.new("ScreenGui");gui.Name="CleanHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild("PlayerGui")
player.CameraMaxZoomDistance=75
local ink=Color3.fromRGB(38,53,74);local paper=Color3.fromRGB(255,253,245);local green=Color3.fromRGB(124,235,165);local gold=Color3.fromRGB(255,216,104)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function stroke(o) local s=Instance.new("UIStroke");s.Color=ink;s.Thickness=2;s.Parent=o end
local function panel(parent,pos,size)
 local f=Instance.new("Frame");f.Position=pos;f.Size=size;f.BackgroundColor3=paper;f.BorderSizePixel=0;round(f);stroke(f);f.Parent=parent;return f
end
local function label(parent,text,pos,size,fontSize,c)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=pos;l.Size=size;l.Text=text;l.Font=Enum.Font.GothamBold;l.TextColor3=c or ink;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.AtEnd;l.Parent=parent;return l
end
local function button(parent,text,pos,size,c,fn)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.BackgroundColor3=c or green;b.TextColor3=ink;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextSize=14;b.AutoButtonColor=true;round(b,9);stroke(b);b.Parent=parent;if fn then b.Activated:Connect(fn) end;return b
end
local function money(n)
 if n>=1e15 then return string.format("%.2e",n) elseif n>=1e9 then return string.format("%.2fB",n/1e9) elseif n>=1e6 then return string.format("%.2fM",n/1e6) end
 local s=tostring(math.floor(n));local a=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","");return a
end
local wallet=panel(gui,UDim2.fromOffset(12,10),UDim2.fromOffset(190,112))
label(wallet,"CLEAN THE HOUSE!",UDim2.fromOffset(10,7),UDim2.new(1,-20,0,20),15)
local cash=label(wallet,"$0",UDim2.fromOffset(10,28),UDim2.new(1,-20,0,36),27,Color3.fromRGB(20,155,91))
local income=label(wallet,"+$0.25/sec passive",UDim2.fromOffset(10,65),UDim2.new(1,-20,0,20),12,Color3.fromRGB(26,138,99))
local count=label(wallet,"Loading save...",UDim2.fromOffset(10,85),UDim2.new(1,-20,0,20),11)
local job=panel(gui,UDim2.new(1,-12,0,10),UDim2.fromOffset(205,114));job.AnchorPoint=Vector2.new(1,0)
local level=label(job,"LEVEL 1",UDim2.fromOffset(10,7),UDim2.new(1,-20,0,18),12)
local title=label(job,"Loading...",UDim2.fromOffset(10,24),UDim2.new(1,-20,0,25),17)
local bar=Instance.new("Frame");bar.Position=UDim2.fromOffset(10,53);bar.Size=UDim2.new(1,-20,0,15);bar.BackgroundColor3=Color3.fromRGB(216,227,235);bar.ClipsDescendants=true;bar.Parent=job;round(bar,7)
local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=green;fill.BorderSizePixel=0;fill.Parent=bar;round(fill,7)
local progress=label(job,"0% clean",UDim2.fromOffset(10,70),UDim2.new(1,-20,0,18),11)
local bonus=label(job,"",UDim2.fromOffset(10,89),UDim2.new(1,-20,0,18),11)
local shop=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.88,0,.76,0));shop.AnchorPoint=Vector2.new(.5,.5);shop.Visible=false;shop.ZIndex=5
local shopConstraint=Instance.new("UISizeConstraint");shopConstraint.MaxSize=Vector2.new(430,460);shopConstraint.Parent=shop
label(shop,"UPGRADE SHOP",UDim2.fromOffset(12,9),UDim2.new(1,-65,0,30),20).ZIndex=6
local close=button(shop,"X",UDim2.new(1,-47,0,10),UDim2.fromOffset(36,30),Color3.fromRGB(255,170,170),function() shop.Visible=false end);close.ZIndex=6
local list=Instance.new("ScrollingFrame");list.BackgroundTransparency=1;list.BorderSizePixel=0;list.Position=UDim2.fromOffset(10,49);list.Size=UDim2.new(1,-20,1,-59);list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ScrollBarThickness=5;list.ZIndex=6;list.Parent=shop
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,8);layout.Parent=list
local rows={}
local function rowFor(u)
 local f=panel(list,UDim2.new(),UDim2.new(1,-7,0,58));f.ZIndex=6
 local name=label(f,u.name,UDim2.fromOffset(8,3),UDim2.new(1,-125,0,21),14);name.ZIndex=7
 local desc=label(f,u.desc,UDim2.fromOffset(8,24),UDim2.new(1,-125,0,15),10);desc.ZIndex=7
 local lv=label(f,"LEVEL 0",UDim2.fromOffset(8,39),UDim2.new(1,-125,0,15),10);lv.ZIndex=7
 local key=u.key;local buy=button(f,"$0",UDim2.new(1,-108,0,12),UDim2.fromOffset(98,34),green,function() action:FireServer("buy",key) end);buy.ZIndex=7
 local r={level=lv,buy=buy};rows[key]=r;return r
end
button(gui,"UPGRADES",UDim2.fromOffset(12,135),UDim2.fromOffset(154,38),gold,function() shop.Visible=not shop.Visible end)
local auto=button(gui,"AUTO CLEAN: ON",UDim2.fromOffset(12,181),UDim2.fromOffset(154,35),green,function() action:FireServer("auto") end)
local muted=false
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,223),UDim2.fromOffset(154,31),paper,function() muted=not muted end)
soundBtn.Activated:Connect(function() soundBtn.Text=muted and "SOUND: OFF" or "SOUND: ON" end)
button(gui,"RETURN TO ROOM",UDim2.fromOffset(12,261),UDim2.fromOffset(154,31),paper,function() action:FireServer("return") end)
local clean=button(gui,"CLEAN",UDim2.new(.5,-55,1,-60),UDim2.fromOffset(110,42),green,function() action:FireServer("clean") end)
local target=label(gui,'',UDim2.new(.5,-95,1,-93),UDim2.fromOffset(190,24),13,ink);target.TextXAlignment=Enum.TextXAlignment.Center;target.TextStrokeColor3=paper;target.TextStrokeTransparency=.15
local combo=label(gui,"",UDim2.new(.5,-100,0,140),UDim2.fromOffset(200,32),20,gold);combo.TextXAlignment=Enum.TextXAlignment.Center;combo.TextStrokeTransparency=.2
local toast=label(gui,"",UDim2.new(.5,-140,.25,0),UDim2.fromOffset(280,55),24,green);toast.TextXAlignment=Enum.TextXAlignment.Center;toast.TextStrokeTransparency=.2
local complete=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.86,0,0,190));complete.AnchorPoint=Vector2.new(.5,.5);complete.Visible=false;complete.ZIndex=4
local completeConstraint=Instance.new("UISizeConstraint");completeConstraint.MaxSize=Vector2.new(390,190);completeConstraint.Parent=complete
local heading=label(complete,"LEVEL COMPLETE!",UDim2.fromOffset(12,12),UDim2.new(1,-24,0,35),23);heading.TextXAlignment=Enum.TextXAlignment.Center;heading.ZIndex=5
local nextText=label(complete,"Next room",UDim2.fromOffset(12,57),UDim2.new(1,-24,0,28),16);nextText.TextXAlignment=Enum.TextXAlignment.Center;nextText.ZIndex=5
local nextBtn=button(complete,"NEXT LEVEL",UDim2.fromOffset(15,92),UDim2.new(1,-30,0,40),green,function() action:FireServer("next") end);nextBtn.ZIndex=5
local shopBtn=button(complete,"BUY UPGRADES",UDim2.fromOffset(15,140),UDim2.new(1,-30,0,36),gold,function() shop.Visible=true end);shopBtn.ZIndex=5
local welcome=panel(gui,UDim2.fromScale(.5,.5),UDim2.new(.85,0,0,150));welcome.AnchorPoint=Vector2.new(.5,.5);welcome.Visible=false;welcome.ZIndex=8
local welcomeConstraint=Instance.new("UISizeConstraint");welcomeConstraint.MaxSize=Vector2.new(350,150);welcomeConstraint.Parent=welcome
local wl=label(welcome,"WELCOME BACK!",UDim2.fromOffset(12,10),UDim2.new(1,-24,0,28),20);wl.TextXAlignment=Enum.TextXAlignment.Center;wl.ZIndex=9
local earned=label(welcome,"",UDim2.fromOffset(12,45),UDim2.new(1,-24,0,34),24,Color3.fromRGB(20,155,91));earned.TextXAlignment=Enum.TextXAlignment.Center;earned.ZIndex=9
local nice=button(welcome,"NICE! (Already credited)",UDim2.fromOffset(12,94),UDim2.new(1,-24,0,40),green,function() welcome.Visible=false end);nice.ZIndex=9
local function play(kind)
 if muted then return end
 local s=Instance.new("Sound");s.SoundId="rbxasset://sounds/electronicpingshort.wav";s.Volume=kind=="coin" and .25 or .45;s.PlaybackSpeed=kind=="upgrade" and .85 or kind=="complete" and 1.4 or 1.1;s.Parent=SoundService;s:Play();game:GetService("Debris"):AddItem(s,3)
end
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil
update.OnClientEvent:Connect(function(v)
 if v.event then
  play(v.event);toastId+=1;local id=toastId;toast.Text=v.event=="upgrade" and "UPGRADE PURCHASED!" or v.event=="complete" and ("LEVEL COMPLETE! +$"..money(v.amount)) or ("+$"..money(v.amount));task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;startup.Visible=false;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes • "..v.jobs.." jobs";level.Text="LEVEL "..v.level.." / ∞";title.Text=v.house
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play();progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text="Bonus: $"..money(v.bonus);auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 target.Text=v.target and ('CLEANING '..math.floor((1-v.target)*100)..'%') or '';combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done;heading.Text="LEVEL "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then count.Text="STUDIO • temporary save" end
end)
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible elseif input.KeyCode==Enum.KeyCode.E then action:FireServer("clean") end
end)
task.spawn(function() while not current do action:FireServer("ready");task.wait(1) end end)

local holding=false
clean.MouseButton1Down:Connect(function() holding=true end);clean.MouseButton1Up:Connect(function() holding=false end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then holding=false end end)
task.spawn(function() while true do task.wait(.22);if holding or UserInputService:IsKeyDown(Enum.KeyCode.E) then action:FireServer("clean") end end end)
local function responsive()
 local cam=workspace.CurrentCamera;if not cam then return end;local small=cam.ViewportSize.X<500
 wallet.Size=UDim2.fromOffset(small and 154 or 190,112);job.Size=UDim2.fromOffset(small and 160 or 205,114)
 cash.TextSize=small and 22 or 27;title.TextSize=small and 14 or 17
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive) end;responsive()
