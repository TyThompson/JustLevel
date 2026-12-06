-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelClass.lua")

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

local function sameList(a, b)
    if #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

local freshTabs, freshActive = JustLevelGuides.NormalizeTabs(nil, nil)
check("first run opens dynamic", sameList(freshTabs, { "dynamic" }) and freshActive == "dynamic")

local keptTabs, keptActive = JustLevelGuides.NormalizeTabs(nil, "sleepingbag")
check("saved guide becomes the first tab", sameList(keptTabs, { "sleepingbag" }) and keptActive == "sleepingbag")

local cleaned, cleanedActive = JustLevelGuides.NormalizeTabs(
    { "dungeon", "nope", "dungeon", "sleepingbag" },
    "missing"
)
check("tabs drop unknown ids and duplicates", sameList(cleaned, { "dungeon", "sleepingbag" }) and cleanedActive == "dungeon")

local closed, closedActive = JustLevelGuides.NormalizeTabs({}, "dynamic")
check("closing every tab stays empty", #closed == 0 and closedActive == nil)

local allRows = JustLevelGuides.Query("")
local guideRows = 0
for i = 1, #allRows do
    if allRows[i].kind == "guide" then
        guideRows = guideRows + 1
    end
end
check("empty search lists every guide", guideRows == #JustLevelGuides.LIST and allRows[1].kind == "header")

local bagRows = JustLevelGuides.Query("bag")
check("search finds the sleeping bag", #bagRows == 2 and bagRows[2].guide.id == "sleepingbag")

local noneRows = JustLevelGuides.Query("zzzz")
check("search can miss", #noneRows == 0)

local function classGuides(player, text)
    local rows = JustLevelGuides.Query(text, player)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" and rows[i].guide.class then
            list[#list + 1] = rows[i].guide
        end
    end
    return list
end

local hidden = classGuides(nil, "")
check("class chains stay hidden until a character is known", #hidden == 0)

local human = { class = "WARRIOR", race = "Human", faction = "Alliance" }
local orc = { class = "WARRIOR", race = "Orc", faction = "Horde" }
local warriorGuides = classGuides(human, "")
local foreign = false
for i = 1, #warriorGuides do
    if warriorGuides[i].class ~= "WARRIOR" then
        foreign = true
    end
end
check("a human warrior gets warrior chains", #warriorGuides > 0 and not foreign)
check("a mage does not get warrior chains", #classGuides({ class = "MAGE", race = "Human", faction = "Alliance" }, "bartleby") == 0)

local bart = classGuides(human, "bartleby")
check("bartleby is the human defensive chain", #bart == 1 and bart[1].id == "class-1667-all")
check("horde warriors do not get bartleby", #classGuides(orc, "bartleby") == 0)

local defense = JustLevelGuides.ClassChain(bart[1].id, human, {}, {}, {})
check("defensive chain starts with Harry", defense[1].map == 1453 and defense[1].kind == "pickup" and defense[1].questId == 1639)
check("defensive chain ends on Dead-tooth Jack", defense[#defense].questId == 1667)

local accepted = JustLevelGuides.ClassChain(bart[1].id, human, {}, { [1639] = true }, {})
check("an accepted bartleby quest skips the accept", accepted[1].questId == 1639 and accepted[1].kind == "turnin")

local defenseDone = { [1639] = true, [1640] = true, [1665] = true, [1666] = true, [1667] = true }
check("a finished defensive chain is empty", #JustLevelGuides.ClassChain(bart[1].id, human, defenseDone, {}, {}) == 0)

local affray = classGuides(orc, "the affray")
check("the affray is a warrior chain", #affray >= 1 and affray[1].class == "WARRIOR")
local orcAffray = JustLevelGuides.ClassChain(affray[1].id, orc, {}, {}, {})
check("an orc starts the affray in Orgrimmar", orcAffray[1].map == 1454 and orcAffray[1].kind == "pickup")
local humanAffray = JustLevelGuides.ClassChain(affray[1].id, human, {}, {}, {})
check("a human starts the affray in Stormwind", humanAffray[1].map == 1453 and humanAffray[1].kind == "pickup")

local warlock = { class = "WARLOCK", race = "Orc", faction = "Horde" }
local fel = classGuides({ class = "WARLOCK", race = "Human", faction = "Alliance" }, "felsteed")
check("felsteed is one warlock chain", #fel == 1)
local allianceFel = JustLevelGuides.ClassChain(fel[1].id, { class = "WARLOCK", race = "Human", faction = "Alliance" }, {}, {}, {})
check("alliance felsteed starts in Stormwind", allianceFel[1].map == 1453)
local hordeFel = JustLevelGuides.ClassChain(fel[1].id, warlock, {}, {}, {})
check("horde felsteed starts in Orgrimmar", hordeFel[1].map == 1454)

local nextId = JustLevelGuides.NextClass(human, {})
local nextGuide = JustLevelGuides.ById(nextId)
check("the next class chain is the lowest level one", nextGuide.class == "WARRIOR" and nextGuide.level == 1)

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
