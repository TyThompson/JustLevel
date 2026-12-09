-- Flight paths for the leveling route.
-- The catalog is the Forever taxi table (node id, map pin, faction).
-- Which of those this character already knows is not in that table. Classic
-- only answers while a flight master is open, so that answer is cached per
-- character the moment the taxi map says so. Nothing is assumed before then.
-- A druid-only node (Nighthaven) stays off every other class.
-- While that map is open, the hop that shortens the walk to the next step
-- is marked. A taxi already in the air keeps the score from the ground.

JustLevelFlights = JustLevelFlights or {}

-- Extra walk, in seconds, still worth stopping for a flight path.
JustLevelFlights.DETOUR_SECONDS = 120
-- A flight has to save at least this much walking before the map marks it.
JustLevelFlights.SAVINGS_YARDS = 800
-- The quest-log card is the hop from the roost you are standing at.
JustLevelFlights.DEPART_YARDS = 400
-- Classic taxi speed, in yards per second, when a route has no measured time.
JustLevelFlights.TAXI_YARDS_PER_SECOND = 32
-- A node this close to the player is considered, even on another zone map.
-- The detour cap still drops a long round trip.
JustLevelFlights.NEAR_YARDS = 4000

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
        wx = node.wx,
        wy = node.wy,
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
    if type(origin) ~= "table" or type(origin.wx) ~= "number" or type(origin.wy) ~= "number" then
        return nil
    end
    if type(step.wx) ~= "number" or type(step.wy) ~= "number" then
        return nil
    end
    local dx = origin.wx - step.wx
    local dy = origin.wy - step.wy
    return math.sqrt(dx * dx + dy * dy)
end

-- Same zone as the player or the route, or a short walk from where they stand.
-- The other continent stays out. Without a continent, only a shared map counts,
-- so a raw world-yard coincidence cannot pull Kalimdor into the Eastern Kingdoms.
function JustLevelFlights.CloseEnough(steps, origin, path)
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
        elseif step.continent == continent and (sameMap or (yardsBetween(origin, step) or math.huge) <= JustLevelFlights.NEAR_YARDS) then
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

local function placeOf(step)
    if type(step) ~= "table" then
        return nil
    end
    local node = step.kind == "flight" and BY_ID[tonumber(step.flightNode)]
    if node then
        return { wx = node.wx, wy = node.wy, continent = node.continent, map = node.map }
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
    local step
    for i = 1, #(steps or {}) do
        local candidate = steps[i]
        if type(candidate) == "table" and not candidate.skipped
            and (candidate.map or candidate.flightNode) then
            if not (here and candidate.kind == "flight" and tonumber(candidate.flightNode) == here.id) then
                step = candidate
                break
            end
        end
    end
    if not step then
        return nil
    end
    local place = placeOf(step)
    if not place then
        return nil
    end
    local best, bestWalk
    for i = 1, #reachable do
        local walk = flightYards(reachable[i].node, place)
        if walk and (not bestWalk or walk < bestWalk) then
            best = reachable[i]
            bestWalk = walk
        end
    end
    if not best then
        return nil
    end
    local hereWalk = flightYards(here, place)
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

local function readOpenTaxi()
    local list = {}
    local seenSlot = {}
    if GetTaxiMapID and C_TaxiMap and type(C_TaxiMap.GetAllTaxiNodes) == "function" then
        local ok, map = pcall(GetTaxiMapID)
        if ok and map then
            local got, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, map)
            if got and type(nodes) == "table" then
                for i = 1, #nodes do
                    local node = nodes[i]
                    if type(node) == "table" then
                        local slot = tonumber(node.slotIndex)
                        local name
                        if slot and TaxiNodeName then
                            local named, value = pcall(TaxiNodeName, slot)
                            if named and type(value) == "string" then
                                name = value
                            end
                        end
                        if type(name) ~= "string" or name == "" then
                            name = node.name
                        end
                        local kind
                        if slot and TaxiNodeGetType then
                            local typed, value = pcall(TaxiNodeGetType, slot)
                            if typed and type(value) == "string" then
                                kind = value
                            end
                        end
                        list[#list + 1] = {
                            id = tonumber(node.nodeID),
                            name = name,
                            kind = JustLevelFlights.NodeKind(kind, node.state),
                            slot = slot,
                        }
                        if slot then
                            seenSlot[slot] = true
                        end
                    end
                end
            end
        end
    end
    if NumTaxiNodes and TaxiNodeName and TaxiNodeGetType then
        local ok, count = pcall(NumTaxiNodes)
        count = ok and tonumber(count) or 0
        for slot = 1, count do
            if not seenSlot[slot] then
                local named, name = pcall(TaxiNodeName, slot)
                local typed, kind = pcall(TaxiNodeGetType, slot)
                if named and type(name) == "string" then
                    list[#list + 1] = {
                        name = name,
                        kind = JustLevelFlights.NodeKind(typed and kind or nil, nil),
                        slot = slot,
                    }
                end
            end
        end
    end
    return list
end

-- Read the open taxi map and cache what this character knows. False when the
-- map said nothing new, or it was not actually open.
function JustLevelFlights.ObserveOpen()
    local seen = readOpenTaxi()
    if #seen == 0 then
        return false
    end
    local updated, changed = JustLevelFlights.Remember(JustLevelFlights.Saved(), seen)
    if changed then
        JustLevelFlights.Store(updated)
    end
    return changed
end

-- Unlearned flight paths near the player or the route. The leveling guide
-- splices these where the extra walk stays under DETOUR_SECONDS.
function JustLevelFlights.Detours(faction, class, origin, path)
    if faction ~= "Alliance" and faction ~= "Horde" then
        return {}
    end
    if IsInInstance then
        local ok, inside = pcall(IsInInstance)
        if ok and inside then
            return {}
        end
    end
    local unknown = JustLevelFlights.Unknown(faction, class, JustLevelFlights.Saved())
    return JustLevelFlights.CloseEnough(unknown, origin, path)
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

function JustLevelFlights.Clock(seconds)
    seconds = tonumber(seconds) or 0
    if seconds < 0 then
        seconds = 0
    end
    seconds = math.floor(seconds + 0.5)
    local mins = math.floor(seconds / 60)
    local secs = seconds - mins * 60
    return string.format("%02d:%02d", mins, secs)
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
        if fromId and toId and pathId ~= nil and index[fromId .. ":" .. toId] == nil then
            index[fromId .. ":" .. toId] = pathId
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
function JustLevelFlights.PathFraction(points, x, y)
    x, y = tonumber(x), tonumber(y)
    if not x or not y or type(points) ~= "table" then
        return nil
    end
    local verts = {}
    for i = 1, #points do
        local point = points[i]
        local vx = type(point) == "table" and tonumber(point.x) or nil
        local vy = type(point) == "table" and tonumber(point.y) or nil
        if vx and vy then
            local prev = verts[#verts]
            if not prev or (vx - prev.x) ^ 2 + (vy - prev.y) ^ 2 > 0.01 then
                verts[#verts + 1] = { x = vx, y = vy }
            end
        end
    end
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

local function pointsBetween(fromId, toId)
    local ids = loadPathIds()
    if not ids then
        return nil
    end
    pathPoints = pathPoints or {}
    local key = fromId .. ":" .. toId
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

-- Seconds in the air, timed on the gryphon. Taxi speed along the straight
-- line cuts through the mountain and finishes while the flight is still up.
-- Ironforge to Menethil Harbor is 2:08. Menethil Harbor back to Ironforge is 1:29.
local MEASURED_SECONDS = {
    [6] = { [7] = 128 },
    [7] = { [6] = 89 },
}

local function measuredFlight(fromId, toId)
    fromId = tonumber(fromId)
    toId = tonumber(toId)
    local row = fromId and MEASURED_SECONDS[fromId]
    local seconds = row and tonumber(row[toId])
    if seconds and seconds > 0 then
        return seconds
    end
    return nil
end

function JustLevelFlights.FlightSeconds(fromNode, toNode)
    local fromId = tonumber(fromNode and fromNode.id)
    local toId = tonumber(toNode and toNode.id)
    local measured = measuredFlight(fromId, toId)
    if measured then
        return measured
    end
    if fromId and toId and fromId ~= toId then
        local along = pointsBetween(fromId, toId)
        local yards = along and JustLevelFlights.PathYards(along)
        if yards and yards > 0 then
            return yards / taxiSpeed()
        end
    end
    local yards = flightYards(fromNode, toNode)
    if not yards then
        return nil
    end
    return yards / taxiSpeed()
end

-- Seconds for the chain the taxi master sends. A stop in between is
-- longer than the straight line to the last roost.
function JustLevelFlights.RouteSeconds(route)
    local ids = routeIds(route)
    if not ids then
        return nil
    end
    local total = 0
    for i = 1, #ids - 1 do
        local fromNode = BY_ID[ids[i]] or { id = ids[i] }
        local toNode = BY_ID[ids[i + 1]] or { id = ids[i + 1] }
        local hop = JustLevelFlights.FlightSeconds(fromNode, toNode)
        if not hop or hop <= 0 then
            return nil
        end
        total = total + hop
    end
    return total
end

-- The hop to take from the roost the player is standing at.
-- Nil when no known path shortens the walk, or the roost is still a walk away.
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
    local here = { wx = origin.wx, wy = origin.wy, continent = continent, map = origin.map }
    local known = {}
    for i = 1, #NODES do
        local node = NODES[i]
        if node.continent == continent and factionOk(node, faction) and classOk(node, class)
            and JustLevelFlights.Known(cache, node.id, node.name) then
            known[#known + 1] = node
        end
    end
    if #known == 0 then
        return nil
    end
    local depart, departYards
    for i = 1, #known do
        local yards = flightYards(here, known[i])
        if yards and (not departYards or yards < departYards) then
            depart = known[i]
            departYards = yards
        end
    end
    local limit = JustLevelFlights.DEPART_YARDS
    if type(limit) ~= "number" or limit < 0 then
        limit = 400
    end
    if not depart or not departYards or departYards > limit then
        return nil
    end
    local observations = {}
    for i = 1, #known do
        local node = known[i]
        observations[#observations + 1] = {
            id = node.id,
            name = node.name,
            kind = (node == depart) and "CURRENT" or "REACHABLE",
            slot = node.id,
        }
    end
    local pick = JustLevelFlights.Suggest(observations, steps)
    if not pick then
        return nil
    end
    local dest = BY_ID[pick.id]
    if not dest or dest.id == depart.id then
        return nil
    end
    local seconds = JustLevelFlights.FlightSeconds(depart, dest)
    local place = placeTitle(dest.name)
    return {
        destId = dest.id,
        dest = place,
        origin = placeTitle(depart.name),
        seconds = seconds,
        clock = JustLevelFlights.Clock(seconds),
        title = "Fly to " .. place,
        reason = pick.title,
        departId = depart.id,
        departWx = depart.wx,
        departWy = depart.wy,
        continent = depart.continent,
        destName = dest.name,
    }
end

local notedHop
local ride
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
    if hop and hop.departId and dest then
        local along = JustLevelFlights.FlightSeconds({
            id = hop.departId,
            wx = hop.departWx,
            wy = hop.departWy,
            continent = hop.continent,
        }, dest)
        if along and along > 0 then
            seconds = along
        end
        points = JustLevelFlights.RoutePoints({ hop.departId, dest.id })
        timed = measuredFlight(hop.departId, dest.id) ~= nil
    elseif dest and hop and hop.destId ~= dest.id and type(hop.departWx) == "number" then
        seconds = JustLevelFlights.FlightSeconds({
            wx = hop.departWx,
            wy = hop.departWy,
            continent = hop.continent,
        }, dest)
        origin = hop.origin
    end
    if type(route) == "table" then
        local ids = routeIds(route)
        local measured = ids and measuredFlight(ids[1], ids[#ids])
        if measured then
            seconds = measured
            timed = true
            points = JustLevelFlights.RoutePoints(route) or points
        else
            local along = JustLevelFlights.RouteSeconds(route)
            if along and along > 0 then
                seconds = along
                points = JustLevelFlights.RoutePoints(route) or points
            end
            timed = false
        end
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
    }
    arriveAt = nil
    return ride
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
        local x, y = airPosition()
        if x then
            local _, along, pathYards, off = JustLevelFlights.PathFraction(ride.points, x, y)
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
    return {
        elapsed = elapsed,
        remaining = remaining,
        clock = JustLevelFlights.Clock(remaining),
        progress = progress,
        total = total,
        ride = ride,
    }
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

local function placeHopBar(row, progress, active)
    if not row or not row.bar then
        return
    end
    if not active then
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
    if fill <= 0 then
        row.bar:Hide()
        return
    end
    row.bar:ClearAllPoints()
    row.bar:SetPoint("TOPLEFT", row.track, "TOPLEFT", 0, 0)
    row.bar:SetPoint("BOTTOMRIGHT", row.track, "BOTTOMLEFT", fill, 0)
    row.bar:Show()
end

local function fillHop(row, info)
    row.title:SetText(info.title or "Fly")
    local origin = info.origin
    if type(origin) == "string" and origin ~= "" then
        row.origin:SetText("from " .. origin)
    else
        row.origin:SetText("")
    end
    row.status:SetText(info.status or "")
    row.clockLabel:SetText(info.label or "")
    row.clock:SetText(info.clock or "")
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
    -- A taxi already in the air keeps this card through the landing blink.
    -- Rebuilding it from the ground would hide the hop before it can arrive.
    if ride and (JustLevelFlights.OnTaxi() or hopMode == "flying" or arriveAt) then
        if not row:IsShown() then
            showHopRow()
        end
        return true
    end
    local hop = JustLevelFlights.Hop(origin, steps, cache, faction, class)
    JustLevelFlights.Note(hop)
    if not hop then
        hideHopRow()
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
    fillHop(row, {
        title = hop.title,
        origin = hop.origin,
        reason = hop.reason,
        status = "Ready",
        label = "Duration",
        clock = hop.clock,
        progress = 0,
    })
    showHopRow()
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
    if not JustLevelFlights.OnTaxi() then
        if hopMode == "flying" then
            arriveAt = now
            hopMode = "arrived"
            paintHop(row, "arrived")
            local progress = JustLevelFlights.RideProgress(now)
            local info = ride or {}
            fillHop(row, {
                title = info.title,
                origin = info.origin,
                reason = info.reason,
                status = "Arrived",
                label = "Remaining",
                clock = "00:00",
                progress = 1,
                bar = progress and (tonumber(progress.total) or 0) > 0,
            })
        elseif row.icon then
            row.icon:SetAlpha(1)
        end
        return true
    end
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
    end
    if row.icon and row.icon.SetAlpha then
        local pulse = 0.72 + 0.28 * math.abs(math.sin(now * 3))
        row.icon:SetAlpha(pulse)
    end
    fillHop(row, {
        title = ride.title,
        origin = ride.origin,
        reason = ride.reason,
        status = "In flight",
        label = "Remaining",
        clock = progress and progress.clock or "00:00",
        progress = progress and progress.progress or 0,
        bar = progress and (tonumber(progress.total) or 0) > 0,
    })
    return true
end
