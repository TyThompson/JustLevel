-- Pathing addons and the pathing arrow.

function checkPathing()
dofile("JustLevelPath.lua")
dofile("JustLevelArrow.lua")

check("an unknown pathing addon is built-in", JustLevelPath.Normalize("nope") == "builtin" and JustLevelPath.Normalize(nil) == "builtin")
check("easyfind is a pathing choice", JustLevelPath.Normalize("EasyFind") == "easyfind" and JustLevelPath.Normalize("gps") == "easyfind")
check("built-in is a pathing choice", JustLevelPath.Normalize("Built-in") == "builtin" and JustLevelPath.Normalize("arrow") == "builtin")
check("easyfind walks one step", JustLevelPath.OneStep("easyfind") == true and JustLevelPath.OneStep("spf") == false and JustLevelPath.OneStep("builtin") == false)
check("pathlab walks one step", JustLevelPath.OneStep("pathlab") == true)
check("zugzuggo walks one step", JustLevelPath.OneStep("zugzuggo") == true)
check("waypointui is not a route choice", JustLevelPath.ByName("waypointui") == nil and JustLevelPath.Normalize("WaypointUI") == "builtin")
check("shortest path aliases stay on shortest path", JustLevelPath.ByName("shortest path forever").id == "spf")
check("pathlab aliases stay on pathlab", JustLevelPath.ByName("precision pathfinding").id == "pathlab" and JustLevelPath.Normalize("PathLab") == "pathlab")
check("zugzuggo aliases stay on zugzuggo", JustLevelPath.ByName("zug").id == "zugzuggo" and JustLevelPath.Normalize("ZugZugGo") == "zugzuggo")
check("pathing cycles through built-in", JustLevelPath.Next("builtin") == "easyfind" and JustLevelPath.Next("easyfind") == "spf" and JustLevelPath.Next("spf") == "pathlab" and JustLevelPath.Next("pathlab") == "zugzuggo" and JustLevelPath.Next("zugzuggo") == "builtin")
check("there are five route choices", #JustLevelPath.Choices() == 5)
check("a missing pathing addon stays in the list", JustLevelPath.MenuLabel("easyfind", false) == "EasyFind (not loaded)")
check("a loaded pathing addon is named plain", JustLevelPath.MenuLabel("spf", true) == "Shortest Path Forever")
check("missing pathlab stays in the list", JustLevelPath.MenuLabel("pathlab", false) == "PathLab (not loaded)")
check("missing zugzuggo stays in the list", JustLevelPath.MenuLabel("zugzuggo", false) == "ZugZugGo (not loaded)")
check("built-in has no not-loaded suffix", JustLevelPath.MenuLabel("builtin", false) == "Built-in")
check("built-in keeps the arrow on", JustLevelPath.UsesArrow("builtin") == true and JustLevelPath.UsesArrow("easyfind") == false and JustLevelPath.UsesArrow("pathlab") == false and JustLevelPath.UsesArrow("zugzuggo") == false)
check("missing easyfind names easyfind", JustLevelPath.MissingText("easyfind") == "no EasyFind")
check("missing shortest path names shortest path", JustLevelPath.MissingText("spf") == "no Shortest Path")
check("missing pathlab names pathlab", JustLevelPath.MissingText("pathlab") == "no PathLab")
check("missing zugzuggo names zugzuggo", JustLevelPath.MissingText("zugzuggo") == "no ZugZugGo")
check("built-in is always ready", JustLevelPath.Ready("builtin") == true and JustLevelPath.Loaded("builtin") == true)
check("nothing is ready until an addon is there", JustLevelPath.Ready("spf") == false and JustLevelPath.Ready("easyfind") == false and JustLevelPath.Ready("pathlab") == false and JustLevelPath.Ready("zugzuggo") == false)
check("nothing is installed until GetAddOnInfo says so", JustLevelPath.Installed("spf") == false and JustLevelPath.Installed("easyfind") == false and JustLevelPath.Installed("pathlab") == false and JustLevelPath.Installed("zugzuggo") == false)
check("nothing is loaded until IsAddOnLoaded says so", JustLevelPath.Loaded("spf") == false and JustLevelPath.Loaded("easyfind") == false and JustLevelPath.Loaded("pathlab") == false and JustLevelPath.Loaded("zugzuggo") == false)
check("pin overlay is not ready without WaypointUI", JustLevelPath.PinOverlayReady() == false)

do
    local previousInfo, previousLoaded, previousExists = GetAddOnInfo, IsAddOnLoaded, C_AddOns
    GetAddOnInfo = function(name)
        if name == "ShortestPathForever" then
            return "ShortestPathForever", "Shortest Path Forever", "", true, "DISABLED"
        end
        return name, "", "", false, "MISSING"
    end
    IsAddOnLoaded = function()
        return false
    end
    C_AddOns = nil
    check("a disabled pathing addon still counts as installed", JustLevelPath.Installed("spf") == true)
    check("a disabled pathing addon is not loaded", JustLevelPath.Loaded("spf") == false)
    check("a missing folder is not installed", JustLevelPath.Installed("easyfind") == false)
    GetAddOnInfo = function(name)
        if name == "EasyFind" then
            return "EasyFind", "EasyFind", "", true, nil
        end
        return name, "", "", false, "MISSING"
    end
    check("easyfind is installed from its folder", JustLevelPath.Installed("easyfind") == true)
    GetAddOnInfo = function()
        return nil, nil, nil, false, "MISSING"
    end
    IsAddOnLoaded = function(name)
        return name == "ShortestPathForever"
    end
    check("a loaded pathing addon counts as installed", JustLevelPath.Installed("spf") == true)
    check("a loaded pathing addon counts as loaded", JustLevelPath.Loaded("spf") == true)
    GetAddOnInfo = previousInfo
    IsAddOnLoaded = previousLoaded
    C_AddOns = previousExists
end

do
    local saved = { pathing = "easyfind", arrow = true }
    JustLevelPath.SyncArrow(saved)
    check("easyfind turns the built-in arrow off", saved.arrow == false)
    saved.pathing = "builtin"
    JustLevelPath.SyncArrow(saved)
    check("built-in turns the arrow on", saved.arrow == true)
    saved.pathing = "spf"
    JustLevelPath.SyncArrow(saved)
    check("shortest path turns the built-in arrow off", saved.arrow == false)
    saved.pathing = "pathlab"
    JustLevelPath.SyncArrow(saved)
    check("pathlab turns the built-in arrow off", saved.arrow == false)
    saved.pathing = "zugzuggo"
    JustLevelPath.SyncArrow(saved)
    check("zugzuggo turns the built-in arrow off", saved.arrow == false)
    saved.pathing = "waypointui"
    JustLevelPath.SyncArrow(saved)
    check("legacy waypointui pathing falls back to built-in arrow", saved.arrow == true)
end

do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("pathing options ask whether the addon is loaded",
        ui:find("JustLevelPath.Loaded(opt.id)", 1, true) ~= nil
            and ui:find("muted = not loaded", 1, true) ~= nil)
    check("pathing options sync the built-in arrow to the route",
        ui:find("JustLevelPath.SyncArrow(db)", 1, true) ~= nil)
    check("pathing options no longer keep a separate arrow checkbox",
        ui:find("Show the pathing arrow", 1, true) == nil
            and ui:find("function Section.arrow", 1, true) == nil)
    check("pathing options grey the closed dropdown for a missing addon",
        ui:find("setDropdownMuted(dropdown, currentMuted())", 1, true) ~= nil)
    check("pathing options grey missing rows in the open menu",
        ui:find('local muted = entry.muted', 1, true) ~= nil
            and ui:find("paintMutedLabel(menuButton)", 1, true) ~= nil)
    check("pathing options clear the prior provider on switch",
        ui:find("JustLevel.SetPathing(nextId)", 1, true) ~= nil)
    check("pathing options include a route strategy dropdown",
        ui:find("JustLevelRouteStrategyDropdown", 1, true) ~= nil
            and ui:find('"Route Strategy"', 1, true) ~= nil
            and ui:find("JustLevelFilter.RouteStrategyChoices()", 1, true) ~= nil)
    check("pathing options include clear EasyFind Blizzard waypoint",
        ui:find("Clear Blizzard waypoint after EasyFind", 1, true) ~= nil
            and ui:find('"clearEasyFindWaypoint"', 1, true) ~= nil
            and ui:find('JustLevelPath.Loaded("easyfind")', 1, true) ~= nil)
    check("pathing options include TomTom waypoint on the current step",
        ui:find("TomTom waypoint on the current step", 1, true) ~= nil
            and ui:find('"tomtomWaypoint"', 1, true) ~= nil
            and ui:find("JustLevelPath.TomTomLoaded()", 1, true) ~= nil)
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    check("route switch clears the prior pathing provider",
        main:find("function JustLevel.SetPathing", 1, true) ~= nil
            and main:find("clearPathProvider(guiding)", 1, true) ~= nil
            and main:find("JustLevelPath.Clear(id)", 1, true) ~= nil)
    check("route submit syncs the TomTom waypoint",
        main:find("JustLevelPath.SyncTomTom(steps, namedStops)", 1, true) ~= nil)
    check("slash pathing uses SetPathing",
        main:find('addSlash({ "path", "pathing" }', 1, true) ~= nil
            and main:find("JustLevel.SetPathing(pick)", 1, true) ~= nil)
end

ShortestPathForever = {
    API = {
        version = 2,
        Estimate = function(map, x, y, map2, x2, y2)
            return map == 1 and map2 == 2 and 40 or -1
        end,
    },
}
check("shortest path is ready at version 2", JustLevelPath.Ready("spf") == true)
check("shortest path estimates the trip", JustLevelPath.Estimate("spf", { map = 1, x = 0, y = 0 }, { map = 2, x = 1, y = 1 }) == 40)
check("a bad estimate is ignored", JustLevelPath.Estimate("spf", { map = 3, x = 0, y = 0 }, { map = 3, x = 1, y = 1 }) == nil)
check("easyfind does not borrow a shortest path time", JustLevelPath.Estimate("easyfind", { map = 1, x = 0, y = 0 }, { map = 2, x = 1, y = 1 }) == nil)
ShortestPathForever.API.version = 3
check("a newer shortest path api is left alone", JustLevelPath.Ready("spf") == false)
ShortestPathForever = nil

local pathlabGoals = {}
local pathlabRoute = false
PathlabAPI = {
    SetGoal = function(mapID, x, y, title)
        pathlabGoals[#pathlabGoals + 1] = { mapID = mapID, x = x, y = y, title = title }
    end,
    ClearGoal = function()
        pathlabRoute = false
        pathlabGoals[#pathlabGoals + 1] = { clear = true }
    end,
    HasRoute = function()
        return pathlabRoute
    end,
}
check("pathlab is ready when PathlabAPI is present", JustLevelPath.Ready("pathlab") == true)
check("pathlab setgoal is accepted", JustLevelPath.Navigate("pathlab", {
    { map = 14, x = 0.3, y = 0.4, title = "PathLab stop" },
}) == true)
check("pathlab setgoal got the map pin", pathlabGoals[1].mapID == 14 and pathlabGoals[1].x == 0.3 and pathlabGoals[1].y == 0.4 and pathlabGoals[1].title == "PathLab stop")
check("pathlab counts as leading while pending", JustLevelPath.Leading() == true)
pathlabRoute = true
check("pathlab still leads once HasRoute is true", JustLevelPath.Leading() == true)
JustLevelPath.Release("pathlab")
check("pathlab cleargoal was called", pathlabGoals[#pathlabGoals].clear == true and JustLevelPath.Leading() == false)
pathlabGoals = {}
pathlabRoute = true
PathlabAPI = {
    SetGoal = function(mapID, x, y, title)
        pathlabGoals[#pathlabGoals + 1] = { mapID = mapID, x = x, y = y, title = title }
        pathlabRoute = true
    end,
    ClearGoal = function()
        pathlabRoute = false
        pathlabGoals[#pathlabGoals + 1] = { clear = true }
    end,
    HasRoute = function()
        return pathlabRoute
    end,
}
JustLevelPath.Clear("pathlab")
check("pathlab clear drops a pin without a tracked navigate",
    pathlabGoals[1] and pathlabGoals[1].clear == true and pathlabRoute == false and JustLevelPath.Leading() == false)
PathlabAPI = {
    SetGoal = "nope",
}
check("pathlab without SetGoal is not ready", JustLevelPath.Ready("pathlab") == false)
PathlabAPI = nil
check("missing pathlab api is not ready", JustLevelPath.Ready("pathlab") == false)

local zugzugStops = {}
local zugzugChain = {}
ZugZugGo = {
    SetStops = function(self, points)
        zugzugStops[#zugzugStops + 1] = points
        zugzugChain = {}
        for i = 1, #points do
            local p = points[i]
            zugzugChain[i] = { map = p[1], u = p[2], v = p[3], title = p.title, from = p.from }
        end
        return zugzugChain
    end,
    ClearStops = function()
        zugzugChain = {}
        zugzugStops[#zugzugStops + 1] = { clear = true }
    end,
    GetStops = function()
        return zugzugChain
    end,
}
check("zugzuggo is ready when ZugZugGo is present", JustLevelPath.Ready("zugzuggo") == true)
check("zugzuggo setstops is accepted", JustLevelPath.Navigate("zugzuggo", {
    { map = 14, x = 0.3, y = 0.4, title = "ZugZugGo stop" },
}) == true)
check("zugzuggo setstops got the map pin", zugzugStops[1][1][1] == 14 and zugzugStops[1][1][2] == 0.3 and zugzugStops[1][1][3] == 0.4 and zugzugStops[1][1].title == "ZugZugGo stop" and zugzugStops[1][1].from == "JustLevel")
check("zugzuggo counts as leading while pending", JustLevelPath.Leading() == true)
check("zugzuggo still leads once GetStops has a stop", JustLevelPath.Leading() == true)
JustLevelPath.Release("zugzuggo")
check("zugzuggo clearstops was called", zugzugStops[#zugzugStops].clear == true and JustLevelPath.Leading() == false)
zugzugStops = {}
zugzugChain = { { map = 14, u = 0.1, v = 0.2 } }
ZugZugGo = {
    SetStops = function(self, points)
        return points
    end,
    ClearStops = function()
        zugzugChain = {}
        zugzugStops[#zugzugStops + 1] = { clear = true }
    end,
    GetStops = function()
        return zugzugChain
    end,
}
JustLevelPath.Clear("zugzuggo")
check("zugzuggo clear drops stops without a tracked navigate",
    zugzugStops[1] and zugzugStops[1].clear == true and #zugzugChain == 0 and JustLevelPath.Leading() == false)
ZugZugGo = {
    SetStops = "nope",
}
check("zugzuggo without SetStops is not ready", JustLevelPath.Ready("zugzuggo") == false)
ZugZugGo = nil
check("missing zugzuggo api is not ready", JustLevelPath.Ready("zugzuggo") == false)

local waypointCalls = {}
local waypointSession = nil
local waypointFlagged = false
local waypointAddonLoaded = false
local previousWaypointLoaded, previousWaypointCAddOns = IsAddOnLoaded, C_AddOns
local function setWaypointLoaded(loaded)
    waypointAddonLoaded = loaded and true or false
    C_AddOns = nil
    IsAddOnLoaded = function(name)
        if name == "WaypointUI" then
            return waypointAddonLoaded
        end
        if type(previousWaypointLoaded) == "function" then
            return previousWaypointLoaded(name)
        end
        return false
    end
end
local function installWaypointApi()
    WaypointUIAPI = {
        Navigation = {
            NewUserNavigation = function(options)
                waypointCalls[#waypointCalls + 1] = { set = options }
                waypointSession = {
                    name = options.name,
                    mapID = options.mapID,
                    x = options.x / 100,
                    y = options.y / 100,
                    flags = options.flags,
                }
                waypointFlagged = options.flags == "JustLevel"
                return waypointSession
            end,
            ClearUserNavigation = function()
                waypointCalls[#waypointCalls + 1] = { clear = true }
                waypointSession = nil
                waypointFlagged = false
            end,
            GetUserNavigation = function()
                return waypointSession
            end,
            IsUserNavigationFlagged = function(flag)
                return waypointFlagged and flag == "JustLevel"
            end,
        },
    }
end
installWaypointApi()
setWaypointLoaded(false)
check("pin overlay api alone is not ready until WaypointUI is loaded", JustLevelPath.PinOverlayReady() == false)
check("pin overlay StylePin no-ops when WaypointUI is not loaded", JustLevelPath.StylePin({
    { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
}) == nil and #waypointCalls == 0)
JustLevelPath.ClearPin()
check("pin overlay ClearPin no-ops NewUserNavigation clear when not loaded", #waypointCalls == 0)
setWaypointLoaded(true)
check("pin overlay is ready when WaypointUI is loaded and API is present", JustLevelPath.PinOverlayReady() == true)
check("pin overlay styles a named pin", JustLevelPath.StylePin({
    { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
}) == true)
check("pin overlay NewUserNavigation got the named pin",
    waypointCalls[1].set.mapID == 14
        and waypointCalls[1].set.x == 30
        and waypointCalls[1].set.y == 40
        and waypointCalls[1].set.name == "Kill 8 Boars"
        and waypointCalls[1].set.flags == "JustLevel"
        and waypointCalls[1].set.suppressAudio == true)
check("pin overlay does not count as Leading", JustLevelPath.Leading() == false)
JustLevelPath.ClearPin()
check("pin overlay clear drops the JustLevel pin",
    waypointCalls[#waypointCalls].clear == true and waypointSession == nil)
waypointCalls = {}
check("pin overlay fly-to pin keeps the land roost name and stays quiet", JustLevelPath.StylePin({
    {
        map = 1453, x = 0.70, y = 0.80, title = "Fly to Sentinel Hill",
        kind = "talk", source = "flight", quietArrival = true,
    },
}) == true)
check("pin overlay fly-to used NewUserNavigation name and suppressAudio",
    waypointCalls[1]
        and waypointCalls[1].set
        and waypointCalls[1].set.name == "Fly to Sentinel Hill"
        and waypointCalls[1].set.suppressAudio == true
        and waypointCalls[1].set.x == 70
        and waypointCalls[1].set.y == 80)
JustLevelPath.ClearPin()
waypointCalls = {}
pathlabGoals = {}
pathlabRoute = false
PathlabAPI = {
    SetGoal = function(mapID, x, y, title)
        pathlabGoals[#pathlabGoals + 1] = { mapID = mapID, x = x, y = y, title = title }
        pathlabRoute = true
        return true
    end,
    ClearGoal = function()
        pathlabRoute = false
        pathlabGoals[#pathlabGoals + 1] = { clear = true }
    end,
    HasRoute = function()
        return pathlabRoute
    end,
}
check("pathlab navigate also styles the WaypointUI pin", JustLevelPath.Navigate("pathlab", {
    { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
}) == true)
check("pathlab still set its own goal while overlay styled",
    pathlabGoals[1].mapID == 14 and pathlabGoals[1].title == "Kill 8 Boars"
        and waypointCalls[1] and waypointCalls[1].set.name == "Kill 8 Boars")
check("pathlab leading stays on PathLab, not the overlay", JustLevelPath.Leading() == true)
JustLevelPath.Release("pathlab")
check("pathlab release clears PathLab and the WaypointUI overlay",
    pathlabGoals[#pathlabGoals].clear == true
        and waypointCalls[#waypointCalls].clear == true
        and JustLevelPath.Leading() == false)
PathlabAPI = nil
WaypointUIAPI = {
    Navigation = {
        NewUserNavigation = "nope",
    },
}
check("pin overlay without NewUserNavigation is not ready", JustLevelPath.PinOverlayReady() == false)
WaypointUIAPI = nil
check("missing WaypointUI api is not pin-overlay ready", JustLevelPath.PinOverlayReady() == false)
IsAddOnLoaded = previousWaypointLoaded
C_AddOns = previousWaypointCAddOns

local gpsCalls = {}
local gpsHandlers = {}
local gpsDest
local gpsActions = { navigate = true, navigateTrip = true, clear = true, destination = true }
EasyFind = {
    API = {
        HasAction = function(id, name)
            return id == "gps" and gpsActions[name] and true or false
        end,
        CallAction = function(id, name, a, b)
            gpsCalls[#gpsCalls + 1] = { name = name, a = a, b = b }
            if name == "clear" and gpsHandlers.routeCleared then
                gpsHandlers.routeCleared()
            end
            if name == "destination" then
                return gpsDest
            end
            if name == "navigate" or name == "navigateTrip" then
                return true
            end
            return nil
        end,
        On = function(id, event, fn)
            gpsHandlers[event] = fn
        end,
    },
}
check("easyfind without its gps is named", JustLevelPath.MissingText("easyfind") == "no EasyFind GPS")
gpsActions.navigate = false
check("easyfind without navigate is not ready", JustLevelPath.Ready("easyfind") == false)
gpsActions.navigate = true
check("easyfind gps is ready", JustLevelPath.Ready("easyfind") == true)
check("one pathing addon is not a conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
do
    local previousLoaded, previousCAddOns = IsAddOnLoaded, C_AddOns
    local loaded = { EasyFind = true, EasyFind_GPS = true }
    C_AddOns = nil
    IsAddOnLoaded = function(name)
        return loaded[name] and true or false
    end
    ShortestPathForever = {
        API = {
            version = 2,
        },
    }
    check("easyfind loaded with shortest path absent is not a conflict",
        JustLevelPath.Loaded("easyfind") == true
            and JustLevelPath.Loaded("spf") == false
            and JustLevelPath.Ready("spf") == true
            and JustLevelPath.Conflict() == false
            and JustLevelPath.ConflictText() == nil)
    loaded.ShortestPathForever = true
    check("both pathing addons are a conflict", JustLevelPath.Conflict() == true)
    do
        local warn = JustLevelPath.ConflictText() or ""
        check("the conflict warning names both addons", warn:find("EasyFind", 1, true) ~= nil and warn:find("Shortest Path Forever", 1, true) ~= nil)
    end
    ShortestPathForever.API.Guidance = function()
        return nil, "disabled"
    end
    check("shortest path with journeys off is not a conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
    ShortestPathForever.API.Guidance = function()
        return nil, "none"
    end
    check("shortest path with journeys on stays a conflict", JustLevelPath.Conflict() == true)
    gpsActions.navigate = false
    check("easyfind without its guide is not a conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
    gpsActions.navigate = true
    loaded.EasyFind = false
    loaded.EasyFind_GPS = false
    check("unloaded easyfind is not a conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
    loaded.EasyFind = true
    loaded.EasyFind_GPS = true
    ShortestPathForever = nil
    check("clearing shortest path clears the conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
    IsAddOnLoaded = previousLoaded
    C_AddOns = previousCAddOns
end

local trip = JustLevelPath.Destinations({
    { map = 10, x = 0.2, y = 0.3, title = "Pick up", kind = "pickup", questID = 5, npcName = "Innkeeper" },
    { map = 11, x = 0.4, y = 0.5, title = "Kill", kind = "objective", hold = true },
})
check("a pickup is an offer", trip[1].questMark == "offer" and trip[1].questID == 5 and trip[1].npcName == "Innkeeper")
check("every JustLevel EasyFind stop arrives quietly", trip[1].quietArrival == true and trip[1].mapID == 10 and trip[2].quietArrival == true)
check("a held objective stays held", trip[2].hold == true and trip[2].questMark == nil)
local oneStop = JustLevelPath.Destinations({
    { map = 12, x = 0.1, y = 0.2, title = "Turn in", kind = "turnin", questID = 9 },
})
check("a single EasyFind stop arrives quietly", #oneStop == 1 and oneStop[1].quietArrival == true and oneStop[1].questMark == "turnin")
local flyPin = JustLevelPath.Destinations({
    {
        map = 1453, x = 0.71, y = 0.73, title = "Fly to Sentinel Hill",
        kind = "talk", source = "flight", quietArrival = true,
        npcName = "Dungar Longdrink",
    },
})
check("a Ready fly EasyFind pin keeps the land-roost name",
    #flyPin == 1 and flyPin[1].name == "Fly to Sentinel Hill"
    and flyPin[1].step == "Fly to Sentinel Hill"
    and flyPin[1].npcName == "Dungar Longdrink")
check("a Ready fly EasyFind pin always arrives quietly",
    flyPin[1].quietArrival == true and flyPin[1].mapID == 1453)

local cleared = 0
JustLevelPath.OnCleared(function()
    cleared = cleared + 1
end)
gpsCalls = {}
check("a trip goes to navigateTrip", JustLevelPath.Navigate("easyfind", {
    { map = 10, x = 0.2, y = 0.3, title = "Pick up", kind = "pickup" },
    { map = 11, x = 0.4, y = 0.5, title = "Kill", kind = "objective", hold = true },
}) == true)
check("the trip stays quiet and keeps the hearthstone", gpsCalls[1].name == "navigateTrip" and gpsCalls[1].b.quiet == true and gpsCalls[1].b.avoid.hearth == true)
gpsCalls = {}
check("a planned hearth trip lets EasyFind use the stone", JustLevelPath.Navigate("easyfind", {
    { map = 10, x = 0.2, y = 0.3, title = "Hearth to Goldshire", kind = "hearth", ride = true },
    { map = 11, x = 0.4, y = 0.5, title = "Kill", kind = "objective", hold = true },
}) == true and gpsCalls[1] and gpsCalls[1].b.avoid.hearth == false)
check("navigateTrip dests skip EasyFind arrival sound", gpsCalls[1].a[1].quietArrival == true and gpsCalls[1].a[2].quietArrival == true)
check("the plan counts as leading", JustLevelPath.Leading() == true)
gpsHandlers.routeStarted({ mapID = 11, x = 0.4, y = 0.5, name = "Kill" })
gpsDest = { mapID = 11, x = 0.4, y = 0.5 }
check("the landed route still leads", JustLevelPath.Leading() == true and cleared == 0)
gpsCalls = {}
JustLevelPath.Release("easyfind")
local clearedOurs = false
for i = 1, #gpsCalls do
    if gpsCalls[i].name == "clear" then
        clearedOurs = true
    end
end
check("our route is cleared", clearedOurs and cleared == 0 and JustLevelPath.Leading() == false)

gpsCalls = {}
JustLevelPath.Navigate("easyfind", { { map = 12, x = 0.1, y = 0.2, title = "One", kind = "turnin", questID = 9 } })
check("one stop uses navigate", gpsCalls[1].name == "navigate" and gpsCalls[1].a.questMark == "turnin" and gpsCalls[1].a.questID == 9 and gpsCalls[1].a.quietArrival == true)
gpsHandlers.routeStarted({ mapID = 12, x = 0.1, y = 0.2 })
gpsHandlers.routeStarted({ mapID = 99, x = 0.9, y = 0.9 })
check("someone else's route is left alone", cleared == 1 and JustLevelPath.Leading() == false)
gpsCalls = {}
JustLevelPath.Release("easyfind")
check("a route we do not own is not cleared", #gpsCalls == 0)

gpsDest = { mapID = 99, x = 0.9, y = 0.9 }
gpsCalls = {}
JustLevelPath.Clear("easyfind")
do
    local forced = false
    for i = 1, #gpsCalls do
        if gpsCalls[i].name == "clear" then
            forced = true
        end
    end
    check("clear forces easyfind off even without our pin", forced and JustLevelPath.Leading() == false)
end

JustLevelPath.Navigate("easyfind", { { map = 13, x = 0.5, y = 0.5, title = "Wait" } })
local before = cleared
gpsHandlers.routeCleared()
check("a clear during the plan is the planner", cleared == before and JustLevelPath.Leading() == true)
gpsHandlers.routeStarted({ mapID = 13, x = 0.5, y = 0.5 })
gpsDest = { mapID = 13, x = 0.5, y = 0.5 }
gpsHandlers.routeCleared()
check("the player putting the arrow away is remembered", cleared == before + 1 and JustLevelPath.Leading() == false)

do
    local clearCalls = 0
    local hasWaypoint = true
    local superOff = 0
    local droppedPlace = 0
    local disowned = 0
    local timerFns = {}
    local previousMap, previousSuper, previousTimer = C_Map, C_SuperTrack, C_Timer
    local previousEasy, previousCreate = EasyFind, CreateFrame
    local previousDb = JustLevelDB
    local watchOnEvent
    EasyFind = EasyFind or {}
    EasyFind._ns = {
        MapSearch = {
            DropWaypointChange = function(kind)
                if kind == "place" then
                    droppedPlace = droppedPlace + 1
                end
            end,
            SetEasyFindWaypointPlaced = function(_, placed)
                if not placed then
                    disowned = disowned + 1
                end
            end,
            WaypointChange = function(kind, fn)
                if kind == "clear" then
                    fn()
                end
            end,
        },
    }
    CreateFrame = function()
        return {
            RegisterEvent = function() end,
            SetScript = function(_, name, fn)
                if name == "OnEvent" then
                    watchOnEvent = fn
                end
            end,
        }
    end
    C_Map = {
        HasUserWaypoint = function()
            return hasWaypoint
        end,
        ClearUserWaypoint = function()
            clearCalls = clearCalls + 1
            hasWaypoint = false
        end,
    }
    C_SuperTrack = {
        IsSuperTrackingUserWaypoint = function()
            return true
        end,
        SetSuperTrackedUserWaypoint = function(on)
            if not on then
                superOff = superOff + 1
            end
        end,
    }
    C_Timer = {
        After = function(delay, fn)
            timerFns[#timerFns + 1] = { delay = delay, fn = fn }
            if delay == 0 then
                fn()
            end
        end,
    }
    JustLevelDB = { clearEasyFindWaypoint = false }
    clearCalls = 0
    check("clear waypoint stays off by default", JustLevelPath.MaybeClearEasyFindWaypoint() == false and clearCalls == 0)
    JustLevelDB.clearEasyFindWaypoint = true
    hasWaypoint = true
    check("clear waypoint removes Blizzard's pin when on", JustLevelPath.MaybeClearEasyFindWaypoint() == true and clearCalls == 1 and superOff == 1)
    check("clear waypoint disowns EasyFind before clear", disowned >= 1)
    check("clear waypoint drops a queued place", droppedPlace >= 1)
    hasWaypoint = false
    check("clear waypoint no-ops without a pin", JustLevelPath.MaybeClearEasyFindWaypoint() == false and clearCalls == 1)

    clearCalls = 0
    superOff = 0
    droppedPlace = 0
    disowned = 0
    hasWaypoint = true
    timerFns = {}
    JustLevelDB.clearEasyFindWaypoint = true
    gpsCalls = {}
    check("navigate with clear on schedules a Blizzard clear", JustLevelPath.Navigate("easyfind", {
        { map = 15, x = 0.3, y = 0.4, title = "Clear me", kind = "objective" },
    }) == true and clearCalls >= 1)
    check("navigate schedules more than one clear retry", #timerFns >= 2)
    hasWaypoint = true
    clearCalls = 0
    gpsDest = { mapID = 15, x = 0.3, y = 0.4 }
    gpsHandlers.routeStarted({ mapID = 15, x = 0.3, y = 0.4 })
    check("routeStarted schedules clears after EasyFind places", clearCalls >= 1 and JustLevelPath.Leading() == true)
    -- Simulate EasyFind_GPS TrackStep placing after routeStarted.
    hasWaypoint = true
    clearCalls = 0
    check("USER_WAYPOINT_UPDATED watch is armed", type(watchOnEvent) == "function")
    watchOnEvent()
    check("USER_WAYPOINT_UPDATED re-clears a late place", clearCalls >= 1 and hasWaypoint == false)
    JustLevelPath.Release("easyfind")

    JustLevelDB = previousDb
    C_Map = previousMap
    C_SuperTrack = previousSuper
    C_Timer = previousTimer
    EasyFind = previousEasy
    CreateFrame = previousCreate
end

JustLevelPath.Navigate("easyfind", { { map = 14, x = 0.2, y = 0.2, title = "Drop" } })
JustLevelPath.Release("easyfind")
gpsCalls = {}
gpsHandlers.routeStarted({ mapID = 14, x = 0.2, y = 0.2 })
check("the dropped plan is cleared when it starts", #gpsCalls == 1 and gpsCalls[1].name == "clear" and JustLevelPath.Leading() == false)

gpsDest = nil
local clock = 100
GetTime = function()
    return clock
end
JustLevelPath.Navigate("easyfind", { { map = 15, x = 0.3, y = 0.3, title = "Slow" } })
check("a plan that has not landed yet still leads", JustLevelPath.Leading() == true)
clock = 109
check("a plan that never lands stops leading", JustLevelPath.Leading() == false)
GetTime = nil

clock = 400
GetTime = function()
    return clock
end
JustLevelPath.Navigate("easyfind", {
    { map = 16, x = 0.1, y = 0.2, title = "Boars" },
    { map = 16, x = 0.8, y = 0.9, title = "Turn in" },
})
gpsDest = { mapID = 16, x = 0.8, y = 0.9 }
check("the line still up is not the new quest order", JustLevelPath.Leading() == true)
clock = 409
check("a reorder that never draws is given up", JustLevelPath.Leading() == false)
JustLevelPath.Navigate("easyfind", {
    { map = 16, x = 0.1, y = 0.2, title = "Boars" },
    { map = 16, x = 0.8, y = 0.9, title = "Turn in" },
})
gpsHandlers.routeStarted({ mapID = 16, x = 0.8, y = 0.9, name = "Turn in" })
clock = 430
check("a drawn reorder keeps the line", JustLevelPath.Leading() == true)
JustLevelPath.Release("easyfind")
GetTime = nil

check("turn delta takes the short way round", math.abs(JustLevelArrow.TurnDelta(0.1, math.pi * 2 - 0.1) - 0.2) < 0.0001)
check("bearing faces the pin", math.abs(JustLevelArrow.Bearing(0, 0, 1, 0)) < 0.0001)
local bendX, bendY = JustLevelArrow.NextBend({ 0, 0, 8, 0, 8, 12, 30, 12 }, { 0, 8, 20, 42 }, 0)
check("a bend inside the lookahead is the aim", bendX == 8 and bendY == 0)
local straightX, straightY = JustLevelArrow.NextBend({ 0, 0, 5, 0, 10, 0, 15, 0, 25, 0, 40, 0 }, { 0, 5, 10, 15, 25, 40 }, 0)
check("a straight path aims ahead along it", straightX == 15 and straightY == 0)
local nextX, nextY = JustLevelArrow.NextBend({ 0, 0, 8, 0, 8, 12, 30, 12 }, { 0, 8, 20, 42 }, 8)
check("a reached bend hands the arrow to the next one", nextX == 8 and nextY == 12)
local bareX, bareY = JustLevelArrow.NextBend({ 0, 0, 20, 0, 20, 20 }, nil, 0)
check("a path without yard marks still aims at the first bend", bareX == 20 and bareY == 0)
check("an empty path has no bend", JustLevelArrow.NextBend({}, nil, 0) == nil)

local spfStop = 1
ShortestPathForever = {
    API = {
        version = 2,
        CurrentStop = function(owner)
            if owner == "JustLevel" then
                return spfStop
            end
            return nil
        end,
        Guidance = function()
            return { map = 1429, x = 0.55, y = 0.44, title = "Bend" }
        end,
    },
}
local guided = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "spf")
check("shortest path aims at guidance", guided and guided.source == "spf" and guided.x == 0.55 and guided.title == "Bend")
ShortestPathForever.API.Guidance = function()
    return {
        leg = 1,
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.10, y = 0.20 },
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1429, x = 0.90, y = 0.80 },
        },
        index = 3,
    }
end
local curved = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.90, y = 0.80, title = "Wolves", routeTitle = "Wolves" },
}, "spf")
check("a curved path aims at the next bend", curved and curved.source == "spf" and curved.x == 0.40 and curved.y == 0.30 and curved.title == "Wolves")
ShortestPathForever.API.Guidance = function()
    return {
        waypoints = {
            { map = 1429, x = 0.20, y = 0.20 },
            { map = 1429, x = 0.50, y = 0.20 },
            { map = 1429, x = 0.90, y = 0.90 },
        },
        index = 2,
    }
end
local indexed = JustLevelArrow.AimPlace({ { map = 1429, x = 0.90, y = 0.90, title = "Camp" } }, "spf")
check("a bend index is used when the point is missing", indexed and indexed.x == 0.50 and indexed.y == 0.20 and indexed.title == "Camp")
ShortestPathForever.API.Guidance = function()
    return { map = 1429, x = 0.55, y = 0.44, title = "Bend" }
end
spfStop = 3
local ahead = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.1, y = 0.2, title = "Blackwood", routeTitle = "Blackwood" },
    { map = 1429, x = 0.4, y = 0.5, title = "Gyromast's Retrieval" },
}, "spf")
check("a later SPF stop keeps the arrow on step 1", ahead and ahead.source == "step" and ahead.title == "Blackwood" and ahead.x == 0.1)
spfStop = 1
ShortestPathForever.API.Guidance = function()
    return nil, "paused"
end
local stepped = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step", routeTitle = "Wolves" } }, "spf")
check("a quiet guidance falls back to the step", stepped and stepped.source == "step" and stepped.title == "Wolves" and stepped.x == 0.1)
local afterSkip = JustLevelArrow.AimPlace({
    { skipped = true, map = 1429, x = 0.9, y = 0.9, title = "Done" },
    { map = 1429, x = 0.1, y = 0.2, title = "Next", routeTitle = "Next" },
}, "spf")
check("a skipped step is not the aim", afterSkip and afterSkip.title == "Next")
spfStop = 1
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1436, x = 0.80, y = 0.80 },
        },
    }
end
local pulled = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Stay", routeTitle = "Stay" },
}, "spf", 700)
check("a context switch tax keeps the arrow on the quest log step",
    pulled and pulled.source == "step" and pulled.map == 1429 and pulled.title == "Stay" and pulled.x == 0.10)
local untaxedPull = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Stay", routeTitle = "Stay" },
}, "spf")
check("without a tax the arrow follows the pin in the other zone",
    untaxedPull and untaxedPull.source == "spf" and untaxedPull.x == 0.40)
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1429, x = 0.90, y = 0.90 },
        },
    }
end
local taxedBend = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.90, y = 0.90, title = "Stay", routeTitle = "Stay" },
}, "spf", 700)
check("a taxed route still follows the bend to that step",
    taxedBend and taxedBend.source == "spf" and taxedBend.x == 0.40 and taxedBend.y == 0.30)
local savedMapInfo = C_Map
C_Map = {
    GetMapInfo = function(id)
        if id == 1429 then return { mapType = 3, parentMapID = 1415 } end
        if id == 50 then return { mapType = 5, parentMapID = 1429 } end
        return nil
    end,
}
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 50, x = 0.20, y = 0.20 },
        },
    }
end
local caveAim = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Cave", routeTitle = "Cave" },
}, "spf", 700)
check("a taxed arrow still follows the path into a cave",
    caveAim and caveAim.source == "spf" and caveAim.x == 0.40)
C_Map = savedMapInfo
ShortestPathForever.API.CurrentStop = nil
ShortestPathForever.API.Guidance = function()
    return { map = 1429, x = 0.55, y = 0.44, title = "Stray" }
end
local unowned = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step", routeTitle = "Owned" } }, "spf")
check("guidance without ownership falls back to the step", unowned and unowned.source == "step" and unowned.title == "Owned")

gpsDest = { mapID = 1431, x = 0.7, y = 0.8, name = "GPS" }
local gpsAim = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("easyfind aims at its destination", gpsAim and gpsAim.source == "easyfind" and gpsAim.map == 1431 and gpsAim.title == "GPS")
local taxedGps = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.1, y = 0.2, title = "Stay", routeTitle = "Stay" },
}, "easyfind", 700)
check("a context switch tax keeps the arrow off an easyfind pin in another zone",
    taxedGps and taxedGps.source == "step" and taxedGps.map == 1429 and taxedGps.title == "Stay")

local previousMap = C_Map
local previousVector = CreateVector2D
C_Map = {
    GetMapPosFromWorldPos = function(_, vec)
        return 1431, { x = vec.x / 100, y = vec.y / 100 }
    end,
}
CreateVector2D = function(x, y)
    return { x = x, y = y }
end
EasyFind._ns = {
    GPSFollow = {
        Now = function()
            return {
                ci = 1415,
                along = 0,
                path = {
                    pts = { 0, 0, 10, 0, 10, 40 },
                    cum = { 0, 10, 50 },
                },
                tx = 10,
                ty = 40,
            }
        end,
    },
}
local alongPath = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("a curved easyfind path aims at the next bend",
    alongPath and alongPath.source == "easyfind" and alongPath.map == 1431 and alongPath.title == "GPS"
    and math.abs(alongPath.x - 0.10) < 0.0001 and math.abs(alongPath.y - 0) < 0.0001)
local savedDest = gpsDest
gpsDest = { mapID = 1429, x = 0.9, y = 0.9, name = "Stay" }
local taxedEasyBend = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.9, y = 0.9, title = "Stay", routeTitle = "Stay" },
}, "easyfind", 700)
check("a taxed easyfind path still aims at the next bend",
    taxedEasyBend and taxedEasyBend.source == "easyfind" and taxedEasyBend.map == 1431
    and math.abs(taxedEasyBend.x - 0.10) < 0.0001 and taxedEasyBend.title == "Stay")
gpsDest = savedDest
EasyFind._ns.GPSFollow.Now = function()
    error("follow down")
end
local fallen = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("a missing walk still aims at the destination", fallen and fallen.x == 0.7 and fallen.y == 0.8)
C_Map = previousMap
CreateVector2D = previousVector

do
    local boars = {
        key = "1:kill:1", questId = 1, kind = "kill",
        map = 1429, x = 0.1, y = 0.2, title = "Boars", routeTitle = "Boars",
    }
    local wolves = {
        key = "2:kill:1", questId = 2, kind = "kill",
        map = 1431, x = 0.4, y = 0.5, title = "Wolves", routeTitle = "Wolves",
    }
    local steps = { boars, wolves }
    local previousLevel = JustLevel
    local previousLog = C_QuestLog
    local previousStop = ShortestPathForever.API.CurrentStop
    local previousGuide = ShortestPathForever.API.Guidance
    JustLevel = { steps = steps }
    ShortestPathForever.API.CurrentStop = function(owner)
        if owner == "JustLevel" then
            return 1
        end
        return nil
    end
    ShortestPathForever.API.Guidance = function()
        return { map = 1429, x = 0.55, y = 0.44, title = "Bend" }
    end
    check("navigate sets the waypoint", JustLevelArrow.ToggleWaypoint(wolves) == true)
    check("a step with no place does not replace it", JustLevelArrow.ToggleWaypoint({ title = "Nowhere" }) == nil)
    check("the pin is still that quest", JustLevelArrow.IsWaypoint(wolves) and not JustLevelArrow.IsWaypoint(boars))
    local aimed = JustLevelArrow.AimPlace(steps, "spf", 700)
    check("a navigate waypoint replaces step 1",
        aimed and aimed.source == "step" and aimed.map == 1431 and aimed.x == 0.4 and aimed.title == "Wolves")
    check("a context switch tax does not drop the navigate pin", aimed and aimed.map == 1431)
    local sent = JustLevelArrow.RouteStop()
    check("the pathing stop is the navigate pin", sent and sent.map == 1431 and sent.x == 0.4 and sent.title == "Wolves")
    ShortestPathForever.API.Guidance = function()
        return {
            point = { map = 1431, x = 0.2, y = 0.2 },
            waypoints = {
                { map = 1431, x = 0.2, y = 0.2 },
                { map = 1431, x = 0.4, y = 0.5 },
            },
        }
    end
    local along = JustLevelArrow.AimPlace(steps, "spf", 700)
    check("guidance that ends on the navigate pin still leads",
        along and along.source == "spf" and along.x == 0.2 and along.y == 0.2 and along.title == "Wolves")
    ShortestPathForever.API.Guidance = function()
        return {
            point = { map = 1429, x = 0.2, y = 0.2 },
            waypoints = {
                { map = 1429, x = 0.2, y = 0.2 },
                { map = 1429, x = 0.1, y = 0.2 },
            },
        }
    end
    local held = JustLevelArrow.AimPlace(steps, "spf")
    check("guidance for step 1 does not steal a navigate pin",
        held and held.source == "step" and held.map == 1431 and held.x == 0.4)
    check("navigate on the same card clears it", JustLevelArrow.ToggleWaypoint(wolves) == false)
    local restored = JustLevelArrow.AimPlace(steps, "spf")
    check("clearing navigate returns step 1",
        restored and restored.source == "spf" and restored.map == 1429 and restored.x == 0.2)
    check("navigate on another card replaces the pin",
        JustLevelArrow.ToggleWaypoint(wolves) == true and JustLevelArrow.ToggleWaypoint(boars) == true
        and JustLevelArrow.IsWaypoint(boars) and not JustLevelArrow.IsWaypoint(wolves))
    JustLevelArrow.ReleaseManual()
    local calls = 0
    JustLevel.Retarget = function()
        calls = calls + 1
    end
    wolves.objectiveDone = true
    check("navigate can target the finished card", JustLevelArrow.ToggleWaypoint(wolves) == true)
    local finished = JustLevelArrow.AimPlace(steps, "spf")
    check("a finished navigate card returns step 1",
        finished and finished.map == 1429 and finished.x == 0.2 and calls == 1 and JustLevelArrow.RouteStop() == nil)
    wolves.objectiveDone = nil
    wolves.progress = { cur = 6, max = 6 }
    JustLevel.Retarget = nil
    JustLevelArrow.ToggleWaypoint(wolves)
    local counted = JustLevelArrow.AimPlace(steps, "spf")
    check("a full objective count returns step 1", counted and counted.map == 1429 and JustLevelArrow.RouteStop() == nil)
    wolves.progress = nil
    C_QuestLog = nil
    JustLevelArrow.ToggleWaypoint(wolves)
    local away = JustLevelArrow.AimPlace({ boars }, "spf")
    check("a card that left the pane keeps its pin", away and away.source == "step" and away.map == 1431 and away.x == 0.4)
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id)
            return id == 2
        end,
    }
    local handed = JustLevelArrow.AimPlace({ boars }, "spf")
    check("turning that quest in returns step 1",
        handed and handed.map == 1429 and JustLevelArrow.RouteStop() == nil)
    JustLevelArrow.ToggleWaypoint(wolves)
    check("a manual waypoint change drops the pin", JustLevelArrow.ReleaseManual() == true and JustLevelArrow.RouteStop() == nil)
    check("a second manual change is already clear", JustLevelArrow.ReleaseManual() == false)
    local routeFile = io.open("JustLevel.lua", "r")
    local routeText = routeFile:read("*a")
    routeFile:close()
    check("the navigate pin replaces the submitted step", routeText:find("JustLevelArrow.RouteStop", 1, true) ~= nil)
    check("a manual pathing change restores step 1",
        routeText:find("ReleaseManual", 1, true) ~= nil and routeText:find("JustLevel.Retarget", 1, true) ~= nil)
    JustLevelArrow.ReleaseManual()
    local giver = {
        key = "4:pickup", questId = 4, kind = "pickup",
        map = 1429, x = 0.55, y = 0.66, title = "Giver",
    }
    local later = {
        key = "4:kill:1", questId = 4, kind = "kill",
        map = 1429, x = 0.2, y = 0.3, title = "Boars later",
    }
    local indoor = {
        key = "5:pickup", questId = 5, kind = "pickup",
        map = 1581, x = 0.2, y = 0.3, title = "Inside", insideDungeon = true,
    }
    JustLevel = { steps = { giver, later, indoor } }
    C_QuestLog = nil
    check("navigate on an unaccepted pickup walks to the giver", JustLevelArrow.ToggleWaypoint(giver) == true)
    local pickupPin = JustLevelArrow.RouteStop()
    check("that pickup pin has the giver coordinates and no quest waypoint",
        pickupPin and pickupPin.map == 1429 and pickupPin.x == 0.55 and pickupPin.questID == nil)
    JustLevelArrow.ReleaseManual()
    check("navigate on a later card of an unaccepted quest walks to the pickup",
        JustLevelArrow.ToggleWaypoint(later) == true)
    local redirected = JustLevelArrow.RouteStop()
    check("the later card still aims at the pickup",
        redirected and redirected.map == 1429 and redirected.x == 0.55 and redirected.questID == nil)
    check("the later card counts as that same navigate choice", JustLevelArrow.IsWaypoint(later))
    JustLevelArrow.ReleaseManual()
    check("an indoor pickup can be navigated", JustLevelArrow.ToggleWaypoint(indoor) == true)
    local indoorPin = JustLevelArrow.RouteStop()
    check("the indoor pickup pin stays on that map", indoorPin and indoorPin.map == 1581 and indoorPin.x == 0.2)
    JustLevelArrow.ReleaseManual()
    C_QuestLog = {
        GetLogIndexForQuestID = function(id)
            if id == 4 then
                return 1
            end
            return nil
        end,
    }
    check("navigate on a quest already in the log still aims at the clicked card",
        JustLevelArrow.ToggleWaypoint(later) == true)
    local loggedPin = JustLevelArrow.RouteStop()
    check("that logged card keeps its own pin",
        loggedPin and loggedPin.map == 1429 and loggedPin.x == 0.2)
    JustLevelArrow.ReleaseManual()
    local savage = JustLevelProfessions.AnglerNavigateStep(4)
    check("clicking Savage Coast navigates to that fish", JustLevelArrow.ToggleWaypoint(savage) == true)
    local savagePin = JustLevelArrow.RouteStop()
    check("the Savage Coast waypoint names that fish only",
        savagePin and savagePin.map == 1434
        and savagePin.title == "Savage Coast Blue Sailfin - Savage Coast in Stranglethorn Vale")
    check("the Savage Coast navigate pin clears on a second click", JustLevelArrow.ToggleWaypoint(savage) == false)
    ShortestPathForever.API.CurrentStop = previousStop
    ShortestPathForever.API.Guidance = previousGuide
    JustLevel = previousLevel
    C_QuestLog = previousLog
end

EasyFind = nil
ShortestPathForever = nil

do
    local scripts = {}
    local shown = false
    local previousCreate = CreateFrame
    local previousParent = UIParent
    local previousLevel = JustLevel
    local previousDB = JustLevelDB
    local function noop() end
    local function child()
        return setmetatable({}, { __index = function() return noop end })
    end
    local function host()
        return setmetatable({}, {
            __index = function(_, key)
                if key == "SetScript" then
                    return function(_, name, fn)
                        scripts[name] = fn
                    end
                elseif key == "CreateTexture" or key == "CreateFontString" then
                    return function()
                        return child()
                    end
                elseif key == "Hide" then
                    return function()
                        shown = false
                    end
                elseif key == "Show" then
                    return function()
                        shown = true
                    end
                elseif key == "IsShown" then
                    return function()
                        return shown
                    end
                elseif key == "GetEffectiveScale" then
                    return function()
                        return 1
                    end
                end
                return noop
            end,
        })
    end
    UIParent = host()
    CreateFrame = function()
        return host()
    end
    JustLevel = { steps = { { map = 1429, x = 0.1, y = 0.2, title = "Step" } } }
    JustLevelDB = { enabled = true, arrow = true, pathing = "spf" }
    local guideCalls = 0
    ShortestPathForever = {
        API = {
            version = 2,
            CurrentStop = function()
                return 1
            end,
            Guidance = function()
                guideCalls = guideCalls + 1
                return { map = 1413, x = 0.9, y = 0.9, title = "Bend" }
            end,
        },
    }
    local painted = false
    local realPaint = JustLevelArrow._Paint
    JustLevelArrow._Paint = function(...)
        painted = true
        return realPaint(...)
    end
    JustLevelArrow.Refresh()
    JustLevelArrow._Paint = realPaint
    local aim = JustLevelArrow.CurrentAim()
    check("the arrow shows while its setting is on",
        shown and scripts.OnUpdate ~= nil and aim ~= nil)
    check("refresh keeps the arrow on the quest-log step",
        aim and aim.map == 1429 and aim.x == 0.1 and aim.y == 0.2 and aim.title == "Step")
    check("refresh does not paint through pathing guidance",
        painted == false and guideCalls == 0)
    local sameFrame = pcall(scripts.OnUpdate, {}, 0)
    check("the same frame after refresh still skips pathing guidance",
        sameFrame and guideCalls == 0 and JustLevelArrow.CurrentAim()
        and JustLevelArrow.CurrentAim().source == "step")
    JustLevelDB.arrow = false
    local offOk, offErr = pcall(scripts.OnUpdate, {}, 0.041)
    check("turning the arrow off does not call a nil function", offOk and offErr == nil)
    check("the arrow stays hidden while its setting is off",
        shown == false and JustLevelArrow.CurrentAim() == nil)
    painted = false
    JustLevelArrow._Paint = function()
        painted = true
    end
    local stillOff = pcall(scripts.OnUpdate, {}, 0.041)
    JustLevelArrow._Paint = realPaint
    check("an off arrow does not aim", stillOff and painted == false and JustLevelArrow.CurrentAim() == nil)
    JustLevelDB.arrow = true
    local onOk = pcall(scripts.OnUpdate, {}, 0.041)
    check("the arrow aims again when its setting is on",
        onOk and shown and JustLevelArrow.CurrentAim() ~= nil)
    JustLevelArrow.Shutdown()
    ShortestPathForever = nil
    CreateFrame = previousCreate
    UIParent = previousParent
    JustLevel = previousLevel
    JustLevelDB = previousDB
end

do
    local previousTomTom, previousLoaded, previousCAddOns = TomTom, IsAddOnLoaded, C_AddOns
    local previousDB = JustLevelDB
    local tomtomCalls = {}
    local tomtomLoaded = false
    C_AddOns = nil
    IsAddOnLoaded = function(name)
        if name == "TomTom" then
            return tomtomLoaded
        end
        if type(previousLoaded) == "function" then
            return previousLoaded(name)
        end
        return false
    end
    local tomtomLiveUid
    TomTom = {
        AddWaypoint = function(_, mapID, x, y, opts)
            tomtomCalls[#tomtomCalls + 1] = { set = { mapID = mapID, x = x, y = y, opts = opts } }
            tomtomLiveUid = { mapID, x, y, title = opts and opts.title, uid = #tomtomCalls }
            return tomtomLiveUid
        end,
        RemoveWaypoint = function(_, uid)
            tomtomCalls[#tomtomCalls + 1] = { clear = uid }
            if tomtomLiveUid == uid then
                tomtomLiveUid = nil
            end
        end,
        IsValidWaypoint = function(_, uid)
            return tomtomLiveUid ~= nil and uid == tomtomLiveUid
        end,
    }
    JustLevelDB = { enabled = true, tomtomWaypoint = true }
    check("TomTom overlay is not ready until TomTom is loaded", JustLevelPath.TomTomReady() == false)
    check("TomTom StyleTomTom no-ops when TomTom is not loaded",
        JustLevelPath.StyleTomTom({
            { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
        }) == nil and #tomtomCalls == 0)
    local missingOk = pcall(JustLevelPath.StyleTomTom, {
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    })
    check("missing TomTom does not error", missingOk == true)
    tomtomLoaded = true
    check("TomTom overlay is ready when TomTom is loaded and API is present", JustLevelPath.TomTomReady() == true)
    check("TomTom styles the current step", JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
        { map = 15, x = 0.1, y = 0.2, title = "Later Stop" },
    }) == true)
    check("TomTom AddWaypoint got the current step in 0-1 coords",
        tomtomCalls[1]
            and tomtomCalls[1].set
            and tomtomCalls[1].set.mapID == 14
            and tomtomCalls[1].set.x == 0.3
            and tomtomCalls[1].set.y == 0.4
            and tomtomCalls[1].set.opts.title == "Kill 8 Boars"
            and tomtomCalls[1].set.opts.from == "JustLevel"
            and tomtomCalls[1].set.opts.persistent == false
            and tomtomCalls[1].set.opts.silent == true
            and tomtomCalls[1].set.opts.cleardistance == 0)
    check("the same TomTom step is not placed twice", JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    }) == true and #tomtomCalls == 1)
    check("a new TomTom step replaces the previous waypoint", JustLevelPath.StyleTomTom({
        { map = 15, x = 0.5, y = 0.6, title = "Turn in to Marshal McBride" },
    }) == true)
    check("replacing a TomTom step removes the old waypoint first",
        tomtomCalls[2] and tomtomCalls[2].clear ~= nil
            and tomtomCalls[3] and tomtomCalls[3].set
            and tomtomCalls[3].set.mapID == 15
            and tomtomCalls[3].set.opts.title == "Turn in to Marshal McBride")
    -- TomTom can drop the live pin while the same step is still current.
    JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    })
    tomtomLiveUid = nil
    local beforeRestore = #tomtomCalls
    check("a TomTom pin dropped mid-step is placed again", JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    }) == true
        and #tomtomCalls > beforeRestore
        and tomtomCalls[#tomtomCalls]
        and tomtomCalls[#tomtomCalls].set
        and tomtomCalls[#tomtomCalls].set.mapID == 14
        and tomtomCalls[#tomtomCalls].set.opts.title == "Kill 8 Boars"
        and tomtomCalls[#tomtomCalls].set.opts.cleardistance == 0
        and tomtomLiveUid ~= nil)
    check("a step with no map place clears the TomTom waypoint",
        JustLevelPath.StyleTomTom({}) == false
            and tomtomCalls[#tomtomCalls].clear ~= nil)
    tomtomCalls = {}
    JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    })
    JustLevelDB.tomtomWaypoint = false
    check("turning the TomTom option off clears JustLevel's waypoint",
        JustLevelPath.StyleTomTom({
            { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
        }) == nil and tomtomCalls[#tomtomCalls].clear ~= nil)
    JustLevelDB.tomtomWaypoint = true
    JustLevelDB.enabled = false
    tomtomCalls = {}
    JustLevelPath.StyleTomTom({
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    })
    JustLevelPath.SyncTomTom({}, function()
        return { { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" } }
    end)
    check("a disabled addon clears the TomTom waypoint", tomtomCalls[#tomtomCalls] and tomtomCalls[#tomtomCalls].clear ~= nil)
    TomTom = {
        AddWaypoint = function()
            error("TomTom blew up")
        end,
        RemoveWaypoint = function()
            error("TomTom clear blew up")
        end,
    }
    JustLevelDB.enabled = true
    local boomOk = pcall(JustLevelPath.StyleTomTom, {
        { map = 14, x = 0.3, y = 0.4, title = "Kill 8 Boars" },
    })
    check("a TomTom API error does not escape StyleTomTom", boomOk == true)
    TomTom = previousTomTom
    IsAddOnLoaded = previousLoaded
    C_AddOns = previousCAddOns
    JustLevelDB = previousDB
    JustLevelPath.ClearTomTom()
end
end
checkPathing()
