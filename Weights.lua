-- Stat weights per class and spec. One point of the main stat is about 1.0. Edit freely:
-- /hawk weights shows the numbers a spec uses.
local _, ns = ...

-- keys: STR AGI STA INT SPI ARMOR AP RAP SP (damage/spell power) HEAL CRIT HIT SPCRIT SPHIT
--       MP5 DEF DODGE PARRY BLOCK BLOCKVAL DPS (weapon damage per second) HASTE
local W = {}
ns.Weights = W

local function set(class, spec, role, weights) W[class] = W[class] or {} W[class][#W[class] + 1] = { name = spec, role = role, w = weights } end

-- melee building blocks
local function melee(o)
    local t = { STA = 0.3, ARMOR = 0.02, CRIT = 14, HIT = 12, DPS = 12 }
    for k, v in pairs(o) do t[k] = v end
    return t
end

set("WARRIOR", "Arms", "dps", melee({ STR = 2.0, AGI = 1.0, AP = 1.0, DPS = 14, HIT = 16, CRIT = 16 }))
set("WARRIOR", "Fury", "dps", melee({ STR = 2.0, AGI = 1.2, AP = 1.0, DPS = 12, HIT = 18, CRIT = 18 }))
-- Protection: stamina is the yardstick. At level 60 one point of armor is worth about 0.05 stamina, one percent of
-- dodge or parry about 5 to 7 (a little more for the threat from Revenge), defense a bit under 2.
set("WARRIOR", "Protection", "tank", { STA = 1.5, STR = 0.6, AGI = 0.6, ARMOR = 0.08, DEF = 2.2, DODGE = 10, PARRY = 10, BLOCK = 6, BLOCKVAL = 0.5, AP = 0.3, HIT = 6, CRIT = 5, DPS = 4 })

set("PALADIN", "Retribution", "dps", melee({ STR = 2.0, AGI = 0.8, INT = 0.25, AP = 1.0, DPS = 15, HIT = 16, CRIT = 14, SP = 0.1 }))
set("PALADIN", "Protection", "tank", { STA = 1.5, STR = 0.9, AGI = 0.5, SPI = 0.15, ARMOR = 0.12, DEF = 2.5, DODGE = 12, PARRY = 12, BLOCK = 10, BLOCKVAL = 0.6, SP = 0.5, INT = 0.3, AP = 0.2, HIT = 3, CRIT = 2, DPS = 2 })
set("PALADIN", "Holy", "healer", { INT = 1.0, SPI = 0.2, STA = 0.4, HEAL = 1.0, SP = 0.4, MP5 = 2.5, SPCRIT = 8, ARMOR = 0.02 })

set("HUNTER", "Beast Mastery", "dps", { AGI = 2.0, STA = 0.4, INT = 0.3, STR = 0.2, RAP = 1.0, AP = 0.5, CRIT = 14, HIT = 12, DPS = 14, ARMOR = 0.02 })
set("HUNTER", "Marksmanship", "dps", { AGI = 2.0, STA = 0.4, INT = 0.3, STR = 0.2, RAP = 1.0, AP = 0.5, CRIT = 15, HIT = 14, DPS = 16, ARMOR = 0.02 })
set("HUNTER", "Survival", "dps", { AGI = 2.2, STA = 0.6, INT = 0.3, STR = 0.2, RAP = 1.0, AP = 0.5, CRIT = 14, HIT = 12, DPS = 12, ARMOR = 0.02 })

set("ROGUE", "Assassination", "dps", melee({ AGI = 2.0, STR = 1.0, AP = 1.0, DPS = 14, HIT = 16, CRIT = 14 }))
set("ROGUE", "Combat", "dps", melee({ AGI = 2.0, STR = 1.0, AP = 1.0, DPS = 16, HIT = 18, CRIT = 14 }))
set("ROGUE", "Subtlety", "dps", melee({ AGI = 2.0, STR = 1.0, AP = 1.0, DPS = 12, HIT = 16, CRIT = 14 }))

set("PRIEST", "Discipline", "healer", { INT = 1.0, SPI = 0.8, STA = 0.4, HEAL = 1.0, SP = 0.4, MP5 = 2.5, SPCRIT = 6, WDPS = 2, ARMOR = 0.01 })
set("PRIEST", "Holy", "healer", { INT = 0.9, SPI = 1.0, STA = 0.4, HEAL = 1.0, SP = 0.4, MP5 = 2.5, SPCRIT = 6, WDPS = 2, ARMOR = 0.01 })
set("PRIEST", "Shadow", "dps", { INT = 0.8, SPI = 0.5, STA = 0.5, SP = 1.0, SPHIT = 12, SPCRIT = 10, MP5 = 1.0, WDPS = 2, ARMOR = 0.01 })

set("SHAMAN", "Elemental", "dps", { INT = 0.9, STA = 0.4, SPI = 0.2, SP = 1.0, SPHIT = 12, SPCRIT = 10, MP5 = 1.5, ARMOR = 0.02 })
set("SHAMAN", "Enhancement", "dps", melee({ STR = 1.6, AGI = 1.0, AP = 1.0, INT = 0.2, DPS = 16, HIT = 16, CRIT = 14 }))
set("SHAMAN", "Restoration", "healer", { INT = 1.0, SPI = 0.3, STA = 0.4, HEAL = 1.0, SP = 0.4, MP5 = 2.5, SPCRIT = 6, ARMOR = 0.02 })

set("MAGE", "Arcane", "dps", { INT = 1.0, SPI = 0.3, STA = 0.5, SP = 1.0, SPHIT = 12, SPCRIT = 10, MP5 = 1.0, WDPS = 2.5, ARMOR = 0.01 })
set("MAGE", "Fire", "dps", { INT = 0.85, SPI = 0.2, STA = 0.5, SP = 1.0, SPHIT = 12, SPCRIT = 12, MP5 = 0.6, WDPS = 2.5, ARMOR = 0.01 })
set("MAGE", "Frost", "dps", { INT = 0.85, SPI = 0.3, STA = 0.5, SP = 1.0, SPHIT = 12, SPCRIT = 8, MP5 = 0.8, WDPS = 2.5, ARMOR = 0.01 })

set("WARLOCK", "Affliction", "dps", { STA = 0.7, INT = 0.5, SPI = 0.25, SP = 1.0, SPHIT = 12, SPCRIT = 8, MP5 = 0.15, WDPS = 2.5, ARMOR = 0.01 })
set("WARLOCK", "Demonology", "dps", { STA = 0.7, INT = 0.5, SPI = 0.25, SP = 1.0, SPHIT = 12, SPCRIT = 8, MP5 = 0.15, WDPS = 2.5, ARMOR = 0.01 })
set("WARLOCK", "Destruction", "dps", { STA = 0.6, INT = 0.55, SPI = 0.15, SP = 1.0, SPHIT = 12, SPCRIT = 12, MP5 = 0.15, WDPS = 2.5, ARMOR = 0.01 })

set("DRUID", "Balance", "dps", { INT = 0.9, SPI = 0.4, STA = 0.5, SP = 1.0, SPHIT = 12, SPCRIT = 10, MP5 = 1.2, ARMOR = 0.01 })
set("DRUID", "Feral (cat)", "dps", { AGI = 1.6, STR = 2.0, STA = 0.5, AP = 0.8, CRIT = 14, HIT = 12, DPS = 4, ARMOR = 0.02 })
set("DRUID", "Feral (bear)", "tank", { STA = 1.5, AGI = 1.2, STR = 0.5, ARMOR = 0.1, DEF = 1.0, DODGE = 14, AP = 0.3, HIT = 4, CRIT = 4 })
set("DRUID", "Restoration", "healer", { INT = 0.9, SPI = 1.0, STA = 0.4, HEAL = 1.0, SP = 0.4, MP5 = 2.5, SPCRIT = 6, ARMOR = 0.01 })

-- Expertise (less dodge and parry on your attacks) and Haste, per percent like the other weights. Worked out from each spec's own
-- numbers so every spec has them: melee value expertise a bit under hit, and haste a bit under crit; casters and healers value haste
-- about like crit; tanks care little about either. Set sp.w.EXP / sp.w.HASTE by hand on a spec to override.
for _, specs in pairs(W) do
    for _, sp in ipairs(specs) do
        local w = sp.w
        if w.EXP == nil then
            if sp.role == "tank" then w.EXP = (w.HIT or 4) * 0.8
            elseif w.CRIT and not w.SP then w.EXP = (w.HIT or 12) * 0.7 end
        end
        if w.HASTE == nil then
            if sp.role == "tank" then w.HASTE = 1
            elseif w.SP then w.HASTE = (w.SPCRIT or 8) * (sp.role == "healer" and 0.8 or 1.0)
            else w.HASTE = (w.CRIT or 14) * 0.9 end
        end
    end
end

-- "X% of your mana regeneration continues while casting": worth most to healers, a good bit to casters
for _, specs in pairs(W) do
    for _, sp in ipairs(specs) do
        if sp.w.HEAL then sp.w.CASTREGEN = 1.2 elseif sp.w.SP then sp.w.CASTREGEN = 0.7 end
    end
end

-- Armor and weapon types each class can use (best armor type first; used to flag unusable gear)
ns.Armor = {
    WARRIOR = { Plate = true, Mail = true, Leather = true, Cloth = true, Shield = true },
    PALADIN = { Plate = true, Mail = true, Leather = true, Cloth = true, Shield = true, Libram = true },
    HUNTER  = { Mail = true, Leather = true, Cloth = true },
    ROGUE   = { Leather = true, Cloth = true },
    PRIEST  = { Cloth = true },
    SHAMAN  = { Mail = true, Leather = true, Cloth = true, Shield = true, Totem = true },
    MAGE    = { Cloth = true },
    WARLOCK = { Cloth = true },
    DRUID   = { Leather = true, Cloth = true, Idol = true },
}


-- Single-school spell damage ("+10 Frost damage") is only worth what your spec casts from that school.
-- Each number is how much of a point of spell power one point of that school is worth for the spec.
local SCHOOLS = {
    WARLOCK = { Affliction = { SHADOW = 1, FIRE = 0.3 }, Demonology = { SHADOW = 0.8, FIRE = 0.6 }, Destruction = { FIRE = 1, SHADOW = 0.5 } },
    MAGE = { Arcane = { ARCANE = 1, FIRE = 0.2, FROST = 0.2 }, Fire = { FIRE = 1, FROST = 0.3, ARCANE = 0.1 }, Frost = { FROST = 1, FIRE = 0.3, ARCANE = 0.1 } },
    PRIEST = { Shadow = { SHADOW = 1, HOLY = 0.3 }, Discipline = { HOLY = 0.3 }, Holy = { HOLY = 0.3 } },
    SHAMAN = { Elemental = { NATURE = 1, FIRE = 0.7, FROST = 0.6 }, Restoration = { NATURE = 0.3 } },
    DRUID = { Balance = { NATURE = 1, ARCANE = 1 }, Restoration = { NATURE = 0.3 } },
    PALADIN = { Holy = { HOLY = 0.3 }, Retribution = { HOLY = 0.3 }, Protection = { HOLY = 0.3 } },
}
for class, specs in pairs(SCHOOLS) do
    for _, sp in ipairs(W[class] or {}) do
        local sch = specs[sp.name]
        if sch and sp.w.SP then
            for school, mult in pairs(sch) do sp.w["SP_" .. school] = sp.w.SP * mult end
        end
    end
end
