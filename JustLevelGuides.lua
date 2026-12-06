-- Named guides the leveling pane can switch to.
-- Places are uiMapID and 0-1 coordinates, the same shape Shortest Path expects.
-- Extra holds toys and the quest chains that award a bag of 14 slots or more.
-- Professions lists the ones this character has. The rest sit in Inactive.

JustLevelGuides = JustLevelGuides or {}

JustLevelGuides.DYNAMIC = "dynamic"
JustLevelGuides.DUNGEON = "dungeon"
JustLevelGuides.SLEEPING_BAG = "sleepingbag"
JustLevelGuides.KNAPSACK = "knapsack"
JustLevelGuides.DISCS = "discs"
JustLevelGuides.DEMON = "demon"
JustLevelGuides.RED_BAG = "redbag"
JustLevelGuides.POST = "post"
-- Closed until the player opens it. The professions they have stay in Professions.
JustLevelGuides.INACTIVE_FOLDER = "Professions/Inactive"

local function levelNote(need)
    return function(_, level)
        if level < need then
            return "The chain starts at level " .. need .. "."
        end
    end
end

-- A dungeon giver is "on the way" when the detour is shorter than this.
JustLevelGuides.DETOUR_CAP_SECONDS = 8 * 60

-- Filled by the files in Dungeons/. Each record is one instance.
JustLevelGuides.DUNGEON_LIST = {}
JustLevelGuides.BY_DUNGEON = {}

JustLevelGuides.LIST = {
    {
        id = "dynamic",
        name = "Dynamic",
        blurb = "Maximum experience per hour",
        group = "Leveling",
    },
    {
        id = "dungeon",
        name = "Dungeon quests",
        blurb = "Pick up every dungeon quest in range",
        group = "Dungeons",
    },
    {
        id = "sleepingbag",
        name = "Cozy Sleeping Bag",
        blurb = "Toy. The note, the camp, and the bag",
        group = "Extra",
        anchor = { 79008, 79007 },
        doneNote = "Sleeping Bag chain is finished.",
        early = levelNote(14),
    },
    {
        id = "knapsack",
        name = "Explorer's Knapsack",
        blurb = "14-slot bag. Cortello's Riddle",
        group = "Extra",
        slots = 14,
        anchor = { 624 },
        doneNote = "Explorer's Knapsack chain is finished.",
        early = levelNote(35),
    },
    {
        id = "discs",
        name = "Thawpelt Sack",
        blurb = "14-slot bag. The Platinum Discs",
        group = "Extra",
        slots = 14,
        anchor = { 2278 },
        doneNote = "Thawpelt Sack chain is finished.",
        early = levelNote(40),
    },
    {
        id = "demon",
        name = "Demon Hide Sack",
        blurb = "16-slot bag. You Are Rakh'likh, Demon",
        group = "Extra",
        slots = 16,
        anchor = { 2783, 2784 },
        doneNote = "Demon Hide Sack chain is finished.",
        early = function(faction, level)
            local need = (faction == "Horde") and 45 or 50
            if level < need then
                return "The chain starts at level " .. need .. "."
            end
        end,
    },
    {
        id = "redbag",
        name = "Red Bag",
        blurb = "16-slot bag. Beach Bot through Red Bag Blues",
        group = "Extra",
        slots = 16,
        anchor = { 84135 },
        doneNote = "Red Bag chain is finished.",
        early = levelNote(55),
    },
    {
        id = "post",
        name = "Hyjal Postal Satchel",
        blurb = "18-slot bag. Top of the Post",
        group = "Extra",
        slots = 18,
        anchor = { 93197 },
        doneNote = "Hyjal Postal Satchel chain is finished.",
        early = levelNote(56),
    },
}

function JustLevelGuides.ProfessionId(name)
    return "prof-" .. string.lower(name or ""):gsub("%s+", "-")
end

function JustLevelGuides.DefineProfession(name)
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = {
        id = JustLevelGuides.ProfessionId(name),
        name = name,
        blurb = "Nearest trainer or book",
        group = "Professions",
        profession = name,
    }
end

local PROFESSION_NAMES = {
    "Alchemy",
    "Blacksmithing",
    "Enchanting",
    "Engineering",
    "Herbalism",
    "Leatherworking",
    "Mining",
    "Skinning",
    "Tailoring",
    "Cooking",
    "Fishing",
    "First Aid",
}
for i = 1, #PROFESSION_NAMES do
    JustLevelGuides.DefineProfession(PROFESSION_NAMES[i])
end

-- Quest ids each named guide checks for completion.
JustLevelGuides.QUESTS = {
    sleepingbag = { 79008, 79007, 79192, 79980, 79974, 79975, 79976, 80001 },
    knapsack = { 624, 625, 626 },
    discs = { 2278, 2279, 2280, 2439, 2440 },
    demon = {
        2783, 2784, 2621, 2622, 2623, 2801, 2681, 2702, 2701, 2721,
        2743, 2744, 3141, 3508, 3509, 3510, 3511, 3602, 3621, 3625,
        3626, 3627, 3628,
    },
    redbag = { 84135, 84137, 84138, 84146 },
    post = { 93197, 93406, 93269 },
}

local NOTE_ALLIANCE = 79008
local NOTE_HORDE = 79007
local STONES = 79192
local SCRAMBLE = 79980
local WET = 79974
local FIST = 79975
local PLACE = 79976
local REKINDLE = 80001

local XP = {
    [NOTE_ALLIANCE] = 1750,
    [NOTE_HORDE] = 1750,
    [STONES] = 1950,
    [SCRAMBLE] = 195,
    [WET] = 2550,
    [FIST] = 2550,
    [PLACE] = 1950,
    [REKINDLE] = 0,
}

local LEVEL = {
    [NOTE_ALLIANCE] = 22,
    [NOTE_HORDE] = 22,
    [STONES] = 24,
    [SCRAMBLE] = 24,
    [WET] = 32,
    [FIST] = 32,
    [PLACE] = 32,
    [REKINDLE] = 40,
}

local WESTFALL = { map = 1436, x = 0.371, y = 0.501, where = "Burned-Out Remains" }
local BARRENS = { map = 1413, x = 0.461, y = 0.743, where = "Burned-Out Remains" }
local CAMP = { map = 1442, x = 0.406, y = 0.524, where = "Abandoned camp" }
local MOUND = { map = 1442, x = 0.396, y = 0.499, where = "Mound of Dirt" }
local EAGLE = { map = 1432, x = 0.494, y = 0.129, where = "Carved Figurine" }
local BAG = { map = 1417, x = 0.225, y = 0.242, where = "Messenger Bag" }

local function copyPlace(place)
    return { map = place.map, x = place.x, y = place.y, where = place.where }
end

local function make(key, questId, title, detail, kind, place)
    local spot = copyPlace(place)
    spot.key = key
    spot.questId = questId
    spot.title = title
    spot.detail = detail
    spot.kind = kind
    spot.xp = XP[questId] or 0
    spot.questLevel = LEVEL[questId]
    spot.workSeconds = 30
    spot.stopKind = (kind == "pickup") and "pickup" or "turnin"
    spot.hold = false
    spot.guide = "sleepingbag"
    return spot
end

function JustLevelGuides.ById(id)
    for i = 1, #JustLevelGuides.LIST do
        if JustLevelGuides.LIST[i].id == id then
            return JustLevelGuides.LIST[i]
        end
    end
    local classGuides = JustLevelGuides.CLASS
    if classGuides then
        for i = 1, #classGuides do
            if classGuides[i].id == id then
                return classGuides[i]
            end
        end
    end
    return JustLevelGuides.LIST[1]
end

function JustLevelGuides.Note(id, faction, playerLevel, done, logged, count)
    local guide = JustLevelGuides.ById(id)
    if count == 0 then
        return guide.doneNote
    end
    if not guide.early then
        return nil
    end
    local anchors = guide.anchor
    if anchors then
        for i = 1, #anchors do
            local questId = anchors[i]
            if done[questId] or logged[questId] then
                return nil
            end
        end
    end
    return guide.early(faction, playerLevel)
end

local function knownId(id)
    if type(id) ~= "string" then
        return nil
    end
    local guide = JustLevelGuides.ById(id)
    if guide.id == id then
        return id
    end
    return nil
end

-- tabs nil means this character has never saved a tab list, so open the
-- current guide. An empty list means they closed every tab.
function JustLevelGuides.NormalizeTabs(tabs, active)
    if type(tabs) ~= "table" then
        local id = knownId(active) or JustLevelGuides.DYNAMIC
        return { id }, id
    end
    local seen = {}
    local out = {}
    for i = 1, #tabs do
        local id = knownId(tabs[i])
        if id and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    if #out == 0 then
        return {}, nil
    end
    if not seen[active] then
        active = out[1]
    end
    return out, active
end

local function contains(haystack, needle)
    if needle == "" then
        return true
    end
    if type(haystack) ~= "string" or haystack == "" then
        return false
    end
    return string.find(string.lower(haystack), needle, 1, true) ~= nil
end

-- The class a chain is written for. Nil race or faction means every one of that class.
function JustLevelGuides.Matches(guide, player)
    if not guide or not guide.class then
        return true
    end
    if type(player) ~= "table" or player.class ~= guide.class then
        return false
    end
    if guide.faction and player.faction ~= guide.faction then
        return false
    end
    if guide.races then
        local race = player.race
        if race == "Undead" then
            race = "Scourge"
        end
        local ok = false
        for i = 1, #guide.races do
            if guide.races[i] == race then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    end
    return true
end

-- A saved false stays shut. Inactive starts shut. A search opens every folder
-- that has a match so the hit is not hidden inside it.
function JustLevelGuides.FolderOpen(path, folders, searching)
    if searching then
        return true
    end
    if type(folders) == "table" and folders[path] ~= nil then
        return not not folders[path]
    end
    return path ~= JustLevelGuides.INACTIVE_FOLDER
end

-- No profession map means the skills have not been read, so every profession
-- stays in the Professions folder. A missing skill, or one marked inactive, goes below.
local function professionIsActive(guide, player)
    if not guide.profession then
        return true
    end
    local known = type(player) == "table" and player.professions
    if type(known) ~= "table" then
        return true
    end
    local skill = known[guide.profession]
    if type(skill) ~= "table" then
        return false
    end
    return skill.active ~= false
end

local function wantsInactive(needle)
    return #needle >= 4 and string.find("inactive", needle, 1, true) == 1
end

local function professionBlurb(guide, player)
    local known = type(player) == "table" and player.professions
    if type(known) ~= "table" then
        return nil
    end
    local skill = known[guide.profession]
    if type(skill) ~= "table" then
        return "Learn it"
    end
    local rank = tonumber(skill.rank) or 0
    local maxRank = tonumber(skill.maxRank) or 0
    return rank .. " / " .. maxRank
end

local function considerGuide(guide, needle, seen, order, buckets, player, done)
    if guide.attune and guide.faction and type(player) == "table" and player.faction and player.faction ~= guide.faction then
        return
    end
    if guide.class and not JustLevelGuides.Matches(guide, player) then
        return
    end
    local group = guide.group or "Guides"
    if JustLevelGuides.IsFinished(guide, player, done) then
        group = "Completed"
    end
    local matched = contains(guide.name or "", needle)
        or contains(guide.blurb or "", needle)
        or contains(guide.search or "", needle)
        or contains(group, needle)
    if not matched and guide.profession and wantsInactive(needle) and not professionIsActive(guide, player) then
        matched = true
    end
    if not matched then
        local aliases = guide.aliases
        if type(aliases) == "table" then
            for j = 1, #aliases do
                if contains(aliases[j], needle) then
                    matched = true
                    break
                end
            end
        end
    end
    if matched then
        if not seen[group] then
            seen[group] = true
            order[#order + 1] = group
            buckets[group] = {}
        end
        local bucket = buckets[group]
        bucket[#bucket + 1] = guide
    end
end

-- True when the quest log has this quest turned in.
function JustLevelGuides.QuestCompleted(questId)
    if type(questId) ~= "number" then
        return false
    end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, result = pcall(C_QuestLog.IsQuestFlaggedCompleted, questId)
        if ok then
            return result and true or false
        end
    end
    if IsQuestFlaggedCompleted then
        local ok, result = pcall(IsQuestFlaggedCompleted, questId)
        if ok then
            return result and true or false
        end
    end
    return false
end

-- Leveling, the dungeon-quest guide, then each dungeon band. Everything else
-- keeps the order it first appears. Completed is always last.
local function groupRank(name)
    if name == "Leveling" then
        return 0
    end
    if name == "Dungeons" then
        return 1
    end
    local band = string.match(name or "", "^Dungeons (%d+)%-")
    if band then
        return tonumber(band) + 1
    end
    if name == "Extra" then
        return 80
    end
    if name == "Professions" then
        return 90
    end
    if name == "Attune" then
        return 95
    end
    if name == "Completed" then
        return 1000
    end
    return 100
end

local function orderedGroups(order)
    local ranked = {}
    for i = 1, #order do
        ranked[i] = { name = order[i], rank = groupRank(order[i]), index = i }
    end
    table.sort(ranked, function(a, b)
        if a.rank ~= b.rank then
            return a.rank < b.rank
        end
        return a.index < b.index
    end)
    local names = {}
    for i = 1, #ranked do
        names[i] = ranked[i].name
    end
    return names
end

local function addFolder(rows, text, depth, path, folders, searching)
    local open = JustLevelGuides.FolderOpen(path, folders, searching)
    rows[#rows + 1] = { kind = "header", text = text, depth = depth, path = path, open = open }
    return open
end

local function addProfession(rows, guide, depth, player)
    local row = { kind = "guide", guide = guide, depth = depth }
    local blurb = professionBlurb(guide, player)
    if blurb then
        row.blurb = blurb
    end
    rows[#rows + 1] = row
end

local function addGuides(rows, bucket, depth)
    for j = 1, #bucket do
        rows[#rows + 1] = { kind = "guide", guide = bucket[j], depth = depth }
    end
end

-- Rows for the guide window. Headers are folders, in the order groups first appear.
-- player limits class chains to that character. Without one, class chains stay hidden.
-- done is a questId set or a function. Omit it to ask the quest log.
-- folders remembers which folders are open. Inactive starts closed.
-- A finished chain leaves its section and is listed under Completed.
function JustLevelGuides.Query(text, player, done, folders)
    local needle = string.lower(text or "")
    local searching = needle ~= ""
    local rows = {}
    local seen = {}
    local order = {}
    local buckets = {}
    for i = 1, #JustLevelGuides.LIST do
        considerGuide(JustLevelGuides.LIST[i], needle, seen, order, buckets, player, done)
    end
    local classGuides = JustLevelGuides.CLASS
    if classGuides and type(player) == "table" then
        for i = 1, #classGuides do
            considerGuide(classGuides[i], needle, seen, order, buckets, player, done)
        end
    end
    local groups = orderedGroups(order)
    for i = 1, #groups do
        local group = groups[i]
        local bucket = buckets[group]
        if group == "Completed" then
            -- Rendered last, after every open section.
        elseif group == "Professions" then
            local active, inactive = {}, {}
            for j = 1, #bucket do
                local guide = bucket[j]
                if guide.profession and not professionIsActive(guide, player) then
                    inactive[#inactive + 1] = guide
                else
                    active[#active + 1] = guide
                end
            end
            if addFolder(rows, group, 0, group, folders, searching) then
                for j = 1, #active do
                    addProfession(rows, active[j], 1, player)
                end
                if #inactive > 0 and addFolder(rows, "Inactive", 1, JustLevelGuides.INACTIVE_FOLDER, folders, searching) then
                    for j = 1, #inactive do
                        addProfession(rows, inactive[j], 2, player)
                    end
                end
            end
        elseif addFolder(rows, group, 0, group, folders, searching) then
            addGuides(rows, bucket, 1)
        end
    end
    local finished = buckets["Completed"]
    if finished and #finished > 0 and addFolder(rows, "Completed", 0, "Completed", folders, searching) then
        addGuides(rows, finished, 1)
    end
    return rows
end

local function normName(text)
    local value = string.lower(text or "")
    value = value:gsub("^%s+", ""):gsub("%s+$", "")
    value = value:gsub("%s+", " ")
    value = value:gsub("^the ", "")
    return value
end

-- Exact guide for a slash word: id, name, or alias. "the" is optional.
-- One-off chains, the ones in QUESTS, open from the guide window only.
function JustLevelGuides.Find(text)
    local needle = normName(text)
    if needle == "" then
        return nil
    end
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if not JustLevelGuides.QUESTS[guide.id] then
            if normName(guide.id) == needle or normName(guide.name) == needle then
                return guide
            end
            local aliases = guide.aliases
            if type(aliases) == "table" then
                for j = 1, #aliases do
                    if normName(aliases[j]) == needle then
                        return guide
                    end
                end
            end
        end
    end
    return nil
end

function JustLevelGuides.DungeonById(id)
    return JustLevelGuides.BY_DUNGEON[id]
end

-- A quest belongs to the dungeon when its zone is one of the dungeon's areas,
-- or when that zone's parent is. parentZoneId comes from Questie's ZoneDB.
function JustLevelGuides.Owns(dungeon, zoneId, parentZoneId)
    local areas = dungeon and dungeon.areaSet
    if not areas then
        return false
    end
    if zoneId and areas[zoneId] then
        return true
    end
    if parentZoneId and areas[parentZoneId] then
        return true
    end
    return false
end

local function levelBlurb(def)
    local range = tostring(def.minLevel) .. "-" .. tostring(def.maxLevel)
    if def.faction == "Horde" or def.faction == "Alliance" then
        return def.faction .. ", levels " .. range
    end
    return "Levels " .. range
end

-- Guide-window band for a dungeon, from the level you can enter.
-- 1-19, then decades through 40-49, and 50-60 for the endgame instances.
-- The files live in Dungeons/<band>/.
function JustLevelGuides.LevelBracket(minLevel)
    local level = minLevel
    if type(level) ~= "number" then
        level = 1
    end
    level = math.floor(level)
    if level < 1 then
        level = 1
    elseif level > 60 then
        level = 60
    end
    if level < 20 then
        return "1-19"
    end
    if level >= 50 then
        return "50-60"
    end
    local start = math.floor(level / 10) * 10
    return start .. "-" .. (start + 9)
end

-- Register one dungeon guide. Called from the files in Dungeons/.
-- entrances are uiMapID and 0-1 coordinates. areas are zone ids whose quests
-- belong to this instance, including Questie's alternate dungeon areas.
function JustLevelGuides.DefineDungeon(def)
    local entrances = {}
    for i = 1, #(def.entrances or {}) do
        local door = def.entrances[i]
        entrances[i] = {
            map = door.map,
            x = door.x,
            y = door.y,
            where = door.where,
        }
    end
    local areaSet = {}
    local areas = {}
    for i = 1, #(def.areas or {}) do
        local areaId = def.areas[i]
        if not areaSet[areaId] then
            areaSet[areaId] = true
            areas[#areas + 1] = areaId
        end
    end
    local record = {
        id = def.id,
        name = def.name,
        minLevel = def.minLevel,
        maxLevel = def.maxLevel,
        faction = def.faction,
        areas = areas,
        areaSet = areaSet,
        entrances = entrances,
    }
    JustLevelGuides.BY_DUNGEON[def.id] = record
    JustLevelGuides.DUNGEON_LIST[#JustLevelGuides.DUNGEON_LIST + 1] = record
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = {
        id = def.id,
        name = def.name,
        blurb = levelBlurb(def),
        group = "Dungeons " .. JustLevelGuides.LevelBracket(def.minLevel),
        aliases = def.aliases,
        dungeon = true,
    }
    return record
end

function JustLevelGuides.ClosestEntrance(dungeon, from, travel)
    local best, bestHop
    local doors = dungeon.entrances or {}
    for i = 1, #doors do
        local hop = travel(from, doors[i])
        if type(hop) ~= "number" or hop < 0 then
            hop = 2400
        end
        if not best or hop < bestHop then
            best, bestHop = doors[i], hop
        end
    end
    return best
end

function JustLevelGuides.EntranceStep(dungeon, entrance)
    local detail = "Go to the entrance"
    if entrance.where and entrance.where ~= "" then
        detail = "Enter from " .. entrance.where
    end
    return {
        key = "enter:" .. dungeon.id,
        title = dungeon.name,
        detail = detail,
        kind = "enter",
        map = entrance.map,
        x = entrance.x,
        y = entrance.y,
        questLevel = dungeon.minLevel,
        xp = 0,
        workSeconds = 30,
        stopKind = "objective",
        hold = true,
        radius = 45,
        guide = dungeon.id,
    }
end

-- Pickup steps in nearest order, then the closest entrance.
-- skip[key] drops a step until reload, the same as the other guides.
-- omitEntrance is set once the player is already inside the instance.
function JustLevelGuides.DungeonRoute(dungeon, pickups, origin, travel, skip, omitEntrance)
    local pool = {}
    for i = 1, #pickups do
        local step = pickups[i]
        if not (skip and step.key and skip[step.key]) then
            pool[#pool + 1] = step
        end
    end
    local path = JustLevelFilter.NearestPath(pool, origin, travel, #pool)
    local from = path[#path] or origin
    local entrance = JustLevelGuides.ClosestEntrance(dungeon, from, travel)
    if entrance and not omitEntrance then
        local step = JustLevelGuides.EntranceStep(dungeon, entrance)
        if not (skip and skip[step.key]) then
            path[#path + 1] = step
        end
    end
    return path
end

-- Remaining visits for the Cozy Sleeping Bag chain.
-- done[questId] is turned in. logged[questId] is in the quest log.
-- faction is "Horde" or anything else (treated as Alliance).
function JustLevelGuides.SleepingBag(faction, done, logged)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    done = done or {}
    logged = logged or {}
    local note = (faction == "Horde") and NOTE_HORDE or NOTE_ALLIANCE
    local startPlace = (faction == "Horde") and BARRENS or WESTFALL
    local otherPlace = (faction == "Horde") and WESTFALL or BARRENS
    local steps = {}

    local function add(step)
        steps[#steps + 1] = step
    end

    if not done[note] and not logged[note] then
        add(make("bag-note-start", note, "... and that note you found",
            "Accept it from the " .. startPlace.where, "pickup", startPlace))
    end

    if not done[note] then
        add(make("bag-note-end", note, "... and that note you found",
            "Turn in the note and accept Stepping Stones", "turnin", otherPlace))
    elseif not done[STONES] and not logged[STONES] then
        add(make("bag-stones-accept", STONES, "Stepping Stones",
            "Accept it from the Nailed Plank", "pickup", otherPlace))
    end

    local campNeeded = (not done[STONES]) or (not done[SCRAMBLE] and not logged[SCRAMBLE])
    local rekindleNeeded = (not done[REKINDLE]) and (done[STONES] or logged[STONES])
    if campNeeded then
        local detail = (not done[STONES]) and "Turn in Stepping Stones and accept Scramble"
            or "Accept Scramble from the Pocket Litter"
        if rekindleNeeded then
            detail = detail .. ", then rekindle the fire"
        end
        add(make("bag-camp", (not done[STONES]) and STONES or SCRAMBLE, "Stepping Stones",
            detail, (not done[STONES]) and "turnin" or "pickup", CAMP))
    elseif rekindleNeeded then
        add(make("bag-rekindle", REKINDLE, "Rekindle",
            "Rekindle the campfire", "object", CAMP))
    end

    if not done[SCRAMBLE] then
        add(make("bag-mound", SCRAMBLE, "Scramble",
            "Turn in Scramble and accept Wet Job", "turnin", MOUND))
    end

    if not done[WET] then
        add(make("bag-eagle", WET, "Wet Job",
            "Turn in Wet Job and accept Eagle's Fist", "turnin", EAGLE))
    end

    if not done[FIST] or not done[PLACE] then
        local detail
        if not done[FIST] and not done[PLACE] then
            detail = "Turn in Eagle's Fist and take the sleeping bag"
        elseif not done[PLACE] then
            detail = "Take the Cozy Sleeping Bag from the satchel"
        else
            detail = "Turn in Eagle's Fist"
        end
        add(make("bag-satchel", (not done[FIST]) and FIST or PLACE, "This Must Be the Place",
            detail, "turnin", BAG))
    end

    return steps
end

-- Capitals and starter zones, so a breadcrumb picks the trainer for this race.
local CLASS_HOME = {
    Human = { [1453] = 1, [1429] = 2 },
    Dwarf = { [1455] = 1, [1426] = 2 },
    Gnome = { [1455] = 1, [1426] = 2 },
    NightElf = { [1457] = 1, [1438] = 2 },
    Orc = { [1454] = 1, [1411] = 2 },
    Troll = { [1454] = 1, [1411] = 2 },
    Tauren = { [1456] = 1, [1412] = 2 },
    Scourge = { [1458] = 1, [1420] = 2 },
    Undead = { [1458] = 1, [1420] = 2 },
}

function JustLevelGuides.Player()
    local class, race, faction
    if UnitClass then
        local _, token = UnitClass("player")
        class = token
    end
    if UnitRace then
        local _, token = UnitRace("player")
        race = token
    end
    if UnitFactionGroup then
        faction = UnitFactionGroup("player")
    end
    local player = { class = class, race = race, faction = faction }
    if JustLevelProfessions and JustLevelProfessions.Scan and JustLevelProfessions.Index then
        if GetNumSkillLines or GetProfessions then
            player.professions = JustLevelProfessions.Index(JustLevelProfessions.Scan())
        end
    end
    return player
end

local function placeList(value)
    if type(value) ~= "table" then
        return {}
    end
    if value.map then
        return { value }
    end
    return value
end

function JustLevelGuides.PickPlace(places, faction, race)
    local list = placeList(places)
    if race == "Undead" then
        race = "Scourge"
    end
    local pool = {}
    for i = 1, #list do
        local place = list[i]
        local fac = place.fac
        local ok = place.map and true or false
        if faction == "Alliance" and fac == "H" then
            ok = false
        end
        if faction == "Horde" and fac == "A" then
            ok = false
        end
        if ok then
            pool[#pool + 1] = place
        end
    end
    if #pool == 0 then
        for i = 1, #list do
            if list[i].map then
                pool[#pool + 1] = list[i]
            end
        end
    end
    if #pool == 0 then
        return nil
    end
    local homes = race and CLASS_HOME[race]
    local best, bestRank, bestId
    for i = 1, #pool do
        local place = pool[i]
        local rank = (homes and homes[place.map]) or 9
        local id = place.npcId or 0
        if not best or rank < bestRank or (rank == bestRank and id < bestId) then
            best, bestRank, bestId = place, rank, id
        end
    end
    return best
end

local function chainIds(quest)
    if type(quest.ids) == "table" and quest.ids[1] then
        return quest.ids
    end
    return { quest.id }
end

local function flagged(set, ids)
    if type(set) ~= "table" then
        return nil
    end
    for i = 1, #ids do
        if set[ids[i]] then
            return ids[i]
        end
    end
    return nil
end

local function sameGiver(a, b)
    if not a or not b or not a.map or not b.map or a.map ~= b.map then
        return false
    end
    if a.npcId and b.npcId then
        return a.npcId == b.npcId
    end
    local dx = (a.x or 0) - (b.x or 0)
    local dy = (a.y or 0) - (b.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return dx < 0.002 and dy < 0.002
end

local function classStep(guide, quest, questId, key, title, detail, kind, place)
    local step = {
        key = guide.id .. ":" .. key,
        questId = questId,
        title = title,
        detail = detail,
        kind = kind,
        questLevel = quest.questLevel or quest.level,
        xp = 0,
        guide = guide.id,
    }
    if place and place.map then
        step.map = place.map
        step.x = place.x
        step.y = place.y
    end
    if place and place.npcId then
        step.npcId = place.npcId
    end
    if place and place.where then
        step.targets = { { npcId = place.npcId, name = place.where } }
    end
    if quest.item and (kind == "pickup" or kind == "use") then
        step.item = { id = quest.item.id, name = quest.item.name }
    end
    step.workSeconds = JustLevelFilter.WorkSeconds(kind, 1)
    if kind == "kill" or kind == "item" or kind == "use" or kind == "explore" or kind == "object" or kind == "escort" then
        step.hold = true
        step.radius = (kind == "object") and 8 or 45
        step.stopKind = "objective"
    elseif kind == "pickup" then
        step.hold = false
        step.stopKind = "pickup"
    else
        step.hold = false
        step.stopKind = "turnin"
        step.handins = { questId }
    end
    return step
end

-- Remaining steps for one class chain.
-- done[questId] is turned in. logged[questId] is in the log.
-- ready[questId] is in the log and complete.
function JustLevelGuides.ClassChain(id, player, done, logged, ready)
    local guide = JustLevelGuides.ById(id)
    if not guide or guide.id ~= id or not guide.quests then
        return {}
    end
    player = player or {}
    done = done or {}
    logged = logged or {}
    ready = ready or {}
    local steps = {}
    for q = 1, #guide.quests do
        local quest = guide.quests[q]
        local ids = chainIds(quest)
        if not flagged(done, ids) then
            local inLog = flagged(logged, ids)
            local isReady = flagged(ready, ids)
            local questId = inLog or ids[1]
            local startPlace = JustLevelGuides.PickPlace(quest.starts, player.faction, player.race)
            local endPlace = JustLevelGuides.PickPlace(quest.ends, player.faction, player.race)
            local objectives = quest.objectives or {}
            if #objectives == 0 and sameGiver(startPlace, endPlace) then
                local place = endPlace or startPlace
                local who = (place and place.where) or "the quest giver"
                local detail = quest.note or ("Talk to " .. who)
                local kind = (inLog or isReady) and "turnin" or "talk"
                steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":talk", quest.name, detail, kind, place)
            else
                if not inLog and startPlace then
                    local who = startPlace.where or "the quest giver"
                    steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":pickup", quest.name,
                        "Accept it from " .. who, "pickup", startPlace)
                end
                if not isReady then
                    local fallback = endPlace or startPlace
                    for o = 1, #objectives do
                        local obj = objectives[o]
                        local place = {
                            map = obj.map,
                            x = obj.x,
                            y = obj.y,
                            where = obj.where,
                            npcId = obj.npcId,
                        }
                        if not place.map and fallback then
                            place.map = fallback.map
                            place.x = fallback.x
                            place.y = fallback.y
                        end
                        local detail = obj.detail or obj.where or "Do the objective"
                        steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":obj:" .. o, quest.name,
                            detail, obj.kind or "kill", place)
                    end
                end
                if endPlace and (inLog or isReady or #objectives > 0 or not sameGiver(startPlace, endPlace)) then
                    local who = endPlace.where or "the quest giver"
                    local detail = (#objectives == 0 and quest.note) or ("Turn it in to " .. who)
                    steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":turnin", quest.name,
                        detail, "turnin", endPlace)
                end
            end
        end
    end
    return steps
end

-- Lowest-level chain this character has not finished.
function JustLevelGuides.NextClass(player, done)
    local rows = JustLevelGuides.Query("", player, done)
    local best
    for i = 1, #rows do
        local guide = rows[i].guide
        if guide and guide.class and guide.quests and not JustLevelGuides.IsFinished(guide, player, done) then
            if not best or guide.level < best.level then
                best = guide
            end
        end
    end
    return best and best.id
end

local function place(guide, key, questId, title, detail, kind, where, level, xp)
    local spot = copyPlace(where)
    spot.key = key
    spot.questId = questId
    spot.title = title
    spot.detail = detail
    spot.kind = kind
    spot.xp = xp or 0
    spot.questLevel = level
    spot.workSeconds = 30
    spot.guide = guide
    if kind == "kill" or kind == "item" or kind == "object" then
        spot.hold = true
        spot.radius = 45
        spot.stopKind = "objective"
    elseif kind == "pickup" then
        spot.hold = false
        spot.stopKind = "pickup"
    else
        spot.hold = false
        spot.stopKind = "turnin"
    end
    return spot
end

local function sideOf(faction)
    return (faction == "Horde") and "Horde" or "Alliance"
end

local CORT_SCROLL = { map = 1434, x = 0.295, y = 0.895, where = "Cortello's Riddle" }
local SOGGY = { map = 1435, x = 0.229, y = 0.482, where = "A Soggy Scroll" }
local MUSTY = { map = 1445, x = 0.311, y = 0.661, where = "Musty Scroll" }
local TREASURE = { map = 1425, x = 0.808, y = 0.468, where = "Cortello's Treasure" }

-- Cortello's Riddle. The scroll that starts it was picked up in southern Stranglethorn.
-- The riddle itself sends the second clue to the cave in southwest Dustwallow.
function JustLevelGuides.Knapsack(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[626] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(624) then
        add(place("knapsack", "knapsack-read", 624, "Cortello's Riddle",
            "Read the scroll in southern Stranglethorn Vale", "object", CORT_SCROLL, 43, 3600))
    end
    if not got(625) then
        add(place("knapsack", "knapsack-soggy", 624, "Cortello's Riddle",
            "Turn it in under the bridge, at A Soggy Scroll", "turnin", SOGGY, 43, 3600))
    end
    if not got(626) then
        add(place("knapsack", "knapsack-musty", 625, "Cortello's Riddle",
            "Musty Scroll, in the southwest cave of Dustwallow Marsh", "turnin", MUSTY, 43, 3600))
    end
    if not done[626] then
        add(place("knapsack", "knapsack-treasure", 626, "Cortello's Riddle",
            "Cortello's Treasure, underwater at the base of the Hinterlands falls. Take the Explorer's Knapsack",
            "turnin", TREASURE, 51, 6100))
    end
    return steps
end

local ULDAMAN = { map = 1418, x = 0.650, y = 0.430, where = "Uldaman back door" }
local MAGELLAS = { map = 1455, x = 0.699, y = 0.186, where = "High Explorer Magellas" }
local DINITA = { map = 1455, x = 0.339, y = 0.591, where = "Dinita Stonemantle" }
local TRUTHSEEKER = { map = 1456, x = 0.344, y = 0.469, where = "Sage Truthseeker" }
local BENA = { map = 1456, x = 0.466, y = 0.332, where = "Bena Winterhoof" }

-- The Platinum Discs, through the turn-in that awards the Thawpelt Sack.
function JustLevelGuides.Discs(faction, done, logged)
    faction = sideOf(faction)
    done = done or {}
    logged = logged or {}
    local follow = (faction == "Horde") and 2280 or 2279
    local voucher = (faction == "Horde") and 2440 or 2439
    if done[voucher] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(follow) then
        add(place("discs", "discs-touch", 2278, "The Platinum Discs",
            "Uldaman's back door. In the Map Chamber, touch the Discs of Norgannon, hear the Stone Watcher, then touch them again",
            "object", ULDAMAN, 47, 8200))
    end
    if not got(voucher) then
        if faction == "Horde" then
            add(place("discs", "discs-sage", 2280, "The Platinum Discs",
                "Bring the miniature discs to Sage Truthseeker", "turnin", TRUTHSEEKER, 47, 5250))
        else
            add(place("discs", "discs-magellas", 2279, "The Platinum Discs",
                "Bring the miniature discs to High Explorer Magellas", "turnin", MAGELLAS, 47, 5250))
        end
    end
    if not done[voucher] then
        if faction == "Horde" then
            add(place("discs", "discs-bena", 2440, "The Platinum Discs",
                "Turn the voucher in to Bena Winterhoof and take the Thawpelt Sack", "turnin", BENA, 47, 420))
        else
            add(place("discs", "discs-dinita", 2439, "The Platinum Discs",
                "Turn the voucher in to Dinita Stonemantle and take the Thawpelt Sack", "turnin", DINITA, 47, 420))
        end
    end
    return steps
end

local ARDALAN = { map = 1419, x = 0.676, y = 0.193, where = "Ambassador Ardalan" }
local HERO = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde" }
local RUAG = { map = 1435, x = 0.478, y = 0.549, where = "Dispatch Commander Ruag" }
local BENGOR = { map = 1435, x = 0.450, y = 0.574, where = "Bengor" }
local TALKER = { map = 1435, x = 0.639, y = 0.807, where = "Swamp Talker" }
local STONE_FIELD = { map = 1419, x = 0.500, y = 0.400, where = "Blasted Lands" }
local KIRITH = { map = 1419, x = 0.606, y = 0.324, where = "Spirit of Kirith" }
local LORAMUS = { map = 1447, x = 0.608, y = 0.664, where = "Loramus Thalipedes" }
local ARKKOROC = { map = 1447, x = 0.771, y = 0.428, where = "Lord Arkkoroc" }
local HETAERA = { map = 1447, x = 0.567, y = 0.448, where = "Hetaera" }
local AZSHARITE = { map = 1447, x = 0.520, y = 0.800, where = "Crystallized azsharite" }
local GALVAN = { map = 1434, x = 0.506, y = 0.205, where = "Galvan the Ancient" }
local GROL = { map = 1419, x = 0.426, y = 0.130, where = "Grol the Destroyer" }
local SEVINE = { map = 1419, x = 0.408, y = 0.300, where = "Lady Sevine" }
local ALLISTARJ = { map = 1419, x = 0.667, y = 0.292, where = "Archmage Allistarj" }
local RAZELIKH = { map = 1419, x = 0.470, y = 0.230, where = "Razelikh the Defiler" }

-- You Are Rakh'likh, Demon. The sack is the reward at the end of the chain.
function JustLevelGuides.Demon(faction, done, logged)
    faction = sideOf(faction)
    done = done or {}
    logged = logged or {}
    if done[3628] then
        return {}
    end
    local steps = {}
    local function add(key, questId, title, detail, kind, where, level, xp)
        steps[#steps + 1] = place("demon", key, questId, title, detail, kind, where, level, xp)
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end

    if faction == "Horde" then
        if not got(2621) then
            add("demon-grace", 2784, "Fall From Grace",
                "Speak with the Fallen Hero and take The Disgraced One", "pickup", HERO, 50, 470)
        end
        if not got(2622) then
            add("demon-ruag", 2621, "The Disgraced One",
                "Ask Dispatch Commander Ruag about the orders", "turnin", RUAG, 50, 1200)
        end
        if not got(2623) then
            add("demon-bengor", 2622, "The Missing Orders",
                "Speak with Bengor in Stonard", "turnin", BENGOR, 50, 1200)
        end
        if not done[2623] then
            add("demon-talker", 2623, "The Swamp Talker",
                "Take the orders from Swamp Talker in the eastern cave", "kill", TALKER, 55, 5650)
        end
        if not got(2681) then
            add("demon-orders", 2623, "The Swamp Talker",
                "Bring the orders to the Fallen Hero and take The Stones That Bind Us", "turnin", HERO, 55, 5650)
        end
    else
        if not got(2783) then
            add("demon-ardalan", 2783, "Petty Squabbles",
                "Accept it from Ambassador Ardalan", "pickup", ARDALAN, 57, 4500)
        end
        if not got(2681) then
            add("demon-tale", 2801, "A Tale of Sorrow",
                "Speak with the Fallen Hero and take The Stones That Bind Us", "turnin", HERO, 57, 600)
        end
    end

    if not done[2681] then
        add("demon-stones", 2681, "The Stones That Bind Us",
            "Break the stones and free 9 of Razelikh, 3 of Grol, 3 of Allistarj, and 3 of Sevine",
            "kill", STONE_FIELD, 57, 7550)
    end
    if not got(2721) then
        add("demon-heroes", 2701, "Heroes of Old",
            "Return to the Fallen Hero and speak with Corporal Thund Splithoof, then take Kirith",
            "turnin", HERO, 57, 6000)
    end
    if not got(2743) then
        add("demon-kirith", 2721, "Kirith",
            "Find the Spirit of Kirith in the cave", "turnin", KIRITH, 58, 6200)
    end
    if not got(2744) then
        add("demon-cover", 2743, "The Cover of Darkness",
            "Tell the Fallen Hero, then take The Demon Hunter", "turnin", HERO, 60, 370)
    end
    if not got(3509) then
        add("demon-loramus", 3141, "Loramus",
            "Speak with Loramus Thalipedes until he sends you to Lord Arkkoroc", "turnin", LORAMUS, 57, 600)
    end
    if not got(3510) then
        add("demon-arkkoroc", 3509, "The Name of the Beast",
            "Speak with Lord Arkkoroc", "turnin", ARKKOROC, 58, 6200)
    end
    if not done[3510] then
        add("demon-hetaera", 3510, "The Name of the Beast",
            "Kill Hetaera and bring back all three heads", "kill", HETAERA, 58, 6200)
    end
    if not got(3511) then
        add("demon-heads", 3510, "The Name of the Beast",
            "Give the heads to Lord Arkkoroc", "turnin", ARKKOROC, 58, 6200)
    end
    if not got(3602) then
        add("demon-name", 3511, "The Name of the Beast",
            "Bring the name back to Loramus and take Azsharite", "turnin", LORAMUS, 58, 3100)
    end
    if not done[3602] then
        add("demon-crystal", 3602, "Azsharite",
            "Gather 20 crystallized azsharite on the southern shore", "item", AZSHARITE, 58, 7750)
    end
    if not got(3621) then
        add("demon-crystal-back", 3602, "Azsharite",
            "Bring the azsharite to Loramus", "turnin", LORAMUS, 58, 7750)
    end
    if not got(3626) then
        add("demon-galvan", 3625, "Enchanted Azsharite Fel Weaponry",
            "Have Galvan the Ancient make a felbane weapon you can use in melee", "turnin", GALVAN, 58, 625)
    end
    if not got(3627) then
        add("demon-return", 3626, "Return to the Blasted Lands",
            "Bring the weapon back to the Fallen Hero", "turnin", HERO, 58, 1550)
    end
    if not done[3627] then
        add("demon-grol", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Grol the Destroyer", "kill", GROL, 60, 925)
        add("demon-sevine", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Lady Sevine", "kill", SEVINE, 60, 925)
        add("demon-allistarj", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Archmage Allistarj", "kill", ALLISTARJ, 60, 925)
    end
    if not got(3628) then
        add("demon-amulet", 3627, "Uniting the Shattered Amulet",
            "Bring the three amulet pieces to the Fallen Hero", "turnin", HERO, 60, 925)
    end
    if not done[3628] then
        add("demon-razelikh", 3628, "You Are Rakh'likh, Demon",
            "Kill Razelikh the Defiler at his altar. The felbane weapon weakens him", "kill", RAZELIKH, 60, 1100)
        add("demon-sack", 3628, "You Are Rakh'likh, Demon",
            "Turn in the horn and take the Demon Hide Sack", "turnin", HERO, 60, 1100)
    end
    return steps
end

local BEACH = { map = 1446, x = 0.592, y = 0.915, where = "Half-Buried Mech" }
local RIG = { map = 1446, x = 0.592, y = 0.996, where = "South Seas rig" }
local NAMI = { map = 1452, x = 0.612, y = 0.370, where = "Nami" }
local RED_BAG_SPOT = { map = 1428, x = 0.530, y = 0.242, where = "Red Bag" }

-- Beach Bot through Red Bag Blues. The bag is the reward. The later puzzle is a different chain.
function JustLevelGuides.RedBag(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[84146] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(84137) then
        add(place("redbag", "red-beach", 84135, "Beach Bot",
            "Open the Half-Buried Mech and use the Guided Buoyancy Accelerant", "object", BEACH, 60, 180))
    end
    if not got(84138) then
        add(place("redbag", "red-rig", 84137, "Mechanical Romance",
            "Swim south to the rig and take Frosty Favors", "turnin", RIG, 60, 550))
    end
    if not got(84146) then
        add(place("redbag", "red-nami", 84138, "Frosty Favors",
            "Speak with Nami in Everlook and take Red Bag Blues", "turnin", NAMI, 60, 550))
    end
    if not done[84146] then
        add(place("redbag", "red-bag", 84146, "Red Bag Blues",
            "The Red Bag is at the poacher camp. Take it once. A second click starts a harder chain",
            "turnin", RED_BAG_SPOT, 60, 725))
    end
    return steps
end

local SEBELIA = { map = 2482, x = 0.709, y = 0.515, where = "Sebelia" }
local VIZZIE = { map = 1452, x = 0.614, y = 0.388, where = "Innkeeper Vizzie" }
local YETI = { map = 1452, x = 0.660, y = 0.410, where = "Ice Thistle Yeti" }

-- Mending Communications, Unfrozen Deliveries, and Top of the Post.
function JustLevelGuides.Post(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[93269] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(93197) then
        add(place("post", "post-sebelia", 93197, "Mending Communications",
            "Accept it from innkeeper Sebelia at the Summit of Eternity", "pickup", SEBELIA, 58, 3100))
    end
    if not got(93406) then
        add(place("post", "post-vizzie", 93197, "Mending Communications",
            "Deliver the mail to Innkeeper Vizzie in Everlook and take Unfrozen Deliveries",
            "turnin", VIZZIE, 58, 3100))
    end
    if not done[93406] then
        add(place("post", "post-yeti", 93406, "Unfrozen Deliveries",
            "Kill Ice Thistle Yetis for 4 Lost Letters", "kill", YETI, 56, 4350))
    end
    if not got(93269) then
        add(place("post", "post-letters", 93406, "Unfrozen Deliveries",
            "Bring the letters to Innkeeper Vizzie and take Top of the Post", "turnin", VIZZIE, 56, 4350))
    end
    if not done[93269] then
        add(place("post", "post-satchel", 93269, "Top of the Post",
            "Deliver the letters to Sebelia and take the Hyjal Postal Satchel", "turnin", SEBELIA, 58, 625))
    end
    return steps
end

local function completionSet(done, ids)
    if type(done) == "table" then
        return done
    end
    local set = {}
    for i = 1, #(ids or {}) do
        local questId = ids[i]
        local yes
        if type(done) == "function" then
            yes = done(questId)
        else
            yes = JustLevelGuides.QuestCompleted(questId)
        end
        if yes then
            set[questId] = true
        end
    end
    return set
end

-- A chain is finished when every quest the character has to turn in is turned in.
-- Faction splits count the side this character walks, which is the same end
-- the step list uses. done is a questId set, a function, or nil to ask the log.
-- Guides without a fixed chain, such as Dynamic, stay unfinished.
function JustLevelGuides.IsFinished(guide, player, done)
    if type(guide) ~= "table" then
        return false
    end
    if type(guide.quests) == "table" and #guide.quests > 0 then
        local ids = {}
        for q = 1, #guide.quests do
            local group = chainIds(guide.quests[q])
            for i = 1, #group do
                ids[#ids + 1] = group[i]
            end
        end
        local set = completionSet(done, ids)
        for q = 1, #guide.quests do
            if not flagged(set, chainIds(guide.quests[q])) then
                return false
            end
        end
        return true
    end
    local chain = JustLevelGuides.QUESTS[guide.id]
    if not chain then
        return false
    end
    local faction = player and player.faction
    return #JustLevelGuides.Steps(guide.id, faction, completionSet(done, chain), {}) == 0
end

function JustLevelGuides.Steps(id, faction, done, logged)
    if id == JustLevelGuides.SLEEPING_BAG then
        return JustLevelGuides.SleepingBag(faction, done, logged)
    end
    if id == JustLevelGuides.KNAPSACK then
        return JustLevelGuides.Knapsack(faction, done, logged)
    end
    if id == JustLevelGuides.DISCS then
        return JustLevelGuides.Discs(faction, done, logged)
    end
    if id == JustLevelGuides.DEMON then
        return JustLevelGuides.Demon(faction, done, logged)
    end
    if id == JustLevelGuides.RED_BAG then
        return JustLevelGuides.RedBag(faction, done, logged)
    end
    if id == JustLevelGuides.POST then
        return JustLevelGuides.Post(faction, done, logged)
    end
    return {}
end
