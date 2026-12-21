-- Lockbox markers for the open Lockpicking guide.
-- Pins come from QuestieDB object spawns. Questie itself is optional and is
-- not used. Markers appear only while that guide is open and clear when it
-- closes. They stay on the ground: the minimap uses the live player pin, and
-- the world map places each spawn on the open map.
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

local BAND = {
    red = { 1, 0.1, 0.1 },
    orange = { 1, 0.5, 0.25 },
    yellow = { 1, 1, 0 },
    green = { 0.25, 0.75, 0.25 },
    grey = { 0.5, 0.5, 0.5 },
}

local OUTDOOR_RADIUS = { [0] = 233.333, [1] = 200, [2] = 166.667, [3] = 133.333, [4] = 100, [5] = 66.667 }
local INDOOR_RADIUS = { [0] = 150, [1] = 120, [2] = 90, [3] = 60, [4] = 40, [5] = 25 }
local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

local pins = {}
local dots = {}
local mapDots = {}
local driver
local active = false
local accum = 0
local POLL = 0.05
local mapHooked = false

local function skillNow()
    if JustLevelGuides and JustLevelGuides.Player then
        local player = JustLevelGuides.Player()
        local skill = type(player) == "table" and tonumber(player.lockpicking)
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

local function collect(want)
    wipe(pins)
    local skill = skillNow()
    for id, required in pairs(want) do
        local places = spawnsFor(id)
        if type(places) == "table" then
            local band, r, g, b = JustLevel.LockSkillBand(skill, required)
            for i = 1, #places do
                local place = places[i]
                if type(place) == "table" then
                    local wx, wy, continent = worldOf(place.map, place.x, place.y)
                    if wx then
                        local pin = pins[#pins + 1]
                        if not pin then
                            pin = {}
                            pins[#pins + 1] = pin
                        end
                        pin.id = id
                        pin.map = place.map
                        pin.x = place.x
                        pin.y = place.y
                        pin.wx = wx
                        pin.wy = wy
                        pin.continent = continent
                        pin.band = band
                        pin.r = r
                        pin.g = g
                        pin.b = b
                        pin.required = required
                    end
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

local function paintRound(frame, r, g, b)
    local texture = frame.texture
    if not texture then
        return
    end
    if texture.SetVertexColor then
        texture:SetVertexColor(r, g, b, 1)
    elseif texture.SetColorTexture then
        texture:SetColorTexture(r, g, b, 1)
    end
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
    local texture = frame.CreateTexture and frame:CreateTexture(nil, "OVERLAY")
    if texture then
        if texture.SetAllPoints then
            texture:SetAllPoints(frame)
        end
        if texture.SetColorTexture then
            texture:SetColorTexture(1, 1, 1, 1)
        elseif texture.SetTexture then
            texture:SetTexture("Interface\\Buttons\\WHITE8X8")
        end
        -- WHITE8X8 is a square. The portrait mask cuts it to a circle.
        if frame.CreateMaskTexture and texture.AddMaskTexture then
            local mask = frame:CreateMaskTexture()
            if mask then
                if mask.SetTexture then
                    mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                end
                if mask.SetAllPoints then
                    mask:SetAllPoints(texture)
                end
                texture:AddMaskTexture(mask)
                frame.mask = mask
            end
        end
        frame.texture = texture
        frame.round = frame.mask ~= nil
    end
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
    dot = makeRound(Minimap, 10, "MEDIUM")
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

local function mapCanvas()
    if not WorldMapFrame then
        return nil
    end
    if WorldMapFrame.IsShown and not WorldMapFrame:IsShown() then
        return nil
    end
    local canvas
    if WorldMapFrame.GetCanvas then
        canvas = WorldMapFrame:GetCanvas()
    end
    if not canvas and WorldMapFrame.ScrollContainer then
        canvas = WorldMapFrame.ScrollContainer.Child
    end
    local mapId = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
    if not (canvas and canvas.GetWidth and type(mapId) == "number") then
        return nil
    end
    return canvas, mapId
end

local function mapPoint(pin, mapId)
    if pin.map == mapId and type(pin.x) == "number" and type(pin.y) == "number" then
        return pin.x, pin.y
    end
    if not (C_Map and C_Map.GetMapPosFromWorldPos and pin.continent and pin.wx and pin.wy) then
        return nil
    end
    local vec = CreateVector2D and CreateVector2D(pin.wx, pin.wy) or { x = pin.wx, y = pin.wy }
    local ok, uiMap, pos = pcall(C_Map.GetMapPosFromWorldPos, pin.continent, vec, mapId)
    if not ok then
        return nil
    end
    if type(uiMap) == "number" and uiMap ~= mapId then
        return nil
    end
    return xyOf(pos)
end

local function ensureMapDot(index, canvas)
    local dot = mapDots[index]
    if dot then
        if dot.SetParent and canvas then
            dot:SetParent(canvas)
        end
        return dot
    end
    dot = makeRound(canvas, 12)
    if not dot then
        return nil
    end
    dot.surface = "world"
    if dot.SetFrameLevel and canvas.GetFrameLevel then
        dot:SetFrameLevel((canvas:GetFrameLevel() or 1) + 10)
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
    for i = 1, #pins do
        local pin = pins[i]
        local x, y = mapPoint(pin, mapId)
        if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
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
    for i = 1, #pins do
        local pin = pins[i]
        if not (pin.continent and continent and pin.continent ~= continent) then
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
    paintWorld()
end

local function ensureDriver()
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
        driver:SetScript("OnEvent", function(_, event, name)
            if event == "ADDON_LOADED" and name ~= "Blizzard_WorldMap" then
                return
            end
            hookWorldMap()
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
        wipe(pins)
        hideDots()
        return false
    end
    collect(want)
    active = true
    ensureDriver()
    paint()
    return true
end
