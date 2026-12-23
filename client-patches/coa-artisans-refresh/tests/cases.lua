-- Offline client API/event-order checks; no live game or account data.
local source = assert(arg[1], "usage: lua5.1 cases.lua CoAArtisansRefresh.lua")
local assertions = 0
local function check(value, what)
    assert(value, what)
    assertions = assertions + 1
end
local Book = "0xF13000E09C001234" -- creature entry 57500
local Beginner = "0xF13000E0B4001235" -- creature entry 57524
local OtherBook = "0xF13000E09C001236" -- different summon
local Trainer = "0xF1300006BC001234"
local function wire(raw) return (raw:lower():gsub("^0x", "")) end
local function context()
    local h = {now=1000, sent={}, closed=0, shown=false, npc=nil, combat=false, events={}, scripts={}}
    local env = setmetatable({}, {__index=_G})
    env.GetTime = function() return h.now end
    env.UnitGUID = function(unit) if unit == "npc" then return h.npc end end
    env.UnitName = function(unit) if unit == "player" then return "Testing", "Local Realm" end end
    env.GetRealmName = function() return "Local Realm" end
    env.ClassTrainerFrame = {IsShown=function() return h.shown end}
    env.InCombatLockdown = function() return h.combat end
    env.RegisterAddonMessagePrefix = function(prefix) h.prefix=prefix end
    env.SendAddonMessage = function(prefix, payload, channel, target)
        check(prefix == "COA_ARTISANS", "request prefix")
        check(channel == "WHISPER" and target == "Testing", "only self-whisper")
        local nonce = payload:match("^Q|1|([1-9][0-9]*)$")
        check(nonce and tonumber(nonce) <= 2147483647, "exact positive nonce-only request format")
        h.sent[#h.sent+1] = {nonce=nonce, now=h.now}
    end
    local frame = {}
    function frame:RegisterEvent(name) h.events[name]=true end
    function frame:SetScript(name, fn) h.scripts[name]=fn end
    env.CreateFrame = function() return frame end
    function h.fire(event, ...)
        assert(h.events[event], "event not registered: " .. event)
        h.scripts.OnEvent(frame, event, ...)
    end
    function h.advance(dt)
        h.now=h.now+dt
        h.scripts.OnUpdate(frame, dt)
    end
    function h.open(guid, frameShowsAfterEvent)
        h.npc=guid
        if not frameShowsAfterEvent then h.shown=true end
        h.fire("TRAINER_SHOW")
        h.shown=true
    end
    function h.close()
        h.shown=false
        h.npc=nil
        h.fire("TRAINER_CLOSED")
    end
    env.CloseTrainer = function()
        h.closed=h.closed+1
        h.close()
    end
    function h.ack(nonce, guid, prefix, channel, sender)
        h.fire("CHAT_MSG_ADDON", prefix or "COA_ARTISANS", "R|1|"..nonce.."|"..guid,
            channel or "WHISPER", sender or "Testing")
    end
    function h.skill()
        h.fire("SKILL_LINES_CHANGED")
        h.fire("CHAT_MSG_SKILL", "synthetic skill gain")
    end
    function h.request()
        h.skill(); h.advance(0.21)
        check(#h.sent>0,"request issued")
        return h.sent[#h.sent].nonce
    end
    local chunk = assert(loadfile(source))
    setfenv(chunk, env)
    chunk()
    check(h.prefix == "COA_ARTISANS", "prefix registered where supported")
    return h
end

-- Closed and ordinary trainer windows are excluded, even if their names resemble the Book.
local h=context()
h.skill();h.advance(1);check(#h.sent==0,"closed window")
h.open(Trainer);h.skill();h.advance(1);check(#h.sent==0,"ordinary trainer")
h.open("0x000000E09C001234");h.skill();h.advance(1);check(#h.sent==0,"wrong object kind")
h.open("0xF13000E09C00123");h.skill();h.advance(1);check(#h.sent==0,"malformed object GUID")
-- Coalesce repeated skill events. One pending request and minimum send interval.
h=context();h.open(Book)
h.skill();h.advance(0.10);h.skill();h.advance(0.09);check(#h.sent==0,"debounced")
h.advance(0.02);check(#h.sent==1,"one request for repeated skill events")
local n=h.sent[1].nonce
h.skill();h.advance(0.35);check(#h.sent==1,"single outstanding request")
h.ack(n,wire(Book),"OTHER");h.ack(n,wire(Book),nil,"PARTY");h.ack(n,wire(Book),nil,nil,"OtherPlayer")
h.ack(tostring(tonumber(n)+1),wire(Book));h.ack(n,wire(Book):upper());h.advance(0.01)
check(#h.sent==1,"wrong prefix/channel/sender/nonce/GUID rejected")
h.ack(n,wire(Book),nil,nil,"Testing-LocalRealm")
h.fire("TRAINER_UPDATE");h.advance(0.05);check(#h.sent==1,"minimum interval still enforced")
h.advance(0.26);check(#h.sent==2,"queued new skill change sent once after reply and interval")
check(h.sent[2].now-h.sent[1].now>=0.65,"server throttle margin")
check(h.sent[1].nonce~=h.sent[2].nonce,"distinct nonces")
h.ack(h.sent[2].nonce,wire(Book));h.fire("TRAINER_UPDATE");h.advance(1)
check(#h.sent==2 and h.closed==0,"ordinary refresh stays open without polling")
-- Closing before debounce cancels the request entirely.
h=context();h.open(Book);h.skill();h.close();h.advance(1);check(#h.sent==0,"closed during debounce")
-- Switching companions during debounce cannot target the replacement.
h=context();h.open(Book);h.skill();h.open(OtherBook);h.advance(1);check(#h.sent==0,"replaced before debounce")
-- Closed in flight: ACK precedes actual list, and frame may show after our event callback.
h=context();h.open(Book);n=h.request();h.close();h.ack(n,wire(Book));h.open(Book,true)
check(h.shown and h.closed==0,"late native list before deferred close")
h.advance(0);check(not h.shown and h.closed==1,"late list suppressed after close")
-- Update may precede show, including an update delivered while the trainer frame is hidden.
h=context();h.open(Book);n=h.request();h.close();h.ack(n,wire(Book));h.npc=Book;h.fire("TRAINER_UPDATE");h.advance(0)
h.open(Book,true);h.advance(0);check(h.closed==1 and not h.shown,"update-before-show late response suppressed")
-- Closing between ACK and native list also suppresses the late show.
h=context();h.open(Book);n=h.request();h.ack(n,wire(Book));h.close();h.open(Book);h.advance(0)
check(h.closed==1,"close after ACK")
-- Unit GUID may use the pet high type for a companion.
h=context();h.open("0xF14000E09C001234");h.skill();h.advance(0.21)
check(#h.sent==1,"Book companion pet GUID")
-- An intentional reopen before ACK should remain visible.
h=context();h.open(Book);n=h.request();h.close();h.open(Book);h.ack(n,wire(Book));h.fire("TRAINER_SHOW");h.advance(0)
check(h.shown and h.closed==0,"deliberate reopen before ACK preserved")
-- A later deliberate show before deferred close must not be hidden.
h=context();h.open(Book);n=h.request();h.close();h.ack(n,wire(Book));h.open(Book,true);h.open(Book);h.advance(0)
check(h.shown and h.closed==0,"subsequent deliberate reopen preserved")
-- A delayed list for a different owned companion never falsely satisfies the old request.
h=context();h.open(Book);n=h.request();h.close();h.ack(n,wire(OtherBook));h.open(OtherBook);h.advance(0)
check(not h.shown and h.closed==1,"mismatched replacement response suppressed")
-- Never close a trainer whose GUID is different from the ACKed Book.
h=context();h.open(Book);n=h.request();h.close();h.ack(n,wire(Book));h.open(Trainer);h.advance(0)
check(h.shown and h.closed==0 and h.npc==Trainer,"unrelated trainer remains open")
-- Explicitly opening a replacement before ACK is intentional, not a stray popup.
h=context();h.open(Book);n=h.request();h.close();h.open(OtherBook);h.ack(n,wire(OtherBook));h.fire("TRAINER_SHOW");h.advance(0)
check(h.shown and h.closed==0,"deliberately opened replacement preserved")
-- The Beginner's entry is included, and combat delays rather than creates another request.
h=context();h.open(Beginner);h.combat=true;h.skill();h.advance(1);check(#h.sent==0,"combat defers")
h.combat=false;h.advance(0);check(#h.sent==1,"beginner Book requests after combat")
-- A no-ACK server can recover after timeout; a retired request still allows a bounded late close.
h=context();h.open(Book);n=h.request();h.close();h.advance(5.1);h.ack(n,wire(Book));h.open(Book);h.advance(0)
check(h.closed==1,"retired request late response suppressed")
h.open(Book);h.skill();h.advance(0.21);check(#h.sent==2,"fresh request after retired reply")
-- Event-only behavior: no ongoing polling without a skill/level event.
h=context();h.open(Book);h.advance(90);check(#h.sent==0,"no background polling")
h.fire("PLAYER_LEVEL_UP", 8);h.advance(0.21);check(#h.sent==1,"level eligibility refresh")
h.fire("PLAYER_LEAVING_WORLD");h.close();h.advance(1);h.open(Book);h.advance(1)
check(#h.sent==1,"world transition clears old queued state")
print("CoA Book of Artisans refresh Lua 5.1 checks passed: " .. assertions)
