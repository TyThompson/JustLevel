-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")

local fails = 0

local function check(name, cond)
    if cond then
        io.write("ok   " .. name .. "\n")
    else
        fails = fails + 1
        io.write("FAIL " .. name .. "\n")
    end
end

check("level inside the window", JustLevelFilter.InLevelWindow(10, 12, 3, 1))
check("level on the low edge", JustLevelFilter.InLevelWindow(8, 10, 2, 1))
check("level on the high edge", JustLevelFilter.InLevelWindow(11, 10, 2, 1))
check("level too low", not JustLevelFilter.InLevelWindow(7, 10, 2, 1))
check("level too high", not JustLevelFilter.InLevelWindow(12, 10, 2, 1))
check("missing level is out", not JustLevelFilter.InLevelWindow(nil, 10, 2, 1))

check("escort tag", JustLevelFilter.IsEscort({ tagId = 84 }))
check("escort name", JustLevelFilter.IsEscort({ name = "The Escort" }))
check("escort objective", JustLevelFilter.IsEscort({ texts = { "Escort Miran to the excavation site" } }))
check("kill is not an escort", not JustLevelFilter.IsEscort({ name = "Riverpaw Gnoll Bounty", texts = { "Kill 8 Riverpaw Gnolls" } }))

check("dungeon label", JustLevelFilter.KindLabel("pickup", true) == "Dungeon")
check("kill label", JustLevelFilter.KindLabel("kill", false) == "Kill")

local function alongX(from, to)
    if not from or not to or not from.x or not to.x then
        return 2400
    end
    if from.map and to.map and from.map ~= to.map then
        return 5000
    end
    local dx = from.x - to.x
    if dx < 0 then dx = -dx end
    return dx * 10
end

local near = { key = "near", xp = 100, workSeconds = 30, map = 1, x = 0 }
local mid = { key = "mid", xp = 1000, workSeconds = 60, map = 1, x = 10 }
local far = { key = "far", xp = 5000, workSeconds = 60, map = 1, x = 200 }
local origin = { map = 1, x = 0 }
local path, rate = JustLevelFilter.GreedyPath({ near, far, mid }, origin, alongX, 3)
check("best rate is first", path[1].key == "mid")
check("rate is positive", rate > 0)

-- From the start, mid is 1000 XP over 160s (6.25/s).
-- After that, far is still a better rate than walking back for 100 XP.
check("high xp quest stays ahead of the leftover", path[2].key == "far")
check("close quest is still on the path", path[3].key == "near")

local ordered = JustLevelFilter.NearestPath({
    { key = "b", map = 1, x = 5 },
    { key = "a", map = 1, x = 1 },
    { key = "c", map = 1, x = 9 },
}, origin, alongX, 3)
check("nearest first", ordered[1].key == "a")
check("nearest second", ordered[2].key == "b")

local world = {
    { key = "w1", map = 1, x = 0 },
    { key = "w2", map = 1, x = 20 },
}
local closePickup = { key = "d-close", map = 1, x = 2, dungeonPickup = true }
local farPickup = { key = "d-far", map = 1, x = 80, dungeonPickup = true }
local spliced = JustLevelFilter.SpliceDetours(world, { farPickup, closePickup }, origin, alongX, 30)
local function hasKey(list, key)
    for i = 1, #list do
        if list[i].key == key then return true end
    end
    return false
end
check("short dungeon detour is inserted", hasKey(spliced, "d-close"))
check("long dungeon detour stays out", not hasKey(spliced, "d-far"))
check("world steps remain", hasKey(spliced, "w1") and hasKey(spliced, "w2"))

local fresh = JustLevelGuides.SleepingBag("Alliance", {}, {})
check("alliance starts in Westfall", fresh[1].map == 1436 and fresh[1].kind == "pickup")
check("alliance second stop is the Barrens", fresh[2].map == 1413)

local holding = JustLevelGuides.SleepingBag("Alliance", {}, { [79008] = true })
check("accepted note skips the accept stop", holding[1].map == 1413 and holding[1].kind == "turnin")

local turnedIn = JustLevelGuides.SleepingBag("Alliance", { [79008] = true }, {})
check("turned-in note leads to Stepping Stones", turnedIn[1].questId == 79192 and turnedIn[1].map == 1413)

local horde = JustLevelGuides.SleepingBag("Horde", {}, {})
check("horde starts in the Barrens", horde[1].map == 1413 and horde[1].questId == 79007)

local finished = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true,
    [79975] = true, [79976] = true, [80001] = true,
}
check("finished chain is empty", #JustLevelGuides.SleepingBag("Alliance", finished, {}) == 0)

local bagLeft = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true,
    [79975] = true, [80001] = true,
}
local tail = JustLevelGuides.SleepingBag("Alliance", bagLeft, {})
check("last stop is the satchel", #tail == 1 and tail[1].map == 1417)

local function guideById(id)
    for i = 1, #JustLevelGuides.LIST do
        if JustLevelGuides.LIST[i].id == id then
            return JustLevelGuides.LIST[i]
        end
    end
end

check("dynamic stays a main guide", guideById("dynamic").section == nil)
check("dungeon stays a main guide", guideById("dungeon").section == nil)
check("sleeping bag is a toy in Extra", guideById("sleepingbag").section == "Extra" and guideById("sleepingbag").blurb == "Toy")
check("known guide", JustLevelGuides.Known("knapsack"))
check("unknown guide", not JustLevelGuides.Known("supply"))

local bagIds = { "knapsack", "discs", "demon", "redbag", "post" }
for i = 1, #bagIds do
    local guide = guideById(bagIds[i])
    check(bagIds[i] .. " is an Extra bag of 14 or more",
        guide.section == "Extra" and guide.slots >= 14)
end

local knapsack = JustLevelGuides.Knapsack("Alliance", {}, {})
check("riddle starts in Stranglethorn", knapsack[1].map == 1434 and knapsack[1].kind == "object")
local holdingRiddle = JustLevelGuides.Knapsack("Alliance", {}, { [624] = true })
check("accepted riddle goes to the soggy scroll", holdingRiddle[1].map == 1435 and holdingRiddle[1].kind == "turnin")
local mustyLeft = JustLevelGuides.Knapsack("Alliance", { [624] = true, [625] = true }, {})
check("musty scroll is still the pickup", mustyLeft[1].map == 1445)
local treasure = JustLevelGuides.Knapsack("Alliance", { [624] = true, [625] = true }, { [626] = true })
check("last riddle stop is the hinterlands treasure", #treasure == 1 and treasure[1].map == 1425)
check("finished knapsack is empty", #JustLevelGuides.Knapsack("Alliance", {
    [624] = true, [625] = true, [626] = true,
}, {}) == 0)

local discs = JustLevelGuides.Discs("Alliance", {}, {})
check("discs start at Uldaman's back door", discs[1].map == 1418)
check("alliance discs go to Ironforge", discs[2].map == 1455 and discs[3].map == 1455)
local hordeDiscs = JustLevelGuides.Discs("Horde", {}, {})
check("horde discs go to Thunder Bluff", hordeDiscs[2].map == 1456 and hordeDiscs[3].map == 1456)
check("alliance sack turn-in finishes the discs", #JustLevelGuides.Discs("Alliance", { [2439] = true }, {}) == 0)
check("horde sack turn-in finishes the discs", #JustLevelGuides.Discs("Horde", { [2440] = true }, {}) == 0)
check("the other faction's turn-in does not finish it", #JustLevelGuides.Discs("Alliance", { [2440] = true }, {}) > 0)

local demon = JustLevelGuides.Demon("Alliance", {}, {})
check("alliance demon chain starts at Nethergarde", demon[1].map == 1419 and demon[1].questId == 2783)
local hordeDemon = JustLevelGuides.Demon("Horde", {}, {})
check("horde demon chain starts at the Fallen Hero", hordeDemon[1].map == 1435 and hordeDemon[1].questId == 2784)
check("finished demon chain is empty", #JustLevelGuides.Demon("Alliance", { [3628] = true }, {}) == 0)
check("horde chain has no Petty Squabbles", (function()
    for i = 1, #hordeDemon do
        if hordeDemon[i].questId == 2783 then return false end
    end
    return true
end)())

local red = JustLevelGuides.RedBag("Alliance", {}, {})
check("red bag starts at the Tanaris mech", red[1].map == 1446 and red[1].questId == 84135)
local redTail = JustLevelGuides.RedBag("Alliance", { [84135] = true, [84137] = true, [84138] = true }, {})
check("red bag ends in the Burning Steppes", redTail[#redTail].map == 1428 and redTail[#redTail].questId == 84146)
check("red bag stops once the bag quest is done", #JustLevelGuides.RedBag("Alliance", { [84146] = true }, {}) == 0)

local post = JustLevelGuides.Post("Alliance", {}, {})
check("postal chain starts with Sebelia", post[1].map == 2482 and post[1].questId == 93197 and post[1].kind == "pickup")
local postTail = JustLevelGuides.Post("Alliance", { [93197] = true, [93406] = true }, {})
check("postal chain returns to the summit", postTail[#postTail].map == 2482 and postTail[#postTail].questId == 93269)
check("finished postal chain is empty", #JustLevelGuides.Post("Alliance", { [93269] = true }, {}) == 0)

check("low level riddle note", JustLevelGuides.Note("knapsack", "Alliance", 20, {}, {}, 3) == "The chain starts at level 35.")
check("on level riddle has no note", JustLevelGuides.Note("knapsack", "Alliance", 40, {}, {}, 3) == nil)
check("horde demon opens at 45", JustLevelGuides.Note("demon", "Horde", 40, {}, {}, 4) == "The chain starts at level 45.")
check("alliance demon opens at 50", JustLevelGuides.Note("demon", "Alliance", 47, {}, {}, 4) == "The chain starts at level 50.")
check("started chain skips the level note", JustLevelGuides.Note("sleepingbag", "Alliance", 10, { [79008] = true }, {}, 2) == nil)
check("empty chain says it is finished", JustLevelGuides.Note("knapsack", "Alliance", 10, {}, {}, 0) == "Explorer's Knapsack chain is finished.")

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
