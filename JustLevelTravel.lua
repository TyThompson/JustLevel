-- Travel seconds for the route score.
-- The client map places a pin in the same world yards as the distance on the row.
-- HereBeDragons-2.0 places a pin the client does not know.
-- The number is seconds, so a known flight or an EasyFind boat can beat the walk.
-- A boat one way is not the boat back, so the cost of A to B can differ from B to A.

JustLevelTravel = JustLevelTravel or {}

-- Forever paper doll base run: 7.0 yd/s. Walk prices use the fastest ground
-- speed this character can reach, including while standing still.
JustLevelTravel.RUN_YARDS_PER_SECOND = 7
-- Aspect of the Cheetah is +30% in Forever's hunter ability text.
JustLevelTravel.CHEETAH_YARDS_PER_SECOND = 9.1
-- Travel Form and Ghost Wolf are +40% in Forever's ability text.
JustLevelTravel.FORM_YARDS_PER_SECOND = 9.8
-- Standard ground mounts are +60%. Classic Era's warhorse tooltip said so,
-- and Forever still labels those mounts Standard Ground Mount speed.
JustLevelTravel.MOUNT_YARDS_PER_SECOND = 11.2
-- Epic ground mounts are +100%. Classic Era's charger tooltip said so,
-- and Forever still labels those mounts Epic Ground Mount speed.
JustLevelTravel.EPIC_MOUNT_YARDS_PER_SECOND = 14
-- Forever skill-spell:762 is Riding. Rank 75 rides a level 40 mount.
-- Rank 150 rides a level 60 mount.
JustLevelTravel.RIDING_SKILL_ID = 762
JustLevelTravel.RIDING_MOUNT_40 = 75
JustLevelTravel.RIDING_MOUNT_60 = 150
-- Pursuit of Justice rank 1 is +8% and rank 2 is +15%. Forever's talent text
-- says the bonus does not stack with other movement speed effects, so a mount
-- stays the faster price when riding skill allows one.
JustLevelTravel.PURSUIT_RANK1_YARDS_PER_SECOND = 7.56
JustLevelTravel.PURSUIT_RANK2_YARDS_PER_SECOND = 8.05
-- Feral Swiftness rank 1 is +15% and rank 2 is +30%, and only in Cat Form.
-- Forever's talent text says the same. Rank 2 matches Aspect of the Cheetah.
JustLevelTravel.CAT_FORM_RANK1_YARDS_PER_SECOND = 8.05
JustLevelTravel.CAT_FORM_RANK2_YARDS_PER_SECOND = 9.1
-- Forever spell:768 is Cat Form. Travel Form stays the faster druid price
-- once that spell is trained.
JustLevelTravel.CAT_FORM_SPELL_ID = 768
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
-- Forever item 6948. The route spends it only when the saved trip is at
-- least five minutes shorter, counting cooldown and the walk from the bind.
JustLevelTravel.HEARTH_ITEM_ID = 6948
JustLevelTravel.HEARTH_SAVE_SECONDS = 300
-- Hearthstone's use is a 10 second cast. Astral Recall, which lands at the
-- same bind, is also a 10 second cast in Forever's shaman text.
JustLevelTravel.HEARTH_CAST_SECONDS = 10
-- A questing hub is a town or camp the current route is working from: this
-- many pickup or turn-in stops on the same map, within this many yards.
JustLevelTravel.HUB_STOPS = 3
JustLevelTravel.HUB_YARDS = 800

local worldCache = {}
-- instanceOf memo: MAP_CONTINENT is fixed at load, so the resolved continent
-- is a pure function of (map, reported). The World fast path and route
-- scoring resolve the same pair for every pin of every paint.
local instanceMemo = {}
local INSTANCE_NIL = {}
-- World result memo, keyed by the pin table itself. A pin's answer depends
-- only on the fields World reads, and pins outlive a paint, but data tables
-- are mutated in place (PlaceOf's scratch, resolver spots), so each entry
-- stores the inputs beside the result and a hit only counts while every
-- input still matches; a mutated pin recomputes instead of serving a stale
-- world position. Weak keys let collected pins drop their entry.
local worldMemo = setmetatable({}, { __mode = "k" })

local BOAT_KINDS = {
    boat = true,
    zeppelin = true,
    ferry = true,
    skyship = true,
    tram = true,
}

function JustLevelTravel.Reset()
    worldCache = {}
    instanceMemo = {}
    for key in pairs(worldMemo) do
        worldMemo[key] = nil
    end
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
    local mk = map == nil and INSTANCE_NIL or map
    local rk = reported == nil and INSTANCE_NIL or reported
    local row = instanceMemo[mk]
    local entry = row and row[rk]
    if entry then
        return entry[1]
    end
    local resolved = reported
    if JustLevelFlights and JustLevelFlights.ContinentOf then
        local known = JustLevelFlights.ContinentOf(map, reported)
        if known == 0 or known == 1 then
            resolved = known
        end
    end
    if not row then
        row = {}
        instanceMemo[mk] = row
    end
    row[rk] = { resolved }
    return resolved
end

-- Map pins are normalized coords in [0,1], so the floor-scaled x and y each
-- land in [0,1000]. Pack map, x and y into one number: 12 bits hold each
-- scaled coord and the map id shifts above them. A numeric key skips the
-- three tostring and two concat a string key pays on every World lookup,
-- which runs once per pin per paint and per route-score scan.
local function cacheKey(map, x, y)
    local xi = math.floor((x or 0) * 1000 + 0.5)
    local yi = math.floor((y or 0) * 1000 + 0.5)
    return map * 16777216 + xi * 4096 + yi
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
    local memo = worldMemo[place]
    if memo then
        if memo.fast then
            -- The stored wx/wy were numbers; equal current values still are,
            -- and the validated inputs feed the same instanceOf answer.
            if memo.wx == place.wx and memo.wy == place.wy
                and memo.map == place.map
                and memo.continent == place.continent
                and memo.instance == place.instance then
                return place.wx, place.wy, memo.si
            end
        elseif not place.wx and not place.wy
            and memo.map == place.map and memo.x == place.x and memo.y == place.y then
            -- Same map/x/y as the stored slow-path read, so the same world
            -- cache entry answers; a wx/wy that appeared since falls through.
            return memo.sx, memo.sy, memo.si
        end
    end
    if type(place) ~= "table" then
        return nil
    end
    local map = tonumber(place.map)
    if type(place.wx) == "number" and type(place.wy) == "number" then
        local si = instanceOf(map, place.continent or place.instance)
        worldMemo[place] = { fast = true, wx = place.wx, wy = place.wy, map = place.map,
            continent = place.continent, instance = place.instance, si = si }
        return place.wx, place.wy, si
    end
    local x, y = tonumber(place.x), tonumber(place.y)
    if not map or not x or not y then
        return nil
    end
    local key = cacheKey(map, x, y)
    local cached = worldCache[key]
    if cached ~= nil then
        if cached == false then
            worldMemo[place] = { fast = false, map = place.map, x = place.x, y = place.y }
            return nil
        end
        worldMemo[place] = { fast = false, map = place.map, x = place.x, y = place.y,
            sx = cached.wx, sy = cached.wy, si = cached.instance }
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
        worldMemo[place] = { fast = false, map = place.map, x = place.x, y = place.y }
        return nil
    end
    instance = instanceOf(map, instance)
    worldCache[key] = { wx = wx, wy = wy, instance = instance }
    worldMemo[place] = { fast = false, map = place.map, x = place.x, y = place.y,
        sx = wx, sy = wy, si = instance }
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

local function readableNumber(value)
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, value)
        if not allowed or not readable then
            return nil
        end
    end
    local ok, number = pcall(tonumber, value)
    if ok and type(number) == "number" then
        return number
    end
    return nil
end

local function runFallback()
    local fallback = JustLevelTravel.RUN_YARDS_PER_SECOND
    if JustLevelFilter and type(JustLevelFilter.RUN_YARDS_PER_SECOND) == "number" then
        fallback = JustLevelFilter.RUN_YARDS_PER_SECOND
    end
    return fallback
end

local function playerLevel()
    if type(UnitLevel) ~= "function" then
        return nil
    end
    local ok, level = pcall(UnitLevel, "player")
    if not ok then
        return nil
    end
    level = readableNumber(level)
    if type(level) == "number" and level > 0 then
        return level
    end
    return nil
end

local function playerClassFile()
    if type(UnitClass) ~= "function" then
        return nil
    end
    local ok, _, class = pcall(UnitClass, "player")
    if ok and type(class) == "string" and class ~= "" then
        return class:upper()
    end
    return nil
end

-- Forever C_Spell.GetSpellInfo and GetSpellIDForSpellIdentifier accept a name.
-- The fallback ids are the Forever spell records for
-- spell:5118, spell:783, spell:2645, spell:768, spell:33388, and spell:33391.
local function spellIdNamed(name, fallbackId)
    if type(name) == "string" and C_Spell then
        if type(C_Spell.GetSpellIDForSpellIdentifier) == "function" then
            local ok, id = pcall(C_Spell.GetSpellIDForSpellIdentifier, name)
            id = ok and readableNumber(id) or nil
            if id and id > 0 then
                return id
            end
        end
        if type(C_Spell.GetSpellInfo) == "function" then
            local ok, info = pcall(C_Spell.GetSpellInfo, name)
            if ok and type(info) == "table" then
                local id = readableNumber(info.spellID)
                if id and id > 0 then
                    return id
                end
            end
        end
    end
    return fallbackId
end

local function spellKnown(name, fallbackId)
    local spellId = spellIdNamed(name, fallbackId)
    if type(spellId) == "number" then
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
    end
    -- A learned spell sits in the Forever spellbook. Future spells stay hidden
    -- unless includeFutureSpells is true, so a found slot means it is trained.
    if type(name) == "string" and C_SpellBook and type(C_SpellBook.FindSpellBookSlotForSpell) == "function" then
        local ok, slot = pcall(C_SpellBook.FindSpellBookSlotForSpell, name)
        if ok and type(slot) == "number" then
            return true
        end
    end
    return false
end

local function skillRankFromInfo(info)
    if type(info) ~= "table" then
        return nil
    end
    return readableNumber(info.rank)
end

local function ridingRankFromList()
    local countFn = (C_SkillInfo and C_SkillInfo.GetNumSkillLines) or GetNumSkillLines
    if type(countFn) ~= "function" then
        return nil
    end
    local okCount, count = pcall(countFn)
    count = okCount and readableNumber(count) or nil
    if not count or count < 1 then
        return nil
    end
    for i = 1, count do
        local name, rank
        if C_SkillInfo and type(C_SkillInfo.GetSkillLineInfo) == "function" then
            local ok, info = pcall(C_SkillInfo.GetSkillLineInfo, i)
            if ok and type(info) == "table" and not info.isHeader then
                name = info.name
                rank = skillRankFromInfo(info)
            end
        elseif type(GetSkillLineInfo) == "function" then
            local ok, skillName, isHeader, _, skillRank = pcall(GetSkillLineInfo, i)
            if ok and not isHeader then
                name = skillName
                rank = readableNumber(skillRank)
            end
        end
        if name == "Riding" and type(rank) == "number" then
            return rank
        end
    end
    return nil
end

local function ridingRank()
    if C_SkillInfo and type(C_SkillInfo.GetSkillLineInfoByID) == "function" then
        local ok, info = pcall(C_SkillInfo.GetSkillLineInfoByID, JustLevelTravel.RIDING_SKILL_ID)
        local rank = ok and skillRankFromInfo(info) or nil
        if type(rank) == "number" then
            return rank
        end
    end
    local listed = ridingRankFromList()
    if type(listed) == "number" then
        return listed
    end
    if spellKnown("Journeyman Riding", 33391) then
        return JustLevelTravel.RIDING_MOUNT_60
    end
    if spellKnown("Apprentice Riding", 33388) then
        return JustLevelTravel.RIDING_MOUNT_40
    end
    return 0
end

JustLevelTravel.RidingRank = ridingRank

local function mountSpeed(rank)
    if type(rank) ~= "number" then
        return nil
    end
    if rank >= (JustLevelTravel.RIDING_MOUNT_60 or 150) then
        return JustLevelTravel.EPIC_MOUNT_YARDS_PER_SECOND
    end
    if rank >= (JustLevelTravel.RIDING_MOUNT_40 or 75) then
        return JustLevelTravel.MOUNT_YARDS_PER_SECOND
    end
    return nil
end

local function classRunSpeed(className)
    if className == "HUNTER" and spellKnown("Aspect of the Cheetah", 5118) then
        return JustLevelTravel.CHEETAH_YARDS_PER_SECOND
    end
    if className == "DRUID" and spellKnown("Travel Form", 783) then
        return JustLevelTravel.FORM_YARDS_PER_SECOND
    end
    if className == "SHAMAN" and spellKnown("Ghost Wolf", 2645) then
        return JustLevelTravel.FORM_YARDS_PER_SECOND
    end
    return nil
end

local function playerClassId()
    if type(UnitClass) ~= "function" then
        return nil
    end
    local ok, _, _, classId = pcall(UnitClass, "player")
    classId = ok and readableNumber(classId) or nil
    if classId and classId > 0 then
        return classId
    end
    return nil
end

local function spellNameOf(spellId)
    spellId = readableNumber(spellId)
    if not spellId or spellId <= 0 or not (C_Spell and type(C_Spell.GetSpellInfo) == "function") then
        return nil
    end
    local ok, info = pcall(C_Spell.GetSpellInfo, spellId)
    if ok and type(info) == "table" and type(info.name) == "string" then
        return info.name
    end
    return nil
end

-- Forever's class talent frame treats a talent as learned when
-- nodeInfo.ranksPurchased is above 0. Rank 1 is 8% and rank 2 is 15%.
local function nodeRank(node)
    if type(node) ~= "table" then
        return 0
    end
    local rank = readableNumber(node.ranksPurchased) or readableNumber(node.currentRank) or readableNumber(node.activeRank)
    if type(rank) == "number" and rank > 0 then
        return rank
    end
    return 0
end

-- Forever's class talents are trait nodes. The talent frame reads
-- C_Traits.GetNodeInfo, then the entry definition's spell name.
local function nodeTalentName(configId, node)
    if type(node) ~= "table" or not (C_Traits and C_Traits.GetEntryInfo and C_Traits.GetDefinitionInfo) then
        return nil
    end
    local entryId
    if type(node.activeEntry) == "table" then
        entryId = readableNumber(node.activeEntry.entryID)
    end
    if not entryId and type(node.entryIDs) == "table" then
        entryId = readableNumber(node.entryIDs[1])
    end
    if not entryId then
        return nil
    end
    local okEntry, entry = pcall(C_Traits.GetEntryInfo, configId, entryId)
    local definitionId = okEntry and type(entry) == "table" and readableNumber(entry.definitionID) or nil
    if not definitionId then
        return nil
    end
    local okDef, definition = pcall(C_Traits.GetDefinitionInfo, definitionId)
    if not okDef or type(definition) ~= "table" then
        return nil
    end
    if type(definition.overrideName) == "string" and definition.overrideName ~= "" then
        return definition.overrideName
    end
    return spellNameOf(definition.spellID)
end

local function talentRankOnTree(treeId, configId, talentName)
    treeId = readableNumber(treeId)
    if not treeId or type(talentName) ~= "string" or not (C_Traits and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo) then
        return 0
    end
    configId = readableNumber(configId)
    if not configId and C_Traits.GetConfigIDByTreeID then
        local okConfig, found = pcall(C_Traits.GetConfigIDByTreeID, treeId)
        configId = okConfig and readableNumber(found) or nil
    end
    if not configId then
        return 0
    end
    local okNodes, nodes = pcall(C_Traits.GetTreeNodes, treeId)
    if not okNodes or type(nodes) ~= "table" then
        return 0
    end
    local best = 0
    for i = 1, #nodes do
        local nodeId = readableNumber(nodes[i])
        if nodeId then
            local okNode, node = pcall(C_Traits.GetNodeInfo, configId, nodeId)
            if okNode and nodeTalentName(configId, node) == talentName then
                local rank = nodeRank(node)
                if rank > best then
                    best = rank
                end
            end
        end
    end
    return best
end

local function talentRankFromTalents(talentName)
    if type(talentName) ~= "string" or not (C_SpecializationInfo and type(C_SpecializationInfo.GetTalentInfo) == "function") then
        return 0
    end
    local group
    if type(C_SpecializationInfo.GetActiveSpecGroup) == "function" then
        local okGroup, groupIndex = pcall(C_SpecializationInfo.GetActiveSpecGroup)
        group = okGroup and readableNumber(groupIndex) or nil
    end
    local best = 0
    for specIndex = 1, 3 do
        for talentIndex = 1, 40 do
            local query = {
                specializationIndex = specIndex,
                talentIndex = talentIndex,
                groupIndex = group,
            }
            local ok, info = pcall(C_SpecializationInfo.GetTalentInfo, query)
            if ok and type(info) == "table" and info.name == talentName then
                local rank = readableNumber(info.rank) or 0
                if rank > best then
                    best = rank
                end
            end
        end
        -- Retail-shaped talent frames query tier and column. Forever still
        -- loads that frame, and classic trees fit in 7 tiers.
        for tier = 1, 7 do
            for column = 1, 4 do
                local query = {
                    specializationIndex = specIndex,
                    tier = tier,
                    column = column,
                    groupIndex = group,
                }
                local ok, info = pcall(C_SpecializationInfo.GetTalentInfo, query)
                if ok and type(info) == "table" and info.name == talentName then
                    local rank = readableNumber(info.rank) or 0
                    if rank > best then
                        best = rank
                    end
                end
            end
        end
    end
    return best
end

-- The active class talent config lists the trees the player is using.
-- TraitConfigType.CamelotCombat is Forever's class talent config.
local function talentRankFromActiveConfig(talentName)
    if not (C_ClassTalents and type(C_ClassTalents.GetActiveConfigID) == "function"
        and C_Traits and type(C_Traits.GetConfigInfo) == "function") then
        return 0
    end
    local okConfig, configId = pcall(C_ClassTalents.GetActiveConfigID)
    configId = okConfig and readableNumber(configId) or nil
    if not configId then
        return 0
    end
    local okInfo, info = pcall(C_Traits.GetConfigInfo, configId)
    if not okInfo or type(info) ~= "table" or type(info.treeIDs) ~= "table" then
        return 0
    end
    local best = 0
    for i = 1, #info.treeIDs do
        local rank = talentRankOnTree(info.treeIDs[i], configId, talentName)
        if rank > best then
            best = rank
        end
    end
    return best
end

-- Same trait-tree then GetTalentInfo path Pursuit of Justice already uses.
local function talentRank(talentName)
    local best = talentRankFromActiveConfig(talentName)
    if best > 0 then
        return best
    end
    if C_ClassTalents and type(C_ClassTalents.GetTraitTreeForSpec) == "function"
        and C_SpecializationInfo and type(C_SpecializationInfo.GetSpecializationInfo) == "function" then
        local classId = playerClassId()
        local specCount = 3
        if classId and type(C_SpecializationInfo.GetNumSpecializationsForClassID) == "function" then
            local okCount, count = pcall(C_SpecializationInfo.GetNumSpecializationsForClassID, classId)
            count = okCount and readableNumber(count) or nil
            if count and count > 0 then
                specCount = count
            end
        end
        for specIndex = 1, specCount do
            local okSpec, specId = pcall(C_SpecializationInfo.GetSpecializationInfo, specIndex)
            specId = okSpec and readableNumber(specId) or nil
            if specId and specId > 0 then
                local okTree, treeId = pcall(C_ClassTalents.GetTraitTreeForSpec, specId)
                local rank = okTree and talentRankOnTree(treeId, nil, talentName) or 0
                if rank > best then
                    best = rank
                end
            end
        end
    end
    if best > 0 then
        return best
    end
    return talentRankFromTalents(talentName)
end

local function pursuitRank()
    return talentRank("Pursuit of Justice")
end

local function pursuitSpeed(className)
    if className ~= "PALADIN" then
        return nil
    end
    local rank = pursuitRank()
    if rank >= 2 then
        return JustLevelTravel.PURSUIT_RANK2_YARDS_PER_SECOND
    end
    if rank >= 1 then
        return JustLevelTravel.PURSUIT_RANK1_YARDS_PER_SECOND
    end
    return nil
end

-- Cat Form is trained the same way Travel Form is. Feral Swiftness ranks
-- come from the same talent read as Pursuit of Justice. The bonus is Cat
-- Form only, so a trained Cat Form is enough to reach it; standing still
-- does not drop the walk price back to the run rate.
local function catFormSpeed(className)
    if className ~= "DRUID" then
        return nil
    end
    if not spellKnown("Cat Form", JustLevelTravel.CAT_FORM_SPELL_ID or 768) then
        return nil
    end
    local rank = talentRank("Feral Swiftness")
    if rank >= 2 then
        return JustLevelTravel.CAT_FORM_RANK2_YARDS_PER_SECOND
    end
    if rank >= 1 then
        return JustLevelTravel.CAT_FORM_RANK1_YARDS_PER_SECOND
    end
    return nil
end

local function classRunModifier(className)
    if className == "HUNTER" then
        return "Aspect of the Cheetah"
    end
    if className == "DRUID" then
        return "Travel Form"
    end
    if className == "SHAMAN" then
        return "Ghost Wolf"
    end
    return nil
end

local function considerSpeed(best, bestMod, yards, modifier)
    if type(yards) == "number" and yards > best then
        return yards, modifier
    end
    return best, bestMod
end

-- Fastest ground speed and the modifier that produces it.
-- Live GetUnitSpeed is the current pace, which is 0 while the character
-- stands still, so the score does not read it.
function JustLevelTravel.ReachableSpeed()
    local fallback = runFallback()
    local best = fallback
    local modifier = nil
    local level = playerLevel()
    local className = playerClassFile()
    if type(level) ~= "number" or level >= 40 then
        local mounted = mountSpeed(ridingRank())
        if mounted then
            best, modifier = considerSpeed(best, modifier, mounted, "Mount")
        end
    end
    -- Pursuit of Justice is a talent, so a paladin can have it past level 39.
    -- It does not stack with a mount, and a mount is already the faster price.
    local pursuit = pursuitSpeed(className)
    if pursuit then
        best, modifier = considerSpeed(best, modifier, pursuit, "Pursuit of Justice")
    end
    if type(level) == "number" and level >= 40 then
        return best, modifier
    end
    local faster = classRunSpeed(className)
    if faster then
        best, modifier = considerSpeed(best, modifier, faster, classRunModifier(className))
    end
    local cat = catFormSpeed(className)
    if cat then
        best, modifier = considerSpeed(best, modifier, cat, "Cat Form, Feral Swiftness")
    end
    return best, modifier
end

function JustLevelTravel.RunSpeed()
    local yards = JustLevelTravel.ReachableSpeed()
    return yards
end

-- Paper-doll percent of the 7 yard run, plus the modifier that reaches it.
-- A level 60 epic mount reads "Max run speed: 200% Mount". A level 39 druid
-- with Travel Form reads "Max run speed: 140% Travel Form".
function JustLevelTravel.SpeedLine()
    local yards, modifier = JustLevelTravel.ReachableSpeed()
    local base = tonumber(JustLevelTravel.RUN_YARDS_PER_SECOND) or 7
    if base <= 0 then
        base = 7
    end
    yards = tonumber(yards) or base
    local percent = math.floor((yards / base) * 100 + 0.5)
    if type(modifier) == "string" and modifier ~= "" then
        return "Max run speed: " .. tostring(percent) .. "% " .. modifier
    end
    return "Max run speed: " .. tostring(percent) .. "%"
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

-- Bind, cooldown, and the 5 minute floor sit on top of the walk/flight/boat
-- price. The inner Prepare stays the no-hearth answer so a hop from the bind
-- cannot spend the hearth a second time.
local prepareLand = JustLevelTravel.Prepare

local function hearthLive(ctx)
    if type(ctx) == "table" and type(ctx.hearth) == "table" then
        return ctx.hearth
    end
    if JustLevelHearth and JustLevelHearth.Live then
        return JustLevelHearth.Live()
    end
    return nil
end

local function nearPlace(a, b, yards)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    local dist = JustLevelTravel.Yards(a, b)
    if type(dist) == "number" then
        return dist <= yards
    end
    if a.map and b.map and a.map == b.map and type(a.x) == "number" and type(b.x) == "number" then
        local dx = a.x - b.x
        local dy = (a.y or 0) - (b.y or 0)
        return math.sqrt(dx * dx + dy * dy) * (JustLevelTravel.SAME_MAP_SCALE or 600) <= yards
    end
    return false
end

local function hearthFromHere(from, ctx)
    local origin = type(ctx) == "table" and ctx.origin or nil
    if type(origin) ~= "table" then
        return true
    end
    return from == origin or nearPlace(from, origin, 40)
end

-- Seconds to hearth, then travel from the bind. Nil when the bind is unknown,
-- the stone is missing, this hop is not the player's, or the saving is under
-- five minutes.
function JustLevelTravel.HearthSeconds(from, to, rival, ctx, land)
    ctx = type(ctx) == "table" and ctx or {}
    if ctx.skipHearth then
        return nil
    end
    local live = hearthLive(ctx)
    if type(live) ~= "table" or live.ready ~= true or type(live.bind) ~= "table" then
        return nil
    end
    if not hearthFromHere(from, ctx) then
        return nil
    end
    local bind = live.bind
    if not bind.map or type(bind.x) ~= "number" then
        return nil
    end
    if nearPlace(from, bind, 80) then
        return nil
    end
    if type(rival) ~= "number" then
        return nil
    end
    local wait = tonumber(live.cooldown) or 0
    if wait < 0 then
        wait = 0
    end
    local cast = tonumber(JustLevelTravel.HEARTH_CAST_SECONDS) or 10
    land = land or prepareLand(ctx)
    local after = land(bind, to)
    if hopShouldStop() then
        return nil
    end
    if type(after) ~= "number" then
        return nil
    end
    local total = wait + cast + after
    local floor = tonumber(JustLevelTravel.HEARTH_SAVE_SECONDS) or 300
    if (rival - total) < floor then
        return nil
    end
    return total
end

function JustLevelTravel.Prepare(ctx)
    ctx = type(ctx) == "table" and ctx or {}
    local land = prepareLand(ctx)
    return function(from, to, cachedWalkOnly)
        local best = land(from, to, cachedWalkOnly)
        if cachedWalkOnly or type(best) ~= "number" then
            return best
        end
        local hearthed = JustLevelTravel.HearthSeconds(from, to, best, ctx, land)
        if hopShouldStop() then
            return nil
        end
        return least(best, hearthed)
    end
end

function JustLevelTravel.Seconds(from, to, ctx)
    return JustLevelTravel.Prepare(ctx)(from, to)
end

-- Forever transports named in the 1.60.1 game files. Scoring still prefers
-- EasyFind edges when that addon is loaded. Guide ride steps use these when
-- EasyFind has no boat table, so a continent hop still names the dock.
-- Boarding pins are the Forever docks. World yards are those map pins on the
-- zone rectangles. Guides read this table through SuggestRides.
local function dock(map, x, y, wx, wy, continent, name)
    return { m = map, map = map, x = x, y = y, wx = wx, wy = wy, ci = continent, name = name }
end

local DOCKS = {
    ratchet = dock(1413, 0.638, 0.388, -1008.9, -3842.1, 1, "Ratchet"),
    booty = dock(1434, 0.257, 0.731, -14278.5, 580.9, 0, "Booty Bay"),
    -- Auberdine to Menethil boards the south pier. Forever's ship then runs
    -- Menethil, Southshore, and back to Auberdine. Menethil boards the north pier.
    menethil = dock(1437, 0.045, 0.567, -3710.7, -575.7, 0, "Menethil Harbor"),
    auberdineMenethil = dock(1439, 0.323, 0.441, 6407.6, 826.0, 1, "Auberdine"),
    auberdineRuttheran = dock(1439, 0.333, 0.398, 6595.4, 760.5, 1, "Auberdine"),
    ruttheran = dock(1438, 0.548, 0.972, 8532.5, 1024.4, 1, "Rut'theran Village"),
    gromgol = dock(1434, 0.312, 0.304, -12462.0, 229.9, 0, "Grom'gol"),
    orgGromgol = dock(1411, 0.505, 0.127, 1360.7, -4632.7, 1, "Orgrimmar"),
    undercity = dock(1420, 0.606, 0.589, 2063.1, 295.0, 0, "Undercity"),
    orgUndercity = dock(1411, 0.510, 0.139, 1318.4, -4659.1, 1, "Orgrimmar"),
    feathermoon = dock(1444, 0.310, 0.395, -4196.8, 3287.2, 1, "Feathermoon"),
    feralas = dock(1444, 0.435, 0.426, -4340.5, 2418.4, 1, "Feralas"),
}

local BUILTIN_RIDES = {
    { kind = "boat", faction = "Both", sec = 60, wait = 20, from = DOCKS.ratchet, to = DOCKS.booty },
    { kind = "boat", faction = "Both", sec = 60, wait = 20, from = DOCKS.booty, to = DOCKS.ratchet },
    { kind = "boat", faction = "Alliance", sec = 70, wait = 20, from = DOCKS.menethil, to = DOCKS.auberdineMenethil },
    { kind = "boat", faction = "Alliance", sec = 70, wait = 20, from = DOCKS.auberdineMenethil, to = DOCKS.menethil },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = DOCKS.gromgol, to = DOCKS.orgGromgol },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = DOCKS.orgGromgol, to = DOCKS.gromgol },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = DOCKS.undercity, to = DOCKS.orgUndercity },
    { kind = "zeppelin", faction = "Horde", sec = 70, wait = 20, from = DOCKS.orgUndercity, to = DOCKS.undercity },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = DOCKS.feathermoon, to = DOCKS.feralas },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = DOCKS.feralas, to = DOCKS.feathermoon },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = DOCKS.ruttheran, to = DOCKS.auberdineRuttheran },
    { kind = "ferry", faction = "Alliance", sec = 40, wait = 15, from = DOCKS.auberdineRuttheran, to = DOCKS.ruttheran },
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
    -- A hearth is finished once the player is standing at the bind.
    if leg.kind == "hearth" then
        return type(landYards) == "number" and landYards <= near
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

-- True when this hop should spend the hearth. `rival` is the best trip
-- without it. Used by the score and by the ride the pane shows.
function JustLevelTravel.HearthWins(from, to, rival, ctx)
    return type(JustLevelTravel.HearthSeconds(from, to, rival, ctx)) == "number"
end

-- A town or camp the current route is working from. Pickup and turn-in stops
-- on the same map, clustered around the player, are that hub.
function JustLevelTravel.QuestingHub(origin, steps)
    if type(origin) ~= "table" or type(steps) ~= "table" then
        return nil
    end
    local near = tonumber(JustLevelTravel.HUB_YARDS) or 800
    local need = tonumber(JustLevelTravel.HUB_STOPS) or 3
    local count = 0
    local name
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not step.skipped and not step.ride
            and (step.kind == "pickup" or step.kind == "turnin" or step.kind == "talk")
            and step.map and origin.map and step.map == origin.map then
            local yards = JustLevelTravel.Yards(origin, step)
            if type(yards) ~= "number" and type(origin.x) == "number" and type(step.x) == "number" then
                local dx = origin.x - step.x
                local dy = (origin.y or 0) - (step.y or 0)
                yards = math.sqrt(dx * dx + dy * dy) * (JustLevelTravel.SAME_MAP_SCALE or 600)
            end
            if type(yards) == "number" and yards <= near then
                count = count + 1
                if not name then
                    name = step.zone or step.hub or step.title
                end
            end
        end
    end
    if count < need then
        return nil
    end
    return {
        map = origin.map,
        name = name,
        stops = count,
        key = tostring(origin.map) .. ":" .. tostring(math.floor((origin.x or 0) * 20 + 0.5)),
    }
end

-- Ordered rides of the cheapest trip from origin to dest.
-- A continent hop can be a flight to the dock, then the boat or zeppelin,
-- then a flight on the far side. A hearth that saves five minutes comes
-- first. Finished rides are omitted.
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
    local landBest = best
    if not landBest and oi ~= nil and di ~= nil and oi ~= di then
        landBest = JustLevelTravel.CROSS_SECONDS
    end
    local hearthCtx = ctx
    if ctx.skipHearth then
        hearthCtx = ctx
    elseif ctx.origin == nil then
        hearthCtx = {}
        for key, value in pairs(ctx) do
            hearthCtx[key] = value
        end
        hearthCtx.origin = origin
    end
    local hearthed = JustLevelTravel.HearthSeconds(origin, dest, landBest or walk, hearthCtx)
    if type(hearthed) == "number" and (not landBest or hearthed < landBest) then
        local live = hearthLive(hearthCtx)
        local bind = live and live.bind
        if type(bind) == "table" then
            best = hearthed
            legs = {
                {
                    kind = "hearth",
                    depart = {
                        map = origin.map,
                        x = origin.x,
                        y = origin.y,
                        wx = origin.wx,
                        wy = origin.wy,
                        continent = origin.continent,
                    },
                    arrive = {
                        map = bind.map,
                        x = bind.x,
                        y = bind.y,
                        wx = bind.wx,
                        wy = bind.wy,
                        continent = bind.continent,
                        name = bind.name,
                    },
                    seconds = (tonumber(live.cooldown) or 0) + (JustLevelTravel.HEARTH_CAST_SECONDS or 10),
                    walkYards = walkYards,
                },
            }
            local restCtx = {}
            for key, value in pairs(hearthCtx) do
                restCtx[key] = value
            end
            restCtx.skipHearth = true
            restCtx.origin = bind
            local rest = JustLevelTravel.SuggestRides(bind, dest, restCtx)
            if type(rest) == "table" then
                for i = 1, #rest do
                    legs[#legs + 1] = rest[i]
                end
            end
        end
    end
    if not legs[1] then
        return nil
    end
    local save = savingsSeconds()
    if legs[1].kind ~= "hearth" then
        if type(walk) == "number" and type(best) == "number" and (walk - best) < save then
            return nil
        end
        if type(walkYards) == "number" and walkYards < (JustLevelFlights and JustLevelFlights.SAVINGS_YARDS or 800)
            and oi ~= nil and di ~= nil and oi == di then
            return nil
        end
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
