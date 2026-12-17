local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local SoundService=game:GetService("SoundService")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Debris=game:GetService("Debris")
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
local ink=Color3.fromRGB(38,47,58);local paper=Color3.fromRGB(252,249,240);local green=Color3.fromRGB(116,220,175);local gold=Color3.fromRGB(247,204,116);local blue=Color3.fromRGB(173,208,224);local mutedText=Color3.fromRGB(98,111,121)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function stroke(o) local s=Instance.new("UIStroke");s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Color=Color3.fromRGB(121,150,172);s.Thickness=1;s.Transparency=.4;s.Parent=o end
local function panel(parent,pos,size)
 local f=Instance.new("Frame");f.Position=pos;f.Size=size;f.BackgroundColor3=paper;f.BorderSizePixel=0;round(f);stroke(f);f.Parent=parent;return f
end
local function label(parent,text,pos,size,fontSize,c)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=pos;l.Size=size;l.Text=text;l.Font=Enum.Font.GothamMedium;l.TextColor3=c or ink;l.TextScaled=true;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.None;l.Parent=parent;local lim=Instance.new("UITextSizeConstraint");lim.MinTextSize=8;lim.MaxTextSize=fontSize;lim.Parent=l;return l
end
local function button(parent,text,pos,size,c,fn)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.BackgroundColor3=c or green;b.TextColor3=ink;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextScaled=true;b.TextSize=14;b.TextStrokeTransparency=1;b.AutoButtonColor=true;round(b,11);stroke(b)
 local gradient=Instance.new("UIGradient");gradient.Rotation=90;gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(214,231,246));gradient.Parent=b
 local scale=Instance.new("UIScale");scale.Parent=b
 b.Activated:Connect(function() local base=b:GetAttribute("ButtonScale") or 1;scale.Scale=base*.92;TweenService:Create(scale,TweenInfo.new(.23,Enum.EasingStyle.Back),{Scale=base}):Play() end)
 b.Parent=parent;local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=9;limit.MaxTextSize=15;limit.Parent=b;local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,6);pad.PaddingRight=UDim.new(0,6);pad.Parent=b;if fn then b.Activated:Connect(fn) end;return b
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
local qualityBtn=button(gui,"GRAPHICS: AUTO",UDim2.new(1,-12,0,216),UDim2.fromOffset(154,31),paper);qualityBtn.AnchorPoint=Vector2.new(1,0)
local perfLabel=label(gui,"",UDim2.new(1,-166,0,251),UDim2.fromOffset(154,20),11,ink);perfLabel.TextXAlignment=Enum.TextXAlignment.Right;perfLabel.TextStrokeColor3=paper;perfLabel.TextStrokeTransparency=.2
local function setOverview(value)
 overview=value;local cam=workspace.CurrentCamera;if not cam then return end
 towerBtn.Text=overview and "PLAY VIEW [V]" or "TOWER VIEW [V]"
 if overview then if controls then controls:Disable() end;cam.CameraType=Enum.CameraType.Scriptable
 else if controls then controls:Enable() end;cam.CameraType=Enum.CameraType.Custom;local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if hum then cam.CameraSubject=hum end end
end
towerBtn.Activated:Connect(function() setOverview(not overview) end)
local refreshArt
local optionalArt={}
local function trackOptional(obj)
 if obj:IsA("BasePart") and obj:GetAttribute("OptionalArt")==true then optionalArt[obj]=true;obj.LocalTransparencyModifier=lowGraphics and 1 or 0 end
end
local function refreshOptional()
 for obj in pairs(optionalArt) do if obj.Parent then obj.LocalTransparencyModifier=lowGraphics and 1 or 0 else optionalArt[obj]=nil end end
end
task.defer(function()
 for _,obj in ipairs(workspace:GetDescendants()) do trackOptional(obj) end
 workspace.DescendantAdded:Connect(function(obj) task.defer(function() if obj.Parent then trackOptional(obj) end end) end)
 workspace.DescendantRemoving:Connect(function(obj) optionalArt[obj]=nil end)
end)
local function applyGraphics(low)
 if lowGraphics==low then return end
 lowGraphics=low;Lighting.GlobalShadows=not low
 for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("BloomEffect") then fx.Enabled=not low end end
 refreshOptional();if refreshArt then task.defer(refreshArt) end
end
qualityBtn.Activated:Connect(function()
 graphicsMode=graphicsMode=="AUTO" and "HIGH" or graphicsMode=="HIGH" and "FAST" or "AUTO"
 qualityBtn.Text="GRAPHICS: "..graphicsMode;slowFrames=0;fastFrames=0
 if graphicsMode~="AUTO" then applyGraphics(graphicsMode=="FAST") else applyGraphics(false) end
end)
local localFX=Instance.new("Folder");localFX.Name="LocalCleaningEffects";localFX.Parent=workspace
local marker=Instance.new("Part");marker.Name="CleaningTarget";marker.Shape=Enum.PartType.Cylinder;marker.Size=Vector3.new(.08,3.3,3.3);marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false;marker.CastShadow=false;marker.Material=Enum.Material.Neon;marker.Color=Color3.fromRGB(107,236,187);marker.Transparency=1;marker.Parent=localFX
-- One reusable client-side rounded mesh. Collision stays on the authoritative server parts.
-- If dynamic mesh permissions or memory are unavailable, the regular geometry remains visible.
local roundedTemplate,roundedSource
local visualFolder=Instance.new("Folder");visualFolder.Name="LocalRoundedFurniture";visualFolder.Parent=localFX
local replacements={};local artBusy=false;local artKey="";local artAvailable=true;local pendingArt=false
local function makeRoundedTemplate()
 local assets=game:GetService("AssetService")
 local mesh=assets:CreateEditableMesh();if not mesh then return nil end
 local n=Vector3.new
 local faces={{n(1,0,0),n(0,1,0),n(0,0,1)},{n(-1,0,0),n(0,1,0),n(0,0,-1)},{n(0,1,0),n(0,0,1),n(1,0,0)},{n(0,-1,0),n(0,0,1),n(-1,0,0)},{n(0,0,1),n(1,0,0),n(0,1,0)},{n(0,0,-1),n(-1,0,0),n(0,1,0)}}
 local coords={-.5,-.44,-.38,.38,.44,.5};local core=.38
 for _,face in ipairs(faces) do
  local ids,normals,uvs={},{},{}
  for i,u in ipairs(coords) do for j,v in ipairs(coords) do
   local raw=face[1]*.5+face[2]*u+face[3]*v
   local center=n(math.clamp(raw.X,-core,core),math.clamp(raw.Y,-core,core),math.clamp(raw.Z,-core,core))
   local normal=(raw-center).Unit;local p=center+normal*.12;local k=(i-1)*6+j
   ids[k]=mesh:AddVertex(p);normals[k]=mesh:AddNormal(normal);uvs[k]=mesh:AddUV(Vector2.new(u+.5,v+.5))
  end end
  local function tri(a,b,c)
   local id=mesh:AddTriangle(ids[a],ids[b],ids[c]);mesh:SetFaceNormals(id,{normals[a],normals[b],normals[c]});mesh:SetFaceUVs(id,{uvs[a],uvs[b],uvs[c]})
  end
  for i=1,5 do for j=1,5 do local a=(i-1)*6+j;tri(a,a+6,a+7);tri(a,a+7,a+1) end end
 end
 local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic})
 part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
 roundedSource=mesh;return part
end
local function restoreArt()
 for source,visual in pairs(replacements) do if source.Parent then source.LocalTransparencyModifier=0 end;visual:Destroy() end
 table.clear(replacements)
end
refreshArt=function()
 if artBusy then pendingArt=true;return end;artBusy=true;pendingArt=false
 local ok,err=pcall(function()
  local view=currentView
  if lowGraphics or not view or not artAvailable then restoreArt();return end
  if not roundedTemplate then
   local success,part=pcall(makeRoundedTemplate)
   if not success or not part then artAvailable=false;return end
   roundedTemplate=part
  end
  local plots=workspace:FindFirstChild("CleaningPlots");local own=plots and plots:FindFirstChild("Tower_"..player.UserId)
  local floor=own and own:FindFirstChild("Level_"..view.level)
  if not floor then restoreArt();return end
  for source,visual in pairs(replacements) do if not source:IsDescendantOf(floor) then if source.Parent then source.LocalTransparencyModifier=0 end;visual:Destroy();replacements[source]=nil end end
  local count=0;for _ in pairs(replacements) do count+=1 end
  for _,source in ipairs(floor:GetDescendants()) do
   if count>=36 then break end
   if source:IsA("BasePart") and source:GetAttribute("ArtBevel")==true and not replacements[source] then
    local visual=roundedTemplate:Clone()
    visual.Name="Rounded_"..source.Name;visual.Size=source.Size;visual.CFrame=source.CFrame;visual.Color=source.Color;visual.Material=source.Material;visual.CastShadow=source.CastShadow
    visual.Parent=visualFolder;source.LocalTransparencyModifier=1;replacements[source]=visual;count+=1
   end
  end
 end)
 if not ok then restoreArt();artAvailable=false;warn("Rounded furniture fallback",err) end
 artBusy=false;if pendingArt then task.defer(refreshArt) end
end
task.spawn(function()
 while gui.Parent do task.wait(1.5);if currentView then refreshArt() end end
 restoreArt();visualFolder:Destroy();if roundedTemplate then roundedTemplate:Destroy() end;if roundedSource then roundedSource:Destroy() end
end)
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
 frames+=1;local now=os.clock();if now-lastFps>=1 then local fps=math.floor(frames/(now-lastFps)+.5);perfLabel.Text=fps.." FPS";frames=0;lastFps=now;if graphicsMode=="AUTO" then if fps<43 then slowFrames+=1;fastFrames=0 elseif fps>57 then fastFrames+=1;slowFrames=0 else slowFrames=0;fastFrames=0 end;if slowFrames>=2 then applyGraphics(true);slowFrames=0 elseif fastFrames>=10 and lowGraphics then fastFrames=0 end;qualityBtn.Text=lowGraphics and "AUTO: FAST" or "AUTO: HIGH" end end
 local v=currentView;local cam=workspace.CurrentCamera
 if v and v.targetPosition and not overview then marker.CFrame=CFrame.new(v.targetPosition+Vector3.new(0,.06,0))*CFrame.Angles(0,0,math.pi/2);marker.Transparency=.78+.08*math.sin(now*6) else marker.Transparency=1 end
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
local muted=false
local musicOn=true
local soundBtn=button(gui,"SOUND: ON",UDim2.fromOffset(12,231),UDim2.fromOffset(154,31),paper,function() if muted then muted=false;musicOn=true elseif musicOn then musicOn=false else muted=true end end)
soundBtn.Activated:Connect(function() soundBtn.Text=muted and "SOUND: OFF" or musicOn and "SOUND: ON" or "FX ONLY" end)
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
-- Original step scores. A shared pool bounds polyphony during large sweeps.
local voices={}
local voice=0
local function note(pitch,gain,length,sample)
 if muted then return end
 voice=voice%14+1
 local channel=voices[voice]
 if not channel then
  channel={sound=Instance.new("Sound")}
  channel.sound.Parent=SoundService
  voices[voice]=channel
 end
 if channel.fade then channel.fade:Cancel() end
 local s=channel.sound
 s:Stop()
 s.SoundId="rbxasset://sounds/"..(sample or "electronicpingshort.wav")
 s.PlaybackSpeed=2^(pitch/12);s.Volume=gain;s:Play()
 channel.fade=TweenService:Create(s,TweenInfo.new(length,Enum.EasingStyle.Quad),{Volume=0})
 channel.fade:Play()
end
local scores={
 {0,4,7,12,9,7,4,false,2,5,9,12,11,7,2,false},
 {7,false,10,12,15,12,false,7,5,8,12,8,5,false,3,5},
 {12,7,0,4,9,4,0,false,5,9,12,16,14,9,7,false},
 {0,0,7,false,3,0,10,7,0,0,8,7,5,3,2,-2}
}
local lastCoin=0
local cues={coin={4},gold={7,12,16},contract={0,4,7},equipment={2,7,11,14},
 complete={0,4,7,12,16},bossStart={-12,-5,-9,0},bossWin={0,7,12,16,19},
 bossWarn={-5,-5},bossHit={-7,-14},dodge={7,14},perk={4,9},ascend={0,5,9,12},
 sweep={-7,0,7,12},upgrade={4,7,12}}
local function play(kind)
 if muted then return end
 if kind=="coin" then
  if os.clock()-lastCoin<.1 then return end
  lastCoin=os.clock()
 end
 if kind=="sweep" or kind=="bossHit" then note(kind=="sweep" and 6 or -4,.31,.38,"action_jump.mp3") end
 for i,pitch in ipairs(cues[kind] or {}) do
  task.delay((i-1)*.09,note,pitch,kind=="coin" and .15 or .29,.35)
 end
end
task.spawn(function()
 local beat,index=0,0
 while gui.Parent do
  local v=currentView
  if v and not muted and musicOn then
   local track=v.bossHp and 4 or (v.level-1)%3+1
   if index~=track then beat=0;index=track end
   local n=beat%16+1
   local transpose=({0,-3,2,-5})[math.floor(beat/16)%4+1]
   local pitch=scores[track][n]
   if pitch then note(pitch+transpose-4,.083,.35) end
   if beat%4==0 then note(transpose-16,.105,.54) end
   if beat%4==2 then note(-6,.055,.11,"action_jump.mp3") end
   beat=beat+1
  end
  task.wait(index==4 and (v and v.bossHp and v.bossHp<v.bossMax*.5 and .154 or .19) or .28)
 end
end)
-- Active-floor scenery only. All scenery is anchored, local and non-queryable.
local function buildStage(v,fast)
 local folder=Instance.new("Folder")
 folder.Name="Showroom"
 folder.Parent=localFX
 local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
 local palette={
  {"HONEY HOUSE","F7AE52","F46859","214E57",16.4},
  {"BUBBLE BAR","FF809D","FFCB91","783651",15},
  {"PIXEL CLUB","AD74FF","43F8EE","291F5B",19.3},
  {"SKYLINE","4CC7DE","F7CE76","174964",13},
  {"PIT STOP","FF763E","F8DC69","273446",17},
  {"IN BLOOM","63CC88","FFE382","22605B",14},
  {"POWER UP","F45572","63D9F3","232F57",15.5},
  {"GRAND ROYALE","D7A6FA","FFDB88","422956",17.8},
  {"SUNSET BAY","12CABA","FF8066","174868",16.9},
  {"ORBIT","8594FF","7EFAFF","27204C",19.1}
 }
 local theme=(v.level-1)%10+1
 local data=palette[theme]
 local primary,accent,dark=Color3.fromHex(data[2]),Color3.fromHex(data[3]),Color3.fromHex(data[4])
 local white=Color3.fromRGB(255,246,220)
 local neon,metal,ball=Enum.Material.Neon,Enum.Material.Metal,Enum.PartType.Ball
 local w,d=v.width,v.depth
 local base=C(v.origin)
 local function part(name,cf,size,c,mat,shape)
  local p=Instance.new("Part")
  p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  p.Size=size;p.CFrame=base*cf;p.Color=c;p.Material=mat or Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end
  p.Parent=folder
  return p
 end
 TweenService:Create(Lighting,TweenInfo.new(1.4),{ClockTime=data[5],ExposureCompensation=data[5]>18 and .24 or -.08}):Play()
 local grade=Lighting:FindFirstChild("ArtGrade")
 if grade then TweenService:Create(grade,TweenInfo.new(1),{TintColor=Color3.new(1,1,1):Lerp(primary,.068),Saturation=.17,Contrast=.1}):Play() end
 local sign=part("Marquee",C(0,8.35,-d/2),V(21,2.9,.55),dark,metal)
 local surface=Instance.new("SurfaceGui")
 surface.Face=Enum.NormalId.Back;surface.CanvasSize=Vector2.new(1050,145);surface.LightInfluence=0;surface.MaxDistance=130;surface.Parent=sign
 local title=label(surface,data[1],UDim2.fromScale(.06,.08),UDim2.fromScale(.88,.84),115,white)
 title.Font=Enum.Font.GothamBlack;title.TextXAlignment=Enum.TextXAlignment.Center
 for _,a in ipairs({-1,1}) do
  part("MarqueeEdge",C(0,8.35+a*1.35,-d/2+.33),V(21,.12,.1),accent,neon)
  part("Runway",C(a*(w/2-1),.025,0),V(.14,.04,d-2),primary,neon)
  part("Gate",C(a*4,3.2,d/2-1.32),V(.19,5.7,.18),accent,neon)
  for j=0,2 do
   part("Chevron",C(a*.8,.07,d/2-6-j*1.25)*A(0,-a*.48,0),V(2,.05,.32),j==0 and white or primary,neon)
  end
 end
 if fast then return folder end
 -- Curved festoon across the open skyline with suspended lanterns.
 for i=-10,10 do
  local x=i*w/21
  local y=7.8+2.2*(i/10)^2
  local z=-d/2-1.3
  part("Cable",C(x,y,z)*A(0,0,math.atan(.044*i*21/w)),V(w/21+.12,.07,.08),dark)
  if math.abs(i)>3 then
   part("Lantern",C(x,y-.43,z),V(.65,.93,.65),i%2==0 and primary or white,neon,ball)
  end
 end
 -- Framed triptych. Each panel layers sky, sun, two hills and a foreground.
 for i=-1,1 do
  local frame=C(i*w/3+w/7,3.6,-d/2+.68)
  part("Sky",frame,V(2.52,2.77,.06),primary)
  part("Sun",frame*C(i*.48,.56,.06),V(.86,.86,.08),white,neon,ball)
  for j=-1,1 do
   part("Ridge",frame*C(j*.53,-.54,.14+j*.04)*A(0,0,j*.41),V(1.26,1.1,.07),j==1 and accent or dark)
  end
  part("Horizon",frame*C(0,-1.08,.22),V(2.54,.62,.08),dark)
 end
 -- Architectural motifs change with the destination.
 for _,a in ipairs({-1,1}) do
  local pivot=C(a*w/3,6.92,-d/2+.65)
  if theme==2 or theme==9 then
   for i=-5,5 do
    part("Canopy",pivot*C(i*1.31,-.26,1)*A(.29,0,0),V(1.32,.21,2.72),i%2==0 and primary or white,Enum.Material.Fabric)
    part("Scallop",pivot*C(i*1.31,-.66,2.28),V(1.32,1.04,.26),i%2==0 and primary or white,nil,ball)
   end
  elseif theme==1 or theme==6 then
   for i=-3,3 do
    local f=pivot*C(i*1.9,-4.4,.25)
    part("FlowerBox",f,V(1.92,.55,1),dark,Enum.Material.Wood)
    for j=-1,1 do
     part("Leaf",f*C(j*.4,.55,.06)*A(0,0,-j*.74),V(.48,1.15,.54),Color3.fromRGB(62,161+j*28,111),nil,ball)
    end
    part("Flower",f*C(.14,.98,.33),V(.56,.52,.5),i%2==0 and accent or white,nil,ball)
   end
  elseif theme==10 or theme==8 then
   for i=-2,2 do
    local f=pivot*C(i*2.5,1.3,.2)
    part("Planet",f,V(1.65,1.65,1.65),i%2==0 and primary or accent,nil,ball)
    part("Orbit",f*A(.2,0,1.17),V(.1,2.34,2.34),white,neon,Enum.PartType.Cylinder)
   end
  else
   for i=-6,6 do
    local h=.48+1.72*math.abs(math.sin(i*1.52+theme))
    part("Equalizer",pivot*C(i, h/2+.24,0)*A(0,0,theme==5 and -.45 or 0),V(.61,h,.25),i%3==0 and accent or primary,neon)
   end
  end
 end
 return folder
end

local function animateFloor()
 local stage,key,enemy,handLink,beam,last,previousHp
 local endpoint=Instance.new("Attachment");endpoint.Parent=marker
 RunService.RenderStepped:Connect(function(dt)
  local v=currentView
  if not v then return end
  local id=tostring(v.level)..tostring(lowGraphics)
  if key~=id then
   key=id
   if stage then stage:Destroy() end
   stage=buildStage(v,lowGraphics)
   enemy=nil;previousHp=nil
  end
  local t=os.clock()
  if v.bossHp and (not enemy or not enemy.Parent) then
   local plots=workspace:FindFirstChild("CleaningPlots")
   local own=plots and plots:FindFirstChild("Tower_"..player.UserId)
   local floor=own and own:FindFirstChild("Level_"..v.level)
   enemy=floor and floor:FindFirstChild("GrimeBoss")
  end
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if v.bossHp and enemy and enemy.PrimaryPart and root then
   local pos=v.origin+Vector3.new(0,3.4+.29*math.sin(t*3)+(v.warning and .66 or 0),0)
   local to=Vector3.new(root.Position.X,pos.Y,root.Position.Z)
   if (pos-to).Magnitude>.1 then
    enemy:PivotTo(CFrame.lookAt(pos,to)*CFrame.Angles(v.warning and -.21 or .04*math.sin(t*3),0,.06*math.sin(t*4)))
   end
   if previousHp~=v.bossHp then
    local hit=enemy:FindFirstChild("Impact")
    if not hit then hit=Instance.new("Highlight");hit.Name="Impact";hit.DepthMode=Enum.HighlightDepthMode.Occluded;hit.OutlineTransparency=.24;hit.Parent=enemy end
    hit.OutlineColor=v.warning and Color3.fromRGB(255,91,54) or Color3.fromRGB(65,31,78)
    hit.FillColor=Color3.new(1,1,1);hit.FillTransparency=.71
    TweenService:Create(hit,TweenInfo.new(.16),{FillTransparency=1}):Play()
    previousHp=v.bossHp
   end
  end
  local mop=character and character:FindFirstChild("CleaningMop")
  local head=mop and mop:FindFirstChild("MopHead")
  if head and (not handLink or handLink.Parent~=head) then
   handLink=Instance.new("Attachment");handLink.Parent=head
   beam=Instance.new("Beam");beam.FaceCamera=true;beam.Attachment0=handLink;beam.Attachment1=endpoint
   beam.Width0=.26;beam.Width1=.1;beam.Segments=8;beam.LightEmission=.65;beam.Parent=head
   last=nil
  end
  if beam and beam.Parent then
   beam.Enabled=v.targetPosition~=nil and not overview and (v.auto or v.firing)
   if beam.Enabled then
    if last~=v.equipped then
     last=v.equipped
     local c=Economy.weapon(last).color
     beam.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8)))
    end
    handLink.Position=Vector3.new(.68*math.sin(t*12),.28,0)
    beam.CurveSize0=1.2*math.sin(t*12);beam.CurveSize1=-beam.CurveSize0
    beam.Width0=.28+.1*math.sin(t*21)
   end
  end
 end)
end
animateFloor()
-- A trophy companion changes color with the current weapon.
local function companion()
 local pet,eyes,rotor,orb,last
 local tickTime=0
 RunService.Heartbeat:Connect(function(dt)
  tickTime=tickTime+dt
  if tickTime<(lowGraphics and .067 or .033) then return end
  local elapsed=tickTime;tickTime=0
  local v=currentView
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not v or v.bossWins<1 or not root or overview then
   if pet then pet:Destroy();pet=nil end
   return
  end
  local t=os.clock()
  local aim=root.CFrame*CFrame.new(-2.7,1.6+.4*math.sin(t*3),2.6)
  if not pet then
   pet=Instance.new("Model");pet.Name="Bubble Buddy";pet.Parent=localFX
   local function piece(offset,size,color,material)
    local p=Instance.new("Part");p.Shape=Enum.PartType.Ball;p.Size=size;p.Color=color
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
    p.Material=material or Enum.Material.SmoothPlastic;p.CFrame=aim*CFrame.new(offset);p.Parent=pet
    return p
   end
   local V=Vector3.new
   local white=Color3.new(1,1,1)
   orb=piece(V.zero,V(1.85,1.62,1.65),white)
   pet.PrimaryPart=orb
   piece(V(0,0,-.58),V(1.58,1.08,.69),Color3.fromRGB(24,38,66))
   eyes={}
   for _,a in ipairs({-1,1}) do
    table.insert(eyes,piece(V(a*.29,.03,-.93),V(.16,.4,.1),white,Enum.Material.Neon))
    piece(V(a*.88,.12,0),V(.36,.76,.7),white)
   end
   rotor=piece(V(0,1.03,0),V(2.3,.12,.36),gold,Enum.Material.Neon)
   piece(V(0,.88,0),V(.18,.44,.18),white)
   last=nil
  end
  if last~=v.equipped then
   last=v.equipped
   local c=Economy.weapon(last).color
   orb.Color=Color3.fromRGB(bit32.extract(c,16,8),bit32.extract(c,8,8),bit32.extract(c,0,8))
  end
  local delta=(aim.Position-orb.Position).Magnitude
  pet:PivotTo(orb.CFrame:Lerp(aim,delta>25 and 1 or 1-math.exp(-elapsed*6)))
  rotor.CFrame=orb.CFrame*CFrame.new(0,1.03,0)*CFrame.Angles(0,t*15,0)
  for _,eye in ipairs(eyes) do eye.Size=Vector3.new(.16,t%3.5<.13 and .07 or .4,.1) end
 end)
end
companion()
local startup=panel(gui,UDim2.new(.5,-165,.5,-60),UDim2.fromOffset(330,120));startup.ZIndex=20
local startupText=label(startup,"Loading your room...",UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),15);startupText.TextWrapped=true;startupText.TextTruncate=Enum.TextTruncate.None;startupText.TextXAlignment=Enum.TextXAlignment.Center;startupText.ZIndex=21
local startupStatus=remotes:WaitForChild("StartupStatus",10)
if startupStatus then local function refresh() startupText.Text=startupStatus.Value end;startupStatus:GetPropertyChangedSignal("Value"):Connect(refresh);refresh() end
local toastId=0;local offlineShown=false;local current=nil;local lastPct=-1;local lastFloor=0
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
local armoryBtn=button(gui,"EQUIPMENT [R]",UDim2.fromOffset(12,307),UDim2.fromOffset(154,34),blue,function() store.Visible=false;armory.Visible=not armory.Visible;shop.Visible=false end)
local storeBtn=button(gui,"ROBUX SHOP",UDim2.fromOffset(12,349),UDim2.fromOffset(154,34),gold,function() armory.Visible=false;store.Visible=not store.Visible;shop.Visible=false end)
storeBtn.Visible=false
local draft=panel(gui,UDim2.new(.5,0,1,-104),UDim2.fromOffset(304,68))
draft.AnchorPoint=Vector2.new(.5,1)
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
  bossFill.Size=UDim2.fromScale(math.clamp(v.bossHp/v.bossMax,0,1),1)
 end
end
local tip=label(gui,"Walk near a mess to clean it. Q unleashes a charged sweep.",UDim2.new(.5,-185,1,-117),UDim2.fromOffset(370,20),12,ink);tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeColor3=paper;tip.TextStrokeTransparency=.1
local liftOverlay=Instance.new("Frame");liftOverlay.Size=UDim2.fromScale(1,1);liftOverlay.BackgroundColor3=Color3.fromRGB(20,38,54);liftOverlay.BackgroundTransparency=1;liftOverlay.Visible=false;liftOverlay.ZIndex=30;liftOverlay.Parent=gui
local liftLabel=label(liftOverlay,"ASCENDING",UDim2.new(.1,0,.43,0),UDim2.new(.8,0,0,52),32,Color3.new(1,1,1));liftLabel.TextXAlignment=Enum.TextXAlignment.Center;liftLabel.ZIndex=31
update.OnClientEvent:Connect(function(v)
 if v.event then
  if v.event=="equipment" then resultText.TextColor3=Color3.fromRGB(21,124,102);resultText.Text=v.rarity.." | "..v.name.." added to inventory" end
  if v.event=="coin" and v.position then cleaningFX(v.position,false,v.amount);play("coin");return end
  if v.position and (v.event=="coin" or v.event=="gold") then cleaningFX(v.position,v.event=="gold",v.amount) end
  if v.event=="ascend" then setOverview(false);liftOverlay.Visible=true;liftLabel.Text="FLOOR "..money(v.amount);liftOverlay.BackgroundTransparency=.85;TweenService:Create(liftOverlay,TweenInfo.new(.2),{BackgroundTransparency=.4}):Play();task.delay(1.3,function() TweenService:Create(liftOverlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();task.wait(.26);liftOverlay.Visible=false end) end
  play(v.event);toastId+=1;local id=toastId;local messages={perk="BOOST EQUIPPED",dodge="DODGED! +40 CHARGE",equipment=v.name or "NEW EQUIPMENT",bossStart="BOSS CHALLENGE!",bossWarn="DODGE THE RED AREA!",bossHit="KNOCKED BACK!",bossWin="BOSS DEFEATED! +$"..money(v.amount),upgrade="UPGRADE PURCHASED!",complete="FLOOR COMPLETE! +$"..money(v.amount),gold="GOLDEN MESS! +$"..money(v.amount),contract="CONTRACT COMPLETE! +$"..money(v.amount),sweep="POWER SWEEP!",ascend="ASCENDING TO FLOOR "..money(v.amount)};toast.Text=messages[v.event] or ("+$"..money(v.amount));toast.TextColor3=v.event=="gold" and gold or green;toast.TextTransparency=0;task.delay(1.2,function() if toastId==id then toast.Text="" end end);return
 end
 current=v;currentView=v;startup.Visible=false;if artKey~=tostring(v.level) then artKey=tostring(v.level);task.defer(refreshArt) end;
 bossPanel.Visible=v.bossHp~=nil;paintFight(v)
 if bossPanel.Visible and overview then setOverview(false) end
 local hideSide=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X<700 and workspace.CurrentCamera.ViewportSize.Y>=540 and bossPanel.Visible
 if hideSide and overview then setOverview(false) end
 towerBtn.Visible=not hideSide;qualityBtn.Visible=not hideSide
 upgradesBtn.Visible=not hideSide;auto.Visible=not hideSide
 armoryBtn.Visible=not hideSide
 tokenText.Text=tostring(v.tokens or 0).." salvage | "..tostring(v.bossWins or 0).." bosses defeated";rollBtn.Active=(v.tokens or 0)>=3;rollBtn.BackgroundColor3=rollBtn.Active and green or paper
 for _,weapon in ipairs(Economy.Weapons) do local row=weaponRows[weapon.id];local n=(v.inventory or {})[weapon.id] or 0;row.details.Text=weapon.rarity.." | x"..string.format("%.2f",weapon.power*(1+.12*math.max(0,n-1))).." | Owned: "..n;row.equip.Text=v.equipped==weapon.id and "EQUIPPED" or n>0 and "EQUIP" or "LOCKED";row.equip.Active=n>0 and v.equipped~=weapon.id;row.equip.BackgroundColor3=row.equip.Active and green or paper;if row.craft then row.craft.Active=(v.tokens or 0)>=craftCosts[weapon.id];row.craft.BackgroundColor3=row.craft.Active and blue or paper end end
 for _,pass in ipairs(v.passes or {}) do local b=passRows[pass.key];if b then b.Text=pass.owned and "OWNED" or pass.available and ("R$ "..tostring(pass.price)) or "UNAVAILABLE";b.Active=pass.available and not pass.owned;b.BackgroundColor3=b.Active and gold or paper end end
 tip.Visible=v.perk~=nil and v.level==1 and v.cleaned<6 and not v.done;cash.Text="$"..money(v.cash);income.Text=string.format("+$%.2f/sec passive",v.rate);count.Text=money(v.cleaned).." messes | Best x"..tostring(v.bestCombo or 0);level.Text="FLOOR "..v.level..(v.milestone and " / MILESTONE" or "");title.Text=v.house;altitude.Text=v.modifier..(v.perk and "  /  "..Economy.perks[v.perk] or "")
 local pct=v.total>0 and (v.total-v.left)/v.total or 1;if pct~=lastPct or lastFloor~=v.level then lastPct=pct;lastFloor=v.level;TweenService:Create(fill,TweenInfo.new(.16),{Size=UDim2.fromScale(pct,1)}):Play() end;progress.Text=string.format("%d%% clean • %d/%d",math.floor(pct*100+.5),v.total-v.left,v.total);bonus.Text=v.bossHp and "Defeat the boss to ascend" or ("Completion: $"..money(v.bonus));local ct=v.contract;contract.Text=ct and (v.contractPaid and "Contract completed" or ("Contract: "..math.min(v.total-v.left,ct.target).."/"..ct.target.."  +$"..money(ct.reward))) or "";sweepBtn.Text=(v.charge or 0)>=100 and "POWER SWEEP [Q]" or ("POWER SWEEP "..math.floor(v.charge or 0).."%");sweepBtn.BackgroundColor3=(v.charge or 0)>=100 and gold or blue;auto.Text=v.auto and "AUTO CLEAN: ON" or "AUTO CLEAN: OFF";auto.BackgroundColor3=v.auto and green or paper
 target.Text=v.target and ('CLEANING '..math.floor((1-v.target)*100)..'%') or '';combo.Text=v.combo>=2 and tostring(v.combo).." CLEAN STREAK!" or "";complete.Visible=v.done and not v.ascending;heading.Text="FLOOR "..v.level.." COMPLETE!";nextText.Text="Next: "..v.nextHouse;rewardText.Text=v.milestone and (v.bossWins==1 and "+4 salvage  /  Bubble Buddy unlocked!" or string.format("+4 salvage  /  Mastery x%.2f",Economy.mastery(v.bossWins))) or ("+1 salvage  /  Boss on floor "..(v.level+5-v.level%5))
 for _,u in ipairs(v.upgrades) do local r=rows[u.key] or rowFor(u);r.level.Text="LEVEL "..u.level;r.buy.Text="$"..money(u.price);r.buy.BackgroundColor3=v.cash>=u.price and green or Color3.fromRGB(200,209,218);r.buy.Active=v.cash>=u.price end
 if not offlineShown and v.offline>=1 then offlineShown=true;earned.Text="+$"..money(v.offline);welcome.Visible=true end
 if v.studio then brand.Text="TYCOON | STUDIO TEST" end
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
