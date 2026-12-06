-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelUI.lua")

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

local function listed(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

local fit = JustLevelUI.TabOverflow({ 80, 80 }, 4, 0, 300, 20)
check("tabs that fit show no arrows", not fit.showLeft and not fit.showRight and fit.scroll == 0)

local none = JustLevelUI.TabOverflow({}, 3, 10, 200, 20)
check("no tabs means no arrows", not none.showLeft and not none.showRight and none.scroll == 0)

local right = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 0, 250, 20)
check("the right arrow lists the clipped tab", sameList(right.right, { 3 }) and right.showRight and not right.showLeft)
check("the first tab is not listed when it is fully visible", not listed(right.left, 1))

local grown = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 0, 250, 60)
check("arrow space can clip the next tab", sameList(grown.right, { 2, 3 }) and grown.showRight)

local both = JustLevelUI.TabOverflow({ 100, 100, 100, 100 }, 0, 50, 250, 20)
check("each arrow lists only its clipped side", sameList(both.left, { 1 }) and sameList(both.right, { 3, 4 }))
check("a fully visible tab is on neither list", not listed(both.left, 2) and not listed(both.right, 2))
check("both arrows show when both sides are clipped", both.showLeft and both.showRight)

local ended = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 1000, 250, 20)
check("the end of the row keeps the tail visible", ended.showLeft and not ended.showRight and ended.scroll == 70)
check("the end of the row lists the clipped left tab", sameList(ended.left, { 1 }))

local header = JustLevelUI.TabOverflow({ 120, 144, 78 }, 3, 1000, 282, 20)
check("a full header pins the current guide and lists the left", header.showLeft and not header.showRight and #header.left >= 1)
check("the guide at the right edge is not on the right list", not listed(header.right, 3))

check("reveal pulls a right-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 0, 180, 3) == 120)
check("reveal pulls a left-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 150, 150, 1) == 0)
check("reveal leaves a visible tab in place", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 20, 250, 2) == 20)

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
