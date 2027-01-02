-- Which addon draws the route. Built-in is JustLevel's own arrow.
-- EasyFind walks the closest step. Shortest Path Forever, PathLab, and
-- ZugZugGo draw the route when that is the one selected. WaypointUI is not
-- a Route choice: when loaded it styles the active provider's map pin.
-- TomTom is not a Route choice either: when loaded it can hold a waypoint
-- on the current step. Neither external addon is asked for the score.
-- World yards do that.

JustLevelPath = JustLevelPath or {}

local SAME = 0.0005
local WAYPOINT_FLAG = "JustLevel"
local WAYPOINTUI_FOLDER = "WaypointUI"
local TOMTOM_FOLDER = "TomTom"

local CHOICES = {
    {
        id = "builtin",
        label = "Built-in",
        folders = {},
        aliases = { "builtin", "built-in", "built", "arrow", "jl", "justlevel" },
    },
    {
        id = "easyfind",
        label = "EasyFind",
        folders = { "EasyFind", "EasyFind_GPS" },
        aliases = { "easyfind", "easy", "gps", "easyfind gps" },
    },
    {
        id = "spf",
        label = "Shortest Path Forever",
        folders = { "ShortestPathForever" },
        aliases = { "spf", "shortest", "shortestpath", "forever", "shortest path", "shortest path forever" },
    },
    {
        id = "pathlab",
        label = "PathLab",
        folders = { "PathLab" },
        aliases = { "pathlab", "path lab", "precision", "precision pathfinding", "pathlab precision" },
    },
    {
        id = "zugzuggo",
        label = "ZugZugGo",
        folders = { "ZugZugGo" },
        aliases = { "zugzuggo", "zugzug", "zug", "zug zug go", "zug zug" },
    },
}

local function trimmed(text)
    if type(text) ~= "string" then
        return ""
    end
    return text:lower():match("^%s*(.-)%s*$") or ""
end

function JustLevelPath.Choices()
    local copy = {}
    for i = 1, #CHOICES do
        copy[i] = CHOICES[i]
    end
    return copy
end

function JustLevelPath.ByName(text)
    local key = trimmed(text)
    if key == "" then
        return nil
    end
    for i = 1, #CHOICES do
        local choice = CHOICES[i]
        if choice.id == key or choice.label:lower() == key then
            return choice
        end
        for a = 1, #choice.aliases do
            if choice.aliases[a] == key then
                return choice
            end
        end
    end
    return nil
end

function JustLevelPath.Normalize(id)
    local choice = JustLevelPath.ByName(id)
    return choice and choice.id or "builtin"
end

-- Built-in is JustLevel's arrow. External pathing addons turn that off.
function JustLevelPath.UsesArrow(id)
    return JustLevelPath.Normalize(id) == "builtin"
end

-- Keep the arrow setting matched to the Route choice.
function JustLevelPath.SyncArrow(db)
    if type(db) ~= "table" then
        return
    end
    db.arrow = JustLevelPath.UsesArrow(db.pathing)
end

-- EasyFind, PathLab, and ZugZugGo take one goal. EasyFind is handed the
-- closest step; PathLab's SetGoal and ZugZugGo's SetStops get that stop.
function JustLevelPath.OneStep(id)
    local kind = JustLevelPath.Normalize(id)
    return kind == "easyfind" or kind == "pathlab" or kind == "zugzuggo"
end

function JustLevelPath.Label(id)
    local choice = JustLevelPath.ByName(id)
    return choice and choice.label or CHOICES[1].label
end

-- The settings list keeps a disabled or missing addon visible, and says so.
function JustLevelPath.MenuLabel(id, loaded)
    local label = JustLevelPath.Label(id)
    if JustLevelPath.Normalize(id) == "builtin" then
        return label
    end
    if loaded == false then
        return label .. " (not loaded)"
    end
    return label
end

local function addonInfo(folder)
    local getInfo = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
    if type(getInfo) ~= "function" then
        return nil
    end
    local name, title, notes, loadable, reason = getInfo(folder)
    return name, title, notes, loadable, reason
end

local function addonLoaded(folder)
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    if type(isLoaded) ~= "function" then
        return false
    end
    local ok, loaded = pcall(isLoaded, folder)
    return ok and loaded and true or false
end

local function addonExists(folder)
    local exists = C_AddOns and C_AddOns.DoesAddOnExist
    if type(exists) == "function" then
        local ok, value = pcall(exists, folder)
        if ok then
            return value and true or false
        end
    end
    local name, title, _, _, reason = addonInfo(folder)
    if reason == "MISSING" then
        return false
    end
    if type(name) == "string" and name ~= "" then
        return true
    end
    if type(title) == "string" and title ~= "" then
        return true
    end
    return false
end

-- True when the folder is on disk. Disabled-but-installed stays true; Loaded
-- still needs the addon running for routing.
function JustLevelPath.Installed(id)
    if JustLevelPath.Normalize(id) == "builtin" then
        return true
    end
    local choice = JustLevelPath.ByName(id)
    local folders = choice and choice.folders
    if type(folders) ~= "table" then
        return false
    end
    for i = 1, #folders do
        local folder = folders[i]
        if addonLoaded(folder) or addonExists(folder) then
            return true
        end
    end
    return false
end

-- True when the pathing addon is running. Disabled or missing stays false.
function JustLevelPath.Loaded(id)
    if JustLevelPath.Normalize(id) == "builtin" then
        return true
    end
    local choice = JustLevelPath.ByName(id)
    local folders = choice and choice.folders
    if type(folders) ~= "table" then
        return false
    end
    for i = 1, #folders do
        if addonLoaded(folders[i]) then
            return true
        end
    end
    return false
end

function JustLevelPath.Next(id)
    local current = JustLevelPath.Normalize(id)
    for i = 1, #CHOICES do
        if CHOICES[i].id == current then
            return CHOICES[(i % #CHOICES) + 1].id
        end
    end
    return CHOICES[1].id
end

function JustLevelPath.MissingText(id)
    local kind = JustLevelPath.Normalize(id)
    if kind == "builtin" then
        return nil
    end
    if kind == "easyfind" then
        if EasyFind and type(EasyFind.API) == "table" then
            return "no EasyFind GPS"
        end
        return "no EasyFind"
    end
    if kind == "pathlab" then
        return "no PathLab"
    end
    if kind == "zugzuggo" then
        return "no ZugZugGo"
    end
    return "no Shortest Path"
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

local function easyApi()
    local api = EasyFind and EasyFind.API
    if type(api) ~= "table" or type(api.CallAction) ~= "function" or type(api.HasAction) ~= "function" then
        return nil
    end
    return api
end

-- PathLab publishes PathlabAPI (lowercase "lab") with SetGoal / ClearGoal.
local function pathlabApi()
    local api = PathlabAPI
    if type(api) ~= "table" then
        return nil
    end
    if type(api.SetGoal) ~= "function" or type(api.ClearGoal) ~= "function" then
        return nil
    end
    return api
end

local function pathlabHasRoute(api)
    if type(api.HasRoute) ~= "function" then
        return false
    end
    local ok, active = pcall(api.HasRoute)
    return ok and active and true or false
end

-- ZugZugGo publishes global ZugZugGo with SetStops / ClearStops (v1.5.0).
local function zugzugApi()
    local api = ZugZugGo
    if type(api) ~= "table" then
        return nil
    end
    if type(api.SetStops) ~= "function" or type(api.ClearStops) ~= "function" then
        return nil
    end
    return api
end

local function zugzugHasStops(api)
    if type(api.GetStops) ~= "function" then
        return false
    end
    local ok, stops = pcall(api.GetStops, api)
    return ok and type(stops) == "table" and type(stops[1]) == "table"
end

-- WaypointUI 1.7.6 publishes WaypointUIAPI.Navigation with NewUserNavigation /
-- ClearUserNavigation. Pin names use options.name; coords are 0–100 percent.
local function waypointApi()
    local root = WaypointUIAPI
    local api = type(root) == "table" and root.Navigation or nil
    if type(api) ~= "table" then
        return nil
    end
    if type(api.NewUserNavigation) ~= "function" then
        return nil
    end
    if type(api.ClearUserNavigation) ~= "function" and type(api.ClearDestination) ~= "function" then
        return nil
    end
    return api
end

local function waypointClear(api)
    if type(api.ClearUserNavigation) == "function" then
        return pcall(api.ClearUserNavigation)
    end
    return pcall(api.ClearDestination)
end

-- TomTom publishes AddWaypoint(map, x, y, opts) with 0–1 coords, plus
-- RemoveWaypoint(uid). Older builds also have AddMFWaypoint.
local function tomtomApi()
    local api = TomTom
    if type(api) ~= "table" then
        return nil
    end
    if type(api.RemoveWaypoint) ~= "function" then
        return nil
    end
    if type(api.AddWaypoint) ~= "function" and type(api.AddMFWaypoint) ~= "function" then
        return nil
    end
    return api
end

local function hasAction(api, name)
    local ok, value = pcall(api.HasAction, "gps", name)
    return ok and value and true or false
end

local function callAction(api, name, ...)
    if not hasAction(api, name) then
        return false, nil
    end
    return pcall(api.CallAction, "gps", name, ...)
end

function JustLevelPath.Ready(id)
    local kind = JustLevelPath.Normalize(id)
    if kind == "builtin" then
        return true
    end
    if kind == "easyfind" then
        local api = easyApi()
        return api ~= nil and hasAction(api, "navigate")
    end
    if kind == "pathlab" then
        return pathlabApi() ~= nil
    end
    if kind == "zugzuggo" then
        return zugzugApi() ~= nil
    end
    return shortestApi() ~= nil
end

-- The route list greys an addon from IsAddOnLoaded. Ready only sees the
-- public API, and another addon can publish ShortestPathForever.API while
-- Shortest Path Forever itself is missing. The warning follows the list:
-- both addons loaded, and both guides able to run.
local function guideOn(id)
    if not (JustLevelPath.Loaded(id) and JustLevelPath.Ready(id)) then
        return false
    end
    if JustLevelPath.Normalize(id) ~= "spf" then
        return true
    end
    local api = shortestApi()
    if not api or type(api.Guidance) ~= "function" then
        return true
    end
    local ok, _, reason = pcall(api.Guidance)
    -- Guidance answers nil, "disabled" while Journeys is switched off.
    if not ok then
        return true
    end
    local compared, off = pcall(function()
        return reason == "disabled"
    end)
    return not (compared and off)
end

function JustLevelPath.Conflict()
    return guideOn("easyfind") and guideOn("spf")
end

function JustLevelPath.ConflictText()
    if not JustLevelPath.Conflict() then
        return nil
    end
    return "Warning: EasyFind and Shortest Path Forever are both loaded. Disable one — they conflict when both are on."
end

function JustLevelPath.Estimate(id, from, to)
    if JustLevelPath.Normalize(id) ~= "spf" then
        return nil
    end
    local api = shortestApi()
    if not api or type(api.Estimate) ~= "function" or type(from) ~= "table" or type(to) ~= "table" then
        return nil
    end
    local ok, seconds = pcall(api.Estimate, from.map, from.x, from.y, to.map, to.x, to.y)
    if ok and type(seconds) == "number" and seconds >= 0 then
        return seconds
    end
    return nil
end

local gpsSpot
local gpsPending = false
local gpsPendingAt = 0
local gpsDrop = false
local dropping = false
local listened
local onClearedByPlayer
local PENDING_SECONDS = 8

local pathlabSpot
local pathlabPending = false
local pathlabPendingAt = 0

local zugzugSpot
local zugzugPending = false
local zugzugPendingAt = 0

-- WaypointUI pin overlay for the active Route provider (not a provider itself).
local pinOverlayActive = false

-- TomTom waypoint JustLevel placed for the current step.
local tomtomUid
local tomtomSpot

local function sameSpot(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or a.mapID ~= b.mapID then
        return false
    end
    local dx = (a.x or 0) - (b.x or 0)
    local dy = (a.y or 0) - (b.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return dx < SAME and dy < SAME
end

local function forgetGps()
    gpsSpot = nil
    gpsPending = false
    gpsPendingAt = 0
    gpsDrop = false
end

local function forgetPathlab()
    pathlabSpot = nil
    pathlabPending = false
    pathlabPendingAt = 0
end

local function forgetZugZug()
    zugzugSpot = nil
    zugzugPending = false
    zugzugPendingAt = 0
end

local function pendingTimedOut()
    if not gpsPending or gpsPendingAt <= 0 or not GetTime then
        return false
    end
    return (GetTime() - gpsPendingAt) >= PENDING_SECONDS
end

local function tellCleared()
    if dropping then
        return
    end
    -- Pathing pin went away; drop the WaypointUI overlay with it.
    JustLevelPath.ClearPin()
    if onClearedByPlayer then
        onClearedByPlayer()
    end
end

-- Drop Blizzard's user waypoint pin only. EasyFind's GPS route / world beacon
-- stay; WaypointUI overlay pins are separate (ClearPin).
--
-- EasyFind_GPS fires routeStarted, then TrackStep → PlaceUserWaypoint. With the
-- world map open, place is deferred until the map closes (WaypointChange). A
-- one-shot clear on routeStarted therefore runs before the pin exists, and a
-- deferred place can land after After(0). Re-clear on USER_WAYPOINT_UPDATED,
-- drop a queued place, and disown EasyFind's pin first (same as GPS.DropPin)
-- so MapSearch does not ClearAll when the game's pin vanishes.
local clearingBlizzardWaypoint = false
local waypointWatch

local function easyMapSearch()
    local ns = EasyFind and EasyFind._ns
    local ms = ns and ns.MapSearch
    if type(ms) == "table" then
        return ms
    end
    if type(MapSearch) == "table" then
        return MapSearch
    end
    return nil
end

local function clearBlizzardUserWaypoint()
    local map = C_Map
    if type(map) ~= "table" or type(map.ClearUserWaypoint) ~= "function" then
        return false
    end
    local ms = easyMapSearch()
    -- Kill a place still waiting for the world map to close.
    if ms and type(ms.DropWaypointChange) == "function" then
        pcall(ms.DropWaypointChange, "place")
    end
    -- Disown before clear so USER_WAYPOINT_UPDATED does not ClearAll EasyFind.
    if ms and type(ms.SetEasyFindWaypointPlaced) == "function" then
        pcall(ms.SetEasyFindWaypointPlaced, ms, false)
    end

    local function doClear()
        if type(map.HasUserWaypoint) == "function" then
            local ok, has = pcall(map.HasUserWaypoint)
            if ok and not has then
                return false
            end
        end
        local ok = pcall(map.ClearUserWaypoint)
        if not ok then
            return false
        end
        local super = C_SuperTrack
        if type(super) == "table"
            and type(super.IsSuperTrackingUserWaypoint) == "function"
            and type(super.SetSuperTrackedUserWaypoint) == "function" then
            local trackOk, tracking = pcall(super.IsSuperTrackingUserWaypoint)
            if trackOk and tracking then
                pcall(super.SetSuperTrackedUserWaypoint, false)
            end
        end
        return true
    end

    -- Clears run at once even with the map open (EasyFind WaypointChange).
    if ms and type(ms.WaypointChange) == "function" then
        local cleared = false
        pcall(ms.WaypointChange, "clear", function()
            cleared = doClear() and true or false
        end)
        return cleared
    end
    return doClear()
end

local function armWaypointWatch()
    if waypointWatch or type(CreateFrame) ~= "function" then
        return
    end
    local frame = CreateFrame("Frame")
    if not frame or type(frame.RegisterEvent) ~= "function" then
        return
    end
    frame:RegisterEvent("USER_WAYPOINT_UPDATED")
    frame:SetScript("OnEvent", function()
        if clearingBlizzardWaypoint then
            return
        end
        if not (JustLevelDB and JustLevelDB.clearEasyFindWaypoint) then
            return
        end
        -- Only while JustLevel is leading an EasyFind route.
        if not gpsSpot and not gpsPending then
            return
        end
        local map = C_Map
        if type(map) ~= "table" or type(map.HasUserWaypoint) ~= "function" then
            return
        end
        local ok, has = pcall(map.HasUserWaypoint)
        if not (ok and has) then
            return
        end
        clearingBlizzardWaypoint = true
        local function finish()
            JustLevelPath.MaybeClearEasyFindWaypoint()
            clearingBlizzardWaypoint = false
        end
        if C_Timer and type(C_Timer.After) == "function" then
            -- After SetUserWaypoint's synchronous USER_WAYPOINT_UPDATED.
            C_Timer.After(0, finish)
        else
            finish()
        end
    end)
    waypointWatch = frame
end

-- When the option is on, clear Blizzard's map pin after EasyFind places it.
function JustLevelPath.MaybeClearEasyFindWaypoint()
    if not (JustLevelDB and JustLevelDB.clearEasyFindWaypoint) then
        return false
    end
    armWaypointWatch()
    return clearBlizzardUserWaypoint()
end

-- EasyFind places after routeStarted (TrackStep). Retry past deferred places.
local CLEAR_RETRY_SECONDS = { 0, 0.1, 0.5, 1.5 }

local function scheduleClearEasyFindWaypoint()
    if not (JustLevelDB and JustLevelDB.clearEasyFindWaypoint) then
        return
    end
    armWaypointWatch()
    -- Drop a queued place immediately so a closed map cannot land it later.
    local ms = easyMapSearch()
    if ms and type(ms.DropWaypointChange) == "function" then
        pcall(ms.DropWaypointChange, "place")
    end
    if C_Timer and type(C_Timer.After) == "function" then
        for i = 1, #CLEAR_RETRY_SECONDS do
            local delay = CLEAR_RETRY_SECONDS[i]
            C_Timer.After(delay, JustLevelPath.MaybeClearEasyFindWaypoint)
        end
        return
    end
    JustLevelPath.MaybeClearEasyFindWaypoint()
end

-- Public so Options can clear as soon as the checkbox is turned on.
JustLevelPath.ScheduleClearEasyFindWaypoint = scheduleClearEasyFindWaypoint

local function onStarted(dest)
    if gpsDrop and gpsSpot and sameSpot(dest, gpsSpot) then
        local api = easyApi()
        if api then
            callAction(api, "clear")
        end
        forgetGps()
        return
    end
    if gpsSpot and sameSpot(dest, gpsSpot) then
        gpsPending = false
        gpsPendingAt = 0
        -- routeStarted fires before TrackStep's PlaceUserWaypoint — schedule
        -- retries; USER_WAYPOINT_UPDATED catches the place itself.
        scheduleClearEasyFindWaypoint()
        return
    end
    if gpsSpot or gpsPending then
        forgetGps()
        tellCleared()
    end
end

local function onCleared()
    if dropping then
        forgetGps()
        return
    end
    -- A new plan has not landed yet. Clearing the route it replaces is the
    -- planner, not the player putting the arrow away.
    if gpsPending then
        return
    end
    if gpsSpot then
        forgetGps()
        tellCleared()
    end
end

local function listen(api)
    if listened == api or type(api.On) ~= "function" then
        return
    end
    local started = pcall(api.On, "gps", "routeStarted", onStarted)
    if not started then
        return
    end
    if pcall(api.On, "gps", "routeCleared", onCleared) then
        listened = api
    end
end

function JustLevelPath.OnCleared(fn)
    onClearedByPlayer = fn
end

local function questMark(kind)
    if kind == "pickup" then
        return "offer"
    end
    if kind == "turnin" then
        return "turnin"
    end
    return nil
end

function JustLevelPath.Destinations(stops)
    local list = {}
    if type(stops) ~= "table" then
        return list
    end
    for i = 1, #stops do
        local stop = stops[i]
        if type(stop) == "table" and not stop.skipped
            and type(stop.map) == "number" and type(stop.x) == "number" and type(stop.y) == "number" then
            local title = stop.title
            if type(title) ~= "string" or title == "" then
                title = "Step"
            end
            local dest = {
                name = title,
                mapID = stop.map,
                x = stop.x,
                y = stop.y,
                step = title,
                hold = stop.hold and true or nil,
                -- JustLevel owns the arrival UX; EasyFind_GPS skips its quest-complete
                -- sound when quietArrival is set on the destination. Flight board
                -- pins also set quietArrival on the stop; keep both paths true.
                quietArrival = true,
            }
            local mark = questMark(stop.kind)
            if mark then
                dest.questMark = mark
            end
            if type(stop.questID) == "number" then
                dest.questID = stop.questID
            end
            if type(stop.npcName) == "string" and stop.npcName ~= "" then
                dest.npcName = stop.npcName
            end
            list[#list + 1] = dest
        end
    end
    return list
end

local function pathlabPendingTimedOut()
    if not pathlabPending or pathlabPendingAt <= 0 or not GetTime then
        return false
    end
    return (GetTime() - pathlabPendingAt) >= PENDING_SECONDS
end

local function leadingPathLab()
    if not pathlabSpot and not pathlabPending then
        return false
    end
    local api = pathlabApi()
    if pathlabPending then
        if pathlabPendingTimedOut() then
            forgetPathlab()
            return false
        end
        if api and pathlabHasRoute(api) then
            pathlabPending = false
            pathlabPendingAt = 0
        end
        return true
    end
    if not api then
        forgetPathlab()
        return false
    end
    if pathlabHasRoute(api) then
        return true
    end
    -- PathLab does not fire clear events. A vanished route is treated as the
    -- player putting the goal away, same as EasyFind's routeCleared.
    forgetPathlab()
    tellCleared()
    return false
end

local function navigatePathLab(stops)
    local api = pathlabApi()
    if not api then
        return nil
    end
    local list = JustLevelPath.Destinations(stops)
    if #list == 0 then
        return false
    end
    -- SetGoal is one destination. The closest step is already first.
    local dest = list[1]
    local title = dest.name
    if type(title) ~= "string" or title == "" then
        title = nil
    end
    local ok = pcall(api.SetGoal, dest.mapID, dest.x, dest.y, title)
    if not ok then
        return false
    end
    -- SetGoal has no documented return. A thrown error is refusal; otherwise
    -- treat the call as accepted and wait for HasRoute.
    pathlabSpot = { mapID = dest.mapID, x = dest.x, y = dest.y }
    pathlabPending = true
    pathlabPendingAt = GetTime and GetTime() or 0
    return true
end

local function releasePathLab()
    if not pathlabSpot and not pathlabPending then
        return
    end
    local api = pathlabApi()
    if api then
        pcall(api.ClearGoal)
    end
    forgetPathlab()
end

local function zugzugPendingTimedOut()
    if not zugzugPending or zugzugPendingAt <= 0 or not GetTime then
        return false
    end
    return (GetTime() - zugzugPendingAt) >= PENDING_SECONDS
end

local function leadingZugZug()
    if not zugzugSpot and not zugzugPending then
        return false
    end
    local api = zugzugApi()
    if zugzugPending then
        if zugzugPendingTimedOut() then
            forgetZugZug()
            return false
        end
        if api and zugzugHasStops(api) then
            zugzugPending = false
            zugzugPendingAt = 0
        end
        return true
    end
    if not api then
        forgetZugZug()
        return false
    end
    if zugzugHasStops(api) then
        return true
    end
    -- ZugZugGo has StopRemoved callbacks, but a vanished chain is treated as
    -- the player putting the goal away, same as PathLab's HasRoute.
    forgetZugZug()
    tellCleared()
    return false
end

local function navigateZugZug(stops)
    local api = zugzugApi()
    if not api then
        return nil
    end
    local list = JustLevelPath.Destinations(stops)
    if #list == 0 then
        return false
    end
    -- SetStops takes { { map, x, y, title = ".." }, ... }. OneStep already
    -- limited the list to the closest stop.
    local dest = list[1]
    local title = dest.name
    if type(title) ~= "string" or title == "" then
        title = nil
    end
    local point = { dest.mapID, dest.x, dest.y, title = title, from = "JustLevel" }
    local ok, result = pcall(api.SetStops, api, { point })
    if not ok or type(result) ~= "table" or not result[1] then
        return false
    end
    zugzugSpot = { mapID = dest.mapID, x = dest.x, y = dest.y }
    zugzugPending = true
    zugzugPendingAt = GetTime and GetTime() or 0
    return true
end

local function releaseZugZug()
    if not zugzugSpot and not zugzugPending then
        return
    end
    local api = zugzugApi()
    if api then
        pcall(api.ClearStops, api)
    end
    forgetZugZug()
end

-- WaypointUI styles map pins for whatever Route is active. OptionalDeps alone
-- is not enough: Ready needs the folder running and Navigation API present.
function JustLevelPath.PinOverlayLoaded()
    return addonLoaded(WAYPOINTUI_FOLDER)
end

function JustLevelPath.PinOverlayReady()
    return JustLevelPath.PinOverlayLoaded() and waypointApi() ~= nil
end

-- Place / refresh the named JustLevel pin (PinLabel / Fly to <roost>).
-- Best-effort overlay: failure does not fail the active pathing provider.
function JustLevelPath.StylePin(stops)
    if not JustLevelPath.PinOverlayReady() then
        return nil
    end
    local api = waypointApi()
    local list = JustLevelPath.Destinations(stops)
    if #list == 0 then
        JustLevelPath.ClearPin()
        return false
    end
    -- NewUserNavigation is one destination. The closest / current step is first.
    -- WaypointUI expects map percent coords (0–100); JustLevel stores 0–1.
    local dest = list[1]
    local title = dest.name
    if type(title) ~= "string" or title == "" then
        title = nil
    end
    local options = {
        name = title,
        mapID = dest.mapID,
        x = dest.x * 100,
        y = dest.y * 100,
        flags = WAYPOINT_FLAG,
        -- quietArrival → suppressAudio: JustLevel owns the arrival UX.
        suppressAudio = dest.quietArrival ~= false,
    }
    local ok, result = pcall(api.NewUserNavigation, options)
    if not ok or type(result) ~= "table" then
        return false
    end
    pinOverlayActive = true
    return true
end

-- Drop JustLevel's WaypointUI pin. Prefer clearing only when flagged ours so a
-- player-placed WaypointUI pin survives Route switches when we never styled.
-- No-op when WaypointUI is not loaded (OptionalDeps listed is not enough).
function JustLevelPath.ClearPin()
    if JustLevelPath.PinOverlayReady() then
        local api = waypointApi()
        local ours = pinOverlayActive
        if type(api.IsUserNavigationFlagged) == "function" then
            local ok, flagged = pcall(api.IsUserNavigationFlagged, WAYPOINT_FLAG)
            if ok and flagged then
                ours = true
            end
        end
        if ours then
            waypointClear(api)
        end
    end
    pinOverlayActive = false
end

function JustLevelPath.TomTomLoaded()
    return addonLoaded(TOMTOM_FOLDER)
end

function JustLevelPath.TomTomReady()
    return JustLevelPath.TomTomLoaded() and tomtomApi() ~= nil
end

local function tomtomWanted()
    if not JustLevelPath.TomTomReady() then
        return false
    end
    -- Missing saved flag stays on, matching the Options default.
    if JustLevelDB and JustLevelDB.tomtomWaypoint == false then
        return false
    end
    return true
end

local function forgetTomTom()
    tomtomUid = nil
    tomtomSpot = nil
end

-- Drop only the waypoint JustLevel added. A pin the player placed stays.
function JustLevelPath.ClearTomTom()
    local uid = tomtomUid
    forgetTomTom()
    if not uid then
        return
    end
    local api = tomtomApi()
    if not api then
        return
    end
    pcall(api.RemoveWaypoint, api, uid)
end

local function sameTomTom(dest, title)
    if type(tomtomSpot) ~= "table" or type(dest) ~= "table" then
        return false
    end
    if tomtomSpot.mapID ~= dest.mapID or tomtomSpot.title ~= title then
        return false
    end
    local dx = (tomtomSpot.x or 0) - (dest.x or 0)
    local dy = (tomtomSpot.y or 0) - (dest.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return dx < SAME and dy < SAME
end

-- True when TomTom still holds the waypoint JustLevel placed. After TomTom
-- drops a pin, same coords must not skip a fresh AddWaypoint.
local function tomtomLive(api, uid, dest, title)
    if not uid or type(api) ~= "table" then
        return false
    end
    if type(api.IsValidWaypoint) == "function" then
        local ok, valid = pcall(api.IsValidWaypoint, api, uid)
        if ok then
            return valid and true or false
        end
    end
    if type(api.WaypointExists) == "function" and type(dest) == "table" then
        local ok, exists = pcall(api.WaypointExists, api, dest.mapID, dest.x, dest.y, title)
        if ok then
            return exists and true or false
        end
    end
    return true
end

local function addTomTomWaypoint(api, dest, title)
    local opts = {
        title = title,
        from = "JustLevel",
        persistent = false,
        silent = true,
        -- TomTom's default 10-yard clear would drop a kill or collect pin
        -- while that step is still current. 0 leaves the pin until we remove it.
        cleardistance = 0,
    }
    -- TomTom's DefaultCallbacks treats 0 as unset and keeps the profile clear
    -- distance. Supply the default pin callbacks with no distance clear.
    if type(api.DefaultCallbacks) == "function" then
        local ok, callbacks = pcall(api.DefaultCallbacks, api, opts)
        if ok and type(callbacks) == "table" then
            callbacks.distance = {}
            opts.callbacks = callbacks
        end
    end
    if type(api.AddWaypoint) == "function" then
        local ok, uid = pcall(api.AddWaypoint, api, dest.mapID, dest.x, dest.y, opts)
        if ok and uid then
            return uid
        end
    end
    if type(api.AddMFWaypoint) == "function" then
        local ok, uid = pcall(api.AddMFWaypoint, api, dest.mapID, 0, dest.x, dest.y, opts)
        if ok and uid then
            return uid
        end
    end
    return nil
end

-- Place or move TomTom's waypoint to the current step. No-op with no error
-- when TomTom is missing, the option is off, or the step has no map place.
function JustLevelPath.StyleTomTom(stops)
    if not tomtomWanted() then
        JustLevelPath.ClearTomTom()
        return nil
    end
    local list = JustLevelPath.Destinations(stops)
    if #list == 0 then
        JustLevelPath.ClearTomTom()
        return false
    end
    local dest = list[1]
    local title = dest.name
    if type(title) ~= "string" or title == "" then
        title = "Step"
    end
    local api = tomtomApi()
    if not api then
        return nil
    end
    if sameTomTom(dest, title) and tomtomLive(api, tomtomUid, dest, title) then
        return true
    end
    JustLevelPath.ClearTomTom()
    local uid = addTomTomWaypoint(api, dest, title)
    if not uid then
        return false
    end
    tomtomUid = uid
    tomtomSpot = { mapID = dest.mapID, x = dest.x, y = dest.y, title = title }
    return true
end

-- Keep TomTom on the named current step. Called from route submit so every
-- Route choice updates the same pin.
function JustLevelPath.SyncTomTom(steps, named)
    if type(named) ~= "function" then
        JustLevelPath.ClearTomTom()
        return
    end
    if not (JustLevelDB and JustLevelDB.enabled) then
        JustLevelPath.ClearTomTom()
        return
    end
    JustLevelPath.StyleTomTom(named(steps, 1))
end

function JustLevelPath.Leading()
    if zugzugSpot or zugzugPending then
        return leadingZugZug()
    end
    if pathlabSpot or pathlabPending then
        return leadingPathLab()
    end
    if not gpsSpot then
        return false
    end
    local api = easyApi()
    if not api then
        if gpsPending and pendingTimedOut() then
            forgetGps()
        end
        return gpsSpot ~= nil and gpsPending and not pendingTimedOut()
    end
    -- navigate() returns before the lines are drawn. Until routeStarted,
    -- destination() is still the previous trip. A quest-log reorder often
    -- keeps that same last stop, so matching it would leave the old lines up.
    if gpsPending then
        if pendingTimedOut() then
            forgetGps()
            return false
        end
        return true
    end
    local ok, dest = callAction(api, "destination")
    if ok and sameSpot(dest, gpsSpot) then
        return true
    end
    return false
end

function JustLevelPath.Navigate(id, stops)
    local kind = JustLevelPath.Normalize(id)
    local accepted
    if kind == "pathlab" then
        accepted = navigatePathLab(stops)
    elseif kind == "zugzuggo" then
        accepted = navigateZugZug(stops)
    elseif kind == "easyfind" then
        local api = easyApi()
        if not api or not hasAction(api, "navigate") then
            return nil
        end
        listen(api)
        local list = JustLevelPath.Destinations(stops)
        if #list == 0 then
            return false
        end
        -- EasyFind spends the hearth only when this trip already starts with
        -- a JustLevel hearth step. A smaller EasyFind saving stays unused.
        local first = stops and stops[1]
        local plannedHearth = type(first) == "table" and (first.kind == "hearth" or first.hearth)
        local opts = { quiet = true, avoid = { hearth = not plannedHearth } }
        local ok, result
        if #list > 1 and hasAction(api, "navigateTrip") then
            ok, result = callAction(api, "navigateTrip", list, opts)
        else
            ok, result = callAction(api, "navigate", list[1], opts)
        end
        if not ok or result ~= true then
            return false
        end
        local last = list[#list]
        gpsSpot = { mapID = last.mapID, x = last.x, y = last.y }
        gpsPending = true
        gpsPendingAt = GetTime and GetTime() or 0
        gpsDrop = false
        accepted = true
        -- PlaceUserWaypoint may run during navigate; also clear again on routeStarted.
        scheduleClearEasyFindWaypoint()
    else
        return nil
    end
    if accepted then
        JustLevelPath.StylePin(stops)
    end
    return accepted
end

function JustLevelPath.Release(id)
    local kind = id and JustLevelPath.Normalize(id) or nil
    if kind == "pathlab" then
        releasePathLab()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    if kind == "zugzuggo" then
        releaseZugZug()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    if kind and kind ~= "easyfind" then
        return
    end
    if not gpsSpot and not gpsPending then
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    local api = easyApi()
    if not api then
        forgetGps()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    local ok, dest = callAction(api, "destination")
    if ok and gpsSpot and sameSpot(dest, gpsSpot) then
        dropping = true
        callAction(api, "clear")
        dropping = false
        forgetGps()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    if gpsPending then
        gpsDrop = true
        return
    end
    forgetGps()
    JustLevelPath.ClearPin()
    JustLevelPath.ClearTomTom()
end

-- Drop this provider's live waypoint when leaving it for another Route
-- choice. Unlike Release, ownership checks are skipped so a stuck pin goes.
-- Built-in and Shortest Path Forever are cleared by the caller.
-- WaypointUI overlay pins clear alongside the active provider.
function JustLevelPath.Clear(id)
    local kind = JustLevelPath.Normalize(id)
    if kind == "pathlab" then
        local api = pathlabApi()
        if api then
            pcall(api.ClearGoal)
        end
        forgetPathlab()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    if kind == "zugzuggo" then
        local api = zugzugApi()
        if api then
            pcall(api.ClearStops, api)
        end
        forgetZugZug()
        JustLevelPath.ClearPin()
        JustLevelPath.ClearTomTom()
        return
    end
    if kind ~= "easyfind" then
        JustLevelPath.ClearTomTom()
        return
    end
    local api = easyApi()
    if api and hasAction(api, "clear") then
        dropping = true
        callAction(api, "clear")
        dropping = false
    end
    forgetGps()
    JustLevelPath.ClearPin()
    JustLevelPath.ClearTomTom()
end
