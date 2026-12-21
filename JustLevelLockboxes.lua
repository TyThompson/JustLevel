-- Lockbox markers for the open Lockpicking guide.
-- Pins come from QuestieDB object spawns. Questie itself is optional and is
-- not used. Markers appear only while that guide is open and clear when it
-- closes. They stay on the ground: the minimap uses the live player pin, and
-- the world map places each spawn on the open map. After this player loots a
-- box, that dot hides until shortly before the box should respawn. A lockbox
-- this player loots away from a known pin is saved on that character.
--
-- Difficulty colors follow the gathering / lock skill bands:
-- red below the lock, orange (100% skill-up) until 25 above it, yellow until
-- 50 above, green until 100 above, then grey.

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

-- Forever community lock skills (thott.bot, 2026-12-16 to 2026-12-20).
-- Starter practice boxes open at 1. 179489 has no listed lock; the Zoram
-- Strand step says the deeper chests need 110.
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
-- lists the same 10s / 5 minutes. A Classic snapshot on WoW Forever Friends
-- lists Practice Lockbox at 5s and is marked unverified for Forever.
local respawnSeconds = {
    [178244] = 10,
    [123330] = 10,
    [179487] = 300,
    [179489] = 300,
    [179486] = 300,
    [179488] = 300,
    [179490] = 300,
    [179492] = 300,
    [179494] = 300,
    [179496] = 300,
}
-- Lead before the listed respawn. Not a sourced game value: 2s on a 10s
-- box, 15s on a 5 minute box, so the dot returns shortly before the chest.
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
-- the Questie coordinate is a little off the live chest.
local MATCH_YARDS = 12
local TOOLTIP_FRESH = 4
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
local lastLockAt = 0
local lastWant
local collectWait
local ensureDriver
local idByName = {}
for name, ids in pairs(idsByName) do
    for i = 1, #ids do
        idByName[ids[i]] = name
    end
end

-- Forever secret values cannot be compared, concatenated, or used as table
-- keys. A minimap or world tooltip can hand this file a secret name.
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
    if not readable(value) or type(value) ~= "string" then
        return nil
    end
    local ok, empty = pcall(function()
        return value == ""
    end)
    if not ok or empty then
        return nil
    end
    return value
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
    local realm = (GetRealmName and GetRealmName()) or ""
    if type(realm) ~= "string" then
        realm = ""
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
    if type(pin) ~= "table" or type(pin.id) ~= "number" then
        return
    end
    now = now or wallNow()
    local respawn = respawnSeconds[pin.id] or 300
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

local function skillNow()
    if JustLevelGuides and JustLevelGuides.Player then
        local ok, player = pcall(JustLevelGuides.Player)
        local skill = ok and type(player) == "table" and tonumber(player.lockpicking)
        if skill then
            return skill
        end
    end
    return 0
end

-- band, r, g, b for a lock against the rogue's Lockpicking skill.
function JustLevel.LockSkillBand(skill, required)
    skill = tonumber(skill) or 0
    required = tonumber(required) or 1
    local band
    if skill < required then
        band = "red"
    elseif skill < required + 25 then
        band = "orange"
    elseif skill < required + 50 then
        band = "yellow"
    elseif skill < required + 100 then
        band = "green"
    else
        band = "grey"
    end
    local color = BAND[band]
    return band, color[1], color[2], color[3]
end

local function stepNames(step, name)
    if type(step) ~= "table" or type(name) ~= "string" then
        return false
    end
    if step.where == name or step.title == name then
        return true
    end
    local detail = step.detail
    return type(detail) == "string" and detail:find(name, 1, true) ~= nil
end

local function wantedIds(steps, guide)
    local want = {}
    if guide ~= "lockpicking" or type(steps) ~= "table" then
        return want
    end
    for name, ids in pairs(idsByName) do
        local hit = false
        for i = 1, #steps do
            if stepNames(steps[i], name) then
                hit = true
                break
            end
        end
        if hit then
            for n = 1, #ids do
                local id = ids[n]
                local known = true
                if JustLevelData and JustLevelData.ObjectName then
                    local label = JustLevelData.ObjectName(id)
                    if type(label) == "string" and label ~= "" and label ~= name and label ~= ("Object " .. tostring(id)) then
                        known = false
                    end
                end
                if known then
                    want[id] = lockSkill[id] or 1
                end
            end
        end
    end
    return want
end

local function xyOf(vec)
    if vec == nil then
        return nil
    end
    if vec.GetXY then
        local ok, x, y = pcall(vec.GetXY, vec)
        if ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
    end
    local x, y = vec.x or vec[1], vec.y or vec[2]
    if type(x) == "number" and type(y) == "number" then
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

local function spawnsFor(id)
    if not (JustLevelData and JustLevelData.SpawnsFor) then
        return nil
    end
    if JustLevelData.RawSpawns then
        JustLevelData.RawSpawns("object", id, nil, true)
    end
    return JustLevelData.SpawnsFor("object", id)
end

local function addPin(id, map, x, y, required, skill)
    local wx, wy, continent = worldOf(map, x, y)
    local pin = pins[#pins + 1]
    if not pin then
        pin = {}
        pins[#pins + 1] = pin
    end
    local band, r, g, b = JustLevel.LockSkillBand(skill, required)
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
        if type(find) == "table" and want[find.id] and type(find.map) == "number" and type(find.x) == "number" and type(find.y) == "number" then
            local wx, wy = worldOf(find.map, find.x, find.y)
            local probe = { id = find.id, map = find.map, x = find.x, y = find.y, wx = wx, wy = wy }
            if not alreadyPinned(probe) then
                addPin(find.id, find.map, find.x, find.y, want[find.id], skill)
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
    dot = makeRound(Minimap, 12, "MEDIUM")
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

local function hideDots()
    hideList(dots)
    hideList(mapDots)
end

unit = function(n)
    if type(n) ~= "number" then
        return nil
    end
    if n > 1 then
        n = n / 100
    end
    return n
end

local function mapCanvas()
    local map = WorldMapFrame
    if not map then
        return nil
    end
    if map.IsShown and not map:IsShown() then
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
    if not canvas and scroll then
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
            mapId = id
        end
    end
    mapId = mapId or map.mapID
    if not (canvas and canvas.GetWidth and type(mapId) == "number") then
        return nil
    end
    return canvas, mapId
end

-- Place a spawn on whatever map is open: the zone itself, or a parent map
-- such as the continent. World yards are preferred so a Questie area id that
-- does not match the open map still lands on the right spot.
local function mapPoint(pin, mapId)
    if C_Map and C_Map.GetMapPosFromWorldPos and pin.continent and pin.wx and pin.wy then
        local vec = CreateVector2D and CreateVector2D(pin.wx, pin.wy) or { x = pin.wx, y = pin.wy }
        local ok, uiMap, pos = pcall(C_Map.GetMapPosFromWorldPos, pin.continent, vec, mapId)
        if ok and (uiMap == nil or uiMap == mapId) then
            local x, y = xyOf(pos)
            x, y = unit(x), unit(y)
            if x and y then
                return x, y
            end
        end
    end
    if pin.map == mapId then
        return unit(pin.x), unit(pin.y)
    end
    if C_Map and C_Map.GetMapRectOnMap and pin.map and pin.x and pin.y then
        local ok, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, pin.map, mapId)
        if ok and type(minX) == "number" and type(maxX) == "number" and type(minY) == "number" and type(maxY) == "number" and maxX > minX and maxY > minY then
            local px, py = unit(pin.x), unit(pin.y)
            if px and py then
                return minX + px * (maxX - minX), minY + py * (maxY - minY)
            end
        end
    end
    return nil
end

local function ensureMapDot(index, canvas)
    local dot = mapDots[index]
    if dot then
        if dot.SetParent and canvas then
            dot:SetParent(canvas)
        end
        return dot
    end
    dot = makeRound(canvas, 16)
    if not dot then
        return nil
    end
    dot.surface = "world"
    if dot.SetFrameLevel and canvas.GetFrameLevel then
        dot:SetFrameLevel((canvas:GetFrameLevel() or 1) + 50)
    end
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
        return
    end
    local canvas, mapId = mapCanvas()
    if not canvas then
        hideList(mapDots)
        return
    end
    local width = canvas:GetWidth() or 0
    local height = (canvas.GetHeight and canvas:GetHeight()) or width
    if width <= 0 or height <= 0 then
        hideList(mapDots)
        return
    end
    local shown = 0
    local skill = skillNow()
    local now = wallNow()
    for i = 1, #pins do
        local pin = pins[i]
        local x, y = mapPoint(pin, mapId)
        if not pinHidden(pin, now) and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
            shown = shown + 1
            local dot = ensureMapDot(shown, canvas)
            if dot then
                local band, r, g, b = JustLevel.LockSkillBand(skill, pin.required)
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
        facing = GetPlayerFacing() or 0
        if canaccessvalue and not canaccessvalue(facing) then
            facing = 0
        end
    end
    local sinF, cosF = 0, 1
    if rotate then
        sinF = math.sin(facing)
        cosF = math.cos(facing)
    end
    local shown = 0
    local now = wallNow()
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
                        local band, r, g, b = JustLevel.LockSkillBand(skillNow(), pin.required)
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

local function hookWorldMap()
    if mapHooked or not (WorldMapFrame and WorldMapFrame.HookScript) then
        return
    end
    mapHooked = true
    WorldMapFrame:HookScript("OnShow", function()
        if active then
            paintWorld()
        end
    end)
    WorldMapFrame:HookScript("OnHide", function()
        hideList(mapDots)
    end)
end

local function paint()
    hookWorldMap()
    paintMinimap()
    local ok = pcall(paintWorld)
    if not ok then
        hideList(mapDots)
    end
end

local function rememberLock(name, id)
    name = plainString(name)
    if name and idsByName[name] then
        lastLockName = name
        lastLockAt = clock()
    end
    if type(id) == "number" and lockSkill[id] then
        lastLockId = id
        lastLockName = lastLockName or idByName[id]
        lastLockAt = clock()
    end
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

local function readTooltipLock()
    local name, id
    if C_TooltipInfo and C_TooltipInfo.GetWorldCursor then
        local ok, data = pcall(C_TooltipInfo.GetWorldCursor)
        if ok and type(data) == "table" then
            local guidOk, guid = pcall(function()
                return data.guid
            end)
            if guidOk then
                id = idFromGuid(guid)
            end
            local linesOk, lines = pcall(function()
                return data.lines
            end)
            local first = linesOk and type(lines) == "table" and lines[1]
            if type(first) == "table" then
                local textOk, leftText, left, text = pcall(function()
                    return first.leftText, first.left, first.text
                end)
                if textOk then
                    name = plainString(leftText) or plainString(left) or plainString(text)
                end
            end
        end
    end
    if not name then
        local line = _G and _G.GameTooltipTextLeft1
        if line and line.GetText then
            local ok, text = pcall(line.GetText, line)
            if ok then
                name = plainString(text)
            end
        end
    end
    if name and not idsByName[name] then
        name = nil
    end
    if name or id then
        rememberLock(name, id)
    end
    return name, id
end

local function tooltipLock()
    local ok, name, id = pcall(readTooltipLock)
    if not ok then
        return nil, nil
    end
    return name, id
end

local function hookTooltip()
    if tipHooked or not GameTooltip then
        return
    end
    tipHooked = true
    local function onTip()
        -- A secret tooltip name must not abort the quest pane paint.
        pcall(tooltipLock)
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

local function considerPin(best, bestDist, pin, px, py, continent)
    if type(pin) ~= "table" or not (pin.wx and pin.wy and px and py) then
        return best, bestDist
    end
    if pin.continent and continent and pin.continent ~= continent then
        return best, bestDist
    end
    local dx = pin.wx - px
    local dy = pin.wy - py
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist <= MATCH_YARDS and (not bestDist or dist < bestDist) then
        return pin, dist
    end
    return best, bestDist
end

local function nearestKnown(id, name, px, py, continent)
    local best, bestDist
    for i = 1, #pins do
        local pin = pins[i]
        if (id and pin.id == id) or (not id and name and idByName[pin.id] == name) or (not id and not name) then
            best, bestDist = considerPin(best, bestDist, pin, px, py, continent)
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
                        }, px, py, continent)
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
                        }, px, py, continent)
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
            }, px, py, continent)
        end
    end
    return best
end

local function guessId(name, id, spot, px, py, continent)
    if id and lockSkill[id] then
        return id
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

local function saveFind(id, spot)
    if type(id) ~= "number" or type(spot) ~= "table" then
        return false
    end
    local map, x, y = spot.map, unit(spot.x), unit(spot.y)
    if type(map) ~= "number" or not x or not y then
        return false
    end
    local wx, wy = worldOf(map, x, y)
    local probe = { id = id, map = map, x = x, y = y, wx = wx or spot.wx, wy = wy or spot.wy }
    local finds = findList()
    for i = 1, #finds do
        if samePin(finds[i], probe) then
            return false
        end
    end
    finds[#finds + 1] = { id = id, map = map, x = x, y = y }
    return true
end

-- Record a loot of a world lockbox. Tests call this with a name or id.
-- fromItem is bag loot, which is not a ground spawn.
function JustLevel.NoteLockboxLoot(info)
    info = type(info) == "table" and info or {}
    if info.fromItem then
        return false
    end
    ensureDriver()
    hookTooltip()
    local now = tonumber(info.now) or wallNow()
    local name, id = plainString(info.name), tonumber(info.id)
    if not name or not idsByName[name] then
        name = nil
    end
    if not (id and lockSkill[id]) then
        id = nil
    end
    if (not name or not id) and lastLockAt > 0 and (clock() - lastLockAt) <= TOOLTIP_FRESH then
        name = name or lastLockName
        id = id or lastLockId
    end
    if not name or not id then
        local tipName, tipId = tooltipLock()
        name = name or tipName
        id = id or tipId
    end
    local spot = liveSpot()
    local px, py, continent = playerWorld()
    local pin = nearestKnown(id, name, px, py, continent)
    if pin then
        hidePin(pin, now)
        if active then
            paint()
        end
        return true, false
    end
    if not (name or id) then
        return false
    end
    id = guessId(name, id, spot, px, py, continent)
    if not id or not saveFind(id, spot) then
        if id and spot then
            local wx, wy = worldOf(spot.map, unit(spot.x), unit(spot.y))
            hidePin({
                id = id,
                map = spot.map,
                x = unit(spot.x),
                y = unit(spot.y),
                wx = wx or spot.wx,
                wy = wy or spot.wy,
            }, now)
            if active then
                collectWait(id)
            end
        end
        return false
    end
    local wx, wy = worldOf(spot.map, unit(spot.x), unit(spot.y))
    hidePin({
        id = id,
        map = spot.map,
        x = unit(spot.x),
        y = unit(spot.y),
        wx = wx or spot.wx,
        wy = wy or spot.wy,
    }, now)
    if active then
        collectWait(id)
    end
    return true, true
end

-- After a new find, rebuild pins if the Lockpicking guide is already open.
collectWait = function(id)
    if not active or type(lastWant) ~= "table" then
        if active then
            paint()
        end
        return
    end
    if id and lastWant[id] then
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
        driver:RegisterEvent("LOOT_OPENED")
        driver:SetScript("OnEvent", function(_, event, arg1, arg2)
            if event == "LOOT_OPENED" then
                JustLevel.NoteLockboxLoot({ fromItem = arg2 and true or false })
                return
            end
            if event == "ADDON_LOADED" and arg1 ~= "Blizzard_WorldMap" then
                return
            end
            hookWorldMap()
            hookTooltip()
            if active then
                paint()
            end
        end)
    end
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

ensureDriver()
