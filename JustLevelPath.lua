-- Which addon draws the route. Built-in is JustLevel's own arrow.
-- EasyFind walks the closest step. Shortest Path Forever draws the route
-- when that is the one selected. Neither external addon is asked for the
-- score. World yards do that.

JustLevelPath = JustLevelPath or {}

local SAME = 0.0005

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

-- Built-in is JustLevel's arrow. EasyFind and Shortest Path turn that off.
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

-- EasyFind redraws a list in quest-log order. It is handed the closest step.
function JustLevelPath.OneStep(id)
    return JustLevelPath.Normalize(id) == "easyfind"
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
    return shortestApi() ~= nil
end

-- Both pathing addons fight over the route when they are loaded together.
function JustLevelPath.Conflict()
    return JustLevelPath.Ready("spf") and JustLevelPath.Ready("easyfind")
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
    if onClearedByPlayer then
        onClearedByPlayer()
    end
end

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
            }
            if i < #stops then
                dest.quietArrival = true
            end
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

function JustLevelPath.Leading()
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
    if JustLevelPath.Normalize(id) ~= "easyfind" then
        return nil
    end
    local api = easyApi()
    if not api or not hasAction(api, "navigate") then
        return nil
    end
    listen(api)
    local list = JustLevelPath.Destinations(stops)
    if #list == 0 then
        return false
    end
    -- The guide never spends the hearthstone. Flights and boats stay in.
    local opts = { quiet = true, avoid = { hearth = true } }
    local ok, accepted
    if #list > 1 and hasAction(api, "navigateTrip") then
        ok, accepted = callAction(api, "navigateTrip", list, opts)
    else
        ok, accepted = callAction(api, "navigate", list[1], opts)
    end
    if not ok or accepted ~= true then
        return false
    end
    local last = list[#list]
    gpsSpot = { mapID = last.mapID, x = last.x, y = last.y }
    gpsPending = true
    gpsPendingAt = GetTime and GetTime() or 0
    gpsDrop = false
    return true
end

function JustLevelPath.Release(id)
    if id and JustLevelPath.Normalize(id) ~= "easyfind" then
        return
    end
    if not gpsSpot and not gpsPending then
        return
    end
    local api = easyApi()
    if not api then
        forgetGps()
        return
    end
    local ok, dest = callAction(api, "destination")
    if ok and gpsSpot and sameSpot(dest, gpsSpot) then
        dropping = true
        callAction(api, "clear")
        dropping = false
        forgetGps()
        return
    end
    if gpsPending then
        gpsDrop = true
        return
    end
    forgetGps()
end
