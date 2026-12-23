-- CoA G1 gear guidance from the December 20, 2026 deployed source and data.
-- Original primary attributes and native specialization IDs come from ChrSpecs.dbc
-- (columns 8-10, consumed by AscensionCoATalentData.cpp and AscensionSpecLoot.cpp).
-- Armor proficiency comes from the deployed Playerbots CoaSpecialization.cpp table
-- (creation proficiencies cross-checked against character skills in that source).
-- Ordinal PvE secondary priorities are adapted from CoaSpecStatWeights.h, whose
-- authors credit Ascension Sidekick. That header explicitly says its numerical
-- magnitudes are educated guesses; this addon intentionally does not copy them.
-- First-tier native attributes and core role output are combined for practical
-- leveling. Remaining tiers follow the authored order, grouping equal ranks.
-- Hit and expertise depend on level, target and cap; these are broad suggestions.
-- Weapon advice follows the same guide and accepted retained conformance ADRs
-- and treats verified weapon requirements separately from valid example sets.
-- A talent or proficiency can change what the player is allowed to equip.
-- Spec names and keys reflect native IDs, not character-advancement loadout slots.

CoAGearAdvisor = CoAGearAdvisor or {}
CoAGearAdvisor.Profiles = {
    [12] = {
        name = "Barbarian", token = "BARBARIAN", armor = "Leather", shield = false,
        primary = { "AGI" },
        defaultSpec = 2, -- Authored bot default; player selection is independent.
        specs = {
            [2] = {
                id = 2, name = "Brutality", token = "BRUTALITY", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "ARP" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon (axe or other usable type)", "Thrown weapon for class Throw abilities" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Brutality describes two-handed attacks. Dual-wield talents may change the build.",
            },
            [3] = {
                id = 3, name = "Ancestry", token = "ANCESTRY", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "HASTE" }, { "ARP" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "any", talentTwoHandDualWield = true, weapons = { "Two-handed weapon or dual wield; shield only with Thane's Guard", "Dual two-handers only with Thane's Grip", "Thrown weapon for class Throw abilities" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Ancestry allows talent-dependent setups; ordinary Barbarians lack shield proficiency.",
            },
            [1] = {
                id = 1, name = "Headhunting", token = "TACTICS", role = "ranged",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "RANGED_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "ARP" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Thrown weapon for Headhunting attacks", "Two-handed melee weapon as main hand" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Headhunting attacks use the ranged thrown slot; a stronger melee weapon cannot replace it.",
            },
        },
    },
    [13] = {
        name = "Witch Doctor", token = "WITCHDOCTOR", armor = "Mail", shield = false,
        primary = { "AGI", "SPI", "INT" },
        defaultSpec = 4, -- Authored bot default; player selection is independent.
        specs = {
            [4] = {
                id = 4, name = "Shadowhunting", token = "SHADOWHUNTING", role = "ranged",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "RANGED_DPS", "AP", "SP" }, { "CRIT" }, { "INT" }, { "HIT" }, { "HASTE" } },
                weaponStyle = "dual_wield", weapons = { "Dual wield if learned", "Thrown weapon for Shadowhunting attacks" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "The ranged attack stat/DPS advice is for the class throwing kit.",
            },
            [6] = {
                id = 6, name = "Brewing", token = "BREWING", role = "healer",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP", "HEAL" }, { "MP5" }, { "CRIT" }, { "HASTE" }, { "INT" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [5] = {
                id = 5, name = "Voodoo", token = "VOODOO", role = "caster",
                primary = { "INT", "SPI" }, nativePrimary = { "INT", "SPI" },
                priority = { { "INT", "SPI", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
        },
    },
    [14] = {
        name = "Felsworn", token = "DEMONHUNTER", armor = "Leather", shield = false,
        primary = { "AGI", "INT", "SPI", "STA" },
        defaultSpec = 8, -- Authored bot default; player selection is independent.
        specs = {
            [8] = {
                id = 8, name = "Slayer", token = "SLAYING", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "dual_wield", weapons = { "Two one-handed melee weapons" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Slayer attacks require one-handed melee weapons.",
            },
            [7] = {
                id = 7, name = "Infernal", token = "FELBLOOD", role = "caster",
                primary = { "INT", "SPI" }, nativePrimary = { "INT", "SPI" },
                priority = { { "INT", "SPI", "SP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "caster", weapons = { "Caster-stat one-handed weapon", "Wand if usable" }, rangedStyle = "wand",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Infernal has no restrictive specialist weapon spell.",
            },
            [9] = {
                id = 9, name = "Tyrant", token = "DEMONOLOGY", role = "tank",
                primary = { "AGI", "STA" }, nativePrimary = { "AGI", "STA" },
                priority = { { "AGI", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" }, { "ARMOR" } },
                weaponStyle = "dual_wield", talentTwoHandDualWield = true, weapons = { "Two two-handed melee weapons with Burning Commander and Dual Wield (staff excluded)" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Burning Commander permits dual two-handers and scales defensive bonuses with attack power.",
            },
        },
    },
    [15] = {
        name = "Witch Hunter", token = "WITCHHUNTER", armor = "Mail", shield = false,
        primary = { "AGI", "INT", "STA" },
        defaultSpec = 10, -- Authored bot default; player selection is independent.
        specs = {
            [10] = {
                id = 10, name = "Boltslinger", token = "BOLTSLINGER", role = "ranged",
                primary = { "AGI", "INT" }, nativePrimary = { "AGI", "INT" },
                priority = { { "AGI", "INT", "RANGED_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "ranged", weapons = { "Crossbow; usable one-handed melee weapons" }, rangedStyle = "crossbow",
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Boltslinger conformance uses a shooting crossbow. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
            [97] = {
                id = 97, name = "Black Knight", token = "WITCHKNIGHT", role = "tank",
                primary = { "AGI", "STA" }, nativePrimary = { "AGI", "STA" },
                priority = { { "AGI", "STA" }, { "DEF" }, { "PARRY", "DODGE" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" }, { "ARMOR" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [11] = {
                id = 11, name = "Houndmaster", token = "DARKNESS", role = "ranged",
                primary = { "AGI", "INT" }, nativePrimary = { "AGI", "INT" },
                priority = { { "AGI", "INT", "RANGED_DPS", "AP", "SP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "ranged", weapons = { "Gun; usable one-handed melee weapons" }, rangedStyle = "gun",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Houndmaster conformance uses a gun.",
            },
            [12] = {
                id = 12, name = "Inquisition", token = "INQUISITION", role = "melee",
                primary = { "AGI", "INT" }, nativePrimary = { "AGI", "INT" },
                priority = { { "AGI", "INT", "WEAPON_DPS", "AP", "SP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "dual_wield", weapons = { "Two one-handed melee weapons" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Inquisition uses a dual-wield melee set. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
        },
    },
    [16] = {
        name = "Stormbringer", token = "STORMBRINGER", armor = "Cloth", shield = false,
        primary = { "INT" },
        defaultSpec = 15, -- Authored bot default; player selection is independent.
        specs = {
            [15] = {
                id = 15, name = "Lightning", token = "LIGHTNING", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [14] = {
                id = 14, name = "Maelstrom", token = "GIFTS", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [13] = {
                id = 13, name = "Wind", token = "WIND", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
        },
    },
    [17] = {
        name = "Knight of Xoroth", token = "FLESHWARDEN", armor = "Plate", shield = true,
        primary = { "STR", "STA", "INT" },
        defaultSpec = 18, -- Authored bot default; player selection is independent.
        specs = {
            [18] = {
                id = 18, name = "War", token = "WAR", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [17] = {
                id = 17, name = "Defiance", token = "DEFIANCE", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "BLOCK_RATING" }, { "ARMOR" }, { "BLOCK_VALUE" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed melee weapon and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Defiance tank kit uses a shield.",
            },
            [16] = {
                id = 16, name = "Hellfire", token = "HELLFIRE", role = "hybrid",
                primary = { "STR", "INT" }, nativePrimary = { "STR", "INT" },
                priority = { { "STR", "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon with Strength / spell-oriented stats" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Native primary attributes are Strength and Intellect; spell-oriented damage still matters.",
            },
        },
    },
    [18] = {
        name = "Guardian", token = "GUARDIAN", armor = "Plate", shield = true,
        primary = { "STR", "STA" },
        defaultSpec = 19, -- Authored bot default; player selection is independent.
        specs = {
            [19] = {
                id = 19, name = "Gladiator", token = "GLADIATOR", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "AGI" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed melee weapon and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Gladiator supports shield attacks; some talents allow alternate weapon setups.",
            },
            [20] = {
                id = 20, name = "Inspiration", token = "INSPIRATION", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "SPI" }, { "CRIT" }, { "HASTE" }, { "STA" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed weapon and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Inspiration is support-oriented; some talents allow alternate weapon setups.",
            },
            [21] = {
                id = 21, name = "Vanguard", token = "PROTECTION", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "EXPERTISE" }, { "BLOCK_RATING" }, { "ARMOR" }, { "BLOCK_VALUE" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed weapon and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Vanguard tank skills use a shield.",
            },
        },
    },
    [19] = {
        name = "Templar", token = "MONK", armor = "Mail", shield = false,
        primary = { "AGI", "STA" },
        defaultSpec = 24, -- Authored bot default; player selection is independent.
        specs = {
            [24] = {
                id = 24, name = "Crusader", token = "RUNES", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP", "SP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [22] = {
                id = 22, name = "Oathkeeper", token = "DISCIPLINE", role = "tank",
                primary = { "AGI", "STA" }, nativePrimary = { "AGI", "STA" },
                priority = { { "AGI", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "SPI" }, { "ARMOR" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [23] = {
                id = 23, name = "Zealot", token = "FIGHTING", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP", "SP" }, { "CRIT" }, { "EXPERTISE" } },
                weaponStyle = "dual_wield", weapons = { "Two one-handed weapons when Dual Wield is available", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native profile verified; mixed guide evidence",
                notes = "The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
        },
    },
    [20] = {
        name = "Bloodmage", token = "SONOFARUGAL", armor = "Leather", shield = false,
        primary = { "SPI", "STA", "AGI" },
        defaultSpec = 26, -- Authored bot default; player selection is independent.
        specs = {
            [26] = {
                id = 26, name = "Sanguine", token = "BLOOD", role = "caster",
                primary = { "SPI", "STA" }, nativePrimary = { "SPI", "STA" },
                priority = { { "SPI", "STA", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "INT" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or suitable one-handed setup", "Wand if useful" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Native loot-fit identifies Spirit and Stamina; guide weights emphasize spell damage.",
            },
            [27] = {
                id = 27, name = "Accursed", token = "FEROCITY", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon, including a usable staff" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Accursed conformance uses a staff as a melee weapon.",
            },
            [99] = {
                id = 99, name = "Eternal", token = "PACKLEADER", role = "tank",
                primary = { "AGI", "STA" }, nativePrimary = { "AGI", "STA" },
                priority = { { "AGI", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "EXPERTISE" }, { "ARMOR" }, { "CRIT" } },
                weaponStyle = "dual_wield", weapons = { "Two usable one-handed melee weapons" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Eternal conformance uses two daggers; other talent-approved setups may work.",
            },
            [25] = {
                id = 25, name = "Fleshweaver", token = "FLESHWEAVER", role = "healer",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP" }, { "STA" }, { "HASTE" }, { "CRIT" }, { "INT" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or suitable one-handed setup" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Fleshweaver combines restorative and supportive magic.",
            },
        },
    },
    [21] = {
        name = "Ranger", token = "RANGER", armor = "Leather", shield = false,
        primary = { "AGI" },
        defaultSpec = 28, -- Authored bot default; player selection is independent.
        specs = {
            [28] = {
                id = 28, name = "Archery", token = "ARCHERY", role = "ranged",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "RANGED_DPS", "AP" }, { "HIT" }, { "CRIT" }, { "ARP" }, { "HASTE" } },
                weaponStyle = "ranged", weapons = { "Bow or other usable shooting weapon" }, rangedStyle = "bow",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Archery relies on the shooting weapon, rather than melee weapon DPS.",
            },
            [30] = {
                id = 30, name = "Brigand", token = "DUELING", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "any", weapons = { "Usable melee weapons, such as daggers or a polearm" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Brigand weapon choices depend on learned attacks and talents.",
            },
            [29] = {
                id = 29, name = "Farstrider", token = "SURVIVAL", role = "ranged",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "RANGED_DPS", "AP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "ranged", weapons = { "Bow or other usable shooting weapon" }, rangedStyle = "bow",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Farstrider is a ranged support-oriented damage spec.",
            },
        },
    },
    [22] = {
        name = "Chronomancer", token = "CHRONOMANCER", armor = "Cloth", shield = false,
        primary = { "SPI" },
        defaultSpec = 32, -- Authored bot default; player selection is independent.
        specs = {
            [32] = {
                id = 32, name = "Infinite", token = "DUALITY", role = "caster",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP" }, { "HIT" }, { "INT" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [33] = {
                id = 33, name = "Artificer", token = "TIME", role = "ranged",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP" }, { "HIT" }, { "SPELL_PEN" }, { "CRIT" }, { "HASTE" }, { "INT" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or suitable one-handed setup", "Wand for Artificer ranged attacks" }, rangedStyle = "wand",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Native Artificer role is ranged; actual damage uses spell power and wand attacks.",
            },
            [31] = {
                id = 31, name = "Time", token = "DISPLACEMENT", role = "healer",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP", "HEAL" }, { "MP5" }, { "HASTE" }, { "INT" }, { "CRIT" } },
                weaponStyle = "caster", weapons = { "Spirit/spell-oriented staff or suitable caster setup" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Time is the restorative specialization.",
            },
        },
    },
    [23] = {
        name = "Necromancer", token = "NECROMANCER", armor = "Cloth", shield = false,
        primary = { "INT" },
        defaultSpec = 35, -- Authored bot default; player selection is independent.
        specs = {
            [35] = {
                id = 35, name = "Animation", token = "ANIMATION", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" } },
                weaponStyle = "any", weapons = { "Any usable weapon appropriate to the build" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [34] = {
                id = 34, name = "Death", token = "DEATH", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [36] = {
                id = 36, name = "Rime", token = "RIME", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
        },
    },
    [24] = {
        name = "Pyromancer", token = "PYROMANCER", armor = "Cloth", shield = false,
        primary = { "INT", "SPI" },
        defaultSpec = 39, -- Authored bot default; player selection is independent.
        specs = {
            [39] = {
                id = 39, name = "Draconic", token = "DRACONIC", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "STA" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [37] = {
                id = 37, name = "Flameweaving", token = "DESTRUCTION", role = "healer",
                primary = { "SPI" }, nativePrimary = { "SPI" },
                priority = { { "SPI", "SP", "HEAL" }, { "MP5" }, { "INT" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [38] = {
                id = 38, name = "Incineration", token = "INCINERATION", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
        },
    },
    [25] = {
        name = "Cultist", token = "CULTIST", armor = "Plate", shield = true,
        primary = { "STR", "INT", "STA" },
        defaultSpec = 42, -- Authored bot default; player selection is independent.
        specs = {
            [42] = {
                id = 42, name = "Godblade", token = "GODBLADE", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [41] = {
                id = 41, name = "Corruption", token = "CORRUPTION", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [96] = {
                id = 96, name = "Dreadnought", token = "BULWARK", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "BLOCK_RATING" }, { "ARMOR" }, { "BLOCK_VALUE" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed weapon and shield", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [40] = {
                id = 40, name = "Heretic", token = "INFLUENCE", role = "healer",
                primary = { "INT", "STR" }, nativePrimary = { "INT", "STR" },
                priority = { { "INT", "STR", "SP", "HEAL" }, { "CRIT" }, { "MP5" }, { "SPI" }, { "STA" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or suitable two-handed weapon" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Heretic combines Intellect and Strength healing/support mechanics. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
        },
    },
    [26] = {
        name = "Starcaller", token = "STARCALLER", armor = "Plate", shield = true,
        primary = { "INT", "STA" },
        defaultSpec = 44, -- Authored bot default; player selection is independent.
        specs = {
            [44] = {
                id = 44, name = "Sentinel", token = "MOONBOW", role = "ranged",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "CRIT" }, { "HASTE" }, { "HIT" }, { "AGI" } },
                weaponStyle = "ranged", weapons = { "Bow for enchanted arrows", "Usable spell-oriented melee weapon" }, rangedStyle = "bow",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Sentinel is a magical ranged weapon spec; the DBC and conformance require a bow-type shooting weapon.",
            },
            [100] = {
                id = 100, name = "Moon Guard", token = "ASTRALWARFARE", role = "tank",
                primary = { "INT", "STA" }, nativePrimary = { "INT", "STA" },
                priority = { { "INT", "STA" }, { "DEF" }, { "PARRY", "DODGE" }, { "EXPERTISE" }, { "BLOCK_RATING" }, { "AGI" }, { "CRIT" }, { "BLOCK_VALUE" }, { "ARMOR" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed weapon and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [43] = {
                id = 43, name = "Moon Priest", token = "TIDES", role = "healer",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP", "HEAL" }, { "MP5" }, { "HASTE" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Spell-oriented melee weapon (polearm is a reference set)", "Keep a usable bow for Huntress Shot" }, rangedStyle = "bow",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Moon Priest uses Huntress Shot and lunar magic; do not confuse wand damage with the bow requirement.",
            },
            [45] = {
                id = 45, name = "Warden", token = "HYDROMANCY", role = "melee",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "WEAPON_DPS", "AP", "SP" }, { "HIT" }, { "EXPERTISE" }, { "AGI" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "caster", weapons = { "Spell-oriented melee weapon, e.g. staff" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Warden uses Intellect magic plus melee weapon attacks. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
        },
    },
    [27] = {
        name = "Sun Cleric", token = "SUNCLERIC", armor = "Plate", shield = true,
        primary = { "INT", "STR", "STA" },
        defaultSpec = 46, -- Authored bot default; player selection is independent.
        specs = {
            [46] = {
                id = 46, name = "Piety", token = "PIETY", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "SPI" } },
                weaponStyle = "one_hand_shield", weapons = { "Caster-stat one-handed mace and shield", "Wand if useful" }, rangedStyle = "wand",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Piety tested and observed with mace and shield.",
            },
            [98] = {
                id = 98, name = "Blessings", token = "BLESSINGS", role = "healer",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP", "HEAL" }, { "HASTE", "MP5" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "one_hand_shield", weapons = { "Healing-stat one-handed mace and shield", "Wand if usable" }, rangedStyle = "wand",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Blessings is a plate-and-shield healer.",
            },
            [48] = {
                id = 48, name = "Seraphim", token = "SERAPHIM", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "HIT" }, { "SP" }, { "AP" }, { "BLOCK_RATING" }, { "CRIT" }, { "HASTE" }, { "BLOCK_VALUE" }, { "ARMOR" } },
                weaponStyle = "one_hand_shield", weapons = { "One-handed mace and shield" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Seraphim uses a mace and shield reference set.",
            },
            [47] = {
                id = 47, name = "Valkyrie", token = "VALKYR", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "dual_wield", talentTwoHandDualWield = true, weapons = { "Two two-handed melee weapons with Valkyr's Grip (staff excluded)" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Valkyr's Grip permits dual wielding two-handed maces, swords or polearms.",
            },
        },
    },
    [28] = {
        name = "Tinker", token = "TINKER", armor = "Mail", shield = true,
        primary = { "AGI", "INT" },
        defaultSpec = 49, -- Authored bot default; player selection is independent.
        specs = {
            [49] = {
                id = 49, name = "Demolition", token = "FIREARMS", role = "ranged",
                primary = { "AGI", "INT" }, nativePrimary = { "AGI", "INT" },
                priority = { { "AGI", "INT", "RANGED_DPS", "AP", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "ranged", weapons = { "Gun for firearms attacks", "Usable one-handed weapon" }, rangedStyle = "gun",
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Tinker conformance uses a gun as shooting weapon. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
            [51] = {
                id = 51, name = "Invention", token = "INVENTION", role = "healer",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP", "HEAL" }, { "MP5" }, { "SPI" }, { "HASTE" }, { "CRIT" } },
                weaponStyle = "ranged", weapons = { "Gun; healing-oriented main hand" }, rangedStyle = "gun",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Invention is a ranged healer; use healing/spell stats.",
            },
            [50] = {
                id = 50, name = "Mechanics", token = "MECHANICS", role = "ranged",
                primary = { "AGI", "INT" }, nativePrimary = { "AGI", "INT" },
                priority = { { "AGI", "INT", "RANGED_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "ranged", weapons = { "Gun; spell/attack-stat main hand" }, rangedStyle = "gun",
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Mechanics conformance uses a gun. The authored guide does not rank every native primary attribute; the native attributes are retained in the first tier.",
            },
        },
    },
    [29] = {
        name = "Venomancer", token = "PROPHET", armor = "Mail", shield = false,
        primary = { "INT", "AGI", "STA" },
        defaultSpec = 54, -- Authored bot default; player selection is independent.
        specs = {
            [54] = {
                id = 54, name = "Rot", token = "VENOM", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "SPI" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [52] = {
                id = 52, name = "Fortitude", token = "FORTITUDE", role = "tank",
                primary = { "AGI", "STA" }, nativePrimary = { "AGI", "STA" },
                priority = { { "AGI", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "CRIT" }, { "HASTE" }, { "AP" }, { "ARMOR" }, { "INT" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon with tank stats" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Fortitude reference set is a two-handed mace; choose survivability stats.",
            },
            [53] = {
                id = 53, name = "Stalking", token = "STALKING", role = "hybrid",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "EXPERTISE" }, { "ARP" } },
                weaponStyle = "any", weapons = { "Dual daggers or suitable caster-stat staff" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Stalking uses a magic/melee kit; conformance covers both daggers and a staff.",
            },
            [101] = {
                id = 101, name = "Vizier", token = "VIZIER", role = "healer",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP", "HEAL" }, { "HASTE" }, { "MP5" }, { "SPI" }, { "CRIT" }, { "STA" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
        },
    },
    [30] = {
        name = "Reaper", token = "REAPER", armor = "Plate", shield = false,
        primary = { "STR", "STA" },
        defaultSpec = 56, -- Authored bot default; player selection is independent.
        specs = {
            [56] = {
                id = 56, name = "Harvest", token = "REAPING", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon (polearm is a reference set)" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Harvest reference setup is a two-handed polearm.",
            },
            [57] = {
                id = 57, name = "Domination", token = "DOMINATION", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARMOR" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon with tank stats (polearm reference set)" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Domination tank uses a polearm reference set.",
            },
            [55] = {
                id = 55, name = "Soul", token = "SOUL", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "AGI" }, { "CRIT" }, { "HASTE" }, { "INT" } },
                weaponStyle = "dual_wield", weapons = { "Two one-handed melee weapons; dagger-compatible talents matter" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "Native loot-fit identifies Strength, whereas the authored stat guide emphasizes Agility; use actual learned passive and attacks as the final guide.",
            },
        },
    },
    [31] = {
        name = "Primalist", token = "WILDWALKER", armor = "Plate", shield = false,
        primary = { "STR", "INT", "STA" },
        defaultSpec = 59, -- Authored bot default; player selection is independent.
        specs = {
            [59] = {
                id = 59, name = "Wildwalker", token = "PRIMAL", role = "melee",
                primary = { "STR" }, nativePrimary = { "STR" },
                priority = { { "STR", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "ARP" }, { "HASTE" } },
                weaponStyle = "two_hand", weapons = { "Two-handed weapon", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [95] = {
                id = 95, name = "Geomancy", token = "GEOMANCY", role = "caster",
                primary = { "INT" }, nativePrimary = { "INT" },
                priority = { { "INT", "SP" }, { "HIT" }, { "HASTE" }, { "CRIT" }, { "STR" }, { "ARP" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or one-handed weapon and suitable off-hand", "Thrown weapon for learned Throw abilities, if equipped and required" }, rangedStyle = "thrown",
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Leveling and build choices can change the value of secondary ratings; prioritize your learned abilities.",
            },
            [58] = {
                id = 58, name = "Grovekeeper", token = "LIFE", role = "hybrid",
                primary = { "STR", "INT" }, nativePrimary = { "STR", "INT" },
                priority = { { "STR", "INT" }, { "HASTE" }, { "CRIT" }, { "SPI", "AP" } },
                weaponStyle = "any", weapons = { "Strength/Intellect stat-bearing melee weapon" },
                confidence = "Native profile verified; mixed guide evidence",
                notes = "The DBC identifies restorative support; the bot guide calls this ranged DPS. Its ranged weapon DPS entry is excluded because it conflicts with the valid melee conformance set.",
            },
            [60] = {
                id = 60, name = "Mountain King", token = "MOUNTAINKING", role = "tank",
                primary = { "STR", "STA" }, nativePrimary = { "STR", "STA" },
                priority = { { "STR", "STA" }, { "DEF" }, { "DODGE", "PARRY" }, { "HIT" }, { "EXPERTISE" }, { "ARP" }, { "CRIT" }, { "HASTE" }, { "ARMOR" } },
                weaponStyle = "dual_wield", weapons = { "Two usable one-handed melee weapons" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Mountain King conformance uses dual one-handed maces.",
            },
        },
    },
    [32] = {
        name = "Runemaster", token = "SPIRITMAGE", armor = "Leather", shield = false,
        primary = { "INT", "SPI", "AGI" },
        defaultSpec = 62, -- Authored bot default; player selection is independent.
        specs = {
            [62] = {
                id = 62, name = "Glyphic", token = "ARCANE", role = "caster",
                primary = { "INT", "SPI" }, nativePrimary = { "INT", "SPI" },
                priority = { { "INT", "SPI", "SP" }, { "HIT" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "caster", weapons = { "Caster-stat staff or suitable one-handed weapon and off-hand", "Thrown weapon if using learned Throw abilities" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Glyphic spells are spell-power based; its specialization spells have no restrictive weapon type. A staff also supports class melee-weapon engraving abilities.",
            },
            [61] = {
                id = 61, name = "Engravement", token = "RUNIC", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" } },
                weaponStyle = "dual_wield", weapons = { "Two one-handed melee weapons: compatible swords, axes, maces, fists or daggers", "Thrown weapon if using learned Throw abilities" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Runic Brand and Fist of the Ancients require an off-hand melee weapon. Dual Weapon Engraving benefits from two equipped weapons. Direct spell power also contributes to some attacks.",
            },
            [63] = {
                id = 63, name = "Riftblade", token = "RIFTBLADE", role = "melee",
                primary = { "AGI" }, nativePrimary = { "AGI" },
                priority = { { "AGI", "WEAPON_DPS", "AP" }, { "HIT" }, { "EXPERTISE" }, { "CRIT" }, { "HASTE" }, { "ARP" } },
                weaponStyle = "two_hand", weapons = { "Two-handed melee weapon: compatible axe, mace, polearm, sword or staff", "Thrown weapon if using learned Throw abilities" },
                confidence = "Native spec attributes; authored PvE guide ordering",
                notes = "Riftblade Fracture, Hoarfrost, Smolder and Hurricane require a two-handed weapon. Runeblade scales with direct attack and spell power.",
            },
        },
    },
}
