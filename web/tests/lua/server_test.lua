local sentTo={} local grade='boss' local money=100
TriggerClientEvent=function(n,id,v) sentTo[#sentTo+1]={n,id,v} end
ESX={GetPlayerFromId=function(id) if id~=1 and id~=2 then return end return {getJob=function() return {name='police',grade_name=id==1 and grade or 'recruit'} end} end}
AddEventHandler('esx_addonaccount:getSharedAccount',function(_,cb) cb({money=money}) end)
local set GetPlayerPed=function(s) return s end GetVehiclePedIsIn=function(p) return p==3 and 0 or 50 end GetPedInVehicleSeat=function() return 1 end
Entity=function() return {state={set=function(_,k,v) set=v end}} end
running.es_extended=true running.esx_society=true lib.context='server' IsDuplicityVersion=function() return true end GetPlayers=function() return {'1','2','3'} end GlobalState={}
require 'server.init'
assert(GlobalState['SY_Hud:online']==3)
local cb=callbacks['SY_Hud:getSociety']
assert(cb(1)==100) assert(cb(2)==false,'recruit must not see it') assert(cb(9)==false)
money=150 TriggerEvent('esx_addonaccount:addMoney','society_police',50) assert(#sentTo==1 and sentTo[1][2]==1 and sentTo[1][3]==150)
grade='officer' TriggerEvent('esx_addonaccount:addMoney','society_police',50) assert(#sentTo==1,'demoted boss gets nothing')
local function sig(s,v) source=s TriggerEvent('SY_Hud:signal',v) end
sig(1,3) assert(set==3) sig(2,1) assert(set==3,'passenger') sig(1,'x') sig(1,99) sig(1,{}) assert(set==3,'bad value') sig(3,1) assert(set==3)
out('server ok')
