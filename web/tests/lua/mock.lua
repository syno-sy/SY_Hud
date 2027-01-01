unpack=table.unpack
sentLog={} handlers={} nui={} threads={} keybinds={} cacheCb={} exported={} serverSent={} now=0 radar=nil focus=nil
SWITCH={}
function run(co,...) local ok,e=coroutine.resume(co,...) if not ok then error(e,0) end if coroutine.status(co)~='dead' then threads[#threads+1]={co=co,at=now+(e or 0)} end end
function CreateThread(fn) run(coroutine.create(fn)) end
function Wait(ms) coroutine.yield(ms or 0) end
function SetTimeout(ms,fn) threads[#threads+1]={co=coroutine.create(fn),at=now+ms} end
function advance(ms) local target=now+ms while now<target do now=now+10 local t=threads threads={} for _,x in ipairs(t) do if x.at<=now then run(x.co) else threads[#threads+1]=x end end end end
function AddEventHandler(n,fn) handlers[n]=handlers[n] or {} table.insert(handlers[n],fn) end
RegisterNetEvent=function(n,fn) if fn then AddEventHandler(n,fn) end end
function fire(n,...) local a={...} for _,h in ipairs(handlers[n] or {}) do CreateThread(function() h(unpack(a)) end) end end
TriggerEvent=function(n,...) for _,h in ipairs(handlers[n] or {}) do h(...) end end
function RegisterNUICallback(n,fn) nui[n]=function(d) CreateThread(function() fn(d,function() end) end) end end
function copy(t) if type(t)~='table' then return t end local r={} for k,v in pairs(t) do r[k]=copy(v) end return r end
function SendNUIMessage(m) sentLog[#sentLog+1]=copy(m) end
function enc(v) if type(v)=='table' then local r={} if #v>0 then for i=1,#v do r[i]=enc(v[i]) end return '['..table.concat(r,',')..']' end for k,x in pairs(v) do r[#r+1]=('%q:%s'):format(k,enc(x)) end return '{'..table.concat(r,',')..'}' end if type(v)=='string' then return '"'..v..'"' end return tostring(v) end
function dumpSent() return enc(sentLog) end
function joaat(s) s=s:lower() local h=0 for i=1,#s do h=(h+s:byte(i))&0xFFFFFFFF h=(h+(h<<10))&0xFFFFFFFF h=h~(h>>6) end h=(h+(h<<3))&0xFFFFFFFF h=h~(h>>11) h=(h+(h<<15))&0xFFFFFFFF return h end
exports=setmetatable({es_extended={getSharedObject=function() return ESX end},esx_cruisecontrol={isSeatbeltOn=function() return beltOn or false end},esx_society={GetSociety=function(_,n) return n=='police' and {account='society_police'} or nil end}},{__call=function(_,n,fn) exported[n]=fn end})
mods={}
function require(n) if mods[n]==nil then local p=n:gsub('%.','/') local r=assert(load(readfile(p,lib.context=='client'),'@'..p))() mods[n]=r==nil and true or r end return mods[n] end
cache={resource='SY_Hud',serverId=7,playerId=0,ped=1,vehicle=false,seat=false}
callbacks={}
lib={context='client',print={warn=function() end},addKeybind=function(d) keybinds[d.name]=d end,onCache=function(k,fn) cacheCb[k]=fn end,callback=setmetatable({await=function() Wait(50) return societyReply end,register=function(n,fn) callbacks[n]=fn end},{})}
running={}
function GetResourceState(n) return running[n] and 'started' or 'missing' end
function GetGameTimer() return now end
