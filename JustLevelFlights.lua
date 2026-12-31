-- Flight paths for the leveling route.
-- The catalog is the Forever taxi table (node id, map pin, faction).
-- Which of those this character already knows is not in that table. An open
-- flight master is the full answer (CURRENT / REACHABLE / DISTANT): on
-- TAXIMAP_OPENED we walk NumTaxiNodes with TaxiNodeName / TaxiNodePosition /
-- TaxiNodeGetType (skip NONE) and cache that into the per-character
-- SavedVariables table for later queries. GetTaxiNodesForMap only returns
-- valid node data while the taxi map is open, so login never probes it.
-- A druid-only node (Nighthaven) stays off every other class. While the taxi
-- map is open, the hop that shortens the walk to the next step is marked. A
-- taxi already in the air keeps the score from the ground.

JustLevelFlights = JustLevelFlights or {}

-- Extra walk, in seconds, still worth stopping for a flight path.
JustLevelFlights.DETOUR_SECONDS = 120
-- A flight has to save at least this much walking before the map marks it.
JustLevelFlights.SAVINGS_YARDS = 800
-- The quest-log card is the hop from the roost you are standing at.
JustLevelFlights.DEPART_YARDS = 400
-- Classic taxi speed, in yards per second, when a route has no measured time.
JustLevelFlights.TAXI_YARDS_PER_SECOND = 32
-- A node this close to the player is considered, even on another zone map,
-- when the zone is level-appropriate (see ZONE_MIN_LEVEL). The detour cap
-- still drops a long round trip.
JustLevelFlights.NEAR_YARDS = 4000
-- A roost this close to an upcoming route step counts as on the way, even
-- when it is not the player's current map.
JustLevelFlights.ALONG_YARDS = 900
-- Same-map walk, in seconds from map fractions, that means you are already
-- at the flight master. Catalog Era world yards disagree with Forever's
-- client pins; Travel must not use those for "standing on Karos".
JustLevelFlights.AT_FEET_SECONDS = 45
-- Yards that mean you are at the flight master. Wider than a talk, tighter
-- than the 150-yard kill camp: Shadowprey's Bloodbelly Fish sit about 40
-- yards from Thalon, so a camp pull must not keep that collect in front.
JustLevelFlights.AT_MASTER_YARDS = 20
-- Forever zones where a nearby unknown roost must not pull a low-level
-- character off the path. Omitted maps (Era hubs) still unlock when near.
-- Min is the earliest the zone is worth visiting; playerLevel + levelsAbove
-- must reach it (Ty at 31 with ±2 stays out of Riverglades ~41–45).
JustLevelFlights.ZONE_MIN_LEVEL = {
    [2548] = 40, -- Riverglades (~41–45)
    [2482] = 54, -- Mount Hyjal (~56–58; quests from 54)
}

-- id, continent (0 Eastern Kingdoms, 1 Kalimdor), world x, world y,
-- uiMap, x%, y%, faction, taxi name, flight master, class
-- x% and y% are the Era map frame. Forever-only maps have no Era frame;
-- their percents are the live map.
local RAW = {
    { 2, 0, -8840.6, 489.7, 1453, 66.30, 62.67, "Alliance", "Stormwind, Elwynn", "Dungar Longdrink" },
    { 4, 0, -10628.9, 1036.7, 1436, 56.57, 52.67, "Alliance", "Sentinel Hill, Westfall", "Thor" },
    { 5, 0, -9429.1, -2231.4, 1433, 30.43, 58.99, "Alliance", "Lakeshire, Redridge", "Ariena Stormfeather" },
    { 6, 0, -4821.8, -1155.4, 1455, 55.89, 47.87, "Alliance", "Ironforge, Dun Morogh", "Gryth Thurden" },
    { 7, 0, -3792.3, -783.3, 1437, 9.52, 59.66, "Alliance", "Menethil Harbor, Wetlands", "Shellei Brondir" },
    { 8, 0, -5421.9, -2930.0, 1432, 33.94, 50.79, "Alliance", "Thelsamar, Loch Modan", "Thorgrum Borrelson" },
    { 10, 0, 478.9, 1536.6, 1421, 45.56, 42.42, "Horde", "The Sepulcher, Silverpine Forest", "Karos Razok" },
    { 11, 0, 1568.6, 268.0, 1458, 63.09, 48.32, "Horde", "Undercity, Tirisfal", "Michael Garrett" },
    { 12, 0, -10515.5, -1261.7, 1431, 77.59, 44.38, "Alliance", "Darkshire, Duskwood", "Felicia Maline" },
    { 13, 0, -0.1, -859.9, 1424, 60.21, 18.75, "Horde", "Tarren Mill, Hillsbrad", "Zarise" },
    { 14, 0, -711.5, -515.5, 1424, 49.44, 52.10, "Alliance", "Southshore, Hillsbrad", "Darla Harris" },
    { 16, 0, -1240.5, -2515.1, 1417, 45.79, 46.13, "Alliance", "Refuge Pointe, Arathi", "Cedrik Prose" },
    { 17, 0, -916.3, -3496.9, 1417, 73.06, 32.62, "Horde", "Hammerfall, Arathi", "Urda" },
    { 18, 0, -14444.3, 509.6, 1434, 26.82, 77.00, "Horde", "Booty Bay, Stranglethorn", "Gringer" },
    { 19, 0, -14473.0, 464.1, 1434, 27.53, 77.67, "Alliance", "Booty Bay, Stranglethorn", "Gyll" },
    { 20, 0, -12414.2, 146.3, 1434, 32.51, 29.28, "Horde", "Grom'gol, Stranglethorn", "Thysta" },
    { 21, 0, -6634.0, -2180.1, 1418, 4.06, 44.89, "Horde", "Kargath, Badlands", "Gorrik" },
    { 22, 1, -1197.2, 29.7, 1456, 46.65, 49.90, "Horde", "Thunder Bluff, Mulgore", "Tal" },
    { 23, 1, 1677.6, -4315.7, 1454, 45.28, 63.75, "Horde", "Orgrimmar, Durotar", "Doras" },
    { 25, 1, -441.8, -2596.1, 1413, 51.50, 30.41, "Horde", "Crossroads, The Barrens", "Devrak" },
    { 26, 1, 6341.4, 557.7, 1439, 36.40, 45.62, "Alliance", "Auberdine, Darkshore", "Caylais Moonfeather" },
    { 27, 1, 8643.6, 841.0, 1438, 58.40, 93.93, "Alliance", "Rut'theran Village, Teldrassil", "Vesprystus" },
    { 28, 1, 2827.3, -289.2, 1440, 34.50, 48.02, "Alliance", "Astranaar, Ashenvale", "Daelyshia" },
    { 29, 1, 966.6, 1040.3, 1442, 45.16, 59.89, "Horde", "Sun Rock Retreat, Stonetalon Mountains", "Tharm" },
    { 30, 1, -5407.7, -2414.3, 1441, 45.02, 49.13, "Horde", "Freewind Post, Thousand Needles", "Nyse" },
    { 31, 1, -4491.9, -775.9, 1444, 89.46, 45.87, "Alliance", "Thalanaar, Feralas", "Thyssiana" },
    { 32, 1, -3825.4, -4516.6, 1445, 67.46, 51.20, "Alliance", "Theramore, Dustwallow Marsh", "Baldruc" },
    { 33, 1, 2681.1, 1461.7, 1442, 36.54, 7.23, "Alliance", "Stonetalon Peak, Stonetalon Mountains", "Teloren" },
    { 37, 1, 139.2, 1325.8, 1443, 64.67, 10.44, "Alliance", "Nijel's Point, Desolace", "Baritanas Skyriver" },
    { 38, 1, -1767.6, 3263.9, 1443, 21.56, 74.04, "Horde", "Shadowprey Village, Desolace", "Thalon" },
    { 39, 1, -7224.0, -3734.6, 1446, 50.95, 29.33, "Alliance", "Gadgetzan, Tanaris", "Bera Stonehammer" },
    { 40, 1, -7048.9, -3780.4, 1446, 51.62, 25.52, "Horde", "Gadgetzan, Tanaris", "Bulkrek Ragefist" },
    { 41, 1, -4373.8, 3338.6, 1444, 30.26, 43.32, "Alliance", "Feathermoon, Feralas", "Fyldren Moonfeather" },
    { 42, 1, -4419.9, 199.3, 1444, 75.43, 44.31, "Horde", "Camp Mojache, Feralas", "Shyn" },
    { 43, 0, 283.7, -2002.8, 1425, 11.11, 46.09, "Alliance", "Aerie Peak, The Hinterlands", "Guthrum Thunderfist" },
    { 44, 1, 3661.5, -4390.4, 1447, 21.95, 49.69, "Horde", "Valormok, Azshara", "Kroum" },
    { 45, 0, -11112.2, -3435.7, 1419, 65.49, 24.43, "Alliance", "Nethergarde Keep, Blasted Lands", "Alexandra Constantine" },
    { 48, 1, 5068.4, -337.2, 1448, 34.42, 53.87, "Horde", "Bloodvenom Post, Felwood", "Brakkar" },
    { 49, 1, 7458.5, -2487.2, 1450, 47.91, 67.11, "Alliance", "Moonglade", "Sindrayl" },
    { 52, 1, 6799.2, -4742.4, 1452, 62.33, 36.64, "Alliance", "Everlook, Winterspring", "Maethrya" },
    { 53, 1, 6813.1, -4611.1, 1452, 60.49, 36.34, "Horde", "Everlook, Winterspring", "Yugrek" },
    { 55, 1, -3147.4, -2842.2, 1445, 35.57, 31.83, "Horde", "Brackenwall Village, Dustwallow Marsh", "Shardi" },
    { 56, 0, -10457.0, -3279.2, 1435, 46.05, 54.68, "Horde", "Stonard, Swamp of Sorrows", "Breyk" },
    { 58, 1, 3374.7, 997.0, 1440, 12.19, 33.77, "Horde", "Zoram'gar Outpost, Ashenvale", "Andruk" },
    { 61, 1, 2302.4, -2524.6, 1440, 73.26, 61.67, "Horde", "Splintertree Post, Ashenvale", "Vhulgra" },
    { 62, 1, 7793.6, -2403.5, 1450, 44.28, 45.34, "Alliance", "Nighthaven, Moonglade", "Silva Fil'naveth", "DRUID" },
    { 63, 1, 7787.7, -2404.1, 1450, 44.31, 45.72, "Horde", "Nighthaven, Moonglade", "Bunthen Plainswind", "DRUID" },
    { 64, 1, 2722.0, -3880.6, 1447, 11.90, 77.48, "Alliance", "Talrendis Point, Azshara", "Jarrodenus" },
    { 65, 1, 6205.9, -1949.6, 1448, 62.46, 24.19, "Alliance", "Talonbranch Glade, Felwood", "Mishellena" },
    { 66, 0, 931.3, -1430.1, 1422, 42.95, 84.95, "Alliance", "Chillwind Camp, Western Plaguelands", "Bibilfaz Featherwhistle" },
    { 67, 0, 2271.1, -5340.8, 1423, 81.52, 59.23, "Alliance", "Light's Hope Chapel, Eastern Plaguelands", "Khaelyn Steelwing" },
    { 68, 0, 2327.4, -5286.9, 1423, 80.12, 57.05, "Horde", "Light's Hope Chapel, Eastern Plaguelands", "Georgia" },
    { 69, 1, 7470.4, -2123.4, 1450, 32.15, 66.33, "Horde", "Moonglade", "Faustron" },
    { 70, 0, -7504.0, -2187.5, 1428, 65.58, 24.22, "Horde", "Flame Crest, Burning Steppes", "Vahgruk" },
    { 71, 0, -8364.6, -2738.4, 1428, 84.38, 68.30, "Alliance", "Morgan's Vigil, Burning Steppes", "Borgus Stoutarm" },
    { 72, 1, -6811.4, 836.7, 1451, 48.83, 36.72, "Horde", "Cenarion Hold, Silithus", "Runk Windtamer" },
    { 73, 1, -6761.8, 772.0, 1451, 50.68, 34.59, "Alliance", "Cenarion Hold, Silithus", "Cloud Skydancer" },
    { 74, 0, -6552.6, -1168.3, 1427, 37.89, 30.43, "Alliance", "Thorium Point, Searing Gorge", "Lanie Reed" },
    { 75, 0, -6554.9, -1100.1, 1427, 34.83, 30.58, "Horde", "Thorium Point, Searing Gorge", "Grisha" },
    { 76, 0, -635.3, -4720.5, 1425, 81.70, 81.89, "Horde", "Revantusk Village, The Hinterlands", "Gorkas" },
    { 77, 1, -2380.7, -1882.7, 1413, 44.46, 59.10, "Horde", "Camp Taurajo, The Barrens", "Omusa Thunderhorn" },
    { 79, 1, -6113.8, -1142.7, 1449, 45.30, 5.97, "Both", "Marshal's Refuge, Un'Goro Crater", "Gryfe" },
    { 80, 1, -894.6, -3773.0, 1413, 63.12, 37.11, "Both", "Ratchet, The Barrens", "Bragok" },
    { 559, 1, 5283.2, -3306.7, 2482, 68.64, 44.11, "Both", "Summit of Eternity, Mount Hyjal" },
    { 3203, 0, -7923.7, -4783.0, 2548, 59.61, 45.06, "Horde", "Rog'mar, Riverglades", "Grakna" },
    { 3242, 1, 4393.5, -2836.4, 2482, 55.10, 82.55, "Both", "Tainted Foothills, Mount Hyjal" },
    { 3276, 0, -9104.1, -4830.5, 2548, 60.59, 81.57, "Alliance", "Farholde Keep, Riverglades", "Gretchen Mayberry" },
}

-- Zones whose own map has no flight master. The capital or village pin is next door.
local EXTRA_CONTINENT = {
    [1429] = 0, -- Elwynn Forest
    [1426] = 0, -- Dun Morogh
    [1420] = 0, -- Tirisfal Glades
    [1416] = 0, -- Alterac Mountains
    [1411] = 1, -- Durotar
    [1412] = 1, -- Mulgore
    [1457] = 1, -- Darnassus
}

local NODES = {}
local BY_ID = {}
local MAP_CONTINENT = {}

local function placeTitle(name)
    local short = name:match("^([^,]+)")
    if short then
        short = short:match("^%s*(.-)%s*$")
    end
    if short and short ~= "" then
        return short
    end
    return name
end

for i = 1, #RAW do
    local row = RAW[i]
    local name = row[9]
    local node = {
        id = row[1],
        continent = row[2],
        wx = row[3],
        wy = row[4],
        map = row[5],
        x = row[6] / 100,
        y = row[7] / 100,
        faction = row[8],
        name = name,
        who = row[10],
        class = row[11],
    }
    NODES[#NODES + 1] = node
    BY_ID[node.id] = node
    MAP_CONTINENT[node.map] = node.continent
end

for map, continent in pairs(EXTRA_CONTINENT) do
    if MAP_CONTINENT[map] == nil then
        MAP_CONTINENT[map] = continent
    end
end

function JustLevelFlights.Nodes()
    return NODES
end

function JustLevelFlights.NormalizeName(name)
    if type(name) ~= "string" then
        return ""
    end
    return (name:lower():match("^%s*(.-)%s*$")) or ""
end

function JustLevelFlights.ContinentOf(map, reported)
    if type(map) == "number" and MAP_CONTINENT[map] ~= nil then
        return MAP_CONTINENT[map]
    end
    if reported == 0 or reported == 1 then
        return reported
    end
    return nil
end

local function copyCache(cache)
    local ids, names = {}, {}
    if type(cache) == "table" then
        if type(cache.ids) == "table" then
            for key, on in pairs(cache.ids) do
                local id = tonumber(key)
                if id and id > 0 and on then
                    ids[id] = true
                end
            end
        end
        if type(cache.names) == "table" then
            for key, on in pairs(cache.names) do
                if on and type(key) == "string" and key ~= "" then
                    names[key] = true
                end
            end
        end
    end
    return { ids = ids, names = names }
end

-- Merge one look at an open taxi map into the cache.
-- CURRENT and REACHABLE are paths this character knows.
-- DISTANT is a path the map showed as unknown, so a stale known bit is cleared.
-- Anything else is not an answer yet.
function JustLevelFlights.Remember(cache, observations)
    local nextCache = copyCache(cache)
    local ids, names = nextCache.ids, nextCache.names
    local changed = false
    local learned, lost = {}, {}
    for i = 1, #(observations or {}) do
        local row = observations[i]
        if type(row) == "table" then
            local kind = row.kind
            if kind == "CURRENT" or kind == "REACHABLE" then
                learned[#learned + 1] = row
            elseif kind == "DISTANT" then
                lost[#lost + 1] = row
            end
        end
    end
    local function mark(row, known)
        local id = tonumber(row.id)
        local name = JustLevelFlights.NormalizeName(row.name)
        if known then
            if id and id > 0 and not ids[id] then
                ids[id] = true
                changed = true
            end
            if name ~= "" and not names[name] then
                names[name] = true
                changed = true
            end
            return
        end
        if id and ids[id] then
            ids[id] = nil
            changed = true
        end
        if name == "" or not names[name] then
            return
        end
        for knownId in pairs(ids) do
            local node = BY_ID[knownId]
            if node and JustLevelFlights.NormalizeName(node.name) == name then
                return
            end
        end
        names[name] = nil
        changed = true
    end
    for i = 1, #learned do
        mark(learned[i], true)
    end
    for i = 1, #lost do
        mark(lost[i], false)
    end
    return nextCache, changed
end

function JustLevelFlights.Known(cache, id, name)
    cache = cache or {}
    id = tonumber(id)
    if id and type(cache.ids) == "table" and cache.ids[id] then
        return true
    end
    if name == nil and BY_ID[id] then
        name = BY_ID[id].name
    end
    name = JustLevelFlights.NormalizeName(name)
    if name ~= "" and type(cache.names) == "table" and cache.names[name] then
        return true
    end
    return false
end

function JustLevelFlights.Stamp(cache)
    local ids, names = {}, {}
    cache = cache or {}
    if type(cache.ids) == "table" then
        for id in pairs(cache.ids) do
            local n = tonumber(id)
            if n then
                ids[#ids + 1] = n
            end
        end
    end
    table.sort(ids)
    if type(cache.names) == "table" then
        for name in pairs(cache.names) do
            if type(name) == "string" then
                names[#names + 1] = name
            end
        end
    end
    table.sort(names)
    if #ids == 0 and #names == 0 then
        return ""
    end
    return table.concat(ids, ",") .. "/" .. table.concat(names, ",")
end

local function factionOk(node, faction)
    if node.faction == "Both" then
        return true
    end
    return node.faction == faction
end

local function classOk(node, class)
    if not node.class then
        return true
    end
    if type(class) ~= "string" then
        return false
    end
    return node.class == class:upper()
end

local function stepFor(node)
    local title = placeTitle(node.name)
    -- Map pin only. Catalog Era wx/wy stay on the node table for the taxi
    -- network; putting them on the route step mixed Forever's client player
    -- spot with Era yards and made "get this flight path" look like a long
    -- walk, so DETOUR_SECONDS dropped Sepulcher while standing on Karos.
    local step = {
        key = "flight:" .. node.id,
        title = title,
        routeTitle = title .. " flight path",
        detail = "Get the flight path",
        kind = "flight",
        stopKind = "talk",
        map = node.map,
        x = node.x,
        y = node.y,
        continent = node.continent,
        flightNode = node.id,
        hold = false,
    }
    if JustLevelFilter and JustLevelFilter.WorkSeconds then
        step.workSeconds = JustLevelFilter.WorkSeconds("flight", 1)
    else
        step.workSeconds = 20
    end
    if type(node.who) == "string" and node.who ~= "" then
        step.targets = { { name = node.who } }
    end
    return step
end

-- Flight paths this faction can learn and this character has not been seen to know.
function JustLevelFlights.Unknown(faction, class, cache)
    local steps = {}
    if faction ~= "Alliance" and faction ~= "Horde" then
        return steps
    end
    for i = 1, #NODES do
        local node = NODES[i]
        if factionOk(node, faction) and classOk(node, class)
            and not JustLevelFlights.Known(cache, node.id, node.name) then
            steps[#steps + 1] = stepFor(node)
        end
    end
    return steps
end

local function yardsBetween(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return nil
    end
    -- Resolve both pins through Travel so a client player spot and a map-only
    -- flight step share Forever's world, not catalog Era yards.
    if JustLevelTravel and JustLevelTravel.Yards then
        local yards = JustLevelTravel.Yards(origin, step)
        if type(yards) == "number" then
            return yards
        end
    end
    if type(origin.wx) ~= "number" or type(origin.wy) ~= "number" then
        return nil
    end
    if type(step.wx) ~= "number" or type(step.wy) ~= "number" then
        return nil
    end
    local dx = origin.wx - step.wx
    local dy = origin.wy - step.wy
    return math.sqrt(dx * dx + dy * dy)
end

-- Same-map seconds from map fractions. Used when you are already at the master.
function JustLevelFlights.MapSeconds(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return nil
    end
    if not origin.map or origin.map ~= step.map then
        return nil
    end
    if type(origin.x) ~= "number" or type(step.x) ~= "number" then
        return nil
    end
    local scale = JustLevelTravel and JustLevelTravel.SAME_MAP_SCALE or 600
    local dx = origin.x - step.x
    local dy = (origin.y or 0) - (step.y or 0)
    return math.sqrt(dx * dx + dy * dy) * scale
end

-- Unlearned masters you are already standing on (or next to).
function JustLevelFlights.AtFeet(origin, steps)
    local kept = {}
    local limit = tonumber(JustLevelFlights.AT_FEET_SECONDS) or 45
    if limit < 0 then
        limit = 45
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        local seconds = JustLevelFlights.MapSeconds(origin, step)
        if type(seconds) == "number" and seconds <= limit then
            kept[#kept + 1] = step
        end
    end
    return kept
end

-- True when playerLevel + levelsAbove reaches this map's questing floor.
-- Maps without a ZONE_MIN_LEVEL entry are always ready (Era hubs).
function JustLevelFlights.ZoneReady(map, playerLevel, levelsAbove)
    local minLevel = JustLevelFlights.ZONE_MIN_LEVEL and JustLevelFlights.ZONE_MIN_LEVEL[map]
    if type(minLevel) ~= "number" then
        return true
    end
    playerLevel = tonumber(playerLevel)
    if type(playerLevel) ~= "number" then
        return true
    end
    local above = tonumber(levelsAbove)
    if type(above) ~= "number" or above < 0 then
        above = 2
    end
    return (playerLevel + above) >= minLevel
end

-- True when the roost sits near an upcoming path step (on the way).
function JustLevelFlights.AlongRoute(step, path)
    if type(step) ~= "table" then
        return false
    end
    local limit = tonumber(JustLevelFlights.ALONG_YARDS) or 900
    if limit < 0 then
        limit = 900
    end
    for i = 1, #(path or {}) do
        local stop = path[i]
        if type(stop) == "table" and stop.map then
            local yards = yardsBetween(step, stop)
            if type(yards) == "number" and yards <= limit then
                return true
            end
        end
    end
    return false
end

-- Unlock detours that help the current route: same zone, on the way, or a
-- nearby roost in a level-appropriate zone. A high Forever zone within
-- NEAR_YARDS alone is not enough (Redridge must not send level 31 to Farholde).
function JustLevelFlights.UsefulUnlock(step, origin, path, maps, playerLevel, levelsAbove)
    if type(step) ~= "table" then
        return false
    end
    if maps and maps[step.map] then
        return true
    end
    if JustLevelFlights.AlongRoute(step, path) then
        return true
    end
    local near = (yardsBetween(origin, step) or math.huge) <= (tonumber(JustLevelFlights.NEAR_YARDS) or 4000)
    if not near then
        return false
    end
    return JustLevelFlights.ZoneReady(step.map, playerLevel, levelsAbove)
end

-- Same zone as the player or the route, on the way to a path step, or a short
-- walk from where they stand when the zone fits their level window. The other
-- continent stays out. Without a continent, only a shared map counts, so a raw
-- world-yard coincidence cannot pull Kalimdor into the Eastern Kingdoms.
function JustLevelFlights.CloseEnough(steps, origin, path, playerLevel, levelsAbove)
    local maps = {}
    local continent = JustLevelFlights.ContinentOf(origin and origin.map, origin and origin.continent)
    if origin and origin.map then
        maps[origin.map] = true
    end
    for i = 1, #(path or {}) do
        local step = path[i]
        if type(step) == "table" and step.map then
            maps[step.map] = true
            if continent == nil then
                continent = JustLevelFlights.ContinentOf(step.map, step.continent)
            end
        end
    end
    local kept = {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        local sameMap = maps[step.map] and true or false
        if continent == nil then
            if sameMap then
                kept[#kept + 1] = step
            end
        elseif step.continent == continent
            and JustLevelFlights.UsefulUnlock(step, origin, path, maps, playerLevel, levelsAbove) then
            kept[#kept + 1] = step
        end
    end
    return kept
end

local function characterKey()
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, "player")
        if ok and type(guid) == "string" and guid ~= "" then
            return guid
        end
    end
    if not UnitName then
        return nil
    end
    local name = UnitName("player")
    if type(name) ~= "string" or name == "" then
        return nil
    end
    local realm = (GetRealmName and GetRealmName()) or ""
    return name .. "-" .. realm
end

function JustLevelFlights.Saved()
    local guid = characterKey()
    if not guid or type(JustLevelDB) ~= "table" or type(JustLevelDB.flightPaths) ~= "table" then
        return { ids = {}, names = {} }
    end
    return copyCache(JustLevelDB.flightPaths[guid])
end

function JustLevelFlights.Store(cache)
    local guid = characterKey()
    if not guid or type(cache) ~= "table" then
        return false
    end
    JustLevelDB = JustLevelDB or {}
    if type(JustLevelDB.flightPaths) ~= "table" then
        JustLevelDB.flightPaths = {}
    end
    JustLevelDB.flightPaths[guid] = cache
    return true
end

-- TaxiNodeGetType answers CURRENT, REACHABLE, or DISTANT. The map pin's
-- state number is the same answer when that call is missing.
function JustLevelFlights.NodeKind(kind, state)
    if kind == "CURRENT" or kind == "REACHABLE" or kind == "DISTANT" or kind == "NONE" then
        return kind
    end
    if state == 0 or state == "Current" then
        return "CURRENT"
    end
    if state == 1 or state == "Reachable" then
        return "REACHABLE"
    end
    if state == 2 or state == "Unreachable" then
        return "DISTANT"
    end
    return nil
end

-- True while this character is riding a taxi. An open flight map on the
-- ground still has a place to score from.
function JustLevelFlights.OnTaxi()
    if type(UnitOnTaxi) ~= "function" then
        return false
    end
    local ok, on = pcall(UnitOnTaxi, "player")
    return ok and on and true or false
end

local function catalogNode(row)
    if type(row) ~= "table" then
        return nil
    end
    local id = tonumber(row.id)
    if id and BY_ID[id] then
        return BY_ID[id]
    end
    local name = JustLevelFlights.NormalizeName(row.name)
    if name == "" then
        return nil
    end
    for i = 1, #NODES do
        if JustLevelFlights.NormalizeName(NODES[i].name) == name then
            return NODES[i]
        end
    end
    return nil
end

-- Map pin for a catalog roost. Catalog Era wx/wy stay off this table so
-- Travel / yardsBetween use Forever's client world (same as stepFor).
local function nodePlace(node)
    if type(node) ~= "table" or not node.map then
        return nil
    end
    return {
        map = node.map,
        x = node.x,
        y = node.y,
        continent = node.continent,
    }
end

-- Guide steps often only have map/x/y (class chains, profession trainers).
-- Prefer those fractions so Forever world matches the roost pin; stamped wx
-- can be Era catalog yards from older callers/tests.
local function stepPlace(step)
    if type(step) ~= "table" then
        return nil
    end
    if step.kind == "flight" then
        local node = BY_ID[tonumber(step.flightNode)]
        if node then
            return nodePlace(node)
        end
    end
    if type(step.map) == "number" and type(step.x) == "number" and type(step.y) == "number" then
        return {
            map = step.map,
            x = step.x,
            y = step.y,
            continent = JustLevelFlights.ContinentOf(step.map, step.continent),
        }
    end
    return step
end

local function placeOf(step)
    if type(step) ~= "table" then
        return nil
    end
    local node = step.kind == "flight" and BY_ID[tonumber(step.flightNode)]
    if node then
        -- Map pin only; Era catalog wx mixed with Forever player spots before.
        local pin = nodePlace(node)
        if JustLevelTravel and JustLevelTravel.World and pin then
            local wx, wy, instance = JustLevelTravel.World(pin)
            if type(wx) == "number" and type(wy) == "number" then
                return {
                    wx = wx,
                    wy = wy,
                    continent = JustLevelFlights.ContinentOf(node.map, instance or node.continent),
                    map = node.map,
                }
            end
        end
        return { wx = node.wx, wy = node.wy, continent = node.continent, map = node.map }
    end
    local pin = stepPlace(step)
    if JustLevelTravel and JustLevelTravel.World and pin then
        local wx, wy, instance = JustLevelTravel.World(pin)
        if type(wx) == "number" and type(wy) == "number" then
            return {
                wx = wx,
                wy = wy,
                continent = JustLevelFlights.ContinentOf(step.map, instance or step.continent),
                map = step.map,
            }
        end
    end
    local continent = JustLevelFlights.ContinentOf(step.map, step.continent)
    local wx, wy = step.wx, step.wy
    if type(wx) ~= "number" or type(wy) ~= "number" then
        if step.map and type(step.x) == "number" and type(step.y) == "number"
            and C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D then
            local ok, reported, world = pcall(C_Map.GetWorldPosFromMapPos, step.map, CreateVector2D(step.x, step.y))
            if ok and type(world) == "table" then
                wx, wy = world.x or world[1], world.y or world[2]
                if continent == nil then
                    continent = JustLevelFlights.ContinentOf(step.map, reported)
                end
            end
        end
    end
    if type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    return { wx = wx, wy = wy, continent = continent, map = step.map }
end

local function flightYards(from, to)
    if not from or not to then
        return nil
    end
    if from.continent == nil or to.continent == nil or from.continent ~= to.continent then
        return nil
    end
    if type(from.wx) ~= "number" or type(from.wy) ~= "number"
        or type(to.wx) ~= "number" or type(to.wy) ~= "number" then
        return nil
    end
    local dx = from.wx - to.wx
    local dy = from.wy - to.wy
    return math.sqrt(dx * dx + dy * dy)
end

-- Walk yards from a roost to the next guide step. Uses Forever map pins
-- (yardsBetween / Travel) so class and profession steps without stamped wx
-- still get a Ready fly when the hop saves enough walking. Catalog Era wx
-- on the roost table is only a fallback when Travel cannot place the pin.
local function walkFromRoost(node, step)
    if type(node) ~= "table" or type(step) ~= "table" then
        return nil
    end
    local pin = nodePlace(node)
    local dest = stepPlace(step)
    if pin and dest then
        local yards = yardsBetween(pin, dest)
        if type(yards) == "number" then
            return yards
        end
    end
    local place = placeOf(step)
    if not place then
        return nil
    end
    return flightYards(node, place)
end

-- Walk yards from the player (or any origin pin) to a roost.
local function walkToRoost(origin, node)
    if type(origin) ~= "table" or type(node) ~= "table" then
        return nil
    end
    local pin = nodePlace(node)
    if pin then
        local yards = yardsBetween(origin, pin)
        if type(yards) == "number" then
            return yards
        end
    end
    local continent = JustLevelFlights.ContinentOf(origin.map, origin.continent)
    if type(origin.wx) ~= "number" or type(origin.wy) ~= "number" or continent == nil then
        return nil
    end
    return flightYards({
        wx = origin.wx,
        wy = origin.wy,
        continent = continent,
        map = origin.map,
    }, node)
end

-- The next place the open taxi should fly toward. A Fly-to ride is pinned at
-- the roost the player leaves from, so that row aims the hop at the landing.
-- Boat and zeppelin rides stay on the dock they depart from.
local function suggestDest(steps, here)
    for i = 1, #(steps or {}) do
        local candidate = steps[i]
        if type(candidate) == "table" and not candidate.skipped then
            if candidate.ride and candidate.kind == "flight" then
                if type(candidate.arriveMap) == "number"
                    and type(candidate.arriveX) == "number"
                    and type(candidate.arriveY) == "number" then
                    return {
                        map = candidate.arriveMap,
                        x = candidate.arriveX,
                        y = candidate.arriveY,
                        continent = JustLevelFlights.ContinentOf(candidate.arriveMap, candidate.continent),
                        title = candidate.title,
                        detail = candidate.detail,
                    }
                end
            elseif (candidate.map or candidate.flightNode)
                and not (here and candidate.kind == "flight" and tonumber(candidate.flightNode) == here.id) then
                return candidate
            end
        end
    end
    return nil
end

-- The reachable hop that leaves the shortest walk to the next step.
-- Nil when this flight master is already as close, the hop is still unknown,
-- or the savings stay under SAVINGS_YARDS. Learning the path you are standing
-- at is not a flight; the step after it is.
function JustLevelFlights.Suggest(observations, steps)
    local current
    local reachable = {}
    for i = 1, #(observations or {}) do
        local row = observations[i]
        if type(row) == "table" then
            local kind = JustLevelFlights.NodeKind(row.kind, row.state)
            if kind == "CURRENT" and not current then
                current = row
            elseif kind == "REACHABLE" then
                local node = catalogNode(row)
                if node and node ~= catalogNode(current) then
                    reachable[#reachable + 1] = { row = row, node = node }
                end
            end
        end
    end
    local here = catalogNode(current)
    local step = suggestDest(steps, here)
    if not step or not here then
        return nil
    end
    local best, bestWalk
    for i = 1, #reachable do
        local walk = walkFromRoost(reachable[i].node, step)
        if walk and (not bestWalk or walk < bestWalk) then
            best = reachable[i]
            bestWalk = walk
        end
    end
    if not best then
        return nil
    end
    local hereWalk = walkFromRoost(here, step)
    if not hereWalk or (hereWalk - bestWalk) < JustLevelFlights.SAVINGS_YARDS then
        return nil
    end
    local title = step.title
    if type(title) ~= "string" or title == "" then
        title = step.detail
    end
    if type(title) ~= "string" or title == "" then
        title = "Next"
    end
    return {
        id = best.node.id,
        slot = tonumber(best.row.slot),
        name = best.node.name,
        title = title,
    }
end

-- Closest catalog roost on this taxi map to a TaxiNodePosition fraction.
local function catalogByPosition(map, x, y)
    if type(map) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local best, bestDist
    for i = 1, #NODES do
        local node = NODES[i]
        if node.map == map and type(node.x) == "number" and type(node.y) == "number" then
            local dx = node.x - x
            local dy = node.y - y
            local dist = dx * dx + dy * dy
            if not bestDist or dist < bestDist then
                best = node
                bestDist = dist
            end
        end
    end
    -- Taxi pins and catalog Era frames can disagree a little; keep a tight cap.
    if best and bestDist and bestDist <= (0.08 * 0.08) then
        return best
    end
    return nil
end

-- Optional nodeID lookup while the taxi UI is open. Never used as the known
-- list itself; NumTaxiNodes is the capture source of truth.
local function openTaxiIdsBySlot(map)
    local bySlot = {}
    if not map or not (C_TaxiMap and type(C_TaxiMap.GetAllTaxiNodes) == "function") then
        return bySlot
    end
    local got, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, map)
    if not got or type(nodes) ~= "table" then
        return bySlot
    end
    for i = 1, #nodes do
        local node = nodes[i]
        if type(node) == "table" then
            local slot = tonumber(node.slotIndex)
            local id = tonumber(node.nodeID or node.nodeId)
            if slot and id and id > 0 then
                bySlot[slot] = id
            end
        end
    end
    return bySlot
end

-- Live taxi UI: NumTaxiNodes + TaxiNodeName / TaxiNodePosition / TaxiNodeGetType.
-- NONE slots are skipped. Empty when the taxi map is not open.
local function readOpenTaxi()
    local list = {}
    if not (NumTaxiNodes and TaxiNodeName and TaxiNodeGetType) then
        return list
    end
    local ok, count = pcall(NumTaxiNodes)
    count = ok and tonumber(count) or 0
    if count < 1 then
        return list
    end
    local map
    if GetTaxiMapID then
        local got, value = pcall(GetTaxiMapID)
        if got then
            map = value
        end
    end
    local idBySlot = openTaxiIdsBySlot(map)
    for slot = 1, count do
        local typed, kindRaw = pcall(TaxiNodeGetType, slot)
        local kind = JustLevelFlights.NodeKind(typed and kindRaw or nil, nil)
        if kind and kind ~= "NONE" then
            local named, name = pcall(TaxiNodeName, slot)
            if not (named and type(name) == "string" and name ~= "") then
                name = nil
            end
            local x, y
            if TaxiNodePosition then
                local posOk, px, py = pcall(TaxiNodePosition, slot)
                if posOk then
                    x, y = tonumber(px), tonumber(py)
                end
            end
            local id = idBySlot[slot]
            if not id and name then
                local matched = catalogNode({ name = name })
                id = matched and matched.id or nil
            end
            if not id then
                local matched = catalogByPosition(map, x, y)
                id = matched and matched.id or nil
                if matched and not name then
                    name = matched.name
                end
            end
            list[#list + 1] = {
                id = id,
                name = name,
                kind = kind,
                slot = slot,
                x = x,
                y = y,
            }
        end
    end
    return list
end

-- DISTANT pins from the last open taxi map. Stale known bits must not become
-- Ready fly-tos until an open master clears them (CanFlyTo / Hop / travel).
local mapsHydrated = false
local pinUndiscovered = {}

local function noteOpenUndiscovered(observations)
    local nextUndiscovered = {}
    for i = 1, #(observations or {}) do
        local row = observations[i]
        if type(row) == "table" then
            local kind = JustLevelFlights.NodeKind(row.kind, row.state)
            local id = tonumber(row.id)
            if not id and type(row.name) == "string" then
                local matched = catalogNode(row)
                id = matched and matched.id or nil
            end
            if id and id > 0 and kind == "DISTANT" then
                nextUndiscovered[id] = true
            end
        end
    end
    pinUndiscovered = nextUndiscovered
end

-- Read the open taxi map and cache what this character knows. False when the
-- map said nothing new, or it was not actually open.
function JustLevelFlights.ObserveOpen()
    local seen = readOpenTaxi()
    if #seen == 0 then
        return false
    end
    noteOpenUndiscovered(seen)
    mapsHydrated = true
    local updated, changed = JustLevelFlights.Remember(JustLevelFlights.Saved(), seen)
    if changed then
        JustLevelFlights.Store(updated)
    end
    return changed
end

function JustLevelFlights.ForgetMapHydration()
    mapsHydrated = false
    pinUndiscovered = {}
end

-- True when the last open taxi map marked this roost DISTANT / unknown.
function JustLevelFlights.PinUndiscovered(id)
    id = tonumber(id)
    return id and pinUndiscovered[id] and true or false
end

-- Session gate for Detours / Hop. Known roosts live in the per-character
-- SavedVariables cache filled by ObserveOpen; GetTaxiNodesForMap is not
-- consulted here (invalid outside TAXIMAP_OPENED). If a taxi map is already
-- open, capture from NumTaxiNodes instead.
function JustLevelFlights.HydrateKnown()
    mapsHydrated = true
    if NumTaxiNodes then
        local ok, count = pcall(NumTaxiNodes)
        if ok and tonumber(count) and tonumber(count) > 0 then
            return JustLevelFlights.ObserveOpen()
        end
    end
    return false
end

-- Unlearned flight paths that make sense for the current route. The leveling
-- guide splices these where the extra walk stays under DETOUR_SECONDS.
-- playerLevel / levelsAbove gate Forever zones that are clearly too high.
function JustLevelFlights.Detours(faction, class, origin, path, playerLevel, levelsAbove)
    if faction ~= "Alliance" and faction ~= "Horde" then
        return {}
    end
    if IsInInstance then
        local ok, inside = pcall(IsInInstance)
        if ok and inside then
            return {}
        end
    end
    -- First route after login uses the per-character taxi-open cache, not
    -- GetTaxiNodesForMap world-map probes.
    if not mapsHydrated then
        JustLevelFlights.HydrateKnown()
    end
    if playerLevel == nil and UnitLevel then
        local ok, level = pcall(UnitLevel, "player")
        if ok and type(level) == "number" and level > 0 then
            playerLevel = level
        end
    end
    if levelsAbove == nil and JustLevelFilter and JustLevelFilter.ClampLevelOffset then
        levelsAbove = JustLevelFilter.ClampLevelOffset(
            JustLevelDB and JustLevelDB.levelsAbove
        )
    end
    local unknown = JustLevelFlights.Unknown(faction, class, JustLevelFlights.Saved())
    return JustLevelFlights.CloseEnough(unknown, origin, path, playerLevel, levelsAbove)
end

local markedSlot
local markedTitle
local markedButton
local markFrame
local taxiHooked

local function buttonSlot(button)
    if type(button) ~= "table" then
        return nil
    end
    local data = button.taxiNodeData
    if type(data) == "table" then
        local slot = tonumber(data.slotIndex)
        if slot then
            return slot
        end
    end
    if type(button.GetID) ~= "function" then
        return nil
    end
    local ok, id = pcall(button.GetID, button)
    if ok then
        return tonumber(id)
    end
    return nil
end

local function childButtons(frame)
    if type(frame) ~= "table" or type(frame.GetChildren) ~= "function" then
        return nil
    end
    local ok, children = pcall(function()
        return { frame:GetChildren() }
    end)
    if ok and type(children) == "table" then
        return children
    end
    return nil
end

local function findButton(slot)
    slot = tonumber(slot)
    if not slot then
        return nil
    end
    local named = _G["TaxiButton" .. slot]
    if type(named) == "table" then
        return named
    end
    if FlightMapFrame then
        local found
        local function take(pin)
            if buttonSlot(pin) == slot then
                found = pin
                return true
            end
            return false
        end
        if type(FlightMapFrame.EnumeratePinsByTemplate) == "function" then
            pcall(function()
                for pin in FlightMapFrame:EnumeratePinsByTemplate("FlightMap_FlightPointPinTemplate") do
                    if take(pin) then
                        break
                    end
                end
            end)
        end
        if not found and type(FlightMapFrame.EnumerateAllPins) == "function" then
            pcall(function()
                for pin in FlightMapFrame:EnumerateAllPins() do
                    if take(pin) then
                        break
                    end
                end
            end)
        end
        if found then
            return found
        end
    end
    local frames = { TaxiFrame, TaxiRouteMap, TaxiMap, FlightMapFrame }
    for f = 1, #frames do
        local pending = { frames[f] }
        local depth = 0
        while pending[1] and depth < 4 do
            depth = depth + 1
            local nextPending = {}
            for i = 1, #pending do
                local children = childButtons(pending[i])
                for c = 1, #(children or {}) do
                    local child = children[c]
                    if buttonSlot(child) == slot then
                        return child
                    end
                    nextPending[#nextPending + 1] = child
                end
            end
            pending = nextPending
        end
    end
    return nil
end

local function restoreRoute()
    if markedSlot and TaxiNodeSetCurrent then
        pcall(TaxiNodeSetCurrent, markedSlot)
    end
end

local function hookTaxiMap()
    if taxiHooked or type(hooksecurefunc) ~= "function" then
        return
    end
    taxiHooked = true
    if type(TaxiNodeOnButtonLeave) == "function" then
        hooksecurefunc("TaxiNodeOnButtonLeave", restoreRoute)
    end
    if type(TaxiButton_OnLeave) == "function" then
        hooksecurefunc("TaxiButton_OnLeave", restoreRoute)
    end
    if type(TaxiNodeOnButtonEnter) == "function" then
        hooksecurefunc("TaxiNodeOnButtonEnter", function(button)
            if not markedSlot or not GameTooltip or type(GameTooltip.AddLine) ~= "function" then
                return
            end
            if buttonSlot(button) ~= markedSlot then
                return
            end
            GameTooltip:AddLine(markedTitle or "Next", 1, 0.82, 0)
            if GameTooltip.Show then
                GameTooltip:Show()
            end
        end)
    end
end

-- JustLevelTaxiRing.tga is 128px and its clear center is 64px across.
-- The file is bottom-up. A top-down TGA of the same art renders as a solid
-- square and hides the flight node under a blank box.
local TAXI_RING_HOLE = 0.5

local function markHost(button)
    -- The ring is wider than the node. A child of the node is clipped to
    -- the node, which is only the hole, so the mark shows up as an empty box.
    if type(button.GetParent) == "function" then
        local ok, parent = pcall(button.GetParent, button)
        if ok and parent then
            return parent
        end
    end
    return button
end

local function ensureMark(parent)
    if markFrame then
        return markFrame
    end
    if not CreateFrame or not parent then
        return nil
    end
    local frame = CreateFrame("Frame", "JustLevelTaxiMark", parent)
    frame:EnableMouse(false)
    frame:SetSize(32, 32)
    if frame.SetClipsChildren then
        frame:SetClipsChildren(false)
    end
    -- Gold donut with a black outline. The color is in the texture so the
    -- outline stays black. Blend keeps the clear center clear.
    local ring = frame:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\AddOns\\JustLevel\\JustLevelTaxiRing")
    ring:SetBlendMode("BLEND")
    ring:SetVertexColor(1, 1, 1, 1)
    ring:SetTexCoord(0, 1, 0, 1)
    ring:SetAllPoints()
    frame.ring = ring
    local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("BOTTOM", frame, "TOP", 0, 2)
    label:SetTextColor(1, 0.82, 0)
    label:SetText("Next")
    frame.label = label
    frame:Hide()
    markFrame = frame
    return frame
end

local function showMark(pick)
    markedSlot = pick.slot
    markedTitle = pick.title
    if TaxiNodeSetCurrent then
        pcall(TaxiNodeSetCurrent, pick.slot)
    end
    hookTaxiMap()
    if markedButton and markedButton.UnlockHighlight then
        pcall(markedButton.UnlockHighlight, markedButton)
    end
    markedButton = nil
    local button = findButton(pick.slot)
    if not button then
        if markFrame then
            markFrame:Hide()
        end
        return false
    end
    local host = markHost(button)
    local frame = ensureMark(host)
    if not frame then
        return false
    end
    frame:SetParent(host)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", button, "CENTER", 0, 0)
    local w, h = 16, 16
    if type(button.GetSize) == "function" then
        local ok, bw, bh = pcall(button.GetSize, button)
        if ok and type(bw) == "number" and bw >= 8 then
            w = bw
            h = type(bh) == "number" and bh or bw
        end
    end
    -- The hole is half the texture, so the frame is twice the pin and the
    -- donut sits just outside the icon.
    local span = math.max(w, h)
    frame:SetSize(span / TAXI_RING_HOLE, span / TAXI_RING_HOLE)
    if type(button.GetFrameLevel) == "function" and frame.SetFrameLevel then
        local ok, level = pcall(button.GetFrameLevel, button)
        if ok and type(level) == "number" then
            frame:SetFrameLevel(level + 5)
        end
    end
    if frame.label then
        frame.label:SetText("Next")
    end
    if button.LockHighlight then
        pcall(button.LockHighlight, button)
    end
    markedButton = button
    frame:Show()
    return true
end

function JustLevelFlights.ClearSuggestion()
    markedSlot = nil
    markedTitle = nil
    if markedButton and markedButton.UnlockHighlight then
        pcall(markedButton.UnlockHighlight, markedButton)
    end
    markedButton = nil
    if markFrame then
        markFrame:Hide()
    end
end

-- Mark the suggested hop on the open flight map. False when the pin is not
-- drawn yet, so the caller can try again once the map finishes laying out.
function JustLevelFlights.PaintSuggestion(steps)
    local pick = JustLevelFlights.Suggest(readOpenTaxi(), steps)
    if not pick or not pick.slot then
        JustLevelFlights.ClearSuggestion()
        return false
    end
    return showMark(pick)
end

local clockSec
local clockText

function JustLevelFlights.Clock(seconds)
    seconds = tonumber(seconds) or 0
    if seconds < 0 then
        seconds = 0
    end
    seconds = math.floor(seconds + 0.5)
    if seconds == clockSec and clockText then
        return clockText
    end
    clockSec = seconds
    local mins = math.floor(seconds / 60)
    local secs = seconds - mins * 60
    clockText = string.format("%02d:%02d", mins, secs)
    return clockText
end

local function taxiSpeed()
    local speed = JustLevelFlights.TAXI_YARDS_PER_SECOND
    if type(speed) ~= "number" or speed <= 0 then
        speed = 32
    end
    return speed
end

-- Straight-line yards finish the bar while the gryphon is still in the air.
-- The client path is the polyline the taxi actually flies.
local pathIds
local pathPoints

function JustLevelFlights.ClearPaths()
    pathIds = nil
    pathPoints = nil
end

local function taxiPathsReady()
    return C_TaxiMap and type(C_TaxiMap.GetTaxiPaths) == "function"
        and type(C_TaxiMap.GetTaxiPathWaypoints) == "function"
end

local pathKeyParts = { "", ":", "" }

local function pathKey(fromId, toId)
    pathKeyParts[1] = fromId
    pathKeyParts[3] = toId
    return table.concat(pathKeyParts)
end

local function loadPathIds()
    if pathIds then
        return pathIds
    end
    if not taxiPathsReady() then
        return nil
    end
    local ok, paths = pcall(C_TaxiMap.GetTaxiPaths)
    if not ok or type(paths) ~= "table" then
        return nil
    end
    local index = {}
    local function add(path)
        if type(path) ~= "table" then
            return
        end
        local fromId = tonumber(path.fromNodeID or path.from)
        local toId = tonumber(path.toNodeID or path.to)
        local pathId = path.pathID
        if pathId == nil then
            pathId = path.id
        end
        if fromId and toId and pathId ~= nil and index[pathKey(fromId, toId)] == nil then
            index[pathKey(fromId, toId)] = pathId
        end
    end
    if paths[1] ~= nil then
        for i = 1, #paths do
            add(paths[i])
        end
    else
        for _, path in pairs(paths) do
            add(path)
        end
    end
    pathIds = index
    return pathIds
end

-- Length of a taxi polyline, in yards. Nil when the points do not make a path.
function JustLevelFlights.PathYards(points)
    if type(points) ~= "table" then
        return nil
    end
    local total, count, prev = 0, 0, nil
    for i = 1, #points do
        local point = points[i]
        local x = type(point) == "table" and tonumber(point.x) or nil
        local y = type(point) == "table" and tonumber(point.y) or nil
        local z = type(point) == "table" and tonumber(point.z) or 0
        if x and y then
            if prev then
                local dx, dy, dz = x - prev.x, y - prev.y, z - prev.z
                total = total + math.sqrt(dx * dx + dy * dy + dz * dz)
                count = count + 1
            end
            prev = { x = x, y = y, z = z }
        end
    end
    if count < 1 or total <= 0 then
        return nil
    end
    return total
end

-- Fraction of a path the gryphon has flown, from a world position.
-- The straight line between the roosts is shorter, so half of that line
-- is not half the flight.
local fractionVerts = {}

local function buildPathVerts(points, dest)
    local n = 0
    if type(points) ~= "table" then
        return 0
    end
    for i = 1, #points do
        local point = points[i]
        local vx = type(point) == "table" and tonumber(point.x) or nil
        local vy = type(point) == "table" and tonumber(point.y) or nil
        if vx and vy then
            local prev = dest[n]
            if not prev or (vx - prev.x) ^ 2 + (vy - prev.y) ^ 2 > 0.01 then
                n = n + 1
                local row = dest[n]
                if not row then
                    row = {}
                    dest[n] = row
                end
                row.x = vx
                row.y = vy
            end
        end
    end
    for i = n + 1, #dest do
        dest[i] = nil
    end
    return n
end

local function projectVerts(verts, x, y)
    if #verts < 2 then
        return nil
    end
    local total, cursor = 0, 0
    local bestDist, bestAlong = math.huge, 0
    for i = 2, #verts do
        local ax, ay = verts[i - 1].x, verts[i - 1].y
        local bx, by = verts[i].x, verts[i].y
        local dx, dy = bx - ax, by - ay
        local len2 = dx * dx + dy * dy
        local len = math.sqrt(len2)
        local t = 0
        if len2 > 0 then
            t = ((x - ax) * dx + (y - ay) * dy) / len2
            if t < 0 then
                t = 0
            elseif t > 1 then
                t = 1
            end
        end
        local px, py = ax + dx * t, ay + dy * t
        local ox, oy = x - px, y - py
        local dist = ox * ox + oy * oy
        if dist < bestDist then
            bestDist = dist
            bestAlong = cursor + len * t
        end
        cursor = cursor + len
        total = cursor
    end
    if total <= 0 then
        return nil
    end
    local fraction = bestAlong / total
    if fraction < 0 then
        fraction = 0
    elseif fraction > 1 then
        fraction = 1
    end
    return fraction, bestAlong, total, math.sqrt(bestDist)
end

function JustLevelFlights.PathFraction(points, x, y)
    x, y = tonumber(x), tonumber(y)
    if not x or not y or type(points) ~= "table" then
        return nil
    end
    buildPathVerts(points, fractionVerts)
    return projectVerts(fractionVerts, x, y)
end

local function pointsBetween(fromId, toId)
    local ids = loadPathIds()
    if not ids then
        return nil
    end
    pathPoints = pathPoints or {}
    local key = pathKey(fromId, toId)
    local cached = pathPoints[key]
    if cached ~= nil then
        return cached or nil
    end
    local pathId = ids[key]
    if pathId == nil then
        pathPoints[key] = false
        return nil
    end
    local ok, points = pcall(C_TaxiMap.GetTaxiPathWaypoints, pathId)
    if not ok or not JustLevelFlights.PathYards(points) then
        pathPoints[key] = false
        return nil
    end
    pathPoints[key] = points
    return points
end

local function routeIds(route)
    if type(route) ~= "table" or not route[1] or not route[2] then
        return nil
    end
    local ids = {}
    for i = 1, #route do
        local entry = route[i]
        local id
        if type(entry) == "table" then
            id = tonumber(entry.nodeID or entry.id)
        else
            id = tonumber(entry)
        end
        if not id then
            return nil
        end
        ids[#ids + 1] = id
    end
    if #ids < 2 then
        return nil
    end
    return ids
end

function JustLevelFlights.RoutePoints(route)
    local ids = routeIds(route)
    if not ids then
        return nil
    end
    local points = {}
    for i = 1, #ids - 1 do
        local hop = pointsBetween(ids[i], ids[i + 1])
        if not hop then
            return nil
        end
        for p = 1, #hop do
            local point = hop[p]
            local x = type(point) == "table" and tonumber(point.x) or nil
            local y = type(point) == "table" and tonumber(point.y) or nil
            local z = type(point) == "table" and tonumber(point.z) or 0
            if x and y then
                local last = points[#points]
                if not last or (x - last.x) ^ 2 + (y - last.y) ^ 2 > 1 then
                    points[#points + 1] = { x = x, y = y, z = z }
                end
            end
        end
    end
    if #points < 2 then
        return nil
    end
    return points
end

-- Seconds in the air, timed on the gryphon. The straight line is the wrong
-- length once the path bends, and the flight back is not the flight out.
-- A hop missing from here still uses the taxi path at taxi speed.
-- Measured flight times, in seconds. Classic timings with Forever's own
-- roosts folded in, from the InFlight taxi timer (MIT).
local MEASURED_SECONDS = {
    [2] = { [4] = 78, [5] = 113, [6] = 259, [7] = 343, [8] = 317, [12] = 116, [14] = 443, [16] = 450, [19] = 245, [43] = 508, [45] = 176, [66] = 506, [67] = 563, [71] = 157, [74] = 247, [3276] = 245 },
    [4] = { [2] = 82, [5] = 130, [6] = 331, [7] = 414, [8] = 389, [12] = 97, [19] = 185, [45] = 186, [67] = 636, [71] = 191, [74] = 282 },
    [5] = { [2] = 113, [4] = 133, [6] = 357, [7] = 441, [8] = 416, [12] = 60, [16] = 550, [19] = 228, [45] = 148, [66] = 484, [67] = 540, [71] = 61, [74] = 153, [3276] = 132 },
    -- Ironforge → Lakeshire is a multi-hop (via Stormwind). InFlight Classic
    -- timed it at 309s; 201 was shorter than Ironforge → Stormwind alone.
    [6] = { [2] = 210, [4] = 274, [5] = 309, [7] = 128, [8] = 101, [12] = 260, [14] = 265, [16] = 253, [19] = 440, [43] = 298, [45] = 373, [66] = 294, [67] = 349, [71] = 173, [74] = 87, [3276] = 282 },
    [7] = { [2] = 261, [4] = 324, [5] = 359, [6] = 89, [8] = 163, [12] = 362, [14] = 110, [16] = 113, [19] = 490, [43] = 176, [45] = 423, [66] = 186, [67] = 324, [71] = 221, [74] = 135 },
    [8] = { [2] = 279, [4] = 342, [5] = 267, [6] = 109, [7] = 153, [12] = 380, [14] = 250, [16] = 164, [19] = 508, [43] = 234, [45] = 441, [66] = 285, [74] = 152 },
    [10] = { [11] = 112, [13] = 74, [17] = 212, [18] = 863, [20] = 782, [21] = 471, [56] = 751, [68] = 299, [70] = 556, [75] = 526, [76] = 289 },
    [11] = { [10] = 106, [13] = 141, [17] = 301, [18] = 880, [20] = 800, [21] = 488, [56] = 768, [68] = 261, [70] = 573, [75] = 543, [76] = 284, [3203] = 583 },
    [12] = { [2] = 88, [4] = 93, [5] = 60, [6] = 333, [7] = 417, [8] = 391, [14] = 517, [16] = 524, [19] = 171, [43] = 582, [45] = 97, [66] = 544, [71] = 120, [74] = 212, [3276] = 191 },
    [13] = { [10] = 74, [11] = 139, [17] = 118, [18] = 768, [20] = 688, [21] = 376, [56] = 656, [68] = 329, [70] = 462, [75] = 431, [76] = 195 },
    [14] = { [2] = 367, [4] = 430, [6] = 206, [7] = 110, [8] = 244, [12] = 468, [16] = 74, [19] = 597, [43] = 71, [66] = 81, [67] = 219, [74] = 242, [3276] = 428 },
    [16] = { [2] = 386, [4] = 448, [6] = 271, [7] = 126, [8] = 171, [12] = 485, [14] = 86, [19] = 614, [43] = 72, [45] = 547, [66] = 122, [67] = 233 },
    [17] = { [10] = 190, [11] = 259, [13] = 117, [18] = 651, [20] = 571, [21] = 259, [56] = 539, [68] = 229, [70] = 344, [75] = 314, [76] = 91 },
    [18] = { [10] = 882, [11] = 903, [13] = 783, [17] = 668, [20] = 102, [21] = 406, [56] = 267, [68] = 896, [70] = 464, [75] = 462, [76] = 757, [3203] = 436 },
    [19] = { [2] = 220, [4] = 181, [5] = 230, [6] = 464, [7] = 548, [8] = 534, [12] = 175, [14] = 649, [16] = 655, [43] = 768, [45] = 266, [66] = 712, [67] = 769, [71] = 291, [74] = 382, [3276] = 362 },
    [20] = { [10] = 802, [11] = 823, [13] = 704, [17] = 588, [18] = 81, [21] = 327, [56] = 205, [68] = 816, [70] = 402, [75] = 382, [76] = 677, [3203] = 375 },
    [21] = { [10] = 452, [11] = 497, [13] = 379, [17] = 263, [18] = 417, [20] = 313, [56] = 280, [68] = 491, [70] = 87, [75] = 56, [76] = 352, [3203] = 128 },
    [22] = { [23] = 207, [25] = 159, [29] = 182, [30] = 204, [38] = 159, [40] = 290, [42] = 252, [44] = 269, [48] = 419, [53] = 398, [55] = 239, [58] = 389, [61] = 296, [69] = 532, [72] = 381, [77] = 87, [79] = 397, [80] = 217 },
    [23] = { [22] = 224, [25] = 110, [29] = 260, [30] = 294, [38] = 385, [40] = 417, [42] = 361, [44] = 99, [48] = 252, [53] = 319, [55] = 229, [58] = 250, [61] = 89, [69] = 361, [72] = 492, [77] = 200, [79] = 494, [80] = 161, [3242] = 309 },
    [25] = { [22] = 182, [23] = 142, [29] = 150, [30] = 184, [38] = 342, [40] = 303, [42] = 252, [44] = 168, [48] = 253, [53] = 297, [55] = 162, [58] = 231, [61] = 162, [72] = 382, [77] = 90, [79] = 384, [80] = 52 },
    [26] = { [27] = 84, [28] = 176, [31] = 627, [32] = 675, [33] = 181, [37] = 291, [39] = 689, [41] = 473, [49] = 151, [52] = 281, [64] = 301, [65] = 190, [73] = 629, [79] = 712, [80] = 435 },
    [27] = { [26] = 86, [28] = 261, [31] = 780, [32] = 617, [33] = 267, [37] = 376, [39] = 774, [41] = 557, [49] = 236, [52] = 365, [64] = 385, [65] = 274, [73] = 714, [79] = 946, [80] = 520 },
    [28] = { [26] = 148, [27] = 231, [32] = 381, [33] = 153, [37] = 279, [41] = 511, [52] = 327, [64] = 150, [65] = 337, [80] = 931 },
    [29] = { [22] = 175, [23] = 290, [25] = 150, [30] = 333, [38] = 143, [40] = 426, [42] = 339, [44] = 318, [48] = 403, [53] = 447, [55] = 312, [58] = 380, [61] = 311, [72] = 469, [77] = 240, [79] = 534, [80] = 200 },
    [30] = { [22] = 225, [23] = 335, [25] = 194, [29] = 343, [38] = 323, [40] = 93, [42] = 124, [44] = 362, [55] = 315, [58] = 424, [61] = 356, [69] = 568, [72] = 252, [77] = 137, [79] = 200, [80] = 245 },
    [31] = { [27] = 776, [28] = 545, [32] = 159, [37] = 405, [39] = 171, [41] = 179, [49] = 693, [64] = 393, [73] = 334, [79] = 274, [80] = 274 },
    [32] = { [26] = 620, [27] = 619, [28] = 606, [31] = 162, [33] = 540, [37] = 334, [39] = 157, [41] = 341, [49] = 535, [52] = 414, [64] = 235, [65] = 518, [73] = 354, [79] = 261, [80] = 115 },
    [33] = { [26] = 177, [27] = 261, [28] = 154, [31] = 700, [32] = 434, [37] = 126, [79] = 597, [80] = 436 },
    [37] = { [26] = 282, [27] = 367, [28] = 273, [31] = 472, [32] = 308, [33] = 120, [39] = 464, [41] = 232, [49] = 433, [64] = 421, [73] = 387, [80] = 422 },
    [38] = { [22] = 178, [23] = 385, [25] = 344, [29] = 199, [30] = 382, [40] = 395, [42] = 196, [44] = 447, [48] = 590, [53] = 576, [55] = 416, [58] = 566, [61] = 474, [69] = 709, [72] = 326, [77] = 265, [79] = 417, [80] = 395 },
    [39] = { [27] = 772, [28] = 540, [31] = 177, [32] = 154, [33] = 692, [37] = 480, [41] = 354, [49] = 688, [52] = 566, [64] = 388, [65] = 670, [73] = 197, [79] = 104, [80] = 262 },
    [40] = { [22] = 304, [23] = 350, [25] = 301, [29] = 429, [30] = 87, [38] = 400, [42] = 200, [44] = 448, [48] = 532, [53] = 669, [55] = 222, [58] = 510, [61] = 439, [69] = 653, [72] = 233, [77] = 223, [79] = 108, [80] = 331 },
    [41] = { [26] = 468, [27] = 551, [28] = 499, [31] = 155, [32] = 314, [33] = 648, [37] = 227, [39] = 326, [49] = 619, [52] = 748, [73] = 159, [79] = 242, [80] = 429, [3242] = 807 },
    [42] = { [22] = 259, [23] = 406, [25] = 263, [29] = 400, [30] = 107, [38] = 201, [40] = 201, [44] = 432, [48] = 517, [55] = 421, [58] = 494, [61] = 426, [69] = 638, [72] = 132, [77] = 244, [79] = 222, [80] = 315 },
    [43] = { [2] = 429, [4] = 492, [5] = 527, [6] = 256, [7] = 176, [8] = 245, [12] = 531, [14] = 68, [16] = 75, [19] = 658, [45] = 591, [66] = 54, [67] = 164, [74] = 303, [3276] = 429 },
    [44] = { [22] = 257, [23] = 121, [25] = 172, [29] = 322, [30] = 357, [38] = 416, [42] = 423, [48] = 232, [53] = 131, [55] = 335, [58] = 253, [61] = 94, [69] = 264, [72] = 553, [77] = 263, [79] = 556, [80] = 223 },
    [45] = { [2] = 189, [4] = 183, [5] = 150, [6] = 382, [7] = 467, [8] = 482, [12] = 91, [16] = 576, [19] = 260, [43] = 673, [66] = 631, [67] = 687, [71] = 207, [74] = 455, [3276] = 281 },
    [48] = { [22] = 423, [23] = 259, [25] = 241, [29] = 390, [30] = 426, [38] = 533, [40] = 518, [42] = 493, [44] = 241, [53] = 190, [55] = 404, [58] = 471, [61] = 347, [69] = 166, [72] = 623, [77] = 331, [79] = 625, [80] = 292 },
    [49] = { [26] = 142, [27] = 226, [28] = 318, [31] = 701, [32] = 537, [33] = 323, [37] = 433, [39] = 896, [41] = 614, [52] = 131, [64] = 305, [65] = 61, [73] = 771, [79] = 798, [80] = 854 },
    [52] = { [26] = 262, [27] = 376, [28] = 327, [31] = 572, [32] = 408, [37] = 553, [39] = 564, [41] = 734, [49] = 122, [64] = 176, [65] = 122, [73] = 762, [79] = 668, [80] = 309, [3242] = 81 },
    [53] = { [22] = 529, [23] = 304, [25] = 307, [29] = 456, [30] = 491, [38] = 550, [40] = 584, [42] = 558, [44] = 135, [48] = 195, [55] = 470, [58] = 388, [61] = 228, [69] = 134, [72] = 688, [77] = 397, [79] = 691, [80] = 357 },
    [55] = { [22] = 224, [23] = 217, [25] = 162, [29] = 311, [30] = 309, [38] = 383, [40] = 222, [42] = 414, [44] = 316, [48] = 415, [53] = 445, [58] = 392, [61] = 306, [72] = 430, [77] = 252, [79] = 329, [80] = 214 },
    [56] = { [10] = 761, [11] = 782, [13] = 663, [17] = 498, [18] = 260, [20] = 189, [21] = 285, [68] = 774, [70] = 197, [75] = 341, [76] = 587, [3203] = 170 },
    [58] = { [22] = 410, [23] = 256, [25] = 228, [29] = 378, [30] = 412, [40] = 504, [44] = 256, [48] = 481, [53] = 384, [55] = 391, [61] = 167, [69] = 517, [77] = 318, [79] = 611, [80] = 279 },
    [61] = { [22] = 321, [23] = 96, [25] = 160, [29] = 310, [30] = 345, [38] = 453, [40] = 436, [42] = 412, [44] = 96, [48] = 327, [53] = 224, [55] = 323, [58] = 166, [69] = 356, [72] = 541, [77] = 250, [79] = 544, [80] = 212 },
    [64] = { [26] = 301, [27] = 384, [28] = 153, [32] = 241, [37] = 432, [39] = 391, [41] = 574, [49] = 301, [52] = 178, [65] = 283, [73] = 588, [79] = 494, [80] = 135 },
    [65] = { [26] = 188, [27] = 272, [28] = 363, [31] = 678, [32] = 515, [37] = 478, [39] = 671, [41] = 660, [49] = 67, [52] = 121, [64] = 282, [73] = 817, [79] = 776, [80] = 417 },
    [66] = { [2] = 432, [4] = 495, [5] = 423, [6] = 261, [7] = 193, [8] = 308, [12] = 481, [14] = 85, [16] = 138, [19] = 662, [43] = 66, [45] = 595, [67] = 147, [71] = 395, [74] = 309 },
    [67] = { [2] = 540, [4] = 604, [6] = 369, [7] = 333, [12] = 591, [14] = 226, [16] = 233, [19] = 770, [43] = 163, [45] = 704, [66] = 150, [71] = 503, [74] = 417 },
    [68] = { [10] = 294, [11] = 262, [13] = 301, [17] = 234, [18] = 884, [20] = 804, [21] = 492, [56] = 773, [70] = 578, [75] = 547, [76] = 141 },
    [69] = { [22] = 532, [23] = 395, [25] = 353, [29] = 502, [30] = 537, [38] = 645, [40] = 629, [42] = 604, [44] = 275, [48] = 157, [53] = 142, [55] = 515, [58] = 528, [61] = 369, [72] = 734, [77] = 443, [79] = 736, [80] = 404 },
    [70] = { [10] = 576, [11] = 597, [13] = 477, [17] = 361, [18] = 472, [20] = 401, [21] = 99, [56] = 213, [68] = 589, [75] = 72, [76] = 451, [3203] = 141 },
    [71] = { [2] = 151, [4] = 195, [5] = 64, [6] = 186, [7] = 270, [8] = 245, [12] = 121, [14] = 371, [16] = 378, [19] = 288, [43] = 436, [45] = 210, [66] = 435, [67] = 491, [74] = 104 },
    [72] = { [22] = 389, [23] = 535, [25] = 394, [29] = 529, [30] = 236, [38] = 330, [40] = 241, [42] = 129, [44] = 562, [48] = 648, [53] = 691, [55] = 425, [61] = 556, [69] = 768, [77] = 373, [79] = 97, [80] = 445 },
    [73] = { [27] = 726, [31] = 329, [32] = 342, [33] = 521, [37] = 402, [39] = 189, [41] = 175, [49] = 792, [52] = 755, [64] = 576, [65] = 831, [79] = 92, [80] = 450 },
    [74] = { [2] = 220, [6] = 94, [7] = 178, [8] = 152, [12] = 183, [14] = 279, [19] = 350, [43] = 343, [45] = 265, [66] = 342, [67] = 398, [71] = 96 },
    [75] = { [10] = 545, [11] = 566, [13] = 447, [17] = 331, [18] = 462, [20] = 382, [21] = 70, [56] = 350, [68] = 559, [70] = 77, [76] = 420 },
    [76] = { [10] = 257, [11] = 284, [13] = 159, [17] = 93, [18] = 743, [20] = 663, [21] = 351, [56] = 631, [68] = 139, [70] = 437, [75] = 407, [3203] = 418 },
    [77] = { [22] = 114, [23] = 221, [25] = 79, [29] = 229, [30] = 125, [38] = 273, [40] = 218, [42] = 248, [44] = 248, [48] = 333, [53] = 376, [55] = 242, [58] = 309, [61] = 242, [72] = 378, [79] = 325, [80] = 130 },
    [79] = { [22] = 416, [23] = 462, [25] = 392, [27] = 875, [28] = 856, [29] = 542, [30] = 200, [31] = 280, [32] = 257, [37] = 485, [38] = 513, [39] = 104, [40] = 113, [41] = 258, [42] = 312, [44] = 559, [48] = 645, [52] = 670, [53] = 689, [55] = 333, [58] = 622, [61] = 551, [64] = 492, [65] = 774, [69] = 766, [72] = 100, [73] = 94, [77] = 336 },
    [80] = { [22] = 250, [23] = 210, [25] = 69, [27] = 516, [28] = 284, [29] = 218, [30] = 252, [31] = 268, [32] = 106, [33] = 437, [37] = 439, [38] = 360, [39] = 261, [40] = 345, [41] = 446, [42] = 320, [44] = 236, [48] = 321, [49] = 432, [52] = 310, [53] = 366, [55] = 231, [58] = 299, [61] = 231, [64] = 132, [65] = 415, [72] = 450, [73] = 459, [77] = 158 },
    [559] = { [52] = 112, [53] = 117, [3242] = 37 },
    [3203] = { [11] = 582, [13] = 444, [17] = 328, [18] = 414, [20] = 342, [21] = 120, [56] = 154 },
    [3242] = { [52] = 75 },
    [3276] = { [2] = 243, [4] = 264, [5] = 131, [6] = 282, [7] = 324, [8] = 173, [12] = 191, [14] = 421, [16] = 335, [19] = 358 },
}

-- Ratchet and Marshal's Refuge take a different road for each faction.
local MEASURED_FACTION = {
    Alliance = {
        [79] = { [80] = 364 },
        [80] = { [79] = 366 },
    },
    Horde = {
        [79] = { [80] = 443 },
        [80] = { [79] = 452 },
    },
}

local function factionOf(fromNode, toNode, faction)
    if faction == "Alliance" or faction == "Horde" then
        return faction
    end
    local function side(node)
        local name = type(node) == "table" and node.faction
        if name == "Alliance" or name == "Horde" then
            return name
        end
        return nil
    end
    return side(fromNode) or side(toNode)
end

-- Wall-clock times this character (or any alt) timed in the air. Shared on
-- the account SavedVariables table so a corrected hop helps every character.
-- Faction buckets cover the dual Ratchet / Marshal roads; plain from→to
-- covers everything else. Learned times beat the shipped MEASURED tables.
local function learnedFlight(fromId, toId, faction)
    local root = JustLevelDB and JustLevelDB.flightTimes
    if type(root) ~= "table" then
        return nil
    end
    if faction == "Alliance" or faction == "Horde" then
        local side = root[faction]
        local row = type(side) == "table" and side[fromId]
        local seconds = row and tonumber(row[toId])
        if seconds and seconds > 0 then
            return seconds
        end
    end
    local row = root[fromId]
    if type(row) ~= "table" then
        return nil
    end
    local seconds = tonumber(row[toId])
    if seconds and seconds > 0 then
        return seconds
    end
    return nil
end

-- True when this pair has different Alliance / Horde roads (Ratchet ↔ Refuge).
local function factionTimed(fromId, toId)
    local side = MEASURED_FACTION.Alliance
    local row = side and side[fromId]
    if row and row[toId] then
        return true
    end
    side = MEASURED_FACTION.Horde
    row = side and side[fromId]
    return row and row[toId] and true or false
end

-- Persist a measured hop. Seconds are base taxi time (Frequent Flier already
-- unscaled). Faction buckets are only for the dual Ratchet / Marshal roads;
-- every other hop is a plain from→to. True when the stored value changed.
function JustLevelFlights.RememberTime(fromId, toId, seconds, faction)
    fromId = tonumber(fromId)
    toId = tonumber(toId)
    seconds = tonumber(seconds)
    if not fromId or not toId or fromId == toId or not seconds or seconds <= 0 then
        return false
    end
    seconds = math.floor(seconds + 0.5)
    JustLevelDB = JustLevelDB or {}
    if type(JustLevelDB.flightTimes) ~= "table" then
        JustLevelDB.flightTimes = {}
    end
    local root = JustLevelDB.flightTimes
    local bucket = root
    if (faction == "Alliance" or faction == "Horde") and factionTimed(fromId, toId) then
        if type(root[faction]) ~= "table" then
            root[faction] = {}
        end
        bucket = root[faction]
    end
    local row = bucket[fromId]
    if type(row) ~= "table" then
        row = {}
        bucket[fromId] = row
    end
    if row[toId] == seconds then
        return false
    end
    row[toId] = seconds
    return true
end

function JustLevelFlights.TimesSaved()
    local root = JustLevelDB and JustLevelDB.flightTimes
    if type(root) ~= "table" then
        return {}
    end
    return root
end

local function measuredFlight(fromId, toId, faction)
    fromId = tonumber(fromId)
    toId = tonumber(toId)
    if not fromId or not toId or fromId == toId then
        return nil
    end
    local learned = learnedFlight(fromId, toId, faction)
    if learned then
        return learned
    end
    if faction == "Alliance" or faction == "Horde" then
        local side = MEASURED_FACTION[faction]
        local row = side and side[fromId]
        local seconds = row and tonumber(row[toId])
        if seconds and seconds > 0 then
            return seconds
        end
    end
    local row = MEASURED_SECONDS[fromId]
    local seconds = row and tonumber(row[toId])
    if seconds and seconds > 0 then
        return seconds
    end
    return nil
end

-- Adventure legacy tree. Frequent Flier is one rank on node 110300
-- and makes the flight-path mount 20% faster.
local ADVENTURE_TREE = 1188
local FREQUENT_FLIER_NODE = 110300
local FREQUENT_FLIER_SPELL = 1225490
JustLevelFlights.FREQUENT_FLIER_SPEED = 1.2

local flierKnown

function JustLevelFlights.ForgetFrequentFlier()
    flierKnown = nil
end

-- Reread the perk. True when a character gained or lost it since the last read.
function JustLevelFlights.NoteFrequentFlier()
    local was = flierKnown
    flierKnown = nil
    local now = JustLevelFlights.FrequentFlier()
    return was ~= nil and was ~= now
end

local function rankActive(node)
    if type(node) ~= "table" then
        return nil
    end
    local rank = node.activeRank
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, rank)
        if not allowed or not readable then
            return nil
        end
    end
    local ok, value = pcall(function()
        return tonumber(rank)
    end)
    if not ok or value == nil then
        return nil
    end
    return value > 0
end

local function spellKnown(spellId)
    if C_SpellBook and type(C_SpellBook.IsSpellKnown) == "function" then
        local ok, known = pcall(C_SpellBook.IsSpellKnown, spellId)
        if ok then
            return known and true or false
        end
    end
    if type(IsPlayerSpell) == "function" then
        local ok, known = pcall(IsPlayerSpell, spellId)
        if ok then
            return known and true or false
        end
    end
    return nil
end

function JustLevelFlights.FrequentFlier()
    if flierKnown ~= nil then
        return flierKnown
    end
    local known
    if C_Traits and type(C_Traits.GetConfigIDByTreeID) == "function"
        and type(C_Traits.GetNodeInfo) == "function" then
        local tree = ADVENTURE_TREE
        if Constants and Constants.LegacyConsts and Constants.LegacyConsts.LEGACY_TREE_ADVENTURE_ID then
            tree = Constants.LegacyConsts.LEGACY_TREE_ADVENTURE_ID
        end
        local ok, configID = pcall(C_Traits.GetConfigIDByTreeID, tree)
        if ok and configID then
            local okNode, node = pcall(C_Traits.GetNodeInfo, configID, FREQUENT_FLIER_NODE)
            if okNode then
                known = rankActive(node)
            end
        end
    end
    if known == nil then
        known = spellKnown(FREQUENT_FLIER_SPELL)
    end
    if known == nil then
        return false
    end
    flierKnown = known and true or false
    return flierKnown
end

-- 1 while the gryphon flies at taxi speed. Frequent Flier divides the time
-- by its speed, so a 2:08 flight becomes the shorter ride.
function JustLevelFlights.FlightScale()
    if not JustLevelFlights.FrequentFlier() then
        return 1
    end
    local speed = JustLevelFlights.FREQUENT_FLIER_SPEED
    if type(speed) ~= "number" or speed <= 0 then
        return 1
    end
    return 1 / speed
end

local function scaleFlight(seconds)
    if not seconds or seconds <= 0 then
        return seconds
    end
    local scale = JustLevelFlights.FlightScale()
    if scale ~= 1 then
        seconds = seconds * scale
    end
    return seconds
end

function JustLevelFlights.FlightSeconds(fromNode, toNode, faction)
    local fromId = tonumber(fromNode and fromNode.id)
    local toId = tonumber(toNode and toNode.id)
    local side = factionOf(fromNode, toNode, faction)
    local seconds = measuredFlight(fromId, toId, side)
    if not seconds and fromId and toId and fromId ~= toId then
        local along = pointsBetween(fromId, toId)
        local yards = along and JustLevelFlights.PathYards(along)
        if yards and yards > 0 then
            seconds = yards / taxiSpeed()
        end
    end
    if not seconds then
        local yards = flightYards(fromNode, toNode)
        if not yards then
            return nil
        end
        seconds = yards / taxiSpeed()
    end
    return scaleFlight(seconds)
end

-- Seconds for the chain the taxi master sends. A stop in between is
-- longer than the straight line to the last roost.
function JustLevelFlights.RouteSeconds(route, faction)
    local ids = routeIds(route)
    if not ids then
        return nil
    end
    local total = 0
    for i = 1, #ids - 1 do
        local fromNode = BY_ID[ids[i]] or { id = ids[i] }
        local toNode = BY_ID[ids[i + 1]] or { id = ids[i + 1] }
        local hop = JustLevelFlights.FlightSeconds(fromNode, toNode, faction)
        if not hop or hop <= 0 then
            return nil
        end
        total = total + hop
    end
    return total
end

local function hopDepartLimit()
    local limit = JustLevelFlights.DEPART_YARDS
    if type(limit) ~= "number" or limit < 0 then
        return 400
    end
    return limit
end

-- True when this roost may be a Ready fly-to: learned in the per-character
-- taxi-open cache and not still marked DISTANT on the last open taxi map.
function JustLevelFlights.CanFlyTo(cache, id, name)
    id = tonumber(id)
    if id and JustLevelFlights.PinUndiscovered(id) then
        return false
    end
    return JustLevelFlights.Known(cache, id, name)
end

-- The hop to take from the roost the player is standing at.
-- Nil when no known path shortens the walk, or the roost is still a walk away.
-- An open taxi map is authoritative: DISTANT pins never become Ready fly steps
-- even when a stale known bit still lists them.
function JustLevelFlights.Hop(origin, steps, cache, faction, class)
    if faction ~= "Alliance" and faction ~= "Horde" then
        return nil
    end
    if type(origin) ~= "table" or type(origin.wx) ~= "number" or type(origin.wy) ~= "number" then
        return nil
    end
    local continent = JustLevelFlights.ContinentOf(origin.map, origin.continent)
    if continent == nil then
        return nil
    end
    if not mapsHydrated then
        JustLevelFlights.HydrateKnown()
    end
    local limit = hopDepartLimit()
    local observations = {}
    local depart
    local open = readOpenTaxi()
    if #open > 0 then
        -- Live taxi UI: only CURRENT / REACHABLE are flyable from here.
        local current
        local reachable = {}
        for i = 1, #open do
            local row = open[i]
            if type(row) == "table" then
                local kind = JustLevelFlights.NodeKind(row.kind, row.state)
                if kind == "CURRENT" and not current then
                    current = row
                elseif kind == "REACHABLE" then
                    local node = catalogNode(row)
                    if node and not JustLevelFlights.PinUndiscovered(node.id) then
                        reachable[#reachable + 1] = row
                    end
                end
            end
        end
        depart = catalogNode(current)
        if not depart then
            return nil
        end
        -- Forever map pin vs player spot (not catalog Era wx on the roost).
        local departYards = walkToRoost(origin, depart)
        if not departYards or departYards > limit then
            return nil
        end
        observations[1] = current
        for i = 1, #reachable do
            observations[#observations + 1] = reachable[i]
        end
    else
        local known = {}
        for i = 1, #NODES do
            local node = NODES[i]
            if node.continent == continent and factionOk(node, faction) and classOk(node, class)
                and JustLevelFlights.CanFlyTo(cache, node.id, node.name) then
                known[#known + 1] = node
            end
        end
        if #known == 0 then
            return nil
        end
        local departYards
        for i = 1, #known do
            local yards = walkToRoost(origin, known[i])
            if yards and (not departYards or yards < departYards) then
                depart = known[i]
                departYards = yards
            end
        end
        if not depart or not departYards or departYards > limit then
            return nil
        end
        for i = 1, #known do
            local node = known[i]
            observations[#observations + 1] = {
                id = node.id,
                name = node.name,
                kind = (node == depart) and "CURRENT" or "REACHABLE",
                slot = node.id,
            }
        end
    end
    local pick = JustLevelFlights.Suggest(observations, steps)
    if not pick then
        return nil
    end
    local dest = BY_ID[pick.id]
    if not dest or dest.id == depart.id then
        return nil
    end
    -- Closed-map hops must stay inside the learned cache; open-map REACHABLE
    -- already means the master will take you there.
    if #open == 0 and not JustLevelFlights.CanFlyTo(cache, dest.id, dest.name) then
        return nil
    end
    if JustLevelFlights.PinUndiscovered(dest.id) then
        return nil
    end
    local seconds = JustLevelFlights.FlightSeconds(depart, dest, faction)
    local place = placeTitle(dest.name)
    return {
        destId = dest.id,
        dest = place,
        origin = placeTitle(depart.name),
        seconds = seconds,
        clock = JustLevelFlights.Clock(seconds),
        title = "Fly to " .. place,
        reason = pick.title,
        faction = faction,
        departId = depart.id,
        departWx = depart.wx,
        departWy = depart.wy,
        continent = depart.continent,
        destName = dest.name,
    }
end

local notedHop
local ride
local rideSample = {}
local hopInfo = {}
local hopSampleAt = 0
local hopRow
local hopMode
local arriveAt
local takeHooked

function JustLevelFlights.Note(hop)
    if type(hop) == "table" then
        notedHop = hop
    else
        notedHop = nil
    end
end

-- The flight card the list last painted. Right-click Debug copies this hop.
function JustLevelFlights.Noted()
    local hop = notedHop
    if type(hop) ~= "table" then
        return nil
    end
    return {
        title = hop.title,
        origin = hop.origin,
        dest = hop.dest,
        destId = hop.destId,
        departId = hop.departId,
        seconds = hop.seconds,
        clock = hop.clock,
        reason = hop.reason,
        continent = hop.continent,
    }
end

-- Map pin for the roost to board from while the Ready fly card is up.
-- The quest-log step is still the destination; the arrow and pathing walk
-- to this master first. Nil once the taxi is in the air. Pass a hop to
-- resolve that card without the Ready mode gate (tests / callers).
function JustLevelFlights.BoardPlace(hop)
    if JustLevelFlights.OnTaxi() then
        return nil
    end
    if hopMode == "flying" or hopMode == "arrived" or arriveAt then
        return nil
    end
    local explicit = hop ~= nil
    hop = hop or notedHop
    if type(hop) ~= "table" then
        return nil
    end
    -- Noted alone is not enough: after landing the hop may linger until the
    -- next paint, and the arrow must not snap back to the old roost.
    if not explicit and hopMode ~= "ready" then
        return nil
    end
    local node = BY_ID[tonumber(hop.departId)]
    if not node or type(node.map) ~= "number"
        or type(node.x) ~= "number" or type(node.y) ~= "number" then
        return nil
    end
    -- EasyFind / pathing pin name is the land roost, not the board master.
    -- Coordinates stay on the depart roost so the walk leads to takeoff.
    local title = hop.title
    if type(title) ~= "string" or title == "" then
        local destName = hop.dest
        if type(destName) ~= "string" or destName == "" then
            local destNode = BY_ID[tonumber(hop.destId)]
            destName = destNode and placeTitle(destNode.name) or nil
        end
        if type(destName) == "string" and destName ~= "" then
            title = "Fly to " .. destName
        else
            title = hop.origin
            if type(title) ~= "string" or title == "" then
                title = placeTitle(node.name)
            end
        end
    end
    local place = {
        map = node.map,
        x = node.x,
        y = node.y,
        title = title,
        source = "flight",
        destMap = node.map,
        flightNode = node.id,
        -- JustLevel owns arrival UX; pathing addons that honor quietArrival
        -- skip their arrival sound when this pin is the stop.
        quietArrival = true,
    }
    if type(node.who) == "string" and node.who ~= "" then
        place.npcName = node.who
    end
    return place
end

local lastBoardKey = ""

-- Pathing still aimed at the destination until this runs. A Ready card
-- appearing or clearing changes the first stop.
local function syncBoardRoute()
    local board = JustLevelFlights.BoardPlace()
    local key = board and board.flightNode and tostring(board.flightNode) or ""
    if key == lastBoardKey then
        return
    end
    lastBoardKey = key
    if not JustLevel or JustLevel.retargeting or not JustLevel.Retarget then
        return
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if JustLevel and JustLevel.Retarget and not JustLevel.retargeting then
                JustLevel.Retarget()
            end
        end)
        return
    end
    JustLevel.Retarget()
end

function JustLevelFlights.ClearRide()
    ride = nil
    arriveAt = nil
    hopMode = nil
end

function JustLevelFlights.Takeoff(name, route)
    local dest = catalogNode({ name = name })
    local hop = notedHop
    local place = dest and placeTitle(dest.name)
    if type(place) ~= "string" or place == "" then
        place = type(name) == "string" and placeTitle(name) or "the flight"
    end
    local seconds = hop and hop.seconds
    local origin = hop and hop.origin
    local points
    local timed = false
    local side = hop and hop.faction
    local fromId = hop and tonumber(hop.departId) or nil
    local toId = dest and tonumber(dest.id) or nil
    if hop and hop.departId and dest then
        local along = JustLevelFlights.FlightSeconds({
            id = hop.departId,
            wx = hop.departWx,
            wy = hop.departWy,
            continent = hop.continent,
        }, dest, side)
        if along and along > 0 then
            seconds = along
        end
        points = JustLevelFlights.RoutePoints({ hop.departId, dest.id })
        timed = measuredFlight(hop.departId, dest.id, side) ~= nil
    elseif dest and hop and hop.destId ~= dest.id and type(hop.departWx) == "number" then
        seconds = JustLevelFlights.FlightSeconds({
            wx = hop.departWx,
            wy = hop.departWy,
            continent = hop.continent,
        }, dest, side)
        origin = hop.origin
    end
    if type(route) == "table" then
        local ids = routeIds(route)
        if ids then
            fromId = ids[1]
            toId = ids[#ids]
        end
        local measured = ids and measuredFlight(ids[1], ids[#ids], side)
        if measured then
            local along = JustLevelFlights.FlightSeconds(
                BY_ID[ids[1]] or { id = ids[1] },
                BY_ID[ids[#ids]] or { id = ids[#ids] },
                side
            )
            if along and along > 0 then
                seconds = along
            end
            timed = true
            points = JustLevelFlights.RoutePoints(route) or points
        else
            local along = JustLevelFlights.RouteSeconds(route, side)
            if along and along > 0 then
                seconds = along
                points = JustLevelFlights.RoutePoints(route) or points
            end
            timed = false
        end
    end
    if not toId and hop then
        toId = tonumber(hop.destId)
    end
    ride = {
        title = "Fly to " .. place,
        dest = place,
        origin = origin,
        reason = hop and hop.reason,
        seconds = tonumber(seconds) or 0,
        timed = timed,
        points = points,
        started = (GetTime and GetTime()) or 0,
        fromId = fromId,
        toId = toId,
        faction = side,
    }
    if type(points) == "table" then
        ride.verts = {}
        buildPathVerts(points, ride.verts)
    end
    arriveAt = nil
    return ride
end

-- When the gryphon lands, compare wall-clock seconds to the estimate used for
-- this ride. A mismatch writes the measured base time into flightTimes so the
-- next FlightSeconds / route score uses it. Frequent Flier rides are unscaled
-- before save. True when the cache changed.
function JustLevelFlights.CorrectMeasured(now)
    if type(ride) ~= "table" then
        return false
    end
    local fromId = tonumber(ride.fromId)
    local toId = tonumber(ride.toId)
    local started = tonumber(ride.started)
    if not now then
        now = (GetTime and GetTime()) or 0
    else
        now = tonumber(now) or 0
    end
    if not fromId or not toId or not started then
        return false
    end
    local elapsed = now - started
    -- A cancelled board or UI blip is not a flight.
    if elapsed < 15 then
        return false
    end
    elapsed = math.floor(elapsed + 0.5)
    local expected = math.floor((tonumber(ride.seconds) or 0) + 0.5)
    if expected > 0 and elapsed == expected then
        return false
    end
    local base = elapsed
    local scale = JustLevelFlights.FlightScale()
    if type(scale) == "number" and scale > 0 and scale ~= 1 then
        base = math.floor(elapsed / scale + 0.5)
    end
    return JustLevelFlights.RememberTime(fromId, toId, base, ride.faction)
end

local function airPosition()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition and C_Map.GetWorldPosFromMapPos) then
        return nil
    end
    local okMap, map = pcall(C_Map.GetBestMapForUnit, "player")
    if not okMap or not map then
        return nil
    end
    local okPos, pos = pcall(C_Map.GetPlayerMapPosition, map, "player")
    if not okPos or not pos then
        return nil
    end
    local okWorld, _, world = pcall(C_Map.GetWorldPosFromMapPos, map, pos)
    if not okWorld or type(world) ~= "table" then
        return nil
    end
    local x = tonumber(world.x or world[1])
    local y = tonumber(world.y or world[2])
    if not x or not y then
        return nil
    end
    return x, y
end

function JustLevelFlights.RideProgress(now)
    if type(ride) ~= "table" or type(ride.started) ~= "number" then
        return nil
    end
    now = tonumber(now) or 0
    local elapsed = now - ride.started
    if elapsed < 0 then
        elapsed = 0
    end
    local total = tonumber(ride.seconds) or 0
    local progress = 0
    if total > 0 then
        progress = elapsed / total
        if progress > 1 then
            progress = 1
        end
    end
    local remaining = 0
    if total > elapsed then
        remaining = total - elapsed
    end
    -- A timed hop keeps that clock. The line between these roosts is the
    -- shortcut through the mountain, so following it ends the bar in the air.
    -- Once the gryphon has left any other roost, the bar follows the path.
    -- A clock based on the straight line reaches the end too soon.
    if not ride.timed and type(ride.points) == "table" then
        if not ride.verts then
            ride.verts = {}
            buildPathVerts(ride.points, ride.verts)
        end
        local x, y = airPosition()
        if x then
            local _, along, pathYards, off = projectVerts(ride.verts, x, y)
            if along and pathYards and pathYards > 0 and off and off <= 250 then
                if not ride.along or along > ride.along then
                    ride.along = along
                    ride.pathYards = pathYards
                end
                if ride.along >= 40 then
                    ride.tracked = true
                end
            end
        end
        if ride.tracked and ride.pathYards and ride.pathYards > 0 and ride.along then
            progress = ride.along / ride.pathYards
            if progress < 0 then
                progress = 0
            elseif progress > 1 then
                progress = 1
            end
            if elapsed > 0.25 and progress > 0.02 and progress < 1 then
                remaining = elapsed * (1 - progress) / progress
            else
                remaining = (1 - progress) * total
            end
        end
    end
    rideSample.elapsed = elapsed
    rideSample.remaining = remaining
    rideSample.clock = JustLevelFlights.Clock(remaining)
    rideSample.progress = progress
    rideSample.total = total
    rideSample.ride = ride
    return rideSample
end

-- Pixel width of the fill on the flight card. The bar is inset four
-- pixels from each side. Zero hides the fill. It starts at the left
-- edge and reaches the right edge when the ride is over. Half the
-- flight is half of this width.
function JustLevelFlights.RideBarWidth(cardWidth, progress)
    cardWidth = tonumber(cardWidth) or 0
    progress = tonumber(progress) or 0
    if progress < 0 then
        progress = 0
    elseif progress > 1 then
        progress = 1
    end
    local span = cardWidth - 8
    if progress <= 0 or span < 16 then
        return 0
    end
    return span * progress
end

function JustLevelFlights.WatchTakeoff()
    if takeHooked or type(hooksecurefunc) ~= "function" or type(TakeTaxiNode) ~= "function" then
        return
    end
    takeHooked = true
    hooksecurefunc("TakeTaxiNode", function(slot)
        local name
        if TaxiNodeName then
            local ok, value = pcall(TaxiNodeName, slot)
            if ok and type(value) == "string" then
                name = value
            end
        end
        local route
        if C_TaxiMap and type(C_TaxiMap.GetTaxiRoute) == "function" then
            local okRoute, value = pcall(C_TaxiMap.GetTaxiRoute, slot)
            if okRoute and type(value) == "table" then
                route = value
            end
        end
        JustLevelFlights.Takeoff(name, route)
    end)
end

local function hopNow()
    return (GetTime and GetTime()) or 0
end

local function ensureHopRow(parent)
    if hopRow or not CreateFrame or not parent then
        return hopRow
    end
    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(36)
    row:EnableMouse(true)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta)
        if JustLevelUI and JustLevelUI.ScrollQuest then
            JustLevelUI.ScrollQuest(delta)
        end
    end)
    row.flash = row:CreateTexture(nil, "ARTWORK")
    row.flash:SetAllPoints()
    row.flash:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    row.flash:SetBlendMode("ADD")
    row.flash:SetVertexColor(0.65, 0.95, 0.82, 1)
    row.flash:SetAlpha(0)
    row.icon = row:CreateTexture(nil, "OVERLAY")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("CENTER", row, "LEFT", 16, 0)
    if JustLevelUI and JustLevelUI.TaskIconCoords then
        local left, right, top, bottom = JustLevelUI.TaskIconCoords(JustLevelUI.ICON_FLIGHT or 13)
        row.icon:SetTexture("Interface\\AddOns\\JustLevel\\JustLevelIcons")
        row.icon:SetTexCoord(left, right, top, bottom)
    end
    row.icon:SetVertexColor(1, 0.82, 0, 1)
    row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.title:SetJustifyH("LEFT")
    row.title:SetWordWrap(false)
    row.title:SetTextColor(1, 0.82, 0)
    row.origin = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.origin:SetJustifyH("LEFT")
    row.origin:SetWordWrap(false)
    row.origin:SetTextColor(0.62, 0.66, 0.72)
    row.status = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.status:SetJustifyH("RIGHT")
    row.status:SetTextColor(1, 0.82, 0)
    row.clockLabel = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.clockLabel:SetJustifyH("RIGHT")
    row.clockLabel:SetTextColor(0.62, 0.66, 0.72)
    row.clock = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.clock:SetJustifyH("RIGHT")
    row.clock:SetTextColor(1, 0.82, 0)
    -- Track is the full ride. The fill grows from its left edge to its right.
    row.track = row:CreateTexture(nil, "ARTWORK")
    row.track:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    row.track:SetVertexColor(0.35, 0.28, 0.10, 0.95)
    row.track:SetHeight(5)
    row.track:SetPoint("BOTTOMLEFT", 4, 4)
    row.track:SetPoint("BOTTOMRIGHT", -4, 4)
    row.track:Hide()
    row.bar = row:CreateTexture(nil, "ARTWORK")
    row.bar:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    row.bar:SetVertexColor(1, 0.82, 0, 1)
    row.bar:Hide()
    row.title:SetPoint("TOPLEFT", 32, -3)
    row.title:SetPoint("RIGHT", row.status, "LEFT", -8, 0)
    row.status:SetPoint("TOPRIGHT", -6, -3)
    row.clock:SetPoint("BOTTOMRIGHT", -6, 10)
    row.clockLabel:SetPoint("RIGHT", row.clock, "LEFT", -6, 0)
    row.origin:SetPoint("BOTTOMLEFT", 32, 10)
    row.origin:SetPoint("RIGHT", row.clockLabel, "LEFT", -8, 0)
    row:SetScript("OnEnter", function(self)
        if not GameTooltip or not self.tipTitle then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tipTitle, 1, 0.82, 0)
        if self.tip and GameTooltip.AddLine then
            for line in string.gmatch(self.tip, "[^\n]+") do
                GameTooltip:AddLine(line, 1, 1, 1, true)
            end
        end
        if GameTooltip.Show then
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function()
        if GameTooltip and GameTooltip.Hide then
            GameTooltip:Hide()
        end
    end)
    row:Hide()
    hopRow = row
    return row
end

local function paintHop(row, mode)
    if not row or not JustLevelUI or not JustLevelUI.Paint then
        return
    end
    if mode == "arrived" then
        row.justLevelBorder = { 0.31, 0.78, 0.58 }
        JustLevelUI.Paint(row, 0.07, 0.22, 0.17, 0.96)
        row.title:SetTextColor(0.55, 0.93, 0.75)
        row.status:SetTextColor(0.45, 0.93, 0.72)
        row.clock:SetTextColor(0.55, 0.93, 0.75)
        row.bar:SetVertexColor(0.2, 0.85, 0.55, 1)
        if row.track then
            row.track:SetVertexColor(0.08, 0.28, 0.18, 0.95)
        end
        return
    end
    row.justLevelBorder = { 0.78, 0.61, 0.24 }
    JustLevelUI.Paint(row, 0.07, 0.10, 0.18, 0.96)
    row.title:SetTextColor(1, 0.82, 0)
    row.status:SetTextColor(1, 0.82, 0)
    row.clock:SetTextColor(1, 0.82, 0)
    row.bar:SetVertexColor(1, 0.82, 0, 1)
    if row.track then
        row.track:SetVertexColor(0.35, 0.28, 0.10, 0.95)
    end
end

local function setLine(row, key, fs, text)
    text = text or ""
    if row[key] == text then
        return
    end
    row[key] = text
    fs:SetText(text)
end

local function placeHopBar(row, progress, active)
    if not row or not row.bar then
        return
    end
    if not active then
        row.lastFill = nil
        row.bar:Hide()
        if row.track then
            row.track:Hide()
        end
        return
    end
    if row.track then
        row.track:Show()
    end
    local span = 0
    if row.track and row.track.GetWidth then
        span = row.track:GetWidth() or 0
    end
    if span < 16 and row.GetWidth then
        span = (row:GetWidth() or 0) - 8
    end
    -- The right edge is this fraction of the track. SetWidth on a texture
    -- anchored to the track was reaching the end before the flight did.
    local fill = JustLevelFlights.RideBarWidth(span + 8, progress)
    local pixels = math.floor(fill + 0.5)
    if pixels <= 0 then
        if row.lastFill ~= 0 then
            row.bar:Hide()
            row.lastFill = 0
        end
        return
    end
    if row.lastFill == pixels and row.bar:IsShown() then
        return
    end
    row.lastFill = pixels
    row.bar:ClearAllPoints()
    row.bar:SetPoint("TOPLEFT", row.track, "TOPLEFT", 0, 0)
    row.bar:SetPoint("BOTTOMRIGHT", row.track, "BOTTOMLEFT", fill, 0)
    row.bar:Show()
end

local function fillHop(row, info)
    setLine(row, "titleText", row.title, info.title or "Fly")
    local origin = info.origin
    if type(origin) == "string" and origin ~= "" then
        setLine(row, "originText", row.origin, "from " .. origin)
    else
        setLine(row, "originText", row.origin, "")
    end
    setLine(row, "statusText", row.status, info.status or "")
    setLine(row, "labelText", row.clockLabel, info.label or "")
    setLine(row, "clockText", row.clock, info.clock or "")
    row.tipTitle = info.title
    local tip = info.origin and ("from " .. info.origin) or ""
    if type(info.reason) == "string" and info.reason ~= "" and info.reason ~= info.title then
        if tip ~= "" then
            tip = tip .. "\n" .. info.reason
        else
            tip = info.reason
        end
    end
    row.tip = tip ~= "" and tip or nil
    placeHopBar(row, info.progress, info.bar)
end

local function useHopInfo(title, origin, reason, status, label, clock, progress, bar)
    hopInfo.title = title
    hopInfo.origin = origin
    hopInfo.reason = reason
    hopInfo.status = status
    hopInfo.label = label
    hopInfo.clock = clock
    hopInfo.progress = progress
    hopInfo.bar = bar
    return hopInfo
end

local function showHopRow()
    if hopRow and not hopRow:IsShown() then
        hopRow:Show()
        if JustLevelUI and JustLevelUI.Relayout then
            JustLevelUI.Relayout()
        end
    end
end

local function hideHopRow()
    if not hopRow or not hopRow:IsShown() then
        hopMode = nil
        return
    end
    hopRow:Hide()
    hopRow:SetAlpha(1)
    if hopRow.flash then
        hopRow.flash:SetAlpha(0)
    end
    hopMode = nil
    if JustLevelUI and JustLevelUI.Relayout then
        JustLevelUI.Relayout()
    end
end

function JustLevelFlights.HopRow()
    return hopRow
end

function JustLevelFlights.ShowHop(parent, steps, origin, faction, class, cache)
    JustLevelFlights.WatchTakeoff()
    local row = ensureHopRow(parent)
    if not row then
        return false
    end
    -- A taxi already in the air keeps this card through guide switches and
    -- the landing blink. Rebuilding from the new guide's steps would hide
    -- the hop before it can arrive.
    if JustLevelFlights.OnTaxi() or hopMode == "flying" or arriveAt then
        if not ride and notedHop then
            JustLevelFlights.Takeoff(notedHop.destName or notedHop.dest)
        end
        if not ride and JustLevelFlights.OnTaxi() then
            ride = {
                title = "In flight",
                dest = "flight",
                seconds = 0,
                timed = false,
                started = (GetTime and GetTime()) or 0,
            }
        end
        if hopMode ~= "flying" and hopMode ~= "arrived" and not arriveAt then
            hopMode = "flying"
            paintHop(row, "flying")
        end
        -- In the air the arrow leaves the roost and follows the land step.
        syncBoardRoute()
        if not row:IsShown() then
            showHopRow()
        end
        if ride and hopMode == "flying" and not arriveAt then
            local progress = JustLevelFlights.RideProgress(hopNow())
            hopInfo.label = "Remaining"
            fillHop(row, useHopInfo(
                ride.title, ride.origin, ride.reason, "In flight", hopInfo.label,
                progress and progress.clock or "00:00",
                progress and progress.progress or 0,
                progress and (tonumber(progress.total) or 0) > 0
            ))
        end
        return true
    end
    local hop = JustLevelFlights.Hop(origin, steps, cache, faction, class)
    JustLevelFlights.Note(hop)
    if not hop then
        hopMode = nil
        hideHopRow()
        syncBoardRoute()
        return false
    end
    hopMode = "ready"
    arriveAt = nil
    paintHop(row, "ready")
    row:SetAlpha(1)
    if row.flash then
        row.flash:SetAlpha(0)
    end
    if row.icon then
        row.icon:SetAlpha(1)
    end
    row.iconGrounded = true
    fillHop(row, useHopInfo(hop.title, hop.origin, hop.reason, "Ready", "Duration", hop.clock, 0, nil))
    showHopRow()
    syncBoardRoute()
    return true
end

local function sampleDue(now)
    if now - hopSampleAt < 0.1 then
        return false
    end
    hopSampleAt = now
    return true
end

function JustLevelFlights.TickHop()
    local row = hopRow
    if not row or not row:IsShown() then
        return false
    end
    local now = hopNow()
    if arriveAt then
        local elapsed = now - arriveAt
        local sample = JustLevelUI and JustLevelUI.CompleteSample and JustLevelUI.CompleteSample(elapsed)
        if not sample then
            hideHopRow()
            JustLevelFlights.ClearRide()
            return false
        end
        if row.SetAlpha then
            row:SetAlpha(sample.alpha)
        end
        if row.flash then
            row.flash:SetAlpha(sample.blink or 0)
        end
        if sample.phase == "done" then
            hideHopRow()
            JustLevelFlights.ClearRide()
        end
        return true
    end
    if hopMode == "flying" then
        if row.icon and row.icon.SetAlpha then
            local pulse = 0.72 + 0.28 * math.abs(math.sin(now * 3))
            row.icon:SetAlpha(pulse)
        end
        if not sampleDue(now) then
            return true
        end
    elseif not sampleDue(now) then
        return true
    end
    if not JustLevelFlights.OnTaxi() then
        if hopMode == "flying" then
            JustLevelFlights.CorrectMeasured(now)
            arriveAt = now
            hopMode = "arrived"
            paintHop(row, "arrived")
            local progress = JustLevelFlights.RideProgress(now)
            local info = ride or {}
            hopInfo.label = "Remaining"
            fillHop(row, useHopInfo(
                info.title, info.origin, info.reason, "Arrived", hopInfo.label, "00:00", 1,
                progress and (tonumber(progress.total) or 0) > 0
            ))
        elseif row.icon and not row.iconGrounded then
            row.icon:SetAlpha(1)
            row.iconGrounded = true
        end
        return true
    end
    row.iconGrounded = nil
    if not ride and notedHop then
        JustLevelFlights.Takeoff(notedHop.destName or notedHop.dest)
    end
    if not ride then
        return false
    end
    local progress = JustLevelFlights.RideProgress(now)
    if hopMode ~= "flying" then
        hopMode = "flying"
        paintHop(row, "flying")
        syncBoardRoute()
    end
    hopInfo.label = "Remaining"
    fillHop(row, useHopInfo(
        ride.title, ride.origin, ride.reason, "In flight", hopInfo.label,
        progress and progress.clock or "00:00",
        progress and progress.progress or 0,
        progress and (tonumber(progress.total) or 0) > 0
    ))
    return true
end
