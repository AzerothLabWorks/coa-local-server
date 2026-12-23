-- Request a fresh server trainer list only while the Book of Artisans is open.
-- The server validates the live owned companion and retains all trainer checks.
local prefix = "COA_ARTISANS"
local debounce = 0.20
local minInterval = 0.65
local requestTimeout = 5
local replyTimeout = 2
local lateTimeout = 30
local maxNonce = 2147483647
local nonce = math.floor(GetTime() * 1000) % maxNonce
local dirty, pending, retired, reply, deferredClose
local lastSend = -math.huge
local showSerial = 0
local frame = CreateFrame("Frame")

local function BookGuid(raw)
    if type(raw) ~= "string" then return nil end
    local guid = raw:lower():gsub("^0x", "")
    if #guid ~= 16 or not guid:match("^[0-9a-f]+$") then return nil end
    local high = guid:sub(1, 4)
    if high ~= "f130" and high ~= "f140" then return nil end
    local entry = tonumber(guid:sub(5, 10), 16)
    if entry ~= 57500 and entry ~= 57524 then return nil end
    return guid
end

local function CurrentBook()
    return BookGuid(UnitGUID("npc"))
end

local function VisibleBook()
    if not ClassTrainerFrame or not ClassTrainerFrame:IsShown() then return nil end
    return CurrentBook()
end

local function MarkDirty()
    local guid = VisibleBook()
    if not guid then return end
    if dirty and dirty.guid == guid then return end
    dirty = {guid = guid, due = GetTime() + debounce}
end

local function Reset()
    dirty, pending, retired, reply, deferredClose = nil, nil, nil, nil, nil
    showSerial = showSerial + 1
end

local function IsSelf(sender)
    local name, realm = UnitName("player")
    if not name or type(sender) ~= "string" then return false end
    if sender == name then return true end
    realm = realm or (GetRealmName and GetRealmName())
    return name and realm and sender == name .. "-" .. realm:gsub("%s", "")
end

local function Receive(messagePrefix, message, channel, sender)
    if messagePrefix ~= prefix or channel ~= "WHISPER" or not IsSelf(sender) or
        type(message) ~= "string" then return end
    local responseNonce, guid = message:match("^R|1|([1-9][0-9]*)|([0-9a-f]+)$")
    if not guid or guid ~= BookGuid(guid) then return end
    local request
    if pending and responseNonce == pending.nonce then
        request = pending
        pending = nil
    elseif retired and responseNonce == retired.nonce then
        request = retired
        retired = nil
    else
        return
    end
    local visible = VisibleBook()
    -- A replaced companion cannot satisfy the old request. Still identify its
    -- resulting native packet so it cannot surprise-open the Book. If the
    -- player deliberately opened that exact companion, leave their window alone.
    if guid ~= request.guid and dirty and dirty.guid == request.guid then dirty = nil end
    reply = {guid = guid, suppress = visible ~= guid, expires = GetTime() + replyTimeout}
end

local function TrainerEvent(event)
    if event == "TRAINER_SHOW" then
        showSerial = showSerial + 1
        deferredClose = nil
    end
    if not reply or GetTime() > reply.expires then return end
    local current = CurrentBook()
    -- Native list reception updates the NPC token before the trainer event.
    -- UIParent may show the actual frame before or after our handler, so close
    -- a stale response only on the next frame, and only for its exact NPC.
    if current ~= reply.guid then return end
    if reply.suppress then
        deferredClose = {guid = reply.guid, serial = showSerial}
        if event == "TRAINER_SHOW" then reply = nil end
    else
        reply = nil
    end
end

frame:SetScript("OnEvent", function(_, event, ...)
    if event == "CHAT_MSG_ADDON" then
        Receive(...)
    elseif event == "TRAINER_CLOSED" then
        showSerial = showSerial + 1
        dirty, deferredClose = nil, nil
        -- Keep an outstanding request long enough to identify its late reply.
        if reply then reply.suppress = true end
    elseif event == "TRAINER_SHOW" or event == "TRAINER_UPDATE" then
        TrainerEvent(event)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LEAVING_WORLD" then
        Reset()
    else
        MarkDirty()
    end
end)

frame:SetScript("OnUpdate", function()
    if not dirty and not pending and not retired and not reply and not deferredClose then return end
    local now = GetTime()
    if pending and now > pending.expires then
        retired = pending
        retired.expires = now + lateTimeout
        pending = nil
    end
    if retired and now > retired.expires then retired = nil end
    if reply and now > reply.expires then reply = nil end
    if deferredClose then
        local close = deferredClose
        deferredClose = nil
        if close.serial == showSerial and VisibleBook() == close.guid then
            if reply and reply.guid == close.guid then reply = nil end
            if dirty and dirty.guid == close.guid then dirty = nil end
            CloseTrainer()
            return
        end
    end
    if not dirty then return end
    local guid = VisibleBook()
    if guid ~= dirty.guid then dirty = nil; return end
    if now < dirty.due or now < lastSend + minInterval or pending or reply then return end
    if InCombatLockdown and InCombatLockdown() then return end
    nonce = nonce % maxNonce + 1
    local id = string.format("%.0f", nonce)
    pending = {nonce = id, guid = guid, expires = now + requestTimeout}
    dirty = nil
    lastSend = now
    SendAddonMessage(prefix, "Q|1|" .. id, "WHISPER", UnitName("player"))
end)

if RegisterAddonMessagePrefix then RegisterAddonMessagePrefix(prefix) end
for _, event in ipairs({"TRAINER_SHOW", "TRAINER_UPDATE", "TRAINER_CLOSED", "SKILL_LINES_CHANGED",
    "CHAT_MSG_SKILL", "PLAYER_LEVEL_UP", "CHAT_MSG_ADDON", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD"}) do
    frame:RegisterEvent(event)
end
