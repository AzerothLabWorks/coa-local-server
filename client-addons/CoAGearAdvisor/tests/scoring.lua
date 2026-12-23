-- Pure scoring/slot tests, run with Lua 5.1 from the addon root.
local source = arg[1] or "Scoring.lua"
dofile(source)
local S = assert(CoAGearAdvisor.Scoring)
local count = 0

local function eq(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
    count = count + 1
end

local caster = {
    role = "caster", armor = "Cloth", weaponStyle = "caster",
    primary = {"INT"}, priority = {{"INT", "SP"}, {"SPELL_HIT"}, {"CRIT", "HASTE"}},
}
local arms = {
    role = "melee", armor = "Plate", weaponStyle = "two_hand",
    primary = {"STR"}, priority = {{"WEAPON_DPS", "STR", "AP"}, {"HIT", "EXPERTISE"}, {"CRIT"}},
}
local ranger = {
    role = "ranged", armor = "Mail", weaponStyle = "ranged", rangedStyle = "bow",
    primary = {"AGI"}, priority = {{"RANGED_DPS", "RAP"}, {"HIT"}},
}

local function item(equipLoc, stats, armorType, weaponDPS, weaponType)
    return {
        known = true, equipLoc = equipLoc, stats = stats,
        armorType = armorType, weaponDPS = weaponDPS, weaponType = weaponType,
    }
end

local stats = S.NormalizeStats({
    ITEM_MOD_STRENGTH_SHORT = 10, AGI = 7, ITEM_MOD_AGILITY_SHORT = 8,
    ITEM_MOD_HIT_RATING_SHORT = 9, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 15,
    ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 6, ITEM_MOD_SPELL_POWER_SHORT = 20,
    ITEM_MOD_SPELL_PENETRATION_SHORT = 12, RESISTANCE0_NAME = 40,
    ITEM_MOD_MANA_REGENERATION_SHORT = 3, PVE_POWER = 50, PVP_POWER = 20,
    EMPTY_SOCKET_RED = 1, ITEM_MOD_CRIT_RATING_SHORT = 3/0,
})
eq(stats.STR, 10, "Strength normalization")
eq(stats.AGI, 7, "Canonical alias precedence")
eq(stats.HIT, 9, "Generic hit normalization")
eq(stats.HEAL, 15, "Legacy healing")
eq(stats.SPELL_DAMAGE, 6, "Legacy spell damage")
eq(stats.SP, 20, "Combined spell power")
eq(stats.SPELL_PEN, 12, "Spell penetration")
eq(stats.ARMOR, 40, "Legacy armor")
eq(stats.MP5, 3, "Mana regeneration")
eq(stats.PVE_POWER, nil, "Unsupported item power")
eq(stats.EMPTY_SOCKET_RED, nil, "Socket is not an actual stat")
eq(stats.CRIT, nil, "Infinite value ignored")
eq(next(S.NormalizeStats(nil)), nil, "No native table")
eq(S.NormalizeStats({STR = false, ITEM_MOD_STRENGTH_SHORT = 9}).STR, 9, "Invalid canonical alias ignored")

local choices = S.GetComparisonSlots("INVTYPE_FINGER")
eq(#choices, 2, "Two ring choices")
eq(choices[1].slot, 11, "First ring")
eq(choices[2].slot, 12, "Second ring")
choices = S.GetComparisonSlots("INVTYPE_TRINKET")
eq(choices[1].slot, 13, "First trinket")
eq(choices[2].slot, 14, "Second trinket")
eq(S.GetComparisonSlots("INVTYPE_ROBE")[1].slot, 5, "Robe occupies chest")
eq(S.GetComparisonSlots("INVTYPE_RANGEDRIGHT")[1].slot, 18, "Ranged right slot")
eq(S.GetComparisonSlots("INVTYPE_RELIC")[1].slot, 18, "Relic slot")
eq(#S.GetComparisonSlots("INVTYPE_NON_EQUIP"), 0, "Non-equipment unsupported")
eq(#S.GetComparisonSlots(nil), 0, "Unknown equip location")
choices = S.GetComparisonSlots("INVTYPE_WEAPON", nil, false)
eq(#choices, 1, "One-hand main hand without confirmed dual wield")
eq(choices[1].slot, 16, "Main hand")
choices = S.GetComparisonSlots("INVTYPE_WEAPON", "INVTYPE_WEAPONMAINHAND", true)
eq(#choices, 2, "Dual wield supplies alternative")
eq(choices[2].slot, 17, "Dual wield off hand")
choices = S.GetComparisonSlots("INVTYPE_WEAPON", "INVTYPE_2HWEAPON", true)
eq(choices[2].blocked, true, "Off hand blocked behind 2H")
eq(S.GetComparisonSlots("INVTYPE_SHIELD", "INVTYPE_2HWEAPON")[1].blocked, true, "Shield blocked behind 2H")
eq(S.GetComparisonSlots("INVTYPE_HOLDABLE", "INVTYPE_WEAPON")[1].blocked, nil, "Frill with 1H legal comparison")
choices = S.GetComparisonSlots("INVTYPE_2HWEAPON")
eq(choices[1].slot, 16, "2H main slot")
eq(choices[1].remove[1], 17, "2H displaces off hand")

local newer = item("INVTYPE_HEAD", {INT = 12, SP = 20, HIT = 4, STA = 8}, "Cloth")
local old = item("INVTYPE_HEAD", {INT = 8, SP = 15, HIT = 7, STA = 9}, 1)
local result = S.Compare(caster, newer, old)
eq(result.known, true, "Known comparison")
eq(result.fit, "aligned", "Ordinary spell gear aligned")
eq(result.summary, "tradeoff", "A priority loss and gain is trade-off")
eq(result.deltas.INT, 4, "Intellect increase")
eq(result.deltas.HIT, -3, "Physical/spell combined hit loss")
eq(result.deltas.STA, -1, "Nonpriority stamina loss still shown")
eq(result.orderedDeltas[1].key, "INT", "Primary first")
eq(result.orderedDeltas[1].tier, 1, "Primary tier")
eq(result.orderedDeltas[2].key, "SP", "Second priority tier")
eq(result.orderedDeltas[3].key, "HIT", "Third priority tier")
eq(result.orderedDeltas[4].key, "STA", "Unranked stats last")
eq(result.orderedDeltas[4].tier, nil, "Unranked tier")
eq(S.PriorityRanks(caster).HIT, S.PriorityRanks(caster).SPELL_HIT, "Generic hit counts for caster")
eq(S.PriorityRanks(arms).SPELL_HIT, nil, "Spell-only hit not ranked for melee")
eq(S.PriorityRanks(ranger).AP, S.PriorityRanks(ranger).RAP, "Combined AP counts for ranged")

result = S.Compare(caster, item("INVTYPE_HEAD", {INT = 20, AGI = 3}, "Leather"), old)
eq(result.armorNote, "Cloth preferred; item is Leather", "Armor preference warning")
eq(result.fit, "mixed", "Mixed stats plus nonpreferred armor")
eq(S.Compare(caster, item("INVTYPE_CLOAK", {INT = 20}, "Cloth"), nil).armorNote, nil, "Cloak not a body armor preference")
eq(S.Compare(arms, item("INVTYPE_HEAD", {STR = 10}, 4), nil).armorNote, nil, "Numeric plate preferred")
eq(S.Compare(caster, item("INVTYPE_HEAD", {INT = 10}, 2), nil).fit, "mixed", "Armor-only mismatch")
eq(S.Compare(caster, item("INVTYPE_HEAD", {STR = 10}, "Cloth"), nil).fit, "low", "Off-spec strength")

result = S.Compare(arms, item("INVTYPE_CHEST", {STR = 10, AP = 2}, "Plate"), nil)
eq(result.known, true, "Empty slot is known")
eq(result.summary, "gain", "Listed gains from empty slot")
eq(result.deltas.STR, 10, "Empty slot delta")
result = S.Compare(arms, item("INVTYPE_CHEST", {STR = 10}, "Plate"), {known = false})
eq(result.known, false, "Uncached equipped item cannot be treated as empty")
eq(result.fit, "aligned", "Candidate fit still available")
eq(next(result.deltas), nil, "No invented deltas for unknown equipped item")
eq(result.summary, "unknown", "Comparison unknown if equipped unknown")
eq(S.Compare(arms, {known = false}, nil).fit, "unknown", "Unknown candidate fit")
eq(S.Compare(nil, item("INVTYPE_HEAD", {STR = 10}, 4), nil).summary, "unknown", "No priority without spec")
eq(S.Compare(arms, item("INVTYPE_TRINKET", {}), nil).fit, "unknown", "Proc-only gear lacks visible stat fit")
eq(S.Compare(arms, item("INVTYPE_CHEST", {STR = 4}, 4), item("INVTYPE_CHEST", {STR = 8}, 4)).summary, "loss", "Priority loss")
eq(S.Compare(arms, item("INVTYPE_CHEST", {STR = 8, STA = 2}, 4), item("INVTYPE_CHEST", {STR = 8, STA = 3}, 4)).summary, "similar", "Priority values unchanged")
eq(S.Compare(arms, item("INVTYPE_CHEST", {STR = 8}, 4), item("INVTYPE_CHEST", {STR = 8}, 4)).orderedDeltas[1], nil, "No zero delta")

local twoHand = item("INVTYPE_2HWEAPON", {STR = 24}, nil, 38)
local mainHand = item("INVTYPE_WEAPONMAINHAND", {STR = 9}, nil, 26)
local shield = item("INVTYPE_SHIELD", {STA = 10, ARMOR = 100, STR = 4})
result = S.Compare(arms, twoHand, mainHand, shield)
eq(result.deltas.STR, 11, "2H compares against both displaced items")
eq(result.deltas.STA, -10, "Displaced shield stamina")
eq(result.deltas.ARMOR, -100, "Displaced shield armor")
eq(result.weaponDPSDelta, nil, "No direct DPS with extra displaced item")
eq(result.summary, "gain", "Visible priority gains only")
eq(S.Compare(arms, twoHand, mainHand, {known = false}).known, false, "Unknown displaced off hand")
result = S.Compare(arms, twoHand, mainHand)
eq(result.weaponDPSDelta, 12, "Single weapon nominal DPS difference")
eq(result.weaponDPSKey, "WEAPON_DPS", "Melee priority key")
eq(result.deltas.WEAPON_DPS, nil, "DPS reported only once")
result = S.Compare(arms, item("INVTYPE_WEAPONMAINHAND", {}, nil, 15), mainHand)
eq(result.weaponNote, "Two-handed weapon style preferred", "Two-hand style guidance")
eq(result.summary, "loss", "Weapon DPS loss counts if profile explicitly ranks it")
eq(S.Compare(arms, twoHand, item("INVTYPE_RANGED", {}, nil, 50)).weaponDPSDelta, nil, "No melee versus ranged DPS comparison")
eq(S.Compare(caster, item("INVTYPE_WEAPON", {}, nil, 25), item("INVTYPE_WEAPON", {}, nil, 15)).summary, "unknown", "Weapon DPS alone not caster priority")

result = S.Compare(ranger, item("INVTYPE_RANGED", {RAP = 12}, nil, 45, "Bows"),
    item("INVTYPE_RANGED", {RAP = 10}, nil, 42, "Bows"))
eq(result.weaponDPSDelta, 3, "Ranged weapon DPS nominal difference")
eq(result.weaponDPSKey, "RANGED_DPS", "Ranged priority key")
eq(result.summary, "gain", "Ranged DPS and AP gains")
eq(result.weaponNote, nil, "Ranged subtype preferred")
result = S.Compare(ranger, item("INVTYPE_RANGEDRIGHT", {}, nil, 44, 3),
    item("INVTYPE_RANGED", {}, nil, 45, 2))
eq(result.weaponNote, "Preferred ranged weapon: bow", "Ranged type mismatch")
eq(result.summary, "loss", "Ranged DPS-only loss")
result = S.Compare(ranger, item("INVTYPE_WEAPONMAINHAND", {AGI = 2}, nil, 35),
    item("INVTYPE_WEAPONMAINHAND", {AGI = 2}, nil, 25))
eq(result.weaponDPSKey, "WEAPON_DPS", "Melee comparison in ranged profile")
eq(result.summary, "similar", "Melee DPS not ranged DPS priority")

print("CoAGearAdvisor scoring: " .. count .. " assertions passed")
