local ADDON, ns = ...
ns.VERSION = "dev"
local DEFAULTS = { spec = {}, showTooltip = true, questPick = true, bagArrow = true, minGain = 3, alert = true, rollHelper = true, rollChat = false, minimap = { hide = false, angle = 215 } }   -- spec[charKey] = index into Weights[class]

local function FullPlayerName()
    local first, second = UnitName("player")
    if type(first) ~= "string" then return "?" end
    if type(second) == "string" and second ~= "" and not first:find(" ", 1, true) then
        local realm = GetRealmName and GetRealmName()
        local nrealm = GetNormalizedRealmName and GetNormalizedRealmName()
        if second ~= realm and second ~= nrealm then return first .. " " .. second end
    end
    return first
end
local function RealmFallback(db, name)
    local r = GetRealmName and GetRealmName()
    if type(r) ~= "string" or r == "" then r = GetNormalizedRealmName and GetNormalizedRealmName() end
    if type(r) == "string" and r ~= "" then
        if type(db) == "table" then db.lastRealm = r end
        return r
    end
    if type(db) == "table" then
        if type(db.lastRealm) == "string" and db.lastRealm ~= "" then return db.lastRealm end
        local pre = (name or "?") .. "-"
        for _, t in pairs(db) do
            if type(t) == "table" then
                for k in pairs(t) do
                    if type(k) == "string" and #k > #pre and k:sub(1, #pre) == pre then
                        local s = k:sub(#pre + 1)
                        db.lastRealm = s
                        return s
                    end
                end
            end
        end
    end
    return ""
end
local function CharKey() local n = FullPlayerName() return n .. "-" .. RealmFallback(_G.GearhawkDB, n) end
ns.CharKey = CharKey

function ns.Money(c)
    c = math.floor(c or 0)
    local g, s, cp = math.floor(c / 10000), math.floor(c % 10000 / 100), c % 100
    local t = {}
    if g > 0 then t[#t + 1] = g .. "g" end
    if s > 0 or g > 0 then t[#t + 1] = s .. "s" end
    t[#t + 1] = cp .. "c"
    return table.concat(t, " ")
end

local function LinkOr(id)
    local n = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and (GetItemInfo(id)))
    return n or ("item " .. id)
end

function ns.Print(msg) print("|cff33ccffGearhawk:|r " .. tostring(msg)) end

-- ns.sim is set while the Best in slot tab ranks gear for another class or level: { class = "ROGUE", level = 40 }
function ns.Class()
    if ns.sim and ns.sim.class then return ns.sim.class end
    local _, c = UnitClass("player")
    return c
end

-- Guess the spec from where the talent points went (Classic: three trees in order).
function ns.GuessSpec()
    local class = ns.Class()
    local list = ns.Weights[class]
    if not list then return 1 end
    local best, bestPts, bestName = 1, -1, nil
    local total = 0
    if GetNumTalentTabs and GetTalentTabInfo then
        local tabs = GetNumTalentTabs() or 0
        for i = 1, tabs do
            local name, _, pts = GetTalentTabInfo(i)
            pts = tonumber(pts) or 0
            total = total + pts
            if pts > bestPts then best, bestPts, bestName = i, pts, name end
        end
    end
    -- no talent points yet: the first tree would make a new Paladin a healer, a new Priest a healer and a new
    -- Druid a caster, so use the spec most characters of the class level with
    if total == 0 then
        local byName = { WARRIOR = "Arms", PALADIN = "Retribution", HUNTER = "Beast Mastery", ROGUE = "Combat", PRIEST = "Shadow",
            SHAMAN = "Enhancement", MAGE = "Frost", WARLOCK = "Affliction", DRUID = "Feral (cat)" }
        local want = byName[class]
        for i, sp in ipairs(list) do
            if sp.name == want then return i end
        end
        return 1
    end
    -- match by the tree's name first: the talent trees are not listed in the same order as the weights
    -- (a Paladin's trees run Holy, Protection, Retribution)
    if type(bestName) == "string" then
        for i, sp in ipairs(list) do
            if sp.name == bestName then return i end
        end
    end
    if class == "PALADIN" then return ({ 3, 2, 1 })[best] or 1 end   -- tree order: Holy, Protection, Retribution
    if class == "DRUID" and best == 2 then return 2 end        -- feral defaults to cat
    if class == "DRUID" and best == 3 then return 4 end        -- druid tree 3 is Restoration
    return math.min(best, #list)
end

function ns.SpecIndex()
    local class = ns.Class()
    local list = ns.Weights[class]
    if not list then return nil end
    local i = ns.db.spec[CharKey()]
    if not i or not list[i] then i = ns.GuessSpec() end
    return i
end

function ns.Spec()
    local class = ns.Class()
    local list = ns.Weights[class]
    if not list then return nil end
    return list[ns.SpecIndex()]
end

function ns.SetSpec(i)
    local list = ns.Weights[ns.Class()]
    if not list or not list[i] then return end
    ns.db.spec[CharKey()] = i
    ns.cache = {}
    if ns.AuctionDirty then ns.AuctionDirty() end
    if ns.RefreshUI then ns.RefreshUI() end
end

function ns.CycleSpec()
    local list = ns.Weights[ns.Class()]
    if not list then return end
    local i = (ns.SpecIndex() or 0) % #list + 1
    ns.SetSpec(i)
    local s = list[i]
    ns.Print(("spec set to %s (%s)"):format(s.name, s.role))
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == ADDON then
        GearhawkDB = GearhawkDB or {}
        for k, v in pairs(DEFAULTS) do if GearhawkDB[k] == nil then GearhawkDB[k] = v end end
        GearhawkDB.minimap = GearhawkDB.minimap or {}
        if GearhawkDB.minimap.angle == nil then GearhawkDB.minimap.angle = 215 end
        ns.db = GearhawkDB
        ns.cache = {}
    elseif event == "PLAYER_LOGIN" then
        if ns.BuildMinimapButton then pcall(ns.BuildMinimapButton) end
        if ns.StartAlerts then ns.StartAlerts() end
        local s = ns.Spec()
        if s and not ns.db.spec[CharKey()] then
            ns.Print(("hello %s. I guessed your spec as %s from your talents. Type /hawk to change it or see your upgrades."):format(
                ns.Class():sub(1, 1) .. ns.Class():sub(2):lower(), s.name))
        end
    end
end)

SLASH_GEARHAWK1 = "/hawk"
SLASH_GEARHAWK2 = "/gearhawk"
SlashCmdList.GEARHAWK = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "spec" then ns.CycleSpec()
    elseif msg == "weights" then
        local s = ns.Spec()
        if not s then ns.Print("no weights for your class") return end
        local keys = {}
        for k in pairs(s.w) do keys[#keys + 1] = k end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. s.w[k] end
        ns.Print(s.name .. ": " .. table.concat(parts, " "))
    elseif msg == "bis" or msg == "best" then
        if ns.ToggleBis then ns.ToggleBis() end
    elseif msg == "tip" then
        ns.db.showTooltip = not ns.db.showTooltip
        ns.Print("tooltip line " .. (ns.db.showTooltip and "on" or "off"))
    elseif msg == "minimap" then
        ns.db.minimap.hide = not ns.db.minimap.hide
        if ns.UpdateMinimapButton then ns.UpdateMinimapButton() end
        ns.Print("minimap button " .. (ns.db.minimap.hide and "hidden" or "shown"))
    elseif msg == "alert" then
        ns.db.alert = not ns.db.alert
        ns.Print("upgrade alerts " .. (ns.db.alert and "on" or "off"))
    elseif msg:match("^gain %d+$") then
        ns.db.minGain = tonumber(msg:match("%d+"))
        ns.cache = {}
        ns.Print(("only suggesting items at least %d%% better"):format(ns.db.minGain))
        if ns.RefreshUI then ns.RefreshUI() end
    elseif msg == "debug" then
        local C = _G.C_Container
        ns.Print(("api: C_Container=%s C_Item=%s GetItemInfoInstant=%s"):format(tostring(C ~= nil), tostring(C_Item ~= nil), tostring((C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant) ~= nil)))
        local items = ns.BagItems()
        ns.Print(#items .. " items found in bags")
        for i = 1, math.min(#items, 6) do
            local it = items[i]
            local r = ns.Compare(it.link)
            ns.Print(("%s loc=%s gain=%s"):format(it.link, tostring(ns.EquipLoc(it.link)), r and tostring(r.gain and math.floor(r.gain)) or "not gear"))
        end
        local a, sv = ns.AH or {}, ns.db and ns.db.ah
        local saved = 0
        if sv and sv.items then for _ in pairs(sv.items) do saved = saved + 1 end end
        ns.Print(("auction: saved listings=%d running=%s ready=%s done=%s/%s errors=%s found=%d shown=%d"):format(saved, tostring(a.running), tostring(a.ready), tostring(a.done), tostring(a.total), tostring(a.errors), (function() local n = 0 for _ in pairs(a.found or {}) do n = n + 1 end return n end)(), #(a.list or {})))
        if a.lastError then ns.Print("auction last error: " .. a.lastError) end
    elseif msg == "weapons" then
        -- every known weapon for your level, with why it does or doesn't beat what you hold
        local Q = ns.QIndex
        if not (Q and Q.ready) then ns.Print("quest index still loading, try again in a moment") return end
        local level = UnitLevel("player") or 1
        local rows = {}
        for id, it in pairs(Q.items) do
            local link = "item:" .. id
            local loc = ns.EquipLoc(link)
            if loc and loc:find("WEAPON", 1, true) or loc == "INVTYPE_RANGEDRIGHT" or loc == "INVTYPE_RANGED" then
                if it.lvl <= level + 5 and it.lvl >= level - 15 then
                    local r = ns.Compare(link)
                    if r then rows[#rows + 1] = { id = id, r = r } end
                end
            end
        end
        table.sort(rows, function(a, b) return (a.r.score or 0) > (b.r.score or 0) end)
        ns.Print(#rows .. " weapons in range (best score first):")
        for i = 1, math.min(#rows, 12) do
            local r = rows[i].r
            ns.Print(("%s score %d vs worn %d, gain %d%%%s%s"):format(LinkOr(rows[i].id), math.floor(r.score or 0), math.floor(r.wornScore or 0), math.floor(r.gain or 0),
                r.unusable and (" - can't use: " .. tostring(r.unusable)) or "", r.tooHigh and (" - needs level " .. r.tooHigh) or ""))
        end
    elseif msg == "unread" then
        -- stat lines on your worn gear that Gearhawk does not understand (so they count as zero)
        local n = 0
        local seen = {}
        local function look(l)
            local r = l and not seen[l] and ns.ReadItem(l)
            seen[l or 0] = true
            if r and r.unparsed then
                for _, t in ipairs(r.unparsed) do ns.Print(("%s: %s"):format(l, t)) n = n + 1 end
            end
        end
        for slot = 1, 18 do look(GetInventoryItemLink("player", slot)) end
        if ns.BagItems then for _, it in ipairs(ns.BagItems()) do look(it.link) end end
        ns.Print(n == 0 and "Every stat line on your worn gear and in your bags is understood." or (n .. " stat line(s) are not counted. Send them to me."))
    elseif msg == "enchants dump" then
        -- saves what the game says each enchant and enhancement does (GearhawkDB.enhDump) so the reader can be tuned
        local n, waiting = ns.EnhSuggest.Dump()
        ns.Print(("Saved %d enchant texts%s. Type /reload, then send me GearhawkDB.lua."):format(n, waiting > 0 and (" (" .. waiting .. " still loading, run it again in a few seconds)") or ""))
    elseif msg == "help" then
        ns.Print("/hawk  window | spec  next spec | weights | tip  tooltip line | minimap  show/hide button | alert  upgrade alerts | gain N  minimum % better | unread  unknown stat lines | weapons  weapon candidates | debug")
    else
        if ns.ToggleUI then ns.ToggleUI() end
    end
end

-- Tells you in chat when a new upgrade shows up in your bags (once per item per session).
local seen, primed, timer = {}, false, false
function ns.StartAlerts()
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    ev:SetScript("OnEvent", function()
        if timer or not ns.db.alert then return end
        timer = true
        C_Timer.After(5, function()      -- loot and crafting fire many bag updates; look once afterwards
            timer = false
            if not ns.FindUpgrades then return end
            ns.cache = {}
            local ok, list = pcall(ns.FindUpgrades)
            if not ok or not list then return end
            for _, u in ipairs(list) do
                if not u.tooHigh and not seen[u.link] then
                    seen[u.link] = true
                    if primed then
                        local slot = ns.SLOT_NAMES[u.slot] or "?"
                        ns.Print(("upgrade in your bags: %s for %s (%s)"):format(u.link, slot,
                            u.empty and "empty slot" or (u.gain > 300 and "big upgrade" or ("+%d%%"):format(math.floor(u.gain + 0.5)))))
                    end
                end
            end
        end)
    end)
    -- baseline what is already in your bags so login does not spam
    C_Timer.After(10, function()
        if ns.FindUpgrades and not primed then
            local ok, list = pcall(ns.FindUpgrades)
            if ok and list then for _, u in ipairs(list) do seen[u.link] = true end end
            primed = true
        end
    end)
    -- gear your other characters are carrying (bags and bank, from Profiteer's saved data) that this one can use
    local altSeen = {}
    local function AltCheck()
        if not ns.db.alert or not ns.FindSources then return end
        if InCombatLockdown and InCombatLockdown() then C_Timer.After(20, AltCheck) return end
        ns.cache = {}
        local ok, list = pcall(ns.FindSources)
        if not ok or not list then return end
        local n = 0
        for _, u in ipairs(list) do
            if u.how == "alt" and not u.tooHigh and u.id and not altSeen[u.id] then
                altSeen[u.id] = true
                n = n + 1
                if n <= 4 then
                    local where = tostring(u.where or "")
                    local gain = u.empty and "fills an empty slot" or ((u.gain or 0) > 300 and "a big upgrade" or ("+%d%%"):format(math.floor((u.gain or 0) + 0.5)))
                    ns.Print(("upgrade on another character (%s): %s, %s for your %s"):format((where:gsub("^in ", "")), u.name or u.link, gain, (ns.SLOT_NAMES[u.slot] or "?"):lower()))
                end
            end
        end
        if n > 4 then ns.Print(("...and %d more on your other characters. Open Gearhawk, What to get."):format(n - 4)) end
    end
    C_Timer.After(15, AltCheck)
    local ev2 = CreateFrame("Frame")
    ev2:RegisterEvent("PLAYER_LEVEL_UP")
    ev2:SetScript("OnEvent", function() C_Timer.After(3, AltCheck) end)
end
