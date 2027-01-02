local _, ns = ...
local frame
local rows = {}
local tab = "up"          -- "up" (upgrades), "extra" (enchants and professions) or "bis" (its own window)
local extraSub = "enh"    -- which list the Enhancements tab shows: "enh" or "prof"
local base = 0            -- rows already used by earlier sections of the same list

local ROW_H, ROWS = 24, 12
local stride = ROW_H
local usedH = 0         -- height of the rows placed so far (rows can wrap onto extra lines)
local wrapSub = false   -- Where-to-get rows let the second line wrap instead of cutting it off
local TOP = 90          -- y of the first row
local WIDTH = 520
local scroll, content   -- the list scrolls inside the window when it is taller than the screen allows
local bottomPad = 36
local lastKey

-- size the window to the list, but never taller than about 85% of the screen: past that the list scrolls
local function SetListH(listH, extra)
    bottomPad = 36 + (extra or 0)
    local want = TOP + listH + bottomPad
    local sc = frame:GetScale() or 1
    local maxH = math.floor((UIParent:GetHeight() or 768) * 0.85 / (sc > 0 and sc or 1))
    frame:SetHeight(math.max(120, math.min(want, maxH)))
    if scroll then
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -TOP)
        scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, bottomPad)
    end
    if content then content:SetHeight(math.max(1, listH)) end
end

local function Button(parent, text, w, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w, 22)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, content or frame)
    r:SetSize(WIDTH - 48, ROW_H)
    r:SetPoint("TOPLEFT", 2, -(i - 1) * ROW_H)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(22, 22)
    r.icon:SetPoint("LEFT", 0, 0)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetWidth(250)
    r.name:SetJustifyH("LEFT")
    r.name:SetMaxLines(1)
    r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    r.sub:SetPoint("TOPLEFT", r.icon, "BOTTOMRIGHT", 6, -1)
    r.sub:SetWidth(WIDTH - 48 - 34)
    r.sub:SetJustifyH("LEFT")
    r.sub:SetMaxLines(1)
    r.note = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.note:SetPoint("RIGHT", -2, 0)
    r.note:SetWidth(150)
    r.note:SetJustifyH("RIGHT")
    r:SetScript("OnEnter", function(self)
        if self.enh and ns.EnhSuggest and ns.EnhSuggest.Tooltip then ns.EnhSuggest.Tooltip(self, self.enh) return end
        if self.link and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.link)
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    r:SetScript("OnClick", function(self)
        if self.wear and not (IsModifiedClick and IsModifiedClick("CHATLINK")) then ns.ProfWear(self.wear) return end
        if self.link and IsModifiedClick and IsModifiedClick("CHATLINK") and ChatEdit_InsertLink then ChatEdit_InsertLink(self.link) end
    end)
    rows[i] = r
    return r
end

local function Resize(n)
    if n < 6 then n = 6 end
    SetListH(n * stride, tab == "up" and 22 or 0)
    if frame.srcFilter then frame.srcFilter:SetShown(tab == "up") end
end

-- "item:1234::::" strings show as raw text; turn them into the real colored item link once the game knows it
local function LinkText(link)
    if type(link) ~= "string" or link:find("|H", 1, true) then return link end
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if fn then
        local ok, name, full = pcall(fn, link)
        if ok and type(full) == "string" then return full end
        if ok and type(name) == "string" then return name end
    end
    -- the game has not loaded this item yet (auction items you have never seen): ask for it and show a placeholder
    -- until it arrives, instead of the raw item string
    local id = tonumber(link:match("item:(%d+)"))
    if id then
        if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        return "Item " .. id .. " (loading...)"
    end
    return link
end

local function Fill(i, link, note, sub, label, icon, equip)
    local r = Row(i + base)
    r.icon:Show()
    r.name:SetWidth(250)
    r:ClearAllPoints()
    r.sub:SetMaxLines(wrapSub and 0 or 1)
    r.sub:SetWordWrap(wrapSub)
    r.sub:SetText(sub or "")
    local h = stride
    if wrapSub and sub then
        -- count lines ourselves (the game only knows the real height after it has laid the text out)
        local plain = sub:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        local lines = 0
        for seg in (plain .. "\n"):gmatch("(.-)\n") do lines = lines + math.max(1, math.ceil(#seg / 62)) end
        h = 26 + lines * 12
        local sh = r.sub.GetStringHeight and r.sub:GetStringHeight()
        if type(sh) == "number" and sh > 0 then h = math.max(h, 18 + sh + 8) end
        h = math.max(h, stride)
    end
    if i + base == 1 then usedH = 0 end
    r:SetPoint("TOPLEFT", 2, -usedH)
    r:SetHeight(h)
    usedH = usedH + h
    r.icon:ClearAllPoints()
    if sub then r.icon:SetPoint("TOPLEFT", 0, -2) else r.icon:SetPoint("LEFT", 0, 0) end   -- keep the icon on the first line of a tall row
    r.name:ClearAllPoints()
    if sub then r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 6, -1)
    else r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0) end
    r.note:ClearAllPoints()
    if sub then r.note:SetPoint("TOPRIGHT", -2, -2) else r.note:SetPoint("RIGHT", -2, 0) end
    r.link = link
    r.enh = nil
    r.wear = equip
    local tex = icon or ns.ItemIcon(link) or "Interface\\Icons\\INV_Misc_QuestionMark"
    r.icon:SetTexture(tex)
    r.name:SetText(label or LinkText(link) or "")
    r.note:SetText(note or "")
    r:Show()
end


-- a heading row for a section of the Upgrades list
local function Head(i, text, note)
    wrapSub = false
    stride = 26
    Fill(i, nil, note, nil, "|cffffd100" .. text .. "|r")
    local r = Row(i + base)
    r.icon:Hide()
    r.name:ClearAllPoints()
    r.name:SetPoint("LEFT", 0, 0)
    r.name:SetWidth(WIDTH - 200)
end

-- one grey line saying why a section has nothing in it, with an optional smaller explanation under it
local function Nothing(i, text, detail)
    wrapSub = detail and true or false
    stride = detail and 34 or 24
    Fill(i, nil, nil, detail, "|cffaaaaaa" .. text .. "|r", "Interface\\Icons\\INV_Misc_QuestionMark")
end

local function Clean(t) return (tostring(t):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
-- Professions tab: gear and consumables that raise a profession skill or speed it up
local function DrawProf()
    frame.empty:Hide()
    frame.more:SetText("")
    local groups, pending = ns.ProfGear()
    if pending > 0 and not frame.retry and (frame.retries or 0) < 60 then
        frame.retry = true
        frame.retries = (frame.retries or 0) + 1
        C_Timer.After(0.4, function() frame.retry = nil ns.RefreshUI() end)
    end
    stride = 34
    wrapSub = true
    local n = 0
    for _, g in ipairs(groups) do
        if n < 40 then
            n = n + 1
            local total = g.total > 0 and ("|cff40ff40worn +%d|r"):format(g.total) or "|cffaaaaaanone worn|r"
            Fill(n, nil, total, #g.bag > 0 and ("%d in your bags"):format(#g.bag) or "nothing else in your bags", "|cffffd100" .. g.prof.name .. "|r", g.prof.icon)
        end
        for _, w in ipairs(g.worn) do
            if n < 40 then
                n = n + 1
                Fill(n, w.link, "|cff40ff40worn|r", w.text, nil)
            end
        end
        for _, b in ipairs(g.bag) do
            if n < 40 then
                n = n + 1
                local note, sub = b.value > 0 and ("|cff40ff40+%d|r"):format(b.value) or "|cff40ff40faster|r", b.text
                local equip
                if b.use then
                    note = "|cffffd100use it|r"
                elseif b.swapSlot then
                    local slotName = ns.SLOT_NAMES and ns.SLOT_NAMES[b.swapSlot] or "slot"
                    local over = b.swapLink and (LinkText(b.swapLink) or "?") or "empty"
                    sub = sub .. "\n|cffaaaaaaClick to wear in " .. slotName:lower() .. ", replacing " .. Clean(over)
                    if b.swapValue > 0 then sub = sub .. " (+" .. b.swapValue .. ")" end
                    if b.gain then
                        sub = sub .. (b.gain >= 0 and "  |cff40ff40" or "  |cffff8040") .. ("%+d%% overall"):format(math.floor(b.gain + 0.5))
                    end
                    sub = sub .. "|r"
                    equip = b
                end
                Fill(n, b.link, note, sub, nil, nil, equip)
            end
        end
    end
    if n == 0 then
        if pending > 0 then
            frame.empty:SetText("Loading item data from the game... one moment.")
        else
            frame.empty:SetText("Nothing you wear or carry changes a profession skill. Fishing hats and poles, mining and skinning gear show up here as soon as you have them.")
        end
        frame.empty:Show()
    end
    Resize(math.max(n, 5))
    SetListH(math.max(usedH, 5 * stride))
end


-- Enchants tab: for each worn piece, the enchants, kits, stones and oils that would help this class and spec
local showAllEnh = false
local function DrawEnh()
    frame.empty:Hide()
    frame.more:SetText("")
    -- the build walks every enchant, kit and stone: keep a finished answer until gear, level or spec changes (ns.cache is wiped then)
    local ckey = "enh" .. tostring(showAllEnh) .. tostring(ns.Spec() and ns.Spec().name)
    ns.cache = ns.cache or {}
    local ok, groups, pending, hidden
    if ns.cache[ckey] then
        ok, groups, pending, hidden = true, ns.cache[ckey][1], 0, ns.cache[ckey][2]
    else
        ok, groups, pending, hidden = pcall(ns.EnhSuggest.Build, showAllEnh)
        if ok and pending == 0 then ns.cache[ckey] = { groups, hidden } end
    end
    if not ok then
        frame.empty:SetText("|cffff6060Error:|r " .. tostring(groups))
        frame.empty:Show()
        Resize(6)
        return
    end
    if pending > 0 and not frame.retry and (frame.retries or 0) < 20 then
        frame.retry = true
        frame.retries = (frame.retries or 0) + 1
        C_Timer.After(1.5, function() frame.retry = nil ns.RefreshUI() end)
    end
    stride = 34
    wrapSub = true
    local n = 0
    local KIND = { ench = "Enchant", kit = "Armor kit", spike = "Shield spike", chain = "Weapon chain", scope = "Scope", stone = "Stone", oil = "Oil" }
    for _, g in ipairs(groups) do
        local seenKind = {}
        if n < 40 then
            n = n + 1
            local cur = g.current and ("now: " .. Clean(g.current)) or "no enchant"
            Fill(n, g.link, (#g.items == 0 or g.wornBest == 1) and "|cff40ff40already best|r" or "", cur, "|cffffd100" .. (ns.SLOT_NAMES[g.slot] or "Slot") .. "|r  " .. Clean(LinkText(g.link) or ""))
        end
        for _, it in ipairs(g.items) do
            if n < 40 then
                n = n + 1
                local r = it.row
                local kindLabel = KIND[r[1]] or ""
                local kl = kindLabel ~= "" and kindLabel:lower() or "enhancement"
                local best = not seenKind[r[1]] and not it.unscored
                if best then seenKind[r[1]] = true kindLabel = "|cff40ff40Best for your spec|r|cffaaaaaa (" .. kl .. ")"
                elseif it.curated then kindLabel = "Next best (" .. kl .. ")"
                elseif not it.unscored then kindLabel = "Also good (" .. kl .. ")" end
                local note = it.unscored and "|cffaaaaaaeffect not ranked|r" or (it.curated and (best and "|cff40ff40best|r" or "next") or ("|cff40ff40+%.0f|r"):format(math.max(1, it.delta)))
                local how
                if it.known then how = "|cff40ff40you can make this|r"
                elseif it.skill and it.skill > 0 then how = ("%s %d"):format(it.prof or "", it.skill)
                else how = it.prof or "" end
                local effect = it.text:gsub("^Permanently enchant [%a ]- to ", ""):gsub("^Use: ", "")
                local sub = ("|cffcccccc%s|r\n|cffaaaaaa%s - %s%s%s|r"):format(effect:sub(1, 90), kindLabel, how,
                    it.reagents ~= "" and (" - " .. it.reagents) or "", (r[1] == "stone" or r[1] == "oil") and " - temporary" or "")
                Fill(n, nil, note, sub, "   " .. r[4], r[3] and r[3] > 0 and ns.ItemIcon("item:" .. r[3]) or "Interface\\Icons\\Trade_Engraving")
                Row(n + base).enh = it
            end
        end
    end
    if n == 0 then
        frame.empty:SetText(pending > 0 and "Loading enchant descriptions from the game... one moment." or "You are not wearing anything that can be enchanted.")
        frame.empty:Show()
    end
    frame.more:SetText(hidden > 0 and not showAllEnh and ("%d more hidden (effects Gearhawk cannot rank, or skill far above your level)"):format(hidden) or "")
    Resize(math.max(n, 5))
    SetListH(math.max(usedH, 5 * stride))
end

-- Upgrades tab: what in your bags beats what you wear, where to get more, what the auction house has. Worn gear can be added.
local function NoteFor(e)
    local slot = ns.SLOT_NAMES[e.slot] or "?"
    if e.empty then return ("|cff40ff40empty %s|r"):format(slot) end
    if e.gain > 300 then return ("|cff40ff40big upgrade|r %s"):format(slot) end
    return ("|cff40ff40+%d%%|r %s"):format(math.floor(e.gain + 0.5), slot)
end

local CAP_BAGS, CAP_GET, CAP_AH = 6, 6, 5

local function SecBags()
    local n = 1
    local ok, list = pcall(ns.FindUpgrades)
    if not ok then
        Head(n, "In your bags") n = n + 1
        Nothing(n, "Error: " .. tostring(list)) return n
    end
    Head(n, "In your bags", #list > CAP_BAGS and ("|cffaaaaaa+%d more|r"):format(#list - CAP_BAGS) or nil) n = n + 1
    if #list == 0 then Nothing(n, "Nothing in your bags beats what you're wearing.") return n end
    local pairsShown = false
    for i = 1, math.min(#list, CAP_BAGS) do if list[i].combo then pairsShown = true break end end
    stride, wrapSub = pairsShown and 34 or ROW_H, pairsShown
    for i = 1, math.min(#list, CAP_BAGS) do
        local u = list[i]
        local note = NoteFor(u)
        if u.tooHigh then note = note .. (" |cffffaa00lvl %d|r"):format(u.tooHigh) end
        local sub
        if u.combo then
            local pn = LinkText(u.combo)
            if pn then sub = "|cffaaaaaaas a pair with " .. Clean(pn) .. (u.comboOwned == "bag" and " (also in your bags)" or " (worn)") .. "|r" end
        end
        Fill(n, u.link, note, sub) n = n + 1
    end
    return n - 1
end

local function SecGet()
    local n = 1
    for _, cb in ipairs(frame.srcFilter.boxes) do if cb.kind then cb:SetChecked(ns.SourceOn(cb.kind)) end end
    local list, pending, checked = ns.FindSources()
    if not list then
        Head(n, "Where to get more") n = n + 1
        Nothing(n, "Nothing to check yet. The auction list below works for every class.") return n
    end
    if pending > 0 and not frame.retry and (frame.retries or 0) < 60 then
        frame.retry = true      -- still working through the list: look again shortly (at most ~25 seconds)
        frame.retries = (frame.retries or 0) + 1
        C_Timer.After(0.4, function() frame.retry = nil ns.RefreshUI() end)
    end
    -- vendors you have visited that turned out not to sell the item: listed last, with a note
    local ok, rest = {}, {}
    for _, e in ipairs(list) do
        if ns.VendorOutOfStock and ns.VendorOutOfStock(e) then rest[#rest + 1] = e else ok[#ok + 1] = e end
    end
    for _, e in ipairs(rest) do ok[#ok + 1] = e end
    list = ok
    Head(n, "Where to get more", #list > CAP_GET and ("|cffaaaaaa+%d more|r"):format(#list - CAP_GET) or nil) n = n + 1
    if #list == 0 then
        Nothing(n, pending > 0 and "Loading item data from the game... one moment."
            or (checked or 0) == 0 and ("Nothing to check at level %d yet."):format(UnitLevel("player") or 0)
            or ("None of %d known items beat what you're wearing."):format(checked or 0))
        return n
    end
    stride, wrapSub = 34, true
    for i = 1, math.min(#list, CAP_GET) do
        local e = list[i]
        local note = NoteFor(e) .. (e.tooHigh and (" |cffffaa00lvl %d|r"):format(e.tooHigh) or "")
        local src = ("%s: %s"):format(e.how:sub(1, 1):upper() .. e.how:sub(2), e.where)
        if e.note ~= "" then src = src .. " (" .. e.note .. ")" end
        local gone = ns.VendorOutOfStock and ns.VendorOutOfStock(e)
        if gone then
            src = src .. "\n|cffff6060You checked " .. gone .. ": not for sale right now|r"
        elseif e.how == "vendor" and ns.VendorCost then
            local c = ns.VendorCost(e.id)
            src = src .. (c and ("\n|cffffd100Cost: " .. c .. "|r") or "\n|cffaaaaaaCost: unknown until you visit the vendor|r")
        end
        local real = LinkText(e.link)
        Fill(n, e.link, note, src, (real and real ~= e.link) and real or ("|cff%s%s|r"):format("1eff00", e.name)) n = n + 1
    end
    return n - 1
end

local function SecAH()
    local n = 1
    local st = ns.AH
    local avail = ns.AuctionAvailable()
    if avail and not st.ready then ns.AuctionStart() end
    local list = avail and st.ready and not st.running and st.list or nil
    local shown = list and math.min(#list, CAP_AH) or 0
    Head(n, "At the auction house", list and #list > shown and ("|cffaaaaaa+%d more|r"):format(#list - shown) or nil) n = n + 1
    if not avail then
        Nothing(n, "No auction prices yet.", "Open the Auction House and wait for the scan to finish, then come back.") return n
    end
    if not list then
        Nothing(n, ("Checking auction items... %d of %d"):format(st.done or 0, st.total or 0)) return n
    end
    if shown == 0 then
        local detail = st.why and (("Of %d listings: %d need a higher level than %d, %d can't be used by your class or skills, %d are no better than yours, %d aren't gear."):format(st.total or 0, st.why.tooHigh, UnitLevel("player") or 0, st.why.unusable, st.why.noGain, st.why.notGear)) or nil
        Nothing(n, "Nothing for sale in the last scan beats what you're wearing.", detail) return n
    end
    stride, wrapSub = 34, false
    for i = 1, shown do
        local e = list[i]
        local afford = (GetMoney and GetMoney() or 0) >= e.price
        local age = e.time and time and math.max(0, time() - e.time)
        local ageText = age and (age >= 86400 and ("%dd ago"):format(age / 86400) or age >= 3600 and ("%dh ago"):format(age / 3600) or ("%dm ago"):format(age / 60)) or "?"
        local sub = ("%s%s|r  (last scan: %s listed, %s)"):format(afford and "|cffffffff" or "|cffff6060", ns.Money(e.price), tostring(e.n or "?"), ageText)
        Fill(n, e.link, NoteFor(e), sub) n = n + 1
    end
    return n - 1
end

local function SecWorn()
    local n = 1
    local list = ns.EquippedScores()
    Head(n, "What you're wearing") n = n + 1
    stride, wrapSub = ROW_H, false
    for _, e in ipairs(list) do
        if n > 20 then break end
        if e.link then Fill(n, e.link, ("%s  |cffaaaaaa%d pts|r"):format(ns.SLOT_NAMES[e.slot] or "?", math.floor(e.score + 0.5)))
        else Fill(n, nil, ("|cffff6060empty|r %s"):format(ns.SLOT_NAMES[e.slot] or "?")) end
        n = n + 1
    end
    return n - 1
end

local function DrawUpgrades()
    frame.empty:Hide()
    frame.more:SetText("")
    frame.worn:SetChecked(ns.db and ns.db.showWorn and true or false)
    base = 0
    base = base + SecBags()
    base = base + SecGet()
    base = base + SecAH()
    if ns.db and ns.db.showWorn then base = base + SecWorn() end
    local used = base
    base = 0
    SetListH(math.max(usedH, 5 * ROW_H), 22)    -- +22: the filter row sits at the bottom
    frame.srcFilter:Show()
    return used
end

local combatDirty
function ns.RefreshUI()
    if not frame or not frame:IsShown() then return end
    if InCombatLockdown and InCombatLockdown() then
        combatDirty = true      -- redo after the fight
        if frame.empty then
            frame.empty:SetWidth(WIDTH - 40)
            frame.empty:SetText("In combat. The list fills in when the fight ends.")
            frame.empty:Show()
        end
        return
    end
    local key = tab .. "|" .. extraSub
    if key ~= lastKey then lastKey = key if scroll then scroll:SetVerticalScroll(0) end end
    for _, r in ipairs(rows) do r:Hide() end
    stride = ROW_H
    wrapSub = false
    usedH = 0
    frame.empty:SetWidth(WIDTH - 40)
    local spec = ns.Spec()
    local class = ns.Class()
    if not spec then
        frame.info:SetText("Gearhawk has no weights for your class.")
        frame.specBtn:Hide()
        return
    end
    frame.specBtn:Show()
    frame.specBtn.text:SetText(spec.name)
    frame.info:SetText(("%s |cffaaaaaa(%s)|r   level %d"):format(class:sub(1, 1) .. class:sub(2):lower(), spec.role, UnitLevel("player") or 0))
    for k, b in pairs(frame.tabs) do b:SetEnabled(k ~= tab) end
    frame.sub:SetShown(tab == "extra")
    if tab == "extra" then
        for k, b in pairs(frame.subBtns) do b:SetEnabled(k ~= extraSub) end
        if extraSub == "prof" then DrawProf() else DrawEnh() end
        return
    end
    DrawUpgrades()
end

local function Build()
    frame = ns.WinLook.NewWindow("GearhawkFrame")
    frame:SetSize(WIDTH, 300)
    if ns.WinLook then ns.WinLook.Attach("main", frame) end
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetToplevel(true)
    if frame.TitleText then frame.TitleText:SetText("Gearhawk") end
    if frame.title then frame.title:SetText("Gearhawk") end
    frame.info = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.info:SetPoint("TOPLEFT", 16, -34)
    -- spec drop-down: a button that opens a list of every spec for the class.
    -- Built by hand (no UIDropDownMenu) so nothing taints the game's menus.
    frame.specBtn = Button(frame, "", 150, function() frame.menu:SetShown(not frame.menu:IsShown()) end)
    frame.specBtn:SetPoint("TOPRIGHT", -14, -32)
    frame.specBtn.text = frame.specBtn:GetFontString() or frame.specBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.specBtn.arrow = frame.specBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.specBtn.arrow:SetPoint("RIGHT", -8, 0)
    frame.specBtn.arrow:SetText("v")
    local menu = CreateFrame("Frame", nil, frame)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPRIGHT", frame.specBtn, "BOTTOMRIGHT", 0, 0)
    menu:SetWidth(190)
    menu.bg = menu:CreateTexture(nil, "BACKGROUND")
    menu.bg:SetAllPoints()
    menu.bg:SetColorTexture(0.05, 0.05, 0.08, 0.97)
    menu.items = {}
    menu:Hide()
    frame.menu = menu
    function menu.Populate()
        local list = ns.Weights[ns.Class()] or {}
        local cur = ns.SpecIndex()
        for i, sp in ipairs(list) do
            local b = menu.items[i]
            if not b then
                b = CreateFrame("Button", nil, menu)
                b:SetSize(190, 22)
                b:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
                b.t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                b.t:SetPoint("LEFT", 8, 0)
                b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
                b:SetScript("OnClick", function(self)
                    menu:Hide()
                    ns.SetSpec(self.idx)
                end)
                menu.items[i] = b
            end
            b.idx = i
            b.t:SetText((i == cur and "|cffffd100" or "") .. sp.name .. " |cff999999(" .. sp.role .. ")|r")
            b:Show()
        end
        for i = #list + 1, #menu.items do menu.items[i]:Hide() end
        menu:SetHeight(math.max(22, #list * 22))
    end
    menu:SetScript("OnShow", menu.Populate)
    frame.tabs = {}
    local x = 14
    for _, t in ipairs({ { "up", "Upgrades", 110 }, { "extra", "Enhancements", 110 }, { "bis", "Best in slot", 110 } }) do
        local b = Button(frame, t[2], t[3], function()
            if t[1] == "bis" then if ns.ToggleBis then ns.ToggleBis() end return end    -- opens its own window
            tab = t[1] ns.RefreshUI()
        end)
        b:SetPoint("TOPLEFT", x, -58)
        frame.tabs[t[1]] = b
        x = x + t[3] + 2
    end
    -- Enhancements shows one list at a time
    frame.sub = CreateFrame("Frame", nil, frame)
    frame.sub:SetSize(180, 22)
    frame.sub:SetPoint("TOPRIGHT", -14, -58)
    frame.subBtns = {}
    local sx = 0
    for _, t in ipairs({ { "enh", "Enchants", 84 }, { "prof", "Professions", 92 } }) do
        local b = Button(frame.sub, t[2], t[3], function() extraSub = t[1] ns.RefreshUI() end)
        b:SetPoint("LEFT", sx, 0)
        frame.subBtns[t[1]] = b
        sx = sx + t[3] + 2
    end
    frame.sub:Hide()
    -- Upgrades: which kinds of source this character wants to see in the list
    frame.srcFilter = CreateFrame("Frame", nil, frame)
    frame.srcFilter:SetSize(WIDTH - 28, 20)
    frame.srcFilter:SetPoint("BOTTOMLEFT", 14, 30)
    frame.srcFilter.boxes = {}
    local fx = 0
    for _, k in ipairs({ { "quest", "Quest" }, { "dungeon", "Dungeon" }, { "battleground", "Battleground" }, { "vendor", "Vendor" } }) do
        local cb = CreateFrame("CheckButton", nil, frame.srcFilter, "UICheckButtonTemplate")
        cb:SetSize(22, 22)
        cb:SetPoint("LEFT", fx, 0)
        cb.kind = k[1]
        local fs = cb.Text or cb.text or cb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetText(k[2])
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", cb, "RIGHT", 0, 1)
        cb.label = fs
        cb:SetScript("OnClick", function(self)
            ns.SetSourceOn(self.kind, self:GetChecked() and true or false)
            ns.cache = {}
            ns.RefreshUI()
        end)
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("Show " .. self.label:GetText():lower() .. " gear in What to get", 1, 1, 1)
            GameTooltip:AddLine("Saved for this character only.", 0.7, 0.7, 0.7)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", GameTooltip_Hide)
        frame.srcFilter.boxes[#frame.srcFilter.boxes + 1] = cb
        fx = fx + 28 + math.max(40, (fs:GetStringWidth() or 40))
    end
    do
        local cb = CreateFrame("CheckButton", nil, frame.srcFilter, "UICheckButtonTemplate")
        cb:SetSize(22, 22)
        cb:SetPoint("LEFT", fx, 0)
        local fs = cb.Text or cb.text or cb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetText("Equipped")
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", cb, "RIGHT", 0, 1)
        cb:SetScript("OnClick", function(self)
            if ns.db then ns.db.showWorn = self:GetChecked() and true or false end
            ns.RefreshUI()
        end)
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("Also list what you are wearing, with a score for each slot", 1, 1, 1)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", GameTooltip_Hide)
        frame.worn = cb
    end
    frame.srcFilter:Hide()
    scroll = CreateFrame("ScrollFrame", "GearhawkListScroll", frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -TOP)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, bottomPad)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(WIDTH - 48, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0
        local v = (self:GetVerticalScroll() or 0) - delta * ROW_H * 3
        self:SetVerticalScroll(math.max(0, math.min(range, v)))
    end)
    frame.empty = frame:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    frame.empty:SetPoint("TOP", 0, -TOP - 30)
    frame.more = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.more:SetPoint("BOTTOMLEFT", 16, 12)
    local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("BOTTOMRIGHT", -16, 12)
    hint:SetText("Hover an item for details")
    frame:SetScript("OnHide", function() menu:Hide() end)
    frame:SetScript("OnShow", function() ns.cache = {} ns.srcTries = {} frame.retries = 0 ns.RefreshUI() end)
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_ENABLED" then
            if combatDirty then combatDirty = nil ns.cache = {} ns.RefreshUI() end
            return
        end
        if event == "GET_ITEM_INFO_RECEIVED" then
            if tab == "bis" or not frame:IsShown() or frame.pend then return end
            frame.pend = true      -- one refresh for a burst of item data
            C_Timer.After(0.5, function() frame.pend = nil ns.RefreshUI() end)
            return
        end
        ns.cache = {}
        ns.srcTries = {} frame.retries = 0
        -- only a change to what you wear (or your level) changes the auction answer; bag shuffles don't
        if event ~= "BAG_UPDATE_DELAYED" and ns.AuctionDirty then ns.AuctionDirty() end
        ns.RefreshUI()
    end)
    table.insert(UISpecialFrames, "GearhawkFrame")
    frame:Hide()   -- a new frame starts shown; without this the first minimap click built it and then hid it
end

function ns.ToggleUI()
    if not frame then Build() end
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

function ns.OpenTab(t)
    if not frame then Build() end
    -- the older tab names still work
    if t == "bags" or t == "worn" or t == "src" or t == "ah" then t = "up"
    elseif t == "prof" or t == "enh" then extraSub = t t = "extra" end
    tab = t
    frame:Show()
    ns.RefreshUI()
end
