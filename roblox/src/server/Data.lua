local DataStoreService=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local RunService=game:GetService("RunService")
local Economy=require(game:GetService("ReplicatedStorage"):WaitForChild("CleanShared"):WaitForChild("Economy"))
local Store
local function getStore()
 if not Store then Store=DataStoreService:GetDataStore("CleanHouseRoblox_v1") end
 return Store
end
local Data={}
local LEASE=180
local function now() return DateTime.now().UnixTimestampMillis/1000 end
local function retry(fn)
 local err
 for i=1,3 do local ok,res=pcall(fn);if ok then return true,res end;err=res;task.wait(i) end
 return false,err
end
function Data.load(player)
 if RunService:IsStudio() and game:GetService('ServerStorage'):GetAttribute('CleanUseDataStore')~=true then return {state=Economy.fresh(now()),offline=0,studio=true} end
 local token=HttpService:GenerateGUID(false);local key="u_"..player.UserId
 local ok,result=retry(function()
  return getStore():UpdateAsync(key,function(old)
   local t=now();local lock=type(old)=="table" and old.lock
   if lock and lock.token~=token and (lock.expires or 0)>t then return nil end
   local s=Economy.normalize(type(old)=="table" and old.state or nil,t)
   local offline=Economy.accrue(s,t)
   return {state=s,lock={token=token,expires=t+LEASE},offline=offline}
  end)
 end)
 if ok and result and result.lock and result.lock.token==token then return {key=key,token=token,state=result.state,offline=result.offline or 0,lease=result.lock.expires,studio=false} end
 if not ok and RunService:IsStudio() then warn("DataStore unavailable in Studio; temporary progress only: ",result);return {state=Economy.fresh(now()),offline=0,studio=true} end
 return nil,ok and "Your save is active in another server. Rejoin shortly." or "Could not load your save. Please rejoin."
end
function Data.save(session,release)
 if session.studio then return true end
 if session.saving then return false end
 session.saving=true
 local state=table.clone(session.state);state.levels=table.clone(state.levels);state.inventory=table.clone(state.inventory);if state.remaining then state.remaining=table.clone(state.remaining) end
 local ok,result=retry(function()
  return getStore():UpdateAsync(session.key,function(old)
   if type(old)~="table" or not old.lock or old.lock.token~=session.token then return nil end
   local value={state=state};if not release then value.lock={token=session.token,expires=now()+LEASE} end;return value
  end)
 end)
 session.saving=false
 if ok and result then
  if release then session.released=true else session.lease=result.lock.expires end
  return true
 end
 if ok and not result then session.lost=true end
 warn("Save failed",session.key,result);return false
end
Data.now=now
return Data
