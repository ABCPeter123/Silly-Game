local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local function startAudio(gui,getView)
 -- Original step scores. A shared pool bounds polyphony during large sweeps.
 local muted=false
 local musicOn=true
 local function cycle()
  if muted then muted=false;musicOn=true
  elseif musicOn then musicOn=false
  else muted=true end
  return muted and "SOUND: OFF" or musicOn and "SOUND: ON" or "FX ONLY"
 end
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
   local v=getView()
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
 return play,cycle
end

return startAudio
