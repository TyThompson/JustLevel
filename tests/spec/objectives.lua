-- Objective progress, kill camps, and the kill macro.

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
local boarStep = { key = "q:kill", kind = "kill", questId = 1, targets = { { name = "Boar" } }, progress = { cur = 1, max = 8 } }
local boarRoute = { boarStep, { key = "q:kill:2", kind = "kill", questId = 2, targets = { { name = "Wolf" } }, progress = { cur = 0, max = 5 } } }
check("highlight of the current kill sets the skull",
    JustLevelFilter.SkullMark("mouseover", "Boar", boarStep, boarRoute, true, false, false) == 8)
check("target of the current kill sets the skull",
    JustLevelFilter.SkullMark("target", "Boar", boarStep, boarRoute, true, false, false) == 8)
check("a mob that is not the current kill is not marked",
    JustLevelFilter.SkullMark("target", "Wolf", boarStep, boarRoute, true, false, false) == nil)
check("a later step does not supply the kill",
    JustLevelFilter.SkullMark("mouseover", "Wolf", boarRoute[2], boarRoute, true, false, false) == nil)
check("a friendly is not marked",
    JustLevelFilter.SkullMark("target", "Boar", boarStep, boarRoute, false, false, false) == nil)
check("a dead kill is not marked",
    JustLevelFilter.SkullMark("target", "Boar", boarStep, boarRoute, true, true, false) == nil)
check("a player is not marked",
    JustLevelFilter.SkullMark("mouseover", "Boar", boarStep, boarRoute, true, false, true) == nil)
check("a nameplate token is not the highlight or the target",
    JustLevelFilter.SkullMark("nameplate1", "Boar", boarStep, boarRoute, true, false, false) == nil)
check("a turn-in is not a kill",
    JustLevelFilter.SkullMark("target", "McBride", { kind = "turnin", targets = { { name = "McBride" } } }, nil, true, false, false) == nil)
check("a finished kill is not marked",
    JustLevelFilter.SkullMark("target", "Boar", { kind = "kill", targets = { { name = "Boar" } }, progress = { cur = 8, max = 8 } }, nil, true, false, false) == nil)
local meatStep = { key = "q:item", kind = "item", questId = 381, targets = { { name = "Scarlet Convert" } }, progress = { cur = 0, max = 10 } }
check("a collect step is not an open kill",
    JustLevelFilter.SkullMark("target", "Scarlet Convert", meatStep, { meatStep }, true, false, false) == nil)
check("a skipped kill is not open",
    JustLevelFilter.SkullMark("target", "Boar", { kind = "kill", skipped = true, targets = { { name = "Boar" } }, progress = { cur = 1, max = 8 } }, nil, true, false, false) == nil)
local pendingKill = { key = "q:kill", kind = "kill", questId = 9, targets = { { name = "Boar" } }, progress = { cur = 0, max = 5 } }
check("a kill waiting on its pickup is not marked",
    JustLevelFilter.SkullMark("target", "Boar", pendingKill, { pendingKill, { kind = "pickup", questId = 9 } }, true, false, false) == nil)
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
    local targetBranch = main:match('event == "PLAYER_TARGET_CHANGED" then(.-)\n        return')
    check("a new target only repaints the row",
        targetBranch
        and targetBranch:find("RefreshTargetState", 1, true)
        and not targetBranch:find("SetRaidTarget", 1, true)
        and not targetBranch:find("MarkKillSkull", 1, true))
    local markBody = main:match("function JustLevel%.MarkKillSkull%(watch, step, steps%)(.-)\nfunction JustLevel%.MarkKillSkulls%(%)")
    local setAt = markBody and markBody:find("SetRaidTarget(watch, icon)", 1, true)
    local lockAt = markBody and markBody:find("skullCombatLocked()", 1, true)
    check("highlight and target set the skull from the watcher",
        main:find("function JustLevel.MarkKillSkulls()", 1, true)
        and main:find('JustLevel.MarkKillSkull("mouseover"', 1, true)
        and main:find('JustLevel.MarkKillSkull("target"', 1, true)
        and setAt
        and main:find("JustLevel.MarkKillSkulls()", 1, true))
    check("the skull call waits until combat lockdown ends",
        lockAt and setAt and lockAt < setAt
        and markBody:find("skullWatch.pending = true", 1, true)
        and markBody:find("skullWatch.pending = true", 1, true) < setAt)
    local regen = main:match('event == "PLAYER_REGEN_ENABLED" then(.-)\n        return')
    check("leaving combat applies a skull that combat blocked",
        regen and regen:find("skullWatch.pending", 1, true) and regen:find("MarkKillSkulls()", 1, true))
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
