local p=require(script.Parent.Geometry).part
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Tower={}
local exterior=require(script.Parent.Exterior)
local function shell(parent,origin,level)
 local h=Economy.house(level);local w,d=h.width*3,h.depth*3
 local function box(name,x,y,z,a,b,c,hex,mat)
  local o=p(parent,name,origin+Vector3.new(x,y,z),Vector3.new(a,b,c),hex,nil,mat,false);o.CastShadow=false;return o
 end
 box("Slab",0,-.55,0,w+2,1.1,d+2,0x526778,Enum.Material.Concrete)
 box("BackWall",0,4,-d/2,w,8,.5,h.color)
 for _,a in ipairs({-1,1}) do
  box("Sill",a*(w/2-.18),.21,0,.36,.42,d,0x8ba5b9,Enum.Material.Metal)
 end
 -- Low-detail archive furnishings retain the room palette and open sightlines.
 for _,a in ipairs({-1,1}) do
  box("SeatBase",a*w*.23,.55,-d*.19,w*.22,1.1,d*.15,h.accent)
  box("SeatBack",a*w*.23,1.55,-d*.24,w*.22,1.5,d*.055,h.accent)
  box("Table",a*w*.23,1.6,d*.18,w*.15,.26,d*.16,0xd0b590)
  box("TableBase",a*w*.23,.8,d*.18,w*.035,1.6,d*.045,0x6b6259)
 end
 box("Rug",0,.02,0,w*.23,.04,d*.28,h.accent)
end
function Tower.build(parent,base,level)
 local plaza=parent:FindFirstChild("Plaza")
 if not plaza then
  plaza=Instance.new("Folder");plaza.Name="Plaza";plaza.Parent=parent
  exterior.plaza(plaza,base)
 end
 local root=parent:FindFirstChild("TowerShell")
 if not root then root=Instance.new("Folder");root.Name="TowerShell";root.Parent=parent end
 local sectorStart=level-(level-1)%Economy.SectorFloors
 local y=Economy.floorY(level)
 local first=math.max(sectorStart,level-10)
 local wanted={}
 for l=first,level-1 do
  local full=l>=level-3;local key="Archive_"..l..(full and "_full" or "_low");wanted[key]=true
  if not root:FindFirstChild(key) then
   local folder=Instance.new("Folder");folder.Name=key;folder.Parent=root
   local origin=Vector3.new(base.X,y-(level-l)*Economy.FloorHeight,base.Z)
   if full then require(script.Parent).build(folder,origin,Economy.house(l),nil,true)
   else
    shell(folder,origin,l)
    local h=Economy.house(l)
    exterior.trim(folder,origin,h.width*3,h.depth*3)
   end
  end
 end
 local h=Economy.house(level)
 local top=y-(level-first)*Economy.FloorHeight-1.8
 local key="Envelope_"..first.."_"..h.width.."_"..h.depth
 wanted[key]=true
 for _,child in ipairs(root:GetChildren()) do if not wanted[child.Name] then child:Destroy() end end
 if not root:FindFirstChild(key) then
  local folder=Instance.new("Folder");folder.Name=key;folder.Parent=root
  exterior.envelope(folder,base,h.width*3,h.depth*3,top)
 end
end

function Tower.skyline(parent)
 if parent:FindFirstChild("CityGround") then return end
 local ground=p(parent,"CityGround",Vector3.new(595,-10,510),Vector3.new(1800,1,1800),0x528f9b,nil,Enum.Material.SmoothPlastic,false)
 ground.CastShadow=false;ground.CanQuery=false
end
return Tower
