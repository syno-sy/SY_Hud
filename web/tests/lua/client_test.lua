ESX={PlayerLoaded=false,PlayerData={}} running.es_extended=true running.esx_cruisecontrol=true
local function set(k,v) ESX.PlayerData[k]=v TriggerEvent('esx:setPlayerData',k,v) end
require 'client.init'
nui.ready({}) nui.settings(copy(S)) advance(200)
eq(last('visible'),false,'hidden before login') eq(radar,false,'radar before login') eq(next(masks),nil,'no mask before login')
local X={ped=1,name='Test Person',job={name='police',label='Police',grade_label='Boss'},accounts={{name='money',money=0},{name='bank',money=500},{name='black_money',money=9}}}
societyReply=777 fire('esx:playerLoaded',X) advance(1500)
eq(last('visible'),true,'visible') eq(radar,false,'radar on foot off') eq(last('money','cash'),0,'cash zero') eq(last('money','coin'),false,'coin hidden') eq(last('money','society'),777,'society')
eq(last('status','stress'),false,'stress hidden') eq(last('status','health'),75,'health') eq(last('location','weather'),'Rain','weather') eq(last('location','camera'),45,'camera') eq(last('location','character'),270,'character')
eq(last('keys')[1].key,'P','rebound key') eq(last('keys')[2].key,'F2','function key') eq(last('voice','key'),'','no voice key without pma-voice') eq(last('player','job'),'Police - Boss','job')
assert(drawn>10,'marker') eq(label,'500 m','distance')
fire('esx_status:onTick',{{name='hunger',percent=61.4},{name='thirst',percent=20}}) eq(last('status','food'),61,'food') advance(1100) eq(last('status','food'),61,'food stays')
local n=#sentLog advance(3000) eq(#sentLog,n,'nothing sent when nothing changes')
cache.vehicle=99 cache.seat=-1 cacheCb.vehicle(99) advance(400) eq(radar,true,'radar in car') eq(last('inVehicle'),true,'in vehicle') eq(last('vehicle','speed'),72,'speed') eq(last('vehicle','gear'),'D3','gear') eq(last('vehicle','left'),true,'left') eq(last('vehicle','lights'),false,'lights off') eq(last('vehicle','turbo'),false,'turbo') eq(masks.radarmasksm,'square_top','mask')
exported.SeatbeltState(true) exported.CruiseControlState(true) steerX=10.0 advance(1000) eq(last('vehicle','belt'),true,'belt') eq(last('vehicle','cruise'),true,'cruise') eq(last('vehicle','driftAngle'),26,'drift angle') assert(last('vehicle','driftScore')>400,'drift score')
eq(last('vehicle','kind'),'sport','sports car') eq(last('vehicle','hasBelt'),true,'car has a belt') eq(last('vehicle','altitude'),nil,'no altitude in a car')
class=15 advance(1100) eq(last('vehicle','kind'),'helicopter','helicopter') eq(last('vehicle','hasBelt'),false,'no belt warning in the air') eq(last('vehicle','altitude'),30,'altitude') eq(last('vehicle','roll'),12,'roll') eq(last('vehicle','lift'),true,'climbing') eq(last('vehicle','hover'),false,'not hovering')
class=14 advance(1100) eq(last('vehicle','anchor'),true,'anchor') IsThisModelABike=function() return 1 end class=18 advance(1100) eq(last('vehicle','kind'),'emergency','police bike') eq(last('vehicle','hasBelt'),false,'no belt on a police bike') eq(last('vehicle','siren'),true,'siren')
class=1 IsThisModelABike=function() return false end advance(600)
gear=0 advance(200) eq(last('vehicle','gear'),'R','reverse')
set('accounts',{{name='money',money=0},{name='bank',money=5500}}) invoker='evil' set('accounts',{{name='bank',money=1}}) invoker=nil eq(last('money','bank'),5500,'bank change is sent at once')
running['pma-voice']=true nui.closeSettings({}) keybinds.hud_settings.onPressed() nui.closeSettings({}) eq(last('voice','key'),'F2','voice key')
fire('pma-voice:setTalkingMode',1) advance(60) eq(last('voice','range'),1,'voice range at once') LocalPlayer.state.proximity.index=3 advance(1100) eq(last('voice','range'),3,'voice range re-read')
do local reads,real=0,Entity Entity=function(e) reads=reads+1 return real(e) end advance(1000) Entity=real assert(reads<=3,'vehicle state bag read '..reads..' times a second') end
keybinds.hud_signal_left.onPressed() eq(serverSent[2],1,'signal event') spawnAt=now+300 CreateThread(function() bags[1]('entity:1','x',3) end) advance(600) eq(ind[1] and ind[0],true,'hazards')
keybinds.hud_settings.onPressed() eq(focus,true,'focus') eq(radar,false,'radar in menu') nui.closeSettings({}) eq(focus,false,'focus released') eq(radar,true,'radar back')
paused=true advance(250) eq(last('visible'),false,'pause') paused=false advance(250) eq(last('visible'),true,'unpause')
GetTimeSinceLastInput=function() return 40000 end advance(600) eq(last('idle'),true,'idle') eq(radar,false,'radar idle') GetTimeSinceLastInput=function() return 0 end advance(600)
sw,sh=2560,1440 n=#sentLog advance(1500) eq(math.floor(last('map','width')),408,'map follows resolution')
local function zones() return ('%d %d %d %d'):format(blips[21].display,blips[22].display,blips[23].display,blips[24].display) end
eq(zones(),'4 2 4 3','zones on the square map')
S.shape='Circular' nui.settings(copy(S)) advance(400) eq(masks.radarmasksm,'circle','circle mask') eq(zones(),'4 3 3 3','zones off the round map')
blips[25]={sprite=9,type=7,display=4} advance(1100) eq(blips[25].display,3,'new zone off the round map') blips[25]=nil
S.shape='Square' nui.settings(copy(S)) advance(400) eq(zones(),'4 2 4 3','zones back on the square map') S.shape='Circular' nui.settings(copy(S)) advance(400)
nui.ready({}) nui.settings(copy(S)) advance(400) assert(last('map','width'),'map resent')
cache.vehicle=false cacheCb.vehicle(false) advance(100) eq(last('inVehicle'),false,'left car') eq(radar,false,'radar off')
blip=false advance(600) local d=drawn advance(300) eq(drawn,d,'marker stops')
societyReply=nil set('job',{name='unemployed',label='Unemployed',grade_label='x'}) advance(200) eq(last('money','society'),false,'society gone after job change') eq(last('player','job'),'Unemployed','job label')
fire('esx:onPlayerLogout') eq(last('visible'),false,'logout')
fire('onResourceStop','SY_Hud') eq(radar,true,'radar restored') eq(zones(),'4 2 4 3','zones restored')
out('client ok')
function layouts() local M=require 'client.minimap' local r={} for _,s in ipairs{{1920,1080,1.0},{1920,1080,0.95},{2560,1080,1.0},{3440,1440,0.9},{1280,960,1.0}} do for _,m in ipairs{{false,true},{false,false},{true,true}} do local k=m[1] and 0.848 or 0.973 local l=M.layout({width=s[1],height=s[2],safeZone=s[3]},m[1],m[2],k,{x=0,y=0,size=1.0}) local U=16/9*s[2] local origin=(math.max(0,s[1]-U))/2+ (1-s[3])/2*s[1]
 r[#r+1]={sw=s[1],sh=s[2],safe=s[3],circular=m[1],attach=m[2],rect=l.rect,compLeft=origin+l.x*U} end end return enc(r) end
