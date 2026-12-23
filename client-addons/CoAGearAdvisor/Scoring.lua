-- CoAGearAdvisor item comparison. Lua 5.1, no UI or client API dependencies.
CoAGearAdvisor = CoAGearAdvisor or {}
local Advisor = CoAGearAdvisor
local Scoring = {}
Advisor.Scoring = Scoring

local statOrder = {
    "STR", "AGI", "STA", "INT", "SPI", "AP", "RAP", "SP", "HEAL",
    "SPELL_DAMAGE", "HIT", "SPELL_HIT", "CRIT", "SPELL_CRIT", "HASTE",
    "SPELL_HASTE", "EXPERTISE", "ARP", "ARMOR", "DEF", "DODGE", "PARRY",
    "BLOCK_RATING", "BLOCK_VALUE", "MP5", "RESILIENCE", "SPELL_PEN", "WEAPON_DPS", "RANGED_DPS",
}

Scoring.StatLabels = {
    STR = "Strength", AGI = "Agility", STA = "Stamina", INT = "Intellect",
    SPI = "Spirit", AP = "Attack power", RAP = "Ranged attack power",
    SP = "Spell power", HEAL = "Healing power", SPELL_DAMAGE = "Spell damage",
    HIT = "Hit rating", SPELL_HIT = "Spell hit rating", CRIT = "Critical strike rating",
    SPELL_CRIT = "Spell critical strike rating", HASTE = "Haste rating",
    SPELL_HASTE = "Spell haste rating", EXPERTISE = "Expertise rating",
    ARP = "Armor penetration rating", ARMOR = "Armor", DEF = "Defense rating",
    DODGE = "Dodge rating", PARRY = "Parry rating", BLOCK_RATING = "Block rating",
    BLOCK_VALUE = "Block value", MP5 = "Mana per 5 seconds", RESILIENCE = "Resilience rating",
    SPELL_PEN = "Spell penetration", WEAPON_DPS = "Weapon DPS", RANGED_DPS = "Ranged weapon DPS",
}

-- Keys returned by legacy GetItemStats, after removing ITEM_MOD_ and _SHORT.
-- Spell-only legacy modifiers remain distinct from combined spell power/ratings.
local aliases = {
    STRENGTH = "STR", AGILITY = "AGI", STAMINA = "STA", INTELLECT = "INT",
    SPIRIT = "SPI", ATTACK_POWER = "AP", RANGED_ATTACK_POWER = "RAP",
    SPELL_POWER = "SP", SPELL_HEALING_DONE = "HEAL", HEALING_DONE = "HEAL",
    HEALING_POWER = "HEAL", SPELL_DAMAGE_DONE = "SPELL_DAMAGE",
    HIT_RATING = "HIT", HIT_MELEE_RATING = "HIT", HIT_RANGED_RATING = "HIT",
    HIT_SPELL_RATING = "SPELL_HIT", SPELL_HIT_RATING = "SPELL_HIT",
    CRIT_RATING = "CRIT", CRIT_MELEE_RATING = "CRIT", CRIT_RANGED_RATING = "CRIT",
    CRIT_SPELL_RATING = "SPELL_CRIT", SPELL_CRIT_RATING = "SPELL_CRIT",
    HASTE_RATING = "HASTE", HASTE_MELEE_RATING = "HASTE", HASTE_RANGED_RATING = "HASTE",
    HASTE_SPELL_RATING = "SPELL_HASTE", SPELL_HASTE_RATING = "SPELL_HASTE",
    EXPERTISE_RATING = "EXPERTISE", ARMOR_PENETRATION_RATING = "ARP",
    DEFENSE_SKILL_RATING = "DEF", DEFENSE_RATING = "DEF", DODGE_RATING = "DODGE",
    PARRY_RATING = "PARRY", SHIELD_BLOCK_RATING = "BLOCK_RATING",
    SHIELD_BLOCK_VALUE = "BLOCK_VALUE", MANA_REGENERATION = "MP5",
    MANA_REGEN = "MP5", RESILIENCE_RATING = "RESILIENCE",
    SPELL_PENETRATION = "SPELL_PEN", DAMAGE_PER_SECOND = "WEAPON_DPS", DPS = "WEAPON_DPS",
}

local function isNumber(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

-- Ignore sockets, Ascension's separate item power and unsupported item mods.
-- If native and canonical aliases both appear, use the canonical value;
-- aliases are alternate representations, not additional stat contributions.
function Scoring.NormalizeStats(raw)
    local stats = {}
    if type(raw) ~= "table" then
        return stats
    end
    for key, value in pairs(raw) do
        if type(key) == "string" and isNumber(value) then
            local name = key:gsub("^ITEM_MOD_", ""):gsub("_SHORT$", "")
            local canonical = Scoring.StatLabels[name] and name or aliases[name]
            if name == "RESISTANCE0_NAME" then
                canonical = "ARMOR"
            end
            if canonical and not isNumber(raw[canonical]) then
                if stats[canonical] == nil or math.abs(value) > math.abs(stats[canonical]) then
                    stats[canonical] = value
                end
            end
        end
    end
    for _, key in ipairs(statOrder) do
        if isNumber(raw[key]) then
            stats[key] = raw[key]
        end
    end
    return stats
end

local slots = {
    INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_BODY = 4,
    INVTYPE_CHEST = 5, INVTYPE_ROBE = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_CLOAK = 15,
    INVTYPE_RANGED = 18, INVTYPE_RANGEDRIGHT = 18, INVTYPE_THROWN = 18,
    INVTYPE_RELIC = 18, INVTYPE_TABARD = 19,
}

Scoring.SlotLabels = {
    [1] = "Head", [2] = "Neck", [3] = "Shoulder", [4] = "Shirt",
    [5] = "Chest", [6] = "Waist", [7] = "Legs", [8] = "Feet", [9] = "Wrist",
    [10] = "Hands", [11] = "Ring 1", [12] = "Ring 2", [13] = "Trinket 1",
    [14] = "Trinket 2", [15] = "Back", [16] = "Main hand",
    [17] = "Off hand", [18] = "Ranged / relic", [19] = "Tabard",
}

local function offHand(mainEquipLoc)
    if mainEquipLoc == true or mainEquipLoc == "INVTYPE_2HWEAPON" then
        return {
            slot = 17, blocked = true,
            requires = "Replace the two-handed main-hand weapon first",
        }
    end
    return {slot = 17}
end

-- One entry per possible replacement. A 2H weapon removes the other hand.
-- Only propose generic one-hand weapons for off hand with confirmed dual wield.
function Scoring.GetComparisonSlots(equipLoc, mainEquipLoc, canDualWield)
    if equipLoc == "INVTYPE_FINGER" then
        return {{slot = 11}, {slot = 12}}
    elseif equipLoc == "INVTYPE_TRINKET" then
        return {{slot = 13}, {slot = 14}}
    elseif equipLoc == "INVTYPE_2HWEAPON" then
        return {{slot = 16, remove = {17}}}
    elseif equipLoc == "INVTYPE_WEAPONMAINHAND" then
        return {{slot = 16}}
    elseif equipLoc == "INVTYPE_WEAPON" then
        local choices = {{slot = 16}}
        if canDualWield then
            choices[2] = offHand(mainEquipLoc)
        end
        return choices
    elseif equipLoc == "INVTYPE_WEAPONOFFHAND" or equipLoc == "INVTYPE_HOLDABLE"
            or equipLoc == "INVTYPE_SHIELD" then
        return {offHand(mainEquipLoc)}
    end
    local slot = slots[equipLoc]
    return slot and {{slot = slot}} or {}
end

local function addRanks(ranks, group, tier)
    if type(group) == "string" then
        group = {group}
    end
    if type(group) == "table" then
        for _, key in ipairs(group) do
            if Scoring.StatLabels[key] and ranks[key] == nil then
                ranks[key] = tier
            end
        end
    end
end

function Scoring.PriorityRanks(profile)
    local ranks = {}
    if not profile then
        return ranks
    end
    addRanks(ranks, profile.primary, 1)
    for tier, group in ipairs(profile.priority or {}) do
        addRanks(ranks, group, tier + 1)
    end
    -- Ordinary Wrath hit, crit and haste support both weapon and spell use.
    -- A spell-only item must not inherit a physical spec's combined rating.
    local spellRole = profile.role == "caster" or profile.role == "healer"
        or profile.role == "hybrid"
    local combined = {
        HIT = "SPELL_HIT", CRIT = "SPELL_CRIT", HASTE = "SPELL_HASTE",
    }
    for key, spellKey in pairs(combined) do
        ranks[key] = ranks[key] or ranks[spellKey]
        if spellRole then
            ranks[spellKey] = ranks[spellKey] or ranks[key]
        end
    end
    if profile.role == "ranged" then
        ranks.AP = ranks.AP or ranks.RAP
        ranks.RAP = ranks.RAP or ranks.AP
    end
    if profile.role == "healer" then
        ranks.HEAL = ranks.HEAL or ranks.SP
    elseif profile.role == "caster" or profile.role == "hybrid" then
        ranks.SPELL_DAMAGE = ranks.SPELL_DAMAGE or ranks.SP
    end
    return ranks
end

local bodyArmorSlots = {
    INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true,
    INVTYPE_ROBE = true, INVTYPE_WAIST = true, INVTYPE_LEGS = true,
    INVTYPE_FEET = true, INVTYPE_WRIST = true, INVTYPE_HAND = true,
}

local armorNames = {[1] = "Cloth", [2] = "Leather", [3] = "Mail", [4] = "Plate"}
local function canonicalArmor(value)
    if type(value) == "number" then
        value = armorNames[value]
    end
    if type(value) == "string" then
        local lower = value:lower()
        for _, name in ipairs(armorNames) do
            if name:lower() == lower then
                return name
            end
        end
    end
end

local function armorPreference(profile, item)
    if not profile or not bodyArmorSlots[item.equipLoc] then
        return nil
    end
    local itemArmor = canonicalArmor(item.armorType)
    local preferred = canonicalArmor(profile.armor)
    if itemArmor and preferred and itemArmor ~= preferred then
        return preferred .. " preferred; item is " .. itemArmor
    end
end

local knownStatText = {
    aligned = "Stats align with spec priorities",
    mixed = "Some stats align with spec priorities",
    low = "Few listed stats align with spec priorities",
    unknown = "Stat fit unavailable",
}

local summaryText = {
    gain = "Listed priority stats increased",
    loss = "Listed priority stats decreased",
    tradeoff = "Listed priority stats trade-off",
    similar = "Similar listed priority stats",
    unknown = "Comparison unavailable",
}

local function isKnownItem(item)
    if item == nil or item.empty then
        return true
    end
    if item.known == false then
        return false
    end
    return type(item.stats) == "table" or isNumber(item.weaponDPS)
end

local function readItem(item)
    if not item or item.empty then
        return {}, nil
    end
    local stats = Scoring.NormalizeStats(item.stats)
    local weaponDPS = isNumber(item.weaponDPS) and item.weaponDPS or stats.WEAPON_DPS or stats.RANGED_DPS
    stats.WEAPON_DPS = nil
    stats.RANGED_DPS = nil
    return stats, weaponDPS
end

local weaponGroups = {
    INVTYPE_WEAPON = "melee", INVTYPE_WEAPONMAINHAND = "melee",
    INVTYPE_WEAPONOFFHAND = "melee", INVTYPE_2HWEAPON = "melee",
    INVTYPE_RANGED = "ranged", INVTYPE_RANGEDRIGHT = "ranged", INVTYPE_THROWN = "ranged",
}

local rangedSubclasses = {[2] = "bow", [3] = "gun", [16] = "thrown", [18] = "crossbow", [19] = "wand"}
local rangedTypes = {
    bow = "bow", bows = "bow", gun = "gun", guns = "gun", thrown = "thrown",
    crossbow = "crossbow", crossbows = "crossbow", wand = "wand", wands = "wand",
}

local function weaponPreference(profile, item)
    if not profile then
        return nil
    end
    local equipLoc = item.equipLoc
    local group = weaponGroups[equipLoc]
    if group == "ranged" then
        local weaponType = item.weaponType or item.subtype or item.subclass
        if type(weaponType) == "number" then
            weaponType = rangedSubclasses[weaponType]
        elseif type(weaponType) == "string" then
            weaponType = rangedTypes[weaponType:lower()]
        end
        if profile.rangedStyle and weaponType and profile.rangedStyle ~= weaponType then
            return "Preferred ranged weapon: " .. profile.rangedStyle
        end
    elseif group == "melee" or equipLoc == "INVTYPE_SHIELD" or equipLoc == "INVTYPE_HOLDABLE" then
        local style = profile.weaponStyle
        if style == "two_hand" and equipLoc ~= "INVTYPE_2HWEAPON" then
            return "Two-handed weapon style preferred"
        elseif style == "dual_wield" and ((equipLoc == "INVTYPE_2HWEAPON" and not profile.talentTwoHandDualWield)
                or equipLoc == "INVTYPE_SHIELD" or equipLoc == "INVTYPE_HOLDABLE") then
            return "Dual wield style preferred; check learned weapon talents"
        elseif style == "one_hand_shield" and (equipLoc == "INVTYPE_2HWEAPON"
                or equipLoc == "INVTYPE_WEAPONOFFHAND" or equipLoc == "INVTYPE_HOLDABLE") then
            return "One-handed weapon and shield preferred"
        end
    end
end

-- These support survival or mana even when the profile emphasizes another stat.
-- They are retained in deltas but do not make an otherwise suitable item "mixed".
local neutralStats = {STA = true, ARMOR = true}

local function itemFit(profile, item, stats, weaponDPS, ranks)
    if not profile or not item or not isKnownItem(item) or not next(ranks) then
        return "unknown"
    end
    local relevant, unrelated, present = false, false, false
    for key, value in pairs(stats) do
        if value > 0 then
            present = true
            if ranks[key] then
                relevant = true
            elseif not neutralStats[key] then
                unrelated = true
            end
        end
    end
    local group = weaponGroups[item.equipLoc]
    local dpsKey = group == "ranged" and "RANGED_DPS" or group == "melee" and "WEAPON_DPS"
    if isNumber(weaponDPS) and weaponDPS > 0 and dpsKey then
        present = true
        if ranks[dpsKey] then
            relevant = true
        end
    end
    if not present then
        return "unknown"
    elseif relevant then
        return unrelated and "mixed" or "aligned"
    else
        return "low"
    end
end

-- Compare candidate against one equipped slot and, when replacing two hands,
-- the additional displaced item. A nil equipped item is a known empty slot;
-- unavailable metadata must be represented as {known=false}.
-- The result describes visible stats only; no weighted simulated DPS/HPS.
function Scoring.Compare(profile, candidate, equipped, extraEquipped)
    local result = {deltas = {}, orderedDeltas = {}, fit = "unknown", summary = "unknown", known = false}
    local newStats, newDPS = readItem(candidate)
    local ranks = Scoring.PriorityRanks(profile)
    if candidate and not candidate.empty and isKnownItem(candidate) then
        result.fit = itemFit(profile, candidate, newStats, newDPS, ranks)
        result.armorNote = armorPreference(profile, candidate)
        result.weaponNote = weaponPreference(profile, candidate)
        if (result.armorNote or result.weaponNote) and result.fit == "aligned" then
            result.fit = "mixed"
        end
    end
    result.fitText = knownStatText[result.fit]

    if not candidate or candidate.empty or not isKnownItem(candidate)
            or not isKnownItem(equipped) or not isKnownItem(extraEquipped) then
        result.summaryText = summaryText[result.summary]
        return result
    end

    result.known = true
    local oldStats, oldDPS = readItem(equipped)
    local extraStats = readItem(extraEquipped)
    if equipped and not equipped.empty and (not extraEquipped or extraEquipped.empty)
            and isNumber(newDPS) and isNumber(oldDPS) and newDPS > 0 and oldDPS > 0
            and weaponGroups[candidate.equipLoc]
            and weaponGroups[candidate.equipLoc] == weaponGroups[equipped.equipLoc] then
        result.weaponDPSDelta = newDPS - oldDPS
        result.weaponDPSKey = weaponGroups[candidate.equipLoc] == "ranged" and "RANGED_DPS" or "WEAPON_DPS"
    end

    local positive, negative, priorityAvailable = false, false, false
    for _, key in ipairs(statOrder) do
        local value = (newStats[key] or 0) - (oldStats[key] or 0) - (extraStats[key] or 0)
        if ranks[key] and (newStats[key] ~= nil or oldStats[key] ~= nil or extraStats[key] ~= nil) then
            priorityAvailable = true
        end
        if key == result.weaponDPSKey then
            value = result.weaponDPSDelta
            if ranks[key] then
                priorityAvailable = true
            end
        end
        if value ~= 0 then
            if ranks[key] then
                positive = positive or value > 0
                negative = negative or value < 0
            end
            if key ~= "WEAPON_DPS" and key ~= "RANGED_DPS" then
                result.deltas[key] = value
            end
        end
    end
    -- Preserve statOrder within each priority group and list other deltas last.
    for tier = 1, #(profile and profile.priority or {}) + 1 do
        for _, key in ipairs(statOrder) do
            if ranks[key] == tier and result.deltas[key] then
                result.orderedDeltas[#result.orderedDeltas + 1] = {
                    key = key, value = result.deltas[key], tier = tier,
                }
            end
        end
    end
    for _, key in ipairs(statOrder) do
        if not ranks[key] and result.deltas[key] then
            result.orderedDeltas[#result.orderedDeltas + 1] = {
                key = key, value = result.deltas[key],
            }
        end
    end

    if positive and negative then
        result.summary = "tradeoff"
    elseif positive then
        result.summary = "gain"
    elseif negative then
        result.summary = "loss"
    elseif priorityAvailable then
        result.summary = "similar"
    end
    result.summaryText = summaryText[result.summary]
    return result
end
