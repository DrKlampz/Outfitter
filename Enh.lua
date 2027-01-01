-- Enchants tab: which enchants, armor kits, shield spikes, scopes, stones and oils would improve what you wear,
-- for your class and spec. What each one does is read from the game (spell description or item tooltip) and
-- scored with the same stat weights as everything else, so a warrior tank, a rogue and a priest healer get
-- different answers for the same slot.
local _, ns = ...
local E = {}
ns.EnhSuggest = E

local scan = CreateFrame("GameTooltip", "GearhawkEnhTip", UIParent, "GameTooltipTemplate")

local STATNAME = { strength = "STR", agility = "AGI", stamina = "STA", intellect = "INT", spirit = "SPI" }
local function Add(t, k, v) t[k] = (t[k] or 0) + v end
local function Clean(s) return (tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("%s+", " "):gsub("(%d),(%d%d%d)", "%1%2")) end

-- The game (and the item database) also write the short form: "Stamina +4 and Armor +24", "Healing Spells +24, Damage Spells +8",
-- "Weapon Damage +3", "Haste +1%", "Intellect +10/Stamina +10". Read those first; prose goes on to the rules below.
local SP_NAMES = { ["spell power"] = 1, ["spell damage"] = 1, ["damage spells"] = 1, ["healing and spell damage"] = 1, ["spell damage and healing"] = 1,
    ["damage and healing"] = 1, ["fire damage"] = 1, ["frost damage"] = 1, ["frost spell damage"] = 1, ["arcane damage"] = 1, ["holy damage"] = 1,
    ["nature damage"] = 1, ["shadow damage"] = 1 }
local BOTH_NAMES = { ["spell power"] = 1, ["healing and spell damage"] = 1, ["spell damage and healing"] = 1, ["damage and healing"] = 1 }
local PCT_KEYS = { ["haste"] = "HASTE", ["attack speed"] = "HASTE", ["hit"] = "HIT", ["spell hit"] = "SPHIT", ["crit"] = "CRIT",
    ["critical strike"] = "CRIT", ["critical strike chance"] = "CRIT", ["spell critical strike"] = "SPCRIT", ["spell crit"] = "SPCRIT",
    ["blocking"] = "BLOCK", ["block"] = "BLOCK", ["dodge"] = "DODGE", ["parry"] = "PARRY" }
local PLAIN = { strength = "STR", agility = "AGI", stamina = "STA", intellect = "INT", spirit = "SPI", armor = "ARMOR", defense = "DEF",
    ["attack power"] = "AP", ["ranged attack power"] = "RAP" }
local function ShortForm(text, out)
    local t = text:gsub("Counterweight ", ""):gsub("Scope %((%+%d+ [%a ]+)%)", "%1"):gsub("[Hh]ealing and [Ss]pell [Dd]amage", "Spell Power")
        :gsub("[Ss]pell [Dd]amage and [Hh]ealing", "Spell Power"):gsub("[Dd]amage and [Hh]ealing", "Spell Power")
    local segs = {}
    for seg in (t:gsub("%.$", "") .. "/"):gmatch("(.-)%s*[/,]%s*") do
        for part in (seg .. " and "):gmatch("(.-) and ") do if part ~= "" then segs[#segs + 1] = part end end
    end
    if #segs == 0 then return nil end
    local got, rest = {}, {}
    for _, seg in ipairs(segs) do
        local nm, n, pct = seg:match("^%s*([%a][%a ]-)%s*%+(%d+%.?%d*)(%%?)%s*$")
        if not nm then nm, n, pct = seg:match("^%s*%+(%d+%.?%d*)(%%?)%s+([%a][%a ]-)%s*$") if nm then nm, n, pct = pct, nm, n end end
        local mana = seg:match("^%s*(%d+) mana per 5 sec")
        if mana then got.MP5 = (got.MP5 or 0) + tonumber(mana)
        elseif nm then
            local k, v = nm:lower(), tonumber(n)
            if pct == "%" and PCT_KEYS[k] then got[PCT_KEYS[k]] = (got[PCT_KEYS[k]] or 0) + v
            elseif BOTH_NAMES[k] then got.SP = (got.SP or 0) + v got.HEAL = (got.HEAL or 0) + v
            elseif SP_NAMES[k] then got.SP = (got.SP or 0) + v
            elseif k == "healing spells" or k == "healing" then got.HEAL = (got.HEAL or 0) + v
            elseif k == "weapon damage" or k == "damage" then got.WDMG = (got.WDMG or 0) + v
            elseif k == "hp" or k == "health" then got.STA = (got.STA or 0) + v / 10
            elseif k == "mana regen" or k == "mana per 5 sec" then got.MP5 = (got.MP5 or 0) + v
            elseif k == "block value" then got.BLOCKVAL = (got.BLOCKVAL or 0) + v
            elseif PLAIN[k] then got[PLAIN[k]] = (got[PLAIN[k]] or 0) + v
            elseif k == "all stats" then for _, s in ipairs({ "STR", "AGI", "STA", "INT", "SPI" }) do got[s] = (got[s] or 0) + v end
            else rest[#rest + 1] = "+" .. n .. pct .. " " .. nm end
        else return nil end          -- not the short form: prose, read it the old way
    end
    for k, v in pairs(got) do Add(out, k, v) end
    return table.concat(rest, ". ")
end

-- Turn the words the game uses into stats. Returns the stats table and whether every sentence was understood.
function E.Parse(text)
    local out, all = {}, true
    text = Clean(text)
    local short = ShortForm(text, out)
    if short then text = short end
    if short == "" then return out, true end
    text = text:gsub("^Use: ", ""):gsub("(%d)%.(%d)", "%1\1%2")
    for s in (text .. ". "):gmatch("(.-)%.%s") do
        s = s:gsub("\1", ".")
        if s ~= "" and not (s:match("^Lasts") or s:find("usable on") or s:match("^Requires") or s:match("^Cannot be applied") or s:find("higher than level") or s:find("minutes$")) then
            local t, done = {}, false
            local P = ns.ParseStatLine
            -- the item rules know every "Equip:" wording
            P(t, "Equip: " .. s)
            if next(t) then done = true end
            if not done then
                local sd, hl = s:match("spell damage by up to (%d+) and healing by up to (%d+)")
                if not sd then sd, hl = s:match("damage by up to (%d+) and healing by up to (%d+)") end
                if sd then Add(t, "SP", tonumber(sd)) Add(t, "HEAL", tonumber(hl)) done = true end
                for n, nm in s:gmatch("%+(%d+)%% ([%a ]+)") do
                    local k = nm:lower()
                    local key = (k:find("spell crit") and "SPCRIT") or (k:find("spell hit") and "SPHIT") or (k:find("crit") and "CRIT")
                        or (k:find("dodge") and "DODGE") or (k:find("parry") and "PARRY") or (k:find("block") and "BLOCK") or (k:match("^hit") and "HIT")
                    if key then Add(t, key, tonumber(n)) done = true end
                end
            end
            if not done then
                -- "+9 Stamina" / "to give +9 Stamina" / "+3 Defense"
                for n, nm in s:gmatch("%+(%d+) ([%a ]+)") do
                    nm = nm:gsub(" and $", ""):gsub("%s+$", "")
                    local k = nm:lower()
                    local before = next(t)
                    if k:find("resist") then Add(t, "RES", tonumber(n)) done = true
                    elseif k == "spell damage" or k == "damage" then Add(t, "SP", tonumber(n)) done = true
                    elseif k:find("health") then Add(t, "STA", tonumber(n) / 10) done = true
                    elseif k:find("^mana") and s:find("5 sec") then Add(t, "MP5", tonumber(n)) done = true
                    elseif k == "mana" then Add(t, "INT", tonumber(n) / 15) done = true
                    else
                        local cap = nm:gsub("^%l", string.upper)
                        P(t, "+" .. n .. " " .. cap)
                        if not next(t) then P(t, "+" .. n .. " " .. nm) end
                        if next(t) then done = true end
                    end
                end
            end
            if not done then
                -- "increase attack power by 15" / "increases healing by up to 30"
                local what, n = s:match("[Ii]ncreas%a* (.-) by up to (%d+)")
                if not what then what, n = s:match("[Ii]ncreas%a* (.-) by (%d+)") end
                if what then
                    what = what:lower():gsub("^your ", ""):gsub("^the ", "")
                    n = tonumber(n)
                    if what:find("all stat") then P(t, "+" .. n .. " All Stats") done = true
                    elseif STATNAME[what] then Add(t, STATNAME[what], n) done = true
                    elseif what:find("ranged attack power") then Add(t, "RAP", n) done = true
                    elseif what:find("attack power") then Add(t, "AP", n) done = true
                    elseif what:find("damage and healing") or what:find("spell damage") or what:find("spell power") then Add(t, "SP", n) Add(t, "HEAL", n) done = true
                    elseif what:find("healing") then Add(t, "HEAL", n) done = true
                    elseif what:find("armor") then Add(t, "ARMOR", n) done = true
                    elseif what:find("defense") then Add(t, "DEF", n) done = true
                    elseif what:find("mana") and (what:find("regen") or s:find("per 5") or s:find("every 5")) then Add(t, "MP5", n) done = true
                    elseif what:find("health") then Add(t, "STA", n / 10) done = true
                    elseif what:find("mana") then Add(t, "INT", n / 15) done = true
                    elseif what:find("resist") then Add(t, "RES", n) done = true end
                end
            end
            if not done then
                -- weapon damage added to every hit (sharpening stones, weightstones, scopes)
                local n = s:match("[Aa]dds? (%d+) damage") or s:match("[Ii]ncreas%a* the damage .- by (%d+)") or s:match("[Ii]ncreas%a* damage .- by (%d+)")
                    or s:match("[Pp]ermanently adds (%d+) damage")
                if n then Add(t, "WDMG", tonumber(n)) done = true end
                if not done then
                    local lo, hi = s:match("(%d+) to (%d+) damage")
                    if not lo then lo, hi = s:match("(%d+)%-(%d+) damage") end
                    if lo then Add(t, "WDMG", (tonumber(lo) + tonumber(hi)) / 2) done = true end
                end
                if not done then
                    local a = s:match("[Aa]dds? (%d+) armor") or s:match("[Ii]ncreas%a* armor by (%d+)") or s:match("%+(%d+) [Aa]rmor")
                    if a then Add(t, "ARMOR", tonumber(a)) done = true end
                end
            end
            if not done then
                local n = s:match("[Rr]estores (%d+) mana per 5")
                if n then Add(t, "MP5", tonumber(n)) done = true end
                n = s:match("[Rr]estores (%d+) health per 5")
                if n then Add(t, "HP5", tonumber(n)) done = true end
            end
            if done then for k, v in pairs(t) do Add(out, k, v) end else all = false end
        end
    end
    return out, all
end

-- text of an enchant (spell description) or of an item's Use: line, or nil while the game has not loaded it yet
local function SpellText(id)
    local f = (C_Spell and C_Spell.GetSpellDescription) or GetSpellDescription
    local d = f and f(id)
    if d and d ~= "" then return Clean(d) end
    if C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, id) end
    if Spell and Spell.CreateFromSpellID then pcall(function() Spell:CreateFromSpellID(id):ContinueOnSpellLoad(function() end) end) end
end
local function ItemText(id)
    scan:ClearLines()
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:SetHyperlink("item:" .. id)
    if scan:NumLines() < 2 then
        if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        return nil
    end
    local out = {}
    for i = 2, scan:NumLines() do
        local l = _G["GearhawkEnhTipTextLeft" .. i]
        local t = l and l:GetText()
        if t and (t:match("^Use:") or t:match("^Equip:")) then out[#out + 1] = Clean(t) end
    end
    return table.concat(out, ". ") ~= "" and table.concat(out, ". ") or "-"
end
local textCache, missing = {}, {}
local function EffectText(row)
    local key = row[1] .. row[2]
    if textCache[key] then return textCache[key] end
    -- text the game has not loaded yet: don't ask again for a couple of seconds (each ask costs a tooltip build)
    local now = GetTime and GetTime() or 0
    if missing[key] and now - missing[key] < 2 then return nil end
    local t
    if row[1] == "ench" or row[1] == "oil" or row[1] == "stone" or row[1] == "scope" or row[1] == "kit" or row[1] == "spike" or row[1] == "chain" then
        if row[3] and row[3] > 0 then t = ItemText(row[3]) end
        if not t or t == "-" then
            local s = SpellText(row[2])
            if s then t = s elseif not t then missing[key] = now return nil end
        end
    end
    if t then textCache[key] = t end
    return t
end
E.EffectText = EffectText

-- the tooltip for one suggestion: the game's own tooltip for the item (or the enchant's spell), then what it costs to make
function E.Tooltip(owner, it)
    local row = it.row
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local ok = false
    if row[3] and row[3] > 0 then ok = pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. row[3]) and GameTooltip:NumLines() > 0 end
    if not ok and row[2] and GameTooltip.SetSpellByID then ok = pcall(GameTooltip.SetSpellByID, GameTooltip, row[2]) and GameTooltip:NumLines() > 0 end
    if not ok then GameTooltip:ClearLines() GameTooltip:AddLine(row[4], 1, 0.82, 0) if it.text then GameTooltip:AddLine(it.text, 1, 1, 1, true) end end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Reagents", 1, 0.82, 0)
    local any = false
    for id, n in tostring(row[7] or ""):gmatch("(%d+):(%d+)") do
        id, n = tonumber(id), tonumber(n)
        any = true
        local have = GetItemCount and GetItemCount(id) or 0
        local name = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)) or (GetItemInfo and GetItemInfo(id))
        if not name then if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end name = "item " .. id end
        local icon = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or (GetItemIcon and GetItemIcon(id))
        local line = ("%s%d x %s"):format(icon and ("|T" .. icon .. ":14|t ") or "", n, name)
        if have >= n then GameTooltip:AddDoubleLine(line, "you have " .. have, 1, 1, 1, 0.25, 1, 0.25)
        else GameTooltip:AddDoubleLine(line, have > 0 and ("you have " .. have) or "you have none", 1, 1, 1, 1, 0.4, 0.3) end
    end
    if not any then GameTooltip:AddLine("None", 0.7, 0.7, 0.7) end
    local how
    if it.known then how = "You can make this."
    elseif it.skill and it.skill > 0 then how = ("Needs %s %d."):format(it.prof or "the profession", it.skill)
    elseif it.prof and it.prof ~= "" then how = "Made by " .. it.prof .. "." end
    if it.sourceText and it.sourceText ~= "" then GameTooltip:AddLine(it.sourceText, 0.8, 0.8, 0.8, true) end
    if how then GameTooltip:AddLine(how, 0.8, 0.8, 0.8) end
    if it.curated then GameTooltip:AddLine(it.pick == 1 and "Best pick from the curated list for your spec." or ("Number %d on the curated list for your spec."):format(it.pick), 0.25, 1, 0.25, true)
    elseif it.delta and not it.unscored then GameTooltip:AddLine(("Worth about +%.0f for your spec."):format(math.max(1, it.delta)), 0.25, 1, 0.25) end
    GameTooltip:Show()
end

-- equipped weapon facts
local function WeaponFacts(slot)
    local link = GetInventoryItemLink("player", slot)
    if not link then return nil end
    local _, _, _, _, _, _, sub, _, loc = (C_Item and C_Item.GetItemInfo or GetItemInfo)(link)
    local speed
    scan:ClearLines()
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:SetInventoryItem("player", slot)
    for i = 2, scan:NumLines() do
        local r = _G["GearhawkEnhTipTextRight" .. i]
        local t = r and r:GetText()
        local sp = t and t:match("Speed ([%d%.]+)")
        if sp then speed = tonumber(sp) break end
    end
    sub = sub or ""
    local blunt = sub:find("Mace") or sub:find("Staves") or sub:find("Staff") or sub:find("Fist")
    return { link = link, loc = loc, sub = sub, speed = speed or 2.5, blunt = blunt and true or false,
        two = loc == "INVTYPE_2HWEAPON", edged = not blunt }
end

local SLOT_FOR = { wrist = 9, chest = 5, back = 15, feet = 8, hands = 10, neck = 2, shield = 17, held = 17, weapon = 16, weapon2 = 16, ranged = 18 }
local SLOT_LABEL = { [9] = "Wrists", [5] = "Chest", [15] = "Back", [8] = "Feet", [10] = "Hands", [2] = "Neck",
    [17] = "Off hand", [16] = "Main hand", [18] = "Ranged" }

local function CurrentEnchant(slot)
    scan:ClearLines()
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:SetInventoryItem("player", slot)
    for i = 2, scan:NumLines() do
        local l = _G["GearhawkEnhTipTextLeft" .. i]
        local t = l and l:GetText()
        if t and t:match("^Enchanted: ") then return Clean(t):gsub("^Enchanted: ", "") end
    end
end

local function KnowsSpell(id)
    if IsPlayerSpell and IsPlayerSpell(id) then return true end
    if IsSpellKnown and IsSpellKnown(id) then return true end
    return false
end
local function SkillOf(prof)
    for i = 1, (GetNumSkillLines and GetNumSkillLines() or 0) do
        local name, header, _, rank = GetSkillLineInfo(i)
        if not header and name == prof then return rank end
    end
end
local function ReagentText(row)
    local parts, haveAll = {}, true
    for id, n in tostring(row[7] or ""):gmatch("(%d+):(%d+)") do
        id, n = tonumber(id), tonumber(n)
        local have = GetItemCount and GetItemCount(id) or 0
        local name = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)) or (GetItemInfo and GetItemInfo(id))
        if not name then if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end name = "item " .. id end
        if have < n then haveAll = false end
        parts[#parts + 1] = ("%d %s%s"):format(n, name, have > 0 and (" (|cff40ff40have " .. have .. "|r)") or "")
    end
    return table.concat(parts, ", "), haveAll
end
E.ReagentText = ReagentText

local function PieceStats(slot)
    local link = GetInventoryItemLink("player", slot)
    if not link then return nil end
    local e = CurrentEnchant(slot)
    local t = {}
    if e then ns.ParseStatLine(t, "Enchanted: " .. e) end
    return link, e, t
end

-- The curated best enchant, armor kit, spike or scope per class, spec and slot (EnhPick.lua, ForeverDB.net's best in slot data).
-- Lists are best first; each entry is s<spell> (an enchant) or i<item> (a kit, spike or scope) and the level it is worth taking at.
local SPEC_INDEX = {
    WARRIOR = { Arms = 1, Fury = 2, Protection = 3 }, PALADIN = { Holy = 1, Protection = 2, Retribution = 3 },
    HUNTER = { ["Beast Mastery"] = 1, Marksmanship = 2, Survival = 3 }, ROGUE = { Assassination = 1, Combat = 2, Subtlety = 3 },
    PRIEST = { Discipline = 1, Holy = 2, Shadow = 3 }, SHAMAN = { Elemental = 1, Enhancement = 2, Restoration = 3 },
    MAGE = { Arcane = 1, Fire = 2, Frost = 3 }, WARLOCK = { Affliction = 1, Demonology = 2, Destruction = 3 },
    DRUID = { Balance = 1, ["Feral (bear)"] = 2, Restoration = 3, ["Feral (cat)"] = 4 },
}
local SLOT_KEY = { [1] = "head", [2] = "neck", [3] = "shoulder", [5] = "chest", [7] = "legs", [8] = "feet", [9] = "wrist", [10] = "hands", [15] = "back" }
local pickCache = {}
local function PickTable(class)
    if pickCache[class] then return pickCache[class] end
    local out = {}
    local text = ns.EnhPick and ns.EnhPick[class]
    if text then
        for line in text:gmatch("[^\n]+") do
            local kind, sp, prof, body = strsplit("\t", line)
            if kind == "E" and body then
                local per = {}
                for key, list in body:gmatch("([%w]+)=([^;]+)") do
                    local l = {}
                    for k, lv in list:gmatch("([%w]+)%.(%w+)") do l[#l + 1] = { k, tonumber(lv, 36) or 1 } end
                    per[key] = l
                end
                out[sp .. ":" .. prof] = per
            end
        end
    end
    pickCache[class] = out
    return out
end
-- the curated list for a slot, at your level; nil when there is none
local function CuratedFor(slot, mh, ohShield, ohHeld)
    local class = ns.Class()
    local spec = ns.Spec()
    local idx = class and spec and SPEC_INDEX[class] and SPEC_INDEX[class][spec.name]
    if not idx then return nil end
    local key = SLOT_KEY[slot]
    if slot == 16 then key = (mh and mh.two) and "w2h" or "w1h"
    elseif slot == 17 then key = ohShield and "shield" or (ohHeld and "held" or "w1h")
    elseif slot == 18 then key = "rng" end
    if not key then return nil end
    local T = PickTable(class)
    local level = UnitLevel("player") or 1
    local per = T[idx .. ":" .. (level < 60 and "lvl" or "raid")] or T[idx .. ":raid"]
    local list = per and per[key]
    if not list then return nil end
    local out = {}
    for _, e in ipairs(list) do if e[2] <= level then out[#out + 1] = e[1] end end
    return out
end

local parseCache = {}
local KIT_SLOTS = { 1, 3, 5, 6, 7, 8, 9, 10, 15 }

-- Everything worth showing for this class and spec.
-- Returns groups = { { slot, link, current, items = {...} } }, pending, hidden
function E.Build(showAll)
    local spec = ns.Spec()
    if not spec then return {}, 0, 0 end
    local w = spec.w
    local level = UnitLevel("player") or 1
    local mySkill = SkillOf("Enchanting") or 0
    local cap = showAll and 9999 or math.max(mySkill, level * 5 + 25)
    local pending, hidden = 0, 0
    local groups, bySlot = {}, {}
    local function Group(slot)
        if bySlot[slot] then return bySlot[slot] end
        local link, cur, st = PieceStats(slot)
        if not link then return nil end
        local g = { slot = slot, link = link, current = cur, curStats = st, items = {} }
        bySlot[slot] = g
        groups[#groups + 1] = g
        return g
    end
    local mh, oh, rng = WeaponFacts(16), WeaponFacts(17), WeaponFacts(18)
    local ohIsShield = oh and oh.loc == "INVTYPE_SHIELD"
    local ohIsHeld = oh and oh.loc == "INVTYPE_HOLDABLE"
    local ohWeapon = oh and not ohIsShield and not ohIsHeld
    local function Consider(row, slot, speed, force)
        local g = Group(slot)
        if not g then return end
        local text = EffectText(row)
        if not text then pending = pending + 1 return end
        local pc = parseCache[text]
        if not pc then
            local st, ok2 = E.Parse(text)
            pc = { st = st, ok = ok2 }
            parseCache[text] = pc
        end
        local stats, understood = {}, pc.ok
        for k, v in pairs(pc.st) do stats[k] = v end
        local weights = ns.WeightsForItem and ns.WeightsForItem(g.link, w) or w
        if stats.WDMG then stats.DPS = (stats.DPS or 0) + stats.WDMG / (speed or 2.5) stats.WDMG = nil end
        local score = ns.Score(stats, weights)
        local permanent = row[1] == "ench" or row[1] == "kit" or row[1] == "spike" or row[1] == "chain"
        local base = permanent and row[1] == "ench" and ns.Score(g.curStats, weights) or 0
        local delta = score - base
        local reag, have = ReagentText(row)
        local item = { row = row, text = text, stats = stats, score = score, delta = delta, understood = understood,
            reagents = reag, haveAll = have, known = KnowsSpell(row[2]), skill = row[6], prof = row[10], slot = slot }
        item.unscored = next(stats) == nil
        if not showAll and not force then
            if row[6] > cap or item.unscored then hidden = hidden + 1 return end
            if delta < 1.5 then return end
        end
        g.items[#g.items + 1] = item
        return item
    end
    for _, row in ipairs(ns.Enh.list) do
        local kind, slotKey = row[1], row[5]
        if kind == "ench" then
            if slotKey == "weapon" then
                if mh and not mh.two then Consider(row, 16, mh.speed) end
                if ohWeapon then Consider(row, 17, oh.speed) end
            elseif slotKey == "weapon2" then
                if mh and mh.two then Consider(row, 16, mh.speed) end
            elseif slotKey == "shield" then
                if ohIsShield then Consider(row, 17) end
            elseif slotKey == "held" then
                if ohIsHeld then Consider(row, 17) end
            elseif SLOT_FOR[slotKey] and slotKey ~= "ranged" then
                Consider(row, SLOT_FOR[slotKey])
            end
        elseif kind == "kit" then
            for _, s in ipairs(KIT_SLOTS) do Consider(row, s) end
        elseif kind == "stone" then
            local name = row[4]
            if mh and ((name:find("Weightstone") and mh.blunt) or (name:find("Sharpening") and not mh.blunt)) then Consider(row, 16, mh.speed) end
            if ohWeapon and ((name:find("Weightstone") and oh.blunt) or (name:find("Sharpening") and not oh.blunt)) then Consider(row, 17, oh.speed) end
        elseif kind == "oil" then
            if mh then Consider(row, 16, mh.speed) end
        elseif kind == "scope" then
            if rng and (rng.sub:find("Bow") or rng.sub:find("Gun")) then Consider(row, 18, rng.speed) end
        elseif kind == "spike" then
            if ohIsShield then Consider(row, 17) end
        elseif kind == "chain" then
            if mh then Consider(row, 16) end
        end
    end
    -- the curated list for your spec comes first: its entries are added whatever they score, in its order; anything the
    -- stat weights found that is not on the list follows
    local bySpell, byItem = {}, {}
    for _, row in ipairs(ns.Enh.list) do
        if row[2] and row[2] > 0 and not bySpell[row[2]] then bySpell[row[2]] = row end
        if row[3] and row[3] > 0 and not byItem[row[3]] then byItem[row[3]] = row end
    end
    local info = ns.EnhPickInfo or {}
    for _, g in ipairs(groups) do
        local list = CuratedFor(g.slot, mh, ohIsShield, ohIsHeld)
        if list and #list > 0 then
            local have = {}
            for _, it in ipairs(g.items) do have[it.row] = it end
            local curatedItems = {}
            local speed = (g.slot == 16 and mh and mh.speed) or (g.slot == 17 and oh and oh.speed) or (g.slot == 18 and rng and rng.speed) or nil
            local wornText = g.current and Clean(g.current):lower() or nil
            for pos, token in ipairs(list) do
                local k, id = tostring(token):match("^([si])(%d+)$")
                id = tonumber(id)
                local row = k and (k == "s" and bySpell[id] or byItem[id])
                local f = {}
                for part in tostring(info[token] or ""):gmatch("[^|]+") do f[#f + 1] = part end
                local isWorn = wornText and f[2] and wornText:find(f[2]:lower(), 1, true)
                if not isWorn then
                    local it = row and (have[row] or Consider(row, g.slot, speed, true))
                    if not it and not row and f[1] then
                        local fake = { "other", k == "s" and id or 0, k == "i" and id or 0, f[1], "", 0, "", "", 0, "" }
                        it = { row = fake, text = f[2] or f[1], stats = {}, score = 0, delta = 0, understood = true, reagents = "",
                            haveAll = false, known = false, skill = 0, prof = "", slot = g.slot, sourceText = f[3] }
                        g.items[#g.items + 1] = it
                    end
                    if it then
                        it.curated = true it.unscored = false it.pick = pos
                        it.delta = math.max(it.delta or 0, 1)
                        curatedItems[#curatedItems + 1] = it
                    end
                else
                    g.wornBest = g.wornBest or pos
                end
            end
            g.hasCurated = true
        end
    end
    -- keep the best few per slot and kind
    for _, g in ipairs(groups) do
        table.sort(g.items, function(a, b)
            if (a.curated or false) ~= (b.curated or false) then return a.curated or false end
            if a.curated and b.curated and a.pick ~= b.pick then return a.pick < b.pick end
            if (a.unscored or false) ~= (b.unscored or false) then return not a.unscored end
            if a.delta ~= b.delta then return a.delta > b.delta end
            return a.skill < b.skill
        end)
        if g.wornBest then
            local keep = {}
            for _, it in ipairs(g.items) do if it.curated and it.pick < g.wornBest then keep[#keep + 1] = it end end
            g.items = keep
        end
        local kept, perKind = {}, {}
        for _, it in ipairs(g.items) do
            local k = it.row[1]
            perKind[k] = (perKind[k] or 0) + 1
            if perKind[k] <= (k == "ench" and 3 or 1) then kept[#kept + 1] = it end
        end
        g.items = kept
    end
    table.sort(groups, function(a, b) return a.slot < b.slot end)
    return groups, pending, hidden
end

-- debugging aid: save what the game says every enchant and item does, so parsing can be tuned on real text
function E.Dump()
    local out, n, waiting = {}, 0, 0
    for _, row in ipairs(ns.Enh.list) do
        local t = EffectText(row)
        if t then
            local st, ok = E.Parse(t)
            local parts = {}
            for k, v in pairs(st) do parts[#parts + 1] = k .. "=" .. (math.floor(v * 10 + 0.5) / 10) end
            table.sort(parts)
            out[#out + 1] = ("%s | %s | %s | %s"):format(row[4], t, table.concat(parts, " "), ok and "ok" or "NOT UNDERSTOOD")
            n = n + 1
        else waiting = waiting + 1 end
    end
    ns.db.enhDump = out
    return n, waiting
end
