-- Directional arrow for the current pathing stop.
-- Shortest Path Forever and EasyFind plan the route. This frame points the way
-- when their own arrows stay hidden (settings, TomTom, a quiet GPS plan, or a
-- held objective that still has walking left).

JustLevelArrow = JustLevelArrow or {}

local OWNER = "JustLevel"
local PI = math.pi
local TWO_PI = PI * 2
local POLL = 0.05
local EASE = 14
local SETTLED = 0.002
local BEHIND = PI * 0.55
local BEHIND_ALPHA = 0.45
local HOME_Y = -120

local frame
local ticker
local aim
local spfArrowHeld = false
local lastFacing
local lastAngle

local function db()
    return JustLevelDB
end

local function enabled()
    local saved = db()
    return saved ~= nil and saved.enabled ~= false and saved.arrow ~= false
end

local function shortestApi()
    local api = ShortestPathForever and ShortestPathForever.API
    if type(api) ~= "table" then
        return nil
    end
    if type(api.version) ~= "number" or api.version < 1 or api.version > 2 then
        return nil
    end
    return api
end

local function pathingId()
    if JustLevelPath and JustLevelPath.Normalize then
        return JustLevelPath.Normalize(db() and db().pathing)
    end
    return "spf"
end

-- Shorter signed turn from a to b, in (-pi, pi].
function JustLevelArrow.TurnDelta(to, from)
    return (to - from + PI) % TWO_PI - PI
end

-- Counter-clockwise from north, matching GetPlayerFacing: world x grows north,
-- world y grows west (UnitPosition / walking yards).
function JustLevelArrow.Bearing(fromX, fromY, toX, toY)
    return math.atan2(toY - fromY, toX - fromX)
end

local function worldOf(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    if type(map) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not ok or not world then
        return nil
    end
    local wx = world.x or world[1]
    local wy = world.y or world[2]
    if type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    return wx, wy, continent
end

local function playerMapPos()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then
        return nil
    end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then
        return nil
    end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not pos then
        return nil
    end
    local x, y
    if pos.GetXY then
        x, y = pos:GetXY()
    else
        x, y = pos.x, pos.y
    end
    if type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    return map, x, y
end

local function placeFromStep(step)
    if type(step) ~= "table" then
        return nil
    end
    if type(step.map) ~= "number" or type(step.x) ~= "number" or type(step.y) ~= "number" then
        return nil
    end
    local title = step.routeTitle or step.title
    if type(title) ~= "string" or title == "" then
        title = "Step"
    end
    return {
        map = step.map,
        x = step.x,
        y = step.y,
        title = title,
        source = "step",
    }
end

local function placeFromGuidance()
    local api = shortestApi()
    if not api or type(api.Guidance) ~= "function" then
        return nil
    end
    local ok, point, reason = pcall(api.Guidance)
    if not ok or type(point) ~= "table" then
        return nil, reason
    end
    if type(point.map) ~= "number" or type(point.x) ~= "number" or type(point.y) ~= "number" then
        return nil, reason
    end
    return {
        map = point.map,
        x = point.x,
        y = point.y,
        title = type(point.title) == "string" and point.title or nil,
        source = "spf",
    }, reason
end

local function placeFromEasyFind()
    local api = EasyFind and EasyFind.API
    if type(api) ~= "table" or type(api.CallAction) ~= "function" or type(api.HasAction) ~= "function" then
        return nil
    end
    local hasOk, has = pcall(api.HasAction, "gps", "destination")
    if not (hasOk and has) then
        return nil
    end
    local ok, dest = pcall(api.CallAction, "gps", "destination")
    if not ok or type(dest) ~= "table" then
        return nil
    end
    if type(dest.mapID) ~= "number" or type(dest.x) ~= "number" or type(dest.y) ~= "number" then
        return nil
    end
    return {
        map = dest.mapID,
        x = dest.x,
        y = dest.y,
        title = type(dest.name) == "string" and dest.name or nil,
        source = "easyfind",
    }
end

function JustLevelArrow.AimPlace(steps, pathing)
    pathing = pathing or pathingId()
    if pathing == "spf" then
        local guided = placeFromGuidance()
        if guided then
            return guided
        end
    elseif pathing == "easyfind" then
        local dest = placeFromEasyFind()
        if dest then
            return dest
        end
    end
    if type(steps) ~= "table" then
        return nil
    end
    for i = 1, #steps do
        local place = placeFromStep(steps[i])
        if place then
            return place
        end
    end
    return nil
end

local function holdSpfArrow(hide)
    local api = shortestApi()
    if not api or type(api.SetArrowShown) ~= "function" then
        spfArrowHeld = false
        return
    end
    if hide then
        if not spfArrowHeld then
            pcall(api.SetArrowShown, OWNER, false)
            spfArrowHeld = true
        end
        return
    end
    if spfArrowHeld then
        pcall(api.SetArrowShown, OWNER, true)
        spfArrowHeld = false
    end
end

local function formatYards(yards)
    if yards < 10 then
        return string.format("%.0f yd", yards)
    end
    if yards < 1000 then
        return string.format("%.0f yd", yards)
    end
    return string.format("%.1f k", yards / 1000)
end

local function placed()
    local saved = db()
    return saved and type(saved.arrowX) == "number" and type(saved.arrowY) == "number"
end

local function anchor()
    if not frame then
        return
    end
    frame:ClearAllPoints()
    if placed() then
        local saved = db()
        local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        if scale <= 0 then
            scale = 1
        end
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", saved.arrowX / scale, saved.arrowY / scale)
        return
    end
    frame:SetPoint("CENTER", UIParent, "TOP", 0, HOME_Y)
end

local function savePlace()
    if not frame then
        return
    end
    local cx, cy = frame:GetCenter()
    if not (cx and cy) then
        return
    end
    local saved = db()
    if not saved then
        return
    end
    local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if scale <= 0 then
        scale = 1
    end
    saved.arrowX = cx * scale
    saved.arrowY = cy * scale
    anchor()
end

local function build()
    if frame then
        return frame
    end
    frame = CreateFrame("Frame", "JustLevelArrowFrame", UIParent)
    frame:SetSize(96, 96)
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if InCombatLockdown and InCombatLockdown() then
            return
        end
        self:StartMoving()
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        savePlace()
    end)
    frame:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then
            local saved = db()
            if saved then
                saved.arrowX = nil
                saved.arrowY = nil
            end
            anchor()
        end
    end)

    frame.art = frame:CreateTexture(nil, "ARTWORK")
    frame.art:SetSize(70, 70)
    frame.art:SetPoint("CENTER", 0, 8)
    if frame.art.SetAtlas then
        frame.art:SetAtlas("Navigation-Tracked-Arrow", true)
    else
        frame.art:SetTexture("Interface\\Minimap\\MinimapArrow")
        frame.art:SetSize(56, 56)
    end

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.title:SetPoint("TOP", frame.art, "BOTTOM", 0, -2)
    frame.title:SetWidth(180)
    frame.title:SetJustifyH("CENTER")
    frame.title:SetTextColor(0.90, 0.78, 0.42)

    frame.distance = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.distance:SetPoint("TOP", frame.title, "BOTTOM", 0, -2)
    frame.distance:SetWidth(180)
    frame.distance:SetJustifyH("CENTER")

    frame:Hide()
    anchor()
    return frame
end

local function hideFrame()
    if frame then
        frame:Hide()
    end
    aim = nil
    lastAngle = nil
    holdSpfArrow(false)
end

-- Map fractions: x grows east, y grows south. Facing is CCW from north, so west
-- is positive — same convention as Shortest Path Forever's UnitPosition math.
local function mapBearing(fromX, fromY, toX, toY)
    local east = toX - fromX
    local south = toY - fromY
    return math.atan2(-east, -south)
end

local function paint(elapsed)
    if not enabled() then
        hideFrame()
        return
    end
    local place = JustLevelArrow.AimPlace(JustLevel and JustLevel.steps, pathingId())
    if not place then
        hideFrame()
        return
    end

    local facing = GetPlayerFacing and GetPlayerFacing()
    if type(facing) ~= "number" then
        hideFrame()
        return
    end

    local playerMap, pmx, pmy = playerMapPos()
    if not playerMap then
        hideFrame()
        return
    end

    local bearing
    local yards
    if playerMap == place.map then
        bearing = mapBearing(pmx, pmy, place.x, place.y)
        local wx1, wy1 = worldOf(playerMap, pmx, pmy)
        local wx2, wy2 = worldOf(place.map, place.x, place.y)
        if wx1 and wx2 then
            local dx, dy = wx2 - wx1, wy2 - wy1
            yards = math.sqrt(dx * dx + dy * dy)
        else
            local dx, dy = place.x - pmx, place.y - pmy
            yards = math.sqrt(dx * dx + dy * dy) * 1000
        end
    else
        local px, py, playerContinent = worldOf(playerMap, pmx, pmy)
        local tx, ty, targetContinent = worldOf(place.map, place.x, place.y)
        if not (px and tx) then
            hideFrame()
            return
        end
        if playerContinent and targetContinent and playerContinent ~= targetContinent then
            hideFrame()
            return
        end
        bearing = JustLevelArrow.Bearing(px, py, tx, ty)
        local dx, dy = tx - px, ty - py
        yards = math.sqrt(dx * dx + dy * dy)
    end

    -- Navigation-Tracked-Arrow points down at rest; rotate from facing to the goal.
    local wanted = JustLevelArrow.TurnDelta(bearing, facing) + PI
    local delta = lastAngle and JustLevelArrow.TurnDelta(wanted, lastAngle) or 0
    if math.abs(delta) > SETTLED then
        lastAngle = (lastAngle + delta * (1 - math.exp(-EASE * (elapsed or POLL)))) % TWO_PI
    else
        lastAngle = wanted % TWO_PI
    end

    local title = place.title or "Step"
    if #title > 28 then
        title = string.sub(title, 1, 27) .. "…"
    end

    build()
    holdSpfArrow(pathingId() == "spf")
    frame.art:SetRotation(lastAngle)
    frame.title:SetText(title)
    frame.distance:SetText(formatYards(yards or 0))
    local turn = JustLevelArrow.TurnDelta(bearing, facing)
    if math.abs(turn) > BEHIND then
        frame:SetAlpha(BEHIND_ALPHA)
    else
        frame:SetAlpha(1)
    end
    if not frame:IsShown() then
        anchor()
        frame:Show()
    end
    aim = place
    lastFacing = facing
end

local function ensureTicker()
    if ticker or not (C_Timer and C_Timer.NewTicker) then
        return
    end
    ticker = C_Timer.NewTicker(POLL, function()
        paint(POLL)
    end)
end

function JustLevelArrow.Refresh()
    if not enabled() then
        hideFrame()
        return
    end
    ensureTicker()
    paint(POLL)
end

function JustLevelArrow.Shutdown()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
    hideFrame()
end

function JustLevelArrow.IsShown()
    return frame ~= nil and frame:IsShown()
end

function JustLevelArrow.CurrentAim()
    return aim
end
