-- Named guides the leveling pane can switch to.
-- Places are uiMapID and 0-1 coordinates, the same shape Shortest Path expects.
-- Extra holds toys, then the quest chains that award a bag of 14 slots or more.

JustLevelGuides = JustLevelGuides or {}

JustLevelGuides.DYNAMIC = "dynamic"
JustLevelGuides.DUNGEON = "dungeon"
JustLevelGuides.SLEEPING_BAG = "sleepingbag"
JustLevelGuides.KNAPSACK = "knapsack"
JustLevelGuides.DISCS = "discs"
JustLevelGuides.DEMON = "demon"
JustLevelGuides.RED_BAG = "redbag"
JustLevelGuides.POST = "post"

local function levelNote(need)
    return function(_, level)
        if level < need then
            return "The chain starts at level " .. need .. "."
        end
    end
end

-- A dungeon giver is "on the way" when the detour is shorter than this.
JustLevelGuides.DETOUR_CAP_SECONDS = 8 * 60

JustLevelGuides.LIST = {
    {
        id = "dynamic",
        name = "Dynamic",
        blurb = "Maximum experience per hour",
    },
    {
        id = "dungeon",
        name = "Dungeon quests",
        blurb = "Pick up every dungeon quest in range",
    },
    {
        id = "sleepingbag",
        name = "Cozy Sleeping Bag",
        blurb = "Toy",
        section = "Extra",
        anchor = { 79008, 79007 },
        doneNote = "Sleeping Bag chain is finished.",
        early = levelNote(14),
    },
    {
        id = "knapsack",
        name = "Explorer's Knapsack",
        blurb = "14-slot bag",
        section = "Extra",
        slots = 14,
        anchor = { 624 },
        doneNote = "Explorer's Knapsack chain is finished.",
        early = levelNote(35),
    },
    {
        id = "discs",
        name = "Thawpelt Sack",
        blurb = "14-slot bag",
        section = "Extra",
        slots = 14,
        anchor = { 2278 },
        doneNote = "Thawpelt Sack chain is finished.",
        early = levelNote(40),
    },
    {
        id = "demon",
        name = "Demon Hide Sack",
        blurb = "16-slot bag",
        section = "Extra",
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
        blurb = "16-slot bag",
        section = "Extra",
        slots = 16,
        anchor = { 84135 },
        doneNote = "Red Bag chain is finished.",
        early = levelNote(55),
    },
    {
        id = "post",
        name = "Hyjal Postal Satchel",
        blurb = "18-slot bag",
        section = "Extra",
        slots = 18,
        anchor = { 93197 },
        doneNote = "Hyjal Postal Satchel chain is finished.",
        early = levelNote(56),
    },
}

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
    return JustLevelGuides.LIST[1]
end

function JustLevelGuides.Known(id)
    for i = 1, #JustLevelGuides.LIST do
        if JustLevelGuides.LIST[i].id == id then
            return true
        end
    end
    return false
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
