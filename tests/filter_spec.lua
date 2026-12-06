-- Run from the repo root: lua5.1 tests/filter_spec.lua

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelProfessions.lua")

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

check("unknown guide falls back to dynamic", JustLevelGuides.Normalize("nope") == "dynamic")
check("professions guide is kept", JustLevelGuides.Normalize("professions") == "professions")
check("train and buy labels", JustLevelFilter.KindLabel("train") == "Train" and JustLevelFilter.KindLabel("buy") == "Buy")

local function hop(from, to)
    if not from or not to or not from.map or not to.map or not from.x or not to.x then
        return 2400
    end
    if from.map ~= to.map then
        return 1500
    end
    local dx = from.x - to.x
    local dy = (from.y or 0) - (to.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return (dx + dy) * 600
end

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

if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
