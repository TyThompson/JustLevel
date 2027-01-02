-- Turns QuestieDB and the quest log into steps the path planner can score.
-- Quest facts come from QuestieDB. When Questie has finished its own scan, its
-- available set is used. A later chain quest stays off every guide until its
-- previous quests are turned in. Faction, class, and level rules still apply.
-- On the leveling route, a dungeon quest Questie left out
-- is kept only when you are already next to the giver. Until Questie is ready,
-- the database picks the closest quest in range.
-- Travel seconds come from world yards. The client map places the pin, so the
-- score matches the distance on the row. HereBeDragons places a pin the client
-- does not know.
-- A known flight or an EasyFind boat can beat the walk. The pathing addon
-- draws the closest step. It is not asked how long the walk would take.

local addonName, ns = ...

if GetLibQuestieDB then
    ns.LibQuestieDB = GetLibQuestieDB(6, addonName) -- nil if refused; QuestieDB tells the player why
else
    ns.LibQuestieDB = _G.LibQuestieDB -- a QuestieDB from before 1.1.12
end

JustLevelData = JustLevelData or {}

-- Forever object pins when Questie has no spawns. Forever's game files omit
-- where world objects stand; community coords keep interactable gather /
-- pickup / turn-in objects (chests, campfires, caches) on the leveling route.
-- Keys are object ids; values are Questie-shaped areaId → { {x%, y%}, ... }.
-- Highway Robbery [quest:79229] campfire and the No Honor Among Thieves
-- pouch / cache / rowboat.
JustLevelData.foreverObjectSpawns = {
    [417353] = { [405] = { { 47.5, 54.6 } } }, -- Extinguished Campfire (Desolace)
    [423569] = { [45] = { { 93.8, 71.4 } } }, -- Dropped Pouch (Arathi)
    [418855] = { [45] = { { 94.1, 69.4 } } }, -- Illari's Loot Cache (Arathi)
    [420054] = { [45] = { { 53.7, 91.9 } } }, -- Rowboat (Arathi)
}
JustLevelData.foreverObjectNames = {
    [417353] = "Extinguished Campfire",
    [423569] = "Dropped Pouch",
    [418855] = "Illari's Loot Cache",
    [420054] = "Rowboat",
}

-- Forever reputation collects whose QuestieDB row has no item objective.
-- Without the item id, a collect step cannot name the creatures that drop it.
JustLevelData.foreverQuestItems = {
    [1384] = { 6079 }, -- Raid on the Kolkar: Crude Charm
    [86747] = { 235256 }, -- Legashi Horns: Severed Legashi Horn
    -- Shards of the Felvine is zoned Moonglade. The sealed reliquary is crafted
    -- from the Felvine Shard in Dire Maul East, and Questie may list only the
    -- sealed item. Without the shard, the dungeon guide would not claim it.
    [5526] = { 18540, 18501 }, -- Sealed Reliquary of Purity, Felvine Shard
    -- Haze of Evil and Zapper Fuel are zoned Un'Goro. The haze drops inside
    -- the Sunken Temple, so the temple guide claims them from that drop.
    [4143] = { 11318 }, -- Haze of Evil: Atal'ai Haze
    [4146] = { 11318 }, -- Zapper Fuel: Atal'ai Haze
    -- These steps are not zoned to the dungeon, but the objective is inside it.
    [1740] = { 6914, 6915 }, -- Orb of Soran'ruk: Blackfathom and Shadowfang fragments
    [96264] = { 274463 }, -- Elemental Aid: Tattered Note
    [79360] = { 274463 }, -- Elemental Aid: Tattered Note
    [7848] = { 18412 }, -- Attunement to the Core: Core Fragment
    [6821] = { 17322 }, -- Eye of the Emberseer
    [1956] = { 8053 }, -- Power in Uldaman: Obsidian Power Source
    [95036] = { 6994, 267361 }, -- A Moon-Kissed Blade: lumber and the silver ingot
    [8258] = { 18880 }, -- The Darkreaver Menace: Darkreaver's Head
    [7668] = { 18880 }, -- The Darkreaver Menace: Darkreaver's Head
    [97169] = { 18880 }, -- The Darkreaver Menace: Darkreaver's Head
    [8232] = { 20019 }, -- The Green Drake: Tooth of Morphaz
    [8253] = { 20085 }, -- Destroy Morphaz: Arcane Shard
    [8236] = { 20022 }, -- The Azure Key
    [8257] = { 20025 }, -- Blood of Morphaz
    [8418] = { 20606, 20607, 20608 }, -- Forging the Mightstone: voodoo feathers
    [8422] = { 20606, 20607, 20608 }, -- Trolls of a Feather
    [8425] = { 20606, 20607, 20608 }, -- Voodoo Feathers
    [8413] = { 20606, 20607, 20608 }, -- Da Voodoo
    [9053] = { 22444 }, -- A Better Ingredient: Putrid Vine
    -- A Wee Bit O' Necromancy starts in Eastern Plaguelands. The runestone is from Maleki inside Stratholme.
    [84330] = { 227690 }, -- Necrotic Runestone
}

-- QuestieDB item.vendors lists who sells an item. These Forever rows can
-- omit that list, so the Unending Torment buys keep a fallback.
JustLevelData.foreverItemVendors = {
    [281246] = { 4554 }, -- Toxic Skullcap: Tawny Grisette
    [8923] = { -- Essence of Agony
        1325, 1326, 1457, 2622, 3090, 3135, 3334, 3490, 3542, 3551,
        3561, 3969, 4585, 5169, 6779, 15175, 255897, 260560,
    },
}

-- Built guides are kept until a quest, zone, or skill change.
-- Switching guides reuses the list instead of scanning Questie again.
local guideGeneration = 0
local guideCache = {}
local guideCacheCount = 0
local parentCache = {}
local routeJob
local areaToUiCache
local parentZoneCache
local giverCache = {}
local dropCache = {}
local workCache = {}
local claimMemo = {}
local pickupCache = {}
local factCache = {}
local finishedDungeons = {}
local itemStartByQuest
local itemQuestByItem
local clearQuestFacts

-- True once a dungeon guide has handed in its quests and has nothing left.
function JustLevelData.DungeonFinished(id)
    return type(id) == "string" and finishedDungeons[id] and true or false
end

-- A scan can finish with missing pins while a cold spawn is queued. Drop
-- those derived results together, not the raw tables or warm travel caches.
local function clearSpawnResults()
    guideCache = {}
    guideCacheCount = 0
    giverCache = {}
    dropCache = {}
    workCache = {}
    claimMemo = {}
    pickupCache = {}
    -- Keep the last dungeon progress ids so a quest-log refresh can count
    -- from that list. Clearing them made RefreshProgress rescan the catalog
    -- and run workOwns until the client dropped the script.
    JustLevelData.dungeonProgressQuestFresh = nil
    if JustLevelData.dungeonGuide and JustLevelData.dungeonGuide.stages then
        JustLevelData.dungeonGuide.stages.plans = {}
    end
end

function JustLevelData.Invalidate()
    -- The standing spot stays. Forgetting it here made the next pin flicker
    -- look like a walk, and that walk started another score.
    if JustLevelTravel and JustLevelTravel.Reset then
        JustLevelTravel.Reset()
    end
    guideGeneration = guideGeneration + 1
    clearSpawnResults()
    parentCache = {}
    routeJob = nil
    areaToUiCache = nil
    parentZoneCache = nil
    -- uiMap / full-world spawn expansions stay valid for the session. Clearing
    -- them on every rescore made checking pickups decode the same giver lists
    -- again after each quest log change. Local-prefer pins are cheap to redo
    -- and must drop so a moved giver is not stuck near.
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.waypointPlaceMemo = nil
    JustLevelData.npcInsideMemo = nil
    if clearQuestFacts then
        clearQuestFacts()
    end
end

-- A quest-log change on a dungeon guide. Which quests belong to an instance,
-- their acceptance facts, and where their givers stand do not change with the
-- log, so those stay. Only the built list and the log facts are dropped.
function JustLevelData.InvalidateLog()
    guideGeneration = guideGeneration + 1
    guideCache = {}
    guideCacheCount = 0
    routeJob = nil
    if clearQuestFacts then
        clearQuestFacts(true)
    end
end

-- The ordered list depends on where you stand. Which quests belong to a
-- dungeon does not, so a short walk reuses that scan.
function JustLevelData.DropBuiltGuides()
    guideCache = {}
    guideCacheCount = 0
    routeJob = nil
end


local function dbQuest()
    local LibQuestieDB = ns.LibQuestieDB
    return LibQuestieDB and LibQuestieDB.Quest
end

local function dbNpc()
    local LibQuestieDB = ns.LibQuestieDB
    return LibQuestieDB and LibQuestieDB.Npc
end

local function dbItem()
    local LibQuestieDB = ns.LibQuestieDB
    return LibQuestieDB and LibQuestieDB.Item
end

local function dbObject()
    local LibQuestieDB = ns.LibQuestieDB
    return LibQuestieDB and LibQuestieDB.Object
end

local function call(fn, id)
    if type(fn) ~= "function" or id == nil then
        return nil
    end
    local ok, value = pcall(fn, id)
    if ok then
        return value
    end
    return nil
end

local zoneDB
local function Zone()
    if zoneDB then
        return zoneDB
    end
    if not (QuestieLoader and QuestieLoader.ImportModule) then
        return nil
    end
    local ok, mod = pcall(function()
        return QuestieLoader:ImportModule("ZoneDB")
    end)
    if ok and type(mod) == "table" then
        zoneDB = mod
        return zoneDB
    end
    return nil
end

-- QuestieDB ships area→uiMap tables as loadable strings. Questie's ZoneDB module
-- is optional; without it, turn-ins still get NPC names but never a map pin.
local function loadDataTable(value)
    if type(value) == "table" then
        return value
    end
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local loader = loadstring or load
    if not loader then
        return nil
    end
    local chunk = loader(value)
    if type(chunk) ~= "function" then
        return nil
    end
    if setfenv then
        pcall(setfenv, chunk, {})
    end
    local ran, tableValue = pcall(chunk)
    if ran and type(tableValue) == "table" then
        return tableValue
    end
    return nil
end

local function zonePrivate()
    local LibQuestieDB = ns.LibQuestieDB
    if LibQuestieDB and LibQuestieDB.Support and LibQuestieDB.Support.Get then
        local ok, mod = pcall(LibQuestieDB.Support.Get, "ZoneDB")
        if ok and type(mod) == "table" and type(mod.private) == "table" then
            return mod.private
        end
    end
    local zone = Zone()
    if zone and type(zone.private) == "table" then
        return zone.private
    end
    return nil
end

local function zoneMaps()
    if areaToUiCache then
        return areaToUiCache, parentZoneCache
    end
    areaToUiCache = {}
    parentZoneCache = {}
    local private = zonePrivate()
    if not private then
        return areaToUiCache, parentZoneCache
    end
    local base = loadDataTable(private.areaIdToUiMapId) or {}
    local over = loadDataTable(private.areaIdToUiMapIdOverride) or {}
    for areaId, uiMap in pairs(base) do
        areaToUiCache[areaId] = uiMap
    end
    for areaId, uiMap in pairs(over) do
        areaToUiCache[areaId] = uiMap
    end
    local parents = loadDataTable(private.subZoneToParentZone) or {}
    local parentOver = loadDataTable(private.subZoneToParentZoneOverride) or {}
    for areaId, parent in pairs(parents) do
        parentZoneCache[areaId] = parent
    end
    for areaId, parent in pairs(parentOver) do
        parentZoneCache[areaId] = parent
    end
    return areaToUiCache, parentZoneCache
end

local function positiveUiMap(value)
    return type(value) == "number" and value > 0 and value or nil
end

local function uiMapForArea(areaId)
    local id = tonumber(areaId) or areaId
    if not id then
        return nil
    end
    local memo = JustLevelData.uiMapMemo
    if not memo then
        memo = {}
        JustLevelData.uiMapMemo = memo
    end
    local cached = memo[id]
    if cached ~= nil then
        return cached or nil
    end
    local zone = Zone()
    if zone and zone.GetUiMapIdByAreaId then
        local ok, mapped = pcall(function()
            return zone:GetUiMapIdByAreaId(id)
        end)
        local uiMap = ok and positiveUiMap(mapped) or nil
        if uiMap then
            memo[id] = uiMap
            return uiMap
        end
        if zone.GetParentZoneId then
            local parentOk, parent = pcall(function()
                return zone:GetParentZoneId(id)
            end)
            if parentOk and parent then
                ok, mapped = pcall(function()
                    return zone:GetUiMapIdByAreaId(parent)
                end)
                uiMap = ok and positiveUiMap(mapped) or nil
                if uiMap then
                    memo[id] = uiMap
                    return uiMap
                end
            end
        end
    end
    local maps, parents = zoneMaps()
    local uiMap = positiveUiMap(maps[id])
    if not uiMap then
        local parent = parents[id]
        if parent then
            uiMap = positiveUiMap(maps[parent])
        end
    end
    memo[id] = uiMap or false
    return uiMap
end

-- Questie spawn tables key by area id. Hearth bind checks convert those pins
-- after this file has loaded.
function JustLevelData.UiMapForArea(areaId)
    return uiMapForArea(areaId)
end

local function QuestXP()
    if not (QuestieLoader and QuestieLoader.ImportModule) then
        return nil
    end
    local ok, mod = pcall(function()
        return QuestieLoader:ImportModule("QuestXP")
    end)
    if ok and mod then
        return mod
    end
    return nil
end

function JustLevelData.Ready()
    local quest = dbQuest()
    return type(quest) == "table" and (type(quest.questLevel) == "function" or type(quest.name) == "function")
end

-- Same QuestieDB handle JustLevelData already opened. Tooltip drop rates read
-- the support tables from this library when Questie itself is not loaded.
function JustLevelData.QuestieLib()
    return ns.LibQuestieDB
end

local worldPointCache = {}

local function worldPoint(map, x, y)
    if not map or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    local key = tostring(map) .. ":" .. math.floor(x * 1000 + 0.5) .. ":" .. math.floor(y * 1000 + 0.5)
    local cached = worldPointCache[key]
    if cached ~= nil then
        return cached or nil
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not ok or type(world) ~= "table" then
        worldPointCache[key] = false
        return nil
    end
    local wx, wy = world.x or world[1], world.y or world[2]
    if type(wx) ~= "number" or type(wy) ~= "number" then
        worldPointCache[key] = false
        return nil
    end
    local point = { continent = continent, wx = wx, wy = wy }
    worldPointCache[key] = point
    return point
end

local function playerOrigin()
    local spot = JustLevelFilter.PlayerSpot()
    -- The stable pin waits for a few matching reads. After a taxi the live
    -- map is already the landing zone while that pin can still be the roost
    -- the player left. Score the ride from the live map in that case.
    local live = JustLevelFilter.LivePlayerSpot and JustLevelFilter.LivePlayerSpot()
    if type(live) == "table" and live.map and type(spot) == "table" and spot.map and live.map ~= spot.map then
        return live
    end
    return spot
end

-- Same map, in the yards a zone is about across. Used when world coordinates
-- are missing so a giver you are standing on is not treated as far away.
local function sameMapYards(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return nil
    end
    if not origin.map or origin.map ~= step.map or type(origin.x) ~= "number" or type(step.x) ~= "number" then
        return nil
    end
    local dx = (origin.x - step.x) * 10000
    local dy = ((origin.y or 0) - (step.y or 0)) * 10000
    return math.sqrt(dx * dx + dy * dy)
end

-- The distance the quest row draws. Both pins go through the client map, so a
-- library position cannot make a giver you are standing on look far away.
local function clientYards(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return nil
    end
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    if not origin.map or not step.map or type(origin.x) ~= "number" or type(step.x) ~= "number" then
        return nil
    end
    local function point(map, x, y)
        local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
        if not ok or type(world) ~= "table" then
            return nil
        end
        local wx, wy = world.x or world[1], world.y or world[2]
        if type(wx) ~= "number" or type(wy) ~= "number" then
            return nil
        end
        return continent, wx, wy
    end
    local continentA, ax, ay = point(origin.map, origin.x, origin.y)
    local continentB, bx, by = point(step.map, step.x, step.y or 0)
    if not ax or not bx then
        return nil
    end
    if continentA and continentB and continentA ~= continentB then
        return nil
    end
    local dx, dy = ax - bx, ay - by
    return math.sqrt(dx * dx + dy * dy)
end

local function yardsApart(origin, step)
    local yards
    if JustLevelTravel and JustLevelTravel.Yards then
        yards = JustLevelTravel.Yards(origin, step)
    elseif type(origin) == "table" and type(step) == "table"
        and type(origin.wx) == "number" and type(origin.wy) == "number" then
        local point = worldPoint(step.map, step.x, step.y)
        if point and not (origin.continent and point.continent and origin.continent ~= point.continent) then
            local dx = origin.wx - point.wx
            local dy = origin.wy - point.wy
            yards = math.sqrt(dx * dx + dy * dy)
        end
    end
    if type(yards) == "number" then
        return yards
    end
    return sameMapYards(origin, step)
end

local function selectedPath()
    return JustLevelPath.Normalize(JustLevelDB and JustLevelDB.pathing)
end

local function pathMissing()
    local id = selectedPath()
    return not JustLevelPath.Ready(id), JustLevelPath.MissingText(id)
end

local function contextSwitchYards()
    return JustLevelDB and JustLevelDB.contextSwitchYards
end

local function playerClass()
    if type(UnitClass) ~= "function" then
        return nil
    end
    local ok, _, class = pcall(UnitClass, "player")
    if ok and type(class) == "string" then
        return class
    end
    return nil
end

local function playerRace()
    if type(UnitRace) ~= "function" then
        return nil
    end
    local ok, race = pcall(UnitRace, "player")
    if ok and type(race) == "string" then
        return race
    end
    return nil
end

-- World yards, then a known flight or an EasyFind boat when that is faster.
-- The pathing addon is not asked. A few hundred pairs stay arithmetic.
local function makeTravel(origin)
    local speed = JustLevelTravel and JustLevelTravel.RunSpeed and JustLevelTravel.RunSpeed()
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    local known = JustLevelFlights and JustLevelFlights.Saved and JustLevelFlights.Saved() or nil
    local hearth = JustLevelHearth and JustLevelHearth.Live and JustLevelHearth.Live() or nil
    local seconds = JustLevelTravel and JustLevelTravel.Prepare and JustLevelTravel.Prepare({
        speed = speed,
        faction = faction,
        class = playerClass(),
        race = playerRace(),
        known = known,
        origin = origin or playerOrigin(),
        hearth = hearth,
    })
    local function raw(from, to)
        if not from or not to or not from.map or not to.map or not from.x or not to.x then
            return 2400
        end
        if seconds then
            local hop = seconds(from, to)
            if type(hop) == "number" and hop >= 0 then
                return hop
            end
        end
        return 2400
    end
    local taxed = JustLevelFilter.TaxedSeconds(
        raw,
        contextSwitchYards,
        JustLevelFilter.MapParent,
        JustLevelFilter.MapKind
    )
    -- One score asks for the same pair from the beam and again while weaving.
    -- The flight and boat work stays on the first answer.
    local cache = {}
    return function(from, to, cachedOnly)
        if type(from) ~= "table" or type(to) ~= "table" then
            if cachedOnly then
                return nil
            end
            return taxed(from, to)
        end
        local row = cache[from]
        if row == nil then
            row = {}
            cache[from] = row
        end
        local hit = row[to]
        if hit ~= nil then
            return hit
        end
        local hop
        if cachedOnly then
            -- The scan already placed the pins. Short same-map walks pay
            -- no zone tax; everything else needs the sliced travel path.
            if not seconds or not from.map or from.map ~= to.map or not from.x or not to.x then
                return nil
            end
            hop = seconds(from, to, true)
            if hop == nil then
                return nil
            end
        else
            hop = taxed(from, to)
        end
        -- A matrix hop that stopped mid-flight or mid-boat must not cache the
        -- 2400 fallback; the same pair retries next frame with warmer Travel caches.
        if JustLevelTravel and JustLevelTravel.HopYielded and JustLevelTravel.HopYielded() then
            return hop
        end
        row[to] = hop
        return hop
    end
end

-- Dungeon lists are a handful of stops. Ordering them by world yards avoids
-- asking the pathing addon to search a route for every pair.
local function rawListTravel(from, to)
    if not from or not to or not from.map or not to.map or not from.x or not to.x then
        return 2400
    end
    local yards = yardsApart(from, to)
    if type(yards) == "number" then
        return yards
    end
    if from.map == to.map then
        local dx = from.x - to.x
        local dy = (from.y or 0) - (to.y or 0)
        return math.sqrt(dx * dx + dy * dy) * 10000
    end
    return 100000
end

local listTravel = JustLevelFilter.TaxedYards(
    rawListTravel,
    contextSwitchYards,
    JustLevelFilter.MapParent,
    JustLevelFilter.MapKind
)

local tagCache = {}
local logFactCache
local eliteByQuest = {}

local function readQuestTag(a, b, e)
    if type(a) == "table" then
        return a.tagID or a.tagId, a.tagName, a.isElite == true
    end
    return a, b, e == true
end

local function questTag(questId)
    local cached = tagCache[questId]
    if cached then
        return cached[1], cached[2], cached[3]
    end
    local tagId, tagName, elite
    local function take(ok, a, b, _, _, e)
        if not ok or tagId ~= nil or tagName ~= nil or elite then
            return
        end
        tagId, tagName, elite = readQuestTag(a, b, e)
    end
    if C_QuestLog and C_QuestLog.GetQuestTagInfo then
        take(pcall(C_QuestLog.GetQuestTagInfo, questId))
    end
    if tagId == nil and tagName == nil and not elite and type(GetQuestTagInfo) == "function" then
        take(pcall(GetQuestTagInfo, questId))
    end
    tagCache[questId] = { tagId, tagName, elite and true or false }
    return tagId, tagName, elite and true or false
end

clearQuestFacts = function(keepFacts)
    tagCache = {}
    logFactCache = nil
    eliteByQuest = {}
    if keepFacts then
        return
    end
    for questId in pairs(factCache) do
        factCache[questId] = nil
    end
    if JustLevelData.capital then
        JustLevelData.capital.memo = {}
    end
end

local function isCompleted(questId)
    return JustLevelGuides.QuestCompleted(questId)
end

-- Scratch for the quest-log and bag walks. One local; the tables hang off it.
local reuse = {}

local function clearReuse(t)
    if not t then
        return
    end
    for k in pairs(t) do
        t[k] = nil
    end
end

local function eachLog(fn)
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local count = C_QuestLog.GetNumQuestLogEntries()
        for i = 1, count do
            local info = C_QuestLog.GetInfo(i)
            if type(info) == "table" and not info.isHeader and info.questID and info.questID > 0 then
                fn(info.questID, info, i)
            end
        end
        return
    end
    if not GetNumQuestLogEntries or not GetQuestLogTitle then
        return
    end
    local info = reuse.classicInfo
    if not info then
        info = {}
        reuse.classicInfo = info
    end
    for i = 1, GetNumQuestLogEntries() do
        local title, level, questTagName, suggestedGroup, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
        if not isHeader and questID and questID > 0 then
            info.title = title
            info.level = level
            info.questTag = questTagName
            info.suggestedGroup = tonumber(suggestedGroup)
            info.isComplete = isComplete
            info.isHeader = nil
            info.questID = questID
            fn(questID, info, i)
        end
    end
end

function JustLevelData.LoggedQuestIds()
    local logged = {}
    eachLog(function(questId)
        logged[questId] = true
    end)
    return logged
end

-- Level, party size, and the WotLK quest tag for quests already in the log.
-- Filled once per refresh. Invalidate drops it when the log changes.
local function logFacts(questId)
    if not logFactCache then
        local found = {}
        logFactCache = found
        eachLog(function(id, info)
            if type(info) ~= "table" then
                return
            end
            local group = tonumber(info.suggestedGroup) or tonumber(info.groupSize)
            local tag = info.questTag
            local tagName = type(tag) == "string" and tag or nil
            found[id] = {
                level = info.level,
                suggestedGroup = group,
                elite = info.isElite == true or tagName == "Elite",
                tagName = tagName,
            }
        end)
    end
    return logFactCache[questId]
end

-- Forever's client mark for an elite quest. Used for the "+" on gossip and
-- quest titles; Questie negative levels alone miss some Forever elites.
local function clientEliteQuest(questId)
    if not (C_QuestLog and type(C_QuestLog.IsEliteQuest) == "function") then
        return false
    end
    local ok, value = pcall(C_QuestLog.IsEliteQuest, questId)
    return ok and value and true or false
end

-- QuestieDB quest level (absolute elite), then required level. Used by
-- auto-grab and route Debug so a dump can show DB vs client log level.
function JustLevelData.QuestieQuestLevel(questId)
    questId = tonumber(questId) or 0
    if questId <= 0 then
        return nil
    end
    local quest = dbQuest()
    return JustLevelFilter.QuestLevel(
        call(quest.questLevel, questId),
        call(quest.requiredLevel, questId)
    )
end

-- True when Questie stored a negative level, the client tagged it Elite,
-- Forever's IsEliteQuest says so, or the quest log level is negative.
-- Cached until the next refresh.
function JustLevelData.IsQuestElite(questId)
    questId = tonumber(questId) or 0
    if questId <= 0 then
        return false
    end
    local cached = eliteByQuest[questId]
    if cached ~= nil then
        return cached
    end
    local _, tagName, elite = questTag(questId)
    local quest = dbQuest()
    local logged = logFacts(questId)
    local result = JustLevelFilter.IsElite({
        tagName = (type(tagName) == "string" and tagName ~= "" and tagName) or (logged and logged.tagName),
        elite = elite == true or (logged and logged.elite == true) or clientEliteQuest(questId) or false,
        level = quest and call(quest.questLevel, questId),
        logLevel = logged and logged.level,
    })
    eliteByQuest[questId] = result and true or false
    return eliteByQuest[questId]
end

local function suggestedGroupSize(questId)
    if C_QuestLog and type(C_QuestLog.GetSuggestedGroupSize) == "function" then
        local ok, size = pcall(C_QuestLog.GetSuggestedGroupSize, questId)
        size = ok and tonumber(size) or nil
        if size then
            return size
        end
    end
    if type(GetSuggestedGroupSize) == "function" then
        local ok, size = pcall(GetSuggestedGroupSize, questId)
        size = ok and tonumber(size) or nil
        if size then
            return size
        end
    end
    return nil
end

local function isFailed(info)
    return info and info.isComplete == -1
end

-- GetQuestLogTitle's complete flag. WotLK keeps the quest id in the 9th
-- return and the flag in the 7th. The newer log puts the id 8th and the flag 6th.
local function titleState(questId, logIndex)
    if type(logIndex) ~= "number" or type(GetQuestLogTitle) ~= "function" then
        return nil
    end
    local ok, _, _, _, _, _, sixth, seventh, eighth, ninth = pcall(GetQuestLogTitle, logIndex)
    if not ok then
        return nil
    end
    local function same(id)
        return tonumber(id) == questId and questId > 0
    end
    if same(ninth) then
        return seventh
    end
    if same(eighth) then
        return sixth
    end
    return nil
end

local function isReady(info, questId, logIndex)
    local state = info and info.isComplete
    if state == -1 then
        return false
    end
    if state == true or state == 1 then
        return true
    end
    local titled = titleState(questId, logIndex)
    if titled == -1 then
        return false
    end
    if titled == 1 or titled == true then
        return true
    end
    if type(IsQuestComplete) == "function" then
        local ok, result = pcall(IsQuestComplete, questId)
        if ok and result then
            return true
        end
    end
    if C_QuestLog and C_QuestLog.IsComplete then
        local ok, result = pcall(C_QuestLog.IsComplete, questId)
        if ok and result then
            return true
        end
    end
    if C_QuestLog and C_QuestLog.ReadyForTurnIn then
        local ok, result = pcall(C_QuestLog.ReadyForTurnIn, questId)
        if ok and result then
            return true
        end
    end
    return false
end

local function normalizeXY(x, y)
    if type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    if x > 1 then x = x / 100 end
    if y > 1 then y = y / 100 end
    if x < 0 or y < 0 or x > 1.02 or y > 1.02 then
        return nil
    end
    return x, y
end

-- `preferMaps` is an optional set of uiMap ids. When set, only matching areas
-- (and their child maps) are expanded so a world-wide spawn table is not
-- walked just to rank a nearby pickup giver.
local function placesFromSpawns(spawns, onStep, preferMaps)
    local list = {}
    if type(spawns) ~= "table" then
        return list
    end
    for areaId, coords in pairs(spawns) do
        if type(onStep) == "function" then
            onStep()
        end
        local id = tonumber(areaId) or areaId
        local uiMap = uiMapForArea(id)
        if uiMap and type(coords) == "table" then
            local allowed = not preferMaps
            if preferMaps and preferMaps[uiMap] then
                allowed = true
            elseif preferMaps then
                local parent = JustLevelFilter.MapParent and JustLevelFilter.MapParent(uiMap)
                allowed = parent and preferMaps[parent] and true or false
            end
            if allowed then
                for _, coord in ipairs(coords) do
                    if type(onStep) == "function" then
                        onStep()
                    end
                    if type(coord) == "table" then
                        local x, y = normalizeXY(coord[1], coord[2])
                        if x then
                            list[#list + 1] = { map = uiMap, x = x, y = y, areaId = id }
                            JustLevelFilter.NoteTickWork("spawns", 1)
                        end
                    end
                end
            end
        end
    end
    return list
end

local function areaIsDungeon(areaId, onColdRead)
    local zone = Zone()
    if not areaId or not zone or not zone.IsDungeonZone then
        return false
    end
    local memo = JustLevelData.dungeonZoneMemo
    if not memo then
        memo = {}
        JustLevelData.dungeonZoneMemo = memo
    end
    local cached = memo[areaId]
    if cached ~= nil then
        return cached
    end
    local ok, result = pcall(zone.IsDungeonZone, areaId)
    local inside = ok and result and true or false
    memo[areaId] = inside
    if onColdRead then
        onColdRead()
    end
    return inside
end

local function closestPlace(list, origin, onStep)
    return JustLevelFilter.ClosestPlace(list, origin, onStep)
end

-- True while a clocked scan/matrix resume is inside coroutine.resume. Cold
-- Questie npc.spawns can own 15–34 ms atomically (Dustwallow Hungry! Bramble
-- 1.1.18); defer those fetches off the timed slice and warm them idle.
function JustLevelData.ShouldDeferColdSpawns()
    return JustLevelData.coldSpawnDeferActive == true
        or JustLevelData.forceDeferColdSpawns == true
end

-- True while a scan/score job is queued (including between yielded slices).
function JustLevelData.RouteJobActive()
    return routeJob ~= nil
end

function JustLevelData.QueueSpawnPrefetch(kind, id)
    if (kind ~= "npc" and kind ~= "object") or type(id) ~= "number" or id <= 0 then
        return
    end
    local q = JustLevelData.spawnPrefetch
    if type(q) ~= "table" then
        q = { order = {}, seen = {}, dirty = false }
        JustLevelData.spawnPrefetch = q
    end
    if type(q.order) ~= "table" then
        q.order = {}
    end
    if type(q.seen) ~= "table" then
        q.seen = {}
    end
    local key = kind .. ":" .. tostring(id)
    if q.seen[key] then
        return
    end
    q.seen[key] = true
    q.order[#q.order + 1] = { kind = kind, id = id }
end

function JustLevelData.SpawnPrefetchPending()
    local q = JustLevelData.spawnPrefetch
    return type(q) == "table" and type(q.order) == "table" and #q.order > 0
end

function JustLevelData.SpawnPrefetchNeedsRefresh()
    local q = JustLevelData.spawnPrefetch
    return type(q) == "table" and q.needsRefresh == true
end

function JustLevelData.ClearSpawnPrefetchRefresh()
    local q = JustLevelData.spawnPrefetch
    if type(q) == "table" then
        q.needsRefresh = nil
    end
end

-- Decode one queued cold spawn (force=true). Residual: a single Questie table
-- can still exceed FRAME_BUDGET_MS on this idle frame; scan phases stay clean.
function JustLevelData.PrefetchDrain(limit)
    limit = math.floor(tonumber(limit) or 1)
    if limit < 1 then
        limit = 1
    end
    local q = JustLevelData.spawnPrefetch
    if type(q) ~= "table" or type(q.order) ~= "table" or #q.order < 1 then
        return 0
    end
    local n = 0
    while n < limit and #q.order > 0 do
        local item = table.remove(q.order, 1)
        if type(item) == "table" then
            local raw = JustLevelData.RawSpawns(item.kind, item.id, nil, true)
            if type(raw) == "table" and next(raw) then
                q.dirty = true
            end
            n = n + 1
        end
    end
    if #q.order == 0 then
        q.seen = {}
        if q.dirty then
            clearSpawnResults()
            q.dirty = false
            q.needsRefresh = true
        end
    end
    return n
end

-- Cold Questie npc/object.spawns table. Shared by SpawnsFor (pickup pins) and
-- workZones (dungeon claims) so a Ragefire keep scan reuses the same decode.
-- Notes rawSpawns and ticks before the Questie call so SLICE_RAW_SPAWNS_CAP
-- can end the slice before another 15 ms table fetch (Yarrow 1.0.45 dump
-- showed only spawns×1 under "checking pickups" because the pin counter
-- was billed after the expensive call).
-- `force` bypasses defer (idle prefetch). Clocked resumes set
-- coldSpawnDeferActive so Hungry!-class rawSpawns×1 / giverStep×1 dumps no
-- longer pay the atomic Questie decode under scan notes.
function JustLevelData.RawSpawns(kind, id, onStep, force)
    if type(id) ~= "number" or id <= 0 then
        return nil
    end
    if kind ~= "npc" and kind ~= "object" then
        return nil
    end
    local rawRoot = JustLevelData.spawnRawMemo
    if not rawRoot then
        rawRoot = { npc = {}, object = {} }
        JustLevelData.spawnRawMemo = rawRoot
    end
    local rawMemo = rawRoot[kind]
    if not rawMemo then
        rawMemo = {}
        rawRoot[kind] = rawMemo
    end
    local raw = rawMemo[id]
    if raw ~= nil then
        if type(onStep) == "function" then
            onStep()
        end
        if raw == false then
            return nil
        end
        return raw
    end
    if not force and JustLevelData.ShouldDeferColdSpawns() then
        JustLevelData.QueueSpawnPrefetch(kind, id)
        if type(onStep) == "function" then
            onStep()
        end
        return nil
    end
    -- Yield first when the slice is already on budget (prior giver/pin work).
    -- Note immediately before Questie so the dump that pays for the decode
    -- lists rawSpawns×1 — not a bare spawns×1 billed after the call
    -- (Yarrow 1.0.45). Tick after so SLICE_RAW_SPAWNS_CAP ends the resume
    -- before another cold table fetch.
    if type(onStep) == "function" then
        onStep()
    end
    JustLevelFilter.NoteTickWork("rawSpawns", 1)
    if kind == "npc" then
        local npc = dbNpc()
        raw = npc and call(npc.spawns, id)
    else
        local object = dbObject()
        raw = object and call(object.spawns, id)
        -- Forever community pins when Questie has no object.spawns row.
        if type(raw) ~= "table" or not next(raw) then
            local forever = JustLevelData.foreverObjectSpawns
            raw = forever and forever[id]
        end
    end
    rawMemo[id] = raw or false
    if type(onStep) == "function" then
        onStep()
    end
    return raw
end

-- Cached Questie spawn expansion. Decoding the same NPC for every nearby
-- pickup was the remaining placing-pickups hitch after per-candidate ticks.
-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
-- `origin` lets a cold expand prefer the player's map before a world-wide
-- spawn table; full lists are still memoized when no local pin exists.
-- Local prefer hits are memoized per origin map (spawnLocalMemo) so checking
-- pickups does not re-walk the same giver's world table on every nearby quest.
function JustLevelData.SpawnsFor(kind, id, onStep, origin)
    if type(id) ~= "number" or id <= 0 then
        return {}
    end
    local root = JustLevelData.spawnPlaceMemo
    if not root then
        root = { npc = {}, object = {} }
        JustLevelData.spawnPlaceMemo = root
    end
    local memo = root[kind]
    if not memo then
        memo = {}
        root[kind] = memo
    end
    local cached = memo[id]
    if cached then
        if type(onStep) == "function" then
            onStep()
        end
        return cached
    end
    local originMap = origin and origin.map
    local localRoot = JustLevelData.spawnLocalMemo
    if not localRoot then
        localRoot = { npc = {}, object = {} }
        JustLevelData.spawnLocalMemo = localRoot
    end
    local localMemo = localRoot[kind]
    if not localMemo then
        localMemo = {}
        localRoot[kind] = localMemo
    end
    if originMap then
        local byMap = localMemo[id]
        local localCached = byMap and byMap[originMap]
        if localCached then
            if type(onStep) == "function" then
                onStep()
            end
            return localCached
        end
    end
    local raw = JustLevelData.RawSpawns(kind, id, onStep)
    -- Deferred cold fetch leaves spawnRawMemo unset. Do not memoize an empty
    -- world list or a temporary prefer miss — idle prefetch fills the raw
    -- table, then a refresh expands for real.
    do
        local root = JustLevelData.spawnRawMemo
        local kindMemo = root and root[kind]
        if not (kindMemo and kindMemo[id] ~= nil) then
            return {}
        end
    end
    local prefer
    if originMap and JustLevelFilter.MapLine then
        -- Bandarion Keep and other nested micros need the whole line up to the
        -- zone, not only MapParent once, or prefer misses Tirisfal pins.
        prefer = JustLevelFilter.MapLine(originMap)
            local localFound = placesFromSpawns(raw, onStep, prefer)
        if #localFound > 0 then
            -- Local pins are enough to rank a pickup. Remember them for this
            -- origin map so the next nearby pickup does not decode again.
            -- Leave the full world list uncached so another zone can prefer.
            if kind == "npc" then
                for i = 1, #localFound do
                    localFound[i].npcId = id
                end
            elseif kind == "object" then
                for i = 1, #localFound do
                    localFound[i].objectId = id
                end
            end
            local byMap = localMemo[id]
            if not byMap then
                byMap = {}
                localMemo[id] = byMap
            end
            byMap[originMap] = localFound
            return localFound
        end
    end
    local found = placesFromSpawns(raw, onStep)
    if kind == "npc" then
        for i = 1, #found do
            found[i].npcId = id
        end
    elseif kind == "object" then
        for i = 1, #found do
            found[i].objectId = id
        end
    end
    memo[id] = found
    return found
end

-- `onStep` yields while a long spawn list is filtered and measured, so one
-- pickup placement cannot spend the whole frame budget alone.
-- Same-map outdoor pins are preferred so a world-wide spawn list is not
-- measured with Travel.Yards when a local pin exists (comparable scores only).
-- City maps such as Undercity, and nested keeps such as Bandarion Keep, then
-- prefer the zone line (MapLine) before the world pool.
-- Map relation is classified before IsDungeonZone. Copper 1.0.68 Parts and
-- Pieces billed ClosestPlace×1 at 17.2 ms under "reading the quest log" after
-- a cached multi-NPC expand paid dungeon checks across every world pin; local
-- outdoor pins must win without that walk, and far pins are dungeon-filtered
-- only when no same-map or zone-line pool exists.
-- Flint 1.0.71 WANTED: Baron Longshore still showed ClosestPlace×1 at 17.7 ms
-- after #256: choosePlace still walked every far pin (MapParent / GetMapInfo)
-- before ClosestPlace ran. Rank same-map outdoor pins first and return; only
-- build the zone-line / world pools when no local outdoor pin exists.
local function choosePlace(places, origin, onStep)
    if not places or #places == 0 then
        return nil, false
    end
    local originMap = origin and origin.map
    local function noteClosest()
        JustLevelFilter.NoteTickWork("closest", 1)
        if type(onStep) == "function" then
            onStep()
        end
    end
    if type(onStep) == "function" then
        onStep()
    end
    noteClosest()

    -- Same-map outdoor win: score by map fractions first (cheap), and only
    -- IsDungeonZone a pin when it would beat the current best. Desolace
    -- Karnitol Trace (1.1.28) still paid ClosestPlace×1 at 4–18 ms under
    -- placing pickups. Check time on every pin, but only spend another
    -- closest cap on a cold zone read, not arithmetic or a memo hit.
    local sameBest, sameBestScore
    if originMap and type(origin) == "table" and type(origin.x) == "number" then
        for i = 1, #places do
            if type(onStep) == "function" then
                onStep()
            end
            local place = places[i]
            if type(place) == "table" and place.map == originMap then
                local score
                if type(place.x) == "number" then
                    local dx = place.x - origin.x
                    local dy = (place.y or 0) - (origin.y or 0)
                    score = math.sqrt(dx * dx + dy * dy) * 10000
                else
                    score = 1000000 + i
                end
                if (not sameBest or score < sameBestScore) and not areaIsDungeon(place.areaId, noteClosest) then
                    sameBest, sameBestScore = place, score
                end
            end
        end
        if sameBest then
            return sameBest, false
        end
    end

    local near = originMap and JustLevelFilter.MapLine and JustLevelFilter.MapLine(originMap) or nil
    local sameMap = {}
    local parentPool = {}
    local far = {}
    for i = 1, #places do
        if type(onStep) == "function" then
            onStep()
        end
        local place = places[i]
        if type(place) == "table" then
            -- Many pins share a map and area. Yield for the actual client
            -- or Questie read, not for each subsequent lookup in the memo.
            local same = originMap and place.map == originMap
            local nearby = near and near[place.map]
            if near and not same and not nearby and JustLevelFilter.MapParent then
                local parent = JustLevelFilter.MapParent(place.map, noteClosest)
                nearby = parent and near[parent]
            end
            if same or nearby then
                if not areaIsDungeon(place.areaId, noteClosest) then
                    local pool = same and sameMap or parentPool
                    pool[#pool + 1] = place
                end
            else
                far[#far + 1] = place
            end
        end
    end
    -- Local pins win without decoding the rest of the world as outdoor.
    local pool = sameMap[1] and sameMap or parentPool
    if not pool[1] then
        for i = 1, #far do
            if type(onStep) == "function" then
                onStep()
            end
            local place = far[i]
            if not areaIsDungeon(place.areaId, noteClosest) then
                pool[#pool + 1] = place
            end
        end
    end
    local place = closestPlace(pool[1] and pool or places, origin, onStep)
    local inside = place and not pool[1] and areaIsDungeon(place.areaId) or false
    return place, inside
end

local function npcName(id)
    local npc = dbNpc()
    local name = npc and call(npc.name, id)
    if type(name) == "string" and name ~= "" then
        return name
    end
    return "NPC " .. tostring(id)
end

local function targetsFrom(ids)
    local list = {}
    for i = 1, #ids do
        if #list >= 8 then
            break
        end
        list[#list + 1] = { npcId = ids[i], name = npcName(ids[i]) }
    end
    return list
end

-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
-- Questie Object.name, else Forever community labels for interactable gather objects.
function JustLevelData.ObjectName(id)
    local object = dbObject()
    local name = object and call(object.name, id)
    if type(name) == "string" and name ~= "" then
        return name
    end
    local forever = JustLevelData.foreverObjectNames
    name = forever and forever[id]
    if type(name) == "string" and name ~= "" then
        return name
    end
    return "Object " .. tostring(id)
end

function JustLevelData.ObjectTargets(ids)
    local list = {}
    for i = 1, #(ids or {}) do
        if #list >= 8 then
            break
        end
        list[#list + 1] = { objectId = ids[i], name = JustLevelData.ObjectName(ids[i]) }
    end
    return list
end

local function npcPlaces(ids, onStep, origin)
    local places = {}
    for i = 1, #ids do
        local found = JustLevelData.SpawnsFor("npc", ids[i], onStep, origin)
        for j = 1, #found do
            places[#places + 1] = found[j]
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    return places
end

-- Cached patrol points for one NPC. Missing waypoints stay an empty list.
-- QuestieDB waypoints are patrol polylines, one nesting level deeper than
-- spawns: {[zoneId] = {{{x, y}, ...}, ...}}. A bare {{x, y}, ...} zone list
-- is accepted too. These places stay off the GPS pin and ClosestPlace.
-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
function JustLevelData.WaypointsFor(id, onStep)
    if type(id) ~= "number" or id <= 0 then
        return {}
    end
    local memo = JustLevelData.waypointPlaceMemo
    if not memo then
        memo = {}
        JustLevelData.waypointPlaceMemo = memo
    end
    local cached = memo[id]
    if cached then
        if type(onStep) == "function" then
            onStep()
        end
        return cached
    end
    local npc = dbNpc()
    local waypoints = npc and call(npc.waypoints, id)
    local found = {}
    if type(waypoints) == "table" then
        for areaId, paths in pairs(waypoints) do
            if type(onStep) == "function" then
                onStep()
            end
            local zoneId = tonumber(areaId) or areaId
            local uiMap = uiMapForArea(zoneId)
            if uiMap and type(paths) == "table" then
                local polylines = paths
                local first = paths[1]
                if type(first) == "table" and type(first[1]) == "number" then
                    polylines = { paths }
                end
                for _, path in ipairs(polylines) do
                    if type(onStep) == "function" then
                        onStep()
                    end
                    if type(path) == "table" then
                        for _, coord in ipairs(path) do
                            if type(coord) == "table" then
                                local x, y = normalizeXY(coord[1], coord[2])
                                if x then
                                    found[#found + 1] = { map = uiMap, x = x, y = y, areaId = zoneId, npcId = id }
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    memo[id] = found
    return found
end

-- Patrol points for Targets and the camp check. The route pin stays on the
-- spawn chosen by ClosestPlace; these points are not route places.
function JustLevelData.KeepPathPlaces(step)
    if type(step) ~= "table" or type(step.targets) ~= "table" then
        return
    end
    local places = {}
    local sawNpc = false
    for i = 1, #step.targets do
        local npcId = step.targets[i] and tonumber(step.targets[i].npcId)
        if npcId and npcId > 0 then
            sawNpc = true
            local found = JustLevelData.WaypointsFor(npcId)
            for j = 1, #found do
                places[#places + 1] = found[j]
            end
        end
    end
    if sawNpc and #places > 0 then
        step.pathPlaces = places
    else
        -- A later drop-source swap can replace a patrol mob with one that
        -- has no waypoints. Spawn-only proximity must not keep the old path.
        step.pathPlaces = nil
    end
end

local function idsOf(givers, slot)
    local list = type(givers) == "table" and givers[slot] or nil
    local ids = {}
    if type(list) ~= "table" then
        return ids
    end
    for _, id in ipairs(list) do
        if type(id) == "number" and id > 0 then
            ids[#ids + 1] = id
        end
    end
    return ids
end

local function giverPlaces(questId, role, onStep, origin)
    -- Origin map is part of the key so a Tirisfal prefer-list is not reused
    -- after a flight to another zone.
    local key = tostring(questId) .. ":" .. role .. ":" .. tostring(origin and origin.map or 0)
    local cached = giverCache[key]
    if cached then
        if type(onStep) == "function" then
            onStep()
        end
        return cached[1], cached[2]
    end
    local quest = dbQuest()
    local givers = call((role == "turnin") and quest.finishedBy or quest.startedBy, questId)
    local npcIds = idsOf(givers, 1)
    local objectIds = idsOf(givers, 2)
    local places, targets
    if #npcIds > 0 then
        places = npcPlaces(npcIds, onStep, origin)
        targets = targetsFrom(npcIds)
    else
        places = {}
        targets = JustLevelData.ObjectTargets(objectIds)
        for i = 1, #objectIds do
            local found = JustLevelData.SpawnsFor("object", objectIds[i], onStep, origin)
            for j = 1, #found do
                places[#places + 1] = found[j]
            end
            if type(onStep) == "function" then
                onStep()
            end
        end
    end
    if #places > 0 then
        giverCache[key] = { places, targets }
    end
    return places, targets
end

local nameCache = {}

-- Questie IdsByName is exact. Kill text often keeps a plural ("Matriarchs
-- slain"), so try the singular when the full string misses.
local function collectIdsByName(name, ids)
    local npc = dbNpc()
    local found = npc and call(npc.IdsByName, name)
    if type(found) ~= "table" then
        return
    end
    for i = 1, #found do
        if type(found[i]) == "number" and found[i] > 0 then
            ids[#ids + 1] = found[i]
        end
        if #ids >= 3 then
            break
        end
    end
end

local function npcIdsByName(name)
    if type(name) ~= "string" or name == "" then
        return {}
    end
    if nameCache[name] then
        return nameCache[name]
    end
    local ids = {}
    collectIdsByName(name, ids)
    if #ids == 0 then
        local singular = name:match("^(.+)s$")
        if type(singular) == "string" and singular ~= "" and singular ~= name then
            collectIdsByName(singular, ids)
        end
    end
    if #ids > 0 then
        nameCache[name] = ids
    end
    return ids
end

-- First Questie npc id for a camp mob name. Used when a kill/collect target
-- row has a name but no id (name-only fallback), so portraits can SetCreature
-- before a click.
function JustLevelData.NpcIdByName(name)
    local ids = npcIdsByName(name)
    return ids[1]
end

-- Exact name, or the spoken line with a place tacked on ("Name in the City").
local function idsNamed(ids, name)
    local matched = {}
    for i = 1, #(ids or {}) do
        local id = ids[i]
        if type(id) == "number" and id > 0 then
            local npc = npcName(id)
            local hit = npc == name
            if not hit and type(npc) == "string" and npc ~= "" and type(name) == "string" and #name > #npc then
                if name:sub(1, #npc) == npc then
                    local next = name:sub(#npc + 1, #npc + 1)
                    hit = next == " " or next == ","
                end
            end
            if hit then
                matched[#matched + 1] = id
                if #matched >= 3 then
                    break
                end
            end
        end
    end
    return matched
end

-- "Speak with" names one NPC. That id is already on the quest's objectives
-- or its giver. IdsByName walks the whole NPC table (~tens of ms), so it stays
-- the fallback and only runs after a frame tick can yield.
local function speakIds(questId, name, buckets, onStep)
    if type(buckets) == "table" and type(buckets.monster) == "table" then
        local pool = {}
        for i = 1, #buckets.monster do
            local row = buckets.monster[i]
            local ids = row and row.ids
            if type(ids) == "table" then
                for j = 1, #ids do
                    pool[#pool + 1] = ids[j]
                end
            end
        end
        local matched = idsNamed(pool, name)
        if #matched > 0 then
            return matched
        end
    end
    local quest = dbQuest()
    if type(quest) == "table" then
        local finished = idsNamed(idsOf(call(quest.finishedBy, questId), 1), name)
        if #finished > 0 then
            return finished
        end
        local started = idsNamed(idsOf(call(quest.startedBy, questId), 1), name)
        if #started > 0 then
            return started
        end
    end
    if type(onStep) == "function" then
        onStep()
    end
    -- Client text often keeps the place ("Tanis Alderwood in the Undercity").
    -- Strip that before the catalog walk so the cache key matches the NPC name.
    local core = name
    if type(name) == "string" then
        local stripped = name:match("^(.-) in the .+$")
            or name:match("^(.-) at .+$")
            or name:match("^(.-) in .+$")
        if type(stripped) == "string" then
            stripped = stripped:gsub("%s+$", "")
            if stripped ~= "" then
                core = stripped
            end
        end
    end
    local found = npcIdsByName(core)
    if #found == 0 and core ~= name then
        if type(onStep) == "function" then
            onStep()
        end
        found = npcIdsByName(name)
    end
    return found
end

local function rowsOf(group)
    local list = {}
    if type(group) ~= "table" then
        return list
    end
    for _, row in ipairs(group) do
        if type(row) == "table" then
            local ids = {}
            local first = row[1]
            if type(first) == "number" and first > 0 then
                ids[1] = first
            elseif type(first) == "table" then
                for _, id in ipairs(first) do
                    if type(id) == "number" and id > 0 then
                        ids[#ids + 1] = id
                    end
                end
            end
            if #ids > 0 then
                local extra = row[3]
                if type(extra) ~= "number" or extra <= 0 then
                    extra = nil
                end
                list[#list + 1] = { ids = ids, extra = extra }
            end
        end
    end
    return list
end

local function bucketsFor(questId)
    local quest = dbQuest()
    local objectives = (quest and call(quest.objectives, questId)) or {}
    local monster = rowsOf(objectives[1])
    local credit = rowsOf(objectives[5])
    for i = 1, #credit do
        monster[#monster + 1] = credit[i]
    end
    local itemRows = rowsOf(objectives[3])
    local fallback = JustLevelData.foreverQuestItems and JustLevelData.foreverQuestItems[questId]
    if type(fallback) == "table" then
        local have = {}
        for i = 1, #itemRows do
            local ids = itemRows[i].ids or {}
            for j = 1, #ids do
                have[ids[j]] = true
            end
        end
        for i = 1, #fallback do
            local itemId = tonumber(fallback[i])
            if itemId and itemId > 0 and not have[itemId] then
                itemRows[#itemRows + 1] = { ids = { itemId } }
                have[itemId] = true
            end
        end
    end
    return {
        monster = monster,
        object = rowsOf(objectives[2]),
        item = itemRows,
        spell = rowsOf(objectives[6]),
    }
end

-- Questie monster ids for a quest with no spawn expansion (inject overlap checks).
function JustLevelData.QuestKillNpcIds(questId)
    local set = {}
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return set
    end
    local buckets = bucketsFor(questId)
    for i = 1, #(buckets.monster or {}) do
        local ids = buckets.monster[i].ids
        if type(ids) == "table" then
            for j = 1, #ids do
                local npcId = tonumber(ids[j])
                if npcId and npcId > 0 then
                    set[npcId] = true
                end
            end
        end
    end
    return set
end

local function take(bucket, cursors, key)
    local rows = bucket[key]
    if not rows then
        return nil
    end
    cursors[key] = (cursors[key] or 0) + 1
    return rows[cursors[key]]
end

local function usedItems(cursors)
    if type(cursors) ~= "table" then
        return {}
    end
    if type(cursors.itemUsed) ~= "table" then
        cursors.itemUsed = {}
    end
    return cursors.itemUsed
end

local function itemNameOfId(id)
    local item = dbItem()
    local name = id and item and call(item.name, id)
    if type(name) == "string" and name ~= "" then
        return name
    end
    return nil
end

-- The log names the reagent ("Hatefury Horn: 0/10"), not the satyr that drops
-- it. Bind that label to the quest's item objective so a missing objective
-- type still finds the droppers. An item line whose text does not name one
-- takes the next unused row.
local function takeNamedItem(buckets, used, label)
    if type(label) ~= "string" or label == "" or type(used) ~= "table" then
        return nil
    end
    local rows = buckets and buckets.item or {}
    for i = 1, #rows do
        if not used[i] then
            local id = rows[i].ids and rows[i].ids[1]
            if itemNameOfId(id) == label then
                used[i] = true
                return id
            end
        end
    end
    return nil
end

local function takeNextItem(buckets, used)
    if type(used) ~= "table" then
        return nil
    end
    local rows = buckets and buckets.item or {}
    for i = 1, #rows do
        if not used[i] then
            used[i] = true
            return rows[i].ids and rows[i].ids[1]
        end
    end
    return nil
end

local function claimItem(buckets, cursors, label, byOrder)
    local used = usedItems(cursors)
    local id = takeNamedItem(buckets, used, label)
    if id or not byOrder then
        return id
    end
    return takeNextItem(buckets, used)
end

-- Forever often files an interact or item objective as type "event", and the
-- leaderboard label is not always the NPC or item name ("Farholde Scouts
-- rescued", the Bring Me His Head sentence). The next Questie creature or
-- item row still has the place. These hang off JustLevelData so the main
-- chunk stays under Lua 5.1's local limit.
function JustLevelData.UnusedMonster(buckets, cursors)
    local rows = buckets and buckets.monster
    if type(rows) ~= "table" then
        return false
    end
    local nextIndex = ((cursors and cursors.monster) or 0) + 1
    return rows[nextIndex] ~= nil
end

function JustLevelData.UnusedItem(buckets, cursors)
    local used = usedItems(cursors)
    local rows = buckets and buckets.item or {}
    for i = 1, #rows do
        if not used[i] then
            return true
        end
    end
    return false
end

function JustLevelData.NamedItemWaiting(buckets, cursors, label)
    if type(label) ~= "string" or label == "" then
        return false
    end
    local used = usedItems(cursors)
    local rows = buckets and buckets.item or {}
    for i = 1, #rows do
        if not used[i] then
            local id = rows[i].ids and rows[i].ids[1]
            if itemNameOfId(id) == label then
                return true
            end
        end
    end
    return false
end

local function keepPlaces(step, places)
    if type(step) == "table" and type(places) == "table" and #places > 0 then
        step.places = places
    end
end

local function normType(kind)
    if kind == "kill" or kind == "monster" then
        return "monster"
    end
    return kind or "event"
end

local function speakName(text)
    if type(text) ~= "string" then
        return nil
    end
    local name = text:match("^[Ss]peak with ([^%.%:]+)")
        or text:match("^[Tt]alk to ([^%.%:]+)")
        or text:match("^[Ss]peak to ([^%.%:]+)")
    if not name then
        return nil
    end
    name = name:gsub("%s+$", "")
    -- Forever/client lines keep the place on the spoken name. Drop it so the
    -- giver match and IdsByName key are the NPC alone.
    local stripped = name:match("^(.-) in the .+$")
        or name:match("^(.-) at .+$")
        or name:match("^(.-) in .+$")
    if type(stripped) == "string" then
        stripped = stripped:gsub("%s+$", "")
        if stripped ~= "" then
            name = stripped
        end
    end
    if name == "" then
        return nil
    end
    return name
end

local function clientObjectives(questId)
    if C_QuestLog and C_QuestLog.GetQuestObjectives then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, questId)
        if ok and type(list) == "table" then
            return list
        end
    end
    return nil
end

-- Live quest-log lines for one quest. Nil when the log cannot answer, so
-- Targets can use the last synced questObjectives lines. A missing answer
-- is not a kept-stop count.
function JustLevelData.QuestLogLines(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    local objectives = clientObjectives(questId)
    if type(objectives) ~= "table" or #objectives == 0 then
        return nil
    end
    if JustLevelFilter and JustLevelFilter.FormatObjectiveLines then
        return JustLevelFilter.FormatObjectiveLines(objectives)
    end
    return nil
end

-- Which quests are in the log, and whether each one is failed, ready, or
-- still open. Kill counts stay out, so 3/8 becoming 4/8 is the same log.
local function noteLogQuest(questId, info)
    local parts = reuse.logParts
    local state = info and info.isComplete
    local mark = "o"
    if state == -1 then
        mark = "f"
    elseif state == 1 or state == true then
        mark = "r"
    end
    local known, open = 0, 0
    local objectives = clientObjectives(questId)
    if type(objectives) == "table" then
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" then
                known = known + 1
                if not obj.finished then
                    open = open + 1
                end
            end
        end
    end
    if mark == "o" and known > 0 and open == 0 then
        mark = "r"
    end
    parts[#parts + 1] = string.format("%d:%s:%d:%d", questId, mark, known, open)
end

function JustLevelData.LogSignature()
    local parts = reuse.logParts
    if not parts then
        parts = {}
        reuse.logParts = parts
    end
    for i = #parts, 1, -1 do
        parts[i] = nil
    end
    eachLog(noteLogQuest)
    table.sort(parts)
    return table.concat(parts, ",")
end

local genN, genSum, genProg

local function noteLogGeneration(questId, info)
    genN = genN + 1
    genSum = genSum + (questId or 0)
    local state = info and info.isComplete
    if state == -1 then
        genProg = genProg + 3
    elseif state == 1 or state == true then
        genProg = genProg + 2
    else
        genProg = genProg + 1
    end
    local objectives = clientObjectives(questId)
    if type(objectives) == "table" then
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" then
                genProg = genProg + (tonumber(obj.numFulfilled) or 0) + (obj.finished and 17 or 0)
            end
        end
    end
end

-- Cheap log stamp: quest ids, completion, and objective counts. Unchanged
-- ticks can skip the route walk.
function JustLevelData.LogGeneration()
    genN, genSum, genProg = 0, 0, 0
    eachLog(noteLogGeneration)
    return genN, genSum, genProg
end

-- True when this quest is already in the character's quest log.
-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
function JustLevelData.QuestIsLogged(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return false
    end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, on = pcall(C_QuestLog.IsOnQuest, questId)
        if ok then
            return on and true or false
        end
    end
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questId)
        if ok then
            return type(index) == "number" and index > 0
        end
    end
    local found = false
    eachLog(function(id)
        if id == questId then
            found = true
        end
    end)
    return found
end

-- Overlay bag counts onto item objectives. Used for pre-accept profession
-- quests (Clamlette Surprise) where the client publishes 0/N until accept.
-- Caller decides when bag counts should win; does not re-check the log.
-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
-- Forever has C_Item.GetItemCount, not the global GetItemCount (#306 follow-up).
function JustLevelData.WithBagItemProgress(questId, objectives)
    questId = tonumber(questId)
    if not questId or type(objectives) ~= "table" or #objectives == 0 then
        return objectives
    end
    if not (JustLevelFilter and JustLevelFilter.ItemCount)
        and not (C_Item and C_Item.GetItemCount)
        and not GetItemCount then
        return objectives
    end
    local buckets = bucketsFor(questId)
    local used = {}
    local out = {}
    for i = 1, #objectives do
        local obj = objectives[i]
        if type(obj) ~= "table" then
            out[i] = obj
        else
            local copy = {
                text = obj.text,
                type = obj.type,
                numFulfilled = obj.numFulfilled,
                numRequired = obj.numRequired,
                finished = obj.finished and true or false,
            }
            local kind = normType(obj.type)
            local slain = JustLevelFilter.KillTargetName(obj.text)
            local label = JustLevelFilter.ObjectiveLabel(obj.text)
            local itemId
            if kind ~= "object" and kind ~= "monster" and not slain then
                itemId = takeNamedItem(buckets, used, label)
                if not itemId and kind == "item" then
                    itemId = takeNextItem(buckets, used)
                end
            end
            if itemId then
                copy.itemId = itemId
                local have = JustLevelFilter.ItemCount(itemId, false)
                local progress = JustLevelFilter.ObjectiveProgress(copy.numFulfilled, copy.numRequired, copy.text)
                local need = progress and progress.max
                if need and need > 0 then
                    if have > need then
                        have = need
                    end
                    copy.numFulfilled = have
                    copy.finished = have >= need
                end
            end
            out[i] = copy
        end
    end
    return out
end

-- Quest ids / item rows for the Targets pane Items section hang on `reuse`
-- so this file stays under Lua 5.1's 200-local limit.
function JustLevelData.TargetPaneQuestIds(steps, board)
    local ids = reuse.paneQuestIds
    local seen = reuse.paneQuestSeen
    if not ids then
        ids = {}
        reuse.paneQuestIds = ids
    else
        for i = #ids, 1, -1 do
            ids[i] = nil
        end
    end
    if not seen then
        seen = {}
        reuse.paneQuestSeen = seen
    else
        for key in pairs(seen) do
            seen[key] = nil
        end
    end
    local function push(step)
        if type(step) ~= "table" or step.skipped then
            return
        end
        local questId = tonumber(step.questId)
        if not questId or questId <= 0 or seen[questId] then
            return
        end
        -- Finished collect/kill stops drop off. Talk/train/buy cards still
        -- list reagents (Clamlette Surprise) while the pickup is open.
        local kind = step.kind
        local keep = JustLevelFilter.StepNeedsTarget(step)
        if not keep and (kind == "talk" or kind == "train" or kind == "buy") then
            keep = not step.objectiveDone
        end
        if not keep then
            return
        end
        seen[questId] = true
        ids[#ids + 1] = questId
    end
    if board and board.inArea and type(board.areaSteps) == "table" then
        for i = 1, #board.areaSteps do
            push(board.areaSteps[i])
        end
    end
    local front
    if JustLevelFilter.TargetStep then
        front = JustLevelFilter.TargetStep(steps)
    elseif steps then
        front = steps[1]
    end
    push(front)
    if steps and steps[1] and steps[1] ~= front then
        push(steps[1])
    end
    return ids
end

-- Steps whose `item` (special / source use button) should appear under Items.
-- Same sources as TargetPaneQuestIds: camp area rows, then the front target.
function JustLevelData.TargetPaneItemSteps(steps, board)
    local list = reuse.paneItemSteps
    local seen = reuse.paneItemStepSeen
    if not list then
        list = {}
        reuse.paneItemSteps = list
    else
        for i = #list, 1, -1 do
            list[i] = nil
        end
    end
    if not seen then
        seen = {}
        reuse.paneItemStepSeen = seen
    else
        for key in pairs(seen) do
            seen[key] = nil
        end
    end
    local function push(step)
        if type(step) ~= "table" or step.skipped or seen[step] then
            return
        end
        seen[step] = true
        list[#list + 1] = step
    end
    if board and board.inArea and type(board.areaSteps) == "table" then
        for i = 1, #board.areaSteps do
            push(board.areaSteps[i])
        end
    end
    local front
    if JustLevelFilter.TargetStep then
        front = JustLevelFilter.TargetStep(steps)
    elseif steps then
        front = steps[1]
    end
    push(front)
    if steps and steps[1] and steps[1] ~= front then
        push(steps[1])
    end
    return list
end

-- Quest items for the Targets pane Items section. Only usable special/source
-- tools (Empty Sampling Tube, Crate of Ghost Magnets, Bloodstone Choker,
-- Digging Claw) belong here from a live step.item. Collect objectives (Cliffspring River Sample, Ghost-o-plasm,
-- Silithid Eggs, kodo hides) already show under Targets and stay off Items.
-- Empty means the Items header should stay hidden. Collect-object tools still
-- open the pane when Targets has no creature rows (Egg Hunt / Silithid Mounds).
-- `steps` is optional: step.item from TargetPaneItemSteps covers special items
-- the log exposes when Questie sourceItemId is missing. Forever can leave bag
-- count at 0 for some quest-log special items while GetQuestLogSpecialItemInfo
-- still returns a link; those rows still belong under Items.
function JustLevelData.TargetPaneItems(questIds, steps)
    local items = reuse.paneItems
    local seen = reuse.paneItemSeen
    if not items then
        items = {}
        reuse.paneItems = items
    else
        for i = #items, 1, -1 do
            items[i] = nil
        end
    end
    if not seen then
        seen = {}
        reuse.paneItemSeen = seen
    else
        for key in pairs(seen) do
            seen[key] = nil
        end
    end
    if not (JustLevelFilter and JustLevelFilter.ItemCount)
        and not (C_Item and C_Item.GetItemCount)
        and not GetItemCount then
        return items
    end
    -- `heldFloor` covers quest-log special / use items whose bag count stays 0
    -- on Forever while the card still has a live use item (Binding choker,
    -- Digging Claw, Ghost Magnets crate, Empty Sampling Tube).
    local function pushUsable(itemId, name, heldFloor)
        itemId = tonumber(itemId)
        if not itemId or itemId <= 0 or seen[itemId] then
            return
        end
        local have = JustLevelFilter.ItemCount(itemId, false)
        if (not have or have <= 0) and heldFloor and heldFloor > 0 then
            have = heldFloor
        end
        if not have or have <= 0 then
            return
        end
        seen[itemId] = true
        if type(name) ~= "string" or name == "" then
            name = itemNameOfId(itemId) or "Quest item"
        end
        items[#items + 1] = {
            id = itemId,
            name = name,
            have = have,
            usable = true,
        }
    end
    -- Special / use item on the card (GetQuestLogSpecialItemInfo / attachItem /
    -- Questie spell stamp). A live step.item always belongs under Items, even
    -- when Forever leaves Unique tools at bag count 0 and the special-item API
    -- is quiet.
    if type(steps) == "table" then
        for i = 1, #steps do
            local step = steps[i]
            local item = step and step.item
            if type(item) == "table" then
                pushUsable(item.id, item.name, 1)
            end
        end
    end
    if type(questIds) ~= "table" or #questIds == 0 then
        return items
    end
    -- Questie source item given on accept (same tool when no step.item yet).
    -- Still needs a bag count: without a card stamp there is no use-button signal.
    local quest = dbQuest()
    for q = 1, #questIds do
        local questId = tonumber(questIds[q])
        if questId and questId > 0 and quest then
            pushUsable(call(quest.sourceItemId, questId))
        end
    end
    return items
end

-- Live quest-log lines for a card. Nil when the log has fewer than two,
-- so a one-objective step keeps the single detail it already shows.
-- Before accept, item objectives use bag counts so profession rank cards
-- show reagents already in bags (Clamlette Surprise Giant Egg / Clam Meat).
function JustLevelData.QuestObjectiveLines(questId)
    if type(questId) ~= "number" then
        return nil
    end
    local objectives = clientObjectives(questId)
    if not JustLevelData.QuestIsLogged(questId) then
        objectives = JustLevelData.WithBagItemProgress(questId, objectives)
    end
    local lines = JustLevelFilter.FormatObjectiveLines(objectives)
    if not lines or #lines < 2 then
        return nil
    end
    return lines
end

local function objectivesDone(questId)
    return JustLevelFilter.ObjectivesComplete(clientObjectives(questId))
end

local function progressChanged(before, after)
    local bc = before and tonumber(before.cur)
    local bm = before and tonumber(before.max)
    local ac = after and tonumber(after.cur)
    local am = after and tonumber(after.max)
    if not ac or not am then
        return false
    end
    return bc ~= ac or bm ~= am
end

local function stepSatisfied(step)
    if type(step) ~= "table" then
        return false
    end
    if step.objectiveDone then
        return true
    end
    local progress = step.progress
    local cur = progress and tonumber(progress.cur)
    local max = progress and tonumber(progress.max)
    if not cur or not max or max <= 0 then
        return false
    end
    return cur >= max
end

-- The last item often arrives as finished=true while the count is still one short,
-- or with no count at all (use the quest item). Show the objective as full.
local function fulfilledProgress(obj, step)
    local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
    if type(obj) ~= "table" or not obj.finished then
        return progress
    end
    if progress and progress.cur < progress.max then
        progress.cur = progress.max
        return progress
    end
    if progress then
        return progress
    end
    local max = step and step.progress and tonumber(step.progress.max)
    if max and max > 0 then
        return { cur = max, max = max }
    end
    return nil
end

-- Client "ready for turn-in" marks. Matches isReady's API checks so the pane
-- can finish a card when the tracker flips before GetQuestObjectives catches up
-- (Raptor Mastery stuck at 9/10 while Blizzard already says Ready for turn-in).
local function clientQuestReady(questId)
    if type(IsQuestComplete) == "function" then
        local ok, result = pcall(IsQuestComplete, questId)
        if ok and result then
            return true
        end
    end
    if C_QuestLog and C_QuestLog.IsComplete then
        local ok, result = pcall(C_QuestLog.IsComplete, questId)
        if ok and result then
            return true
        end
    end
    if C_QuestLog and C_QuestLog.ReadyForTurnIn then
        local ok, result = pcall(C_QuestLog.ReadyForTurnIn, questId)
        if ok and result then
            return true
        end
    end
    return false
end

local function questObjectivesReady(questId, logReady)
    if objectivesDone(questId) then
        return true
    end
    if logReady and logReady[questId] then
        return true
    end
    return clientQuestReady(questId)
end

-- Bind a collect camp to the item its droppers yield. Targets and Sync
-- both need that identity after a rewritten detail line.
function JustLevelData.NoteCollectItem(step, itemId)
    itemId = tonumber(itemId)
    if type(step) ~= "table" or not itemId or itemId <= 0 then
        return
    end
    step.collectItemId = itemId
    -- Prefer the log label so pane lines still match when Questie spells
    -- the item differently (Lake Skulker Moss / Lake Skullker Moss).
    local name = JustLevelFilter.ObjectiveLabel(step.detail)
    if type(name) ~= "string" or name == "" then
        name = itemNameOfId(itemId)
    end
    if type(name) == "string" and name ~= "" then
        step.collectItemName = name
    end
end

local function matchProgressObjective(step, objectives, used)
    if type(objectives) ~= "table" then
        return nil, nil
    end
    local want = step and step.collectItemName
    if (type(want) ~= "string" or want == "") and step and step.collectItemId then
        want = itemNameOfId(step.collectItemId)
    end
    if type(want) ~= "string" or want == "" then
        want = JustLevelFilter.KillTargetName(step and step.detail)
            or JustLevelFilter.ObjectiveLabel(step and step.detail)
    end
    if want then
        for i = 1, #objectives do
            if not used[i] and type(objectives[i]) == "table" then
                local obj = objectives[i]
                local have = JustLevelFilter.KillTargetName(obj.text)
                    or JustLevelFilter.ObjectiveLabel(obj.text)
                if have and have == want then
                    return i, obj
                end
            end
        end
    end
    -- Guide kill lines name the drop item ("Kill Ricter for the Bloodstone
    -- Marble") even when the log line is the item, not the mob.
    if type(step) == "table" and type(step.detail) == "string" then
        for i = 1, #objectives do
            if not used[i] and type(objectives[i]) == "table" then
                local label = JustLevelFilter.ObjectiveLabel(objectives[i].text)
                if type(label) == "string" and #label >= 4 and step.detail:find(label, 1, true) then
                    return i, objectives[i]
                end
            end
        end
    end
    -- A collect camp already knows its item. Do not give it the next unused
    -- /N line: Lake Creeper Moss at 4/6 would otherwise keep that count after
    -- matching Lake Skullker Moss at 0/6, because both goals share a max of 6.
    if step and (step.collectItemId or (type(step.collectItemName) == "string" and step.collectItemName ~= "")) then
        return nil, nil
    end
    for i = 1, #objectives do
        if not used[i] and type(objectives[i]) == "table" then
            local obj = objectives[i]
            local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
            if progress then
                return i, obj
            end
        end
    end
    return nil, nil
end

-- Update counts on the listed steps from the quest log. Does not rebuild the route.
-- Returns changed step indexes, whether the whole quest just finished (rebuild +
-- fade/slide), and the indexes that should run that completion sequence.
-- Partial objective finishes stay in changed only so the pane green-blinks
-- without dropping the card or sliding neighbors.
local syncAny, syncAnyCompleted, syncFinished

local function noteCompleted(index)
    reuse.syncCompleted[index] = true
    syncAnyCompleted = true
    reuse.syncChanged[index] = true
    syncAny = true
    syncFinished = true
end

local function noteFinished(step, index, animate)
    -- Already marked done on an earlier tick (dedicated stop finished before
    -- Ready for turn-in). When the quest is ready now, still run fade/slide
    -- once; otherwise SyncQuestProgress never DropFinished / rebuilds and the
    -- last kill card stays stuck (Cleansing of the Infected 19/20).
    if step.objectiveDone then
        if animate and not step.readySequence then
            step.readySequence = true
            noteCompleted(index)
        end
        return
    end
    local max = step.progress and tonumber(step.progress.max)
    local cur = step.progress and tonumber(step.progress.cur)
    if max and max > 0 and (not cur or cur < max) then
        step.progress = { cur = max, max = max }
    end
    if step.progress and type(step.detail) == "string" and not step.instruction then
        local detail = JustLevelFilter.ObjectiveDetail(step.detail, step.progress)
        if detail then
            step.detail = detail
        end
    end
    step.objectiveDone = true
    -- Fade/slide and route rebuild only when the quest is ready for turn-in
    -- (or every objective line is done). One of several objectives finishing
    -- blinks green and leaves the card put (no DropFinishedObjectives reflow
    -- that looks like a slide).
    if animate then
        step.readySequence = true
        noteCompleted(index)
        return
    end
    reuse.syncChanged[index] = true
    syncAny = true
end

local function syncRow(index, step)
    local rows = reuse.syncRows
    local n = (reuse.syncRowN or 0) + 1
    reuse.syncRowN = n
    local row = rows[n]
    if not row then
        row = {}
        rows[n] = row
    end
    row.index = index
    row.step = step
    return row
end

local function syncList(questId)
    local byQuest = reuse.syncByQuest
    local list = byQuest[questId]
    if list then
        return list
    end
    local lists = reuse.syncLists
    local n = (reuse.syncListN or 0) + 1
    reuse.syncListN = n
    list = lists[n]
    if not list then
        list = {}
        lists[n] = list
    else
        for i = #list, 1, -1 do
            list[i] = nil
        end
    end
    byQuest[questId] = list
    return list
end

function JustLevelData.SyncProgress(steps, opts)
    if type(steps) ~= "table" then
        return nil, false, nil
    end
    local unloggedOnly = type(opts) == "table" and opts.unloggedOnly and true or false
    if not reuse.syncChanged then
        reuse.syncChanged = {}
        reuse.syncCompleted = {}
        reuse.syncByQuest = {}
        reuse.syncLists = {}
        reuse.syncRows = {}
    end
    clearReuse(reuse.syncChanged)
    clearReuse(reuse.syncCompleted)
    clearReuse(reuse.syncByQuest)
    reuse.syncListN = 0
    reuse.syncRowN = 0
    syncAny = false
    syncAnyCompleted = false
    syncFinished = false
    local function sharedMobObjectiveLists(step, objectives)
        local lists = { objectives }
        if type(step) == "table" and type(step.sharedMobQuests) == "table" then
            for si = 1, #step.sharedMobQuests do
                lists[#lists + 1] = clientObjectives(step.sharedMobQuests[si])
            end
        end
        return lists
    end
    local function sharedMobKillStillOpen(step, objectives)
        if type(step) ~= "table" or type(step.sharedMobQuests) ~= "table" or #step.sharedMobQuests == 0 then
            return false
        end
        return JustLevelFilter.SharedMobKillStillOpen(step, sharedMobObjectiveLists(step, objectives))
    end
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and type(step.questId) == "number" and not step.skipped
            and not step.gatherList
            and step.kind ~= "pickup" and step.kind ~= "turnin" and step.kind ~= "enter" then
            local list = syncList(step.questId)
            list[#list + 1] = syncRow(i, step)
        end
    end

    -- One log walk: Forever often sets info.isComplete / Ready for turn-in a
    -- tick before GetQuestObjectives publishes finished=true and a full count.
    local logReady = reuse.syncLogReady
    if not logReady then
        logReady = {}
        reuse.syncLogReady = logReady
    else
        clearReuse(logReady)
    end
    local logSeen = reuse.syncLogSeen
    if not logSeen then
        logSeen = {}
        reuse.syncLogSeen = logSeen
    else
        clearReuse(logSeen)
    end
    eachLog(function(questId, info, index)
        logSeen[questId] = true
        if isReady(info, questId, index) then
            logReady[questId] = true
        end
    end)

    for questId, list in pairs(reuse.syncByQuest) do
        local logged = logSeen[questId] and true or false
        -- Turned-in / flagged complete: finish any kill/item cards still on the
        -- pane so DropFinishedObjectives can leave even when GetQuestObjectives
        -- never published 20/20 (stuck last objective after hand-in).
        if isCompleted(questId) then
            for i = 1, #list do
                noteFinished(list[i].step, list[i].index, true)
            end
        -- BAG_UPDATE / loot only needs pre-accept reagent cards. Syncing
        -- logged quests there republished stale 0/N rows and wiped the pane.
        elseif unloggedOnly and logged then
            -- Logged loot sync stays off so a stale 0/N cannot wipe the pane.
            -- Hidden required keys are not log lines; bag counts still decide
            -- whether the drop mobs stay on Targets.
            -- Prep notices follow the bags even after the quest is accepted.
            for i = 1, #list do
                local step = list[i].step
                if step and step.bagTrack and JustLevelData.dungeonGuide.syncPrep(step) then
                    reuse.syncChanged[list[i].index] = true
                    syncAny = true
                end
                local itemId = step and tonumber(step.requiredSource)
                if itemId and itemId > 0 and not step.objectiveDone then
                    local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, false) or 0
                    if have and have > 0 then
                        step.progress = { cur = 1, max = 1 }
                        noteFinished(step, list[i].index, false)
                    end
                end
            end
        elseif not (unloggedOnly and logged) then
            local objectives = clientObjectives(questId)
            if type(objectives) ~= "table" then
                objectives = {}
            end
            -- Pre-accept profession cards: bag counts fill item objectives.
            if not logged then
                objectives = JustLevelData.WithBagItemProgress(questId, objectives) or objectives
            end
            local used = reuse.syncUsed
            if not used then
                used = {}
                reuse.syncUsed = used
            else
                clearReuse(used)
            end
            local wasComplete = true
            for i = 1, #list do
                local step = list[i].step
                -- objectiveDone without readySequence still needs the ready
                -- fade/slide; treat that as incomplete for this gate.
                if not stepSatisfied(step) or (step.objectiveDone and not step.readySequence) then
                    wasComplete = false
                end
            end
            local ready = questObjectivesReady(questId, logReady)
            local allDone = JustLevelFilter.ObjectivesComplete(objectives)
            for i = 1, #list do
                local step = list[i].step
                local index = list[i].index
                -- Pre-accept talk/train/buy cards only refresh questObjectives.
                -- Binding a reagent line onto the talk step would finish it from
                -- one bag stack (Giant Egg 12/12 while Clam Meat is still short).
                local kind = step.kind
                if step.bagTrack then
                    if JustLevelData.dungeonGuide.syncPrep(step) then
                        reuse.syncChanged[index] = true
                        syncAny = true
                    end
                elseif step.requiredSource then
                    -- Key collects are not quest-log lines. Matching them to
                    -- Rescue Drull would finish the wrong card.
                    local itemId = tonumber(step.requiredSource)
                    local have = itemId and JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, false) or 0
                    if have and have > 0 then
                        step.progress = { cur = 1, max = 1 }
                        if not step.objectiveDone then
                            noteFinished(step, index, false)
                        end
                    end
                elseif not logged and (kind == "talk" or kind == "train" or kind == "buy") then
                    -- questObjectives below still update the multi-line card
                else
                    local at, obj = matchProgressObjective(step, objectives, used)
                    if at and obj then
                        used[at] = true
                        if step.kind == "item" then
                            local itemLabel = JustLevelFilter.ObjectiveLabel(obj.text)
                            if itemLabel then
                                step.collectItemName = itemLabel
                            end
                        end
                        local wasSatisfied = stepSatisfied(step)
                        local before = step.progress
                        local beforeDetail = step.detail
                        -- Quest ready while the objective row is still one short:
                        -- paint the full count now instead of waiting on finished=.
                        local progressObj = obj
                        if (ready or allDone) and not obj.finished then
                            progressObj = {
                                text = obj.text,
                                numFulfilled = obj.numFulfilled,
                                numRequired = obj.numRequired,
                                finished = true,
                            }
                        end
                        local progress = fulfilledProgress(progressObj, step)
                        if progress then
                            -- Keep the higher count when the client briefly
                            -- republishes a lower fulfilled value for the same
                            -- goal (loot / bag sync before the log settles).
                            local bc = before and tonumber(before.cur)
                            local bm = before and tonumber(before.max)
                            local ac = tonumber(progress.cur)
                            local am = tonumber(progress.max)
                            local beforeLabel = JustLevelFilter.ObjectiveLabel(beforeDetail)
                            local nextLabel = JustLevelFilter.ObjectiveLabel(obj.text)
                            local sameGoal = not beforeLabel or not nextLabel or beforeLabel == nextLabel
                            if step.collectItemName and nextLabel and step.collectItemName ~= nextLabel then
                                sameGoal = false
                            end
                            if sameGoal and bc and bm and ac and am and bm == am and ac < bc
                                and not (ready or allDone or obj.finished) then
                                progress = before
                            else
                                step.progress = progress
                            end
                            if progressChanged(before, step.progress) then
                                reuse.syncChanged[index] = true
                                syncAny = true
                            end
                        end
                        if type(obj.text) == "string" and obj.text ~= "" and not step.buyFrom and not step.instruction then
                            local detail = JustLevelFilter.ObjectiveDetail(obj.text, step.progress or progress)
                            if detail then
                                step.detail = detail
                            elseif not step.detail or step.detail == "" then
                                step.detail = obj.text
                            end
                            -- Guide wording → "5/6 Boar Meat" must refresh the card
                            -- without a green flash. BAG_UPDATE / loot always Sync;
                            -- only count changes and finished objectives light rows.
                            if step.detail ~= beforeDetail then
                                syncAny = true
                            end
                        end
                        if not wasSatisfied and (ready or allDone or obj.finished or stepSatisfied(step)) then
                            if sharedMobKillStillOpen(step, objectives) then
                                reuse.syncChanged[index] = true
                                syncAny = true
                            elseif ready or allDone then
                                noteFinished(step, index, true)
                            elseif JustLevelFilter.ClusterStillOpen(step, objectives) then
                                -- Cathedral pair: one boss down, the other still
                                -- up. Keep the shared stop and both targets.
                                reuse.syncChanged[index] = true
                                syncAny = true
                            elseif #list == 1 and #objectives >= 2 then
                                -- Multi-objective card: one line done, siblings
                                -- still open. Blink only; keep the card working.
                                reuse.syncChanged[index] = true
                                syncAny = true
                            else
                                -- Dedicated stop finished; mark done for
                                -- targeting, leave the card until turn-in ready.
                                noteFinished(step, index, false)
                            end
                        end
                    end
                end
            end
            if not wasComplete and ready then
                for i = 1, #list do
                    local row = list[i]
                    local st = row.step
                    if sharedMobKillStillOpen(st, objectives) then
                        reuse.syncChanged[row.index] = true
                        syncAny = true
                    else
                        -- Finished on an earlier partial tick; still slide now.
                        -- noteFinished animates already-done steps that never ran
                        -- the ready sequence (readySequence gate inside).
                        noteFinished(st, row.index, true)
                    end
                end
            end
            -- The route walks one stop. The card still lists every objective.
            local lines = JustLevelFilter.FormatObjectiveLines(objectives)
            if (ready or allDone) and lines then
                for i = 1, #lines do
                    local line = lines[i]
                    if type(line) == "table" and not line.finished then
                        line.finished = true
                        local progress = line.progress
                        if progress and tonumber(progress.max) and progress.cur < progress.max then
                            progress.cur = progress.max
                            local detail = JustLevelFilter.ObjectiveDetail(line.text or line.detail, progress)
                            if detail then
                                line.detail = detail
                            end
                        end
                    end
                end
            end
            if lines and #lines >= 2 then
                -- Same log order: keep a higher count when the client briefly
                -- republishes 0/N for a multi-objective card.
                local prior = list[1] and list[1].step and list[1].step.questObjectives
                if type(prior) == "table" and #prior == #lines and not ready and not allDone then
                    local merged = {}
                    for li = 1, #lines do
                        local neu = lines[li]
                        local old = prior[li]
                        local np = neu and neu.progress
                        local op = old and old.progress
                        local oc = op and tonumber(op.cur)
                        local om = op and tonumber(op.max)
                        local nc = np and tonumber(np.cur)
                        local nm = np and tonumber(np.max)
                        if oc and om and nc and nm and om == nm and oc > nc
                            and not (neu and neu.finished) then
                            merged[li] = old
                        else
                            merged[li] = neu
                        end
                    end
                    lines = merged
                end
                local stamp = JustLevelFilter.ObjectiveLinesStamp(lines)
                for i = 1, #list do
                    local step = list[i].step
                    local shown = lines
                    if step.bagTrack then
                        -- Prep notices keep the bag counts, not the quest log.
                        shown = step.questObjectives
                    elseif step.dungeonGather then
                        -- The instance card stays on this material. The rest of
                        -- the log belongs to the class guide.
                        shown = nil
                    end
                    local had = type(step.questObjectives) == "table"
                    if step.dungeonGather then
                        if had then
                            syncAny = true
                        end
                    elseif had and JustLevelFilter.ObjectiveLinesStamp(step.questObjectives) ~= stamp then
                        reuse.syncChanged[list[i].index] = true
                        syncAny = true
                    elseif not had then
                        -- First time the log publishes the rest of the quest.
                        -- Refresh the card without flashing it as new progress.
                        syncAny = true
                    end
                    step.questObjectives = shown
                end
            end
        end
    end
    local gatherMoved = false
    if JustLevelGuides and JustLevelGuides.RetargetGather then
        local loggedNow, readyNow = {}, {}
        eachLog(function(questId, info, index)
            loggedNow[questId] = true
            if isReady(info, questId, index) then
                readyNow[questId] = true
            end
        end)
        gatherMoved = JustLevelGuides.RetargetGather(steps, loggedNow, readyNow, nil) and true or false
    end
    if JustLevelProfessions and JustLevelProfessions.RetargetAngler
        and JustLevelProfessions.RetargetAngler(steps) then
        gatherMoved = true
    end
    if gatherMoved then
        syncAny = true
    end
    if JustLevelData.FilterCollectSteps(steps) then
        syncAny = true
    end
    if not syncAny then
        return nil, syncFinished, nil
    end
    return reuse.syncChanged, syncFinished, syncAnyCompleted and reuse.syncCompleted or nil, gatherMoved
end

local function triggerPlaces(questId, onStep)
    if type(onStep) == "function" then
        onStep()
    end
    local quest = dbQuest()
    local trigger = call(quest.triggerEnd, questId)
    if type(trigger) ~= "table" then
        return {}
    end
    return placesFromSpawns(trigger[2], onStep)
end

-- `origin` prefers the player's map on SpawnsFor the way kill/talk already do.
-- Item objectives (WANTED: Baron Longshore / Parts and Pieces) used to merge
-- full cached world NPC lists, then choosePlace paid the world walk under the
-- quest-log note before ClosestPlace noted once.
-- Questie usually returns an array. Forever corrections sometimes ship a
-- creature/object-id hash ({ [id] = true }); ipairs alone would miss every id.
-- Used for both npcDrops and objectDrops (chests/crates that yield turn-in items).
local function collectDropNpcIds(raw, limit)
    local ids, seen = {}, {}
    if type(raw) ~= "table" then
        return ids
    end
    -- A missing limit keeps the old six-id default. Zero means every drop id,
    -- which collect targets use so a later camp is not cut off the pane.
    if limit == nil then
        limit = 6
    else
        limit = tonumber(limit) or 6
    end
    local capped = limit > 0
    local function add(id)
        id = tonumber(id)
        if not id or id <= 0 or seen[id] then
            return
        end
        seen[id] = true
        ids[#ids + 1] = id
    end
    for _, id in ipairs(raw) do
        add(id)
        if capped and #ids >= limit then
            return ids
        end
    end
    if #ids == 0 then
        for key, value in pairs(raw) do
            if type(key) == "number" then
                add(key)
            end
            if type(value) == "number" then
                add(value)
            end
            if capped and #ids >= limit then
                break
            end
        end
        if not capped then
            table.sort(ids)
        end
    end
    return ids
end

-- Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
-- Vendor ids for a quest item, kept to NPCs this faction can buy from.
function JustLevelData.ItemVendorIds(itemId)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 then
        return {}
    end
    local item = dbItem()
    local ids = collectDropNpcIds(item and call(item.vendors, itemId), 0)
    if #ids == 0 then
        local fallback = JustLevelData.foreverItemVendors and JustLevelData.foreverItemVendors[itemId]
        ids = collectDropNpcIds(fallback, 0)
    end
    if #ids == 0 then
        return ids
    end
    local npc = dbNpc()
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    local kept = {}
    for i = 1, #ids do
        local friendly = npc and call(npc.friendlyToFaction, ids[i])
        local skip = (faction == "Horde" and friendly == "A")
            or (faction == "Alliance" and friendly == "H")
        if not skip then
            kept[#kept + 1] = ids[i]
        end
    end
    if #kept == 0 then
        return ids
    end
    return kept
end

-- True when the item is bought and has no creature or object drop.
function JustLevelData.ItemSoldByVendor(itemId)
    local vendors = JustLevelData.ItemVendorIds(itemId)
    if #vendors == 0 then
        return false
    end
    local item = dbItem()
    local drops = collectDropNpcIds(item and call(item.npcDrops, itemId), 1)
    local objects = collectDropNpcIds(item and call(item.objectDrops, itemId), 1)
    return #drops == 0 and #objects == 0
end

-- Profession books already say "Buy X from Y". Quest buys use that line.
function JustLevelData.ApplyVendorBuy(step)
    local itemId = step and tonumber(step.collectItemId)
    if not itemId or not JustLevelData.ItemSoldByVendor(itemId) then
        return
    end
    local name = step.collectItemName
    if type(name) ~= "string" or name == "" then
        name = itemNameOfId(itemId) or "the item"
    end
    local who
    if type(step.npcId) == "number" and step.npcId > 0 then
        who = npcName(step.npcId)
    elseif step.targets and step.targets[1] then
        who = step.targets[1].name
    end
    if type(who) == "string" and who ~= "" and not who:match("^NPC ") then
        step.detail = "Buy " .. name .. " from " .. who
        step.buyFrom = who
    else
        step.detail = "Buy " .. name
        step.buyFrom = true
    end
end

local function itemSource(itemId, onStep, origin)
    if type(onStep) == "function" then
        onStep()
    end
    local item = dbItem()
    local drops = item and call(item.npcDrops, itemId)
    -- Targets keep the full drop list. GPS only expands a few NPCs — Hungry!
    -- (Bramble 1.1.18) still paid rawSpawns×1 / ClosestPlace×1 overruns while
    -- decoding six drop tables under "reading the quest log". JA-167 capped
    -- GPS at 4; placeCap 2 still left 180 quest-log overruns (max 34 ms). One
    -- GPS expand is enough to pin a camp; idle prefetch warms the rest.
    -- Satyr Horns drops from 18 satyrs. The old six-id cut left Bleakheart
    -- names off the targeting pane, and targetsFrom stops at eight.
    local places, targets = {}, {}
    local ids = collectDropNpcIds(drops, 0)
    if #ids > 0 then
        local placeIds = {}
        local placeCap = 1
        for i = 1, #ids do
            if #placeIds >= placeCap then
                break
            end
            placeIds[#placeIds + 1] = ids[i]
        end
        places = npcPlaces(placeIds, onStep, origin)
        local named = {}
        local memo = JustLevelData.spawnRawMemo and JustLevelData.spawnRawMemo.npc
        for i = 1, #ids do
            local dropName = npcName(ids[i])
            if not named[dropName] then
                named[dropName] = true
                targets[#targets + 1] = { npcId = ids[i], name = dropName }
            end
            if i > 1 then
                if memo and memo[ids[i]] ~= nil then
                    local extra = npcPlaces({ ids[i] }, onStep, origin)
                    for j = 1, #extra do
                        places[#places + 1] = extra[j]
                    end
                elseif i <= 32 then
                    JustLevelData.QueueSpawnPrefetch("npc", ids[i])
                end
            end
        end
    end
    -- Chests / crates / corpses that yield the turn-in item. Forever often
    -- ships objectDrops as a creature-id hash; ipairs alone missed every id
    -- (same shape as npcDrops). Merge with NPC camps so an object-only or
    -- mixed source still gets a waypoint. Names stay complete; cold object
    -- expands stay at four so the quest-log note does not decode every chest.
    local objectIds = collectDropNpcIds(item and call(item.objectDrops, itemId), 0)
    local objectMemo = JustLevelData.spawnRawMemo and JustLevelData.spawnRawMemo.object
    for i = 1, #objectIds do
        if i <= 4 or (objectMemo and objectMemo[objectIds[i]] ~= nil) then
            local found = JustLevelData.SpawnsFor("object", objectIds[i], onStep, origin)
            for j = 1, #found do
                places[#places + 1] = found[j]
            end
        elseif i <= 32 then
            JustLevelData.QueueSpawnPrefetch("object", objectIds[i])
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    if #targets == 0 and #objectIds > 0 then
        local objectNamed = {}
        for i = 1, #objectIds do
            local objectName = JustLevelData.ObjectName(objectIds[i])
            if not objectNamed[objectName] then
                objectNamed[objectName] = true
                targets[#targets + 1] = { objectId = objectIds[i], name = objectName }
            end
        end
    end
    -- Bought quest items have no drop camp. Pin the vendor instead.
    if #ids == 0 and #objectIds == 0 then
        local vendorIds = JustLevelData.ItemVendorIds(itemId)
        if #vendorIds > 0 then
            places = npcPlaces(vendorIds, onStep, origin)
            targets = targetsFrom(vendorIds)
        end
    end
    return places, targets
end

-- Quest item ids still short on this quest, plus which NPCs and objects drop
-- each of those items. Nil when the log or Questie cannot name the items.
function JustLevelData.NeededCollectDrops(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    local objectives = clientObjectives(questId)
    if type(objectives) ~= "table" or #objectives == 0 then
        return nil
    end
    local buckets = bucketsFor(questId)
    local rows = buckets and buckets.item or {}
    if #rows == 0 then
        return nil
    end
    local needed, questItems = {}, {}
    for r = 1, #rows do
        local ids = rows[r].ids or {}
        for j = 1, #ids do
            local itemId = tonumber(ids[j])
            if itemId and itemId > 0 then
                questItems[#questItems + 1] = itemId
                needed[itemId] = true
            end
        end
    end
    if #questItems == 0 then
        return nil
    end
    local used = {}
    for i = 1, #objectives do
        local obj = objectives[i]
        if type(obj) == "table" then
            local kind = normType(obj.type)
            local label = JustLevelFilter.ObjectiveLabel(obj.text)
            local slain = JustLevelFilter.KillTargetName(obj.text)
            local itemId
            if kind ~= "object" and kind ~= "monster" and not slain then
                itemId = takeNamedItem(buckets, used, label)
                if not itemId and kind == "item" then
                    itemId = takeNextItem(buckets, used)
                elseif not itemId and kind ~= "item" and JustLevelData.NamedItemWaiting(buckets, { itemUsed = used }, label) then
                    itemId = takeNamedItem(buckets, used, label)
                elseif not itemId and kind ~= "item" and not JustLevelData.UnusedMonster(buckets, { monster = 0 }) then
                    itemId = takeNextItem(buckets, used)
                end
            end
            if itemId then
                local done = JustLevelFilter.ObjectiveLineDone(obj)
                if not done then
                    local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
                    local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, false) or 0
                    if progress and have and have >= progress.max then
                        done = true
                    end
                end
                if done then
                    needed[itemId] = nil
                end
            end
        end
    end
    local dropNpc, dropObject = {}, {}
    local item = dbItem()
    for i = 1, #questItems do
        local itemId = questItems[i]
        local npcIds = collectDropNpcIds(item and call(item.npcDrops, itemId), 0)
        for n = 1, #npcIds do
            local npcId = npcIds[n]
            local set = dropNpc[npcId]
            if not set then
                set = {}
                dropNpc[npcId] = set
            end
            set[itemId] = true
        end
        local objectIds = collectDropNpcIds(item and call(item.objectDrops, itemId), 0)
        for n = 1, #objectIds do
            local objectId = objectIds[n]
            local set = dropObject[objectId]
            if not set then
                set = {}
                dropObject[objectId] = set
            end
            set[itemId] = true
        end
    end
    return needed, dropNpc, dropObject
end

-- Keep a collect or kill-for-item target while that creature still drops an
-- item the quest needs. A mob that drops several needed items stays until
-- every one of those items is in. Pure kill targets are left alone.
function JustLevelData.KeepNeededDropTargets(step)
    if type(step) ~= "table" or not JustLevelFilter.IsMobCamp or not JustLevelFilter.IsMobCamp(step.kind) then
        return false
    end
    local targets = step.targets
    if type(targets) ~= "table" or #targets == 0 then
        return false
    end
    local needed, dropNpc, dropObject = JustLevelData.NeededCollectDrops(step.questId)
    if not needed then
        return false
    end
    local kept, changed = {}, false
    for i = 1, #targets do
        local target = targets[i]
        local keep = true
        if type(target) == "table" then
            local drops
            local npcId = tonumber(target.npcId)
            if (not npcId or npcId <= 0) and type(target.name) == "string" and target.name ~= "" then
                npcId = JustLevelData.NpcIdByName(target.name)
            end
            if npcId and npcId > 0 then
                drops = dropNpc[npcId]
            end
            if not drops then
                local objectId = tonumber(target.objectId)
                if objectId and objectId > 0 then
                    drops = dropObject[objectId]
                end
            end
            if drops then
                keep = false
                for itemId in pairs(drops) do
                    if needed[itemId] then
                        keep = true
                        break
                    end
                end
            end
        end
        if keep then
            kept[#kept + 1] = target
        else
            changed = true
        end
    end
    if changed then
        step.targets = kept
    end
    return changed
end

-- A finished kill leaves Targets. A card that still covers another open
-- kill of the same quest, such as Elemental Slave after Dalaran Summoner,
-- names that remaining creature instead.
function JustLevelData.KeepNeededKillTargets(step)
    if type(step) ~= "table" or step.kind ~= "kill" or step.objectiveDone or step.skipped then
        return false
    end
    local questId = tonumber(step.questId)
    if not questId or questId <= 0 then
        return false
    end
    local objectives = clientObjectives(questId)
    if type(objectives) ~= "table" or #objectives == 0 then
        return false
    end
    local function killName(text)
        return JustLevelFilter.KillTargetName(text) or JustLevelFilter.ObjectiveLabel(text)
    end
    local function sameName(left, right)
        if type(left) ~= "string" or type(right) ~= "string" or left == "" or right == "" then
            return false
        end
        if left == right then
            return true
        end
        return left .. "s" == right or right .. "s" == left
    end
    local doneName, openName, openObj = {}, {}, nil
    local sawKill = false
    for i = 1, #objectives do
        local obj = objectives[i]
        if type(obj) == "table" then
            local name = killName(obj.text)
            local kind = obj.type
            if name and (kind == nil or kind == "monster" or kind == "kill" or JustLevelFilter.KillTargetName(obj.text)) then
                sawKill = true
                if JustLevelFilter.ObjectiveLineDone(obj) then
                    doneName[name] = true
                else
                    openName[name] = obj
                    if not openObj then
                        openObj = obj
                    end
                end
            end
        end
    end
    if not sawKill then
        return false
    end
    local function nameDone(name)
        if type(name) ~= "string" then
            return false
        end
        for finished in pairs(doneName) do
            if sameName(name, finished) then
                return true
            end
        end
        return false
    end
    local function nameOpen(name)
        if type(name) ~= "string" then
            return nil
        end
        for open, obj in pairs(openName) do
            if sameName(name, open) then
                return obj, open
            end
        end
        return nil
    end
    local targets = step.targets
    if type(targets) ~= "table" then
        targets = {}
        step.targets = targets
    end
    local kept, changed = {}, false
    local have = {}
    for i = 1, #targets do
        local target = targets[i]
        local name = target and target.name
        if nameDone(name) then
            changed = true
        else
            kept[#kept + 1] = target
            if type(name) == "string" then
                have[name] = true
            end
        end
    end
    local own = killName(step.detail)
    local ownDone = own and nameDone(own)
    -- The kept stop of a nearby pair, or the one card left for the quest,
    -- still has to offer a kill that is open. A dedicated stop whose own
    -- line is done is marked objectiveDone and stays off this list.
    if ownDone or (#kept == 0 and openObj) then
        for open, obj in pairs(openName) do
            local present = false
            for name in pairs(have) do
                if sameName(name, open) then
                    present = true
                    break
                end
            end
            if not present then
                local npcId = JustLevelData.NpcIdByName(open)
                kept[#kept + 1] = { npcId = npcId, name = open }
                have[open] = true
                changed = true
                if npcId then
                    local places = JustLevelData.SpawnsFor("npc", npcId)
                    if type(places) == "table" and #places > 0 then
                        step.places = step.places or {}
                        for p = 1, #places do
                            step.places[#step.places + 1] = places[p]
                        end
                    end
                end
            end
        end
    end
    if changed then
        step.targets = kept
    end
    if type(step.clusterNames) == "table" and ownDone and openObj then
        local progress = JustLevelFilter.ObjectiveProgress(openObj.numFulfilled, openObj.numRequired, openObj.text)
        local detail = JustLevelFilter.ObjectiveDetail(openObj.text, progress)
        if detail and step.detail ~= detail then
            step.detail = detail
            changed = true
        end
        if progress then
            step.progress = progress
        end
    end
    return changed
end

-- Prebuilt kill cards keep the authored pin. Spawn places still decide
-- whether you are in that camp, so two kills whose creatures share a
-- field both open Targets.
function JustLevelData.AttachKillPlaces(steps)
    if type(steps) ~= "table" then
        return steps
    end
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and step.kind == "kill"
            and (type(step.places) ~= "table" or #step.places == 0) then
            local places = {}
            for t = 1, #(step.targets or {}) do
                local npcId = step.targets[t] and tonumber(step.targets[t].npcId)
                if npcId and npcId > 0 then
                    local found = JustLevelData.SpawnsFor("npc", npcId)
                    for p = 1, #found do
                        places[#places + 1] = found[p]
                    end
                end
            end
            if #places > 0 then
                step.places = places
            end
        end
    end
    return steps
end

function JustLevelData.FilterCollectSteps(steps)
    local changed = false
    for i = 1, #(steps or {}) do
        if JustLevelData.KeepNeededDropTargets(steps[i]) then
            changed = true
        end
        if JustLevelData.KeepNeededKillTargets(steps[i]) then
            changed = true
        end
    end
    return changed
end

local function objectPlaces(ids, onStep, origin)
    local places = {}
    for i = 1, #ids do
        local found = JustLevelData.SpawnsFor("object", ids[i], onStep, origin)
        for j = 1, #found do
            places[#places + 1] = found[j]
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    return places
end

local function fallbackXp(questLevel, playerLevel)
    local level = questLevel
    if type(level) ~= "number" or level <= 0 then
        level = playerLevel
    end
    if level < 1 then level = 1 end
    if level > 60 then level = 60 end
    local atLevel = math.floor(40 * level * (1 + level / 25))
    local function mult(q, p)
        local m = 2 * (q - p) + 20
        if m < 5 then m = 5 end
        if m > 10 then m = 10 end
        return m
    end
    return math.floor(atLevel * mult(level, playerLevel) / mult(level, level) + 0.5)
end

local function questXp(questId, questLevel, playerLevel)
    local known = JustLevelData.KnownQuestTurnInXP(questId, playerLevel)
    if known then
        return known
    end
    return fallbackXp(questLevel, playerLevel)
end

-- Turn-in XP the client or Questie already knows, including a quest that is
-- not in the log yet. A missing or zero reward stays unknown. The route score
-- may still estimate with fallbackXp; the experience-bar shade does not.
function JustLevelData.KnownQuestTurnInXP(questId, playerLevel)
    local function plain(value)
        if type(issecretvalue) == "function" then
            local ok, secret = pcall(issecretvalue, value)
            if not ok or secret then
                return nil
            end
        end
        return value
    end
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    -- Client reward only after the quest is in the log or its rewards have loaded.
    -- An unloaded quest can report 0, which is not the turn-in XP.
    if type(GetQuestLogRewardXP) == "function" then
        local loaded = false
        if JustLevelData.PlayerOnQuest and JustLevelData.PlayerOnQuest(questId) then
            loaded = true
        elseif type(HaveQuestRewardData) == "function" or type(HaveQuestData) == "function" then
            local has = type(HaveQuestRewardData) == "function" and HaveQuestRewardData or HaveQuestData
            local ok, ready = pcall(has, questId)
            loaded = ok and ready and true or false
        else
            loaded = true
        end
        if loaded then
            local ok, xp = pcall(GetQuestLogRewardXP, questId)
            xp = ok and tonumber(plain(xp)) or nil
            if xp and xp > 0 then
                return xp
            end
        end
    end
    local xpMod = QuestXP()
    if xpMod and xpMod.GetQuestLogRewardXP then
        local ok, xp = pcall(function()
            return xpMod:GetQuestLogRewardXP(questId)
        end)
        xp = ok and tonumber(plain(xp)) or nil
        if xp and xp > 0 then
            return xp
        end
    end
    -- QuestieDB's QuestXP table knows the reward before the quest is accepted.
    local lib = ns.LibQuestieDB
    local support = lib and lib.Support and call(lib.Support.Get, "QuestXP")
    local entry = type(support) == "table" and type(support.db) == "table" and support.db[questId]
    local questLevel = type(entry) == "table" and tonumber(entry[1])
    local base = type(entry) == "table" and tonumber(entry[2])
    playerLevel = tonumber(playerLevel)
    if not playerLevel or playerLevel <= 0 then
        if type(UnitLevel) == "function" then
            local ok, level = pcall(UnitLevel, "player")
            playerLevel = ok and tonumber(plain(level)) or nil
        end
    end
    if not questLevel or not base or not playerLevel or questLevel <= 0 or base <= 0 or playerLevel <= 0 then
        return nil
    end
    local maxLevel = 60
    if type(GetMaxPlayerLevel) == "function" then
        local ok, value = pcall(GetMaxPlayerLevel)
        value = ok and tonumber(plain(value)) or nil
        if value and value > 0 then
            maxLevel = value
        end
    end
    if playerLevel >= maxLevel then
        return nil
    end
    local share = math.max(5, math.min(10, 2 * (questLevel - playerLevel) + 20))
    local xp = base * share / 10
    if xp <= 100 then
        return 5 * math.floor((xp + 2) / 5)
    elseif xp <= 500 then
        return 10 * math.floor((xp + 5) / 10)
    elseif xp <= 1000 then
        return 25 * math.floor((xp + 12) / 25)
    end
    return 50 * math.floor((xp + 25) / 50)
end

function JustLevelData.PlayerOnQuest(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return false
    end
    if C_QuestLog and type(C_QuestLog.IsOnQuest) == "function" then
        local ok, on = pcall(C_QuestLog.IsOnQuest, questId)
        if ok then
            return on and true or false
        end
    end
    local found = false
    eachLog(function(id)
        if id == questId then
            found = true
        end
    end)
    return found
end

-- Quests the player is already working on for the open class, dungeon,
-- Extra, or Quest Turn In guide. Pickups that are not in the log stay out.
-- Unknown XP is dropped later, not here.
function JustLevelData.GuideTurnInQuestIds(guideId, steps, skip, onQuest)
    local out, seen = {}, {}
    if not (JustLevelGuides and JustLevelGuides.ShowsTurnInShade and JustLevelGuides.ShowsTurnInShade(guideId)) then
        return out
    end
    local function take(questId)
        questId = tonumber(questId)
        if not questId or questId <= 0 or seen[questId] then
            return
        end
        if type(skip) == "table" and (skip[questId] or skip[tostring(questId)]) then
            return
        end
        if type(onQuest) == "function" then
            if not onQuest(questId) then
                return
            end
        elseif not JustLevelData.PlayerOnQuest(questId) then
            return
        end
        seen[questId] = true
        out[#out + 1] = questId
    end
    local function takeList(list)
        if type(list) ~= "table" then
            return
        end
        for i = 1, #list do
            local row = list[i]
            if type(row) == "table" then
                local ids = row.ids
                if type(ids) == "table" and ids[1] then
                    for n = 1, #ids do
                        take(ids[n])
                    end
                else
                    take(row.id)
                end
            else
                take(row)
            end
        end
    end
    guideId = JustLevelGuides.Canonical and JustLevelGuides.Canonical(guideId) or guideId
    local guide = JustLevelGuides.ById and JustLevelGuides.ById(guideId)
    if type(guide) == "table" and guide.id == guideId then
        takeList(guide.quests)
    end
    takeList(JustLevelGuides.QUESTS and JustLevelGuides.QUESTS[guideId])
    if type(steps) == "table" then
        for i = 1, #steps do
            local step = steps[i]
            if type(step) == "table" and not (JustLevelFilter and JustLevelFilter.IsSkipped and JustLevelFilter.IsSkipped(step, skip)) then
                take(step.questId)
            end
        end
    end
    return out
end

function JustLevelData.GuideTurnInXP(guideId, steps, skip, onQuest)
    local ids = JustLevelData.GuideTurnInQuestIds(guideId, steps, skip, onQuest)
    local total, known, missing = 0, 0, 0
    for i = 1, #ids do
        local xp = JustLevelData.KnownQuestTurnInXP(ids[i])
        if xp then
            total = total + xp
            known = known + 1
        else
            missing = missing + 1
        end
    end
    return total, known, missing, ids
end

local function questLevelOf(questId, logLevel)
    local quest = dbQuest()
    return JustLevelFilter.QuestLevel(call(quest.questLevel, questId), call(quest.requiredLevel, questId), logLevel) or 0
end

local function questName(questId, fallback)
    local quest = dbQuest()
    local name = call(quest.name, questId)
    if type(name) == "string" and name ~= "" then
        return name
    end
    if type(fallback) == "string" and fallback ~= "" then
        return fallback
    end
    return "Quest " .. tostring(questId)
end

-- Assigned once zone parents exist. True for an instance quest and for a
-- step of the chain that leads to that instance's door.
local questOnDungeonPath

local function questIsDungeon(questId)
    local tagId, tagName = questTag(questId)
    if tagId == 62 or tagName == "Raid" then
        return false
    end
    if tagId == 81 or tagName == "Dungeon" then
        return true
    end
    local quest = dbQuest()
    local zone = call(quest.zoneOrSort, questId)
    if type(zone) == "number" and zone > 0 and areaIsDungeon(zone) then
        return true
    end
    return false
end

local function flagOn(mask, flag)
    mask = tonumber(mask) or 0
    flag = tonumber(flag) or 0
    if mask <= 0 or flag <= 0 then
        return false
    end
    return math.floor(mask / flag) % 2 == 1
end

local function questIsRaid(tagId, tagName, flags)
    if tagId == 62 or tagName == "Raid" then
        return true
    end
    return flagOn(flags, 64)
end

local function questInfo(questId, name)
    local tagId, tagName, elite = questTag(questId)
    local quest = dbQuest()
    local flags = call(quest.questFlags, questId)
    local zone = call(quest.zoneOrSort, questId)
    local logged = logFacts(questId)
    if (type(tagName) ~= "string" or tagName == "") and logged and type(logged.tagName) == "string" then
        tagName = logged.tagName
    end
    if logged and logged.elite then
        elite = true
    end
    if not elite and clientEliteQuest(questId) then
        elite = true
    end
    local group = logged and tonumber(logged.suggestedGroup) or nil
    if not group then
        group = suggestedGroupSize(questId)
    end
    local raid = questIsRaid(tagId, tagName, flags)
    return {
        tagId = tagId,
        tagName = tagName,
        name = name,
        texts = JustLevelFilter.EscortTexts(
            call(quest.objectivesText, questId),
            call(quest.triggerEnd, questId),
            call(quest.objectives, questId),
            call(quest.extraObjectives, questId),
            clientObjectives(questId)
        ),
        specialFlags = call(quest.specialFlags, questId),
        flags = flags,
        zone = zone,
        zoneOrSort = zone,
        level = call(quest.questLevel, questId),
        logLevel = logged and logged.level,
        elite = elite and true or false,
        suggestedGroup = group,
        dungeon = (not raid) and questOnDungeonPath(questId) or false,
        raid = raid,
    }
end

-- Avoid drops the quest from the route, including one already in the log.
-- Elite and group quests are filtered on the dynamic route only, and only
-- when the work is out in the world. A dungeon guide still lists its own.
-- Shared with auto-grab via JustLevelFilter.QuestTypeHidden.
local function questAvoided(settings, questId, name, keepRepeatable)
    if not settings then
        return false
    end
    return JustLevelFilter.QuestTypeHidden(questInfo(questId, name), settings, keepRepeatable)
end

local function applyPlace(step, place, inside)
    if not place then
        return
    end
    step.map = place.map
    step.x = place.x
    step.y = place.y
    step.insideDungeon = inside and true or false
    if place.npcId then
        step.npcId = place.npcId
    end
    if place.objectId then
        step.objectId = place.objectId
    end
end

local function stepTitle(step)
    local title = step and (step.routeTitle or step.title)
    if type(title) == "string" and title ~= "" then
        return title
    end
    return "Step"
end

-- Resolve a map pin for a listed step. The pane can show NPC targets with no
-- coordinates; the arrow and pathing addons need map/x/y.
function JustLevelData.PlaceOf(step, origin)
    if type(step) ~= "table" or step.skipped or step.activateItem then
        return nil
    end
    if type(step.map) == "number" and step.map > 0
        and type(step.x) == "number" and type(step.y) == "number" then
        local place = JustLevelData.placeScratch
        if not place then
            place = {}
            JustLevelData.placeScratch = place
        end
        place.map = step.map
        place.x = step.x
        place.y = step.y
        place.title = stepTitle(step)
        place.source = "step"
        place.npcId = step.npcId
        return place
    end
    origin = origin or playerOrigin()
    local npcId = step.npcId
    local objectId = step.objectId
    if type(npcId) ~= "number" or npcId <= 0 then
        local target = step.targets and step.targets[1]
        npcId = target and target.npcId
        if type(objectId) ~= "number" or objectId <= 0 then
            objectId = target and target.objectId
        end
    elseif type(objectId) ~= "number" or objectId <= 0 then
        local target = step.targets and step.targets[1]
        objectId = target and target.objectId
    end
    local place, inside
    local source
    if type(npcId) == "number" and npcId > 0 then
        place, inside = choosePlace(npcPlaces({ npcId }), origin)
        source = "npc"
    end
    if not place and type(objectId) == "number" and objectId > 0 then
        place, inside = choosePlace(JustLevelData.SpawnsFor("object", objectId, nil, origin), origin)
        source = "object"
    end
    if not place and type(step.questId) == "number" then
        local role = step.kind
        if role == "turnin" or role == "pickup" then
            local places = giverPlaces(step.questId, role)
            place, inside = choosePlace(places, origin)
            source = "giver"
        end
    end
    -- An item start whose drop has no walkable pin (Questie {-1,-1}) still
    -- belongs at the dungeon door. Navigate and the row distance need that pin.
    if not place and type(step.questId) == "number"
        and (step.kind == "pickup" or step.kind == "talk")
        and JustLevelData.ItemStartEntrance then
        place = JustLevelData.ItemStartEntrance(step.questId, origin)
        inside = false
        source = "entrance"
    end
    if not place then
        return nil
    end
    applyPlace(step, place, inside)
    local resolved = JustLevelData.placeScratch
    if not resolved then
        resolved = {}
        JustLevelData.placeScratch = resolved
    end
    resolved.map = step.map
    resolved.x = step.x
    resolved.y = step.y
    resolved.title = stepTitle(step)
    resolved.source = source or "resolved"
    resolved.npcId = step.npcId
    resolved.objectId = step.objectId
    return resolved
end

local function finishStep(step, count)
    JustLevelData.KeepPathPlaces(step)
    step.workSeconds = JustLevelFilter.WorkSeconds(step.kind, count)
    -- Object clicks (chests, crates, campfires) hold like kill/collect camps.
    if step.kind == "kill" or step.kind == "item" or step.kind == "object"
        or step.kind == "use" or step.kind == "explore" then
        step.hold = true
        step.radius = 45
        step.stopKind = "objective"
    elseif step.kind == "pickup" then
        step.hold = false
        step.stopKind = "pickup"
    elseif step.kind == "turnin" then
        step.hold = false
        step.stopKind = "turnin"
        step.handins = { step.questId }
    else
        step.hold = false
        step.stopKind = "objective"
    end
    return step
end

local function newStep(questId, name, level, kind, detail)
    return {
        key = questId .. ":" .. kind,
        questId = questId,
        title = name,
        questLevel = level,
        kind = kind,
        detail = detail,
        targets = {},
    }
end

-- Quest-log special / use item (Digging Claw, Bloodstone Choker, Ghost Magnets
-- crate). Forever's GetQuestLogSpecialItemInfo returns link, texture, charges —
-- Blizzard's QuestUtil treats a non-nil texture as "button is up". A texture
-- without a parseable item link still means the tool is held (bag count often
-- stays 0). Some Unique tools never expose link/texture at all; Questie
-- sourceItemId / spell stamps still put the use item on the card.
local function specialItem(logIndex, questId)
    if not logIndex then
        return nil
    end
    local link, texture
    local function take(a, b)
        if type(a) == "string" then
            if a:find("item:", 1, true) then
                link = a
            elseif not texture then
                texture = a
            end
        elseif type(a) == "number" and a > 0 and not texture then
            texture = a
        end
        if type(b) == "string" or (type(b) == "number" and b > 0) then
            texture = texture or b
        end
    end
    if C_QuestLog and C_QuestLog.GetQuestLogSpecialItemInfo then
        local ok, a, b = pcall(C_QuestLog.GetQuestLogSpecialItemInfo, logIndex)
        if ok then
            take(a, b)
        end
    end
    if GetQuestLogSpecialItemInfo and (not link or not texture) then
        local a, b = GetQuestLogSpecialItemInfo(logIndex)
        take(a, b)
    end
    local id
    if type(link) == "string" then
        id = tonumber(link:match("item:(%d+)"))
    end
    if not id and (link or texture) and questId then
        local quest = dbQuest()
        local source = call(quest.sourceItemId, questId)
        if type(source) == "number" and source > 0 then
            id = source
        end
    end
    if not id then
        return nil
    end
    local item = dbItem()
    local name = item and call(item.name, id)
    if type(name) ~= "string" or name == "" then
        name = (type(link) == "string" and link:match("%[(.-)%]")) or "Quest item"
    end
    return { id = id, name = name, link = link, held = true }
end

local function attachItem(step, logIndex, questId)
    local item = specialItem(logIndex, questId)
    if step.pinItem and type(step.item) == "table" then
        if item and item.id == step.item.id then
            step.item = item
        else
            step.item.held = true
        end
        return
    end
    if not item then
        local quest = dbQuest()
        local source = call(quest.sourceItemId, questId)
        if type(source) == "number" and source > 0
            and JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(source) > 0 then
            -- Kill/item/object cards also need the accept-given use item
            -- (Bloodstone Choker; Digging Claw on Egg Hunt) when the
            -- special-item API is quiet.
            local kind = step.kind
            if kind == "use" or kind == "explore" or kind == "kill"
                or kind == "item" or kind == "object" then
                local itemDb = dbItem()
                local name = itemDb and call(itemDb.name, source) or "Quest item"
                item = { id = source, name = name, held = true }
            end
        end
        -- Questie spell / guide stamps can put the accept tool on the card
        -- while Forever reports Unique bag count 0 and leaves the special-item
        -- API quiet (Ghost Magnets crate). Digging Claw #359 only marked held
        -- when that API returned a texture — promote a matching stamp so
        -- Target Pane Items stay aligned.
        if not item and type(step) == "table" and type(step.item) == "table" then
            local stamped = tonumber(step.item.id)
            if stamped and stamped > 0
                and (type(source) ~= "number" or source <= 0 or source == stamped) then
                local name = step.item.name
                if type(name) ~= "string" or name == "" then
                    local itemDb = dbItem()
                    name = (itemDb and call(itemDb.name, stamped)) or "Quest item"
                end
                item = {
                    id = stamped,
                    name = name,
                    link = step.item.link,
                    held = true,
                }
            end
        end
    end
    if not item then
        return
    end
    step.item = item
    if step.kind == "explore" then
        step.kind = "use"
        step.key = questId .. ":use"
    end
end

local function stepFromClientObj(questId, name, level, origin, obj, buckets, cursors, onStep)
    local text = obj.text or "Objective"
    local speak = speakName(text)
    local count = tonumber(obj.numRequired) or 1
    local kind = normType(obj.type)
    local step

    if speak then
        local ids = speakIds(questId, speak, buckets, onStep)
        step = newStep(questId, name, level, "talk", "Talk to " .. speak)
        step.targets = (#ids > 0) and targetsFrom(ids) or { { name = speak } }
        local places = npcPlaces(ids, onStep, origin)
        local place, inside = choosePlace(places, origin, onStep)
        applyPlace(step, place, inside)
        keepPlaces(step, places)
        return finishStep(step, 1)
    end

    local slain = JustLevelFilter.KillTargetName(text)
    local label = JustLevelFilter.ObjectiveLabel(text)
    local eventLine = kind ~= "monster" and kind ~= "item" and kind ~= "object"
    local creatureLine = kind == "monster" or (eventLine and slain)
        or (eventLine and not JustLevelData.NamedItemWaiting(buckets, cursors, label) and JustLevelData.UnusedMonster(buckets, cursors))
    if creatureLine then
        local ids = {}
        if kind == "monster" or JustLevelData.UnusedMonster(buckets, cursors) then
            local row = take(buckets, cursors, "monster")
            ids = row and row.ids or {}
        end
        step = newStep(questId, name, level, "kill", text)
        step.targets = targetsFrom(ids)
        -- Empty Questie monster row: still resolve the slain name so camp
        -- portraits get an npc id (Savannah Matriarch after #268).
        if #step.targets == 0 and slain then
            ids = npcIdsByName(slain)
            step.targets = (#ids > 0) and targetsFrom(ids) or { { name = slain } }
        end
        step.progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, count, text)
        local places = npcPlaces(ids, onStep, origin)
        local place, inside = choosePlace(places, origin, onStep)
        applyPlace(step, place, inside)
        keepPlaces(step, places)
        return finishStep(step, count)
    end

    local itemId
    if kind ~= "object" then
        local byOrder = kind == "item" or (eventLine and not JustLevelData.UnusedMonster(buckets, cursors) and JustLevelData.UnusedItem(buckets, cursors))
        itemId = claimItem(buckets, cursors, label, byOrder)
    end
    if kind == "item" or itemId then
        local places, targets = {}, {}
        if itemId then
            places, targets = itemSource(itemId, onStep, origin)
        end
        step = newStep(questId, name, level, "item", text)
        step.targets = targets or {}
        step.progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, count, text)
        JustLevelData.NoteCollectItem(step, itemId)
        local place, inside = choosePlace(places, origin, onStep)
        applyPlace(step, place, inside)
        keepPlaces(step, places)
        JustLevelData.ApplyVendorBuy(step)
        return finishStep(step, count)
    end

    if kind == "object" then
        local row = take(buckets, cursors, "object")
        local ids = row and row.ids or {}
        step = newStep(questId, name, level, "object", text)
        step.targets = JustLevelData.ObjectTargets(ids)
        local places = objectPlaces(ids, onStep, origin)
        local place, inside = choosePlace(places, origin, onStep)
        applyPlace(step, place, inside)
        keepPlaces(step, places)
        return finishStep(step, count)
    end

    local row = take(buckets, cursors, "spell")
    step = newStep(questId, name, level, (row and row.extra) and "use" or "explore", text)
    if row and row.extra then
        local item = dbItem()
        local itemName = item and call(item.name, row.extra) or "Quest item"
        step.item = { id = row.extra, name = itemName }
    end
    local places = triggerPlaces(questId, onStep)
    local place, inside = choosePlace(places, origin, onStep)
    applyPlace(step, place, inside)
    keepPlaces(step, places)
    return finishStep(step, 1)
end

local function consumeFinished(obj, buckets, cursors)
    if type(obj) ~= "table" or not JustLevelFilter.ObjectiveLineDone(obj) or speakName(obj.text) then
        return
    end
    local kind = normType(obj.type)
    if kind == "monster" then
        take(buckets, cursors, "monster")
    elseif kind == "object" then
        take(buckets, cursors, "object")
    elseif kind == "spell" then
        take(buckets, cursors, "spell")
    elseif kind == "item" then
        claimItem(buckets, cursors, JustLevelFilter.ObjectiveLabel(obj.text), true)
    else
        local label = JustLevelFilter.ObjectiveLabel(obj.text)
        local named = claimItem(buckets, cursors, label, false)
        if not named and (JustLevelFilter.KillTargetName(obj.text) or JustLevelData.UnusedMonster(buckets, cursors)) then
            take(buckets, cursors, "monster")
        elseif not named and JustLevelData.UnusedItem(buckets, cursors) then
            claimItem(buckets, cursors, label, true)
        elseif not named and not JustLevelFilter.KillTargetName(obj.text) then
            take(buckets, cursors, "spell")
        end
    end
end

-- Questie requiredSourceItems are needed for the quest and are not log
-- objectives. The Rescue (498) lists Rescue Drull / Rescue Tog'thar, while
-- Dull Iron Key and Burnished Gold Key drop from Jailor Eston and Jailor
-- Marlgen. Those mobs belong on Targets while the key is still missing.
-- A key already in bags, a key the giver handed over, and a key that is
-- already an item objective stay off this list. When every log line is an
-- object click and the counts match, a finished rescue drops its key even
-- after the key is used up.
local function prependRequiredSources(steps, questId, name, level, origin, onStep, objectives)
    if type(steps) ~= "table" or #steps == 0 then
        return steps
    end
    local quest = dbQuest()
    local raw = quest and call(quest.requiredSourceItems, questId)
    if type(raw) ~= "table" then
        return steps
    end
    local ids, seen = {}, {}
    local function addId(id)
        id = tonumber(id)
        if id and id > 0 and not seen[id] then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    for _, id in ipairs(raw) do
        addId(id)
    end
    if #ids == 0 then
        for key, value in pairs(raw) do
            if type(key) == "number" then
                addId(key)
            end
            if type(value) == "number" then
                addId(value)
            end
        end
    end
    if #ids == 0 then
        return steps
    end
    local objectiveCount = 0
    if type(objectives) == "table" then
        for i = 1, #objectives do
            if type(objectives[i]) == "table" then
                objectiveCount = objectiveCount + 1
            end
        end
    end
    -- Pair a hidden item to a log line only when every line is an object
    -- click and the counts match. The Rescue frees two prisoners with two
    -- keys, so a used key drops its jailor. A matching count of item lines
    -- is not that pairing (Cyclonian's charms are not the summon items).
    local pair = objectiveCount > 0 and objectiveCount == #ids
    if pair then
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" and normType(obj.type) ~= "object" then
                pair = false
                break
            end
        end
    end
    local sourceId = call(quest.sourceItemId, questId)
    local buckets = bucketsFor(questId)
    local itemObjectives = {}
    for i = 1, #buckets.item do
        local rowIds = buckets.item[i].ids or {}
        for j = 1, #rowIds do
            itemObjectives[rowIds[j]] = true
        end
    end
    local item = dbItem()
    local added = {}
    for i = 1, #ids do
        local itemId = ids[i]
        local skip = itemObjectives[itemId] or (type(sourceId) == "number" and sourceId == itemId)
        if pair then
            local obj = objectives[i]
            local done = type(obj) == "table" and obj.finished
            if not done and type(obj) == "table" then
                local cur = tonumber(obj.numFulfilled)
                local max = tonumber(obj.numRequired)
                done = cur and max and max > 0 and cur >= max
            end
            if done then
                skip = true
            end
        end
        local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, false) or 0
        if not skip and (not have or have <= 0) then
            local drops = collectDropNpcIds(item and call(item.npcDrops, itemId), 6)
            if #drops > 0 then
                local places, targets = itemSource(itemId, onStep, origin)
                local itemName = itemNameOfId(itemId) or "the key"
                local step = newStep(questId, name, level, "item", "Collect " .. itemName)
                step.targets = targets or {}
                step.progress = { cur = 0, max = 1 }
                step.requiredSource = itemId
                local place, inside = choosePlace(places, origin, onStep)
                applyPlace(step, place, inside)
                keepPlaces(step, places)
                added[#added + 1] = finishStep(step, 1)
            end
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    for i = #added, 1, -1 do
        table.insert(steps, 1, added[i])
    end
    return steps
end

-- One step per unfinished objective, in log order, so a later route can
-- visit each of them before the turn-in.
-- `onStep` yields while spawn lists are read so the quest-log scan,
-- checking pickups, and placing pickups stay in budget.
local function objectiveSteps(questId, name, level, origin, logIndex, onStep)
    if type(onStep) == "function" then
        onStep()
    end
    local objectives = clientObjectives(questId)
    local steps = {}
    if type(objectives) == "table" and #objectives > 0 then
        local buckets = bucketsFor(questId)
        local cursors = { itemUsed = {} }
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" and JustLevelFilter.ObjectiveLineDone(obj) then
                consumeFinished(obj, buckets, cursors)
            elseif type(obj) == "table" then
                local step = stepFromClientObj(questId, name, level, origin, obj, buckets, cursors, onStep)
                if step then
                    attachItem(step, logIndex, questId)
                    steps[#steps + 1] = step
                end
            end
            if type(onStep) == "function" then
                onStep()
            end
        end
    else
        local quest = dbQuest()
        local texts = call(quest.objectivesText, questId)
        if type(texts) ~= "table" then
            texts = {}
        end
        local buckets = bucketsFor(questId)
        local cursor = 0
        local function nextText()
            cursor = cursor + 1
            local text = texts[cursor]
            if type(text) ~= "string" or text == "" then
                return "Objective"
            end
            return text
        end
        local function push(kind, text, places, targets, count, item)
            local step = newStep(questId, name, level, kind, text)
            step.targets = targets or {}
            if item then
                step.item = item
            end
            places = places or {}
            local place, inside = choosePlace(places, origin, onStep)
            applyPlace(step, place, inside)
            -- GPS uses ClosestPlace; Targets / StepWithin need every spawn so
            -- a camp away from the waypoint still counts as nearby.
            keepPlaces(step, places)
            steps[#steps + 1] = finishStep(step, count or 1)
            if type(onStep) == "function" then
                onStep()
            end
        end
        for i = 1, #buckets.monster do
            local row = buckets.monster[i]
            local text = nextText()
            local speak = speakName(text)
            if speak then
                local ids = row.ids or {}
                if #ids == 0 then
                    ids = speakIds(questId, speak, buckets, onStep)
                end
                push("talk", "Talk to " .. speak, npcPlaces(ids, onStep, origin),
                    (#ids > 0) and targetsFrom(ids) or { { name = speak } }, 1)
            else
                local ids = row.ids or {}
                local targets = targetsFrom(ids)
                local slain = JustLevelFilter.KillTargetName(text)
                if #targets == 0 and slain then
                    ids = npcIdsByName(slain)
                    targets = (#ids > 0) and targetsFrom(ids) or { { name = slain } }
                end
                push("kill", text, npcPlaces(ids, onStep, origin), targets, 1)
            end
        end
        for i = 1, #buckets.item do
            local row = buckets.item[i]
            local itemId = row.ids and row.ids[1]
            local places, targets = {}, {}
            if itemId then
                places, targets = itemSource(itemId, onStep, origin)
            end
            push("item", nextText(), places, targets, 1)
            JustLevelData.NoteCollectItem(steps[#steps], itemId)
            JustLevelData.ApplyVendorBuy(steps[#steps])
        end
        for i = 1, #buckets.object do
            local row = buckets.object[i]
            local ids = row.ids or {}
            push("object", nextText(), objectPlaces(ids, onStep, origin), JustLevelData.ObjectTargets(ids), 1)
        end
        for i = 1, #buckets.spell do
            local row = buckets.spell[i]
            local item
            if row.extra then
                local itemDb = dbItem()
                item = { id = row.extra, name = itemDb and call(itemDb.name, row.extra) or "Quest item" }
            end
            push(row.extra and "use" or "explore", nextText(), triggerPlaces(questId, onStep), {}, 1, item)
        end
        if #steps == 0 then
            local places = triggerPlaces(questId, onStep)
            if #places > 0 then
                push("explore", nextText(), places, {}, 1)
            end
        end
        for i = 1, #steps do
            attachItem(steps[i], logIndex, questId)
        end
    end
    prependRequiredSources(steps, questId, name, level, origin, onStep, objectives)
    if #steps == 1 then
        steps[1].key = questId .. ":" .. steps[1].kind
    elseif #steps > 1 then
        for i = 1, #steps do
            steps[i].key = questId .. ":" .. steps[i].kind .. ":" .. i
        end
    end
    local lines = JustLevelFilter.FormatObjectiveLines(objectives)
    if not lines or #lines < 2 then
        local built = {}
        for i = 1, #steps do
            local step = steps[i]
            built[#built + 1] = {
                text = step.detail,
                numFulfilled = step.progress and step.progress.cur,
                numRequired = step.progress and step.progress.max,
                finished = step.objectiveDone and true or false,
            }
        end
        lines = JustLevelFilter.FormatObjectiveLines(built)
    end
    if lines and #lines >= 2 then
        for i = 1, #steps do
            steps[i].questObjectives = lines
        end
    end
    JustLevelData.FilterCollectSteps(steps)
    return steps
end

local function giverStep(questId, name, level, role, origin, onStep)
    -- Yield before another giver expand when the slice is already on budget.
    -- Bandarion Keep turn-ins were stacking ClosestPlace/Yards under the log note.
    -- Otter 1.0.42 then stacked two cold expands (giverStep×2 at 13.4 ms) under
    -- "reading the quest log"; note this expand, then tick again so a one-giver
    -- slice cap yields before finishedBy / SpawnsFor / ClosestPlace run.
    if type(onStep) == "function" then
        onStep()
    end
    JustLevelFilter.NoteTickWork("giverStep", 1)
    if type(onStep) == "function" then
        onStep()
    end
    local places, targets = giverPlaces(questId, role, onStep, origin)
    local who = targets[1] and targets[1].name
    local fromObject = targets[1] and targets[1].objectId
    local detail
    if role == "turnin" then
        detail = who and ("Turn in to " .. who) or "Turn the quest in"
    elseif fromObject then
        detail = who and ("Click " .. who) or "Pick up the quest"
    else
        detail = who and ("Talk to " .. who) or "Pick up the quest"
    end
    local step = newStep(questId, name, level, role, detail)
    step.targets = targets or {}
    local place, inside = choosePlace(places, origin, onStep)
    applyPlace(step, place, inside)
    -- Keep every giver spawn so Targets can show near an alternate location,
    -- not only the ClosestPlace GPS pin.
    keepPlaces(step, places)
    if role == "pickup" and questOnDungeonPath(questId) then
        step.dungeonPickup = true
        step.key = questId .. ":dungeon"
    end
    if type(onStep) == "function" then
        onStep()
    end
    return finishStep(step, 1)
end

-- Pins that count as standing at this logged quest: unfinished current
-- objectives, and the turn-in. Hung on JustLevelData so this file stays
-- under Lua 5.1's 200 locals.
function JustLevelData.PartyShareQuestPlaces(questId)
    questId = tonumber(questId)
    local places = {}
    if not questId or questId <= 0 then
        return places
    end
    local origin = playerOrigin()
    local function addPlace(place)
        if type(place) == "table" and place.map
            and type(place.x) == "number" and type(place.y) == "number" then
            places[#places + 1] = place
        end
    end
    local function addAll(list)
        if type(list) ~= "table" then
            return
        end
        for i = 1, #list do
            addPlace(list[i])
        end
    end
    local function warm(kind, id)
        id = tonumber(id)
        if id and id > 0 then
            JustLevelData.RawSpawns(kind, id, nil, true)
        end
    end
    local quest = dbQuest()
    local turnin = quest and call(quest.finishedBy, questId)
    local turninNpcs = idsOf(turnin, 1)
    local turninObjects = idsOf(turnin, 2)
    for i = 1, #turninNpcs do
        warm("npc", turninNpcs[i])
    end
    for i = 1, #turninObjects do
        warm("object", turninObjects[i])
    end
    local ready = clientQuestReady(questId) or objectivesDone(questId)
    if not ready then
        local buckets = bucketsFor(questId)
        for i = 1, #buckets.monster do
            local ids = buckets.monster[i] and buckets.monster[i].ids or {}
            for j = 1, #ids do
                warm("npc", ids[j])
            end
        end
        for i = 1, #buckets.object do
            local ids = buckets.object[i] and buckets.object[i].ids or {}
            for j = 1, #ids do
                warm("object", ids[j])
            end
        end
        local item = dbItem()
        for i = 1, #buckets.item do
            local itemId = buckets.item[i] and buckets.item[i].ids and buckets.item[i].ids[1]
            if item and itemId then
                local drops = collectDropNpcIds(call(item.npcDrops, itemId), 0)
                for j = 1, #drops do
                    warm("npc", drops[j])
                end
                local objects = collectDropNpcIds(call(item.objectDrops, itemId), 0)
                for j = 1, #objects do
                    warm("object", objects[j])
                end
            end
        end
        local steps = objectiveSteps(questId, "Quest", 0, origin, nil, nil)
        for i = 1, #steps do
            local step = steps[i]
            if type(step) == "table" then
                addAll(step.places)
                addAll(step.pathPlaces)
                addPlace(step)
                local itemId = tonumber(step.collectItemId)
                if item and itemId and itemId > 0 then
                    local drops = collectDropNpcIds(call(item.npcDrops, itemId), 0)
                    addAll(npcPlaces(drops, nil, origin))
                    local objects = collectDropNpcIds(call(item.objectDrops, itemId), 0)
                    for j = 1, #objects do
                        addAll(JustLevelData.SpawnsFor("object", objects[j], nil, origin))
                    end
                end
            end
        end
    end
    addAll(giverPlaces(questId, "turnin", nil, origin))
    return places
end

local function stampXp(plan, xp)
    local reward = plan.turnin
    if not reward then
        local objectives = plan.objectives
        reward = objectives and objectives[#objectives]
    end
    if not reward then
        reward = plan.start
    end
    if reward then
        reward.xp = xp
    end
end

local function eachPlanStep(plan, fn)
    if plan.start then
        fn(plan.start)
    end
    local objectives = plan.objectives
    if type(objectives) == "table" then
        for i = 1, #objectives do
            fn(objectives[i])
        end
    end
    if plan.turnin then
        fn(plan.turnin)
    end
end

-- A pickup needs a spot on the map. A logged quest stays even when its spot is unknown.
local function pickupUsable(step, origin)
    if not step or not step.map then
        return false
    end
    if step.insideDungeon and not (origin and origin.map and step.map == origin.map) then
        return false
    end
    return true
end

-- Lower is fleshed first (top 16 world pickups). World yards beat a flat
-- "other map = 10" tie that preferred low quest ids such as Westfall Grayson
-- over Silverpine and Barrens from Tirisfal.
local function rankHop(origin, step)
    if JustLevelTravel and JustLevelTravel.RankYards then
        return JustLevelTravel.RankYards(origin, step)
    end
    local yards = yardsApart(origin, step)
    if type(yards) == "number" then
        return yards
    end
    if step and step.map and origin and origin.map and step.map == origin.map and step.x and origin.x then
        local dx = origin.x - step.x
        local dy = (origin.y or 0) - (step.y or 0)
        return math.sqrt(dx * dx + dy * dy) * 600
    end
    return 1e9
end

-- Start, each objective we can place, and the turn-in. Indoor objectives stay
-- off this route; the dungeon guide walks those once the quest is in the log.
local function fleshPickup(stub, origin, xp, onStep)
    local plan = {
        questId = stub.questId,
        inLog = false,
        start = stub.start,
    }
    if not stub.dungeon then
        local objectives = objectiveSteps(stub.questId, stub.name, stub.level, origin, nil, onStep)
        local indoor = false
        for i = 1, #objectives do
            if objectives[i].insideDungeon then
                indoor = true
                break
            end
            if type(onStep) == "function" then
                onStep()
            end
        end
        if not indoor then
            local placed = {}
            for i = 1, #objectives do
                if objectives[i].map and objectives[i].x then
                    placed[#placed + 1] = objectives[i]
                end
            end
            plan.objectives = placed
            local turnin = giverStep(stub.questId, stub.name, stub.level, "turnin", origin, onStep)
            if turnin and turnin.map and turnin.x and not turnin.insideDungeon then
                plan.turnin = turnin
            end
        end
    elseif type(onStep) == "function" then
        onStep()
    end
    stampXp(plan, xp)
    return plan
end

-- A dungeon guide offers a quest in that dungeon's level band even when the
-- player is below the required level. The warning names the level still needed.
-- In the Name of the Light is level 39 and available from 34, inside Scarlet
-- Monastery's 33-41 band.
-- The leveling route keeps a dungeon quest, and the chain that leads to its
-- door, once that dungeon is checked and the required level is met. Down the
-- Scarlet Path is level 39 and accepted from 34, while you are standing on
-- Brother Anton with Scarlet Monastery selected.
local function passesLevel(questId, level, playerLevel, settings, forPickup, dungeon, allowPath)
    if forPickup then
        local quest = dbQuest()
        local req = call(quest.requiredLevel, questId) or 0
        -- Dungeon guides still list the quest. The leveling route hides it
        -- until the required level is met. Auto-grab stays blocked either way.
        if type(req) == "number" and req > playerLevel and not dungeon then
            return false
        end
        local maxLevel = call(quest.requiredMaxLevel, questId) or 0
        if type(maxLevel) == "number" and maxLevel > 0 and playerLevel > maxLevel then
            return false
        end
    end
    if type(level) ~= "number" or level <= 0 then
        level = playerLevel
    end
    if JustLevelFilter.IncludeQuest(not forPickup, level, playerLevel, settings.levelsBelow, settings.levelsAbove) then
        return true
    end
    if forPickup and allowPath and not dungeon and questOnDungeonPath(questId) then
        return true
    end
    if not (forPickup and dungeon) then
        return false
    end
    local minLevel = tonumber(dungeon.minLevel) or 1
    local maxLevel = tonumber(dungeon.maxLevel) or minLevel
    return level >= minLevel and level <= maxLevel
end

-- Questie's scan is optional. A ready API means its available set is the
-- pickup list. Prerequisites are still checked against QuestieDB.
local function questieReady()
    return Questie and Questie.API and Questie.API.isReady and true or false
end

-- Nil when Questie has not published availability yet. An empty table is real:
-- Questie finished and found nothing to pick up.
local function questieAvailable()
    if not questieReady() or not (QuestieLoader and QuestieLoader.ImportModule) then
        return nil
    end
    local ok, available = pcall(function()
        return QuestieLoader:ImportModule("AvailableQuests")
    end)
    local set = ok and available and available.__availableQuests
    if type(set) ~= "table" then
        return nil
    end
    return set
end

local RACE_MASK = {
    Human = 1,
    Orc = 2,
    Dwarf = 4,
    NightElf = 8,
    Scourge = 16,
    Undead = 16,
    Tauren = 32,
    Gnome = 64,
    Troll = 128,
    Goblin = 256,
    BloodElf = 512,
    Draenei = 1024,
}

local CLASS_MASK = {
    WARRIOR = 1,
    PALADIN = 2,
    HUNTER = 4,
    ROGUE = 8,
    PRIEST = 16,
    DEATHKNIGHT = 32,
    SHAMAN = 64,
    MAGE = 128,
    WARLOCK = 256,
    DRUID = 1024,
}

local function playerMasks()
    local raceMask, classMask, factionMask = 0, 0, 0
    local LibQuestieDB = ns.LibQuestieDB
    local enum = LibQuestieDB and LibQuestieDB.Enum
    if UnitRace then
        local _, token, raceId = UnitRace("player")
        if type(raceId) == "number" and enum and type(enum.raceMaskById) == "table" then
            raceMask = tonumber(enum.raceMaskById[raceId]) or 0
        end
        if raceMask == 0 then
            raceMask = RACE_MASK[token] or 0
        end
    end
    if enum and type(enum.factionRaceMasks) == "table" and UnitFactionGroup then
        local faction = UnitFactionGroup("player")
        if faction then
            factionMask = tonumber(enum.factionRaceMasks[faction]) or 0
        end
    end
    if UnitClass then
        local _, token = UnitClass("player")
        if enum and type(enum.classKeys) == "table" and token then
            classMask = tonumber(enum.classKeys[token]) or 0
        end
        if classMask == 0 then
            classMask = CLASS_MASK[token] or 0
        end
    end
    return raceMask, classMask, factionMask
end

local function reputationBar(factionId)
    if type(factionId) ~= "number" or factionId <= 0 then
        return nil
    end
    if GetFactionInfoByID then
        local ok, _, _, _, _, _, barValue = pcall(GetFactionInfoByID, factionId)
        if ok and type(barValue) == "number" then
            return barValue
        end
    end
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, data = pcall(C_Reputation.GetFactionDataByID, factionId)
        if ok and type(data) == "table" and type(data.currentStanding) == "number" then
            return data.currentStanding
        end
    end
    return nil
end

local function idList(value)
    local list = {}
    if type(value) ~= "table" then
        return list
    end
    for _, id in ipairs(value) do
        if type(id) == "number" and id > 0 then
            list[#list + 1] = id
        end
    end
    return list
end

local function numberField(quest, questId, field)
    local value = call(quest[field], questId)
    if type(value) ~= "number" then
        return 0
    end
    return value
end

local function acceptFacts(questId)
    local cached = factCache[questId]
    if cached then
        return cached
    end
    local quest = dbQuest()
    local skill = call(quest.requiredSkill, questId)
    local minRep = call(quest.requiredMinRep, questId)
    local maxRep = call(quest.requiredMaxRep, questId)
    local facts = {
        questId = questId,
        requiredLevel = numberField(quest, questId, "requiredLevel"),
        requiredMaxLevel = numberField(quest, questId, "requiredMaxLevel"),
        races = numberField(quest, questId, "requiredRaces"),
        classes = numberField(quest, questId, "requiredClasses"),
        flags = numberField(quest, questId, "questFlags"),
        parent = numberField(quest, questId, "parentQuest"),
        nextChain = numberField(quest, questId, "nextQuestInChain"),
        untilDone = numberField(quest, questId, "availableUntilCompleted"),
        startingWith = numberField(quest, questId, "availableStartingWith"),
        disabledBy = numberField(quest, questId, "disabledByQuest"),
        breadcrumb = numberField(quest, questId, "breadcrumbForQuestId"),
        preGroup = idList(call(quest.preQuestGroup, questId)),
        preSingle = idList(call(quest.preQuestSingle, questId)),
        exclusive = idList(call(quest.exclusiveTo, questId)),
        skill = type(skill) == "table" and type(skill[1]) == "number" and skill[1] > 0 or false,
        minRep = type(minRep) == "table" and minRep or nil,
        maxRep = type(maxRep) == "table" and maxRep or nil,
    }
    facts = JustLevelFilter.WithExtraPrequests(questId, facts)
    factCache[questId] = facts
    return facts
end

-- True when this quest's required previous quests are turned in. A quest
-- already in the log is handled by the caller. Without QuestieDB the chain
-- stays open, because the prerequisite data is not there yet.
function JustLevelData.ChainPrerequisitesMet(questId)
    questId = tonumber(questId) or 0
    if questId <= 0 or not JustLevelData.Ready() then
        return true
    end
    return JustLevelFilter.PrerequisitesTurnedIn(acceptFacts(questId), isCompleted)
end

-- nextQuestInChain for skip cascading. Nil when the quest has no follow-up.
function JustLevelData.NextInChain(questId)
    questId = tonumber(questId) or 0
    if questId <= 0 or not JustLevelData.Ready or not JustLevelData.Ready() then
        return nil
    end
    local nextId = acceptFacts(questId).nextChain
    if type(nextId) == "number" and nextId > 0 then
        return nextId
    end
    return nil
end

-- One pass over QuestieDB, cached for the session. Level and zone are enough
-- to throw out quests before the heavier acceptance reads. A replaced
-- database, as in tests, is scanned again. GetAllIds is one Questie call with
-- no internal yield; tick before and after so a cold catalog cannot spend the
-- whole checking-pickups frame when Questie has not published availability.
local questRows
local questRowsSource
local function questIndex(tick)
    local quest = dbQuest()
    if questRows and questRowsSource == quest then
        return questRows
    end
    questRows = nil
    questRowsSource = nil
    if not quest or type(quest.GetAllIds) ~= "function" then
        return nil
    end
    if type(tick) == "function" then
        tick()
    end
    -- Count cold GetAllIds so a dump can blame this slice.
    JustLevelFilter.NoteTickWork("getAllIds", 1)
    local ok, ids = pcall(quest.GetAllIds)
    if type(tick) == "function" then
        tick()
    end
    if not ok or type(ids) ~= "table" then
        return nil
    end
    local rows = {}
    for i = 1, #ids do
        local id = ids[i]
        if type(id) == "number" and id > 0 then
            local level = call(quest.questLevel, id)
            local zone = call(quest.zoneOrSort, id)
            rows[#rows + 1] = {
                id = id,
                level = (type(level) == "number") and level or 0,
                zone = (type(zone) == "number") and zone or 0,
            }
        end
        if type(tick) == "function" then
            tick()
        end
    end
    if #rows == 0 then
        return rows
    end
    local known = false
    for i = 1, #rows do
        if rows[i].level ~= 0 then
            known = true
            break
        end
    end
    if known then
        questRows = rows
        questRowsSource = quest
    end
    return rows
end

-- Quests given only inside a capital city of the other faction.
JustLevelData.capital = {
    -- QuestieDB area ids, including the districts filed under each city.
    areas = {
        [1519] = "Alliance", [1617] = "Alliance", [4411] = "Alliance", [17203] = "Alliance",
        [1537] = "Alliance", [4679] = "Alliance",
        [1657] = "Alliance", [1658] = "Alliance", [1659] = "Alliance", [1660] = "Alliance",
        [1661] = "Alliance", [1662] = "Alliance",
        [1637] = "Horde",
        [1638] = "Horde", [1639] = "Horde", [1640] = "Horde", [1641] = "Horde", [2197] = "Horde",
        [1497] = "Horde", [4617] = "Horde",
    },
    -- Lunar Festival elders stand in every capital, and both factions visit them.
    exemptSorts = { [-366] = true },
    memo = {},
}

-- The faction whose capitals hold every spawn of this giver, or false.
function JustLevelData.capital.giver(kind, db, id)
    local areas = JustLevelData.capital.areas
    local zone = db and call(db.zoneID, id)
    local side = type(zone) == "number" and areas[zone]
    if not side then
        return false
    end
    -- zoneID is only the most common zone. A giver that also stands
    -- elsewhere can be reached outside that capital.
    local spawns = JustLevelData.RawSpawns(kind, id, nil, true)
    if type(spawns) == "table" then
        for areaId in pairs(spawns) do
            if areas[tonumber(areaId) or 0] ~= side then
                return false
            end
        end
    end
    return side
end

-- The faction whose capitals hold every giver of this quest, or false.
function JustLevelData.capital.faction(questId)
    local capital = JustLevelData.capital
    local quest = dbQuest()
    if not quest then
        return false
    end
    if capital.source ~= quest then
        capital.source = quest
        capital.memo = {}
    end
    local cached = capital.memo[questId]
    if cached ~= nil then
        return cached
    end
    local side = false
    local givers = call(quest.startedBy, questId)
    if type(givers) == "table" and #idsOf(givers, 3) == 0 then
        local npcs, objects = idsOf(givers, 1), idsOf(givers, 2)
        local found
        local function take(kind, db, list)
            for i = 1, #list do
                local here = capital.giver(kind, db, list[i])
                if not here or (found and found ~= here) then
                    return false
                end
                found = here
            end
            return true
        end
        if take("npc", dbNpc(), npcs) and take("object", dbObject(), objects) and found
            and not capital.exemptSorts[call(quest.zoneOrSort, questId) or 0] then
            side = found
        end
    end
    capital.memo[questId] = side
    return side
end

-- True when this quest is given only in the other faction's capitals.
function JustLevelData.OtherCapitalQuest(questId, faction)
    faction = faction or (UnitFactionGroup and UnitFactionGroup("player"))
    if faction ~= "Alliance" and faction ~= "Horde" then
        return false
    end
    local side = JustLevelData.capital.faction(questId)
    if not side or side == faction then
        return false
    end
    -- A quest QuestieDB limits to this faction's races is meant for it.
    local races = numberField(dbQuest(), questId, "requiredRaces")
    if races > 0 then
        local enum = ns.LibQuestieDB.Enum
        local masks = enum and enum.factionRaceMasks
        local other = type(masks) == "table" and tonumber(masks[side]) or 0
        if other > 0 and not JustLevelFilter.MasksOverlap(races, other) then
            return false
        end
    end
    return true
end

-- Whether this character could be offered the quest apart from the capital rule.
function JustLevelData.capital.listable(questId, ctx)
    local facts = acceptFacts(questId)
    return JustLevelFilter.QuestAcceptable({ races = facts.races, classes = facts.classes, flags = facts.flags }, ctx)
end

-- Walk the catalog for quests the capital rule hides from this character.
-- Returns the ids found so far and whether the walk has finished.
function JustLevelData.CapitalQuestScan(maxRows)
    local capital = JustLevelData.capital
    local quest = dbQuest()
    if not quest or not JustLevelData.Ready() then
        return {}, true
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    local scan = capital.scan
    if not scan or scan.source ~= quest or scan.faction ~= faction then
        local ok, ids = false, nil
        if type(quest.GetAllIds) == "function" then
            ok, ids = pcall(quest.GetAllIds)
        end
        local raceMask, classMask, factionMask = playerMasks()
        scan = {
            source = quest,
            faction = faction,
            ids = (ok and type(ids) == "table") and ids or {},
            index = 1,
            found = {},
            ctx = { playerLevel = 60, raceMask = raceMask, classMask = classMask, factionMask = factionMask },
        }
        capital.scan = scan
    end
    local stop = math.min(#scan.ids, scan.index + (tonumber(maxRows) or #scan.ids) - 1)
    local clock = debugprofilestop
    local started = maxRows and type(clock) == "function" and clock() or nil
    while scan.index <= stop do
        local questId = scan.ids[scan.index]
        scan.index = scan.index + 1
        if type(questId) == "number" and questId > 0 and JustLevelData.OtherCapitalQuest(questId, faction)
            and capital.listable(questId, scan.ctx) then
            scan.found[#scan.found + 1] = questId
        end
        if started and clock() - started >= (tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4) then
            break
        end
    end
    return scan.found, scan.index > #scan.ids
end

function JustLevelData.QuestTitle(questId)
    if not dbQuest() then
        return "Quest " .. tostring(questId)
    end
    return questName(questId)
end

local function acceptContext(playerLevel, inLog)
    local raceMask, classMask, factionMask = playerMasks()
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    return {
        playerLevel = playerLevel,
        otherCapital = function(questId)
            local shown = JustLevelData.capital.shown
            if shown and shown[questId] then
                return false
            end
            return faction ~= nil and JustLevelData.OtherCapitalQuest(questId, faction)
        end,
        raceMask = raceMask,
        classMask = classMask,
        factionMask = factionMask,
        done = isCompleted,
        active = function(id)
            return inLog[id] and true or false
        end,
        rep = reputationBar,
    }
end

-- Quest level, or the required level when the quest scales. Zero means skip.
-- The resolved level is stored on the row so later refreshes do not re-read it.
local function catalogLevel(row)
    if row.resolved then
        return row.resolved
    end
    local level = JustLevelFilter.QuestLevel(row.level)
    if not level then
        local quest = dbQuest()
        level = JustLevelFilter.QuestLevel(nil, quest and call(quest.requiredLevel, row.id))
    end
    row.resolved = level or 0
    return row.resolved
end

local function questZone(questId)
    local quest = dbQuest()
    return call(quest.zoneOrSort, questId)
end

local function parentZone(zoneId)
    if not zoneId then
        return nil
    end
    local zone = Zone()
    if not zone or not zone.GetParentZoneId then
        return nil
    end
    local cached = parentCache[zoneId]
    if cached ~= nil then
        return cached or nil
    end
    local ok, parent = pcall(function()
        return zone:GetParentZoneId(zoneId)
    end)
    if not ok then
        return nil
    end
    parentCache[zoneId] = parent or false
    return parent
end

local pathCache
local pathCacheSource
questOnDungeonPath = function(questId)
    questId = tonumber(questId) or 0
    if questId <= 0 then
        return false
    end
    local quest = dbQuest()
    if pathCacheSource ~= quest then
        pathCache = {}
        pathCacheSource = quest
    end
    local cached = pathCache[questId]
    if cached ~= nil then
        return cached
    end
    local zone = call(quest.zoneOrSort, questId)
    local owners = JustLevelGuides.DungeonsForQuest(questId, zone, parentZone(zone))
    local on = type(owners) == "table" and #owners > 0
    if not on then
        on = questIsDungeon(questId) and true or false
    end
    pathCache[questId] = on
    return on
end

-- Auto-grab level window uses QuestieDB questLevel only. Gossip / Forever
-- GetQuestDifficultyLevel often under-report on the detail frame (and can
-- stay low): requiring them inside ±levels refused in-window pickups such as
-- Harpy Lieutenants (875, qdb 16) at player 18 with ±2 when the client said
-- 14 or 12. Centaur Bracers stays blocked because QuestieDB itself is 14.
-- Gossip-alone allow when DB is empty still fails closed (nil defer).
-- Attune still skips the instance checkbox. Checked dungeon pickups may sit
-- outside the window on the leveling route, and auto-grab still applies that
-- window so those wait for a manual Accept. Unchecked dungeon stays blocked
-- on the leveling route. Opening a dungeon guide is the opt-in: its pickups
-- auto-grab without the Instances checkbox, using the same level rule that
-- listed them. The leveling ± window is wider than some lead-in quests
-- (Scraps of Knowledge is level 40 and available at 36) and narrower than
-- the dungeon band, so that window left listed pickups waiting on Accept.
-- Returns true / false, or nil to defer when QuestieDB has no quest level yet.
function JustLevelData.AllowAutoGrab(step, settings)
    if type(step) ~= "table" then
        return false
    end
    settings = settings or {}
    local questId = tonumber(step.questId)
    if not questId or questId <= 0 then
        return false
    end
    local playerLevel = tonumber(settings.playerLevel)
    if type(playerLevel) ~= "number" or playerLevel <= 0 then
        if UnitLevel then
            local ok, level = pcall(UnitLevel, "player")
            if ok and type(level) == "number" and level > 0 then
                playerLevel = level
            end
        end
    end
    if type(playerLevel) ~= "number" or playerLevel <= 0 then
        playerLevel = 1
    end

    -- A later chain quest is not offered until its previous quests are turned
    -- in. Auto-grab waits until the game will offer the quest.
    if JustLevelData.Ready() then
        local inLog = {}
        eachLog(function(id)
            inLog[id] = true
        end)
        if not JustLevelFilter.QuestAcceptable(acceptFacts(questId), acceptContext(playerLevel, inLog)) then
            return false
        end
    end

    local quest = dbQuest()
    local req = call(quest.requiredLevel, questId) or 0
    if type(req) == "number" and req > playerLevel then
        return false
    end
    local maxLevel = call(quest.requiredMaxLevel, questId) or 0
    if type(maxLevel) == "number" and maxLevel > 0 and playerLevel > maxLevel then
        return false
    end

    if questAvoided(settings, questId, step.title) then
        return false
    end

    local isAttune = JustLevelGuides.AttuneIdForQuest
        and JustLevelGuides.AttuneIdForQuest(questId)
        and true or false
    -- Attune chains skip the instance checkbox — they need finishing
    -- eventually even when Instances is cleared — but not the level window.
    local openDungeonPickup = false
    local openDungeon = nil
    if not isAttune then
        local dungeon = step.dungeonPickup and true or false
        if not dungeon then
            dungeon = questOnDungeonPath(questId) and true or false
        end
        if dungeon then
            local zone = call(quest.zoneOrSort, questId)
            local dungeonIds = JustLevelGuides.DungeonsForQuest(questId, zone, parentZone(zone))
            openDungeon = type(settings.guide) == "string"
                and JustLevelGuides.DungeonById
                and JustLevelGuides.DungeonById(settings.guide)
            if (not dungeonIds or #dungeonIds == 0) and openDungeon then
                dungeonIds = { settings.guide }
            end
            -- The open dungeon guide already chose this instance. The
            -- Instances checkbox only gates the leveling route.
            if openDungeon and type(dungeonIds) == "table" then
                for i = 1, #dungeonIds do
                    if dungeonIds[i] == settings.guide then
                        openDungeonPickup = true
                        break
                    end
                end
            end
            if not openDungeonPickup then
                local dungeonAllowed = JustLevelFilter.AllowInstancePickup({
                    dungeonIds = dungeonIds,
                    instancePickups = settings.instancePickups,
                }) and true or false
                if not dungeonAllowed then
                    return false
                end
            end
        end
    end

    -- QuestieDB quest level is required. requiredLevel is a separate gate
    -- above; using it as the window level auto-grabs high-level quests whose
    -- requirement sits in range. Gossip-alone accepts leaked below-window
    -- quests when the DB was still empty on the first open after /reload.
    local dbLevel = JustLevelFilter.QuestLevel(call(quest.questLevel, questId))
    if not dbLevel then
        return nil
    end
    if openDungeonPickup and openDungeon then
        -- Match dungeonGuide.pickups: the ± window, or the instance band,
        -- or a lead-in quest kept while it is not above that band.
        if JustLevelFilter.IncludeQuest(false, dbLevel, playerLevel, settings.levelsBelow, settings.levelsAbove) then
            return true
        end
        local minLevel = tonumber(openDungeon.minLevel) or 1
        local maxLevel = tonumber(openDungeon.maxLevel) or minLevel
        if dbLevel >= minLevel and dbLevel <= maxLevel then
            return true
        end
        if openDungeon.outside and openDungeon.outside[questId] and dbLevel <= maxLevel then
            return true
        end
        -- In Nightmares is level 25, one above the Wailing Caverns band.
        if openDungeon.followups and openDungeon.followups[questId] then
            return true
        end
        return false
    end
    if not JustLevelFilter.IncludeQuest(false, dbLevel, playerLevel, settings.levelsBelow, settings.levelsAbove) then
        return false
    end
    return true
end

-- ZoneDB's parent, or the static subzone table QuestieDB ships for map pins.
local function areaParent(areaId)
    local fromModule = parentZone(areaId)
    if type(fromModule) == "number" and fromModule > 0 then
        return fromModule
    end
    local _, parents = zoneMaps()
    local parent = parents and parents[areaId]
    if type(parent) == "number" and parent > 0 then
        return parent
    end
    return nil
end

-- Level, start, and rewards for the Skipped quests settings tab.
JustLevelData.questFacts = { memo = {}, zones = {}, money = {}, asked = {} }

function JustLevelData.questFacts.plain(value)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if not ok or secret then
            return nil
        end
    end
    return value
end

function JustLevelData.questFacts.read(fn, id)
    return JustLevelData.questFacts.plain(call(fn, id))
end

function JustLevelData.questFacts.sync()
    local facts = JustLevelData.questFacts
    local quest = dbQuest()
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    if facts.source ~= quest or facts.faction ~= faction then
        facts.source, facts.faction = quest, faction
        facts.memo, facts.zones, facts.dungeons = {}, {}, nil
    end
    local level = facts.read(UnitLevel, "player")
    if facts.playerLevel ~= level then
        facts.playerLevel = level
        facts.money = {}
    end
    return facts
end

function JustLevelData.questFacts.dungeon(areaId)
    local facts = JustLevelData.questFacts
    if not facts.dungeons then
        facts.dungeons = {}
        local private = zonePrivate()
        local list = private and loadDataTable(private.dungeons)
        if type(list) == "table" then
            for id, entry in pairs(list) do
                local name = type(entry) == "table" and entry[1]
                if type(name) == "string" and name ~= "" then
                    facts.dungeons[id] = name
                    if type(entry[2]) == "table" then
                        for _, other in ipairs(entry[2]) do
                            facts.dungeons[other] = name
                        end
                    end
                end
            end
        end
    end
    return facts.dungeons[areaId]
end

-- The zone or dungeon that holds a QuestieDB area.
function JustLevelData.questFacts.zone(areaId)
    areaId = tonumber(areaId)
    if not areaId or areaId <= 0 then
        return nil
    end
    local facts = JustLevelData.questFacts
    local cached = facts.zones[areaId]
    if cached ~= nil then
        return cached or nil
    end
    local name = facts.dungeon(areaId)
    if not name then
        local uiMap = uiMapForArea(areaId)
        local zoneMap = uiMap and JustLevelFilter.ZoneMap(uiMap)
        local info = zoneMap and JustLevelFilter.MapInfo(zoneMap)
        name = type(info) == "table" and facts.plain(info.name) or nil
    end
    if (type(name) ~= "string" or name == "") and C_Map and type(C_Map.GetAreaInfo) == "function" then
        name = facts.read(C_Map.GetAreaInfo, areaParent(areaId) or areaId)
    end
    if type(name) ~= "string" or name == "" then
        name = nil
    end
    facts.zones[areaId] = name or false
    return name
end

-- Where one giver stands. zoneID is a plain number; the spawn table is only
-- decoded for the few givers that have none.
function JustLevelData.questFacts.giverArea(kind, db, id)
    local facts = JustLevelData.questFacts
    local area = db and call(db.zoneID, id)
    if type(area) == "number" and area > 0 then
        return area
    end
    local root = JustLevelData.spawnRawMemo
    if not (root and root[kind] and root[kind][id] ~= nil) then
        facts.decoded = true
    end
    local spawns = JustLevelData.RawSpawns(kind, id, nil, true)
    local best, most
    if type(spawns) == "table" then
        for key, coords in pairs(spawns) do
            local candidate = tonumber(key)
            local count = type(coords) == "table" and #coords or 0
            if candidate and candidate > 0 and (not best or count > most or (count == most and candidate < best)) then
                best, most = candidate, count
            end
        end
    end
    return best
end

function JustLevelData.questFacts.start(questId)
    local facts = JustLevelData.questFacts
    local quest = dbQuest()
    local givers = call(quest.startedBy, questId)
    local npcs, objects = idsOf(givers, 1), idsOf(givers, 2)
    if #npcs > 0 then
        local npc = dbNpc()
        local pick = npcs[1]
        local other = facts.faction == "Horde" and "A" or facts.faction == "Alliance" and "H" or nil
        if other and #npcs > 1 and npc then
            for i = 1, #npcs do
                local friendly = call(npc.friendlyToFaction, npcs[i])
                if friendly and friendly ~= other then
                    pick = npcs[i]
                    break
                end
            end
        end
        local name = npc and call(npc.name, pick)
        return (type(name) == "string" and name ~= "") and name or nil, facts.zone(facts.giverArea("npc", npc, pick))
    end
    if #objects > 0 then
        local name = JustLevelData.ObjectName(objects[1])
        if name == "Object " .. tostring(objects[1]) then
            name = nil
        end
        return name, facts.zone(facts.giverArea("object", dbObject(), objects[1]))
    end
    local item = dbItem()
    local itemId = idsOf(givers, 3)[1] or (itemStartByQuest and itemStartByQuest[questId] and itemStartByQuest[questId][1])
    if not itemId and item then
        local source = call(quest.sourceItemId, questId)
        if type(source) == "number" and source > 0 and call(item.startQuest, source) == questId then
            itemId = source
        end
    end
    if not itemId or not item then
        return nil, nil
    end
    local name = itemNameOfId(itemId)
    local drops = collectDropNpcIds(call(item.npcDrops, itemId), 8)
    local kind, db = "npc", dbNpc()
    if #drops == 0 then
        drops, kind, db = collectDropNpcIds(call(item.objectDrops, itemId), 8), "object", dbObject()
    end
    local zone
    for i = 1, #drops do
        local area = db and call(db.zoneID, drops[i])
        zone = facts.zone(area)
        if zone then
            break
        end
    end
    if not zone and drops[1] then
        zone = facts.zone(facts.giverArea(kind, db, drops[1]))
    end
    return name, zone
end

-- Whether the client holds this quest's rewards.
function JustLevelData.questFacts.rewardsLoaded(questId)
    local facts = JustLevelData.questFacts
    local has = type(HaveQuestRewardData) == "function" and HaveQuestRewardData or HaveQuestData
    return facts.read(has, questId) and true or false
end

function JustLevelData.questFacts.xp(questId)
    local facts = JustLevelData.questFacts
    local known = facts.plain(JustLevelData.KnownQuestTurnInXP(questId))
    if type(known) == "number" and known > 0 then
        return known
    end
    -- Max level pays no quest XP. Keep that 0 so details do not look unknown.
    local lib = ns.LibQuestieDB
    local support = lib and lib.Support and call(lib.Support.Get, "QuestXP")
    local entry = type(support) == "table" and type(support.db) == "table" and support.db[questId]
    local questLevel = type(entry) == "table" and tonumber(entry[1])
    local base = type(entry) == "table" and tonumber(entry[2])
    local player = facts.read(UnitLevel, "player")
    if questLevel and base and questLevel > 0 and base > 0 and type(player) == "number" and player > 0 then
        local maxLevel = type(GetMaxPlayerLevel) == "function" and facts.plain(GetMaxPlayerLevel()) or 60
        if type(maxLevel) == "number" and player >= maxLevel then
            return 0
        end
    end
    if type(GetQuestLogRewardXP) == "function" and facts.rewardsLoaded(questId) then
        local xp = facts.read(GetQuestLogRewardXP, questId)
        if type(xp) == "number" and xp >= 0 then
            return xp
        end
    end
    return nil
end

-- Copper the quest pays, or nil until the client has loaded its rewards.
function JustLevelData.questFacts.copper(questId)
    local facts = JustLevelData.questFacts
    if facts.money[questId] then
        return facts.money[questId]
    end
    if type(GetQuestLogRewardMoney) ~= "function" then
        return nil
    end
    local money = facts.read(GetQuestLogRewardMoney, questId)
    if type(money) ~= "number" then
        return nil
    end
    if money > 0 or facts.rewardsLoaded(questId) then
        money = math.max(0, money)
        facts.money[questId] = money
        return money
    end
    return nil
end

function JustLevelData.questFacts.now()
    return type(GetTime) == "function" and GetTime() or 0
end

-- Ask the client for one quest's rewards. True while an answer may still come.
function JustLevelData.questFacts.request(questId)
    local facts = JustLevelData.questFacts
    local asked = facts.asked[questId]
    if asked then
        if not asked.preload and type(HaveQuestData) == "function" and facts.read(HaveQuestData, questId)
            and C_TaskQuest and type(C_TaskQuest.RequestPreloadRewardData) == "function" then
            asked.preload = true
            pcall(C_TaskQuest.RequestPreloadRewardData, questId)
        end
        return facts.now() - asked.at < 10
    end
    if type(GetQuestLogRewardMoney) ~= "function" or not (C_QuestLog and type(C_QuestLog.RequestLoadQuestByID) == "function") then
        return false
    end
    facts.asked[questId] = { at = facts.now() }
    if not pcall(C_QuestLog.RequestLoadQuestByID, questId) then
        facts.asked[questId].at = -math.huge
        return false
    end
    return true
end

-- Fill in rewards that change with level or arrive from the client later.
function JustLevelData.questFacts.rewards(questId, info)
    local facts = JustLevelData.questFacts
    info.money = facts.copper(questId)
    info.loading = info.money == nil and facts.request(questId) or false
    info.xp = facts.xp(questId)
    return info
end

function JustLevelData.CachedQuestFacts(questId)
    return JustLevelData.questFacts.sync().memo[questId]
end

-- Level, giver, and zone for one quest, without asking for its rewards.
function JustLevelData.QuestStartFacts(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    local facts = JustLevelData.questFacts.sync()
    local info = facts.memo[questId]
    if not info then
        info = {}
        if facts.source then
            info.level = JustLevelData.QuestieQuestLevel(questId)
            info.giver, info.zone = facts.start(questId)
        end
        facts.memo[questId] = info
    end
    return info
end

-- Level, giver, zone, XP, and money for one quest. Missing values stay nil.
function JustLevelData.QuestFacts(questId)
    local info = JustLevelData.QuestStartFacts(questId)
    return info and JustLevelData.questFacts.rewards(tonumber(questId), info)
end

-- itemId -> quests that item starts. Nil until ItemDB can answer. A quest
-- record often leaves startedBy empty when the start is the drop itself.
-- Checking pickups no longer builds this; held bag items call startQuest
-- directly. `onStep` still yields when a later phase needs the full index.
local function ensureItemStarts(onStep)
    if itemStartByQuest ~= nil then
        return true
    end
    local item = dbItem()
    if not item or type(item.GetAllIds) ~= "function" or type(item.startQuest) ~= "function" then
        return false
    end
    -- GetAllIds is one Questie call with no internal yield. Tick before and
    -- after so a cold index cannot spend the whole frame when a later phase
    -- needs every item starter.
    if type(onStep) == "function" then
        onStep()
    end
    JustLevelFilter.NoteTickWork("getAllIds", 1)
    local ok, ids = pcall(item.GetAllIds)
    if type(onStep) == "function" then
        onStep()
    end
    if not ok or type(ids) ~= "table" then
        return false
    end
    local index = {}
    local byItem = {}
    for i = 1, #ids do
        if type(onStep) == "function" then
            onStep()
        end
        local itemId = ids[i]
        local started = call(item.startQuest, itemId)
        if type(started) == "number" and started > 0 and type(itemId) == "number" and itemId > 0 then
            if not byItem[itemId] then
                byItem[itemId] = started
            end
            local bag = index[started]
            if not bag then
                bag = {}
                index[started] = bag
            end
            if #bag < 4 then
                bag[#bag + 1] = itemId
            end
        end
    end
    itemStartByQuest = index
    itemQuestByItem = byItem
    return true
end

local function bagLimit()
    local count = NUM_BAG_SLOTS
    if type(count) ~= "number" or count < 0 then
        count = 4
    end
    if count > 11 then
        count = 11
    end
    return count
end

local function itemIdFromValues(values)
    local first = values[1]
    if type(first) == "table" then
        local id = tonumber(first.itemID or first.itemId)
        if id and id > 0 then
            return id
        end
    end
    for i = 1, #values do
        local value = values[i]
        if type(value) == "string" then
            local id = tonumber(value:match("item:(%d+)"))
            if id and id > 0 then
                return id
            end
        end
    end
    return nil
end

-- Backpack and equipped bags. Bank slots are not bags you are carrying.
local function packItemInfo(ok, ...)
    if not ok then
        return nil
    end
    local packed = reuse.infoPack
    if not packed then
        packed = {}
        reuse.infoPack = packed
    end
    local n = select("#", ...)
    for i = 1, n do
        packed[i] = select(i, ...)
    end
    for i = n + 1, #packed do
        packed[i] = nil
    end
    return packed
end

local function eachHeldItem(fn)
    local slotsFn = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    if type(slotsFn) ~= "function" then
        return
    end
    local idFn = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
    local linkFn = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
    local infoFn = (C_Container and C_Container.GetContainerItemInfo) or GetContainerItemInfo
    for bag = 0, bagLimit() do
        local okSlots, slots = pcall(slotsFn, bag)
        slots = okSlots and tonumber(slots) or 0
        if slots < 0 then
            slots = 0
        elseif slots > 40 then
            slots = 40
        end
        for slot = 1, slots do
            local id
            if type(idFn) == "function" then
                local ok, value = pcall(idFn, bag, slot)
                if ok and type(value) == "number" and value > 0 then
                    id = value
                end
            end
            if not id and type(linkFn) == "function" then
                local ok, link = pcall(linkFn, bag, slot)
                if ok and type(link) == "string" then
                    id = tonumber(link:match("item:(%d+)"))
                end
            end
            if not id and type(infoFn) == "function" then
                local packed = packItemInfo(pcall(infoFn, bag, slot))
                if packed then
                    id = itemIdFromValues(packed)
                end
            end
            if id then
                fn(id, bag, slot)
            end
        end
    end
end

local function itemNameOf(itemId)
    local item = dbItem()
    local name = item and call(item.name, itemId)
    if type(name) ~= "string" or name == "" then
        return "Quest item"
    end
    return name
end

-- questId -> { id, name } for a quest-starting item currently in the bags.
-- Prefer item.startQuest on the held id. Building Questie's full item→quest
-- index (GetAllIds) is deferred until a later scan that needs every starter.
local function noteHeldStarter(itemId, questId)
    local map = reuse.heldMap
    if type(questId) ~= "number" or questId <= 0 or map[questId] then
        return
    end
    local items = reuse.heldItems
    local item = items[questId]
    if not item then
        item = {}
        items[questId] = item
    end
    item.id = itemId
    item.name = itemNameOf(itemId)
    map[questId] = item
end

local function heldStarters(onStep)
    if not reuse.heldMap then
        reuse.heldMap = {}
        reuse.heldItems = {}
    end
    clearReuse(reuse.heldMap)
    local item = dbItem()
    if not item or type(item.startQuest) ~= "function" then
        return reuse.heldMap
    end
    eachHeldItem(function(itemId)
        if type(onStep) == "function" then
            onStep()
        end
        if type(itemId) ~= "number" or itemId <= 0 then
            return
        end
        local questId = call(item.startQuest, itemId)
        if (type(questId) ~= "number" or questId <= 0) and type(itemQuestByItem) == "table" then
            questId = itemQuestByItem[itemId]
        end
        noteHeldStarter(itemId, questId)
    end)
    if type(onStep) == "function" then
        onStep()
    end
    return reuse.heldMap
end

local function stampHeld(held)
    local ids = reuse.heldIds
    if not ids then
        ids = {}
        reuse.heldIds = ids
    end
    for i = #ids, 1, -1 do
        ids[i] = nil
    end
    for _, item in pairs(held) do
        if type(item) == "table" and type(item.id) == "number" then
            ids[#ids + 1] = item.id
        end
    end
    table.sort(ids)
    return table.concat(ids, ",")
end

-- Bag item ids only. Does not build Questie's item→quest index. Build used to
-- call heldStarters() here before the scan coroutine could yield, so a cold
-- GetAllIds walk was blamed on "reading the quest log" and blew the frame.
-- Inlined on JustLevelData (no extra file local) to stay under Lua 5.1's limit.
function JustLevelData.HeldStarterStamp()
    local ids = reuse.bagStampIds
    if not ids then
        ids = {}
        reuse.bagStampIds = ids
    end
    for i = #ids, 1, -1 do
        ids[i] = nil
    end
    local seen = reuse.bagStampSeen
    if not seen then
        seen = {}
        reuse.bagStampSeen = seen
    end
    clearReuse(seen)
    eachHeldItem(function(itemId)
        if type(itemId) == "number" and itemId > 0 and not seen[itemId] then
            seen[itemId] = true
            ids[#ids + 1] = itemId
        end
    end)
    table.sort(ids)
    return table.concat(ids, ",")
end

function JustLevelData.FindBagItem(itemId)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 then
        return nil
    end
    local foundBag, foundSlot
    eachHeldItem(function(id, bag, slot)
        if not foundBag and id == itemId then
            foundBag, foundSlot = bag, slot
        end
    end)
    return foundBag, foundSlot
end

local function appendDropIds(list, seen, raw)
    if type(raw) ~= "table" then
        return
    end
    local function add(id)
        id = tonumber(id)
        if not id or id <= 0 or seen[id] then
            return
        end
        if #list >= 8 then
            return true
        end
        seen[id] = true
        list[#list + 1] = id
        return #list >= 8
    end
    for _, id in ipairs(raw) do
        if add(id) then
            return
        end
    end
    -- Hash-shaped Forever drop tables: keys are the creature ids.
    local listed = 0
    for _ in ipairs(raw) do
        listed = listed + 1
    end
    if listed > 0 then
        return
    end
    for key, value in pairs(raw) do
        if type(key) == "number" and add(key) then
            return
        end
        if type(value) == "number" and add(value) then
            return
        end
    end
end

-- Quest items that start a quest by dropping. Nil when an NPC or object
-- gives the quest and no item starts it, or when the item has no drop.
-- An item start still counts when an NPC is also listed. zones are the spawn
-- areas plus their parents, so a subzone still claims the instance.
local function starterDrop(questId, onStep)
    local cached = dropCache[questId]
    if cached ~= nil then
        return cached or nil
    end
    local quest = dbQuest()
    local givers = call(quest.startedBy, questId)
    ensureItemStarts()
    local listed = idsOf(givers, 3)
    local indexed = itemStartByQuest and itemStartByQuest[questId]
    local hasItem = #listed > 0 or (type(indexed) == "table" and #indexed > 0)
    if (#idsOf(givers, 1) > 0 or #idsOf(givers, 2) > 0) and not hasItem then
        dropCache[questId] = false
        return nil
    end
    local seenItem = {}
    local itemIds = {}
    local function addItem(id)
        if type(id) == "number" and id > 0 and not seenItem[id] and #itemIds < 4 then
            seenItem[id] = true
            itemIds[#itemIds + 1] = id
        end
    end
    local listed = idsOf(givers, 3)
    for i = 1, #listed do
        addItem(listed[i])
    end
    local indexed = itemStartByQuest and itemStartByQuest[questId]
    if type(indexed) == "table" then
        for i = 1, #indexed do
            addItem(indexed[i])
        end
    end
    if #itemIds == 0 then
        local source = call(quest.sourceItemId, questId)
        local item = dbItem()
        if item and call(item.startQuest, source) == questId then
            addItem(source)
        end
    end
    if #itemIds == 0 then
        -- The item scan has not run yet. A later pass can still find startQuest.
        if itemStartByQuest ~= nil then
            dropCache[questId] = false
        end
        return nil
    end
    local item = dbItem()
    local npcIds, objectIds = {}, {}
    local seenNpc, seenObject = {}, {}
    local named
    for i = 1, #itemIds do
        local before = #npcIds + #objectIds
        appendDropIds(npcIds, seenNpc, item and call(item.npcDrops, itemIds[i]))
        appendDropIds(objectIds, seenObject, item and call(item.objectDrops, itemIds[i]))
        if not named and (#npcIds + #objectIds) > before then
            named = itemIds[i]
        end
    end
    if not named then
        dropCache[questId] = false
        return nil
    end
    local places = npcPlaces(npcIds, onStep)
    local objects = objectPlaces(objectIds, onStep)
    for i = 1, #objects do
        places[#places + 1] = objects[i]
    end
    if #places == 0 then
        return nil
    end
    local zones, seenZone = {}, {}
    local function pushZone(areaId)
        areaId = tonumber(areaId)
        if not areaId or areaId <= 0 or seenZone[areaId] then
            return
        end
        seenZone[areaId] = true
        zones[#zones + 1] = areaId
        local parent = areaParent(areaId)
        if parent and parent ~= areaId then
            pushZone(parent)
        end
    end
    for i = 1, #places do
        pushZone(places[i].areaId)
    end
    local itemName = item and call(item.name, named)
    if type(itemName) ~= "string" or itemName == "" then
        itemName = nil
    end
    local info = {
        itemId = named,
        itemName = itemName,
        places = places,
        zones = zones,
    }
    dropCache[questId] = info
    return info
end

local function placeInDungeon(place, dungeon)
    if type(place) ~= "table" or not dungeon or not dungeon.areaSet then
        return false
    end
    local parent = areaParent(place.areaId)
    if dungeon.areaSet[place.areaId] or (parent and dungeon.areaSet[parent]) then
        return true
    end
    return false
end

-- A loot step for the item that starts the quest. Inside drops stay behind
-- the door. A drop out in the world is gathered before the entrance.
local function starterLootStep(questId, name, level, origin, dungeon, wantInside, onStep)
    local info = starterDrop(questId, onStep)
    if not info then
        return nil
    end
    local mine = {}
    for i = 1, #info.places do
        local place = info.places[i]
        if placeInDungeon(place, dungeon) == wantInside then
            mine[#mine + 1] = place
        end
    end
    if #mine == 0 then
        return nil
    end
    local place = choosePlace(mine, origin, onStep)
    if not place then
        return nil
    end
    local itemName = info.itemName or "the quest item"
    local step = newStep(questId, name, level, "item", "Loot " .. itemName)
    local ids, seen = {}, {}
    for i = 1, #mine do
        local npcId = mine[i].npcId
        if type(npcId) == "number" and npcId > 0 and not seen[npcId] then
            seen[npcId] = true
            ids[#ids + 1] = npcId
        end
    end
    step.targets = targetsFrom(ids)
    applyPlace(step, place, wantInside)
    step.insideDungeon = wantInside and true or false
    return finishStep(step, 1)
end

local function dropStep(questId, name, level, origin, dungeon, onStep)
    return starterLootStep(questId, name, level, origin, dungeon, true, onStep)
end

local function outsideDropStep(questId, name, level, origin, dungeon, onStep)
    return starterLootStep(questId, name, level, origin, dungeon, false, onStep)
end

-- Use a quest item you already hold. It has no pin: you do it where you stand,
-- and the route does not walk you into the dungeon until the quest is accepted.
local function useStarterStep(questId, name, level, item, dungeon)
    local itemName = item and item.name or "the quest item"
    local step = newStep(questId, name, level, "pickup", "Use " .. itemName)
    step.key = questId .. ":itemstart"
    step.item = { id = item and item.id, name = itemName }
    step.activateItem = true
    if dungeon then
        step.dungeonPickup = true
    end
    return finishStep(step, 1)
end

local function normInstance(name)
    local value = string.lower(name or "")
    value = value:gsub("^%s+", ""):gsub("%s+$", "")
    value = value:gsub("^the ", "")
    return value
end

-- True when the player is already in this instance, so the entrance step is done.
local function playerInsideDungeon(dungeon)
    if not IsInInstance or not GetInstanceInfo then
        return false
    end
    local okIn, inside = pcall(IsInInstance)
    if not okIn or not inside then
        return false
    end
    local okName, name = pcall(GetInstanceInfo)
    if not okName or type(name) ~= "string" then
        return false
    end
    local inst = normInstance(name)
    local want = normInstance(dungeon.name)
    if inst == "" or want == "" then
        return false
    end
    return inst == want
        or string.find(inst, want, 1, true) ~= nil
        or string.find(want, inst, 1, true) ~= nil
end

-- True when this dungeon area is the player's current instance map, or the
-- instance / map name is this dungeon. Parent outdoor maps are ignored so
-- standing in Tirisfal does not count as being inside Scarlet Monastery.
function JustLevelData.PlayerInDungeon(dungeon)
    if type(dungeon) ~= "table" then
        return false
    end
    if playerInsideDungeon(dungeon) then
        return true
    end
    if not IsInInstance then
        return false
    end
    local okIn, inside = pcall(IsInInstance)
    if not okIn or not inside then
        return false
    end
    local map
    if C_Map and C_Map.GetBestMapForUnit then
        local okMap, got = pcall(C_Map.GetBestMapForUnit, "player")
        if okMap then
            map = tonumber(got)
        end
    end
    if type(map) ~= "number" or map <= 0 then
        return false
    end
    if dungeon.areaSet and dungeon.areaSet[map] then
        return true
    end
    local zone = Zone()
    local areas = dungeon.areas
    if zone and zone.GetUiMapIdByAreaId and type(areas) == "table" then
        for i = 1, #areas do
            local okUi, uiMap = pcall(zone.GetUiMapIdByAreaId, zone, areas[i])
            if okUi and tonumber(uiMap) == map then
                return true
            end
        end
    end
    if C_Map and C_Map.GetMapInfo then
        local okInfo, info = pcall(C_Map.GetMapInfo, map)
        if okInfo and type(info) == "table" and type(info.name) == "string" then
            local inst = normInstance(info.name)
            local want = normInstance(dungeon.name)
            if inst ~= "" and want ~= "" and (inst == want
                or string.find(inst, want, 1, true) ~= nil
                or string.find(want, inst, 1, true) ~= nil) then
                return true
            end
        end
    end
    return false
end

-- The dungeon that owns this spawn area, if a guide lists it.
function JustLevelData.DungeonForArea(areaId)
    areaId = tonumber(areaId) or areaId
    if type(areaId) ~= "number" or areaId <= 0 then
        return nil
    end
    local parent = areaParent(areaId)
    local list = JustLevelGuides and JustLevelGuides.DUNGEON_LIST
    if type(list) ~= "table" then
        return nil
    end
    for i = 1, #list do
        local dungeon = list[i]
        local set = dungeon and dungeon.areaSet
        if set and (set[areaId] or (parent and set[parent])) then
            return dungeon
        end
    end
    return nil
end

-- True when every spawn of this creature is inside a dungeon. A collect that
-- also drops outdoors, such as Heart of Zeal from Scarlet Scouts, is not.
function JustLevelData.NpcOnlyInsideInstance(npcId)
    npcId = tonumber(npcId)
    if not npcId or npcId <= 0 then
        return false
    end
    local memo = JustLevelData.npcInsideMemo
    if not memo then
        memo = {}
        JustLevelData.npcInsideMemo = memo
    end
    local cached = memo[npcId]
    if cached ~= nil then
        return cached and true or false
    end
    local raw = JustLevelData.RawSpawns and JustLevelData.RawSpawns("npc", npcId, nil, true)
    if type(raw) ~= "table" then
        memo[npcId] = false
        return false
    end
    local saw = false
    for areaId in pairs(raw) do
        local id = tonumber(areaId) or areaId
        if type(id) == "number" and id > 0 then
            saw = true
            local parent = areaParent(id)
            local inside = areaIsDungeon(id) or (parent and areaIsDungeon(parent))
                or JustLevelData.DungeonForArea(id) ~= nil
            if not inside then
                memo[npcId] = false
                return false
            end
        end
    end
    memo[npcId] = saw and true or false
    return saw
end

-- While the player is outside, Targets leaves off a creature that can only
-- be killed inside an instance. Once inside that instance, the same creature
-- can show. Outdoor droppers of the current step stay listed.
function JustLevelData.TargetReachableNow(target, step)
    if type(target) ~= "table" then
        return true
    end
    local npcId = tonumber(target.npcId)
    if (not npcId or npcId <= 0) and type(target.name) == "string" and target.name ~= ""
        and JustLevelData.NpcIdByName then
        npcId = JustLevelData.NpcIdByName(target.name)
    end
    if type(npcId) == "number" and npcId > 0 and JustLevelData.NpcOnlyInsideInstance(npcId) then
        local raw = JustLevelData.RawSpawns and JustLevelData.RawSpawns("npc", npcId, nil, true)
        if type(raw) == "table" then
            for areaId in pairs(raw) do
                local dungeon = JustLevelData.DungeonForArea(areaId)
                if dungeon and JustLevelData.PlayerInDungeon(dungeon) then
                    return true
                end
            end
        end
        -- Instance-only, and the player is not in that instance.
        if IsInInstance and C_Map and C_Map.GetBestMapForUnit and type(raw) == "table" then
            local okIn, inside = pcall(IsInInstance)
            local okMap, map = pcall(C_Map.GetBestMapForUnit, "player")
            map = okMap and tonumber(map) or nil
            if okIn and inside and type(map) == "number" then
                local zone = Zone()
                for areaId in pairs(raw) do
                    local id = tonumber(areaId) or areaId
                    if id == map then
                        return true
                    end
                    if zone and zone.GetUiMapIdByAreaId then
                        local okUi, uiMap = pcall(zone.GetUiMapIdByAreaId, zone, id)
                        if okUi and tonumber(uiMap) == map then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end
    if type(step) == "table" and step.insideDungeon then
        if IsInInstance then
            local ok, inside = pcall(IsInInstance)
            if ok and inside then
                return true
            end
        end
        return false
    end
    return true
end

-- Areas where the quest is completed: objective spawns, the trigger, and the
-- turn-in. Parents are included so a subzone still claims the instance. The
-- starter's own drop is not work; that lives on the drop list.
-- `onStep` yields through RawSpawns so dungeon pickups (keep → addNpc) cannot
-- stack cold Questie decodes past the frame budget. Shared spawnRawMemo means
-- a pickup expand and a dungeon claim share one decode per NPC.
local function workZones(questId, onStep)
    local cached = workCache[questId]
    if cached ~= nil then
        return cached or nil
    end
    local zones, seen = {}, {}
    local function rememberArea(areaId)
        areaId = tonumber(areaId) or areaId
        if type(areaId) ~= "number" or areaId <= 0 or seen[areaId] then
            return
        end
        seen[areaId] = true
        zones[#zones + 1] = areaId
        local parent = areaParent(areaId)
        if parent and parent ~= areaId then
            rememberArea(parent)
        end
    end
    local function rememberSpawns(spawns)
        if type(spawns) ~= "table" then
            return
        end
        for areaId in pairs(spawns) do
            rememberArea(areaId)
        end
    end
    local buckets = bucketsFor(questId)
    local item = dbItem()
    local function step()
        if type(onStep) == "function" then
            onStep()
        end
    end
    local function addNpc(npcId)
        rememberSpawns(JustLevelData.RawSpawns("npc", npcId, onStep))
        step()
    end
    local function addObject(objectId)
        rememberSpawns(JustLevelData.RawSpawns("object", objectId, onStep))
        step()
    end
    for i = 1, #buckets.monster do
        local ids = buckets.monster[i].ids or {}
        for j = 1, #ids do
            addNpc(ids[j])
        end
    end
    for i = 1, #buckets.object do
        local ids = buckets.object[i].ids or {}
        for j = 1, #ids do
            addObject(ids[j])
        end
    end
    for i = 1, #buckets.item do
        local ids = buckets.item[i].ids or {}
        for j = 1, #ids do
            local itemId = ids[j]
            local drops = collectDropNpcIds(item and call(item.npcDrops, itemId), 8)
            for jDrop = 1, #drops do
                addNpc(drops[jDrop])
            end
            -- Same Forever hash shape as npcDrops; ipairs missed object sources.
            local objects = collectDropNpcIds(item and call(item.objectDrops, itemId), 8)
            for jDrop = 1, #objects do
                addObject(objects[jDrop])
            end
            step()
        end
    end
    local quest = dbQuest()
    local trigger = call(quest.triggerEnd, questId)
    if type(trigger) == "table" then
        rememberSpawns(trigger[2])
        step()
    end
    local turnin = call(quest.finishedBy, questId)
    local turnNpcs = idsOf(turnin, 1)
    for i = 1, #turnNpcs do
        addNpc(turnNpcs[i])
    end
    local turnObjects = idsOf(turnin, 2)
    for i = 1, #turnObjects do
        addObject(turnObjects[i])
    end
    if #zones == 0 then
        workCache[questId] = false
        return nil
    end
    workCache[questId] = zones
    return zones
end

-- One pass over every available quest, then each dungeon guide reads its own ids.
-- The available set is edited in place, so a quest-log change drops this index.
local function questEntry(questId, zone)
    local entry = { id = questId, zone = zone, parent = parentZone(zone) }
    local info = starterDrop(questId)
    if info and type(info.zones) == "table" then
        entry.drops = info.zones
    end
    local work = workZones(questId)
    if work then
        entry.work = work
    end
    return entry
end

local function areaClaims(dungeon, areaId)
    local areas = dungeon and dungeon.areaSet
    if not areas or type(areaId) ~= "number" or areaId <= 0 then
        return false
    end
    if areas[areaId] then
        return true
    end
    local parent = areaParent(areaId)
    return parent and areas[parent] and true or false
end

-- Zone, an instance-only starter drop, then work that happens only here.
-- The answer is kept until quest data is invalidated, so a refresh does not
-- read it again. `onStep` yields between spawn reads on a cold keep scan.
local function claimsDungeon(questId, dungeon, onStep)
    if not dungeon then
        return false
    end
    local memo = claimMemo[dungeon.id]
    if not memo then
        memo = {}
        claimMemo[dungeon.id] = memo
    end
    local known = memo[questId]
    if known ~= nil then
        return known
    end
    if JustLevelFilter.NoteTickWork then
        JustLevelFilter.NoteTickWork("claims", 1)
    end
    if type(dungeon.insideFinds) == "table" and dungeon.insideFinds[questId] then
        memo[questId] = true
        return true
    end
    if JustLevelFilter.IsClothDonation(questName(questId)) then
        memo[questId] = false
        return false
    end
    -- A spawn belongs here only when every known location is this instance.
    -- Tin veins, crates, and outdoor camps that also stand inside a dungeon
    -- are shared world sources. They do not make the quest a dungeon quest.
    local function spawnsOnlyInDungeon(spawns)
        if type(spawns) ~= "table" then
            return false
        end
        local inside = false
        for areaId in pairs(spawns) do
            areaId = tonumber(areaId) or areaId
            if areaClaims(dungeon, areaId) then
                inside = true
            elseif type(areaId) == "number" and areaId > 0 then
                return false
            end
        end
        return inside
    end
    local function itemOnlyInDungeon(itemId)
        local item = dbItem()
        if not item or type(itemId) ~= "number" or itemId <= 0 then
            return false
        end
        local inside = false
        local function note(kind, id)
            local spawns = JustLevelData.RawSpawns(kind, id, onStep)
            if type(onStep) == "function" then
                onStep()
            end
            if type(spawns) ~= "table" then
                return true
            end
            for areaId in pairs(spawns) do
                areaId = tonumber(areaId) or areaId
                if areaClaims(dungeon, areaId) then
                    inside = true
                elseif type(areaId) == "number" and areaId > 0 then
                    return false
                end
            end
            return true
        end
        local npcs = collectDropNpcIds(call(item.npcDrops, itemId), 0)
        for i = 1, #npcs do
            if not note("npc", npcs[i]) then
                return false
            end
        end
        local objects = collectDropNpcIds(call(item.objectDrops, itemId), 0)
        for i = 1, #objects do
            if not note("object", objects[i]) then
                return false
            end
        end
        return inside
    end
    local function starterOwns()
        local info = starterDrop(questId, onStep)
        local places = info and info.places
        if type(places) ~= "table" or #places == 0 then
            return false
        end
        local inside = false
        for i = 1, #places do
            if placeInDungeon(places[i], dungeon) then
                inside = true
            else
                return false
            end
        end
        return inside
    end
    -- Objective work, an instance-only turn-in, or a trigger that happens only
    -- inside this dungeon. bucketsFor already adds Forever item fallbacks such
    -- as the Felvine Shard, which Questie lists only as the sealed reliquary.
    local function workOwns()
        local buckets = bucketsFor(questId)
        for i = 1, #buckets.monster do
            local ids = buckets.monster[i].ids or {}
            for j = 1, #ids do
                local spawns = JustLevelData.RawSpawns("npc", ids[j], onStep)
                if type(onStep) == "function" then
                    onStep()
                end
                if spawnsOnlyInDungeon(spawns) then
                    return true
                end
            end
        end
        for i = 1, #buckets.object do
            local ids = buckets.object[i].ids or {}
            for j = 1, #ids do
                local spawns = JustLevelData.RawSpawns("object", ids[j], onStep)
                if type(onStep) == "function" then
                    onStep()
                end
                if spawnsOnlyInDungeon(spawns) then
                    return true
                end
            end
        end
        for i = 1, #buckets.item do
            local ids = buckets.item[i].ids or {}
            for j = 1, #ids do
                if itemOnlyInDungeon(ids[j]) then
                    return true
                end
            end
        end
        local quest = dbQuest()
        local trigger = call(quest.triggerEnd, questId)
        if type(trigger) == "table" and spawnsOnlyInDungeon(trigger[2]) then
            return true
        end
        -- A chest or NPC that exists only inside the instance can finish the
        -- quest even when the objective itself has no dungeon pin.
        local turnin = call(quest.finishedBy, questId)
        local turnNpcs = idsOf(turnin, 1)
        local turnObjects = idsOf(turnin, 2)
        local sawTurnin = false
        local turninOutside = false
        for i = 1, #turnNpcs do
            local spawns = JustLevelData.RawSpawns("npc", turnNpcs[i], onStep)
            if type(onStep) == "function" then
                onStep()
            end
            if type(spawns) == "table" then
                if spawnsOnlyInDungeon(spawns) then
                    sawTurnin = true
                else
                    turninOutside = true
                end
            end
        end
        for i = 1, #turnObjects do
            local spawns = JustLevelData.RawSpawns("object", turnObjects[i], onStep)
            if type(onStep) == "function" then
                onStep()
            end
            if type(spawns) == "table" then
                if spawnsOnlyInDungeon(spawns) then
                    sawTurnin = true
                else
                    turninOutside = true
                end
            end
        end
        return sawTurnin and not turninOutside
    end
    local owns = areaClaims(dungeon, questZone(questId))
    if not owns then
        owns = starterOwns()
    end
    if not owns then
        owns = workOwns()
    end
    memo[questId] = owns and true or false
    return memo[questId]
end

local function dungeonClaims(questId, dungeon, onStep)
    return claimsDungeon(questId, dungeon, onStep)
end

-- A dungeon guide owns a log quest when the chain lists it on the way in,
-- or when the instance claims the quest. Quest filters do not enter this.
function JustLevelData.DungeonOwnsQuest(dungeonId, questId)
    questId = tonumber(questId)
    if type(dungeonId) ~= "string" or dungeonId == "" or not questId or questId <= 0 then
        return false
    end
    local dungeon = JustLevelGuides and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(dungeonId)
    if not dungeon then
        return false
    end
    if dungeon.outside and dungeon.outside[questId] then
        return true
    end
    if not dbQuest() then
        return false
    end
    return claimsDungeon(questId, dungeon) and true or false
end

local function setStamp(set)
    local count, sum = 0, 0
    for questId in pairs(set) do
        if type(questId) == "number" and questId > 0 then
            count = count + 1
            sum = sum + questId
        end
    end
    return count .. ":" .. sum
end

-- Quests that can be listed before a prerequisite turn-in. Built once per
-- Questie database. A quest-log splice must not call acceptFacts for every
-- catalog id; that walk is what dropped the script at availableUntilCompleted.
function JustLevelData.FollowUpQuestIds(onStep)
    local quest = dbQuest()
    if JustLevelData.followUpQuestSource == quest and type(JustLevelData.followUpQuestIds) == "table" then
        return JustLevelData.followUpQuestIds
    end
    if type(onStep) ~= "function" then
        JustLevelData.followUpFillNeeded = true
        return nil
    end
    local rows = questIndex(onStep)
    local ids = {}
    for i = 1, #(rows or {}) do
        onStep()
        local questId = rows[i].id
        local facts = acceptFacts(questId)
        local preSingle = facts and facts.preSingle
        local preGroup = facts and facts.preGroup
        if (type(preSingle) == "table" and #preSingle > 0) or (type(preGroup) == "table" and #preGroup > 0) then
            ids[#ids + 1] = questId
        end
    end
    JustLevelData.followUpQuestIds = ids
    JustLevelData.followUpQuestSource = quest
    JustLevelData.followUpFillNeeded = nil
    JustLevelData.followUpFill = nil
    return ids
end

function JustLevelData.FollowUpFillPending()
    if JustLevelData.followUpFillNeeded then
        return true
    end
    local quest = dbQuest()
    return not (JustLevelData.followUpQuestSource == quest and type(JustLevelData.followUpQuestIds) == "table")
end

function JustLevelData.ContinueFollowUpFill(maxRows)
    local quest = dbQuest()
    if JustLevelData.followUpQuestSource == quest and type(JustLevelData.followUpQuestIds) == "table" then
        JustLevelData.followUpFillNeeded = nil
        JustLevelData.followUpFill = nil
        return true
    end
    local job = JustLevelData.followUpFill
    if type(job) ~= "table" or job.source ~= quest then
        job = { source = quest, ids = {} }
        JustLevelData.followUpFill = job
    end
    if type(job.rows) ~= "table" then
        job.rows = questIndex() or {}
        job.index = 1
        return false
    end
    maxRows = math.floor(tonumber(maxRows) or 8)
    if maxRows < 1 then
        maxRows = 1
    end
    local clock = debugprofilestop
    local started = type(clock) == "function" and clock() or nil
    local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    local processed = 0
    while job.index <= #job.rows and processed < maxRows do
        local row = job.rows[job.index]
        job.index = job.index + 1
        processed = processed + 1
        if type(row) == "table" then
            local facts = acceptFacts(row.id)
            local preSingle = facts and facts.preSingle
            local preGroup = facts and facts.preGroup
            if (type(preSingle) == "table" and #preSingle > 0) or (type(preGroup) == "table" and #preGroup > 0) then
                job.ids[#job.ids + 1] = row.id
            end
        end
        if type(started) == "number" and (clock() - started) >= budget then
            break
        end
    end
    if job.index <= #job.rows then
        return false
    end
    JustLevelData.followUpQuestIds = job.ids
    JustLevelData.followUpQuestSource = quest
    JustLevelData.followUpFillNeeded = nil
    JustLevelData.followUpFill = nil
    return true
end

-- Quest ids this dungeon can offer. Reused until the available set or the
-- level window changes. Acceptance still depends on the quest log.
-- `onStep` yields inside keep → claimsDungeon → workZones → addNpc so a
-- guide switch after Invalidate (instances clear claim/work caches) stays in
-- budget instead of one Build eating the whole available set.
local function discoverPickups(dungeon, settings, playerLevel, set, onStep)
    local stamp = set and setStamp(set) or "index"
    local key = table.concat({
        dungeon.id,
        tostring(playerLevel),
        tostring(settings.levelsBelow),
        tostring(settings.levelsAbove),
        stamp,
    }, "|")
    local cached = pickupCache[key]
    if cached then
        return cached
    end
    local ids, seen = {}, {}
    local cacheable = true
    local function keep(questId)
        if type(onStep) == "function" then
            onStep()
        end
        if type(questId) ~= "number" or questId <= 0 or seen[questId] then
            return
        end
        if not claimsDungeon(questId, dungeon, onStep) then
            return
        end
        seen[questId] = true
        ids[#ids + 1] = questId
    end
    local function inWindow(questId)
        return passesLevel(questId, questLevelOf(questId), playerLevel, settings, true, dungeon)
    end
    if set then
        for questId in pairs(set) do
            keep(questId)
        end
        -- Questie leaves a follow-up out until its prerequisite is turned in,
        -- and leaves a quest out while the player is below its required level.
        -- The dungeon guide still lists a quest the player is too low to take.
        -- A later chain quest waits until its previous quests are turned in.
        local inLog = {}
        eachLog(function(questId)
            inLog[questId] = true
        end)
        local ctx = acceptContext(playerLevel, inLog)
        -- Questie can lag a turn-in. A follow-up whose previous quests are
        -- already turned in is added here. Walking the whole catalog made
        -- SpliceDungeonPickups overrun.
        local candidates = JustLevelData.FollowUpQuestIds(onStep)
        if type(candidates) == "table" then
            for i = 1, #candidates do
                local questId = candidates[i]
                if not seen[questId] then
                    local facts = acceptFacts(questId)
                    if not JustLevelFilter.QuestAcceptable(facts, ctx)
                        and JustLevelFilter.QuestListedOnDungeon(facts, ctx) then
                        keep(questId)
                    end
                end
                if type(onStep) == "function" then
                    onStep()
                end
            end
        else
            -- Leave this list uncached so the idle fill can add follow-ups
            -- without waiting for the available-set stamp to change.
            cacheable = false
        end
        -- Questie's available set omits a quest the player is too low to take.
        -- The dungeon catalog already knows which quests belong here.
        local progress = type(JustLevelData.dungeonProgressQuestIds) == "table"
            and JustLevelData.dungeonProgressQuestIds[dungeon.id] or nil
        if type(progress) ~= "table" and JustLevelData.FillDungeonProgressIds then
            progress = JustLevelData.FillDungeonProgressIds(dungeon.id, onStep)
        end
        if type(progress) == "table" then
            for i = 1, #progress do
                local questId = progress[i]
                if not seen[questId] then
                    local facts = acceptFacts(questId)
                    local req = tonumber(facts.requiredLevel) or 0
                    if req > playerLevel and inWindow(questId)
                        and JustLevelFilter.QuestListedOnDungeon(facts, ctx) then
                        keep(questId)
                    end
                end
                if type(onStep) == "function" then
                    onStep()
                end
            end
        end
    else
        local rows = questIndex(onStep)
        if rows then
            for i = 1, #rows do
                local questId = rows[i].id
                if inWindow(questId) then
                    keep(questId)
                end
            end
        end
    end
    -- Named instance drops are offered even when Questie's available set
    -- and the item-start index leave them out.
    if type(dungeon.insideFinds) == "table" then
        for questId in pairs(dungeon.insideFinds) do
            local name = call(dbQuest().name, questId)
            if not seen[questId] and type(name) == "string" and name ~= "" and inWindow(questId) then
                keep(questId)
            end
        end
    end
    ensureItemStarts(onStep)
    if type(itemStartByQuest) == "table" then
        for questId in pairs(itemStartByQuest) do
            if not seen[questId] and inWindow(questId) then
                keep(questId)
            end
        end
    end
    table.sort(ids)
    if cacheable then
        pickupCache[key] = ids
    end
    return ids
end

local function heldForDungeon(questId)
    local grouped = JustLevelGuides.QuestsByDungeon({ questEntry(questId, questZone(questId)) })
    for _, ids in pairs(grouped) do
        if type(ids) == "table" and #ids > 0 then
            return true
        end
    end
    return false
end

-- Open quest-log objectives, or an empty list when every one is finished.
-- Nil when the log cannot answer. Live progress wins over the database.
local function leaderboardOpen(questId, name, level, origin, logIndex, onStep)
    if type(logIndex) ~= "number" or type(GetNumQuestLeaderBoards) ~= "function"
        or type(GetQuestLogLeaderBoard) ~= "function" then
        return nil
    end
    local ok, num = pcall(GetNumQuestLeaderBoards, logIndex)
    if not ok or type(num) ~= "number" or num <= 0 then
        return nil
    end
    local steps = {}
    local logged = {}
    local buckets = bucketsFor(questId)
    local cursors = { itemUsed = {} }
    for i = 1, num do
        local boardOk, text, objType, done = pcall(GetQuestLogLeaderBoard, i, logIndex)
        if not boardOk then
            return nil
        end
        logged[#logged + 1] = {
            text = text,
            type = objType,
            finished = done and true or false,
        }
        local slain = JustLevelFilter.KillTargetName(text)
        local kind = normType(objType)
        local detail = (type(text) == "string" and text ~= "") and text or "Objective"
        local label = JustLevelFilter.ObjectiveLabel(detail)
        local eventLine = kind ~= "monster" and kind ~= "item" and kind ~= "object"
        local creatureLine = kind == "monster" or slain
            or (eventLine and not JustLevelData.NamedItemWaiting(buckets, cursors, label) and JustLevelData.UnusedMonster(buckets, cursors))
        local progressNow = JustLevelFilter.ObjectiveProgress(nil, nil, detail)
        if not done and progressNow and progressNow.cur >= progressNow.max then
            done = true
        end
        if done then
            if kind == "object" then
                take(buckets, cursors, "object")
            elseif creatureLine then
                take(buckets, cursors, "monster")
            elseif kind == "item" or eventLine then
                claimItem(buckets, cursors, label, kind == "item" or JustLevelData.UnusedItem(buckets, cursors))
            end
        else
            local itemId
            if not creatureLine and (kind == "item" or eventLine) then
                local byOrder = kind == "item" or (not JustLevelData.UnusedMonster(buckets, cursors) and JustLevelData.UnusedItem(buckets, cursors))
                itemId = claimItem(buckets, cursors, label, byOrder)
            end
            if kind == "item" or itemId then
                local progress = JustLevelFilter.ObjectiveProgress(nil, nil, detail)
                local count = (progress and progress.max) or 1
                local places, targets = {}, {}
                if itemId then
                    places, targets = itemSource(itemId, onStep, origin)
                end
                local step = newStep(questId, name, level, "item", detail)
                step.targets = targets or {}
                step.progress = progress
                JustLevelData.NoteCollectItem(step, itemId)
                local place, inside = choosePlace(places, origin, onStep)
                applyPlace(step, place, inside)
                keepPlaces(step, places)
                JustLevelData.ApplyVendorBuy(step)
                step.key = questId .. ":item:" .. i
                steps[#steps + 1] = finishStep(step, count)
            elseif kind == "object" then
                local row = take(buckets, cursors, "object")
                local ids = row and row.ids or {}
                local progress = JustLevelFilter.ObjectiveProgress(nil, nil, detail)
                local count = (progress and progress.max) or 1
                local places = objectPlaces(ids, onStep, origin)
                local step = newStep(questId, name, level, "object", detail)
                step.targets = JustLevelData.ObjectTargets(ids)
                step.progress = progress
                local place, inside = choosePlace(places, origin, onStep)
                applyPlace(step, place, inside)
                keepPlaces(step, places)
                step.key = questId .. ":object:" .. i
                steps[#steps + 1] = finishStep(step, count)
            else
                local stepKind = creatureLine and "kill" or "explore"
                local step = newStep(questId, name, level, stepKind, detail)
                if creatureLine then
                    local ids = {}
                    if JustLevelData.UnusedMonster(buckets, cursors) then
                        local row = take(buckets, cursors, "monster")
                        ids = row and row.ids or {}
                    end
                    local who = slain or label
                    if #ids == 0 and who then
                        ids = npcIdsByName(who)
                    end
                    local places = npcPlaces(ids, onStep)
                    local place, inside = choosePlace(places, origin, onStep)
                    applyPlace(step, place, inside)
                    keepPlaces(step, places)
                    step.targets = (#ids > 0) and targetsFrom(ids) or (who and { { name = who } } or {})
                end
                step.key = questId .. ":" .. stepKind .. ":" .. i
                steps[#steps + 1] = finishStep(step, 1)
            end
        end
    end
    prependRequiredSources(steps, questId, name, level, origin, onStep, logged)
    if #steps == 1 then
        steps[1].key = questId .. ":" .. steps[1].kind
    elseif #steps > 1 then
        for i = 1, #steps do
            steps[i].key = questId .. ":" .. steps[i].kind .. ":" .. i
        end
    end
    local lines = JustLevelFilter.FormatObjectiveLines(logged)
    if lines and #lines >= 2 then
        for i = 1, #steps do
            steps[i].questObjectives = lines
        end
    end
    JustLevelData.FilterCollectSteps(steps)
    return steps
end

-- Questie can file a dungeon drop at {-1,-1}. That is not a place, so an
-- item-start quest has no giver pin. The known walk is the dungeon entrance.
-- Nil when an NPC or object gives the quest, or when no dungeon owns it.
function JustLevelData.ItemStartEntrance(questId, origin)
    questId = tonumber(questId)
    if not questId or questId <= 0 or not JustLevelGuides or not JustLevelGuides.DungeonsForQuest then
        return nil
    end
    local quest = dbQuest()
    if not quest then
        return nil
    end
    local givers = call(quest.startedBy, questId)
    if #idsOf(givers, 1) > 0 or #idsOf(givers, 2) > 0 then
        return nil
    end
    local startsFromItem = #idsOf(givers, 3) > 0
    if not startsFromItem then
        local indexed = itemStartByQuest and itemStartByQuest[questId]
        startsFromItem = type(indexed) == "table" and #indexed > 0
    end
    if not startsFromItem then
        local source = call(quest.sourceItemId, questId)
        local item = dbItem()
        startsFromItem = type(source) == "number" and source > 0
            and item and call(item.startQuest, source) == questId
    end
    if not startsFromItem then
        return nil
    end
    local zone = call(quest.zoneOrSort, questId)
    local owners = JustLevelGuides.DungeonsForQuest(questId, zone, parentZone(zone))
    local dungeon
    for i = 1, #(owners or {}) do
        local found = JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(owners[i])
        if found and found.entrances and found.entrances[1] then
            dungeon = found
            break
        end
    end
    if not dungeon then
        return nil
    end
    origin = origin or playerOrigin()
    local door = JustLevelGuides.ClosestEntrance(dungeon, origin or {}, function(from, to)
        return yardsApart(from, to)
    end)
    if not door or type(door.map) ~= "number" or door.map <= 0
        or type(door.x) ~= "number" or type(door.y) ~= "number" then
        return nil
    end
    return { map = door.map, x = door.x, y = door.y, title = dungeon.name }
end

-- One table, not six locals. This file is at Lua 5.1's limit of 200.
JustLevelData.dungeonGuide = {}

-- The delivery that follows a dungeon quest, when this guide lists one.
function JustLevelData.dungeonGuide.followup(dungeon, questId)
    local rows = dungeon and dungeon.followups
    return type(rows) == "table" and rows[questId] or nil
end

function JustLevelData.dungeonGuide.followupFits(row)
    if not row or not row.faction then
        return true
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    return not faction or faction == row.faction
end

-- The turn-in this guide names for a follow-up delivery.
function JustLevelData.dungeonGuide.followupTurnin(row, name, level)
    local who = row.where or npcName(row.npcId)
    local step = newStep(row.quest, name, level, "turnin", "Turn in to " .. who)
    step.targets = { { npcId = row.npcId, name = who } }
    local place = { map = row.map, x = row.x, y = row.y, npcId = row.npcId }
    applyPlace(step, place, false)
    keepPlaces(step, { place })
    return finishStep(step, 1)
end

-- An item looted inside the instance starts this quest. The step waits
-- after the entrance, and the door is its walkable pin.
function JustLevelData.dungeonGuide.insideFind(dungeon, row, name, level, origin)
    local who = row.where or npcName(row.npcId)
    local detail = "Loot " .. (row.itemName or "the quest item")
    if who then
        detail = detail .. " from " .. who .. " inside " .. dungeon.name
    end
    local step = newStep(row.quest, name, level, "pickup", detail)
    local door = JustLevelGuides.ClosestEntrance(dungeon, origin or {}, yardsApart)
    if door then
        step.map = door.map
        step.x = door.x
        step.y = door.y
    end
    step.targets = { { npcId = row.npcId, name = who } }
    step.insideDungeon = true
    step.dungeonPickup = true
    step.key = row.quest .. ":dungeon"
    return finishStep(step, 1)
end

-- Pickups this guide adds: quests found for the instance, then the chain
-- steps finished outside it.
-- `onStep` yields through discoverPickups (keep → addNpc) and while
-- fleshing each pickup so a guide switch inside an instance stays in budget.
function JustLevelData.dungeonGuide.pickups(dungeon, settings, origin, playerLevel, onStep)
    local inLog = {}
    eachLog(function(questId)
        inLog[questId] = true
    end)
    local held = heldStarters(onStep)
    local picks = {}
    local picked = {}
    local function addPick(questId)
        if type(onStep) == "function" then
            onStep()
        end
        if type(questId) ~= "number" or picked[questId] or inLog[questId] or isCompleted(questId) then
            return
        end
        local follow = JustLevelData.dungeonGuide.followup(dungeon, questId)
        if follow then
            if not JustLevelData.dungeonGuide.followupFits(follow) then
                return
            end
            -- The follow-up stays off until the dungeon quest that leads here
            -- is turned in. Accepting that quest is not enough.
            local after = follow.after
            if after and not isCompleted(after) then
                return
            end
        end
        local step = JustLevelData.dungeonGuide.pickupStep(dungeon, settings, origin, playerLevel, questId, held[questId], onStep)
        if not step then
            return
        end
        picked[questId] = true
        picks[#picks + 1] = step
    end
    local set = questieAvailable()
    local ctx = acceptContext(playerLevel, inLog)
    -- Questie's available list often leaves out a quest you start from an item.
    -- The id list is cached. Acceptance is checked again because the log changes.
    local discovered = discoverPickups(dungeon, settings, playerLevel, set, onStep)
    for i = 1, #discovered do
        local questId = discovered[i]
        if JustLevelFilter.QuestListedOnDungeon(acceptFacts(questId), ctx)
            and (not JustLevelGuides.QuestFitsClass or JustLevelGuides.QuestFitsClass(questId)) then
            addPick(questId)
        end
    end
    -- Chain steps finished in the world belong to this guide even when their
    -- zone is not the instance. A quest the database does not know stays out.
    -- Lead-in quests can sit below the instance band: Badlands Reagent Run is
    -- level 39, and Uldaman opens at 41. Once that quest leaves the level
    -- window, the dungeon band would drop it and the later reagent run would
    -- stay locked. Keep the chain while the quest is not above this dungeon's
    -- band, including when the player is still below the required level.
    local preludes = dungeon.outsideQuests or {}
    for i = 1, #preludes do
        local questId = preludes[i]
        if JustLevelData.dungeonGuide.preludeOk(dungeon, settings, playerLevel, questId)
            and not inLog[questId] and not isCompleted(questId)
            and JustLevelFilter.QuestListedOnDungeon(acceptFacts(questId), ctx)
            and (not JustLevelGuides.QuestFitsClass or JustLevelGuides.QuestFitsClass(questId)) then
            addPick(questId)
        end
    end
    return picks, picked, discovered, preludes
end

function JustLevelData.dungeonGuide.preludeOk(dungeon, settings, playerLevel, questId)
    local name = call(dbQuest().name, questId)
    local preludeLevel = questLevelOf(questId)
    local preludeOk = passesLevel(questId, preludeLevel, playerLevel, settings, true, dungeon)
    if JustLevelData.dungeonGuide.followup(dungeon, questId) then
        -- A follow-up can sit above the instance band. The dungeon guide
        -- still lists it when the player is below the required level.
        preludeOk = true
    elseif not preludeOk then
        local req = call(dbQuest().requiredLevel, questId) or 0
        local cap = call(dbQuest().requiredMaxLevel, questId) or 0
        local bandMax = tonumber(dungeon.maxLevel) or 60
        if preludeLevel <= 0 then
            preludeLevel = tonumber(req) or 0
        end
        preludeOk = not (type(cap) == "number" and cap > 0 and playerLevel > cap)
            and preludeLevel > 0 and preludeLevel <= bandMax
    end
    return type(name) == "string" and name ~= "" and not JustLevelFilter.IsClothDonation(name)
        and preludeOk and true or false
end

-- The pickup card for one dungeon quest, whether or not it is offered now.
function JustLevelData.dungeonGuide.pickupStep(dungeon, settings, origin, playerLevel, questId, item, onStep)
    local follow = JustLevelData.dungeonGuide.followup(dungeon, questId)
    local name = questName(questId)
    if questAvoided(settings, questId, name) then
        return
    end
    local level = questLevelOf(questId)
    local prelude = dungeon.outside and dungeon.outside[questId]
    local find = type(dungeon.insideFinds) == "table" and dungeon.insideFinds[questId] or nil
    if find and not JustLevelData.dungeonGuide.followupFits(find) then
        return
    end
    local step
    if item then
        step = useStarterStep(questId, name, level, item, true)
        if prelude then
            step.beforeDungeon = true
        end
    elseif find then
        step = JustLevelData.dungeonGuide.insideFind(dungeon, find, name, level, origin)
    elseif prelude then
        -- Finished in the world. Never send the player inside to start it.
        step = outsideDropStep(questId, name, level, origin, dungeon, onStep)
        if not (step and step.map) then
            step = giverStep(questId, name, level, "pickup", origin, onStep)
            if step and step.insideDungeon then
                step = nil
            end
        end
        if not (step and step.map) then
            -- Tunk drops Krol'dok Moulding inside, and Questie has no pin.
            -- Walk to the entrance instead of listing a card with nowhere to go.
            local door = JustLevelData.ItemStartEntrance(questId, origin)
            if door then
                step = newStep(questId, name, level, "pickup", "Pick up " .. (name or "the quest"))
                step.map = door.map
                step.x = door.x
                step.y = door.y
            else
                step = newStep(questId, name, level, "pickup", "Pick up " .. (name or "the quest"))
            end
            step.dungeonPickup = true
            step.key = questId .. ":dungeon"
        else
            step.dungeonPickup = true
            step.key = questId .. ":dungeon"
        end
        step.insideDungeon = false
        step.beforeDungeon = true
        if follow then
            step.beforeDungeon = nil
            step.afterDungeon = true
            if follow.after and not isCompleted(follow.after) then
                step.afterRun = true
            end
        end
    else
        step = dropStep(questId, name, level, origin, dungeon, onStep)
        if not (step and step.map) then
            step = outsideDropStep(questId, name, level, origin, dungeon, onStep)
        end
        if not (step and step.map) then
            step = giverStep(questId, name, level, "pickup", origin, onStep)
            if not (step and step.map and not step.insideDungeon) then
                -- Tunk drops Krol'dok Moulding inside, and Questie has no pin.
                -- List that pickup at the door, after the outdoor steps.
                local door = JustLevelData.ItemStartEntrance(questId, origin)
                if not door then
                    return
                end
                step = newStep(questId, name, level, "pickup", "Pick up " .. (name or "the quest"))
                step.map = door.map
                step.x = door.x
                step.y = door.y
                step.insideDungeon = true
            end
        end
        step.dungeonPickup = true
        step.key = questId .. ":dungeon"
    end
    step.xp = questXp(questId, level, playerLevel)
    return step
end

-- Dungeon guides prune a turn-in immediately, then wait out the hub pause
-- before the next score. The follow-up pickup is already offered in that
-- gossip. Add those pickups now so auto-grab and the pane see them.
function JustLevelData.SpliceDungeonPickups(steps, settings)
    if type(steps) ~= "table" then
        return nil, false
    end
    settings = settings or {}
    local guide = settings.guide
    if type(guide) ~= "string" or guide == "" or guide == (JustLevelGuides and JustLevelGuides.DYNAMIC) then
        return nil, false
    end
    local dungeon = JustLevelGuides and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guide)
    if not dungeon then
        return nil, false
    end
    local playerLevel = tonumber(settings.playerLevel)
    if not playerLevel or playerLevel <= 0 then
        playerLevel = 1
        if UnitLevel then
            local ok, level = pcall(UnitLevel, "player")
            if ok and type(level) == "number" and level > 0 then
                playerLevel = level
            end
        end
    end
    local origin = playerOrigin()
    -- No yield on the quest-log splice. Follow-up candidates are filled on
    -- the budgeted build or an idle slice, not by scanning the catalog here.
    local picks = JustLevelData.dungeonGuide.pickups(dungeon, settings, origin, playerLevel)
    if type(picks) ~= "table" then
        return nil, false
    end
    local have = {}
    for i = 1, #steps do
        local id = type(steps[i]) == "table" and steps[i].questId or nil
        if type(id) == "number" then
            have[id] = true
        end
    end
    local added, later = {}, {}
    for i = 1, #picks do
        local step = picks[i]
        local id = type(step) == "table" and step.questId or nil
        if type(id) == "number" and step.kind == "pickup" and not have[id] then
            local list = step.afterRun and later or added
            list[#list + 1] = step
            have[id] = true
        end
    end
    if #added == 0 and #later == 0 then
        return nil, false
    end
    local nextSteps = {}
    local inserted = false
    for i = 1, #steps do
        local step = steps[i]
        if not inserted and type(step) == "table" and (step.kind == "enter" or step.insideDungeon) then
            for a = 1, #added do
                nextSteps[#nextSteps + 1] = added[a]
            end
            inserted = true
        end
        nextSteps[#nextSteps + 1] = step
    end
    if not inserted then
        for a = 1, #added do
            nextSteps[#nextSteps + 1] = added[a]
        end
    end
    for a = 1, #later do
        nextSteps[#nextSteps + 1] = later[a]
    end
    return nextSteps, true
end

function JustLevelData.dungeonGuide.logSteps(dungeon, settings, origin, playerLevel, picks, picked, onStep)
    -- A quest in the log is not turned in yet. Outside work is finished before
    -- the door. A finished quest is handed to its NPC instead of walked back inside.
    -- Work that happens in the instance is listed after the entrance. Its pins
    -- stay on the card so crossing the portal can reuse it.
    local pendingInside = false
    local alreadyInside = playerInsideDungeon(dungeon)
    local function asInstance(step, questId)
        if step.kind == "turnin" or step.beforeDungeon or step.activateItem then
            return false
        end
        if dungeon.outside and dungeon.outside[questId] then
            return false
        end
        if step.map and not step.insideDungeon then
            return false
        end
        return true
    end
    local function groupAsInstance(step, questId)
        if not asInstance(step, questId) then
            return false
        end
        step.insideDungeon = true
        return true
    end
    local function ownsQuest(questId)
        if dungeon.outside and dungeon.outside[questId] then
            return true
        end
        return dungeonClaims(questId, dungeon, onStep)
    end
    local function rememberStep(step, questId)
        if dungeon.outside and dungeon.outside[questId] then
            step.insideDungeon = false
            step.beforeDungeon = true
        end
        step.inLog = true
        step.xp = questXp(questId, step.questLevel, playerLevel)
        picked[questId] = true
        picks[#picks + 1] = step
    end
    eachLog(function(questId, info, index)
        if type(onStep) == "function" then
            onStep()
        end
        if type(questId) ~= "number" or picked[questId] or isFailed(info) then
            return
        end
        local logIndex = (info and info.questLogIndex) or index
        if titleState(questId, logIndex) == -1 then
            return
        end
        if not ownsQuest(questId) then
            return
        end
        local name = questName(questId, info and info.title)
        if questAvoided(settings, questId, name) then
            return
        end
        local level = questLevelOf(questId, info and info.level)
        local follow = JustLevelData.dungeonGuide.followup(dungeon, questId)
        if follow then
            -- A delivery has nothing to do but the turn-in.
            local step = JustLevelData.dungeonGuide.followupTurnin(follow, name, level)
            rememberStep(step, questId)
            step.beforeDungeon = nil
            step.afterDungeon = true
            return
        end
        local boards = leaderboardOpen(questId, name, level, origin, logIndex)
        local ready = isReady(info, questId, logIndex) or objectivesDone(questId)
            or (boards and #boards == 0)
        if ready then
            local step = giverStep(questId, name, level, "turnin", origin, onStep)
            if step then
                rememberStep(step, questId)
            end
            return
        end
        local steps = (boards and #boards > 0) and boards
            or objectiveSteps(questId, name, level, origin, logIndex, onStep)
        -- A Moon-Kissed Blade spans several places. This instance lists only
        -- the material gathered here, not the rest of the quest log.
        local gatherLabel = JustLevelGuides.DungeonGatherLabel
            and JustLevelGuides.DungeonGatherLabel(questId, dungeon.id)
        if gatherLabel ~= nil and JustLevelGuides.ScopeDungeonGather then
            steps = JustLevelGuides.ScopeDungeonGather(dungeon.id, questId, steps)
        end
        if gatherLabel ~= nil and (not steps or #steps == 0) then
            return
        end
        if not steps or #steps == 0 then
            local step = newStep(questId, name, level, "explore", "Finish " .. (name or "the quest"))
            if groupAsInstance(step, questId) then
                pendingInside = true
            end
            rememberStep(step, questId)
            return
        end
        for i = 1, #steps do
            local step = steps[i]
            local insideWork = step.insideDungeon or groupAsInstance(step, questId)
            rememberStep(step, questId)
            if insideWork and not (dungeon.outside and dungeon.outside[questId]) then
                pendingInside = true
            end
        end
    end)
    return pendingInside, alreadyInside
end

-- Bag counts for a prep notice. Inventory only: the bank does not fill a
-- quest turn-in. Each row is { id, need, name }.
function JustLevelData.dungeonGuide.prepHave(row)
    local items = row and row.items
    local have = {}
    local ready = true
    if type(items) ~= "table" then
        return have, false
    end
    for i = 1, #items do
        local item = items[i]
        local need = tonumber(item and item.need) or 1
        local count = 0
        if item and item.id and JustLevelFilter.ItemCount then
            count = JustLevelFilter.ItemCount(item.id, false) or 0
        end
        if count > need then
            count = need
        end
        have[i] = count
        if count < need then
            ready = false
        end
    end
    return have, ready
end

function JustLevelData.dungeonGuide.prepLines(row, have)
    local objectives = {}
    local items = row and row.items or {}
    for i = 1, #items do
        local item = items[i]
        local need = tonumber(item.need) or 1
        local count = have and have[i] or 0
        objectives[i] = {
            text = item.name,
            numFulfilled = count,
            numRequired = need,
            finished = count >= need,
            itemId = item.id,
        }
    end
    return JustLevelFilter.FormatObjectiveLines(objectives)
end

-- Refresh a prep notice from the bags. True when a count or the finished
-- flag changed.
function JustLevelData.dungeonGuide.syncPrep(step)
    local track = step and step.bagTrack
    if type(track) ~= "table" or type(track.items) ~= "table" then
        return false
    end
    local have, ready = JustLevelData.dungeonGuide.prepHave(track)
    local lines = JustLevelData.dungeonGuide.prepLines(track, have)
    local changed = false
    local before = step.questObjectives
    if JustLevelFilter.ObjectiveLinesStamp and lines then
        if not before or JustLevelFilter.ObjectiveLinesStamp(before) ~= JustLevelFilter.ObjectiveLinesStamp(lines) then
            changed = true
        end
    elseif lines ~= before then
        changed = true
    end
    step.questObjectives = lines
    local first = track.items[1]
    if first then
        local need = tonumber(first.need) or 1
        local count = have[1] or 0
        local progress = { cur = count, max = need }
        if not step.progress or step.progress.cur ~= progress.cur or step.progress.max ~= progress.max then
            changed = true
        end
        step.progress = progress
    end
    if ready and not step.objectiveDone then
        step.objectiveDone = true
        changed = true
    elseif not ready and step.objectiveDone then
        step.objectiveDone = nil
        changed = true
    end
    return changed
end

-- Key Ingredients materials are gathered outside, before the next trip in.
-- The notice stays until the bags hold every listed item.
function JustLevelData.dungeonGuide.prepNotice(dungeon, picks, picked, origin, playerLevel)
    local prep = dungeon and dungeon.prep
    if type(prep) ~= "table" or type(picks) ~= "table" then
        return
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    local inLog = {}
    eachLog(function(questId)
        inLog[questId] = true
    end)
    for i = 1, #prep do
        local row = prep[i]
        local questId = row and row.quest
        if type(questId) == "number" and not isCompleted(questId)
            and (not row.faction or not faction or row.faction == faction) then
            local afterDone = not row.after or isCompleted(row.after)
            local offered = picked and picked[questId]
            if afterDone or inLog[questId] or offered then
                local have, ready = JustLevelData.dungeonGuide.prepHave(row)
                -- Drop collect pins from Thick Leather and Iron Bar sources.
                -- Those items are bag counts, not a camp inside the instance.
                local kept = {}
                local hasTurnin = false
                for p = 1, #picks do
                    local step = picks[p]
                    local drop = step and step.questId == questId and step.kind ~= "pickup" and step.kind ~= "turnin"
                    -- Inventory wins over a stale ready flag. Bags short of the
                    -- recipe keep the turn-in off until the notice is done.
                    if step and step.questId == questId and step.kind == "turnin" and not ready then
                        drop = true
                    end
                    if not drop then
                        kept[#kept + 1] = step
                        if step and step.questId == questId and step.kind == "turnin" then
                            hasTurnin = true
                        end
                    end
                end
                for p = 1, #picks do
                    picks[p] = kept[p]
                end
                for p = #picks, #kept + 1, -1 do
                    picks[p] = nil
                end
                if ready then
                    if inLog[questId] and not hasTurnin then
                        local name = questName(questId)
                        local level = questLevelOf(questId)
                        local step = giverStep(questId, name, level, "turnin", origin)
                        if step then
                            step.insideDungeon = false
                            step.beforeDungeon = true
                            step.inLog = true
                            step.xp = questXp(questId, level, playerLevel)
                            picks[#picks + 1] = step
                        end
                    end
                else
                    local name = questName(questId) or "Key Ingredients"
                    local level = questLevelOf(questId)
                    local bits = {}
                    for n = 1, #(row.items or {}) do
                        local item = row.items[n]
                        bits[#bits + 1] = tostring(item.need) .. " " .. item.name
                    end
                    local step = newStep(questId, name, level, "item",
                        "Gather " .. table.concat(bits, " and ") .. " before entering.")
                    step.key = questId .. ":prep"
                    step.bagTrack = row
                    step.notice = true
                    step.beforeDungeon = true
                    step.insideDungeon = false
                    step.map = row.map
                    step.x = row.x
                    step.y = row.y
                    if row.npcId then
                        step.targets = { { npcId = row.npcId, name = row.where or name } }
                    end
                    step.questObjectives = JustLevelData.dungeonGuide.prepLines(row, have)
                    local first = row.items and row.items[1]
                    if first then
                        step.item = { id = first.id, name = first.name }
                        step.progress = { cur = have[1] or 0, max = tonumber(first.need) or 1 }
                    end
                    step.xp = questXp(questId, level, playerLevel)
                    if inLog[questId] then
                        step.inLog = true
                    end
                    picks[#picks + 1] = step
                    picked[questId] = true
                end
            end
        end
    end
end

-- Stamp of prep bag counts so a loot tick can refresh the notice.
function JustLevelData.PrepStamp()
    local parts = {}
    local list = JustLevelGuides.DUNGEON_LIST or {}
    for i = 1, #list do
        local prep = list[i].prep
        if type(prep) == "table" then
            for p = 1, #prep do
                local items = prep[p] and prep[p].items
                if type(items) == "table" then
                    for n = 1, #items do
                        local id = items[n] and items[n].id
                        local count = id and JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(id, false) or 0
                        parts[#parts + 1] = tostring(id) .. ":" .. tostring(count or 0)
                    end
                end
            end
        end
    end
    return table.concat(parts, ",")
end

-- Prerequisite waits for a quest already on the route. Authored dungeon.after
-- stays, and Questie prequests fill any quest that list does not name.
function JustLevelData.dungeonGuide.chainAfter(dungeon, steps)
    local after = {}
    local authored = type(dungeon) == "table" and dungeon.after
    if type(authored) == "table" then
        for questId, waits in pairs(authored) do
            after[questId] = waits
        end
    end
    if type(steps) ~= "table" or not JustLevelData.Ready() then
        return { after = after }
    end
    for i = 1, #steps do
        local questId = type(steps[i]) == "table" and tonumber(steps[i].questId) or nil
        if questId and questId > 0 and type(after[questId]) ~= "table"
            and not JustLevelData.ChainPrerequisitesMet(questId) then
            local facts = acceptFacts(questId)
            local waits = {}
            local group = facts.preGroup or {}
            for g = 1, #group do
                if not isCompleted(group[g]) then
                    waits[#waits + 1] = group[g]
                end
            end
            local single = facts.preSingle or {}
            local any = false
            for s = 1, #single do
                if isCompleted(single[s]) then
                    any = true
                    break
                end
            end
            if not any then
                for s = 1, #single do
                    waits[#waits + 1] = single[s]
                end
            end
            if #waits > 0 then
                after[questId] = waits
            end
        end
    end
    return { after = after }
end

-- The route to the door, plus the steps you skipped.
function JustLevelData.dungeonGuide.routeSteps(dungeon, picks, origin, travel, settings, inside)
    picks = JustLevelFilter.MergeNearbyKills(picks, settings and settings.skip)
    local steps = JustLevelGuides.DungeonRoute(dungeon, picks, origin, travel, settings.skip, inside)
    if JustLevelGuides.HoldAfterPrerequisites then
        steps = JustLevelGuides.HoldAfterPrerequisites(JustLevelData.dungeonGuide.chainAfter(dungeon, steps), steps)
    end
    if settings.skip then
        for i = 1, #picks do
            if JustLevelFilter.IsSkipped(picks[i], settings.skip) then
                steps[#steps + 1] = picks[i]
            end
        end
        if not inside then
            local entrance = JustLevelGuides.ClosestEntrance(dungeon, origin, travel)
            if entrance then
                local step = JustLevelGuides.EntranceStep(dungeon, entrance)
                if JustLevelFilter.IsSkipped(step, settings.skip) then
                    steps[#steps + 1] = step
                end
            end
        end
        steps = JustLevelFilter.WithSkipped(steps, settings.skip)
    end
    return steps
end

-- Whether work waits inside, and whether a turn-in is ready out here.
function JustLevelData.dungeonGuide.workLeft(picks, settings, pendingInside)
    local hasInsideWork = pendingInside
    local readyTurnin = false
    if not hasInsideWork then
        for i = 1, #picks do
            local step = picks[i]
            if not JustLevelFilter.IsSkipped(step, settings.skip) then
                if step.afterDungeon then
                    -- A follow-up delivery happens after the run.
                    readyTurnin = true
                else
                    if step.kind == "turnin" and not step.insideDungeon then
                        readyTurnin = true
                    end
                    if step.insideDungeon or step.kind ~= "turnin" then
                        hasInsideWork = true
                    end
                end
            end
        end
    end
    return hasInsideWork, readyTurnin
end

function JustLevelData.dungeonGuide.cleared(dungeon, discovered, preludes)
    -- Quests this dungeon already handed in. Empty data is not finished; that still
    -- points at the door. Once something from here is done and nothing remains, stop.
    local function questDoneHere(questId)
        return type(questId) == "number" and isCompleted(questId)
    end
    local cleared = false
    for i = 1, #discovered do
        if questDoneHere(discovered[i]) then
            cleared = true
            break
        end
    end
    if not cleared then
        for i = 1, #preludes do
            if questDoneHere(preludes[i]) then
                cleared = true
                break
            end
        end
    end
    if not cleared then
        local memo = claimMemo[dungeon.id]
        if type(memo) == "table" then
            for questId, owns in pairs(memo) do
                if owns and questDoneHere(questId) then
                    cleared = true
                    break
                end
            end
        end
    end
    return cleared
end

-- Listed pickups the player is still too low to accept.
function JustLevelData.dungeonGuide.levelWarning(steps, playerLevel)
    playerLevel = tonumber(playerLevel) or 1
    local quests, seen = {}, {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        local questId = type(step) == "table" and step.questId or nil
        if type(step) == "table" and step.kind == "pickup" and not step.skipped
            and type(questId) == "number" and not seen[questId] then
            local req = call(dbQuest().requiredLevel, questId) or 0
            if type(req) == "number" and req > playerLevel then
                seen[questId] = true
                local name = questName(questId, step.title)
                if type(name) == "string" and name ~= "" then
                    quests[#quests + 1] = { name = name, level = req }
                end
            end
        end
    end
    return JustLevelFilter.DungeonLevelWarning(quests)
end

-- The note under the guide once nothing is left to list.
function JustLevelData.dungeonGuide.note(dungeon, steps, cleared, inside)
    local note
    local finished = false
    local listed = 0
    for i = 1, #steps do
        local step = steps[i]
        if step.kind ~= "enter" and not step.skipped then
            listed = listed + 1
        end
    end
    if listed == 0 then
        if cleared then
            local held = {}
            for i = 1, #steps do
                if type(steps[i]) == "table" and steps[i].skipped then
                    held[#held + 1] = steps[i]
                end
            end
            if #held > 0 then
                -- Skipped quests stay so the bottom Unskip list can restore them.
                steps = held
                finishedDungeons[dungeon.id] = nil
                note = dungeon.name .. " is finished."
            else
                note = dungeon.name .. " is finished."
                finished = true
                finishedDungeons[dungeon.id] = true
                steps = {}
            end
        elseif inside then
            finishedDungeons[dungeon.id] = nil
            note = "You are inside."
        else
            finishedDungeons[dungeon.id] = nil
            note = "No quests to pick up. Go to the entrance."
        end
    else
        finishedDungeons[dungeon.id] = nil
    end
    return steps, note, finished
end

-- A quest item you already hold is used first, so the quest is accepted
-- before you go in. Outdoor steps you can do now, including the chain that
-- leads in and this dungeon's own quests, follow nearest first. Then the
-- closest entrance. A quest item that only drops inside is listed after the
-- door. A quest from this dungeon that is already complete is a turn-in.
-- Once every quest is turned in, the guide is finished and the door stays off.
local metaFor
local function buildDungeonGuide(dungeon, settings, origin, travel, playerLevel, onStep)
    local picks, picked, discovered, preludes = JustLevelData.dungeonGuide.pickups(
        dungeon, settings, origin, playerLevel, onStep)
    local pendingInside, alreadyInside = JustLevelData.dungeonGuide.logSteps(
        dungeon, settings, origin, playerLevel, picks, picked, onStep)
    JustLevelData.dungeonGuide.prepNotice(dungeon, picks, picked, origin, playerLevel)
    local inside = alreadyInside
    local steps = JustLevelData.dungeonGuide.routeSteps(dungeon, picks, origin, travel, settings, inside)
    local hasInsideWork, readyTurnin = JustLevelData.dungeonGuide.workLeft(picks, settings, pendingInside)
    local cleared = JustLevelData.dungeonGuide.cleared(dungeon, discovered, preludes)
    -- Turn-ins leave the door off. A cleared dungeon does too: the guide is done.
    if not inside and not hasInsideWork and (readyTurnin or cleared) then
        local kept = {}
        for i = 1, #steps do
            if steps[i].kind ~= "enter" then
                kept[#kept + 1] = steps[i]
            end
        end
        steps = kept
    end
    local note, finished
    steps, note, finished = JustLevelData.dungeonGuide.note(dungeon, steps, cleared, inside)
    local meta = metaFor(dungeon.id, nil, note, playerLevel, finished)
    meta.levelWarning = JustLevelData.dungeonGuide.levelWarning(steps, playerLevel)
    -- Fill membership on this budgeted build. A later quest-log refresh
    -- only reads the cached ids.
    if JustLevelData.FillDungeonProgressIds then
        JustLevelData.FillDungeonProgressIds(dungeon.id, onStep)
    end
    JustLevelData.StampGuideProgress(steps, meta)
    JustLevelData.dungeonGuide.planStages(dungeon, settings, origin, travel, playerLevel, picks, discovered, inside)
    return steps, meta
end

-- Dungeon stages. After a dungeon guide is built, every quest on it gets its
-- pickup, objectives, turn-in, and follow-ups prepared ahead of time. A quest
-- event then swaps in the prepared stage and reorders the cards.
JustLevelData.dungeonGuide.stages = { plans = {} }

function JustLevelData.dungeonGuide.stages.copy(step)
    local out = {}
    for key, value in pairs(step) do
        out[key] = value
    end
    if type(step.targets) == "table" then
        local targets = {}
        for i = 1, #step.targets do
            targets[i] = step.targets[i]
        end
        out.targets = targets
    end
    out.objectiveDone = nil
    out.readySequence = nil
    out.skipped = nil
    out.clusterNames = nil
    out.sharedMobQuests = nil
    return out
end

function JustLevelData.dungeonGuide.stages.settingsKey(settings, guide)
    settings = settings or {}
    local skipped = {}
    if type(settings.skip) == "table" then
        for key, on in pairs(settings.skip) do
            if on then
                skipped[#skipped + 1] = tostring(key)
            end
        end
        table.sort(skipped)
    end
    return table.concat({
        tostring(guide),
        tostring(settings.levelsBelow),
        tostring(settings.levelsAbove),
        settings.hideEscorts and "1" or "0",
        settings.hideRepeatable and "1" or "0",
        settings.hidePvp and "1" or "0",
        settings.hideElite and "1" or "0",
        tostring(JustLevelFilter.InstancePickupStamp(settings.instancePickups, settings.attunePickups)),
        table.concat(skipped, ","),
    }, "|")
end

function JustLevelData.dungeonGuide.stages.remember(plan, questId, step)
    local dungeon = plan.dungeon
    if dungeon.outside and dungeon.outside[questId] then
        step.insideDungeon = false
        step.beforeDungeon = true
    end
    step.inLog = true
    step.xp = questXp(questId, step.questLevel, plan.level)
    return step
end

function JustLevelData.dungeonGuide.stages.objectives(plan, questId, logIndex, tick)
    local stages = JustLevelData.dungeonGuide.stages
    local dungeon, origin = plan.dungeon, plan.origin
    local name, level = questName(questId), questLevelOf(questId)
    local boards = logIndex and leaderboardOpen(questId, name, level, origin, logIndex, tick) or nil
    local steps = (boards and #boards > 0) and boards
        or objectiveSteps(questId, name, level, origin, logIndex, tick)
    steps = steps or {}
    if #steps == 0 then
        steps[1] = newStep(questId, name, level, "explore", "Finish " .. (name or "the quest"))
    end
    local outside = dungeon.outside and dungeon.outside[questId]
    for i = 1, #steps do
        local step = steps[i]
        if not outside and not step.beforeDungeon and not step.activateItem
            and not (step.map and not step.insideDungeon) then
            step.insideDungeon = true
        end
        stages.remember(plan, questId, step)
    end
    return steps
end

function JustLevelData.dungeonGuide.stages.turnin(plan, questId, tick)
    local guide = JustLevelData.dungeonGuide
    local name, level = questName(questId), questLevelOf(questId)
    local follow = guide.followup(plan.dungeon, questId)
    local step
    if follow then
        step = guide.stages.remember(plan, questId, guide.followupTurnin(follow, name, level))
        step.beforeDungeon = nil
        step.afterDungeon = true
        return step
    end
    step = giverStep(questId, name, level, "turnin", plan.origin, tick)
    return step and guide.stages.remember(plan, questId, step) or nil
end

function JustLevelData.dungeonGuide.stages.queue(plan, questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 or plan.records[questId] or plan.special[questId] then
        return
    end
    plan.records[questId] = { id = questId }
    plan.order[#plan.order + 1] = questId
end

function JustLevelData.dungeonGuide.stages.owns(plan, questId, tick)
    local dungeon = plan.dungeon
    if dungeon.outside and dungeon.outside[questId] then
        return true
    end
    return claimsDungeon(questId, dungeon, tick) and true or false
end

-- Whether this character could ever be offered the quest on this guide.
function JustLevelData.dungeonGuide.stages.fits(plan, questId, level)
    local guide = JustLevelData.dungeonGuide
    local dungeon = plan.dungeon
    local name = call(dbQuest().name, questId)
    if type(name) ~= "string" or name == "" then
        return false
    end
    if JustLevelGuides.QuestFitsClass and not JustLevelGuides.QuestFitsClass(questId) then
        return false
    end
    local follow = guide.followup(dungeon, questId)
    if follow and not guide.followupFits(follow) then
        return false
    end
    if questAvoided(plan.settings, questId, name) then
        return false
    end
    local facts = acceptFacts(questId)
    local open = {}
    for key, value in pairs(facts) do
        open[key] = value
    end
    open.preGroup, open.preSingle, open.exclusive = nil, nil, nil
    open.parent, open.startingWith, open.nextChain, open.breadcrumb = nil, nil, nil, nil
    open.untilDone, open.disabledBy = nil, nil
    -- Required level does not keep the quest off the prepared stages.
    open.requiredLevel = 0
    return JustLevelFilter.QuestAcceptable(open, acceptContext(level or plan.level, {})) and true or false
end

-- Whether the quest's level lets this guide offer it at `level`.
function JustLevelData.dungeonGuide.stages.inLevel(plan, questId, level)
    local dungeon = plan.dungeon
    level = level or plan.level
    if dungeon.outside and dungeon.outside[questId] then
        return JustLevelData.dungeonGuide.preludeOk(dungeon, plan.settings, level, questId) and true or false
    end
    return passesLevel(questId, questLevelOf(questId), level, plan.settings, true, dungeon) and true or false
end

function JustLevelData.dungeonGuide.stages.levelFlags(plan, record)
    local dungeon = plan.dungeon
    local questId = record.id
    record.prelude = (dungeon.outside and dungeon.outside[questId]
        and JustLevelData.dungeonGuide.preludeOk(dungeon, plan.settings, plan.level, questId)) and true or false
    record.window = passesLevel(questId, questLevelOf(questId), plan.level, plan.settings, true, dungeon)
    local find = type(dungeon.insideFinds) == "table" and dungeon.insideFinds[questId]
    record.always = record.window and ((find and true) or (type(itemStartByQuest) == "table" and itemStartByQuest[questId] ~= nil)) or false
end

function JustLevelData.dungeonGuide.stages.prepare(plan, record, tick)
    local guide = JustLevelData.dungeonGuide
    local stages = guide.stages
    local dungeon = plan.dungeon
    local questId = record.id
    local facts = acceptFacts(questId)
    record.facts = facts
    record.follow = guide.followup(dungeon, questId)
    record.claimed = claimsDungeon(questId, dungeon, tick) and true or false
    stages.levelFlags(plan, record)
    record.avoided = questAvoided(plan.settings, questId, questName(questId)) and true or false
    local logIndex = plan.logIndex[questId]
    if not record.avoided and (logIndex or not isCompleted(questId)) then
        record.pickup = guide.pickupStep(dungeon, plan.settings, plan.origin, plan.level, questId, plan.held[questId], tick)
        tick()
        if not record.follow then
            local live = clientObjectives(questId)
            record.live = logIndex ~= nil and type(live) == "table" and #live > 0
            record.objectives = stages.objectives(plan, questId, logIndex, tick)
            tick()
        end
        record.turnin = stages.turnin(plan, questId, tick)
        tick()
    end
    record.ready = true
end

function JustLevelData.dungeonGuide.stages.link(plan, before, after)
    before, after = tonumber(before), tonumber(after)
    if not before or not after or before <= 0 or after <= 0 or before == after then
        return
    end
    local rows = plan.waiters[before]
    if not rows then
        rows = {}
        plan.waiters[before] = rows
    end
    for i = 1, #rows do
        if rows[i] == after then
            return
        end
    end
    rows[#rows + 1] = after
end

function JustLevelData.dungeonGuide.stages.candidate(plan, questId, tick)
    local stages = JustLevelData.dungeonGuide.stages
    questId = tonumber(questId)
    if not questId or questId <= 0 or plan.seen[questId] then
        return
    end
    plan.seen[questId] = true
    tick()
    if plan.special[questId] then
        return
    end
    if not plan.records[questId] then
        local dungeon = plan.dungeon
        if isCompleted(questId) then
            return
        end
        if not (stages.fits(plan, questId) and stages.inLevel(plan, questId)) then
            -- The next level's unlocks are prepared ahead of time. Later ones
            -- wait until a level-up reaches them.
            local ahead = plan.level + 1
            if not (stages.fits(plan, questId, ahead) and stages.inLevel(plan, questId, ahead)) then
                local facts = acceptFacts(questId)
                local req = tonumber(facts.requiredLevel) or 0
                local questLevel = questLevelOf(questId)
                if req > plan.level or (type(questLevel) == "number" and questLevel > plan.level) then
                    plan.later[questId] = true
                end
                return
            end
        end
        if JustLevelGuides.DungeonGatherLabel and JustLevelGuides.DungeonGatherLabel(questId, dungeon.id) ~= nil then
            plan.special[questId] = true
            return
        end
    end
    local facts = acceptFacts(questId)
    for _, list in ipairs({ facts.preSingle or {}, facts.preGroup or {} }) do
        for i = 1, #list do
            stages.link(plan, list[i], questId)
        end
    end
    stages.link(plan, facts.parent, questId)
    stages.link(plan, facts.startingWith, questId)
    local follow = JustLevelData.dungeonGuide.followup(plan.dungeon, questId)
    if follow then
        stages.link(plan, follow.after, questId)
    end
    plan.candidates[#plan.candidates + 1] = questId
    plan.seen[questId] = "fit"
end

function JustLevelData.dungeonGuide.stages.work(plan, tick)
    local stages = JustLevelData.dungeonGuide.stages
    local dungeon = plan.dungeon
    plan.held = {}
    for questId, item in pairs(heldStarters(tick)) do
        plan.held[questId] = item
    end
    -- Every logged quest is classified now, so a later event does not have to.
    for questId in pairs(plan.logIndex) do
        tick()
        local owned = stages.owns(plan, questId, tick)
        plan.owned[questId] = owned
        if owned then
            stages.queue(plan, questId)
        end
    end
    local progress = type(JustLevelData.dungeonProgressQuestIds) == "table"
        and JustLevelData.dungeonProgressQuestIds[dungeon.id] or {}
    for i = 1, #progress do
        stages.candidate(plan, progress[i], tick)
    end
    for i = 1, #(dungeon.outsideQuests or {}) do
        stages.candidate(plan, dungeon.outsideQuests[i], tick)
    end
    for i = 1, #plan.order do
        stages.candidate(plan, plan.order[i], tick)
    end
    local i = 1
    local function drain()
        while i <= #plan.order do
            local record = plan.records[plan.order[i]]
            if not record.ready then
                stages.prepare(plan, record, tick)
            end
            local chain = tonumber(record.facts and record.facts.nextChain) or 0
            if chain > 0 and not plan.seen[chain] and stages.owns(plan, chain, tick) then
                stages.candidate(plan, chain, tick)
            end
            stages.link(plan, record.id, chain)
            local nexts = {}
            local rows = plan.waiters[record.id] or {}
            for n = 1, #rows do
                local after = rows[n]
                if plan.records[after] or plan.seen[after] == "fit" then
                    stages.queue(plan, after)
                    nexts[#nexts + 1] = after
                end
            end
            record.next = nexts
            i = i + 1
        end
    end
    drain()
    -- Quests that are not offered yet but belong to this dungeon.
    for c = 1, #plan.candidates do
        stages.queue(plan, plan.candidates[c])
    end
    drain()
    local log = plan.start
    plan.start = nil
    local wanted = stages.wanted(plan, log)
    for n = 1, #plan.order do
        local record = plan.records[plan.order[n]]
        record.stage = wanted[record.id]
    end
    plan.log = log
    plan.ready = true
end

-- Move the prepared stages to a new player level. The pins stay; only which
-- quests are offered and their experience change.
function JustLevelData.dungeonGuide.stages.relevel(plan, level)
    local stages = JustLevelData.dungeonGuide.stages
    local before = plan.level
    if not level or level <= 0 or level == before then
        return false
    end
    plan.level = level
    local available = questieAvailable()
    local function xp(step)
        if step then
            step.xp = questXp(step.questId, step.questLevel, level)
        end
    end
    for i = 1, #plan.order do
        local record = plan.records[plan.order[i]]
        if record.ready then
            local wasOpen = (record.prelude or record.window)
                and (tonumber(record.facts.requiredLevel) or 0) <= before
            stages.levelFlags(plan, record)
            if not wasOpen and (record.prelude or record.window) then
                record.unlocked = true
            end
            -- Without Questie's list, only quests in the level window are offered.
            if not available and plan.offered[record.id] and not record.window then
                plan.offered[record.id] = nil
            end
            xp(record.pickup)
            xp(record.turnin)
            for n = 1, #(record.objectives or {}) do
                xp(record.objectives[n])
            end
        end
    end
    plan.unlock = true
    plan.releveled = true
    return true
end

-- Prepare the quests a level-up brought into reach.
function JustLevelData.dungeonGuide.stages.unlock(plan, tick)
    local stages = JustLevelData.dungeonGuide.stages
    plan.logIndex = stages.readLog(plan).index
    local pending = {}
    for questId in pairs(plan.later) do
        pending[#pending + 1] = questId
    end
    plan.later = {}
    local first = #plan.order + 1
    local function consider(questId)
        stages.candidate(plan, questId, tick)
        if plan.seen[questId] == "fit" then
            stages.queue(plan, questId)
        end
    end
    for i = 1, #pending do
        plan.seen[pending[i]] = nil
        consider(pending[i])
    end
    local available = questieAvailable()
    local memo = claimMemo[plan.dungeon.id]
    if type(available) == "table" and type(memo) == "table" then
        for questId in pairs(available) do
            if type(questId) == "number" and not plan.seen[questId] and memo[questId] then
                consider(questId)
            end
        end
    end
    local i = first
    while i <= #plan.order do
        local record = plan.records[plan.order[i]]
        stages.prepare(plan, record, tick)
        if record.prelude or record.window then
            record.unlocked = true
        end
        local chain = tonumber(record.facts.nextChain) or 0
        if chain > 0 and not plan.seen[chain] and stages.owns(plan, chain, tick) then
            consider(chain)
        end
        stages.link(plan, record.id, chain)
        i = i + 1
    end
    for n = 1, #plan.order do
        local record = plan.records[plan.order[n]]
        local rows = plan.waiters[record.id]
        if rows then
            local nexts = {}
            for r = 1, #rows do
                if plan.records[rows[r]] then
                    nexts[#nexts + 1] = rows[r]
                end
            end
            record.next = nexts
        end
    end
end

function JustLevelData.dungeonGuide.planStages(dungeon, settings, origin, travel, playerLevel, picks, discovered, inside)
    local stages = JustLevelData.dungeonGuide.stages
    settings = settings or {}
    local key = stages.settingsKey(settings, dungeon.id)
    local plan = {
        dungeon = dungeon,
        settings = settings,
        key = key,
        origin = origin,
        travel = travel,
        level = playerLevel,
        inside = inside and true or false,
        records = {},
        order = {},
        candidates = {},
        seen = {},
        waiters = {},
        owned = {},
        offered = {},
        discovered = discovered or {},
        special = {},
        logIndex = {},
        held = {},
        later = {},
    }
    for i = 1, #(dungeon.prep or {}) do
        local row = dungeon.prep[i]
        if row and row.quest then
            plan.special[row.quest] = true
            if row.after then
                plan.special[row.after] = true
            end
        end
    end
    plan.start = stages.readLog(plan, nil, nil, true)
    plan.logIndex = plan.start.index
    local function add(questId)
        if type(questId) ~= "number" then
            return
        end
        if JustLevelGuides.DungeonGatherLabel and JustLevelGuides.DungeonGatherLabel(questId, dungeon.id) ~= nil then
            plan.special[questId] = true
            return
        end
        stages.queue(plan, questId)
    end
    for i = 1, #(picks or {}) do
        add(picks[i].questId)
    end
    for i = 1, #plan.discovered do
        plan.offered[plan.discovered[i]] = true
        add(plan.discovered[i])
    end
    for questId in pairs(plan.logIndex) do
        if JustLevelGuides.DungeonGatherLabel and JustLevelGuides.DungeonGatherLabel(questId, dungeon.id) ~= nil then
            plan.special[questId] = true
        end
    end
    stages.plans[dungeon.id] = plan
end

function JustLevelData.dungeonGuide.stages.tick(plan)
    if not plan.budget then
        return
    end
    plan.ticks = plan.ticks + 1
    local over = plan.ticks >= plan.tickCap
    if not over and JustLevelFilter.SliceLoadOver and JustLevelFilter.SliceLoadOver() then
        over = true
    end
    if not over and plan.clock then
        over = plan.clock() - plan.started >= plan.budget
    end
    if over then
        coroutine.yield()
    end
end

function JustLevelData.dungeonGuide.stages.planFor(guideId)
    if guideId and JustLevelGuides.Canonical then
        guideId = JustLevelGuides.Canonical(guideId)
    end
    return guideId and JustLevelData.dungeonGuide.stages.plans[guideId] or nil
end

-- One budgeted slice of stage preparation. Returns true while work remains.
function JustLevelData.ContinueDungeonStages(guideId)
    local stages = JustLevelData.dungeonGuide.stages
    local plan = stages.planFor(guideId)
    if not plan or plan.failed then
        return false
    end
    if routeJob then
        return true
    end
    if not plan.co then
        if plan.ready and plan.unlock then
            plan.unlock = nil
            plan.co = coroutine.create(function()
                stages.unlock(plan, plan.tick)
            end)
        elseif plan.ready then
            local refine = plan.refine
            if not refine or #refine == 0 then
                return false
            end
            plan.refine = {}
            plan.co = coroutine.create(function()
                for i = 1, #refine do
                    local questId = refine[i]
                    local record = plan.records[questId]
                    local logIndex = stages.logIndexOf(questId)
                    if record and logIndex then
                        local steps = stages.objectives(plan, questId, logIndex, plan.tick)
                        if stages.logIndexOf(questId) == logIndex then
                            record.objectives = steps
                            record.live = true
                            plan.refined = plan.refined or {}
                            plan.refined[questId] = true
                        end
                    end
                    plan.tick()
                end
            end)
        else
            plan.co = coroutine.create(function()
                stages.work(plan, plan.tick)
            end)
        end
        plan.tick = function()
            stages.tick(plan)
        end
    end
    plan.clock = type(debugprofilestop) == "function" and debugprofilestop or nil
    plan.budget = JustLevelFilter.SLICE_BUDGET_MS or 3.5
    plan.started = plan.clock and plan.clock() or 0
    plan.ticks = 0
    plan.tickCap = plan.clock and 400 or 40
    if JustLevelFilter.ResetSliceLoad then
        JustLevelFilter.ResetSliceLoad()
    end
    local ok, err = coroutine.resume(plan.co)
    if JustLevelFilter.ResetSliceLoad then
        JustLevelFilter.ResetSliceLoad()
    end
    if not ok then
        plan.failed = true
        plan.co = nil
        stages.lastError = err
        return false
    end
    if coroutine.status(plan.co) == "dead" then
        plan.co = nil
        return plan.unlock == true or (plan.refine ~= nil and #plan.refine > 0)
    end
    return true
end

-- Remember the level PLAYER_LEVEL_UP reports for the open dungeon guide.
function JustLevelData.NoteDungeonLevel(guideId, level)
    local plan = JustLevelData.dungeonGuide.stages.planFor(guideId)
    level = tonumber(level)
    if not plan or not level or level <= 0 then
        return false
    end
    plan.levelUp = level
    return true
end

-- Crossing an instance portal keeps the prepared stages and presents the
-- list again for the side the player is on.
function JustLevelData.NoteDungeonPortal(guideId)
    local plan = JustLevelData.dungeonGuide.stages.planFor(guideId)
    if not plan or not plan.ready or plan.failed then
        return false
    end
    plan.crossed = true
    return true
end

function JustLevelData.DungeonStagesPending(guideId)
    local plan = JustLevelData.dungeonGuide.stages.planFor(guideId)
    return plan ~= nil and not plan.failed
        and (plan.unlock == true or plan.co ~= nil or (plan.refine ~= nil and #plan.refine > 0))
end

function JustLevelData.DungeonStagesReady(guideId)
    local plan = JustLevelData.dungeonGuide.stages.planFor(guideId)
    return plan ~= nil and plan.ready == true and not plan.failed
end

function JustLevelData.dungeonGuide.stages.logIndexOf(questId)
    local found
    eachLog(function(id, info, index)
        if id == questId then
            found = (info and info.questLogIndex) or index
        end
    end)
    return found
end

function JustLevelData.dungeonGuide.stages.objectivesOf(questId, logIndex)
    local live = clientObjectives(questId)
    if type(live) == "table" and #live > 0 then
        return live
    end
    if type(logIndex) ~= "number" or type(GetNumQuestLeaderBoards) ~= "function"
        or type(GetQuestLogLeaderBoard) ~= "function" then
        return {}
    end
    local ok, num = pcall(GetNumQuestLeaderBoards, logIndex)
    if not ok or type(num) ~= "number" or num <= 0 then
        return {}
    end
    local rows = {}
    for i = 1, num do
        local boardOk, text, objType, done = pcall(GetQuestLogLeaderBoard, i, logIndex)
        if not boardOk then
            return {}
        end
        rows[i] = { text = text, type = objType, finished = done and true or false }
    end
    return rows
end

function JustLevelData.dungeonGuide.stages.readLog(plan, accepted, turnedIn, all)
    local stages = JustLevelData.dungeonGuide.stages
    local log = { index = {}, ready = {}, failed = {} }
    eachLog(function(questId, info, index)
        if questId == turnedIn then
            return
        end
        local logIndex = (info and info.questLogIndex) or index
        log.index[questId] = logIndex
        if all or plan.records[questId] or plan.special[questId] then
            if isFailed(info) or titleState(questId, logIndex) == -1 then
                log.failed[questId] = true
            elseif isReady(info, questId, logIndex) or objectivesDone(questId) then
                log.ready[questId] = true
            else
                local rows = stages.objectivesOf(questId, logIndex)
                if #rows > 0 then
                    local open = false
                    for i = 1, #rows do
                        if type(rows[i]) == "table" and not rows[i].finished then
                            open = true
                            break
                        end
                    end
                    if not open then
                        log.ready[questId] = true
                    end
                end
            end
        end
    end)
    if accepted and plan.records[accepted] and not log.index[accepted] and not isCompleted(accepted) then
        plan.early = { id = accepted, at = (GetTime and GetTime()) or 0 }
    end
    local early = plan.early
    if early then
        local now = (GetTime and GetTime()) or 0
        if log.index[early.id] or isCompleted(early.id) or early.id == turnedIn or now - early.at > 2 then
            plan.early = nil
        else
            log.index[early.id] = false
        end
    end
    return log
end

-- Whether a quest that is not in the log is offered as a pickup now.
function JustLevelData.dungeonGuide.stages.offers(plan, record, ctx, available)
    local questId = record.id
    if not record.pickup or isCompleted(questId) or ctx.active(questId) then
        return false
    end
    local facts = record.facts
    if not JustLevelFilter.QuestListedOnDungeon(facts, ctx) then
        return false
    end
    if JustLevelGuides.QuestFitsClass and not JustLevelGuides.QuestFitsClass(questId) then
        return false
    end
    if record.prelude or plan.offered[questId] then
        return true
    end
    if not record.claimed then
        return false
    end
    if record.always then
        return true
    end
    if not available then
        return record.window and true or false
    end
    if available[questId] then
        return true
    end
    -- Questie can lag a turn-in. A follow-up of a quest on this guide is
    -- offered as soon as that prerequisite is done.
    if record.unlocked then
        return true
    end
    return false
end

function JustLevelData.dungeonGuide.stages.wanted(plan, log)
    local stages = JustLevelData.dungeonGuide.stages
    local inLog = {}
    for questId in pairs(log.index) do
        inLog[questId] = true
    end
    local ctx = acceptContext(plan.level, inLog)
    local available = questieAvailable()
    local wanted = {}
    for i = 1, #plan.order do
        local questId = plan.order[i]
        local record = plan.records[questId]
        if record.ready and not record.avoided then
            if log.index[questId] ~= nil then
                if not log.failed[questId] then
                    if record.follow or log.ready[questId] then
                        wanted[questId] = record.turnin and "turnin" or nil
                    else
                        wanted[questId] = "objectives"
                    end
                end
            elseif stages.offers(plan, record, ctx, available) then
                wanted[questId] = "pickup"
            end
        end
    end
    -- A follow-up pickup waits until the quest that leads to it is listed.
    for i = 1, #plan.order do
        local questId = plan.order[i]
        local follow = plan.records[questId].follow
        local after = follow and follow.after
        if after and wanted[questId] == "pickup" and not (isCompleted(after) or inLog[after] or wanted[after]) then
            wanted[questId] = nil
        end
    end
    return wanted
end

function JustLevelData.dungeonGuide.stages.label(text)
    return JustLevelFilter.KillTargetName(text) or JustLevelFilter.ObjectiveLabel(text)
end

function JustLevelData.dungeonGuide.stages.bind(plan, record, logIndex)
    local stages = JustLevelData.dungeonGuide.stages
    local prepared = record.objectives or {}
    local live = stages.objectivesOf(record.id, logIndex or nil)
    local out = {}
    if record.live or #live == 0 then
        for i = 1, #prepared do
            local step = stages.copy(prepared[i])
            if logIndex and not record.live then
                attachItem(step, logIndex, record.id)
            end
            out[i] = step
        end
        return out
    end
    local used = {}
    for i = 1, #prepared do
        local step = prepared[i]
        if step.requiredSource then
            used[i] = true
            local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(step.requiredSource, false) or 0
            if not have or have <= 0 then
                out[#out + 1] = stages.copy(step)
            end
        end
    end
    local function take(row)
        local label = stages.label(row.text)
        local kind = normType(row.type)
        local same, any
        for i = 1, #prepared do
            local step = prepared[i]
            if not used[i] then
                local have = step.collectItemName or stages.label(step.detail)
                local target = step.targets and step.targets[1] and step.targets[1].name
                if label and (label == have or label == target) then
                    used[i] = true
                    return step
                end
                if not same and (normType(step.kind) == kind or (kind == "event" and (step.kind == "explore" or step.kind == "use"))) then
                    same = i
                end
                any = any or i
            end
        end
        local pick = same or any
        if pick then
            used[pick] = true
            return prepared[pick]
        end
        return prepared[#prepared]
    end
    local lines = JustLevelFilter.FormatObjectiveLines(live)
    for i = 1, #live do
        local row = live[i]
        if type(row) == "table" then
            local base = take(row)
            if base and not JustLevelFilter.ObjectiveLineDone(row) then
                local step = stages.copy(base)
                step.dungeonObjective = i
                if type(row.text) == "string" and row.text ~= "" and not step.buyFrom and step.kind ~= "talk" then
                    local progress = JustLevelFilter.ObjectiveProgress(row.numFulfilled, row.numRequired, row.text)
                    step.progress = progress or step.progress
                    step.detail = row.text
                    if step.kind == "item" then
                        step.collectItemName = JustLevelFilter.ObjectiveLabel(row.text) or step.collectItemName
                    end
                end
                if lines and #lines >= 2 then
                    step.questObjectives = lines
                end
                if logIndex then
                    attachItem(step, logIndex, record.id)
                end
                out[#out + 1] = step
            end
        end
    end
    for i = 1, #out do
        out[i].key = #out == 1 and (record.id .. ":" .. out[i].kind) or (record.id .. ":" .. out[i].kind .. ":" .. i)
    end
    JustLevelData.FilterCollectSteps(out)
    return out
end

-- The database objectives line up with the log for most quests. When they do
-- not, that one quest is read again from the log in the background.
function JustLevelData.dungeonGuide.stages.needsRefine(record, logIndex)
    local live = JustLevelData.dungeonGuide.stages.objectivesOf(record.id, logIndex)
    if #live == 0 then
        return false
    end
    local count = 0
    for i = 1, #(record.objectives or {}) do
        local step = record.objectives[i]
        if not step.requiredSource then
            count = count + 1
            if not step.map and not step.insideDungeon then
                return true
            end
        end
    end
    return count ~= #live
end

-- Drop the objective cards the player has already finished.
function JustLevelData.dungeonGuide.stages.openObjectives(questId, cards, logIndex)
    local stages = JustLevelData.dungeonGuide.stages
    local live = stages.objectivesOf(questId, logIndex or nil)
    local kept, dropped = {}, false
    local used, rows = {}, {}
    for i = 1, #cards do
        local step = cards[i]
        if not step.requiredSource then
            local at = step.dungeonObjective
            if not (at and live[at]) then
                at = nil
                local want = step.collectItemName or stages.label(step.detail)
                local target = step.targets and step.targets[1] and step.targets[1].name
                for n = 1, #live do
                    local row = live[n]
                    if not used[n] and type(row) == "table" then
                        local have = stages.label(row.text)
                        if have and (have == want or have == target or have == JustLevelFilter.ObjectiveLabel(step.detail)) then
                            at = n
                            break
                        end
                    end
                end
            end
            if at and not used[at] then
                used[at] = true
                rows[i] = at
            end
        end
    end
    -- Unmatched cards take the remaining lines in order, counting lines whose
    -- cards already left the list.
    local spare = {}
    for n = 1, #live do
        if not used[n] and type(live[n]) == "table" then
            spare[#spare + 1] = n
        end
    end
    local loose = {}
    for i = 1, #cards do
        if not rows[i] and not cards[i].requiredSource then
            loose[#loose + 1] = i
        end
    end
    if #loose > 0 then
        local pick = {}
        if #spare == #loose then
            pick = spare
        else
            for n = 1, #spare do
                if not live[spare[n]].finished then
                    pick[#pick + 1] = spare[n]
                end
            end
        end
        for n = 1, math.min(#loose, #pick) do
            rows[loose[n]] = pick[n]
        end
    end
    for i = 1, #cards do
        local step = cards[i]
        local done = step.objectiveDone
        if step.requiredSource then
            local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(step.requiredSource, false) or 0
            done = done or (have and have > 0)
        elseif rows[i] then
            step.dungeonObjective = rows[i]
            done = done or JustLevelFilter.ObjectiveLineDone(live[rows[i]])
        end
        if done and JustLevelFilter.ClusterStillOpen(step, live) then
            done = false
        end
        if done and not step.skipped then
            dropped = true
        else
            kept[#kept + 1] = step
        end
    end
    if #kept == 0 then
        return cards, false
    end
    return kept, dropped
end

function JustLevelData.dungeonGuide.stages.stageOf(step)
    if not step.inLog then
        return "pickup"
    end
    if step.kind == "turnin" then
        return "turnin"
    end
    return "objectives"
end

-- Swap the prepared stages into the current dungeon list. Returns the new
-- list when it changed, and whether the prepared stages covered the event.
function JustLevelData.SwapDungeonStages(steps, settings, meta, accepted, turnedIn)
    local guide = JustLevelData.dungeonGuide
    local stages = guide.stages
    local guideId = type(settings) == "table" and settings.guide or nil
    if guideId and JustLevelGuides.Canonical then
        guideId = JustLevelGuides.Canonical(guideId)
    end
    local plan = guideId and stages.plans[guideId]
    if not plan or not plan.ready or plan.failed or type(steps) ~= "table" then
        return nil, false
    end
    if type(meta) == "table" and meta.guide ~= guideId then
        return nil, false
    end
    if stages.settingsKey(settings, guideId) ~= plan.key then
        return nil, false
    end
    local level = 1
    if UnitLevel then
        local ok, value = pcall(UnitLevel, "player")
        if ok and type(value) == "number" and value > 0 then
            level = value
        end
    end
    local dungeon = plan.dungeon
    local inside = playerInsideDungeon(dungeon) and true or false
    -- UnitLevel can still report the old level while PLAYER_LEVEL_UP runs.
    if plan.levelUp and plan.levelUp > level then
        level = plan.levelUp
    end
    stages.relevel(plan, level)
    accepted, turnedIn = tonumber(accepted), tonumber(turnedIn)
    local log = stages.readLog(plan, accepted, turnedIn)
    local before = plan.log
    for questId in pairs(plan.special) do
        if (before.index[questId] ~= nil) ~= (log.index[questId] ~= nil)
            or before.ready[questId] ~= log.ready[questId] then
            return nil, false
        end
    end
    local classified = false
    for questId in pairs(log.index) do
        if not plan.records[questId] and not plan.special[questId] then
            local owned = plan.owned[questId]
            if owned == nil then
                local memo = claimMemo[dungeon.id]
                owned = memo and memo[questId]
                if dungeon.outside and dungeon.outside[questId] then
                    owned = true
                elseif owned == nil then
                    -- One newly logged quest is classified here. More than
                    -- that goes back to the budgeted build.
                    if classified then
                        return nil, false
                    end
                    classified = true
                    owned = claimsDungeon(questId, dungeon) and true or false
                end
                plan.owned[questId] = owned
            end
            if owned and not questAvoided(settings, questId, questName(questId)) then
                return nil, false
            end
        elseif log.failed[questId] or (plan.records[questId] and not plan.records[questId].ready) then
            return nil, false
        end
    end

    -- Follow-ups of a quest that just left the log are offered now.
    for i = 1, #plan.order do
        local questId = plan.order[i]
        local record = plan.records[questId]
        if before.index[questId] ~= nil and log.index[questId] == nil and isCompleted(questId) then
            for n = 1, #(record.next or {}) do
                local after = plan.records[record.next[n]]
                if after and (after.window or after.prelude) then
                    after.unlocked = true
                end
            end
        end
    end

    local current, order, extras = {}, {}, {}
    for i = 1, #steps do
        local step = steps[i]
        local questId = type(step) == "table" and tonumber(step.questId) or nil
        if type(step) ~= "table" or step.kind == "enter" or step.ride then
            -- Rebuilt from the swapped list below.
        elseif questId and plan.records[questId] then
            local cards = current[questId]
            if not cards then
                cards = {}
                current[questId] = cards
                order[#order + 1] = questId
            end
            cards[#cards + 1] = step
        else
            extras[#extras + 1] = step
        end
    end

    local wanted = stages.wanted(plan, log)
    local list = {}
    for i = 1, #extras do
        list[#list + 1] = extras[i]
    end
    local changed = false
    local refined = plan.refined or {}
    local function place(questId)
        local record = plan.records[questId]
        local cards = current[questId]
        local now = cards and stages.stageOf(cards[1]) or nil
        local want = wanted[questId]
        local out = cards or {}
        local logIndex = log.index[questId] or nil
        local late = want == "objectives" and record.pendingLive and logIndex
            and #stages.objectivesOf(questId, logIndex) > 0
        if want ~= record.stage or (want == "objectives" and (refined[questId] or late)) then
            if want ~= now or refined[questId] or late then
                record.pendingLive = nil
                changed = true
                out = {}
                if want == "pickup" then
                    out[1] = stages.copy(record.pickup)
                elseif want == "turnin" then
                    out[1] = stages.copy(record.turnin)
                elseif want == "objectives" then
                    out = stages.bind(plan, record, logIndex)
                    if #out == 0 and record.objectives and record.objectives[1] then
                        out[1] = stages.copy(record.objectives[1])
                    end
                    if not record.live and #stages.objectivesOf(questId, logIndex) == 0 then
                        record.pendingLive = true
                    elseif not record.live and stages.needsRefine(record, logIndex) then
                        plan.refine = plan.refine or {}
                        plan.refine[#plan.refine + 1] = questId
                    end
                end
            end
        elseif want == nil and now ~= nil and isCompleted(questId) then
            changed = true
            out = {}
        end
        if want == "objectives" and #out > 0 then
            local kept, dropped = stages.openObjectives(questId, out, logIndex)
            if dropped then
                changed = true
                out = kept
            end
        end
        if want == "pickup" and out[1] and record.follow and record.follow.after then
            local afterRun = (not isCompleted(record.follow.after)) or nil
            if out[1].afterRun ~= afterRun then
                out[1].afterRun = afterRun
                changed = true
            end
        end
        record.stage = want
        for j = 1, #out do
            list[#list + 1] = out[j]
        end
    end
    local placed = {}
    for i = 1, #order do
        placed[order[i]] = true
        place(order[i])
    end
    for i = 1, #plan.order do
        local questId = plan.order[i]
        if not placed[questId] then
            place(questId)
        end
    end
    plan.refined = nil
    plan.log = log
    if plan.releveled then
        plan.releveled = nil
        for i = 1, #list do
            local step = list[i]
            if type(step.questId) == "number" and plan.records[step.questId] then
                step.xp = questXp(step.questId, step.questLevel, plan.level)
            end
        end
        if type(meta) == "table" then
            meta.playerLevel = plan.level
            if not changed then
                JustLevelData.StampGuideProgress(steps, meta)
            end
        end
    end
    if inside ~= plan.inside or plan.crossed then
        plan.inside = inside
        plan.crossed = nil
        changed = true
    end
    if type(meta) == "table" then
        local warning = guide.levelWarning(steps, plan.level)
        if meta.levelWarning ~= warning then
            meta.levelWarning = warning
        end
    end
    if not changed then
        return nil, true
    end
    local origin = playerOrigin()
    local live = JustLevelFilter.LivePlayerSpot and JustLevelFilter.LivePlayerSpot()
    if type(live) == "table" and type(origin) == "table" and live.map == origin.map
        and type(live.x) == "number" and type(live.y) == "number" then
        origin = live
    end
    origin = origin or plan.origin
    local pendingInside = false
    for i = 1, #list do
        local step = list[i]
        if step.inLog and step.insideDungeon and step.kind ~= "turnin"
            and not (dungeon.outside and dungeon.outside[step.questId]) then
            pendingInside = true
            break
        end
    end
    local routed = guide.routeSteps(dungeon, list, origin, plan.travel or listTravel, settings, inside)
    local hasInsideWork, readyTurnin = guide.workLeft(list, settings, pendingInside)
    local cleared = guide.cleared(dungeon, plan.discovered, dungeon.outsideQuests or {})
    if not inside and not hasInsideWork and (readyTurnin or cleared) then
        local kept = {}
        for i = 1, #routed do
            if routed[i].kind ~= "enter" then
                kept[#kept + 1] = routed[i]
            end
        end
        routed = kept
    end
    local note, finished
    routed, note, finished = guide.note(dungeon, routed, cleared, inside)
    routed = JustLevelData.WithTravelRide(routed, origin)
    if type(meta) == "table" then
        meta.note = note
        meta.finished = finished and true or nil
        meta.levelWarning = guide.levelWarning(routed, plan.level)
        JustLevelData.StampGuideProgress(routed, meta)
    end
    guideCache = {}
    guideCacheCount = 0
    return routed, true
end

function metaFor(guideId, rate, note, playerLevel, finished)
    local guide = JustLevelGuides.ById(guideId)
    local missing, missingText = pathMissing()
    return {
        guide = guide.id,
        title = guide.name,
        blurb = guide.blurb,
        rate = rate,
        note = note,
        finished = finished and true or nil,
        playerLevel = playerLevel,
        missingPath = missing,
        missingPathText = missingText,
    }
end

-- Active steps, capped, then any skipped steps so they can be restored.
local function presentSteps(steps, skip, playerLevel, limit)
    local shown = {}
    local active = 0
    for i = 1, #steps do
        local step = steps[i]
        if step then
            local xp = questXp(step.questId, step.questLevel, playerLevel)
            if xp > 0 then
                step.xp = xp
            end
            if not JustLevelFilter.IsSkipped(step, skip) then
                active = active + 1
                if not limit or active <= limit then
                    shown[#shown + 1] = step
                end
            end
        end
    end
    if skip then
        for i = 1, #steps do
            local step = steps[i]
            if JustLevelFilter.IsSkipped(step, skip) then
                shown[#shown + 1] = step
            end
        end
    end
    return JustLevelFilter.WithSkipped(shown, skip), active
end

local function chainGuide(guideId, faction, playerLevel, skip)
    local done, logged, logIndex = {}, {}, {}
    eachLog(function(questId, _, index)
        logged[questId] = true
        logIndex[questId] = index
    end)
    local ids = JustLevelGuides.QUESTS[guideId] or {}
    for i = 1, #ids do
        if isCompleted(ids[i]) then
            done[ids[i]] = true
        end
    end
    local steps = JustLevelGuides.Steps(guideId, faction, done, logged)
    steps = JustLevelData.DropLockedChainSteps(steps, logged)
    JustLevelData.AttachKillPlaces(steps)
    steps = JustLevelFilter.WithSkipped(steps, skip)
    local shown, active = presentSteps(steps, skip, playerLevel, 8)
    if shown[1] and not shown[1].skipped then
        attachItem(shown[1], logIndex[shown[1].questId], shown[1].questId)
    end
    local remaining = active
    if remaining == 0 and #shown > 0 then
        remaining = #shown
    end
    local note = JustLevelGuides.Note(guideId, faction, playerLevel, done, logged, remaining)
    local meta = metaFor(guideId, nil, note, playerLevel)
    JustLevelData.StampGuideProgress(steps, meta)
    if active > 8 then
        meta.stepWindow = true
    end
    return shown, meta
end

local function classWho(guide)
    local who = guide.group or "that class"
    if guide.classes and #guide.classes > 0 then
        local names = {}
        for i = 1, #guide.classes do
            local token = guide.classes[i]
            names[#names + 1] = token:sub(1, 1) .. string.lower(token:sub(2))
        end
        who = table.concat(names, ", ")
    elseif guide.races and #guide.races == 1 then
        local race = guide.races[1]
        if race == "NightElf" then
            race = "Night elf"
        elseif race == "Scourge" then
            race = "Undead"
        end
        who = race .. " " .. who:lower()
    elseif guide.faction then
        who = guide.faction .. " " .. who:lower()
    end
    return who
end

-- Class, reputation, key, and attune cards used to show only the turn-in for a
-- same-giver collect, or a camp label such as "Legashi satyrs". Fill the
-- collect creatures from Questie while the quest is in the log and unfinished.
function JustLevelData.FillGuideCollects(steps, logged, ready, logIndex, origin)
    if type(steps) ~= "table" then
        return steps
    end
    logged = logged or {}
    ready = ready or {}
    local function hasWork(questId)
        for i = 1, #steps do
            local step = steps[i]
            if step and step.questId == questId then
                local kind = step.kind
                if kind == "item" or kind == "kill" or kind == "object" or kind == "use" or kind == "explore" or kind == "escort" then
                    return true
                end
            end
        end
        return false
    end
    local function retarget(step)
        if step.gatherQuest or step.gatherList or step.dungeonGather then
            return
        end
        local buckets = bucketsFor(step.questId)
        local rows = buckets and buckets.item or {}
        if #rows == 0 then
            return
        end
        local merged, places, seen = {}, {}, {}
        for r = 1, #rows do
            local itemId = rows[r].ids and rows[r].ids[1]
            if itemId then
                local foundPlaces, foundTargets = itemSource(itemId, nil, origin)
                for i = 1, #(foundTargets or {}) do
                    local target = foundTargets[i]
                    local name = target and target.name
                    if type(name) == "string" and name ~= "" and not seen[name] then
                        seen[name] = true
                        merged[#merged + 1] = target
                    end
                end
                for i = 1, #(foundPlaces or {}) do
                    places[#places + 1] = foundPlaces[i]
                end
            end
        end
        if #merged == 0 then
            return
        end
        -- A named boss keeps its guide row. A camp label or missing id is
        -- replaced with the creatures that drop the item.
        local current = step.targets and step.targets[1]
        if current and current.npcId and current.name and seen[current.name] then
            return
        end
        if current and current.npcId and #rows == 1 and #merged == 1 and merged[1].npcId == current.npcId then
            return
        end
        step.targets = merged
        if #places > 0 then
            keepPlaces(step, places)
        end
        -- Drop sources replaced after the step was finished still need the
        -- patrol points of the creatures that actually drop the item.
        JustLevelData.KeepPathPlaces(step)
    end
    local out = {}
    local expanded = {}
    for i = 1, #steps do
        local step = steps[i]
        local questId = step and step.questId
        if questId and logged[questId] and not ready[questId] and not expanded[questId] and not hasWork(questId) then
            expanded[questId] = true
            local built = objectiveSteps(questId, step.title, step.questLevel or step.level, origin, logIndex and logIndex[questId])
            for j = 1, #(built or {}) do
                local work = built[j]
                if work and (work.kind == "item" or work.kind == "kill" or work.kind == "object")
                    and type(work.targets) == "table" and work.targets[1] then
                    work.guide = step.guide
                    out[#out + 1] = work
                end
            end
        end
        if step and step.kind == "item" and questId and not ready[questId] then
            retarget(step)
        end
        if step then
            JustLevelData.KeepNeededDropTargets(step)
        end
        out[#out + 1] = step
    end
    return out
end

-- Drop a later chain quest that is not in the log and whose previous quests
-- are not turned in. A quest already accepted stays, so manual Accept still
-- shows. Logged steps that still wait move behind the rest of the route.
function JustLevelData.DropLockedChainSteps(steps, logged)
    if type(steps) ~= "table" then
        return steps
    end
    logged = logged or {}
    local kept, held = {}, {}
    for i = 1, #steps do
        local step = steps[i]
        local questId = type(step) == "table" and tonumber(step.questId) or nil
        if type(questId) == "number" and questId > 0 and not logged[questId]
            and not JustLevelData.ChainPrerequisitesMet(questId) then
            -- Later chain step stays off until the previous quests are turned in.
        elseif type(questId) == "number" and questId > 0 and logged[questId]
            and not JustLevelData.ChainPrerequisitesMet(questId) then
            held[#held + 1] = step
        else
            kept[#kept + 1] = step
        end
    end
    for i = 1, #held do
        kept[#kept + 1] = held[i]
    end
    return kept
end

-- Drop chain steps the quest log no longer allows before painting a saved view.
function JustLevelData.PruneLockedChainSteps(steps, logged)
    if type(steps) ~= "table" then
        return steps, false
    end
    if not logged and JustLevelData.QuestLogReady and not JustLevelData.QuestLogReady() then
        return steps, false
    end
    local pruned = JustLevelData.DropLockedChainSteps(steps, logged or JustLevelData.LoggedQuestIds())
    if #pruned == #steps then
        local same = true
        for i = 1, #steps do
            if pruned[i] ~= steps[i] then
                same = false
                break
            end
        end
        if same then
            return steps, false
        end
    end
    return pruned, true
end

local function classGuideSteps(guide, player, playerLevel, skip)
    if (guide.attune or guide.key or guide.reputation) and guide.faction and type(player) == "table" and player.faction and player.faction ~= guide.faction then
        return {}, metaFor(guide.id, nil, "This chain is for the " .. guide.faction .. ".", playerLevel)
    end
    if JustLevelGuides.HasFinishItem and JustLevelGuides.HasFinishItem(guide) then
        return {}, metaFor(guide.id, nil, guide.name .. " is finished.", playerLevel, true)
    end
    if (guide.class or guide.classes) and not JustLevelGuides.Matches(guide, player) then
        local note = "This chain is for " .. classWho(guide) .. "."
        return {}, metaFor(guide.id, nil, note, playerLevel)
    end
    if JustLevelGuides.SpellFinished and JustLevelGuides.SpellFinished(guide) then
        return {}, metaFor(guide.id, nil, guide.name .. " is finished.", playerLevel)
    end
    local done, logged, ready = {}, {}, {}
    local logIndex = {}
    eachLog(function(questId, info, index)
        logged[questId] = true
        logIndex[questId] = index
        if isReady(info, questId) then
            ready[questId] = true
        end
    end)
    JustLevelData.MarkChainCompleted(guide, done)
    local steps = JustLevelGuides.ClassChain(guide.id, player, done, logged, ready)
    -- Heart of Disruption has no turn-in on this card. Once it is accepted the
    -- chain is empty, but the guide is finished only when the key is held.
    if guide.key and guide.item and #steps == 0
        and not (JustLevelGuides.IsFinished and JustLevelGuides.IsFinished(guide, player, done)) then
        local quest
        for q = #guide.quests, 1, -1 do
            if JustLevelGuides.QuestBelongs(guide.quests[q], player) then
                quest = guide.quests[q]
                break
            end
        end
        if quest then
            steps[1] = {
                key = guide.id .. ":" .. quest.id .. ":key",
                questId = quest.id,
                title = guide.name,
                detail = "Keep the " .. guide.name .. " in your bags or on the keyring.",
                kind = "item",
                questLevel = quest.questLevel or quest.level or guide.level,
                xp = 0,
                guide = guide.id,
                item = { id = guide.item, name = guide.name },
                hold = true,
                radius = 45,
                stopKind = "objective",
            }
        end
    end
    if JustLevelGuides.RetargetGather then
        JustLevelGuides.RetargetGather(steps, logged, ready, done)
    end
    steps = JustLevelData.FillGuideCollects(steps, logged, ready, logIndex, playerOrigin())
    JustLevelData.AttachKillPlaces(steps)
    steps = JustLevelData.DropLockedChainSteps(steps, logged)
    -- Class guides list the unlocked chain. Reputation, key, and attunement
    -- cards keep the eight-step window.
    local limit = 8
    if guide.class or guide.classes or guide.lockpick then
        limit = nil
    end
    steps = JustLevelFilter.WithSkipped(steps, skip)
    local kept, active = presentSteps(steps, skip, playerLevel, limit)
    local note
    local started = false
    for q = 1, #guide.quests do
        local ids = guide.quests[q].ids or { guide.quests[q].id }
        for n = 1, #ids do
            if done[ids[n]] or logged[ids[n]] then
                started = true
                break
            end
        end
        if started then
            break
        end
    end
    if active == 0 and #kept == 0 then
        if not guide.key or (JustLevelGuides.IsFinished and JustLevelGuides.IsFinished(guide, player, done)) then
            note = guide.name .. " is finished."
        end
    elseif playerLevel < (guide.level or 1) and not started then
        note = "Starts at level " .. guide.level .. "."
    elseif limit and active > limit then
        local extra = active - limit
        if extra == 1 then
            note = "1 more step follows these."
        else
            note = extra .. " more steps follow these."
        end
    end
    if kept[1] and not kept[1].skipped then
        attachItem(kept[1], logIndex[kept[1].questId], kept[1].questId)
    end
    local finished = note == guide.name .. " is finished."
    local meta = metaFor(guide.id, nil, note, playerLevel, finished)
    JustLevelData.StampGuideProgress(steps, meta)
    if limit and active > limit then
        meta.stepWindow = true
        if playerLevel < (guide.level or 1) and not started then
            local extra = active - limit
            meta.unlockedNote = extra == 1 and "1 more step follows these." or (extra .. " more steps follow these.")
        end
    end
    return kept, meta
end

local function copySteps(steps)
    local copy = {}
    for i = 1, #(steps or {}) do
        copy[i] = steps[i]
    end
    return copy
end

local function guideCacheKey(settings, guide, origin, faction, skillStamp)
    local skipped = {}
    if type(settings.skip) == "table" then
        for key, on in pairs(settings.skip) do
            if on then
                skipped[#skipped + 1] = tostring(key)
            end
        end
        table.sort(skipped)
    end
    local x = math.floor((((origin and origin.x) or 0) * 50) + 0.5)
    local y = math.floor((((origin and origin.y) or 0) * 50) + 0.5)
    local map = tostring((origin and origin.map) or 0)
    local parts = {
        tostring(guide),
        tostring(settings.levelsBelow),
        tostring(settings.levelsAbove),
        settings.hideEscorts and "1" or "0",
        settings.hideRepeatable and "1" or "0",
        settings.hidePvp and "1" or "0",
        settings.hideElite and "1" or "0",
        JustLevelFilter.InstancePickupStamp(settings.instancePickups, settings.attunePickups),
        tostring(settings.playerLevel),
        settings.scoreFar and "far" or "near",
        (JustLevelPath and JustLevelPath.Normalize and JustLevelPath.Normalize(JustLevelDB and JustLevelDB.pathing)) or "builtin",
        tostring(JustLevelFilter.ClampContextSwitch(JustLevelDB and JustLevelDB.contextSwitchYards)),
        JustLevelFilter.NormalizeRouteStrategy(
            settings.routeStrategy or (JustLevelDB and JustLevelDB.routeStrategy)
        ),
        tostring(faction),
        tostring((UnitClass and select(2, UnitClass("player"))) or ""),
        map,
        tostring(x),
        tostring(y),
        skillStamp or "",
        table.concat(skipped, ","),
        (guide == JustLevelGuides.DYNAMIC and JustLevelFlights and JustLevelFlights.Stamp)
            and JustLevelFlights.Stamp(JustLevelFlights.Saved()) or "",
    }
    local key = table.concat(parts, "|")
    -- Map and pin sit after faction. They are not part of which score is in
    -- progress. A pin that flickers across a bucket would throw that score
    -- away and start another.
    -- parts: guide…contextSwitch, routeStrategy, faction, class, map, x, y, …
    local placeAt = 16
    local savedX, savedY = parts[placeAt + 1], parts[placeAt + 2]
    parts[placeAt] = "*"
    parts[placeAt + 1] = "*"
    parts[placeAt + 2] = "*"
    local identity = table.concat(parts, "|")
    parts[placeAt] = map
    parts[placeAt + 1] = savedX
    parts[placeAt + 2] = savedY
    return key, identity
end

local function loadGuide(key)
    local row = guideCache[key]
    if not row or row.generation ~= guideGeneration then
        return nil
    end
    return copySteps(row.steps), row.meta
end

-- Put a flight or boat in front of the next pin when that ride is the real
-- trip. Extra, class, profession, dungeon, and leveling lists all finish here.
-- Nested so this file stays inside Lua 5.1's 200 chunk locals.
function JustLevelData.WithTravelRide(steps, origin, ctx)
    local function rideStepFrom(ride)
        if type(ride) ~= "table" or type(ride.depart) ~= "table" then
            return nil
        end
        local depart = ride.depart
        if not depart.map or type(depart.x) ~= "number" or type(depart.y) ~= "number" then
            return nil
        end
        local destName = ride.titleDest or "there"
        local fromName = ride.titleFrom or "here"
        local kind = (ride.kind == "zeppelin" or ride.kind == "boat") and "boat" or "flight"
        if ride.kind == "hearth" then
            kind = "hearth"
        end
        local title, detail, routeTitle
        if kind == "hearth" then
            title = "Hearth to " .. destName
            detail = "Use your hearthstone to return to " .. destName
            routeTitle = title
        elseif kind == "flight" then
            title = "Fly to " .. destName
            detail = "Fly from " .. fromName .. " to " .. destName
            routeTitle = title
        elseif ride.kind == "zeppelin" then
            title = "Zeppelin to " .. destName
            detail = "Take the zeppelin from " .. fromName .. " to " .. destName
            routeTitle = title
        else
            title = "Boat to " .. destName
            detail = "Take the boat from " .. fromName .. " to " .. destName
            routeTitle = title
        end
        local step = {
            key = "ride:" .. kind .. ":" .. tostring(depart.map) .. ":" .. destName,
            title = title,
            routeTitle = routeTitle,
            detail = detail,
            kind = kind,
            stopKind = "talk",
            map = depart.map,
            x = depart.x,
            y = depart.y,
            continent = depart.continent,
            hold = false,
            ride = true,
            workSeconds = 20,
            arriveMap = ride.arrive and ride.arrive.map or nil,
            arriveX = ride.arrive and ride.arrive.x or nil,
            arriveY = ride.arrive and ride.arrive.y or nil,
        }
        if type(depart.who) == "string" and depart.who ~= "" then
            step.targets = { { name = depart.who } }
            step.npcName = depart.who
        end
        return step
    end

    if type(steps) ~= "table" or not steps[1] then
        return steps
    end
    -- A cached list can still start with a ride the player already finished.
    -- Drop those leading ride rows and score the trip again from here.
    if steps[1].ride then
        local rest = {}
        for i = 1, #steps do
            if not (type(steps[i]) == "table" and steps[i].ride) then
                rest[#rest + 1] = steps[i]
            end
        end
        steps = rest
        if not steps[1] then
            return steps
        end
    end
    if not (JustLevelTravel and (JustLevelTravel.SuggestRides or JustLevelTravel.SuggestRide)) then
        return steps
    end
    origin = origin or playerOrigin()
    local dest
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not step.skipped and step.map and step.x then
            dest = step
            break
        end
    end
    if not dest then
        return steps
    end
    ctx = type(ctx) == "table" and ctx or {}
    if ctx.faction == nil and UnitFactionGroup then
        ctx.faction = UnitFactionGroup("player")
    end
    if ctx.class == nil then
        ctx.class = playerClass()
    end
    if ctx.race == nil then
        ctx.race = playerRace()
    end
    if ctx.known == nil and JustLevelFlights and JustLevelFlights.Saved then
        ctx.known = JustLevelFlights.Saved()
    end
    if ctx.hearth == nil and JustLevelHearth and JustLevelHearth.Live then
        ctx.hearth = JustLevelHearth.Live()
    end
    if ctx.origin == nil then
        ctx.origin = origin
    end
    local rides
    if JustLevelTravel.SuggestRides then
        rides = JustLevelTravel.SuggestRides(origin, dest, ctx)
    else
        local one = JustLevelTravel.SuggestRide(origin, dest, ctx)
        rides = one and { one } or nil
    end
    if type(rides) ~= "table" or not rides[1] then
        return steps
    end
    local out = {}
    for i = 1, #rides do
        local hop = rideStepFrom(rides[i])
        if hop then
            out[#out + 1] = hop
        end
    end
    if not out[1] then
        return steps
    end
    for i = 1, #steps do
        out[#out + 1] = steps[i]
    end
    return out
end

-- Travel rides and instance entrances are routing, not guide steps.
function JustLevelData.GuideStepKey(step)
    if type(step) ~= "table" or step.ride or JustLevelGuides.IsInstanceEntry(step) then
        return nil
    end
    if type(step.key) == "string" and step.key ~= "" then
        return step.key
    end
    return tostring(step.questId or 0) .. "\n" .. tostring(step.kind or "") .. "\n" .. tostring(step.title or "") .. "\n" .. tostring(step.detail or "")
end

-- Race and class only. Level, prereqs, and a completed flag do not drop a
-- quest the guide already includes.
function JustLevelData.GuideQuestFitsCharacter(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return true
    end
    if JustLevelGuides.QuestFitsClass and not JustLevelGuides.QuestFitsClass(questId) then
        return false
    end
    if not dbQuest() or not JustLevelFilter or not JustLevelFilter.QuestAcceptable then
        return true
    end
    local facts = acceptFacts(questId)
    local open = {}
    for key, value in pairs(facts) do
        open[key] = value
    end
    open.preGroup = nil
    open.preSingle = nil
    open.requiredLevel = 0
    open.requiredMaxLevel = 0
    open.untilDone = nil
    open.disabledBy = nil
    open.exclusive = nil
    open.skill = false
    local level = 60
    if UnitLevel then
        local ok, now = pcall(UnitLevel, "player")
        if ok and type(now) == "number" and now > level then
            level = now
        end
    end
    return JustLevelFilter.QuestAcceptable(open, acceptContext(level, {})) and true or false
end

function JustLevelData.ChainCompletionSets()
    local done, logged, ready = {}, {}, {}
    eachLog(function(questId, info, index)
        logged[questId] = true
        if isReady(info, questId, index) then
            ready[questId] = true
        end
    end)
    return done, logged, ready
end

function JustLevelData.MarkChainCompleted(guide, done)
    if type(guide) ~= "table" or type(guide.quests) ~= "table" or type(done) ~= "table" then
        return done
    end
    for q = 1, #guide.quests do
        local quest = guide.quests[q]
        local ids = quest.ids or { quest.id }
        for i = 1, #ids do
            if type(ids[i]) == "number" and isCompleted(ids[i]) then
                done[ids[i]] = true
            end
        end
        if JustLevelGuides.QuestItemDone and JustLevelGuides.QuestItemDone(quest) then
            for i = 1, #ids do
                done[ids[i]] = true
            end
        end
        -- A later card can wait on a quest that lives on another guide.
        -- Count that turn-in even when this card does not list the quest.
        local after = quest.after
        if type(after) == "table" then
            for i = 1, #after do
                local questId = after[i]
                if type(questId) == "number" and questId > 0 and isCompleted(questId) then
                    done[questId] = true
                end
            end
        end
    end
    -- Gelkis and Magram alliances live on different cards. A turn-in on one
    -- side has to be visible when the other card decides what to skip.
    if JustLevelFilter and JustLevelFilter.ForEachCentaurAllianceQuest then
        JustLevelFilter.ForEachCentaurAllianceQuest(function(questId)
            if isCompleted(questId) then
                done[questId] = true
            end
        end)
    end
    return done
end

-- Extra chains keep a fixed step list. The start of the chain is the total.
-- A step that has left the remaining list is done.
function JustLevelData.CountExtraProgress(guideId, steps)
    local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    local done, logged = {}, {}
    local ids = JustLevelGuides.QUESTS and JustLevelGuides.QUESTS[guideId] or {}
    for i = 1, #ids do
        if isCompleted(ids[i]) then
            done[ids[i]] = true
        end
    end
    eachLog(function(questId)
        logged[questId] = true
    end)
    local full = JustLevelGuides.Steps(guideId, faction, {}, {})
    local remaining = JustLevelGuides.Steps(guideId, faction, done, logged)
    if type(full) ~= "table" or #full == 0 then
        return nil
    end
    local remain = {}
    for i = 1, #remaining do
        local key = JustLevelData.GuideStepKey(remaining[i])
        if key then
            remain[key] = remaining[i]
        end
    end
    local listedDone = {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        local key = JustLevelData.GuideStepKey(step)
        if key and step.objectiveDone and not step.skipped then
            listedDone[key] = true
        end
    end
    local total, completed = 0, 0
    for i = 1, #full do
        local step = full[i]
        local key = JustLevelData.GuideStepKey(step)
        if key then
            total = total + 1
            if not remain[key] or listedDone[key] then
                completed = completed + 1
            end
        end
    end
    if completed > total then
        completed = total
    end
    return completed, total
end

function JustLevelData.DungeonProgressQuest(dungeon, questId, listed, logged)
    if type(questId) ~= "number" or questId <= 0 then
        return false
    end
    local follow = JustLevelData.dungeonGuide.followup(dungeon, questId)
    if follow and not JustLevelData.dungeonGuide.followupFits(follow) then
        return false
    end
    local finished = isCompleted(questId)
    if finished or logged[questId] or listed[questId] then
        if JustLevelGuides.QuestFitsClass and not JustLevelGuides.QuestFitsClass(questId) then
            return false
        end
        return true
    end
    if not JustLevelData.GuideQuestFitsCharacter(questId) then
        return false
    end
    if dungeon.outside and dungeon.outside[questId] then
        return true
    end
    return claimsDungeon(questId, dungeon) and true or false
end

-- Catalog membership for one dungeon. `onStep` yields on the budgeted
-- guide build. A quest-log refresh must not run this scan.
function JustLevelData.FillDungeonProgressIds(guideId, onStep)
    local dungeon = JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)
    if not dungeon or not (JustLevelData.Ready and JustLevelData.Ready()) then
        return nil
    end
    local cache = JustLevelData.dungeonProgressQuestIds
    if type(cache) ~= "table" then
        cache = {}
        JustLevelData.dungeonProgressQuestIds = cache
    end
    local cached = cache[dungeon.id]
    local fresh = JustLevelData.dungeonProgressQuestFresh
    if type(cached) == "table" and type(fresh) == "table" and fresh[dungeon.id] then
        return cached
    end
    if JustLevelData.dungeonProgressFill and JustLevelData.dungeonProgressFill.id == dungeon.id then
        JustLevelData.dungeonProgressFill = nil
    end
    cached = {}
    local rows = questIndex(onStep)
    local bandMax = tonumber(dungeon.maxLevel) or 60
    local bandMin = tonumber(dungeon.minLevel) or 1
    for i = 1, #(rows or {}) do
        if type(onStep) == "function" then
            onStep()
        end
        local questId = rows[i].id
        local level = catalogLevel(rows[i])
        local inBand = level <= 0 or (level <= bandMax and level >= math.max(1, bandMin - 10))
        if (isCompleted(questId) or inBand) and claimsDungeon(questId, dungeon, onStep) then
            cached[#cached + 1] = questId
        end
    end
    cache[dungeon.id] = cached
    fresh = JustLevelData.dungeonProgressQuestFresh
    if type(fresh) ~= "table" then
        fresh = {}
        JustLevelData.dungeonProgressQuestFresh = fresh
    end
    fresh[dungeon.id] = true
    if JustLevelData.dungeonProgressFillId == dungeon.id then
        JustLevelData.dungeonProgressFillId = nil
    end
    return cached
end

function JustLevelData.RequestDungeonProgressFill(guideId)
    if type(guideId) ~= "string" or guideId == "" then
        return false
    end
    local fresh = JustLevelData.dungeonProgressQuestFresh
    local cache = JustLevelData.dungeonProgressQuestIds
    if type(fresh) == "table" and fresh[guideId] and type(cache) == "table" and type(cache[guideId]) == "table" then
        return false
    end
    JustLevelData.dungeonProgressFillId = guideId
    return true
end

function JustLevelData.DungeonProgressFillPending()
    return type(JustLevelData.dungeonProgressFillId) == "string"
        or type(JustLevelData.dungeonProgressFill) == "table"
end

-- One idle slice of the catalog scan. RefreshProgress asks for this when
-- the cached ids are missing or stale, then reads whatever is already known.
function JustLevelData.ContinueDungeonProgressFill(maxRows)
    local job = JustLevelData.dungeonProgressFill
    if type(job) ~= "table" then
        local guideId = JustLevelData.dungeonProgressFillId
        local dungeon = guideId and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)
        if not dungeon or not (JustLevelData.Ready and JustLevelData.Ready()) then
            JustLevelData.dungeonProgressFillId = nil
            return true
        end
        local fresh = JustLevelData.dungeonProgressQuestFresh
        local cache = JustLevelData.dungeonProgressQuestIds
        if type(fresh) == "table" and fresh[dungeon.id] and type(cache) == "table" and type(cache[dungeon.id]) == "table" then
            JustLevelData.dungeonProgressFillId = nil
            return true
        end
        job = {
            id = dungeon.id,
            dungeon = dungeon,
            bandMax = tonumber(dungeon.maxLevel) or 60,
            bandMin = tonumber(dungeon.minLevel) or 1,
            cached = {},
        }
        JustLevelData.dungeonProgressFill = job
    end
    if type(job.rows) ~= "table" then
        job.rows = questIndex() or {}
        job.index = 1
        return false
    end
    maxRows = math.floor(tonumber(maxRows) or 4)
    if maxRows < 1 then
        maxRows = 1
    end
    local clock = debugprofilestop
    local started = type(clock) == "function" and clock() or nil
    local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    local processed = 0
    while job.index <= #job.rows and processed < maxRows do
        local row = job.rows[job.index]
        job.index = job.index + 1
        processed = processed + 1
        if type(row) == "table" then
            local questId = row.id
            local level = catalogLevel(row)
            local inBand = level <= 0 or (level <= job.bandMax and level >= math.max(1, job.bandMin - 10))
            if (isCompleted(questId) or inBand) and claimsDungeon(questId, job.dungeon) then
                job.cached[#job.cached + 1] = questId
            end
        end
        if type(started) == "number" and (clock() - started) >= budget then
            break
        end
    end
    if job.index <= #job.rows then
        return false
    end
    local cache = JustLevelData.dungeonProgressQuestIds
    if type(cache) ~= "table" then
        cache = {}
        JustLevelData.dungeonProgressQuestIds = cache
    end
    cache[job.id] = job.cached
    local fresh = JustLevelData.dungeonProgressQuestFresh
    if type(fresh) ~= "table" then
        fresh = {}
        JustLevelData.dungeonProgressQuestFresh = fresh
    end
    fresh[job.id] = true
    JustLevelData.dungeonProgressFill = nil
    JustLevelData.dungeonProgressFillId = nil
    return true
end

-- Dungeon guides drop a quest once it is turned in. The total still counts
-- the instance quests and the outdoor chain. Entering the instance is not counted.
function JustLevelData.CountDungeonProgress(guideId, steps, meta)
    local dungeon = JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)
    if not dungeon then
        return nil
    end
    local logged = {}
    eachLog(function(questId)
        logged[questId] = true
    end)
    local listed = {}
    local listedTurnin = {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and not step.ride and not JustLevelGuides.IsInstanceEntry(step) then
            local questId = tonumber(step.questId)
            if questId and questId > 0 then
                listed[questId] = true
                if step.kind == "turnin" and step.objectiveDone and not step.skipped then
                    listedTurnin[questId] = true
                end
            end
        end
    end
    local seen = {}
    local order = {}
    local function remember(questId)
        if type(questId) == "number" and questId > 0 and not seen[questId]
            and JustLevelData.DungeonProgressQuest(dungeon, questId, listed, logged) then
            seen[questId] = true
            order[#order + 1] = questId
        end
    end
    local preludes = dungeon.outsideQuests or {}
    for i = 1, #preludes do
        remember(preludes[i])
    end
    for questId in pairs(listed) do
        remember(questId)
    end
    for questId in pairs(logged) do
        if (dungeon.outside and dungeon.outside[questId]) or claimsDungeon(questId, dungeon) then
            remember(questId)
        end
    end
    local settings = JustLevelData.progressSettings or {}
    local playerLevel = tonumber(meta and meta.playerLevel) or tonumber(settings.playerLevel) or 1
    if JustLevelData.Ready and JustLevelData.Ready() then
        -- A cold pickup scan walks claimsDungeon with no yield. Use the list
        -- the guide build already kept.
        local set = questieAvailable()
        local stamp = set and setStamp(set) or "index"
        local discovered = pickupCache[table.concat({
            dungeon.id,
            tostring(playerLevel),
            tostring(settings.levelsBelow),
            tostring(settings.levelsAbove),
            stamp,
        }, "|")]
        for i = 1, #(discovered or {}) do
            remember(discovered[i])
        end
        local cache = JustLevelData.dungeonProgressQuestIds
        local cached = type(cache) == "table" and cache[dungeon.id] or nil
        if type(cached) == "table" then
            for i = 1, #cached do
                remember(cached[i])
            end
        end
        local fresh = JustLevelData.dungeonProgressQuestFresh
        if type(cached) ~= "table" or not (type(fresh) == "table" and fresh[dungeon.id]) then
            JustLevelData.RequestDungeonProgressFill(dungeon.id)
        end
    end
    local memo = claimMemo[dungeon.id]
    if type(memo) == "table" then
        for questId, owns in pairs(memo) do
            if owns and isCompleted(questId) then
                remember(questId)
            end
        end
    end
    local total, completed = 0, 0
    for i = 1, #order do
        local questId = order[i]
        total = total + 1
        if isCompleted(questId) or listedTurnin[questId] then
            completed = completed + 1
        end
    end
    if total < 1 then
        for i = 1, #(steps or {}) do
            local step = steps[i]
            if JustLevelData.GuideStepKey(step) then
                total = total + 1
                if step.objectiveDone and not step.skipped then
                    completed = completed + 1
                end
            end
        end
    end
    return completed, total
end

-- Completed and total cover the whole open guide: finished steps, the
-- prerequisite chain, and steps the eight-row window is not showing.
function JustLevelData.MeasureGuideProgress(steps, meta)
    local guideId = meta.guide
    local guide = JustLevelGuides.ById(guideId)
    if type(guide) == "table" and guide.id == guideId and type(guide.quests) == "table" and JustLevelGuides.CountChainProgress then
        local player = JustLevelGuides.Player and JustLevelGuides.Player() or {}
        if not player.faction and UnitFactionGroup then
            player.faction = UnitFactionGroup("player")
        end
        local done, logged, ready = JustLevelData.ChainCompletionSets()
        JustLevelData.MarkChainCompleted(guide, done)
        return JustLevelGuides.CountChainProgress(guideId, player, done, logged, ready)
    end
    if JustLevelGuides.QUESTS and JustLevelGuides.QUESTS[guideId] then
        local completed, total = JustLevelData.CountExtraProgress(guideId, steps)
        if total then
            return completed, total
        end
    end
    if JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId) then
        return JustLevelData.CountDungeonProgress(guideId, steps, meta)
    end
    local total, completed = 0, 0
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if JustLevelData.GuideStepKey(step) then
            total = total + 1
            if step.objectiveDone and not step.skipped then
                completed = completed + 1
            end
        end
    end
    return completed, total
end

function JustLevelData.StampGuideProgress(steps, meta)
    if type(meta) ~= "table" or not JustLevelGuides.ShowsStepBar(meta.guide) then
        return meta
    end
    local completed, total = JustLevelData.MeasureGuideProgress(steps, meta)
    completed = tonumber(completed) or 0
    total = tonumber(total) or 0
    if meta.finished then
        if total < 1 then
            total = 1
        end
        completed = total
    end
    if completed > total then
        completed = total
    end
    if completed < 0 then
        completed = 0
    end
    meta.stepDone = completed
    meta.stepTotal = total
    return meta
end

-- The pane may be holding a windowed list. Recount the whole guide.
function JustLevelData.NoteGuideStepsDone(steps, meta)
    return JustLevelData.StampGuideProgress(steps, meta)
end

local function finishGuide(key, steps, meta)
    if not (meta and (meta.waiting or meta.routing)) then
        steps = JustLevelData.WithTravelRide(steps)
    end
    if type(meta) == "table" and meta.stepDone == nil and not meta.waiting then
        JustLevelData.StampGuideProgress(steps, meta)
    end
    if key and not (meta and (meta.waiting or meta.routing)) then
        if not guideCache[key] then
            guideCacheCount = guideCacheCount + 1
            if guideCacheCount > 16 then
                guideCache = {}
                guideCacheCount = 1
            end
        end
        guideCache[key] = { steps = copySteps(steps), meta = meta, generation = guideGeneration }
    end
    return steps, meta
end

-- The best path fills its travel matrix a few cells at a time. The quest scan
-- stays on the job so the next frame only measures more world-yard hops.
-- `sliceStarted` includes setup and any scan work on this frame.
local function continueBest(job, sliceStarted)
    -- A new travel function every slice forgot every pair it had already
    -- priced. Weaving the quests in town then searched flights again from
    -- scratch while the player was standing still.
    local travel = job.travelFn
    if type(travel) ~= "function" then
        travel = makeTravel()
        job.travelFn = travel
    end
    if job.solver then
        job.solver.travel = travel
    end
    local budget, clock = job.budget, job.clock
    local path, _, done = JustLevelFilter.StepBestPath(job.solver, budget, clock, sliceStarted)
    local ordered = path or {}
    local function sliceSpent()
        if type(sliceStarted) ~= "number" or type(clock) ~= "function" or type(budget) ~= "number" then
            return false
        end
        local now = clock()
        return type(now) == "number" and (now - sliceStarted) >= budget
    end
    -- The beam is done. Weaving pickups prices the same pairs again, so that
    -- waits for its own slices instead of riding the frame that finished the search.
    if done and not job.spliced then
        if not job.spliceCo and sliceSpent() then
            done = false
            job.weaveNote = "weaving pickups"
        else
            if not job.spliceCo then
                job.splicePath = ordered
                job.spliceCo = coroutine.create(function()
                    local function currentTravel(from, to)
                        local fn = job.weaveTravel
                        if type(fn) ~= "function" then
                            return 2400
                        end
                        return fn(from, to)
                    end
                    local function tick()
                        if type(job.spliceStarted) ~= "number" or type(job.spliceClock) ~= "function" then
                            return
                        end
                        local now = job.spliceClock()
                        if type(now) == "number" and (now - job.spliceStarted) >= (job.spliceBudget or JustLevelFilter.FRAME_BUDGET_MS or 4) then
                            coroutine.yield()
                        end
                    end
                    local woven = JustLevelFilter.SpliceQuestChains(
                        job.splicePath, job.optional or {}, job.origin, currentTravel, 4, nil, tick
                    )
                    -- An unlearned flight path joins the route when the extra walk is short.
                    -- Known paths stay out; those are cached once a flight master is opened.
                    -- Masters you are already standing on join even when Travel's
                    -- world yards still disagree with the map pin (Sepulcher).
                    if JustLevelFlights and JustLevelFlights.Detours then
                        local detours = JustLevelFlights.Detours(
                            job.faction, job.class, job.origin, woven,
                            job.playerLevel, job.levelsAbove
                        )
                        if #detours > 0 then
                            local atFeet = JustLevelFlights.AtFeet and JustLevelFlights.AtFeet(job.origin, detours) or {}
                            if #atFeet > 0 then
                                woven = JustLevelFilter.SpliceDetours(
                                    woven, atFeet, job.origin, currentTravel, math.huge, tick
                                )
                                local taken = {}
                                for i = 1, #atFeet do
                                    taken[atFeet[i]] = true
                                end
                                local rest = {}
                                for i = 1, #detours do
                                    if not taken[detours[i]] then
                                        rest[#rest + 1] = detours[i]
                                    end
                                end
                                detours = rest
                            end
                            if #detours > 0 then
                                woven = JustLevelFilter.SpliceDetours(
                                    woven, detours, job.origin, currentTravel, JustLevelFlights.DETOUR_SECONDS, tick
                                )
                            end
                        end
                    end
                    -- A giver you are standing on stays on the route even when
                    -- the weave's travel time puts that pickup past the cap.
                    woven = JustLevelFilter.WithNearDungeonPickups(
                        woven, job.optional, JustLevelFilter.NEAR_YARDS
                    )
                    job.splicePath = woven
                end)
            end
            job.weaveTravel = travel
            job.spliceClock = clock
            job.spliceBudget = budget
            job.spliceStarted = sliceStarted
            local ok, err = coroutine.resume(job.spliceCo)
            if not ok then
                routeJob = nil
                error(err)
            end
            if coroutine.status(job.spliceCo) ~= "dead" then
                ordered = job.splicePath or ordered
                done = false
                job.weaveNote = "weaving pickups"
            else
                ordered = job.splicePath or ordered
                job.spliced = true
                job.weaveNote = nil
            end
        end
    end
    -- Later inject slices rerun the beam, so keep the woven path.
    if job.spliced and type(job.splicePath) == "table" then
        ordered = job.splicePath
    end
    -- Leftover shared-mob stubs are fleshed after the scan coroutine has
    -- died. That work yields on its own coroutine so a clocked score slice
    -- cannot yield on the Rebuild / C_Timer stack.
    if done and job.spliced and not job.injectsReady then
        if #(job.injectStubs or {}) == 0 or type(job.fleshInjectPlan) ~= "function" then
            job.injectsReady = true
        elseif not job.injectCo and sliceSpent() then
            done = false
            job.weaveNote = "placing pickups"
        else
            if not job.injectCo then
                job.injectCo = coroutine.create(function()
                    local function tick()
                        if type(job.started) ~= "number" or type(job.clock) ~= "function" then
                            return
                        end
                        if JustLevelFilter.SliceLoadOver and JustLevelFilter.SliceLoadOver() then
                            coroutine.yield()
                            if JustLevelFilter.ResetSliceLoad then
                                JustLevelFilter.ResetSliceLoad()
                            end
                        end
                        local now = job.clock()
                        if type(now) == "number" and (now - job.started) >= (job.budget or JustLevelFilter.FRAME_BUDGET_MS or 4) then
                            coroutine.yield()
                            if JustLevelFilter.ResetSliceLoad then
                                JustLevelFilter.ResetSliceLoad()
                            end
                        end
                    end
                    job.injectTick = tick
                    local fleshed = job.injectFleshedPlans
                    if type(fleshed) ~= "table" then
                        fleshed = {}
                        job.injectFleshedPlans = fleshed
                    end
                    local routeNpcs = JustLevelFilter.RouteSharedMobNpcSet(job.splicePath or {}, job.far)
                    if next(routeNpcs) then
                        for si = 1, #(job.injectStubs or {}) do
                            local stub = job.injectStubs[si]
                            tick()
                            if stub and JustLevelFilter.NpcSetsOverlap(routeNpcs, JustLevelData.QuestKillNpcIds(stub.questId)) then
                                local pid = tonumber(stub.questId) or 0
                                if pid > 0 and fleshed[pid] == nil then
                                    fleshed[pid] = job.fleshInjectPlan(stub) or false
                                end
                            end
                            tick()
                        end
                    end
                    job.injectTick = nil
                end)
            end
            local ok, err = coroutine.resume(job.injectCo)
            if not ok then
                routeJob = nil
                error(err)
            end
            if coroutine.status(job.injectCo) ~= "dead" then
                done = false
                job.weaveNote = "placing pickups"
            else
                job.injectsReady = true
                job.weaveNote = nil
            end
        end
    end
    if done then
        routeJob = nil
    end
    local steps = {}
    local activate = job.activate or {}
    for i = 1, #activate do
        steps[#steps + 1] = activate[i]
    end
    for i = 1, #ordered do
        steps[#steps + 1] = ordered[i]
    end
    local far = job.far or {}
    for i = 1, #far do
        steps[#steps + 1] = far[i]
    end
    -- Shared-mob kills fold into one stop; off-route pickups inject before
    -- the camp; reorder keeps gathered pickups ahead of the field.
    steps = JustLevelFilter.MergeSharedMobKills(steps, job.skip)
    local function planOnRoute(id)
        for si = 1, #ordered do
            if tonumber(ordered[si] and ordered[si].questId) == id then
                return true
            end
        end
        for si = 1, #(job.far or {}) do
            local far = job.far[si]
            if tonumber(far and far.questId) == id then
                return true
            end
        end
        return false
    end
    local injectPlans = {}
    for pi = 1, #(job.optional or {}) do
        injectPlans[#injectPlans + 1] = job.optional[pi]
    end
    for pi = 1, #(job.far or {}) do
        injectPlans[#injectPlans + 1] = job.far[pi]
    end
    local routeNpcs = JustLevelFilter.RouteSharedMobNpcSet(ordered, job.far)
    if next(routeNpcs) then
        local fleshed = job.injectFleshedPlans
        if type(fleshed) == "table" then
            for si = 1, #(job.injectStubs or {}) do
                local stub = job.injectStubs[si]
                if stub and JustLevelFilter.NpcSetsOverlap(routeNpcs, JustLevelData.QuestKillNpcIds(stub.questId)) then
                    local pid = tonumber(stub.questId) or 0
                    local plan = fleshed[pid]
                    if plan and plan ~= false then
                        injectPlans[#injectPlans + 1] = plan
                    end
                end
            end
        end
    end
    steps = JustLevelFilter.InjectSharedMobPickups(steps, injectPlans, planOnRoute, job.skip)
    steps = JustLevelFilter.PreferSharedMobPickups(steps)
    local held = job.held or {}
    for i = 1, #held do
        steps[#steps + 1] = held[i]
    end
    steps = JustLevelFilter.WithSkipped(steps, job.skip)
    local note
    local farCount = #(job.far or {})
    if not done then
        note = "Scoring the best path."
    elseif (job.mandatoryCount or 0) == 0 and #ordered == 0 and farCount == 0 and #held == 0 and #activate == 0 then
        note = "No quests in this level range."
    elseif (job.mandatoryCount or 0) == 0 then
        note = "Closest quests you can still pick up."
    else
        note = JustLevelFilter.RouteNote(job.routeStrategy)
    end
    local meta = metaFor(job.guide, nil, note, job.playerLevel)
    if not done then
        meta.routing = true
        if job.weaveNote then
            -- Leave the list on screen while pickups are woven in.
            meta.scanning = true
            meta.scanNote = job.weaveNote
        end
    elseif job.scoreFar then
        meta.scoredFar = true
    end
    JustLevelData.RememberDebug(job, done)
    return finishGuide(job.cacheKey, steps, meta)
end

-- The last slice, kept after the job is cleared so the debug line can still
-- name the beam that just finished.
function JustLevelData.RememberDebug(job, done)
    if type(job) ~= "table" then
        JustLevelData.routeDebug = nil
        return
    end
    local solver = job.solver
    local best
    local width, filled, fillCount, nodes, beamCount
    if type(solver) == "table" then
        best = solver.best
        if not best and type(solver.beam) == "table" then
            best = solver.beam[1]
        end
        width = solver.width
        if type(solver.fillAt) == "number" and type(solver.fills) == "table" then
            local prefilled = solver.prefilled or 0
            filled = prefilled + math.max(0, solver.fillAt - 1)
            fillCount = prefilled + #solver.fills
        end
        if type(solver.nodes) == "table" then
            nodes = #solver.nodes
        end
        if type(solver.beam) == "table" then
            beamCount = #solver.beam
        end
    end
    local phase = job.phase
    if type(solver) == "table" and type(solver.phase) == "string" then
        phase = solver.phase
    end
    if job.phase == "scan" and type(job.scanNote) == "string" and job.scanNote ~= "" then
        phase = job.scanNote
    end
    if type(job.weaveNote) == "string" and job.weaveNote ~= "" then
        phase = job.weaveNote
    end
    JustLevelData.routeDebug = {
        guide = job.guide,
        phase = phase,
        routing = not done,
        beamWidth = width,
        bestCost = best and best.cost,
        filled = filled,
        fillCount = fillCount,
        nodes = nodes,
        beamCount = beamCount,
        playerLevel = job.playerLevel,
        scoreFar = job.scoreFar and true or false,
        routeStrategy = job.routeStrategy,
    }
end

function JustLevelData.DebugState()
    local src = JustLevelData.routeDebug
    if type(src) ~= "table" then
        return nil
    end
    return {
        guide = src.guide,
        phase = src.phase,
        routing = src.routing,
        beamWidth = src.beamWidth,
        bestCost = src.bestCost,
        filled = src.filled,
        fillCount = src.fillCount,
        nodes = src.nodes,
        beamCount = src.beamCount,
        playerLevel = src.playerLevel,
        scoreFar = src.scoreFar and true or false,
        routeStrategy = src.routeStrategy,
    }
end

-- The scan has not finished. Keep the list already on screen.
local function scanPreview(job)
    local meta = metaFor(job.guide, nil, "Scoring the best path.", job.playerLevel)
    meta.routing = true
    meta.scanning = true
    meta.scanNote = job.scanNote
    return {}, meta
end

-- Resume a queued route calculation. One slice of the quest scan, then the
-- beam. A slice that already used the frame budget does not start the beam.
local function continueRoute(job, sliceAt)
    if type(job) ~= "table" then
        return {}, nil
    end
    local budget, clock
    if type(debugprofilestop) == "function" and C_Timer and C_Timer.After then
        budget = JustLevelFilter.SLICE_BUDGET_MS
        clock = debugprofilestop
    end
    local shareStarted = clock and (sliceAt or clock()) or nil
    job.budget = budget
    job.clock = clock
    job.started = shareStarted
    if JustLevelFilter.ResetSliceLoad then
        JustLevelFilter.ResetSliceLoad()
    end
    if job.phase == "scan" and type(job.co) == "thread" then
        if coroutine.status(job.co) == "dead" then
            routeJob = nil
            JustLevelData.RememberDebug(job, true)
            return finishGuide(job.cacheKey, {}, metaFor(job.guide, nil, "No quests in this level range.", job.playerLevel))
        end
        -- Only defer cold Questie decodes on clocked resumes (live client).
        JustLevelData.coldSpawnDeferActive = type(job.started) == "number"
        local ok, err = coroutine.resume(job.co)
        JustLevelData.coldSpawnDeferActive = false
        if not ok then
            routeJob = nil
            error(err)
        end
        -- A dungeon guide finishes in the scan coroutine (no beam). Publish
        -- the built list once keep/pickups/addNpc have yielded enough.
        if job.phase == "dungeon-done" then
            local steps, meta = job.builtSteps, job.builtMeta
            local key = job.cacheKey
            routeJob = nil
            JustLevelData.RememberDebug(job, true)
            return finishGuide(key, steps, meta)
        end
        if job.phase ~= "score" then
            JustLevelData.RememberDebug(job, false)
            return scanPreview(job)
        end
        -- Matrix shares the same slice clock. Don't start it on a spent frame.
        if type(shareStarted) == "number" then
            local now = clock()
            if type(now) == "number" and (now - shareStarted) >= budget then
                JustLevelData.RememberDebug(job, false)
                return scanPreview(job)
            end
        end
    end
    return continueBest(job, shareStarted)
end

-- Objectives and the turn-in for one quest already in the log.
local function loggedStops(questId, name, level, ready, logIndex, origin, playerLevel)
    local stops = {}
    local function take(step)
        if type(step) ~= "table" then
            return
        end
        step.inLog = true
        step.yards = yardsApart(origin, step)
        stops[#stops + 1] = step
    end
    if not ready then
        local objectives = objectiveSteps(questId, name, level, origin, logIndex)
        for i = 1, #objectives do
            take(objectives[i])
        end
    end
    take(giverStep(questId, name, level, "turnin", origin))
    local reward = stops[#stops]
    if reward then
        reward.xp = questXp(questId, level, playerLevel)
    end
    return stops
end

-- Drop "get the flight path" rows this character already knows. The taxi map
-- caches known roosts the moment it opens; the live pane should not wait for
-- a full Build or for TAXIMAP_CLOSED.
-- Returns the kept steps, whether anything left, and the flight node ids removed.
function JustLevelData.PruneKnownFlights(steps, cache)
    if type(steps) ~= "table" then
        return steps, false, nil
    end
    if not (JustLevelFlights and JustLevelFlights.Known) then
        return steps, false, nil
    end
    local leaving = {}
    local seen = {}
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and step.kind == "flight" and not step.skipped then
            local id = tonumber(step.flightNode)
            if not id and type(step.key) == "string" then
                id = tonumber(step.key:match("^flight:(%d+)$"))
            end
            if id and id > 0 and not seen[id] then
                -- Most guide views have no flight unlocks to check.
                if type(cache) ~= "table" then
                    cache = JustLevelFlights.Saved and JustLevelFlights.Saved() or {}
                end
                seen[id] = true
                if JustLevelFlights.Known(cache, id) then
                    leaving[#leaving + 1] = id
                end
            end
        end
    end
    if not leaving[1] then
        return steps, false, nil
    end
    if not (JustLevelFilter and JustLevelFilter.DropFlightSteps) then
        return steps, false, nil
    end
    local current = steps
    local changed = false
    local droppedIds = {}
    for i = 1, #leaving do
        local id = leaving[i]
        local nextSteps, dropped = JustLevelFilter.DropFlightSteps(current, id)
        if dropped then
            current = nextSteps
            changed = true
            droppedIds[#droppedIds + 1] = id
        end
    end
    if not changed then
        return steps, false, nil
    end
    return current, true, droppedIds
end

-- False while the quest log is still empty after login or /reload.
-- An empty read is not proof that logged dungeon quests left the log.
function JustLevelData.QuestLogReady()
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
        local ok, count = pcall(C_QuestLog.GetNumQuestLogEntries)
        return ok and type(count) == "number" and count > 0
    end
    if GetNumQuestLogEntries then
        local ok, count = pcall(GetNumQuestLogEntries)
        return ok and type(count) == "number" and count > 0
    end
    return false
end

-- Drop turned-in quests and in-log rows that left the quest log. Works for
-- every guide so a dungeon or class pane does not wait on a full Build.
-- Returns the kept steps, whether anything left, and the quest ids removed.
function JustLevelData.PruneFinishedQuests(steps, inLog)
    if type(steps) ~= "table" then
        return steps, false, nil
    end
    inLog = inLog or JustLevelData.LoggedQuestIds()
    local leaving = {}
    local leaveMode = {}
    local seenLeave = {}
    for i = 1, #steps do
        local step = steps[i]
        local id = type(step) == "table" and step.questId or nil
        if type(id) == "number" and not step.skipped and not seenLeave[id] then
            local mode = nil
            if isCompleted(id) then
                mode = "all"
            elseif step.inLog and not inLog[id] then
                mode = "logged"
            end
            if mode then
                seenLeave[id] = true
                leaving[#leaving + 1] = id
                leaveMode[id] = mode
            end
        end
    end
    if not leaving[1] then
        return steps, false, nil
    end
    local current = steps
    local changed = false
    local droppedIds = {}
    for i = 1, #leaving do
        local id = leaving[i]
        local nextSteps, dropped = JustLevelFilter.DropQuestSteps(current, id, leaveMode[id])
        if dropped then
            current = nextSteps
            changed = true
            droppedIds[#droppedIds + 1] = id
        end
    end
    if not changed then
        return steps, false, nil
    end
    -- Dropping the finished pin can leave rides that belonged to that pin.
    -- Score the remaining trip now so the hub pause does not keep a ride
    -- back to the quest the player already left.
    if JustLevelData.WithTravelRide then
        current = JustLevelData.WithTravelRide(current)
    end
    return current, true, droppedIds
end

-- Put log changes on the list already showing. One new quest per call, so a
-- hub of accepts is not built in a single frame. Drops are cheap and all go
-- at once. Returns the new steps (or nil when nothing changed) and whether
-- another quest is still waiting.
function JustLevelData.PatchLog(steps, settings)
    if type(steps) ~= "table" then
        return nil, false
    end
    settings = settings or {}
    if type(settings.guide) == "string" and settings.guide ~= JustLevelGuides.DYNAMIC then
        return nil, false
    end
    local playerLevel = tonumber(settings.playerLevel)
    if not playerLevel or playerLevel <= 0 then
        playerLevel = 1
        if UnitLevel then
            local ok, level = pcall(UnitLevel, "player")
            if ok and type(level) == "number" and level > 0 then
                playerLevel = level
            end
        end
    end
    local origin = playerOrigin()
    local travel = makeTravel(origin)
    local inLog = {}
    local rows = {}
    eachLog(function(questId, info, index)
        inLog[questId] = true
        rows[#rows + 1] = { questId = questId, info = info, index = index }
    end)

    local current = steps
    local changed = false
    local pruned, didPrune = JustLevelData.PruneFinishedQuests(current)
    if didPrune then
        current = pruned
        changed = true
    end

    local function listed(questId)
        local count, stamp, hasInLog = 0, nil, false
        for i = 1, #current do
            local step = current[i]
            if type(step) == "table" and step.questId == questId and step.inLog and not step.skipped then
                hasInLog = true
                if step.clientOpen ~= nil then
                    stamp = step.clientOpen
                end
                if step.kind ~= "pickup" and step.kind ~= "turnin" and step.kind ~= "enter" then
                    count = count + 1
                end
            end
        end
        return count, stamp, hasInLog
    end

    local added = false
    local pending = false
    for i = 1, #rows do
        local row = rows[i]
        local questId = row.questId
        local info = row.info
        if isFailed(info) then
            local nextSteps, dropped = JustLevelFilter.DropQuestSteps(current, questId, "all")
            if dropped then
                current = nextSteps
                changed = true
            end
        else
            local name = questName(questId, info.title)
            local skipped = JustLevelFilter.IsSkipped({ questId = questId }, settings.skip)
            local level = questLevelOf(questId, info.level)
            local avoided = questAvoided(settings, questId, name)
                or not passesLevel(questId, level, playerLevel, settings, false)
            if skipped or avoided then
                if not skipped then
                    local nextSteps, dropped = JustLevelFilter.DropQuestSteps(current, questId, "all")
                    if dropped then
                        current = nextSteps
                        changed = true
                    end
                end
            else
                local ready = isReady(info, questId, row.index) or objectivesDone(questId)
                local count, stamp, hasInLog = listed(questId)
                local client = clientObjectives(questId)
                local clientOpen = 0
                local clientKnown = type(client) == "table"
                if clientKnown then
                    for c = 1, #client do
                        local obj = client[c]
                        if type(obj) == "table" and not obj.finished then
                            clientOpen = clientOpen + 1
                        end
                    end
                end
                local need = false
                if not hasInLog then
                    need = true
                elseif not ready and count == 0 and clientKnown and clientOpen > 0 and stamp ~= clientOpen then
                    need = true
                end
                if need then
                    if added then
                        pending = true
                        break
                    end
                    local stops = loggedStops(questId, name, level, ready, row.index, origin, playerLevel)
                    for s = 1, #stops do
                        stops[s].clientOpen = clientOpen
                    end
                    if #stops > 0 then
                        current = JustLevelFilter.SpliceLoggedQuest(current, stops, origin, travel)
                        changed = true
                        added = true
                    end
                end
            end
        end
    end
    if not changed then
        return nil, false
    end
    return current, pending
end

-- Ready quests only, nearest turn-in first. Unfinished objectives and new
-- pickups stay off this list. Quest filters do not hide a quest already in
-- the log. A later chain quest stays off until its previous quests are
-- turned in. Hung on JustLevelData so this file stays under Lua 5.1's 200 locals.
function JustLevelData.TurnInGuide(settings, playerLevel)
    settings = settings or {}
    playerLevel = tonumber(playerLevel) or 1
    local origin = playerOrigin()
    local steps = {}
    eachLog(function(questId, info, index)
        if isFailed(info) then
            return
        end
        if not (isReady(info, questId, index) or objectivesDone(questId)) then
            return
        end
        if not JustLevelData.ChainPrerequisitesMet(questId) then
            return
        end
        local name = questName(questId, info.title)
        local level = questLevelOf(questId, info.level)
        local step = giverStep(questId, name, level, "turnin", origin)
        step.inLog = true
        step.yards = yardsApart(origin, step)
        local xp = questXp(questId, level, playerLevel)
        if type(xp) == "number" and xp > 0 then
            step.xp = xp
        end
        steps[#steps + 1] = step
    end)
    table.sort(steps, function(a, b)
        local ay = tonumber(a.yards)
        local by = tonumber(b.yards)
        if ay and by and ay ~= by then
            return ay < by
        end
        if ay and not by then
            return true
        end
        if by and not ay then
            return false
        end
        return (tonumber(a.questId) or 0) < (tonumber(b.questId) or 0)
    end)
    local kept = JustLevelFilter.WithSkipped(steps, settings.skip)
    local active = 0
    for i = 1, #kept do
        if type(kept[i]) == "table" and not kept[i].skipped then
            active = active + 1
        end
    end
    local note
    if active == 0 then
        note = "No quests are ready to turn in."
    end
    local meta = metaFor(JustLevelGuides.TURNIN, nil, note, playerLevel)
    if active == 0 then
        meta.emptyTitle = "No quests ready to turn in"
    end
    return kept, meta
end

-- The prebuilt guide definition for an id, or nil for Leveling and Quest Turn In.
function JustLevelData.PrebuiltGuide(guideId)
    if type(guideId) ~= "string" or guideId == "" then
        return nil
    end
    if JustLevelGuides.Canonical then
        guideId = JustLevelGuides.Canonical(guideId)
    end
    if guideId == JustLevelGuides.DYNAMIC or guideId == JustLevelGuides.TURNIN then
        return nil
    end
    local guide = JustLevelGuides.ById(guideId)
    if type(guide) ~= "table" or guide.id ~= guideId then
        return nil
    end
    if guide.profession or guide.quests or JustLevelGuides.QUESTS[guideId]
        or (JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)) then
        return guide
    end
    return nil
end

-- Bring a built profession, class, reputation, key, attunement, or Extra
-- guide up to a new player level in place. Returns the list and whether
-- cards were added.
function JustLevelData.RelevelGuide(steps, meta, level, skip)
    if type(steps) ~= "table" or type(meta) ~= "table" or meta.waiting or meta.routing then
        return nil, false
    end
    local guide = JustLevelData.PrebuiltGuide(meta.guide)
    if not guide or (JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guide.id)) then
        return nil, false
    end
    level = tonumber(level)
    if UnitLevel then
        local ok, now = pcall(UnitLevel, "player")
        if ok and type(now) == "number" and now > (level or 0) then
            level = now
        end
    end
    local before = tonumber(meta.playerLevel) or 1
    if not level or level <= before then
        return nil, false
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    meta.playerLevel = level
    if guide.profession then
        local skill = { rank = tonumber(meta.skillRank) or 0, maxRank = tonumber(meta.skillMax) or 0 }
        local front
        for i = 1, #steps do
            local step = steps[i]
            if type(step) == "table" and not step.ride and not step.skipped then
                front = step
                break
            end
        end
        local list, note, added = JustLevelProfessions.Relevel(guide.profession, copySteps(steps), skill, faction,
            before, level, playerOrigin(), JustLevelProfessions.LandSeconds)
        if skill.maxRank > 0 and skill.maxRank < 300 then
            meta.note = note
        end
        if added then
            list = JustLevelFilter.WithSkipped(list, skip)
            for i = 1, #list do
                local step = list[i]
                if type(step) == "table" and not step.ride and not step.skipped then
                    if step ~= front then
                        list = JustLevelData.WithTravelRide(list)
                    end
                    break
                end
            end
        end
        if #list == 0 and JustLevelProfessions.WaitingHeader then
            meta.emptyTitle = JustLevelProfessions.WaitingHeader(guide.profession, skill, level)
        else
            meta.emptyTitle = nil
        end
        return list, added
    end
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not step.ride then
            local xp = questXp(step.questId, step.questLevel, level)
            if xp > 0 then
                step.xp = xp
            end
        end
    end
    if JustLevelGuides.QUESTS[guide.id] then
        if guide.early and meta.note ~= nil and meta.note == guide.early(faction, before) then
            meta.note = guide.early(faction, level)
        end
    elseif guide.level and meta.note == "Starts at level " .. guide.level .. "." and level >= guide.level then
        meta.note = meta.unlockedNote
        meta.unlockedNote = nil
    end
    if guide.lockpick and JustLevelGuides.LockpickingSkill then
        local rank, maxRank = JustLevelGuides.LockpickingSkill()
        if rank then
            meta.skillBanner = JustLevelGuides.SkillRankText(rank, maxRank)
            meta.skillRank = tonumber(rank) or 0
            meta.skillMax = tonumber(maxRank) or 0
        end
    end
    return steps, false
end

-- The skills a prebuilt guide reads. Weapon and armor skill caps rise with
-- each level and do not change any of them.
function JustLevelData.GuideSkills()
    local parts = {}
    if JustLevelProfessions and JustLevelProfessions.Scan then
        local skills = JustLevelProfessions.Scan()
        for i = 1, #skills do
            local skill = skills[i]
            parts[#parts + 1] = tostring(skill.name) .. ":" .. tostring(skill.rank) .. "/" .. tostring(skill.maxRank)
                .. (skill.active == false and "-" or "")
        end
    end
    local lock, lockMax
    if JustLevelGuides.LockpickingSkill then
        lock, lockMax = JustLevelGuides.LockpickingSkill()
    end
    parts[#parts + 1] = "lock:" .. tostring(lock) .. ((tonumber(lockMax) or 0) > 0 and "+" or "")
    if JustLevelTravel and JustLevelTravel.RidingRank then
        parts[#parts + 1] = "ride:" .. tostring(JustLevelTravel.RidingRank())
    end
    return table.concat(parts, ","), lock, lockMax
end

-- True when a skill change left everything the open prebuilt guide reads
-- as it was. A higher Lockpicking cap only updates its rank bar.
function JustLevelData.GuideSkillsUnchanged(guideId, meta)
    local guide = JustLevelData.PrebuiltGuide(guideId)
    if not guide or JustLevelData.guideSkills == nil then
        return false
    end
    local now, lock, lockMax = JustLevelData.GuideSkills()
    if now ~= JustLevelData.guideSkills then
        return false
    end
    if guide.lockpick and lock and type(meta) == "table" and meta.guide == guide.id then
        meta.skillBanner = JustLevelGuides.SkillRankText(lock, lockMax)
        meta.skillRank = tonumber(lock) or 0
        meta.skillMax = tonumber(lockMax) or 0
    end
    return true
end

function JustLevelData.Build(settings, sliceAt)
    settings = settings or {}
    JustLevelData.progressSettings = settings
    local playerLevel = 1
    if UnitLevel then
        local ok, level = pcall(UnitLevel, "player")
        if ok and type(level) == "number" and level > 0 then
            playerLevel = level
        end
    end
    settings.playerLevel = playerLevel
    local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    local guide = settings.guide or JustLevelGuides.DYNAMIC
    if JustLevelGuides.Canonical then
        guide = JustLevelGuides.Canonical(guide)
    end
    local selected = JustLevelGuides.ById(guide)
    local questGuide = (selected.quests and selected.id == guide) and selected or nil
    if type(guide) ~= "string" or selected.id ~= guide then
        guide = JustLevelGuides.DYNAMIC
        questGuide = nil
    end

    if JustLevelData.PrebuiltGuide(guide) then
        if not (routeJob and routeJob.guide == guide) then
            JustLevelData.guideSkills = JustLevelData.GuideSkills()
        end
    else
        JustLevelData.guideSkills = nil
    end
    local spot = playerOrigin()
    local skillStamp = ""
    if selected.profession and JustLevelProfessions and JustLevelProfessions.Scan then
        local skills = JustLevelProfessions.Scan()
        for i = 1, #skills do
            if skills[i].name == selected.profession then
                local rank = tonumber(skills[i].rank) or 0
                local maxRank = tonumber(skills[i].maxRank) or 0
                skillStamp = rank .. "/" .. maxRank
                break
            end
        end
    elseif selected.lockpick and JustLevelGuides.Player then
        local who = JustLevelGuides.Player()
        if type(who) == "table" and type(who.lockpicking) == "number" then
            skillStamp = tostring(who.lockpicking) .. "/" .. tostring(who.lockpickingMax or 0)
        end
        if type(who) == "table" and who.zoramStrand then
            skillStamp = (skillStamp ~= "" and skillStamp or "skill") .. "|zoram"
        end
    end
    local cacheKey, identity = guideCacheKey(settings, guide, spot, faction, skillStamp)
    local heldStamp = "|i:" .. (settings.heldStamp or JustLevelData.HeldStarterStamp())
    cacheKey = cacheKey .. heldStamp
    identity = identity .. heldStamp
    if questGuide and JustLevelGuides.GatherStamp then
        local gatherStamp = "|g:" .. JustLevelGuides.GatherStamp()
        cacheKey = cacheKey .. gatherStamp
        identity = identity .. gatherStamp
    end
    -- A score already running keeps going when only the pin changed. Standing
    -- in the keep jitters that pin. Quest and setting changes use another identity.
    if routeJob and routeJob.identity == identity then
        return continueRoute(routeJob, sliceAt)
    end
    routeJob = nil
    local cachedSteps, cachedMeta = loadGuide(cacheKey)
    if cachedSteps then
        return cachedSteps, cachedMeta
    end

    if selected.profession then
        local origin = playerOrigin()
        -- Profession guides always pick the closest viable trainer for this faction.
        local travel = JustLevelProfessions.LandSeconds
        local skills = JustLevelProfessions.Scan()
        local skill
        for i = 1, #skills do
            if skills[i].name == selected.profession then
                skill = skills[i]
                break
            end
        end
        local steps, note = JustLevelProfessions.Guide(selected.profession, skill, faction, playerLevel, origin, travel)
        local kept = JustLevelFilter.WithSkipped(steps, settings.skip)
        local meta = metaFor(selected.id, nil, note, playerLevel)
        if skill and (tonumber(skill.maxRank) or 0) > 0 then
            meta.blurb = (tonumber(skill.rank) or 0) .. " / " .. (tonumber(skill.maxRank) or 0)
        else
            meta.blurb = "Not learned"
        end
        -- The open guide shows this rank at the top. Steps stay on the same skill.
        meta.skillBanner = JustLevelGuides.SkillRankText(skill and skill.rank, skill and skill.maxRank)
        meta.skillRank = skill and tonumber(skill.rank) or 0
        meta.skillMax = skill and tonumber(skill.maxRank) or 0
        -- Crafting rank bar picks this profession's fill and flare.
        meta.skillKit = selected.profession
        if #kept == 0 and JustLevelProfessions.WaitingHeader then
            meta.emptyTitle = JustLevelProfessions.WaitingHeader(selected.profession, skill, playerLevel)
        end
        return finishGuide(cacheKey, kept, meta)
    end

    if not JustLevelData.Ready() then
        local missing, missingText = pathMissing()
        return finishGuide(cacheKey, {}, {
            guide = guide,
            title = JustLevelGuides.ById(guide).name,
            blurb = "Waiting for QuestieDB",
            waiting = true,
            playerLevel = playerLevel,
            missingPath = missing,
            missingPathText = missingText,
        })
    end

    if guide == JustLevelGuides.TURNIN then
        local steps, meta = JustLevelData.TurnInGuide(settings, playerLevel)
        return finishGuide(cacheKey, steps, meta)
    end

    if JustLevelGuides.QUESTS[guide] then
        return finishGuide(cacheKey, chainGuide(guide, faction, playerLevel, settings.skip))
    end

    local player = JustLevelGuides.Player()
    if not player.faction then
        player.faction = faction
    end
    if questGuide then
        local steps, meta = classGuideSteps(questGuide, player, playerLevel, settings.skip)
        if questGuide.lockpick then
            -- Same Lockpicking read the practice bands use, including skill-pane bonuses.
            meta.skillBanner = JustLevelGuides.SkillRankText(player.lockpicking, player.lockpickingMax)
            meta.skillRank = tonumber(player.lockpicking) or 0
            meta.skillMax = tonumber(player.lockpickingMax) or 0
        end
        return finishGuide(cacheKey, steps, meta)
    end

    local origin = playerOrigin()
    local dungeon = JustLevelGuides.DungeonById(guide)
    -- Dungeon guides share the scan coroutine so keep → addNpc can yield.
    -- Entering an instance Invalidates claim/work caches; switching guides
    -- then must not walk every available quest's spawns in one Rebuild.
    if dungeon then
        routeJob = {
            phase = "scan",
            cacheKey = cacheKey,
            identity = identity,
            guide = guide,
            playerLevel = playerLevel,
            faction = faction,
            class = player.class,
            skip = settings.skip,
            origin = origin,
            dungeon = true,
        }
        local job = routeJob
        job.co = coroutine.create(function()
            local function tick()
                -- Only yield when this resume has a frame clock. Specs (and
                -- clients without C_Timer) finish the dungeon build in one
                -- Build; work-unit caps then match the time budget and stay off.
                if type(job.started) ~= "number" or type(job.clock) ~= "function" then
                    return
                end
                if JustLevelFilter.SliceLoadOver and JustLevelFilter.SliceLoadOver() then
                    coroutine.yield()
                    if JustLevelFilter.ResetSliceLoad then
                        JustLevelFilter.ResetSliceLoad()
                    end
                end
                local now = job.clock()
                if type(now) == "number" and (now - job.started) >= (job.budget or JustLevelFilter.FRAME_BUDGET_MS or 4) then
                    coroutine.yield()
                    if JustLevelFilter.ResetSliceLoad then
                        JustLevelFilter.ResetSliceLoad()
                    end
                end
            end
            job.scanNote = "checking pickups"
            local steps, meta = buildDungeonGuide(dungeon, settings, origin, listTravel, playerLevel, tick)
            job.builtSteps = steps
            job.builtMeta = meta
            job.phase = "dungeon-done"
        end)
        return continueRoute(job, sliceAt)
    end
    -- The quest scan is one queued calculation. It yields when the frame
    -- budget is spent, and the next Build call resumes it. A newer score
    -- drops this job by replacing routeJob.
    routeJob = {
        phase = "scan",
        cacheKey = cacheKey,
        identity = identity,
        guide = guide,
        playerLevel = playerLevel,
        faction = faction,
        class = player.class,
        skip = settings.skip,
        scoreFar = settings.scoreFar and true or false,
        origin = origin,
    }
    local job = routeJob
    job.co = coroutine.create(function()
    local function tick()
        -- Only yield when this resume has a frame clock. Specs (and clients
        -- without C_Timer) finish the scan in one Build; work-unit caps then
        -- match the time budget and stay off.
        if coroutine.running() ~= job.co then
            return
        end
        if type(job.started) ~= "number" or type(job.clock) ~= "function" then
            return
        end
        -- Work-unit caps stop checking pickups from stacking many giver expands
        -- in one resume when the clock alone still lets them through.
        if JustLevelFilter.SliceLoadOver and JustLevelFilter.SliceLoadOver() then
            coroutine.yield()
            if JustLevelFilter.ResetSliceLoad then
                JustLevelFilter.ResetSliceLoad()
            end
        end
        local now = job.clock()
        if type(now) == "number" and (now - job.started) >= (job.budget or JustLevelFilter.FRAME_BUDGET_MS or 4) then
            coroutine.yield()
            if JustLevelFilter.ResetSliceLoad then
                JustLevelFilter.ResetSliceLoad()
            end
        end
    end
    job.scanNote = "reading the quest log"
    -- Flight/boat travel is built later under the scoring note. heldStarters
    -- waits until checking pickups. Both used to run cold under this note and
    -- could spend the frame before the quest-log tick loop started.
    local mandatory, stubs, held = {}, {}, {}
    local inLog = {}

    local function holdSkipped(plan)
        if type(plan) ~= "table" then
            return nil
        end
        local skip = settings.skip
        local function anySkipped()
            if JustLevelFilter.IsSkipped({ questId = plan.questId, key = plan.key }, skip) then
                return true
            end
            local need = tonumber(plan.afterQuest) or 0
            if need > 0 and JustLevelFilter.IsSkipped({ questId = need }, skip) then
                return true
            end
            if JustLevelFilter.IsSkipped(plan.start, skip) or JustLevelFilter.IsSkipped(plan.turnin, skip) then
                return true
            end
            local objectives = plan.objectives
            if type(objectives) == "table" then
                for i = 1, #objectives do
                    if JustLevelFilter.IsSkipped(objectives[i], skip) then
                        return true
                    end
                end
            end
            return false
        end
        -- A skipped quest leaves the score entirely. Pathing never sees it.
        if anySkipped() then
            local function park(step)
                if type(step) ~= "table" then
                    return
                end
                step.skipped = true
                held[#held + 1] = step
            end
            park(plan.start)
            if type(plan.objectives) == "table" then
                for i = 1, #plan.objectives do
                    park(plan.objectives[i])
                end
            end
            park(plan.turnin)
            return nil
        end
        local function keep(step)
            if type(step) ~= "table" then
                return nil
            end
            step.skipped = nil
            return step
        end
        plan.start = keep(plan.start)
        if type(plan.objectives) == "table" then
            local left = {}
            for i = 1, #plan.objectives do
                left[#left + 1] = keep(plan.objectives[i])
            end
            plan.objectives = left
        end
        plan.turnin = keep(plan.turnin)
        if plan.start or plan.turnin or (plan.objectives and plan.objectives[1]) then
            return plan
        end
        return nil
    end

    local function attachChainMeta(plan, questId)
        if type(plan) ~= "table" or not questId then
            return plan
        end
        local nextId = acceptFacts(questId).nextChain
        if type(nextId) == "number" and nextId > 0 then
            plan.nextChain = nextId
        end
        return plan
    end

    -- `onStep` yields while spawn lists and closest-place work run, so one
    -- dense log entry cannot spend the whole frame under "reading the quest log".
    local function logPlan(questId, name, level, ready, logIndex, onStep)
        local plan = {
            questId = questId,
            inLog = true,
            ready = ready and true or false,
        }
        if ready then
            plan.turnin = giverStep(questId, name, level, "turnin", origin, onStep)
        else
            plan.objectives = objectiveSteps(questId, name, level, origin, logIndex, onStep)
            plan.turnin = giverStep(questId, name, level, "turnin", origin, onStep)
        end
        eachPlanStep(plan, function(step)
            step.inLog = true
        end)
        stampXp(plan, questXp(questId, level, playerLevel))
        if type(onStep) == "function" then
            onStep()
        end
        return holdSkipped(attachChainMeta(plan, questId))
    end

    local function sameContinent(mapA, mapB)
        if not mapA or not mapB then
            return true
        end
        if mapA == mapB then
            return true
        end
        if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
            return true
        end
        local ok1, continentA = pcall(C_Map.GetWorldPosFromMapPos, mapA, CreateVector2D(0.5, 0.5))
        local ok2, continentB = pcall(C_Map.GetWorldPosFromMapPos, mapB, CreateVector2D(0.5, 0.5))
        if not ok1 or not ok2 then
            return true
        end
        return continentA == continentB
    end

    local function questDungeonIds(questId)
        local zone = questZone(questId)
        return JustLevelGuides.DungeonsForQuest(questId, zone, parentZone(zone))
    end

    -- A dungeon quest, including the chain that leads to the door, is picked
    -- up only when that instance is checked. The giver still has to be nearby.
    -- Attunements follow their own checkbox. A world quest is not gated here.
    local function pickupAllowed(questId, dungeon)
        local attuneId = JustLevelGuides.AttuneIdForQuest(questId)
        if attuneId then
            return JustLevelFilter.AllowInstancePickup({
                attuneId = attuneId,
                dungeonIds = dungeon and questDungeonIds(questId) or nil,
                attunePickups = settings.attunePickups,
                instancePickups = settings.instancePickups,
            })
        end
        if dungeon or questOnDungeonPath(questId) then
            return JustLevelFilter.AllowInstancePickup({
                dungeonIds = questDungeonIds(questId),
                instancePickups = settings.instancePickups,
            })
        end
        return true
    end

    -- bagStarters is filled when checking pickups begins (see below).
    local bagStarters
    -- `onStep` yields while the pickup giver's spawn list is read, so one
    -- available quest cannot spend the whole frame under "checking pickups".
    local function addPickup(questId, name, level, onStep)
        if bagStarters and bagStarters[questId] then
            return
        end
        local step = giverStep(questId, name, level, "pickup", origin, onStep)
        if not pickupUsable(step, origin) then
            return
        end
        local dungeon = step.dungeonPickup and true or false
        local attuneId = JustLevelGuides.AttuneIdForQuest(questId)
        if not pickupAllowed(questId, dungeon) then
            return
        end
        stubs[#stubs + 1] = {
            questId = questId,
            name = name,
            level = level,
            start = step,
            dungeon = dungeon,
            attune = attuneId and true or false,
            hop = rankHop(origin, step),
        }
        if type(onStep) == "function" then
            onStep()
        end
    end

    eachLog(function(questId, info, index)
        tick()
        inLog[questId] = true
        if isFailed(info) then
            return
        end
        local name = questName(questId, info.title)
        if questAvoided(settings, questId, name) then
            return
        end
        local level = questLevelOf(questId, info.level)
        if not passesLevel(questId, level, playerLevel, settings, false) then
            return
        end
        local plan = logPlan(questId, name, level, isReady(info, questId) or objectivesDone(questId), index, tick)
        if plan then
            mandatory[#mandatory + 1] = plan
        end
        tick()
    end)

    local ctx = acceptContext(playerLevel, inLog)
    local queued = {}
    -- A repeatable gate such as the Applejack Still stays eligible when it is
    -- the only way onto a normal follow-up. Other avoid rules still apply.
    local function prequestReachable(questId)
        questId = tonumber(questId) or 0
        if questId <= 0 or inLog[questId] or isCompleted(questId) then
            return false
        end
        if not JustLevelFilter.QuestAcceptable(acceptFacts(questId), ctx) then
            return false
        end
        local name = questName(questId)
        if questAvoided(settings, questId, name, true) then
            return false
        end
        local level = questLevelOf(questId)
        if not passesLevel(questId, level, playerLevel, settings, true, nil, true) then
            return false
        end
        local step = giverStep(questId, name, level, "pickup", origin, tick)
        return pickupUsable(step, origin)
    end
    local function offerPickup(questId, asGate)
        if type(questId) ~= "number" or queued[questId] or inLog[questId] or isCompleted(questId) then
            return
        end
        local name = questName(questId)
        local level = questLevelOf(questId)
        if asGate then
            if not prequestReachable(questId) then
                return
            end
        else
            if questAvoided(settings, questId, name) then
                return
            end
            if not passesLevel(questId, level, playerLevel, settings, true, nil, true) then
                return
            end
        end
        queued[questId] = true
        addPickup(questId, name, level, tick)
    end
    local function considerAvailable(questId)
        tick()
        if type(questId) ~= "number" or inLog[questId] or isCompleted(questId) then
            return
        end
        local facts = acceptFacts(questId)
        if JustLevelFilter.QuestAcceptable(facts, ctx) then
            offerPickup(questId, false)
            return
        end
        local instead = JustLevelFilter.PrerequisitePickups(facts, ctx, prequestReachable)
        if not instead then
            return
        end
        for i = 1, #instead do
            offerPickup(instead[i], true)
            tick()
        end
    end
    job.scanNote = "checking pickups"
    -- Bag starters belong here, not under the quest-log note and not before
    -- the scan coroutine starts (see HeldStarterStamp). Each held item asks
    -- startQuest directly so a cold GetAllIds index cannot blow this frame.
    bagStarters = heldStarters(tick)
    tick()
    local set = questieAvailable()
    local function listedByQuestie(questId)
        if type(set) ~= "table" then
            return false
        end
        questId = tonumber(questId)
        if not questId then
            return false
        end
        return set[questId] ~= nil or set[tostring(questId)] ~= nil
    end
    if set then
        local ids = {}
        for questId in pairs(set) do
            ids[#ids + 1] = questId
            tick()
        end
        for i = 1, #ids do
            considerAvailable(ids[i])
            tick()
        end
    else
        local rows = questIndex(tick)
        if rows then
            for i = 1, #rows do
                local row = rows[i]
                local level = catalogLevel(row)
                local inWindow = JustLevelFilter.InLevelWindow(level, playerLevel, settings.levelsBelow, settings.levelsAbove)
                -- A checked dungeon, and the chain that leads to the door, is
                -- kept once the required level is met. The quest level is
                -- when you run the instance. The checkbox is applied on add.
                if inWindow or questOnDungeonPath(row.id) then
                    considerAvailable(row.id)
                end
                tick()
            end
        end
    end
    -- Questie's available list hides a grey quest, a breadcrumb it has not
    -- drawn, and a chain it filed under the dungeon. Down the Scarlet Path is
    -- one of those while you are standing on Brother Anton with the monastery
    -- checked. Walk selected dungeons' outside chains instead of a cold
    -- quest.GetAllIds catalog under this note. The nearby filter still drops a
    -- giver that is not next to you.
    if set then
        local list = JustLevelGuides.DUNGEON_LIST or {}
        for i = 1, #list do
            tick()
            local dungeon = list[i]
            if JustLevelFilter.InstanceSelected(settings.instancePickups, dungeon.id) then
                local extras = dungeon.outsideQuests
                if type(extras) == "table" then
                    for j = 1, #extras do
                        local id = extras[j]
                        if not listedByQuestie(id) then
                            considerAvailable(id)
                        end
                        tick()
                    end
                end
            end
        end
    end

    local activate = {}
    local starterIds = {}
    for questId in pairs(bagStarters) do
        starterIds[#starterIds + 1] = questId
        tick()
    end
    table.sort(starterIds)
    for i = 1, #starterIds do
        tick()
        local questId = starterIds[i]
        if not inLog[questId] and not isCompleted(questId)
            and JustLevelFilter.QuestAcceptable(acceptFacts(questId), ctx) then
            local name = questName(questId)
            if not questAvoided(settings, questId, name) then
                local level = questLevelOf(questId)
                if passesLevel(questId, level, playerLevel, settings, true) then
                    local forDungeon = questIsDungeon(questId) or heldForDungeon(questId)
                    local dungeonQuest = forDungeon or questOnDungeonPath(questId)
                    if not dungeonQuest or pickupAllowed(questId, true) then
                        activate[#activate + 1] = useStarterStep(questId, name, level, bagStarters[questId], forDungeon)
                    end
                end
            end
        end
        tick()
    end

    local worldStubs, dungeonStubs = {}, {}
    for i = 1, #stubs do
        local stub = stubs[i]
        if stub.dungeon then
            dungeonStubs[#dungeonStubs + 1] = stub
        else
            worldStubs[#worldStubs + 1] = stub
        end
    end
    table.sort(worldStubs, function(a, b)
        if a.hop == b.hop then
            return (a.questId or 0) < (b.questId or 0)
        end
        return a.hop < b.hop
    end)
    job.scanNote = "placing pickups"
    local optional = {}
    for i = 1, #dungeonStubs do
        local stub = dungeonStubs[i]
        tick()
        local plan = holdSkipped(fleshPickup(stub, origin, questXp(stub.questId, stub.level, playerLevel), tick))
        if plan then
            optional[#optional + 1] = attachChainMeta(plan, stub.questId)
        end
        tick()
    end
    job.injectStubs = {}
    for i = 1, math.min(16, #worldStubs) do
        local stub = worldStubs[i]
        tick()
        local plan = holdSkipped(fleshPickup(stub, origin, questXp(stub.questId, stub.level, playerLevel), tick))
        if plan then
            optional[#optional + 1] = attachChainMeta(plan, stub.questId)
        end
        tick()
    end
    for i = 17, #worldStubs do
        job.injectStubs[#job.injectStubs + 1] = worldStubs[i]
    end
    job.fleshInjectPlan = function(stub)
        -- Score slices call this from the inject coroutine, not the dead scan
        -- thread. A missing inject tick still fleshes the stub without yielding.
        local onStep = job.injectTick
        if type(onStep) == "function" then
            onStep()
        end
        local plan = holdSkipped(fleshPickup(stub, origin, questXp(stub.questId, stub.level, playerLevel), onStep))
        if type(onStep) == "function" then
            onStep()
        end
        if plan then
            return attachChainMeta(plan, stub.questId)
        end
    end

    -- Unroll nextQuestInChain up to three turn-ins ahead so the route can
    -- keep a hub's follow-ups instead of leaving and coming back later.
    -- A follow-up is a pickup only once the player can accept it. Holding
    -- The Red Crystal does not unlock As Water Cascades.
    local known = {}
    local seedIds = {}
    local function remember(plan)
        local id = tonumber(plan and plan.questId) or 0
        if id > 0 then
            known[id] = true
            seedIds[#seedIds + 1] = id
        end
    end
    for i = 1, #mandatory do
        remember(mandatory[i])
    end
    for i = 1, #optional do
        remember(optional[i])
    end
    local function nextOf(questId)
        local nextId = acceptFacts(questId).nextChain
        if type(nextId) == "number" and nextId > 0 then
            return nextId
        end
        return nil
    end
    local function allowLookahead(questId, depth)
        tick()
        if known[questId] or inLog[questId] or isCompleted(questId) then
            return false
        end
        if not JustLevelFilter.QuestAcceptable(acceptFacts(questId), ctx) then
            return false
        end
        local level = questLevelOf(questId)
        if type(level) == "number" and level > playerLevel + 1 and not questOnDungeonPath(questId) then
            return false
        end
        if not pickupAllowed(questId, questOnDungeonPath(questId)) then
            return false
        end
        local name = questName(questId)
        if questAvoided(settings, questId, name) then
            return false
        end
        local step = giverStep(questId, name, level, "pickup", origin, tick)
        if not pickupUsable(step, origin) then
            return false
        end
        if origin and origin.map and step.map and not sameContinent(origin.map, step.map) then
            return false
        end
        if depth and depth > JustLevelFilter.LOOKAHEAD_TURNINS then
            return false
        end
        return true
    end
    local lookaheadPlans = {}
    local lookahead = JustLevelFilter.ChainLookahead(seedIds, nextOf, allowLookahead, JustLevelFilter.LOOKAHEAD_TURNINS)
    for i = 1, #lookahead do
        local row = lookahead[i]
        if row and row.id and not known[row.id] then
            tick()
            local name = questName(row.id)
            local level = questLevelOf(row.id)
            local step = giverStep(row.id, name, level, "pickup", origin, tick)
            local stub = {
                questId = row.id,
                name = name,
                level = level,
                start = step,
                dungeon = step.dungeonPickup and true or false,
                hop = rankHop(origin, step),
            }
            local plan = holdSkipped(fleshPickup(stub, origin, questXp(row.id, level, playerLevel), tick))
            if plan then
                plan.lookaheadDepth = row.depth
                plan.lookaheadFrom = row.from
                plan.afterQuest = row.from
                known[row.id] = true
                -- The follow-up is part of the search, locked until this turn-in.
                lookaheadPlans[#lookaheadPlans + 1] = attachChainMeta(plan, row.id)
            end
            tick()
        end
    end
    JustLevelFilter.MarkFollowUps(mandatory)
    JustLevelFilter.MarkFollowUps(optional)
    JustLevelFilter.MarkFollowUps(lookaheadPlans)

    local function stampPlan(plan)
        eachPlanStep(plan, function(step)
            -- Place the pin and every spawn now. The finished list measures
            -- those same points, and an object step can carry dozens of them.
            JustLevelFilter.VisitPins(step, function(pin)
                local yards = yardsApart(origin, pin)
                if pin == step then
                    if step.dungeonPickup then
                        -- The row measures with the client map. That distance decides
                        -- whether a dungeon giver is already next to you.
                        local client = clientYards(origin, step)
                        if type(client) == "number" then
                            yards = client
                        elseif type(yards) ~= "number" then
                            yards = sameMapYards(origin, step)
                        end
                    end
                    if type(yards) == "number" then
                        step.yards = yards
                    end
                end
                tick()
            end)
        end)
    end
    local measured = type(origin.wx) == "number" and type(origin.wy) == "number"
    job.scanNote = "placing pins"
    for i = 1, #mandatory do
        stampPlan(mandatory[i])
        tick()
    end
    for i = 1, #optional do
        stampPlan(optional[i])
        tick()
    end
    for i = 1, #lookaheadPlans do
        stampPlan(lookaheadPlans[i])
        tick()
    end

    tick()
    local frontier = {}
    for i = 1, #mandatory do
        frontier[i] = mandatory[i]
    end
    for i = 1, #lookaheadPlans do
        frontier[#frontier + 1] = lookaheadPlans[i]
    end
    -- A checked dungeon's givers, including the chain that leads to the door,
    -- are picked up while leveling only when you are already next to them.
    -- Brother Anton is one of those when Scarlet Monastery is selected.
    -- Opening that dungeon's guide is what walks you across the world to
    -- start the rest of the chain.
    frontier = JustLevelFilter.WithoutFarDungeonPickups(frontier, JustLevelFilter.NEAR_YARDS)
    optional = JustLevelFilter.WithoutFarDungeonPickups(optional, JustLevelFilter.NEAR_YARDS)
    local farPlans = {}
    local scoreFar = settings.scoreFar and true or false
    if measured and not scoreFar then
        local near = {}
        for i = 1, #frontier do
            local nearQuest, farQuest = JustLevelFilter.SplitQuest(frontier[i], JustLevelFilter.NEAR_YARDS)
            if nearQuest then
                near[#near + 1] = nearQuest
            end
            if farQuest then
                farPlans[#farPlans + 1] = farQuest
            end
            tick()
        end
        frontier = near
        local nearOptional = {}
        for i = 1, #optional do
            local nearQuest, farQuest = JustLevelFilter.SplitQuest(optional[i], JustLevelFilter.NEAR_YARDS)
            if nearQuest and not farQuest then
                nearOptional[#nearOptional + 1] = nearQuest
            else
                farPlans[#farPlans + 1] = optional[i]
            end
            tick()
        end
        optional = nearOptional
    end
    frontier, farPlans = JustLevelFilter.ScoreFrontier(frontier, farPlans)
    job.scanNote = scoreFar and "scoring far stops" or "scoring nearby stops"
    local travel = makeTravel(origin)
    job.travelFn = travel
    tick()
    local function cappedFrontier(quests)
        local capped = JustLevelFilter.CapScoreQuests(quests, origin, travel, JustLevelFilter.SCORE_STEPS, tick)
        local chosen = {}
        for i = 1, #capped do
            chosen[capped[i]] = true
        end
        for i = 1, #quests do
            if not chosen[quests[i]] then
                farPlans[#farPlans + 1] = quests[i]
            end
        end
        return capped
    end
    frontier = cappedFrontier(frontier)
    tick()
    local routeStrategy = JustLevelFilter.NormalizeRouteStrategy(settings.routeStrategy)
    local function cachedHop(from, to)
        return travel(from, to, true)
    end
    job.solver = JustLevelFilter.StartBestPath(frontier, origin, travel, true, tick, routeStrategy, cachedHop, settings.skip)
    job.held = held
    job.activate = activate
    job.optional = optional
    job.far = JustLevelFilter.OrderByYards(
        farPlans,
        origin,
        contextSwitchYards,
        JustLevelFilter.MapParent,
        JustLevelFilter.MapKind
    )
    job.scoreFar = scoreFar
    job.routeStrategy = routeStrategy
    job.skip = settings.skip
    job.origin = origin
    job.guide = guide
    job.playerLevel = playerLevel
    job.levelsAbove = settings.levelsAbove
    job.mandatoryCount = #mandatory
    job.faction = faction
    job.class = player.class
    job.phase = "score"
    end)
    return continueRoute(job, sliceAt)
end
