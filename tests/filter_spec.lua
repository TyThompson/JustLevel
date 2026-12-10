-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelAttune.lua")
dofile("JustLevelProfessions.lua")
dofile("JustLevelClass.lua")
dofile("JustLevelGamepad.lua")
dofile("JustLevelUI.lua")

local function loadTocFolder(folder)
    local file = io.open("JustLevel.toc", "r")
    local text = file:read("*a")
    file:close()
    local loaded = {}
    for name in text:gmatch(folder .. "/([%w_]+%.lua)") do
        loaded[#loaded + 1] = name
        dofile(folder .. "/" .. name)
    end
    return loaded
end

local professionFiles = loadTocFolder("Professions")
local extraFiles = loadTocFolder("Extra")
loadTocFolder("Attune")
JustLevelProfessions.Audit()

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
check("an elite level is its absolute value", JustLevelFilter.QuestLevel(-30, 20) == 30)
check("a missing level uses the requirement", JustLevelFilter.QuestLevel(0, 18) == 18)
check("a negative log level is elite", JustLevelFilter.QuestLevel(nil, nil, -24) == 24)
check("no level at all is unknown", JustLevelFilter.QuestLevel(nil, 0, 0) == nil)
check("a logged quest stays outside the window", JustLevelFilter.IncludeQuest(true, 1, 40, 4, 2))
check("a pickup outside the window is left out", not JustLevelFilter.IncludeQuest(false, 1, 40, 4, 2))
check("a pickup inside the window is kept", JustLevelFilter.IncludeQuest(false, 38, 40, 4, 2))

do
local function accept(facts, ctx)
    local base = {
        playerLevel = 20,
        raceMask = 1,
        classMask = 1,
        done = function(id) return id == 100 end,
        active = function(id) return id == 50 end,
        rep = function() return 3000 end,
    }
    if ctx then
        for key, value in pairs(ctx) do
            base[key] = value
        end
    end
    return JustLevelFilter.QuestAcceptable(facts, base)
end

check("open quest in range is acceptable", accept({ requiredLevel = 18, races = 1, classes = 1 }))
check("required level blocks a pickup", not accept({ requiredLevel = 25 }))
check("max level blocks a pickup", not accept({ requiredMaxLevel = 15 }))
check("other faction races are blocked", not accept({ races = 2 }))
check("an unknown race still honors the faction mask", not accept({ races = 178 }, { raceMask = 0, factionMask = 77 }))
check("a faction mask allows its own races", accept({ races = 77 }, { raceMask = 0, factionMask = 77 }))
check("a zero race mask is every race", accept({ races = 0, classes = 0 }))
check("other classes are blocked", not accept({ classes = 8 }))
check("an unknown class mask does not hide class quests", accept({ classes = 8 }, { classMask = 0 }))
check("a grouped prerequisite must be finished", not accept({ preGroup = { 100, 101 } }))
check("one finished single prerequisite is enough", accept({ preSingle = { 100, 101 } }))
check("an unfinished single prerequisite blocks", not accept({ preSingle = { 101 } }))
check("the red crystal in the log does not unlock as water cascades",
    not accept({ requiredLevel = 12, preSingle = { 4811 } }, {
        playerLevel = 20,
        done = function() return false end,
        active = function(id) return id == 4811 end,
    }))
check("turning in the red crystal unlocks as water cascades",
    accept({ requiredLevel = 12, preSingle = { 4811 } }, {
        playerLevel = 20,
        done = function(id) return id == 4811 end,
    }))

local apple = JustLevelFilter.WithExtraPrequests(91738, { requiredLevel = 7 })
check("an apple treat records the applejack still", apple.preSingle and apple.preSingle[1] == 91736)
check("an apple treat stays locked until the still is flagged complete",
    not accept(apple, { done = function() return false end }))
check("a finished applejack still unlocks an apple treat",
    accept(apple, { done = function(id) return id == 91736 end }))
local function canGetStill(id) return id == 91736 end
local function cannotGet() return false end
local locked = { preSingle = { 91736 } }
local unfinished = {
    playerLevel = 20,
    raceMask = 1,
    classMask = 1,
    done = function() return false end,
}
local stillInstead = JustLevelFilter.PrerequisitePickups(locked, unfinished, canGetStill)
check("a placeable previous quest replaces an apple treat",
    stillInstead and stillInstead[1] == 91736 and #stillInstead == 1)
check("no place for the previous quest hides an apple treat",
    JustLevelFilter.PrerequisitePickups(locked, unfinished, cannotGet) == nil)
check("a finished prerequisite does not need a stand-in",
    JustLevelFilter.PrerequisitePickups(locked, { done = function(id) return id == 91736 end }, canGetStill) == nil)
check("a race block does not offer the previous quest",
    JustLevelFilter.PrerequisitePickups({ races = 2, preSingle = { 91736 } }, unfinished, canGetStill) == nil)
local function canGetBoth(id) return id == 201 or id == 202 end
local both = JustLevelFilter.PrerequisitePickups({ preGroup = { 201, 202 } }, unfinished, canGetBoth)
check("every grouped prerequisite must be placeable",
    both and both[1] == 201 and both[2] == 202)
check("one unplaceable grouped prerequisite hides the follow-up",
    JustLevelFilter.PrerequisitePickups({ preGroup = { 201, 202 } }, unfinished, canGetStill) == nil)
local oneOf = JustLevelFilter.PrerequisitePickups({ preSingle = { 201, 91736 } }, unfinished, canGetStill)
check("one placeable single prerequisite is enough",
    oneOf and oneOf[1] == 91736 and #oneOf == 1)
check("an exclusive quest in the log blocks", not accept({ exclusive = { 50 } }))
check("a parent quest must be in the log", not accept({ parent = 77 }))
check("an active parent allows the child", accept({ parent = 50 }))
check("the next quest in the chain blocks this one", not accept({ nextChain = 100 }))
check("a finished breadcrumb target blocks the breadcrumb", not accept({ breadcrumb = 100 }))
check("a quest that must stay unfinished is blocked once done", not accept({ untilDone = 100 }))
check("a disabled-by quest in the log blocks", not accept({ disabledBy = 50 }))
check("raid, tracking, and unavailable flags are skipped",
    not accept({ flags = 64 }) and not accept({ flags = 1024 }) and not accept({ flags = 16384 }))
check("a profession skill requirement is skipped", not accept({ skill = true }))
check("reputation below the minimum blocks", not accept({ minRep = { 1, 4000 } }))
check("unknown reputation does not block", accept({ minRep = { 1, 9000 } }, { rep = function() return nil end }))

local function hopAlong(from, to)
    if not from or not to or not from.x or not to.x then
        return 2400
    end
    return math.abs(from.x - to.x) * 1000
end
local origin = { map = 1, x = 0, y = 0 }
local near = { questId = 2, map = 1, x = 0.1, y = 0 }
local far = { questId = 9, map = 1, x = 0.8, y = 0 }
local mid = { questId = 4, map = 1, x = 0.4, y = 0 }
local closest = JustLevelFilter.ClosestSteps({ far, mid, near }, origin, hopAlong, 2)
check("closest quest is the first step", closest[1] == near and closest[2] == mid)
check("the closest list keeps the limit", #closest == 2)
end

check("escort tag", JustLevelFilter.IsEscort({ tagId = 84 }))
check("escort name", JustLevelFilter.IsEscort({ name = "The Escort" }))
check("escort objective", JustLevelFilter.IsEscort({ texts = { "Escort Miran to the excavation site" } }))
check("kill is not an escort", not JustLevelFilter.IsEscort({ name = "Riverpaw Gnoll Bounty", texts = { "Kill 8 Riverpaw Gnolls" } }))

check("the level window stops at ten", JustLevelFilter.LEVEL_SPAN == 10)
check("a level offset stays inside the window", JustLevelFilter.ClampLevelOffset(4) == 4 and JustLevelFilter.ClampLevelOffset(0) == 0)
check("a wide level offset is cut to the track", JustLevelFilter.ClampLevelOffset(15) == 10 and JustLevelFilter.ClampLevelOffset(-3) == 0)
check("a missing level offset is the player's level", JustLevelFilter.ClampLevelOffset(nil) == 0)
check("repeatable special flag", JustLevelFilter.IsRepeatable({ specialFlags = 1 }))
check("monthly special flag is repeatable", JustLevelFilter.IsRepeatable({ specialFlags = 4 }))
check("an event flag is not repeatable", not JustLevelFilter.IsRepeatable({ specialFlags = 2 }))
check("a daily quest flag is repeatable", JustLevelFilter.IsRepeatable({ flags = 0x1000 }))
check("a weekly quest flag is repeatable", JustLevelFilter.IsRepeatable({ questFlags = 0x8000 }))
check("a pvp flag is not repeatable", not JustLevelFilter.IsRepeatable({ flags = 0x2000 }))
check("a plain quest is not repeatable", not JustLevelFilter.IsRepeatable({ name = "Kobold Candles" }))
check("wool donation is not a dungeon quest", JustLevelFilter.IsClothDonation("A Donation of Wool"))
check("silk donation is not a dungeon quest", JustLevelFilter.IsClothDonation("Donation of Silk"))
check("mageweave donation is not a dungeon quest", JustLevelFilter.IsClothDonation("A Donation of Mageweave"))
check("runecloth donation is not a dungeon quest", JustLevelFilter.IsClothDonation("A Donation of Runecloth"))
check("linen donation is not a dungeon quest", JustLevelFilter.IsClothDonation("A Donation of Linen"))
check("additional runecloth is not a dungeon quest", JustLevelFilter.IsClothDonation("Additional Runecloth"))
check("red silk bandanas are not a cloth donation", not JustLevelFilter.IsClothDonation("Red Silk Bandanas"))
check("a far dungeon pickup stays off the leveling route",
    JustLevelFilter.IsFarDungeonPickup({ start = { dungeonPickup = true, yards = 4000 } }, 200))
check("a nearby dungeon pickup stays on the leveling route",
    not JustLevelFilter.IsFarDungeonPickup({ start = { dungeonPickup = true, yards = 2 } }, 200))
check("a dungeon pickup with no distance stays off the leveling route",
    JustLevelFilter.IsFarDungeonPickup({ start = { dungeonPickup = true } }, 200))
check("a world pickup is not a far dungeon pickup",
    not JustLevelFilter.IsFarDungeonPickup({ start = { yards = 4000 } }, 200))
check("only the nearby dungeon pickup remains", (function()
    local kept = JustLevelFilter.WithoutFarDungeonPickups({
        { questId = 168, start = { dungeonPickup = true, yards = 4000 } },
        { questId = 167, start = { dungeonPickup = true, yards = 40 } },
        { questId = 65, start = { yards = 2500 } },
    }, 200)
    return #kept == 2 and kept[1].questId == 167 and kept[2].questId == 65
end)())
check("a nearby dungeon pickup the weave missed leads the route", (function()
    local path = JustLevelFilter.WithNearDungeonPickups({
        { questId = 65, kind = "kill" },
    }, {
        { questId = 261, start = { questId = 261, kind = "pickup", dungeonPickup = true, yards = 0 } },
        { questId = 65, start = { questId = 65, kind = "pickup", yards = 10 } },
        { questId = 168, start = { questId = 168, kind = "pickup", dungeonPickup = true, yards = 4000 } },
    }, 200)
    return path[1].questId == 261 and path[2].questId == 65 and #path == 2
end)())
check("pvp tag", JustLevelFilter.IsPvP({ tagId = 41 }) and JustLevelFilter.IsPvP({ tagName = "PvP" }))
check("pvp quest flag", JustLevelFilter.IsPvP({ flags = 0x2000 }))
check("a daily quest is not pvp", not JustLevelFilter.IsPvP({ flags = 0x1000, tagName = "Daily" }))
check("a missing quest is neither", not JustLevelFilter.IsRepeatable(nil) and not JustLevelFilter.IsPvP("pvp"))

check("a negative quest level is elite", JustLevelFilter.IsElite({ level = -30 }))
check("the client elite mark is elite", JustLevelFilter.IsElite({ elite = true }))
check("an elite tag name is elite", JustLevelFilter.IsElite({ tagName = "Elite" }))
check("a negative log level is elite", JustLevelFilter.IsElite({ logLevel = -24 }))
check("a normal quest is not elite", not JustLevelFilter.IsElite({ level = 12, tagName = "Dungeon" }))
check("a missing quest is not elite", not JustLevelFilter.IsElite(nil))
check("group tag", JustLevelFilter.IsGroup({ tagId = 1 }) and JustLevelFilter.IsGroup({ tagName = "Group" }))
check("a suggested party of two is a group quest", JustLevelFilter.IsGroup({ suggestedGroup = 2 }))
check("a solo suggestion is not a group quest", not JustLevelFilter.IsGroup({ suggestedGroup = 0 }) and not JustLevelFilter.IsGroup({ suggestedGroup = 1 }))
check("a plain quest is not a group quest", not JustLevelFilter.IsGroup({ name = "Kobold Candles", level = 5 }))
check("a world elite is filtered", JustLevelFilter.IsWorldEliteOrGroup({ level = -20 }))
check("a world group quest is filtered", JustLevelFilter.IsWorldEliteOrGroup({ tagId = 1, level = 18 }))
check("a world quest with a party of three is filtered", JustLevelFilter.IsWorldEliteOrGroup({ suggestedGroup = 3, level = 22 }))
check("a dungeon elite stays with the instance", not JustLevelFilter.IsWorldEliteOrGroup({ level = -20, dungeon = true }))
check("a dungeon tag stays with the instance", not JustLevelFilter.IsWorldEliteOrGroup({ level = -18, tagId = 81, tagName = "Dungeon" }))
check("a raid group quest stays out of the world filter", not JustLevelFilter.IsWorldEliteOrGroup({ tagId = 62, tagName = "Raid", suggestedGroup = 10, raid = true }))
check("a normal world quest stays", not JustLevelFilter.IsWorldEliteOrGroup({ level = 8, suggestedGroup = 1 }))
check("a missing quest is not a world elite", not JustLevelFilter.IsWorldEliteOrGroup(nil) and not JustLevelFilter.IsGroup(nil))

check("dungeon label", JustLevelFilter.KindLabel("pickup", true) == "Dungeon")
check("kill label", JustLevelFilter.KindLabel("kill", false) == "Kill")
check("enter label", JustLevelFilter.KindLabel("enter", false) == "Enter")

do
    local kinds = {
        "pickup", "turnin", "kill", "talk", "item", "object", "use",
        "explore", "escort", "enter", "train", "buy", "flight",
    }
    local seen = {}
    for i = 1, #kinds do
        local icon = JustLevelUI.TaskIcon(kinds[i])
        check(kinds[i] .. " has its own icon", icon and not seen[icon] and icon ~= JustLevelUI.ICON_CHECK)
        seen[icon] = true
    end
end
check("talk is the chat bubble", JustLevelUI.TaskIcon("talk") == JustLevelUI.ICON_TALK)
check("kill is the crossed swords", JustLevelUI.TaskIcon("kill") == JustLevelUI.ICON_KILL)
check("a dungeon pickup is the gate", JustLevelUI.TaskIcon("pickup", true) == JustLevelUI.ICON_DUNGEON)
check("a dungeon kill still uses the gate", JustLevelUI.TaskIcon("kill", true) == JustLevelUI.ICON_DUNGEON)
check("a world pickup stays the scroll", JustLevelUI.TaskIcon("pickup") == JustLevelUI.ICON_PICKUP)
check("an unknown task is the go mark", JustLevelUI.TaskIcon(nil) == JustLevelUI.ICON_GO and JustLevelUI.TaskIcon("nope") == JustLevelUI.ICON_GO)
do
    local left, right, top, bottom = JustLevelUI.TaskIconCoords(JustLevelUI.ICON_CHECK)
    local killL, killR = JustLevelUI.TaskIconCoords(JustLevelUI.ICON_KILL)
    local talkL = JustLevelUI.TaskIconCoords(JustLevelUI.ICON_TALK)
    check("the check opens the icon strip", left == 0 and top == 0 and bottom == 1 and right > left)
    check("swords sit beside the check", math.abs(killL - right) < 1e-9)
    check("the chat bubble sits beside the swords", math.abs(talkL - killR) < 1e-9)
end
check("the check starts small", math.abs(JustLevelUI.IconPopScale(0) - 0.75) < 1e-9)
check("the check overshoots", math.abs(JustLevelUI.IconPopScale(0.55) - 1.24) < 1e-9)
check("the check settles", math.abs(JustLevelUI.IconPopScale(1) - 1) < 1e-9)
check("the blink rests at both ends", JustLevelUI.BlinkAlpha(0) == 0 and JustLevelUI.BlinkAlpha(1) == 0)
check("the first flash peaks", math.abs(JustLevelUI.BlinkAlpha(0.18) - 0.72) < 1e-9)
check("the blink dips between flashes", JustLevelUI.BlinkAlpha(0.38) < 0.1 and JustLevelUI.BlinkAlpha(0.62) > 0.5)
check("completion opens on the blink", JustLevelUI.CompletePhase(0) == "blink")
check("completion holds after the blink", JustLevelUI.CompletePhase(JustLevelUI.COMPLETE_BLINK + 0.01) == "hold")
check("completion fades after the hold", JustLevelUI.CompletePhase(JustLevelUI.COMPLETE_BLINK + JustLevelUI.COMPLETE_BEAT + 0.01) == "fade")
check("completion finishes when the fade ends", JustLevelUI.CompletePhase(JustLevelUI.COMPLETE_BLINK + JustLevelUI.COMPLETE_BEAT + JustLevelUI.COMPLETE_FADE) == "done")
check("the route waits while the cards slide up", math.abs(JustLevelUI.CompleteSequenceDuration() - (JustLevelUI.COMPLETE_BLINK + JustLevelUI.COMPLETE_BEAT + JustLevelUI.COMPLETE_FADE + JustLevelUI.COMPLETE_SLIDE)) < 1e-9)
check("the slide eases out", JustLevelUI.SlideEase(0) == 0 and JustLevelUI.SlideEase(1) == 1 and JustLevelUI.SlideEase(0.5) > 0.5)
check("a closed card lets the next one take its place", (function()
    local openTops = JustLevelUI.RowTops({ 36, 36, 36 }, 4, { 1, 1, 1 })
    local closedTops = JustLevelUI.RowTops({ 36, 36, 36 }, 4, { 0, 1, 1 })
    return closedTops[1] == closedTops[2] and closedTops[2] == openTops[1] and closedTops[3] == openTops[2]
end)())
do
    local idle = JustLevelUI.CompleteSample(0)
    check("an open card keeps the check hidden", idle.check == 0 and idle.alpha == 1)
    local mid = JustLevelUI.CompleteSample(JustLevelUI.COMPLETE_POP * 0.5)
    check("the task icon is halfway to the check", mid.phase == "blink" and math.abs(mid.check - 0.5) < 1e-6 and mid.alpha == 1)
    local flashed = JustLevelUI.CompleteSample(JustLevelUI.COMPLETE_BLINK * 0.18)
    check("the first blink is bright", flashed.blink > 0.5 and flashed.alpha == 1)
    local faded = JustLevelUI.CompleteSample(JustLevelUI.COMPLETE_BLINK + JustLevelUI.COMPLETE_BEAT + JustLevelUI.COMPLETE_FADE * 0.5)
    check("the card is half gone halfway through the fade", faded.phase == "fade" and math.abs(faded.alpha - 0.5) < 1e-6 and faded.check == 1)
end
check("the route waits for the fade", JustLevelUI.CompleteSequenceDuration() > JustLevelUI.PROGRESS_HOLD)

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

local every = JustLevelFilter.SpliceDetours(world, { farPickup, closePickup }, origin, alongX, math.huge)
check("every dungeon pickup is inserted", hasKey(every, "d-close") and hasKey(every, "d-far") and hasKey(every, "w1"))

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

local skippedFire = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true,
    [79975] = true, [79976] = true,
}
check("the satchel finishes the chain without rekindle", #JustLevelGuides.SleepingBag("Alliance", skippedFire, {}) == 0)
check("the bag quest alone finishes the chain", #JustLevelGuides.SleepingBag("Horde", { [79976] = true }, {}) == 0)

local coldCamp = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true, [79975] = true,
}
local cold = JustLevelGuides.SleepingBag("Alliance", coldCamp, {})
local function hasQuest(list, id)
    for i = 1, #list do
        if list[i].questId == id then return true end
    end
    return false
end
check("rekindle stays on the route until the bag is taken", hasQuest(cold, 80001) and hasQuest(cold, 79976))

local function guideById(id)
    for i = 1, #JustLevelGuides.LIST do
        if JustLevelGuides.LIST[i].id == id then
            return JustLevelGuides.LIST[i]
        end
    end
end

check("dynamic stays a main guide", guideById("dynamic").group == "Leveling")
check("sleeping bag is a toy in Extra", guideById("sleepingbag").group == "Extra" and guideById("sleepingbag").blurb:find("Toy", 1, true) == 1)
check("known guide", JustLevelGuides.ById("knapsack").id == "knapsack")

local bagIds = { "knapsack", "discs", "demon", "redbag", "post" }
for i = 1, #bagIds do
    local guide = guideById(bagIds[i])
    check(bagIds[i] .. " is an Extra bag of 14 or more",
        guide.group == "Extra" and guide.slots >= 14)
end

local knapsack = JustLevelGuides.Knapsack("Alliance", {}, {})
check("riddle starts in Stranglethorn", knapsack[1].map == 1434 and knapsack[1].kind == "object")
local holdingRiddle = JustLevelGuides.Knapsack("Alliance", {}, { [624] = true })
check("accepted riddle goes to the soggy scroll", holdingRiddle[1].map == 1435 and holdingRiddle[1].kind == "turnin")
check("a scroll turn-in is not an NPC target", not holdingRiddle[1].targets)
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
check("the discs turn-in targets Magellas", discs[2].targets and discs[2].targets[1].name == "High Explorer Magellas")
local hordeDiscs = JustLevelGuides.Discs("Horde", {}, {})
check("horde discs go to Thunder Bluff", hordeDiscs[2].map == 1456 and hordeDiscs[3].map == 1456)
check("alliance sack turn-in finishes the discs", #JustLevelGuides.Discs("Alliance", { [2439] = true }, {}) == 0)
check("horde sack turn-in finishes the discs", #JustLevelGuides.Discs("Horde", { [2440] = true }, {}) == 0)
check("the other faction's turn-in does not finish it", #JustLevelGuides.Discs("Alliance", { [2440] = true }, {}) > 0)

local demon = JustLevelGuides.Demon("Alliance", {}, {})
check("alliance demon chain starts at Nethergarde", demon[1].map == 1419 and demon[1].questId == 2783)
local hordeDemon = JustLevelGuides.Demon("Horde", {}, {})
check("horde demon chain starts at the Fallen Hero", hordeDemon[1].map == 1435 and hordeDemon[1].questId == 2784)
check("the Fallen Hero is a target", hordeDemon[1].targets and hordeDemon[1].targets[1].name == "Fallen Hero of the Horde")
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
check("unknown guide falls back to dynamic", JustLevelGuides.ById("nope").id == "dynamic")
check("alchemy is its own guide", JustLevelGuides.ById("prof-alchemy").name == "Alchemy" and JustLevelGuides.ById("prof-alchemy").group == "Professions")
check("train and buy labels", JustLevelFilter.KindLabel("train") == "Train" and JustLevelFilter.KindLabel("buy") == "Buy")

local profTabs, profActive = JustLevelGuides.NormalizeTabs(nil, "prof-alchemy")
check("a profession opens as its own tab", #profTabs == 1 and profTabs[1] == "prof-alchemy" and profActive == "prof-alchemy")

-- Profession guides score trainers with LandSeconds: same hub / continent beats a
-- flat cross-map cost, so Goldshire prefers Stormwind over Darnassus.
local hop = JustLevelProfessions.LandSeconds

local stormwind = { map = 1453, x = 0.555, y = 0.854 }
local goldshire = { map = 1429, x = 0.443, y = 0.660 }
local ironforge = { map = 1455, x = 0.516, y = 0.424 }

local function skill(name, rank, maxRank)
    return { name = name, rank = rank, maxRank = maxRank }
end

local function findStep(list, profession)
    for i = 1, #list do
        if list[i].profession == profession then
            return list[i]
        end
    end
    return nil
end

local alchemy = JustLevelProfessions.Steps({ skill("Alchemy", 60, 75) }, "Alliance", 20, stormwind, hop)
check("journeyman alchemy trains in Stormwind", alchemy[1].npcName == "Lilyssia Nightbreeze" and alchemy[1].kind == "train")
check("journeyman bracket is 75 - 150", alchemy[1].detail:find("75 - 150 Alchemy", 1, true) ~= nil)
check("train sentence names the trainer", alchemy[1].detail:find("Train with Lilyssia Nightbreeze here in Stormwind to go from 75 - 150 Alchemy", 1, true) == 1)

local earlyCook = JustLevelProfessions.Steps({ skill("Cooking", 100, 150) }, "Alliance", 20, goldshire, hop)
check("cooking under 125 stays off the list", #earlyCook == 0)

local cookBook = JustLevelProfessions.Steps({ skill("Cooking", 130, 150) }, "Alliance", 20, goldshire, hop)
check("expert cooking is the Ashenvale book", cookBook[1].npcName == "Shandrina" and cookBook[1].map == 1440 and cookBook[1].kind == "buy")
check("book sentence is the next bracket", cookBook[1].detail:find("Buy Expert Cookbook from Shandrina here in Silverwind Refuge to go from 150 - 225 Cooking", 1, true) == 1)

local hordeCook = JustLevelProfessions.Steps({ skill("Cooking", 130, 150) }, "Horde", 30, { map = 1454, x = 0.5, y = 0.5 }, hop)
check("horde expert cooking is Wulan", hordeCook[1].npcName == "Wulan" and hordeCook[1].map == 1443)

local goldshireCook = JustLevelProfessions.Steps({ skill("Cooking", 60, 75) }, "Alliance", 12, goldshire, hop)
check("journeyman cooking uses the Goldshire trainer", goldshireCook[1].npcName == "Tomas")

local artisanCook = JustLevelProfessions.Steps({ skill("Cooking", 225, 225) }, "Alliance", 40, goldshire, hop)
check("artisan cooking is Dirge in Gadgetzan", artisanCook[1].npcName == "Dirge Quikcleave" and artisanCook[1].kind == "talk" and artisanCook[1].map == 1446)
check("artisan cooking is 225 - 300", artisanCook[1].detail:find("to go from 225 - 300 Cooking", 1, true) ~= nil)
check("artisan cooking is not the cookbook", artisanCook[1].detail:find("Cookbook", 1, true) == nil)

local lowArtisan = JustLevelProfessions.Steps({ skill("Blacksmithing", 200, 225) }, "Alliance", 20, ironforge, hop)
check("artisan blacksmithing is Brikk", lowArtisan[1].npcName == "Brikk Keencraft" and lowArtisan[1].map == 1434)
check("level gate stays on the row", lowArtisan[1].detail:find("Requires level 35", 1, true) ~= nil)

local expertSmith = JustLevelProfessions.Steps({ skill("Blacksmithing", 130, 150) }, "Alliance", 25, ironforge, hop)
check("expert blacksmithing stays in Ironforge", expertSmith[1].npcName == "Bengus Deepforge")

local fishing = JustLevelProfessions.Steps({ skill("Fishing", 130, 150) }, "Horde", 25, { map = 1413, x = 0.5, y = 0.5 }, hop)
check("fishing book is Old Man Heming", fishing[1].npcName == "Old Man Heming" and fishing[1].kind == "buy")
check("fishing book names the bracket", fishing[1].detail:find("Buy Expert Fishing - The Bass and You from Old Man Heming here in Booty Bay to go from 150 - 225 Fishing", 1, true) == 1)

local enchant = JustLevelProfessions.Steps({ skill("Enchanting", 210, 225) }, "Horde", 40, { map = 1454, x = 0.5, y = 0.4 }, hop)
check("artisan enchanting points at the Uldaman entrance", enchant[1].npcName == "Annora" and enchant[1].map == 1418)
check("annora is inside the dungeon", enchant[1].detail:find("Train with Annora inside Uldaman to go from 225 - 300 Enchanting", 1, true) == 1)

local both = JustLevelProfessions.Steps({
    skill("Alchemy", 60, 75),
    skill("Cooking", 140, 150),
    skill("Defense", 1, 400),
}, "Alliance", 25, stormwind, hop)
check("closest profession is first", both[1].profession == "Alchemy" and both[2].profession == "Cooking")
check("weapon skills are ignored", #both == 2)

local done, doneNote = JustLevelProfessions.Steps({ skill("Mining", 300, 300) }, "Alliance", 60, stormwind, hop)
check("a finished profession is quiet", #done == 0 and doneNote == "Every profession is already at 300.")

local none, noneNote = JustLevelProfessions.Steps({}, "Horde", 10, stormwind, hop)
check("no professions has its own note", #none == 0 and noneNote == "No professions to train.")

local waiting, waitingNote = JustLevelProfessions.Steps({ skill("First Aid", 80, 150) }, "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
check("first aid under 125 waits", #waiting == 0 and waitingNote == "No profession is ready for the next rank.")

local aid = JustLevelProfessions.Steps({ skill("First Aid", 130, 150) }, "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
check("horde first aid book is Balai", aid[1].npcName == "Balai Lok'Wein" and aid[1].detail:find("Expert First Aid - Under Wraps", 1, true) ~= nil)

local aidArtisan = JustLevelProfessions.Steps({ skill("First Aid", 225, 225) }, "Alliance", 36, stormwind, hop)
check("alliance triage is the Theramore doctor", aidArtisan[1].npcName == "Doctor Gustaf VanHowzen")

local function checkOneProfession()
    local senjin = { map = 1411, x = 0.554, y = 0.751 }
    local dolanaar = { map = 1438, x = 0.577, y = 0.606 }

    local goldshireAlchemy = JustLevelProfessions.Steps({ skill("Alchemy", 60, 75) }, "Alliance", 20, goldshire, hop)
    check("goldshire alchemy prefers Stormwind over Darnassus", goldshireAlchemy[1].npcName == "Lilyssia Nightbreeze" and goldshireAlchemy[1].map == 1453)

    local senjinHerb = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Horde", 20, senjin, hop)
    check("sen'jin herbalism uses the local trainer", senjinHerb[1].npcName == "Mishiki" and senjinHerb[1].map == 1411)

    local dolanaarHerb = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Alliance", 20, dolanaar, hop)
    check("dolanaar herbalism uses the local trainer", dolanaarHerb[1].npcName == "Malorne Bladeleaf" and dolanaarHerb[1].map == 1438)

    local allianceRanks = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 60, 75), "Alliance", 20, goldshire, hop)
    check("alliance alchemy never picks a horde trainer", allianceRanks[1].npcName == "Lilyssia Nightbreeze")
    for i = 1, #allianceRanks do
        local npc = allianceRanks[i].npcName
        check("alliance alchemy rank stays alliance or both", npc ~= "Yelmak" and npc ~= "Rogvar" and npc ~= "Doctor Herbert Halsey" and npc ~= "Bena Winterhoof")
    end

    local learn = JustLevelProfessions.Guide("Alchemy", nil, "Alliance", 20, stormwind, hop)
    check("an unlearned profession points at the nearest trainer", learn[1].npcName == "Lilyssia Nightbreeze" and learn[1].guide == "prof-alchemy")
    check("the learn sentence names the profession", learn[1].detail == "Train with Lilyssia Nightbreeze here in Stormwind to learn Alchemy")
    check("an unlearned profession lists every rank", #learn == 4 and learn[4].title == "Alchemy 225 - 300" and learn[4].npcName == "Kylanna Windwhisper")
    check("the ranks after learning say when they open", learn[2].detail:find("Opens at 50", 1, true) ~= nil and learn[3].npcName == "Linzy Blackbolt")

    local one, oneNote = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 60, 75), "Alliance", 20, stormwind, hop)
    check("one profession trains on its own", one[1].npcName == "Lilyssia Nightbreeze" and one[1].guide == "prof-alchemy" and oneNote == nil)
    check("alchemy lists the ranks through 300", #one == 3 and one[1].detail:find("Opens at", 1, true) == nil)
    check("alchemy expert is the closest EK trainer", one[2].npcName == "Linzy Blackbolt" and one[2].map == 1416 and one[2].detail:find("Opens at 125", 1, true) ~= nil)
    check("alchemy artisan is Kylanna and needs level 35", one[3].npcName == "Kylanna Windwhisper" and one[3].detail:find("Opens at 200. Requires level 35", 1, true) ~= nil)

    local darnassusAlchemy = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 130, 150), "Alliance", 25, dolanaar, hop)
    check("kalimdor alchemy expert stays in Darnassus", darnassusAlchemy[1].npcName == "Ainethil" and darnassusAlchemy[1].map == 1457)

    local waitingOne, waitingText = JustLevelProfessions.Guide("First Aid", skill("First Aid", 80, 150), "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
    check("one profession says when the next rank opens", waitingText == "First Aid is 80 / 150. The next rank opens at 125.")
    check("a closed rank still shows the book", waitingOne[1].npcName == "Balai Lok'Wein" and waitingOne[1].kind == "buy")
    check("the closed rank names the next bracket", waitingOne[1].detail:find("Buy Expert First Aid - Under Wraps from Balai Lok'Wein here in Brackenwall Village to go from 150 - 225 First Aid. Opens at 125", 1, true) == 1)
    check("first aid continues to the artisan quest", #waitingOne == 2 and waitingOne[2].npcName == "Doctor Gregory Victor" and waitingOne[2].detail:find("Opens at 225. Requires level 35", 1, true) ~= nil)

    local earlyEnchant, enchantText = JustLevelProfessions.Guide("Enchanting", skill("Enchanting", 189, 225), "Alliance", 40, stormwind, hop)
    check("enchanting names the skill the next rank needs", enchantText == "Enchanting is 189 / 225. The next rank opens at 200.")
    check("enchanting previews Annora before 200", #earlyEnchant == 1 and earlyEnchant[1].npcName == "Annora" and earlyEnchant[1].map == 1418)
    check("the preview says Annora is inside Uldaman", earlyEnchant[1].detail:find("Train with Annora inside Uldaman to go from 225 - 300 Enchanting. Opens at 200", 1, true) == 1)

    local earlyCookGuide, cookText = JustLevelProfessions.Guide("Cooking", skill("Cooking", 100, 150), "Alliance", 20, goldshire, hop)
    check("cooking says the book opens at 125", cookText == "Cooking is 100 / 150. The next rank opens at 125.")
    check("cooking previews the Ashenvale book", earlyCookGuide[1].npcName == "Shandrina" and earlyCookGuide[1].kind == "buy")
    check("cooking continues to Dirge", #earlyCookGuide == 2 and earlyCookGuide[2].npcName == "Dirge Quikcleave" and earlyCookGuide[2].detail:find("Opens at 225. Requires level 35", 1, true) ~= nil)

    local earlySmith, smithText = JustLevelProfessions.Guide("Blacksmithing", skill("Blacksmithing", 180, 225), "Alliance", 20, ironforge, hop)
    check("blacksmithing keeps the level on the skill line", smithText == "Blacksmithing is 180 / 225. The next rank opens at 200. Requires level 35.")
    check("blacksmithing previews Brikk before 200", #earlySmith == 1 and earlySmith[1].npcName == "Brikk Keencraft" and earlySmith[1].detail:find("Opens at 200. Requires level 35", 1, true) ~= nil)

    local earlyHerb, herbText = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Alliance", 20, stormwind, hop)
    check("herbalism says journeyman opens at 50", herbText == "Herbalism is 40 / 75. The next rank opens at 50.")
    check("herbalism previews the nearest trainer", earlyHerb[1].npcName == "Tannysa" and earlyHerb[1].kind == "train")
    check("herbalism lists the same trainer through 300", #earlyHerb == 3 and earlyHerb[2].npcName == "Tannysa" and earlyHerb[3].npcName == "Tannysa" and earlyHerb[3].title == "Herbalism 225 - 300")

    local capped, cappedText = JustLevelProfessions.Guide("Mining", skill("Mining", 300, 300), "Alliance", 60, stormwind, hop)
    check("one finished profession is at 300", #capped == 0 and cappedText == "Mining is already at 300.")
end
checkOneProfession()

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
    { "knapsack", "nope", "knapsack", "sleepingbag" },
    "missing"
)
check("tabs drop unknown ids and duplicates", sameList(cleaned, { "knapsack", "sleepingbag" }) and cleanedActive == "knapsack")

local sweep = { guide = "dungeon", tabs = { "dungeon", "sleepingbag" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(sweep)
check("a saved dungeon quests guide becomes the pickup setting",
    sweep.dungeonPickups == true and sweep.guide == "dynamic" and sameList(sweep.tabs, { "dynamic", "sleepingbag" }))

local beside = { guide = "rfc", tabs = { "rfc", "dungeon" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(beside)
check("a dungeon quests tab turns pickups on",
    beside.dungeonPickups == true and beside.guide == "rfc" and sameList(beside.tabs, { "rfc", "dynamic" }))

local untouched = { guide = "dynamic", tabs = { "dynamic" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(untouched)
check("a dynamic route keeps its pickup setting",
    untouched.dungeonPickups == false and untouched.guide == "dynamic" and sameList(untouched.tabs, { "dynamic" }))

local bagTabs, bagActive = JustLevelGuides.NormalizeTabs({ "knapsack", "nope" }, "knapsack")
check("a bag chain stays open as a tab", sameList(bagTabs, { "knapsack" }) and bagActive == "knapsack")

local closed, closedActive = JustLevelGuides.NormalizeTabs({}, "dynamic")
check("closing every tab stays empty", #closed == 0 and closedActive == nil)

do
local shared = { guide = "sleepingbag", tabs = { "sleepingbag", "knapsack" } }
check("a guide list waits until a character is known", not JustLevelGuides.UseCharacterGuides(shared))
check("an unknown character shows Leveling", sameList(shared.tabs, { "dynamic" }) and shared.guide == "dynamic")
check("an unknown character does not claim the shared list", shared.guidesClaimed ~= true)
JustLevelGuides.UseCharacterGuides(shared)
check("looking again still leaves the shared list for the first character", shared.guidesClaimed ~= true)
JustLevelGuides.UseCharacterGuides(shared, "Main")
check("the first character keeps the guides that used to be shared",
    shared.guide == "sleepingbag" and sameList(shared.tabs, { "sleepingbag", "knapsack" }) and shared.guidesClaimed == true and shared.legacyGuideTabs == nil)
JustLevelGuides.UseCharacterGuides(shared, "Alt")
check("another character starts on Leveling", shared.guide == "dynamic" and sameList(shared.tabs, { "dynamic" }))
shared.tabs[#shared.tabs + 1] = "discs"
shared.guide = "discs"
JustLevelGuides.StoreCharacter(shared)
JustLevelGuides.UseCharacterGuides(shared, "Main")
check("opening a guide on one character leaves the other character's tabs",
    shared.guide == "sleepingbag" and sameList(shared.tabs, { "sleepingbag", "knapsack" }))
JustLevelGuides.UseCharacterGuides(shared, "Alt")
check("the character who opened a guide keeps it", shared.guide == "discs" and sameList(shared.tabs, { "dynamic", "discs" }))

local owned = {
    guide = "rfc",
    tabs = { "rfc" },
    characterGuides = true,
    guidesClaimed = true,
    characters = {
        Alt = { tabs = { "knapsack" }, guide = "knapsack" },
    },
}
JustLevelGuides.UseCharacterGuides(owned, "Alt")
check("a saved character keeps their own guides", owned.guide == "knapsack" and sameList(owned.tabs, { "knapsack" }))
JustLevelGuides.UseCharacterGuides(owned, "New")
check("a new character does not inherit another character's guides", owned.guide == "dynamic" and sameList(owned.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(owned, "Alt")
check("the saved character still has their guides", owned.guide == "knapsack" and sameList(owned.tabs, { "knapsack" }))

local fresh = {}
JustLevelGuides.UseCharacterGuides(fresh, "One")
check("a first character with nothing saved opens Leveling", fresh.guide == "dynamic" and sameList(fresh.tabs, { "dynamic" }))
fresh.tabs[#fresh.tabs + 1] = "sleepingbag"
fresh.guide = "sleepingbag"
JustLevelGuides.StoreCharacter(fresh)
JustLevelGuides.UseCharacterGuides(fresh, "Two")
check("a second new character stays on Leveling", fresh.guide == "dynamic" and sameList(fresh.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(fresh, "One")
check("the first character still has the guide they opened", fresh.guide == "sleepingbag" and sameList(fresh.tabs, { "dynamic", "sleepingbag" }))

local shut = { tabs = {}, guide = "dynamic" }
JustLevelGuides.UseCharacterGuides(shut, "Main")
check("a character who closed every tab stays closed", #shut.tabs == 0 and shut.guide == nil)
JustLevelGuides.UseCharacterGuides(shut, "Alt")
check("a closed list is not how the next character starts", shut.guide == "dynamic" and sameList(shut.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(shut, "Main")
check("the character who closed every tab is still closed", #shut.tabs == 0 and shut.guide == nil)

local legacyDungeon = { guide = "dungeon", tabs = { "dungeon", "sleepingbag" }, dungeonPickups = false }
JustLevelGuides.UseCharacterGuides(legacyDungeon, "Main")
check("the character who claims an old dungeon tab gets Leveling",
    legacyDungeon.dungeonPickups == true and legacyDungeon.guide == "dynamic" and sameList(legacyDungeon.tabs, { "dynamic", "sleepingbag" }))
JustLevelGuides.UseCharacterGuides(legacyDungeon, "Alt")
check("the next character does not inherit that old dungeon tab",
    legacyDungeon.guide == "dynamic" and sameList(legacyDungeon.tabs, { "dynamic" }))
end

do
local skipDb = {}
check("skip waits until a character is known",
    not JustLevelGuides.UseCharacterGuides(skipDb) and JustLevelGuides.CharacterSkip(skipDb) == nil)
JustLevelGuides.UseCharacterGuides(skipDb, "Main")
local mainSkip = JustLevelGuides.CharacterSkip(skipDb)
check("a character starts with no skipped quests", type(mainSkip) == "table" and next(mainSkip) == nil)
JustLevelFilter.SetQuestSkipped(mainSkip, 10, "10:kill", true)
check("skipping writes onto that character",
    skipDb.characters.Main.skip == mainSkip and mainSkip[10] == true and mainSkip["10:kill"] == true)
JustLevelGuides.UseCharacterGuides(skipDb, "Alt")
local altSkip = JustLevelGuides.CharacterSkip(skipDb)
check("another character starts with their own skips", altSkip and altSkip ~= mainSkip and next(altSkip) == nil)
JustLevelFilter.SetQuestSkipped(altSkip, 20, "20:turnin", true)
JustLevelGuides.UseCharacterGuides(skipDb, "Main")
local again = JustLevelGuides.CharacterSkip(skipDb)
check("a character keeps the quests they skipped", again == mainSkip and again[10] == true and again[20] == nil)
check("the other character still has their skip", skipDb.characters.Alt.skip[20] == true and skipDb.characters.Alt.skip[10] == nil)
local junk = { [2] = true, ["2:kill"] = 1, bad = false, [0] = true, [""] = true }
skipDb.characters.Main.skip = junk
local cleaned = JustLevelGuides.CharacterSkip(skipDb)
check("loading a character cleans the saved skips",
    cleaned == junk and cleaned[2] == true and cleaned["2:kill"] == true and cleaned.bad == nil and cleaned[0] == nil and cleaned[""] == nil)
local mainFile = io.open("JustLevel.lua", "r")
local mainText = mainFile:read("*a")
mainFile:close()
local defaultsBody = mainText:match("local function copyDefaults%(%)\n(.-)\nlocal function say%(")
check("login binds this character's skips",
    defaultsBody and defaultsBody:find("JustLevelGuides.CharacterSkip(JustLevelDB)", 1, true)
    and defaultsBody:find("JustLevel.skip = savedSkip", 1, true))
end

local allRows = JustLevelGuides.Query("")
local guideRows = 0
for i = 1, #allRows do
    if allRows[i].kind == "guide" then
        guideRows = guideRows + 1
    end
end
check("empty search lists every guide", guideRows == #JustLevelGuides.LIST and allRows[1].kind == "header")

local bagRows = JustLevelGuides.Query("bag")
local foundSleeping = false
for i = 1, #bagRows do
    if bagRows[i].guide and bagRows[i].guide.id == "sleepingbag" then
        foundSleeping = true
    end
end
check("search finds the sleeping bag in Extra", foundSleeping and bagRows[1].kind == "header" and bagRows[1].text == "Extra")

local noneRows = JustLevelGuides.Query("zzzz")
check("search can miss", #noneRows == 0)

local function checkProfessionFolders()
    local function guidesUntilHeader(rows, header)
        local names = {}
        local started
        for i = 1, #rows do
            local row = rows[i]
            if not started then
                if row.kind == "header" and row.text == header then
                    started = row
                end
            elseif row.kind == "header" then
                break
            elseif row.kind == "guide" then
                names[#names + 1] = row.guide.name
            end
        end
        return names, started
    end

    local function hasName(list, name)
        for i = 1, #list do
            if list[i] == name then
                return true
            end
        end
        return false
    end

    local learned = {
        professions = {
            Alchemy = { name = "Alchemy", rank = 60, maxRank = 75, active = true },
            Cooking = { name = "Cooking", rank = 20, maxRank = 75, active = true },
            Mining = { name = "Mining", rank = 40, maxRank = 75, active = false },
            Enchanting = { name = "Enchanting", rank = 300, maxRank = 300, active = true },
        },
    }
    local tree = JustLevelGuides.Query("", learned)
    local activeNames, profHeader = guidesUntilHeader(tree, "Professions")
    local inactiveNames, inactiveHeader = guidesUntilHeader(tree, "Inactive")
    local completedNames = guidesUntilHeader(tree, "Completed")
    check("learned professions are listed by name", profHeader and profHeader.open and activeNames[1] == "Alchemy" and activeNames[2] == "Cooking" and #activeNames == 2)
    check("inactive starts closed", inactiveHeader and not inactiveHeader.open and inactiveHeader.depth == 1 and #inactiveNames == 0)
    check("a maxed profession is listed under Completed", hasName(completedNames, "Enchanting") and not hasName(activeNames, "Enchanting"))

    local opened = JustLevelGuides.Query("", learned, nil, { ["Professions/Inactive"] = true })
    local openedInactive = guidesUntilHeader(opened, "Inactive")
    check("inactive holds the other professions", openedInactive[1] == "Blacksmithing" and hasName(openedInactive, "Mining") and hasName(openedInactive, "First Aid") and not hasName(openedInactive, "Alchemy") and not hasName(openedInactive, "Cooking") and not hasName(openedInactive, "Enchanting") and #openedInactive == 9)

    local alchemyRow, miningRow, smithRow
    for i = 1, #opened do
        local row = opened[i]
        if row.guide and row.guide.name == "Alchemy" then
            alchemyRow = row
        elseif row.guide and row.guide.name == "Mining" then
            miningRow = row
        elseif row.guide and row.guide.name == "Blacksmithing" then
            smithRow = row
        end
    end
    check("profession rows use the profession name and rank", alchemyRow.guide.name == "Alchemy" and alchemyRow.depth == 1 and alchemyRow.blurb == "60 / 75" and miningRow.depth == 2 and miningRow.blurb == "40 / 75" and smithRow.blurb == "Learn it")

    local searched = JustLevelGuides.Query("inact", learned)
    local searchedNames, searchedHeader = guidesUntilHeader(searched, "Inactive")
    check("searching inactive opens that folder", searchedHeader and searchedHeader.open and hasName(searchedNames, "Blacksmithing") and not hasName(guidesUntilHeader(searched, "Professions"), "Alchemy"))

    local shut = JustLevelGuides.Query("", nil, nil, { Extra = false })
    local sawBag, sawExtra = false, false
    for i = 1, #shut do
        if shut[i].kind == "header" and shut[i].text == "Extra" and shut[i].open == false then
            sawExtra = true
        end
        if shut[i].guide and shut[i].guide.id == "sleepingbag" then
            sawBag = true
        end
    end
    check("a closed folder hides its guides", sawExtra and not sawBag)

    local maxedProf = {
        class = "WARRIOR",
        race = "Human",
        faction = "Alliance",
        professions = {
            Alchemy = { name = "Alchemy", rank = 300, maxRank = 300, active = true },
            Cooking = { name = "Cooking", rank = 200, maxRank = 225, active = true },
            Mining = { name = "Mining", rank = 300, maxRank = 300, active = false },
        },
    }
    local maxedTree = JustLevelGuides.Query("", maxedProf, {})
    local maxedActive = guidesUntilHeader(maxedTree, "Professions")
    local maxedDone = guidesUntilHeader(maxedTree, "Completed")
    check("a maxed profession leaves Professions", not hasName(maxedActive, "Alchemy") and hasName(maxedActive, "Cooking"))
    check("a maxed profession is under Completed", hasName(maxedDone, "Alchemy") and hasName(maxedDone, "Mining"))
    check("a finished profession card keeps Professions", JustLevelUI.GuideSection(JustLevelGuides.ById("prof-alchemy")) == "Professions")
    local alchemyDoneRow
    for i = 1, #maxedTree do
        if maxedTree[i].guide and maxedTree[i].guide.id == "prof-alchemy" then
            alchemyDoneRow = maxedTree[i]
            break
        end
    end
    check("a finished profession keeps its rank blurb", alchemyDoneRow and alchemyDoneRow.blurb == "300 / 300")
    local alchemySearch = JustLevelGuides.Query("alchemy", maxedProf, {})
    check("search finds a maxed profession under Completed",
        alchemySearch[1].text == "Completed" and alchemySearch[2].guide.id == "prof-alchemy")

    local profCount = 0
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession then
            profCount = profCount + 1
            if guide.name ~= guide.profession or guide.name:find("Active", 1, true) or guide.name:find("Inactive", 1, true) then
                profCount = -100
            end
        end
    end
    check("twelve professions and no active label", profCount == 12)

    local iconCount = 0
    local iconsOk = true
    local seenIcon = {}
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession then
            local icon = JustLevelProfessions.Icon(guide.profession)
            if guide.icon ~= icon or type(icon) ~= "string" or seenIcon[icon] then
                iconsOk = false
            else
                iconCount = iconCount + 1
                seenIcon[icon] = true
            end
        elseif guide.group ~= "Extra" and guide.group ~= "Attune" and guide.icon then
            iconsOk = false
        end
    end
    check("each profession guide carries its own icon", iconsOk and iconCount == 12)
    check("profession icons are the spellbook textures",
        JustLevelGuides.ById("prof-alchemy").icon == "Interface\\Icons\\Trade_Alchemy"
        and JustLevelGuides.ById("prof-first-aid").icon == "Interface\\Icons\\Spell_Holy_SealOfSacrifice"
        and JustLevelGuides.ById("prof-herbalism").icon == "Interface\\Icons\\Spell_Nature_NatureTouchGrow"
        and JustLevelGuides.ById("prof-skinning").icon == "Interface\\Icons\\INV_Misc_Pelt_Wolf_01"
        and JustLevelProfessions.Icon("Basket Weaving") == nil
        and JustLevelGuides.ById("dynamic").icon == nil)
    local scanned = JustLevelProfessions.Scan()
    check("skill scan is empty outside the game", #scanned == 0)
    check("a skill scan is reused until skills change", JustLevelProfessions.Scan() == scanned)
    JustLevelProfessions.Invalidate()
    check("dropping the skill cache reads them again", JustLevelProfessions.Scan() ~= scanned)
end
checkProfessionFolders()

do
    local expected = {
        sleepingbag = { icon = "Interface\\Icons\\INV_Misc_Bag_BigBagofEnchantments", item = 211527 },
        knapsack = { icon = "Interface\\Icons\\INV_Misc_Bag_19", item = 11324 },
        discs = { icon = "Interface\\Icons\\INV_Misc_Bag_17", item = 9587 },
        demon = { icon = "Interface\\Icons\\INV_Misc_Bag_13", item = 10959 },
        redbag = { icon = "Interface\\Icons\\INV_Misc_Bag_22", item = 226697 },
        post = { icon = "Interface\\Icons\\INV_Misc_Bag_18", item = 260307 },
    }
    local ok = true
    local count = 0
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.group == "Extra" then
            count = count + 1
            local want = expected[guide.id]
            if not want or guide.icon ~= want.icon or guide.item ~= want.item then
                ok = false
            end
        end
    end
    check("every Extra guide carries its reward item icon", ok and count == 6)
    check("Extra icons are the reward item textures",
        JustLevelGuides.ById("sleepingbag").icon == expected.sleepingbag.icon
        and JustLevelGuides.ById("knapsack").icon == expected.knapsack.icon
        and JustLevelGuides.ById("discs").icon == expected.discs.icon
        and JustLevelGuides.ById("demon").icon == expected.demon.icon
        and JustLevelGuides.ById("redbag").icon == expected.redbag.icon
        and JustLevelGuides.ById("post").icon == expected.post.icon)
    check("Extra guides name the reward item for the icon tooltip",
        JustLevelGuides.ById("sleepingbag").item == 211527
        and JustLevelGuides.ById("knapsack").item == 11324
        and JustLevelGuides.ById("discs").item == 9587
        and JustLevelGuides.ById("demon").item == 10959
        and JustLevelGuides.ById("redbag").item == 226697
        and JustLevelGuides.ById("post").item == 260307)
    check("an Extra tab keeps room beside its icon",
        JustLevelUI.TabWidth("Cozy Sleeping Bag", expected.sleepingbag.icon)
            == JustLevelUI.TabWidth("Cozy Sleeping Bag") + 18)
end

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

local function checkClassIcons()
    local classIconOk = true
    local classIconCount = 0
    local seenClassIcon = {}
    for i = 1, #JustLevelGuides.CLASS do
        local guide = JustLevelGuides.CLASS[i]
        local icon = JustLevelGuides.ClassIcon(guide.class)
        if guide.icon ~= icon or type(icon) ~= "string" then
            classIconOk = false
        else
            classIconCount = classIconCount + 1
            seenClassIcon[guide.class] = icon
        end
    end
    local classIconClasses = 0
    for _ in pairs(seenClassIcon) do
        classIconClasses = classIconClasses + 1
    end
    check("every class chain carries its class icon", classIconOk and classIconCount == #JustLevelGuides.CLASS and classIconClasses == 9)
    check("class icons are the class crests",
        JustLevelGuides.ById("class-3100-1").icon == "Interface\\Icons\\ClassIcon_Warrior"
        and seenClassIcon.WARRIOR == "Interface\\Icons\\ClassIcon_Warrior"
        and seenClassIcon.PALADIN == "Interface\\Icons\\ClassIcon_Paladin"
        and seenClassIcon.HUNTER == "Interface\\Icons\\ClassIcon_Hunter"
        and seenClassIcon.ROGUE == "Interface\\Icons\\ClassIcon_Rogue"
        and seenClassIcon.PRIEST == "Interface\\Icons\\ClassIcon_Priest"
        and seenClassIcon.SHAMAN == "Interface\\Icons\\ClassIcon_Shaman"
        and seenClassIcon.MAGE == "Interface\\Icons\\ClassIcon_Mage"
        and seenClassIcon.WARLOCK == "Interface\\Icons\\ClassIcon_Warlock"
        and seenClassIcon.DRUID == "Interface\\Icons\\ClassIcon_Druid"
        and JustLevelGuides.ClassIcon("DEATHKNIGHT") == nil
        and JustLevelGuides.ClassIcon(nil) == nil)
    check("a class tab keeps room beside its icon",
        JustLevelUI.TabWidth("Simple Letter", JustLevelGuides.ById("class-3100-1").icon) == JustLevelUI.TabWidth("Simple Letter") + 18)
end
checkClassIcons()

local bart = classGuides(human, "bartleby")
check("bartleby is the human defensive chain", #bart == 1 and bart[1].id == "class-1667-all")
check("horde warriors do not get bartleby", #classGuides(orc, "bartleby") == 0)

local defense = JustLevelGuides.ClassChain(bart[1].id, human, {}, {}, {})
check("defensive chain starts with the training letter", defense[1].map == 1453 and defense[1].kind == "pickup" and defense[1].questId == 1638)
check("defensive chain ends on Dead-tooth Jack", defense[#defense].questId == 1667)

local accepted = JustLevelGuides.ClassChain(bart[1].id, human, { [1638] = true }, { [1639] = true }, {})
check("an accepted bartleby quest skips the accept", accepted[1].questId == 1639 and accepted[1].kind == "turnin")

local defenseDone = { [1638] = true, [1639] = true, [1640] = true, [1665] = true, [1666] = true, [1667] = true }
check("a finished defensive chain is empty", #JustLevelGuides.ClassChain(bart[1].id, human, defenseDone, {}, {}) == 0)

do
    local function sameQuestIds(id, expected)
        local guide = JustLevelGuides.ById(id)
        if not guide or guide.id ~= id or #guide.quests ~= #expected then
            return false
        end
        for i = 1, #expected do
            if guide.quests[i].id ~= expected[i] then
                return false
            end
        end
        return true
    end
    local function rewardOf(id)
        local guide = JustLevelGuides.ById(id)
        return guide and guide.reward
    end

    check("the training letter opens the defensive chain", JustLevelGuides.ById("class-1638-all").id == "class-1667-all")
    local oldLetter = JustLevelGuides.ClassChain("class-1638-all", human, {}, {}, {})
    check("an old training tab still walks the chain", oldLetter[1] and oldLetter[1].questId == 1638 and oldLetter[#oldLetter].questId == 1667)
    local training = classGuides(human, "a warrior's training")
    check("search finds the training letter on the defensive chain", #training == 1 and training[1].id == "class-1667-all")
    check("the defensive chain is one card", sameQuestIds("class-1667-all", { 1638, 1639, 1640, 1665, 1666, 1667 }))

    local stance = rewardOf("class-1667-all")
    check("defensive stance sits beside the class icon",
        JustLevelGuides.ById("class-1667-all").icon == "Interface\\Icons\\ClassIcon_Warrior"
        and stance and stance.kind == "spell" and stance.id == 71)
    check("a reward icon widens the class tab",
        JustLevelUI.TabWidth("Dead-tooth Jack", JustLevelGuides.ById("class-1667-all").icon, JustLevelGuides.RewardTexture(stance))
            == JustLevelUI.TabWidth("Dead-tooth Jack") + 36)
    check("the other defensive chains teach the stance",
        rewardOf("class-1682-all") and rewardOf("class-1682-all").id == 71
        and rewardOf("class-1693-all") and rewardOf("class-1693-all").id == 71
        and rewardOf("class-1503-all") and rewardOf("class-1503-all").id == 71
        and rewardOf("class-1822-all") and rewardOf("class-1822-all").id == 71)
    check("a starter letter has no reward icon", rewardOf("class-3100-1") == nil)

    check("the charger quests are one card",
        JustLevelGuides.ById("class-7640-all").id == "class-7666-all"
        and JustLevelGuides.ById("class-7648-all").id == "class-7666-all"
        and sameQuestIds("class-7666-all", { 7637, 7639, 7640, 7641, 7642, 7648, 7643, 7644, 7646, 7647, 7666 }))
    local charger = rewardOf("class-7666-all")
    check("the charger card teaches summon charger", charger and charger.kind == "spell" and charger.id == 23215)
    check("the horse feed stays its own card", JustLevelGuides.ById("class-7645-all").id == "class-7645-all")

    check("the fel orb and infernal orb stay separate", JustLevelGuides.ById("class-4964-all").id ~= JustLevelGuides.ById("class-4975-all").id)
    check("each orb card keeps the cleansed orb lead-in",
        sameQuestIds("class-4964-all", { 4965, 1799, 4962, 4961, 4976, 4964 })
        and sameQuestIds("class-4975-all", { 4965, 1799, 4963, 4961, 4976, 4975 }))
    check("the cleansed orb card opens the fel orb", JustLevelGuides.ById("class-4976-all").id == "class-4964-all")

    check("the earth sapta stays its own card", JustLevelGuides.ById("class-1463-all").id == "class-1463-all")
    check("essence of the exile stays its own card", JustLevelGuides.ById("class-1714-all").id == "class-1714-all")
    check("whirlwind shows berserker stance", rewardOf("class-1792-all") and rewardOf("class-1792-all").kind == "spell" and rewardOf("class-1792-all").id == 2458)
    check("call of earth shows stoneskin totem", rewardOf("class-1518-all") and rewardOf("class-1518-all").id == 8071)
    check("call of air shows the air totem", rewardOf("class-1531-all") and rewardOf("class-1531-all").kind == "item" and rewardOf("class-1531-all").id == 5178)
    check("desperate prayer shows the spell", rewardOf("class-5634-5") and rewardOf("class-5634-5").id == 19338)
    check("dreamwalker wristguards show the bracers", rewardOf("class-9093-all") and rewardOf("class-9093-all").kind == "item" and rewardOf("class-9093-all").id == 22495)
    check("mirror lake has no single reward", rewardOf("class-1861-all") == nil)
end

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

check("a short tab stays at the floor", JustLevelUI.TabWidth("Leveling") == 84)
check("the leveling guide keeps its tab name", JustLevelGuides.ById("dynamic").name == "Leveling")
check("a profession tab keeps room beside its icon", JustLevelUI.TabWidth("Leatherworking", "Interface\\Icons\\Trade_LeatherWorking") == JustLevelUI.TabWidth("Leatherworking") + 18)
check("an empty icon does not widen the tab", JustLevelUI.TabWidth("Alchemy", "") == JustLevelUI.TabWidth("Alchemy"))
check("an empty reward icon does not widen the tab", JustLevelUI.TabWidth("Alchemy", "icon", "") == JustLevelUI.TabWidth("Alchemy", "icon"))
check("a long tab grows by the icon and still caps", JustLevelUI.TabWidth(string.rep("W", 30), "icon") == JustLevelUI.TabWidth(string.rep("W", 30)) + 18)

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

do
    local original = { "a", "b", "c" }
    local moved = JustLevelUI.MoveTab(original, 1, 3)
    check("moving a tab returns the new order", sameList(moved, { "b", "c", "a" }))
    check("moving a tab leaves the old list alone", sameList(original, { "a", "b", "c" }))
end
check("moving a tab to the front shifts the rest", sameList(JustLevelUI.MoveTab({ "a", "b", "c", "d" }, 4, 1), { "d", "a", "b", "c" }))
check("moving a tab to the end shifts the rest", sameList(JustLevelUI.MoveTab({ "a", "b", "c", "d" }, 2, 4), { "a", "c", "d", "b" }))
check("the same slot keeps the tab list", sameList(JustLevelUI.MoveTab({ "a", "b" }, 1, 1), { "a", "b" }))
check("a bad slot keeps the tab list", sameList(JustLevelUI.MoveTab({ "a", "b" }, 1, 5), { "a", "b" }))
check("a missing tab list is empty", sameList(JustLevelUI.MoveTab(nil, 1, 2), {}))
check("one tab has nothing to reorder", sameList(JustLevelUI.MoveTab({ "a" }, 1, 1), { "a" }))

check("the pointer stays on the grabbed tab before the next center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 149, 1) == 1)
check("the pointer takes the next tab at its center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 1) == 2)
check("the pointer takes the last tab at its center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 250, 1) == 3)
check("a tab dropped on itself stays", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 2) == 2)
check("passing the previous center moves the tab left", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 50, 3) == 1)
check("just short of the next center stays put", JustLevelUI.TabDropIndex({ 100, 100 }, 4, 153, 1) == 1)
check("the next center includes the gap", JustLevelUI.TabDropIndex({ 100, 100 }, 4, 154, 1) == 2)
check("a landed tab does not jump back", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 2) == 2)
check("no tabs has one drop slot", JustLevelUI.TabDropIndex({}, 3, 10, 1) == 1)
check("a missing width list has one drop slot", JustLevelUI.TabDropIndex(nil, 0, 0, 1) == 1)
check("a missing drag index uses the first tab", JustLevelUI.TabDropIndex({ 40, 40 }, 0, 0, nil) == 1)
check("a drag index past the end uses the last tab", JustLevelUI.TabDropIndex({ 100, 100 }, 0, 1000, 50) == 2)

do
    local widthOf = { a = 80, b = 140, c = 60 }
    local function place(cursor)
        local order = { "a", "b", "c" }
        local steps = 0
        while steps < 6 do
            local widths = {}
            local from
            for i = 1, #order do
                widths[i] = widthOf[order[i]]
                if order[i] == "b" then
                    from = i
                end
            end
            local to = JustLevelUI.TabDropIndex(widths, 4, cursor, from)
            if to == from then
                return order, steps
            end
            order = JustLevelUI.MoveTab(order, from, to)
            steps = steps + 1
        end
        return order, steps
    end
    local right, rightSteps = place(258)
    check("dragging past the next center lands and stays", sameList(right, { "a", "c", "b" }) and rightSteps == 1)
    local left, leftSteps = place(10)
    check("dragging past the previous center moves that tab first", sameList(left, { "b", "a", "c" }) and leftSteps == 1)
    local mid, midSteps = place(100)
    check("between centers the dragged tab does not move", sameList(mid, { "a", "b", "c" }) and midSteps == 0)
end

check("a drag in the middle of the tabs does not scroll", JustLevelUI.TabDragScroll(40, 200, 100, 220, 24, 200, 0.5) == 40)
check("a drag on the left edge scrolls backward", JustLevelUI.TabDragScroll(80, 200, 10, 220, 24, 200, 0.25) == 30)
check("a drag on the right edge scrolls forward", JustLevelUI.TabDragScroll(40, 200, 210, 220, 24, 200, 0.25) == 90)
check("a left drag stops at the first tab", JustLevelUI.TabDragScroll(10, 200, 0, 220, 24, 200, 1) == 0)
check("a right drag stops at the last tab", JustLevelUI.TabDragScroll(180, 200, 210, 220, 24, 100, 1) == 200)
check("no overflow means the drag does not scroll", JustLevelUI.TabDragScroll(0, 0, 0, 220, 24, 200, 1) == 0)
check("a missing drag scroll stays put", JustLevelUI.TabDragScroll(nil, nil, nil, nil, nil, nil, nil) == 0)

check("options open through the secure client call", JustLevelUI.OptionsOpenPlan({
    securecall = true,
    clientOpen = true,
    legacyOpen = true,
}) == "secure")
check("options wait until combat ends", JustLevelUI.OptionsOpenPlan({
    inCombat = true,
    securecall = true,
    clientOpen = true,
}) == "defer")
check("options use the old window when the client opener is missing", JustLevelUI.OptionsOpenPlan({
    legacyOpen = true,
}) == "legacy")
check("options have no opener when the client offers none", JustLevelUI.OptionsOpenPlan({}) == nil)
check("a missing options plan stays closed", JustLevelUI.OptionsOpenPlan(nil) == nil)

do
    local left, bottom, width, height = JustLevelUI.TargetDragRect(100, 80, 10, 20, 240, 60, 1920, 1080)
    check("a drag keeps the grab point under the cursor", left == 90 and bottom == 60 and width == 240 and height == 60)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(0, 0, 30, 40, 240, 60, 1920, 1080)
    check("a drag stays on the left and bottom edges", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(5000, 5000, 0, 0, 240, 60, 800, 600)
    check("a drag stays on the right and top edges", left == 560 and bottom == 540)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(100, 100, 0, 0, 2000, 2000, 800, 600)
    check("a drag bigger than the screen pins to the origin", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(nil, nil, nil, nil, 10, 10, 100, 100)
    check("a missing cursor starts the drag at the origin", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(40, 25, 10, 5, 20, 10)
    check("a drag with no screen stays on the grab", left == 30 and bottom == 20)
end
check("combat drag draws the outline", JustLevelUI.TargetDragAction("start", true) == "outline")
check("combat drag keeps the outline moving", JustLevelUI.TargetDragAction("move", true) == "outline")
check("a combat drop waits for the window", JustLevelUI.TargetDragAction("stop", true) == "defer")
check("the window stays put until combat ends", JustLevelUI.TargetDragAction("apply", true) == "wait")
check("a quiet drag moves the window", JustLevelUI.TargetDragAction("start", false) == "frame")
check("a quiet drag keeps moving the window", JustLevelUI.TargetDragAction("move", false) == "frame")
check("a quiet drop places the window", JustLevelUI.TargetDragAction("stop", false) == "place")
check("combat ending places the window", JustLevelUI.TargetDragAction("apply", false) == "place")
check("an unknown drag phase waits", JustLevelUI.TargetDragAction("nope", false) == "wait")
check("a missing drag phase waits", JustLevelUI.TargetDragAction(nil, true) == "wait")
check("a kill row already at height stays put in combat", JustLevelUI.TargetHeightAction(32, 32, true) == "keep")
check("a talk row already at height stays put in combat", JustLevelUI.TargetHeightAction(36, 36, true) == "keep")
check("a fractional matching height stays put in combat", JustLevelUI.TargetHeightAction(32.2, 32, true) == "keep")
check("a combat height change waits", JustLevelUI.TargetHeightAction(36, 32, true) == "defer")
check("a missing height waits in combat", JustLevelUI.TargetHeightAction(nil, 32, true) == "defer")
check("a quiet height change resizes", JustLevelUI.TargetHeightAction(36, 32, false) == "resize")
check("a quiet matching height stays put", JustLevelUI.TargetHeightAction(32, 32, false) == "keep")
check("a missing height resizes out of combat", JustLevelUI.TargetHeightAction(nil, 36, false) == "resize")
check("a missing wanted height stays put", JustLevelUI.TargetHeightAction(32, nil, true) == "keep")
check("a quest item already on the log stays put in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "keep")
check("a fractional quest item anchor stays put in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8.2, y = -49.8,
}, true) == "keep")
check("a quest item already on the log stays put out of combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, false) == "keep")
check("an unanchored quest item waits in combat", JustLevelUI.ItemButtonAnchorAction(nil, true) == "defer")
check("a quest item on the wrong parent waits in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = false, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "defer")
check("a quest item with an extra point waits in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 2, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "defer")
check("an unanchored quest item is placed out of combat", JustLevelUI.ItemButtonAnchorAction(nil, false) == "place")
check("a quest item on the wrong parent is placed out of combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = false, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, false) == "place")
check("the quest log drag is idle at load", JustLevelUI.PaneDragPending() == false)
check("the target drag is idle at load", JustLevelUI.TargetDragPending() == false)

do
    local anchor = -(22 + 4 + 36 + 4 + 36 + 4 + 36 + 4)
    local content = JustLevelUI.TargetContentHeight(anchor)
    local rowsBottom = 22 + 4 + 36 + 4 + 36 + 4 + 36
    check("three targets leave the corner grip clear of the last row", content - rowsBottom >= 18 and content == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(nil, nil, 164, 1920, 1080)
    check("a target window starts at the list size", w == 240 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(0, 0, 164, 1920, 1080)
    check("a cleared target size uses the list size", w == 240 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(180, nil, 164, 1920, 1080)
    check("a saved target width is kept and the list sets the height", w == 180 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(100, 40, 164, 1920, 1080)
    check("a target window stays wide enough and tall enough for the list", w == 160 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(420, 260, 164, 1920, 1080)
    check("a taller target window keeps the extra room", w == 420 and h == 260)
end
do
    local w, h = JustLevelUI.TargetPaneSize(4000, 4000, 164, 800, 600)
    check("a target window stays on the screen", w == 800 and h == 600)
end
check("a target window hugging the list forgets the height", JustLevelUI.TargetSavedHeight(164, 164) == nil)
check("a slightly off hug still follows the list", JustLevelUI.TargetSavedHeight(165, 164) == nil)
check("extra target height is remembered", JustLevelUI.TargetSavedHeight(260, 164) == 260)
check("a missing target height follows the list", JustLevelUI.TargetSavedHeight(nil, 164) == nil)

local tocFile = io.open("JustLevel.toc", "r")
local toc = tocFile:read("*a")
tocFile:close()
local listed = {}
for name in toc:gmatch("Dungeons/(%d+%-%d+/[%w_]+%.lua)") do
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
    local band = JustLevelGuides.LevelBracket(dungeon.minLevel)
    local folder = listed[i]:match("^(%d+%-%d+)/")
    if guide.id ~= dungeon.id or guide.group ~= "Dungeons " .. band or folder ~= band then
        levelOrder = false
    end
end
check("dungeon guides are unique, leveled, and have an entrance", levelOrder)

do
local dungeonIds = JustLevelGuides.DungeonIdList()
check("dungeon ids match the registered list", #dungeonIds == #JustLevelGuides.DUNGEON_LIST and dungeonIds[1] == JustLevelGuides.DUNGEON_LIST[1].id)
local choices = JustLevelGuides.DungeonChoices()
check("instance choices cover every dungeon", #choices == #JustLevelGuides.DUNGEON_LIST)
check("instance choices start in the first bracket", choices[1].band == "1-19" and choices[1].id ~= nil)
local rfcOwners = JustLevelGuides.DungeonsOwning(2437)
check("ragefire owns its area", #rfcOwners == 1 and rfcOwners[1] == "rfc")
check("an outdoor zone owns no dungeon", #JustLevelGuides.DungeonsOwning(12) == 0)
check("molten core attune is an attune quest", JustLevelGuides.IsAttuneQuest(7848) and JustLevelGuides.IsAttuneQuest(7487))
check("a normal dungeon quest is not attune", not JustLevelGuides.IsAttuneQuest(109) and not JustLevelGuides.IsAttuneQuest(nil))
check("onyxia quests share the onyxia attune id", JustLevelGuides.AttuneIdForQuest(4182) == "onyxia")
check("molten core quests use the moltencore id", JustLevelGuides.AttuneIdForQuest(7848) == "moltencore")
local attuneChoices = JustLevelGuides.AttuneChoices()
check("attune choices are Onyxia and Molten Core", #attuneChoices == 2 and attuneChoices[1].id == "onyxia" and attuneChoices[2].id == "moltencore")
end

check("a dungeon enters its decade", JustLevelGuides.LevelBracket(1) == "1-19" and JustLevelGuides.LevelBracket(19) == "1-19" and JustLevelGuides.LevelBracket(20) == "20-29")
check("endgame dungeons share 50-60", JustLevelGuides.LevelBracket(50) == "50-60" and JustLevelGuides.LevelBracket(60) == "50-60")

local profFilesOk = #professionFiles == 12
for i = 1, #professionFiles do
    local base = professionFiles[i]:match("^([%w_]+)%.lua$")
    local name = (base == "FirstAid") and "First Aid" or base
    local guide = name and JustLevelGuides.ById(JustLevelGuides.ProfessionId(name))
    if not guide or guide.group ~= "Professions" or guide.profession ~= name or not JustLevelProfessions.Known(name) then
        profFilesOk = false
    end
end
check("toc loads a file for each profession", profFilesOk)

local extraIds = {
    CozySleepingBag = "sleepingbag",
    ExplorersKnapsack = "knapsack",
    ThawpeltSack = "discs",
    DemonHideSack = "demon",
    RedBag = "redbag",
    HyjalPostalSatchel = "post",
}
local extraFilesOk = #extraFiles == 6
for i = 1, #extraFiles do
    local base = extraFiles[i]:match("^([%w_]+)%.lua$")
    local id = extraIds[base]
    local guide = id and JustLevelGuides.ById(id)
    if not guide or guide.group ~= "Extra" or not JustLevelGuides.QUESTS[guide.id] then
        extraFilesOk = false
    end
end
check("toc loads a file for each extra guide", extraFilesOk)

local function headerTexts(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "header" then
            list[#list + 1] = rows[i].text
        end
    end
    return list
end

local function guideIds(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end

check("dungeon brackets follow Leveling", sameList(headerTexts(JustLevelGuides.Query("")), {
    "Leveling",
    "Dungeons",
    "1-19",
    "20-29",
    "30-39",
    "40-49",
    "50-60",
    "Extra",
    "Professions",
    "Attune",
}))

local function rowFor(rows, text, id)
    for i = 1, #rows do
        local row = rows[i]
        if text and row.kind == "header" and row.text == text then
            return row
        end
        if id and row.guide and row.guide.id == id then
            return row
        end
    end
end

local openTree = JustLevelGuides.Query("")
local dungeonsHeader = rowFor(openTree, "Dungeons")
local earlyHeader = rowFor(openTree, "1-19")
local rfcRow = rowFor(openTree, nil, "rfc")
check("dungeon brackets sit under Dungeons",
    dungeonsHeader and dungeonsHeader.depth == 0 and dungeonsHeader.path == "Dungeons" and dungeonsHeader.open
    and earlyHeader and earlyHeader.depth == 1 and earlyHeader.path == "Dungeons/1-19"
    and rfcRow and rfcRow.depth == 2
    and rowFor(openTree, nil, "dungeon") == nil)

local shutBands = JustLevelGuides.Query("", nil, nil, { Dungeons = false })
check("a closed Dungeons folder hides the brackets", not rowFor(shutBands, "1-19") and not rowFor(shutBands, nil, "rfc"))

local shutEarly = JustLevelGuides.Query("", nil, nil, { ["Dungeons/1-19"] = false })
check("a closed bracket hides its dungeons",
    rowFor(shutEarly, "1-19") and not rowFor(shutEarly, "1-19").open
    and not rowFor(shutEarly, nil, "rfc")
    and rowFor(shutEarly, nil, "sfk"))

check("the 1-19 bracket is the early dungeons", sameList(guideIds(JustLevelGuides.Query("Dungeons 1-19")), {
    "hall-of-thanes",
    "rfc",
    "ruins-of-lordaeron",
    "wc",
    "deadmines",
}))

check("the 30-39 bracket is the mid dungeons", sameList(guideIds(JustLevelGuides.Query("Dungeons 30-39")), {
    "sm",
    "drowned-city",
    "rfd",
}))

;(function()
    local function dungeonRange(id, minLevel, maxLevel, band)
        local dungeon = JustLevelGuides.DungeonById(id)
        local guide = JustLevelGuides.ById(id)
        return dungeon and guide
            and dungeon.minLevel == minLevel and dungeon.maxLevel == maxLevel
            and guide.group == "Dungeons " .. band
    end

    check("hall of thanes is 13-18 in 1-19", dungeonRange("hall-of-thanes", 13, 18, "1-19"))
    check("ragefire chasm is 13-18 in 1-19", dungeonRange("rfc", 13, 18, "1-19"))
    check("ruins of lordaeron is 15-20 in 1-19", dungeonRange("ruins-of-lordaeron", 15, 20, "1-19"))
    check("wailing caverns is 17-24 in 1-19", dungeonRange("wc", 17, 24, "1-19"))
    check("the deadmines is 17-26 in 1-19", dungeonRange("deadmines", 17, 26, "1-19"))
    check("shadowfang keep is 22-30 in 20-29", dungeonRange("sfk", 22, 30, "20-29"))
    check("blackfathom deeps is 24-32 in 20-29", dungeonRange("bfd", 24, 32, "20-29"))
    check("the stockade is 24-32 in 20-29", dungeonRange("stockade", 24, 32, "20-29"))
    check("excavation site is 26-31 in 20-29", dungeonRange("excavation-site", 26, 31, "20-29"))
    check("city of dalaran is 28-33 in 20-29", dungeonRange("dalaran", 28, 33, "20-29"))
    check("gnomeregan is 29-38 in 20-29", dungeonRange("gnomeregan", 29, 38, "20-29"))
    check("razorfen kraul is 29-38 in 20-29", dungeonRange("rfk", 29, 38, "20-29"))
    check("scarlet monastery is 33-41 in 30-39", dungeonRange("sm", 33, 41, "30-39"))
    check("the drowned city is 35-40 in 30-39", dungeonRange("drowned-city", 35, 40, "30-39"))
    check("razorfen downs is 37-46 in 30-39", dungeonRange("rfd", 37, 46, "30-39"))
end)()

local warriorHeaders = headerTexts(JustLevelGuides.Query("", human))
check("class chains follow the dungeon brackets", warriorHeaders[#warriorHeaders] == "Warrior" and warriorHeaders[8] == "Extra")

local rfc = JustLevelGuides.DungeonById("rfc")
check("ragefire is horde", rfc.faction == "Horde" and rfc.areaSet[2437])
local grouped = JustLevelGuides.QuestsByDungeon({
    { id = 10, zone = 2437 },
    { id = 11, zone = 1, parent = 1581 },
    { id = 11, zone = 1581 },
    { id = 12, zone = 99999 },
})
check("a zone quest is grouped under its dungeon", #grouped.rfc == 1 and grouped.rfc[1] == 10)
check("a quest matched by zone and parent is kept once", #grouped.deadmines == 1 and grouped.deadmines[1] == 11)
check("an unrelated quest is not grouped", #grouped.rfc == 1 and #grouped.deadmines == 1)
grouped = JustLevelGuides.QuestsByDungeon({
    { id = 96391, zone = 12, drops = { 16919 } },
    { id = 3000, zone = 0, drops = { 1581 } },
    { id = 4000, zone = 12, drops = { 12 } },
})
check("an item drop area claims its dungeon", #grouped["hall-of-thanes"] == 1 and grouped["hall-of-thanes"][1] == 96391)
check("another instance claims its own drop", #grouped.deadmines == 1 and grouped.deadmines[1] == 3000)
check("a world drop claims no dungeon", #grouped["hall-of-thanes"] == 1 and #grouped.deadmines == 1)
grouped = JustLevelGuides.QuestsByDungeon({
    { id = 96392, zone = 1, work = { 16919 } },
    { id = 3001, zone = 12, work = { 12 } },
})
check("work inside a dungeon claims it", #grouped["hall-of-thanes"] == 1 and grouped["hall-of-thanes"][1] == 96392)
check("work outside a dungeon claims none", #grouped["hall-of-thanes"] == 1 and #grouped.deadmines == 0)
check("slash finds ragefire", JustLevelGuides.Find("rfc").id == "rfc")
check("dungeon quests is not a guide name", JustLevelGuides.Find("dungeon") == nil and JustLevelGuides.Find("dungeon quests") == nil)
check("slash finds the deadmines", JustLevelGuides.Find("the deadmines").id == "deadmines")
check("the deadmines chain is finished outside", (function()
    local dead = JustLevelGuides.DungeonById("deadmines")
    return dead.outside[153] and dead.outside[65] and dead.outside[2041] and dead.outside[92742]
        and not dead.outside[167] and not dead.outside[168] and not dead.outside[214]
end)())
check("the scarlet chain starts at brother anton", (function()
    local sm = JustLevelGuides.DungeonById("sm")
    return sm.outside[6141] and sm.outside[261] and sm.outside[1052]
        and not sm.outside[1053]
end)())
check("the hall chain keeps the underground map", (function()
    local hall = JustLevelGuides.DungeonById("hall-of-thanes")
    return hall.outside[96391] and not hall.outside[96408]
end)())
check("scourge of the downs is finished inside", (function()
    local downs = JustLevelGuides.DungeonById("rfd")
    return downs.outside[6522] and not downs.outside[3523]
end)())
check("lost in the thicket is finished inside", (function()
    local dig = JustLevelGuides.DungeonById("excavation-site")
    return dig.areaSet[17732] and dig.outside[95663] and not dig.outside[95647]
end)())
check("forever dungeon zones match the game files", (function()
    local ruins = JustLevelGuides.DungeonById("ruins-of-lordaeron")
    local krol = JustLevelGuides.DungeonById("kroldok")
    local hold = JustLevelGuides.DungeonById("blackmaw")
    local terrace = JustLevelGuides.DungeonById("shapers-terrace")
    return ruins.areaSet[153] and ruins.areaSet[16612] and not ruins.areaSet[16611]
        and krol.areaSet[17780] and not krol.areaSet[16842]
        and hold.areaSet[1216] and hold.areaSet[17311] and not hold.areaSet[16554]
        and terrace.areaSet[16985] and terrace.areaSet[16619] and not terrace.areaSet[16667]
end)())
check("onyxia attunement stays off the dungeon chains",
    not JustLevelGuides.DungeonById("brd").outside[4182]
    and not JustLevelGuides.DungeonById("brs").outside[6502]
    and not JustLevelGuides.DungeonById("brs").outside[4322])
check("one-off chains have no slash command",
    JustLevelGuides.Find("knapsack") == nil
    and JustLevelGuides.Find("bag") == nil
    and JustLevelGuides.Find("cozy sleeping bag") == nil
    and JustLevelGuides.Find("red bag") == nil)
local lbrsRows = JustLevelGuides.Query("lbrs")
check("search finds an alias",
    lbrsRows[1].text == "Dungeons" and lbrsRows[1].depth == 0
    and lbrsRows[2].text == "50-60" and lbrsRows[2].depth == 1
    and lbrsRows[3].guide.id == "brs" and lbrsRows[3].depth == 2)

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

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("an inside drop follows the entrance", route[1].key == "near" and route[2].kind == "enter" and route[3].key == "loot")

origin.calls = 0
route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "one", map = 2437, x = 0.2, y = 0.2, kind = "kill", insideDungeon = true },
    { key = "two", map = 2437, x = 0.8, y = 0.8, kind = "item", insideDungeon = true },
}, origin, function(from, to)
    origin.calls = origin.calls + 1
    return hop(from, to)
end, nil)
check("inside quests are the entrance, not extra hops",
    route[1].kind == "enter" and route[2].key == "one" and route[3].key == "two" and origin.calls == 1)
origin.calls = nil

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "use", kind = "pickup", activateItem = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("a held starter is used before the other pickups and the door",
    route[1].key == "use" and route[2].key == "near" and route[3].kind == "enter" and route[4].key == "loot")

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
    { key = "hand", map = 1454, x = 0.9, y = 0.5, kind = "turnin" },
}, origin, hop, nil)
check("a finished quest turns in before a closer pickup",
    route[1].key == "hand" and route[2].key == "near" and route[3].kind == "enter")

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "turnin" },
    { key = "chain", map = 1454, x = 0.9, y = 0.5, kind = "turnin", beforeDungeon = true },
}, origin, hop, nil)
check("a dungeon chain turn-in leads a closer unrelated turn-in",
    route[1].key == "chain" and route[2].key == "near" and route[3].kind == "enter")

already = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, { map = 2437, x = 0.4, y = 0.4 }, hop, nil, true)
check("inside, the drop leads and the entrance is gone", already[1].key == "loot" and already[2].key == "near" and #already == 2)

local brd = JustLevelGuides.DungeonById("brd")
local gorge = JustLevelGuides.DungeonRoute(brd, {}, { map = 1427, x = 0.3, y = 0.8 }, hop, nil)
local steppes = JustLevelGuides.DungeonRoute(brd, {}, { map = 1428, x = 0.3, y = 0.4 }, hop, nil)
check("blackrock uses the nearer mountain door", gorge[1].map == 1427 and steppes[1].map == 1428)

local function guideIds(player, text)
    local rows = JustLevelGuides.Query(text or "", player)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end

local function hasId(list, id)
    for i = 1, #list do
        if list[i] == id then
            return true
        end
    end
    return false
end

local function findStep(steps, questId, kind)
    for i = 1, #steps do
        if steps[i].questId == questId and (not kind or steps[i].kind == kind) then
            return steps[i]
        end
    end
end

local attuneRows = JustLevelGuides.Query("attune")
local attuneHeader = false
for i = 1, #attuneRows do
    if attuneRows[i].kind == "header" and attuneRows[i].text == "Attune" then
        attuneHeader = true
    end
end
check("attune is a guide section", attuneHeader)

do
    local attuneByFile = {
        Onyxia = { "onyxia-alliance", "onyxia-horde" },
        MoltenCore = { "moltencore" },
    }
    local names = {}
    for name in toc:gmatch("Attune/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local apiAt = toc:find("JustLevelAttune.lua", 1, true)
    local onyxiaAt = toc:find("Attune/Onyxia.lua", 1, true)
    local coreAt = toc:find("Attune/MoltenCore.lua", 1, true)
    local attuneFilesOk = #names == 2 and apiAt and onyxiaAt and coreAt and apiAt < onyxiaAt and onyxiaAt < coreAt
    for i = 1, #names do
        local base = names[i]:match("^([%w_]+)%.lua$")
        local ids = attuneByFile[base]
        if not ids then
            attuneFilesOk = false
        else
            for j = 1, #ids do
                local guide = JustLevelGuides.ById(ids[j])
                if guide.id ~= ids[j] or guide.group ~= "Attune" or not guide.attune then
                    attuneFilesOk = false
                end
            end
        end
    end
    check("toc loads Onyxia and Molten Core", attuneFilesOk)
end

local both = guideIds(nil, "onyxia")
check("both onyxia chains show until a character is known", hasId(both, "onyxia-alliance") and hasId(both, "onyxia-horde"))

local alliancePlayer = { faction = "Alliance" }
local hordePlayer = { faction = "Horde" }
local allianceIds = guideIds(alliancePlayer, "attune")
local hordeIds = guideIds(hordePlayer, "attune")
check("alliance attune is Onyxia and Molten Core", hasId(allianceIds, "onyxia-alliance") and hasId(allianceIds, "moltencore") and not hasId(allianceIds, "onyxia-horde"))
check("horde attune is Onyxia and Molten Core", hasId(hordeIds, "onyxia-horde") and hasId(hordeIds, "moltencore") and not hasId(hordeIds, "onyxia-alliance"))

local allianceChain = JustLevelGuides.ClassChain("onyxia-alliance", alliancePlayer, {}, {}, {})
check("alliance onyxia starts with Helendis", allianceChain[1].map == 1428 and allianceChain[1].kind == "pickup" and allianceChain[1].questId == 4182)
check("the dragonkin are the next step", allianceChain[2].kind == "kill" and allianceChain[2].map == 1428)
local haleh = findStep(allianceChain, 6501, "turnin")
check("the dragon's eye goes to Haleh", haleh and haleh.map == 1452 and haleh.x > 0.54 and haleh.x < 0.55)
local jail = findStep(allianceChain, 4322, "escort")
local masquerade = findStep(allianceChain, 6403, "escort")
check("windsor's walks stay in the chain", jail and masquerade and jail.map == 1428 and masquerade.map == 1453)
local amulet = findStep(allianceChain, 6502, "kill")
check("the amulet ends on Drakkisath", amulet and amulet.targets and amulet.targets[1].name == "General Drakkisath")

local allianceDone = {}
local allianceGuide = JustLevelGuides.ById("onyxia-alliance")
for i = 1, #allianceGuide.quests do
    allianceDone[allianceGuide.quests[i].id] = true
end
check("a finished alliance chain is empty", #JustLevelGuides.ClassChain("onyxia-alliance", alliancePlayer, allianceDone, {}, {}) == 0)

local hordeChain = JustLevelGuides.ClassChain("onyxia-horde", hordePlayer, {}, {}, {})
check("horde onyxia starts in Kargath", hordeChain[1].map == 1418 and hordeChain[1].questId == 98325 and hordeChain[1].kind == "talk")
local command = findStep(hordeChain, 4903, "pickup")
check("warlord's command uses Goretooth's item", command and command.item and command.item.id == 12563)
local axtroz = findStep(hordeChain, 6585, "kill")
check("axtroz is on the wetlands road", axtroz and axtroz.map == 1437 and axtroz.x > 0.8)
local ember = findStep(hordeChain, 6570, "turnin")
check("emberstrife is a talk, not an item button", ember and ember.map == 1445 and not ember.item)
check("the horde amulet comes from Rexxar", findStep(hordeChain, 6602, "turnin") and findStep(hordeChain, 6602, "turnin").npcId == 10182)

local coreChain = JustLevelGuides.ClassChain("moltencore", alliancePlayer, {}, {}, {})
check("molten core starts at Lothos", coreChain[1].kind == "pickup" and coreChain[1].questId == 7848 and coreChain[1].npcId == 14387)
check("the core fragment is a click inside the mountain", coreChain[2].kind == "object" and coreChain[2].map == 1428)
check("questie's duplicate id finishes the core", #JustLevelGuides.ClassChain("moltencore", hordePlayer, { [7487] = true }, {}, {}) == 0)
check("slash finds molten core", JustLevelGuides.Find("mc").id == "moltencore" and JustLevelGuides.Find("molten core").id == "moltencore")

do
    local amuletIcon = "Interface\\Icons\\INV_Jewelry_Talisman_11"
    local alliance = JustLevelGuides.ById("onyxia-alliance")
    local horde = JustLevelGuides.ById("onyxia-horde")
    check("onyxia carries the Drakefire Amulet icon",
        alliance.icon == amuletIcon and horde.icon == amuletIcon
        and JustLevelGuides.ById("moltencore").icon == nil)
    check("onyxia names the Drakefire Amulet for the icon tooltip",
        alliance.item == 16309 and horde.item == 16309
        and JustLevelGuides.ById("moltencore").item == nil)
    check("an Onyxia tab keeps room beside its icon",
        JustLevelUI.TabWidth("Onyxia", amuletIcon) == JustLevelUI.TabWidth("Onyxia") + 18)
end

check("progress uses the client counts", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(2, 10)) == "2/10")
check("progress reads the objective line", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(nil, nil, "Kurzen Commando slain: 2/10")) == "2/10")
check("progress clamps a surplus", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(12, 10)) == "10/10")
check("progress ignores a goal of none", JustLevelFilter.ObjectiveProgress(nil, nil, "Go to the camp") == nil)
check("an objective label drops the count", JustLevelFilter.ObjectiveLabel("Fine Crab Chunks: 4/6") == "Fine Crab Chunks")
check("an objective label drops slain", JustLevelFilter.ObjectiveLabel("Kurzen Commando slain: 2/10") == "Kurzen Commando")
check("progress detail leads with the count", JustLevelFilter.ObjectiveDetail("Fine Crab Chunks: 3/6", { cur = 4, max = 6 }) == "4/6 Fine Crab Chunks")
check("a trailing return is not part of the objective", JustLevelFilter.ObjectiveDetail("Bring the reagents\n") == "Bring the reagents")
check("a blank return is not an objective", JustLevelFilter.ObjectiveDetail("\n") == nil)
check("a trailing return does not become its own row", JustLevelFilter.ObjectiveLineText({ detail = "0/3 Aged Kodo Hide\n" }) == "0/3 Aged Kodo Hide")
check("a blank return is left off the card", JustLevelFilter.ObjectiveLineText({ detail = "\n" }) == nil)
reagentLines = JustLevelFilter.FormatObjectiveLines({
    { text = "Scorpashi Venom: 0/7", numFulfilled = 0, numRequired = 7 },
    { text = "Aged Kodo Hide: 0/3\n", numFulfilled = 0, numRequired = 3 },
    { text = "\n" },
})
check("a blank log line is left off the reagents card", reagentLines
    and #reagentLines == 2
    and reagentLines[1].detail == "0/7 Scorpashi Venom"
    and reagentLines[2].detail == "0/3 Aged Kodo Hide")
provingLines = JustLevelFilter.FormatObjectiveLines({
    { text = "Skeletal Raider slain: 0/15", numFulfilled = 0, numRequired = 15, finished = false },
    { text = "Skeletal Healer slain: 0/3", numFulfilled = 0, numRequired = 3, finished = false },
    { text = "Skeletal Warder slain: 15/15", numFulfilled = 15, numRequired = 15, finished = true },
})
check("the quest log keeps every objective", provingLines
    and provingLines[1].detail == "0/15 Skeletal Raider"
    and provingLines[2].detail == "0/3 Skeletal Healer"
    and provingLines[3].detail == "15/15 Skeletal Warder"
    and provingLines[3].finished
    and not provingLines[1].finished)
check("a finished objective is marked on its line", (JustLevelFilter.ObjectiveLineText(provingLines[3]) or ""):find("15/15 Skeletal Warder", 1, true) ~= nil)
check("an open objective stays in the detail color", JustLevelFilter.ObjectiveLineText(provingLines[1]) == "0/15 Skeletal Raider")
check("no objectives leaves the card on its step", JustLevelFilter.FormatObjectiveLines({}) == nil)
check("objective lines remember a count change", JustLevelFilter.ObjectiveLinesStamp(provingLines) ~= JustLevelFilter.ObjectiveLinesStamp({
    { detail = "0/15 Skeletal Raider", finished = false },
    { detail = "1/3 Skeletal Healer", finished = false },
    { detail = "15/15 Skeletal Warder", finished = true },
}))
check("relocation waits for a hundred yards", JustLevelFilter.RELOCATE_YARDS == 100)

function checkStableLog()
    JustLevelFilter.ResetPlayerSpot()
    local king = { map = 1453, x = 0.67, y = 0.32, wx = -8840, wy = 490, continent = 0 }
    local stood = JustLevelFilter.NotePlayerSpot(king)
    check("the first pin is where you are standing", stood.map == 1453 and stood.wx == -8840 and stood ~= king)
    local jitter = JustLevelFilter.NotePlayerSpot({ map = 1453, x = 0.6704, y = 0.3202, wx = -8839, wy = 491, continent = 0 })
    check("standing still keeps the pin the route used", jitter.map == 1453 and jitter.wx == -8840)
    local keepFlicker = JustLevelFilter.NotePlayerSpot({ map = 1415, x = 0.43, y = 0.72, wx = -8838, wy = 492, continent = 0 })
    check("the keep reporting the continent does not move you", keepFlicker.map == 1453 and keepFlicker.wx == -8840)
    local missing = JustLevelFilter.NotePlayerSpot({ map = 1415, x = 0, y = 0 })
    check("a missing pin keeps the last spot", missing.map == 1453 and missing.wx == -8840)
    local gates = { map = 1453, x = 0.66, y = 0.7, wx = -8840, wy = 490 - 180, continent = 0 }
    local once = JustLevelFilter.NotePlayerSpot(gates)
    local twice = JustLevelFilter.NotePlayerSpot(gates)
    check("one jump away from the king is not a new spot", once.wx == -8840 and twice.wx == -8840)
    local walked = JustLevelFilter.NotePlayerSpot(gates)
    check("a place you stay in becomes the new spot", walked.map == 1453 and walked.wy == gates.wy)
    JustLevelFilter.ResetPlayerSpot()
    local woke = JustLevelFilter.NotePlayerSpot({ map = 1453, x = 0, y = 0 })
    local fixed = JustLevelFilter.NotePlayerSpot(king)
    check("the first real pin replaces an empty one", woke.map == 1453 and woke.wx == nil and fixed.wx == -8840)

    local shown = { { questId = 1, title = "An Audience with the King" } }
    local shownMeta = { guide = "dynamic", note = "The pathing addon scores these stops." }
    local partial = { { questId = 9, title = "The Missing Diplomat" }, { questId = 1, title = "An Audience with the King" } }
    local scoring = { guide = "dynamic", note = "Scoring the best path.", routing = true, playerLevel = 31 }
    local heldSteps, heldMeta = JustLevelFilter.ShownRoute(shown, shownMeta, partial, scoring)
    check("a score in progress leaves the quest log where it is", heldSteps == shown and heldSteps[1].questId == 1)
    check("the note says the score is still running", heldMeta.note == "Scoring the best path." and heldMeta.routing and heldMeta.playerLevel == 31)
    local againSteps, againMeta = JustLevelFilter.ShownRoute(heldSteps, heldMeta, { { questId = 2 } }, scoring)
    check("the next slice still does not reshuffle the log", againSteps == shown and againSteps[1].questId == 1 and againMeta.note == heldMeta.note)
    local doneSteps = { { questId = 1 }, { questId = 9 } }
    local doneMeta = { guide = "dynamic", note = "The pathing addon scores these stops with a beam search.", routing = false }
    local nextSteps, nextMeta = JustLevelFilter.ShownRoute(shown, heldMeta, doneSteps, doneMeta)
    check("a finished score replaces the list once", nextSteps == doneSteps and nextMeta == doneMeta and not nextMeta.routing)
    local firstSteps = JustLevelFilter.ShownRoute(nil, nil, partial, scoring)
    check("the first list can appear while the first score runs", firstSteps == partial)
    local dungeonSteps = { { questId = 167, title = "Oh Brother", kind = "pickup" } }
    local dungeonMeta = { guide = "deadmines", note = "Go to the entrance" }
    local professionSteps = { { title = "Alchemy 1 - 75", kind = "train" } }
    local professionMeta = { guide = "prof-alchemy", blurb = "0 / 75", note = "Train with Lilyssia Nightbreeze" }
    local backSteps, backMeta = JustLevelFilter.ShownRoute(
        dungeonSteps, dungeonMeta, {}, scoring, shown, shownMeta
    )
    check("switching back to leveling keeps the leveling list",
        backSteps == shown and backSteps[1].questId == 1 and backMeta.guide == "dynamic" and backMeta.routing)
    local fromProfession, fromProfessionMeta = JustLevelFilter.ShownRoute(
        professionSteps, professionMeta, {}, scoring, shown, shownMeta
    )
    check("switching back from a profession keeps the leveling list",
        fromProfession == shown and fromProfessionMeta.guide == "dynamic" and fromProfession[1].title == "An Audience with the King")
    local droppedSteps, droppedMeta = JustLevelFilter.ShownRoute(dungeonSteps, dungeonMeta, {}, scoring)
    check("a leveling score drops a dungeon list when leveling was not saved",
        droppedSteps[1] == nil and droppedMeta.guide == "dynamic" and droppedMeta.routing)
    local droppedProfession, droppedProfessionMeta = JustLevelFilter.ShownRoute(professionSteps, professionMeta, partial, scoring)
    check("a leveling score drops a profession list",
        droppedProfession == partial and droppedProfessionMeta.guide == "dynamic")
    local wrongSaved, wrongMeta = JustLevelFilter.ShownRoute(
        dungeonSteps, dungeonMeta, {}, scoring, professionSteps, professionMeta
    )
    check("a profession list is not restored while leveling scores",
        wrongSaved[1] == nil and wrongMeta.guide == "dynamic")
    local replaced, replacedMeta = JustLevelFilter.ShownRoute(dungeonSteps, dungeonMeta, shown, shownMeta)
    check("a finished leveling route replaces the dungeon list", replaced == shown and replacedMeta == shownMeta)
    JustLevelFilter.ResetPlayerSpot()
end
checkStableLog()
check("slain line names the mob", JustLevelFilter.KillTargetName("Kurzen Commando slain: 2/10") == "Kurzen Commando")
check("kill count line names the mob", JustLevelFilter.KillTargetName("Kill 8 Riverpaw Gnolls") == "Riverpaw Gnolls")
check("slay count line names the mob", JustLevelFilter.KillTargetName("Slay 8 Riverpaw Gnolls") == "Riverpaw Gnolls")
check("defeat count line names the mob", JustLevelFilter.KillTargetName("Defeat 5 Defias Pillagers") == "Defias Pillagers")
check("an item line is not a kill target", JustLevelFilter.KillTargetName("Lean Wolf Flank: 0/8") == nil)
check("a kill step is a mob camp", JustLevelFilter.IsMobCamp("kill"))
check("a collect-from-mob step is a mob camp", JustLevelFilter.IsMobCamp("item"))
check("a talk step is not a mob camp", not JustLevelFilter.IsMobCamp("talk"))

camp = { key = "camp", kind = "kill", title = "Camp" }
ride = { key = "ride", kind = "pickup", title = "Ride" }
ordered = JustLevelFilter.PreferKillArea({ ride, camp }, function(step)
    return step == camp
end)
check("the kill you are standing in comes first", ordered[1] == camp and ordered[2] == ride)
stay = JustLevelFilter.PreferKillArea({ camp, ride }, function(step)
    return step.kind == "kill"
end)
check("an in-area first step stays first", stay[1] == camp and stay[2] == ride)
check("a route with no camp is unchanged", JustLevelFilter.PreferKillArea({ ride }, function()
    return false
end)[1] == ride)
collectCamp = { key = "flank", kind = "item", title = "Lean Wolf Flank", targets = { { name = "Lean Wolf" } } }
pulledCollect = JustLevelFilter.PreferKillArea({ ride, collectCamp }, function(step)
    return step == collectCamp
end)
check("the collect camp you are standing in comes first", pulledCollect[1] == collectCamp and pulledCollect[2] == ride)

local sameQuestPickup = { key = "gyro:pickup", kind = "pickup", questId = 2098, title = "Gyromast's Retrieval" }
local sameQuestCollect = { key = "gyro:item", kind = "item", questId = 2098, title = "Gyromast's Retrieval" }
local otherCamp = { key = "pelt", kind = "item", questId = 986, title = "A Lost Master" }
local blockedSame = JustLevelFilter.PreferKillArea({ sameQuestPickup, sameQuestCollect }, function(step)
    return step == sameQuestCollect
end)
check("a collect stays behind its own quest's pickup",
    blockedSame[1] == sameQuestPickup and blockedSame[2] == sameQuestCollect)
check("a pending pickup is detected for that quest",
    JustLevelFilter.PendingPickup({ sameQuestPickup, sameQuestCollect }, 2098))
check("an owned camp has no pending pickup",
    not JustLevelFilter.PendingPickup({ otherCamp }, 986))
local pulledOther = JustLevelFilter.PreferKillArea({ sameQuestPickup, sameQuestCollect, otherCamp }, function(step)
    return step == sameQuestCollect or step == otherCamp
end)
check("another quest's camp can still lead when this pickup is pending",
    pulledOther[1] == otherCamp and pulledOther[2] == sameQuestPickup and pulledOther[3] == sameQuestCollect)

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
check("a tagged mob is left alone", not JustLevelFilter.Untapped(true))
check("a free mob is taken", JustLevelFilter.Untapped(false))
check("an unknown tap is still taken", JustLevelFilter.Untapped(nil))
check("a skull is our mark", JustLevelFilter.RaidMarkIsSkull(8, true) == true)
check("another raid icon is not our mark", JustLevelFilter.RaidMarkIsSkull(1, true) == false)
check("no raid icon is not our mark", JustLevelFilter.RaidMarkIsSkull(nil, true) == false)
check("an unreadable raid icon stays unknown", JustLevelFilter.RaidMarkIsSkull(8, false) == nil)
check("a tagged target is cleared by the secure click", JustLevelFilter.TapClearPlan() == "macro")
do
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local function callsProtected(text)
        return text:find("ClearTarget", 1, true)
            or text:find("SetRaidTarget", 1, true)
            or text:find("TargetUnit", 1, true)
            or text:find("RunMacroText", 1, true)
            or text:find("RunMacro(", 1, true)
    end
    check("addon lua does not call a protected target action",
        not callsProtected(main) and not callsProtected(ui))
    check("a target click still writes the secure macro",
        ui:find('button:SetScript("PreClick"', 1, true) ~= nil
        and ui:find("killPressMacro", 1, true) ~= nil
        and ui:find("SecureActionButtonTemplate", 1, true) ~= nil)
end

function checkHatefuryWindow()
    local nearer, nearerLimit = JustLevelFilter.ClosestCamp({
        { distance = 400, limit = 150 },
        { distance = 40, limit = 150 },
    }, 150)
    check("the nearer spawn is the camp", nearer == 40 and nearerLimit == 150)
    local fraction, fractionLimit = JustLevelFilter.ClosestCamp({
        { distance = 0.2, limit = 0.05 },
        { distance = 0.01, limit = 0.05 },
    }, 150)
    check("map fractions use the closer point when yards are missing", fraction == 0.01 and fractionLimit == 0.05)
    local yardsOnly, yardsLimit = JustLevelFilter.ClosestCamp({
        { distance = 0.01, limit = 0.05 },
        { distance = 80, limit = 150 },
    }, 150)
    check("a yard measurement wins over a map fraction", yardsOnly == 80 and yardsLimit == 150)
    check("an empty camp measurement has no distance", JustLevelFilter.ClosestCamp({}, 150) == nil)

    local hornStep = JustLevelFilter.TargetStep({
        { kind = "item", objectiveDone = true, progress = { cur = 10, max = 10 }, targets = { { name = "Hatefury Rogue" } } },
        { kind = "item", progress = { cur = 0, max = 10 }, targets = { { name = "Hatefury Rogue" }, { name = "Hatefury Hellcaller" } } },
    })
    check("a finished claw step yields the horn camp", hornStep and hornStep.targets[2].name == "Hatefury Hellcaller")
    local turninStep = JustLevelFilter.TargetStep({
        { kind = "turnin", targets = { { name = "Kreldig Ungor" } } },
        { kind = "item", progress = { cur = 0, max = 10 }, targets = { { name = "Hatefury Rogue" } } },
    })
    check("a turn-in stays ahead of the camp", turninStep and turninStep.kind == "turnin")
end
checkHatefuryWindow()

check("in the kill area by distance", JustLevelFilter.InKillArea("kill", true, 40, 150, false))
check("a collect camp is in by distance", JustLevelFilter.InKillArea("item", true, 40, 150, false))
check("nameplate means the camp", JustLevelFilter.InKillArea("kill", false, nil, nil, true))
check("nameplate means a collect camp", JustLevelFilter.InKillArea("item", false, nil, nil, true))
check("still traveling is outside", not JustLevelFilter.InKillArea("kill", true, 400, 150, false))
check("a talk step is not a kill area", not JustLevelFilter.InKillArea("talk", true, 0, 150, true))

local mergedNames, mergedProgress, mergedDone = JustLevelFilter.MergeCampNames({
    { names = { "Boar", "Wolf" }, progress = { cur = 2, max = 10 } },
    { names = { "Wolf", "Bear" }, progress = { cur = 5, max = 5 } },
})
check("overlapping camps keep every mob", #mergedNames == 3 and mergedNames[1] == "Boar" and mergedNames[2] == "Wolf" and mergedNames[3] == "Bear")
check("the first camp keeps a shared mob's progress", mergedProgress.Wolf == "2/10" and not mergedDone.Wolf)
check("a finished camp marks its own mob done", mergedProgress.Bear == "5/5" and mergedDone.Bear)
check("an empty camp list merges to nothing", select(1, JustLevelFilter.MergeCampNames({}))[1] == nil)
check("an open kill still needs its target", JustLevelFilter.StepNeedsTarget({ kind = "kill", progress = { cur = 4, max = 8 } }))
check("a finished kill drops its target", not JustLevelFilter.StepNeedsTarget({ kind = "kill", progress = { cur = 8, max = 8 } }))
check("a finished objective drops its target", not JustLevelFilter.StepNeedsTarget({ kind = "item", objectiveDone = true, progress = { cur = 3, max = 6 } }))
check("a turn-in keeps its target", JustLevelFilter.StepNeedsTarget({ kind = "turnin" }))
check("a skipped step does not keep a target", not JustLevelFilter.StepNeedsTarget({ kind = "kill", skipped = true, progress = { cur = 1, max = 8 } }))

local named = JustLevelFilter.KillTargetMacro("Kurzen Commando", false)
check("kill macro targets the name", named and named:find("/targetexact Kurzen Commando", 1, true) and named:find("/tm [@target,harm,nodead] !8", 1, true))
check("kill macro clears a corpse's skull first", named and named:find("/tm [@target,dead] 0\n/cleartarget [nocombat][dead]", 1, true) == 1)
check("kill macro stays under the secure limit", named and #named <= 255)
local again = JustLevelFilter.KillTargetMacro("Kurzen Commando", true)
check("a second press keeps the target so it can move on", again and not again:find("/cleartarget [nocombat]", 1, true) and again:find("/targetexact Kurzen Commando", 1, true))
local plate = JustLevelFilter.KillPlateMacro("nameplate3")
check("a scanned mob is targeted directly", plate and plate:find("/target nameplate3", 1, true) and plate:find("/tm [@target,harm,nodead] !8", 1, true))
check("a bad token is refused", JustLevelFilter.KillPlateMacro("nameplate3; /quit") == nil)
local safe = JustLevelFilter.KillClick('Say "hi"; /quit', nil, false)
check("a name cannot add a macro line", safe and safe:find("/targetexact Say hi quit", 1, true) and not safe:find("/quit", 1, true) and #safe <= 255)
local longName = string.rep("A", 80)
local longMacro = JustLevelFilter.KillTargetMacro(longName, false)
check("a long name drops the retry line to fit", longMacro and #longMacro <= 255 and longMacro:find("/targetexact " .. longName, 1, true) and not longMacro:find("[noexists]", 1, true))
check("the stored click stays on the name", JustLevelFilter.KillClick("Kurzen Commando", "nameplate4", true):find("/targetexact Kurzen Commando", 1, true))
check("the precise click uses the nameplate", JustLevelFilter.KillClick("Kurzen Commando", "nameplate4", false):find("/target nameplate4", 1, true))

function checkCycleTarget()
    local first = JustLevelFilter.CycleTarget({ "Boar", "Wolf" }, 1, nil)
    check("the first press starts at the first target", first and first.name == "Boar" and not first.keep and first.nextIndex == 2)
    local second = JustLevelFilter.CycleTarget({ "Boar", "Wolf" }, first.nextIndex, first.name)
    check("the next press moves to the next target", second and second.name == "Wolf" and not second.keep and second.nextIndex == 1)
    local wrapped = JustLevelFilter.CycleTarget({ "Boar", "Wolf" }, second.nextIndex, second.name)
    check("the list wraps back to the first target", wrapped and wrapped.name == "Boar" and not wrapped.keep)
    local alone = JustLevelFilter.CycleTarget({ "Boar" }, 1, nil)
    local again = JustLevelFilter.CycleTarget({ "Boar" }, alone.nextIndex, alone.name)
    check("one target stays on that name so the next mob can be taken", again and again.name == "Boar" and again.keep)
    check("an empty target list does not cycle", JustLevelFilter.CycleTarget({}, 1, nil) == nil)
    check("a missing index starts at the first target", JustLevelFilter.CycleTarget({ "Boar", "Wolf" }, nil, nil).name == "Boar")
    local fresh, keep = JustLevelFilter.CycleTargetMacros("Boar")
    check("a cycle press only targets that name", fresh == "/targetexact Boar" and keep == fresh)
    local npcFresh, npcKeep = JustLevelFilter.CycleTargetMacros("Innkeeper")
    check("a friendly cycle press only targets that name", npcFresh == "/targetexact Innkeeper" and npcKeep == npcFresh)
    check("a target macro is the name and nothing else", JustLevelFilter.TargetMacro("Boar") == "/targetexact Boar")
    check("a target macro refuses an empty name", JustLevelFilter.TargetMacro("") == nil)
    local snippet = JustLevelFilter.CYCLE_TARGET_AFTER
    check("the cycle click keeps a repeated name", snippet:find("name == nextName", 1, true) and snippet:find('which = "keep"', 1, true))
    check("the cycle click advances to the next row", snippet:find('self:SetAttribute("index", nextIndex)', 1, true) ~= nil)
    check("the cycle click is valid lua", loadstring(snippet) ~= nil)
    check("advance cycle button mirrors the secure click", type(JustLevelFilter.AdvanceCycleButton) == "function")
    do
        local attrs = {
            count = 2,
            index = 1,
            useOnKeyDown = false,
            name1 = "Boar",
            name2 = "Wolf",
            fresh2 = "/targetexact Wolf",
            keep2 = "/targetexact Wolf",
        }
        local button = {
            GetAttribute = function(_, key)
                return attrs[key]
            end,
            SetAttribute = function(_, key, value)
                attrs[key] = value
            end,
        }
        JustLevelFilter.AdvanceCycleButton(button, true)
        check("advance skips the down edge when useOnKeyDown is off", attrs.index == 1)
        JustLevelFilter.AdvanceCycleButton(button, false)
        check("advance moves to the next cycle row", attrs.index == 2 and attrs.macrotext == "/targetexact Wolf")
    end
    local dropped = JustLevelFilter.ReleaseTargetMacro()
    check("a tagged target drops its mark, then the target",
        dropped and dropped:find("/tm [@target,harm,exists] 0", 1, true) == 1
        and dropped:find("/cleartarget [@target,exists]", 1, true)
        and #dropped <= 255)
    local retake = JustLevelFilter.RetakeTargetMacro("nameplate2")
    check("a tagged target is dropped before the next plate",
        retake and retake:find("/tm [@target,harm,exists] 0", 1, true) == 1
        and retake:find("/target nameplate2", 1, true)
        and retake:find("/tm [@target,harm,nodead] !8", 1, true)
        and #retake <= 255)
    check("a bad plate is not retaken", JustLevelFilter.RetakeTargetMacro("target") == nil)
    local deniedPress = JustLevelFilter.KillPress("Boar", nil, true, true)
    check("a denied target is released", deniedPress == JustLevelFilter.ReleaseTargetMacro())
    local swap = JustLevelFilter.KillPress("Boar", "nameplate2", true, true)
    check("a denied target gives way to a free plate", swap and swap:find("/target nameplate2", 1, true) and swap:find("/tm [@target,harm,exists] 0", 1, true) == 1)
    check("no free plate still targets the name", JustLevelFilter.KillPress("Boar", nil, false, false):find("/targetexact Boar", 1, true) ~= nil)
    check("a free plate is targeted directly", JustLevelFilter.KillPress("Boar", "nameplate4", false, false):find("/target nameplate4", 1, true) ~= nil)
    local kept = JustLevelFilter.KillPress("Boar", "nameplate4", false, true)
    check("a living free target is kept", kept and not kept:find("/cleartarget [nocombat]", 1, true) and kept:find("/targetexact Boar", 1, true))
end
checkCycleTarget()

check("a quest zone can belong to the dungeon", JustLevelGuides.Owns(rfc, 2437, nil))
check("another zone does not", not JustLevelGuides.Owns(rfc, 40, nil))
check("a parent zone counts", JustLevelGuides.Owns(rfc, 99999, 2437))

local function sectionIds(player, done, group, text)
    local rows = JustLevelGuides.Query(text or "", player, done)
    local list = {}
    local on = false
    for i = 1, #rows do
        if rows[i].kind == "header" then
            on = rows[i].text == group
        elseif on and rows[i].guide then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end

local function countGuides(rows)
    local n = 0
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            n = n + 1
        end
    end
    return n
end

local letter = { [3100] = true }
local openRows = JustLevelGuides.Query("", human, {})
local doneRows = JustLevelGuides.Query("", human, letter)
check("a finished quest leaves its section", not hasId(sectionIds(human, letter, "Warrior"), "class-3100-1"))
check("a finished quest is listed under Completed", hasId(sectionIds(human, letter, "Completed"), "class-3100-1"))
check("finishing a quest moves the guide", countGuides(openRows) == countGuides(doneRows))

local lastHeader, completedHeaders = nil, 0
for i = 1, #doneRows do
    if doneRows[i].kind == "header" then
        lastHeader = doneRows[i].text
        if lastHeader == "Completed" then
            completedHeaders = completedHeaders + 1
        end
    end
end
check("Completed is one section at the end", completedHeaders == 1 and lastHeader == "Completed")

local function finishedChainChecks()
local partialBart = { [1639] = true, [1640] = true }
check("a partial chain stays in its section", hasId(sectionIds(human, partialBart, "Warrior"), "class-1667-all"))
check("a partial chain is not completed", not hasId(sectionIds(human, partialBart, "Completed"), "class-1667-all"))

local fullBart = { [1638] = true, [1639] = true, [1640] = true, [1665] = true, [1666] = true, [1667] = true }
check("a finished chain leaves Warrior", not hasId(sectionIds(human, fullBart, "Warrior"), "class-1667-all"))
check("a finished chain is under Completed", hasId(sectionIds(human, fullBart, "Completed"), "class-1667-all"))

do
    local savedBook, savedPlayer = C_SpellBook, IsPlayerSpell
    local calls = 0
    C_SpellBook = {
        IsSpellKnown = function(id)
            calls = calls + 1
            return id == 71
        end,
    }
    JustLevelGuides.ForgetSpells()
    check("defensive stance already known finishes the chain", JustLevelGuides.IsFinished(JustLevelGuides.ById("class-1667-all"), human, {}))
    check("a known stance leaves Warrior", not hasId(sectionIds(human, {}, "Warrior"), "class-1667-all"))
    check("a known stance is under Completed", hasId(sectionIds(human, {}, "Completed"), "class-1667-all"))
    check("an item reward stays open when spells are known", not JustLevelGuides.IsFinished(JustLevelGuides.ById("class-9093-all"), human, {}))
    check("a card with no spell stays open", not JustLevelGuides.IsFinished(JustLevelGuides.ById("class-3100-1"), human, {}))
    local first = calls
    check("the known spell is cached", JustLevelGuides.KnowsSpell(71) and calls == first)
    JustLevelGuides.ForgetSpells()
    check("forgetting the cache asks the client again", JustLevelGuides.KnowsSpell(71) and calls == first + 1)
    check("an unknown spell is cached as missing", not JustLevelGuides.KnowsSpell(2458) and calls == first + 2)
    check("the missing spell is not asked again", not JustLevelGuides.KnowsSpell(2458) and calls == first + 2)
    C_SpellBook = { IsSpellKnown = function() error("unavailable") end }
    JustLevelGuides.ForgetSpells()
    IsPlayerSpell = function(id) return id == 2458 end
    check("a failed spellbook query uses the older check", JustLevelGuides.KnowsSpell(2458))
    check("whirlwind finishes once berserker stance is known", JustLevelGuides.IsFinished(JustLevelGuides.ById("class-1792-all"), human, {}))
    C_SpellBook = savedBook
    IsPlayerSpell = savedPlayer
    JustLevelGuides.ForgetSpells()
end

local namedDone = JustLevelGuides.Query("simple letter", human, letter)
check("search finds a finished quest under Completed", namedDone[1].text == "Completed" and namedDone[2].guide.id == "class-3100-1")
check("a guide card names its section", JustLevelUI.GuideSection(JustLevelGuides.ById("class-3100-1")) == "Warrior")
check("a finished card keeps the section it came from", JustLevelUI.GuideSection(namedDone[2].guide) == "Warrior")
check("a dungeon card names its bracket", JustLevelUI.GuideSection(JustLevelGuides.ById("rfc")) == "Dungeons 1-19")
check("an extra card names Extra", JustLevelUI.GuideSection(JustLevelGuides.ById("knapsack")) == "Extra")
check("an attune card names Attune", JustLevelUI.GuideSection(JustLevelGuides.ById("moltencore")) == "Attune")
check("a missing guide has no section", JustLevelUI.GuideSection(nil) == "" and JustLevelUI.GuideSection({}) == "Guides")
check("searching the old section hides the finished quest",
    not hasId(sectionIds(human, letter, "Warrior", "warrior"), "class-3100-1")
    and not hasId(sectionIds(human, letter, "Completed", "warrior"), "class-3100-1"))

local hunter = { class = "HUNTER", race = "Orc", faction = "Horde" }
local beast = JustLevelGuides.ById("class-6081-130")
local beastDone = {}
for q = 1, #beast.quests do
    local quest = beast.quests[q]
    local id = (q == 1 and quest.ids and quest.ids[2]) or quest.id
    beastDone[id] = true
end
check("any breadcrumb id finishes that quest", hasId(sectionIds(hunter, beastDone, "Completed"), beast.id))
beastDone[beast.quests[#beast.quests].id] = nil
check("one open quest keeps the chain in its section", hasId(sectionIds(hunter, beastDone, "Hunter"), beast.id))

local knapsackDone = { [626] = true }
check("a finished bag chain leaves Extra", not hasId(sectionIds(human, knapsackDone, "Extra"), "knapsack"))
check("a finished bag chain is under Completed", hasId(sectionIds(human, knapsackDone, "Completed"), "knapsack"))
check("an unfinished sibling stays in Extra", hasId(sectionIds(human, knapsackDone, "Extra"), "sleepingbag"))

check("alliance discs finish on the alliance voucher", hasId(sectionIds(human, { [2439] = true }, "Completed"), "discs"))
check("the alliance voucher does not finish horde discs", hasId(sectionIds(orc, { [2439] = true }, "Extra"), "discs"))
check("horde discs finish on the horde voucher", hasId(sectionIds(orc, { [2440] = true }, "Completed"), "discs"))

local bagDone = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true,
    [79975] = true, [79976] = true, [80001] = true,
}
check("a finished sleeping bag leaves Extra", not hasId(sectionIds(human, bagDone, "Extra"), "sleepingbag"))
check("a finished sleeping bag is under Completed", hasId(sectionIds(human, bagDone, "Completed"), "sleepingbag"))
check("the alliance note does not finish the horde bag", hasId(sectionIds(orc, { [79008] = true }, "Extra"), "sleepingbag"))
check("the bag quest finishes the horde chain", hasId(sectionIds(orc, { [79976] = true }, "Completed"), "sleepingbag"))
bagDone[80001] = nil
check("skipping rekindle still completes the bag", hasId(sectionIds(human, bagDone, "Completed"), "sleepingbag"))
check("skipping rekindle leaves Extra", not hasId(sectionIds(human, bagDone, "Extra"), "sleepingbag"))

local coreDone = { [7487] = true }
check("either core quest finishes Molten Core", hasId(sectionIds(human, coreDone, "Completed"), "moltencore"))
check("a finished key leaves Attune", not hasId(sectionIds(human, coreDone, "Attune"), "moltencore"))
check("onyxia stays in Attune", hasId(sectionIds(human, coreDone, "Attune"), "onyxia-alliance"))

local onyxia = JustLevelGuides.ById("onyxia-alliance")
local onyxiaDone = {}
for q = 1, #onyxia.quests do
    onyxiaDone[onyxia.quests[q].id] = true
end
check("a finished onyxia chain leaves Attune", not hasId(sectionIds(human, onyxiaDone, "Attune"), "onyxia-alliance"))
check("a finished onyxia chain is under Completed", hasId(sectionIds(human, onyxiaDone, "Completed"), "onyxia-alliance"))
onyxiaDone[onyxia.quests[#onyxia.quests].id] = nil
check("an open onyxia quest keeps the chain in Attune", hasId(sectionIds(human, onyxiaDone, "Attune"), "onyxia-alliance"))

local function everyQuest()
    return true
end
check("dynamic stays in Leveling", hasId(sectionIds(human, everyQuest, "Leveling"), "dynamic"))
check("open professions stay put", hasId(sectionIds(human, everyQuest, "Professions"), "prof-alchemy"))
check("a dungeon guide stays in its bracket", hasId(sectionIds(human, everyQuest, "1-19"), "rfc")
    and not hasId(sectionIds(human, everyQuest, "Completed"), "rfc"))
check("a fully finished extra list drops the section", #sectionIds(human, everyQuest, "Extra") == 0)
check("finished chains leave Attune", #sectionIds(human, everyQuest, "Attune") == 0)
check("finished class quests leave Warrior", #sectionIds(human, everyQuest, "Warrior") == 0)

local mage = { class = "MAGE", race = "Human", faction = "Alliance" }
local function rowIndex(rows, text, id)
    for i = 1, #rows do
        local row = rows[i]
        if text and row.kind == "header" and row.text == text then
            return i
        end
        if id and row.guide and row.guide.id == id then
            return i
        end
    end
end
local function guidesInFolder(rows, path)
    local list = {}
    local depth
    for i = 1, #rows do
        local row = rows[i]
        if row.kind == "header" and row.path == path then
            depth = row.depth
        elseif depth then
            if (row.depth or 0) <= depth then
                break
            elseif row.guide then
                list[#list + 1] = row.guide.id
            end
        end
    end
    return list
end
local function idsOf(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end
local frostfireIds = {
    "class-9101-all",
    "class-9102-all",
    "class-9097-all",
    "class-9100-all",
    "class-9096-all",
    "class-9095-all",
    "class-9099-all",
    "class-9098-all",
}
local mageRows = JustLevelGuides.Query("", mage, {})
local mageHeader = rowFor(mageRows, "Mage")
local tierHeader = rowFor(mageRows, "Tier 0.5")
local beltRow = rowFor(mageRows, nil, "class-9101-all")
local glyphRow = rowFor(mageRows, nil, "class-3104-1")
local beforeRow = rowFor(mageRows, nil, "class-9364-all")
local afterRow = rowFor(mageRows, nil, "class-8068-all")
local beforeIndex = rowIndex(mageRows, nil, "class-9364-all")
local tierIndex = rowIndex(mageRows, "Tier 0.5")
local beltIndex = rowIndex(mageRows, nil, "class-9101-all")
local lastFrost = rowIndex(mageRows, nil, "class-9098-all")
local afterIndex = rowIndex(mageRows, nil, "class-8068-all")
check("frostfire sits in Tier 0.5 under Mage",
    mageHeader and mageHeader.depth == 0 and mageHeader.path == "Mage" and mageHeader.open
    and tierHeader and tierHeader.depth == 1 and tierHeader.path == "Mage/Tier 0.5" and tierHeader.open
    and beltRow and beltRow.depth == 2
    and glyphRow and glyphRow.depth == 1)
check("Tier 0.5 holds every frostfire piece", sameList(guidesInFolder(mageRows, "Mage/Tier 0.5"), frostfireIds))
check("Tier 0.5 keeps its place among the mage chains",
    beforeIndex and tierIndex and beltIndex and lastFrost and afterIndex
    and beforeIndex < tierIndex and tierIndex < beltIndex and lastFrost < afterIndex
    and afterRow and afterRow.depth == 1
    and beforeRow and beforeRow.depth == 1)
local shutTier = JustLevelGuides.Query("", mage, {}, { ["Mage/Tier 0.5"] = false })
check("a closed Tier 0.5 folder hides frostfire",
    rowFor(shutTier, "Tier 0.5") and not rowFor(shutTier, "Tier 0.5").open
    and not rowFor(shutTier, nil, "class-9101-all")
    and rowFor(shutTier, nil, "class-3104-1")
    and rowFor(shutTier, nil, "class-8068-all"))
local shutMage = JustLevelGuides.Query("", mage, {}, { Mage = false })
check("a closed Mage folder hides Tier 0.5",
    not rowFor(shutMage, "Tier 0.5") and not rowFor(shutMage, nil, "class-9101-all") and not rowFor(shutMage, nil, "class-3104-1"))
local tierSearch = JustLevelGuides.Query("tier 0.5", mage, {})
check("searching tier 0.5 finds the frostfire pieces", sameList(idsOf(tierSearch), frostfireIds))
local foundShut = JustLevelGuides.Query("frostfire belt", mage, {}, { ["Mage/Tier 0.5"] = false })
check("a search opens Tier 0.5",
    rowFor(foundShut, "Tier 0.5") and rowFor(foundShut, "Tier 0.5").open and rowFor(foundShut, nil, "class-9101-all"))
local warriorRows = JustLevelGuides.Query("", human, {})
local dread = rowFor(warriorRows, nil, "class-9042-all")
check("a warrior has no Tier 0.5 folder", not rowFor(warriorRows, "Tier 0.5"))
check("dreadnaught stays directly under Warrior", dread and dread.depth == 1)
local beltDone = { [9101] = true }
local beltDoneRows = JustLevelGuides.Query("", mage, beltDone)
check("a finished frostfire piece leaves Tier 0.5", not hasId(guidesInFolder(beltDoneRows, "Mage/Tier 0.5"), "class-9101-all"))
check("a finished frostfire piece is under Completed", hasId(sectionIds(mage, beltDone, "Completed"), "class-9101-all"))
check("the other frostfire pieces stay in Tier 0.5", hasId(guidesInFolder(beltDoneRows, "Mage/Tier 0.5"), "class-9095-all"))
check("finished class quests leave Mage", #sectionIds(mage, everyQuest, "Mage") == 0)
check("a finished mage list has no Tier 0.5 folder", not rowFor(JustLevelGuides.Query("", mage, everyQuest), "Tier 0.5"))

check("no completion api means a quest is open", JustLevelGuides.QuestCompleted(3100) == false)
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 3100 end }
check("the quest log moves a finished quest", hasId(sectionIds(human, nil, "Completed"), "class-3100-1"))
check("the quest log hides it from Warrior", not hasId(sectionIds(human, nil, "Warrior"), "class-3100-1"))
C_QuestLog = { IsQuestFlaggedCompleted = function() error("unavailable") end }
check("a failed completion query leaves the quest open", JustLevelGuides.QuestCompleted(3100) == false)
C_QuestLog = nil
function IsQuestFlaggedCompleted(id)
    return id == 626
end
check("the global completion query finishes the knapsack", hasId(sectionIds(human, nil, "Completed"), "knapsack"))
check("the global query hides the knapsack from Extra", not hasId(sectionIds(human, nil, "Extra"), "knapsack"))
IsQuestFlaggedCompleted = nil

local skipped = JustLevelGuides.ById(JustLevelGuides.NextClass(human, letter))
check("the next class chain skips a finished one", skipped.class == "WARRIOR" and skipped.id ~= "class-3100-1")

check("a short range is yards", JustLevelFilter.FormatRange(83.6) == "84 yd")
check("a long range is thousands of yards", JustLevelFilter.FormatRange(1400) == "1.4k yd")
check("a missing range is blank", JustLevelFilter.FormatRange(nil) == nil)

logOrigin = { map = 1, x = 0, y = 0 }
logSteps = JustLevelFilter.OrderLog({
    { questId = 3, kind = "kill", map = 1, x = 0.2, y = 0 },
    { questId = 1, kind = "turnin", map = 1, x = 0.5, y = 0 },
    { questId = 2, kind = "turnin", map = 1, x = 0.1, y = 0 },
    { questId = 4, kind = "item", map = 2, x = 0.1, y = 0 },
}, logOrigin)
check("turn-ins come before other goals", logSteps[1].kind == "turnin" and logSteps[2].kind == "turnin" and logSteps[3].kind == "kill")
check("the nearer turn-in is first", logSteps[1].questId == 2 and logSteps[2].questId == 1)
check("a goal on this map comes before one on another", logSteps[3].questId == 3 and logSteps[4].questId == 4)

skipBag = { ["a:kill"] = true }
keptSteps = JustLevelFilter.WithSkipped({
    { key = "a:kill", kind = "kill" },
    { key = "b:turnin", kind = "turnin" },
}, skipBag)
check("a skipped quest stays, after the ones still to do", #keptSteps == 2 and keptSteps[1].key == "b:turnin" and keptSteps[2].skipped)
check("clearing skip drops the flag", not JustLevelFilter.WithSkipped(keptSteps, nil)[2].skipped)

local function zoneParent(id)
    if id == 50 or id == 51 then return 1429 end
    if id == 36 then return 1436 end
    if id == 1429 or id == 1436 then return 1415 end
    return nil
end
local function zoneKind(id)
    if id == 1415 then return "continent" end
    if id == 1429 or id == 1436 then return "zone" end
    if id == 36 then return "dungeon" end
    if id == 50 or id == 51 then return "micro" end
    return nil
end
check("the map you are on is this zone", JustLevelFilter.SameZone(1429, 1429, zoneParent, zoneKind))
check("another zone is not this one", not JustLevelFilter.SameZone(1436, 1429, zoneParent, zoneKind))
check("a cave matches the zone you are in", JustLevelFilter.SameZone(50, 1429, zoneParent, zoneKind))
check("standing in a cave matches the zone step", JustLevelFilter.SameZone(1429, 50, zoneParent, zoneKind))
check("two caves of one zone match", JustLevelFilter.SameZone(50, 51, zoneParent, zoneKind))
check("the continent is not every zone", not JustLevelFilter.SameZone(1429, 1415, zoneParent, zoneKind))
check("a dungeon is not the zone outside", not JustLevelFilter.SameZone(36, 1436, zoneParent, zoneKind))
check("the zone outside is not the dungeon you are in", not JustLevelFilter.SameZone(1436, 36, zoneParent, zoneKind))
check("without a map type, a shared continent does not match", not JustLevelFilter.SameZone(1436, 1429, zoneParent))
check("without a map type, a cave still matches its zone", JustLevelFilter.SameZone(50, 1429, zoneParent))
check("a missing map is not this zone", not JustLevelFilter.SameZone(nil, 1429, zoneParent, zoneKind))

check("context switch yards step by fifty", JustLevelFilter.ClampContextSwitch(325) == 350)
check("context switch yards stay in range",
    JustLevelFilter.ClampContextSwitch(-10) == 0
    and JustLevelFilter.ClampContextSwitch(99999) == JustLevelFilter.CONTEXT_SWITCH_MAX)
check("a cave is not a context switch",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 50 }, 700, zoneParent, zoneKind) == 0)
check("leaving the zone costs the tax in yards",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 1436 }, 700, zoneParent, zoneKind) == 700)
check("leaving the zone costs the tax in seconds",
    JustLevelFilter.ContextSwitchSeconds({ map = 1429 }, { map = 1436 }, 700, zoneParent, zoneKind) == 100)
check("a dungeon door is a context switch",
    JustLevelFilter.ContextSwitchYards({ map = 1436 }, { map = 36 }, 700, zoneParent, zoneKind) == 700)
check("zero yards adds nothing",
    JustLevelFilter.ContextSwitchSeconds({ map = 1429 }, { map = 1436 }, 0, zoneParent, zoneKind) == 0)
check("no tax hands the arrow the whole route", JustLevelFilter.GuidedStopLimit(0) == nil)
check("a context switch tax hands the arrow the current step",
    JustLevelFilter.GuidedStopLimit(700) == 1 and JustLevelFilter.GuidedStopLimit(25) == 1)
check("a tax under half a step adds nothing to the arrow", JustLevelFilter.GuidedStopLimit(24) == nil)
check("a dungeon list hands the arrow the current step", JustLevelFilter.GuidedStopLimit(0, true) == 1)
local routeFile = io.open("JustLevel.lua", "r")
local routeText = routeFile:read("*a")
routeFile:close()
check("the pathing route uses the taxed stop limit", routeText:find("JustLevelFilter.GuidedStopLimit", 1, true) ~= nil)
check("a missing map is not a context switch",
    not JustLevelFilter.LeavesZone({ map = 1429 }, { x = 1 }, zoneParent, zoneKind))
local previousMapInfo = C_Map
C_Map = {
    GetMapInfo = function(id)
        if id == 1429 then return { mapType = 3, parentMapID = 1415 } end
        if id == 50 then return { mapType = 5, parentMapID = 1429 } end
        if id == 1415 then return { mapType = 2, parentMapID = 0 } end
        return nil
    end,
}
check("map kind reads the client", JustLevelFilter.MapKind(1429) == "zone" and JustLevelFilter.MapKind(50) == "micro")
check("the client parent keeps a cave in the zone",
    JustLevelFilter.ContextSwitchYards({ map = 50 }, { map = 1429 }, 400) == 0)
check("the client parent still taxes another zone",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 1436 }, 400) == 400)
C_Map = previousMapInfo

local liveStep = { key = "1:kill", questId = 1, title = "Wolves", map = 1429 }
local elwynnKill = { key = "2:kill", questId = 2, title = "Kobold Candles", map = 1429, skipped = true }
local elwynnTurn = { key = "2:turnin", questId = 2, title = "Kobold Candles", map = 1429, skipped = true }
local westfall = { key = "3:kill", questId = 3, title = "The Defias", map = 1436, skipped = true }
local caveStep = { key = "4:kill", questId = 4, title = "Cave", map = 50, skipped = true }
local mapless = { key = "5:talk", questId = 5, title = "No map", skipped = true }
local deadmines = { key = "6:kill", questId = 6, title = "Deadmines", map = 36, skipped = true }
local skipPanel, skipHidden = JustLevelFilter.SplitSkipped({
    liveStep, elwynnKill, elwynnTurn, westfall, caveStep, mapless, deadmines,
}, 1429, zoneParent, zoneKind)
check("a skipped quest in this zone leaves the route", skipHidden[elwynnKill] and skipHidden[elwynnTurn] and not skipHidden[liveStep])
check("one skipped quest in this zone is one row", #skipPanel == 2 and skipPanel[1] == elwynnKill and skipPanel[2] == caveStep)
check("a skipped quest in another zone leaves both lists", skipHidden[westfall] and skipPanel[1] ~= westfall and skipPanel[2] ~= westfall)
check("a dungeon skip stays off the zone outside", skipHidden[deadmines] and skipPanel[1] ~= deadmines and skipPanel[2] ~= deadmines)
check("a skipped quest with no map stays on the route", not skipHidden[mapless])
check("no skipped quests in this zone leaves the panel empty", #JustLevelFilter.SplitSkipped({ liveStep }, 1429, zoneParent, zoneKind) == 0)
local fromCave = JustLevelFilter.SplitSkipped({ elwynnKill, westfall }, 50, zoneParent, zoneKind)
check("standing in a cave still lists that zone's skips", #fromCave == 1 and fromCave[1] == elwynnKill)
check("a quest id skip covers every step of that quest",
    JustLevelFilter.IsSkipped({ key = "9:kill", questId = 9 }, { [9] = true }))
check("a step key skip still matches that step",
    JustLevelFilter.IsSkipped({ key = "a:kill", questId = 1 }, { ["a:kill"] = true }))
local chainMap = { [10] = 11, [11] = 12, [12] = 13 }
local dependents = JustLevelFilter.DependentQuestIds(10, function(id)
    return chainMap[id]
end, { { questId = 99, afterQuest = 10 } })
check("skip dependents follow the chain", dependents[1] == 11 and dependents[2] == 12 and dependents[3] == 13)
check("skip dependents include afterQuest links", (function()
    for i = 1, #dependents do
        if dependents[i] == 99 then return true end
    end
    return false
end)())
local cascadeSkip = {}
JustLevelFilter.SetQuestSkipped(cascadeSkip, 10, "10:kill", true, function(id)
    return chainMap[id]
end)
check("skipping a quest marks its id", cascadeSkip[10] == true and cascadeSkip["10:kill"] == true)
check("skipping a quest marks the next in chain", cascadeSkip[11] == true and cascadeSkip[12] == true and cascadeSkip[13] == true)
JustLevelFilter.SetQuestSkipped(cascadeSkip, 10, "10:kill", false, function(id)
    return chainMap[id]
end)
check("unskip clears the chain", cascadeSkip[10] == nil and cascadeSkip[11] == nil and cascadeSkip["10:kill"] == nil)
local showingNow = {
    { key = "1:kill", questId = 1, title = "Wolves", map = 1429 },
    { key = "2:kill", questId = 2, title = "Kobold Candles", map = 1429 },
    { key = "2:turnin", questId = 2, title = "Kobold Candles", map = 1429 },
}
local skipNow = {}
JustLevelFilter.SetQuestSkipped(skipNow, 2, "2:kill", true)
local parkedNow = JustLevelFilter.WithSkipped(showingNow, skipNow)
local panelNow, hiddenNow = JustLevelFilter.SplitSkipped(parkedNow, 1429, zoneParent, zoneKind)
check("skip parks the quest on the list already showing",
    parkedNow[1].questId == 1 and not parkedNow[1].skipped
    and #panelNow == 1 and panelNow[1].questId == 2
    and hiddenNow[parkedNow[2]] and hiddenNow[parkedNow[3]])
local skipMain = io.open("JustLevel.lua", "r")
local skipMainText = skipMain:read("*a")
skipMain:close()
local skipBody = skipMainText:match("onSkip = function%(step%)(.-)\n                end,")
local parkAt = skipBody and skipBody:find("WithSkipped", 1, true)
local refreshAt = skipBody and skipBody:find("JustLevel.Refresh(true)", 1, true)
check("skip paints the pane before the route score", parkAt and refreshAt and parkAt < refreshAt)
local uiSkip = io.open("JustLevelUI.lua", "r")
local uiSkipText = uiSkip:read("*a")
uiSkip:close()
local combatSecure = uiSkipText:match("if combatLocked%(%) then\n        secureDirty = true\n(.-)\n        return")
check("combat still lays out the skipped list", combatSecure and combatSecure:find("layout()", 1, true) ~= nil)

parkedKill = { key = "parked", kind = "kill", skipped = true }
openTalk = { key = "open", kind = "talk" }
liveKill = { key = "live", kind = "kill" }
pulledKill = JustLevelFilter.PreferKillArea({ openTalk, parkedKill, liveKill }, function(step)
    return step.kind == "kill"
end)
check("the camp kill comes first and a skipped kill stays back", pulledKill[1] == liveKill and pulledKill[2] == openTalk and pulledKill[3] == parkedKill)
check("finished objectives are ready to turn in", JustLevelFilter.ObjectivesComplete({
    { finished = true },
    { numFulfilled = 8, numRequired = 8 },
}))
check("an open objective is not ready to turn in", not JustLevelFilter.ObjectivesComplete({
    { finished = true },
    { text = "Riverpaw Gnoll slain: 2/8", numRequired = 8 },
}))
check("no objectives yet is not a turn-in", not JustLevelFilter.ObjectivesComplete({}))
local turnin = JustLevelFilter.NpcTargetMacro("Marshal McBride")
check("turn-in macro targets the npc", turnin and turnin:find("/targetexact Marshal McBride", 1, true) == 1)
check("turn-in macro marks a friendly with a star", turnin and turnin:find("/tm [@target,noharm,nodead] !1", 1, true))
local injected = JustLevelFilter.NpcTargetMacro('McBride; /quit')
check("a turn-in name cannot add a macro line", injected and injected:find("/targetexact McBride quit", 1, true) == 1 and not injected:find("/quit", 1, true))

paneW, paneH = JustLevelFilter.DefaultPaneSize(1920, 1080)
check("the window starts at a third of the screen", paneW == 640 and paneH == 360)
smallW, smallH = JustLevelFilter.DefaultPaneSize(300, 200)
check("a small screen keeps a usable window", smallW == 240 and smallH == 160)
clampedW, clampedH = JustLevelFilter.ClampPaneSize(100, 4000, 1920, 1080)
check("a saved size stays on the screen", clampedW == 240 and clampedH == 1080)
savedW, savedH = JustLevelFilter.ClampPaneSize(nil, nil, 1920, 1080)
check("a new character uses the third of the screen", savedW == 640 and savedH == 360)
menuBoth = JustLevelFilter.QuestMenu(true, true)
check("a shareable quest offers share and abandon", menuBoth[1] == "Share" and menuBoth[2] == "Abandon")
menuMine = JustLevelFilter.QuestMenu(true, false)
check("a quest that cannot be shared only abandons", #menuMine == 1 and menuMine[1] == "Abandon")
check("a quest you do not have has no menu", #JustLevelFilter.QuestMenu(false, true) == 0)
menuSkip = JustLevelFilter.QuestMenu(true, true, true, false)
check("skip sits on the quest menu", menuSkip[1] == "Share" and menuSkip[2] == "Abandon" and menuSkip[3] == "Skip")
menuHeld = JustLevelFilter.QuestMenu(true, false, true, true)
check("a skipped quest offers abandon and unskip", menuHeld[1] == "Abandon" and menuHeld[2] == "Unskip")
menuOnly = JustLevelFilter.QuestMenu(false, false, true, false)
check("a step you do not have can still be skipped", #menuOnly == 1 and menuOnly[1] == "Skip")
menuCopy = JustLevelFilter.QuestMenu(true, false, true, false, true)
check("copy follows abandon and skip", menuCopy[1] == "Abandon" and menuCopy[2] == "Skip" and menuCopy[3] == "Copy Wowhead URL")
check("a quest you do not have can still copy its url", JustLevelFilter.QuestMenu(false, false, false, false, true)[1] == "Copy Wowhead URL")
check("summon imp is the spell url", JustLevelFilter.WowheadUrl("spell", 688, "Summon Imp") == "https://www.wowhead.com/forever/spell=688/summon-imp")
check("an apostrophe drops out of the wowhead slug", JustLevelFilter.WowheadUrl("quest", 465, "Nek'rosh's Gambit") == "https://www.wowhead.com/forever/quest=465/nekroshs-gambit")
check("a sea lion keeps its words", JustLevelFilter.WowheadUrl("quest", 272, "Trial of the Sea Lion") == "https://www.wowhead.com/forever/quest=272/trial-of-the-sea-lion")
check("a quest url can be just the id", JustLevelFilter.WowheadUrl("quest", 1486) == "https://www.wowhead.com/forever/quest=1486")
check("a blank name leaves the id", JustLevelFilter.WowheadUrl("quest", 1486, "  ") == "https://www.wowhead.com/forever/quest=1486")
check("a missing id has no url", JustLevelFilter.WowheadUrl("quest", nil, "Summon Imp") == nil)
check("the wowhead address opens in an edit box", JustLevelUI.WowheadCopyPlan({ popup = true }) == "popup")
check("a clipboard function still opens the edit box", JustLevelUI.WowheadCopyPlan({ popup = true, copy = true }) == "popup")
check("no edit box prints the wowhead address", JustLevelUI.WowheadCopyPlan({ copy = true }) == "chat")
check("a missing copy plan prints the address", JustLevelUI.WowheadCopyPlan(nil) == "chat")
local abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("The Hunt", nil, false)
check("a quest with no items uses the plain abandon dialog", abandonWhich == "ABANDON_QUEST" and abandonTitle == "The Hunt" and abandonExtra == nil)
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("The Relics", "Crate of Relics", true)
check("items the quest destroys are named in the dialog", abandonWhich == "ABANDON_QUEST_WITH_ITEMS" and abandonTitle == "The Relics" and abandonExtra == "Crate of Relics")
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt(nil, nil, true)
check("unnamed items still warn before abandon", abandonWhich == "ABANDON_QUEST_WITH_ITEMS" and abandonTitle == "this quest" and abandonExtra == "quest items")
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("", "", false)
check("a missing title still fills the abandon dialog", abandonWhich == "ABANDON_QUEST" and abandonTitle == "this quest" and abandonExtra == nil)
check("item names join for the abandon dialog", JustLevelFilter.AbandonItemList({ "Crate", "Torch" }) == "Crate, Torch")
check("a blank item list stays off the dialog", JustLevelFilter.AbandonItemList({}) == nil)
check("a classic item string is kept", JustLevelFilter.AbandonItemList("Crate, Torch") == "Crate, Torch")
check("a plain quest is not sharable", JustLevelFilter.QuestSharable(0) == false)
check("the sharable flag is bit 8", JustLevelFilter.QuestSharable(8) == true and JustLevelFilter.QuestSharable(15) == true)
check("other flags do not make a quest sharable", JustLevelFilter.QuestSharable(7) == false)
check("an unknown flag stays unknown", JustLevelFilter.QuestSharable(nil) == nil)
check("the quest log has to allow the share", JustLevelFilter.CanShareQuest(true, true) == true)
check("the quest log refusing a share hides it", JustLevelFilter.CanShareQuest(false, true) == false)
check("an unknown share check hides share", JustLevelFilter.CanShareQuest(nil, true) == false)
check("nothing about the log hides share", JustLevelFilter.CanShareQuest(nil, nil) == false)
local reads = 0
C_QuestLog = { IsQuestFlaggedCompleted = function(id)
    reads = reads + 1
    return id == 1
end }
check("the first completion read asks the log", JustLevelGuides.QuestCompleted(1) == true and reads == 1)
check("a repeated completion read is remembered", JustLevelGuides.QuestCompleted(1) == true and reads == 1)
JustLevelGuides.ForgetQuestCache()
check("forgetting the completion cache asks again", JustLevelGuides.QuestCompleted(1) == true and reads == 2)
C_QuestLog = nil

check("share stays hidden when you are not in a group", JustLevelFilter.CanShareQuest(true, false) == false)
check("a missing group check does not hide a share the log allows", JustLevelFilter.CanShareQuest(true, nil) == true)
check("a solid quest log keeps its background", JustLevelUI.BackdropAlpha(0.94, 0) == 0.94)
check("halfway transparency halves the background", JustLevelUI.BackdropAlpha(1, 50) == 0.5)
check("a clear quest log drops the background", JustLevelUI.BackdropAlpha(0.94, 100) == 0)
check("transparency below zero stays solid", JustLevelUI.BackdropAlpha(0.8, -10) == 0.8)
check("transparency above 100 is clear", JustLevelUI.BackdropAlpha(0.8, 140) == 0)
check("a missing transparency is solid", JustLevelUI.BackdropAlpha(0.95) == 0.95)
check("a typed transparency is clamped", JustLevelUI.ClampTransparency("40") == 40 and JustLevelUI.ClampTransparency(140) == 100 and JustLevelUI.ClampTransparency(-4) == 0)
check("a blank transparency is ignored", JustLevelUI.ClampTransparency("") == nil and JustLevelUI.ClampTransparency("nope") == nil)
check("a quest title keeps its name when levels are off", JustLevelUI.QuestTitle("Gather Boar Meat", 5, false) == "Gather Boar Meat")
check("a quest title appends the level when levels are on", JustLevelUI.QuestTitle("Gather Boar Meat", 5, true) == "Gather Boar Meat (5)")
check("a missing quest level leaves the title alone", JustLevelUI.QuestTitle("Train Apprentice", nil, true) == "Train Apprentice")
check("a blank quest title still gets a level", JustLevelUI.QuestTitle(nil, 12, true) == "Quest (12)")
check("an elite quest marks its level with a plus", JustLevelUI.QuestTitle("The Legend of Stalvan", 19, true, true) == "The Legend of Stalvan (19)+")
check("a negative level is shown as an elite", JustLevelUI.QuestTitle("The Legend of Stalvan", -19, true) == "The Legend of Stalvan (19)+")
check("levels off hide the elite mark", JustLevelUI.QuestTitle("The Legend of Stalvan", 19, false, true) == "The Legend of Stalvan")
provingStep = {
    questId = 31,
    kind = "kill",
    detail = "0/15 Skeletal Raider",
    progress = { cur = 0, max = 15 },
    questObjectives = provingLines,
}
provingText = JustLevelUI.StepObjectiveLines(provingStep, true)
check("the quest log lists every objective", #provingText == 3
    and provingText[1] == "0/15 Skeletal Raider"
    and provingText[2] == "0/3 Skeletal Healer"
    and (provingText[3] or ""):find("15/15 Skeletal Warder", 1, true) ~= nil)
check("a later stop keeps its own objective", #JustLevelUI.StepObjectiveLines(provingStep, false) == 1
    and JustLevelUI.StepObjectiveLines(provingStep, false)[1] == "0/15 Skeletal Raider")
check("one objective stays one row tall", JustLevelUI.ObjectiveRowHeight(1) == 36)
check("two objectives sit on the card without a blank row", JustLevelUI.ObjectiveRowHeight(2) == 48)
check("three objectives make the row taller", JustLevelUI.ObjectiveRowHeight(3) == 60)
reagentStep = {
    questId = 1458,
    kind = "item",
    detail = "0/7 Scorpashi Venom",
    questObjectives = {
        { detail = "0/7 Scorpashi Venom", finished = false },
        { detail = "0/3 Aged Kodo Hide\n", finished = false },
        { detail = "\n", finished = false },
    },
}
reagentCard = JustLevelUI.StepObjectiveLines(reagentStep, true)
check("step 1 does not grow a row for a trailing return", #reagentCard == 2
    and reagentCard[1] == "0/7 Scorpashi Venom"
    and reagentCard[2] == "0/3 Aged Kodo Hide")
check("objective text stays clear of the kind and XP", JustLevelUI.ObjectiveInset({
    kind = { GetStringWidth = function() return 30 end },
    range = { GetStringWidth = function() return 40 end, IsShown = function() return true end },
    xp = { GetStringWidth = function() return 50 end },
}) == -98)
check("a narrow corner still keeps a margin", JustLevelUI.ObjectiveInset({}) == -88)
check("a kill lists the quest objectives", JustLevelUI.ShowsQuestObjectives({ kind = "kill" }))
check("a turn-in does not list the quest objectives", not JustLevelUI.ShowsQuestObjectives({ kind = "turnin" }))
check("a pickup does not list the quest objectives", not JustLevelUI.ShowsQuestObjectives({ kind = "pickup", questId = 31 }))
seenObjectives = {}
check("the first card of a quest lists every objective", JustLevelUI.ShowsAllObjectives({ questId = 31, kind = "kill" }, seenObjectives))
check("the next stop of that quest stays on its own objective", not JustLevelUI.ShowsAllObjectives({ questId = 31, kind = "item" }, seenObjectives))
check("another quest lists its own objectives", JustLevelUI.ShowsAllObjectives({ questId = 32, kind = "kill" }, seenObjectives))
check("the range reads below and above", JustLevelUI.LevelRangePlain(3, 4) == "-3 to +4 levels")
check("the range colors the two ends", JustLevelUI.LevelRangeColored(3, 4) == "|cff3dcc6c-3|r |cffb4b4b4to|r |cffff8a26+4|r |cffb4b4b4levels|r")
local hingeLow, hingeWord, hingeHigh, hingeTail = JustLevelUI.LevelRangeParts(2, 10)
check("the range hinges on the word to", hingeLow == "-2" and hingeWord == "to" and hingeHigh == "+10" and hingeTail == "levels")
check("absolute levels follow the player", JustLevelUI.AbsoluteLevelText(35, 3, 4) == "(Levels 32 - 39)")
check("absolute levels do not go below 1", JustLevelUI.AbsoluteLevelText(2, 10, 1) == "(Levels 1 - 3)")
check("the legend names the player level", JustLevelUI.LevelLegend(35) == "Your level (35)")
check("the track ends are the span", JustLevelUI.LevelTickLabel(-10) == "-10" and JustLevelUI.LevelTickLabel(0) == "0" and JustLevelUI.LevelTickLabel(5) == "+5")
check("the center of the track is the player", math.abs(JustLevelUI.LevelTrackFraction(0) - 0.5) < 0.001)
check("ten below sits on the left end", JustLevelUI.LevelTrackFraction(-10) == 0 and JustLevelUI.LevelTrackFraction(10) == 1)
check("a low drag cannot cross the player", JustLevelUI.HandleOffset("below", 0.8) == 0 and JustLevelUI.HandleOffset("below", 0.35) == 3)
check("a high drag cannot cross the player", JustLevelUI.HandleOffset("above", 0.2) == 0 and JustLevelUI.HandleOffset("above", 0.7) == 4)
check("gold is the default theme", JustLevelUI.NormalizeTheme(nil) == "gold" and JustLevelUI.NormalizeTheme("nope") == "gold")
check("a theme name finds its color", JustLevelUI.ThemeById("Horde").id == "horde" and JustLevelUI.ThemeLabel("alliance") == "Alliance")
check("an unknown theme is not a choice", JustLevelUI.ThemeById("pink") == nil)
local goldR, goldG, goldB = JustLevelUI.ThemeColor("gold")
check("gold matches the old header color", goldR == 1 and goldG == 0.82 and goldB == 0)
local washR = JustLevelUI.ThemeWash("gold")
check("the gold tab wash stays dark", washR > 0.15 and washR < 0.25)
local classThemes = { "warrior", "paladin", "hunter", "rogue", "priest", "shaman", "mage", "warlock", "druid" }
local classThemeOk = true
for i = 1, #classThemes do
    local theme = JustLevelUI.ThemeById(classThemes[i])
    if not theme or theme.id ~= classThemes[i] then
        classThemeOk = false
        break
    end
end
check("every class color is a theme", classThemeOk)
check("a mage theme is still available by name", JustLevelUI.ThemeLabel("MAGE") == "Mage")
local shamanR, shamanG, shamanB = JustLevelUI.ThemeColor("shaman")
check("shaman uses the classic blue", shamanR == 0 and shamanG == 0.44 and shamanB == 0.87)
local priestR, priestG, priestB = JustLevelUI.ThemeColor("priest")
check("priest is white", priestR == 1 and priestG == 1 and priestB == 1)
local themeEntries = JustLevelUI.ThemeEntries()
local themeEntryOk = #themeEntries == #JustLevelUI.THEMES
for i = 1, #themeEntries do
    local theme = JustLevelUI.THEMES[i]
    local entry = themeEntries[i]
    if entry.value ~= theme.id or entry.label ~= theme.label
        or entry.r ~= theme.r or entry.g ~= theme.g or entry.b ~= theme.b then
        themeEntryOk = false
        break
    end
end
check("each theme in the list carries its color", themeEntryOk)
local swatchTextures = {}
local swatchPoint
local swatchButton = {
    leftTexture1 = { GetWidth = function() return 16 end },
    fontString = {
        GetUnboundedStringWidth = function() return 40 end,
        SetPoint = function(_, ...) swatchPoint = { ... } end,
    },
    AttachTexture = function()
        local tex = {
            points = {},
            SetSize = function(self, w, h) self.w, self.h = w, h end,
            SetPoint = function(self, ...) self.points[#self.points + 1] = { ... } end,
            SetColorTexture = function(self, r, g, b, a) self.color = { r, g, b, a } end,
            SetDrawLayer = function(self, layer) self.layer = layer end,
        }
        swatchTextures[#swatchTextures + 1] = tex
        return tex
    end,
}
local swatchWidth, swatchHeight = JustLevelUI.AttachThemeSwatch(swatchButton, 0.9, 0.22, 0.16)
check("a theme row paints a color block", swatchTextures[2]
    and swatchTextures[2].w == 10 and swatchTextures[2].h == 10
    and swatchTextures[2].color[1] == 0.9
    and swatchTextures[2].color[2] == 0.22
    and swatchTextures[2].color[3] == 0.16
    and swatchTextures[2].layer == "OVERLAY")
check("the color block sits beside the name", swatchPoint
    and swatchPoint[1] == "LEFT" and swatchPoint[2] == swatchTextures[1] and swatchPoint[4] == 6)
check("the row grows to fit the color block", swatchWidth == (16 - 3) + 4 + 14 + 6 + 40 + 2 and swatchHeight == 20)
check("a row without a color is left alone", JustLevelUI.AttachThemeSwatch(swatchButton) == nil and #swatchTextures == 2)
local legacyButton = { width = 80 }
function legacyButton:CreateTexture()
    return {
        shown = false,
        SetSize = function() end,
        SetPoint = function() end,
        SetColorTexture = function(self, r, g, b) self.color = { r, g, b } end,
        Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end,
    }
end
function legacyButton:GetWidth() return self.width end
function legacyButton:SetWidth(width) self.width = width end
check("a classic theme row keeps a color block", JustLevelUI.LegacyThemeSwatch(legacyButton, 1, 0.82, 0)
    and legacyButton.justLevelSwatch.shown
    and legacyButton.justLevelSwatch.color[1] == 1
    and legacyButton.justLevelSwatch.color[2] == 0.82
    and legacyButton.justLevelSwatch.color[3] == 0)
check("the classic row makes room for the block", legacyButton.width == 98)
check("a classic row without a color hides the block", JustLevelUI.LegacyThemeSwatch(legacyButton) == false
    and not legacyButton.justLevelSwatch.shown)
local plainSwatch = {}
function plainSwatch:SetTexture(path) self.path = path end
function plainSwatch:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
JustLevelUI.FillSwatch(plainSwatch, 0.3, 0.86, 0.28)
check("a color block tints a texture when it cannot paint a solid color", plainSwatch.path == "Interface\\ChatFrame\\ChatFrameBackground"
    and plainSwatch.vertex[1] == 0.3 and plainSwatch.vertex[2] == 0.86 and plainSwatch.vertex[3] == 0.28 and plainSwatch.vertex[4] == 1)
check("the options page is taller than the AddOns canvas", JustLevelUI.OptionsContentHeight() > 600)
check("a note under a nudged checkbox lines up with the heading", JustLevelUI.NoteOffset(-4) == 4)
check("a note with no nudge stays on the checkbox", JustLevelUI.NoteOffset(0) == 0)
check("a checkbox on the section edge uses the shared nudge", JustLevelUI.CheckBackset(0, -4) == -4)
check("a checkbox under an indented note backs up to the heading", JustLevelUI.CheckBackset(8, -4) == -12)
check("a short options page does not scroll", JustLevelUI.OptionsScrollRange(400, 500) == 0)
check("a tall options page scrolls the overflow", JustLevelUI.OptionsScrollRange(900, 500) == 400)
check("a missing options view does not scroll past the page", JustLevelUI.OptionsScrollRange(900) == 900)
check("scroll stays inside the list", JustLevelFilter.ScrollBy(10, 1, 100, 36) == 0)
check("scroll moves down the list", JustLevelFilter.ScrollBy(0, -1, 100, 36) == 36)
check("scroll stops at the end", JustLevelFilter.ScrollBy(90, -1, 100, 36) == 100)

local offered = {
    { index = 1, title = "Riverpaw Gnoll Bounty" },
    { index = 2, questId = 18, title = "Brotherhood of Thieves" },
}
local wanted = {
    { questId = 18, title = "Brotherhood of Thieves" },
    { questId = 7, title = "Kobold Camp Cleanup" },
}
local picked = JustLevelFilter.PickOffered(offered, wanted)
check("the offered recommended quest is the one on the route", picked and picked.questId == 18 and picked.index == 2)
check("a title match covers a gossip row with no id", JustLevelFilter.PickOffered({ { index = 1, title = "kobold camp cleanup" } }, wanted).index == 1)
check("an unrelated offer is left alone", JustLevelFilter.PickOffered({ { title = "The Barrens" } }, wanted) == nil)
local classicGossip = JustLevelFilter.GossipQuests("Riverpaw Gnoll Bounty", 8, false, false, false, false, "The Fargodeep Mine", 6, false, false, false, false)
check("classic gossip keeps the quest titles in order", #classicGossip == 2 and classicGossip[1].title == "Riverpaw Gnoll Bounty" and classicGossip[2].index == 2)
local modernGossip = JustLevelFilter.GossipQuests({ { questID = 18, title = "Brotherhood of Thieves" } })
check("modern gossip keeps the quest id", #modernGossip == 1 and modernGossip[1].questId == 18)
local steps = {
    { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup" },
    { questId = 7, kind = "kill", title = "Kobold Camp Cleanup" },
    { questId = 7, kind = "turnin", title = "Kobold Camp Cleanup" },
    { questId = 18, kind = "turnin", title = "Brotherhood of Thieves" },
    { questId = 40, kind = "pickup", title = "A Fishy Peril", skipped = true },
}
local grab, complete = JustLevelFilter.RecommendedLists(steps)
check("a pickup is recommended to grab", #grab == 1 and grab[1].questId == 7)
local starterSteps = {
    { questId = 96391, kind = "pickup", title = "The Underground Map", activateItem = true, item = { id = 274268, name = "Dark Iron Map" } },
    { questId = 2, kind = "kill", title = "Camp" },
}
local starterGrab = JustLevelFilter.RecommendedLists(starterSteps)
check("using a quest item is a recommended pickup", #starterGrab == 1 and starterGrab[1].questId == 96391)
check("the held starter is the one to activate", JustLevelFilter.StarterToActivate(starterSteps).questId == 96391)
check("a skipped starter is not activated", JustLevelFilter.StarterToActivate({
    { questId = 96391, kind = "pickup", activateItem = true, skipped = true, item = { id = 274268 } },
}) == nil)
local heldRoute = {
    { questId = 96391, kind = "pickup", activateItem = true, item = { id = 274268 } },
    { questId = 222, kind = "pickup", map = 1426, x = 0.3, y = 0.4 },
    { kind = "enter", map = 1455, x = 0.2, y = 0.4 },
    { questId = 7000, kind = "item", map = 16919, x = 0.5, y = 0.5, insideDungeon = true },
}
local heldStops = JustLevelFilter.RouteStops(heldRoute, 8)
check("the door stays off the route until the quest item is used", #heldStops == 1 and heldStops[1].map == 1426)
JustLevelFilter.PreferKillArea(starterSteps, function()
    return true
end)
check("a starter item stays in front of a camp", starterSteps[1].activateItem and starterSteps[1].questId == 96391)
check("a turn-in with work left is not ready", complete[1].questId == 18 and #complete == 1)
check("one reward is taken", JustLevelFilter.AutoRewardChoice(0) == 1 and JustLevelFilter.AutoRewardChoice(1) == 1)
check("several rewards wait", JustLevelFilter.AutoRewardChoice(3) == nil)

local none = JustLevelFilter.NormalizeInstancePickups(false, { "rfc", "wc" })
check("false instance pickups are none", next(none) == nil)
local all = JustLevelFilter.NormalizeInstancePickups(true, { "rfc", "wc" })
check("true instance pickups are every dungeon", all.rfc and all.wc and not all.deadmines)
local kept = JustLevelFilter.NormalizeInstancePickups({ rfc = true, gone = true }, { "rfc", "wc" })
check("unknown instance ids are dropped", kept.rfc and not kept.gone and not kept.wc)
check("select all fills the list", JustLevelFilter.AllInstancesSelected(JustLevelFilter.SelectAllInstances({ "rfc", "wc" }), { "rfc", "wc" }))
check("select none clears the list", not JustLevelFilter.AnyInstanceSelected(JustLevelFilter.SelectNoInstances(), { "rfc" }))
check("an attune pickup needs that chain", JustLevelFilter.AllowInstancePickup({ attuneId = "onyxia", attunePickups = { onyxia = true } }) and not JustLevelFilter.AllowInstancePickup({ attuneId = "onyxia", attunePickups = { moltencore = true } }))
check("a legacy attune boolean still works", JustLevelFilter.AllowInstancePickup({ attune = true, attunePickups = true }) and not JustLevelFilter.AllowInstancePickup({ attune = true, attunePickups = false }))
check("a dungeon pickup needs that instance", JustLevelFilter.AllowInstancePickup({ dungeonIds = { "rfc" }, instancePickups = { rfc = true } }))
check("an unselected dungeon is ignored", not JustLevelFilter.AllowInstancePickup({ dungeonIds = { "rfc" }, instancePickups = { wc = true } }))
check("an unknown dungeon owner is ignored", not JustLevelFilter.AllowInstancePickup({ dungeonIds = {}, instancePickups = { rfc = true } }))
check("attune wins over dungeon ownership", not JustLevelFilter.AllowInstancePickup({ attuneId = "moltencore", dungeonIds = { "brd" }, instancePickups = { brd = true }, attunePickups = {} }))
check("the instance stamp names the selection", JustLevelFilter.InstancePickupStamp({ wc = true, rfc = true }, { onyxia = true }) == "rfc,wc|onyxia")
check("an empty instance stamp is blank", JustLevelFilter.InstancePickupStamp({}, {}) == "|")
end
finishedChainChecks()

local function routeStrategyChecks()
local function spot(id, kind, x)
    return { questId = id, key = id .. ":" .. kind, kind = kind, map = 1, x = x, y = 0 }
end
local function logged(id, objX, turnX, ready)
    local quest = { questId = id, inLog = true, ready = ready and true or false }
    if not ready then
        quest.objectives = { spot(id, "kill", objX) }
    end
    quest.turnin = spot(id, "turnin", turnX)
    return quest
end
local here = { map = 1, x = 0, y = 0 }

local scoredSkip = JustLevelFilter.PlanRoute({
    {
        questId = 1, inLog = true, skipped = true,
        objectives = { spot(1, "kill", 0) },
        turnin = spot(1, "turnin", 0),
    },
    logged(2, 5, 0, false),
}, here, alongX)
check("pathing ignores a skipped quest", #scoredSkip >= 1 and scoredSkip[1].questId == 2)

check("a dungeon pauses routing", JustLevelFilter.PausesRouting("party"))
check("a raid pauses routing", JustLevelFilter.PausesRouting("raid"))
check("a battleground pauses routing", JustLevelFilter.PausesRouting("pvp"))
check("the open world keeps routing", not JustLevelFilter.PausesRouting("none") and not JustLevelFilter.PausesRouting(nil))
check("an arena keeps routing", not JustLevelFilter.PausesRouting("arena"))
local collected = {
    { questId = 1, kind = "item", objectiveDone = true },
    { questId = 1, kind = "item", detail = "1/4 Wolf Meat" },
    { questId = 1, kind = "turnin" },
    { questId = 2, kind = "kill", objectiveDone = true, skipped = true },
}
local keptLog, droppedLog = JustLevelFilter.DropFinishedObjectives(collected)
check("a collected objective leaves the quest log", droppedLog and #keptLog == 3 and keptLog[1].detail == "1/4 Wolf Meat" and keptLog[2].kind == "turnin")
check("a skipped objective stays in the quest log", keptLog[3].skipped and keptLog[3].questId == 2)
local droppedQuest, didDrop = JustLevelFilter.DropQuestSteps({
    { questId = 1, kind = "kill", inLog = true },
    { questId = 2, kind = "pickup" },
    { questId = 1, kind = "kill", inLog = true, skipped = true },
}, 1, "logged")
check("turning a quest in drops its logged rows", didDrop and #droppedQuest == 2 and droppedQuest[1].questId == 2)
check("a skipped row stays when the quest leaves the log", droppedQuest[2].skipped and droppedQuest[2].questId == 1)
local shownLog = {
    spot(1, "pickup", 0),
    spot(2, "kill", 10),
    spot(2, "turnin", 0),
    { questId = 3, kind = "kill", skipped = true, map = 1, x = 0, y = 0 },
}
local acceptedStops = { spot(1, "kill", 4), spot(1, "turnin", 0) }
acceptedStops[1].inLog = true
acceptedStops[2].inLog = true
local spliced = JustLevelFilter.SpliceLoggedQuest(shownLog, acceptedStops, here, alongX)
local function atKind(list, id, kind)
    for i = 1, #list do
        if list[i].questId == id and list[i].kind == kind then
            return i
        end
    end
    return nil
end
check("accepting removes the pickup", atKind(spliced, 1, "pickup") == nil)
check("the new objective is on the quest log", atKind(spliced, 1, "kill") ~= nil)
check("the objective stays ahead of its turn-in", atKind(spliced, 1, "kill") < atKind(spliced, 1, "turnin"))
check("the quest you already had stays", atKind(spliced, 2, "kill") ~= nil and atKind(spliced, 2, "turnin") ~= nil)
check("a skipped quest stays at the bottom", spliced[#spliced].skipped and spliced[#spliced].questId == 3)
local sameLog, stillThere = JustLevelFilter.DropFinishedObjectives(keptLog)
check("an open objective stays in the quest log", not stillThere and sameLog == keptLog)
local _, missingDrop = JustLevelFilter.DropFinishedObjectives(nil)
check("a missing list drops nothing", missingDrop == false)
check("scoring keeps eight steps at a time", JustLevelFilter.SCORE_STEPS == 8)
check("a hub handoff waits five seconds", JustLevelFilter.HUB_PAUSE_SECONDS == 5)
check("a finished recalculation waits five seconds", JustLevelFilter.RECALC_COOLDOWN_SECONDS == 5)
check("nearby scoring stays inside 200 yards", JustLevelFilter.NEAR_YARDS == 200)

local scorePool = {}
for i = 1, 12 do
    scorePool[i] = logged(100 + i, i * 10, i * 10 + 5, false)
end
local scored = JustLevelFilter.CapScoreQuests(scorePool, here, alongX, 8)
local scoredStops = 0
for i = 1, #scored do
    scoredStops = scoredStops + 1 + #(scored[i].objectives or {})
end
check("the score cap keeps the nearest quests", scored[1].questId == 101 and scored[#scored].questId < 112)
check("the score cap fills about eight stops", scoredStops >= 8 and scoredStops <= 10)
check("a small score list is left alone", #JustLevelFilter.CapScoreQuests({ logged(1, 2, 3, false) }, here, alongX, 8) == 1)

function checkCapHopPauses()
    local hopPauses = 0
    JustLevelFilter.CapScoreQuests(scorePool, here, alongX, 8, function()
        hopPauses = hopPauses + 1
    end)
    check("the score cap pauses after each pathing hop", hopPauses == #scorePool)
end
checkCapHopPauses()

local function yardStep(id, kind, yards)
    local step = spot(id, kind, 0)
    step.yards = yards
    return step
end
local closeWork = {
    questId = 1,
    inLog = true,
    objectives = { yardStep(1, "kill", 40) },
    turnin = yardStep(1, "turnin", 800),
}
local nearQuest, farQuest = JustLevelFilter.SplitQuest(closeWork, 200)
check("a nearby objective is scored", nearQuest and nearQuest.objectives and nearQuest.objectives[1].yards == 40 and not nearQuest.turnin)
check("the far turn-in waits", farQuest and farQuest.ready and farQuest.turnin and farQuest.turnin.yards == 800 and not farQuest.objectives)
local away = {
    questId = 2,
    inLog = true,
    objectives = { yardStep(2, "kill", 500) },
    turnin = yardStep(2, "turnin", 500),
}
local noneNear, allFar = JustLevelFilter.SplitQuest(away, 200)
check("a far quest stays out of the nearby score", noneNear == nil and allFar == away)
local whole = {
    questId = 3,
    inLog = true,
    objectives = { yardStep(3, "kill", 20) },
    turnin = yardStep(3, "turnin", 90),
}
local allNear, noFar = JustLevelFilter.SplitQuest(whole, 200)
check("a quest inside 200 yards is scored whole", allNear == whole and noFar == nil)
local parent = {
    questId = 1,
    inLog = true,
    ready = true,
    turnin = yardStep(1, "turnin", 400),
}
local follow = {
    questId = 9,
    afterQuest = 1,
    start = yardStep(9, "pickup", 300),
}
local farOrder = JustLevelFilter.OrderByYards({ follow, parent })
check("far quests wait in yard order behind the turn-in that unlocks them",
    farOrder[1].questId == 1 and farOrder[1].kind == "turnin" and farOrder[2].questId == 9)
check("beam width stays between 6 and 10",
    JustLevelFilter.BeamWidth(1) == 6 and JustLevelFilter.BeamWidth(8) == 8 and JustLevelFilter.BeamWidth(40) == 10)

local fresh = {
    questId = 9,
    start = spot(9, "pickup", 0),
    objectives = { spot(9, "kill", 5), spot(9, "object", 8) },
    turnin = spot(9, "turnin", 0),
}
local chain = JustLevelFilter.PlanRoute({ fresh }, here, alongX)
check("a quest starts before its objectives", chain[1].kind == "pickup" and chain[2].kind == "kill" and chain[3].kind == "object")
check("the turn-in is after the objectives", chain[4].kind == "turnin" and #chain == 4)

local camp = { map = 1, x = 20, y = 0 }
local beside = {
    logged(1, nil, 0, true),
    logged(2, 22, 0, false),
}
local leastCamp, leastSeconds, leastId = JustLevelFilter.PlanRoute(beside, camp, alongX)
check("the best path stays for the kill", leastCamp[1].questId == 2 and leastId == "least" and leastSeconds < 300)

local wrongWay = {
    logged(1, nil, -5, true),
    logged(2, 30, -5, false),
    logged(3, 32, 30, false),
}
local area, areaSeconds, areaId = JustLevelFilter.PlanRoute(wrongWay, here, alongX)
check("the best path does not cross the zone to turn in early",
    areaId == "least" and area[1].questId == 2 and area[2].questId == 3 and area[3].kind == "turnin")
check("the area route is the shorter one", areaSeconds == 690)

local function secondsX(from, to)
    if not from or not to or not from.x or not to.x then
        return 2400
    end
    local dx = from.x - to.x
    if dx < 0 then dx = -dx end
    return dx * 10
end
local function taxedTravel(from, to)
    return JustLevelFilter.TaxedSeconds(secondsX, 700, zoneParent, zoneKind)(from, to)
end
local home = { map = 1429, x = 0, y = 0 }
local function readyTurn(id, map, x, yards)
    return {
        questId = id,
        inLog = true,
        ready = true,
        turnin = { questId = id, key = id .. ":turnin", kind = "turnin", map = map, x = x, y = 0, yards = yards },
    }
end
local plainLeave = JustLevelFilter.PlanRoute({
    readyTurn(1, 1429, 8),
    readyTurn(2, 1436, 1),
}, home, secondsX)
local stickyLeave = JustLevelFilter.PlanRoute({
    readyTurn(1, 1429, 8),
    readyTurn(2, 1436, 1),
}, home, taxedTravel)
check("without a tax the closer zone wins", plainLeave[1].questId == 2)
check("a context switch tax keeps the route in this zone", stickyLeave[1].questId == 1)
local bounce = {
    questId = 3,
    inLog = true,
    objectives = { { questId = 3, kind = "kill", map = 1436, x = 1, y = 0 } },
    turnin = { questId = 3, kind = "turnin", map = 1429, x = 2, y = 0 },
}
local _, bounceSeconds = JustLevelFilter.PlanRoute({ bounce }, home, taxedTravel)
check("each zone change pays the tax", bounceSeconds == 220)
local stayQuest = {
    questId = 4,
    inLog = true,
    objectives = { { questId = 4, kind = "kill", map = 1429, x = 4, y = 0 } },
    turnin = { questId = 4, kind = "turnin", map = 1429, x = 5, y = 0 },
}
local _, staySeconds = JustLevelFilter.PlanRoute({ stayQuest }, home, taxedTravel)
check("staying in the zone skips the tax", staySeconds == 50)
local farHome = readyTurn(1, 1429, 0, 180)
local nearOther = readyTurn(2, 1436, 0, 100)
local untaxedFar = JustLevelFilter.OrderByYards({ farHome, nearOther }, home)
local taxedFar = JustLevelFilter.OrderByYards({ farHome, nearOther }, home, 700, zoneParent, zoneKind)
check("far stops follow yards when the tax is off", untaxedFar[1].questId == 2)
check("far stops pay the tax for leaving the zone", taxedFar[1].questId == 1)

local mandatory = JustLevelFilter.PlanRoute({ logged(4, 30, 0, false) }, here, alongX)
local woven = JustLevelFilter.SpliceQuestChains(mandatory, {
    {
        questId = 8,
        start = spot(8, "pickup", 10),
        objectives = { spot(8, "kill", 30) },
        turnin = spot(8, "turnin", 0),
    },
}, here, alongX, 4)
local function indexOf(path, id, kind)
    for i = 1, #path do
        if path[i].questId == id and path[i].kind == kind then
            return i
        end
    end
    return nil
end
local startAt = indexOf(woven, 8, "pickup")
local objAt = indexOf(woven, 8, "kill")
local handAt = indexOf(woven, 8, "turnin")
local haveAt = indexOf(woven, 4, "kill")
check("a pickup on the way is taken before its objective", startAt and objAt and startAt < objAt)
check("the pickup turn-in stays after its objective", handAt and objAt and objAt < handAt)
check("the pickup turn-in is not before the objective you already have", handAt and haveAt and haveAt < handAt)
check("the giver is the first stop when it is on the way out", woven[1].kind == "pickup")

function checkWeavePauses()
    local pauses = 0
    JustLevelFilter.SpliceQuestChains(mandatory, {
        {
            questId = 8,
            start = spot(8, "pickup", 10),
            objectives = { spot(8, "kill", 30) },
            turnin = spot(8, "turnin", 0),
        },
    }, here, alongX, 4, nil, function()
        pauses = pauses + 1
    end)
    check("weaving a pickup pauses between pathing hops", pauses > 0)
end
checkWeavePauses()

local kept = JustLevelFilter.SpliceQuestChains(mandatory, {
    {
        questId = 7,
        capSeconds = 45,
        start = spot(7, "pickup", 100),
        objectives = { spot(7, "kill", 100) },
        turnin = spot(7, "turnin", 100),
    },
}, here, alongX, 4)
check("a long detour is left out", #kept == #mandatory and indexOf(kept, 7, "pickup") == nil)

local townPath = {}
for i = 1, 8 do
    townPath[i] = spot(1, "kill", i * 5)
end
local townQuests = {}
for q = 1, 16 do
    townQuests[q] = {
        questId = 100 + q,
        start = spot(100 + q, "pickup", q),
        objectives = { spot(100 + q, "kill", q + 2) },
        turnin = spot(100 + q, "turnin", q + 1),
    }
end
local townCalls = 0
local function countingTravel(from, to)
    townCalls = townCalls + 1
    return alongX(from, to)
end
local townWoven = JustLevelFilter.SpliceQuestChains(townPath, townQuests, here, countingTravel, 4)
check("a town of pickups is woven in", #townWoven > #townPath)
check("a town of pickups does not try every arrangement", townCalls < 12000)

local chainMap = { [10] = 11, [11] = 12, [12] = 13, [13] = 14 }
local look = JustLevelFilter.ChainLookahead({ 10 }, function(id)
    return chainMap[id]
end, function(id, depth)
    return depth <= 3 and id ~= 14
end, 3)
check("lookahead stops at three turn-ins", #look == 3 and look[1].id == 11 and look[3].id == 13)
check("lookahead records the parent link", look[2].from == 11 and look[2].depth == 2)
check("lookahead allow can cut a chain early", (function()
    for i = 1, #look do
        if look[i].id == 14 then return false end
    end
    return true
end)())

local clustered = JustLevelFilter.ClusterObjectives({
    spot(1, "kill", 0),
    spot(2, "kill", 1),
    spot(3, "kill", 20),
    spot(4, "turnin", 0),
}, alongX, 25)
check("nearby objectives collapse into one stop", #clustered == 3)
check("a turn-in is never clustered away", clustered[3].kind == "turnin" and clustered[3].questId == 4)
check("the kept kill remembers the clustered quest", clustered[1].clustered and clustered[1].clustered[1] == 2)

local tied = {
    logged(1, 10, 0, false),
    logged(2, 10, 0, false),
}
tied[1].nextChain = 99
tied[2].nextChain = nil
local prefer = JustLevelFilter.PlanRoute(tied, here, alongX)
check("an equidistant follow-up unlock goes first", prefer[1].questId == 1)

local beamPath, beamSeconds, beamId = JustLevelFilter.PlanRoute(beside, camp, alongX)
check("the scored route is the best path", beamId == "least" and #beamPath > 0 and type(beamSeconds) == "number")
check("the scored route stays for the kill beside the camp", beamPath[1].questId == 2 and beamPath[1].kind == "kill")

local calls = 0
local function countingTravel(from, to)
    calls = calls + 1
    return alongX(from, to)
end
JustLevelFilter.PlanRoute(beside, camp, countingTravel)
check("the beam asks the pathing addon once per hop", calls == 12)

local unlocks = {
    { questId = 1, inLog = true, ready = true, nextChain = 3, turnin = spot(1, "turnin", 0) },
    {
        questId = 2, inLog = true,
        objectives = { spot(2, "kill", 12) },
        turnin = spot(2, "turnin", 0),
    },
    {
        questId = 3, afterQuest = 1,
        objectives = { spot(3, "kill", 12) },
        turnin = spot(3, "turnin", 0),
    },
}
local between = { map = 1, x = 10, y = 0 }
local bestOrder, bestTravel = JustLevelFilter.PlanRoute(unlocks, between, alongX)
check("the best path turns that quest in before leaving", bestOrder[1].questId == 1 and bestOrder[1].kind == "turnin")
local function kindAt(path, id, kind)
    for i = 1, #path do
        if path[i].questId == id and path[i].kind == kind then
            return i
        end
    end
    return nil
end
local followKill = kindAt(bestOrder, 3, "kill")
local campKill = kindAt(bestOrder, 2, "kill")
local followHand = kindAt(bestOrder, 3, "turnin")
check("the follow-up is cleared beside the kill you already walked to",
    followKill and campKill and followKill > campKill and followHand and followKill < followHand)
check("turning in first is the shorter route once the follow-up counts", bestTravel == 340)

local locked = {
    { questId = 1, inLog = true, ready = true, turnin = spot(1, "turnin", 30) },
    {
        questId = 3, afterQuest = 1,
        objectives = { spot(3, "kill", 0) },
        turnin = spot(3, "turnin", 30),
    },
}
local lockedOrder = JustLevelFilter.PlanRoute(locked, here, alongX)
check("a follow-up on top of you stays locked", lockedOrder[1].questId == 1 and lockedOrder[1].kind == "turnin")
check("the follow-up is next once that quest is in", lockedOrder[2].questId == 3 and lockedOrder[2].kind == "kill")

local ticks = 0
local function clock()
    ticks = ticks + 1
    return ticks
end
local paced = JustLevelFilter.StartBestPath(beside, camp, alongX)
local _, _, pacedDone = JustLevelFilter.StepBestPath(paced, 1, clock)
check("the first recalculation is Bramble", JustLevelFilter.RecalcName(1) == "Bramble")
check("recalculation names stay in order", JustLevelFilter.RecalcName(2) == "Cedar" and JustLevelFilter.RecalcName(20) == "Copper")
check("recalculation names repeat with a number", JustLevelFilter.RecalcName(21) == "Bramble 2" and JustLevelFilter.RecalcName(41) == "Bramble 3")
check("a missing recalculation index still has a name", JustLevelFilter.RecalcName(nil) == "Bramble" and JustLevelFilter.RecalcName(0) == "Bramble")
local seenName = {}
local namesUnique = true
for i = 1, #JustLevelFilter.RECALC_NAMES do
    local nick = JustLevelFilter.RecalcName(i)
    if seenName[nick] then
        namesUnique = false
    end
    seenName[nick] = true
end
check("recalculation nicknames do not repeat in one pass", namesUnique and #JustLevelFilter.RECALC_NAMES == 20)
check("a finished recalculation prints the time", JustLevelFilter.RecalcLine("Bramble", 49.2317) == "Bramble took 49.2 ms (too high).")
check("a routing slice names why it paused", JustLevelFilter.RecalcLine("Bramble", 12.04, "still routing") == "Bramble took 12.0 ms (still routing) (too high).")
check("a slice on the frame budget is too high", JustLevelFilter.RecalcLine("Bramble", JustLevelFilter.FRAME_BUDGET_MS) == "Bramble took 4.0 ms (too high).")
check("a slice under the frame budget stays plain", JustLevelFilter.RecalcLine("Bramble", 3.94) == "Bramble took 3.9 ms.")
check("a blank recalculation name still prints the time", JustLevelFilter.RecalcLine("", 1) == "Recalculation took 1.0 ms.")
check("a missing recalculation time still prints", JustLevelFilter.RecalcLine("Bramble", nil) == "Bramble took 0.0 ms.")
check("a slow slice links a debug report", JustLevelFilter.RecalcChat("Bramble", 12.04, "still routing", 3)
    == "Bramble took 12.0 ms (still routing) (too high). |cff88ccff|Hjustlevel:3|h[copy]|h|r")
check("a fast slice keeps its link", JustLevelFilter.RecalcChat("Bramble", 1, nil, 2)
    == "Bramble took 1.0 ms. |cff88ccff|Hjustlevel:2|h[copy]|h|r")
check("a recalc line without a report stays plain", JustLevelFilter.RecalcChat("Bramble", 1) == "Bramble took 1.0 ms.")
check("a debug link is the report id", JustLevelFilter.DebugLinkId("justlevel:3") == 3
    and JustLevelFilter.DebugLinkId("|Hjustlevel:4|h[copy]|h") == 4
    and JustLevelFilter.DebugLinkId("item:3") == nil
    and JustLevelFilter.DebugLinkId("justlevel:0") == nil)
local report = JustLevelFilter.DebugReport({
    name = "Bramble",
    ms = 12.04,
    note = "still routing",
    route = "Leveling",
    quest = "Kill Defias",
    search = JustLevelFilter.DebugSearch(true, "matrix"),
    beamWidth = 8,
    bestCost = 120.5,
    map = JustLevelFilter.DebugPlace({ name = "Elwynn Forest", map = 1429, x = 0.452, y = 0.621 }),
    front = JustLevelFilter.DebugFront({ title = "Kill Defias", kind = "kill", questId = 18, map = 1429, x = 0.46, y = 0.63 }),
    filled = 4,
    fillCount = 20,
    nodes = 6,
    beamCount = 8,
    playerLevel = 5,
    steps = 3,
    holds = "hub pause",
})
check("a debug report names the slice and the route", report == table.concat({
    "JustLevel debug",
    "Name: Bramble",
    "Time: 12.0 ms",
    string.format("Frame budget: %.1f ms", JustLevelFilter.FRAME_BUDGET_MS),
    "Over budget: yes",
    "Note: still routing",
    "Route: Leveling",
    "Quest: Kill Defias",
    "Search: still running (matrix)",
    "Beam width: 8",
    "Best cost: 120.5",
    "Player map: Elwynn Forest (map 1429 at 45.2%, 62.1%)",
    "Front step: Kill Defias, kill, quest 18, map 1429 at 46.0%, 63.0%",
    "Matrix: 4 / 20",
    "Stops: 6",
    "Beam count: 8",
    "Level: 5",
    "Steps: 3",
    "Holds: hub pause",
}, "\n"))
check("a short slice is inside the frame budget", string.find(JustLevelFilter.DebugReport({
    ms = 3.94,
    search = JustLevelFilter.DebugSearch(false),
}), "Over budget: no", 1, true) ~= nil and JustLevelFilter.DebugSearch(false) == "finished"
    and JustLevelFilter.DebugSearch(true) == "still running")
local debugMain = io.open("JustLevel.lua", "r")
local debugText = debugMain:read("*a")
debugMain:close()
check("the latest debug report outlives the chat line",
    debugText:find("reports.latest = text", 1, true) ~= nil
    and debugText:find("function JustLevel.OpenLatestDebugDump()", 1, true) ~= nil)
check("debug copy reopens that report without toggling debug",
    debugText:find('which == "copy" or which == "last"', 1, true) ~= nil
    and debugText:find("JustLevel.OpenLatestDebugDump()", 1, true) ~= nil)
local openAt = debugText:find("function JustLevel.OpenDebugDump(id)", 1, true)
local openEnd = openAt and debugText:find("\nend\n\n-- The chat link", openAt, true)
local openBody = openAt and openEnd and debugText:sub(openAt, openEnd)
check("a missing report stays quiet while debug is off",
    openBody
    and openBody:find("if not (JustLevelDB and JustLevelDB.debug) then", 1, true) ~= nil
    and openBody:find("No debug report yet.", 1, true) ~= nil
    and openBody:find("DEFAULT_CHAT_FRAME:AddMessage(text)", 1, true) ~= nil)
local uiFile = io.open("JustLevelUI.lua", "r")
local uiText = uiFile:read("*a")
uiFile:close()
check("the copy window waits for him to close it",
    uiText:find("The window stays up until the close button or Escape.", 1, true) ~= nil
    and uiText:find("A later chat line", 1, true) ~= nil)
check("a frame budget stops the search", pacedDone == false)
local pacedGuard = 0
local pacedPath
while not pacedDone and pacedGuard < 500 do
    pacedGuard = pacedGuard + 1
    pacedPath, _, pacedDone = JustLevelFilter.StepBestPath(paced, 1, clock)
end
check("the budgeted search finishes", pacedDone == true and pacedGuard > 0)
check("the budgeted order matches the full search",
    pacedPath and pacedPath[1] == beamPath[1] and #pacedPath == #beamPath)

local matrix = JustLevelFilter.TravelMatrix({
    { map = 1, x = 0, y = 0 },
    { map = 1, x = 2, y = 0 },
    { map = 1, x = 5, y = 0 },
}, alongX)
check("the travel matrix is symmetric", matrix[1][2] == matrix[2][1] and matrix[1][2] == 20)
check("the travel matrix diagonal is zero", matrix[2][2] == 0)
end
routeStrategyChecks()

function checkRouteStops()
    local heldStop = JustLevelFilter.RouteStop({
        map = 1429, x = 0.5, y = 0.4,
        title = "Wolves", stopKind = "objective",
        hold = true, radius = 45, questId = 33,
    })
    check("a held objective keeps its pin and radius", heldStop.hold == true and heldStop.radius == 45 and heldStop.kind == "objective" and heldStop.title == "Wolves")
    check("a held objective does not name the quest area", heldStop.questID == nil)

    local worked = JustLevelFilter.RouteStop({
        map = 1429, x = 0.5, y = 0.4,
        title = "Gather Boar Meat", questLevel = 5,
        detail = "Kill 8 Boars",
        stopKind = "objective", hold = true, questId = 33,
    }, true)
    check("a pin is named for the work at that step", worked.title == "Kill 8 Boars")
    check("the quest task sits on the pin tooltip with its level", worked.tooltip == "Gather Boar Meat (5)")

    local quietLevel = JustLevelFilter.RouteStop({
        map = 1429, x = 0.5, y = 0.4,
        title = "Gather Boar Meat", questLevel = 5,
        detail = "Kill 8 Boars",
    })
    check("a pin leaves the level off when tasks hide it", quietLevel.tooltip == "Gather Boar Meat")

    local counted = JustLevelFilter.RouteStop({
        map = 1429, x = 0.5, y = 0.4,
        title = "Riverpaw Gnoll Bounty",
        detail = "Riverpaw Gnoll slain: 2/10",
        stopKind = "objective", hold = true,
    })
    check("a pin keeps the objective and drops the live count", counted.title == "Riverpaw Gnoll")
    local countedAgain = JustLevelFilter.RouteStop({
        map = 1429, x = 0.5, y = 0.4,
        title = "Riverpaw Gnoll Bounty",
        detail = "8/10 Riverpaw Gnoll",
        stopKind = "objective", hold = true,
    })
    check("a later count keeps the same pin name", countedAgain.title == counted.title)

    local rank = JustLevelFilter.RouteStop({
        map = 1453, x = 0.2, y = 0.2,
        title = "Alchemy 1 - 75",
        detail = "Train with Lilyssia Nightbreeze here in Stormwind to go from 1 - 75 Alchemy",
        routeTitle = "Lilyssia Nightbreeze",
        stopKind = "talk",
    })
    check("a profession pin is named for the training", rank.title == "Train with Lilyssia Nightbreeze here in Stormwind to go from 1 - 75 Alchemy")
    check("a profession pin keeps the rank on the tooltip", rank.tooltip == "Alchemy 1 - 75")

    local turninStop = JustLevelFilter.RouteStop({
        map = 1429, x = 50, y = 40,
        title = "Kobold Camp Cleanup", routeTitle = "Marshal",
        detail = "Turn in to Marshal McBride",
        stopKind = "turnin", hold = false,
        questId = 33, handins = { 33, "nope" }, npcId = 197,
    })
    check("a turn-in pin is named for the hand-in", turninStop.title == "Turn in to Marshal McBride" and turninStop.tooltip == "Kobold Camp Cleanup" and turninStop.questID == 33 and turninStop.kind == "turnin")
    check("a turn-in is not a held stop", turninStop.hold == nil)
    check("percent coordinates become map fractions", turninStop.x == 0.5 and turninStop.y == 0.4)
    check("a turn-in keeps the hand-in and the npc", turninStop.handins[1] == 33 and #turninStop.handins == 1 and turninStop.npc == 197)

    local clamped = JustLevelFilter.RouteStop({ map = 1429, x = 101, y = 0, stopKind = "pickup" })
    check("a coordinate just past the map is kept", clamped and clamped.x == 1 and clamped.y == 0)
    check("the corner of a map is a real place", JustLevelFilter.RouteStop({ map = 1429, x = 0, y = 0 }).x == 0)

    local sent = JustLevelFilter.RouteStops({
        { map = 0, x = 0.2, y = 0.2, title = "nope" },
        { map = 1429, x = 0.2, y = 0.2, title = "yes", stopKind = "pickup", questId = 8 },
        { skipped = true, map = 1429, x = 0.3, y = 0.3, title = "skip" },
        { map = 1429, x = 250, y = 0.3, title = "off the map" },
    }, 8)
    check("one bad place does not drop the route", #sent == 1 and sent[1].title == "yes" and sent[1].questID == 8)

    local mixed = JustLevelFilter.RouteStops({
        { map = 1455, x = 0.27, y = 0.47, title = "Enter", stopKind = "objective" },
        { map = 16919, x = 0.4, y = 0.5, title = "Underground Map", insideDungeon = true, kind = "item" },
    }, 8)
    check("an inside drop is left off the world route", #mixed == 1 and mixed[1].title == "Enter")

    local manyStops = {}
    for i = 1, 9 do
        manyStops[i] = { map = 1429, x = i / 100, y = 0.1, title = "s" .. i }
    end
    local firstEight = JustLevelFilter.RouteStops(manyStops)
    check("the route keeps the first eight places", #firstEight == 8 and firstEight[8].title == "s8")

    local dirty = JustLevelFilter.RouteStop({
        map = 1453, x = 0.2, y = 0.2,
        hold = true, radius = 45,
        npcId = 0, handins = {},
        questId = 9, stopKind = "objective",
    })
    check("a held place drops fields that would refuse the route", dirty.npc == nil and dirty.handins == nil and dirty.questID == nil and dirty.hold == true)

    local ranks = {
        { guide = "prof-alchemy", map = 1453, x = 0.2, y = 0.2, title = "next" },
        { guide = "prof-alchemy", map = 1453, x = 0.3, y = 0.3, title = "later" },
    }
    local nextRank = JustLevelFilter.RouteStops(ranks)
    check("a profession guide points at the next rank only", #nextRank == 1 and nextRank[1].title == "next")
end
checkRouteStops()

check("questie and pathing addons are optional", toc:find("## OptionalDeps: Questie, EasyFind, EasyFind_GPS, ShortestPathForever", 1, true) ~= nil)
check("only questiedb is required", (toc:match("## Dependencies: ([^\r\n]+)") or "") == "QuestieDB")
check("display ids load with the addon", toc:find("\nJustLevelDisplays.lua\n", 1, true) ~= nil)
check("gamepad support loads with the addon", toc:find("\nJustLevelGamepad.lua\n", 1, true) ~= nil)
check("gamepad support loads before the UI", (function()
    local gamepadAt = toc:find("\nJustLevelGamepad.lua\n", 1, true)
    local uiAt = toc:find("\nJustLevelUI.lua\n", 1, true)
    return gamepadAt and uiAt and gamepadAt < uiAt
end)())
check("pathing loads with the addon", toc:find("\nJustLevelPath.lua\n", 1, true) ~= nil)
check("the pathing arrow loads with the addon", toc:find("\nJustLevelArrow.lua\n", 1, true) ~= nil)
check("flight paths load with the addon", toc:find("\nJustLevelFlights.lua\n", 1, true) ~= nil)
check("travel loads after flights and before the quest data", (function()
    local flightsAt = toc:find("\nJustLevelFlights.lua\n", 1, true)
    local travelAt = toc:find("\nJustLevelTravel.lua\n", 1, true)
    local dataAt = toc:find("\nJustLevelData.lua\n", 1, true)
    return flightsAt and travelAt and dataAt and flightsAt < travelAt and travelAt < dataAt
end)())
check("the binding file stays out of the toc", not toc:find("Bindings.xml", 1, true))

function checkRecalcBinding()
    local bindingsFile = io.open("Bindings.xml", "r")
    local bindings = bindingsFile:read("*a")
    bindingsFile:close()
    local bindingsCode = bindings:gsub("<!%-%-[^>]*%-%->", "")
    local _, bindingCategories = bindingsCode:gsub('category="BINDING_HEADER_JUSTLEVEL"', "")
    check("the recalc binding is in the JustLevel category", bindingsCode:find('<Binding name="JUSTLEVEL_RECALCULATE" category="BINDING_HEADER_JUSTLEVEL">', 1, true) ~= nil)
    check("both keys use the JustLevel category global", bindingCategories == 2)
    check("the category is not a raw HEADER_ token", not bindingsCode:find("header=", 1, true) and not bindingsCode:find('category="HEADER_JUSTLEVEL"', 1, true) and not bindingsCode:find("BINDING_HEADER_HEADER_", 1, true))
    check("the recalc binding presses JustLevelBindingRecalculate", bindings:find("JustLevelBindingRecalculate();", 1, true) ~= nil)

    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    check("the key bindings menu names JustLevel", main:find('_G["BINDING_HEADER_JUSTLEVEL"] = "JustLevel"', 1, true) ~= nil)
    check("the key bindings menu names the recalc key", main:find('_G["BINDING_NAME_JUSTLEVEL_RECALCULATE"] = "Recalculate route"', 1, true) ~= nil)
    check("the binding handler is global", main:find("function JustLevelBindingRecalculate()", 1, true) ~= nil)
    check("slash recalc uses the binding action", main:find("JustLevel.Recalculate()", 1, true) ~= nil)
    check("cycle targets clicks the secure target button", bindings:find('<Binding name="CLICK JustLevelCycleTarget:LeftButton" category="BINDING_HEADER_JUSTLEVEL">', 1, true) ~= nil)
    check("the key bindings menu names cycle targets", main:find('_G["BINDING_NAME_CLICK JustLevelCycleTarget:LeftButton"] = "Cycle targets"', 1, true) ~= nil)

    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the cycle button is the secure click target", ui:find('CreateFrame("Button", "JustLevelCycleTarget"', 1, true) ~= nil)
    check("the cycle button uses the shared click handler", ui:find("JustLevelFilter.CYCLE_TARGET_AFTER", 1, true) ~= nil)
    check("the cycle wrap pre-body returns a message", ui:find('SecureHandlerWrapScript(cycleButton, "OnClick", cycleButton, "return nil, true"', 1, true) ~= nil)
end
checkRecalcBinding()

function checkGamepad()
    check("gamepad helpers load", JustLevelGamepad ~= nil)
    check("gamepad stays quiet without Forever APIs", JustLevelGamepad.Available() == false)
    check("gamepad show is a no-op without APIs", JustLevelGamepad.Show({}) == nil)
    check("gamepad hide is a no-op without APIs", JustLevelGamepad.Hide({}) == nil)
    check("gamepad refresh is a no-op without APIs", JustLevelGamepad.Refresh({}) == nil)
    check("cycle targets needs the secure button", JustLevelGamepad.CycleTargets() == false)
    check("use quest item needs the item button", JustLevelGamepad.UseQuestItem() == false)

    do
        local clicked, usedClick = {}, false
        local attrs = {
            count = 2,
            index = 1,
            useOnKeyDown = false,
            name1 = "Boar",
            name2 = "Wolf",
            fresh2 = "/targetexact Wolf",
            keep2 = "/targetexact Wolf",
            macrotext = "/targetexact Boar",
        }
        _G.JustLevelCycleTarget = {
            GetAttribute = function(_, key)
                return attrs[key]
            end,
            SetAttribute = function(_, key, value)
                attrs[key] = value
            end,
            GetScript = function()
                return nil
            end,
            Click = function()
                usedClick = true
            end,
        }
        function SecureActionButton_OnClick(button, inputButton, down, isKeyPress, isSecureAction)
            clicked[#clicked + 1] = {
                button = button,
                inputButton = inputButton,
                down = down and true or false,
                isKeyPress = isKeyPress and true or false,
                isSecureAction = isSecureAction and true or false,
            }
        end
        local ok = JustLevelGamepad.CycleTargets()
        check("cycle targets drives SecureActionButton_OnClick", ok and #clicked == 1 and clicked[1].button == _G.JustLevelCycleTarget)
        check("cycle targets fires the release edge", clicked[1] and clicked[1].down == false and clicked[1].isKeyPress == true)
        check("cycle targets does not Button:Click the secure header", usedClick == false)
        check("cycle targets advances the secure row", attrs.index == 2 and attrs.macrotext == "/targetexact Wolf")
        _G.JustLevelCycleTarget = nil
        SecureActionButton_OnClick = nil

        local itemClicks = 0
        usedClick = false
        _G.JustLevelItemButton = {
            IsShown = function()
                return true
            end,
            GetScript = function()
                return nil
            end,
            Click = function()
                usedClick = true
            end,
        }
        function SecureActionButton_OnClick()
            itemClicks = itemClicks + 1
        end
        check("use quest item drives SecureActionButton_OnClick", JustLevelGamepad.UseQuestItem() == true and itemClicks == 1)
        check("use quest item does not Button:Click", usedClick == false)
        _G.JustLevelItemButton = nil
        SecureActionButton_OnClick = nil
    end

    local shown, hidden, focused, skipped = {}, {}, nil, {}
    InputUtil = {
        IsGamepadUIEnabled = function()
            return true
        end,
    }
    GamepadMode = {
        FrameControlsManager = {
            focusedFrame = nil,
            SkipGamepadAutoFocus = function(_, frame)
                skipped[#skipped + 1] = frame
                frame.skipGamepadAutoFocus = true
            end,
            FrameShown = function(_, frame, isPopup)
                shown[#shown + 1] = {
                    frame = frame,
                    isPopup = isPopup and true or false,
                    skipped = frame.skipGamepadAutoFocus and true or false,
                }
                focused = frame
                GamepadMode.FrameControlsManager.focusedFrame = frame
            end,
            FrameHidden = function(_, frame)
                hidden[#hidden + 1] = frame
                if focused == frame then
                    focused = nil
                    GamepadMode.FrameControlsManager.focusedFrame = nil
                end
            end,
            DismissOnUnfocus = function(_, frame)
                frame.dismissOnUnfocus = true
            end,
        },
    }
    local footer = {
        prompts = {},
        AddStandardSelectPrompt = function(self)
            self.prompts[#self.prompts + 1] = "select"
        end,
        AddStandardBackPrompt = function(self)
            self.prompts[#self.prompts + 1] = "back"
        end,
        AddPromptedBinding = function(self, binding)
            self.prompts[#self.prompts + 1] = binding
        end,
        Finalize = function() end,
        ShowAndActivateBindings = function(self)
            self.active = true
        end,
        HideAndDeactivateBindings = function(self)
            self.active = false
        end,
    }
    GamepadSharedUtility = {
        CreatePromptedBindingFooter = function()
            return footer
        end,
        CreatePromptedBinding = function(key, fn, label)
            return { key = key, fn = fn, label = label, AddCondition = function() end, SetVisibilityType = function() end }
        end,
    }
    local selected = false
    SmartNavigation = {
        SetScrollFrameForFrame = function() end,
        SelectFirstButton = function()
            selected = true
        end,
        RefreshButtonGroups = function()
            selected = "refresh"
        end,
        GetCurrentButton = function()
            return true
        end,
    }
    GAMEPAD_FACE_LEFT = "PADLSHOULDER"
    GAMEPAD_FACE_TOP = "PADY"

    local frame = {
        hooks = {},
        visible = true,
        HookScript = function(self, script, fn)
            self.hooks[script] = fn
        end,
        IsShown = function(self)
            return self.visible
        end,
    }
    JustLevelGamepad.Wire(frame, {
        footerName = "TestFooter",
        keepVisibleOnBack = true,
        isPopup = true,
        setupFooter = function(built)
            built:AddPromptedBinding("extra")
        end,
    })
    check("gamepad wires once", frame.justLevelGamepadWired == true)
    check("gamepad shares a focus group", frame.FrameControlManagerGroup == "JustLevel")
    check("gamepad keeps the window when B backs out", frame.returnToPlayerControl == true)
    check("gamepad marks popups for dismiss", frame.dismissOnUnfocus == true)
    check("gamepad footer has select and back", footer.prompts[1] == "select" and footer.prompts[#footer.prompts] == "back")
    check("gamepad footer keeps custom prompts", footer.prompts[2] == "extra")
    check("gamepad is available with Forever stubs", JustLevelGamepad.Available() == true)

    frame.hooks.OnShow(frame)
    check("gamepad registers a shown popup", #shown == 1 and shown[1].frame == frame and shown[1].isPopup == true)
    check("a focusing popup does not skip autofocus", shown[1].skipped == false and #skipped == 0)
    frame:FocusGamepad()
    check("gamepad focus shows the footer", footer.active == true and selected == true)
    JustLevelGamepad.Refresh(frame)
    check("gamepad refresh rebuilds navigation", selected == "refresh")
    frame:UnfocusGamepad()
    check("gamepad unfocus hides the footer", footer.active == false)
    check("gamepad close drops focus without hiding", frame:SmartNavigationCloseHandler() == true and #hidden == 1 and hidden[1] == frame)

    local hud = {
        hooks = {},
        visible = true,
        HookScript = function(self, script, fn)
            self.hooks[script] = fn
        end,
        IsShown = function(self)
            return self.visible
        end,
    }
    JustLevelGamepad.Wire(hud, {
        footerName = "HudFooter",
        passive = true,
        keepVisibleOnBack = true,
    })
    hud.hooks.OnShow(hud)
    check("a hud pane skips autofocus", #skipped == 1 and skipped[1] == hud)
    check("a hud pane still joins the focus stack", shown[#shown].frame == hud and shown[#shown].isPopup == true and shown[#shown].skipped == true)
    check("a hud pane is not dismissed on unfocus", hud.dismissOnUnfocus ~= true)
    local shownBeforeBack = #shown
    local hiddenBeforeBack = #hidden
    check("hud back stays on the stack without stealing focus",
        hud:SmartNavigationCloseHandler() == true
            and #hidden == hiddenBeforeBack + 1
            and #shown == shownBeforeBack + 1
            and shown[#shown].skipped == true)

    JustLevelGamepad.Wire(frame, {})
    check("gamepad wire is idempotent", frame.FocusGamepad ~= nil)

    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the quest log wires for gamepad", ui:find('JustLevelGamepad.Wire(pane', 1, true) ~= nil)
    check("the targets window wires for gamepad", ui:find('JustLevelGamepad.Wire(targetPane', 1, true) ~= nil)
    check("the guide window wires for gamepad", ui:find('JustLevelGamepad.Wire(picker', 1, true) ~= nil)
    check("the quest menu wires for gamepad", ui:find('JustLevelGamepad.Wire(questMenu', 1, true) ~= nil)
    check("the quest log stays passive for gamepad", ui:find("passive = true", 1, true) ~= nil)
    check("quest rows answer gamepad select", ui:find("function row:OnSmartNavClick()", 1, true) ~= nil)

    InputUtil = nil
    GamepadMode = nil
    GamepadSharedUtility = nil
    SmartNavigation = nil
    GAMEPAD_FACE_LEFT = nil
    GAMEPAD_FACE_TOP = nil
end
checkGamepad()

function checkPathing()
dofile("JustLevelPath.lua")
dofile("JustLevelArrow.lua")

check("an unknown pathing addon is shortest path", JustLevelPath.Normalize("nope") == "spf" and JustLevelPath.Normalize(nil) == "spf")
check("easyfind is a pathing choice", JustLevelPath.Normalize("EasyFind") == "easyfind" and JustLevelPath.Normalize("gps") == "easyfind")
check("easyfind walks one step", JustLevelPath.OneStep("easyfind") == true and JustLevelPath.OneStep("spf") == false)
check("shortest path aliases stay on shortest path", JustLevelPath.ByName("shortest path forever").id == "spf")
check("pathing cycles between the two", JustLevelPath.Next("spf") == "easyfind" and JustLevelPath.Next("easyfind") == "spf")
check("there are two pathing addons", #JustLevelPath.Choices() == 2)
check("a missing pathing addon stays in the list", JustLevelPath.MenuLabel("easyfind", false) == "EasyFind (not installed)")
check("an installed pathing addon is named plain", JustLevelPath.MenuLabel("spf", true) == "Shortest Path Forever")
check("missing easyfind names easyfind", JustLevelPath.MissingText("easyfind") == "no EasyFind")
check("missing shortest path names shortest path", JustLevelPath.MissingText("spf") == "no Shortest Path")
check("nothing is ready until an addon is there", JustLevelPath.Ready("spf") == false and JustLevelPath.Ready("easyfind") == false)

ShortestPathForever = {
    API = {
        version = 2,
        Estimate = function(map, x, y, map2, x2, y2)
            return map == 1 and map2 == 2 and 40 or -1
        end,
    },
}
check("shortest path is ready at version 2", JustLevelPath.Ready("spf") == true)
check("shortest path estimates the trip", JustLevelPath.Estimate("spf", { map = 1, x = 0, y = 0 }, { map = 2, x = 1, y = 1 }) == 40)
check("a bad estimate is ignored", JustLevelPath.Estimate("spf", { map = 3, x = 0, y = 0 }, { map = 3, x = 1, y = 1 }) == nil)
check("easyfind does not borrow a shortest path time", JustLevelPath.Estimate("easyfind", { map = 1, x = 0, y = 0 }, { map = 2, x = 1, y = 1 }) == nil)
ShortestPathForever.API.version = 3
check("a newer shortest path api is left alone", JustLevelPath.Ready("spf") == false)
ShortestPathForever = nil

local gpsCalls = {}
local gpsHandlers = {}
local gpsDest
local gpsActions = { navigate = true, navigateTrip = true, clear = true, destination = true }
EasyFind = {
    API = {
        HasAction = function(id, name)
            return id == "gps" and gpsActions[name] and true or false
        end,
        CallAction = function(id, name, a, b)
            gpsCalls[#gpsCalls + 1] = { name = name, a = a, b = b }
            if name == "clear" and gpsHandlers.routeCleared then
                gpsHandlers.routeCleared()
            end
            if name == "destination" then
                return gpsDest
            end
            if name == "navigate" or name == "navigateTrip" then
                return true
            end
            return nil
        end,
        On = function(id, event, fn)
            gpsHandlers[event] = fn
        end,
    },
}
check("easyfind without its gps is named", JustLevelPath.MissingText("easyfind") == "no EasyFind GPS")
gpsActions.navigate = false
check("easyfind without navigate is not ready", JustLevelPath.Ready("easyfind") == false)
gpsActions.navigate = true
check("easyfind gps is ready", JustLevelPath.Ready("easyfind") == true)
check("one pathing addon is not a conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)
ShortestPathForever = {
    API = {
        version = 2,
    },
}
check("both pathing addons are a conflict", JustLevelPath.Conflict() == true)
do
    local warn = JustLevelPath.ConflictText() or ""
    check("the conflict warning names both addons", warn:find("EasyFind", 1, true) ~= nil and warn:find("Shortest Path Forever", 1, true) ~= nil)
end
ShortestPathForever = nil
check("clearing shortest path clears the conflict", JustLevelPath.Conflict() == false and JustLevelPath.ConflictText() == nil)

local trip = JustLevelPath.Destinations({
    { map = 10, x = 0.2, y = 0.3, title = "Pick up", kind = "pickup", questID = 5, npcName = "Innkeeper" },
    { map = 11, x = 0.4, y = 0.5, title = "Kill", kind = "objective", hold = true },
})
check("a pickup is an offer", trip[1].questMark == "offer" and trip[1].questID == 5 and trip[1].npcName == "Innkeeper")
check("the stop before the last arrives quietly", trip[1].quietArrival == true and trip[1].mapID == 10)
check("a held objective stays held", trip[2].hold == true and trip[2].quietArrival == nil and trip[2].questMark == nil)

local cleared = 0
JustLevelPath.OnCleared(function()
    cleared = cleared + 1
end)
gpsCalls = {}
check("a trip goes to navigateTrip", JustLevelPath.Navigate("easyfind", {
    { map = 10, x = 0.2, y = 0.3, title = "Pick up", kind = "pickup" },
    { map = 11, x = 0.4, y = 0.5, title = "Kill", kind = "objective", hold = true },
}) == true)
check("the trip stays quiet and keeps the hearthstone", gpsCalls[1].name == "navigateTrip" and gpsCalls[1].b.quiet == true and gpsCalls[1].b.avoid.hearth == true)
check("the plan counts as leading", JustLevelPath.Leading() == true)
gpsHandlers.routeStarted({ mapID = 11, x = 0.4, y = 0.5, name = "Kill" })
gpsDest = { mapID = 11, x = 0.4, y = 0.5 }
check("the landed route still leads", JustLevelPath.Leading() == true and cleared == 0)
gpsCalls = {}
JustLevelPath.Release("easyfind")
local clearedOurs = false
for i = 1, #gpsCalls do
    if gpsCalls[i].name == "clear" then
        clearedOurs = true
    end
end
check("our route is cleared", clearedOurs and cleared == 0 and JustLevelPath.Leading() == false)

gpsCalls = {}
JustLevelPath.Navigate("easyfind", { { map = 12, x = 0.1, y = 0.2, title = "One", kind = "turnin", questID = 9 } })
check("one stop uses navigate", gpsCalls[1].name == "navigate" and gpsCalls[1].a.questMark == "turnin" and gpsCalls[1].a.questID == 9)
gpsHandlers.routeStarted({ mapID = 12, x = 0.1, y = 0.2 })
gpsHandlers.routeStarted({ mapID = 99, x = 0.9, y = 0.9 })
check("someone else's route is left alone", cleared == 1 and JustLevelPath.Leading() == false)
gpsCalls = {}
JustLevelPath.Release("easyfind")
check("a route we do not own is not cleared", #gpsCalls == 0)

JustLevelPath.Navigate("easyfind", { { map = 13, x = 0.5, y = 0.5, title = "Wait" } })
local before = cleared
gpsHandlers.routeCleared()
check("a clear during the plan is the planner", cleared == before and JustLevelPath.Leading() == true)
gpsHandlers.routeStarted({ mapID = 13, x = 0.5, y = 0.5 })
gpsDest = { mapID = 13, x = 0.5, y = 0.5 }
gpsHandlers.routeCleared()
check("the player putting the arrow away is remembered", cleared == before + 1 and JustLevelPath.Leading() == false)

JustLevelPath.Navigate("easyfind", { { map = 14, x = 0.2, y = 0.2, title = "Drop" } })
JustLevelPath.Release("easyfind")
gpsCalls = {}
gpsHandlers.routeStarted({ mapID = 14, x = 0.2, y = 0.2 })
check("the dropped plan is cleared when it starts", #gpsCalls == 1 and gpsCalls[1].name == "clear" and JustLevelPath.Leading() == false)

gpsDest = nil
local clock = 100
GetTime = function()
    return clock
end
JustLevelPath.Navigate("easyfind", { { map = 15, x = 0.3, y = 0.3, title = "Slow" } })
check("a plan that has not landed yet still leads", JustLevelPath.Leading() == true)
clock = 109
check("a plan that never lands stops leading", JustLevelPath.Leading() == false)
GetTime = nil

clock = 400
GetTime = function()
    return clock
end
JustLevelPath.Navigate("easyfind", {
    { map = 16, x = 0.1, y = 0.2, title = "Boars" },
    { map = 16, x = 0.8, y = 0.9, title = "Turn in" },
})
gpsDest = { mapID = 16, x = 0.8, y = 0.9 }
check("the line still up is not the new quest order", JustLevelPath.Leading() == true)
clock = 409
check("a reorder that never draws is given up", JustLevelPath.Leading() == false)
JustLevelPath.Navigate("easyfind", {
    { map = 16, x = 0.1, y = 0.2, title = "Boars" },
    { map = 16, x = 0.8, y = 0.9, title = "Turn in" },
})
gpsHandlers.routeStarted({ mapID = 16, x = 0.8, y = 0.9, name = "Turn in" })
clock = 430
check("a drawn reorder keeps the line", JustLevelPath.Leading() == true)
JustLevelPath.Release("easyfind")
GetTime = nil

check("turn delta takes the short way round", math.abs(JustLevelArrow.TurnDelta(0.1, math.pi * 2 - 0.1) - 0.2) < 0.0001)
check("bearing faces the pin", math.abs(JustLevelArrow.Bearing(0, 0, 1, 0)) < 0.0001)
local bendX, bendY = JustLevelArrow.NextBend({ 0, 0, 8, 0, 8, 12, 30, 12 }, { 0, 8, 20, 42 }, 0)
check("a bend inside the lookahead is the aim", bendX == 8 and bendY == 0)
local straightX, straightY = JustLevelArrow.NextBend({ 0, 0, 5, 0, 10, 0, 15, 0, 25, 0, 40, 0 }, { 0, 5, 10, 15, 25, 40 }, 0)
check("a straight path aims ahead along it", straightX == 15 and straightY == 0)
local nextX, nextY = JustLevelArrow.NextBend({ 0, 0, 8, 0, 8, 12, 30, 12 }, { 0, 8, 20, 42 }, 8)
check("a reached bend hands the arrow to the next one", nextX == 8 and nextY == 12)
local bareX, bareY = JustLevelArrow.NextBend({ 0, 0, 20, 0, 20, 20 }, nil, 0)
check("a path without yard marks still aims at the first bend", bareX == 20 and bareY == 0)
check("an empty path has no bend", JustLevelArrow.NextBend({}, nil, 0) == nil)

local spfStop = 1
ShortestPathForever = {
    API = {
        version = 2,
        CurrentStop = function(owner)
            if owner == "JustLevel" then
                return spfStop
            end
            return nil
        end,
        Guidance = function()
            return { map = 1429, x = 0.55, y = 0.44, title = "Bend" }
        end,
    },
}
local guided = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "spf")
check("shortest path aims at guidance", guided and guided.source == "spf" and guided.x == 0.55 and guided.title == "Bend")
ShortestPathForever.API.Guidance = function()
    return {
        leg = 1,
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.10, y = 0.20 },
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1429, x = 0.90, y = 0.80 },
        },
        index = 3,
    }
end
local curved = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.90, y = 0.80, title = "Wolves", routeTitle = "Wolves" },
}, "spf")
check("a curved path aims at the next bend", curved and curved.source == "spf" and curved.x == 0.40 and curved.y == 0.30 and curved.title == "Wolves")
ShortestPathForever.API.Guidance = function()
    return {
        waypoints = {
            { map = 1429, x = 0.20, y = 0.20 },
            { map = 1429, x = 0.50, y = 0.20 },
            { map = 1429, x = 0.90, y = 0.90 },
        },
        index = 2,
    }
end
local indexed = JustLevelArrow.AimPlace({ { map = 1429, x = 0.90, y = 0.90, title = "Camp" } }, "spf")
check("a bend index is used when the point is missing", indexed and indexed.x == 0.50 and indexed.y == 0.20 and indexed.title == "Camp")
ShortestPathForever.API.Guidance = function()
    return { map = 1429, x = 0.55, y = 0.44, title = "Bend" }
end
spfStop = 3
local ahead = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.1, y = 0.2, title = "Blackwood", routeTitle = "Blackwood" },
    { map = 1429, x = 0.4, y = 0.5, title = "Gyromast's Retrieval" },
}, "spf")
check("a later SPF stop keeps the arrow on step 1", ahead and ahead.source == "step" and ahead.title == "Blackwood" and ahead.x == 0.1)
spfStop = 1
ShortestPathForever.API.Guidance = function()
    return nil, "paused"
end
local stepped = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step", routeTitle = "Wolves" } }, "spf")
check("a quiet guidance falls back to the step", stepped and stepped.source == "step" and stepped.title == "Wolves" and stepped.x == 0.1)
local afterSkip = JustLevelArrow.AimPlace({
    { skipped = true, map = 1429, x = 0.9, y = 0.9, title = "Done" },
    { map = 1429, x = 0.1, y = 0.2, title = "Next", routeTitle = "Next" },
}, "spf")
check("a skipped step is not the aim", afterSkip and afterSkip.title == "Next")
spfStop = 1
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1436, x = 0.80, y = 0.80 },
        },
    }
end
local pulled = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Stay", routeTitle = "Stay" },
}, "spf", 700)
check("a context switch tax keeps the arrow on the quest log step",
    pulled and pulled.source == "step" and pulled.map == 1429 and pulled.title == "Stay" and pulled.x == 0.10)
local untaxedPull = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Stay", routeTitle = "Stay" },
}, "spf")
check("without a tax the arrow follows the pin in the other zone",
    untaxedPull and untaxedPull.source == "spf" and untaxedPull.x == 0.40)
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 1429, x = 0.90, y = 0.90 },
        },
    }
end
local taxedBend = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.90, y = 0.90, title = "Stay", routeTitle = "Stay" },
}, "spf", 700)
check("a taxed route still follows the bend to that step",
    taxedBend and taxedBend.source == "spf" and taxedBend.x == 0.40 and taxedBend.y == 0.30)
local savedMapInfo = C_Map
C_Map = {
    GetMapInfo = function(id)
        if id == 1429 then return { mapType = 3, parentMapID = 1415 } end
        if id == 50 then return { mapType = 5, parentMapID = 1429 } end
        return nil
    end,
}
ShortestPathForever.API.Guidance = function()
    return {
        point = { map = 1429, x = 0.40, y = 0.30 },
        waypoints = {
            { map = 1429, x = 0.40, y = 0.30 },
            { map = 50, x = 0.20, y = 0.20 },
        },
    }
end
local caveAim = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.10, y = 0.20, title = "Cave", routeTitle = "Cave" },
}, "spf", 700)
check("a taxed arrow still follows the path into a cave",
    caveAim and caveAim.source == "spf" and caveAim.x == 0.40)
C_Map = savedMapInfo
ShortestPathForever.API.CurrentStop = nil
ShortestPathForever.API.Guidance = function()
    return { map = 1429, x = 0.55, y = 0.44, title = "Stray" }
end
local unowned = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step", routeTitle = "Owned" } }, "spf")
check("guidance without ownership falls back to the step", unowned and unowned.source == "step" and unowned.title == "Owned")

gpsDest = { mapID = 1431, x = 0.7, y = 0.8, name = "GPS" }
local gpsAim = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("easyfind aims at its destination", gpsAim and gpsAim.source == "easyfind" and gpsAim.map == 1431 and gpsAim.title == "GPS")
local taxedGps = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.1, y = 0.2, title = "Stay", routeTitle = "Stay" },
}, "easyfind", 700)
check("a context switch tax keeps the arrow off an easyfind pin in another zone",
    taxedGps and taxedGps.source == "step" and taxedGps.map == 1429 and taxedGps.title == "Stay")

local previousMap = C_Map
local previousVector = CreateVector2D
C_Map = {
    GetMapPosFromWorldPos = function(_, vec)
        return 1431, { x = vec.x / 100, y = vec.y / 100 }
    end,
}
CreateVector2D = function(x, y)
    return { x = x, y = y }
end
EasyFind._ns = {
    GPSFollow = {
        Now = function()
            return {
                ci = 1415,
                along = 0,
                path = {
                    pts = { 0, 0, 10, 0, 10, 40 },
                    cum = { 0, 10, 50 },
                },
                tx = 10,
                ty = 40,
            }
        end,
    },
}
local alongPath = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("a curved easyfind path aims at the next bend",
    alongPath and alongPath.source == "easyfind" and alongPath.map == 1431 and alongPath.title == "GPS"
    and math.abs(alongPath.x - 0.10) < 0.0001 and math.abs(alongPath.y - 0) < 0.0001)
local savedDest = gpsDest
gpsDest = { mapID = 1429, x = 0.9, y = 0.9, name = "Stay" }
local taxedEasyBend = JustLevelArrow.AimPlace({
    { map = 1429, x = 0.9, y = 0.9, title = "Stay", routeTitle = "Stay" },
}, "easyfind", 700)
check("a taxed easyfind path still aims at the next bend",
    taxedEasyBend and taxedEasyBend.source == "easyfind" and taxedEasyBend.map == 1431
    and math.abs(taxedEasyBend.x - 0.10) < 0.0001 and taxedEasyBend.title == "Stay")
gpsDest = savedDest
EasyFind._ns.GPSFollow.Now = function()
    error("follow down")
end
local fallen = JustLevelArrow.AimPlace({ { map = 1429, x = 0.1, y = 0.2, title = "Step" } }, "easyfind")
check("a missing walk still aims at the destination", fallen and fallen.x == 0.7 and fallen.y == 0.8)
C_Map = previousMap
CreateVector2D = previousVector

EasyFind = nil
ShortestPathForever = nil

do
    local scripts = {}
    local shown = false
    local previousCreate = CreateFrame
    local previousParent = UIParent
    local previousLevel = JustLevel
    local previousDB = JustLevelDB
    local function noop() end
    local function child()
        return setmetatable({}, { __index = function() return noop end })
    end
    local function host()
        return setmetatable({}, {
            __index = function(_, key)
                if key == "SetScript" then
                    return function(_, name, fn)
                        scripts[name] = fn
                    end
                elseif key == "CreateTexture" or key == "CreateFontString" then
                    return function()
                        return child()
                    end
                elseif key == "Hide" then
                    return function()
                        shown = false
                    end
                elseif key == "Show" then
                    return function()
                        shown = true
                    end
                elseif key == "IsShown" then
                    return function()
                        return shown
                    end
                elseif key == "GetEffectiveScale" then
                    return function()
                        return 1
                    end
                end
                return noop
            end,
        })
    end
    UIParent = host()
    CreateFrame = function()
        return host()
    end
    JustLevel = { steps = { { map = 1429, x = 0.1, y = 0.2, title = "Step" } } }
    JustLevelDB = { enabled = true, arrow = true, pathing = "spf" }
    JustLevelArrow.Refresh()
    check("the arrow shows while its setting is on",
        shown and scripts.OnUpdate ~= nil and JustLevelArrow.CurrentAim() ~= nil)
    JustLevelDB.arrow = false
    local offOk, offErr = pcall(scripts.OnUpdate, {}, 0.041)
    check("turning the arrow off does not call a nil function", offOk and offErr == nil)
    check("the arrow stays hidden while its setting is off",
        shown == false and JustLevelArrow.CurrentAim() == nil)
    local painted = false
    local realPaint = JustLevelArrow._Paint
    JustLevelArrow._Paint = function()
        painted = true
    end
    local stillOff = pcall(scripts.OnUpdate, {}, 0.041)
    JustLevelArrow._Paint = realPaint
    check("an off arrow does not aim", stillOff and painted == false and JustLevelArrow.CurrentAim() == nil)
    JustLevelDB.arrow = true
    local onOk = pcall(scripts.OnUpdate, {}, 0.041)
    check("the arrow aims again when its setting is on",
        onOk and shown and JustLevelArrow.CurrentAim() ~= nil)
    JustLevelArrow.Shutdown()
    CreateFrame = previousCreate
    UIParent = previousParent
    JustLevel = previousLevel
    JustLevelDB = previousDB
end
end
checkPathing()

dofile("JustLevelFlights.lua")
dofile("JustLevelTravel.lua")
dofile("JustLevelData.lua")

local function checkPlaceOf()
    JustLevelData.Invalidate()
    LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [38] = 1432, [925] = 0 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return { [925] = 38 }",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Npc = {
            spawns = function(id)
                if id == 1343 then
                    return { [925] = { { 24.0, 18.0 } } }
                end
                return nil
            end,
            name = function()
                return "Mountaineer Stormpike"
            end,
        },
        Quest = {
            finishedBy = function(id)
                if id == 353 then
                    return { { 1343 }, {} }
                end
                return nil
            end,
            startedBy = function()
                return nil
            end,
        },
    }
    NpcDB = nil
    QuestDB = nil
    QuestieLoader = nil

    local step = {
        kind = "turnin",
        questId = 353,
        title = "Stormpike's Delivery",
        targets = { { npcId = 1343, name = "Mountaineer Stormpike" } },
    }
    local place = JustLevelData.PlaceOf(step)
    check("a turn-in with no map gets a pin from the NPC", place and place.map == 1432 and math.abs(place.x - 0.24) < 0.0001 and place.source == "npc")
    check("the resolved pin is written back onto the step", step.map == 1432 and math.abs(step.x - 0.24) < 0.0001 and step.npcId == 1343)

    ShortestPathForever = {
        API = {
            version = 2,
            Guidance = function()
                return nil
            end,
        },
    }
    local aim = JustLevelArrow.AimPlace({
        {
            kind = "turnin",
            questId = 353,
            title = "Stormpike's Delivery",
            targets = { { npcId = 1343, name = "Mountaineer Stormpike" } },
        },
    }, "spf")
    check("the arrow aims at a listed step that had no map", aim and aim.map == 1432 and aim.source == "npc")

    local stop = JustLevelFilter.RouteStop({
        kind = "turnin",
        questId = 353,
        title = "Stormpike's Delivery",
        targets = { { npcId = 1343, name = "Mountaineer Stormpike" } },
    })
    check("route stops resolve the same pin", stop and stop.map == 1432 and math.abs(stop.x - 0.24) < 0.0001)

    JustLevel = {
        steps = {
            {
                kind = "turnin",
                questId = 353,
                title = "Stormpike's Delivery",
                targets = { { npcId = 1343, name = "Mountaineer Stormpike" } },
            },
            {
                kind = "turnin",
                questId = 65,
                title = "The Defias Brotherhood",
                targets = { { npcId = 266, name = "Wiley the Black" } },
            },
        },
    }
    JustLevelDB = { enabled = true, arrow = true, pathing = "spf" }
    local status = JustLevelArrow.Status()
    check("status can aim once PlaceOf fills the first step", status.aim and status.aim.map == 1432)

    JustLevelData.Invalidate()
    LibQuestieDB.Npc.spawns = function()
        return nil
    end
    JustLevel.steps = {
        {
            kind = "turnin",
            questId = 999,
            title = "Nowhere",
            targets = { { npcId = 1, name = "Missing" } },
        },
    }
    ShortestPathForever.API.Guidance = function()
        return nil
    end
    local blank = JustLevelArrow.Status()
    check("status explains listed steps with no map pin", blank.aim == nil and blank.steps == 1 and blank.mapped == 0 and type(blank.reason) == "string" and blank.reason:find("no map pin", 1, true))

    JustLevel = nil
    JustLevelDB = nil
    LibQuestieDB = nil
    ShortestPathForever = nil
end
checkPlaceOf()

local function checkSyncProgress()
    local previous = C_QuestLog
    local quests = {}
    local complete = {}
    C_QuestLog = {
        GetQuestObjectives = function(id)
            return quests[id]
        end,
        IsComplete = function(id)
            return complete[id] and true or false
        end,
    }

    local function sync(steps)
        return JustLevelData.SyncProgress(steps)
    end

    quests[10] = {
        { text = "Boar Meat: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
    }
    local partial = {
        { questId = 10, kind = "item", detail = "4/6 Boar Meat", progress = { cur = 4, max = 6 } },
    }
    local changed, finished, completed = sync(partial)
    check("a later item updates the card count", changed and changed[1] and partial[1].progress.cur == 5 and partial[1].detail == "5/6 Boar Meat")
    check("a later item is not the finished objective", not finished and not (completed and completed[1]) and not partial[1].objectiveDone)

    quests[10] = {
        { text = "Boar Meat: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = true },
    }
    local last = {
        { questId = 10, kind = "item", detail = "5/6 Boar Meat", progress = { cur = 5, max = 6 } },
    }
    changed, finished, completed = sync(last)
    check("the final item fills the card to done", last[1].progress.cur == 6 and last[1].progress.max == 6 and last[1].detail == "6/6 Boar Meat")
    check("the final item is the card that turns green", finished and completed and completed[1] and changed and changed[1])
    changed, finished, completed = sync(last)
    check("the same finished item does not complete again", not finished and not (completed and completed[1]))

    quests[11] = {
        { text = "Use the beacon", type = "event", finished = true },
    }
    local used = {
        { questId = 11, kind = "use", detail = "Use the beacon" },
    }
    changed, finished, completed = sync(used)
    check("using the quest item completes that objective", finished and completed and completed[1] and used[1].objectiveDone)
    changed, finished, completed = sync(used)
    check("the used quest item stays completed", not finished and not (completed and completed[1]))

    quests[12] = {}
    complete[12] = true
    local ready = {
        { questId = 12, kind = "item", detail = "5/6 Buzzard Wing", progress = { cur = 5, max = 6 } },
    }
    changed, finished, completed = sync(ready)
    check("a completed quest with no objective lines still fills the card", finished and completed and completed[1] and ready[1].progress.cur == 6 and ready[1].detail == "6/6 Buzzard Wing")

    quests[30] = {
        { text = "Boar Meat: 6/6", type = "item", numFulfilled = 6, numRequired = 6, finished = true },
        { text = "Wolf Meat: 1/4", type = "item", numFulfilled = 1, numRequired = 4, finished = false },
    }
    local both = {
        { questId = 30, kind = "item", detail = "5/6 Boar Meat", progress = { cur = 5, max = 6 } },
        { questId = 30, kind = "item", detail = "1/4 Wolf Meat", progress = { cur = 1, max = 4 } },
    }
    changed, finished, completed = sync(both)
    check("only the finished objective turns green", finished and completed and completed[1] and not completed[2])
    check("the open objective keeps its count", both[1].detail == "6/6 Boar Meat" and both[2].progress.cur == 1 and both[2].detail == "1/4 Wolf Meat")
    check("both cards learn the full quest log", both[1].questObjectives and #both[1].questObjectives == 2
        and both[1].questObjectives[1].detail == "6/6 Boar Meat"
        and both[1].questObjectives[2].detail == "1/4 Wolf Meat"
        and both[2].questObjectives == both[1].questObjectives)

    quests[31] = {
        { text = "Skeletal Raider slain: 0/15", type = "monster", numFulfilled = 0, numRequired = 15, finished = false },
        { text = "Skeletal Healer slain: 1/3", type = "monster", numFulfilled = 1, numRequired = 3, finished = false },
        { text = "Skeletal Warder slain: 0/3", type = "monster", numFulfilled = 0, numRequired = 3, finished = false },
    }
    local camp = {
        {
            questId = 31,
            kind = "kill",
            detail = "0/15 Skeletal Raider",
            progress = { cur = 0, max = 15 },
            questObjectives = {
                { detail = "0/15 Skeletal Raider", finished = false },
                { detail = "0/3 Skeletal Healer", finished = false },
                { detail = "0/3 Skeletal Warder", finished = false },
            },
        },
    }
    changed, finished, completed = sync(camp)
    check("a sibling objective updates the quest log", changed and changed[1]
        and camp[1].questObjectives[2].detail == "1/3 Skeletal Healer"
        and camp[1].detail == "0/15 Skeletal Raider"
        and not finished)

    C_QuestLog = previous
end
checkSyncProgress()

function checkDungeonDrops()
    local function idsOf(step)
        local list = {}
        for i = 1, #(step and step.targets or {}) do
            list[#list + 1] = step.targets[i].npcId
        end
        table.sort(list)
        return table.concat(list, ",")
    end
    local function at(steps, questId)
        return findStep(steps, questId)
    end
    local function kindAt(steps, kind)
        for i = 1, #steps do
            if steps[i].kind == kind then
                return i
            end
        end
    end
    local function indexOf(steps, questId)
        for i = 1, #steps do
            if steps[i].questId == questId then
                return i
            end
        end
    end

    JustLevelData.Invalidate()
    local quests = {
        [96391] = {
            name = "The Underground Map",
            zone = 1,
            startedBy = { {}, {}, { 274268 } },
            objectives = { { { 82, 8 } } },
        },
        [3000] = { name = "Defias Orders", zone = 0 },
        [111] = {
            name = "Meet the Thane",
            zone = 16919,
            startedBy = { { 6125 }, {}, {} },
        },
        [222] = {
            name = "Ironforge Summons",
            zone = 16919,
            startedBy = { { 80 }, {}, {} },
        },
        [4000] = { name = "Westfall Letter", zone = 12 },
        [7000] = {
            name = "Sealed Tablet",
            zone = 0,
            startedBy = { {}, {}, { 88 } },
        },
        [96392] = {
            name = "The Dark Iron Map",
            zone = 1,
            startedBy = { { 80 }, {}, { 274269 } },
            objectives = { { { 6123, 1 } } },
        },
        [8000] = {
            name = "A Later Dungeon",
            level = 60,
            zone = 1,
            startedBy = { {}, {}, { 8000 } },
            objectives = { { { 9999, 1 } } },
        },
        [7802] = {
            name = "A Donation of Wool",
            zone = 1581,
            startedBy = { { 80 }, {}, {} },
        },
    }
    local items = {
        [274268] = { name = "Underground Map", quest = 96391, npcs = { 82 } },
        [555] = { name = "Defias Orders", quest = 3000, objects = { 77 } },
        [9] = { name = "Westfall Letter", quest = 4000, npcs = { 15 } },
        [88] = { name = "Sealed Tablet", quest = 7000, npcs = { 90 } },
        [274269] = { name = "Dark Iron Map", quest = 96392, npcs = { 81 } },
        [8000] = { name = "Later Map", quest = 8000, npcs = { 9999 } },
    }
    local itemIds = { 274268, 555, 9, 88, 274269, 8000 }
    local npcSpawns = {
        [6123] = { [16919] = { { 40, 50 } } },
        [6124] = { [16919] = { { 42, 50 } } },
        [6125] = { [16919] = { { 30, 30 } } },
        [80] = { [1] = { { 30, 40 } } },
        [15] = { [12] = { { 20, 20 } } },
        [90] = { [50001] = { { 80, 80 } } },
        [81] = { [1] = { { 25, 35 } } },
        [82] = { [1] = { { 28, 36 } } },
        [3515] = { [1] = { { 55, 48 } } },
        [9999] = { [16919] = { { 10, 10 } } },
    }
    local npcNames = {
        [6123] = "Shadowforge Surveyor",
        [6124] = "Shadowforge Digger",
        [6125] = "Thane",
        [80] = "Prospector",
        [15] = "Defias Messenger",
        [90] = "Stone Keeper",
        [81] = "Dark Iron Courier",
        [82] = "Dark Iron Surveyor",
        [3515] = "Historian Karnik",
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16919 or areaId == 1581 or areaId == 50001
                end,
                GetUiMapIdByAreaId = function(_, id)
                    local maps = {
                        [16919] = 16919,
                        [1581] = 1581,
                        [1] = 1426,
                        [12] = 1429,
                        [50001] = 16919,
                    }
                    return maps[id]
                end,
                GetParentZoneId = function(_, id)
                    if id == 50001 then
                        return 16919
                    end
                    return nil
                end,
            }
        end,
    }
    local spawnReads = 0
    LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 96391, 3000, 111, 222, 4000, 7000, 96392, 8000, 7802 }
            end,
            objectives = function(id)
                local row = quests[id]
                return row and row.objectives
            end,
            name = function(id)
                local row = quests[id]
                return row and row.name
            end,
            questLevel = function(id)
                local row = quests[id]
                return (row and row.level) or 1
            end,
            zoneOrSort = function(id)
                local row = quests[id]
                return row and row.zone or 0
            end,
            startedBy = function(id)
                local row = quests[id]
                return row and row.startedBy
            end,
            finishedBy = function(id)
                local row = quests[id]
                return row and row.finishedBy
            end,
        },
        Item = {
            GetAllIds = function()
                return itemIds
            end,
            name = function(id)
                local row = items[id]
                return row and row.name
            end,
            startQuest = function(id)
                local row = items[id]
                return row and row.quest
            end,
            npcDrops = function(id)
                local row = items[id]
                return row and row.npcs
            end,
            objectDrops = function(id)
                local row = items[id]
                return row and row.objects
            end,
        },
        Npc = {
            name = function(id)
                return npcNames[id]
            end,
            spawns = function(id)
                if id == 9999 then
                    spawnReads = spawnReads + 1
                end
                return npcSpawns[id]
            end,
        },
        Object = {
            spawns = function(id)
                if id == 77 then
                    return { [1581] = { { 50, 60 } } }
                end
                return nil
            end,
        },
    }

    local settings = { guide = "hall-of-thanes", levelsBelow = 10, levelsAbove = 10 }
    local hall = JustLevelData.Build(settings)
    local underground = at(hall, 96391)
    local tablet = at(hall, 7000)
    local summons = at(hall, 222)
    local door = kindAt(hall, "enter")
    check("the underground map is looted before the door",
        underground and underground.kind == "item" and underground.detail == "Loot Underground Map"
        and not underground.insideDungeon and underground.map == 1426 and idsOf(underground) == "82"
        and indexOf(hall, 96391) < door)
    check("a subzone drop in the same instance is listed", tablet and tablet.kind == "item" and tablet.detail == "Loot Sealed Tablet" and tablet.insideDungeon and tablet.targets[1].npcId == 90)
    check("an outdoor giver still leads the hall guide", summons and summons.kind == "pickup" and summons.map == 1426 and not summons.insideDungeon)
    local darkMap = at(hall, 96392)
    check("inside drops come after the entrance",
        door and indexOf(hall, 222) and indexOf(hall, 222) < door
        and indexOf(hall, 96391) < door and door < indexOf(hall, 7000))
    check("a starter that drops outside is gathered before the door",
        darkMap and indexOf(hall, 96392) < door and darkMap.kind == "item"
        and darkMap.detail == "Loot Dark Iron Map" and not darkMap.insideDungeon
        and darkMap.map == 1426 and darkMap.targets[1].npcId == 81)
    check("an inside giver is left out", at(hall, 111) == nil)
    check("a world drop and another instance stay out of hall", at(hall, 4000) == nil and at(hall, 3000) == nil)
    check("a quest above the level window is not scanned for this dungeon", at(hall, 8000) == nil and spawnReads == 0)
    local reads = spawnReads
    JustLevelData.DropBuiltGuides()
    JustLevelData.Build(settings)
    check("walking refreshes the three steps without reading spawns again", spawnReads == reads)

    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 7000, isHeader = false, title = "Sealed Tablet", isComplete = 0 }
        end,
    }
    GetNumQuestLeaderBoards = function()
        return 1
    end
    GetQuestLogLeaderBoard = function()
        return "Durgen Dirgehammer's Head: 0/1", "item", false
    end
    JustLevelData.Invalidate()
    local oneQuest = JustLevelData.Build(settings)
    local head = at(oneQuest, 7000)
    local doorAt = kindAt(oneQuest, "enter")
    check("a quest done in the instance is the door, not its own path",
        head and head.insideDungeon and not head.map and doorAt and doorAt < indexOf(oneQuest, 7000))
    local oneStops = JustLevelFilter.RouteStops(oneQuest, 8)
    local routedHead = false
    local routedDoor = false
    for i = 1, #oneStops do
        if oneStops[i].questID == 7000 then
            routedHead = true
        end
        if oneStops[i].map == 1455 then
            routedDoor = true
        end
    end
    check("the route uses the entrance and skips the inside objective", routedDoor and not routedHead)
    C_QuestLog = nil
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil
    JustLevelData.Invalidate()
    check("hall still has quests to do", not (select(2, JustLevelData.Build(settings)).note or ""):find("No quests", 1, true))
    local sent = JustLevelFilter.RouteStops(hall, 8)
    local sentInside = false
    for i = 1, #sent do
        if sent[i].map == 16919 then
            sentInside = true
        end
    end
    check("the world route stops at the door", not sentInside and sent[#sent] and sent[#sent].map == 1455)

    local mines = JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10 })
    local orders = at(mines, 3000)
    check("deadmines lists an object drop that only startQuest names", orders and orders.kind == "item" and orders.detail == "Loot Defias Orders" and orders.insideDungeon and orders.map == 1581 and math.abs(orders.x - 0.5) < 0.001 and #(orders.targets or {}) == 0)
    check("the hall drop is not a deadmines quest", at(mines, 96391) == nil and at(mines, 96392) == nil and at(mines, 4000) == nil and kindAt(mines, "enter") == 1 and kindAt(mines, "enter") < kindAt(mines, "item"))
    check("a donation of wool is not a deadmines quest", at(mines, 7802) == nil)

    IsInInstance = function()
        return true
    end
    GetInstanceInfo = function()
        return "The Hall of Thanes"
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 16919
        end,
    }
    JustLevelData.Invalidate()
    local insideHall = JustLevelData.Build(settings)
    check("inside the hall, the inside drop leads and the door is gone",
        insideHall[1].questId == 7000 and insideHall[1].kind == "item" and kindAt(insideHall, "enter") == nil
        and at(insideHall, 96391) and not at(insideHall, 96391).insideDungeon)

    IsInInstance = nil
    GetInstanceInfo = nil
    local bags = { [0] = { 274268 } }
    GetContainerNumSlots = function(bag)
        local slots = bags[bag]
        if type(slots) ~= "table" then
            return 0
        end
        return #slots
    end
    GetContainerItemID = function(bag, slot)
        local slots = bags[bag]
        return slots and slots[slot]
    end
    JustLevelData.Invalidate()
    local carried = JustLevelData.Build(settings)
    local useMap = at(carried, 96391)
    local useAt = kindAt(carried, "pickup")
    check("a map in bags is used before the hall door",
        useMap and useMap.activateItem and useMap.kind == "pickup" and useMap.detail == "Use Underground Map"
        and useMap.item.id == 274268 and not useMap.insideDungeon and useMap.dungeonPickup
        and useAt == 1 and useAt < kindAt(carried, "enter") and indexOf(carried, 7000) > kindAt(carried, "enter"))
    check("holding the map removes the inside loot step", at(carried, 96391).kind ~= "item")
    check("a missing map is still gathered while another is used",
        indexOf(carried, 96392) < kindAt(carried, "enter")
        and at(carried, 96392).kind == "item" and at(carried, 96392).detail == "Loot Dark Iron Map")
    bags[0] = { 274269 }
    JustLevelData.Invalidate()
    local darkHeld = JustLevelData.Build(settings)
    local useDark = at(darkHeld, 96392)
    check("the hall guide uses the map once it is in your bags",
        useDark and useDark.activateItem and useDark.kind == "pickup" and useDark.detail == "Use Dark Iron Map"
        and useDark.item.id == 274269 and not useDark.insideDungeon
        and indexOf(darkHeld, 96392) < kindAt(darkHeld, "enter") and at(darkHeld, 96392).kind ~= "item")
    local importForDark = QuestieLoader.ImportModule
    Questie = { API = { isReady = true } }
    QuestieLoader.ImportModule = function(self, name)
        if name == "AvailableQuests" then
            return { __availableQuests = { [222] = true } }
        end
        return importForDark(self, name)
    end
    JustLevelData.Invalidate()
    local darkMissed = JustLevelData.Build(settings)
    check("a held map is used when questie has not listed the dungeon quest",
        at(darkMissed, 96392) and at(darkMissed, 96392).activateItem and at(darkMissed, 96392).detail == "Use Dark Iron Map")
    Questie = nil
    QuestieLoader.ImportModule = importForDark
    bags[0] = { 274268 }
    JustLevelData.Invalidate()
    local carriedStops = JustLevelFilter.RouteStops(carried, 8)
    local doorSent = false
    for i = 1, #carriedStops do
        if carriedStops[i].map == 1455 then
            doorSent = true
        end
    end
    check("the door waits until the map is used", not doorSent and carriedStops[1].map == 1426)
    check("the map is used where you stand", JustLevelData.PlaceOf(useMap) == nil and JustLevelFilter.RouteStop(useMap) == nil)
    local aimed = JustLevelArrow.AimPlace(carried, "spf")
    check("the arrow gathers the outdoor quest instead of the door", aimed and aimed.map == 1426)
    check("the bag slot is the one that holds the map", JustLevelData.FindBagItem(274268) == 0 and select(2, JustLevelData.FindBagItem(274268)) == 1)

    local dynamicOff = JustLevelData.Build({ guide = "dynamic", levelsBelow = 10, levelsAbove = 10 })
    check("an unselected hall leaves the map off the leveling path", at(dynamicOff, 96391) == nil)
    local dynamic = JustLevelData.Build({
        guide = "dynamic",
        levelsBelow = 10,
        levelsAbove = 10,
        instancePickups = { ["hall-of-thanes"] = true },
    })
    check("the leveling path uses the map before other pickups when the hall is selected",
        dynamic[1] and dynamic[1].questId == 96391 and dynamic[1].activateItem and dynamic[1].detail == "Use Underground Map")
    local grabList = JustLevelFilter.RecommendedLists(dynamic)
    check("the map quest is recommended to grab", grabList[1] and grabList[1].questId == 96391)

    UnitLevel = function()
        return 60
    end
    JustLevelData.Invalidate()
    local tooHigh = JustLevelData.Build({ guide = "dynamic", levelsBelow = 0, levelsAbove = 0 })
    check("a starter above the level window stays off the leveling path", at(tooHigh, 96391) == nil)
    UnitLevel = nil

    local importModule = QuestieLoader.ImportModule
    Questie = { API = { isReady = true } }
    QuestieLoader.ImportModule = function(self, name)
        if name == "AvailableQuests" then
            return { __availableQuests = { [222] = true } }
        end
        return importModule(self, name)
    end
    JustLevelData.Invalidate()
    local missed = JustLevelData.Build(settings)
    check("a held map is still accepted when questie has not listed it",
        at(missed, 96391) and at(missed, 96391).activateItem and at(missed, 222))
    check("a missing starter is gathered when questie has not listed it",
        at(missed, 96392) and at(missed, 96392).kind == "item"
        and at(missed, 96392).detail == "Loot Dark Iron Map" and not at(missed, 96392).insideDungeon)
    Questie = nil
    QuestieLoader.ImportModule = importModule

    JustLevelData.Invalidate()
    local minesHeld = JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10 })
    check("the hall map is not a deadmines quest", at(minesHeld, 96391) == nil)

    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 96391, isHeader = false, title = "The Underground Map" }
        end,
    }
    JustLevelData.Invalidate()
    local logged = JustLevelData.Build(settings)
    local accepted = at(logged, 96391)
    check("an accepted map quest is finished before the door",
        accepted and accepted.kind == "kill" and not accepted.insideDungeon
        and accepted.targets[1].npcId == 82 and indexOf(logged, 96391) < kindAt(logged, "enter")
        and not accepted.activateItem)
    GetNumQuestLeaderBoards = function()
        return 1
    end
    GetQuestLogLeaderBoard = function()
        return "Dark Iron Surveyor slain: 8/8", "monster", true
    end
    JustLevelData.Invalidate()
    local boardsDone = JustLevelData.Build(settings)
    check("finished log objectives turn the map in before the door",
        at(boardsDone, 96391) and at(boardsDone, 96391).kind == "turnin"
        and not at(boardsDone, 96391).insideDungeon
        and indexOf(boardsDone, 96391) < kindAt(boardsDone, "enter"))
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil

    quests[96391].finishedBy = { { 3515 }, {} }
    local function logOf(rows)
        C_QuestLog = {
            GetNumQuestLogEntries = function()
                return #rows
            end,
            GetInfo = function(i)
                return rows[i]
            end,
        }
    end
    local function doneRow(questId, title)
        return { questID = questId, isHeader = false, title = title, isComplete = 1 }
    end
    logOf({
        doneRow(96391, "The Underground Map"),
        doneRow(4000, "Westfall Letter"),
    })
    JustLevelData.Invalidate()
    local handed = JustLevelData.Build(settings)
    local hand = at(handed, 96391)
    local handDoor = kindAt(handed, "enter")
    check("a finished hall quest turns in before the door",
        hand and hand.kind == "turnin" and hand.detail == "Turn in to Historian Karnik"
        and hand.map == 1426 and not hand.insideDungeon and hand.inLog
        and indexOf(handed, 96391) < handDoor)
    check("a finished quest from elsewhere stays off the hall guide", at(handed, 4000) == nil)
    check("other hall quests still lead inside", handDoor and indexOf(handed, 222) < handDoor and indexOf(handed, 7000) > handDoor)
    check("the turn-in leads the other outdoor steps", indexOf(handed, 96391) < indexOf(handed, 222))
    JustLevelData.Invalidate()
    local handedMines = JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10 })
    check("a finished hall quest is not a deadmines turn-in", at(handedMines, 96391) == nil)

    logOf({
        doneRow(96391, "The Underground Map"),
        doneRow(222, "Ironforge Summons"),
        doneRow(7000, "Sealed Tablet"),
        doneRow(96392, "The Dark Iron Map"),
    })
    JustLevelData.Invalidate()
    local handedOnly = JustLevelData.Build(settings)
    local handedNote = select(2, JustLevelData.Build(settings)).note
    local handedStops = JustLevelFilter.RouteStops(handedOnly, 8)
    check("the hall guide leads to the turn-in once the dungeon quests are done",
        handedOnly[1] and handedOnly[1].questId == 96391 and handedOnly[1].kind == "turnin"
        and kindAt(handedOnly, "enter") == nil and kindAt(handedOnly, "item") == nil
        and kindAt(handedOnly, "pickup") == nil)
    check("the route leaves the dungeon for the turn-in",
        #handedStops == 1 and handedStops[1].map == 1426 and (handedNote == nil or not handedNote:find("entrance", 1, true)))
    local aimedHand = JustLevelArrow.AimPlace(handedOnly, "spf")
    check("the arrow aims at the turn-in", aimedHand and aimedHand.map == 1426)

    local turnedIn = {
        [96391] = true,
        [111] = true,
        [222] = true,
        [7000] = true,
        [96392] = true,
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 0
        end,
        GetInfo = function()
            return nil
        end,
        IsQuestFlaggedCompleted = function(id)
            return turnedIn[id] and true or false
        end,
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local clearedSteps, clearedMeta = JustLevelData.Build(settings)
    check("a cleared hall guide has no entrance", #clearedSteps == 0)
    check("a cleared hall guide is finished",
        clearedMeta.finished and clearedMeta.note == "The Hall of Thanes is finished.")
    check("a cleared hall guide is marked done", JustLevelData.DungeonFinished("hall-of-thanes"))
    check("a cleared hall guide sits under Completed",
        JustLevelGuides.IsFinished(JustLevelGuides.ById("hall-of-thanes"), { faction = "Alliance" }, nil))

    C_QuestLog = nil
    JustLevelGuides.ForgetQuestCache()
    IsInInstance = function()
        return true
    end
    GetInstanceInfo = function()
        return "The Hall of Thanes"
    end
    JustLevelData.Invalidate()
    local insideWithMap = JustLevelData.Build(settings)
    check("inside the hall, the map in bags is used before the other drops",
        insideWithMap[1].questId == 96391 and insideWithMap[1].activateItem and kindAt(insideWithMap, "enter") == nil
        and insideWithMap[1].kind ~= "item")

    GetContainerNumSlots = nil
    GetContainerItemID = nil
    IsInInstance = nil
    GetInstanceInfo = nil
    C_Map = nil
    QuestieLoader = nil
    LibQuestieDB = nil
    JustLevelData.Invalidate()
end
checkDungeonDrops()

function checkScarletChain()
    local rows = {
        [6141] = { name = "Brother Anton", level = 39, requiredLevel = 34, nextQuestInChain = 261 },
        [261] = { name = "Down the Scarlet Path", level = 39, requiredLevel = 34, nextQuestInChain = 1052 },
        [1052] = {
            name = "Down the Scarlet Path",
            level = 40,
            requiredLevel = 34,
            preQuestSingle = { 261 },
            nextQuestInChain = 1053,
        },
        [1053] = {
            name = "In the Name of the Light",
            level = 40,
            requiredLevel = 34,
            preQuestSingle = { 1052 },
            zone = 796,
        },
        [91053] = { name = "A Later Monastery Quest", level = 60, requiredLevel = 1 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 6141, 261, 1052, 1053, 91053 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            nextQuestInChain = function(id) return field(id, "nextQuestInChain") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
        },
    }
    Questie = nil
    QuestieLoader = nil
    local done = {}
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    local sm = JustLevelGuides.DungeonById("sm")
    local savedOutside, savedList = sm.outside, sm.outsideQuests
    sm.outside = {}
    for id, on in pairs(savedOutside) do
        if on then
            sm.outside[id] = true
        end
    end
    sm.outside[91053] = true
    sm.outsideQuests = {}
    for i = 1, #savedList do
        sm.outsideQuests[i] = savedList[i]
    end
    sm.outsideQuests[#sm.outsideQuests + 1] = 91053
    local function build(level)
        UnitLevel = function()
            return level
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        return JustLevelData.Build({ guide = "sm", levelsBelow = 4, levelsAbove = 2 })
    end
    local open = build(34)
    check("scarlet offers brother anton at 34", findStep(open, 6141, "pickup") ~= nil)
    check("scarlet offers the first scarlet path at 34", findStep(open, 261, "pickup") ~= nil)
    check("the letter waits until the ravagers are done", findStep(open, 1052) == nil)
    check("a quest above the monastery band stays off", findStep(open, 91053) == nil)
    local early = build(33)
    check("the scarlet chain waits for level 34", findStep(early, 6141) == nil and findStep(early, 261) == nil)
    done[261] = true
    local letter = build(34)
    check("the letter is offered once the ravagers are done", findStep(letter, 1052, "pickup") ~= nil)
    check("a finished scarlet path step leaves the guide", findStep(letter, 261) == nil)
    sm.outside = savedOutside
    sm.outsideQuests = savedList
    LibQuestieDB = nil
    Questie = nil
    QuestieLoader = nil
    C_QuestLog = nil
    UnitLevel = nil
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkScarletChain()

function checkDungeonPathPickups()
    local function listed(ids, want)
        for i = 1, #(ids or {}) do
            if ids[i] == want then
                return true
            end
        end
        return false
    end
    check("down the scarlet path belongs to scarlet monastery",
        listed(JustLevelGuides.DungeonsForQuest(261, 405, nil), "sm"))
    check("brother anton belongs to scarlet monastery",
        listed(JustLevelGuides.DungeonsForQuest(6141, 1519, nil), "sm"))

    local previousLib = LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousLevel = UnitLevel
    local previousStub = LibStub
    local anton = { 50, 50 }
    local spawns = {
        [61410] = { [1] = { anton } },
        [88002] = { [1] = { { 50, 50 } } },
    }
    local quests = {
        [6141] = {
            name = "Brother Anton",
            level = 39,
            requiredLevel = 34,
            zone = 1519,
            nextQuestInChain = 261,
            startedBy = { { 61410 } },
        },
        [261] = {
            name = "Down the Scarlet Path",
            level = 39,
            requiredLevel = 34,
            zone = 405,
            nextQuestInChain = 1052,
            startedBy = { { 61410 } },
        },
        [1052] = {
            name = "Down the Scarlet Path",
            level = 40,
            requiredLevel = 34,
            zone = 405,
            preQuestSingle = { 261 },
            nextQuestInChain = 1053,
            startedBy = { { 61410 } },
        },
        [88001] = {
            name = "A High Trail Quest",
            level = 39,
            requiredLevel = 34,
            zone = 1,
            startedBy = { { 88002 } },
        },
    }
    local function field(id, key)
        local row = quests[id]
        return row and row[key]
    end
    LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 6141, 261, 1052, 88001 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            nextQuestInChain = function(id) return field(id, "nextQuestInChain") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "startedBy") end,
        },
        Npc = {
            name = function(id)
                if id == 61410 then
                    return "Brother Anton"
                end
                return "A Local"
            end,
            spawns = function(id)
                return spawns[id]
            end,
        },
    }
    Questie = nil
    QuestieLoader = nil
    LibStub = function()
        return nil
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = function()
            return false
        end,
        GetSuggestedGroupSize = function(id)
            if id == 261 or id == 6141 then
                return 5
            end
            return 1
        end,
    }
    C_Map = {
        GetBestMapForUnit = function()
            return 1426
        end,
        GetPlayerMapPosition = function()
            return { x = 0.50, y = 0.50 }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            return 0, { x = (vec.x or 0) * 10000, y = (vec.y or 0) * 10000 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    local function build(level, pickups)
        UnitLevel = function()
            return level
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        local steps, meta
        for _ = 1, 8 do
            steps, meta = JustLevelData.Build({
                guide = "dynamic",
                levelsBelow = 4,
                levelsAbove = 2,
                hideElite = true,
                instancePickups = pickups,
            })
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}, meta
    end
    local function grabbed(steps, questId)
        local grab = JustLevelFilter.RecommendedLists(steps)
        for i = 1, #grab do
            if grab[i].questId == questId then
                return true
            end
        end
        return false
    end

    local near = build(34, {})
    check("an unselected monastery stays off the leveling route",
        findStep(near, 261) == nil and findStep(near, 6141) == nil)
    check("the letter waits until the ravagers are done", findStep(near, 1052) == nil)
    check("a world quest above the level window stays off", findStep(near, 88001) == nil)

    local checked = build(34, { sm = true })
    local path = findStep(checked, 261, "pickup")
    local antonStep = findStep(checked, 6141, "pickup")
    check("a selected monastery recommends the nearby scarlet path",
        path and path.dungeonPickup and path.detail == "Talk to Brother Anton"
        and type(path.yards) == "number" and path.yards <= 200)
    check("a selected monastery recommends the nearby breadcrumb",
        antonStep and antonStep.dungeonPickup and grabbed(checked, 6141))
    check("the scarlet path is a recommended pickup when the monastery is selected", grabbed(checked, 261))

    local early = build(33, { sm = true })
    check("the scarlet path still waits for level 34",
        findStep(early, 261) == nil and findStep(early, 6141) == nil)

    anton[1], anton[2] = 90, 50
    local far = build(34, { sm = true })
    check("a far scarlet giver stays off the leveling route",
        findStep(far, 261) == nil and findStep(far, 6141) == nil)
    anton[1], anton[2] = 50, 50

    C_Map.GetWorldPosFromMapPos = nil
    CreateVector2D = nil
    local pinnedOff = build(34, {})
    check("an unselected monastery stays off even on the same map pin",
        findStep(pinnedOff, 261) == nil and findStep(pinnedOff, 6141) == nil)
    local pinned = build(34, { sm = true })
    local pin = findStep(pinned, 261, "pickup")
    check("the same map pin counts as next to brother anton when the monastery is selected",
        pin and pin.dungeonPickup and type(pin.yards) == "number" and pin.yards <= 200)

    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    C_Map.GetWorldPosFromMapPos = function(_, vec)
        return 0, { x = (vec.x or 0) * 10000, y = (vec.y or 0) * 10000 }
    end
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = { [261] = true, [88001] = true } }
            end
            return nil
        end,
    }
    local listedOff = build(34, {})
    check("questie's list leaves an unselected monastery off", findStep(listedOff, 261) == nil)
    local listedByQuestie = build(34, { sm = true })
    check("questie's list recommends the nearby scarlet path when the monastery is selected",
        findStep(listedByQuestie, 261, "pickup") ~= nil)
    check("questie's list still hides the high world quest",
        findStep(listedByQuestie, 88001) == nil)

    -- Questie leaves the chain off its available list: a grey quest, a
    -- breadcrumb still in the log, or a dungeon icon it did not draw. The
    -- giver is still this spot. A library position in another space must not
    -- make that spot look far.
    LibStub = function(name)
        if name == "HereBeDragons-2.0" then
            return {
                GetWorldCoordinatesFromZone = function(_, x, y, map)
                    if map == 1426 then
                        return 100000 + (x or 0), 100000 + (y or 0), 0
                    end
                    return nil
                end,
            }
        end
        return nil
    end
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = {} }
            end
            return nil
        end,
    }
    local omittedOff = build(34, {})
    check("questie omitting an unselected scarlet path leaves it off",
        findStep(omittedOff, 261) == nil and findStep(omittedOff, 6141) == nil)
    local omitted = build(34, { sm = true })
    local omittedStep = findStep(omitted, 261, "pickup")
    check("questie omitting the scarlet path still recommends the giver when the monastery is selected",
        omittedStep and omittedStep.dungeonPickup and type(omittedStep.yards) == "number"
        and omittedStep.yards <= 200)
    check("questie omitting the chain still hides the high world quest",
        findStep(omitted, 88001) == nil)
    local greyOff = build(60, {})
    check("a grey unselected scarlet path stays off", findStep(greyOff, 261) == nil)
    local grey = build(60, { sm = true })
    check("a grey scarlet path is still recommended beside the giver when the monastery is selected",
        findStep(grey, 261, "pickup") ~= nil)
    check("a grey world quest stays outside the level window",
        findStep(grey, 88001) == nil)

    local savedNum = C_QuestLog.GetNumQuestLogEntries
    local savedInfo = C_QuestLog.GetInfo
    C_QuestLog.GetNumQuestLogEntries = function()
        return 1
    end
    C_QuestLog.GetInfo = function()
        return {
            questID = 6141,
            title = "Brother Anton",
            isHeader = false,
            level = 39,
            isComplete = 1,
        }
    end
    local turningIn = build(34, {})
    check("turning the breadcrumb in stays on the route", findStep(turningIn, 6141, "turnin") ~= nil)
    check("an unselected monastery is not picked up from that turn-in", findStep(turningIn, 261) == nil)
    local turningInSelected = build(34, { sm = true })
    check("turning the breadcrumb in recommends the scarlet path when the monastery is selected",
        findStep(turningInSelected, 6141, "turnin") ~= nil and findStep(turningInSelected, 261, "pickup") ~= nil)
    C_QuestLog.GetNumQuestLogEntries = savedNum
    C_QuestLog.GetInfo = savedInfo

    anton[1], anton[2] = 90, 50
    local omittedFar = build(34, {})
    check("questie omitting a far scarlet giver still leaves it off",
        findStep(omittedFar, 261) == nil and findStep(omittedFar, 6141) == nil)
    anton[1], anton[2] = 50, 50

    LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    C_Map = previousMap
    CreateVector2D = previousVector
    UnitLevel = previousLevel
    LibStub = previousStub
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkDungeonPathPickups()

function checkFlights()
local function flightById(list, id)
    for i = 1, #(list or {}) do
        if list[i].flightNode == id then
            return list[i]
        end
    end
    return nil
end

local flightNodes = JustLevelFlights.Nodes()
local stormwindNode
for i = 1, #flightNodes do
    if flightNodes[i].id == 2 then
        stormwindNode = flightNodes[i]
    end
end
check("the flight catalog covers both continents", #flightNodes >= 60)
check("stormwind sits on the era map",
    stormwindNode and stormwindNode.map == 1453 and stormwindNode.x > 0.6 and stormwindNode.x < 0.7
    and stormwindNode.faction == "Alliance" and stormwindNode.who == "Dungar Longdrink")

local emptyFlights = { ids = {}, names = {} }
local allianceFlights = JustLevelFlights.Unknown("Alliance", "WARRIOR", emptyFlights)
local hordeFlights = JustLevelFlights.Unknown("Horde", "WARRIOR", emptyFlights)
local sentinel = flightById(allianceFlights, 4)
check("an unexplored alliance flight path is Sentinel Hill",
    sentinel and sentinel.kind == "flight" and sentinel.map == 1436
    and sentinel.detail == "Get the flight path" and sentinel.targets[1].name == "Thor"
    and sentinel.routeTitle == "Sentinel Hill flight path")
check("horde flight paths stay off an alliance route", flightById(allianceFlights, 25) == nil)
check("alliance flight paths stay off a horde route", flightById(hordeFlights, 4) == nil)
check("the crossroads is a horde flight path", flightById(hordeFlights, 25) ~= nil)
check("ratchet is open to both factions",
    flightById(allianceFlights, 80) ~= nil and flightById(hordeFlights, 80) ~= nil)
check("nighthaven waits for a druid",
    flightById(allianceFlights, 62) == nil
    and flightById(JustLevelFlights.Unknown("Alliance", "DRUID", emptyFlights), 62) ~= nil)
check("a known flight path is left off the route",
    flightById(JustLevelFlights.Unknown("Alliance", "WARRIOR", { ids = { [4] = true }, names = {} }), 4) == nil)
check("a flight path label is Flight", JustLevelFilter.KindLabel("flight") == "Flight")
check("getting a flight path is a short stop", JustLevelFilter.WorkSeconds("flight", 1) == 20)

local sentinelStop = JustLevelFilter.RouteStop(sentinel)
check("a flight path is a place with no quest",
    sentinelStop and sentinelStop.map == 1436 and sentinelStop.questID == nil
    and sentinelStop.title == "Get the flight path" and sentinelStop.tooltip == "Sentinel Hill"
    and sentinelStop.kind == "talk")

local learned, learnedChanged = JustLevelFlights.Remember(emptyFlights, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE" },
    { id = 2, name = "Stormwind, Elwynn", kind = "CURRENT" },
    { id = 6, name = "Ironforge, Dun Morogh", kind = "DISTANT" },
    { id = 12, name = "Darkshire, Duskwood", kind = "NONE" },
})
check("an open flight map caches the paths it shows as known",
    learnedChanged and learned.ids[4] and learned.ids[2] and not learned.ids[6] and not learned.ids[12]
    and learned.names["sentinel hill, westfall"] and learned.names["stormwind, elwynn"])
local again, againChanged = JustLevelFlights.Remember(learned, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE" },
})
check("the same flight map does not rewrite the cache", not againChanged and again.ids[4])
local forgotten, forgottenChanged = JustLevelFlights.Remember(learned, {
    { id = 4, name = "Sentinel Hill, Westfall", kind = "DISTANT" },
})
check("a distant node clears a path the cache had wrong",
    forgottenChanged and not forgotten.ids[4] and not forgotten.names["sentinel hill, westfall"] and forgotten.ids[2])
local byName, byNameChanged = JustLevelFlights.Remember(emptyFlights, {
    { name = "Sentinel Hill, Westfall", kind = "CURRENT" },
})
check("a flight path learned by name is known",
    byNameChanged and JustLevelFlights.Known(byName, 4, "Sentinel Hill, Westfall")
    and flightById(JustLevelFlights.Unknown("Alliance", "WARRIOR", byName), 4) == nil)
local keptIds = JustLevelFlights.Remember({ ids = { ["4"] = true }, names = {} }, {})
check("a saved flight path id is still a number", keptIds.ids[4] and JustLevelFlights.Stamp(keptIds) ~= "")
check("no known flight paths leave a blank stamp", JustLevelFlights.Stamp(emptyFlights) == "")
check("a closed taxi map records nothing", JustLevelFlights.ObserveOpen() == false)

local function flightAlong(from, to)
    if not from or not to or from.map ~= to.map then
        return 5000
    end
    local dx = (from.x or 0) - (to.x or 0)
    local dy = (from.y or 0) - (to.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return (dx + dy) * 200
end
local westfall = { map = 1436, x = 0.50, y = 0.50, wx = -10628, wy = 1036, continent = 0 }
local westfallPath = {
    { key = "quest", map = 1436, x = 0.40, y = 0.50 },
    { key = "next", map = 1436, x = 0.80, y = 0.50 },
}
local nearbyFlights = JustLevelFlights.CloseEnough(allianceFlights, westfall, westfallPath)
local withFlight = JustLevelFilter.SpliceDetours(
    westfallPath, nearbyFlights, westfall, flightAlong, JustLevelFlights.DETOUR_SECONDS
)
check("a nearby unexplored flight path joins the route", flightById(withFlight, 4) ~= nil and withFlight[1].key == "quest")
check("a flight path on the other side of the run stays off", flightById(withFlight, 2) == nil)
local knownNearby = JustLevelFlights.CloseEnough(
    JustLevelFlights.Unknown("Alliance", "WARRIOR", { ids = { [4] = true }, names = {} }),
    westfall, westfallPath
)
local withoutFlight = JustLevelFilter.SpliceDetours(
    westfallPath, knownNearby, westfall, flightAlong, JustLevelFlights.DETOUR_SECONDS
)
check("a cached flight path is not gathered again", flightById(withoutFlight, 4) == nil and #withoutFlight == 2)

check("a current pin is the flight master you are at", JustLevelFlights.NodeKind(nil, 0) == "CURRENT")
check("a reachable pin can be taken", JustLevelFlights.NodeKind(nil, 1) == "REACHABLE")
check("an unreachable pin is still unknown", JustLevelFlights.NodeKind(nil, 2) == "DISTANT")
check("a named taxi type wins over the pin state", JustLevelFlights.NodeKind("REACHABLE", 2) == "REACHABLE")
check("standing at a flight master is not a flight", not JustLevelFlights.OnTaxi())
UnitOnTaxi = function()
    return true
end
check("a taxi ride is a flight", JustLevelFlights.OnTaxi())
UnitOnTaxi = function()
    error("taxi query failed")
end
check("a failed taxi query is not a flight", not JustLevelFlights.OnTaxi())
UnitOnTaxi = nil

local stormwindOpen = {
    { id = 2, name = "Stormwind, Elwynn", kind = "CURRENT", slot = 1 },
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 2 },
    { id = 5, name = "Lakeshire, Redridge", kind = "REACHABLE", slot = 3 },
    { id = 6, name = "Ironforge, Dun Morogh", kind = "DISTANT", slot = 4 },
}
local westfallStep = {
    map = 1436, continent = 0, wx = -10628.9, wy = 1036.7, title = "Defias",
}
local toSentinel = JustLevelFlights.Suggest(stormwindOpen, { westfallStep })
check("the flight map suggests Sentinel Hill for a Westfall step",
    toSentinel and toSentinel.id == 4 and toSentinel.slot == 2 and toSentinel.title == "Defias")
local lakeshireStep = {
    map = 1433, continent = 0, wx = -9429.1, wy = -2231.4, title = "Redridge",
}
local toLakeshire = JustLevelFlights.Suggest(stormwindOpen, { lakeshireStep })
check("the closer flight is the one the map suggests",
    toLakeshire and toLakeshire.id == 5 and toLakeshire.slot == 3)
local inStormwind = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1453, continent = 0, wx = -8840.6, wy = 489.7, title = "Stormwind" },
})
check("a step at this flight master is not a flight", inStormwind == nil)
local shortHop = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1436, continent = 0, wx = -10003.0, wy = 845.25, title = "Between" },
})
check("a hop that saves little walking stays off the map", shortHop == nil)
local unknownIronforge = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1455, continent = 0, wx = -4821.8, wy = -1155.4, title = "Ironforge" },
})
check("an unknown flight path is not offered", unknownIronforge == nil)
local afterThisStop = JustLevelFlights.Suggest(stormwindOpen, {
    { kind = "flight", flightNode = 2, map = 1453, title = "Stormwind flight path" },
    westfallStep,
})
check("learning the path you are at defers to the next step",
    afterThisStop and afterThisStop.id == 4)
local skipped = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1436, continent = 0, wx = -10628.9, wy = 1036.7, title = "Skipped", skipped = true },
    lakeshireStep,
})
check("a skipped step does not pick the flight", skipped and skipped.id == 5)
local crossroads = JustLevelFlights.Suggest(stormwindOpen, {
    { map = 1413, continent = 1, wx = -441.8, wy = -2596.1, title = "Crossroads" },
})
check("the other continent is not a flight from here", crossroads == nil)
local byName = JustLevelFlights.Suggest({
    { name = "Stormwind, Elwynn", kind = "CURRENT", slot = 1 },
    { name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 7 },
}, { westfallStep })
check("a flight pin matched by name keeps its slot",
    byName and byName.id == 4 and byName.slot == 7)
local noHere = JustLevelFlights.Suggest({
    { id = 4, name = "Sentinel Hill, Westfall", kind = "REACHABLE", slot = 2 },
}, { westfallStep })
check("a map with no current pin does not guess a flight", noHere == nil)

GetTaxiMapID = function()
    return 1436
end
C_TaxiMap = {
    GetAllTaxiNodes = function()
        return {
            { nodeID = 2, slotIndex = 1, name = "Stormwind, Elwynn", state = 0 },
            { nodeID = 4, slotIndex = 2, name = "Sentinel Hill, Westfall", state = 1 },
        }
    end,
}
check("the suggested hop waits until its pin is drawn", JustLevelFlights.PaintSuggestion({ westfallStep }) == false)
JustLevelFlights.ClearSuggestion()
GetTaxiMapID = nil
C_TaxiMap = nil

check("a flight clock is minutes and seconds",
    JustLevelFlights.Clock(134) == "02:14" and JustLevelFlights.Clock(78) == "01:18"
    and JustLevelFlights.Clock(0) == "00:00" and JustLevelFlights.Clock(nil) == "00:00")
local knownRoosts = { ids = { [2] = true, [4] = true, [5] = true }, names = {} }
local atStormwind = { map = 1453, continent = 0, wx = -8840.6, wy = 489.7 }
local flyWestfall = JustLevelFlights.Hop(atStormwind, { westfallStep }, knownRoosts, "Alliance", "WARRIOR")
check("the quest log offers the flight to the next step",
    flyWestfall and flyWestfall.title == "Fly to Sentinel Hill" and flyWestfall.origin == "Stormwind"
    and flyWestfall.destId == 4 and flyWestfall.clock == JustLevelFlights.Clock(flyWestfall.seconds))
local flyLakeshire = JustLevelFlights.Hop(atStormwind, { lakeshireStep }, knownRoosts, "Alliance", "WARRIOR")
check("the quest log offers the closer roost",
    flyLakeshire and flyLakeshire.title == "Fly to Lakeshire" and flyLakeshire.destId == 5)
check("a step at this roost has no flight card",
    JustLevelFlights.Hop(atStormwind, {
        { map = 1453, continent = 0, wx = -8840.6, wy = 489.7, title = "Stormwind" },
    }, knownRoosts, "Alliance", "WARRIOR") == nil)
check("a roost across the zone is not the flight card",
    JustLevelFlights.Hop({ map = 1453, continent = 0, wx = -7840.6, wy = 489.7 }, { westfallStep }, knownRoosts, "Alliance", "WARRIOR") == nil)
check("an unlearned network has no flight card",
    JustLevelFlights.Hop(atStormwind, { westfallStep }, emptyFlights, "Alliance", "WARRIOR") == nil)
check("Stormwind to Sentinel Hill takes 1:18",
    flyWestfall and flyWestfall.seconds == 78 and flyWestfall.clock == "01:18")

JustLevelFlights.Note(flyWestfall)
local taken = JustLevelFlights.Takeoff("Sentinel Hill, Westfall")
local remaining = JustLevelFlights.RideProgress((taken and taken.started or 0) + 10)
local left = taken and math.max(0, (taken.seconds or 0) - 10) or 0
check("time remaining counts down after takeoff",
    taken and taken.dest == "Sentinel Hill" and remaining
    and remaining.clock == JustLevelFlights.Clock(left)
    and remaining.progress > 0 and remaining.progress < 1)
local atHalf = JustLevelFlights.RideProgress((taken and taken.started or 0) + (taken and taken.seconds or 0) / 2)
check("half the flight time fills half the bar",
    atHalf and math.abs(atHalf.progress - 0.5) < 0.0001
    and math.abs(atHalf.remaining - (taken.seconds / 2)) < 0.0001
    and JustLevelFlights.RideBarWidth(208, atHalf.progress) == 100)
check("the ride bar is empty before it starts", JustLevelFlights.RideBarWidth(208, 0) == 0)
check("the ride bar fills from the left", JustLevelFlights.RideBarWidth(208, 0.25) == 50)
check("the ride bar reaches the right edge", JustLevelFlights.RideBarWidth(208, 1) == 200)
check("the ride bar stops at the right edge", JustLevelFlights.RideBarWidth(208, 2) == 200)
check("a narrow card hides the ride bar", JustLevelFlights.RideBarWidth(20, 1) == 0)
local halfway = JustLevelFlights.RideBarWidth(208, remaining.progress)
check("time remaining moves the ride bar toward the right",
    remaining and halfway > 0 and halfway < 200)
JustLevelFlights.ClearRide()

check("a flight path is the length of its bends",
    math.abs((JustLevelFlights.PathYards({
        { x = 0, y = 0, z = 0 },
        { x = 30, y = 0, z = 0 },
        { x = 30, y = 40, z = 0 },
    }) or 0) - 70) < 0.001)
local leg = JustLevelFlights.PathFraction({
    { x = 0, y = 0 },
    { x = 100, y = 0 },
    { x = 100, y = 100 },
}, 100, 50)
check("the second leg is three quarters of the path", leg and math.abs(leg - 0.75) < 0.001)
local straightHop = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 100, wy = 0, continent = 0 }
)
local previousTaxi = C_TaxiMap
local previousMap = C_Map
C_TaxiMap = {
    GetTaxiPaths = function()
        return { { pathID = 9, fromNodeID = 9002, toNodeID = 9004 } }
    end,
    GetTaxiPathWaypoints = function()
        return {
            { x = 0, y = 0, z = 0 },
            { x = 100, y = 0, z = 0 },
            { x = 100, y = 100, z = 0 },
        }
    end,
}
JustLevelFlights.ClearPaths()
local bentHop = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 100, wy = 0, continent = 0 }
)
check("a flight follows the bends instead of the straight line",
    straightHop and bentHop and bentHop > straightHop + 1
    and math.abs(bentHop - (200 / 32)) < 0.01)
JustLevelFlights.Note({
    destId = 9004,
    dest = "Sentinel Hill",
    origin = "Stormwind",
    seconds = straightHop,
    departId = 9002,
    departWx = 0,
    departWy = 0,
    continent = 0,
    reason = "Westfall",
})
C_Map = {
    GetBestMapForUnit = function()
        return 1436
    end,
    GetPlayerMapPosition = function()
        return { x = 0, y = 0 }
    end,
    GetWorldPosFromMapPos = function()
        return 0, { x = 50, y = 0 }
    end,
}
local slowRide = JustLevelFlights.Takeoff("Sentinel Hill, Westfall", { 9002, 9004 })
local slow = JustLevelFlights.RideProgress((slowRide and slowRide.started or 0) + (bentHop / 2))
check("the bar stays with the path when the estimate runs ahead",
    slowRide and math.abs(slowRide.seconds - bentHop) < 0.01
    and slow and math.abs(slow.progress - 0.25) < 0.02
    and slow.remaining > slow.elapsed)
JustLevelFlights.ClearRide()
JustLevelFlights.ClearPaths()
C_TaxiMap = previousTaxi
C_Map = previousMap

local ironforgeNode, menethilNode
for i = 1, #flightNodes do
    if flightNodes[i].id == 6 then
        ironforgeNode = flightNodes[i]
    elseif flightNodes[i].id == 7 then
        menethilNode = flightNodes[i]
    end
end
check("Ironforge to Menethil Harbor takes 2:08",
    ironforgeNode and menethilNode
    and JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128
    and JustLevelFlights.Clock(128) == "02:08")
check("Menethil Harbor back to Ironforge takes 1:29",
    ironforgeNode and menethilNode
    and JustLevelFlights.FlightSeconds(menethilNode, ironforgeNode) == 89
    and JustLevelFlights.Clock(89) == "01:29")
local heldTaxi = C_TaxiMap
local heldMap = C_Map
C_TaxiMap = {
    GetTaxiPaths = function()
        return { { pathID = 6, fromNodeID = 6, toNodeID = 7 } }
    end,
    GetTaxiPathWaypoints = function()
        return {
            { x = ironforgeNode.wx, y = ironforgeNode.wy, z = 0 },
            { x = menethilNode.wx, y = menethilNode.wy, z = 0 },
        }
    end,
}
C_Map = {
    GetBestMapForUnit = function()
        return 1437
    end,
    GetPlayerMapPosition = function()
        return { x = 0, y = 0 }
    end,
    GetWorldPosFromMapPos = function()
        return 0, { x = menethilNode.wx, y = menethilNode.wy }
    end,
}
JustLevelFlights.ClearPaths()
check("the mountain line is not the Ironforge flight",
    JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)
JustLevelFlights.Note({
    destId = 7,
    dest = "Menethil Harbor",
    origin = "Ironforge",
    seconds = 30,
    departId = 6,
    departWx = ironforgeNode.wx,
    departWy = ironforgeNode.wy,
    continent = 0,
})
local harborRide = JustLevelFlights.Takeoff("Menethil Harbor, Wetlands", { 6, 8, 7 })
local earlyHarbor = JustLevelFlights.RideProgress((harborRide and harborRide.started or 0) + 10)
check("the Ironforge flight still has time left at the harbor pin",
    harborRide and harborRide.seconds == 128
    and earlyHarbor and earlyHarbor.remaining > 100
    and earlyHarbor.progress < 0.2)
JustLevelFlights.ClearRide()
JustLevelFlights.ClearPaths()
C_TaxiMap = heldTaxi
C_Map = heldMap

local function flightNode(id)
    for i = 1, #flightNodes do
        if flightNodes[i].id == id then
            return flightNodes[i]
        end
    end
end
local stormwindNode = flightNode(2)
local thelsamarNode = flightNode(8)
local farholdeNode = flightNode(3276)
local rogmarNode = flightNode(3203)
local hammerfallNode = flightNode(17)
local ratchetNode = flightNode(80)
local refugeNode = flightNode(79)
check("Stormwind to Ironforge takes 4:19",
    stormwindNode and ironforgeNode
    and JustLevelFlights.FlightSeconds(stormwindNode, ironforgeNode) == 259
    and JustLevelFlights.Clock(259) == "04:19")
check("Ironforge back to Stormwind takes 3:30",
    stormwindNode and ironforgeNode
    and JustLevelFlights.FlightSeconds(ironforgeNode, stormwindNode) == 210
    and JustLevelFlights.Clock(210) == "03:30")
check("Thelsamar to Menethil Harbor takes 2:33",
    thelsamarNode and menethilNode
    and JustLevelFlights.FlightSeconds(thelsamarNode, menethilNode) == 153
    and JustLevelFlights.Clock(153) == "02:33")
check("Menethil Harbor back to Thelsamar takes 2:43",
    thelsamarNode and menethilNode
    and JustLevelFlights.FlightSeconds(menethilNode, thelsamarNode) == 163
    and JustLevelFlights.Clock(163) == "02:43")
check("Farholde Keep to Thelsamar takes 2:53",
    farholdeNode and thelsamarNode
    and JustLevelFlights.FlightSeconds(farholdeNode, thelsamarNode) == 173)
check("Rog'mar to Hammerfall takes 5:28",
    rogmarNode and hammerfallNode
    and JustLevelFlights.FlightSeconds(rogmarNode, hammerfallNode) == 328
    and JustLevelFlights.Clock(328) == "05:28")
check("Alliance flies Ratchet to Marshal's Refuge in 6:06",
    ratchetNode and refugeNode
    and JustLevelFlights.FlightSeconds(ratchetNode, refugeNode, "Alliance") == 366
    and JustLevelFlights.FlightSeconds(refugeNode, ratchetNode, "Alliance") == 364)
check("Horde flies Ratchet to Marshal's Refuge in 7:32",
    ratchetNode and refugeNode
    and JustLevelFlights.FlightSeconds(ratchetNode, refugeNode, "Horde") == 452
    and JustLevelFlights.FlightSeconds(refugeNode, ratchetNode, "Horde") == 443
    and JustLevelFlights.Clock(452) == "07:32")

local previousTraits = C_Traits
local previousSpell = IsPlayerSpell
local previousConstants = Constants
C_Traits = {
    GetConfigIDByTreeID = function(tree)
        if tree == 1188 then
            return 7
        end
        return nil
    end,
    GetNodeInfo = function(_, nodeId)
        if nodeId == 110300 then
            return { activeRank = 1 }
        end
        return { activeRank = 0 }
    end,
}
JustLevelFlights.ForgetFrequentFlier()
local flierOut = JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode)
local flierBack = JustLevelFlights.FlightSeconds(menethilNode, ironforgeNode)
check("Frequent Flier shortens Ironforge to Menethil Harbor",
    JustLevelFlights.FrequentFlier()
    and math.abs(flierOut - (128 / 1.2)) < 0.001
    and JustLevelFlights.Clock(flierOut) == "01:47")
check("Frequent Flier shortens the flight back to Ironforge",
    math.abs(flierBack - (89 / 1.2)) < 0.001)
local plainEstimate = JustLevelFlights.FlightSeconds(
    { id = 9002, wx = 0, wy = 0, continent = 0 },
    { id = 9004, wx = 96, wy = 0, continent = 0 }
)
check("Frequent Flier shortens an unmeasured hop",
    math.abs(plainEstimate - ((96 / 32) / 1.2)) < 0.001)
JustLevelFlights.Note({
    destId = 7,
    dest = "Menethil Harbor",
    origin = "Ironforge",
    seconds = 30,
    departId = 6,
    departWx = ironforgeNode.wx,
    departWy = ironforgeNode.wy,
    continent = 0,
    faction = "Alliance",
})
local flierRide = JustLevelFlights.Takeoff("Menethil Harbor, Wetlands", { 6, 8, 7 })
check("Frequent Flier shortens the ride clock once",
    flierRide and flierRide.timed
    and math.abs(flierRide.seconds - (128 / 1.2)) < 0.001)
JustLevelFlights.ClearRide()

C_Traits.GetNodeInfo = function()
    return { activeRank = 0 }
end
IsPlayerSpell = function(spellId)
    return spellId == 1225490
end
JustLevelFlights.ForgetFrequentFlier()
check("a perk that is not purchased keeps the timed flight",
    not JustLevelFlights.FrequentFlier()
    and JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)

C_Traits = nil
JustLevelFlights.ForgetFrequentFlier()
check("Frequent Flier is known from its spell when the trait tree is unreadable",
    JustLevelFlights.FrequentFlier()
    and math.abs(JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) - (128 / 1.2)) < 0.001)

local seenTree
C_Traits = {
    GetConfigIDByTreeID = function(tree)
        seenTree = tree
        if tree == 4242 then
            return 9
        end
        return nil
    end,
    GetNodeInfo = function()
        return { activeRank = 0 }
    end,
}
Constants = { LegacyConsts = { LEGACY_TREE_ADVENTURE_ID = 4242 } }
IsPlayerSpell = nil
JustLevelFlights.ForgetFrequentFlier()
local readTree = JustLevelFlights.FrequentFlier()
check("Frequent Flier reads the Adventure legacy tree",
    not readTree and seenTree == 4242)

IsPlayerSpell = previousSpell
C_Traits = previousTraits
Constants = previousConstants
JustLevelFlights.ForgetFrequentFlier()
check("clearing Frequent Flier restores the timed flight",
    JustLevelFlights.FlightSeconds(ironforgeNode, menethilNode) == 128)

local uiFile = io.open("JustLevelUI.lua", "r")
local ui = uiFile:read("*a")
uiFile:close()
check("a quest step stays one row tall", ui:find("row:SetHeight(36)", 1, true) ~= nil)
local flightsFile = io.open("JustLevelFlights.lua", "r")
local flights = flightsFile:read("*a")
flightsFile:close()
check("the flight card matches a quest step", flights:find("row:SetHeight(36)", 1, true) ~= nil)
check("the flight card counts the time remaining",
    flights:find('label = "Remaining"', 1, true) ~= nil
    and flights:find('label = "Elapsed"', 1, true) == nil)
check("the flight card bar grows from the left",
    flights:find('row.track:SetPoint("BOTTOMLEFT", 4, 4)', 1, true) ~= nil
    and flights:find('row.bar:SetPoint("BOTTOMRIGHT", row.track, "BOTTOMLEFT", fill, 0)', 1, true) ~= nil
    and flights:find("RideBarWidth", 1, true) ~= nil)

local mainFile = io.open("JustLevel.lua", "r")
local main = mainFile:read("*a")
mainFile:close()
local _, flightGates = main:gsub("JustLevel%.InFlight%(", "")
check("recalculation waits while a flight is underway", flightGates >= 6)
check("landing scores from the ground", main:find("function resumeAfterFlight()", 1, true) ~= nil)
check("an open flight map paints the suggested hop", main:find("PaintSuggestion", 1, true) ~= nil)
check("the next hop on the flight map is a donut",
    flights:find("JustLevelTaxiRing", 1, true) ~= nil
    and flights:find("SetBlendMode(\"BLEND\")", 1, true) ~= nil
    and flights:find("UI-ActionButton-Border", 1, true) == nil)
check("the flight donut is drawn around the node",
    flights:find("function markHost(button)", 1, true) ~= nil
    and flights:find("button.GetParent", 1, true) ~= nil)
local ringFile = io.open("JustLevelTaxiRing.tga", "rb")
local ringHeader = ringFile:read(18)
ringFile:close()
check("the flight donut texture is bottom-up with an alpha channel",
    ringHeader and ringHeader:byte(18) == 8 and ringHeader:byte(17) == 32)
end
checkFlights()

function checkQuestPane()
    local previousLog = C_QuestLog
    local previousTimer = C_Timer
    local previousClock = debugprofilestop
    local previousDb = QuestDB
    JustLevelData.Invalidate()
    QuestDB = {
        name = function()
            return "Boars"
        end,
        objectives = function()
            return {}
        end,
        questLevel = function()
            return 5
        end,
        requiredLevel = function()
            return 1
        end,
        finishedBy = function()
            return nil
        end,
        startedBy = function()
            return nil
        end,
        objectivesText = function()
            return {}
        end,
    }
    local objectives = {
        [42] = {
            { text = "Boar slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
        },
        [43] = {
            { text = "Wolf slain: 0/6", type = "monster", numFulfilled = 0, numRequired = 6, finished = false },
        },
    }
    local logRows = {
        { questID = 42, title = "Boars", isHeader = false, level = 5 },
        { questID = 43, title = "Wolves", isHeader = false, level = 6 },
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logRows
        end,
        GetInfo = function(index)
            return logRows[index]
        end,
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
    }
    local settings = { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 10 }
    local pane = {
        { questId = 42, kind = "pickup", title = "Boars", map = 1, x = 0, y = 0 },
        { questId = 7, kind = "kill", title = "Other", map = 1, x = 0.2, y = 0 },
    }
    local patched, more = JustLevelData.PatchLog(pane, settings)
    local function kindOf(list, id)
        for i = 1, #(list or {}) do
            if list[i].questId == id then
                return list[i].kind
            end
        end
        return nil
    end
    check("accepting one quest updates the pane", patched and kindOf(patched, 42) == "kill" and kindOf(patched, 7) == "kill")
    check("the next accepted quest waits for the following slice", more and kindOf(patched, 43) == nil)
    local rest = JustLevelData.PatchLog(patched, settings)
    check("the queued quest is calculated next", rest and kindOf(rest, 43) == "kill" and kindOf(rest, 42) == "kill")
    check("a settled quest log does not rebuild the pane", JustLevelData.PatchLog(rest, settings) == nil)

    objectives[42] = {}
    logRows = { { questID = 42, title = "Boars", isHeader = false, level = 5 } }
    local bare = JustLevelData.PatchLog({
        { questId = 7, kind = "kill", map = 1, x = 0, y = 0 },
    }, settings)
    check("an accepted quest with no objectives yet shows its turn-in", bare and kindOf(bare, 42) == "turnin")
    objectives[42] = {
        { text = "Boar slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
    }
    local filled = JustLevelData.PatchLog(bare, settings)
    check("objectives show once the log publishes them", filled and kindOf(filled, 42) == "kill")
    local killAt, handAt
    for i = 1, #filled do
        if filled[i].questId == 42 and filled[i].kind == "kill" then
            killAt = i
        elseif filled[i].questId == 42 and filled[i].kind == "turnin" then
            handAt = i
        end
    end
    check("published objectives stay ahead of the turn-in", killAt and handAt and killAt < handAt)

    logRows = {}
    local cleared = JustLevelData.PatchLog(filled, settings)
    check("turning the quest in takes it off the pane", cleared and kindOf(cleared, 42) == nil and kindOf(cleared, 7) == "kill")

    logRows = {}
    for i = 1, 4 do
        logRows[i] = { questID = 100 + i, title = "Quest " .. i, isHeader = false, level = 5 }
    end
    local ticks = 0
    debugprofilestop = function()
        ticks = ticks + 1
        if ticks == 1 then
            return 0
        end
        return 50
    end
    C_Timer = { After = function() end }
    JustLevelData.Invalidate()
    local _, scanning = JustLevelData.Build({ guide = "dynamic", levelsBelow = 4, levelsAbove = 2, playerLevel = 10 })
    check("a route score yields before it calculates every quest", scanning and scanning.scanning and scanning.routing)
    JustLevelData.Invalidate()

    logRows = {
        { questID = 42, title = "Boars", isHeader = false, level = 5 },
        { questID = 7, title = "Header", isHeader = true, level = 1 },
    }
    objectives[42] = {
        { text = "Boar slain: 1/8", type = "monster", numFulfilled = 1, numRequired = 8, finished = false },
    }
    local standing = JustLevelData.LogSignature()
    objectives[42][1].numFulfilled = 4
    objectives[42][1].text = "Boar slain: 4/8"
    check("another kill does not change the log", JustLevelData.LogSignature() == standing and standing:find("42:o:1:1", 1, true))
    objectives[42][1].finished = true
    objectives[42][1].numFulfilled = 8
    local finishedLog = JustLevelData.LogSignature()
    check("the last kill changes the log", finishedLog ~= standing and finishedLog:find("42:r:1:0", 1, true))
    logRows[#logRows + 1] = { questID = 99, title = "Wolves", isHeader = false, level = 6 }
    local acceptedLog = JustLevelData.LogSignature()
    check("accepting a quest changes the log", acceptedLog ~= finishedLog and acceptedLog:find("99:o:0:0", 1, true))
    check("a header is not part of the log", not acceptedLog:find("7:", 1, true))
    local quietMain = io.open("JustLevel.lua", "r")
    local quietText = quietMain:read("*a")
    quietMain:close()
    check("the same quest log does not start another score",
        quietText:find("signature == logSignature", 1, true) ~= nil
        and quietText:find("The same quests do not start", 1, true) ~= nil)
    check("standing still does not restart a score that is still weaving",
        quietText:find("scoreStillRunning() and not scoreQueued", 1, true) ~= nil
        and quietText:find("Weaving pickups then starts over", 1, true) ~= nil)
    local dataFile = io.open("JustLevelData.lua", "r")
    local dataText = dataFile:read("*a")
    dataFile:close()
    local invalidateBody = dataText:match("function JustLevelData%.Invalidate%(%)(.-)\nfunction JustLevelData%.DropBuiltGuides")
    check("a quest tick keeps the spot you are standing on",
        invalidateBody and not invalidateBody:find("ResetPlayerSpot", 1, true))

    C_QuestLog = previousLog
    C_Timer = previousTimer
    debugprofilestop = previousClock
    QuestDB = previousDb
    JustLevelData.Invalidate()

    local function checkPortraitCache()
        local cache = {}
        check("a mob we have not seen has no portrait", JustLevelFilter.LookupPortrait(cache, "Young Wolf") == nil)
        check("the creature id comes out of a unit guid", JustLevelFilter.PortraitNpcId("Creature-0-5-1-9-299-0004ABC") == 299)
        check("a player guid is not a creature", JustLevelFilter.PortraitNpcId("Player-1-ABC") == nil)

        JustLevelFilter.RememberPortrait(cache, "Young Wolf", 299, nil)
        local named = JustLevelFilter.LookupPortrait(cache, "Young Wolf")
        check("seeing the mob remembers its npc id by name", named and named.npc == 299 and not named.display)

        JustLevelFilter.RememberPortrait(cache, "Young Wolf", 299, 447)
        local faced = JustLevelFilter.LookupPortrait(cache, "Young Wolf")
        check("the model stays on that npc", faced and faced.display == 447 and faced.npc == 299)

        JustLevelFilter.RememberPortrait(cache, "Young Wolf", 299, nil)
        local kept = JustLevelFilter.LookupPortrait(cache, "Young Wolf")
        check("a later look keeps the saved model", kept and kept.display == 447)

        local shared = JustLevelFilter.LookupPortrait({
            npc = cache.npc,
            name = cache.name,
            face = cache.face,
        }, "Young Wolf")
        check("any character on the account can draw the saved model", shared and shared.display == 447)
        check("a different mob does not reuse that model", JustLevelFilter.LookupPortrait(cache, "Plainstrider") == nil)

        local previousDisplays = JustLevelDisplays
        JustLevelDisplays = { [3] = 987, [7386] = 9989 }
        check("a listed npc uses its display id", JustLevelFilter.WagoDisplay(3) == 987)
        check("an unlisted npc has no table display", JustLevelFilter.WagoDisplay(4961) == nil)
        check("a missing id has no table display", JustLevelFilter.WagoDisplay(nil) == nil)
        JustLevelDisplays = previousDisplays
        local tableFile = io.open("JustLevelDisplays.lua", "r")
        local tableText = tableFile:read("*a")
        tableFile:close()
        check("forever display wins for a shared npc", tableText:find("[7386]=9989", 1, true) ~= nil)
        check("retail fills a creature forever does not list", tableText:find("[3]=987", 1, true) ~= nil)
        check("the retail white kitten display does not replace forever", tableText:find("[7386]=9990", 1, true) == nil)
    end
    checkPortraitCache()
end
checkQuestPane()

function checkHatefuryHorns()
    local previousLog = C_QuestLog
    local previousQuest = QuestDB
    local previousLib = LibQuestieDB
    JustLevelData.Invalidate()
    local names = {
        [4670] = "Hatefury Rogue",
        [4671] = "Hatefury Trickster",
        [4672] = "Hatefury Felsworn",
        [4673] = "Hatefury Betrayer",
        [4674] = "Hatefury Shadowstalker",
        [4675] = "Hatefury Hellcaller",
        [5638] = "Kreldig Ungor",
    }
    local items = {
        [6246] = { name = "Hatefury Claw", npcs = { 4670, 4671 } },
        [6247] = { name = "Hatefury Horn", npcs = { 4672, 4673, 4674, 4675 } },
    }
    local spawns = {}
    for id = 4670, 4675 do
        spawns[id] = { [405] = { { 70 + (id - 4670), 20 } } }
    end
    LibQuestieDB = {
        Quest = {
            name = function(id)
                if id == 1458 then
                    return "Reagents for Reclaimers Inc."
                end
                return nil
            end,
            questLevel = function()
                return 33
            end,
            requiredLevel = function()
                return 30
            end,
            objectives = function(id)
                if id == 1458 then
                    return { nil, nil, { { 6246 }, { 6247 } } }
                end
                return {}
            end,
            finishedBy = function(id)
                if id == 1458 then
                    return { { 5638 } }
                end
                return nil
            end,
            startedBy = function()
                return nil
            end,
        },
        Item = {
            name = function(id)
                local row = items[id]
                return row and row.name
            end,
            npcDrops = function(id)
                local row = items[id]
                return row and row.npcs
            end,
            objectDrops = function()
                return nil
            end,
        },
        Npc = {
            name = function(id)
                return names[id]
            end,
            spawns = function(id)
                return spawns[id]
            end,
        },
        Support = {
            Get = function(name)
                if name == "ZoneDB" then
                    return { private = { areaIdToUiMapId = { [405] = 1443 } } }
                end
                return nil
            end,
        },
    }
    QuestDB = nil
    local objectives = {}
    local logRows = {
        { questID = 1458, title = "Reagents for Reclaimers Inc.", isHeader = false, level = 33, isComplete = 0 },
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logRows
        end,
        GetInfo = function(index)
            return logRows[index]
        end,
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
    }
    local settings = { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 32 }
    local base = { { questId = 7, kind = "kill", title = "Other", map = 1, x = 0, y = 0 } }
    local function itemSteps(list)
        local found = {}
        for i = 1, #(list or {}) do
            if list[i].questId == 1458 and list[i].kind == "item" then
                found[#found + 1] = list[i]
            end
        end
        return found
    end
    local function named(step, name)
        for i = 1, #(step and step.targets or {}) do
            if step.targets[i].name == name then
                return true
            end
        end
        return false
    end
    objectives[1458] = {
        { text = "Hatefury Claw: 0/10", type = "item", numFulfilled = 0, numRequired = 10, finished = false },
        { text = "Hatefury Horn: 0/10", type = "item", numFulfilled = 0, numRequired = 10, finished = false },
    }
    local typed = JustLevelData.PatchLog(base, settings)
    local typedItems = itemSteps(typed)
    check("both reagents become collect steps", #typedItems == 2)
    check("the claw step names its satyrs", typedItems[1] and named(typedItems[1], "Hatefury Rogue") and named(typedItems[1], "Hatefury Trickster") and not named(typedItems[1], "Hatefury Hellcaller"))
    check("the horn step names the horn satyrs", typedItems[2] and named(typedItems[2], "Hatefury Felsworn") and named(typedItems[2], "Hatefury Hellcaller") and not named(typedItems[2], "Hatefury Rogue"))
    check("the horn step keeps every satyr spawn", typedItems[2] and type(typedItems[2].places) == "table" and #typedItems[2].places >= 4)

    objectives[1458] = {
        { text = "Hatefury Claw: 0/10", numFulfilled = 0, numRequired = 10, finished = false },
        { text = "Hatefury Horn: 0/10", numFulfilled = 0, numRequired = 10, finished = false },
    }
    local untyped = JustLevelData.PatchLog(base, settings)
    local untypedItems = itemSteps(untyped)
    check("a horn line without a type still collects from satyrs", #untypedItems == 2 and named(untypedItems[2], "Hatefury Hellcaller") and not named(untypedItems[2], "Hatefury Rogue"))

    objectives[1458] = {
        { text = "Hatefury Claw: 10/10", numFulfilled = 10, numRequired = 10, finished = true },
        { text = "Hatefury Horn: 0/10", numFulfilled = 0, numRequired = 10, finished = false },
    }
    local horns = JustLevelData.PatchLog(base, settings)
    local hornOnly = itemSteps(horns)
    check("finished claws leave the horn satyrs", #hornOnly == 1 and named(hornOnly[1], "Hatefury Hellcaller") and named(hornOnly[1], "Hatefury Betrayer") and not named(hornOnly[1], "Hatefury Trickster"))

    C_QuestLog = previousLog
    QuestDB = previousQuest
    LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkHatefuryHorns()

function checkTravel()
    JustLevelTravel.Reset()
    local previousStub = LibStub
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousFind = EasyFind
    local hbdCalls = { zone = 0 }
    local hbd = {
        GetWorldCoordinatesFromZone = function(_, x, y, map)
            hbdCalls.zone = hbdCalls.zone + 1
            if map == 9001 then
                return nil
            end
            if map == 1429 then
                return 1000 + (x or 0) * 1000, 2000 + (y or 0) * 1000, 0
            end
            return nil
        end,
        GetZoneDistance = function()
            error("zone distance")
        end,
    }
    LibStub = function(name, silent)
        if name == "HereBeDragons-2.0" then
            return hbd
        end
        if silent then
            return nil
        end
        error("missing " .. tostring(name))
    end
    local stormwind = { map = 1453, x = 0.663, y = 0.627, wx = -8840.6, wy = 489.7, continent = 0 }
    local westfall = { map = 1436, x = 0.566, y = 0.527, wx = -10628.9, wy = 1036.7, continent = 0 }
    local walked = JustLevelTravel.Seconds(stormwind, westfall, { speed = 7 })
    local known = { ids = { [2] = true, [4] = true }, names = {} }
    local flown = JustLevelTravel.Seconds(stormwind, westfall, {
        speed = 7,
        faction = "Alliance",
        class = "WARRIOR",
        known = known,
    })
    check("a walk is world yards over run speed", walked and math.abs(walked - (JustLevelFlights.FlightSeconds(stormwind, westfall) * 32 / 7)) < 0.05)
    local previousSpeed = GetUnitSpeed
    local previousAccess = canaccessvalue
    GetUnitSpeed = function()
        return 14
    end
    canaccessvalue = function()
        return false
    end
    local secretWalk = JustLevelTravel.Seconds(stormwind, westfall, { faction = "Alliance" })
    check("a secret run speed stays the standing rate", JustLevelTravel.RunSpeed() == 7)
    check("a secret run speed still scores the walk", secretWalk and walked and math.abs(secretWalk - walked) < 0.05)
    canaccessvalue = function()
        error("unreadable")
    end
    check("a speed check that throws stays the standing rate", JustLevelTravel.RunSpeed() == 7)
    canaccessvalue = function()
        return true
    end
    check("a readable mount speed replaces the standing rate", JustLevelTravel.RunSpeed() == 14)
    GetUnitSpeed = function()
        return 0
    end
    check("standing still keeps the run rate", JustLevelTravel.RunSpeed() == 7)
    canaccessvalue = nil
    GetUnitSpeed = function()
        error("tainted")
    end
    check("a failed speed read stays the standing rate", JustLevelTravel.RunSpeed() == 7)
    GetUnitSpeed = function()
        return 14
    end
    check("a plain speed is used when the client has no secret check", JustLevelTravel.RunSpeed() == 14)
    GetUnitSpeed = previousSpeed
    canaccessvalue = previousAccess
    local townBoat = {
        kind = "boat",
        faction = "Alliance",
        sec = 0,
        wait = 0,
        from = { m = 1453, wx = 0, wy = 0, ci = 0, x = 0.5, y = 0.5 },
        to = { m = 1453, wx = 10, wy = 0, ci = 0, x = 0.51, y = 0.5 },
    }
    EasyFind = { _ns = { GPSData = { edges = { townBoat } } } }
    local squareFrom = { map = 1453, x = 0.50, y = 0.50, wx = 0, wy = 0, continent = 0 }
    local squareTo = { map = 1453, x = 0.51, y = 0.50, wx = 10, wy = 0, continent = 0 }
    local acrossTheSquare = JustLevelTravel.Seconds(squareFrom, squareTo, {
        speed = 7,
        faction = "Alliance",
        known = known,
    })
    check("a hop across town stays a walk", acrossTheSquare and math.abs(acrossTheSquare - (10 / 7)) < 0.001)
    EasyFind = previousFind
    check("a known flight beats the walk", flown and walked and flown < walked - 1)
    check("the flight is the taxi time between those roosts", flown and math.abs(flown - 78) < 0.05)
    local hordeOnly = JustLevelTravel.Seconds(stormwind, westfall, {
        speed = 7,
        faction = "Horde",
        known = known,
    })
    check("another faction does not take this flight", hordeOnly and math.abs(hordeOnly - walked) < 0.05)

    local elwynnA = { map = 1429, x = 0.2, y = 0.4 }
    local elwynnB = { map = 1429, x = 0.5, y = 0.4 }
    C_Map = nil
    CreateVector2D = nil
    JustLevelTravel.Reset()
    hbdCalls.zone = 0
    local pinSeconds = JustLevelTravel.Seconds(elwynnA, elwynnB, { speed = 7 })
    check("here be dragons places a zone pin", hbdCalls.zone >= 2 and pinSeconds and math.abs(pinSeconds - (300 / 7)) < 0.001)
    check("zone distance is not the score", pinSeconds ~= nil)

    C_Map = {
        GetWorldPosFromMapPos = function(_, vec)
            return 7, { x = (vec.x or 0) * 100, y = (vec.y or 0) * 100 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    JustLevelTravel.Reset()
    local customA = { map = 9001, x = 0.1, y = 0.2 }
    local customB = { map = 9001, x = 0.4, y = 0.2 }
    local customSeconds = JustLevelTravel.Seconds(customA, customB, { speed = 7 })
    check("a custom map falls back to the client", customSeconds and math.abs(customSeconds - (30 / 7)) < 0.001)

    -- Coldridge is next to the character. HereBeDragons reports that pin as the
    -- long walk and Ironforge as the short one. The row uses the client, so the
    -- route has to as well.
    hbd.GetWorldCoordinatesFromZone = function(_, _, _, map)
        hbdCalls.zone = hbdCalls.zone + 1
        if map == 1426 then
            return 9000, 9000, 0
        end
        if map == 1455 then
            return 3100, 7400, 0
        end
        if map == 9001 then
            return nil
        end
        if map == 1429 then
            return 1000, 2000, 0
        end
        return nil
    end
    C_Map = {
        GetWorldPosFromMapPos = function(map, vec)
            local x = vec and vec.x or 0
            local y = vec and vec.y or 0
            if map == 1426 then
                return 0, { x = x * 10000, y = y * 10000 }
            end
            if map == 1455 then
                return 0, { x = 8000, y = 8000 }
            end
            return 7, { x = x * 100, y = y * 100 }
        end,
    }
    JustLevelTravel.Reset()
    local coldridge = { map = 1426, x = 0.30, y = 0.74, wx = 3000, wy = 7400, continent = 0 }
    local besideYou = { map = 1426, x = 0.3018, y = 0.74 }
    local ironforge = { map = 1455, x = 0.55, y = 0.48 }
    local besideYards = JustLevelTravel.Yards(coldridge, besideYou)
    local ironYards = JustLevelTravel.Yards(coldridge, ironforge)
    check("the quest beside you stays closer than Ironforge",
        besideYards and ironYards and besideYards < 50 and ironYards > 1000 and besideYards < ironYards)
    local besideSeconds = JustLevelTravel.Seconds(coldridge, besideYou, { speed = 7 })
    local ironSeconds = JustLevelTravel.Seconds(coldridge, ironforge, { speed = 7 })
    check("the walk to the quest beside you is the shorter one",
        besideSeconds and ironSeconds and besideSeconds < ironSeconds)
    local giver = JustLevelFilter.ClosestPlace({
        { map = 1455, x = 0.55, y = 0.48 },
        { map = 1426, x = 0.3018, y = 0.74 },
    }, { map = 9999, x = 0.5, y = 0.5, wx = 3000, wy = 7400, continent = 0 })
    check("the nearest giver wins when an earlier spawn is across the world",
        giver and giver.map == 1426)
    local sameMap = JustLevelFilter.ClosestPlace({
        { map = 1426, x = 0.90, y = 0.90 },
        { map = 1426, x = 0.3018, y = 0.74 },
    }, coldridge)
    check("a same-map giver still prefers the pin you are standing on",
        sameMap and sameMap.x == 0.3018)

    local east = { map = 9101, x = 0.5, y = 0.5, wx = 0, wy = 0, continent = 0 }
    local west = { map = 9102, x = 0.5, y = 0.5, wx = 500, wy = 0, continent = 1 }
    local blocked = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Alliance" })
    check("a continent gap is not a straight walk", blocked == JustLevelTravel.CROSS_SECONDS)
    EasyFind = {
        _ns = {
            GPSData = {
                edges = {
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 40,
                        wait = 20,
                        from = { m = 9101, wx = 0, wy = 0, ci = 0 },
                        to = { m = 9102, wx = 500, wy = 0, ci = 1 },
                    },
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 90,
                        wait = 20,
                        from = { m = 9102, wx = 500, wy = 0, ci = 1 },
                        to = { m = 9101, wx = 0, wy = 0, ci = 0 },
                    },
                },
            },
        },
    }
    local over = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Alliance" })
    local back = JustLevelTravel.Seconds(west, east, { speed = 7, faction = "Alliance" })
    check("an easyfind boat replaces the continent gap", over == 40 + 20 + JustLevelTravel.LOAD_SECONDS)
    check("the boat back is not the same ride", back == 90 + 20 + JustLevelTravel.LOAD_SECONDS and back ~= over)
    local hordeBoat = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Horde" })
    check("the other faction waits on its own boat", hordeBoat == JustLevelTravel.CROSS_SECONDS)

    local together = JustLevelFilter.PlanRoute({
        {
            questId = 1,
            inLog = true,
            ready = true,
            turnin = { questId = 1, kind = "turnin", map = 1429, x = 0.2, y = 0.2, wx = 0, wy = 0, continent = 0 },
        },
        {
            questId = 2,
            inLog = true,
            ready = true,
            turnin = { questId = 2, kind = "turnin", map = 1429, x = 0.21, y = 0.2, wx = 40, wy = 0, continent = 0 },
        },
    }, { map = 1429, x = 0, y = 0, wx = -200, wy = 0, continent = 0 }, function(from, to)
        local yards = JustLevelTravel.Yards(from, to)
        if yards then
            return yards / 7
        end
        return 2400
    end)
    check("turn-ins inside the hub radius stay one stop apart in cost", together and #together == 2)

    LibStub = previousStub
    C_Map = previousMap
    CreateVector2D = previousVector
    EasyFind = previousFind
    JustLevelTravel.Reset()
end
checkTravel()

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
