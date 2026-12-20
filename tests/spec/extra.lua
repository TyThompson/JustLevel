-- Extra bag chains and guide ids.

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
local function listsRekindle(list)
    for i = 1, #list do
        local step = list[i]
        if step.questId == 80001 or step.key == "bag-rekindle" then
            return true
        end
        if type(step.title) == "string" and step.title:find("Rekindle", 1, true) then
            return true
        end
        if type(step.detail) == "string" and step.detail:find("rekindle", 1, true) then
            return true
        end
    end
    return false
end
check("the satchel stays the last Cozy stop without a Rekindle step",
    hasQuest(cold, 79976) and not listsRekindle(cold))

local wetOpen = JustLevelGuides.SleepingBag("Horde", {
    [79007] = true, [79192] = true, [79980] = true,
}, { [79974] = true })
check("Wet Job leads the Horde bag",
    wetOpen[1] and wetOpen[1].questId == 79974 and wetOpen[1].map == 1432
    and wetOpen[2] and wetOpen[2].map == 1417
    and not listsRekindle(wetOpen))
local wetLag = JustLevelGuides.SleepingBag("Horde", { [79007] = true }, { [79974] = true })
check("Wet Job in the log does not send the chain back to Stonetalon first",
    wetLag[1] and wetLag[1].questId == 79974 and wetLag[1].map == 1432)

check("a fresh Cozy Sleeping Bag list does not include Rekindle",
    not listsRekindle(fresh) and not listsRekindle(horde))
local campOpen = JustLevelGuides.SleepingBag("Alliance", { [79008] = true, [79192] = true }, {})
check("the camp stop does not mention Rekindle",
    campOpen[1] and campOpen[1].map == 1442 and not listsRekindle(campOpen))

local rekindleLogged = JustLevelGuides.SleepingBag("Horde", {
    [79007] = true, [79192] = true,
}, { [79980] = true, [80001] = true })
check("Rekindle in the log does not add a Cozy Sleeping Bag step",
    rekindleLogged[1] and rekindleLogged[1].questId == 79980
    and hasQuest(rekindleLogged, 79974)
    and rekindleLogged[#rekindleLogged] and rekindleLogged[#rekindleLogged].map == 1417
    and not listsRekindle(rekindleLogged))
local wetRekindle = JustLevelGuides.SleepingBag("Horde", {
    [79007] = true, [79192] = true, [79980] = true,
}, { [79974] = true, [80001] = true })
check("Rekindle in the log does not pull Wet Job back to Stonetalon",
    wetRekindle[1] and wetRekindle[1].questId == 79974 and wetRekindle[1].map == 1432
    and wetRekindle[2] and wetRekindle[2].map == 1417
    and not listsRekindle(wetRekindle)
    and not hasQuest(wetRekindle, 79192) and not hasQuest(wetRekindle, 79980))
local stonesRekindle = JustLevelGuides.Steps("sleepingbag", "Alliance", {
    [79008] = true,
}, { [79192] = true, [80001] = true })
check("the Cozy Sleeping Bag guide list omits Rekindle when it is in the quest log",
    stonesRekindle[1] and stonesRekindle[1].map == 1442
    and hasQuest(stonesRekindle, 79974)
    and not listsRekindle(stonesRekindle))
check("the Cozy Sleeping Bag chain lists only the required quests", (function()
    local ids = JustLevelGuides.QUESTS.sleepingbag
    if type(ids) ~= "table" then
        return false
    end
    for i = 1, #ids do
        if ids[i] == 80001 then
            return false
        end
    end
    return true
end)())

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
local bagLevels = {
    knapsack = { level = 35, blurb = "Level 35–43 · 14-slot bag · Cortello's Riddle" },
    discs = { level = 40, blurb = "Level 40–47 · 14-slot bag · The Platinum Discs" },
    demon = { level = 45, blurb = "Level 45–50 · 16-slot bag · You Are Rakh'likh, Demon" },
    redbag = { level = 55, blurb = "Level 55–60 · 16-slot bag · Beach Bot through Red Bag Blues" },
    post = { level = 56, blurb = "Level 56–58 · 18-slot bag · Top of the Post" },
}
for i = 1, #bagIds do
    local id = bagIds[i]
    local guide = guideById(id)
    local want = bagLevels[id]
    check(id .. " is an Extra bag of 14 or more",
        guide.group == "Extra" and guide.slots >= 14)
    check(id .. " shows a level estimate on the guide card",
        guide.level == want.level and guide.blurb == want.blurb)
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
