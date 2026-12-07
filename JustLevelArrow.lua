-- Directional arrow for the current pathing stop.
-- Shortest Path Forever and EasyFind plan the route. This frame points at the
-- next bend or step so there is always a visible arrow, even when those
-- addons keep theirs hidden.

JustLevelArrow = JustLevelArrow or {}

local PI = math.pi
local TWO_PI = PI * 2
local POLL = 0.05
local EASE = 14
local SETTLED = 0.002
local BEHIND = PI * 0.55
local BEHIND_ALPHA = 0.45
-- Under the character, same band EasyFind's GPS arrow uses.
local HOME_Y = -130
local SIZE = 56

local frame
local ticker
local aim
local lastAngle
local artKind
local hideReason

local function db()
    return JustLevelDB
end

local function enabled()
    local saved = db()
    return saved ~= nil and saved.enabled ~= false and saved.arrow ~= false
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

-- Counter-clockwise from north: world x grows north, world y grows west.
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
    if type(step) ~= "table" or step.skipped then
        return nil
    end
    if JustLevelData and JustLevelData.PlaceOf then
        return JustLevelData.PlaceOf(step)
    end
    if type(step.map) ~= "number" or step.map <= 0
        or type(step.x) ~= "number" or type(step.y) ~= "number" then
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

-- JustLevel's owner id for Shortest Path Forever. Guidance is only trusted
-- while that route is still on the first stop; a later stop would pull the
-- arrow off step 1 in the quest log.
local SPF_OWNER = "JustLevel"

local function placeFromGuidance()
    local api = ShortestPathForever and ShortestPathForever.API
    if type(api) ~= "table" or type(api.Guidance) ~= "function" then
        return nil
    end
    if type(api.version) ~= "number" or api.version < 1 or api.version > 2 then
        return nil
    end
    -- Without CurrentStop, Guidance may belong to another route. Stay on the step.
    if type(api.CurrentStop) ~= "function" then
        return nil
    end
    local stopOk, index = pcall(api.CurrentStop, SPF_OWNER)
    if not (stopOk and type(index) == "number") then
        return nil
    end
    -- SPF advanced past the first submitted stop; the quest log's step 1 leads.
    if index ~= 1 then
        return nil
    end
    local ok, point = pcall(api.Guidance)
    if not ok or type(point) ~= "table" then
        return nil
    end
    if type(point.map) ~= "number" or type(point.x) ~= "number" or type(point.y) ~= "number" then
        return nil
    end
    return {
        map = point.map,
        x = point.x,
        y = point.y,
        title = type(point.title) == "string" and point.title or nil,
        source = "spf",
    }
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

local function formatYards(yards)
    if type(yards) ~= "number" then
        return ""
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
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, HOME_Y)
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

-- Point-down art: rotation 0 aims south. EasyFind's HQ arrow, then Forever's
-- navigation atlas, then the minimap arrow, then a plain gold chevron glyph.
local function applyArt(texture)
    local easy = "Interface\\AddOns\\EasyFind\\MapSearch\\Images\\arrow-hq"
    if texture.SetTexture and EasyFind then
        texture:SetTexture(easy)
        if texture.GetTexture and texture:GetTexture() then
            artKind = "easyfind"
            texture:SetSize(SIZE, SIZE)
            return true, true
        end
    end
    if texture.SetAtlas then
        local ok = pcall(texture.SetAtlas, texture, "Navigation-Tracked-Arrow", true)
        if ok then
            artKind = "atlas"
            texture:SetSize(SIZE, SIZE)
            return true, true
        end
    end
    if texture.SetTexture then
        texture:SetTexture("Interface\\Minimap\\MinimapArrow")
        artKind = "minimap"
        texture:SetSize(SIZE, SIZE)
        -- Minimap arrow points up at rest.
        return true, false
    end
    return false, true
end

local function build()
    if frame then
        return frame
    end
    frame = CreateFrame("Frame", "JustLevelArrowFrame", UIParent)
    frame:SetSize(120, 120)
    frame:SetFrameStrata("HIGH")
    frame:SetFrameLevel(100)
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
    frame:SetScript("OnUpdate", function(_, elapsed)
        JustLevelArrow._Paint(elapsed)
    end)

    frame.art = frame:CreateTexture(nil, "ARTWORK")
    frame.art:SetPoint("CENTER", 0, 12)
    local ok, pointsDown = applyArt(frame.art)
    frame.pointsDown = pointsDown and true or false
    if not ok then
        frame.art:Hide()
        frame.glyph = frame:CreateFontString(nil, "ARTWORK")
        frame.glyph:SetFontObject(GameFontNormalHuge)
        frame.glyph:SetPoint("CENTER", 0, 12)
        frame.glyph:SetText("V")
        frame.glyph:SetTextColor(0.95, 0.82, 0.35)
        frame.pointsDown = true
        artKind = "glyph"
    end

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.title:SetPoint("TOP", frame, "CENTER", 0, -28)
    frame.title:SetWidth(200)
    frame.title:SetJustifyH("CENTER")
    frame.title:SetTextColor(0.95, 0.82, 0.35)

    frame.distance = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.distance:SetPoint("TOP", frame.title, "BOTTOM", 0, -2)
    frame.distance:SetWidth(200)
    frame.distance:SetJustifyH("CENTER")

    frame:Hide()
    anchor()
    return frame
end

local function hideFrame(reason)
    hideReason = reason or hideReason
    if frame then
        frame:Hide()
    end
    aim = nil
    lastAngle = nil
end

-- Map fractions: x grows east, y grows south. Facing is CCW from north.
local function mapBearing(fromX, fromY, toX, toY)
    local east = toX - fromX
    local south = toY - fromY
    return math.atan2(-east, -south)
end

local function readableFacing()
    if not GetPlayerFacing then
        return nil
    end
    local facing = GetPlayerFacing()
    if type(facing) ~= "number" then
        return nil
    end
    if canaccessvalue and not canaccessvalue(facing) then
        return nil
    end
    return facing
end

function JustLevelArrow._Paint(elapsed)
    if not enabled() then
        hideFrame("off")
        return
    end
    local place = JustLevelArrow.AimPlace(JustLevel and JustLevel.steps, pathingId())
    if not place then
        hideFrame("no step")
        return
    end

    build()

    local title = place.title or "Step"
    if #title > 28 then
        title = string.sub(title, 1, 27) .. "..."
    end
    frame.title:SetText(title)

    local facing = readableFacing()
    local playerMap, pmx, pmy = playerMapPos()
    local bearing
    local yards

    if playerMap and facing then
        if playerMap == place.map then
            bearing = mapBearing(pmx, pmy, place.x, place.y)
            local wx1, wy1 = worldOf(playerMap, pmx, pmy)
            local wx2, wy2 = worldOf(place.map, place.x, place.y)
            if wx1 and wx2 then
                local dx, dy = wx2 - wx1, wy2 - wy1
                yards = math.sqrt(dx * dx + dy * dy)
            end
        else
            local px, py, playerContinent = worldOf(playerMap, pmx, pmy)
            local tx, ty, targetContinent = worldOf(place.map, place.x, place.y)
            if px and tx and not (playerContinent and targetContinent and playerContinent ~= targetContinent) then
                bearing = JustLevelArrow.Bearing(px, py, tx, ty)
                local dx, dy = tx - px, ty - py
                yards = math.sqrt(dx * dx + dy * dy)
            end
        end
    end

    frame.distance:SetText(formatYards(yards))

    if bearing and facing then
        local base = JustLevelArrow.TurnDelta(bearing, facing)
        local wanted = frame.pointsDown and (base + PI) or base
        local delta = lastAngle and JustLevelArrow.TurnDelta(wanted, lastAngle) or 0
        if math.abs(delta) > SETTLED then
            lastAngle = (lastAngle + delta * (1 - math.exp(-EASE * (elapsed or POLL)))) % TWO_PI
        else
            lastAngle = wanted % TWO_PI
        end
        if frame.art and frame.art.SetRotation then
            frame.art:SetRotation(lastAngle)
        end
        if math.abs(base) > BEHIND then
            frame:SetAlpha(BEHIND_ALPHA)
        else
            frame:SetAlpha(1)
        end
    else
        frame:SetAlpha(1)
        if frame.art and frame.art.SetRotation then
            frame.art:SetRotation(frame.pointsDown and PI or 0)
        end
    end

    if not frame:IsShown() then
        anchor()
        frame:Show()
    end
    aim = place
    hideReason = nil
end

local function ensureTicker()
    -- OnUpdate on the frame is the main loop. A ticker keeps painting while
    -- the frame is hidden so it can reappear when a step arrives.
    if ticker or not (C_Timer and C_Timer.NewTicker) then
        return
    end
    ticker = C_Timer.NewTicker(POLL, function()
        if frame and frame:IsShown() then
            return
        end
        JustLevelArrow._Paint(POLL)
    end)
end

function JustLevelArrow.Refresh()
    if not enabled() then
        hideFrame("off")
        return
    end
    ensureTicker()
    JustLevelArrow._Paint(POLL)
end

function JustLevelArrow.Shutdown()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
    hideFrame("shutdown")
end

function JustLevelArrow.IsShown()
    return frame ~= nil and frame:IsShown()
end

function JustLevelArrow.CurrentAim()
    return aim
end

function JustLevelArrow.Status()
    local steps = JustLevel and JustLevel.steps
    local place = JustLevelArrow.AimPlace(steps, pathingId())
    local stepCount = 0
    local mapped = 0
    if type(steps) == "table" then
        for i = 1, #steps do
            local step = steps[i]
            if type(step) == "table" and not step.skipped then
                stepCount = stepCount + 1
                if type(step.map) == "number" and step.map > 0
                    and type(step.x) == "number" and type(step.y) == "number" then
                    mapped = mapped + 1
                end
            end
        end
    end
    local reason = hideReason
    if not place and stepCount > 0 and mapped == 0 then
        reason = string.format("%d listed steps have no map pin", stepCount)
    elseif not place and stepCount > 0 then
        reason = hideReason or "no aimable step"
    end
    return {
        enabled = enabled(),
        shown = JustLevelArrow.IsShown(),
        art = artKind,
        pathing = pathingId(),
        reason = reason,
        aim = place,
        steps = stepCount,
        mapped = mapped,
    }
end
