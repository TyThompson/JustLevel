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
