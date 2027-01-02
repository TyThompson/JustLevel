-- Directional arrow for the current pathing stop.
-- Shortest Path Forever and EasyFind plan the route. This frame points at the
-- next bend on that path, so a curve is followed instead of a straight line
-- to the stop at the end. The current step is the aim when those addons stay quiet.
-- PathLab and ZugZugGo draw their own route when selected; the Built-in arrow stays off.
-- WaypointUI, when loaded, styles the active pathing pin rather than replacing Route.
-- TomTom, when loaded, can hold a waypoint on the current step rather than replacing Route.
-- Navigate on a quest card replaces that step until the card is finished or
-- the player changes the waypoint. It is the same arrow.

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

local type = type
local sqrt = math.sqrt
local atan2 = math.atan2
local abs = math.abs
local exp = math.exp
local floor = math.floor
local format = string.format
local sub = string.sub

-- One aim record for the paint path. Callers of AimPlace still get their own table.
local aimSlot = {}
local titleSlot = {}
local easyPin = {}
local leaveStep = { map = nil }
local leaveDest = { map = nil }
local mapVector
local mapVectorCtor
local pathingRaw
local pathingNorm
local aimAccum = 0
local havePlace = false
local cachedBearing
local shownTitle
local shownYards
local shownAlpha
local shownAngle

local function db()
    return JustLevelDB
end

local function enabled()
    local saved = db()
    return saved ~= nil and saved.enabled ~= false and saved.arrow ~= false
end

local function pathingId()
    local raw = db() and db().pathing
    if raw == pathingRaw and pathingNorm then
        return pathingNorm
    end
    pathingRaw = raw
    if JustLevelPath and JustLevelPath.Normalize then
        pathingNorm = JustLevelPath.Normalize(raw)
    else
        pathingNorm = "builtin"
    end
    return pathingNorm
end

local function contextTax()
    local saved = db()
    return saved and saved.contextSwitchYards
end

-- Shorter signed turn from a to b, in (-pi, pi].
function JustLevelArrow.TurnDelta(to, from)
    return (to - from + PI) % TWO_PI - PI
end

-- Counter-clockwise from north: world x grows north, world y grows west.
function JustLevelArrow.Bearing(fromX, fromY, toX, toY)
    return atan2(toY - fromY, toX - fromX)
end

-- How far along a straight stretch the arrow may look, in yards. A turn
-- inside that window is the aim: looking past it cuts the corner.
local AHEAD = 20
local TURN = 0.70710678118

local cumScratch = { 0 }

local function bendVertex(pts, cum, v)
    local x, y = pts[2 * v - 1], pts[2 * v]
    local yards = cum[v]
    if type(x) ~= "number" or type(y) ~= "number" or type(yards) ~= "number" then
        return nil
    end
    return x, y, yards
end

-- The point to walk toward on a path. pts is x,y pairs. cum[v] is yards at
-- vertex v; along is how far the player already is. The last vertex is the
-- stop, and it leads only once every earlier bend is behind.
function JustLevelArrow.NextBend(pts, cum, along)
    if type(pts) ~= "table" then
        return nil
    end
    local n = floor(#pts / 2)
    if n < 1 then
        return nil
    end
    along = type(along) == "number" and along or 0
    if along < 0 then
        along = 0
    end
    if type(cum) ~= "table" then
        for i = #cumScratch, 2, -1 do
            cumScratch[i] = nil
        end
        cumScratch[1] = 0
        cum = cumScratch
        for v = 2, n do
            local x1, y1 = pts[2 * v - 3], pts[2 * v - 2]
            local x2, y2 = pts[2 * v - 1], pts[2 * v]
            if type(x1) ~= "number" or type(y1) ~= "number" or type(x2) ~= "number" or type(y2) ~= "number" then
                return nil
            end
            local dx, dy = x2 - x1, y2 - y1
            cum[v] = cum[v - 1] + sqrt(dx * dx + dy * dy)
        end
    end
    local aimAt
    for v = 1, n do
        local x, _, yards = bendVertex(pts, cum, v)
        if not x then
            return nil
        end
        if yards > along then
            aimAt = v
            break
        end
    end
    if not aimAt then
        return bendVertex(pts, cum, n)
    end
    if aimAt == 1 or aimAt >= n then
        return bendVertex(pts, cum, aimAt)
    end
    local ax, ay = bendVertex(pts, cum, aimAt)
    local px, py = bendVertex(pts, cum, aimAt - 1)
    local hx, hy = ax - px, ay - py
    local hlen = sqrt(hx * hx + hy * hy)
    if hlen <= 0 then
        return ax, ay
    end
    local limit = along + AHEAD
    for v = aimAt + 1, n do
        local x, y, yards = bendVertex(pts, cum, v)
        if not x or yards > limit then
            break
        end
        local bx, by = bendVertex(pts, cum, v - 1)
        local dx, dy = x - bx, y - by
        local dlen = sqrt(dx * dx + dy * dy)
        if dlen <= 0 or (dx * hx + dy * hy) / (dlen * hlen) < TURN then
            break
        end
        aimAt = v
        ax, ay = x, y
    end
    return ax, ay
end

local function vectorAt(x, y)
    local ctor = CreateVector2D
    if type(ctor) ~= "function" then
        return nil
    end
    if mapVector and mapVectorCtor == ctor then
        if mapVector.SetXY then
            mapVector:SetXY(x, y)
        else
            mapVector.x = x
            mapVector.y = y
        end
        return mapVector
    end
    mapVectorCtor = ctor
    mapVector = ctor(x, y)
    return mapVector
end

local function worldOf(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    if type(map) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local vec = vectorAt(x, y)
    if not vec then
        return nil
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, vec)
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

local function writePlace(dest, map, x, y, title, source, destMap, npcId)
    dest.map = map
    dest.x = x
    dest.y = y
    dest.title = title
    dest.source = source
    dest.destMap = destMap
    dest.npcId = npcId
    return dest
end

local function placeFromStep(step, dest)
    if type(step) ~= "table" or step.skipped then
        return nil
    end
    if JustLevelData and JustLevelData.PlaceOf then
        local place = JustLevelData.PlaceOf(step)
        if not place then
            return nil
        end
        return writePlace(dest, place.map, place.x, place.y, place.title, place.source, place.destMap, place.npcId)
    end
    if type(step.map) ~= "number" or step.map <= 0
        or type(step.x) ~= "number" or type(step.y) ~= "number" then
        return nil
    end
    local title = step.routeTitle or step.title
    if type(title) ~= "string" or title == "" then
        title = "Step"
    end
    return writePlace(dest, step.map, step.x, step.y, title, "step", nil, nil)
end

-- JustLevel's owner id for Shortest Path Forever. Guidance is only trusted
-- while that route is still on the first stop; a later stop would pull the
-- arrow off step 1 in the quest log.
local SPF_OWNER = "JustLevel"

local function placeFromGuidance(dest)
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
    local ok, guidance = pcall(api.Guidance)
    if not ok or type(guidance) ~= "table" then
        return nil
    end
    -- Guidance is the leg under way: point is the next bend, waypoints are
    -- every bend, and index says which one point is. An older answer was
    -- the bend itself. The last waypoint is the stop.
    local point = guidance.point
    if type(point) ~= "table" or type(point.map) ~= "number"
        or type(point.x) ~= "number" or type(point.y) ~= "number" then
        local waypoints = guidance.waypoints
        local at = guidance.index
        if type(waypoints) == "table" and type(at) == "number" then
            point = waypoints[at]
        end
    end
    if (type(point) ~= "table" or type(point.map) ~= "number")
        and guidance.point == nil and guidance.waypoints == nil then
        point = guidance
    end
    if type(point) ~= "table" or type(point.map) ~= "number"
        or type(point.x) ~= "number" or type(point.y) ~= "number" then
        return nil
    end
    local title = point.title
    if type(title) ~= "string" then
        title = guidance.title
    end
    -- The last waypoint is the stop the arrow is walking toward. The point
    -- itself may only be the next bend, still in this zone.
    local destMap = point.map
    local endX, endY = point.x, point.y
    local waypoints = guidance.waypoints
    if type(waypoints) == "table" then
        local last = waypoints[#waypoints]
        if type(last) == "table" and type(last.map) == "number" then
            destMap = last.map
            if type(last.x) == "number" and type(last.y) == "number" then
                endX, endY = last.x, last.y
            end
        end
    end
    local place = writePlace(dest, point.map, point.x, point.y, type(title) == "string" and title or nil, "spf", destMap, nil)
    place.destX = endX
    place.destY = endY
    return place
end

local function projectWorld(continent, wx, wy)
    if not (C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D) then
        return nil
    end
    if type(continent) ~= "number" or type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    local vec = vectorAt(wx, wy)
    if not vec then
        return nil
    end
    local ok, map, pos = pcall(C_Map.GetMapPosFromWorldPos, continent, vec)
    if not ok or type(map) ~= "number" or map <= 0 or type(pos) ~= "table" then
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

-- EasyFind's destination action is the end of the trip. The walk itself is
-- the follower's path, in world yards, when that addon is drawing one.
local function easyFollowPoint()
    local ns = EasyFind and EasyFind._ns
    local follow = ns and ns.GPSFollow
    if type(follow) ~= "table" or type(follow.Now) ~= "function" then
        return nil
    end
    local ok, now = pcall(follow.Now)
    if not ok or type(now) ~= "table" or type(now.ci) ~= "number" then
        return nil
    end
    local wx, wy
    local path = now.path
    if type(path) == "table" then
        wx, wy = JustLevelArrow.NextBend(path.pts, path.cum, now.along)
    end
    if type(wx) ~= "number" then
        wx, wy = now.tx, now.ty
    end
    return projectWorld(now.ci, wx, wy)
end

local function placeFromEasyFind(dest)
    local api = EasyFind and EasyFind.API
    easyPin.map = nil
    if type(api) == "table" and type(api.CallAction) == "function" and type(api.HasAction) == "function" then
        local hasOk, has = pcall(api.HasAction, "gps", "destination")
        if hasOk and has then
            local foundOk, found = pcall(api.CallAction, "gps", "destination")
            if foundOk and type(found) == "table"
                and type(found.mapID) == "number" and type(found.x) == "number" and type(found.y) == "number" then
                writePlace(
                    easyPin, found.mapID, found.x, found.y,
                    type(found.name) == "string" and found.name or nil,
                    "easyfind", found.mapID, nil
                )
            end
        end
    end
    local map, x, y = easyFollowPoint()
    if map then
        local place = writePlace(dest, map, x, y, easyPin.map and easyPin.title or nil, "easyfind", easyPin.map, nil)
        if easyPin.map then
            place.destX = easyPin.x
            place.destY = easyPin.y
        end
        return place
    end
    if not easyPin.map then
        return nil
    end
    local place = writePlace(dest, easyPin.map, easyPin.x, easyPin.y, easyPin.title, "easyfind", easyPin.destMap, nil)
    place.destX = easyPin.x
    place.destY = easyPin.y
    return place
end

local function titleFromSteps(steps)
    if type(steps) ~= "table" then
        return nil
    end
    for i = 1, #steps do
        local place = placeFromStep(steps[i], titleSlot)
        if place and place.title then
            return place.title
        end
    end
    return nil
end

-- The quest log's first place the arrow can walk to.
local function stepPlace(steps, dest)
    if type(steps) ~= "table" then
        return nil
    end
    -- The door and the inside pins wait until a quest item in the bags is used.
    local holding = JustLevelFilter and JustLevelFilter.HoldingStarter and JustLevelFilter.HoldingStarter(steps)
    for i = 1, #steps do
        local step = steps[i]
        if not (holding and type(step) == "table" and (step.kind == "enter" or step.insideDungeon)) then
            local place = placeFromStep(step, dest)
            if place then
                return place
            end
        end
    end
    return nil
end

-- A context switch tax already chose that step over a nearer pin in another
-- zone. Guidance aimed at the other zone would pull the arrow off the quest
-- log. A cave counts as the zone around it. A bend on the way to the chosen
-- step stays.
local function guidanceLeaves(place, steps, taxYards)
    if not (JustLevelFilter and JustLevelFilter.ClampContextSwitch) then
        return false
    end
    if JustLevelFilter.ClampContextSwitch(taxYards) <= 0 then
        return false
    end
    if type(place) ~= "table" or type(place.destMap) ~= "number" then
        return false
    end
    local step = stepPlace(steps, titleSlot)
    if not step or type(step.map) ~= "number" then
        return false
    end
    if JustLevelFilter.LeavesZone then
        leaveStep.map = step.map
        leaveDest.map = place.destMap
        return JustLevelFilter.LeavesZone(leaveStep, leaveDest)
    end
    return place.destMap ~= step.map
end

-- One manual pin. Nil until Navigate is chosen. The same record is the
-- pathing stop, so the arrow and the route cannot disagree.
local navigate
local questScratch = { inLog = false, complete = false, objectiveFinished = false }

local function objectiveIndex(key)
    if type(key) ~= "string" then
        return nil
    end
    local digits = key:match(":(%d+)$")
    if not digits then
        return nil
    end
    return tonumber(digits)
end

local function questInLog(questId)
    if type(questId) ~= "number" or questId <= 0 then
        return false
    end
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questId)
        if ok and type(index) == "number" and index > 0 then
            return true
        end
    end
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
        return false
    end
    local countOk, count = pcall(C_QuestLog.GetNumQuestLogEntries)
    if not countOk or type(count) ~= "number" then
        return false
    end
    for i = 1, count do
        local infoOk, info = pcall(C_QuestLog.GetInfo, i)
        if infoOk and type(info) == "table" and not info.isHeader and info.questID == questId then
            return true
        end
    end
    return false
end

local function objectiveTextMatches(nav, list)
    if type(list) ~= "table" then
        return false
    end
    local at = type(nav.index) == "number" and list[nav.index] or nil
    if type(at) == "table" and at.finished then
        return true
    end
    if type(nav.label) ~= "string" or not JustLevelFilter then
        return false
    end
    for i = 1, #list do
        local obj = list[i]
        if type(obj) == "table" and obj.finished then
            local have = JustLevelFilter.KillTargetName(obj.text) or JustLevelFilter.ObjectiveLabel(obj.text)
            if have == nav.label then
                return true
            end
        end
    end
    return false
end

local function readQuest(nav)
    local id = nav.questId
    questScratch.inLog = questInLog(id)
    questScratch.complete = false
    questScratch.objectiveFinished = false
    if JustLevelGuides and JustLevelGuides.QuestCompleted and JustLevelGuides.QuestCompleted(id) then
        questScratch.complete = true
    end
    if not questScratch.complete and C_QuestLog and C_QuestLog.GetQuestObjectives then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, id)
        if ok then
            questScratch.objectiveFinished = objectiveTextMatches(nav, list)
        end
    end
    return questScratch
end

-- The listed card finishes on its own flag or a full count. Once it has left
-- the pane, the quest log has to say that objective is done. Asking the log
-- on every paint is limited to a card that is already gone, and then to
-- twice a second.
local function cardFinished(nav, steps)
    if type(steps) ~= "table" then
        steps = JustLevel and JustLevel.steps
    end
    local report = JustLevelFilter and JustLevelFilter.NavigateCardState
    if not report then
        return false
    end
    local state = report(nav, steps)
    if state == "done" then
        return true
    end
    if state ~= "absent" then
        return false
    end
    local now = GetTime and GetTime()
    if type(now) == "number" and type(nav.asked) == "number" and (now - nav.asked) < 0.5 then
        return false
    end
    if type(now) == "number" then
        nav.asked = now
    end
    return report(nav, steps, readQuest(nav)) == "done"
end

local function currentWaypoint(steps)
    local nav = navigate
    if not nav then
        return nil
    end
    if cardFinished(nav, steps) then
        navigate = nil
        return nil
    end
    return nav
end

-- Guidance is the path to this pin only when the path ends on it. A bend
-- toward step 1 is still the old route.
local function endsAt(place, nav)
    if type(place) ~= "table" or place.destMap ~= nav.map then
        return false
    end
    local x, y = place.destX, place.destY
    if type(x) ~= "number" or type(y) ~= "number" then
        return false
    end
    local dx = x - nav.x
    local dy = y - nav.y
    if dx < 0 then
        dx = -dx
    end
    if dy < 0 then
        dy = -dy
    end
    return dx <= 0.0005 and dy <= 0.0005
end

local function fillAim(steps, pathing, taxYards, dest)
    local had = navigate ~= nil
    local nav = currentWaypoint(steps)
    if had and not nav and JustLevel and JustLevel.Retarget and not JustLevel.retargeting then
        JustLevel.Retarget()
    end
    if nav then
        pathing = pathing or pathingId()
        local guided
        if pathing == "spf" then
            guided = placeFromGuidance(dest)
        elseif pathing == "easyfind" then
            guided = placeFromEasyFind(dest)
        end
        if guided and endsAt(guided, nav) then
            if not guided.title then
                guided.title = nav.title
            end
            return guided
        end
        return writePlace(dest, nav.map, nav.x, nav.y, nav.title, "step", nav.map, nil)
    end
    -- Ready fly: walk to the roost that boards the hop, not the land spot.
    local board = JustLevelFlights and JustLevelFlights.BoardPlace and JustLevelFlights.BoardPlace()
    if board then
        return writePlace(dest, board.map, board.x, board.y, board.title, "flight", board.map, nil)
    end
    pathing = pathing or pathingId()
    local place
    if pathing == "spf" then
        place = placeFromGuidance(dest)
    elseif pathing == "easyfind" then
        place = placeFromEasyFind(dest)
    end
    if place and guidanceLeaves(place, steps, taxYards) then
        place = nil
    end
    if place then
        if not place.title then
            place.title = titleFromSteps(steps)
        end
        return place
    end
    return stepPlace(steps, dest)
end

function JustLevelArrow.IsWaypoint(step)
    if not navigate or not JustLevelFilter then
        return false
    end
    -- An unaccepted quest aims at its pickup. Any card of that quest is the
    -- same Navigate choice, so Stop Navigating shows on the card you used.
    if navigate.unloggedPickup and type(step) == "table" and step.questId == navigate.questId then
        return true
    end
    return JustLevelFilter.SameNavigateCard(step, navigate) and true or false
end

local pickupScratch = {}

-- Quest not in the log: walk to the known pickup. Nil when that pin is unknown.
function JustLevelArrow.NavigateStop(step)
    if type(step) ~= "table" or not JustLevelFilter then
        return nil
    end
    local questId = step.questId
    local unlogged = type(questId) == "number" and questId > 0 and not step.inLog and not questInLog(questId)
    local showLevel = JustLevelDB and JustLevelDB.showQuestLevel and true or false
    if unlogged and JustLevelFilter.PickupNavigateStop then
        local pickup = JustLevelFilter.NavigatePickupStep and JustLevelFilter.NavigatePickupStep(step, JustLevel and JustLevel.steps)
        if not pickup and JustLevelData and JustLevelData.PlaceOf then
            pickupScratch.kind = "pickup"
            pickupScratch.questId = questId
            pickupScratch.title = step.title
            pickupScratch.questLevel = step.questLevel
            pickupScratch.key = nil
            pickupScratch.map = nil
            pickupScratch.x = nil
            pickupScratch.y = nil
            pickupScratch.npcId = nil
            pickupScratch.objectId = nil
            pickupScratch.targets = nil
            pickupScratch.skipped = nil
            pickupScratch.activateItem = nil
            pickupScratch.insideDungeon = nil
            pickupScratch.stopKind = "pickup"
            if JustLevelData.PlaceOf(pickupScratch) then
                pickup = pickupScratch
            end
        end
        if pickup then
            local stop = JustLevelFilter.PickupNavigateStop(pickup, showLevel)
            if stop then
                return stop, pickup
            end
        end
    end
    if not JustLevelFilter.RouteStop then
        return nil
    end
    local stop = JustLevelFilter.RouteStop(step, showLevel, true)
    -- A pickup card still carries a quest id. Pathing must walk the pin, not
    -- a quest waypoint the log does not have yet.
    if unlogged and stop then
        stop.questID = nil
    end
    return stop
end

-- True when this card becomes the pin. False when the same card clears it.
-- Nil when the card has nowhere to walk.
function JustLevelArrow.ToggleWaypoint(step)
    if JustLevelArrow.IsWaypoint(step) then
        navigate = nil
        return false
    end
    if type(step) ~= "table" then
        return nil
    end
    local stop, pickup = JustLevelArrow.NavigateStop(step)
    if not stop then
        return nil
    end
    local aim = pickup or step
    local who = aim.npcName
    if type(who) ~= "string" or who == "" then
        local target = aim.targets and aim.targets[1]
        who = target and target.name
    end
    if type(who) == "string" and who ~= "" then
        stop.npcName = who
    end
    local label
    if aim.gatherQuest and JustLevelGuides and JustLevelGuides.GatherPinText then
        label = JustLevelGuides.GatherPinText(aim.gatherQuest)
    end
    if not label and JustLevelFilter and JustLevelFilter.KillTargetName then
        label = JustLevelFilter.KillTargetName(aim.detail)
    end
    if not label and JustLevelFilter and JustLevelFilter.ObjectiveLabel then
        label = JustLevelFilter.ObjectiveLabel(aim.detail)
    end
    navigate = {
        key = type(aim.key) == "string" and aim.key ~= "" and aim.key or nil,
        questId = aim.questId or step.questId,
        kind = pickup and "pickup" or step.kind,
        label = label,
        index = objectiveIndex(aim.key),
        map = stop.map,
        x = stop.x,
        y = stop.y,
        title = stop.title,
        stop = stop,
        unloggedPickup = pickup and true or nil,
    }
    return true
end

-- The player cleared or replaced the pathing waypoint. The navigate pin
-- goes with it, and the caller puts step 1 back.
function JustLevelArrow.ReleaseManual()
    if not navigate then
        return false
    end
    navigate = nil
    return true
end

function JustLevelArrow.RouteStop()
    local nav = currentWaypoint(JustLevel and JustLevel.steps)
    if not nav then
        return nil
    end
    return nav.stop
end

function JustLevelArrow.AimPlace(steps, pathing, taxYards)
    return fillAim(steps, pathing, taxYards, {})
end

local function formatYards(yards)
    if type(yards) ~= "number" then
        return ""
    end
    if yards < 1000 then
        return format("%.0f yd", yards)
    end
    return format("%.1f k", yards / 1000)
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

-- Above build: the OnUpdate off-gate has to close over this local. A later
-- local function is a different variable, and the call would hit a nil global.
local function hideFrame(reason)
    hideReason = reason or hideReason
    if frame then
        frame:Hide()
    end
    aim = nil
    lastAngle = nil
    havePlace = false
    cachedBearing = nil
    shownTitle = nil
    shownYards = nil
    shownAlpha = nil
    shownAngle = nil
    aimAccum = POLL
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
        if not enabled() then
            hideFrame("off")
            return
        end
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

-- Map fractions: x grows east, y grows south. Facing is CCW from north.
local function mapBearing(fromX, fromY, toX, toY)
    local east = toX - fromX
    local south = toY - fromY
    return atan2(-east, -south)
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

local function paintAlpha(alpha)
    if shownAlpha == alpha then
        return
    end
    shownAlpha = alpha
    frame:SetAlpha(alpha)
end

local function paintAngle(angle)
    if shownAngle == angle then
        return
    end
    shownAngle = angle
    if frame.art and frame.art.SetRotation then
        frame.art:SetRotation(angle)
    end
end

-- Show one aim pin. Bearing and yards wait for a facing and a map when the
-- client has them; the frame still comes up so Refresh can stay light.
local function showAim(place)
    if not place then
        hideFrame("no step")
        return false
    end
    build()
    local title = place.title or "Step"
    if #title > 28 then
        title = sub(title, 1, 27) .. "..."
    end
    if title ~= shownTitle then
        shownTitle = title
        frame.title:SetText(title)
    end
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
                yards = sqrt(dx * dx + dy * dy)
            end
        else
            local px, py, playerContinent = worldOf(playerMap, pmx, pmy)
            local tx, ty, targetContinent = worldOf(place.map, place.x, place.y)
            if px and tx and not (playerContinent and targetContinent and playerContinent ~= targetContinent) then
                bearing = JustLevelArrow.Bearing(px, py, tx, ty)
                local dx, dy = tx - px, ty - py
                yards = sqrt(dx * dx + dy * dy)
            end
        end
    end
    local yardsText = formatYards(yards)
    if yardsText ~= shownYards then
        shownYards = yardsText
        frame.distance:SetText(yardsText)
    end
    cachedBearing = bearing
    havePlace = true
    aim = place
    hideReason = nil
    if not frame:IsShown() then
        anchor()
        frame:Show()
    end
    return true
end

local function refreshAim()
    return showAim(fillAim(JustLevel and JustLevel.steps, pathingId(), contextTax(), aimSlot))
end

-- Navigate pin or the quest-log step only. EasyFind and SPF stay off this
-- path so a finished publish does not pull their guidance on the same frame.
local function stepAim(steps)
    local nav = currentWaypoint(steps)
    if nav then
        return writePlace(aimSlot, nav.map, nav.x, nav.y, nav.title, "step", nav.map, nil)
    end
    return stepPlace(steps, aimSlot)
end

function JustLevelArrow._Paint(elapsed)
    if not enabled() then
        hideFrame("off")
        return
    end
    aimAccum = aimAccum + (elapsed or 0)
    if not havePlace or aimAccum >= POLL then
        aimAccum = 0
        if not refreshAim() then
            return
        end
    end
    if not frame or not havePlace then
        return
    end
    local facing = readableFacing()
    if cachedBearing and facing then
        local base = JustLevelArrow.TurnDelta(cachedBearing, facing)
        local wanted = frame.pointsDown and (base + PI) or base
        local delta = lastAngle and JustLevelArrow.TurnDelta(wanted, lastAngle) or 0
        if abs(delta) > SETTLED then
            lastAngle = (lastAngle + delta * (1 - exp(-EASE * (elapsed or POLL)))) % TWO_PI
        else
            lastAngle = wanted % TWO_PI
        end
        paintAngle(lastAngle)
        if abs(base) > BEHIND then
            paintAlpha(BEHIND_ALPHA)
        else
            paintAlpha(1)
        end
    else
        paintAlpha(1)
        paintAngle(frame.pointsDown and PI or 0)
    end
end

local function ensureTicker()
    -- OnUpdate on the frame is the main loop. A ticker keeps painting while
    -- the frame is hidden so it can reappear when a step arrives.
    if ticker or not (C_Timer and C_Timer.NewTicker) then
        return
    end
    ticker = C_Timer.NewTicker(POLL, function()
        if not enabled() then
            return
        end
        if frame and frame:IsShown() then
            return
        end
        JustLevelArrow._Paint(POLL)
    end)
end

-- Keep the arrow on the quest-log step. Pathing bends wait for a full paint
-- poll after this call, so a finished publish does not pull EasyFind / SPF
-- on the same frame as Refresh (aimAccum = POLL would force that).
function JustLevelArrow.Refresh()
    if not enabled() then
        hideFrame("off")
        return
    end
    ensureTicker()
    if not showAim(stepAim(JustLevel and JustLevel.steps)) then
        return
    end
    aimAccum = 0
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
    local place = JustLevelArrow.AimPlace(steps, pathingId(), contextTax())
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
