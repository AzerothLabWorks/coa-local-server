local Advisor = CoAGearAdvisor
local Scoring = Advisor.Scoring

local GOLD = {1, 0.82, 0}
local WHITE = {0.96, 0.96, 0.96}
local MUTED = {0.70, 0.72, 0.75}
local GREEN = {0.25, 1, 0.4}
local RED = {1, 0.35, 0.35}
local summaryColors = {gain = GREEN, loss = RED, tradeoff = GOLD, similar = MUTED, unknown = MUTED}
local roleLabels = {
    melee = "Melee damage", ranged = "Ranged damage", caster = "Spell damage",
    tank = "Tank", healer = "Healer", hybrid = "Hybrid / support", support = "Support",
}
local slots = {
    [1] = "Head", [2] = "Neck", [3] = "Shoulder", [4] = "Shirt",
    [5] = "Chest", [6] = "Waist", [7] = "Legs", [8] = "Feet",
    [9] = "Wrist", [10] = "Hands", [11] = "Ring 1", [12] = "Ring 2",
    [13] = "Trinket 1", [14] = "Trinket 2", [15] = "Back",
    [16] = "Main hand", [17] = "Off hand", [18] = "Ranged / relic", [19] = "Tabard",
}

local function settings()
    if type(CoAGearAdvisorDB) ~= "table" then
        CoAGearAdvisorDB = {}
    end
    return CoAGearAdvisorDB
end

local function statLabel(key)
    local names = Scoring.StatLabels or {}
    return names[key] or key
end

local function statList(keys, separator)
    local labels = {}
    for _, key in ipairs(keys or {}) do
        labels[#labels + 1] = statLabel(key)
    end
    return table.concat(labels, separator or ", ")
end

local function priorityText(priority)
    local tiers = {}
    for _, tier in ipairs(priority or {}) do
        local label = statList(tier, " / ")
        if label ~= "" then tiers[#tiers + 1] = label end
    end
    return #tiers > 0 and table.concat(tiers, "  >  ") or "Unavailable"
end

local function currentSpecID()
    if type(GetSpecialization) == "function" then
        local ok, id = pcall(GetSpecialization)
        if ok then return tonumber(id) end
    end
end

local function getContext()
    local name, token, classID = UnitClass("player")
    classID = tonumber(classID)
    local class = Advisor.Profiles[classID]
    local activeID = currentSpecID()
    local db = settings()
    local plannedID = tonumber(db.plannedSpecID)
    if not class then
        return {className = name or token or "Unknown", classID = classID, activeID = activeID}
    end
    if plannedID and not class.specs[plannedID] then
        plannedID = nil
        db.plannedSpecID = nil
    end
    local specID = plannedID or activeID
    local data = class.specs[specID]
    local context = {
        className = class.name or name, classID = classID, class = class,
        activeID = activeID, specID = specID, planned = plannedID ~= nil,
    }
    if data then
        -- Keep the authored profile immutable when combining class equipment guidance.
        local profile = {}
        for key, value in pairs(data) do profile[key] = value end
        profile.armor = profile.armor or class.armor
        context.profile = profile
        if C_ClassInfo and type(C_ClassInfo.GetSpecInfoByID) == "function" then
            local ok, info = pcall(C_ClassInfo.GetSpecInfoByID, specID)
            if ok and type(info) == "table" then context.native = info end
        end
    end
    return context
end

local function makeLabel(parent, font, x, y, width, color)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetWidth(width)
    label:SetJustifyH("LEFT")
    label:SetJustifyV("TOP")
    if label.SetWordWrap then label:SetWordWrap(true) end
    if color then label:SetTextColor(unpack(color)) end
    return label
end

local frame
local function sortedSpecIDs(class)
    local ids = {}
    for id in pairs(class and class.specs or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function updatePanel()
    if not frame then return end
    local ctx = getContext()
    local profile = ctx.profile
    frame.class:SetText(ctx.className)
    frame.mode:SetText(ctx.planned and "Planning specialization" or "Active specialization")
    frame.spec:SetText(profile and profile.name or "No specialization selected")
    frame.role:SetText(profile and (roleLabels[profile.role] or profile.role or "Damage") or "Choose a specialization to preview gear.")
    frame.primary:SetText(profile and statList(profile.primary)
        or (ctx.class and "Possible: " .. statList(ctx.class.primary)) or "Unavailable")
    frame.priority:SetText(profile and priorityText(profile.priority) or "Use the arrows to preview a specialization.")
    frame.armor:SetText(profile and (profile.armor or "Use eligible armor") or (ctx.class and ctx.class.armor or "Unavailable"))
    frame.weapons:SetText(profile and table.concat(profile.weapons or {}, "; ") or "")
    local nativePrimary = ctx.native and ctx.native.PrimaryStats
    local advisory = profile and profile.notes or ""
    if profile and type(nativePrimary) == "table" and #nativePrimary > 0 then
        local clientStats = table.concat(nativePrimary, ", ")
        local profileStats = statList(profile.primary)
        if clientStats ~= profileStats then
            advisory = (advisory ~= "" and advisory .. "\n" or "") ..
                "Client metadata lists " .. clientStats .. ". Gear guidance uses the reviewed server specialization data."
        end
    end
    frame.notes:SetText(advisory)
    frame.coverage:SetText(profile and ((profile.confidence or "Reviewed PvE priority guidance")
        .. ". Hit and expertise depend on caps and target.") or
        (ctx.class and "Planning works before you choose a specialization." or "This class is outside the CoA profile set."))

    -- Keep the summary legible even when a spec has longer notes or priority tiers.
    local function position(label, x, y)
        label:ClearAllPoints()
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
    end
    local armorY = -197 - math.max(48, frame.priority:GetStringHeight() + 16)
    position(frame.armorLabel, 25, armorY - 2)
    position(frame.armor, 140, armorY)
    local weaponsY = armorY - 28
    position(frame.weaponsLabel, 25, weaponsY - 2)
    position(frame.weapons, 140, weaponsY)
    local notesY = weaponsY - math.max(42, frame.weapons:GetStringHeight() + 16)
    position(frame.notes, 25, notesY)
    local coverageY = notesY - math.max(25, frame.notes:GetStringHeight() + 12)
    position(frame.coverage, 25, coverageY)
    frame:SetHeight(math.max(440, -coverageY + frame.coverage:GetStringHeight() + 62))
    local ids = sortedSpecIDs(ctx.class)
    if #ids > 0 then frame.prev:Enable(); frame.next:Enable() else frame.prev:Disable(); frame.next:Disable() end
    frame.auto:SetEnabled(ctx.planned == true)
    frame.tooltipCheck:SetChecked(settings().tooltips ~= false)
end

local function chooseSpec(direction)
    local ctx = getContext()
    local ids = sortedSpecIDs(ctx.class)
    if #ids == 0 then return end
    local index = 0
    for i, id in ipairs(ids) do
        if id == ctx.specID then index = i; break end
    end
    if index == 0 then
        index = direction < 0 and #ids or 1
    else
        index = ((index - 1 + direction) % #ids) + 1
    end
    settings().plannedSpecID = ids[index]
    updatePanel()
end

local function panelButton(parent, text, x, y, width, callback)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    button:SetSize(width, 24)
    button:SetText(text)
    button:SetScript("OnClick", callback)
    return button
end

local function createPanel()
    if frame then return end
    frame = CreateFrame("Frame", "CoAGearAdvisorFrame", UIParent)
    frame:SetSize(540, 450)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = {left = 8, right = 8, top = 8, bottom = 8},
    })
    frame:SetBackdropColor(0.07, 0.07, 0.09, 0.96)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    makeLabel(frame, "GameFontNormalLarge", 25, -21, 470, GOLD):SetText("CoA Gear Advisor")
    makeLabel(frame, "GameFontNormalSmall", 25, -51, 92, MUTED):SetText("CLASS")
    frame.class = makeLabel(frame, "GameFontHighlightLarge", 126, -47, 330, WHITE)
    frame.mode = makeLabel(frame, "GameFontNormalSmall", 25, -80, 200, MUTED)
    frame.spec = makeLabel(frame, "GameFontHighlightLarge", 25, -96, 350, WHITE)
    frame.prev = panelButton(frame, "<", 386, -94, 30, function() chooseSpec(-1) end)
    frame.next = panelButton(frame, ">", 416, -94, 30, function() chooseSpec(1) end)
    frame.auto = panelButton(frame, "Auto", 447, -94, 66, function()
        settings().plannedSpecID = nil
        updatePanel()
    end)
    frame.role = makeLabel(frame, "GameFontHighlightSmall", 25, -124, 485, MUTED)
    makeLabel(frame, "GameFontNormalSmall", 25, -151, 112, GOLD):SetText("PRIMARY STAT")
    frame.primary = makeLabel(frame, "GameFontHighlight", 140, -149, 365, WHITE)
    makeLabel(frame, "GameFontNormalSmall", 25, -180, 490, GOLD):SetText("STAT PRIORITY")
    frame.priority = makeLabel(frame, "GameFontHighlight", 25, -197, 490, WHITE)
    frame.armorLabel = makeLabel(frame, "GameFontNormalSmall", 25, -252, 112, GOLD)
    frame.armorLabel:SetText("ARMOR")
    frame.armor = makeLabel(frame, "GameFontHighlight", 140, -250, 365, WHITE)
    frame.weaponsLabel = makeLabel(frame, "GameFontNormalSmall", 25, -280, 112, GOLD)
    frame.weaponsLabel:SetText("WEAPONS")
    frame.weapons = makeLabel(frame, "GameFontHighlight", 140, -278, 365, WHITE)
    frame.notes = makeLabel(frame, "GameFontHighlightSmall", 25, -320, 490, MUTED)
    frame.coverage = makeLabel(frame, "GameFontNormalSmall", 25, -380, 490, MUTED)
    frame.tooltipCheck = CreateFrame("CheckButton", "CoAGearAdvisorTooltipCheck", frame, "UICheckButtonTemplate")
    frame.tooltipCheck:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 22, 18)
    frame.tooltipCheck:SetScript("OnClick", function(self)
        settings().tooltips = self:GetChecked() and true or false
    end)
    local caption = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    caption:SetPoint("LEFT", frame.tooltipCheck, "RIGHT", 4, 0)
    caption:SetText("Show gear guidance on item tooltips")
    frame:SetScript("OnShow", updatePanel)
    if UISpecialFrames then tinsert(UISpecialFrames, "CoAGearAdvisorFrame") end
    frame:Hide()
end

local function togglePanel()
    createPanel()
    if frame:IsShown() then frame:Hide() else updatePanel(); frame:Show() end
end

function Advisor.Open()
    createPanel()
    updatePanel()
    frame:Show()
end

local function itemID(link)
    return type(link) == "string" and tonumber(link:match("item:(%d+)"))
end

local function readItem(link)
    if type(link) ~= "string" then return {known = false} end
    local name, loadedLink, _, itemLevel, requiredLevel, _, subclass, _, equipLoc = GetItemInfo(link)
    if not name or not loadedLink or not equipLoc or equipLoc == "" then return {link = link, known = false} end
    local ok, raw = pcall(GetItemStats, link)
    if not ok or type(raw) ~= "table" then return {link = link, known = false} end
    local id = itemID(link)
    local subclassID = id and GetItemSubClassID and GetItemSubClassID(id)
    local model = {
        name = name, link = link, known = true, equipLoc = equipLoc,
        itemLevel = itemLevel, requiredLevel = requiredLevel, stats = raw,
        armorType = subclassID or subclass, weaponType = subclassID or subclass,
    }
    local dps = raw.ITEM_MOD_DAMAGE_PER_SECOND_SHORT
    if (type(dps) ~= "number" or dps <= 0) and (equipLoc:find("WEAPON", 1, true)
        or equipLoc == "INVTYPE_RANGED" or equipLoc == "INVTYPE_RANGEDRIGHT" or equipLoc == "INVTYPE_THROWN")
        and LibStub and LibStub.GetLibrary then
        -- The optional bundled Wrath library's tooltip parser can supply raw DPS.
        -- Its stat conversion rules are not used for CoA.
        local lib = LibStub:GetLibrary("LibStatLogic-1.1", true)
        if lib and lib.GetSum then
            local success, stats = pcall(lib.GetSum, lib, link)
            if success and type(stats) == "table" then dps = stats.DPS end
        end
    end
    if type(dps) == "number" and dps > 0 then model.weaponDPS = dps end
    return model
end

local function readEquipped(slot)
    local link = GetInventoryItemLink("player", slot)
    if link then return readItem(link) end
    local id = GetInventoryItemID and GetInventoryItemID("player", slot)
    if (type(id) == "number" and id > 0)
        or (GetInventoryItemTexture and GetInventoryItemTexture("player", slot)) then
        return {known = false}
    end
    return nil
end

local function addLine(tooltip, text, color, wrap)
    color = color or WHITE
    tooltip:AddLine(text, color[1], color[2], color[3], wrap and true or false)
end

local function signed(value)
    local sign = value > 0 and "+" or "-"
    local abs = math.abs(value)
    if abs == math.floor(abs) then return sign .. tostring(math.floor(abs)) end
    return sign .. string.format("%.2f", abs):gsub("0+$", ""):gsub("%.$", "")
end

local function canDualWield(profile)
    if profile.weaponStyle == "dual_wield" then return true end
    if profile.weaponStyle == "two_hand" or profile.weaponStyle == "one_hand_shield" then return false end
    if type(IsDualWielding) == "function" and IsDualWielding() then return true end
    return false
end

local function weaponNote(profile, item)
    local style = profile.weaponStyle
    local loc = item.equipLoc
    if style == "dual_wield" and loc == "INVTYPE_2HWEAPON" and not profile.talentTwoHandDualWield then
        return "Preferred setup: two one-handed weapons."
    elseif style == "two_hand" and (loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONMAINHAND" or
        loc == "INVTYPE_WEAPONOFFHAND" or loc == "INVTYPE_SHIELD" or loc == "INVTYPE_HOLDABLE") then
        return "Preferred setup: a two-handed weapon."
    elseif style == "one_hand_shield" and loc == "INVTYPE_2HWEAPON" then
        return "Preferred setup: one-handed weapon and shield."
    end
end

local function comparisonTitle(option, equipped, extra)
    local label = slots[option.slot] or "Equipped item"
    if option.remove and #option.remove > 0 and extra then
        label = label .. " + " .. (slots[option.remove[1]] or "other slot")
    end
    if not equipped then
        label = label .. " (empty)"
    elseif equipped.known == false then
        label = label .. " (loading)"
    elseif equipped.name then
        label = label .. " - " .. equipped.name
    end
    return label
end

local function showDeltaLines(tooltip, result, count)
    local lines = result.orderedDeltas or {}
    local relevant = 0
    for index, delta in ipairs(lines) do
        if index > count then break end
        local label = statLabel(delta.key)
        if delta.tier then label = label .. " *" end
        addLine(tooltip, signed(delta.value) .. " " .. label, delta.value > 0 and GREEN or RED)
        if delta.tier then relevant = relevant + 1 end
    end
    if #lines > count then addLine(tooltip, "+" .. (#lines - count) .. " additional stat changes", MUTED) end
    if #lines == 0 and result.summary ~= "unknown" then
        addLine(tooltip, "No listed stat changes", MUTED)
    elseif relevant > 0 then
        addLine(tooltip, "* Priority stat for this spec", MUTED)
    end
    if result.weaponDPSDelta and result.weaponDPSDelta ~= 0 then
        addLine(tooltip, signed(result.weaponDPSDelta) .. " weapon DPS",
            result.weaponDPSDelta > 0 and GREEN or RED)
    end
end

-- Reviewed source coefficients for the retained December 20 Runemaster spells.
-- Only the direct AP/SP terms are evaluated; talent modifiers and stat conversions
-- are deliberately outside this illustrative base-coefficient calculation.
local runemasterExamples = {
    [61] = {name = "Fist of the Ancients", attack = 0.55, spell = 0.20},
    [62] = {name = "Frigid Blast", attack = 0, spell = 0.65},
    [63] = {name = "Runeblade", attack = 0.30, spell = 0.30},
}

local function showAbilityExample(tooltip, ctx, result)
    if ctx.classID ~= 32 or not result.known then return end
    local example = runemasterExamples[ctx.specID]
    if not example then return end
    local ap = result.deltas.AP or 0
    local sp = result.deltas.SP or 0
    local delta = ap * example.attack + sp * example.spell
    if math.abs(delta) < 0.01 then return end
    addLine(tooltip, example.name .. " base coefficient example: " .. signed(delta)
        .. " damage from direct AP/SP only", MUTED, true)
end

local function showPowerDelta(tooltip, key, label, item, equipped, extra)
    local current = equipped and equipped.stats and equipped.stats[key] or (not equipped and 0)
    local additional = extra and extra.stats and extra.stats[key] or (not extra and 0)
    local new = item.stats[key]
    if type(current) == "number" and type(additional) == "number" and type(new) == "number" then
        local difference = new - current - additional
        if difference ~= 0 then
            addLine(tooltip, signed(difference) .. " " .. label .. " (item value)", difference > 0 and GREEN or RED)
        end
    end
end

local function appendGuidance(tooltip, item)
    local ctx = getContext()
    if not ctx.class then return end
    if not item.known then return end
    if item.equipLoc == "INVTYPE_BAG" or item.equipLoc == "INVTYPE_AMMO" or
        item.equipLoc == "INVTYPE_BODY" or item.equipLoc == "INVTYPE_TABARD" then return end
    local profile = ctx.profile
    if not profile then
        addLine(tooltip, " ")
        addLine(tooltip, "CoA Gear Advisor", GOLD)
        addLine(tooltip, "Choose a specialization or preview one with /coagear.", MUTED, true)
        return
    end
    local main = readEquipped(16)
    local options = Scoring.GetComparisonSlots(item.equipLoc, main and main.equipLoc, canDualWield(profile))
    if not options or #options == 0 then return end
    addLine(tooltip, " ")
    addLine(tooltip, "CoA Gear Advisor - " .. profile.name .. (ctx.planned and " (planning)" or ""), GOLD, true)
    addLine(tooltip, "Primary: " .. statList(profile.primary), WHITE, true)
    if type(item.requiredLevel) == "number" and item.requiredLevel > UnitLevel("player") then
        addLine(tooltip, "Requires level " .. item.requiredLevel, RED)
    end
    local note = weaponNote(profile, item)
    if note then addLine(tooltip, note, GOLD, true) end
    if item.equipLoc == "INVTYPE_SHIELD" and ctx.class.shield == false then
        addLine(tooltip, "Shield use may require a specialization talent.", GOLD, true)
    end

    -- These specializations can gain two-handed dual wield through talents.
    -- An ordinary main/off-hand calculation can miscount displaced items.
    local weaponCandidate = item.equipLoc:find("WEAPON", 1, true)
        or item.equipLoc == "INVTYPE_SHIELD" or item.equipLoc == "INVTYPE_HOLDABLE"
    if profile.talentTwoHandDualWield and weaponCandidate
        and (item.equipLoc == "INVTYPE_2HWEAPON" or (main and main.equipLoc == "INVTYPE_2HWEAPON")) then
        local raw = Scoring.Compare(profile, item, nil)
        addLine(tooltip, raw.fitText, WHITE, true)
        addLine(tooltip, "Talent-dependent weapon pairing. Item's listed stats:", GOLD, true)
        for index, delta in ipairs(raw.orderedDeltas) do
            if index > 7 then break end
            addLine(tooltip, signed(delta.value) .. " " .. statLabel(delta.key), WHITE)
        end
        if item.weaponDPS then addLine(tooltip, string.format("%.2f weapon DPS", item.weaponDPS), WHITE) end
        addLine(tooltip, "Use the native equip requirements to check the permitted setup.", MUTED, true)
        return
    end

    local shownFit = false
    for _, option in ipairs(options) do
        if option.blocked then
            addLine(tooltip, option.requires or "Requires a different weapon setup.", MUTED, true)
        elseif option.slot == 17 and main and main.known == false then
            addLine(tooltip, "Off hand: waiting for main-hand item data.", MUTED, true)
        else
            local equipped = readEquipped(option.slot)
            local extra = option.remove and option.remove[1] and readEquipped(option.remove[1])
            local result = Scoring.Compare(profile, item, equipped, extra)
            if not shownFit then
                if result.fitText then addLine(tooltip, result.fitText, WHITE, true) end
                if result.armorNote then addLine(tooltip, result.armorNote, GOLD, true) end
                if result.weaponNote and not note then addLine(tooltip, result.weaponNote, GOLD, true) end
                shownFit = true
            end
            addLine(tooltip, comparisonTitle(option, equipped, extra), WHITE, true)
            addLine(tooltip, result.summaryText or "Comparison unavailable", summaryColors[result.summary] or MUTED, true)
            showDeltaLines(tooltip, result, #options > 1 and 4 or 7)
            if result.known then
                showPowerDelta(tooltip, "PVE_POWER", "PvE power", item, equipped, extra)
                showPowerDelta(tooltip, "PVP_POWER", "PvP power", item, equipped, extra)
                showAbilityExample(tooltip, ctx, result)
            end
        end
    end
    addLine(tooltip, "Listed stats and weapon DPS; actual damage/healing varies with abilities and effects.", MUTED, true)
end

local tooltipState = setmetatable({}, {__mode = "k"})
local function itemTooltip(tooltip)
    if settings().tooltips == false or tooltipState[tooltip] == true then return end
    local _, link = tooltip:GetItem()
    if not link then return end
    local previous = tooltipState[tooltip]
    if type(previous) == "table" and previous.link == link and tooltip:NumLines() >= previous.lines then return end
    local item = readItem(link)
    if not item.known then return end
    tooltipState[tooltip] = true
    local count = tooltip:NumLines()
    appendGuidance(tooltip, item)
    tooltipState[tooltip] = {link = link, lines = tooltip:NumLines()}
    if tooltip:NumLines() > count then tooltip:Show() end
end

local hooked = {}
local function hookTooltip(tooltip)
    if not tooltip or hooked[tooltip] or not tooltip.HookScript then return end
    tooltip:HookScript("OnTooltipSetItem", itemTooltip)
    tooltip:HookScript("OnTooltipCleared", function(self) tooltipState[self] = nil end)
    hooked[tooltip] = true
end

local LAUNCHER_X, LAUNCHER_Y = 390, -205

local function restoreLauncherPosition(button)
    local db = settings()
    local x, y = tonumber(db.launcherX), tonumber(db.launcherY)
    if not x or x ~= x or math.abs(x) == math.huge then x = LAUNCHER_X end
    if not y or y ~= y or math.abs(y) == math.huge then y = LAUNCHER_Y end
    button:ClearAllPoints()
    button:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

local function saveLauncherPosition(button)
    local x, y = button:GetCenter()
    local centerX, centerY = UIParent:GetCenter()
    if x and y and centerX and centerY then
        local db = settings()
        db.launcherX, db.launcherY = x - centerX, y - centerY
    end
end

local function setupLauncher()
    if CoAGearAdvisorLauncher then return end
    local button = CreateFrame("Button", "CoAGearAdvisorLauncher", UIParent, "UIPanelButtonTemplate")
    button:SetSize(102, 24)
    button:SetText("Gear Advisor")
    button:SetFrameStrata("MEDIUM")
    button:SetMovable(true)
    button:SetClampedToScreen(true)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnMouseDown", function(self)
        self.wasDragged = false
    end)
    button:SetScript("OnDragStart", function(self)
        self.wasDragged = true
        self:StartMoving()
    end)
    button:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        saveLauncherPosition(self)
    end)
    button:SetScript("OnClick", function(self, mouseButton)
        -- Some clients issue a click on drag release. A fresh mouse-down
        -- clears the flag so the next intentional click always works.
        if self.wasDragged then
            self.wasDragged = false
            return
        end
        if mouseButton == "RightButton" then
            local db = settings()
            db.launcherX, db.launcherY = nil, nil
            restoreLauncherPosition(self)
        else
            togglePanel()
        end
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("CoA Gear Advisor")
        GameTooltip:AddLine("Click to open. Drag to move. Right-click to reset position.", 0.9, 0.9, 0.9, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function(self)
        if not GameTooltip.IsOwned or GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end)
    restoreLauncherPosition(button)
    button:Show()
end

local events = CreateFrame("Frame")
for _, event in ipairs({
    "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_TALENT_UPDATE",
    "ACTIVE_TALENT_GROUP_CHANGED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP",
    "PLAYER_EQUIPMENT_CHANGED", "ASCENSION_CA_SPECIALIZATION_ACTIVE_ID_CHANGED",
    "ADDON_LOADED",
}) do
    -- The CoA event is optional on older client variants.
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" or event == "ADDON_LOADED" then
        hookTooltip(GameTooltip)
        hookTooltip(ItemRefTooltip)
    end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        setupLauncher()
    end
    if frame and frame:IsShown() then updatePanel() end
end)

SLASH_COAGEARADVISOR1 = "/coagear"
SLASH_COAGEARADVISOR2 = "/gearadvisor"
SlashCmdList.COAGEARADVISOR = function(message)
    local command = tostring(message or ""):lower():match("^%s*(.-)%s*$")
    if command == "auto" then
        settings().plannedSpecID = nil
        Advisor.Open()
    elseif command == "tooltips" then
        settings().tooltips = settings().tooltips == false
        if DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("CoA Gear Advisor tooltips " .. (settings().tooltips and "enabled." or "disabled."))
        end
        updatePanel()
    else
        togglePanel()
    end
end
