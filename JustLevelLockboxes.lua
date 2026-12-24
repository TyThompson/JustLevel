-- Lockbox markers for the open Lockpicking guide.
-- Pins come from QuestieDB object spawns, plus built-in finds QuestieDB
-- does not list. Questie itself is optional and is not used. Markers stay
-- up for the whole time that guide is open, including after the listed
-- steps move past those chests, and clear when it closes.
-- They stay on the ground: the minimap uses the live player pin, and
-- the world map places each spawn on the open map. After this player loots a
-- box, that dot hides until shortly before the box should respawn. A lockbox
-- this player loots away from a known pin is saved on that character.
--
-- Difficulty colors follow the Zoram Strand Waterlogged Footlocker bands
-- (Wowpedia Footlocker; Ty, 2026-12-20): red below the lock, orange from the
-- lock through 24 above, yellow from 25 above, green from 50 above, grey from
-- 80 above. A shore chest that opens at 70 is orange 70-94, yellow 95-119,
-- green 120-149, and grey at 150. A chest with its own published bands uses
-- those instead.

JustLevel = JustLevel or {}

local wipe = wipe or function(t)
    for key in pairs(t) do
        t[key] = nil
    end
    return t
end

local idsByName = {
    ["Practice Lockbox"] = { 178244 },
    ["Buccaneer's Strongbox"] = { 123330 },
    ["Waterlogged Footlocker"] = { 179487, 179489 },
    ["Battered Footlocker"] = { 179486, 179488, 179490 },
    ["Dented Footlocker"] = { 179492, 179494, 179496 },
}

-- Lock skills for the chests this guide draws.
-- Shore Waterlogged 179487 opens at 70. Underwater 179489 opens at 110.
-- Desolace Waterlogged 179491 opens at 150 and is not on this guide's steps.
-- Battered 179486 and 179488 open at 110. 179490 opens at 150.
-- 179486 and 179488 are different chests that share a name.
-- Starter practice boxes open at 1. Forever footlocker tooltips can still
-- say Lockpicking 1; that line is not the chest's lock.
local lockSkill = {
    [178244] = 1,
    [123330] = 1,
    [179487] = 70,
    [179489] = 110,
    [179486] = 110,
    [179488] = 110,
    [179490] = 150,
    [179492] = 175,
    [179494] = 200,
    [179496] = 225,
}

-- Respawn seconds. QuestieDB object rows have no timer. thott.bot Forever
-- pages list locations and lock skill, not respawn. Warcraft Hub Forever
-- object pages (checked 2026-12-20) list 10s for Practice Lockbox and
-- Buccaneer's Strongbox, and 5m for these footlockers. Classic Era Keldurn
-- lists the same 10s / 5 minutes. This addon is trying 8 minutes (480s)
-- on those footlockers. A Classic snapshot on WoW Forever Friends
-- lists Practice Lockbox at 5s and is marked unverified for Forever.
local respawnSeconds = {
    [178244] = 10,
    [123330] = 10,
    [179487] = 480,
    [179489] = 480,
    [179486] = 480,
    [179488] = 480,
    [179490] = 480,
    [179492] = 480,
    [179494] = 480,
    [179496] = 480,
}
-- Lead before the listed respawn. Not a sourced game value: 2s on a 10s
-- box, 15s on an 8 minute box, so the dot returns shortly before the chest.
local function leadSeconds(respawn)
    if type(respawn) ~= "number" then
        return 15
    end
    if respawn <= 10 then
        return 2
    end
    return 15
end

-- Standing at a chest is about 5 yards. 12 yards still matches that pin when
-- the Questie coordinate is a little off the live chest. Loot uses a wider
-- ring: the Questie pin can sit farther from the chest the rogue opened.
local MATCH_YARDS = 12
local LOOT_YARDS = 40
local TOOLTIP_FRESH = 8
-- Forever Pick Lock is spell 633. Classic used 1804; accept that id too.
local PICK_LOCK = 633
local PICK_LOCK_CLASSIC = 1804
-- MapCanvas pins start at frame level 2000. A world-map dot below that can
-- sit under the map art.
local WORLD_DOT_LEVEL = 2500
-- Minimap dots stay 12. World map dots are about 30% smaller than the old 16.
local MINIMAP_DOT = 12
local WORLD_DOT = 11.2
-- Shown when a world-map pin's chest name is secret or otherwise unreadable.
local HOVER_FALLBACK = "Lockbox"
local unit

local BAND = {
    red = { 1, 0.1, 0.1 },
    orange = { 1, 0.5, 0.25 },
    yellow = { 1, 1, 0 },
    green = { 0.25, 0.75, 0.25 },
    grey = { 0.5, 0.5, 0.5 },
}

local OUTDOOR_RADIUS = { [0] = 233.333, [1] = 200, [2] = 166.667, [3] = 133.333, [4] = 100, [5] = 66.667 }
local INDOOR_RADIUS = { [0] = 150, [1] = 120, [2] = 90, [3] = 60, [4] = 40, [5] = 25 }
-- Alpha circle. Drawn as the texture itself so a scaled world-map canvas
-- still shows the dot. A mask on that canvas can wipe the fill out.
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local OUTLINE = { 0.06, 0.04, 0.03 }
local RIM = { 0.96, 0.86, 0.52 }

local pins = {}
local dots = {}
local mapDots = {}
local driver
local active = false
local accum = 0
local POLL = 0.05
local mapHooked = false
local tipHooked = false
local lastLockName
local lastLockId
local lastLockRequired
local lastLockAt = 0
-- Lock the game tooltip reported for a chest, keyed by that pin. QuestieDB
-- has no lock field, and both Zoram Waterlogged Footlockers share a name.
-- Shore 179487 opens at 70. The deeper chest 179489 opens at 110.
-- A known chest keeps that lock even when the tooltip says Lockpicking 1.
local observedLocks = {}
local lootPending = false
local lootMoney
local lastPickAt = 0
local pickOpen = false
local lastWant
local collectWait
local ensureDriver
local noteObservedLock
local freshLock
local idByName = {}
for name, ids in pairs(idsByName) do
    for i = 1, #ids do
        idByName[ids[i]] = name
    end
end

local function clock()
    if type(GetTime) == "function" then
        local ok, now = pcall(GetTime)
        if ok and type(now) == "number" then
            return now
        end
    end
    return 0
end

local function wallNow()
    if type(time) == "function" then
        local ok, now = pcall(time)
        if ok and type(now) == "number" then
            return now
        end
    end
    return clock()
end

-- Forever secret values cannot be compared, concatenated, or used as table
-- keys. canaccessvalue / issecretvalue decide that before any lookup.
local function readable(value)
    if value == nil then
        return false
    end
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if not ok or secret then
            return false
        end
    end
    if type(canaccessvalue) == "function" then
        local ok, allowed = pcall(canaccessvalue, value)
        if not ok or not allowed then
            return false
        end
    end
    return true
end

local function plainString(value)
    if not readable(value) then
        return nil
    end
    local ok, text = pcall(function()
        if type(value) ~= "string" or value == "" then
            return nil
        end
        return value
    end)
    if ok then
        return text
    end
    return nil
end

local function plainNumber(value)
    if value == nil or not readable(value) then
        return nil
    end
    local ok, number = pcall(tonumber, value)
    if ok and type(number) == "number" then
        return number
    end
    return nil
end

local function accessibleTable(value)
    if type(value) ~= "table" then
        return false
    end
    if type(canaccesstable) == "function" then
        local ok, allowed = pcall(canaccesstable, value)
        if not ok or not allowed then
            return false
        end
    end
    return true
end

local function knownLockName(name)
    name = plainString(name)
    if name and idsByName[name] then
        return name
    end
    return nil
end

local function playerKey()
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, "player")
        guid = ok and plainString(guid) or nil
        if guid then
            return guid
        end
    end
    if not UnitName then
        return nil
    end
    local okName, rawName = pcall(UnitName, "player")
    local name = okName and plainString(rawName) or nil
    if not name then
        return nil
    end
    local realm = ""
    if GetRealmName then
        local okRealm, rawRealm = pcall(GetRealmName)
        realm = okRealm and plainString(rawRealm) or ""
    end
    return name .. "-" .. realm
end

-- Finds and hide timers live on this character's JustLevelDB record.
-- A missing character key falls back to the account table so a test or a
-- login that has not bound yet still keeps the spot.
local function playerStore()
    if type(JustLevelDB) ~= "table" then
        JustLevelDB = {}
    end
    local key = playerKey()
    if type(key) ~= "string" or key == "" then
        return JustLevelDB
    end
    if type(JustLevelDB.characters) ~= "table" then
        JustLevelDB.characters = {}
    end
    local record = JustLevelDB.characters[key]
    if type(record) ~= "table" then
        record = {}
        JustLevelDB.characters[key] = record
    end
    return record
end

local function findList()
    local store = playerStore()
    if type(store.lockboxFinds) ~= "table" then
        store.lockboxFinds = {}
    end
    return store.lockboxFinds
end

local function hiddenList()
    local store = playerStore()
    if type(store.lockboxHidden) ~= "table" then
        store.lockboxHidden = {}
    end
    return store.lockboxHidden
end

-- Shore Waterlogged Footlockers found on Zoram Strand that QuestieDB 1.1.15
-- does not list. Every character sees these while the Lockpicking guide is
-- open. A pin already within MATCH_YARDS of a Questie spawn is left out.
local extraSpawns = {
    [179487] = {
        { map = 1440, x = 0.1372054219245911, y = 0.2468168139457703 },
        { map = 1440, x = 0.1238895654678345, y = 0.2570281028747559 },
        { map = 1440, x = 0.117209792137146, y = 0.2586007118225098 },
        { map = 1440, x = 0.1396135687828064, y = 0.2569336891174316 },
        { map = 1440, x = 0.1304914355278015, y = 0.295568585395813 },
        { map = 1440, x = 0.1324605941772461, y = 0.2873328328132629 },
        { map = 1440, x = 0.1091336011886597, y = 0.300667405128479 },
        { map = 1440, x = 0.1190667152404785, y = 0.3016541004180908 },
        { map = 1440, x = 0.131397008895874, y = 0.2616886496543884 },
        { map = 1440, x = 0.1352739334106445, y = 0.2954001426696777 },
    },
}

local function samePin(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    if a.id ~= b.id or a.map ~= b.map then
        return false
    end
    if a.wx and a.wy and b.wx and b.wy then
        local dx = a.wx - b.wx
        local dy = a.wy - b.wy
        return (dx * dx + dy * dy) <= (MATCH_YARDS * MATCH_YARDS)
    end
    local ax, ay = unit(a.x), unit(a.y)
    local bx, by = unit(b.x), unit(b.y)
    if not (ax and ay and bx and by) then
        return false
    end
    local dx = ax - bx
    local dy = ay - by
    return (dx * dx + dy * dy) <= (0.002 * 0.002)
end

local function pinHidden(pin, now)
    local list = hiddenList()
    now = now or wallNow()
    local kept = 0
    local hidden = false
    for i = 1, #list do
        local row = list[i]
        if type(row) == "table" and type(row.showAt) == "number" and row.showAt > now then
            kept = kept + 1
            list[kept] = row
            if samePin(pin, row) then
                hidden = true
            end
        end
    end
    for i = kept + 1, #list do
        list[i] = nil
    end
    return hidden
end

local function hidePin(pin, now)
    if type(pin) ~= "table" then
        return
    end
    if pin.id ~= nil and type(pin.id) ~= "number" then
        return
    end
    now = now or wallNow()
    local respawn = (pin.id and respawnSeconds[pin.id]) or 480
    local showAt = now + math.max(0, respawn - leadSeconds(respawn))
    local list = hiddenList()
    for i = 1, #list do
        local row = list[i]
        if samePin(pin, row) then
            row.showAt = showAt
            row.wx = pin.wx
            row.wy = pin.wy
            return
        end
    end
    list[#list + 1] = {
        id = pin.id,
        map = pin.map,
        x = pin.x,
        y = pin.y,
        wx = pin.wx,
        wy = pin.wy,
        showAt = showAt,
    }
end

-- Current Lockpicking, including skill-pane bonuses. The skill cap is not
-- the rank used for the marker color.
local function skillNow()
    if JustLevelGuides and type(JustLevelGuides.LockpickingSkill) == "function" then
        local ok, skill = pcall(JustLevelGuides.LockpickingSkill)
        skill = ok and plainNumber(skill) or nil
        if skill then
            return skill
        end
    end
    if JustLevelGuides and type(JustLevelGuides.Player) == "function" then
        local ok, player = pcall(JustLevelGuides.Player)
        if ok and type(player) == "table" then
            local skill = plainNumber(player.lockpicking)
            if skill then
                return skill
            end
        end
    end
    return 0
end

-- Wowpedia Footlocker color rows that do not match the Zoram widths.
-- Practice Lockbox and Buccaneer's Strongbox stay on their published
-- 1 / 30 / 55 bands. Dented Footlockers keep published yellow, green, and
-- grey. Waterlogged and Battered chests use the Zoram widths.
local publishedBands = {
    [178244] = { yellow = 30, green = 55, grey = 100 },
    [123330] = { yellow = 30, green = 55, grey = 105 },
    [179492] = { yellow = 200, green = 225, grey = 251 },
    [179494] = { yellow = 225, green = 250, grey = 300 },
    [179496] = { yellow = 250, green = 275, grey = 301 },
}

-- band, r, g, b for a lock against the rogue's Lockpicking skill.
-- objectId selects a published band row when that chest has one.
function JustLevel.LockSkillBand(skill, required, objectId)
    skill = plainNumber(skill) or 0
    required = plainNumber(required) or 1
    objectId = plainNumber(objectId)
    local published = objectId and publishedBands[objectId]
    local yellow = published and published.yellow or (required + 25)
    local green = published and published.green or (required + 50)
    local grey = published and published.grey or (required + 80)
    local band
    if skill < required then
        band = "red"
    elseif skill < yellow then
        band = "orange"
    elseif skill < green then
        band = "yellow"
    elseif skill < grey then
        band = "green"
    else
        band = "grey"
    end
    local color = BAND[band]
    return band, color[1], color[2], color[3]
end

-- While the Lockpicking guide is open, keep every known lockbox. The listed
-- steps can move on, and those chests still belong on the map.
local function wantedIds(_, guide)
    local want = {}
    if guide ~= "lockpicking" then
        return want
    end
    for name, ids in pairs(idsByName) do
        for n = 1, #ids do
            local id = ids[n]
            local known = true
            if JustLevelData and JustLevelData.ObjectName then
                local label = JustLevelData.ObjectName(id)
                if type(label) == "string" and label ~= "" and label ~= name and label ~= ("Object " .. tostring(id)) then
                    known = false
                end
            end
            if known and lockSkill[id] then
                want[id] = lockSkill[id]
            end
        end
    end
    return want
end

local function xyOf(vec)
    if vec == nil or not accessibleTable(vec) then
        return nil
    end
    if vec.GetXY then
        local ok, x, y = pcall(vec.GetXY, vec)
        x, y = plainNumber(x), plainNumber(y)
        if ok and x and y then
            return x, y
        end
    end
    local x, y = plainNumber(vec.x or vec[1]), plainNumber(vec.y or vec[2])
    if x and y then
        return x, y
    end
    return nil
end

local function worldOf(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos) then
        return nil
    end
    if type(map) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local vec = CreateVector2D and CreateVector2D(x, y) or { x = x, y = y }
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, vec)
    if not ok then
        return nil
    end
    local wx, wy = xyOf(world)
    if not wx then
        return nil
    end
    return wx, wy, continent
end

-- The route keeps a settled pin and ignores a walk until several reads match.
-- Markers have to follow the live position or they slide with the character.
local function playerWorld()
    local spot
    if JustLevelFilter and JustLevelFilter.LivePlayerSpot then
        spot = JustLevelFilter.LivePlayerSpot()
    end
    if type(spot) ~= "table" and JustLevelFilter and JustLevelFilter.PlayerSpot then
        spot = JustLevelFilter.PlayerSpot()
    end
    if type(spot) == "table" and type(spot.wx) == "number" and type(spot.wy) == "number" then
        return spot.wx, spot.wy, spot.continent
    end
    if type(spot) == "table" and spot.map and type(spot.x) == "number" then
        return worldOf(spot.map, spot.x, spot.y)
    end
    return nil
end

local function listedPin(id, place)
    if type(place) ~= "table" then
        return nil
    end
    local wx, wy = worldOf(place.map, place.x, place.y)
    return { id = id, map = place.map, x = place.x, y = place.y, wx = wx, wy = wy }
end

local function alreadyListed(id, extra, places)
    local probe = listedPin(id, extra)
    if not probe then
        return false
    end
    for i = 1, #places do
        local known = listedPin(id, places[i])
        if known and samePin(known, probe) then
            return true
        end
    end
    return false
end

local function spawnsFor(id)
    if not (JustLevelData and JustLevelData.SpawnsFor) then
        return nil
    end
    if JustLevelData.RawSpawns then
        JustLevelData.RawSpawns("object", id, nil, true)
    end
    local places = JustLevelData.SpawnsFor("object", id)
    local extras = extraSpawns[id]
    if type(extras) ~= "table" or #extras == 0 then
        return places
    end
    -- Copy so a QuestieDB memo table is not edited when a built-in find is added.
    local merged = {}
    if type(places) == "table" then
        for i = 1, #places do
            merged[i] = places[i]
        end
    end
    for i = 1, #extras do
        local extra = extras[i]
        if type(extra) == "table" and not alreadyListed(id, extra, merged) then
            merged[#merged + 1] = extra
        end
    end
    return merged
end

local function pinKey(pin)
    if type(pin) ~= "table" then
        return nil
    end
    local x = unit(pin.x) or 0
    local y = unit(pin.y) or 0
    return tostring(pin.id) .. ":" .. tostring(pin.map) .. ":" .. string.format("%.4f", x) .. ":" .. string.format("%.4f", y)
end

-- A known chest keeps its own lock. A tooltip Lockpicking 1 does not replace
-- that lock. Lock 1 is real only for the starter practice boxes.
local function usableLock(required, id, name)
    id = plainNumber(id)
    if id and lockSkill[id] then
        return lockSkill[id]
    end
    required = plainNumber(required)
    if required and required > 1 then
        return required
    end
    name = knownLockName(name)
    if required == 1 and (name == "Practice Lockbox" or name == "Buccaneer's Strongbox") then
        return 1
    end
    return nil
end

local function lockForPin(pin)
    if type(pin) ~= "table" then
        return nil
    end
    if pin.id and lockSkill[pin.id] then
        return lockSkill[pin.id]
    end
    local key = pinKey(pin)
    local observed = key and observedLocks[key]
    local fromObserved = usableLock(observed, pin.id, pin.id and idByName[pin.id])
    if fromObserved then
        return fromObserved
    end
    return usableLock(pin.required, pin.id, pin.id and idByName[pin.id])
end

local function addPin(id, map, x, y, required, skill)
    local wx, wy, continent = worldOf(map, x, y)
    local pin = pins[#pins + 1]
    if not pin then
        pin = {}
        pins[#pins + 1] = pin
    end
    pin.id = id
    pin.map = map
    pin.x = x
    pin.y = y
    pin.required = required
    required = lockForPin(pin) or lockSkill[id] or required
    -- A find whose lock is still unknown stays visible. Lock 1 would paint
    -- that marker green once skill is 50 or more, which is not this chest.
    local band, r, g, b
    if required then
        band, r, g, b = JustLevel.LockSkillBand(skill, required, id)
    else
        r, g, b = RIM[1], RIM[2], RIM[3]
    end
    pin.id = id
    pin.map = map
    pin.x = x
    pin.y = y
    pin.wx = wx
    pin.wy = wy
    pin.continent = continent
    pin.band = band
    pin.r = r
    pin.g = g
    pin.b = b
    pin.required = required
    return pin
end

local function alreadyPinned(probe)
    for i = 1, #pins do
        if samePin(pins[i], probe) then
            return true
        end
    end
    return false
end

local function collect(want)
    wipe(pins)
    local skill = skillNow()
    for id, required in pairs(want) do
        local places = spawnsFor(id)
        if type(places) == "table" then
            for i = 1, #places do
                local place = places[i]
                if type(place) == "table" and type(place.map) == "number" and type(place.x) == "number" and type(place.y) == "number" then
                    addPin(id, place.map, place.x, place.y, required, skill)
                end
            end
        end
    end
    local finds = findList()
    for i = 1, #finds do
        local find = finds[i]
        if type(find) == "table" and type(find.map) == "number" and type(find.x) == "number" and type(find.y) == "number" then
            local id = find.id
            -- A find saved before the chest id or lock could be read still
            -- draws. A known id draws only while this guide wants that chest.
            if (not id) or want[id] then
                local wx, wy = worldOf(find.map, find.x, find.y)
                local probe = { id = id, map = find.map, x = find.x, y = find.y, wx = wx, wy = wy }
                if not alreadyPinned(probe) then
                    addPin(id, find.map, find.x, find.y, find.required or (id and want[id]), skill)
                end
            end
        end
    end
end

local function viewRadius()
    if C_Minimap and C_Minimap.GetViewRadius then
        local ok, yards = pcall(C_Minimap.GetViewRadius)
        if ok and type(yards) == "number" and yards > 0 then
            return yards
        end
    end
    local zoom = 0
    if Minimap and Minimap.GetZoom then
        zoom = tonumber(Minimap:GetZoom()) or 0
    end
    if zoom < 0 then
        zoom = 0
    elseif zoom > 5 then
        zoom = 5
    end
    local indoors = IsIndoors and IsIndoors()
    local table_ = indoors and INDOOR_RADIUS or OUTDOOR_RADIUS
    return table_[zoom] or OUTDOOR_RADIUS[0]
end

local function rotateMinimap()
    local value
    if C_CVar and C_CVar.GetCVar then
        local ok, got = pcall(C_CVar.GetCVar, "rotateMinimap")
        if ok then
            value = got
        end
    elseif GetCVar then
        value = GetCVar("rotateMinimap")
    end
    return value == "1"
end

local function tint(texture, r, g, b)
    if texture and texture.SetVertexColor then
        texture:SetVertexColor(r, g, b, 1)
    end
end

local function paintRound(frame, r, g, b)
    tint(frame.texture, r, g, b)
end

local function circleLayer(frame, size, subLevel, r, g, b)
    if not frame.CreateTexture then
        return nil
    end
    local texture = frame:CreateTexture(nil, "OVERLAY", nil, subLevel)
    if not texture then
        return nil
    end
    if texture.SetTexture then
        texture:SetTexture(CIRCLE)
    end
    if texture.SetSize then
        texture:SetSize(size, size)
    end
    if texture.SetPoint then
        texture:SetPoint("CENTER", frame, "CENTER")
    end
    tint(texture, r, g, b)
    return texture
end

local function makeRound(parent, size, strata)
    if not (CreateFrame and parent) then
        return nil
    end
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(size, size)
    -- World map pins keep the canvas strata. Forcing MEDIUM would hide them
    -- under the map.
    if strata and frame.SetFrameStrata then
        frame:SetFrameStrata(strata)
    end
    frame.outline = circleLayer(frame, size, 0, OUTLINE[1], OUTLINE[2], OUTLINE[3])
    frame.rim = circleLayer(frame, size - 3, 1, RIM[1], RIM[2], RIM[3])
    frame.texture = circleLayer(frame, size - 6, 2, 1, 1, 1)
    frame.round = frame.texture ~= nil and frame.outline ~= nil
    if frame.EnableMouse then
        frame:EnableMouse(false)
    end
    return frame
end

local function ensureDot(index)
    local dot = dots[index]
    if dot then
        return dot
    end
    if not Minimap then
        return nil
    end
    dot = makeRound(Minimap, MINIMAP_DOT, "MEDIUM")
    if not dot then
        return nil
    end
    dot.surface = "minimap"
    dots[index] = dot
    return dot
end

local function hideList(list)
    for i = 1, #list do
        if list[i] and list[i].Hide then
            list[i]:Hide()
        end
    end
end

-- The lockbox name owns GameTooltip only while that pin is the owner.
-- Paint and map-hide must not clear a flight location or item tooltip.
local hoverOwner

local function tooltipOwnedByLockbox()
    if not GameTooltip then
        return false
    end
    if type(GameTooltip.GetOwner) == "function" then
        local ok, owner = pcall(GameTooltip.GetOwner, GameTooltip)
        if not ok or not owner then
            return false
        end
        if hoverOwner and owner == hoverOwner then
            return true
        end
        for i = 1, #mapDots do
            if mapDots[i] == owner then
                return true
            end
        end
        return false
    end
    return hoverOwner ~= nil
end

local function hideLockboxHover()
    if not tooltipOwnedByLockbox() then
        hoverOwner = nil
        return
    end
    hoverOwner = nil
    if GameTooltip.Hide then
        pcall(GameTooltip.Hide, GameTooltip)
    end
end

local function hideDots()
    hideList(dots)
    hideList(mapDots)
    hideLockboxHover()
end

-- World-map hover name. A known chest uses the lockbox table. A live
-- ObjectName is used only when that table has no readable name. Secret or
-- unreadable names show Lockbox and are never printed raw.
local function pinHoverName(dot)
    local id = plainNumber(dot and dot.objectId)
    local name = id and plainString(idByName[id]) or nil
    if not name and id and JustLevelData and type(JustLevelData.ObjectName) == "function" then
        local ok, raw = pcall(JustLevelData.ObjectName, id)
        name = ok and plainString(raw) or nil
        if name and name == ("Object " .. tostring(id)) then
            name = nil
        end
    end
    return name or HOVER_FALLBACK
end

local function showLockboxHover(self)
    if not (GameTooltip and self) then
        return
    end
    local label = pinHoverName(self)
    hoverOwner = self
    local ok = pcall(function()
        if GameTooltip.SetOwner then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        end
        if GameTooltip.SetText then
            GameTooltip:SetText(label, 1, 1, 1)
        end
        if GameTooltip.Show then
            GameTooltip:Show()
        end
    end)
    if not ok then
        hideLockboxHover()
    end
end

-- World map pins take mouse motion for the name. Clicks stay off so the map
-- underneath still receives them. Minimap pins stay mouse-disabled.
local function armWorldHover(dot)
    if not dot or dot.hoverArmed then
        return
    end
    dot.hoverArmed = true
    if dot.EnableMouseMotion then
        pcall(dot.EnableMouseMotion, dot, true)
        if dot.SetMouseClickEnabled then
            pcall(dot.SetMouseClickEnabled, dot, false)
        end
    elseif dot.EnableMouse then
        pcall(dot.EnableMouse, dot, true)
    end
    if dot.SetScript then
        dot:SetScript("OnEnter", showLockboxHover)
        dot:SetScript("OnLeave", hideLockboxHover)
        dot:SetScript("OnHide", hideLockboxHover)
    end
end

unit = function(n)
    n = plainNumber(n)
    if not n then
        return nil
    end
    if n > 1 then
        n = n / 100
    end
    return n
end

local function mapShown(map)
    if not map then
        return false
    end
    if map.IsShown then
        local ok, shown = pcall(map.IsShown, map)
        if ok and shown then
            return true
        end
    end
    if map.IsVisible then
        local ok, visible = pcall(map.IsVisible, map)
        if ok and visible then
            return true
        end
    end
    return false
end

local function mapCanvas()
    local map = WorldMapFrame
    if not mapShown(map) then
        return nil
    end
    local canvas
    if type(map.GetCanvas) == "function" then
        local ok, got = pcall(map.GetCanvas, map)
        if ok then
            canvas = got
        end
    end
    local scroll = map.ScrollContainer
    if not canvas and accessibleTable(scroll) then
        canvas = scroll.Child
        if not canvas and scroll.GetScrollChild then
            local ok, child = pcall(scroll.GetScrollChild, scroll)
            if ok then
                canvas = child
            end
        end
    end
    local mapId
    if type(map.GetMapID) == "function" then
        local ok, id = pcall(map.GetMapID, map)
        if ok then
            mapId = plainNumber(id)
        end
    end
    mapId = mapId or plainNumber(map.mapID)
    if not mapId and C_Map and C_Map.GetBestMapForUnit then
        local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
        if ok then
            mapId = plainNumber(id)
        end
    end
    if not (canvas and canvas.GetWidth and mapId) then
        return nil
    end
    return canvas, mapId
end

-- Place a spawn on whatever map is open: the zone itself, or a parent map
-- such as the continent. World yards are preferred so a Questie area id that
-- does not match the open map still lands on the right spot.
local function mapPoint(pin, mapId)
    mapId = plainNumber(mapId)
    if not mapId then
        return nil
    end
    local continent = plainNumber(pin.continent)
    local wx, wy = plainNumber(pin.wx), plainNumber(pin.wy)
    if C_Map and C_Map.GetMapPosFromWorldPos and continent and wx and wy then
        local vec = CreateVector2D and CreateVector2D(wx, wy) or { x = wx, y = wy }
        local ok, uiMap, pos = pcall(C_Map.GetMapPosFromWorldPos, continent, vec, mapId)
        uiMap = plainNumber(uiMap)
        if ok and (uiMap == nil or uiMap == mapId) then
            local x, y = xyOf(pos)
            x, y = unit(x), unit(y)
            if x and y then
                return x, y
            end
        end
    end
    if plainNumber(pin.map) == mapId then
        return unit(pin.x), unit(pin.y)
    end
    if C_Map and C_Map.GetMapRectOnMap and pin.map and pin.x and pin.y then
        local ok, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, pin.map, mapId)
        minX, maxX = plainNumber(minX), plainNumber(maxX)
        minY, maxY = plainNumber(minY), plainNumber(maxY)
        if ok and minX and maxX and minY and maxY and maxX > minX and maxY > minY then
            local px, py = unit(pin.x), unit(pin.y)
            if px and py then
                return minX + px * (maxX - minX), minY + py * (maxY - minY)
            end
        end
    end
    return nil
end

local function raiseMapDot(dot, canvas)
    if not (dot and dot.SetFrameLevel) then
        return
    end
    local level = WORLD_DOT_LEVEL
    if canvas and canvas.GetFrameLevel then
        local ok, canvasLevel = pcall(canvas.GetFrameLevel, canvas)
        canvasLevel = ok and plainNumber(canvasLevel)
        if canvasLevel and canvasLevel + 50 > level then
            level = canvasLevel + 50
        end
    end
    dot:SetFrameLevel(level)
    dot.level = level
end

local function ensureMapDot(index, canvas)
    local dot = mapDots[index]
    if dot then
        if dot.SetParent and canvas then
            dot:SetParent(canvas)
        end
        raiseMapDot(dot, canvas)
        return dot
    end
    dot = makeRound(canvas, WORLD_DOT)
    if not dot then
        return nil
    end
    dot.surface = "world"
    raiseMapDot(dot, canvas)
    armWorldHover(dot)
    if dot.SetFrameStrata and canvas.GetFrameStrata then
        local ok, strata = pcall(canvas.GetFrameStrata, canvas)
        if ok and strata then
            dot:SetFrameStrata(strata)
        end
    end
    mapDots[index] = dot
    return dot
end

local function paintWorld()
    if not active then
        hideList(mapDots)
        hideLockboxHover()
        return
    end
    local canvas, mapId = mapCanvas()
    if not canvas then
        hideList(mapDots)
        hideLockboxHover()
        return
    end
    local width = plainNumber(canvas:GetWidth()) or 0
    local height = (canvas.GetHeight and plainNumber(canvas:GetHeight())) or width
    if width <= 0 or height <= 0 then
        hideList(mapDots)
        hideLockboxHover()
        return
    end
    local shown = 0
    local skill = skillNow()
    local now = wallNow()
    for i = 1, #pins do
        local pin = pins[i]
        local placed, x, y = pcall(mapPoint, pin, mapId)
        if not placed then
            x, y = nil, nil
        end
        if not pinHidden(pin, now) and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
            shown = shown + 1
            local dot = ensureMapDot(shown, canvas)
            if dot then
                armWorldHover(dot)
                local required = lockForPin(pin)
                local band, r, g, b
                if required then
                    band, r, g, b = JustLevel.LockSkillBand(skill, required, pin.id)
                else
                    r, g, b = RIM[1], RIM[2], RIM[3]
                end
                pin.required = required
                pin.band, pin.r, pin.g, pin.b = band, r, g, b
                if dot.ClearAllPoints then
                    dot:ClearAllPoints()
                end
                dot:SetPoint("CENTER", canvas, "TOPLEFT", x * width, -y * height)
                paintRound(dot, r, g, b)
                dot.band = band
                dot.objectId = pin.id
                dot.mapX = x
                dot.mapY = y
                dot:Show()
            end
        end
    end
    for i = shown + 1, #mapDots do
        if mapDots[i] and mapDots[i].Hide then
            mapDots[i]:Hide()
        end
    end
end

local function paintMinimap()
    if not active then
        hideList(dots)
        return
    end
    if not (Minimap and Minimap.GetWidth) then
        return
    end
    local px, py, continent = playerWorld()
    if not px then
        hideList(dots)
        return
    end
    local radius = viewRadius()
    local width = Minimap:GetWidth() or 140
    local height = (Minimap.GetHeight and Minimap:GetHeight()) or width
    local rotate = rotateMinimap()
    local facing = 0
    if rotate and GetPlayerFacing then
        facing = plainNumber(GetPlayerFacing()) or 0
    end
    local sinF, cosF = 0, 1
    if rotate then
        sinF = math.sin(facing)
        cosF = math.cos(facing)
    end
    local shown = 0
    local now = wallNow()
    local skill = skillNow()
    for i = 1, #pins do
        local pin = pins[i]
        if not pinHidden(pin, now) and not (pin.continent and continent and pin.continent ~= continent) then
            if pin.wx and pin.wy then
                -- C_Map world: +x north, +y west. Minimap: +x right (east), +y up (north).
                local north = pin.wx - px
                local west = pin.wy - py
                local screenX = -west
                local screenY = north
                if rotate then
                    local rx = screenX * cosF - screenY * sinF
                    local ry = screenX * sinF + screenY * cosF
                    screenX, screenY = rx, ry
                end
                local dist = math.sqrt(north * north + west * west)
                if dist <= radius then
                    shown = shown + 1
                    local dot = ensureDot(shown)
                    if dot then
                        local required = lockForPin(pin)
                        local band, r, g, b
                        if required then
                            band, r, g, b = JustLevel.LockSkillBand(skill, required, pin.id)
                        else
                            r, g, b = RIM[1], RIM[2], RIM[3]
                        end
                        pin.required = required
                        pin.band, pin.r, pin.g, pin.b = band, r, g, b
                        local diffX = screenX / radius
                        local diffY = screenY / radius
                        if dot.ClearAllPoints then
                            dot:ClearAllPoints()
                        end
                        dot:SetPoint("CENTER", Minimap, "CENTER", diffX * (width / 2), diffY * (height / 2))
                        paintRound(dot, r, g, b)
                        dot.band = band
                        dot.objectId = pin.id
                        dot.offsetX = diffX * (width / 2)
                        dot.offsetY = diffY * (height / 2)
                        dot:Show()
                    end
                end
            end
        end
    end
    for i = shown + 1, #dots do
        if dots[i] and dots[i].Hide then
            dots[i]:Hide()
        end
    end
end

-- Hooking the world map OnShow script replaces it with an addon
-- wrapper. ToggleWorldMap then runs WorldMapMixin:OnShow tainted, and
-- MapCanvasMixin:OnShow RefreshAll acquires Blizzard quest pins. AcquirePin
-- calls Button:SetPassThroughButtons, which Forever blocks and blames on
-- JustLevel. Forever WorldMapMixin:OnShow (1.60.1.71619) refreshes pins in
-- MapCanvasMixin.OnShow, then fires EventRegistry WorldMapOnShow. Register
-- that callback with no addon owner so the pin pass stays secure. Paint
-- lockboxes on the next frame so canvas children are not written during
-- OnShow. Do not wrap the world map frame scripts.
local function onWorldMapShown()
    if not active then
        return
    end
    local function run()
        if not active then
            return
        end
        local ok = pcall(paintWorld)
        if not ok then
            hideList(mapDots)
        end
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, run)
    else
        run()
    end
end

local function onWorldMapHidden()
    hideList(mapDots)
    hideLockboxHover()
end

local function hookWorldMap()
    if mapHooked then
        return
    end
    local registry = EventRegistry
    if type(registry) == "table" then
        -- No owner table: a tainted owner key can leak into later secure
        -- map callbacks. RegisterCallback assigns a numeric owner when
        -- owner is omitted; RegisterCallbackWithHandle does the same.
        if type(registry.RegisterCallbackWithHandle) == "function" then
            mapHooked = true
            registry:RegisterCallbackWithHandle("WorldMapOnShow", onWorldMapShown)
            registry:RegisterCallbackWithHandle("WorldMapOnHide", onWorldMapHidden)
            return
        end
        if type(registry.RegisterCallback) == "function" then
            mapHooked = true
            registry:RegisterCallback("WorldMapOnShow", onWorldMapShown)
            registry:RegisterCallback("WorldMapOnHide", onWorldMapHidden)
            return
        end
    end
    -- EventRegistry is missing in offline tests. The lockbox driver still
    -- hears WORLD_MAP_OPEN, and paint() hides pins when the map is closed.
end

local function paint()
    hookWorldMap()
    paintMinimap()
    local ok = pcall(paintWorld)
    if not ok then
        hideList(mapDots)
    end
end

local function rememberLock(name, id, required)
    name = knownLockName(name)
    id = plainNumber(id)
    required = plainNumber(required)
    if name then
        lastLockName = name
        lastLockAt = clock()
    end
    if id and lockSkill[id] then
        lastLockId = id
        lastLockName = lastLockName or idByName[id]
        lastLockAt = clock()
    end
    required = usableLock(required, id, name)
    if required then
        lastLockRequired = required
        lastLockAt = clock()
    end
end

-- "Requires Lockpicking (110)" and the shorter Lockpicking 110 line.
local function lockFromText(text)
    text = plainString(text)
    if not text then
        return nil
    end
    local n = text:match("[Ll]ockpicking%s*%(?(%d+)%)?")
    n = tonumber(n)
    if n and n > 0 then
        return n
    end
    return nil
end

local function lineLock(line)
    if not accessibleTable(line) then
        return nil
    end
    return lockFromText(line.leftText) or lockFromText(line.left) or lockFromText(line.rightText) or lockFromText(line.right) or lockFromText(line.text)
end

local function lineName(line)
    if not accessibleTable(line) then
        return nil
    end
    return knownLockName(line.leftText) or knownLockName(line.left) or knownLockName(line.text)
end

local function scanLines(lines)
    local name, required
    if not accessibleTable(lines) then
        return nil, nil
    end
    name = lineName(lines[1])
    for i = 1, #lines do
        required = required or lineLock(lines[i])
        if not name then
            name = lineName(lines[i])
        end
    end
    return name, required
end

local function idForRequired(required, name)
    required = plainNumber(required)
    if not required then
        return nil
    end
    name = knownLockName(name)
    local ids = name and idsByName[name]
    if type(ids) == "table" then
        local hit
        for i = 1, #ids do
            if lockSkill[ids[i]] == required then
                if hit then
                    return hit
                end
                hit = ids[i]
            end
        end
        if hit then
            return hit
        end
    end
    if type(lastWant) == "table" then
        local hit
        local tied = false
        for id in pairs(lastWant) do
            if lockSkill[id] == required then
                if hit then
                    tied = true
                    break
                end
                hit = id
            end
        end
        if hit and not tied then
            return hit
        end
        -- Several tracked chests can share a lock. A secret name still
        -- belongs to the nearest of those spawns.
        if tied then
            local px, py = playerWorld()
            local bestId, bestDist
            if px then
                for id in pairs(lastWant) do
                    if lockSkill[id] == required then
                        local places = spawnsFor(id)
                        if type(places) == "table" then
                            for i = 1, #places do
                                local place = places[i]
                                if type(place) == "table" then
                                    local wx, wy = worldOf(place.map, place.x, place.y)
                                    if wx then
                                        local dx, dy = wx - px, wy - py
                                        local dist = dx * dx + dy * dy
                                        if not bestDist or dist < bestDist then
                                            bestId, bestDist = id, dist
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            return bestId
        end
    end
    return nil
end

local function idFromGuid(guid)
    guid = plainString(guid)
    if not guid then
        return nil
    end
    local ok, entry = pcall(function()
        return tonumber(guid:match("^GameObject%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    end)
    if ok and entry and lockSkill[entry] then
        return entry
    end
    return nil
end

local function tooltipLock()
    local name, id, required
    if C_TooltipInfo and C_TooltipInfo.GetWorldCursor then
        local ok, data = pcall(C_TooltipInfo.GetWorldCursor)
        if ok and accessibleTable(data) then
            id = idFromGuid(data.guid)
            local lineName_, lineLock_ = scanLines(data.lines)
            name = lineName_
            required = lineLock_
        end
    end
    if (not name or not required) and GameTooltip and GameTooltip.GetTooltipData then
        local ok, data = pcall(GameTooltip.GetTooltipData, GameTooltip)
        if ok and accessibleTable(data) then
            id = id or idFromGuid(data.guid)
            local lineName_, lineLock_ = scanLines(data.lines)
            name = name or lineName_
            required = required or lineLock_
        end
    end
    if not name or not required then
        local line = _G and _G.GameTooltipTextLeft1
        if line and line.GetText then
            local ok, text = pcall(line.GetText, line)
            if ok then
                name = name or knownLockName(text)
            end
        end
        for i = 2, 8 do
            local row = _G and _G["GameTooltipTextLeft" .. i]
            if row and row.GetText then
                local ok, text = pcall(row.GetText, row)
                if ok then
                    required = required or lockFromText(text)
                end
            end
        end
    end
    if not id then
        id = idForRequired(required, name)
    end
    if name or id or required then
        rememberLock(name, id, required)
    end
    return name, id, required
end

local function hookTooltip()
    if tipHooked or not GameTooltip then
        return
    end
    tipHooked = true
    local function onTip()
        -- A minimap mouseover can put a secret name on the tooltip. The hook
        -- must not throw back into GameTooltip:Show.
        local ok, name, id, required = pcall(tooltipLock)
        if ok then
            noteObservedLock(name, id, required)
        end
    end
    if GameTooltip.HookScript then
        GameTooltip:HookScript("OnShow", onTip)
        if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetDefaultAnchor") then
            GameTooltip:HookScript("OnTooltipSetDefaultAnchor", onTip)
        end
    end
end

local function liveSpot()
    if JustLevelFilter and JustLevelFilter.LivePlayerSpot then
        local spot = JustLevelFilter.LivePlayerSpot()
        if type(spot) == "table" then
            return spot
        end
    end
    if JustLevelFilter and JustLevelFilter.PlayerSpot then
        local spot = JustLevelFilter.PlayerSpot()
        if type(spot) == "table" then
            return spot
        end
    end
    return nil
end

local function considerPin(best, bestDist, pin, px, py, continent, yards)
    yards = yards or MATCH_YARDS
    if type(pin) ~= "table" or not (pin.wx and pin.wy and px and py) then
        return best, bestDist
    end
    if pin.continent and continent and pin.continent ~= continent then
        return best, bestDist
    end
    local dx = pin.wx - px
    local dy = pin.wy - py
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist <= yards and (not bestDist or dist < bestDist) then
        return pin, dist
    end
    return best, bestDist
end

local function nearestKnown(id, name, px, py, continent, yards)
    local best, bestDist
    name = knownLockName(name)
    id = plainNumber(id)
    if id and not lockSkill[id] then
        id = nil
    end
    for i = 1, #pins do
        local pin = pins[i]
        if (id and pin.id == id) or (not id and name and idByName[pin.id] == name) or (not id and not name) then
            best, bestDist = considerPin(best, bestDist, pin, px, py, continent, yards)
        end
    end
    if best then
        return best
    end
    local ids
    if id then
        ids = { id }
    elseif name then
        ids = idsByName[name]
    end
    if type(ids) ~= "table" then
        for known in pairs(lockSkill) do
            local places = spawnsFor(known)
            if type(places) == "table" then
                for i = 1, #places do
                    local place = places[i]
                    if type(place) == "table" then
                        local wx, wy, placeContinent = worldOf(place.map, place.x, place.y)
                        best, bestDist = considerPin(best, bestDist, {
                            id = known,
                            map = place.map,
                            x = place.x,
                            y = place.y,
                            wx = wx,
                            wy = wy,
                            continent = placeContinent,
                        }, px, py, continent, yards)
                    end
                end
            end
        end
    else
        for n = 1, #ids do
            local known = ids[n]
            local places = spawnsFor(known)
            if type(places) == "table" then
                for i = 1, #places do
                    local place = places[i]
                    if type(place) == "table" then
                        local wx, wy, placeContinent = worldOf(place.map, place.x, place.y)
                        best, bestDist = considerPin(best, bestDist, {
                            id = known,
                            map = place.map,
                            x = place.x,
                            y = place.y,
                            wx = wx,
                            wy = wy,
                            continent = placeContinent,
                        }, px, py, continent, yards)
                    end
                end
            end
        end
    end
    local finds = findList()
    for i = 1, #finds do
        local find = finds[i]
        if type(find) == "table" and ((id and find.id == id) or (not id and name and idByName[find.id] == name) or (not id and not name)) then
            local wx, wy, findContinent = worldOf(find.map, find.x, find.y)
            best, bestDist = considerPin(best, bestDist, {
                id = find.id,
                map = find.map,
                x = find.x,
                y = find.y,
                wx = wx,
                wy = wy,
                continent = findContinent,
            }, px, py, continent, yards)
        end
    end
    return best
end

noteObservedLock = function(name, id, required)
    required = usableLock(required, id, name)
    if not required then
        return
    end
    local px, py, continent = playerWorld()
    local pin = nearestKnown(id, name, px, py, continent, MATCH_YARDS)
    if pin then
        local key = pinKey(pin)
        if key then
            observedLocks[key] = required
        end
        pin.required = required
    end
    local finds = findList()
    for i = 1, #finds do
        local find = finds[i]
        if type(find) == "table" then
            local wx, wy = worldOf(find.map, unit(find.x), unit(find.y))
            if wx and px then
                local dx, dy = wx - px, wy - py
                if (dx * dx + dy * dy) <= (MATCH_YARDS * MATCH_YARDS) then
                    find.required = required
                    if id and lockSkill[id] then
                        find.id = id
                    elseif not find.id then
                        find.id = idForRequired(required, name)
                    end
                end
            end
        end
    end
    if active then
        collectWait()
    end
end

-- A known spawn of this same chest. A readable name counts as that pin only
-- when the player is standing on it, so a new chest beside a known pin is
-- still saved. With no id, no name, and no recent hover, loot still hides
-- the nearest pin inside the loot ring: the Questie coordinate can sit more
-- than 12 yards from the chest the rogue opened.
local function knownSpawnHere(id, name, px, py, continent)
    id = plainNumber(id)
    name = knownLockName(name)
    if id and lockSkill[id] then
        return nearestKnown(id, nil, px, py, continent, LOOT_YARDS)
    end
    if name then
        return nearestKnown(nil, name, px, py, continent, MATCH_YARDS)
    end
    return nearestKnown(nil, nil, px, py, continent, LOOT_YARDS)
end

local function guessId(name, id, spot, px, py, continent)
    id = plainNumber(id)
    name = knownLockName(name)
    if id and lockSkill[id] then
        return id
    end
    if freshLock() then
        local byLock = idForRequired(lastLockRequired, name)
        if byLock then
            return byLock
        end
    end
    local ids = name and idsByName[name]
    if type(ids) ~= "table" then
        return nil
    end
    if #ids == 1 then
        return ids[1]
    end
    local map = spot and spot.map
    local bestId, bestDist
    for n = 1, #ids do
        local places = spawnsFor(ids[n])
        if type(places) == "table" then
            for i = 1, #places do
                local place = places[i]
                if type(place) == "table" and (not map or place.map == map) then
                    local wx, wy = worldOf(place.map, place.x, place.y)
                    if wx and px then
                        local dx, dy = wx - px, wy - py
                        local dist = dx * dx + dy * dy
                        if not bestDist or dist < bestDist then
                            bestId, bestDist = ids[n], dist
                        end
                    elseif not bestId then
                        bestId = ids[n]
                    end
                end
            end
        end
    end
    return bestId or ids[1]
end

-- New finds print this line. Re-seen finds and skipped saves stay quiet.
-- The chest name is left out so a secret tooltip name is never printed.
local NEW_FIND_CHAT = "|cffd4b44aJustLevel|r  A new lockpicking node was added."

local function sayNewFind()
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage(NEW_FIND_CHAT)
    end
end

local function saveFind(id, spot, required)
    if type(spot) ~= "table" then
        return false
    end
    id = plainNumber(id)
    required = plainNumber(required)
    if id and not lockSkill[id] then
        id = nil
    end
    local map, x, y = plainNumber(spot.map), unit(spot.x), unit(spot.y)
    if type(map) ~= "number" or not x or not y then
        return false
    end
    local wx, wy = worldOf(map, x, y)
    local probeWx, probeWy = wx, wy
    if not probeWx then
        probeWx = plainNumber(spot.wx)
    end
    if not probeWy then
        probeWy = plainNumber(spot.wy)
    end
    local probe = { id = id, map = map, x = x, y = y, wx = probeWx, wy = probeWy }
    local finds = findList()
    for i = 1, #finds do
        local find = finds[i]
        -- Secret ids, maps, and coordinates cannot be compared or indexed.
        if accessibleTable(find) then
            local findMap = plainNumber(find.map)
            if findMap == map then
                local findId = plainNumber(find.id)
                local same = false
                if id and findId == id then
                    local findWx, findWy = plainNumber(find.wx), plainNumber(find.wy)
                    same = samePin({
                        id = findId,
                        map = findMap,
                        x = find.x,
                        y = find.y,
                        wx = findWx,
                        wy = findWy,
                    }, probe)
                elseif not id or not findId then
                    local fx, fy = unit(find.x), unit(find.y)
                    if fx and fy then
                        local dx, dy = fx - x, fy - y
                        same = (dx * dx + dy * dy) <= (0.002 * 0.002)
                    end
                end
                if same then
                    if id and not findId then
                        find.id = id
                    end
                    if required then
                        find.required = required
                    end
                    return false
                end
            end
        end
    end
    finds[#finds + 1] = { id = id, map = map, x = x, y = y, required = required }
    sayNewFind()
    return true
end

local function moneyNow()
    if type(GetMoney) ~= "function" then
        return nil
    end
    local ok, money = pcall(GetMoney)
    if not ok then
        return nil
    end
    return plainNumber(money)
end

local function beginWorldLoot()
    lootPending = true
    lootMoney = moneyNow()
    local ok, name, id, required = pcall(tooltipLock)
    if ok then
        noteObservedLock(name, id, required)
    end
end

freshLock = function()
    return lastLockAt > 0 and (clock() - lastLockAt) <= TOOLTIP_FRESH
end

local function freshPick()
    if not pickOpen then
        return false
    end
    -- GetTime can be missing in a test stub. A pick still counts until the
    -- chest loot is recorded or the fresh window passes.
    if lastPickAt > 0 and clock() > 0 then
        return (clock() - lastPickAt) <= TOOLTIP_FRESH
    end
    return true
end

local function clearPick()
    pickOpen = false
    lastPickAt = 0
end

local function isPickLock(spellId)
    spellId = plainNumber(spellId)
    return spellId == PICK_LOCK or spellId == PICK_LOCK_CLASSIC
end

-- A corpse, mining node, or other world loot is not a lockbox. A known
-- chest name, chest id, or Lockpicking line is. A recent Pick Lock covers
-- a chest whose tooltip name is secret.
local function lockboxLoot(name, id, required)
    if knownLockName(name) then
        return true
    end
    id = plainNumber(id)
    if id and lockSkill[id] then
        return true
    end
    required = plainNumber(required)
    if required and required > 0 then
        return true
    end
    return freshPick()
end

-- Record a loot of a world lockbox. Tests call this with a name or id.
-- fromItem is bag loot, which is not a ground spawn.
-- Waterlogged Footlockers drop a little copper. That copper, or the loot
-- window closing, is the chest being emptied. Copper alone does not hide a
-- marker: a nearby kill can drop copper too.
function JustLevel.NoteLockboxLoot(info)
    info = type(info) == "table" and info or {}
    if info.fromItem then
        return false
    end
    ensureDriver()
    hookTooltip()
    local now = plainNumber(info.now) or wallNow()
    local name, id = knownLockName(info.name), plainNumber(info.id)
    local required = plainNumber(info.required)
    if not (id and lockSkill[id]) then
        id = nil
    end
    if not name or not id or not required then
        local tipOk, tipName, tipId, tipRequired = pcall(tooltipLock)
        if tipOk then
            name = name or tipName
            id = id or tipId
            required = required or tipRequired
        end
    end
    -- A recent hover can fill in a chest this rogue is already opening.
    -- It does not turn the next corpse or mining loot into a lockbox.
    if lockboxLoot(name, id, required) and freshLock() and (not name or not id or not required) then
        name = name or knownLockName(lastLockName)
        id = id or plainNumber(lastLockId)
        required = required or plainNumber(lastLockRequired)
    end
    if not id then
        id = idForRequired(required, name)
    end
    if not lockboxLoot(name, id, required) then
        lootPending = false
        lootMoney = nil
        return false
    end
    noteObservedLock(name, id, required)
    local spot = liveSpot()
    local px, py, continent = playerWorld()
    local pin = knownSpawnHere(id, name, px, py, continent)
    if pin then
        hidePin(pin, now)
        lootPending = false
        lootMoney = nil
        clearPick()
        if active then
            paint()
        end
        return true, false
    end
    -- A new location is saved even when the tooltip name is secret. The
    -- lock line or a later readable hover fills in the chest id.
    id = id or idForRequired(required, name) or guessId(name, id, spot, px, py, continent)
    required = usableLock(required, id, name)
    local saved = saveFind(id, spot, required or (id and lockSkill[id]))
    if spot then
        local wx, wy = worldOf(spot.map, unit(spot.x), unit(spot.y))
        hidePin({
            id = id,
            map = spot.map,
            x = unit(spot.x),
            y = unit(spot.y),
            wx = wx or spot.wx,
            wy = wy or spot.wy,
        }, now)
    end
    lootPending = false
    lootMoney = nil
    clearPick()
    if active then
        collectWait(id)
    end
    if not saved then
        return false
    end
    return true, true
end

local function finishPendingLoot()
    if not lootPending and not freshPick() then
        return false
    end
    return JustLevel.NoteLockboxLoot({})
end

-- After a new find, rebuild pins if the Lockpicking guide is already open.
collectWait = function(id)
    if not active or type(lastWant) ~= "table" then
        if active then
            paint()
        end
        return
    end
    if type(lastWant) == "table" then
        collect(lastWant)
    end
    paint()
end

ensureDriver = function()
    hookTooltip()
    if driver or not CreateFrame then
        return
    end
    driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(_, elapsed)
        if not active then
            return
        end
        accum = accum + (elapsed or 0)
        if accum < POLL then
            return
        end
        accum = 0
        paint()
    end)
    if driver.RegisterEvent then
        driver:RegisterEvent("MINIMAP_UPDATE_ZOOM")
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        driver:RegisterEvent("ADDON_LOADED")
        driver:RegisterEvent("WORLD_MAP_OPEN")
        driver:RegisterEvent("LOOT_OPENED")
        driver:RegisterEvent("LOOT_READY")
        driver:RegisterEvent("LOOT_CLOSED")
        driver:RegisterEvent("PLAYER_MONEY")
        driver:RegisterEvent("WORLD_CURSOR_TOOLTIP_UPDATE")
        driver:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
        driver:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
            if event == "LOOT_OPENED" then
                -- Forever payload is autoLoot, isFromItem.
                if arg2 then
                    return
                end
                beginWorldLoot()
                -- Corpse and mining loot also open a world loot window.
                -- Only a lockbox, or loot right after Pick Lock, continues.
                if not freshPick() then
                    local tipOk, tipName, tipId, tipRequired = pcall(tooltipLock)
                    if not (tipOk and lockboxLoot(tipName, tipId, tipRequired)) then
                        lootPending = false
                        lootMoney = nil
                        return
                    end
                end
                JustLevel.NoteLockboxLoot({ fromItem = false })
                return
            end
            if event == "LOOT_READY" then
                -- LOOT_READY has no isFromItem flag. Only finish a chest this
                -- rogue already opened with Pick Lock.
                if lootPending or freshPick() then
                    JustLevel.NoteLockboxLoot({ fromItem = false })
                end
                return
            end
            if event == "LOOT_CLOSED" then
                finishPendingLoot()
                lootPending = false
                return
            end
            if event == "PLAYER_MONEY" then
                local money = moneyNow()
                if lootPending and money and lootMoney and money > lootMoney then
                    finishPendingLoot()
                end
                return
            end
            if event == "WORLD_CURSOR_TOOLTIP_UPDATE" then
                local ok, name, id, required = pcall(tooltipLock)
                if ok then
                    noteObservedLock(name, id, required)
                end
                return
            end
            if event == "UNIT_SPELLCAST_SUCCEEDED" then
                local unitToken = plainString(arg1)
                local spellId = plainNumber(arg3)
                if unitToken == "player" and isPickLock(spellId) then
                    lastPickAt = clock()
                    pickOpen = true
                    beginWorldLoot()
                    -- Interacting with a chest that is not a known spawn
                    -- saves that location, even if the tooltip name is secret.
                    JustLevel.NoteLockboxLoot({ fromItem = false })
                end
                return
            end
            if event == "ADDON_LOADED" then
                local addon = plainString(arg1)
                if addon ~= "Blizzard_WorldMap" then
                    return
                end
            end
            hookWorldMap()
            hookTooltip()
            -- WORLD_MAP_OPEN can arrive before MapCanvas RefreshAll. Painting
            -- canvas children here would taint the quest-pin acquire that
            -- follows. WorldMapOnShow paints after that refresh.
            if event == "WORLD_MAP_OPEN" then
                return
            end
            if active then
                paint()
            end
        end)
    end
    hookWorldMap()
end

function JustLevel.LockboxDots()
    return pins
end

function JustLevel.SyncLockboxTracking(steps, meta)
    local guide = type(meta) == "table" and meta.guide or (JustLevelDB and JustLevelDB.guide)
    local want = wantedIds(steps, guide)
    local any = next(want) ~= nil
    if not any then
        active = false
        lastWant = nil
        wipe(pins)
        hideDots()
        return false
    end
    lastWant = want
    collect(want)
    active = true
    ensureDriver()
    paint()
    return true
end

function JustLevel.PaintLockboxes()
    if not active then
        return false
    end
    if type(lastWant) == "table" then
        collect(lastWant)
    end
    paint()
    return true
end

ensureDriver()
