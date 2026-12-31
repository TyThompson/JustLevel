-- Flight paths and the flight ring.

function checkFlights()
local function flightById(list, id)
    for i = 1, #(list or {}) do
        if list[i].flightNode == id then
            return list[i]
        end
    end
    return nil
end

local flightNodes = JustLevelFlights.Nodes()
local stormwindNode
for i = 1, #flightNodes do
    if flightNodes[i].id == 2 then
        stormwindNode = flightNodes[i]
    end
end
check("the flight catalog covers both continents", #flightNodes >= 60)
check("stormwind sits on the era map",
    stormwindNode and stormwindNode.map == 1453 and stormwindNode.x > 0.6 and stormwindNode.x < 0.7
    and stormwindNode.faction == "Alliance" and stormwindNode.who == "Dungar Longdrink")

local emptyFlights = { ids = {}, names = {} }
local allianceFlights = JustLevelFlights.Unknown("Alliance", "WARRIOR", emptyFlights)
local hordeFlights = JustLevelFlights.Unknown("Horde", "WARRIOR", emptyFlights)
local sentinel = flightById(allianceFlights, 4)
check("an unexplored alliance flight path is Sentinel Hill",
    sentinel and sentinel.kind == "flight" and sentinel.map == 1436
    and sentinel.detail == "Get the flight path" and sentinel.targets[1].name == "Thor"
    and sentinel.routeTitle == "Sentinel Hill flight path")
check("horde flight paths stay off an alliance route", flightById(allianceFlights, 25) == nil)
check("alliance flight paths stay off a horde route", flightById(hordeFlights, 4) == nil)
check("the crossroads is a horde flight path", flightById(hordeFlights, 25) ~= nil)
check("ratchet is open to both factions",
    flightById(allianceFlights, 80) ~= nil and flightById(hordeFlights, 80) ~= nil)
check("nighthaven waits for a druid",
    flightById(allianceFlights, 62) == nil
    and flightById(JustLevelFlights.Unknown("Alliance", "DRUID", emptyFlights), 62) ~= nil)
check("a known flight path is left off the route",
    flightById(JustLevelFlights.Unknown("Alliance", "WARRIOR", { ids = { [4] = true }, names = {} }), 4) == nil)
check("a flight path label is Flight", JustLevelFilter.KindLabel("flight") == "Flight")
check("getting a flight path is a short stop", JustLevelFilter.WorkSeconds("flight", 1) == 20)

local sentinelStop = JustLevelFilter.RouteStop(sentinel)
check("a flight path is a place with no quest",
    sentinelStop and sentinelStop.map == 1436 and sentinelStop.questID == nil
    and sentinelStop.title == "Get the flight path" and sentinelStop.tooltip == "Sentinel Hill"
    and sentinelStop.kind == "talk")

local learned, learnedChanged = JustLevelFlights.Remember(emptyFlights, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE" },
    { id = 2, name = "Stormwind, Elwynn", kind = "CURRENT" },
    { id = 6, name = "Ironforge, Dun Morogh", kind = "DISTANT" },
    { id = 12, name = "Darkshire, Duskwood", kind = "NONE" },
})
check("an open flight map caches the paths it shows as known",
    learnedChanged and learned.ids[4] and learned.ids[2] and not learned.ids[6] and not learned.ids[12]
    and learned.names["sentinel hill, westfall"] and learned.names["stormwind, elwynn"])
local again, againChanged = JustLevelFlights.Remember(learned, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE" },
})
check("the same flight map does not rewrite the cache", not againChanged and again.ids[4])
local forgotten, forgottenChanged = JustLevelFlights.Remember(learned, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "DISTANT" },
})
check("a distant node clears a path the cache had wrong",
    forgottenChanged and not forgotten.ids[4] and not forgotten.names["sentinel hill, westfall"] and forgotten.ids[2])
local byName, byNameChanged = JustLevelFlights.Remember(emptyFlights, {
    { name = "Sentinel Hill, Westfall", kind = "CURRENT" },
})
check("a flight path learned by name is known",
    byNameChanged and JustLevelFlights.Known(byName, 4, "Sentinel Hill, Westfall")
    and flightById(JustLevelFlights.Unknown("Alliance", "WARRIOR", byName), 4) == nil)
local withoutSentinel = JustLevelData.PruneKnownFlights({ sentinel }, byName)
check("saved guides prune a node learned by name using its catalog id", #withoutSentinel == 0)
local keptIds = JustLevelFlights.Remember({ ids = { ["4"] = true }, names = {} }, {})
check("a saved flight path id is still a number", keptIds.ids[4] and JustLevelFlights.Stamp(keptIds) ~= "")
check("no known flight paths leave a blank stamp", JustLevelFlights.Stamp(emptyFlights) == "")
check("a closed taxi map records nothing", JustLevelFlights.ObserveOpen() == false)

-- TAXIMAP_OPENED capture: NumTaxiNodes + TaxiNodeName / Position / GetType.
-- GetTaxiNodesForMap is not consulted outside an open taxi map.
JustLevelFlights.ForgetMapHydration()
UnitGUID = function()
    return "Player-Hydrate-1"
end
JustLevelDB = { flightPaths = {} }
local previousNumTaxi = NumTaxiNodes
local previousTaxiName = TaxiNodeName
local previousTaxiPos = TaxiNodePosition
local previousTaxiType = TaxiNodeGetType
local previousGetTaxiMap = GetTaxiMapID
local previousMapTaxi = C_TaxiMap
NumTaxiNodes = function()
    return 3
end
TaxiNodeName = function(slot)
    if slot == 1 then
        return "The Sepulcher, Silverpine Forest"
    end
    if slot == 2 then
        return "Undercity, Tirisfal"
    end
    if slot == 3 then
        return "Unused"
    end
end
TaxiNodePosition = function(slot)
    if slot == 1 then
        return 0.4556, 0.4242
    end
    if slot == 2 then
        return 0.6309, 0.4832
    end
    return 0, 0
end
TaxiNodeGetType = function(slot)
    if slot == 1 then
        return "CURRENT"
    end
    if slot == 2 then
        return "DISTANT"
    end
    return "NONE"
end
GetTaxiMapID = function()
    return 1421
end
C_TaxiMap = {
    GetAllTaxiNodes = function()
        return {
            { nodeID = 10, slotIndex = 1, name = "The Sepulcher, Silverpine Forest" },
            { nodeID = 11, slotIndex = 2, name = "Undercity, Tirisfal" },
        }
    end,
}
local captured = JustLevelFlights.ObserveOpen()
local afterOpen = JustLevelFlights.Saved()
check("an open taxi map caches CURRENT / REACHABLE roosts into SavedVariables",
    captured and afterOpen.ids[10] and not afterOpen.ids[11]
    and JustLevelFlights.Known(afterOpen, 10, "The Sepulcher, Silverpine Forest"))
check("NONE and DISTANT slots stay off the known cache",
    flightById(JustLevelFlights.Unknown("Horde", "WARRIOR", afterOpen), 10) == nil
    and flightById(JustLevelFlights.Unknown("Horde", "WARRIOR", afterOpen), 11) ~= nil
    and JustLevelFlights.PinUndiscovered(11))
local againOpen = JustLevelFlights.ObserveOpen()
check("the same open taxi map does not rewrite the cache", not againOpen)
NumTaxiNodes = function()
    return 0
end
check("HydrateKnown is a no-op without an open taxi map", JustLevelFlights.HydrateKnown() == false)
C_TaxiMap = {
    GetTaxiNodesForMap = function()
        error("GetTaxiNodesForMap must not run outside TAXIMAP_OPENED")
    end,
}
check("HydrateKnown never probes GetTaxiNodesForMap when the taxi map is closed",
    JustLevelFlights.HydrateKnown() == false)
NumTaxiNodes = previousNumTaxi
TaxiNodeName = previousTaxiName
TaxiNodePosition = previousTaxiPos
TaxiNodeGetType = previousTaxiType
GetTaxiMapID = previousGetTaxiMap
C_TaxiMap = previousMapTaxi
JustLevelDB = nil
UnitGUID = nil
JustLevelFlights.ForgetMapHydration()

local mainHydrateFile = io.open("JustLevel.lua", "r")
local mainHydrateText = mainHydrateFile:read("*a")
mainHydrateFile:close()
local flightsHydrateFile = io.open("JustLevelFlights.lua", "r")
local flightsHydrateText = flightsHydrateFile:read("*a")
flightsHydrateFile:close()
check("login arms the taxi-open character cache before the first warm load and Build",
    mainHydrateText:find("function hydrateKnownFlights", 1, true) ~= nil
    and mainHydrateText:find("JustLevelFlights.HydrateKnown", 1, true) ~= nil
    and mainHydrateText:find("ForgetMapHydration", 1, true) ~= nil
    and mainHydrateText:find("hydrateKnownFlights()", 1, true) ~= nil)
check("known flight paths are captured from NumTaxiNodes on TAXIMAP_OPENED",
    flightsHydrateText:find("NumTaxiNodes", 1, true) ~= nil
    and flightsHydrateText:find("TaxiNodePosition", 1, true) ~= nil
    and flightsHydrateText:find("TaxiNodeGetType", 1, true) ~= nil
    and flightsHydrateText:find('kind ~= "NONE"', 1, true) ~= nil
    and mainHydrateText:find("TAXIMAP_OPENED", 1, true) ~= nil
    and mainHydrateText:find("ObserveOpen", 1, true) ~= nil)

local function flightAlong(from, to)
    if not from or not to or from.map ~= to.map then
        return 5000
    end
    local dx = (from.x or 0) - (to.x or 0)
    local dy = (from.y or 0) - (to.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return (dx + dy) * 200
end
local westfall = { map = 1436, x = 0.50, y = 0.50, wx = -10628, wy = 1036, continent = 0 }
local westfallPath = {
    { key = "quest", map = 1436, x = 0.40, y = 0.50 },
    { key = "next", map = 1436, x = 0.80, y = 0.50 },
}
local nearbyFlights = JustLevelFlights.CloseEnough(allianceFlights, westfall, westfallPath)
local withFlight = JustLevelFilter.SpliceDetours(
    westfallPath, nearbyFlights, westfall, flightAlong, JustLevelFlights.DETOUR_SECONDS
)
check("a nearby unexplored flight path joins the route", flightById(withFlight, 4) ~= nil and withFlight[1].key == "quest")
check("a flight path on the other side of the run stays off", flightById(withFlight, 2) == nil)
check("a flight path step uses the map pin, not catalog yards",
    sentinel.wx == nil and sentinel.wy == nil
    and type(sentinel.x) == "number" and type(sentinel.y) == "number")
local knownNearby = JustLevelFlights.CloseEnough(
    JustLevelFlights.Unknown("Alliance", "WARRIOR", { ids = { [4] = true }, names = {} }),
    westfall, westfallPath
)
local withoutFlight = JustLevelFilter.SpliceDetours(
    westfallPath, knownNearby, westfall, flightAlong, JustLevelFlights.DETOUR_SECONDS
)
check("a cached flight path is not gathered again", flightById(withoutFlight, 4) == nil and #withoutFlight == 2)

-- Sensible unlock gates: Farholde (Riverglades ~41–45) sits inside NEAR_YARDS
-- of Lakeshire, but a level-31 Redridge route must not detour there.
-- Route steps omit catalog wx; pin them here so yardsBetween can measure.
local function withCatalogYards(step)
    if not step or not step.flightNode then
        return step
    end
    for i = 1, #flightNodes do
        local node = flightNodes[i]
        if node.id == step.flightNode then
            step.wx, step.wy = node.wx, node.wy
            return step
        end
    end
    return step
end
local farholde = withCatalogYards(flightById(allianceFlights, 3276))
local lakeshire = withCatalogYards(flightById(allianceFlights, 5))
local redridge = {
    map = 1433, x = 0.30, y = 0.59, wx = -9429.1, wy = -2231.4, continent = 0,
}
local redridgePath = {
    { key = "quest", map = 1433, x = 0.28, y = 0.58, wx = -9450, wy = -2200, continent = 0 },
}
check("Riverglades has a zone floor above early Redridge",
    farholde and farholde.map == 2548
    and JustLevelFlights.ZONE_MIN_LEVEL[2548] == 40
    and not JustLevelFlights.ZoneReady(2548, 31, 2)
    and JustLevelFlights.ZoneReady(2548, 39, 2)
    and JustLevelFlights.ZoneReady(2548, 40, 0))
check("Farholde is near Lakeshire but not on a Redridge path",
    farholde and lakeshire and farholde.wx and lakeshire.wx
    and (function()
        local dx = lakeshire.wx - farholde.wx
        local dy = lakeshire.wy - farholde.wy
        local yards = math.sqrt(dx * dx + dy * dy)
        return yards <= JustLevelFlights.NEAR_YARDS
            and yards > JustLevelFlights.ALONG_YARDS
    end)())
local earlyRedridge = JustLevelFlights.CloseEnough(
    { farholde, lakeshire }, redridge, redridgePath, 31, 2
)
check("level 31 in Redridge does not unlock Farholde Keep",
    flightById(earlyRedridge, 3276) == nil
    and flightById(earlyRedridge, 5) ~= nil)
local readyRedridge = JustLevelFlights.CloseEnough(
    { farholde }, redridge, redridgePath, 40, 2
)
check("a level-ready character near Riverglades may unlock Farholde",
    flightById(readyRedridge, 3276) ~= nil)
local inRiverglades = {
    map = 2548, x = 0.60, y = 0.80, continent = 0,
}
local alreadyThere = JustLevelFlights.CloseEnough(
    { farholde }, inRiverglades, {}, 31, 2
)
check("same-zone Farholde still unlocks when you are already in Riverglades",
    flightById(alreadyThere, 3276) ~= nil)
local alongPath = {
    { key = "quest", map = 2548, x = 0.61, y = 0.81, wx = -9100, wy = -4820, continent = 0 },
}
local onTheWay = JustLevelFlights.CloseEnough(
    { farholde }, redridge, alongPath, 31, 2
)
check("Farholde unlocks when the route already goes past it",
    flightById(onTheWay, 3276) ~= nil)
check("AlongRoute treats a nearby path stop as on the way",
    JustLevelFlights.AlongRoute(farholde, {
        { map = 1433, wx = farholde.wx, wy = farholde.wy, continent = 0 },
    })
    and not JustLevelFlights.AlongRoute(farholde, redridgePath))
check("Hyjal has a high zone floor",
    JustLevelFlights.ZONE_MIN_LEVEL[2482] == 54
    and not JustLevelFlights.ZoneReady(2482, 50, 2)
    and JustLevelFlights.ZoneReady(2482, 54, 0))
check("Era maps without a zone floor stay ready",
    JustLevelFlights.ZoneReady(1436, 1, 0))

-- Standing on Karos with Forever client world yards that disagree with the
-- catalog Era pin used to price an 800s+ hop, so DETOUR_SECONDS dropped it.
local sepulcher = flightById(hordeFlights, 10)
local atSepulcher = {
    map = 1421, x = 0.4556, y = 0.4242, wx = 10000, wy = 10000, continent = 0,
}
check("map seconds see the Sepulcher master underfoot",
    JustLevelFlights.MapSeconds(atSepulcher, sepulcher) ~= nil
    and JustLevelFlights.MapSeconds(atSepulcher, sepulcher) <= JustLevelFlights.AT_FEET_SECONDS)
local feet = JustLevelFlights.AtFeet(atSepulcher, { sepulcher })
check("an unlearned Sepulcher path is at your feet", flightById(feet, 10) ~= nil)
local function mismatchedWorld(from, to)
    if from.wx and to.wx then
        local dx, dy = from.wx - to.wx, from.wy - to.wy
        return math.sqrt(dx * dx + dy * dy) / 7
    end
    -- Map-only flight steps price from map fractions in the real Travel path;
    -- this stand-in still has to refuse a long detour when only Era wx exists.
    if from.map and to.map and from.map == to.map and from.x and to.x then
        local dx = (from.x or 0) - (to.x or 0)
        local dy = (from.y or 0) - (to.y or 0)
        return math.sqrt(dx * dx + dy * dy) * 600
    end
    return 2400
end
local dropped = JustLevelFilter.SpliceDetours({}, { sepulcher }, atSepulcher, function(from, to)
    -- Old bug: trust catalog wx on the flight step against the client spot.
    local step = to.flightNode and { wx = 478.9, wy = 1536.6, map = to.map, x = to.x, y = to.y } or to
    return mismatchedWorld(from, step)
end, JustLevelFlights.DETOUR_SECONDS)
check("mismatched catalog yards alone still drop an empty-path Sepulcher detour",
    flightById(dropped, 10) == nil)
local grabbed = JustLevelFilter.SpliceDetours(
    {}, feet, atSepulcher, mismatchedWorld, math.huge
)
check("at-feet Sepulcher joins even when the scored path is empty",
    flightById(grabbed, 10) ~= nil)
local dataFile = io.open("JustLevelData.lua", "r")
local dataText = dataFile:read("*a")
dataFile:close()
check("leveling splices at-feet flight paths before the detour cap",
    dataText:find("JustLevelFlights.AtFeet", 1, true) ~= nil
    and dataText:find("math.huge", 1, true) ~= nil
    and JustLevelFlights.AT_FEET_SECONDS == 45)

-- Shadowprey: Thalon is the Horde master. Bloodbelly Fish for Catch of the
-- Day sit about 40 yards away, inside the 150-yard camp, so PreferKillArea
-- pulled that collect in front of a flight row that already read 0 yd.
local shadowprey = flightById(hordeFlights, 38)
local atThalon = { map = 1443, x = 0.2156, y = 0.7404, continent = 1 }
local atBloodbelly = { map = 1443, x = 0.224, y = 0.731, continent = 1 }
check("Shadowprey Village is Thalon's Horde flight path",
    shadowprey and shadowprey.kind == "flight" and shadowprey.map == 1443
    and shadowprey.targets and shadowprey.targets[1].name == "Thalon")
check("standing on Thalon is at the Shadowprey master",
    JustLevelFlights.MapSeconds(atThalon, shadowprey) ~= nil
    and JustLevelFlights.MapSeconds(atThalon, shadowprey) <= 1
    and JustLevelFlights.AT_MASTER_YARDS == 20)
check("Bloodbelly Fish stay outside the master stand radius",
    JustLevelFlights.MapSeconds(atBloodbelly, shadowprey) ~= nil
    and (JustLevelFlights.MapSeconds(atBloodbelly, shadowprey)
        * (JustLevelTravel.RUN_YARDS_PER_SECOND or 7)) > JustLevelFlights.AT_MASTER_YARDS)
local catchOfTheDay = {
    key = "quest:5386", questId = 5386, kind = "item", title = "Catch of the Day",
    map = 1443, x = 0.224, y = 0.731,
}
local scoredAtThalon = JustLevelFilter.SpliceDetours(
    { catchOfTheDay }, { shadowprey }, atThalon, function(from, to)
        if from.map == to.map and from.x and to.x then
            local dx = from.x - to.x
            local dy = (from.y or 0) - (to.y or 0)
            return math.sqrt(dx * dx + dy * dy) * 600
        end
        return 2400
    end, math.huge
)
check("scoring at Thalon puts the Shadowprey flight path first",
    scoredAtThalon[1] == shadowprey and scoredAtThalon[2] == catchOfTheDay)
JustLevelFilter.PreferKillArea(scoredAtThalon, function(step)
    return step == catchOfTheDay
end)
check("a collect camp 40 yards away still leads after the camp pull",
    scoredAtThalon[1] == catchOfTheDay and scoredAtThalon[2] == shadowprey)
JustLevelFilter.PreferAtFeetFlight(scoredAtThalon, function(step)
    return step == shadowprey
end)
check("standing at Thalon recommends the unlearned Shadowprey flight path",
    scoredAtThalon[1] == shadowprey and scoredAtThalon[2] == catchOfTheDay)
local rideOnly = {
    catchOfTheDay,
    { key = "ride:1", kind = "flight", ride = true, title = "Fly to Crossroads" },
}
JustLevelFilter.PreferAtFeetFlight(rideOnly, function(step)
    return step.ride and true or false
end)
check("a taxi ride is not treated as an unlearned flight unlock",
    rideOnly[1] == catchOfTheDay and rideOnly[2].ride)
local awayFromMaster = { catchOfTheDay, shadowprey }
JustLevelFilter.PreferAtFeetFlight(awayFromMaster, function()
    return false
end)
check("leaving the master does not keep the flight path in front",
    awayFromMaster[1] == catchOfTheDay and awayFromMaster[2] == shadowprey)
local starterFirst = {
    { key = "use", kind = "pickup", activateItem = true, title = "Use item" },
    shadowprey,
}
JustLevelFilter.PreferAtFeetFlight(starterFirst, function(step)
    return step == shadowprey
end)
check("a bag starter stays in front of an at-feet flight path",
    starterFirst[1].activateItem and starterFirst[2] == shadowprey)
local mainFrontFile = io.open("JustLevel.lua", "r")
local mainFrontText = mainFrontFile:read("*a")
mainFrontFile:close()
check("the leveling pane puts an at-feet flight path back in front",
    mainFrontText:find("JustLevelFilter.PreferAtFeetFlight", 1, true) ~= nil
    and mainFrontText:find("JustLevelFlights.AT_MASTER_YARDS", 1, true) ~= nil)

local sepulcherPane = {
    { key = "quest", questId = 7, kind = "kill", title = "Other" },
    sepulcher,
    { key = "flight:2", kind = "flight", flightNode = 2, title = "Stormwind" },
}
local knownSepulcher = { ids = { [10] = true }, names = {} }
local prunedFlights, didPruneFlights, droppedFlightIds =
    JustLevelData.PruneKnownFlights(sepulcherPane, knownSepulcher)
check("a learned flight path leaves the pane without a full Build",
    didPruneFlights and flightById(prunedFlights, 10) == nil
    and flightById(prunedFlights, 2) ~= nil
    and prunedFlights[1].questId == 7
    and droppedFlightIds and droppedFlightIds[1] == 10)
local sameFlights, noFlightPrune = JustLevelData.PruneKnownFlights(sepulcherPane, emptyFlights)
check("an unlearned flight path stays on the pane",
    not noFlightPrune and sameFlights == sepulcherPane)
local droppedByFilter, didDropFlight = JustLevelFilter.DropFlightSteps(sepulcherPane, 10)
check("DropFlightSteps removes the matching roost",
    didDropFlight and flightById(droppedByFilter, 10) == nil and #droppedByFilter == 2)
local mainFlightFile = io.open("JustLevel.lua", "r")
local mainFlightText = mainFlightFile:read("*a")
mainFlightFile:close()
check("learning a flight path prunes the live pane on TAXIMAP_OPENED",
    mainFlightText:find("function patchFlightPane", 1, true) ~= nil
    and mainFlightText:find("JustLevelData.PruneKnownFlights", 1, true) ~= nil
    and mainFlightText:find("pruneFlightGuideViews", 1, true) ~= nil
    and mainFlightText:find("patchFlightPane()", 1, true) ~= nil
    and dataText:find("function JustLevelData.PruneKnownFlights", 1, true) ~= nil)

check("a current pin is the flight master you are at", JustLevelFlights.NodeKind(nil, 0) == "CURRENT")
check("a reachable pin can be taken", JustLevelFlights.NodeKind(nil, 1) == "REACHABLE")
check("an unreachable pin is still unknown", JustLevelFlights.NodeKind(nil, 2) == "DISTANT")
check("a named taxi type wins over the pin state", JustLevelFlights.NodeKind("REACHABLE", 2) == "REACHABLE")
check("standing at a flight master is not a flight", not JustLevelFlights.OnTaxi())
UnitOnTaxi = function()
    return true
end
check("a taxi ride is a flight", JustLevelFlights.OnTaxi())
UnitOnTaxi = function()
    error("taxi query failed")
end
check("a failed taxi query is not a flight", not JustLevelFlights.OnTaxi())
UnitOnTaxi = nil

local stormwindOpen = {
    { id = 2, name = "Stormwind, Elwynn", kind = "CURRENT", slot = 1 },
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 2 },
    { id = 5, name = "Lakeshire, Redridge", kind = "REACHABLE", slot = 3 },
    { id = 6, name = "Ironforge, Dun Morogh", kind = "DISTANT", slot = 4 },
}
local westfallStep = {
    map = 1436, continent = 0, wx = -10628.9, wy = 1036.7, title = "Defias",
}
local toSentinel = JustLevelFlights.Suggest(stormwindOpen, { westfallStep })
check("the flight map suggests Sentinel Hill for a Westfall step",
    toSentinel and toSentinel.id == 4 and toSentinel.slot == 2 and toSentinel.title == "Defias")
local lakeshireStep = {
    map = 1433, continent = 0, wx = -9429.1, wy = -2231.4, title = "Redridge",
}
local toLakeshire = JustLevelFlights.Suggest(stormwindOpen, { lakeshireStep })
check("the closer flight is the one the map suggests",
    toLakeshire and toLakeshire.id == 5 and toLakeshire.slot == 3)
local inStormwind = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1453, continent = 0, wx = -8840.6, wy = 489.7, title = "Stormwind" },
})
check("a step at this flight master is not a flight", inStormwind == nil)
local shortHop = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1436, continent = 0, wx = -10003.0, wy = 845.25, title = "Between" },
})
check("a hop that saves little walking stays off the map", shortHop == nil)
local unknownIronforge = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1455, continent = 0, wx = -4821.8, wy = -1155.4, title = "Ironforge" },
})
check("an unknown flight path is not offered", unknownIronforge == nil)
local afterThisStop = JustLevelFlights.Suggest(stormwindOpen, {
    { kind = "flight", flightNode = 2, map = 1453, title = "Stormwind flight path" },
    westfallStep,
})
check("learning the path you are at defers to the next step",
    afterThisStop and afterThisStop.id == 4)
local skipped = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1436, continent = 0, wx = -10628.9, wy = 1036.7, title = "Skipped", skipped = true },
    lakeshireStep,
})
check("a skipped step does not pick the flight", skipped and skipped.id == 5)
local crossroads = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1413, continent = 1, wx = -441.8, wy = -2596.1, title = "Crossroads" },
})
check("the other continent is not a flight from here", crossroads == nil)
local byName = JustLevelFlights.Suggest({
    { name = "Stormwind, Elwynn", kind = "CURRENT", slot = 1 },
    { name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 7 },
}, { westfallStep })
check("a flight pin matched by name keeps its slot",
    byName and byName.id == 4 and byName.slot == 7)
local noHere = JustLevelFlights.Suggest({
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 2 },
}, { westfallStep })
check("a map with no current pin does not guess a flight", noHere == nil)
-- A dungeon guide prepends Fly to … when the door is a long trip. That ride
-- is pinned at the roost you leave from. The taxi circle has to aim at the
-- landing, the same way an outdoor quest pin already does.
local deadminesDoor = {
    map = 1436, continent = 0, wx = -11050, wy = 1680, title = "The Deadmines", kind = "enter",
}
local doorPick = JustLevelFlights.Suggest(stormwindOpen, {
    deadminesDoor,
    { insideDungeon = true, kind = "kill", title = "Edwin VanCleef" },
})
check("a dungeon door still suggests the nearer flight",
    doorPick and doorPick.id == 4 and doorPick.slot == 2 and doorPick.title == "The Deadmines")
local flyRide = {
    ride = true,
    kind = "flight",
    title = "Fly to Sentinel Hill",
    detail = "Fly from Stormwind to Sentinel Hill",
    map = 1453,
    x = 0.6630,
    y = 0.6267,
    continent = 0,
    arriveMap = 1436,
    arriveX = 0.5657,
    arriveY = 0.5267,
}
do
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousTravel = JustLevelTravel and JustLevelTravel.Reset
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    C_Map = {
        GetWorldPosFromMapPos = function(map)
            if map == 1436 then
                return 0, { x = -10628.9, y = 1036.7 }
            end
            if map == 1453 then
                return 0, { x = -8840.6, y = 489.7 }
            end
            return nil
        end,
    }
    if previousTravel then
        JustLevelTravel.Reset()
    end
    local dungeonRidePick = JustLevelFlights.Suggest(stormwindOpen, { flyRide, deadminesDoor })
    check("a dungeon guide still marks the landing when the route includes a flight",
        dungeonRidePick and dungeonRidePick.id == 4 and dungeonRidePick.slot == 2
        and dungeonRidePick.title == "Fly to Sentinel Hill")
    local outdoorRidePick = JustLevelFlights.Suggest(stormwindOpen, { flyRide, westfallStep })
    check("an outdoor guide still marks the landing when the route includes a flight",
        outdoorRidePick and outdoorRidePick.id == 4 and outdoorRidePick.slot == 2)
    local rideHop = JustLevelFlights.Hop(
        { map = 1453, continent = 0, wx = -8840.6, wy = 489.7 },
        { flyRide, deadminesDoor },
        { ids = { [2] = true, [4] = true, [5] = true }, names = {} },
        "Alliance",
        "WARRIOR"
    )
    check("a dungeon flight ride still offers Ready fly to the landing",
        rideHop and rideHop.title == "Fly to Sentinel Hill" and rideHop.destId == 4)
    C_Map = previousMap
    CreateVector2D = previousVector
    if previousTravel then
        JustLevelTravel.Reset()
    end
end
local boatRide = {
    ride = true,
    kind = "boat",
    title = "Boat to Auberdine",
    map = 1453,
    x = 0.22,
    y = 0.56,
    continent = 0,
    wx = -8840.6,
    wy = 489.7,
    arriveMap = 1439,
    arriveX = 0.364,
    arriveY = 0.456,
}
local boatPick = JustLevelFlights.Suggest(stormwindOpen, { boatRide, lakeshireStep })
check("a boat ride still aims the taxi at the dock it leaves from", boatPick == nil)

GetTaxiMapID = function()
    return 1436
end
NumTaxiNodes = function()
    return 2
end
TaxiNodeName = function(slot)
    if slot == 1 then
        return "Stormwind, Elwynn"
    end
    return "Sentinel Hill, Westfall"
end
TaxiNodeGetType = function(slot)
    if slot == 1 then
        return "CURRENT"
    end
    return "REACHABLE"
end
TaxiNodePosition = function()
    return 0.5, 0.5
end
C_TaxiMap = {
    GetAllTaxiNodes = function()
        return {
            { nodeID = 2, slotIndex = 1, name = "Stormwind, Elwynn", state = 0 },
            { nodeID = 4, slotIndex = 2, name = "Sentinel Hill, Westfall", state = 1 },
        }
    end,
}
check("the suggested hop waits until its pin is drawn", JustLevelFlights.PaintSuggestion({ westfallStep }) == false)
JustLevelFlights.ClearSuggestion()
GetTaxiMapID = nil
NumTaxiNodes = nil
TaxiNodeName = nil
TaxiNodeGetType = nil
TaxiNodePosition = nil
C_TaxiMap = nil

check("a flight clock is minutes and seconds",
    JustLevelFlights.Clock(134) == "02:14" and JustLevelFlights.Clock(78) == "01:18"
    and JustLevelFlights.Clock(0) == "00:00" and JustLevelFlights.Clock(nil) == "00:00")
local knownRoosts = { ids = { [2] = true, [4] = true, [5] = true }, names = {} }
local atStormwind = { map = 1453, continent = 0, wx = -8840.6, wy = 489.7 }
local flyWestfall = JustLevelFlights.Hop(atStormwind, { westfallStep }, knownRoosts, "Alliance", "WARRIOR")
check("the quest log offers the flight to the next step",
    flyWestfall and flyWestfall.title == "Fly to Sentinel Hill" and flyWestfall.origin == "Stormwind"
    and flyWestfall.destId == 4 and flyWestfall.clock == JustLevelFlights.Clock(flyWestfall.seconds))
local flyLakeshire = JustLevelFlights.Hop(atStormwind, { lakeshireStep }, knownRoosts, "Alliance", "WARRIOR")
check("the quest log offers the closer roost",
    flyLakeshire and flyLakeshire.title == "Fly to Lakeshire" and flyLakeshire.destId == 5)
check("a step at this roost has no flight card",
    JustLevelFlights.Hop(atStormwind, {
        { map = 1453, continent = 0, wx = -8840.6, wy = 489.7, title = "Stormwind" },
    }, knownRoosts, "Alliance", "WARRIOR") == nil)
check("a roost across the zone is not the flight card",
    JustLevelFlights.Hop({ map = 1453, continent = 0, wx = -7840.6, wy = 489.7 }, { westfallStep }, knownRoosts, "Alliance", "WARRIOR") == nil)
check("an unlearned network has no flight card",
    JustLevelFlights.Hop(atStormwind, { westfallStep }, emptyFlights, "Alliance", "WARRIOR") == nil)
check("a Ready fly needs the destination roost learned",
    JustLevelFlights.Hop(atStormwind, { westfallStep }, { ids = { [2] = true }, names = {} }, "Alliance", "WARRIOR") == nil)
check("Stormwind to Sentinel Hill takes 1:18",
    flyWestfall and flyWestfall.seconds == 78 and flyWestfall.clock == "01:18")

-- Class / profession guide steps only stamp map/x/y. Suggest and Hop used to
-- mix catalog Era roost wx with Forever client pins from GetWorldPosFromMapPos,
-- so long hops never cleared SAVINGS_YARDS. Walk both pins through Travel.
do
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousTravel = JustLevelTravel and JustLevelTravel.Reset
    local foreverShift = 5000
    local roostWorld = {
        [1453] = { wx = -8840.6, wy = 489.7 },
        [1436] = { wx = -10628.9, wy = 1036.7 },
        [1433] = { wx = -9429.1, wy = -2231.4 },
        [1446] = { wx = -7224.0, wy = -3734.6 },
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    C_Map = {
        GetWorldPosFromMapPos = function(map)
            local roost = roostWorld[map]
            if not roost then
                return 0, { x = 0, y = 0 }
            end
            return 0, { x = roost.wx + foreverShift, y = roost.wy + foreverShift }
        end,
    }
    if previousTravel then
        JustLevelTravel.Reset()
    end
    local classStep = {
        map = 1436, x = 0.685, y = 0.701, title = "Agent Kearnen", kind = "turnin",
    }
    local classSuggest = JustLevelFlights.Suggest(stormwindOpen, { classStep })
    check("a class chain map pin still suggests the flight for a long hop",
        classSuggest and classSuggest.id == 4 and classSuggest.title == "Agent Kearnen")
    local atForeverStormwind = {
        map = 1453, continent = 0, x = 0.663, y = 0.627,
        wx = -8840.6 + foreverShift, wy = 489.7 + foreverShift,
    }
    local classHop = JustLevelFlights.Hop(atForeverStormwind, { classStep }, knownRoosts, "Alliance", "ROGUE")
    check("a class chain Ready fly covers a large distance",
        classHop and classHop.title == "Fly to Sentinel Hill" and classHop.destId == 4)
    -- Same continent as Stormwind: Booty Bay artisan smith (not Kalimdor Tanaris).
    local professionStep = {
        map = 1434, x = 0.289, y = 0.754, title = "Blacksmithing 225 - 300", kind = "train",
        profession = "Blacksmithing", npcName = "Brikk Keencraft",
    }
    local knownBooty = { ids = { [2] = true, [4] = true, [5] = true, [19] = true }, names = {} }
    roostWorld[1434] = { wx = -14473.0, wy = 464.1 }
    if previousTravel then
        JustLevelTravel.Reset()
    end
    local professionHop = JustLevelFlights.Hop(
        atForeverStormwind, { professionStep }, knownBooty, "Alliance", "WARRIOR"
    )
    check("a profession guide Ready fly covers a large distance",
        professionHop and professionHop.title == "Fly to Booty Bay" and professionHop.destId == 19)
    local classChain = JustLevelGuides.ClassChain("class-2609-all", {
        class = "ROGUE", faction = "Alliance", race = "Human",
    }, {}, { [2360] = true }, {})
    local westfallClass
    for i = 1, #classChain do
        local step = classChain[i]
        if step and step.map == 1436 and step.kind == "turnin" then
            westfallClass = step
            break
        end
    end
    check("the Touch of Zanzil chain still has a Westfall turn-in pin",
        westfallClass and type(westfallClass.x) == "number" and westfallClass.wx == nil)
    local chainHop = JustLevelFlights.Hop(
        atForeverStormwind, { westfallClass }, knownRoosts, "Alliance", "ROGUE"
    )
    check("a real class chain step gets a Ready fly for the long hop",
        chainHop and chainHop.destId == 4 and chainHop.title == "Fly to Sentinel Hill")
    C_Map = previousMap
    CreateVector2D = previousVector
    if previousTravel then
        JustLevelTravel.Reset()
    end
end

-- Stale known bits must not become Ready fly-tos: an open taxi map that
-- lists a roost as DISTANT refuses it even when the character cache is wrong.
JustLevelFlights.ForgetMapHydration()
local staleNum = NumTaxiNodes
local staleName = TaxiNodeName
local stalePos = TaxiNodePosition
local staleType = TaxiNodeGetType
local staleMapId = GetTaxiMapID
local staleTaxi = C_TaxiMap
NumTaxiNodes = function()
    return 3
end
TaxiNodeName = function(slot)
    if slot == 1 then
        return "Stormwind, Elwynn"
    end
    if slot == 2 then
        return "Sentinel Hill, Westfall"
    end
    return "Lakeshire, Redridge"
end
TaxiNodePosition = function(slot)
    if slot == 1 then
        return 0.6630, 0.6267
    end
    if slot == 2 then
        return 0.5657, 0.5267
    end
    return 0.3043, 0.5899
end
TaxiNodeGetType = function(slot)
    if slot == 1 then
        return "CURRENT"
    end
    if slot == 2 then
        return "DISTANT"
    end
    return "REACHABLE"
end
GetTaxiMapID = function()
    return 1453
end
C_TaxiMap = {
    GetAllTaxiNodes = function()
        return {
            { nodeID = 2, slotIndex = 1, name = "Stormwind, Elwynn", state = 0 },
            { nodeID = 4, slotIndex = 2, name = "Sentinel Hill, Westfall", state = 2 },
            { nodeID = 5, slotIndex = 3, name = "Lakeshire, Redridge", state = 1 },
        }
    end,
}
JustLevelFlights.ObserveOpen()
check("a DISTANT open-taxi pin is not a Ready fly destination",
    JustLevelFlights.PinUndiscovered(4)
    and not JustLevelFlights.CanFlyTo({ ids = { [2] = true, [4] = true }, names = {} }, 4, "Sentinel Hill, Westfall")
    and JustLevelFlights.Hop(atStormwind, { westfallStep }, { ids = { [2] = true, [4] = true }, names = {} }, "Alliance", "WARRIOR") == nil)
local openSkipsDistant = JustLevelFlights.Hop(
    atStormwind, { lakeshireStep }, { ids = { [2] = true, [4] = true, [5] = true }, names = {} }, "Alliance", "WARRIOR"
)
check("an open taxi map does not Ready-fly a DISTANT roost",
    openSkipsDistant and openSkipsDistant.destId == 5 and openSkipsDistant.title == "Fly to Lakeshire")
NumTaxiNodes = staleNum
TaxiNodeName = staleName
TaxiNodePosition = stalePos
TaxiNodeGetType = staleType
GetTaxiMapID = staleMapId
C_TaxiMap = staleTaxi
JustLevelFlights.ForgetMapHydration()

JustLevelFlights.Note(flyWestfall)
local noted = JustLevelFlights.Noted()
check("noted hop keeps the flight card for a debug dump",
    noted and noted.title == "Fly to Sentinel Hill" and noted.origin == "Stormwind"
    and noted.destId == 4 and noted.departId == 2 and noted.clock == "01:18")
local boardFromHop = JustLevelFlights.BoardPlace(flyWestfall)
check("a Ready fly board pin is the depart roost, not the land spot",
    boardFromHop and boardFromHop.source == "flight" and boardFromHop.flightNode == 2
    and boardFromHop.map == stormwindNode.map
    and boardFromHop.x == stormwindNode.x and boardFromHop.y == stormwindNode.y
    and boardFromHop.title == "Fly to Sentinel Hill"
    and boardFromHop.quietArrival == true
    and boardFromHop.npcName == "Dungar Longdrink")
check("a board pin without hop.title still names the land roost", (function()
    local bare = {
        destId = 4, dest = "Sentinel Hill", origin = "Stormwind",
        departId = 2, departWx = flyWestfall.departWx, departWy = flyWestfall.departWy,
        continent = flyWestfall.continent,
    }
    local pin = JustLevelFlights.BoardPlace(bare)
    return pin and pin.title == "Fly to Sentinel Hill" and pin.quietArrival == true
end)())
check("a noted hop alone does not aim until the Ready card is painted",
    JustLevelFlights.BoardPlace() == nil)
UnitOnTaxi = function()
    return true
end
check("a taxi ride does not keep the board pin", JustLevelFlights.BoardPlace(flyWestfall) == nil)
UnitOnTaxi = nil
check("leaving the taxi restores an explicit board pin", JustLevelFlights.BoardPlace(flyWestfall) ~= nil)
JustLevelFlights.Note(nil)
check("clearing the hop clears the board pin", JustLevelFlights.BoardPlace() == nil)

do
    local previousCreate = CreateFrame
    local previousLevel = JustLevel
    local previousTimer = C_Timer
    local function noop() end
    local function child()
        return setmetatable({}, { __index = function() return noop end })
    end
    CreateFrame = function()
        return setmetatable({}, {
            __index = function(_, key)
                if key == "CreateTexture" or key == "CreateFontString"
                    or key == "CreateStatusBar" then
                    return function()
                        return child()
                    end
                end
                return noop
            end,
        })
    end
    C_Timer = nil
    JustLevel = { Retarget = function() end, retargeting = false }
    local landStep = {
        map = 1436, x = 0.56, y = 0.52, continent = 0,
        wx = -10628.9, wy = 1036.7, title = "Defias",
    }
    local painted = JustLevelFlights.ShowHop(
        child(), { landStep }, atStormwind, "Alliance", "WARRIOR", knownRoosts
    )
    local board = JustLevelFlights.BoardPlace()
    local aimed = JustLevelArrow.AimPlace({ landStep }, "builtin")
    check("painting the Ready card notes the board roost",
        painted and board and board.flightNode == 2 and board.map == stormwindNode.map)
    check("the arrow aims at the Ready fly roost, not the destination",
        aimed and aimed.source == "flight" and aimed.map == stormwindNode.map
        and aimed.x == stormwindNode.x and aimed.y == stormwindNode.y
        and aimed.title == "Fly to Sentinel Hill")
    -- Far from the roost: no Ready card, so the arrow returns to the step.
    local cleared = JustLevelFlights.ShowHop(child(), { landStep }, {
        map = 1453, continent = 0, wx = -7840.6, wy = 489.7,
    }, "Alliance", "WARRIOR", knownRoosts)
    local afterGone = JustLevelArrow.AimPlace({ landStep }, "builtin")
    check("without a Ready fly the arrow aims at the step again",
        cleared == false and JustLevelFlights.BoardPlace() == nil
        and afterGone and afterGone.source == "step" and afterGone.map == landStep.map
        and afterGone.x == landStep.x and afterGone.y == landStep.y)
    CreateFrame = previousCreate
    JustLevel = previousLevel
    C_Timer = previousTimer
end

JustLevelFlights.Note(flyWestfall)
local taken = JustLevelFlights.Takeoff("Sentinel Hill, Westfall")
local remaining = JustLevelFlights.RideProgress((taken and taken.started or 0) + 10)
local left = taken and math.max(0, (taken.seconds or 0) - 10) or 0
check("time remaining counts down after takeoff",
    taken and taken.dest == "Sentinel Hill" and remaining
    and remaining.clock == JustLevelFlights.Clock(left)
    and remaining.progress > 0 and remaining.progress < 1)
local atHalf = JustLevelFlights.RideProgress((taken and taken.started or 0) + (taken and taken.seconds or 0) / 2)
check("half the flight time fills half the bar",
    atHalf and math.abs(atHalf.progress - 0.5) < 0.0001
    and math.abs(atHalf.remaining - (taken.seconds / 2)) < 0.0001
    and JustLevelFlights.RideBarWidth(208, atHalf.progress) == 100)
check("the ride bar is empty before it starts", JustLevelFlights.RideBarWidth(208, 0) == 0)
check("the ride bar fills from the left", JustLevelFlights.RideBarWidth(208, 0.25) == 50)
check("the ride bar reaches the right edge", JustLevelFlights.RideBarWidth(208, 1) == 200)
check("the ride bar stops at the right edge", JustLevelFlights.RideBarWidth(208, 2) == 200)
check("a narrow card hides the ride bar", JustLevelFlights.RideBarWidth(20, 1) == 0)
local halfway = JustLevelFlights.RideBarWidth(208, remaining.progress)
check("time remaining moves the ride bar toward the right",
    remaining and halfway > 0 and halfway < 200)
JustLevelFlights.ClearRide()

check("a flight path is the length of its bends",
    math.abs((JustLevelFlights.PathYards({
        { x = 0, y = 0, z = 0 },
        { x = 30, y = 0, z = 0 },
        { x = 30, y = 40, z = 0 },
    }) or 0) - 70) < 0.001)
local leg = JustLevelFlights.PathFraction({
    { x = 0, y = 0 },
    { x = 100, y = 0 },
    { x = 100, y = 100 },
}, 100, 50)
check("the second leg is three quarters of the path", leg and math.abs(leg - 0.75) < 0.001)
local straightHop = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 100, wy = 0, continent = 0 }
)
local previousTaxi = C_TaxiMap
local previousMap = C_Map
C_TaxiMap = {
    GetTaxiPaths = function()
        return { { pathID = 9, fromNodeID = 9002, toNodeID = 9004 } }
    end,
    GetTaxiPathWaypoints = function()
        return {
            { x = 0, y = 0, z = 0 },
            { x = 100, y = 0, z = 0 },
            { x = 100, y = 100, z = 0 },
        }
    end,
}
JustLevelFlights.ClearPaths()
local bentHop = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 100, wy = 0, continent = 0 }
)
check("a flight follows the bends instead of the straight line",
    straightHop and bentHop and bentHop > straightHop + 1
    and math.abs(bentHop - (200 / 32)) < 0.01)
JustLevelFlights.Note({
    destId = 9004,
    dest = "Sentinel Hill",
    origin = "Stormwind",
    seconds = straightHop,
    departId = 9002,
    departWx = 0,
    departWy = 0,
    continent = 0,
    reason = "Westfall",
})
C_Map = {
    GetBestMapForUnit = function()
        return 1436
    end,
    GetPlayerMapPosition = function()
        return { x = 0, y = 0 }
    end,
    GetWorldPosFromMapPos = function()
        return 0, { x = 50, y = 0 }
    end,
}
local slowRide = JustLevelFlights.Takeoff("Sentinel Hill, Westfall", { 9002, 9004 })
local slow = JustLevelFlights.RideProgress((slowRide and slowRide.started or 0) + (bentHop / 2))
check("the bar stays with the path when the estimate runs ahead",
    slowRide and math.abs(slowRide.seconds - bentHop) < 0.01
    and slow and math.abs(slow.progress - 0.25) < 0.02
    and slow.remaining > slow.elapsed)
JustLevelFlights.ClearRide()
JustLevelFlights.ClearPaths()
C_TaxiMap = previousTaxi
C_Map = previousMap

local ironforgeNode, menethilNode
for i = 1, #flightNodes do
    if flightNodes[i].id == 6 then
        ironforgeNode = flightNodes[i]
    elseif flightNodes[i].id == 7 then
        menethilNode = flightNodes[i]
    end
end
check("Ironforge to Menethil Harbor takes 2:08",
    ironforgeNode and menethilNode
    and JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128
    and JustLevelFlights.Clock(128) == "02:08")
check("Menethil Harbor back to Ironforge takes 1:29",
    ironforgeNode and menethilNode
    and JustLevelFlights.FlightSeconds(menethilNode, ironforgeNode) == 89
    and JustLevelFlights.Clock(89) == "01:29")
local heldTaxi = C_TaxiMap
local heldMap = C_Map
C_TaxiMap = {
    GetTaxiPaths = function()
        return { { pathID = 6, fromNodeID = 6, toNodeID = 7 } }
    end,
    GetTaxiPathWaypoints = function()
        return {
            { x = ironforgeNode.wx, y = ironforgeNode.wy, z = 0 },
            { x = menethilNode.wx, y = menethilNode.wy, z = 0 },
        }
    end,
}
C_Map = {
    GetBestMapForUnit = function()
        return 1437
    end,
    GetPlayerMapPosition = function()
        return { x = 0, y = 0 }
    end,
    GetWorldPosFromMapPos = function()
        return 0, { x = menethilNode.wx, y = menethilNode.wy }
    end,
}
JustLevelFlights.ClearPaths()
check("the mountain line is not the Ironforge flight",
    JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)
JustLevelFlights.Note({
    destId = 7,
    dest = "Menethil Harbor",
    origin = "Ironforge",
    seconds = 30,
    departId = 6,
    departWx = ironforgeNode.wx,
    departWy = ironforgeNode.wy,
    continent = 0,
})
local harborRide = JustLevelFlights.Takeoff("Menethil Harbor, Wetlands", { 6, 8, 7 })
local earlyHarbor = JustLevelFlights.RideProgress((harborRide and harborRide.started or 0) + 10)
check("the Ironforge flight still has time left at the harbor pin",
    harborRide and harborRide.seconds == 128
    and earlyHarbor and earlyHarbor.remaining > 100
    and earlyHarbor.progress < 0.2)
JustLevelFlights.ClearRide()
JustLevelFlights.ClearPaths()
C_TaxiMap = heldTaxi
C_Map = heldMap

local function flightNode(id)
    for i = 1, #flightNodes do
        if flightNodes[i].id == id then
            return flightNodes[i]
        end
    end
end
local stormwindNode = flightNode(2)
local thelsamarNode = flightNode(8)
local farholdeNode = flightNode(3276)
local rogmarNode = flightNode(3203)
local hammerfallNode = flightNode(17)
local ratchetNode = flightNode(80)
local refugeNode = flightNode(79)
check("Stormwind to Ironforge takes 4:19",
    stormwindNode and ironforgeNode
    and JustLevelFlights.FlightSeconds(stormwindNode, ironforgeNode) == 259
    and JustLevelFlights.Clock(259) == "04:19")
check("Ironforge back to Stormwind takes 3:30",
    stormwindNode and ironforgeNode
    and JustLevelFlights.FlightSeconds(ironforgeNode, stormwindNode) == 210
    and JustLevelFlights.Clock(210) == "03:30")
local lakeshireNode = flightNode(5)
check("Ironforge to Lakeshire takes 5:09",
    ironforgeNode and lakeshireNode
    and JustLevelFlights.FlightSeconds(ironforgeNode, lakeshireNode) == 309
    and JustLevelFlights.Clock(309) == "05:09")
check("Lakeshire back to Ironforge takes 5:57",
    ironforgeNode and lakeshireNode
    and JustLevelFlights.FlightSeconds(lakeshireNode, ironforgeNode) == 357
    and JustLevelFlights.Clock(357) == "05:57")
JustLevelDB = JustLevelDB or {}
JustLevelDB.flightTimes = nil
local learnedTime = JustLevelFlights.RememberTime(6, 5, 320)
check("a measured flight time is remembered",
    learnedTime and JustLevelFlights.FlightSeconds(ironforgeNode, lakeshireNode) == 320)
check("the same measured time is a no-op",
    not JustLevelFlights.RememberTime(6, 5, 320))
check("a measured time survives TimesSaved",
    JustLevelFlights.TimesSaved()[6] and JustLevelFlights.TimesSaved()[6][5] == 320)
JustLevelDB.flightTimes = nil
JustLevelFlights.ForgetFrequentFlier()
JustLevelFlights.Note({
    destId = 5,
    dest = "Lakeshire",
    origin = "Ironforge",
    seconds = 309,
    departId = 6,
    departWx = -4821.8,
    departWy = -1155.4,
    continent = 0,
    faction = "Alliance",
    reason = "Redridge",
})
local timedRide = JustLevelFlights.Takeoff("Lakeshire, Redridge", { 6, 2, 5 })
check("takeoff keeps the roost ids for auto-correct",
    timedRide and timedRide.fromId == 6 and timedRide.toId == 5)
local matched = JustLevelFlights.CorrectMeasured((timedRide and timedRide.started or 0) + 309)
check("a matching wall-clock leaves the cache alone",
    not matched and (not JustLevelDB.flightTimes or not JustLevelDB.flightTimes[6]))
local corrected = JustLevelFlights.CorrectMeasured((timedRide and timedRide.started or 0) + 330)
check("a longer wall-clock updates the measured cache",
    corrected and JustLevelFlights.TimesSaved()[6] and JustLevelFlights.TimesSaved()[6][5] == 330
    and JustLevelFlights.FlightSeconds(ironforgeNode, lakeshireNode) == 330)
local tooShort = JustLevelFlights.CorrectMeasured((timedRide and timedRide.started or 0) + 5)
check("a blip under 15 seconds is not a measured flight", not tooShort)
JustLevelDB.flightTimes = nil
JustLevelFlights.ClearRide()
local previousSpell = C_SpellBook
C_SpellBook = {
    IsSpellKnown = function()
        return true
    end,
}
JustLevelFlights.ForgetFrequentFlier()
JustLevelFlights.Note({
    destId = 5,
    dest = "Lakeshire",
    origin = "Ironforge",
    seconds = 309 / 1.2,
    departId = 6,
    departWx = -4821.8,
    departWy = -1155.4,
    continent = 0,
    faction = "Alliance",
    reason = "Redridge",
})
local flierTimed = JustLevelFlights.Takeoff("Lakeshire, Redridge", { 6, 2, 5 })
local flierElapsed = math.floor((309 / 1.2) + 20 + 0.5)
local flierCorrected = JustLevelFlights.CorrectMeasured((flierTimed and flierTimed.started or 0) + flierElapsed)
local flierBase = JustLevelFlights.TimesSaved()[6] and JustLevelFlights.TimesSaved()[6][5]
check("Frequent Flier wall-clock is stored unscaled",
    flierCorrected and flierBase and math.abs(flierBase - flierElapsed * 1.2) < 1.5)
JustLevelDB.flightTimes = nil
JustLevelFlights.ClearRide()
JustLevelFlights.Note(nil)
JustLevelFlights.ForgetFrequentFlier()
C_SpellBook = previousSpell
check("Thelsamar to Menethil Harbor takes 2:33",
    thelsamarNode and menethilNode
    and JustLevelFlights.FlightSeconds(thelsamarNode, menethilNode) == 153
    and JustLevelFlights.Clock(153) == "02:33")
check("Menethil Harbor back to Thelsamar takes 2:43",
    thelsamarNode and menethilNode
    and JustLevelFlights.FlightSeconds(menethilNode, thelsamarNode) == 163
    and JustLevelFlights.Clock(163) == "02:43")
check("Farholde Keep to Thelsamar takes 2:53",
    farholdeNode and thelsamarNode
    and JustLevelFlights.FlightSeconds(farholdeNode, thelsamarNode) == 173)
check("Rog'mar to Hammerfall takes 5:28",
    rogmarNode and hammerfallNode
    and JustLevelFlights.FlightSeconds(rogmarNode, hammerfallNode) == 328
    and JustLevelFlights.Clock(328) == "05:28")
check("Alliance flies Ratchet to Marshal's Refuge in 6:06",
    ratchetNode and refugeNode
    and JustLevelFlights.FlightSeconds(ratchetNode, refugeNode, "Alliance") == 366
    and JustLevelFlights.FlightSeconds(refugeNode, ratchetNode, "Alliance") == 364)
check("Horde flies Ratchet to Marshal's Refuge in 7:32",
    ratchetNode and refugeNode
    and JustLevelFlights.FlightSeconds(ratchetNode, refugeNode, "Horde") == 452
    and JustLevelFlights.FlightSeconds(refugeNode, ratchetNode, "Horde") == 443
    and JustLevelFlights.Clock(452) == "07:32")

local previousTraits = C_Traits
local previousSpell = IsPlayerSpell
local previousConstants = Constants
C_Traits = {
    GetConfigIDByTreeID = function(tree)
        if tree == 1188 then
            return 7
        end
        return nil
    end,
    GetNodeInfo = function(_, nodeId)
        if nodeId == 110300 then
            return { activeRank = 1 }
        end
        return { activeRank = 0 }
    end,
}
JustLevelFlights.ForgetFrequentFlier()
local flierOut = JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode)
local flierBack = JustLevelFlights.FlightSeconds(menethilNode, ironforgeNode)
check("Frequent Flier shortens Ironforge to Menethil Harbor",
    JustLevelFlights.FrequentFlier()
    and math.abs(flierOut - (128 / 1.2)) < 0.001
    and JustLevelFlights.Clock(flierOut) == "01:47")
check("Frequent Flier shortens the flight back to Ironforge",
    math.abs(flierBack - (89 / 1.2)) < 0.001)
local plainEstimate = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 96, wy = 0, continent = 0 }
)
check("Frequent Flier shortens an unmeasured hop",
    math.abs(plainEstimate - ((96 / 32) / 1.2)) < 0.001)
JustLevelFlights.Note({
    destId = 7,
    dest = "Menethil Harbor",
    origin = "Ironforge",
    seconds = 30,
    departId = 6,
    departWx = ironforgeNode.wx,
    departWy = ironforgeNode.wy,
    continent = 0,
    faction = "Alliance",
})
local flierRide = JustLevelFlights.Takeoff("Menethil Harbor, Wetlands", { 6, 8, 7 })
check("Frequent Flier shortens the ride clock once",
    flierRide and flierRide.timed
    and math.abs(flierRide.seconds - (128 / 1.2)) < 0.001)
JustLevelFlights.ClearRide()

C_Traits.GetNodeInfo = function()
    return { activeRank = 0 }
end
IsPlayerSpell = function(spellId)
    return spellId == 1225490
end
JustLevelFlights.ForgetFrequentFlier()
check("a perk that is not purchased keeps the timed flight",
    not JustLevelFlights.FrequentFlier()
    and JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)

C_Traits = nil
JustLevelFlights.ForgetFrequentFlier()
check("Frequent Flier is known from its spell when the trait tree is unreadable",
    JustLevelFlights.FrequentFlier()
    and math.abs(JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) - (128 / 1.2)) < 0.001)

local seenTree
C_Traits = {
    GetConfigIDByTreeID = function(tree)
        seenTree = tree
        if tree == 4242 then
            return 9
        end
        return nil
    end,
    GetNodeInfo = function()
        return { activeRank = 0 }
    end,
}
Constants = { LegacyConsts = { LEGACY_TREE_ADVENTURE_ID = 4242 } }
IsPlayerSpell = nil
JustLevelFlights.ForgetFrequentFlier()
local readTree = JustLevelFlights.FrequentFlier()
check("Frequent Flier reads the Adventure legacy tree",
    not readTree and seenTree == 4242)

IsPlayerSpell = previousSpell
C_Traits = previousTraits
Constants = previousConstants
JustLevelFlights.ForgetFrequentFlier()
check("clearing Frequent Flier restores the timed flight",
    JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)

local uiFile = io.open("JustLevelUI.lua", "r")
local ui = uiFile:read("*a")
uiFile:close()
check("a quest step stays one row tall", ui:find("row:SetHeight(36)", 1, true) ~= nil)
local flightsFile = io.open("JustLevelFlights.lua", "r")
local flights = flightsFile:read("*a")
flightsFile:close()
check("the flight card matches a quest step", flights:find("row:SetHeight(36)", 1, true) ~= nil)
check("the flight card counts the time remaining",
    flights:find('label = "Remaining"', 1, true) ~= nil
    and flights:find('label = "Elapsed"', 1, true) == nil)
check("the flight card bar grows from the left",
    flights:find('row.track:SetPoint("BOTTOMLEFT", 4, 4)', 1, true) ~= nil
    and flights:find('row.bar:SetPoint("BOTTOMRIGHT", row.track, "BOTTOMLEFT", fill, 0)', 1, true) ~= nil
    and flights:find("RideBarWidth", 1, true) ~= nil)

local mainFile = io.open("JustLevel.lua", "r")
local main = mainFile:read("*a")
mainFile:close()
local _, flightGates = main:gsub("JustLevel%.InFlight%(", "")
check("recalculation waits while a flight is underway", flightGates >= 6)
check("forced refresh may rebuild while airborne",
    main:find("if JustLevel.InFlight() and not force then", 1, true) ~= nil
    and main:find("airborneRebuild = force and JustLevel.InFlight()", 1, true) ~= nil
    and main:find("if JustLevel.InFlight() and not airborneRebuild then", 1, true) ~= nil
    and main:find("JustLevel.InFlight() and not airborneRebuild", 1, true) ~= nil)
check("landing scores from the ground", main:find("function resumeAfterFlight()", 1, true) ~= nil)
check("guide switches keep the in-flight card",
    flights:find("A taxi already in the air keeps this card through guide switches", 1, true) ~= nil
    and flights:find("if JustLevelFlights.OnTaxi() or hopMode == \"flying\" or arriveAt then", 1, true) ~= nil
    and flights:find("if ride and (JustLevelFlights.OnTaxi()", 1, true) == nil)
check("Ready fly aims the arrow at the boarding roost",
    flights:find("function JustLevelFlights.BoardPlace(hop)", 1, true) ~= nil
    and flights:find("syncBoardRoute()", 1, true) ~= nil)
local arrowFile = io.open("JustLevelArrow.lua", "r")
local arrow = arrowFile:read("*a")
arrowFile:close()
check("the pathing arrow prefers the Ready fly roost",
    arrow:find("JustLevelFlights.BoardPlace()", 1, true) ~= nil
    and arrow:find('source = "flight"', 1, true) == nil
    and arrow:find('writePlace(dest, board.map, board.x, board.y, board.title, "flight"', 1, true) ~= nil)
check("pathing stops walk to the Ready fly roost",
    main:find("JustLevelFlights.BoardPlace()", 1, true) ~= nil
    and main:find("Ready fly: pathing walks to the boarding roost", 1, true) ~= nil
    and main:find("quietArrival = true", 1, true) ~= nil
    and main:find('source = "flight"', 1, true) ~= nil)
check("BoardPlace pins name the land roost and arrive quietly",
    flights:find("quietArrival = true", 1, true) ~= nil
    and flights:find('title = "Fly to " .. destName', 1, true) ~= nil)
check("an open flight map paints the suggested hop", main:find("PaintSuggestion", 1, true) ~= nil)
check("the next hop on the flight map is a donut",
    flights:find("JustLevelTaxiRing", 1, true) ~= nil
    and flights:find("SetBlendMode(\"BLEND\")", 1, true) ~= nil
    and flights:find("UI-ActionButton-Border", 1, true) == nil)
check("the flight donut is drawn around the node",
    flights:find("function markHost(button)", 1, true) ~= nil
    and flights:find("button.GetParent", 1, true) ~= nil)
local ringFile = io.open("JustLevelTaxiRing.tga", "rb")
local ringHeader = ringFile:read(18)
ringFile:close()
check("the flight donut texture is bottom-up with an alpha channel",
    ringHeader and ringHeader:byte(18) == 8 and ringHeader:byte(17) == 32)
end
checkFlights()
