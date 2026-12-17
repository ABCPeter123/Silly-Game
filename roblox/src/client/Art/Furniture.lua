local player = game:GetService("Players").LocalPlayer

local function startFurniture(gui,localFX,getView,isFast)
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
 local function refreshArt()
  if artBusy then pendingArt=true;return end;artBusy=true;pendingArt=false
  local ok,err=pcall(function()
   local view=getView()
   if isFast() or not view or not artAvailable then restoreArt();return end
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
  while gui.Parent do task.wait(1.5);if getView() then refreshArt() end end
  restoreArt();visualFolder:Destroy();if roundedTemplate then roundedTemplate:Destroy() end;if roundedSource then roundedSource:Destroy() end
 end)
 return refreshArt
end

return startFurniture
