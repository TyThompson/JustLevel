-- Named guides the leveling pane can switch to.
-- Places are uiMapID and 0-1 coordinates, the same shape Shortest Path expects.
-- Quest ids are WoW Forever's Cozy Sleeping Bag chain.

JustLevelGuides = JustLevelGuides or {}

JustLevelGuides.DYNAMIC = "dynamic"
JustLevelGuides.DUNGEON = "dungeon"
JustLevelGuides.SLEEPING_BAG = "sleepingbag"

-- A dungeon giver is "on the way" when the detour is shorter than this.
JustLevelGuides.DETOUR_CAP_SECONDS = 8 * 60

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
        blurb = "The note, the camp, and the bag",
        group = "Chains",
    },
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
    return JustLevelGuides.LIST[1]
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

-- Rows for the guide window. Headers follow the order groups first appear.
function JustLevelGuides.Query(text)
    local needle = string.lower(text or "")
    local rows = {}
    local seen = {}
    local order = {}
    local buckets = {}
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        local group = guide.group or "Guides"
        local matched = contains(guide.name or "", needle)
            or contains(guide.blurb or "", needle)
            or contains(group, needle)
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
    for i = 1, #order do
        local group = order[i]
        rows[#rows + 1] = { kind = "header", text = group }
        local bucket = buckets[group]
        for j = 1, #bucket do
            rows[#rows + 1] = { kind = "guide", guide = bucket[j] }
        end
    end
    return rows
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
