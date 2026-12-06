-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelClass.lua")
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
check("enter label", JustLevelFilter.KindLabel("enter", false) == "Enter")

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

local function hasIndex(list, value)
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
check("the first tab is not listed when it is fully visible", not hasIndex(right.left, 1))

local grown = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 0, 250, 60)
check("arrow space can clip the next tab", sameList(grown.right, { 2, 3 }) and grown.showRight)

local both = JustLevelUI.TabOverflow({ 100, 100, 100, 100 }, 0, 50, 250, 20)
check("each arrow lists only its clipped side", sameList(both.left, { 1 }) and sameList(both.right, { 3, 4 }))
check("a fully visible tab is on neither list", not hasIndex(both.left, 2) and not hasIndex(both.right, 2))
check("both arrows show when both sides are clipped", both.showLeft and both.showRight)

local ended = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 1000, 250, 20)
check("the end of the row keeps the tail visible", ended.showLeft and not ended.showRight and ended.scroll == 70)
check("the end of the row lists the clipped left tab", sameList(ended.left, { 1 }))

local header = JustLevelUI.TabOverflow({ 120, 144, 78 }, 3, 1000, 282, 20)
check("a full header pins the current guide and lists the left", header.showLeft and not header.showRight and #header.left >= 1)
check("the guide at the right edge is not on the right list", not hasIndex(header.right, 3))

check("reveal pulls a right-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 0, 180, 3) == 120)
check("reveal pulls a left-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 150, 150, 1) == 0)
check("reveal leaves a visible tab in place", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 20, 250, 2) == 20)

local tocFile = io.open("JustLevel.toc", "r")
local toc = tocFile:read("*a")
tocFile:close()
local listed = {}
for name in toc:gmatch("Dungeons/([%w_]+%.lua)") do
    listed[#listed + 1] = name
    dofile("Dungeons/" .. name)
end
check("toc loads a guide for each dungeon file", #listed == #JustLevelGuides.DUNGEON_LIST and #listed >= 28)

local seenId = {}
local levelOrder = true
local previousLevel = 0
for i = 1, #JustLevelGuides.DUNGEON_LIST do
    local dungeon = JustLevelGuides.DUNGEON_LIST[i]
    if seenId[dungeon.id] or type(dungeon.id) ~= "string" then
        levelOrder = false
    end
    seenId[dungeon.id] = true
    if dungeon.minLevel < previousLevel then
        levelOrder = false
    end
    previousLevel = dungeon.minLevel
    local door = dungeon.entrances and dungeon.entrances[1]
    local doorOk = door and type(door.map) == "number" and door.x > 0 and door.x < 1 and door.y > 0 and door.y < 1
    if not doorOk or not dungeon.areaSet[dungeon.areas[1]] then
        levelOrder = false
    end
    local guide = JustLevelGuides.ById(dungeon.id)
    if guide.id ~= dungeon.id or guide.group ~= "Dungeons" then
        levelOrder = false
    end
end
check("dungeon guides are unique, leveled, and have an entrance", levelOrder)

local rfc = JustLevelGuides.DungeonById("rfc")
check("ragefire is horde", rfc.faction == "Horde" and rfc.areaSet[2437])
check("slash finds ragefire", JustLevelGuides.Find("rfc").id == "rfc")
check("slash finds the deadmines", JustLevelGuides.Find("the deadmines").id == "deadmines")
check("search finds an alias", JustLevelGuides.Query("lbrs")[2].guide.id == "brs")

local function hop(from, to)
    if not from or not to or not from.map or not to.map or from.map ~= to.map then
        return 5000
    end
    local dx = (from.x or 0) - (to.x or 0)
    local dy = (from.y or 0) - (to.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return (dx + dy) * 1000
end

local origin = { map = 1454, x = 0.1, y = 0.5 }
local route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "far", map = 1454, x = 0.9, y = 0.5, kind = "pickup" },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("dungeon pickups are nearest first", route[1].key == "near" and route[2].key == "far")
check("entrance follows the pickups", route[3].kind == "enter" and route[3].key == "enter:rfc" and route[3].map == 1454)

local already = JustLevelGuides.DungeonRoute(rfc, {}, origin, hop, nil, true)
check("being inside drops the entrance", #already == 0)

local skipped = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, { ["enter:rfc"] = true, near = true })
check("skip drops the pickup and the entrance", #skipped == 0)

local brd = JustLevelGuides.DungeonById("brd")
local gorge = JustLevelGuides.DungeonRoute(brd, {}, { map = 1427, x = 0.3, y = 0.8 }, hop, nil)
local steppes = JustLevelGuides.DungeonRoute(brd, {}, { map = 1428, x = 0.3, y = 0.4 }, hop, nil)
check("blackrock uses the nearer mountain door", gorge[1].map == 1427 and steppes[1].map == 1428)

check("progress uses the client counts", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(2, 10)) == "2/10")
check("progress reads the objective line", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(nil, nil, "Kurzen Commando slain: 2/10")) == "2/10")
check("progress clamps a surplus", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(12, 10)) == "10/10")
check("progress ignores a goal of none", JustLevelFilter.ObjectiveProgress(nil, nil, "Go to the camp") == nil)

local nearer = JustLevelFilter.PickKillTarget({
    { unit = "nameplate1", name = "Boar", distance = 30 },
    { unit = "nameplate2", name = "Wolf", distance = 12 },
})
check("nearest measured mob wins", nearer and nearer.unit == "nameplate2")
local banded = JustLevelFilter.PickKillTarget({
    { unit = "nameplate1", name = "Boar", band = 1 },
    { unit = "nameplate2", name = "Wolf", band = 3 },
})
check("closer band wins when nothing was measured", banded and banded.unit == "nameplate2")
local measured = JustLevelFilter.PickKillTarget({
    { unit = "nameplate1", name = "Boar", distance = 40 },
    { unit = "nameplate2", name = "Wolf", band = 3 },
})
check("a measured mob beats one with only a band", measured and measured.unit == "nameplate1")
check("no mobs picks none", JustLevelFilter.PickKillTarget({}) == nil)

check("in the kill area by distance", JustLevelFilter.InKillArea("kill", true, 40, 150, false))
check("nameplate means the camp", JustLevelFilter.InKillArea("kill", false, nil, nil, true))
check("still traveling is outside", not JustLevelFilter.InKillArea("kill", true, 400, 150, false))
check("a talk step is not a kill area", not JustLevelFilter.InKillArea("talk", true, 0, 150, true))

local named = JustLevelFilter.KillTargetMacro("Kurzen Commando", false)
check("kill macro targets the name", named and named:find("/targetexact Kurzen Commando", 1, true) and named:find("/tm [@target,harm,nodead] !8", 1, true))
check("kill macro clears a corpse first", named and named:find("/cleartarget [nocombat][dead]", 1, true) == 1)
local again = JustLevelFilter.KillTargetMacro("Kurzen Commando", true)
check("a second press keeps the target so it can move on", again and not again:find("/cleartarget [nocombat]", 1, true) and again:find("/targetexact Kurzen Commando", 1, true))
local plate = JustLevelFilter.KillPlateMacro("nameplate3")
check("a scanned mob is targeted directly", plate and plate:find("/target nameplate3", 1, true) and plate:find("/tm [@target,harm,nodead] !8", 1, true))
check("a bad token is refused", JustLevelFilter.KillPlateMacro("nameplate3; /quit") == nil)
local safe = JustLevelFilter.KillClick('Say "hi"; /quit', nil, false)
check("a name cannot add a macro line", safe and safe:find("/targetexact Say hi quit", 1, true) and not safe:find("/quit", 1, true) and #safe <= 255)
check("the stored click stays on the name", JustLevelFilter.KillClick("Kurzen Commando", "nameplate4", true):find("/targetexact Kurzen Commando", 1, true))
check("the precise click uses the nameplate", JustLevelFilter.KillClick("Kurzen Commando", "nameplate4", false):find("/target nameplate4", 1, true))

check("a quest zone can belong to the dungeon", JustLevelGuides.Owns(rfc, 2437, nil))
check("another zone does not", not JustLevelGuides.Owns(rfc, 40, nil))
check("a parent zone counts", JustLevelGuides.Owns(rfc, 99999, 2437))

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
