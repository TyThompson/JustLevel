-- Travel seconds for the route score.
-- The client map places a pin in the same world yards as the distance on the row.
-- HereBeDragons-2.0 places a pin the client does not know.
-- The number is seconds, so a known flight or an EasyFind boat can beat the walk.
-- A boat one way is not the boat back, so the cost of A to B can differ from B to A.

JustLevelTravel = JustLevelTravel or {}

-- Run speed when the character is standing still. A moving mount replaces it.
JustLevelTravel.RUN_YARDS_PER_SECOND = 7
-- Same-map hops at most this long are a walk. A flight or a boat cannot beat
-- them, and searching every ride was the town weave that never finished.
JustLevelTravel.SHORT_HOP_SECONDS = 45
-- No boat and no shared continent. A zeppelin-scale guess so open Kalimdor
-- (Barrens from Tirisfal) still beats a long same-continent flight such as
-- Undercity → Grom'gol for Westfall (~13 min). EasyFind edges replace this.
JustLevelTravel.CROSS_SECONDS = 600
-- Same-map guess when neither library nor the client can place the pin.
JustLevelTravel.SAME_MAP_SCALE = 600
-- Loading screen on a continent change, added once to a boat or zeppelin.
JustLevelTravel.LOAD_SECONDS = 10

local worldCache = {}

local BOAT_KINDS = {
    boat = true,
    zeppelin = true,
    ferry = true,
    skyship = true,
    tram = true,
}

function JustLevelTravel.Reset()
    worldCache = {}
end

-- Matrix scoring sets a should-stop while pricing one directed pair. A hop that
-- stops mid-flight or mid-boat leaves caches warm and does not write the cell.
function JustLevelTravel.BeginHopSlice(shouldStop)
    JustLevelTravel._hopShouldStop = shouldStop
    JustLevelTravel._hopYielded = false
end

function JustLevelTravel.EndHopSlice()
    JustLevelTravel._hopShouldStop = nil
    local yielded = JustLevelTravel._hopYielded == true
    JustLevelTravel._hopYielded = false
    return yielded
end

function JustLevelTravel.HopYielded()
    return JustLevelTravel._hopYielded == true
end

local function hopShouldStop()
    if JustLevelTravel._hopYielded then
        return true
    end
    -- Only while a matrix hop slice is open. PlanRoute and uncapped travel
    -- leave _hopShouldStop nil so nearest/yards caps do not truncate them.
    local fn = JustLevelTravel._hopShouldStop
    if type(fn) ~= "function" then
        return false
    end
    local ok, stop = pcall(fn)
    if ok and stop then
        JustLevelTravel._hopYielded = true
        return true
    end
    -- Work-unit caps (nearest, yards) stop a single cell from stacking two
    -- cold flight-master scans when the clock alone still lets them through.
    if JustLevelFilter and JustLevelFilter.SliceLoadOver and JustLevelFilter.SliceLoadOver() then
        JustLevelTravel._hopYielded = true
        return true
    end
    return false
end

local function noteHop(field, n)
    if JustLevelFilter and JustLevelFilter.NoteTickWork then
        JustLevelFilter.NoteTickWork(field, n)
    end
end

local function library(stub)
    if type(stub) ~= "table" then
        return nil
    end
    if type(stub.GetWorldCoordinatesFromZone) == "function" then
        return stub
    end
    return nil
end

-- LibStub is a table you can call. A bare function is the same lookup.
local function dragons()
    local stub = LibStub
    local lib
    if type(stub) == "table" and type(stub.GetLibrary) == "function" then
        local ok, value = pcall(stub.GetLibrary, stub, "HereBeDragons-2.0", true)
        if ok then
            lib = library(value)
        end
    end
    if not lib and (type(stub) == "function" or type(stub) == "table") then
        local ok, value = pcall(stub, "HereBeDragons-2.0", true)
        if ok then
            lib = library(value)
        end
    end
    return lib
end

-- 0 is Eastern Kingdoms and 1 is Kalimdor in the flight catalog and in
-- HereBeDragons. A client continent id stays as it is, so two pins on a
-- custom Forever map still match each other.
local function instanceOf(map, reported)
    if JustLevelFlights and JustLevelFlights.ContinentOf then
        local known = JustLevelFlights.ContinentOf(map, reported)
        if known == 0 or known == 1 then
            return known
        end
    end
    if reported == 0 or reported == 1 then
        return reported
    end
    return reported
end

local function cacheKey(map, x, y)
    return tostring(map)
        .. ":" .. tostring(math.floor((x or 0) * 1000 + 0.5))
        .. ":" .. tostring(math.floor((y or 0) * 1000 + 0.5))
end

local function fromDragons(map, x, y)
    local lib = dragons()
    if not lib then
        return nil
    end
    local ok, wx, wy, instance = pcall(lib.GetWorldCoordinatesFromZone, lib, x, y, map)
    if not ok or type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    return wx, wy, instance
end

local function fromMap(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not ok or type(world) ~= "table" then
        return nil
    end
    local wx, wy = world.x or world[1], world.y or world[2]
    if type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    return wx, wy, continent
end

-- World yards and the continent they belong to. Nil when the pin cannot be placed.
function JustLevelTravel.World(place, cachedOnly)
    if type(place) ~= "table" then
        return nil
    end
    local map = tonumber(place.map)
    if type(place.wx) == "number" and type(place.wy) == "number" then
        return place.wx, place.wy, instanceOf(map, place.continent or place.instance)
    end
    local x, y = tonumber(place.x), tonumber(place.y)
    if not map or not x or not y then
        return nil
    end
    local key = cacheKey(map, x, y)
    local cached = worldCache[key]
    if cached ~= nil then
        if cached == false then
            return nil
        end
        return cached.wx, cached.wy, cached.instance
    end
    if cachedOnly then
        return nil
    end
    -- The row distance is the client world. A classic pin from HereBeDragons can
    -- sit in a different world and send a new character across the zone.
    local wx, wy, instance = fromMap(map, x, y)
    if not wx then
        wx, wy, instance = fromDragons(map, x, y)
    end
    if not wx then
        worldCache[key] = false
        return nil
    end
    instance = instanceOf(map, instance)
    worldCache[key] = { wx = wx, wy = wy, instance = instance }
    return wx, wy, instance
end

-- Yards between two pins on the same continent. Nil across a continent gap.
function JustLevelTravel.Yards(from, to)
    local ax, ay, ai = JustLevelTravel.World(from)
    local bx, by, bi = JustLevelTravel.World(to)
    if not ax or not bx then
        return nil
    end
    if ai ~= nil and bi ~= nil and ai ~= bi then
        return nil
    end
    local dx, dy = ax - bx, ay - by
    return math.sqrt(dx * dx + dy * dy)
end

-- Order pickup stubs into the flesh budget (top 16). Same-continent work uses
-- measured yards. A continent gap uses CROSS_SECONDS as yards so Barrens stays
-- ahead of a 10k+ yard Eastern Kingdoms hop when no EasyFind boat is priced.
-- Unknown pins sort last so they do not crowd out placed work.
function JustLevelTravel.RankYards(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return 1e9
    end
    local yards = JustLevelTravel.Yards(origin, step)
    if type(yards) == "number" then
        return yards
    end
    local _, _, ai = JustLevelTravel.World(origin)
    local _, _, bi = JustLevelTravel.World(step)
    if ai ~= nil and bi ~= nil and ai ~= bi then
        local sec = tonumber(JustLevelTravel.CROSS_SECONDS) or 600
        local speed = tonumber(JustLevelTravel.RUN_YARDS_PER_SECOND) or 7
        if sec < 0 then
            sec = 0
        end
        if speed <= 0 then
            speed = 7
        end
        return sec * speed
    end
    if origin.map and step.map and origin.map == step.map
        and type(origin.x) == "number" and type(step.x) == "number" then
        local dx = origin.x - step.x
        local dy = (origin.y or 0) - (step.y or 0)
        local scale = tonumber(JustLevelTravel.SAME_MAP_SCALE) or 600
        return math.sqrt(dx * dx + dy * dy) * scale
    end
    return 1e9
end

local function speedIsFast(speed)
    return type(speed) == "number" and speed > 1
end

function JustLevelTravel.RunSpeed()
    local fallback = JustLevelTravel.RUN_YARDS_PER_SECOND
    if JustLevelFilter and type(JustLevelFilter.RUN_YARDS_PER_SECOND) == "number" then
        fallback = JustLevelFilter.RUN_YARDS_PER_SECOND
    end
    if type(GetUnitSpeed) ~= "function" then
        return fallback
    end
    local ok, speed = pcall(GetUnitSpeed, "player")
    if not ok then
        return fallback
    end
    -- GetUnitSpeed can return a secret number while this addon tainted the
    -- call. Comparing that number throws, and the throw kills the route score.
    -- A speed that cannot be read stays the standing run rate.
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, speed)
        if not allowed or not readable then
            return fallback
        end
    end
    local compared, fast = pcall(speedIsFast, speed)
    if compared and fast then
        return speed
    end
    return fallback
end

local function usableNodes(faction, class, known)
    if not (JustLevelFlights and JustLevelFlights.Nodes and JustLevelFlights.Known) then
        return {}
    end
    if type(known) ~= "table" then
        return {}
    end
    local canFly = JustLevelFlights.CanFlyTo or JustLevelFlights.Known
    local className = type(class) == "string" and class:upper() or nil
    local list = {}
    local nodes = JustLevelFlights.Nodes()
    for i = 1, #nodes do
        local node = nodes[i]
        local classOk = not node.class or node.class == className
        local factionOk = node.faction == "Both" or node.faction == faction
        if classOk and factionOk and canFly(known, node.id, node.name) then
            list[#list + 1] = node
        end
    end
    return list
end

local function nearestNode(place, nodes)
    local px, py, instance = JustLevelTravel.World(place)
    if not px then
        return nil
    end
    local best, bestYards
    for i = 1, #nodes do
        local node = nodes[i]
        if node.continent == instance and type(node.wx) == "number" and type(node.wy) == "number" then
            local dx, dy = px - node.wx, py - node.wy
            local yards = dx * dx + dy * dy
            if not bestYards or yards < bestYards then
                best, bestYards = node, yards
            end
        end
    end
    if not best then
        return nil
    end
    return best, math.sqrt(bestYards)
end

local function flightSeconds(from, to, nodes, speed, nearest, faction)
    if #nodes < 2 or not (JustLevelFlights and JustLevelFlights.FlightSeconds) then
        return nil
    end
    if hopShouldStop() then
        return nil
    end
    -- nearest() notes cold lookups and honors SLICE_NEAREST_CAP so one resume
    -- does not finish both depart and arrive scans inside the same cell.
    local depart, departYards = nearest(from)
    if hopShouldStop() then
        return nil
    end
    local arrive, arriveYards = nearest(to)
    if hopShouldStop() then
        return nil
    end
    if not depart or not arrive or depart.id == arrive.id then
        return nil
    end
    noteHop("flight", 1)
    local fly = JustLevelFlights.FlightSeconds(depart, arrive, faction)
    if type(fly) ~= "number" or fly < 0 then
        return nil
    end
    if speed <= 0 then
        speed = JustLevelTravel.RUN_YARDS_PER_SECOND
    end
    return (departYards / speed) + fly + (arriveYards / speed)
end

local function dockPlace(pin)
    if type(pin) ~= "table" or type(pin.wx) ~= "number" or type(pin.wy) ~= "number" then
        return nil
    end
    return {
        map = pin.m or pin.map,
        x = pin.x,
        y = pin.y,
        wx = pin.wx,
        wy = pin.wy,
        continent = pin.ci,
    }
end

local function boatEdges()
    local ns = EasyFind and EasyFind._ns
    local data = ns and ns.GPSData
    local edges = data and data.edges
    if type(edges) ~= "table" then
        return nil
    end
    return edges
end

local function raceOk(edge, race)
    local need = edge.race
    if type(need) ~= "string" or need == "" then
        return true
    end
    if type(race) ~= "string" then
        return false
    end
    return need:lower() == race:lower()
end

local function factionOk(edge, faction)
    local need = edge.faction
    if need == nil or need == "" or need == "Both" then
        return true
    end
    return need == faction
end

-- Walk to the dock, average wait, time aboard, and the walk on the far side.
-- Nil when EasyFind has no boat table, or no ride joins these two pins.
local function boatSeconds(from, to, faction, race, speed)
    local edges = boatEdges()
    if not edges then
        return nil
    end
    if speed <= 0 then
        speed = JustLevelTravel.RUN_YARDS_PER_SECOND
    end
    local best
    for i = 1, #edges do
        local edge = edges[i]
        if type(edge) == "table" and BOAT_KINDS[edge.kind] and type(edge.sec) == "number" and edge.sec >= 0
            and factionOk(edge, faction) and raceOk(edge, race) then
            local depart = dockPlace(edge.from)
            local arrive = dockPlace(edge.to)
            local toDock = depart and JustLevelTravel.Yards(from, depart)
            local fromDock = arrive and JustLevelTravel.Yards(arrive, to)
            if toDock and fromDock then
                local wait = tonumber(edge.wait) or 0
                if wait < 0 then
                    wait = 0
                end
                local total = (toDock / speed) + edge.sec + wait + (fromDock / speed)
                local departInstance = instanceOf(depart.map, depart.continent)
                local arriveInstance = instanceOf(arrive.map, arrive.continent)
                if departInstance ~= nil and arriveInstance ~= nil and departInstance ~= arriveInstance then
                    total = total + JustLevelTravel.LOAD_SECONDS
                end
                if not best or total < best then
                    best = total
                end
            end
        end
    end
    return best
end

local function sameMapSeconds(from, to)
    if type(from) ~= "table" or type(to) ~= "table" or not from.map or from.map ~= to.map then
        return nil
    end
    if type(from.x) ~= "number" or type(to.x) ~= "number" then
        return nil
    end
    local dx = from.x - to.x
    local dy = (from.y or 0) - (to.y or 0)
    return math.sqrt(dx * dx + dy * dy) * JustLevelTravel.SAME_MAP_SCALE
end

local function least(a, b)
    if type(a) ~= "number" then
        return b
    end
    if type(b) ~= "number" then
        return a
    end
    if a < b then
        return a
    end
    return b
end

-- One scoring pass. The flight masters this character knows are collected once.
function JustLevelTravel.Prepare(ctx)
    ctx = type(ctx) == "table" and ctx or {}
    local speed = tonumber(ctx.speed)
    if not speed or speed <= 1 then
        speed = JustLevelTravel.RunSpeed()
    end
    local nodes = usableNodes(ctx.faction, ctx.class, ctx.known)
    local nearestCache = {}
    local function nearest(place)
        if type(place) ~= "table" then
            return nil
        end
        local hit = nearestCache[place]
        if hit ~= nil then
            if hit == false then
                return nil
            end
            return hit.node, hit.yards
        end
        -- Yield before another cold World/scan. Cache hits stay free so a
        -- warmer resume can finish the pair and reach FlightSeconds.
        if hopShouldStop() then
            return nil
        end
        noteHop("nearest", 1)
        local node, yards = nearestNode(place, nodes)
        if not node then
            nearestCache[place] = false
            return nil
        end
        nearestCache[place] = { node = node, yards = yards }
        return node, yards
    end
    -- Boat edges and per-pin dock yards are reused across the travel matrix.
    -- Pricing every directed pair used to walk EasyFind's full edge list and
    -- call Yards twice per edge, which blew past the 4 ms frame budget while
    -- the matrix was still filling. Dock yards fill lazily so a mid-hop yield
    -- can stop after a few World reads and retry with warm cache next frame.
    local readyEdges
    local boatFloor
    local dockYardsFrom = {}
    local dockYardsTo = {}
    local boatCache = {}
    local flightCache = {}
    local function edgesReady()
        if readyEdges then
            return readyEdges
        end
        readyEdges = {}
        local edges = boatEdges()
        if not edges then
            return readyEdges
        end
        local faction, race = ctx.faction, ctx.race
        local floor
        for i = 1, #edges do
            local edge = edges[i]
            if type(edge) == "table" and BOAT_KINDS[edge.kind] and type(edge.sec) == "number" and edge.sec >= 0
                and factionOk(edge, faction) and raceOk(edge, race) then
                local depart = dockPlace(edge.from)
                local arrive = dockPlace(edge.to)
                if depart and arrive then
                    local wait = tonumber(edge.wait) or 0
                    if wait < 0 then
                        wait = 0
                    end
                    local departInstance = instanceOf(depart.map, depart.continent)
                    local arriveInstance = instanceOf(arrive.map, arrive.continent)
                    local load = 0
                    if departInstance ~= nil and arriveInstance ~= nil and departInstance ~= arriveInstance then
                        load = JustLevelTravel.LOAD_SECONDS
                    end
                    local sec = edge.sec + wait + load
                    readyEdges[#readyEdges + 1] = {
                        depart = depart,
                        arrive = arrive,
                        sec = sec,
                    }
                    if not floor or sec < floor then
                        floor = sec
                    end
                end
            end
        end
        boatFloor = floor
        return readyEdges
    end
    local function yardFromDock(place, index, list)
        local row = dockYardsFrom[place]
        if not row then
            row = {}
            dockYardsFrom[place] = row
        end
        local hit = row[index]
        if hit ~= nil then
            if hit == false then
                return nil
            end
            return hit
        end
        noteHop("yards", 1)
        local yards = JustLevelTravel.Yards(place, list[index].depart)
        row[index] = yards or false
        return yards
    end
    local function yardToDock(place, index, list)
        local row = dockYardsTo[place]
        if not row then
            row = {}
            dockYardsTo[place] = row
        end
        local hit = row[index]
        if hit ~= nil then
            if hit == false then
                return nil
            end
            return hit
        end
        noteHop("yards", 1)
        local yards = JustLevelTravel.Yards(list[index].arrive, place)
        row[index] = yards or false
        return yards
    end
    local function boatCached(from, to, rival)
        local row = boatCache[from]
        if row then
            local hit = row[to]
            if hit ~= nil then
                if hit == false then
                    return nil
                end
                return hit
            end
        else
            row = {}
            boatCache[from] = row
        end
        noteHop("boat", 1)
        local list = edgesReady()
        if hopShouldStop() then
            return nil
        end
        if #list == 0 or speed <= 0 then
            row[to] = false
            return nil
        end
        -- Walk to a dock is never negative, so a known foot/flight rival below
        -- the cheapest boat-seconds floor cannot lose to any edge.
        if type(rival) == "number" and type(boatFloor) == "number" and rival < boatFloor then
            row[to] = false
            return nil
        end
        local best
        for i = 1, #list do
            if hopShouldStop() then
                return nil
            end
            local toDock = yardFromDock(from, i, list)
            if hopShouldStop() then
                return nil
            end
            local fromDock = yardToDock(to, i, list)
            if toDock and fromDock then
                local total = (toDock / speed) + list[i].sec + (fromDock / speed)
                if not best or total < best then
                    best = total
                end
            end
        end
        row[to] = best or false
        return best
    end
    local function flightCached(from, to)
        local row = flightCache[from]
        if row then
            local hit = row[to]
            if hit ~= nil then
                if hit == false then
                    return nil
                end
                return hit
            end
        else
            row = {}
            flightCache[from] = row
        end
        local flown = flightSeconds(from, to, nodes, speed, nearest, ctx.faction)
        if hopShouldStop() then
            return nil
        end
        row[to] = flown or false
        return flown
    end
    -- A matrix probe may use the normal short-walk answer, but must never
    -- start a world conversion, flight search or boat scan.
    return function(from, to, cachedWalkOnly)
        if type(from) ~= "table" or type(to) ~= "table" then
            return nil
        end
        local ax, ay, ai = JustLevelTravel.World(from, cachedWalkOnly)
        local bx, by, bi = JustLevelTravel.World(to, cachedWalkOnly)
        if hopShouldStop() then
            return nil
        end
        local sameLand = ax and bx and (ai == nil or bi == nil or ai == bi)
        local ground
        if sameLand then
            local dx, dy = ax - bx, ay - by
            ground = math.sqrt(dx * dx + dy * dy) / speed
        end
        -- Across a city square the walk is the answer. Flight masters and
        -- boat edges stay out of that pair, or weaving the quests around
        -- the inn spends the frame budget on rides that cannot win.
        local shortHop = JustLevelTravel.SHORT_HOP_SECONDS or 45
        if from.map and to.map and from.map == to.map and type(ground) == "number" and ground <= shortHop then
            return ground
        end
        if cachedWalkOnly then
            return nil
        end
        local flown
        if sameLand then
            if hopShouldStop() then
                return nil
            end
            flown = flightCached(from, to)
            if hopShouldStop() then
                return nil
            end
        end
        -- Same-map pins stay on foot or flight. Boats leave the zone, and
        -- scanning every EasyFind edge for those pairs was matrix dead weight.
        -- Yield after flight before another boat scan so one cross-zone cell
        -- can stop mid-hop under the frame budget.
        local sailed
        local wantBoat = not (from.map and to.map and from.map == to.map)
        if wantBoat then
            if hopShouldStop() then
                return nil
            end
            sailed = boatCached(from, to, least(ground, flown))
            if hopShouldStop() then
                return nil
            end
        end
        if ax and bx and ai ~= nil and bi ~= nil and ai ~= bi then
            if sailed then
                return sailed
            end
            return JustLevelTravel.CROSS_SECONDS
        end
        local best = least(ground, least(flown, sailed))
        if type(best) == "number" then
            return best
        end
        local flat = sameMapSeconds(from, to)
        if flat then
            return flat
        end
        if JustLevelProfessions and JustLevelProfessions.LandSeconds then
            local hop = JustLevelProfessions.LandSeconds(from, to)
            if type(hop) == "number" and hop >= 0 then
                return hop
            end
        end
        if from.map and to.map and from.map ~= to.map then
            return 1500
        end
        return nil
    end
end

function JustLevelTravel.Seconds(from, to, ctx)
    return JustLevelTravel.Prepare(ctx)(from, to)
end

-- Forever transports named in the 1.60.1 game files (thott.bot topic:travel,
-- build 1.60.1.71542). Scoring still prefers EasyFind edges when that addon
-- is loaded. Guide ride steps use these when EasyFind has no boat table, so
-- a continent hop still names the dock.
-- Dock pins sit on the nearby flight-master catalog coords.
local function dock(map, x, y, wx, wy, continent, name)
    return { m = map, map = map, x = x, y = y, wx = wx, wy = wy, ci = continent, name = name }
end

local RATCHET_DOCK = dock(1413, 0.6312, 0.3711, -894.6, -3773.0, 1, "Ratchet")
local BOOTY_DOCK = dock(1434, 0.2682, 0.7700, -14444.3, 509.6, 0, "Booty Bay")
local MENETHIL_DOCK = dock(1437, 0.0952, 0.5966, -3792.3, -783.3, 0, "Menethil Harbor")
local AUBERDINE_DOCK = dock(1439, 0.3640, 0.4562, 6341.4, 557.7, 1, "Auberdine")
local GROMMGOL_DOCK = dock(1434, 0.3251, 0.2928, -12414.2, 146.3, 0, "Grom'gol")
local ORG_DOCK = dock(1454, 0.4528, 0.6375, 1677.6, -4315.7, 1, "Orgrimmar")
-- Undercity tower is Tirisfal 60.7, 58.9 (Zapetta). Orgrimmar tower for that
-- zeppelin is Durotar 50.8, 13.5 (Frezza). World yards sit on the nearby
-- flight-master catalog pins, same as the other builtin docks.
-- Community data, thott.bot, updated 2026-12-15. Game files name the route
-- Orgrimmar Zepplins (topic:travel, build 1.60.1.71542).
local UC_ZEPPELIN_DOCK = dock(1420, 0.607, 0.589, 1568.6, 268.0, 0, "Undercity")
local ORG_UC_ZEPPELIN_DOCK = dock(1411, 0.508, 0.135, 1677.6, -4315.7, 1, "Orgrimmar")
local FEATHER_DOCK = dock(1444, 0.3026, 0.4332, -4373.8, 3338.6, 1, "Feathermoon")
local FERALAS_DOCK = dock(1444, 0.8946, 0.4587, -4491.9, -775.9, 1, "Feralas")
local RUTTHERAN_DOCK = dock(1438, 0.5840, 0.9393, 8643.6, 841.0, 1, "Rut'theran Village")

local BUILTIN_RIDES = {
    { kind = "boat", faction = "Both", sec = 60, wait = 20, from = RATCHET_DOCK, to = BOOTY_DOCK },
    { kind = "boat", faction = "Both", sec = 60, wait = 20, from = BOOTY_DOCK, to = RATCHET_DOCK },
    { kind = "boat", faction = "Alliance", sec = 70, wait = 20, from = MENETHIL_DOCK, to = AUBERDINE_DOCK },
    { kind = "boat", faction = "Alliance", sec = 70, wait = 20, from = AUBERDINE_DOCK, to = MENETHIL_DOCK },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = GROMMGOL_DOCK, to = ORG_DOCK },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = ORG_DOCK, to = GROMMGOL_DOCK },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = UC_ZEPPELIN_DOCK, to = ORG_UC_ZEPPELIN_DOCK },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = ORG_UC_ZEPPELIN_DOCK, to = UC_ZEPPELIN_DOCK },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = FEATHER_DOCK, to = FERALAS_DOCK },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = FERALAS_DOCK, to = FEATHER_DOCK },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = RUTTHERAN_DOCK, to = AUBERDINE_DOCK },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = AUBERDINE_DOCK, to = RUTTHERAN_DOCK },
}

function JustLevelTravel.BuiltinRides()
    return BUILTIN_RIDES
end

local function rideEdges()
    local live = boatEdges()
    if not live then
        return BUILTIN_RIDES
    end
    -- EasyFind can be loaded without the Undercity zeppelin. Keep the builtin
    -- docks so a Horde hop from Tirisfal still names that tower.
    local merged = {}
    for i = 1, #live do
        merged[#merged + 1] = live[i]
    end
    for i = 1, #BUILTIN_RIDES do
        merged[#merged + 1] = BUILTIN_RIDES[i]
    end
    return merged
end

local function rideSpeed(ctx)
    local speed = ctx and tonumber(ctx.speed)
    if not speed or speed <= 1 then
        speed = JustLevelTravel.RunSpeed and JustLevelTravel.RunSpeed() or JustLevelTravel.RUN_YARDS_PER_SECOND
    end
    if not speed or speed <= 1 then
        speed = JustLevelTravel.RUN_YARDS_PER_SECOND
    end
    return speed
end

local function walkSecondsBetween(from, to, speed)
    local yards = JustLevelTravel.Yards(from, to)
    if type(yards) ~= "number" then
        return nil
    end
    return yards / speed, yards
end

local function knownRideNodes(ctx)
    if not (JustLevelFlights and JustLevelFlights.Nodes and JustLevelFlights.CanFlyTo) then
        return {}
    end
    local known = ctx and ctx.known
    if type(known) ~= "table" then
        return {}
    end
    local faction = ctx and ctx.faction
    local className = ctx and type(ctx.class) == "string" and ctx.class:upper() or nil
    local list = {}
    local nodes = JustLevelFlights.Nodes()
    for i = 1, #nodes do
        local node = nodes[i]
        local classOk = not node.class or node.class == className
        local factionOk = node.faction == "Both" or node.faction == faction
        if classOk and factionOk and JustLevelFlights.CanFlyTo(known, node.id, node.name) then
            list[#list + 1] = node
        end
    end
    return list
end

local function nearestRideNode(place, nodes)
    local px, py, instance = JustLevelTravel.World(place)
    if not px then
        return nil
    end
    local best, bestYards
    for i = 1, #nodes do
        local node = nodes[i]
        if node.continent == instance and type(node.wx) == "number" and type(node.wy) == "number" then
            local dx, dy = px - node.wx, py - node.wy
            local yards = math.sqrt(dx * dx + dy * dy)
            if not bestYards or yards < bestYards then
                best = node
                bestYards = yards
            end
        end
    end
    return best, bestYards
end

local function nodePin(node)
    if type(node) ~= "table" then
        return nil
    end
    return {
        map = node.map,
        x = node.x,
        y = node.y,
        wx = node.wx,
        wy = node.wy,
        continent = node.continent,
        name = node.name,
        who = node.who,
        id = node.id,
    }
end

local function placeTitleShort(name)
    if type(name) ~= "string" or name == "" then
        return "there"
    end
    local short = name:match("^([^,]+)")
    if short then
        short = short:match("^%s*(.-)%s*$")
    end
    if short and short ~= "" then
        return short
    end
    return name
end

-- Walk, or a known flight on this continent, whichever is quicker.
-- `leg` is the first ride of that cheaper path, or nil when walking wins.
local function landPlan(from, to, nodes, speed, faction)
    local walk, walkYards = walkSecondsBetween(from, to, speed)
    local best = walk
    local leg
    if #nodes >= 2 and JustLevelFlights and JustLevelFlights.FlightSeconds then
        local depart, departYards = nearestRideNode(from, nodes)
        local arrive, arriveYards = nearestRideNode(to, nodes)
        if depart and arrive and depart.id ~= arrive.id and departYards and arriveYards then
            local fly = JustLevelFlights.FlightSeconds(depart, arrive, faction)
            if type(fly) == "number" and fly >= 0 then
                local flown = (departYards / speed) + fly + (arriveYards / speed)
                if not best or flown < best then
                    best = flown
                    local fromInstance = select(3, JustLevelTravel.World(from))
                    local toInstance = select(3, JustLevelTravel.World(to))
                    if fromInstance == nil or toInstance == nil or fromInstance == toInstance then
                        leg = {
                            kind = "flight",
                            depart = nodePin(depart),
                            arrive = nodePin(arrive),
                            seconds = fly,
                            walkYards = walkYards,
                        }
                    end
                end
            end
        end
    end
    return best, leg, walk, walkYards
end

local function savingsSeconds()
    local yards = JustLevelFlights and JustLevelFlights.SAVINGS_YARDS or 800
    local speed = JustLevelTravel.RUN_YARDS_PER_SECOND or 7
    return yards / speed
end

local function nameDock(pin, edgePin)
    if type(pin) == "table" and type(edgePin) == "table" and type(edgePin.name) == "string" then
        pin.name = edgePin.name
    end
    return pin
end

local function boatLeg(edge, depart, arrive, walkYards)
    local kind = edge.kind
    if kind == "ferry" or kind == "skyship" or kind == "tram" then
        kind = "boat"
    end
    local wait = tonumber(edge.wait) or 0
    if wait < 0 then
        wait = 0
    end
    local load = 0
    local departInstance = instanceOf(depart.map, depart.continent)
    local arriveInstance = instanceOf(arrive.map, arrive.continent)
    if departInstance ~= nil and arriveInstance ~= nil and departInstance ~= arriveInstance then
        load = JustLevelTravel.LOAD_SECONDS
    end
    return {
        kind = kind,
        depart = depart,
        arrive = arrive,
        seconds = edge.sec + wait + load,
        walkYards = walkYards,
    }, wait, load
end

local function stampRide(leg, best, walk)
    if type(leg) ~= "table" then
        return nil
    end
    leg.secondsTotal = best
    leg.walkSeconds = walk
    leg.titleDest = placeTitleShort(leg.arrive and (leg.arrive.name or leg.arrive.who))
    leg.titleFrom = placeTitleShort(leg.depart and leg.depart.name)
    return leg
end

-- A ride is finished when the player is already at its landing, or closer to
-- that landing than to the place they would board. A stale Undercity arrival
-- must not keep "Fly to Undercity" after the taxi lands.
local function rideFinished(origin, leg, walkYards)
    if type(leg) ~= "table" or type(leg.arrive) ~= "table" then
        return false
    end
    local landYards = JustLevelTravel.Yards(origin, leg.arrive)
    local departYards = leg.depart and JustLevelTravel.Yards(origin, leg.depart)
    local near = JustLevelFlights and JustLevelFlights.DEPART_YARDS or 400
    if type(landYards) == "number" and landYards <= near then
        return true
    end
    -- Undercity is its own map. Standing in the city after the taxi is the
    -- arrival, even when the flight master is more than a short walk away.
    if origin.map and leg.arrive.map and origin.map == leg.arrive.map
        and (not leg.depart or origin.map ~= leg.depart.map) then
        return true
    end
    if leg.kind ~= "flight" and type(landYards) == "number" and type(departYards) == "number"
        and landYards + 50 < departYards then
        return true
    end
    -- A zeppelin landing is the far continent, even when the tower map is not
    -- the city map the player is standing on.
    if leg.kind ~= "flight" then
        local originInstance = instanceOf(origin.map, origin.continent)
        local departInstance = leg.depart and instanceOf(leg.depart.map, leg.depart.continent)
        local arriveInstance = instanceOf(leg.arrive.map, leg.arrive.continent)
        if originInstance ~= nil and departInstance ~= nil and arriveInstance ~= nil
            and originInstance == arriveInstance and originInstance ~= departInstance then
            return true
        end
    end
    if leg.kind ~= "flight" and type(landYards) == "number" and type(walkYards) == "number"
        and landYards + 50 >= walkYards then
        return true
    end
    return false
end

-- Ordered rides of the cheapest trip from origin to dest.
-- A continent hop can be a flight to the dock, then the boat or zeppelin,
-- then a flight on the far side. Finished rides are omitted.
function JustLevelTravel.SuggestRides(origin, dest, ctx)
    ctx = type(ctx) == "table" and ctx or {}
    if type(origin) ~= "table" or type(dest) ~= "table" then
        return nil
    end
    if dest.insideDungeon or dest.ride then
        return nil
    end
    local speed = rideSpeed(ctx)
    local faction = ctx.faction
    local nodes = knownRideNodes(ctx)
    local land, landLeg, walk, walkYards = landPlan(origin, dest, nodes, speed, faction)
    local best = land
    local legs = {}
    if landLeg then
        legs[1] = landLeg
    end
    local edges = rideEdges()
    local ox, oy, oi = JustLevelTravel.World(origin)
    local dx, dy, di = JustLevelTravel.World(dest)
    if ox and dx and type(edges) == "table" then
        for i = 1, #edges do
            local edge = edges[i]
            if type(edge) == "table" and BOAT_KINDS[edge.kind] and type(edge.sec) == "number" and edge.sec >= 0
                and factionOk(edge, faction) and raceOk(edge, ctx.race) then
                local depart = nameDock(dockPlace(edge.from), edge.from)
                local arrive = nameDock(dockPlace(edge.to), edge.to)
                if depart and arrive then
                    local toDock, toLeg = landPlan(origin, depart, nodes, speed, faction)
                    local fromDock, fromLeg = landPlan(arrive, dest, nodes, speed, faction)
                    if type(toDock) == "number" and type(fromDock) == "number" then
                        local ride, wait, load = boatLeg(edge, depart, arrive, walkYards)
                        local total = toDock + edge.sec + wait + load + fromDock
                        if not best or total < best then
                            best = total
                            legs = {}
                            if toLeg then
                                legs[#legs + 1] = toLeg
                            end
                            legs[#legs + 1] = ride
                            if fromLeg then
                                legs[#legs + 1] = fromLeg
                            end
                        end
                    end
                end
            end
        end
    end
    if not legs[1] then
        return nil
    end
    local save = savingsSeconds()
    if type(walk) == "number" and type(best) == "number" and (walk - best) < save then
        return nil
    end
    if type(walkYards) == "number" and walkYards < (JustLevelFlights and JustLevelFlights.SAVINGS_YARDS or 800)
        and oi ~= nil and di ~= nil and oi == di then
        return nil
    end
    local kept = {}
    for i = 1, #legs do
        local leg = legs[i]
        if not rideFinished(origin, leg, walkYards) then
            kept[#kept + 1] = stampRide(leg, best, walk)
        end
    end
    if not kept[1] then
        return nil
    end
    return kept
end

-- First remaining ride of that trip. Nil when walking is already the way.
function JustLevelTravel.SuggestRide(origin, dest, ctx)
    local rides = JustLevelTravel.SuggestRides(origin, dest, ctx)
    return rides and rides[1] or nil
end
