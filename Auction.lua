local _, ns = ...

local function Loaded(name)
    local f = (_G.C_AddOns and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
    if not f then return false end
    local ok, v = pcall(f, name)
    return ok and v and true or false
end

-- Gear you could buy right now. Prices come from the last full Auction House scan that
-- another installed add-on saved (if any); every equippable item in it is read from its real tooltip and scored
-- against what you wear, exactly like the bag upgrades.
local state = { running = false, ready = false, done = 0, total = 0, list = {}, newest = nil }
ns.AH = state

-- The shared price scan. Prices are asked for through its public price source, never read from its saved data, so
-- every window agrees on the same numbers and the same scan time. { [itemID] = { min = last scan price, n = listings, time } }
local function Source() local a = _G.ProfiteerAPI if type(a) == "table" and a.ForEach and a.Price then return a end end
local function Prices()
    local api = Source()
    if not api then return nil end
    local out, any = {}, false
    api.ForEach(function(id, copper, when, listings)
        out[id] = { min = copper, n = listings, time = when }
        any = true
    end, "last")
    return any and out or nil
end

-- Gear read straight from the full Auction House scan (every listing with its real item link,
-- random suffix and all), saved in GearhawkDB.ah = { time, items = { ["item:..."] = { p = lowest buyout, n = listings } } }
local function Saved()
    local ah = ns.db and ns.db.ah
    if ah and type(ah.items) == "table" and next(ah.items) then return ah end
end

function ns.AuctionAvailable()
    if Saved() then return true end
    local api = Source()
    return api ~= nil and api.Any ~= nil and api.Any() or false
end

local ingest
local function IngestStep()
    local C = _G.C_AuctionHouse
    local g = ingest
    if not g or not C then return end
    local last = math.min(g.i + 399, g.n - 1)
    for i = g.i, last do
        local ok = pcall(function()
            local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id = C.GetReplicateItemInfo(i)
            if not id or not buyout or buyout <= 0 then return end
            local link = C.GetReplicateItemLink and C.GetReplicateItemLink(i)
            local str = type(link) == "string" and link:match("(item:[^|]+)") or ("item:" .. id)
            if g.seen[str] == false then return end
            if g.seen[str] == nil then
                local loc = ns.EquipLoc(str)
                if not loc or not ns.SlotsFor(loc) then g.seen[str] = false return end
                g.seen[str] = true
            end
            local unit = buyout / math.max(1, count or 1)
            local e = g.items[str]
            if not e then g.items[str] = { p = unit, n = 1 }
            else e.n = e.n + 1 if unit < e.p then e.p = unit end end
        end)
        if not ok then g.errors = (g.errors or 0) + 1 end
    end
    g.i = last + 1
    if g.i >= g.n then
        -- only restart the check when the listings actually changed; an unchanged re-scan must not wipe the results
        local function Sig(items) local n, sum = 0, 0 for k, e in pairs(items or {}) do n = n + 1 sum = sum + (e.p or 0) + (e.n or 0) end return n .. ":" .. sum end
        local same = ns.db.ah and Sig(ns.db.ah.items) == Sig(g.items)
        ns.db.ah = { time = time and time() or 0, items = g.items }
        ingest = nil
        state.lastIngest = GetTime and GetTime() or 0
        if not (same and state.ready) then ns.AuctionDirty() end
        if ns.RefreshUI then ns.RefreshUI() end
    else
        C_Timer.After(0.02, IngestStep)
    end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
ev:SetScript("OnEvent", function()
    local C = _G.C_AuctionHouse
    if not C or not C.GetNumReplicateItems or ingest then return end
    if state.lastIngest and GetTime and GetTime() - state.lastIngest < 120 then return end   -- one read per scan, not a loop
    local n = C.GetNumReplicateItems() or 0
    if n == 0 then return end
    -- if Profiteer is loaded it reads this same list and saves it; do not read it twice
    if Source() then
        return
    end
    ingest = { i = 0, n = n, items = {}, seen = {} }
    C_Timer.After(0.5, IngestStep)
end)

-- call when anything that changes the answer happens (gear, level, spec)
function ns.AuctionDirty()
    state.ready = false
    state.running = false                 -- abandons any check in progress; the tab starts a fresh one
    state.gen = (state.gen or 0) + 1
end

local BATCH = 60

local function Finish()
    local out = {}
    for _, r in pairs(state.found) do out[#out + 1] = r end
    table.sort(out, function(a, b)
        if a.gain ~= b.gain then return a.gain > b.gain end
        return a.price < b.price
    end)
    state.list = ns.BestPerSlot(out)
    state.running, state.ready = false, true
    if ns.RefreshUI then ns.RefreshUI() end
end

local function StepBody()
    local ids, level = state.ids, UnitLevel("player") or 1
    local last = math.min(state.i + BATCH - 1, #ids)
    for k = state.i, last do
        local id = ids[k]
        local p = state.prices[id]
        local link = state.links and id or ("item:" .. id)
        local ok, err = pcall(function()
            local loc = ns.EquipLoc(link)
            if loc and ns.SlotsFor(loc) then
                local r = ns.Compare(link)
                local why = state.why
                if r == nil then
                    state.pend[#state.pend + 1] = id          -- item data not loaded yet
                elseif r.isWorn then why.worn = why.worn + 1
                elseif r.unusable then why.unusable = why.unusable + 1
                elseif r.tooHigh then why.tooHigh = why.tooHigh + 1
                elseif r.empty or (r.gain and r.gain >= (ns.db.minGain or 3)) then
                    if r.empty then r.gain = 1000 + (r.score or 0) end
                    r.link, r.id, r.price, r.n, r.time = link, id, p.min, p.n, p.time
                    state.found[id] = r
                else why.noGain = why.noGain + 1 end
            else
                state.why.notGear = state.why.notGear + 1
            end
        end)
        if not ok then
            state.errors = (state.errors or 0) + 1
            state.lastError = tostring(err)
        end
    end
    state.i, state.done = last + 1, last
    if state.i > #ids then
        if #state.pend > 0 and state.pass < 3 then
            state.pass = state.pass + 1
            state.ids, state.i, state.pend = state.pend, 1, {}
            state.wait = true                             -- give the game time to send item data
        else
            Finish()
        end
        return
    end
end

local Step
local function Tick()
    state.tick = GetTime and GetTime() or 0
    local gen = state.gen
    local ok, err = pcall(StepBody)
    if not ok then
        -- never let one failure freeze the check: note it and move on to the next batch
        state.errors = (state.errors or 0) + 1
        state.lastError = tostring(err)
        state.i = (state.i or 1) + BATCH
        state.done = math.min(state.i - 1, #state.ids)
        if state.i > #state.ids then
            if state.running then Finish() end
            return
        end
    end
    if not state.running or state.gen ~= gen then return end
    if state.ready then return end
    pcall(function() if ns.RefreshUI then ns.RefreshUI() end end)
    local delay = 0.03
    if state.wait then state.wait, delay = nil, 1.2 end
    C_Timer.After(delay, function() if state.gen == gen then Step() end end)
end
Step = function()
    if not state.running then return end
    Tick()
end

function ns.AuctionStart()
    if state.running and GetTime and (GetTime() - (state.tick or 0)) < 5 then return end
    state.gen = (state.gen or 0) + 1
    local ids, newest = {}, nil
    local prices
    local saved = Saved()
    -- When Profiteer is loaded and scanned more recently than Gearhawk last read the list, use its prices so the
    -- two add-ons share one Auction House scan. Gearhawk never asks the game for a scan itself, so it never
    -- uses up one of the limited scan updates.
    if saved then
        local pr = Prices()
        local pt
        for _, p in pairs(pr or {}) do
            if type(p) == "table" and p.time and (not pt or p.time > pt) then pt = p.time end
        end
        if pt and pt > (saved.time or 0) then saved = nil end
    end
    if saved then
        -- real listings with their links: random-suffix items ("of Frozen Wrath") are read correctly
        prices = {}
        for str, e in pairs(saved.items) do
            prices[str] = { min = e.p, n = e.n, time = saved.time }
            ids[#ids + 1] = str
        end
        newest = saved.time
        state.links = true
    else
        prices = Prices()
        if not prices then return end
        state.links = false
        for id, p in pairs(prices) do
            if type(id) == "number" and type(p) == "table" and p.min and p.min > 0 then
                ids[#ids + 1] = id
                if p.time and (not newest or p.time > newest) then newest = p.time end
            end
        end
    end
    table.sort(ids, function(x, y) return tostring(x) < tostring(y) end)
    state.errors, state.lastError = 0, nil
    state.prices, state.ids, state.i, state.total, state.done = prices, ids, 1, #ids, 0
    state.found, state.pend, state.pass, state.newest = {}, {}, 0, newest
    state.why = { worn = 0, unusable = 0, tooHigh = 0, noGain = 0, notGear = 0 }
    state.running, state.ready = true, false
    Step()
end
