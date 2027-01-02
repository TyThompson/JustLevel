-- EasyFind settings index: action text as subtitle path, not bare labels.

dofile("JustLevelEasyFind.lua")
dofile("JustLevelPath.lua")

JustLevelDB = {
    hideEscorts = false,
    hideRepeatable = true,
    hidePvp = false,
    hideElite = false,
    autoGrab = true,
    autoComplete = false,
    autoShare = false,
    clearEasyFindWaypoint = false,
    tomtomWaypoint = true,
    showQuestLevel = true,
    debug = false,
    pathing = "builtin",
    routeStrategy = "travel",
    instancePickups = { gnomeregan = true },
    attunePickups = {},
}

local slashCalls = {}
JustLevel = {
    Slash = function(msg)
        slashCalls[#slashCalls + 1] = msg or ""
    end,
    Refresh = function() end,
    SetPathing = function(id)
        JustLevelDB.pathing = id
    end,
}
JustLevelUI = {
    OpenOptions = function()
        slashCalls[#slashCalls + 1] = "options-open"
    end,
    SyncOptions = function() end,
}

local rows = JustLevelEasyFind.SettingsRows()
check("settings rows are a list", type(rows) == "table" and #rows > 0)

local byName = {}
local commandCount, guideCount, filterCount = 0, 0, 0
for i = 1, #rows do
    local row = rows[i]
    byName[row.name] = byName[row.name] or {}
    byName[row.name][#byName[row.name] + 1] = row
    check("row " .. tostring(row.name) .. " has a path", type(row.path) == "string" and row.path ~= "")
    check("row " .. tostring(row.name) .. " opens", type(row.open) == "function")
    check("row " .. tostring(row.name) .. " path is not a bare category",
        row.path ~= "Command" and row.path ~= "Guide" and row.path ~= "Avoid"
        and row.path ~= "Dungeon filter" and row.path ~= "Pathing")
    if type(row.name) == "string" and row.name:find("^/jl") then
        commandCount = commandCount + 1
    end
    if row.control and row.control.kind == "button" and not (type(row.name) == "string" and row.name:find("^/jl")) then
        guideCount = guideCount + 1
    end
    if row.control and row.control.kind == "check" and row.path:find("dungeon", 1, true) then
        filterCount = filterCount + 1
    end
end

check("command rows are indexed", commandCount >= 10)
check("guide rows are indexed", guideCount >= 5)

local function firstNamed(name)
    local list = byName[name]
    return list and list[1] or nil
end

local function namedWith(name, needle)
    local list = byName[name] or {}
    for i = 1, #list do
        if list[i].path:find(needle, 1, true) then
            return list[i]
        end
    end
end

local jlPvp = firstNamed("/jl pvp")
check("/jl pvp path says what it does", jlPvp and jlPvp.path:find("PvP", 1, true) ~= nil)
check("/jl pvp is not a bare Command label", jlPvp and jlPvp.path ~= "Command")

local jlComplete = firstNamed("/jl complete")
check("/jl complete path says what it does",
    jlComplete and jlComplete.path:find("completing", 1, true) ~= nil)

local jlTrace = firstNamed("/jl trace")
check("/jl trace is indexed for EasyFind", jlTrace ~= nil)
check("/jl trace path mentions Trace", jlTrace and jlTrace.path:find("Trace", 1, true) ~= nil)

local paneVersion = firstNamed("Show version on Quest Pane")
check("Show version on Quest Pane is indexed for EasyFind", paneVersion ~= nil and paneVersion.control and paneVersion.control.kind == "check")
check("Show version on Quest Pane starts off", paneVersion and paneVersion.control.get() == false)

local autoShare = firstNamed("Share party quests automatically")
check("Share party quests automatically is indexed for EasyFind", autoShare ~= nil and autoShare.control and autoShare.control.kind == "check")
check("Share party quests automatically starts off", autoShare and autoShare.control.get() == false)

local pvp = namedWith("PvP Quests", "PvP")
check("PvP Quests path says what selecting does", pvp and pvp.control and pvp.control.kind == "check")
check("PvP Quests reads the saved flag", pvp and pvp.control.get() == false)
pvp.control.set(true)
check("PvP Quests writes the saved flag", JustLevelDB.hidePvp == true)

local gnomeFilter = namedWith("Gnomeregan", "dungeon")
local gnomeGuide = namedWith("Gnomeregan", "Open") or namedWith("Gnomeregan", "guide")
-- Guide blurbs vary; accept any second Gnomeregan row that is a button.
if not gnomeGuide then
    local list = byName.Gnomeregan or {}
    for i = 1, #list do
        if list[i].control and list[i].control.kind == "button" then
            gnomeGuide = list[i]
            break
        end
    end
end
check("Gnomeregan is both a filter and a guide", gnomeFilter ~= nil and gnomeGuide ~= nil)
check("Gnomeregan starts selected", gnomeFilter and gnomeFilter.control.get() == true)
gnomeFilter.control.set(false)
check("Gnomeregan can be cleared", JustLevelFilter.InstanceSelected(JustLevelDB.instancePickups, "gnomeregan") == false)

local firstAid = firstNamed("First Aid")
check("First Aid is a guide row", firstAid and firstAid.control and firstAid.control.kind == "button")
check("First Aid path is not bare Guide", firstAid and firstAid.path ~= "Guide")
slashCalls = {}
firstAid.control.press()
check("First Aid opens its guide id", slashCalls[1] == "prof-first-aid")

local function hasKeyword(row, needle)
    if not row or type(row.keywords) ~= "table" then
        return false
    end
    for i = 1, #row.keywords do
        if row.keywords[i] == needle then
            return true
        end
    end
    return false
end

local onyxiaGuide = firstNamed("Onyxia")
local moltenFilter = namedWith("Molten Core", "Attunement")
check("Onyxia guide indexes Attunements", hasKeyword(onyxiaGuide, "attunements"))
check("Molten Core filter indexes Attunements", hasKeyword(moltenFilter, "attunements"))

local coldflameGuide = firstNamed("Coldflame Saber")
local witsGuide = firstNamed("Wit's Edge")
local function keywordBlob(row)
    if not row or type(row.keywords) ~= "table" then
        return ""
    end
    return table.concat(row.keywords, "\n")
end
check("Coldflame Saber indexes melee mage search terms",
    coldflameGuide and hasKeyword(coldflameGuide, "coldflame")
    and hasKeyword(coldflameGuide, "coldflame saber")
    and hasKeyword(coldflameGuide, "scroll of the saber")
    and keywordBlob(coldflameGuide):find("melee mage", 1, true)
    and keywordBlob(coldflameGuide):find("comprehension", 1, true))
check("Wit's Edge indexes melee mage search terms",
    witsGuide and hasKeyword(witsGuide, "wits edge")
    and hasKeyword(witsGuide, "wit's edge")
    and hasKeyword(witsGuide, "scroll of wit")
    and keywordBlob(witsGuide):find("melee mage", 1, true)
    and keywordBlob(witsGuide):find("comprehension", 1, true))

local linkenGuide = firstNamed("Linken's Sword of Mastery")
check("Linken's Sword of Mastery indexes Zelda chain search terms",
    linkenGuide and hasKeyword(linkenGuide, "linken")
    and hasKeyword(linkenGuide, "linken's sword")
    and hasKeyword(linkenGuide, "zelda sword")
    and hasKeyword(linkenGuide, "blazerunner")
    and hasKeyword(linkenGuide, "aquementas")
    and hasKeyword(linkenGuide, "secret to everybody")
    and hasKeyword(linkenGuide, "dangerous to go alone")
    and hasKeyword(linkenGuide, "linken's boomerang"))

local magramBladeGuide = firstNamed("Blade of the Magram Clan")
check("Blade of the Magram Clan indexes blade chain search terms",
    magramBladeGuide and hasKeyword(magramBladeGuide, "blade of the magram clan")
    and hasKeyword(magramBladeGuide, "magram blade")
    and hasKeyword(magramBladeGuide, "magram sword")
    and hasKeyword(magramBladeGuide, "valley of bones")
    and hasKeyword(magramBladeGuide, "proof of concept"))

local jlOptions = firstNamed("/jl options")
check("/jl options path says open filters", jlOptions and jlOptions.path:find("filters", 1, true) ~= nil)
slashCalls = {}
jlOptions.open()
check("/jl options runs the slash handler", slashCalls[1] == "options")

local route = firstNamed("Route")
check("Route is a pathing choice", route and route.control and route.control.kind == "choice")
check("Route path names the pathing addons", route and route.path:find("EasyFind", 1, true) ~= nil and route.path:find("ZugZugGo", 1, true) ~= nil and route.path:find("WaypointUI", 1, true) == nil)
check("Route reads builtin", route and route.control.get() == "builtin")
route.control.set("easyfind")
check("Route writes pathing", JustLevelDB.pathing == "easyfind")

local clearPin = firstNamed("Clear Blizzard waypoint after EasyFind")
check("clear Blizzard waypoint is hidden without EasyFind loaded", clearPin == nil)
do
    local previousLoaded = IsAddOnLoaded
    local previousCAddOns = C_AddOns
    IsAddOnLoaded = function(name)
        return name == "EasyFind" or name == "EasyFind_GPS"
    end
    C_AddOns = {
        IsAddOnLoaded = IsAddOnLoaded,
    }
    local withEasy = JustLevelEasyFind.SettingsRows()
    local found
    for i = 1, #withEasy do
        if withEasy[i].name == "Clear Blizzard waypoint after EasyFind" then
            found = withEasy[i]
            break
        end
    end
    check("clear Blizzard waypoint is indexed when EasyFind is loaded", found ~= nil and found.control and found.control.kind == "check")
    check("clear Blizzard waypoint reads off by default", found and found.control.get() == false)
    found.control.set(true)
    check("clear Blizzard waypoint writes the saved flag", JustLevelDB.clearEasyFindWaypoint == true)
    found.control.set(false)
    IsAddOnLoaded = previousLoaded
    C_AddOns = previousCAddOns
end

local tomtomPin = firstNamed("TomTom waypoint on the current step")
check("TomTom waypoint is hidden without TomTom loaded", tomtomPin == nil)
do
    local previousLoaded = IsAddOnLoaded
    local previousCAddOns = C_AddOns
    IsAddOnLoaded = function(name)
        return name == "TomTom"
    end
    C_AddOns = {
        IsAddOnLoaded = IsAddOnLoaded,
    }
    local withTomTom = JustLevelEasyFind.SettingsRows()
    local found
    for i = 1, #withTomTom do
        if withTomTom[i].name == "TomTom waypoint on the current step" then
            found = withTomTom[i]
            break
        end
    end
    check("TomTom waypoint is indexed when TomTom is loaded", found ~= nil and found.control and found.control.kind == "check")
    check("TomTom waypoint reads on by default", found and found.control.get() == true)
    found.control.set(false)
    check("TomTom waypoint writes the saved flag", JustLevelDB.tomtomWaypoint == false)
    found.control.set(true)
    IsAddOnLoaded = previousLoaded
    C_AddOns = previousCAddOns
end

local strategy = firstNamed("Route Strategy")
check("Route Strategy is a choice", strategy and strategy.control and strategy.control.kind == "choice")
check("Route Strategy path names the leveling options",
    strategy and strategy.path:find("Travel Time Saver", 1, true) ~= nil
    and strategy.path:find("Nearest objective", 1, true) ~= nil)
check("Route Strategy reads travel", strategy and strategy.control.get() == "travel")
strategy.control.set("nearest")
check("Route Strategy writes nearest", JustLevelDB.routeStrategy == "nearest")
strategy.control.set("xpTravel")
check("Route Strategy writes xpTravel", JustLevelDB.routeStrategy == "xpTravel")

-- Without EasyFind.API the register is a quiet no-op.
EasyFind = nil
JustLevelEasyFind.registered = nil
check("register without EasyFind is false", JustLevelEasyFind.Register() == false)

local registered
EasyFind = {
    API = {
        VERSION = 1,
        RegisterSettingsIndex = function(addon, rowsFn)
            registered = { addon = addon, rows = rowsFn }
            return true
        end,
        RefreshSettingsIndex = function() end,
    },
}
JustLevelEasyFind.registered = nil
check("register with EasyFind succeeds", JustLevelEasyFind.Register() == true)
check("register uses the JustLevel title", registered and registered.addon == "JustLevel")
check("register hands SettingsRows", registered and registered.rows == JustLevelEasyFind.SettingsRows)
check("a second register refreshes only", JustLevelEasyFind.Register() == true)
