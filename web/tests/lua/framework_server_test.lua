local sentTo, boss, balance = {}, true, 100
lib.context='server' IsDuplicityVersion=function() return true end GetPlayers=function() return {'1'} end GlobalState={}
TriggerClientEvent=function(n,id,v) sentTo[#sentTo+1]={n,id,v} end
local function player(_,id) id=id or _ if id==1 or id==2 then return {PlayerData={job={name='police',isboss=id==1 and boss}}} end end
if FW=='qbox' then running.qbx_core=true running['Renewed-Banking']=true exports.qbx_core={GetPlayer=player} exports['Renewed-Banking']={getAccountMoney=function(_,n) return n=='police' and balance end}
elseif FW~='standalone' then running['qb-core']=true running['qb-banking']=true exports['qb-core']={GetCoreObject=function() return {Functions={GetPlayer=player}} end} exports['qb-banking']={GetAccount=function(_,n) return n=='police' and {account_balance=balance} or nil end} end
require 'server.init'
local cb=callbacks['SY_Hud:getSociety']
if FW=='standalone' then assert(cb(1)==false) return end
assert(cb(1)==100,'boss sees it') assert(cb(2)==false,'worker must not see it') assert(cb(9)==false)
advance(11000) assert(#sentTo==0,'nothing sent while unchanged')
balance=150 advance(6000) assert(#sentTo==1 and sentTo[1][2]==1 and sentTo[1][3]==150,'change sent to the boss only')
boss=false balance=200 advance(11000) assert(#sentTo==1,'demoted boss gets nothing')
