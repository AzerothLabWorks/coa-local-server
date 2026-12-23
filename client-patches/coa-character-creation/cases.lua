
local root = assert(arg[1], "pass candidate GlueXML directory")
local function slice(file, first, last)
    local f = assert(io.open(root .. "/" .. file, "rb"))
    local text = f:read("*a"):gsub("\r\n","\n")
    f:close()
    local start = assert(text:find(first, 1, true))
    local stop = assert(text:find(last, start, true))
    assert(loadstring(text:sub(start, stop - 1), file))()
end
slice("CharacterSelect.lua", "local function CharacterSelect_CanCreateCharacter()", "local function CharacterSelect_GetRowHeight()")
slice("GlueParent.lua", "local glueScreenGeneration = 0;", "function SetPendingGlueScreenName(name)")
dofile(root .. "/RealmList/RealmList.lua")

local passed = 0
local function eq(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
    passed = passed + 1
end
local env = {}
local timers, requests, native, createShows
local function makeFrame(onShow)
    return {
        shown = false,
        IsShown = function(self) return self.shown end,
        Show = function(self) self.shown = true; if onShow then onShow() end end,
        Hide = function(self) self.shown = false end
    }
end
function GetRealmName() return env.connected and env.name or nil end
function GetServerName() return env.server end
function GetRealmId() return env.id end
function GetCVar(k) return k == "realmList" and env.endpoint end
function IsConnectedToServer() return env.connected end
function CharacterSelect_IsCorrectClient() return env.correct end
function CharacterSelect_GetTotalCharacterCount() return env.active,env.limit,env.active end
function GetRealmCategories() return "native", "metadata" end
function GetRealmInfo(tab,row)
    local info = env.rows[tab] and env.rows[tab][row]
    if info then return unpack(info,1,14) end
end
function string.SplitToTable(value,sep)
    local result={}
    for field in value:gmatch("[^" .. sep .. "]+") do result[#result+1]=field end
    return result
end
function string.split(sep,value)
    local a,b=value:match("(.-)"..sep.."(.*)")
    return a or value,b
end
function toboolean(x) return x=="1" or x==true end
function GetSpellDescription() return "test" end
EXPANSION_COLORS = {[2]={WrapText=function(_,text)return text end}}
EXPANSION2="Wrath"
Enum={RealmGameMode={ConquestOfAzeroth=11}}
GAMEMODE11="Conquest of Azeroth"
GAMEMODE12="Other"
tinsert=table.insert
function RequestRealmList(flag) requests=requests+1; eq(flag,1,"explicit query flag") end
function SetCurrentScreen(screen) native[#native+1]=screen end
function PlayGlueMusic() end
function PlayGlueAmbience() end
GlueAmbienceTracks={}
Timer={After=function(delay,callback) timers[#timers+1]={delay=delay,fn=callback} end}
GlueScreenInfo={charselect="CharacterSelect",charcreate="CharacterCreate",login="AccountLogin"}
function CharacterSelect_ChangeRealm()
    RealmList:CancelCreationRealmCheck()
    RequestRealmList(1)
end

local function runTimer(delay)
    for i,t in ipairs(timers) do
        if t.delay==delay then
            table.remove(timers,i)
            t.fn()
            return true
        end
    end
    return false
end
local function nativeRow(name,invalid,offline,locked)
    return {[1]=name,[2]=3,[3]=invalid,[4]=offline,[5]=true,[9]=locked,[13]=12340}
end
local function metadataRow(name,mode,unlocked)
    return {[1]=name .. "!2!" .. mode .. "!Voljin!" .. unlocked .. "!1!1!0",[4]=true}
end
local function reset()
    env={connected=true,name="COA G1",server="COA G1",id=1,endpoint="127.0.0.1:33726",correct=true,active=4,limit=20,rows={}}
    timers,requests,native,createShows={},0,{},0
    RealmList=setmetatable(makeFrame(),{__index=RealmListMixin})
    RealmList.Refresh=function(self) self.refreshed=true end
    CharacterSelect=makeFrame(); CharacterSelect.shown=true; CharacterSelect.charListReady=true
    CharacterCreate=makeFrame(function() createShows=createShows+1 end)
    AccountLogin=makeFrame()
    PAID_SERVICE_TYPE=nil
    SetCurrentGlueScreenName("charselect")
end
local function attempt()
    SetGlueScreen("charcreate")
end
local function singleNative()
    env.rows={{nativeRow(env.name)}}
end
local function singleCoA()
    env.rows={{nativeRow(env.name)},{metadataRow(env.name,11,"1")}}
end
local function verifyResumed(label)
    eq(runTimer(0),true,label.." scheduled")
    eq(createShows,1,label.." create once")
    eq(CharacterCreate:IsShown(),true,label.." create visible")
    eq(CharacterSelect:IsShown(),false,label.." select hidden")
    eq(GetCurrentGlueScreenName(),"charcreate",label.." Lua state")
    eq(native[#native],"charcreate",label.." native state")
    eq(RealmList:IsShown(),false,label.." realm picker hidden")
    eq(RealmList.pendingCreationRealmCheck,nil,label.." pending cleared")
end

-- Empty ad on click: no frame changes, only one query, no duplicate request.
reset(); attempt(); attempt()
eq(requests,1,"one query for repeated clicks")
eq(createShows,0,"defer before native preview")
eq(CharacterSelect:IsShown(),true,"select stays visible")
eq(GetCurrentGlueScreenName(),"charselect","Lua screen stays coherent")
eq(#native,0,"no native screen change while pending")
RealmList:OPEN_REALM_LIST()
eq(RealmList:IsShown(),false,"empty suggestion suppressed")
singleCoA()
RealmList:OPEN_REALM_LIST(); RealmList:OPEN_REALM_LIST(); attempt()
eq(requests,1,"no duplicate query after metadata arrives")
verifyResumed("synthetic metadata and one real row")
eq(runTimer(0),false,"no duplicate deferred create")
eq(runTimer(5),true,"old timeout fired safely")
eq(createShows,1,"timeout cannot duplicate")
eq(RealmList:UsesCoACreationFallback(),false,"native annotated realm retains native mode")

reset(); singleCoA(); attempt()
eq(requests,0,"known realm needs no extra query")
eq(createShows,1,"known realm direct path")
eq(native[#native],"charcreate","direct native state")
reset(); attempt(); singleNative(); RealmList:OPEN_REALM_LIST()
verifyResumed("plain realm fallback")
eq(RealmList:UsesCoACreationFallback(),true,"plain realm retains CoA fallback")

-- Multiple eligible realms, unknown same realm, offline, locked, invalid, purchase.
local badCases={
    {"multiple",function() env.rows={{nativeRow(env.name),nativeRow("Other")}} end},
    {"changed",function() env.rows={{nativeRow("Other")}} end},
    {"offline",function() env.rows={{nativeRow(env.name,false,true)}} end},
    {"locked",function() env.rows={{nativeRow(env.name,false,false,true)}} end},
    {"invalid",function() env.rows={{nativeRow(env.name,true)}} end},
    {"purchase",function() env.rows={{nativeRow(env.name)},{metadataRow(env.name,12,"0")}} end},
}
for _,case in ipairs(badCases) do
    reset(); attempt(); case[2](); RealmList:OPEN_REALM_LIST()
    eq(RealmList:IsShown(),true,case[1].." ordinary picker")
    eq(createShows,0,case[1].." no create")
    eq(RealmList.pendingCreationRealmCheck,nil,case[1].." cancelled")
    eq(runTimer(0),false,case[1].." no resume")
end
reset(); attempt(); env.rows={{nativeRow(env.name),nativeRow("Offline",false,true)},{metadataRow(env.name,11,"1")}}
RealmList:OPEN_REALM_LIST(); verifyResumed("one eligible plus offline real row")

-- Timeout and manual change must not trigger a stale callback.
reset(); attempt(); eq(runTimer(5),true,"timeout during absent metadata")
eq(RealmList:IsShown(),true,"timeout uses normal picker")
eq(createShows,0,"timeout no speculative create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); CharacterSelect_ChangeRealm()
eq(runTimer(0),true,"explicit change has old deferred callback")
eq(createShows,0,"explicit change cancels callback")
RealmList:OPEN_REALM_LIST(); eq(RealmList:IsShown(),true,"manual realm list stays normal")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); SetGlueScreen("login")
eq(runTimer(0),true,"logout has old deferred callback")
eq(createShows,0,"logout cancels callback")
eq(GetCurrentGlueScreenName(),"login","login state preserved")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.endpoint="other"
eq(runTimer(0),true,"endpoint switch callback")
eq(createShows,0,"endpoint mismatch no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.id=8
eq(runTimer(0),true,"id switch callback")
eq(createShows,0,"id mismatch no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.server="other"
eq(runTimer(0),true,"name mismatch callback")
eq(createShows,0,"name mismatch no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.connected=false
eq(runTimer(0),true,"disconnect callback")
eq(createShows,0,"disconnect no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); CharacterSelect.charListReady=false
eq(runTimer(0),true,"char list reset callback")
eq(createShows,0,"char list no longer ready")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.active=env.limit
eq(runTimer(0),true,"slot cap callback")
eq(createShows,0,"slot cap no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); CharacterSelect.viewingInactiveList=true
eq(runTimer(0),true,"inactive roster callback")
eq(createShows,0,"inactive view no create")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.rows[1][2]=nativeRow("Other")
eq(runTimer(0),true,"late second realm callback")
eq(createShows,0,"second playable realm no auto create")
eq(RealmList:IsShown(),true,"second playable realm ordinary picker")
reset(); attempt(); singleCoA(); RealmList:OPEN_REALM_LIST(); env.rows[1][1]=nativeRow(env.name,false,true)
eq(runTimer(0),true,"late offline flag callback")
eq(createShows,0,"offline current no auto create")
eq(RealmList:IsShown(),true,"offline current ordinary picker")

-- Slot readiness also applies to cached direct path; paid paths retain original behavior.
reset(); singleCoA(); CharacterSelect.charListReady=false; attempt()
eq(createShows,0,"direct path waits for native ready")
reset(); singleCoA(); env.active=env.limit; attempt()
eq(createShows,0,"cap prevents cached path")
reset(); PAID_SERVICE_TYPE="race"; attempt()
eq(createShows,1,"paid customization preserves existing path")
eq(requests,0,"paid customization did not request new realm data")
-- A nested OnShow redirect takes ownership of the native and Lua screen state.
reset(); singleCoA(); CharacterCreate=makeFrame(function() createShows=createShows+1; SetGlueScreen("charselect") end)
attempt()
eq(createShows,1,"redirect invoked once")
eq(GetCurrentGlueScreenName(),"charselect","outer did not overwrite nested Lua screen")
eq(native[#native],"charselect","outer did not overwrite nested native screen")
eq(#native,1,"only nested native transition committed")
eq(CharacterSelect:IsShown(),true,"nested selected visible")
eq(CharacterCreate:IsShown(),false,"redirect closed creation frame")
print(passed .. " character creation flow assertions passed")
