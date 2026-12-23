-- Integration fixture for the actual Core.lua and Scoring.lua using mocked WoW APIs.
local root = arg[1] or "."
dofile(root .. "/Scoring.lua")
local Advisor = CoAGearAdvisor
Advisor.Profiles = {
    [32] = {
        name = "Runemaster", armor = "Plate", primary = {"STR", "INT"},
        specs = {
            [61] = {name = "Engravement", role = "melee", primary = {"STR"},
                priority = {{"STR", "AP", "WEAPON_DPS"}, {"HIT"}}, weaponStyle = "dual_wield",
                weapons = {"Two one-handed melee weapons"}},
            [62] = {name = "Runecasting", role = "caster", primary = {"INT"},
                priority = {{"INT", "SP"}, {"HIT"}, {"CRIT"}}, weaponStyle = "caster",
                weapons = {"Caster-stat weapon and off-hand"}},
            [63] = {name = "Riftblade", role = "hybrid", primary = {"STR"},
                priority = {{"STR", "AP", "SP", "WEAPON_DPS"}, {"HIT"}},
                weaponStyle = "two_hand", weapons = {"Two-handed melee weapon"}},
        },
    },
}

local passed = 0
local function eq(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
    passed = passed + 1
end

local frames = {}
local methods = {}
methods.__index = methods
for _, name in ipairs({
    "SetWidth", "SetHeight", "SetSize", "SetJustifyH", "SetJustifyV",
    "SetWordWrap", "SetFrameStrata", "EnableMouse",
    "SetBackdrop", "SetBackdropColor", "SetTextColor",
}) do
    methods[name] = function() end
end
function methods:ClearAllPoints() self.point = nil end
function methods:SetPoint(point, relativeTo, relativePoint, x, y)
    self.point = {point, relativeTo, relativePoint, x or 0, y or 0}
    if point == "CENTER" and relativeTo and relativePoint == "CENTER" then
        local cx, cy = relativeTo:GetCenter()
        self.centerX, self.centerY = cx + (x or 0), cy + (y or 0)
    end
end
function methods:GetCenter() return self.centerX, self.centerY end
function methods:SetClampedToScreen(value) self.clamped = value end
function methods:SetMovable(value) self.movable = value end
function methods:RegisterForClicks(...) self.clicks = {...} end
function methods:RegisterForDrag(...) self.drag = {...} end
function methods:StartMoving() self.moving = true end
function methods:StopMovingOrSizing() self.moving = false end
function methods:SetOwner(owner) self.owner = owner end
function methods:IsOwned(owner) return self.owner == owner end
function methods:SetText(text) self.text = text end
function methods:SetScript(key, action) self.scripts[key] = action end
function methods:HookScript(key, action)
    self.hooks[key] = self.hooks[key] or {}
    table.insert(self.hooks[key], action)
end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:IsShown() return self.shown end
function methods:Show()
    local wasShown = self.shown
    self.shown = true
    self.showCount = self.showCount + 1
    if not wasShown and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:Hide() self.shown = false end
function methods:Enable() self.enabled = true end
function methods:Disable() self.enabled = false end
function methods:SetEnabled(enabled) self.enabled = enabled end
function methods:SetChecked(checked) self.checked = checked end
function methods:GetChecked() return self.checked end
function methods:GetStringHeight() return self.text and 12 or 0 end
function methods:GetItem() return self.link and "Item", self.link end
function methods:NumLines() return #self.lines end
function methods:AddLine(text)
    table.insert(self.lines, tostring(text))
end

local function object(kind, name, parent)
    local frame = setmetatable({
        kind = kind, name = name, parent = parent, scripts = {}, hooks = {}, events = {},
        shown = false, enabled = true, showCount = 0, lines = {},
    }, methods)
    frames[#frames + 1] = frame
    if name then _G[name] = frame end
    return frame
end
function CreateFrame(kind, name, parent)
    return object(kind, name, parent)
end
function methods:CreateFontString(name)
    return object("FontString", name, self)
end

UIParent = object("Frame")
UIParent.centerX, UIParent.centerY = 1000, 550
-- The launcher must work even if the native paper doll does not expose a frame.
CharacterFrame = nil
UISpecialFrames = {}
tinsert = table.insert
SlashCmdList = {}
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
GameTooltip = object("GameTooltip", "GameTooltip")
ItemRefTooltip = object("GameTooltip", "ItemRefTooltip")

local state = {classID = 32, specID = 62, level = 12, inventory = {}, items = {}}
function UnitClass()
    local class = Advisor.Profiles[state.classID]
    return class and class.name or "Unknown", class and class.token or "UNKNOWN", state.classID
end
function UnitLevel() return state.level end
function GetSpecialization() return state.specID end
function IsDualWielding() return false end
C_ClassInfo = {
    GetSpecInfoByID = function(id)
        local class = Advisor.Profiles[state.classID]
        local spec = class and class.specs[id]
        local labels = {}
        for _, key in ipairs(spec and (spec.nativePrimary or spec.primary) or {}) do
            labels[#labels + 1] = Advisor.Scoring.StatLabels[key]
        end
        return {PrimaryStats = labels}
    end,
}

local function link(id) return "|cffffffff|Hitem:" .. id .. ":0:0:0|h[Item " .. id .. "]|h|r" end
local function idOf(value)
    if type(value) == "number" then return value end
    return type(value) == "string" and tonumber(value:match("item:(%d+)"))
end
local function item(id, name, loc, stats, opts)
    local data = opts or {}
    data.name, data.equipLoc, data.stats = name, loc, stats
    state.items[id] = data
    return link(id)
end
function GetItemInfo(value)
    local id = idOf(value)
    local data = state.items[id]
    if not data or data.unavailable then return nil end
    return data.name, link(id), 2, 20, data.level or 1, "Equipment",
        data.subclass or "Plate", 1, data.equipLoc, nil, 0
end
function GetItemSubClassID(id)
    return state.items[id] and state.items[id].subclassID
end
function GetItemStats(value)
    local data = state.items[idOf(value)]
    if not data or data.statsError then error("Item data unavailable") end
    local copy = {PVE_POWER = 5}
    for key, number in pairs(data.stats or {}) do copy[key] = number end
    return copy
end
function GetInventoryItemLink(_, slot)
    local value = state.inventory[slot]
    if type(value) == "string" then return value end
end
function GetInventoryItemID(_, slot)
    local value = state.inventory[slot]
    return idOf(value)
end
function GetInventoryItemTexture(_, slot)
    return state.inventoryTextures and state.inventoryTextures[slot]
end

local function fire(tooltip, event)
    for _, action in ipairs(tooltip.hooks[event] or {}) do action(tooltip) end
end
local function hover(tooltip, value)
    fire(tooltip, "OnTooltipCleared")
    tooltip.lines = {"Native tooltip"}
    tooltip.link = value
    fire(tooltip, "OnTooltipSetItem")
    return table.concat(tooltip.lines, "\n")
end
local function contains(text, part, label)
    eq(text:find(part, 1, true) ~= nil, true, label .. " [" .. part .. "]")
end
local function excludes(text, part, label)
    eq(text:find(part, 1, true) == nil, true, label .. " [" .. part .. "]")
end
local function event(frame, key)
    frame.scripts.OnEvent(frame, key)
end

dofile(root .. "/Core.lua")
local events
for _, frame in ipairs(frames) do
    if frame.events.PLAYER_LOGIN then events = frame; break end
end
assert(events, "Core did not register PLAYER_LOGIN")
event(events, "PLAYER_LOGIN")
event(events, "PLAYER_ENTERING_WORLD")
eq(#GameTooltip.hooks.OnTooltipSetItem, 1, "Game tooltip hooked only once")
eq(#ItemRefTooltip.hooks.OnTooltipSetItem, 1, "Item reference tooltip hooked only once")

-- The launcher is always available independently of the character sheet.
local launcher = assert(CoAGearAdvisorLauncher, "Core did not create the movable launcher")
eq(launcher.text, "Gear Advisor", "Launcher label")
eq(launcher.parent, UIParent, "Launcher anchored to the game UI")
eq(launcher.movable, true, "Launcher is movable")
eq(launcher.clamped, true, "Launcher stays on screen")
eq(launcher.point[1], "CENTER", "Launcher center anchor")
eq(launcher.point[2], UIParent, "Launcher relative frame")
eq(launcher.point[3], "CENTER", "Launcher relative center anchor")
eq(launcher.point[4], 390, "Launcher default horizontal offset")
eq(launcher.point[5], -205, "Launcher default vertical offset")
eq(launcher.clicks[1], "LeftButtonUp", "Launcher registers left click")
eq(launcher.clicks[2], "RightButtonUp", "Launcher registers right click")
eq(launcher.drag[1], "LeftButton", "Launcher registers left drag")
event(events, "ADDON_LOADED")
eq(CoAGearAdvisorLauncher, launcher, "Repeated event retains launcher")
local launcherCount = 0
for _, candidate in ipairs(frames) do
    if candidate.name == "CoAGearAdvisorLauncher" then launcherCount = launcherCount + 1 end
end
eq(launcherCount, 1, "Launcher created once")

launcher.scripts.OnClick(launcher, "LeftButton")
local openedPanel = assert(CoAGearAdvisorFrame, "Launcher click did not create the panel")
eq(openedPanel:IsShown(), true, "Left click opens the panel")
launcher.scripts.OnClick(launcher, "LeftButton")
eq(openedPanel:IsShown(), false, "Left click toggles the panel closed")

launcher.scripts.OnDragStart(launcher)
eq(launcher.moving, true, "Drag starts moving")
launcher.centerX, launcher.centerY = 1125, 435
launcher.scripts.OnDragStop(launcher)
eq(launcher.moving, false, "Drag stops moving")
eq(CoAGearAdvisorDB.launcherX, 125, "Drag saves horizontal relative position")
eq(CoAGearAdvisorDB.launcherY, -115, "Drag saves vertical relative position")
launcher.scripts.OnClick(launcher, "LeftButton")
eq(openedPanel:IsShown(), false, "Drag release does not toggle panel")
launcher.scripts.OnMouseDown(launcher, "LeftButton")
launcher.scripts.OnClick(launcher, "LeftButton")
eq(openedPanel:IsShown(), true, "Next separate click still opens panel")

-- Some clients suppress the click entirely following a drag. A subsequent
-- mouse press must still toggle the panel instead of getting swallowed.
launcher.scripts.OnDragStart(launcher)
launcher.centerX, launcher.centerY = 1125, 435
launcher.scripts.OnDragStop(launcher)
launcher.scripts.OnMouseDown(launcher, "LeftButton")
launcher.scripts.OnClick(launcher, "LeftButton")
eq(openedPanel:IsShown(), false, "Fresh press after drag without release click still toggles")
launcher.scripts.OnMouseDown(launcher, "LeftButton")
launcher.scripts.OnClick(launcher, "LeftButton")
eq(openedPanel:IsShown(), true, "Panel reopens from launcher")
launcher.scripts.OnMouseDown(launcher, "RightButton")
launcher.scripts.OnClick(launcher, "RightButton")
eq(CoAGearAdvisorDB.launcherX, nil, "Right click clears saved horizontal position")
eq(CoAGearAdvisorDB.launcherY, nil, "Right click clears saved vertical position")
eq(launcher.point[4], 390, "Right click restores default horizontal offset")
eq(launcher.point[5], -205, "Right click restores default vertical offset")
eq(openedPanel:IsShown(), true, "Right click does not toggle panel")
launcher.scripts.OnEnter(launcher)
eq(GameTooltip.owner, launcher, "Launcher owns its help tooltip")
eq(GameTooltip:IsShown(), true, "Launcher help tooltip appears")
launcher.scripts.OnLeave(launcher)
eq(GameTooltip:IsShown(), false, "Launcher help tooltip disappears")
openedPanel:Hide()

local newRing = item(100, "New ring", "INVTYPE_FINGER",
    {ITEM_MOD_INTELLECT_SHORT = 20, ITEM_MOD_SPELL_POWER_SHORT = 15}, {level = 25, subclass = "Miscellaneous"})
state.inventory[11] = item(101, "Old ring", "INVTYPE_FINGER",
    {ITEM_MOD_INTELLECT_SHORT = 8, ITEM_MOD_SPELL_POWER_SHORT = 5}, {subclass = "Miscellaneous"})
state.inventory[12] = item(102, "Better ring", "INVTYPE_FINGER",
    {ITEM_MOD_INTELLECT_SHORT = 30, ITEM_MOD_SPELL_POWER_SHORT = 20}, {subclass = "Miscellaneous"})

local text = hover(GameTooltip, newRing)
contains(text, "CoA Gear Advisor - Runecasting", "Active spec tooltip")
contains(text, "Primary: Intellect", "Primary stat displayed")
contains(text, "Requires level 25", "Level requirement warning")
contains(text, "Ring 1 - Old ring", "First ring alternative")
contains(text, "Ring 2 - Better ring", "Second ring alternative")
contains(text, "+12 Intellect", "First ring stat gain")
contains(text, "-10 Intellect", "Second ring stat loss")
contains(text, "Listed priority stats increased", "Gain summary")
contains(text, "Listed priority stats decreased", "Loss summary")
contains(text, "Frigid Blast", "Reviewed Runemaster damage coefficient example")
eq(Advisor.Profiles[32].specs[62].armor, nil, "Spec data immutable")
local lines = GameTooltip:NumLines()
fire(GameTooltip, "OnTooltipSetItem")
eq(GameTooltip:NumLines(), lines, "Repeated event does not duplicate guidance")
eq(hover(GameTooltip, newRing), text, "Clear and reopen reconstructs tooltip")
contains(hover(ItemRefTooltip, newRing), "Ring 2", "Chat item link guidance")

state.inventory[11] = 101 -- item ID exists but its link is unavailable.
state.inventory[12] = nil
text = hover(GameTooltip, newRing)
contains(text, "Ring 1 (loading)", "Missing equipped link recognized as unknown")
contains(text, "Comparison unavailable", "Unknown slot not treated as zero stats")
contains(text, "Ring 2 (empty)", "Known empty slot")
contains(text, "+20 Intellect", "Empty slot gain from zero")
state.inventory[12] = 0
text = hover(GameTooltip, newRing)
contains(text, "Ring 2 (empty)", "Numeric zero item ID is known empty")
state.inventoryTextures = {[12] = "texture"}
text = hover(GameTooltip, newRing)
contains(text, "Ring 2 (loading)", "Texture without link or positive ID is unknown")
state.inventoryTextures = nil
state.inventory[11] = item(104, "Old power ring", "INVTYPE_FINGER",
    {INT = 8, PVE_POWER = 10, PVP_POWER = 25})
local rawPower = item(105, "Power ring", "INVTYPE_FINGER",
    {INT = 15, PVE_POWER = 15, PVP_POWER = 20})
text = hover(GameTooltip, rawPower)
contains(text, "+5 PvE power (item value)", "Ascension raw PvE power delta")
contains(text, "-5 PvP power (item value)", "Ascension raw PvP power delta")
excludes(text, "PvE power *", "PvE item power not a priority weight")
state.inventory[11] = nil

local pending = item(103, "Pending", "INVTYPE_FINGER", {INT = 3}, {unavailable = true})
eq(hover(GameTooltip, pending), "Native tooltip", "Candidate cache miss skipped")
state.items[103].unavailable = false
fire(GameTooltip, "OnTooltipSetItem")
contains(table.concat(GameTooltip.lines, "\n"), "CoA Gear Advisor", "Candidate lookup retries without clear")

state.specID = nil
contains(hover(GameTooltip, newRing), "Choose a specialization", "No spec does not invent priorities")
Advisor.Open()
local panel = assert(CoAGearAdvisorFrame)
eq(panel.spec.text, "No specialization selected", "Panel recognizes no spec")
eq(panel.mode.text, "Active specialization", "Automatic mode")
panel.next.scripts.OnClick(panel.next)
eq(CoAGearAdvisorDB.plannedSpecID, 61, "Choose first spec for planning")
eq(panel.spec.text, "Engravement", "Planned spec displayed")
contains(hover(GameTooltip, newRing), "Engravement (planning)", "Planning tooltip target")
panel.prev.scripts.OnClick(panel.prev)
eq(CoAGearAdvisorDB.plannedSpecID, 63, "Planning arrows wrap")
state.specID = 62
panel.auto.scripts.OnClick(panel.auto)
eq(CoAGearAdvisorDB.plannedSpecID, nil, "Clear planning override")
eq(panel.spec.text, "Runecasting", "Restore active spec")

state.specID = 63
state.inventory[16] = item(200, "Old main", "INVTYPE_WEAPONMAINHAND",
    {STR = 12, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 15}, {subclass = "Swords"})
state.inventory[17] = item(201, "Old shield", "INVTYPE_SHIELD",
    {STR = 4, STA = 15, ARMOR = 80}, {subclass = "Shields"})
local great = item(202, "Great blade", "INVTYPE_2HWEAPON",
    {STR = 30, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 22}, {subclass = "Two-Handed Swords"})
text = hover(GameTooltip, great)
contains(text, "Main hand + Off hand", "2H comparison includes both hands")
contains(text, "+14 Strength", "Subtract both displaced items")
contains(text, "-15 Stamina", "Displaced shield stamina loss")
contains(text, "-80 Armor", "Displaced shield armor loss")
excludes(text, "+7 weapon DPS", "No raw weapon DPS across two equipped hands")
state.inventory[17] = nil
text = hover(GameTooltip, great)
contains(text, "+18 Strength", "Main-hand only comparison")
contains(text, "+7 weapon DPS", "Nominal weapon DPS delta")

state.inventory[16] = great
local shield = item(203, "Another shield", "INVTYPE_SHIELD", {STR = 20, ARMOR = 20}, {subclass = "Shields"})
text = hover(GameTooltip, shield)
contains(text, "Replace the two-handed main-hand weapon first", "Off hand blocked behind equipped 2H")
excludes(text, "+20 Strength", "No gain claim from impossible offhand pairing")
state.inventory[16] = 202 -- cached ID, unavailable link.
text = hover(GameTooltip, shield)
contains(text, "waiting for main-hand item data", "Unknown main hand blocks offhand comparison")
excludes(text, "+20 Strength", "No offhand proposal while main hand is unknown")

-- Optional bundled tooltip parser contributes only a raw weapon DPS number.
LibStub = {GetLibrary = function(_, library)
    if library == "LibStatLogic-1.1" then
        return {GetSum = function(_, value)
            return {DPS = state.items[idOf(value)].libraryDPS}
        end}
    end
end}
state.inventory[16] = item(204, "Old parsed sword", "INVTYPE_2HWEAPON", {STR = 8}, {libraryDPS = 12})
local parsed = item(205, "Parsed sword", "INVTYPE_2HWEAPON", {STR = 10}, {libraryDPS = 17})
text = hover(GameTooltip, parsed)
contains(text, "+5 weapon DPS", "Optional raw tooltip DPS fallback")
LibStub = nil

local bag = item(300, "Bag", "INVTYPE_BAG", {STR = 1})
eq(hover(GameTooltip, bag), "Native tooltip", "Bags ignored")
state.classID = 1
eq(hover(GameTooltip, newRing), "Native tooltip", "Unsupported class ignored")
state.classID = 32
SlashCmdList.COAGEARADVISOR("tooltips")
eq(hover(GameTooltip, newRing), "Native tooltip", "Tooltip toggle off")
SlashCmdList.COAGEARADVISOR("tooltips")
contains(hover(GameTooltip, newRing), "CoA Gear Advisor", "Tooltip toggle back on")

-- Replace the controlled examples with the actual versioned profile data, then
-- exercise the same live selection/panel/tooltip paths for every native spec.
dofile(root .. "/Profiles.lua")
state.inventory[11], state.inventory[12] = nil, nil
local allStatsRing = item(400, "Universal test ring", "INVTYPE_FINGER",
    {STR = 6, AGI = 6, INT = 6, SPI = 6, STA = 6, SP = 5, AP = 5})
local classCount, specCount, talentPairings = 0, 0, 0
local function primaryText(profile)
    local labels = {}
    for _, key in ipairs(profile.primary) do
        labels[#labels + 1] = assert(Advisor.Scoring.StatLabels[key], "Unknown native primary " .. key)
    end
    return table.concat(labels, ", ")
end
for classID, class in pairs(Advisor.Profiles) do
    classCount = classCount + 1
    state.classID = classID
    for specID, spec in pairs(class.specs) do
        specCount = specCount + 1
        state.specID = specID
        CoAGearAdvisorDB.plannedSpecID = nil
        event(events, "ASCENSION_CA_SPECIALIZATION_ACTIVE_ID_CHANGED")
        local tag = class.name .. " / " .. spec.name
        eq(panel.class.text, class.name, tag .. " class panel")
        eq(panel.spec.text, spec.name, tag .. " spec panel")
        eq(panel.primary.text, primaryText(spec), tag .. " primary panel")
        eq(panel.priority.text ~= "", true, tag .. " priority panel")
        eq(panel.weapons.text ~= "", true, tag .. " weapon panel")
        text = hover(GameTooltip, allStatsRing)
        contains(text, "CoA Gear Advisor - " .. spec.name, tag .. " selected profile tooltip")
        contains(text, "Primary: " .. primaryText(spec), tag .. " primary tooltip")
        contains(text, "Listed priority stats increased", tag .. " priority gain")
        if spec.talentTwoHandDualWield then
            talentPairings = talentPairings + 1
            state.inventory[16], state.inventory[17] = great, great
            text = hover(GameTooltip, great)
            contains(text, "Talent-dependent weapon pairing", tag .. " special 2H talent branch")
            contains(text, "+30 Strength", tag .. " raw listed stats")
            excludes(text, "Main hand + Off hand", tag .. " no assumed displacement")
            excludes(text, "Preferred setup: two one-handed weapons.", tag .. " no incompatible generic advice")
            excludes(text, "Listed priority stats increased", tag .. " no inferred upgrade")
        end
    end
end
eq(classCount, 21, "Every CoA class exercised")
eq(specCount, 70, "Every CoA native specialization exercised")
eq(talentPairings >= 2, true, "Talent-dependent dual two-hand profiles tested")
state.classID = 32
eq(Advisor.Profiles[32].specs[61].name, "Engravement", "Runemaster native Engravement ID")
eq(primaryText(Advisor.Profiles[32].specs[61]), "Agility", "Runemaster Engravement attribute")
eq(primaryText(Advisor.Profiles[32].specs[62]), "Intellect, Spirit", "Runemaster Glyphic attributes")
eq(primaryText(Advisor.Profiles[32].specs[63]), "Agility", "Runemaster Riftblade attribute")

-- Simulate a fresh UI session with previously saved launcher coordinates.
-- A nil CharacterFrame still must not prevent the launcher from appearing.
CoAGearAdvisorDB.launcherX, CoAGearAdvisorDB.launcherY = 125, -115
CoAGearAdvisorLauncher, CoAGearAdvisorFrame = nil, nil
frames = {}
UIParent = object("Frame")
UIParent.centerX, UIParent.centerY = 1200, 700
CharacterFrame = nil
UISpecialFrames = {}
GameTooltip = object("GameTooltip", "GameTooltip")
ItemRefTooltip = object("GameTooltip", "ItemRefTooltip")
dofile(root .. "/Core.lua")
events = nil
for _, candidate in ipairs(frames) do
    if candidate.events.PLAYER_LOGIN then events = candidate; break end
end
assert(events, "Core did not register PLAYER_LOGIN after reload")
event(events, "PLAYER_LOGIN")
launcher = assert(CoAGearAdvisorLauncher, "Launcher did not return after reload")
eq(launcher.point[4], 125, "Reload restores the saved horizontal offset")
eq(launcher.point[5], -115, "Reload restores the saved vertical offset")
eq(launcher.centerX, 1325, "Saved relative position follows the current UI center")
eq(launcher.centerY, 585, "Saved relative position follows the current UI center vertically")
eq(CoAGearAdvisorDB.launcherX, 125, "Reload preserves launcher settings")
eq(CoAGearAdvisorDB.launcherY, -115, "Reload preserves vertical launcher settings")

print("CoAGearAdvisor integration: " .. passed .. " assertions passed")
