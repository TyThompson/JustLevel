-- Cozy Sleeping Bag. The toy, from the burned remains to the bag.

local NOTE_ALLIANCE = 79008
local NOTE_HORDE = 79007
local STONES = 79192
local SCRAMBLE = 79980
local WET = 79974
local FIST = 79975
local PLACE = 79976

local XP = {
    [NOTE_ALLIANCE] = 1750,
    [NOTE_HORDE] = 1750,
    [STONES] = 1950,
    [SCRAMBLE] = 195,
    [WET] = 2550,
    [FIST] = 2550,
    [PLACE] = 1950,
}

local LEVEL = {
    [NOTE_ALLIANCE] = 22,
    [NOTE_HORDE] = 22,
    [STONES] = 24,
    [SCRAMBLE] = 24,
    [WET] = 32,
    [FIST] = 32,
    [PLACE] = 32,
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

-- Remaining visits for the Cozy Sleeping Bag chain.
-- done[questId] is turned in. logged[questId] is in the quest log.
-- faction is "Horde" or anything else (treated as Alliance).
-- This Must Be the Place awards the toy. A turned-in satchel finishes
-- the chain. A later quest in the log means the earlier hand-ins already
-- happened. Rekindle stays off this list, including when it is in the log.
function JustLevelGuides.SleepingBag(faction, done, logged)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    local noted, held = {}, {}
    if type(done) == "table" then
        for id, flag in pairs(done) do
            if flag then
                noted[id] = true
            end
        end
    end
    if type(logged) == "table" then
        for id, flag in pairs(logged) do
            if flag then
                held[id] = true
            end
        end
    end
    local note = (faction == "Horde") and NOTE_HORDE or NOTE_ALLIANCE
    local required = { note, STONES, SCRAMBLE, WET, FIST, PLACE }
    local reached = 0
    for i = 1, #required do
        local id = required[i]
        if noted[id] or held[id] then
            reached = i
        end
    end
    for i = 1, reached - 1 do
        noted[required[i]] = true
    end
    done, logged = noted, held
    if done[PLACE] then
        return {}
    end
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
    if campNeeded then
        local detail = (not done[STONES]) and "Turn in Stepping Stones and accept Scramble"
            or "Accept Scramble from the Pocket Litter"
        add(make("bag-camp", (not done[STONES]) and STONES or SCRAMBLE, "Stepping Stones",
            detail, (not done[STONES]) and "turnin" or "pickup", CAMP))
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

JustLevelGuides.DefineExtra({
    id = "sleepingbag",
    name = "Cozy Sleeping Bag",
    blurb = "Toy. The note, the camp, and the bag",
    icon = "Interface\\Icons\\INV_Misc_Bag_BigBagofEnchantments",
    item = 211527,
    anchor = { 79008, 79007 },
    doneNote = "Sleeping Bag chain is finished.",
    early = JustLevelGuides.LevelNote(14),
    quests = { 79008, 79007, 79192, 79980, 79974, 79975, 79976 },
})
