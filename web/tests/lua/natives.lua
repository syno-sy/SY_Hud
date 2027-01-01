local function v(t) return function() return table.unpack(t) end end
LoadResourceFile=function() return nil end json={decode=function() end}
GlobalState={['SY_Hud:online']=5} LocalPlayer={state={proximity={index=3}}}
sw,sh,safe=1920,1080,1.0
GetActiveScreenResolution=function() return sw,sh end GetSafeZoneSize=function() return safe end
speed=20.0 gear=3 steerX=0.0 lightsv=0
for n,r in pairs{MumbleIsPlayerTalking=1,GetEntityHeading=90.0,GetEntityMaxHealth=200,GetEntityHealth=175,GetPedArmour=40,GetPlayerSprintStaminaRemaining=0.0,GetStreetNameAtCoord=5,GetStreetNameFromHashKey='Vinewood Blvd',GetNameOfZone='X',GetLabelText='Downtown',GetPrevWeatherTypeHashName=0,GetClockHours=9,GetClockMinutes=5,GetClockSeconds=0,GetIsVehicleEngineRunning=1,GetVehicleIndicatorLights=1,GetVehicleCurrentRpm=0.456,GetVehicleFuelLevel=65.2,IsToggleModOn=false,GetVehicleEngineHealth=1000.0,GetVehicleHandbrake=false,IsVehicleSirenOn=1,IsThisModelABike=false,GetEntityModel=1,IsBoatAnchoredAndFrozen=1,GetEntityRoll=12.4,GetEntityHeightAboveGround=40.0,IsNuiFocused=false,DoesEntityExist=true,GetTimeSinceLastInput=0,IsScreenFadedOut=false,IsRadarHidden=false,GetNorthRadarBlip=1,RequestScaleformMovie=1,HasScaleformMovieLoaded=true,GetFirstBlipInfoId=9} do _G[n]=function() return r end end
GetVehicleLightsState=function() return 1,lightsv,0 end
GetPrevWeatherTypeHashName=function() local h=joaat('RAIN') return h>0x7fffffff and h-0x100000000 or h end
GetEntitySpeed=function() return speed end GetVehicleCurrentGear=function() return gear end
GetEntitySpeedVector=function() return {x=steerX,y=20.0} end
class=6 GetVehicleClass=function() return class end GetEntityVelocity=function() return {x=0.0,y=0.0,z=3.0} end
GetGameplayCamRot=function() return {z=-45.0} end GetEntityCoords=function() return {x=0.0,y=0.0,z=30.0} end
GetControlInstructionalButton=function(_,h) return h==(joaat('openPhone')|0x80000000) and 't_P' or 'b_171' end
Entity=function() return {state={}} end
drawn=0 blip=true
DoesBlipExist=function() return blip end GetBlipInfoIdCoord=function() return {x=300.0,y=400.0,z=0.0} end GetGroundZFor_3dCoord=function() return false,0.0 end DrawMarker=function() drawn=drawn+1 end
for _,n in ipairs{'RemoveReplaceTexture','SetMinimapClipType','SetRadarZoom','SetBlipAlpha','SetRadarBigmapEnabled','BeginScaleformMovieMethod','ScaleformMovieMethodAddParamInt','EndScaleformMovieMethod','SetDrawOrigin','SetTextFont','SetTextScale','SetTextColour','SetTextOutline','SetTextCentre','BeginTextCommandDisplayText','EndTextCommandDisplayText','ClearDrawOrigin'} do _G[n]=function() end end
-- Blips by handle: 21 is a normal blip, 22 a box, 23 a circle, 24 a circle already off the minimap
blips={[21]={sprite=1,type=4,display=4},[22]={sprite=1,type=11,display=2},[23]={sprite=9,type=7,display=4},[24]={sprite=9,type=7,display=3}}
do local at local function after(sprite,from) for id=from,40 do if blips[id] and blips[id].sprite==sprite then at=id return id end end return 0 end
 local first,exists=GetFirstBlipInfoId,DoesBlipExist
 GetFirstBlipInfoId=function(s) if s==8 then return first(s) end return after(s,21) end GetNextBlipInfoId=function(s) return after(s,at+1) end
 DoesBlipExist=function(b) if b==9 then return exists(b) end return blips[b]~=nil end end
GetBlipInfoIdType=function(b) return blips[b].type end GetBlipInfoIdDisplay=function(b) return blips[b].display end SetBlipDisplay=function(b,d) blips[b].display=d end
AddTextComponentSubstringPlayerName=function(s) label=s end
SetStreamedTextureDictAsNoLongerNeeded=function() end requested=nil lib.requestStreamedTextureDict=function(d) requested=d Wait(50) end
masks={} AddReplaceTexture=function(_,t,d,m) assert(requested==d,'mask file not loaded') masks[t]=m end
comp={} SetMinimapComponentPosition=function(n,_,_,x,y,w,h) comp[n]={x=x,y=y,w=w,h=h} end
DisplayRadar=function(x) radar=x end SetNuiFocus=function(x) focus=x end
bags={} AddStateBagChangeHandler=function(_,_,fn) bags[1]=fn end GetEntityFromStateBagName=function() return now>=spawnAt and 55 or 0 end
ind={} SetVehicleIndicatorLights=function(_,s,on) ind[s]=on end TriggerServerEvent=function(...) serverSent={...} end
paused=false IsPauseMenuActive=function() return paused end IsDuplicityVersion=function() return false end GetInvokingResource=function() return invoker or 'es_extended' end
NetworkIsPlayerActive=function() return active end GetPlayerName=function() return 'SteamName' end PlayerId=function() return 0 end
function last(a,k) for i=#sentLog,1,-1 do local m=sentLog[i] if m.action==a and (not k or m.data[k]~=nil) then if k then return m.data[k] end return m.data end end end
function eq(a,b,w) if a~=b then error(('%s: got %s, want %s'):format(w,tostring(a),tostring(b)),2) end end
S={shape='Square',rounded=true,attach=true,refresh='Balanced',mapOnFoot=false,compass=true,cinematic=false,hideIdle=true,marker=true,unit='KMH',speedo='Drift'}
