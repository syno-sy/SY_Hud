-- The same checks for every framework but ESX. FW is set by run.cjs.
local qbox, old, standalone = FW=='qbox', FW=='qbcore old', FW=='standalone'
local function person(cash) return {charinfo={firstname='Test',lastname='Person'},job={name='police',label='Police',isboss=true,grade={name='Chief'}},money={cash=cash,bank=500,crypto=3},metadata={hunger=61.4,thirst=20,stress=5,isdead=false,licences={}}} end
local P={}
if qbox then running.qbx_core=true running['qb-core']=true running.qbx_seatbelt=true exports.qbx_core={GetPlayerData=function() return P end}
elseif not standalone then running['qb-core']=true running['qb-smallresources']=true exports['qb-core']={GetCoreObject=function() return {Functions={GetPlayerData=function() return P end}} end}
  exports['qb-smallresources']=old and {} or {HasSeatbeltOn=function() return beltOn end} end
require 'client.init'
eq(require 'shared.framework', standalone and 'standalone' or qbox and 'qbox' or 'qbcore','detected')
nui.ready({}) nui.settings(copy(S)) advance(600) eq(last('visible'),false,'hidden before login')
societyReply=777 active=true
if not standalone then P=person(100) LocalPlayer.state.isLoggedIn=true fire('QBCore:Client:OnPlayerLoaded') end
advance(1500)
eq(last('visible'),true,'visible') eq(last('player','online'),5,'online')

local function change(key,value)
  local new=copy(P) new[key]=value P=new
  if qbox or old then fire('QBCore:Player:SetPlayerData',copy(P)) else fire('QBCore:Client:OnPlayerUpdated',key,value) end
end
if standalone then
  eq(last('player','name'),'SteamName','name') eq(last('money','cash'),false,'no balance') eq(last('status','food'),false,'no food')
  exported.SetMoney({cash=250}) eq(last('money','cash'),250,'money export') eq(last('money','bank'),false,'bank still hidden')
  exported.SetStatus({hunger=70}) eq(last('status','food'),70,'status export') exported.SetJob('Mechanic') eq(last('player','job'),'Mechanic','job export')
  nui.ready({}) nui.settings(copy(S)) advance(600) eq(last('status','food'),70,'status after the page reloads')
else
  eq(last('player','name'),'Test Person','name') eq(last('player','job'),'Police - Chief','job') eq(last('money','cash'),100,'cash') eq(last('money','coin'),3,'crypto') eq(last('money','marked'),false,'no black money') eq(last('money','society'),777,'society')
  eq(last('status','food'),61,'food') eq(last('status','water'),20,'water') eq(last('status','stress'),5,'stress')
  local asked=0 local await=lib.callback.await lib.callback.await=function(...) asked=asked+1 return await(...) end
  change('money',{cash=150,bank=500,crypto=3}) advance(100) eq(last('money','cash'),150,'cash change') eq(asked,0,'money does not ask for the society again')
  change('metadata',{hunger=40,thirst=19,stress=9}) advance(100) eq(last('status','food'),40,'food change')
  fire('hud:client:UpdateStress',33) advance(100) eq(last('status','stress'),33,'stress event')
  societyReply=false change('job',{name='unemployed',label='Civilian',isboss=false,grade={name='Freelancer'}}) advance(200) eq(asked,1,'job asks once') eq(last('money','society'),false,'society gone') eq(last('player','job'),'Civilian','unemployed')
end

cache.vehicle=99 cache.seat=-1 cacheCb.vehicle(99) advance(700)
eq(last('vehicle','hasBelt'),not standalone,'belt script known') eq(last('vehicle','belt'),false,'unbuckled')
if qbox then eq(last('vehicle','buckleSound'),false,'qbx_seatbelt has its own sound') LocalPlayer.state.seatbelt=true end
if standalone then exported.SeatbeltState(true) advance(700) eq(last('vehicle','hasBelt'),true,'any script can report')
elseif old or qbox then TriggerEvent('seatbelt:client:ToggleSeatbelt')
else TriggerEvent('seatbelt:client:ToggleSeatbelt',true) end
advance(200) eq(last('vehicle','belt'),true,'buckled')
if not standalone then TriggerEvent('seatbelt:client:ToggleCruise') advance(200) eq(last('vehicle','cruise'),true,'cruise') fire('hud:client:UpdateNitrous',qbox and true or 55,55) advance(1100) eq(last('vehicle','nitro'),55,'nitro')
  fire('QBCore:Client:OnPlayerUnload') advance(200) eq(last('visible'),false,'logout') end
out(FW..' ok')
