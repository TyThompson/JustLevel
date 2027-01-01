-- Objective progress, kill camps, and the kill macro.

check("progress uses the client counts", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(2, 10)) == "2/10")
check("progress reads the objective line", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(nil, nil, "Kurzen Commando slain: 2/10")) == "2/10")
check("progress clamps a surplus", JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(12, 10)) == "10/10")
check("progress ignores a goal of none", JustLevelFilter.ObjectiveProgress(nil, nil, "Go to the camp") == nil)
check("progress keeps the higher of counts and the objective line",
    JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(0, 6, "Boar Meat: 5/6")) == "5/6")
check("progress keeps an explicit bag count over a stale 0/N line",
    JustLevelFilter.KillProgressText(JustLevelFilter.ObjectiveProgress(12, 12, "Giant Egg: 0/12")) == "12/12")
check("an objective label drops the count", JustLevelFilter.ObjectiveLabel("Fine Crab Chunks: 4/6") == "Fine Crab Chunks")
check("an objective label drops slain", JustLevelFilter.ObjectiveLabel("Kurzen Commando slain: 2/10") == "Kurzen Commando")
check("an objective label drops a finished color code before the count",
    JustLevelFilter.ObjectiveLabel("|cff73edb81/1 Whitestone Oak Lumber|r") == "Whitestone Oak Lumber")
check("an objective label does not leak a truncated color code",
    not JustLevelFilter.ObjectiveLabel("|cff73edb81/1 Whitestone Oak Lumber (Deadmines)|r"):find("|c", 1, true)
    and not JustLevelFilter.ObjectiveLabel("|cff73edb81/1 Whitestone Oak Lumber (Deadmines)|r"):find("|cff73edb", 1, true))
check("progress detail leads with the count", JustLevelFilter.ObjectiveDetail("Fine Crab Chunks: 3/6", { cur = 4, max = 6 }) == "4/6 Fine Crab Chunks")
check("a trailing return is not part of the objective", JustLevelFilter.ObjectiveDetail("Bring the reagents\n") == "Bring the reagents")
check("a blank return is not an objective", JustLevelFilter.ObjectiveDetail("\n") == nil)
check("a trailing return does not become its own row", JustLevelFilter.ObjectiveLineText({ detail = "0/3 Aged Kodo Hide\n" }) == "0/3 Aged Kodo Hide")
check("a blank return is left off the card", JustLevelFilter.ObjectiveLineText({ detail = "\n" }) == nil)
reagentLines = JustLevelFilter.FormatObjectiveLines({
    { text = "Scorpashi Venom: 0/7", numFulfilled = 0, numRequired = 7, itemId = 858 },
    { text = "Aged Kodo Hide: 0/3\n", numFulfilled = 0, numRequired = 3, itemId = 4234 },
    { text = "\n" },
})
check("a blank log line is left off the reagents card", reagentLines
    and #reagentLines == 2
    and reagentLines[1].detail == "0/7 Scorpashi Venom"
    and reagentLines[2].detail == "0/3 Aged Kodo Hide")
check("formatted objective lines keep item ids for icons", reagentLines
    and reagentLines[1].itemId == 858
    and reagentLines[2].itemId == 4234)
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
    local dungeonScan = {
        guide = "deadmines",
        note = "Scoring the best path.",
        routing = true,
        scanning = true,
        scanNote = "checking pickups",
        playerLevel = 18,
    }
    local otherDungeon = { { questId = 168, title = "Collecting Memories", kind = "pickup" } }
    local otherDungeonMeta = { guide = "stockades", note = "Go to the entrance" }
    local backDungeon, backDungeonMeta = JustLevelFilter.ShownRoute(
        otherDungeon, otherDungeonMeta, {}, dungeonScan, dungeonSteps, dungeonMeta
    )
    check("switching back to a dungeon keeps the dungeon list while it rescans",
        backDungeon == dungeonSteps
        and backDungeon[1].questId == 167
        and backDungeonMeta.guide == "deadmines"
        and backDungeonMeta.routing
        and backDungeonMeta.scanning
        and backDungeonMeta.scanNote == "checking pickups")
    local wrongDungeon, wrongDungeonMeta = JustLevelFilter.ShownRoute(
        otherDungeon, otherDungeonMeta, {}, dungeonScan, shown, shownMeta
    )
    check("a leveling list is not restored while a dungeon rescans",
        wrongDungeon[1] == nil and wrongDungeonMeta.guide == "deadmines" and wrongDungeonMeta.scanning)
    JustLevelFilter.ResetPlayerSpot()
end
checkStableLog()
check("slain line names the mob", JustLevelFilter.KillTargetName("Kurzen Commando slain: 2/10") == "Kurzen Commando")
check("a count-first slain line names the mob", JustLevelFilter.KillTargetName("0/1 Scarlet Commander Mograine slain") == "Scarlet Commander Mograine")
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

local sharedNpc = 686
local defenseKill = {
    key = "defense:kill",
    kind = "kill",
    questId = 568,
    inLog = true,
    targets = { { name = "Lashtail Raptor", npcId = sharedNpc } },
}
local raptorPickup = { key = "raptor:pickup", kind = "pickup", questId = 195, inLog = false }
local raptorKillOnList = {
    key = "raptor:kill",
    kind = "kill",
    questId = 195,
    targets = { { name = "Lashtail Raptor", npcId = sharedNpc } },
}
local sharedRoute = { raptorPickup, defenseKill, raptorKillOnList }
check("a shared-mob pickup blocks pulling the camp ahead of it",
    JustLevelFilter.PendingSharedMobPickup(sharedRoute, defenseKill))
local blockedCamp = JustLevelFilter.PreferKillArea(sharedRoute, function(step)
    return step == defenseKill
end)
check("prefer kill area keeps the shared pickup in front",
    blockedCamp[1] == raptorPickup and blockedCamp[2] == defenseKill)

local stampedPickup = { key = "raptor:pickup", kind = "pickup", questId = 195, inLog = false,
    sharedMobNpcIds = { [sharedNpc] = true } }
local injectOnlyRoute = { stampedPickup, defenseKill }
check("a stamped inject pickup overlaps the camp without a kill row on the list",
    JustLevelFilter.PendingSharedMobPickup(injectOnlyRoute, defenseKill))
local blockedInject = JustLevelFilter.PreferKillArea(injectOnlyRoute, function(step)
    return step == defenseKill
end)
check("prefer kill area keeps a stamped inject pickup ahead of the camp",
    blockedInject[1] == stampedPickup and blockedInject[2] == defenseKill)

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
            or text:find("TargetUnit", 1, true)
            or text:find("RunMacroText", 1, true)
            or text:find("RunMacro(", 1, true)
    end
    check("addon lua does not target or run a macro",
        not callsProtected(main) and not callsProtected(ui))
    check("the ui does not set a raid icon", not ui:find("SetRaidTarget", 1, true))
    check("events do not set a raid icon",
        not main:find("SetRaidTarget", 1, true)
        and not main:find("MarkKillSkull", 1, true)
        and not main:find("/tm", 1, true))
    local targetBranch = main:match('event == "PLAYER_TARGET_CHANGED" then(.-)\n        return')
    check("a new target only repaints the row",
        targetBranch
        and targetBranch:find("RefreshTargetState", 1, true)
        and not targetBranch:find("SetRaidTarget", 1, true))
    local regen = main:match('event == "PLAYER_REGEN_ENABLED" then(.-)\n        return')
    check("leaving combat does not mark a skull",
        regen and not regen:find("SetRaidTarget", 1, true) and not regen:find("MarkKillSkull", 1, true))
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
        { distance = 0, limit = 0.05 },
    }, 150)
    check("a yard measurement wins over a map fraction", yardsOnly == 80 and yardsLimit == 150)
    local valid, validLimit = JustLevelFilter.ClosestCamp({
        { distance = 80, limit = 150 },
        {},
        { distance = "near", limit = 150 },
        { distance = 0, limit = 150 },
    }, 150)
    check("malformed rows do not hide a spawn underfoot", valid == 0 and validLimit == 150)
    check("a distance without a numeric limit is not a measurement",
        JustLevelFilter.ClosestCamp({ { distance = 1, limit = "150" } }, 150) == nil)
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

function checkSpawnProximity()
    local dataFile = io.open("JustLevelData.lua", "r")
    local data = dataFile:read("*a")
    dataFile:close()
    check("Questie text objectives keep every spawn",
        data:find("keepPlaces(step, places)", 1, true) ~= nil
        and data:find("GPS uses ClosestPlace; Targets / StepWithin need every spawn", 1, true) ~= nil)
    check("giver steps keep every spawn",
        data:find("Keep every giver spawn so Targets can show near an alternate location", 1, true) ~= nil)

    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    SlashCmdList = SlashCmdList or {}
    CreateFrame = function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    -- JustLevel.lua registers path clear hooks at load. Path/Arrow/Data are
    -- loaded later in the suite; stub the hook so StepWithin can be tested here.
    JustLevelPath = JustLevelPath or {}
    JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
    if not JustLevel or not JustLevel.StepWithin then
        dofile("JustLevel.lua")
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1440
        end,
        GetPlayerMapPosition = function()
            return {
                x = 0.80,
                y = 0.50,
                GetXY = function(self)
                    return self.x, self.y
                end,
            }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            local x = vec and vec.x or 0
            local y = vec and vec.y or 0
            return 1, { x = x * 10000, y = y * 10000 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    local measures = 0
    if JustLevelTravel then
        JustLevelTravel.Yards = function(from, to)
            measures = measures + 1
            if type(from) ~= "table" or type(to) ~= "table" then
                return nil
            end
            if type(from.wx) == "number" and type(to.wx) == "number" then
                local dx = from.wx - to.wx
                local dy = (from.wy or 0) - (to.wy or 0)
                return math.sqrt(dx * dx + dy * dy)
            end
            if from.map == to.map and type(from.x) == "number" and type(to.x) == "number" then
                local dx = (from.x - to.x) * 10000
                local dy = ((from.y or 0) - (to.y or 0)) * 10000
                return math.sqrt(dx * dx + dy * dy)
            end
            return nil
        end
    end
    -- GPS pin near 0.20; player and a spawn cluster near 0.80 (~6000 yd apart).
    local step = {
        kind = "kill",
        map = 1440,
        x = 0.20,
        y = 0.50,
        places = {
            { map = 1440, x = 0.20, y = 0.50 },
            { map = 1440, x = 0.79, y = 0.50 },
            { map = 1440, x = 0.81, y = 0.51 },
        },
    }
    JustLevel.BeginRangePass()
    local yards = JustLevel.StepYards(step)
    local rowMeasures = measures
    JustLevel.BeginRangePass()
    local near = JustLevel.StepWithin(step, 132)
    JustLevel.EndRangePass()
    check("the Targets check reuses this paint's spawn measurements",
        rowMeasures > 0 and measures == rowMeasures)
    local pinOnly = {
        kind = "kill",
        map = 1440,
        x = 0.20,
        y = 0.50,
    }
    local farPin = JustLevel.StepWithin(pinOnly, 132)
    -- Pin ~140 yd away (inside the 150 camp radius) with a spawn underfoot:
    -- the old early return used the pin and hid Targets past 132 yd.
    local nearSpawn = {
        kind = "kill",
        map = 1440,
        x = 0.786,
        y = 0.50,
        places = {
            { map = 1440, x = 0.786, y = 0.50 },
            { map = 1440, x = 0.801, y = 0.50 },
        },
    }
    local pinYards = JustLevel.StepYards({ kind = "kill", map = 1440, x = 0.786, y = 0.50 })
    local spawnYards = JustLevel.StepYards(nearSpawn)
    local spawnNear = JustLevel.StepWithin(nearSpawn, 132)
    check("a closer patrol wins even after an in-range spawn and a malformed point",
        JustLevel.StepYards({
            map = 1440, x = 0.79, y = 0.50,
            places = { { map = 1440, x = 0.795, y = 0.50 }, false },
            pathPlaces = { { map = 1440, x = 0.80, y = 0.50 } },
        }) == 0)
    -- Player is at 0.80. The spawn pin is at 0.20, and a patrol point sits
    -- under the player. Targets should count the patrol point, while the
    -- route pin on the step stays at the spawn.
    local patrol = {
        kind = "item",
        map = 1440,
        x = 0.20,
        y = 0.50,
        places = {
            { map = 1440, x = 0.20, y = 0.50 },
        },
        pathPlaces = {
            { map = 1440, x = 0.80, y = 0.50 },
        },
    }
    local spawnOnly = {
        kind = "item",
        map = 1440,
        x = 0.20,
        y = 0.50,
        places = {
            { map = 1440, x = 0.20, y = 0.50 },
        },
    }
    local patrolNear = JustLevel.StepWithin(patrol, 132)
    local spawnFar = JustLevel.StepWithin(spawnOnly, 132)
    local patrolYards = JustLevel.StepYards(patrol)
    JustLevel.EndRangePass()
    step.places = {}
    JustLevel.BeginRangePass()
    check("a new paint measures the current spawns again", not JustLevel.StepWithin(step, 132))
    JustLevel.EndRangePass()
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    C_Map = previousMap
    CreateVector2D = previousVector
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end
    check("yards prefer a spawn away from the waypoint", type(yards) == "number" and yards <= 132)
    check("Targets counts a spawn away from the waypoint", near == true)
    check("a waypoint-only step stays far", farPin == false)
    check("a far pin alone is beyond Targets range", type(pinYards) == "number" and pinYards > 132 and pinYards <= 150)
    check("a nearer spawn wins over an in-range pin", type(spawnYards) == "number" and spawnYards <= 132 and spawnNear == true)
    check("Targets counts a patrol point away from the spawn", patrolNear == true)
    check("a spawn-only patrol stays far from the path", spawnFar == false)
    check("patrol yards follow the path point, not the spawn pin", type(patrolYards) == "number" and patrolYards <= 132)
    check("the patrol step pin stays on the spawn", patrol.x == 0.20 and patrol.y == 0.50)
end
checkSpawnProximity()

check("in the kill area by distance", JustLevelFilter.InKillArea("kill", true, 40, 150, false))
check("a collect camp is in by distance", JustLevelFilter.InKillArea("item", true, 40, 150, false))
check("nameplate means the camp", JustLevelFilter.InKillArea("kill", false, nil, nil, true))
check("nameplate means a collect camp", JustLevelFilter.InKillArea("item", false, nil, nil, true))
check("still traveling is outside", not JustLevelFilter.InKillArea("kill", true, 400, 150, false))
check("a talk step is not a kill area", not JustLevelFilter.InKillArea("talk", true, 0, 150, true))

local mergedNames, mergedProgress, mergedDone = JustLevelFilter.MergeCampNames({
    { names = { "Boar", "Wolf" }, lineProgress = { Boar = { cur = 2, max = 10 }, Wolf = { cur = 2, max = 10 } } },
    { names = { "Wolf", "Bear" }, lineProgress = { Wolf = { cur = 5, max = 5 }, Bear = { cur = 5, max = 5 } } },
})
check("overlapping camps keep every mob", #mergedNames == 3 and mergedNames[1] == "Boar" and mergedNames[2] == "Wolf" and mergedNames[3] == "Bear")
check("overlapping camps keep a short shared mob line visible", mergedProgress.Wolf == "2/10" and not mergedDone.Wolf)
check("a finished camp marks its own mob done", mergedProgress.Bear == "5/5" and mergedDone.Bear)
check("an empty camp list merges to nothing", select(1, JustLevelFilter.MergeCampNames({}))[1] == nil)
do
    local unmatchedNames, unmatchedProgress = JustLevelFilter.MergeCampNames({
        { names = { "Boar" }, progress = { cur = 4, max = 6 }, lineProgress = { Wolf = { cur = 1, max = 6 } } },
    })
    check("an unmatched creature does not take the shared stop count",
        unmatchedNames[1] == "Boar" and unmatchedProgress.Boar == nil)
    local collectNames, collectProgress = JustLevelFilter.MergeCampNames({
        {
            names = { "Lake Skullker", "Elder Lake Skullker" },
            collectName = "Lake Skullker Moss",
            lineProgress = { ["Lake Skullker Moss"] = { cur = 0, max = 6 } },
        },
    })
    check("collect creatures share the matched quest-log item count",
        collectNames[1] == "Lake Skullker" and collectProgress["Lake Skullker"] == "0/6"
        and collectProgress["Elder Lake Skullker"] == "0/6")
    local oneLine = JustLevelFilter.QuestLineProgress({
        { text = "Boar slain: 5/6", detail = "5/6 Boar", progress = { cur = 5, max = 6 } },
    })
    check("one quest-log line still indexes its creature", oneLine and oneLine.Boar and oneLine.Boar.cur == 5)
    local doneFirst, doneFirstProgress, doneFirstDone = JustLevelFilter.MergeCampNames({
        { names = { "Lashtail Raptor" }, lineProgress = { ["Lashtail Raptor"] = { cur = 15, max = 15 } } },
        { names = { "Lashtail Raptor" }, lineProgress = { ["Lashtail Raptor"] = { cur = 0, max = 10 } } },
    })
    check("a finished camp does not hide a later short shared mob",
        doneFirstProgress["Lashtail Raptor"] == "0/10" and not doneFirstDone["Lashtail Raptor"])
end

do
    local byName = JustLevelFilter.CampNpcIds({
        {
            targets = {
                { name = "Witchwing Harpy", npcId = 3276 },
                { name = "Witchwing Roguefeather", npcId = 3277 },
            },
        },
        {
            targets = {
                { name = "Witchwing Harpy", npcId = 9999 },
                { name = "Witchwing Slayer", npcId = 3278 },
                { name = "Nameless" },
            },
        },
    })
    check("camp npc ids come from Questie targets", byName["Witchwing Harpy"] == 3276 and byName["Witchwing Slayer"] == 3278)
    check("the first camp keeps a shared mob's npc id", byName["Witchwing Roguefeather"] == 3277)
    check("a target without an npc id is skipped", byName.Nameless == nil)
    check("an empty camp list has no npc ids", next(JustLevelFilter.CampNpcIds({})) == nil)
end
check("an open kill still needs its target", JustLevelFilter.StepNeedsTarget({ kind = "kill", progress = { cur = 4, max = 8 } }))
check("a finished kill drops its target", not JustLevelFilter.StepNeedsTarget({ kind = "kill", progress = { cur = 8, max = 8 } }))
check("a finished objective drops its target", not JustLevelFilter.StepNeedsTarget({ kind = "item", objectiveDone = true, progress = { cur = 3, max = 6 } }))
check("a multi-objective card keeps targets while a sibling line is open", JustLevelFilter.StepNeedsTarget({
    kind = "kill",
    progress = { cur = 12, max = 12 },
    questObjectives = {
        { detail = "12/12 Starving Dire Wolf", finished = true, progress = { cur = 12, max = 12 } },
        { detail = "6/8 Rabid Dire Wolf", finished = false, progress = { cur = 6, max = 8 } },
    },
}))
check("a multi-objective card drops targets when every line is done", not JustLevelFilter.StepNeedsTarget({
    kind = "kill",
    progress = { cur = 12, max = 12 },
    questObjectives = {
        { detail = "12/12 Starving Dire Wolf", finished = true, progress = { cur = 12, max = 12 } },
        { detail = "8/8 Rabid Dire Wolf", finished = true, progress = { cur = 8, max = 8 } },
    },
}))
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
    local fresh, keep = JustLevelFilter.CycleTargetMacros("Boar", true)
    check("a kill cycle press clears before marking a skull",
        fresh == "/cleartarget\n/targetexact Boar\n/tm [@target,harm,nodead] !8")
    check("a repeated kill cycle press keeps the target to take the next",
        keep == "/targetexact Boar\n/tm [@target,harm,nodead] !8")
    local npcFresh, npcKeep = JustLevelFilter.CycleTargetMacros("Innkeeper")
    check("a friendly cycle press marks a living friendly with a star",
        npcFresh == "/targetexact Innkeeper\n/tm [@target,noharm,nodead] !1" and npcKeep == npcFresh)
    check("a friendly cycle press is not the skull mark",
        npcFresh and not npcFresh:find("/tm [@target,harm,nodead] !8", 1, true))
    check("a target macro is the name and nothing else", JustLevelFilter.TargetMacro("Boar") == "/targetexact Boar")
    check("a target macro refuses an empty name", JustLevelFilter.TargetMacro("") == nil)
    local hostile = JustLevelFilter.HostileTargetMacro("Kurzen Commando")
    check("hostile macro clears first so a miss cannot mark the old target",
        hostile and hostile:find("/cleartarget\n/targetexact Kurzen Commando\n", 1, true) == 1)
    check("hostile macro targets the name", hostile and hostile:find("/targetexact Kurzen Commando", 1, true) ~= nil)
    check("hostile macro marks a living hostile with a skull",
        hostile and hostile:find("/tm [@target,harm,nodead] !8", 1, true))
    check("hostile macro stays under the secure limit", hostile and #hostile <= 255)
    local keepHostile = JustLevelFilter.HostileTargetMacro("Kurzen Commando", true)
    check("a keep hostile macro skips cleartarget so the same name can cycle",
        keepHostile == "/targetexact Kurzen Commando\n/tm [@target,harm,nodead] !8")
    local injectedHostile = JustLevelFilter.HostileTargetMacro('Boar; /quit')
    check("a hostile name cannot add a macro line",
        injectedHostile and injectedHostile:find("/targetexact Boar quit", 1, true) ~= nil
        and not injectedHostile:find("/quit", 1, true))
    check("a hostile macro refuses an empty name", JustLevelFilter.HostileTargetMacro("") == nil)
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

do
    local previousExists = UnitExists
    local previousName = UnitName
    local previousCanAttack = UnitCanAttack
    local previousDead = UnitIsDead
    local previousPlayer = UnitIsPlayer
    local previousPlates = C_NamePlate
    UnitExists = function(unit)
        return unit == "nameplate1"
    end
    UnitName = function(unit)
        if unit == "nameplate1" then
            return "Bleakheart Satyr"
        end
        return nil
    end
    UnitCanAttack = function()
        return true
    end
    UnitIsDead = function()
        return false
    end
    UnitIsPlayer = function()
        return false
    end
    C_NamePlate = {
        GetNamePlates = function()
            return { { namePlateUnitToken = "nameplate1", unit = "nameplate1" } }
        end,
    }
    local names = {
        "Xavian Rogue", "Xavian Betrayer", "Xavian Felsworn", "Xavian Hellcaller",
        "Felmusk Satyr", "Felmusk Rogue", "Felmusk Felsworn", "Felmusk Shadowstalker",
        "Bleakheart Satyr",
    }
    local targets = {}
    for i = 1, #names do
        targets[i] = { name = names[i] }
    end
    local state = JustLevel.KillTargetState({
        kind = "item",
        targets = targets,
        map = 1440,
        x = 0.73,
        y = 0.61,
    })
    check("a seen Bleakheart satyr moves to the front of the collect pane",
        state and state.names[1] == "Bleakheart Satyr" and state.names[2] == "Xavian Rogue")
    UnitExists = previousExists
    UnitName = previousName
    UnitCanAttack = previousCanAttack
    UnitIsDead = previousDead
    UnitIsPlayer = previousPlayer
    C_NamePlate = previousPlates
end

-- Quest Pane SyncProgress replaces step.progress. Targets used to keep the
-- camp board published at the previous count, so 6/6 on the Quest Pane still
-- showed 5/6 and listed click rows.
do
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    SlashCmdList = SlashCmdList or {}
    CreateFrame = function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    JustLevelPath = JustLevelPath or {}
    JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
    if not JustLevel or not JustLevel.RefreshCampProgress then
        dofile("JustLevel.lua")
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1
        end,
        GetPlayerMapPosition = function()
            return {
                x = 0.50,
                y = 0.50,
                GetXY = function(self)
                    return self.x, self.y
                end,
            }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            local x = vec and vec.x or 0
            local y = vec and vec.y or 0
            return 1, { x = x * 10000, y = y * 10000 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    if JustLevelTravel then
        JustLevelTravel.Yards = function(from, to)
            if type(from) ~= "table" or type(to) ~= "table" then
                return nil
            end
            local dx = ((from.x or 0) - (to.x or 0)) * 10000
            local dy = ((from.y or 0) - (to.y or 0)) * 10000
            return math.sqrt(dx * dx + dy * dy)
        end
    end

    local previousLog = C_QuestLog
    local live = {
        { text = "Boar slain: 5/6", type = "monster", numFulfilled = 5, numRequired = 6, finished = false },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 42 then
                return live
            end
            return previousLog and previousLog.GetQuestObjectives and previousLog.GetQuestObjectives(id) or {}
        end,
    }
    local step = {
        questId = 42,
        kind = "kill",
        detail = "5/6 Boar slain",
        progress = { cur = 5, max = 6 },
        map = 1,
        x = 0.50,
        y = 0.50,
        targets = { { name = "Boar" } },
        questObjectives = JustLevelFilter.FormatObjectiveLines(live),
    }
    local steps = { step }
    local board = JustLevel.CampTargetBoard(steps)
    JustLevel.PublishCamp(board, steps)
    check("the targeting pane starts on the Quest Pane count",
        board and board.progressByName and board.progressByName.Boar == "5/6"
        and board.names and board.names[1] == "Boar")

    -- Same replacement SyncProgress writes when the Quest Pane reaches 6/6.
    live = {
        { text = "Boar slain: 6/6", type = "monster", numFulfilled = 6, numRequired = 6, finished = true },
    }
    step.progress = { cur = 6, max = 6 }
    step.detail = "6/6 Boar slain"
    step.questObjectives = JustLevelFilter.FormatObjectiveLines(live)
    step.objectiveDone = true
    local synced = JustLevel.RefreshCampProgress(steps)
    check("targeting pane progress matches the Quest Pane at the required count",
        synced == nil or not (synced.names and synced.names[1]))
    check("a finished objective drops its targeting pane rows",
        not JustLevelFilter.StepNeedsTarget(step)
        and (JustLevel.campBoard == nil or not (JustLevel.campBoard.names and JustLevel.campBoard.names[1])))

    live = {
        { text = "Boar slain: 5/6", type = "monster", numFulfilled = 5, numRequired = 6, finished = false },
    }
    step.progress = { cur = 5, max = 6 }
    step.detail = "5/6 Boar slain"
    step.questObjectives = JustLevelFilter.FormatObjectiveLines(live)
    step.objectiveDone = nil
    board = JustLevel.CampTargetBoard(steps)
    JustLevel.PublishCamp(board, steps)
    live = {
        { text = "Boar slain: 6/6", type = "monster", numFulfilled = 6, numRequired = 6, finished = true },
    }
    step.progress = { cur = 6, max = 6 }
    step.detail = "6/6 Boar slain"
    step.questObjectives = JustLevelFilter.FormatObjectiveLines(live)
    synced = JustLevel.RefreshCampProgress(steps)
    check("a full count without objectiveDone still matches the Quest Pane",
        not JustLevelFilter.StepNeedsTarget(step)
        and (synced == nil or not (synced.names and synced.names[1])))

    live = {
        { text = "Boar Meat: 4/6", type = "item", numFulfilled = 4, numRequired = 6, finished = false },
    }
    step.progress = { cur = 4, max = 6 }
    step.detail = "4/6 Boar Meat"
    step.kind = "item"
    step.collectItemName = "Boar Meat"
    step.questObjectives = JustLevelFilter.FormatObjectiveLines(live)
    step.objectiveDone = nil
    board = JustLevel.CampTargetBoard(steps)
    JustLevel.PublishCamp(board, steps)
    live = {
        { text = "Boar Meat: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
    }
    step.progress = { cur = 5, max = 6 }
    step.detail = "5/6 Boar Meat"
    step.questObjectives = JustLevelFilter.FormatObjectiveLines(live)
    synced = JustLevel.RefreshCampProgress(steps)
    check("a later collect count on Targets matches the Quest Pane",
        synced and synced.progressByName and synced.progressByName.Boar == "5/6"
        and synced.names and synced.names[1] == "Boar")
    step.progress = { cur = 1, max = 6 }
    synced = JustLevel.RefreshCampProgress(steps)
    check("a stale collect stop count does not replace the quest-log item count",
        synced and synced.progressByName and synced.progressByName.Boar == "5/6")
    C_QuestLog = previousLog

    -- A Recipe For Death: two moss collects share a /6 goal. Targets used to
    -- paint both creature rows from one stale 4/6 instead of the Quest Pane
    -- lines 0/6 Lake Skullker Moss and 5/6 Lake Creeper Moss.
    local mossLines = JustLevelFilter.FormatObjectiveLines({
        { text = "Lake Skullker Moss: 0/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
        { text = "Lake Creeper Moss: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
        { text = "Hardened Tumor: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
    })
    local skullker = {
        questId = 451,
        kind = "item",
        detail = "4/6 Lake Skullker Moss",
        progress = { cur = 4, max = 6 },
        collectItemName = "Lake Skullker Moss",
        questObjectives = mossLines,
        map = 1,
        x = 0.50,
        y = 0.50,
        targets = { { name = "Lake Skullker" }, { name = "Elder Lake Skullker" } },
    }
    local creeper = {
        questId = 451,
        kind = "item",
        detail = "4/6 Lake Creeper Moss",
        progress = { cur = 4, max = 6 },
        collectItemName = "Lake Creeper Moss",
        questObjectives = mossLines,
        map = 1,
        x = 0.50,
        y = 0.50,
        targets = { { name = "Lake Creeper" }, { name = "Elder Lake Creeper" } },
    }
    local mossSteps = { creeper, skullker }
    local mossBoard = JustLevel.CampTargetBoard(mossSteps)
    JustLevel.PublishCamp(mossBoard, mossSteps)
    check("Lake Skullker Targets rows use the Quest Pane 0/6 moss count",
        mossBoard and mossBoard.progressByName
        and mossBoard.progressByName["Lake Skullker"] == "0/6"
        and mossBoard.progressByName["Elder Lake Skullker"] == "0/6")
    check("Lake Creeper Targets rows use the Quest Pane 5/6 moss count",
        mossBoard and mossBoard.progressByName
        and mossBoard.progressByName["Lake Creeper"] == "5/6"
        and mossBoard.progressByName["Elder Lake Creeper"] == "5/6")
    check("Skullker 0/6 and Creeper 5/6 do not both render as 4/6",
        mossBoard and mossBoard.progressByName
        and mossBoard.progressByName["Lake Skullker"] ~= "4/6"
        and mossBoard.progressByName["Lake Creeper"] ~= "4/6"
        and mossBoard.progressByName["Elder Lake Creeper"] ~= "4/6")
    creeper.progress = { cur = 4, max = 6 }
    skullker.progress = { cur = 4, max = 6 }
    local mossRefresh = JustLevel.RefreshCampProgress(mossSteps)
    check("refresh keeps each moss Targets row on its Quest Pane count",
        mossRefresh and mossRefresh.progressByName
        and mossRefresh.progressByName["Lake Skullker"] == "0/6"
        and mossRefresh.progressByName["Lake Creeper"] == "5/6"
        and mossRefresh.progressByName["Elder Lake Creeper"] == "5/6")

    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    C_Map = previousMap
    CreateVector2D = previousVector
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end
end
