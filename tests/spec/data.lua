-- Quest data, Questie lookups, and dungeon path pickups.

dofile("JustLevelFlights.lua")
dofile("JustLevelTravel.lua")
dofile("JustLevelHearth.lua")
-- Pass the addon table so JustLevelData can store GetLibQuestieDB(6) on ns.
local ns = {}
assert(loadfile("JustLevelData.lua"))("JustLevel", ns)
-- Other specs that stub QuestieDB after this load (quest_pane) share this table.
JustLevelNS = ns

local function checkPlaceOf()
    JustLevelData.Invalidate()
    ns.LibQuestieDB = {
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
    ns.LibQuestieDB.Npc.spawns = function()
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
    ns.LibQuestieDB = nil
    ShortestPathForever = nil
end
checkPlaceOf()

do
    JustLevelData.Invalidate()
    local lookups = {}
    ns.LibQuestieDB = {
        Npc = {
            IdsByName = function(name)
                lookups[#lookups + 1] = name
                if name == "Savannah Matriarch" then
                    return { 3416 }
                end
                if name == "Savannah Patriarch" then
                    return { 3241 }
                end
                return nil
            end,
        },
    }
    check("NpcIdByName finds a singular slain name", JustLevelData.NpcIdByName("Savannah Patriarch") == 3241)
    for i = #lookups, 1, -1 do
        lookups[i] = nil
    end
    check("NpcIdByName strips a plural slain name", JustLevelData.NpcIdByName("Savannah Matriarchs") == 3416)
    check("NpcIdByName tried the plural then the singular",
        lookups[1] == "Savannah Matriarchs" and lookups[2] == "Savannah Matriarch")
    check("NpcIdByName misses an unknown mob", JustLevelData.NpcIdByName("No Such Lion") == nil)
    ns.LibQuestieDB = nil
    JustLevelData.Invalidate()
end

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

    quests[3962] = {
        { text = "Blazerunner slain: 1/1", type = "monster", numFulfilled = 1, numRequired = 1, finished = true },
        { text = "Golden Flame: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
    }
    local instructed = {
        { questId = 3962, kind = "kill", detail = "Use the totem on Blazerunner.", instruction = true, keepDetail = true },
        { questId = 3962, kind = "object", detail = "Loot the Ornate Chest.", instruction = true, keepDetail = true },
    }
    sync(instructed)
    check("a guide instruction survives quest log progress",
        instructed[1].detail == "Use the totem on Blazerunner." and instructed[1].objectiveDone
        and instructed[2].detail == "Loot the Ornate Chest." and instructed[2].progress)
    quests[3962] = nil

    -- Loot / BAG_UPDATE always SyncProgress. Guide wording → log wording with
    -- the same counts must refresh the card text without a green flash.
    quests[41] = {
        { text = "Boar Meat: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
    }
    local sameCount = {
        { questId = 41, kind = "item", detail = "Collect Boar Meat", progress = { cur = 5, max = 6 } },
    }
    changed, finished, completed = sync(sameCount)
    check("same counts reformat the detail without a green flash",
        type(changed) == "table" and not changed[1]
        and sameCount[1].detail == "5/6 Boar Meat"
        and not finished and not (completed and completed[1]))
    changed, finished, completed = sync(sameCount)
    check("a second same-count sync stays quiet", not changed and not finished)

    -- Stale 0 numFulfilled while the objective line still says 5/6 (loot /
    -- bag sync before the log settles) must not wipe the card.
    quests[42] = {
        { text = "Boar Meat: 5/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
    }
    local staleZero = {
        { questId = 42, kind = "item", detail = "5/6 Boar Meat", progress = { cur = 5, max = 6 } },
    }
    changed, finished, completed = sync(staleZero)
    check("a stale zero fulfilled count does not wipe progress",
        staleZero[1].progress.cur == 5 and staleZero[1].detail == "5/6 Boar Meat"
        and not finished and not (completed and completed[1]))

    -- Both the count and the line briefly say 0/6; keep the painted 5/6.
    quests[42] = {
        { text = "Boar Meat: 0/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
    }
    changed, finished, completed = sync(staleZero)
    check("a brief 0/N republish does not wipe progress",
        staleZero[1].progress.cur == 5 and staleZero[1].detail == "5/6 Boar Meat"
        and not finished and not (completed and completed[1]))

    -- BAG_UPDATE sync is for pre-accept reagents only; leave logged cards alone
    -- even when the client would advance the count.
    local bagLog = {
        { questID = 42, isHeader = false, isComplete = false },
    }
    C_QuestLog.GetNumQuestLogEntries = function()
        return #bagLog
    end
    C_QuestLog.GetInfo = function(i)
        return bagLog[i]
    end
    quests[42] = {
        { text = "Boar Meat: 6/6", type = "item", numFulfilled = 6, numRequired = 6, finished = true },
    }
    changed, finished, completed = JustLevelData.SyncProgress(staleZero, { unloggedOnly = true })
    check("bag sync leaves logged quest progress alone",
        staleZero[1].progress.cur == 5 and staleZero[1].detail == "5/6 Boar Meat"
        and not changed and not finished)
    changed, finished, completed = sync(staleZero)
    check("a full sync still advances a logged quest",
        finished and completed and completed[1]
        and staleZero[1].progress.cur == 6 and staleZero[1].detail == "6/6 Boar Meat")
    C_QuestLog.GetNumQuestLogEntries = nil
    C_QuestLog.GetInfo = nil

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
    check("only the finished objective blinks green", changed and changed[1] and not changed[2]
        and both[1].objectiveDone and not both[2].objectiveDone)
    check("a partial objective finish does not slide the card", not (completed and completed[1]) and not (completed and completed[2]))
    check("a partial objective finish does not rebuild the pane", not finished)
    check("the open objective keeps its count", both[1].detail == "6/6 Boar Meat" and both[2].progress.cur == 1 and both[2].detail == "1/4 Wolf Meat")
    check("both cards learn the full quest log", both[1].questObjectives and #both[1].questObjectives == 2
        and both[1].questObjectives[1].detail == "6/6 Boar Meat"
        and both[1].questObjectives[2].detail == "1/4 Wolf Meat"
        and both[2].questObjectives == both[1].questObjectives)

    quests[451] = {
        { text = "Lake Skullker Moss: 0/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
        { text = "Lake Creeper Moss: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
        { text = "Hardened Tumor: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
    }
    local moss = {
        {
            questId = 451,
            kind = "item",
            detail = "Collect samples",
            progress = { cur = 4, max = 6 },
            collectItemName = "Lake Creeper Moss",
        },
        {
            questId = 451,
            kind = "item",
            detail = "Collect samples",
            progress = { cur = 4, max = 6 },
            collectItemName = "Lake Skullker Moss",
        },
    }
    changed, finished, completed = sync(moss)
    check("a Creeper collect keeps its own Quest Pane count",
        moss[1].progress.cur == 5 and moss[1].progress.max == 6
        and moss[1].detail == "5/6 Lake Creeper Moss")
    check("a Skullker collect keeps its own Quest Pane count",
        moss[2].progress.cur == 0 and moss[2].progress.max == 6
        and moss[2].detail == "0/6 Lake Skullker Moss")
    check("two moss collects do not share a stale 4/6",
        moss[1].progress.cur ~= 4 and moss[2].progress.cur ~= 4)

    quests[30] = {
        { text = "Boar Meat: 6/6", type = "item", numFulfilled = 6, numRequired = 6, finished = true },
        { text = "Wolf Meat: 4/4", type = "item", numFulfilled = 4, numRequired = 4, finished = true },
    }
    both[2].progress = { cur = 3, max = 4 }
    both[2].detail = "3/4 Wolf Meat"
    changed, finished, completed = sync(both)
    check("finishing the last objective slides every card of the quest", finished and completed and completed[1] and completed[2]
        and both[2].objectiveDone and both[2].progress.cur == 4)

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

    -- Multi-line card: a brief 0/N republish must keep sibling counts.
    quests[31] = {
        { text = "Skeletal Raider slain: 0/15", type = "monster", numFulfilled = 0, numRequired = 15, finished = false },
        { text = "Skeletal Healer slain: 0/3", type = "monster", numFulfilled = 0, numRequired = 3, finished = false },
        { text = "Skeletal Warder slain: 0/3", type = "monster", numFulfilled = 0, numRequired = 3, finished = false },
    }
    changed, finished, completed = sync(camp)
    check("a brief multi-line 0/N republish keeps sibling counts",
        camp[1].questObjectives[2].detail == "1/3 Skeletal Healer"
        and camp[1].questObjectives[1].detail == "0/15 Skeletal Raider"
        and camp[1].detail == "0/15 Skeletal Raider"
        and not finished)

    -- Wolves at Our Heels: finishing Starving (11/12 → 12/12) while Rabid is
    -- still open must refresh the multi-objective card, not wait on a score.
    quests[226] = {
        { text = "Starving Dire Wolf slain: 11/12", type = "monster", numFulfilled = 11, numRequired = 12, finished = false },
        { text = "Rabid Dire Wolf slain: 6/8", type = "monster", numFulfilled = 6, numRequired = 8, finished = false },
    }
    local wolves = {
        {
            questId = 226,
            kind = "kill",
            detail = "11/12 Starving Dire Wolf",
            progress = { cur = 11, max = 12 },
            questObjectives = {
                { detail = "11/12 Starving Dire Wolf", finished = false },
                { detail = "6/8 Rabid Dire Wolf", finished = false },
            },
        },
    }
    quests[226][1].numFulfilled = 12
    quests[226][1].text = "Starving Dire Wolf slain: 12/12"
    quests[226][1].finished = true
    changed, finished, completed = sync(wolves)
    check("finishing one wolves objective updates the card", changed and changed[1]
        and wolves[1].questObjectives[1].detail == "12/12 Starving Dire Wolf"
        and wolves[1].questObjectives[1].finished
        and wolves[1].questObjectives[2].detail == "6/8 Rabid Dire Wolf"
        and wolves[1].detail == "12/12 Starving Dire Wolf"
        and wolves[1].progress.cur == 12)
    check("finishing one wolves objective keeps the multi-line card open", not finished and not wolves[1].objectiveDone)
    check("finishing one wolves objective does not slide the card", not (completed and completed[1]))

    -- Raptor Mastery: tracker Ready for turn-in while GetQuestObjectives is
    -- still one short and finished=false. Pane must flip without a full score.
    quests[194] = {
        { text = "Stranglethorn Raptor slain: 9/10", type = "monster", numFulfilled = 9, numRequired = 10, finished = false },
    }
    complete[194] = true
    local raptor = {
        { questId = 194, kind = "kill", detail = "9/10 Stranglethorn Raptor", progress = { cur = 9, max = 10 } },
    }
    changed, finished, completed = sync(raptor)
    check("ready-for-turn-in fills a stale kill count", finished and completed and completed[1]
        and raptor[1].objectiveDone
        and raptor[1].progress.cur == 10
        and raptor[1].detail == "10/10 Stranglethorn Raptor")

    complete[194] = nil
    local readyOnly = {}
    C_QuestLog.ReadyForTurnIn = function(id)
        return readyOnly[id] and true or false
    end
    quests[194] = {
        { text = "Stranglethorn Raptor slain: 9/10", type = "monster", numFulfilled = 9, numRequired = 10, finished = false },
    }
    local raptorReady = {
        { questId = 194, kind = "kill", detail = "8/10 Stranglethorn Raptor", progress = { cur = 8, max = 10 } },
    }
    changed, finished, completed = sync(raptorReady)
    check("ReadyForTurnIn alone does not finish a short count", not finished and not raptorReady[1].objectiveDone
        and raptorReady[1].progress.cur == 9)
    readyOnly[194] = true
    changed, finished, completed = sync(raptorReady)
    check("ReadyForTurnIn finishes when the tracker is ready", finished and completed and completed[1]
        and raptorReady[1].objectiveDone
        and raptorReady[1].progress.cur == 10
        and raptorReady[1].detail == "10/10 Stranglethorn Raptor")

    readyOnly[194] = nil
    C_QuestLog.IsComplete = function()
        return false
    end
    C_QuestLog.ReadyForTurnIn = nil
    local logRows = {
        { questID = 194, isHeader = false, isComplete = 1 },
    }
    C_QuestLog.GetNumQuestLogEntries = function()
        return #logRows
    end
    C_QuestLog.GetInfo = function(i)
        return logRows[i]
    end
    quests[194] = {
        { text = "Stranglethorn Raptor slain: 9/10", type = "monster", numFulfilled = 9, numRequired = 10, finished = false },
    }
    local raptorLog = {
        { questId = 194, kind = "kill", detail = "9/10 Stranglethorn Raptor", progress = { cur = 9, max = 10 } },
    }
    changed, finished, completed = sync(raptorLog)
    check("log isComplete finishes before objective counts catch up", finished and completed and completed[1]
        and raptorLog[1].objectiveDone
        and raptorLog[1].progress.cur == 10
        and raptorLog[1].detail == "10/10 Stranglethorn Raptor")

    -- Cleansing of the Infected: last kill publishes finished=true / 20/20
    -- before Ready for turn-in. Must slide now (not leave objectiveDone without
    -- syncFinished until a ready tick that wasComplete then skipped).
    C_QuestLog.GetNumQuestLogEntries = nil
    C_QuestLog.GetInfo = nil
    C_QuestLog.IsComplete = function(id)
        return complete[id] and true or false
    end
    complete[2138] = nil
    quests[2138] = {
        { text = "Rabid Thistle Bear slain: 20/20", type = "monster", numFulfilled = 20, numRequired = 20, finished = true },
    }
    local cleansing = {
        { questId = 2138, kind = "kill", detail = "19/20 Rabid Thistle Bear", progress = { cur = 19, max = 20 } },
    }
    changed, finished, completed = sync(cleansing)
    check("the last kill finishes the card before Ready for turn-in", finished and completed and completed[1]
        and cleansing[1].objectiveDone and cleansing[1].readySequence
        and cleansing[1].progress.cur == 20
        and cleansing[1].detail == "20/20 Rabid Thistle Bear")
    changed, finished, completed = sync(cleansing)
    check("a second sync does not replay the ready sequence", not finished and not (completed and completed[1]))

    -- Dedicated stop already objectiveDone from an earlier tick (no readySequence).
    -- Ready for turn-in must still fade/slide once.
    complete[2140] = true
    quests[2140] = {
        { text = "Foo slain: 9/10", type = "monster", numFulfilled = 9, numRequired = 10, finished = false },
    }
    local pendingReady = {
        { questId = 2140, kind = "kill", detail = "9/10 Foo", progress = { cur = 9, max = 10 }, objectiveDone = true },
    }
    changed, finished, completed = sync(pendingReady)
    check("ready slides a step that finished before the ready tick", finished and completed and completed[1]
        and pendingReady[1].readySequence
        and pendingReady[1].progress.cur == 10
        and pendingReady[1].detail == "10/10 Foo")
    changed, finished, completed = sync(pendingReady)
    check("ready sequence does not repeat after it has run", not finished and not (completed and completed[1]))
    complete[2140] = nil

    -- Quest already turned in while the pane still shows a stale 19/20 kill.
    complete[2138] = nil
    local previousFlagged = C_QuestLog.IsQuestFlaggedCompleted
    C_QuestLog.IsQuestFlaggedCompleted = function(id)
        return id == 2138
    end
    JustLevelGuides.ForgetQuestCache()
    quests[2138] = {
        { text = "Rabid Thistle Bear slain: 19/20", type = "monster", numFulfilled = 19, numRequired = 20, finished = false },
    }
    local turnedIn = {
        { questId = 2138, kind = "kill", detail = "19/20 Rabid Thistle Bear", progress = { cur = 19, max = 20 }, inLog = true },
    }
    changed, finished, completed = sync(turnedIn)
    check("a turned-in quest finishes a stuck last objective", finished and completed and completed[1]
        and turnedIn[1].objectiveDone and turnedIn[1].readySequence
        and turnedIn[1].progress.cur == 20
        and turnedIn[1].detail == "20/20 Rabid Thistle Bear")
    C_QuestLog.IsQuestFlaggedCompleted = previousFlagged
    JustLevelGuides.ForgetQuestCache()

    quests[195] = {
        { text = "Lashtail Raptor slain: 10/10", type = "monster", numFulfilled = 10, numRequired = 10, finished = true },
    }
    quests[568] = {
        { text = "Lashtail Raptor slain: 10/15", type = "monster", numFulfilled = 10, numRequired = 15, finished = false },
    }
    complete[195] = true
    local sharedLashtail = {
        {
            questId = 195,
            kind = "kill",
            detail = "10/10 Lashtail Raptor",
            progress = { cur = 10, max = 10 },
            sharedMobQuests = { 568 },
            targets = { { name = "Lashtail Raptor", npcId = 686 } },
        },
    }
    changed, finished, completed = sync(sharedLashtail)
    check("a ready keeper quest keeps a shared kill short for the other quest",
        not finished and not sharedLashtail[1].objectiveDone and not (completed and completed[1]))
    complete[195] = nil

    C_QuestLog = previous
end
checkSyncProgress()

function checkSharedMobRouteProbe()
    local lashtailId = 686
    local savedQuestKillNpcIds = JustLevelData.QuestKillNpcIds
    JustLevelData.QuestKillNpcIds = function(questId)
        questId = tonumber(questId)
        if questId == 195 or questId == 568 then
            return { [lashtailId] = true }
        end
        return savedQuestKillNpcIds(questId)
    end
    local function spot(id, kind, x)
        return { questId = id, key = id .. ":" .. kind, kind = kind, map = 1, x = x, y = 0 }
    end
    local here = { map = 1, x = 0, y = 0 }
    local function indexOf(path, id, kind)
        for i = 1, #(path or {}) do
            if path[i].questId == id and path[i].kind == kind then
                return i
            end
        end
        return nil
    end
    local masteryReady = {
        questId = 195,
        inLog = true,
        ready = true,
        turnin = spot(195, "turnin", 5),
    }
    local defenseShort = {
        questId = 568,
        inLog = true,
        objectives = { {
            questId = 568,
            kind = "kill",
            map = 1,
            x = 0.1,
            y = 0,
            progress = { cur = 10, max = 15 },
            targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
        } },
        turnin = spot(568, "turnin", 0),
    }
    local lashtailPath, _ = JustLevelFilter.PlanRoute({ masteryReady, defenseShort }, here, alongX, "xpTravel")
    local kill568At = indexOf(lashtailPath, 568, "kill")
    local turn195At = indexOf(lashtailPath, 195, "turnin")
    check("with questie ids the finished path still includes the ready turn-in",
        turn195At ~= nil and indexOf(lashtailPath, 568, "turnin") ~= nil)
    check("xpTravel farms before a farther ready turn-in while 568 is still short",
        kill568At and turn195At and kill568At < turn195At)
    local travelPath, _ = JustLevelFilter.PlanRoute({ masteryReady, defenseShort }, here, alongX)
    local kill568Travel = indexOf(travelPath, 568, "kill")
    local turn195Travel = indexOf(travelPath, 195, "turnin")
    check("travel time farms before a farther ready turn-in while 568 is still short",
        kill568Travel and turn195Travel and kill568Travel < turn195Travel)
    local closerReady = {
        questId = 195,
        inLog = true,
        ready = true,
        turnin = spot(195, "turnin", 0.02),
    }
    local fartherFarm = {
        questId = 568,
        inLog = true,
        objectives = { {
            questId = 568,
            kind = "kill",
            map = 1,
            x = 0.5,
            y = 0,
            progress = { cur = 10, max = 15 },
            targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
        } },
        turnin = spot(568, "turnin", 0),
    }
    local closerPath, _ = JustLevelFilter.PlanRoute({ closerReady, fartherFarm }, here, alongX, "nearest")
    local closeTurn = indexOf(closerPath, 195, "turnin")
    local farKill = indexOf(closerPath, 568, "kill")
    check("a closer ready turn-in may lead the remaining shared farm",
        closeTurn and farKill and closeTurn < farKill)
    local defenseDone = {
        questId = 568,
        inLog = true,
        ready = true,
        turnin = spot(568, "turnin", 0),
    }
    local farmDonePath, _ = JustLevelFilter.PlanRoute({ masteryReady, defenseDone }, here, alongX, "xpTravel")
    check("a ready turn-in is not held after the shared farm is finished",
        indexOf(farmDonePath, 568, "kill") == nil
        and indexOf(farmDonePath, 195, "turnin") ~= nil
        and indexOf(farmDonePath, 568, "turnin") ~= nil)
    local function campStep(id, kind, x, cur, max)
        return {
            questId = id,
            kind = kind,
            inLog = true,
            map = 1,
            x = x,
            y = 0,
            progress = { cur = cur, max = max },
            targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
        }
    end
    local unready195 = {
        questId = 195,
        inLog = true,
        objectives = { campStep(195, "kill", 0.5, 5, 10) },
        turnin = spot(195, "turnin", 0),
    }
    local unready568 = {
        questId = 568,
        inLog = true,
        objectives = { campStep(568, "kill", 0.5, 10, 15) },
        turnin = spot(568, "turnin", 0),
    }
    local function farmBeforeUnreadyTurnins(path)
        local killAt = indexOf(path, 195, "kill")
        local turn568 = indexOf(path, 568, "turnin")
        local turn195 = indexOf(path, 195, "turnin")
        return killAt and turn568 and turn195 and killAt < turn568 and killAt < turn195
            and indexOf(path, 568, "kill") == nil
    end
    local xpBoth, _ = JustLevelFilter.PlanRoute({ unready195, unready568 }, here, alongX, "xpTravel")
    check("xpTravel farms before unready closer turn-ins when both quests share the mob",
        farmBeforeUnreadyTurnins(xpBoth))
    local travelBoth, _ = JustLevelFilter.PlanRoute({ unready195, unready568 }, here, alongX)
    check("travel time farms before unready closer turn-ins when both quests share the mob",
        farmBeforeUnreadyTurnins(travelBoth))
    local nearBoth, _ = JustLevelFilter.PlanRoute({ unready195, unready568 }, here, alongX, "nearest")
    check("nearest farms before unready closer turn-ins when both quests share the mob",
        farmBeforeUnreadyTurnins(nearBoth))
    local item568 = {
        questId = 568,
        inLog = true,
        objectives = { campStep(568, "item", 0.5, 2, 5) },
        turnin = spot(568, "turnin", 0),
    }
    local mixedPath, _ = JustLevelFilter.PlanRoute({ unready195, item568 }, here, alongX)
    check("kill and collect fold farms before unready turn-ins at the camp",
        farmBeforeUnreadyTurnins(mixedPath))
    local ttsPath = JustLevelFilter.PlanRoute({ masteryReady, defenseShort }, here, alongX)
    check("travel time saver plan route returns for ready and short shared quests",
        type(ttsPath) == "table" and #ttsPath >= 2)
    JustLevelData.QuestKillNpcIds = savedQuestKillNpcIds
end
checkSharedMobRouteProbe()

function checkBagItemProgress()
    local previousLog = C_QuestLog
    local previousCount = GetItemCount
    local previousCItem = C_Item
    local previousLib = ns.LibQuestieDB
    local bags = {
        [12207] = 12,
        [7974] = 4,
        [8932] = 20,
    }
    local names = {
        [12207] = "Giant Egg",
        [7974] = "Zesty Clam Meat",
        [8932] = "Alterac Swiss",
    }
    -- Forever exposes C_Item.GetItemCount; the global GetItemCount is absent.
    GetItemCount = nil
    C_Item = {
        GetItemCount = function(id)
            return bags[id] or 0
        end,
        GetItemIconByID = function(id)
            return "icon:" .. tostring(id)
        end,
    }
    ns.LibQuestieDB = {
        Item = {
            name = function(id)
                return names[id]
            end,
        },
        Quest = {
            objectives = function(id)
                if id == 6610 then
                    return {
                        {},
                        {},
                        { { 12207 }, { 7974 }, { 8932 } },
                    }
                end
                return nil
            end,
        },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 6610 then
                return {
                    { text = "Giant Egg: 0/12", type = "item", numFulfilled = 0, numRequired = 12, finished = false },
                    { text = "Zesty Clam Meat: 0/10", type = "item", numFulfilled = 0, numRequired = 10, finished = false },
                    { text = "Alterac Swiss: 0/20", type = "item", numFulfilled = 0, numRequired = 20, finished = false },
                }
            end
            return nil
        end,
        IsOnQuest = function()
            return false
        end,
    }

    check("ItemCount prefers C_Item when the global is missing", JustLevelFilter.ItemCount(12207) == 12
        and JustLevelFilter.ItemCount(7974) == 4
        and JustLevelFilter.ItemIcon(8932) == "icon:8932")
    check("UsableItemIcon rejects a zero file id", not JustLevelFilter.UsableItemIcon(0)
        and not JustLevelFilter.UsableItemIcon("")
        and JustLevelFilter.UsableItemIcon(134400)
        and JustLevelFilter.UsableItemIcon("Interface\\Icons\\INV_Misc_QuestionMark"))
    do
        local previousGetItemIcon = GetItemIcon
        C_Item.GetItemIconByID = function()
            return 0
        end
        GetItemIcon = function(id)
            return "fallback:" .. tostring(id)
        end
        check("ItemIcon skips a zero C_Item file id and uses GetItemIcon",
            JustLevelFilter.ItemIcon(5059) == "fallback:5059")
        GetItemIcon = previousGetItemIcon
        C_Item.GetItemIconByID = function(id)
            return "icon:" .. tostring(id)
        end
    end

    local lines = JustLevelData.QuestObjectiveLines(6610)
    check("pre-accept Clamlette lines use bag counts", lines
        and #lines == 3
        and lines[1].detail == "12/12 Giant Egg"
        and lines[1].finished
        and lines[2].detail == "4/10 Zesty Clam Meat"
        and not lines[2].finished
        and lines[3].detail == "20/20 Alterac Swiss"
        and lines[3].finished)
    check("pre-accept Clamlette lines keep item ids for icons", lines
        and lines[1].itemId == 12207
        and lines[2].itemId == 7974
        and lines[3].itemId == 8932)

    local talk = {
        {
            questId = 6610,
            kind = "talk",
            detail = "Complete Clamlette Surprise with Dirge Quikcleave here in Gadgetzan to go from 225 - 300 Cooking",
            title = "Clamlette Surprise",
        },
    }
    local changed, finished, completed = JustLevelData.SyncProgress(talk)
    check("bag sync updates the talk card objectives", talk[1].questObjectives
        and talk[1].questObjectives[1].detail == "12/12 Giant Egg"
        and talk[1].questObjectives[2].detail == "4/10 Zesty Clam Meat"
        and talk[1].questObjectives[3].detail == "20/20 Alterac Swiss")
    check("bag sync keeps item ids on objective lines", talk[1].questObjectives
        and talk[1].questObjectives[1].itemId == 12207
        and talk[1].questObjectives[2].itemId == 7974
        and talk[1].questObjectives[3].itemId == 8932)
    check("partial bag reagents do not finish the talk card", not finished and not (completed and completed[1])
        and not talk[1].objectiveDone)
    check("bag sync keeps the talk sentence", talk[1].detail:find("Complete Clamlette Surprise", 1, true) ~= nil)

    bags[7974] = 10
    changed, finished, completed = JustLevelData.SyncProgress(talk)
    check("more bag reagents refresh the open line", changed and changed[1]
        and talk[1].questObjectives[2].detail == "10/10 Zesty Clam Meat"
        and talk[1].questObjectives[2].finished)
    check("full bag reagents still leave the talk card open before accept", not finished and not talk[1].objectiveDone)

    C_QuestLog.IsOnQuest = function()
        return true
    end
    C_QuestLog.GetQuestObjectives = function(id)
        if id == 6610 then
            return {
                { text = "Giant Egg: 0/12", type = "item", numFulfilled = 0, numRequired = 12, finished = false },
                { text = "Zesty Clam Meat: 0/10", type = "item", numFulfilled = 0, numRequired = 10, finished = false },
                { text = "Alterac Swiss: 0/20", type = "item", numFulfilled = 0, numRequired = 20, finished = false },
            }
        end
        return nil
    end
    local held = JustLevelData.QuestObjectiveLines(6610)
    check("an accepted quest keeps client counts over bags", held
        and held[1].detail == "0/12 Giant Egg"
        and held[2].detail == "0/10 Zesty Clam Meat"
        and held[3].detail == "0/20 Alterac Swiss")

    C_QuestLog = previousLog
    GetItemCount = previousCount
    C_Item = previousCItem
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkBagItemProgress()

function checkTargetPaneItems()
    local previousLog = C_QuestLog
    local previousCount = GetItemCount
    local previousCItem = C_Item
    local previousLib = ns.LibQuestieDB
    local bags = {
        [4234] = 1,
        [858] = 7,
        [15848] = 1,
        [15849] = 7,
        [12350] = 1,
        [12349] = 0,
    }
    local names = {
        [4234] = "Aged Kodo Hide",
        [858] = "Scorpashi Venom",
        [15848] = "Crate of Ghost Magnets",
        [15849] = "Ghost-o-plasm",
        [12350] = "Empty Sampling Tube",
        [12349] = "Cliffspring River Sample",
    }
    local sourceItems = {
        [6134] = 15848,
        [4762] = 12350,
    }
    GetItemCount = nil
    C_Item = {
        GetItemCount = function(id)
            return bags[id] or 0
        end,
        GetItemIconByID = function(id)
            return "icon:" .. tostring(id)
        end,
    }
    ns.LibQuestieDB = {
        Item = {
            name = function(id)
                return names[id]
            end,
        },
        Quest = {
            objectives = function(id)
                if id == 5501 then
                    return {
                        {},
                        {},
                        { { 4234 } },
                    }
                end
                if id == 1438 then
                    return {
                        {},
                        {},
                        { { 858 }, { 4234 } },
                    }
                end
                if id == 6134 then
                    return {
                        {},
                        {},
                        { { 15849 } },
                    }
                end
                if id == 4762 then
                    return {
                        {},
                        {},
                        { { 12349 } },
                    }
                end
                return nil
            end,
            sourceItemId = function(id)
                return sourceItems[id]
            end,
        },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 5501 then
                return {
                    { text = "Aged Kodo Hide: 1/3", type = "item", numFulfilled = 1, numRequired = 3, finished = false },
                }
            end
            if id == 1438 then
                return {
                    { text = "Scorpashi Venom: 7/7", type = "item", numFulfilled = 7, numRequired = 7, finished = true },
                    { text = "Aged Kodo Hide: 1/3", type = "item", numFulfilled = 1, numRequired = 3, finished = false },
                }
            end
            if id == 6134 then
                return {
                    { text = "Ghost-o-plasm: 7/8", type = "item", numFulfilled = 7, numRequired = 8, finished = false },
                }
            end
            if id == 4762 then
                return {
                    { text = "Cliffspring River Sample: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
                }
            end
            return nil
        end,
        IsOnQuest = function()
            return true
        end,
    }

    local campStep = {
        questId = 5501,
        kind = "item",
        progress = { cur = 1, max = 3 },
        targets = { { name = "Aged Kodo" } },
    }
    local campIds = JustLevelData.TargetPaneQuestIds({
        { questId = 9, kind = "talk", skipped = true },
        campStep,
    }, {
        inArea = true,
        areaSteps = { campStep },
    })
    check("camp area steps feed TargetPaneQuestIds", #campIds == 1 and campIds[1] == 5501)

    -- Collect objectives (kodo hide) belong under Targets, not Items.
    local items = JustLevelData.TargetPaneItems(campIds)
    check("TargetPaneItems omits collect objectives without a use tool", items and #items == 0)

    local multi = JustLevelData.TargetPaneItems({ 1438 })
    check("finished and open collect objectives stay off the Items list", multi and #multi == 0)
    check("empty quest ids leave the Items list empty", #JustLevelData.TargetPaneItems({}) == 0)

    local frontIds = JustLevelData.TargetPaneQuestIds({
        { questId = 5501, kind = "item", progress = { cur = 1, max = 3 }, targets = { { name = "Aged Kodo" } } },
    }, nil)
    check("TargetStep front feeds TargetPaneQuestIds without a camp", #frontIds == 1 and frontIds[1] == 5501)

    -- The Cliffspring River: Empty Sampling Tube is the use tool; the Sample
    -- collect objective already appears under Targets and must stay off Items.
    local cliffStep = {
        questId = 4762,
        kind = "item",
        detail = "0/1 Cliffspring River Sample",
        progress = { cur = 0, max = 1 },
        targets = { { name = "Cliffspring River Water" } },
        item = { id = 12350, name = "Empty Sampling Tube" },
    }
    local cliffIds = JustLevelData.TargetPaneQuestIds({ cliffStep }, nil)
    check("Cliffspring feeds TargetPaneQuestIds", #cliffIds == 1 and cliffIds[1] == 4762)
    local cliffSteps = JustLevelData.TargetPaneItemSteps({ cliffStep }, nil)
    check("Cliffspring feeds TargetPaneItemSteps", #cliffSteps == 1 and cliffSteps[1] == cliffStep)
    local cliffItems = JustLevelData.TargetPaneItems(cliffIds, cliffSteps)
    check("Cliffspring lists only Empty Sampling Tube under Items", cliffItems
        and #cliffItems == 1
        and cliffItems[1].id == 12350
        and cliffItems[1].name == "Empty Sampling Tube"
        and cliffItems[1].usable
        and cliffItems[1].have == 1
        and not cliffItems[1].need)
    bags[12350] = 0
    local cliffStamped = JustLevelData.TargetPaneItems({ 4762 }, { cliffStep })
    check("Cliffspring lists a stamped tube when bags report empty", cliffStamped
        and #cliffStamped == 1
        and cliffStamped[1].id == 12350
        and cliffStamped[1].usable
        and cliffStamped[1].have == 1)
    bags[12350] = 1

    -- Ghost-o-plasm Round Up: usable crate only; Ghost-o-plasm stays under Targets.
    local magnetsStep = {
        questId = 6134,
        kind = "item",
        detail = "7/8 Ghost-o-plasm",
        progress = { cur = 7, max = 8 },
        targets = { { name = "Centaur Spectre" } },
        item = { id = 15848, name = "Crate of Ghost Magnets" },
    }
    local magnetIds = JustLevelData.TargetPaneQuestIds({ magnetsStep }, {
        inArea = true,
        areaSteps = { magnetsStep },
    })
    check("Ghost Magnets camp feeds TargetPaneQuestIds", #magnetIds == 1 and magnetIds[1] == 6134)
    local magnetSteps = JustLevelData.TargetPaneItemSteps({ magnetsStep }, {
        inArea = true,
        areaSteps = { magnetsStep },
    })
    check("Ghost Magnets camp feeds TargetPaneItemSteps", #magnetSteps == 1 and magnetSteps[1] == magnetsStep)
    local magnets = JustLevelData.TargetPaneItems(magnetIds, magnetSteps)
    check("Ghost Magnets lists only the usable crate under Items", magnets
        and #magnets == 1
        and magnets[1].id == 15848
        and magnets[1].name == "Crate of Ghost Magnets"
        and magnets[1].usable
        and magnets[1].have == 1
        and not magnets[1].need)
    local fromSource = JustLevelData.TargetPaneItems({ 6134 })
    check("Ghost Magnets sourceItemId alone still lists the crate", fromSource
        and #fromSource == 1
        and fromSource[1].id == 15848)
    bags[15848] = 0
    -- Quest Pane use button still has step.item while Forever Unique bag count
    -- stays 0 and the special-item API may be quiet — Items must match.
    local stampedCrate = JustLevelData.TargetPaneItems({ 6134 }, { magnetsStep })
    check("Ghost Magnets lists the stamped crate when bags report empty", stampedCrate
        and #stampedCrate == 1
        and stampedCrate[1].id == 15848
        and stampedCrate[1].usable
        and stampedCrate[1].have == 1)
    local noStamp = JustLevelData.TargetPaneItems({ 6134 }, {
        {
            questId = 6134,
            kind = "item",
            detail = "7/8 Ghost-o-plasm",
            progress = { cur = 7, max = 8 },
            targets = { { name = "Centaur Spectre" } },
        },
    })
    check("Ghost Magnets sourceItemId alone still needs bags when empty", noStamp and #noStamp == 0)

    -- The Binding: kill-only objective with a quest-log special item. Forever
    -- can report bag count 0 while GetQuestLogSpecialItemInfo still returns a
    -- link (Bloodstone Choker beside the Quest Pane).
    names[6928] = "Bloodstone Choker"
    bags[6928] = 0
    sourceItems[1689] = 6928
    C_QuestLog.GetQuestObjectives = function(id)
        if id == 5501 then
            return {
                { text = "Aged Kodo Hide: 1/3", type = "item", numFulfilled = 1, numRequired = 3, finished = false },
            }
        end
        if id == 1438 then
            return {
                { text = "Scorpashi Venom: 7/7", type = "item", numFulfilled = 7, numRequired = 7, finished = true },
                { text = "Aged Kodo Hide: 1/3", type = "item", numFulfilled = 1, numRequired = 3, finished = false },
            }
        end
        if id == 6134 then
            return {
                { text = "Ghost-o-plasm: 7/8", type = "item", numFulfilled = 7, numRequired = 8, finished = false },
            }
        end
        if id == 1689 then
            return {
                { text = "Summoned Voidwalker slain: 0/1", type = "monster", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end
        if id == 4762 then
            return {
                { text = "Cliffspring River Sample: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end
        return nil
    end
    local bindingStep = {
        questId = 1689,
        kind = "kill",
        detail = "0/1 Summoned Voidwalker",
        progress = { cur = 0, max = 1 },
        targets = { { name = "Summoned Voidwalker", npcId = 5676 } },
        item = {
            id = 6928,
            name = "Bloodstone Choker",
            link = "|cffffffff|Hitem:6928::::::::10:::::::|h[Bloodstone Choker]|h|r",
        },
    }
    local bindingIds = JustLevelData.TargetPaneQuestIds({ bindingStep }, nil)
    check("Binding kill feeds TargetPaneQuestIds", #bindingIds == 1 and bindingIds[1] == 1689)
    local bindingSteps = JustLevelData.TargetPaneItemSteps({ bindingStep }, nil)
    check("Binding kill feeds TargetPaneItemSteps", #bindingSteps == 1 and bindingSteps[1] == bindingStep)
    local bindingItems = JustLevelData.TargetPaneItems(bindingIds, bindingSteps)
    check("Binding lists Bloodstone Choker under Items with zero bag count", bindingItems
        and #bindingItems == 1
        and bindingItems[1].id == 6928
        and bindingItems[1].name == "Bloodstone Choker"
        and bindingItems[1].usable
        and bindingItems[1].have == 1
        and not bindingItems[1].need)
    local bindingNoLink = {
        questId = 1689,
        kind = "kill",
        item = { id = 6928, name = "Bloodstone Choker" },
    }
    -- A live step.item is the Quest Pane use-button signal; Items matches even
    -- when Forever leaves Unique bag count at 0 without a special-item link.
    local bindingStamped = JustLevelData.TargetPaneItems({ 1689 }, { bindingNoLink })
    check("Binding lists a stamped choker when bags report empty", bindingStamped
        and #bindingStamped == 1
        and bindingStamped[1].id == 6928
        and bindingStamped[1].usable
        and bindingStamped[1].have == 1)
    bags[6928] = 1
    local bindingFromBags = JustLevelData.TargetPaneItems({ 1689 }, {
        { questId = 1689, kind = "kill" },
    })
    check("Binding lists the choker from bags without a step.item stamp", bindingFromBags
        and #bindingFromBags == 1
        and bindingFromBags[1].id == 6928
        and bindingFromBags[1].have == 1)

    -- Egg Hunt: Digging Claw is the Unique collect-object tool. Silithid Eggs
    -- are the collect objective and stay off Items.
    names[5059] = "Digging Claw"
    names[5058] = "Silithid Egg"
    bags[5059] = 0
    bags[5058] = 5
    sourceItems[868] = 5059
    C_QuestLog.GetQuestObjectives = function(id)
        if id == 868 then
            return {
                { text = "Silithid Egg: 5/12", type = "item", numFulfilled = 5, numRequired = 12, finished = false },
            }
        end
        if id == 6134 then
            return {
                { text = "Ghost-o-plasm: 7/8", type = "item", numFulfilled = 7, numRequired = 8, finished = false },
            }
        end
        return nil
    end
    ns.LibQuestieDB.Quest.objectives = function(id)
        if id == 868 then
            return {
                {},
                { { 3685 } },
                { { 5058 } },
            }
        end
        if id == 6134 then
            return {
                {},
                {},
                { { 15849 } },
            }
        end
        if id == 5501 then
            return {
                {},
                {},
                { { 4234 } },
            }
        end
        return nil
    end
    local eggStep = {
        questId = 868,
        kind = "item",
        detail = "5/12 Silithid Egg",
        progress = { cur = 5, max = 12 },
        targets = {},
        item = {
            id = 5059,
            name = "Digging Claw",
            link = "|cffffffff|Hitem:5059::::::::22:::::::|h[Digging Claw]|h|r",
        },
    }
    local eggIds = JustLevelData.TargetPaneQuestIds({ eggStep }, nil)
    check("Egg Hunt feeds TargetPaneQuestIds", #eggIds == 1 and eggIds[1] == 868)
    local eggSteps = JustLevelData.TargetPaneItemSteps({ eggStep }, nil)
    check("Egg Hunt feeds TargetPaneItemSteps", #eggSteps == 1 and eggSteps[1] == eggStep)
    local eggItems = JustLevelData.TargetPaneItems(eggIds, eggSteps)
    check("Egg Hunt lists Digging Claw under Items with zero bag count", eggItems
        and #eggItems == 1
        and eggItems[1].id == 5059
        and eggItems[1].name == "Digging Claw"
        and eggItems[1].usable
        and eggItems[1].have == 1
        and not eggItems[1].need)
    -- Forever can expose Digging Claw as a special-item texture without a
    -- parseable item link (bag count stays 0). attachItem marks held=true.
    local eggHeldOnly = {
        questId = 868,
        kind = "item",
        detail = "5/12 Silithid Egg",
        progress = { cur = 5, max = 12 },
        targets = {},
        item = { id = 5059, name = "Digging Claw", held = true },
    }
    local eggHeldItems = JustLevelData.TargetPaneItems({ 868 }, { eggHeldOnly })
    check("Egg Hunt lists Digging Claw from held special item without a link", eggHeldItems
        and #eggHeldItems == 1
        and eggHeldItems[1].id == 5059
        and eggHeldItems[1].name == "Digging Claw"
        and eggHeldItems[1].usable
        and eggHeldItems[1].have == 1)
    local eggStamped = JustLevelData.TargetPaneItems({ 868 }, {
        {
            questId = 868,
            kind = "item",
            item = { id = 5059, name = "Digging Claw" },
        },
    })
    check("Egg Hunt lists a stamped Digging Claw when bags report empty", eggStamped
        and #eggStamped == 1
        and eggStamped[1].id == 5059
        and eggStamped[1].usable
        and eggStamped[1].have == 1)
    bags[5059] = 0
    local eggNoStamp = JustLevelData.TargetPaneItems({ 868 }, {
        {
            questId = 868,
            kind = "item",
            detail = "5/12 Silithid Egg",
            progress = { cur = 5, max = 12 },
            targets = {},
        },
    })
    check("Egg Hunt sourceItemId alone still needs bags when empty", eggNoStamp and #eggNoStamp == 0)

    C_QuestLog = previousLog
    GetItemCount = previousCount
    C_Item = previousCItem
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkTargetPaneItems()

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
    local zoneDb = {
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
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return zoneDb
        end,
    }
    local spawnReads = 0
    ns.LibQuestieDB = {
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
    check("an instance objective without a location is listed after the door",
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
    check("the hall turn-in stays with the other outdoor steps before the door",
        handDoor and indexOf(handed, 96391) < handDoor and indexOf(handed, 222) < handDoor)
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
    check("the hall guide leads to a turn-in once the dungeon quests are done",
        handedOnly[1] and handedOnly[1].kind == "turnin" and at(handedOnly, 96391)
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

    quests[95036] = {
        name = "A Moon-Kissed Blade",
        level = 25,
        zone = 1421,
        objectives = {
            {},
            { { 629065 } },
            { { 267454 }, { 6994 }, { 267361 }, { 272448 } },
        },
    }
    items[6994] = { name = "Whitestone Oak Lumber", npcs = { 641 } }
    items[267361] = { name = "Enchanted Silver Ingot", objects = { 629065 } }
    items[267454] = { name = "Trevan's Weapon Notes" }
    items[272448] = { name = "Purified Kor Gem" }
    npcSpawns[641] = { [1581] = { { 42, 72 } } }
    npcNames[641] = "Goblin Woodcarver"
    local previousDungeonZone = zoneDb.IsDungeonZone
    local previousMap = zoneDb.GetUiMapIdByAreaId
    zoneDb.IsDungeonZone = function(areaId)
        return previousDungeonZone(areaId) or areaId == 209
    end
    zoneDb.GetUiMapIdByAreaId = function(self, id)
        if id == 209 then
            return 1421
        end
        return previousMap(self, id)
    end
    local previousObjectSpawns = ns.LibQuestieDB.Object.spawns
    ns.LibQuestieDB.Object.spawns = function(id)
        if id == 629065 then
            return { [209] = { { 45, 68 } } }
        end
        return previousObjectSpawns(id)
    end
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 95036, isHeader = false, title = "A Moon-Kissed Blade", isComplete = 0, level = 25 }
        end,
    }
    GetNumQuestLeaderBoards = function()
        return 4
    end
    GetQuestLogLeaderBoard = function(i)
        local lines = {
            "Collect the note from Trevan: 0/1",
            "Whitestone Oak Lumber: 0/1",
            "Enchanted Silver Ingot: 0/1",
            "Purified Kor Gem: 0/1",
        }
        return lines[i], "item", false
    end
    IsInInstance = function()
        return false
    end
    JustLevelData.Invalidate()
    local function bladeCards(steps)
        local cards = {}
        for i = 1, #steps do
            if steps[i].questId == 95036 then
                cards[#cards + 1] = steps[i]
            end
        end
        return cards
    end
    local minesBlade = bladeCards(JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10, playerLevel = 25 }))
    check("the deadmines guide lists only the lumber for a moon-kissed blade",
        #minesBlade == 1 and minesBlade[1].detail:find("Whitestone Oak Lumber", 1, true)
        and not minesBlade[1].detail:find("Trevan", 1, true)
        and not minesBlade[1].detail:find("Ingot", 1, true)
        and not minesBlade[1].detail:find("Kor Gem", 1, true)
        and minesBlade[1].keepDetail and minesBlade[1].questObjectives == nil)
    JustLevelData.Invalidate()
    local keepBlade = bladeCards(JustLevelData.Build({ guide = "sfk", levelsBelow = 10, levelsAbove = 10, playerLevel = 25 }))
    check("shadowfang keep lists only the ingot for a moon-kissed blade",
        #keepBlade == 1 and keepBlade[1].detail:find("Enchanted Silver Ingot", 1, true)
        and not keepBlade[1].detail:find("Whitestone", 1, true)
        and not keepBlade[1].detail:find("Kor Gem", 1, true))
    zoneDb.IsDungeonZone = previousDungeonZone
    zoneDb.GetUiMapIdByAreaId = previousMap
    ns.LibQuestieDB.Object.spawns = previousObjectSpawns
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil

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
    ns.LibQuestieDB = nil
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
    ns.LibQuestieDB = {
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
    local open, openMeta = build(34)
    check("scarlet offers brother anton at 34", findStep(open, 6141, "pickup") ~= nil)
    check("scarlet offers the first scarlet path at 34", findStep(open, 261, "pickup") ~= nil)
    check("the letter stays off until the ravagers are turned in", findStep(open, 1052, "pickup") == nil)
    check("a quest above the monastery band stays off", findStep(open, 91053) == nil)
    check("a dungeon guide at the required level has no level warning",
        openMeta and openMeta.levelWarning == nil)
    local early, earlyMeta = build(33)
    check("the scarlet chain still shows below level 34",
        findStep(early, 6141, "pickup") ~= nil and findStep(early, 261, "pickup") ~= nil)
    check("the scarlet guide warns that level 34 is needed",
        earlyMeta and earlyMeta.levelWarning
            == "You need to be level 34 to grab these quests:\n- Brother Anton\n- Down the Scarlet Path")
    check("auto-grab still waits for level 34",
        JustLevelData.AllowAutoGrab(findStep(early, 261, "pickup"), {
            guide = "sm", levelsBelow = 4, levelsAbove = 2, playerLevel = 33,
        }) == false)
    done[261] = true
    local letter = build(34)
    check("the letter is offered once the ravagers are done", findStep(letter, 1052, "pickup") ~= nil)
    check("a finished scarlet path step leaves the guide", findStep(letter, 261) == nil)
    sm.outside = savedOutside
    sm.outsideQuests = savedList
    ns.LibQuestieDB = nil
    Questie = nil
    QuestieLoader = nil
    C_QuestLog = nil
    UnitLevel = nil
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkScarletChain()

-- Standing in Undercity, a later Test of Lore step must not lead the Scarlet
-- Monastery guide while Test of Faith is still open.
function checkScarletLoreChainOrder()
    local saved = {
        lib = ns.LibQuestieDB, questie = Questie, loader = QuestieLoader, log = C_QuestLog,
        level = UnitLevel, faction = UnitFactionGroup, race = UnitRace, class = UnitClass,
        map = C_Map, vector = CreateVector2D, flagged = IsQuestFlaggedCompleted,
    }
    local horde = 178
    local quests = {
        [1149] = { name = "Test of Faith", level = 26, required = 26, next = 1150, zone = 400, starter = 2986 },
        [1150] = { name = "Test of Endurance", level = 30, required = 25, pre = { 1149 }, next = 1151, zone = 400, starter = 2986 },
        [1151] = { name = "Test of Strength", level = 30, required = 25, pre = { 1150 }, next = 1152, zone = 400, starter = 2986 },
        [1152] = { name = "Test of Lore", level = 30, required = 25, pre = { 1151 }, next = 1154, zone = 400, starter = 2986 },
        [1160] = { name = "Test of Lore", level = 36, required = 25, pre = { 1159 }, zone = 796, starter = 4488 },
        [1113] = { name = "Hearts of Zeal", level = 33, required = 30, pre = { 1109 }, zone = 796, starter = 2055 },
    }
    local ids = { 1149, 1150, 1151, 1152, 1160, 1113 }
    local spawns = {
        [2986] = { 400, 54.0, 41.5 },
        [4488] = { 1497, 57.8, 65.4 },
        [2055] = { 1497, 48.8, 69.3 },
    }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [400] = 1441, [796] = 1420, [1497] = 1458 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return ids
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level
            end,
            requiredLevel = function(id)
                return quests[id] and quests[id].required
            end,
            requiredRaces = function()
                return horde
            end,
            zoneOrSort = function(id)
                return quests[id] and quests[id].zone or 0
            end,
            preQuestSingle = function(id)
                return quests[id] and quests[id].pre
            end,
            nextQuestInChain = function(id)
                return quests[id] and quests[id].next
            end,
            startedBy = function(id)
                local row = quests[id]
                return row and { { row.starter } }
            end,
            finishedBy = function(id)
                local row = quests[id]
                return row and { { row.starter } }
            end,
        },
        Npc = {
            name = function(id)
                return spawns[id] and ("npc" .. id)
            end,
            spawns = function(id)
                local s = spawns[id]
                return s and { [s[1]] = { { s[2], s[3] } } }
            end,
            friendlyToFaction = function(id)
                return spawns[id] and "H"
            end,
        },
    }
    Questie = { API = { isReady = true } }
    local done, available = { [1109] = true }, { [1149] = true, [1113] = true, [1160] = true }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = available }
            end
        end,
    }
    IsQuestFlaggedCompleted = function(id)
        return done[id] and true or false
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        GetNumQuestLogEntries = function()
            return 0
        end,
        GetInfo = function()
            return nil
        end,
    }
    UnitLevel = function()
        return 33
    end
    UnitClass = function()
        return "PRIEST", "PRIEST"
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitRace = function()
        return "Troll", "Troll"
    end
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1458
        end,
        GetPlayerMapPosition = function()
            return { x = 0.578, y = 0.654, GetXY = function(self) return self.x, self.y end }
        end,
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.spawnRawMemo = nil
    JustLevelData.Invalidate()
    local steps
    for _ = 1, 12 do
        local meta
        steps, meta = JustLevelData.Build({
            guide = "sm", levelsBelow = 4, levelsAbove = 2, playerLevel = 33,
        })
        if not (meta and (meta.routing or meta.pending)) then
            break
        end
    end
    steps = steps or {}
    check("scarlet monastery keeps a later Test of Lore off while Test of Faith is open",
        findStep(steps, 1160) == nil)
    check("scarlet monastery recommends Test of Faith before the later lore step",
        findStep(steps, 1149, "pickup") ~= nil and (not steps[1] or steps[1].questId ~= 1160))
    check("scarlet monastery does not make a later lore step the current step",
        not steps[1] or steps[1].questId ~= 1160)
    done[1149] = true
    done[1150] = true
    done[1151] = true
    done[1152] = true
    done[1154] = true
    done[6627] = true
    done[1159] = true
    available = { [1160] = true, [1113] = true }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local unlocked
    for _ = 1, 12 do
        local meta
        unlocked, meta = JustLevelData.Build({
            guide = "sm", levelsBelow = 4, levelsAbove = 2, playerLevel = 33,
        })
        if not (meta and (meta.routing or meta.pending)) then
            break
        end
    end
    check("scarlet monastery offers Test of Lore once the previous lore quest is turned in",
        findStep(unlocked or {}, 1160, "pickup") ~= nil)

    ns.LibQuestieDB = saved.lib
    Questie = saved.questie
    QuestieLoader = saved.loader
    C_QuestLog = saved.log
    UnitLevel = saved.level
    UnitFactionGroup = saved.faction
    UnitRace = saved.race
    UnitClass = saved.class
    C_Map = saved.map
    CreateVector2D = saved.vector
    IsQuestFlaggedCompleted = saved.flagged
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkScarletLoreChainOrder()

function checkDungeonClassSteps()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousClass = UnitClass
    local rows = {
        [6141] = { name = "Brother Anton", level = 39, requiredLevel = 34 },
        [1149] = { name = "Test of Faith", level = 30, requiredLevel = 26, races = 178 },
        [96438] = { name = "Battle at the Mannoroc Coven", level = 40, requiredLevel = 35, races = 77 },
        [79946] = { name = "A Brother In Need", level = 40, requiredLevel = 35, races = 77 },
        [5527] = { name = "A Reliquary of Purity", level = 60, requiredLevel = 54 },
        [7631] = { name = "Dreadsteed of Xoroth", level = 60, requiredLevel = 60 },
        [7643] = { name = "Ancient Equine Spirit", level = 60, requiredLevel = 60, races = 77 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 6141, 1149, 96438, 79946, 5527, 7631, 7643 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            requiredRaces = function(id) return field(id, "races") end,
            zoneOrSort = function() return 0 end,
        },
    }
    Questie = nil
    QuestieLoader = nil
    C_QuestLog = {
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    local function build(guide, level, class, faction, race)
        UnitLevel = function()
            return level
        end
        UnitClass = function()
            return class, class
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            return race, race
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        return JustLevelData.Build({ guide = guide, levelsBelow = 10, levelsAbove = 10, playerLevel = level })
    end
    check("a class step is hidden for another class", (function()
        local warrior = build("sm", 40, "WARRIOR", "Alliance", "Human")
        local paladin = build("dire-maul", 60, "PALADIN", "Alliance", "Human")
        return findStep(warrior, 96438) == nil and findStep(warrior, 79946) == nil
            and findStep(paladin, 7631) == nil
    end)())
    check("a class step is shown for its class", (function()
        local paladin = build("sm", 40, "PALADIN", "Alliance", "Human")
        local warlock = build("dire-maul", 60, "WARLOCK", "Alliance", "Human")
        return findStep(paladin, 96438, "pickup") ~= nil and findStep(paladin, 79946, "pickup") ~= nil
            and findStep(warlock, 7631, "pickup") ~= nil
    end)())
    check("a step that is not class-specific stays visible to everyone", (function()
        local warrior = build("sm", 40, "WARRIOR", "Alliance", "Human")
        local paladin = build("dire-maul", 60, "PALADIN", "Alliance", "Human")
        return findStep(warrior, 6141, "pickup") ~= nil and findStep(paladin, 5527, "pickup") ~= nil
    end)())
    check("faction-only dungeon steps still follow the existing faction rules", (function()
        local alliance = build("sm", 40, "WARRIOR", "Alliance", "Human")
        local horde = build("sm", 40, "WARRIOR", "Horde", "Orc")
        return findStep(alliance, 1149) == nil and findStep(horde, 1149, "pickup") ~= nil
    end)())
    check("a paladin charger step stays off a warlock Dire Maul guide",
        findStep(build("dire-maul", 60, "WARLOCK", "Alliance", "Human"), 7643) == nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    UnitClass = previousClass
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkDungeonClassSteps()

function checkDrownedCityRebellion()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local rows = {
        [203] = {
            name = "The Second Rebellion",
            level = 33,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            startedBy = { { 733 } },
            finishedBy = { { 733 } },
        },
        [204] = {
            name = "Bad Medicine",
            level = 34,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            startedBy = { { 733 } },
            finishedBy = { { 733 } },
        },
        [207] = {
            name = "Kurzen's Mystery",
            level = 38,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            preQuestGroup = { 203, 204 },
            startedBy = { { 739 } },
            finishedBy = { { 739 } },
        },
        [205] = {
            name = "Troll Witchery",
            level = 40,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            preQuestSingle = { 207 },
            startedBy = { { 739 } },
            finishedBy = { { 739 } },
        },
        [95786] = {
            name = "An Acquaintance in Southshore",
            level = 40,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            preQuestSingle = { 205 },
            startedBy = { { 739 } },
            finishedBy = { { 2277 } },
        },
        [95787] = {
            name = "Take Two With Water",
            level = 40,
            requiredLevel = 30,
            zone = 16550,
            races = 77,
            preQuestSingle = { 95786 },
            startedBy = { { 2277 } },
            finishedBy = { { 2277 } },
        },
        [95788] = {
            name = "Magics of the Drowned City",
            level = 40,
            requiredLevel = 30,
            zone = 16550,
            races = 77,
            preQuestSingle = { 95786 },
            startedBy = { { 2277 } },
            finishedBy = { { 2277 } },
        },
        [95789] = {
            name = "Shady Saltseers",
            level = 40,
            requiredLevel = 34,
            zone = 16550,
            startedBy = { { 773 } },
            finishedBy = { { 773 } },
        },
        [97130] = {
            name = "Ancient Gurubashi Secrets",
            level = 40,
            requiredLevel = 34,
            zone = 16550,
            races = 77,
            startedBy = { { 31439 } },
            finishedBy = { { 31439 } },
        },
        [95791] = {
            name = "The Saltseer Captain",
            level = 40,
            requiredLevel = 34,
            zone = 16550,
            startedBy = { { 773 } },
            finishedBy = { { 773 } },
        },
        [96774] = {
            name = "Ancient Gurubashi Idol",
            level = 40,
            requiredLevel = 30,
            zone = 16550,
            races = 178,
            startedBy = { { 264074 } },
            finishedBy = { { 264074 } },
        },
        [629] = {
            name = "The Vile Reef",
            level = 37,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            startedBy = { { 2519 } },
            finishedBy = { { 2519 } },
        },
        [95748] = {
            name = "The Gurubashi Legends of Old",
            level = 40,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            preQuestSingle = { 629 },
            startedBy = { { 2519 } },
            finishedBy = { { 2519 } },
        },
        [95770] = {
            name = "Locating the Lost City",
            level = 40,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            preQuestSingle = { 95748 },
            startedBy = { { 2519 } },
            finishedBy = { { 2519 } },
        },
        [95773] = {
            name = "Enemies in the Water",
            level = 37,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            preQuestSingle = { 95748 },
            startedBy = { { 2464 } },
            finishedBy = { { 2464 } },
        },
        [95775] = {
            name = "The Drowned City",
            level = 40,
            requiredLevel = 30,
            zone = 16550,
            races = 178,
            preQuestSingle = { 95770 },
            startedBy = { { 2519 } },
            finishedBy = { { 2519 } },
        },
        [95776] = {
            name = "The Only Good Brinescale...",
            level = 38,
            requiredLevel = 30,
            zone = 16550,
            races = 178,
            preQuestGroup = { 95770, 95773 },
            startedBy = { { 2464 } },
            finishedBy = { { 2464 } },
        },
        [95798] = {
            name = "The Web of Magic",
            level = 40,
            requiredLevel = 30,
            zone = 36,
            races = 77,
            preQuestSingle = { 95788 },
            startedBy = { { 2277 } },
            finishedBy = { { 252019 } },
        },
        [95799] = {
            name = "Findings for the Explorer's League",
            level = 40,
            requiredLevel = 30,
            zone = 1537,
            races = 77,
            preQuestSingle = { 95787 },
            startedBy = { { 2277 } },
            finishedBy = { { 2916 } },
        },
        [96078] = {
            name = "A Tale Spun Around the Fire",
            level = 40,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            preQuestSingle = { 95775 },
            startedBy = { { 2519 } },
            finishedBy = { { 3188 } },
        },
        [598] = {
            name = "Split Bone Necklace",
            level = 42,
            requiredLevel = 30,
            zone = 33,
            races = 178,
            preQuestGroup = { 596, 629 },
            startedBy = { { 2519 } },
            finishedBy = { { 2519 } },
        },
        [574] = {
            name = "Special Forces",
            level = 38,
            requiredLevel = 30,
            zone = 33,
            races = 77,
            preQuestGroup = { 203, 204 },
            startedBy = { { 733 } },
            finishedBy = { { 469 } },
        },
    }
    local npcs = {
        [733] = { 33, 0.380, 0.033 },
        [739] = { 33, 0.378, 0.036 },
        [469] = { 33, 0.380, 0.030 },
        [773] = { 33, 0.269, 0.772 },
        [2519] = { 33, 0.323, 0.277 },
        [2464] = { 33, 0.322, 0.289 },
        [2277] = { 267, 0.506, 0.571 },
        [31439] = { 36, 0.154, 0.741 },
        [264074] = { 215, 0.325, 0.207 },
        [252019] = { 36, 0.120, 0.705 },
        [2916] = { 1537, 0.775, 0.118 },
        [3188] = { 14, 0.560, 0.747 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [33] = 1434, [36] = 1416, [267] = 1424, [16550] = 1434, [1537] = 1455, [14] = 1411, [215] = 1412 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return {
                    203, 204, 207, 205, 95786, 95787, 95788, 95789, 97130, 95775, 574,
                    629, 95748, 95770, 95773, 95776, 95798, 95799, 96078, 598,
                    95791, 96774,
                }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            preQuestGroup = function(id) return field(id, "preQuestGroup") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
        },
        Npc = {
            name = function(id)
                local names = {
                    [733] = "Sergeant Yohwa",
                    [739] = "Brother Nimetz",
                    [469] = "Lieutenant Doren",
                    [773] = "Krazek",
                    [2519] = "Kin'weelay",
                    [2464] = "Commander Aggro'gosh",
                    [2277] = "Loremaster Dibbs",
                    [31439] = "Archmage Timear",
                    [264074] = "Mazu'kon",
                    [252019] = "Abra Cadabra",
                    [2916] = "Historian Karnik",
                    [3188] = "Master Gadrin",
                }
                return names[id] or "Someone"
            end,
            spawns = function(id)
                local spot = npcs[id]
                if not spot then
                    return nil
                end
                return { [spot[1]] = { { spot[2] * 100, spot[3] * 100 } } }
            end,
        },
    }
    Questie = nil
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16550
                end,
                GetUiMapIdByAreaId = function(_, id)
                    local maps = { [33] = 1434, [36] = 1416, [267] = 1424, [16550] = 1434, [1537] = 1455, [14] = 1411, [215] = 1412 }
                    return maps[id]
                end,
            }
        end,
    }
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    local done = {}
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    local function build(level, faction, below, above)
        UnitLevel = function()
            return level
        end
        UnitFactionGroup = function()
            return faction or "Alliance"
        end
        UnitRace = function()
            if faction == "Horde" then
                return "Orc", "Orc"
            end
            return "Human", "Human"
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        return JustLevelData.Build({
            guide = "drowned-city",
            levelsBelow = below or 4,
            levelsAbove = above or 2,
            playerLevel = level,
        })
    end
    local start = build(36, "Alliance")
    check("the drowned city recommends The Second Rebellion",
        findStep(start, 203, "pickup") ~= nil)
    check("the drowned city recommends Bad Medicine with The Second Rebellion",
        findStep(start, 204, "pickup") ~= nil)
    check("Kurzen's Mystery stays off until The Second Rebellion and Bad Medicine are turned in",
        findStep(start, 207, "pickup") == nil)
    check("later drowned city tablet quests stay off until the rebellion chain is turned in",
        findStep(start, 205, "pickup") == nil and findStep(start, 95786, "pickup") == nil
        and findStep(start, 95787, "pickup") == nil and findStep(start, 95788, "pickup") == nil)
    check("the drowned city still recommends Shady Saltseers",
        findStep(start, 95789, "pickup") ~= nil)
    check("the drowned city still recommends Ancient Gurubashi Secrets",
        findStep(start, 97130, "pickup") ~= nil)
    check("the drowned city still recommends The Saltseer Captain",
        findStep(start, 95791, "pickup") ~= nil)
    check("Ancient Gurubashi Idol stays off the alliance drowned city guide",
        findStep(start, 96774) == nil)
    check("Special Forces stays off the drowned city guide",
        findStep(start, 574) == nil)
    local tight = build(40, "Alliance", 2, 1)
    check("the drowned city still lists The Second Rebellion outside the leveling window",
        findStep(tight, 203, "pickup") ~= nil)
    local grabSettings = {
        guide = "drowned-city",
        levelsBelow = 2,
        levelsAbove = 1,
        playerLevel = 40,
        instancePickups = {},
        attunePickups = {},
    }
    check("auto-grab takes The Second Rebellion on the drowned city guide outside the leveling window",
        JustLevelData.AllowAutoGrab({
            questId = 203,
            title = "The Second Rebellion",
            questLevel = 33,
        }, grabSettings) == true)
    grabSettings.guide = "dynamic"
    check("auto-grab still refuses The Second Rebellion on leveling outside the window",
        not JustLevelData.AllowAutoGrab({
            questId = 203,
            title = "The Second Rebellion",
            questLevel = 33,
            dungeonPickup = true,
        }, grabSettings))
    done[203] = true
    local afterOne = build(36, "Alliance")
    check("Kurzen's Mystery stays off while Bad Medicine is unfinished",
        findStep(afterOne, 207, "pickup") == nil and findStep(afterOne, 203) == nil)
    done[204] = true
    local mystery = build(36, "Alliance")
    check("the drowned city recommends Kurzen's Mystery after The Second Rebellion and Bad Medicine",
        findStep(mystery, 207, "pickup") ~= nil)
    check("Troll Witchery stays off until Kurzen's Mystery is turned in",
        findStep(mystery, 205, "pickup") == nil)
    done[207] = true
    local witchery = build(36, "Alliance")
    check("the drowned city recommends Troll Witchery after Kurzen's Mystery",
        findStep(witchery, 205, "pickup") ~= nil)
    done[205] = true
    local southshore = build(36, "Alliance")
    check("the drowned city recommends An Acquaintance in Southshore after Troll Witchery",
        findStep(southshore, 95786, "pickup") ~= nil)
    check("Take Two With Water and Magics of the Drowned City stay off until Southshore is turned in",
        findStep(southshore, 95787, "pickup") == nil and findStep(southshore, 95788, "pickup") == nil)
    done[95786] = true
    local later = build(36, "Alliance")
    check("the drowned city recommends Take Two With Water after the rebellion chain",
        findStep(later, 95787, "pickup") ~= nil)
    check("the drowned city recommends Magics of the Drowned City after the rebellion chain",
        findStep(later, 95788, "pickup") ~= nil)
    check("the drowned city still recommends Shady Saltseers after the rebellion chain",
        findStep(later, 95789, "pickup") ~= nil)
    done[95787] = true
    done[95788] = true
    local allianceAfter = build(36, "Alliance")
    check("outdoor drowned city follow-ups stay off the alliance dungeon guide",
        findStep(allianceAfter, 95798) == nil and findStep(allianceAfter, 95799) == nil)
    local horde = build(36, "Horde")
    check("the drowned city keeps The Second Rebellion off the horde guide",
        findStep(horde, 203) == nil and findStep(horde, 95787) == nil)
    check("the horde drowned city guide recommends The Vile Reef",
        findStep(horde, 629, "pickup") ~= nil)
    check("the horde tablet quests stay off until Locating the Lost City is turned in",
        findStep(horde, 95775, "pickup") == nil and findStep(horde, 95776, "pickup") == nil)
    check("Split Bone Necklace stays off the drowned city guide",
        findStep(horde, 598) == nil)
    done[629] = true
    local legends = build(36, "Horde")
    check("the horde drowned city guide recommends The Gurubashi Legends of Old",
        findStep(legends, 95748, "pickup") ~= nil)
    done[95748] = true
    local locating = build(36, "Horde")
    check("the horde drowned city guide recommends Locating the Lost City and Enemies in the Water",
        findStep(locating, 95770, "pickup") ~= nil and findStep(locating, 95773, "pickup") ~= nil)
    done[95770] = true
    done[95773] = true
    local hordeTablet = build(36, "Horde")
    check("the drowned city still recommends the horde tablet quest",
        findStep(hordeTablet, 95775, "pickup") ~= nil)
    check("the horde drowned city guide recommends The Only Good Brinescale after the lead-in",
        findStep(hordeTablet, 95776, "pickup") ~= nil)
    check("the horde drowned city guide still recommends Shady Saltseers",
        findStep(hordeTablet, 95789, "pickup") ~= nil)
    check("the horde drowned city guide recommends The Saltseer Captain",
        findStep(hordeTablet, 95791, "pickup") ~= nil)
    check("the horde drowned city guide recommends Ancient Gurubashi Idol",
        findStep(hordeTablet, 96774, "pickup") ~= nil)
    done[95775] = true
    local hordeAfter = build(36, "Horde")
    check("A Tale Spun Around the Fire stays off the horde dungeon guide",
        findStep(hordeAfter, 96078) == nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkDrownedCityRebellion()

function checkUldamanReagentChain()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousEntries = GetNumQuestLogEntries
    local previousTitle = GetQuestLogTitle
    local rows = {
        [2500] = {
            name = "Badlands Reagent Run",
            level = 39,
            requiredLevel = 36,
            zone = 38,
            races = 77,
            startedBy = { { 1470 } },
            finishedBy = { { 1470 } },
        },
        [17] = {
            name = "Uldaman Reagent Run",
            level = 42,
            requiredLevel = 38,
            zone = 1517,
            races = 77,
            preQuestSingle = { 2500 },
            startedBy = { { 1470 } },
            finishedBy = { { 1470 } },
        },
        [2258] = {
            name = "Badlands Reagent Run",
            level = 39,
            requiredLevel = 36,
            zone = 3,
            races = 178,
            nextQuestInChain = 2202,
            startedBy = { { 6868 } },
            finishedBy = { { 6868 } },
        },
        [2202] = {
            name = "Uldaman Reagent Run",
            level = 42,
            requiredLevel = 36,
            zone = 1517,
            races = 178,
            preQuestSingle = { 2258 },
            startedBy = { { 6868 } },
            finishedBy = { { 6868 } },
        },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [38] = 1432, [3] = 1418, [1517] = 1418, [1337] = 1418 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 2500, 17, 2258, 2202 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            nextQuestInChain = function(id) return field(id, "nextQuestInChain") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
        },
        Npc = {
            name = function(id)
                if id == 1470 then
                    return "Ghak Healtouch"
                end
                if id == 6868 then
                    return "Jarkal Mossmeld"
                end
                return "Someone"
            end,
            spawns = function(id)
                if id == 1470 then
                    return { [38] = { { 37.1, 49.4 } } }
                end
                if id == 6868 then
                    return { [3] = { { 2.4, 46.1 } } }
                end
                return nil
            end,
        },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 1517 or areaId == 1337
                end,
                GetUiMapIdByAreaId = function(_, id)
                    local maps = { [1517] = 1418, [1337] = 1418, [38] = 1432, [3] = 1418 }
                    return maps[id]
                end,
            }
        end,
    }
    Questie = nil
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    local done = {}
    local logged = {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            local n = 0
            for _ in pairs(logged) do
                n = n + 1
            end
            return n
        end,
        GetInfo = function(index)
            local seen = 0
            for questId in pairs(logged) do
                seen = seen + 1
                if seen == index then
                    return {
                        questID = questId,
                        title = field(questId, "name"),
                        level = field(questId, "level"),
                        isHeader = false,
                    }
                end
            end
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    local function build(level, faction)
        UnitLevel = function()
            return level
        end
        UnitFactionGroup = function()
            return faction or "Alliance"
        end
        UnitRace = function()
            if faction == "Horde" then
                return "Orc", "Orc"
            end
            return "Dwarf", "Dwarf"
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 8 do
            local built, meta = JustLevelData.Build({
                guide = "uldaman",
                levelsBelow = 4,
                levelsAbove = 2,
            })
            steps = built
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}
    end
    local open = build(45, "Alliance")
    check("uldaman offers Badlands Reagent Run before its follow-up",
        findStep(open, 2500, "pickup") ~= nil)
    check("uldaman keeps Uldaman Reagent Run off until Badlands Reagent Run is turned in",
        findStep(open, 17, "pickup") == nil)
    local horde = build(45, "Horde")
    check("uldaman offers the Horde Badlands Reagent Run on the same chain",
        findStep(horde, 2258, "pickup") ~= nil)
    check("uldaman keeps the Horde Uldaman Reagent Run off until its lead-in is turned in",
        findStep(horde, 2202, "pickup") == nil)
    done[2500] = true
    local follow = build(45, "Alliance")
    check("uldaman offers Uldaman Reagent Run once Badlands Reagent Run is turned in",
        findStep(follow, 17, "pickup") ~= nil)
    check("a finished Badlands Reagent Run leaves the uldaman guide",
        findStep(follow, 2500) == nil)
    done[2500] = nil
    logged[17] = true
    local held = build(45, "Alliance")
    check("uldaman keeps Uldaman Reagent Run when it is already in the log",
        findStep(held, 17) ~= nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    GetNumQuestLogEntries = previousEntries
    GetQuestLogTitle = previousTitle
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkUldamanReagentChain()

function checkKroldokChain()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousEntries = GetNumQuestLogEntries
    local previousTitle = GetQuestLogTitle
    local previousInside = IsInInstance
    local previousInfo = GetInstanceInfo
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Riverglades"
    end
    local rows = {
        [94877] = {
            name = "Saving Sunnyglade",
            level = 40,
            requiredLevel = 36,
            zone = 16591,
            races = 77,
            startedBy = { { 257558 } },
            finishedBy = { { 257558 } },
        },
        [94879] = {
            name = "Scraps of Knowledge",
            level = 40,
            requiredLevel = 36,
            zone = 16591,
            races = 77,
            startedBy = { { 257591 } },
            finishedBy = { { 257591 } },
        },
        [94886] = {
            name = "The Western Front",
            level = 44,
            requiredLevel = 38,
            zone = 16591,
            races = 77,
            preQuestSingle = { 94879 },
            startedBy = { { 257558 } },
            finishedBy = { { 258023 } },
        },
        [94881] = {
            name = "Curious Trinkets",
            level = 42,
            requiredLevel = 36,
            zone = 16591,
            races = 77,
            preQuestSingle = { 94879 },
            startedBy = { { 257591 } },
            finishedBy = { { 257591 } },
        },
        [94907] = {
            name = "A Small Favor",
            level = 44,
            requiredLevel = 36,
            zone = 16591,
            races = 77,
            preQuestSingle = { 94881 },
            startedBy = { { 257591 } },
            finishedBy = { { 257591 } },
            objectives = { { { 258652 } } },
        },
        [94888] = {
            name = "No Soldier Left Behind",
            level = 44,
            requiredLevel = 38,
            zone = 16591,
            races = 77,
            preQuestSingle = { 94886 },
            startedBy = { { 258023 } },
            finishedBy = { { 258023 } },
            objectives = { { { 256904 } } },
        },
        [94889] = {
            name = "Carving a Path",
            level = 44,
            requiredLevel = 38,
            zone = 16591,
            races = 77,
            preQuestSingle = { 94886 },
            startedBy = { { 258023 } },
            finishedBy = { { 258023 } },
        },
        [94890] = {
            name = "Bring Me His Head",
            level = 46,
            requiredLevel = 38,
            zone = 16591,
            races = 77,
            preQuestGroup = { 94888, 94889 },
            startedBy = { { 258023 } },
            finishedBy = { { 258023 } },
            objectives = { nil, nil, { { 265837 } } },
        },
        [94982] = {
            name = "Eye of Mugg",
            level = 45,
            requiredLevel = 40,
            zone = 16842,
            races = 77,
            preQuestSingle = { 94890 },
            startedBy = { { 257558 } },
            finishedBy = { { 257558 } },
        },
        [94983] = {
            name = "Twilight Mementos",
            level = 42,
            requiredLevel = 38,
            zone = 16842,
            races = 77,
            preQuestSingle = { 94890 },
            startedBy = { { 258023 } },
            finishedBy = { { 258023 } },
        },
        [94997] = {
            name = "Lingering Essence",
            level = 42,
            requiredLevel = 38,
            zone = 16842,
            races = 77,
            preQuestSingle = { 94983 },
            startedBy = { { 258023 } },
            finishedBy = { { 257591 } },
        },
        [94998] = {
            name = "Curios of Curiosity",
            level = 42,
            requiredLevel = 38,
            zone = 16842,
            races = 77,
            preQuestSingle = { 94997 },
            startedBy = { { 257591 } },
            finishedBy = { { 259287 } },
        },
        [94980] = {
            name = "Krol'dok Moulding",
            level = 41,
            requiredLevel = 38,
            zone = 16842,
            races = 77,
            startedBy = { nil, nil, { 267138 } },
            finishedBy = { { 259250 } },
            sourceItemId = 267138,
        },
        [94981] = {
            name = "Key Ingredients",
            level = 41,
            requiredLevel = 38,
            zone = 16842,
            races = 77,
            preQuestSingle = { 94980 },
            startedBy = { { 259250 } },
            finishedBy = { { 259250 } },
            objectives = { nil, { { 4304 }, { 3575 } } },
        },
        [94973] = {
            name = "Krol'dok Moulding",
            level = 41,
            requiredLevel = 38,
            zone = 16842,
            races = 178,
            startedBy = { nil, nil, { 267137 } },
            finishedBy = { { 256657 } },
            sourceItemId = 267137,
        },
        [94974] = {
            name = "Key Ingredients",
            level = 41,
            requiredLevel = 38,
            zone = 16842,
            races = 178,
            preQuestSingle = { 94973 },
            startedBy = { { 256657 } },
            finishedBy = { { 256657 } },
            objectives = { nil, { { 4304 }, { 3575 } } },
        },
        [93786] = {
            name = "A Message in Blood",
            level = 36,
            requiredLevel = 35,
            zone = 16591,
            races = 178,
            startedBy = { { 256418 } },
            finishedBy = { { 256418 } },
        },
        [94768] = {
            name = "Bring Me His Head",
            level = 46,
            requiredLevel = 38,
            zone = 16591,
            races = 178,
            startedBy = { { 258570 } },
            finishedBy = { { 258570 } },
        },
        [94968] = {
            name = "Eye of Mugg",
            level = 45,
            requiredLevel = 40,
            zone = 16842,
            races = 178,
            preQuestSingle = { 95278 },
            startedBy = { { 256418 } },
            finishedBy = { { 256418 } },
        },
    }
    local npcs = {
        [257591] = { 0.668, 0.811 },
        [258023] = { 0.307, 0.491 },
        [257558] = { 0.667, 0.810 },
        [256418] = { 0.594, 0.456 },
        [258570] = { 0.335, 0.379 },
        [259287] = { 0.662, 0.834 },
        [259250] = { 0.645, 0.820 },
        [256657] = { 0.599, 0.460 },
        -- Questie Riverglades pins: Twilight Thrall, Farholde Scout, Overlord Kilgar.
        [258652] = { 0.2661, 0.4777 },
        [256904] = { 0.281, 0.415 },
        [256881] = { 0.2595, 0.4424 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [16591] = 2548, [16842] = 2548, [17780] = 2548 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return { [16842] = 16591, [17780] = 16591 }",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return {
                    94877, 94879, 94886, 94888, 94889, 94890, 94982, 94983,
                    94997, 94998, 94980, 94981, 93786, 94768, 94968,
                    94973, 94974,
                }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            preQuestGroup = function(id) return field(id, "preQuestGroup") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
            sourceItemId = function(id) return field(id, "sourceItemId") end,
            objectives = function(id) return field(id, "objectives") end,
        },
        Npc = {
            name = function(id)
                if id == 259256 then
                    return "Tunk"
                end
                if id == 258652 then
                    return "Twilight Thrall"
                end
                if id == 256904 then
                    return "Farholde Scout"
                end
                if id == 256881 then
                    return "Overlord Kilgar"
                end
                return "Someone"
            end,
            spawns = function(id)
                -- Questie files Tunk inside Krol'dok with no walkable pin.
                if id == 259256 then
                    return { [16842] = { { -1, -1 } } }
                end
                local spot = npcs[id]
                if not spot then
                    return nil
                end
                return { [16591] = { { spot[1] * 100, spot[2] * 100 } } }
            end,
        },
        Item = {
            GetAllIds = function()
                return { 267138, 267137, 4304, 3575 }
            end,
            name = function(id)
                if id == 267138 or id == 267137 then
                    return "Krol'dok Moulding"
                end
                if id == 4304 then
                    return "Thick Leather"
                end
                if id == 3575 then
                    return "Iron Bar"
                end
                if id == 265837 then
                    return "Kilgar's Head"
                end
            end,
            startQuest = function(id)
                if id == 267138 then
                    return 94980
                end
                if id == 267137 then
                    return 94973
                end
            end,
            npcDrops = function(id)
                if id == 267138 or id == 267137 then
                    return { 259256 }
                end
                if id == 265837 then
                    return { 256881 }
                end
            end,
            objectDrops = function()
                return nil
            end,
        },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16842 or areaId == 17780
                end,
                GetUiMapIdByAreaId = function(_, id)
                    if id == 16591 or id == 16842 or id == 17780 then
                        return 2548
                    end
                end,
            }
        end,
    }
    Questie = nil
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    local done = {}
    local logged = {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            local n = 0
            for _ in pairs(logged) do
                n = n + 1
            end
            return n
        end,
        GetInfo = function(index)
            local seen = 0
            for questId in pairs(logged) do
                seen = seen + 1
                if seen == index then
                    return {
                        questID = questId,
                        title = field(questId, "name"),
                        level = field(questId, "level"),
                        isHeader = false,
                    }
                end
            end
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    local function build(level, faction)
        UnitLevel = function()
            return level
        end
        UnitFactionGroup = function()
            return faction or "Alliance"
        end
        UnitRace = function()
            if faction == "Horde" then
                return "Orc", "Orc"
            end
            return "Human", "Human"
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 8 do
            local built, meta = JustLevelData.Build({
                guide = "kroldok",
                levelsBelow = 4,
                levelsAbove = 2,
            })
            steps = built
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}
    end
    local alliance = build(42, "Alliance")
    local sunny = findStep(alliance, 94877, "pickup")
    check("krol'dok offers Saving Sunnyglade on the alliance chain",
        sunny ~= nil and sunny.map == 2548 and math.abs((sunny.x or 0) - 0.667) < 0.001)
    check("krol'dok offers Scraps of Knowledge before the dungeon quests unlock",
        findStep(alliance, 94879, "pickup") ~= nil)
    check("krol'dok keeps Eye of Mugg off until Bring Me His Head is turned in",
        findStep(alliance, 94982, "pickup") == nil)
    check("krol'dok keeps Curios of Curiosity off until its chain is turned in",
        findStep(alliance, 94998, "pickup") == nil)
    local sawEnter = false
    for i = 1, #alliance do
        if alliance[i].kind == "enter" then
            sawEnter = true
        end
    end
    check("krol'dok still lists the entrance while the alliance chain is open", sawEnter)
    done[94877] = true
    done[94879] = true
    done[94881] = true
    done[94886] = true
    done[94888] = true
    done[94889] = true
    done[94907] = true
    local headReady = build(42, "Alliance")
    local headPickup = findStep(headReady, 94890, "pickup")
    check("krol'dok recommends Bring Me His Head once No Soldier Left Behind and Carving a Path are done",
        headPickup ~= nil and headPickup.map == 2548)
    local previousObjectives = C_QuestLog.GetQuestObjectives
    local previousBoardCount = GetNumQuestLeaderBoards
    local previousBoard = GetQuestLogLeaderBoard
    local previousInfo = C_QuestLog.GetInfo
    local boards = {}
    local function loggedIds()
        local ids = {}
        for questId in pairs(logged) do
            ids[#ids + 1] = questId
        end
        table.sort(ids)
        return ids
    end
    C_QuestLog.GetInfo = function(index)
        local questId = loggedIds()[index]
        if not questId then
            return nil
        end
        return {
            questID = questId,
            title = field(questId, "name"),
            level = field(questId, "level"),
            isHeader = false,
            questLogIndex = index,
        }
    end
    GetNumQuestLeaderBoards = function(logIndex)
        local questId = loggedIds()[logIndex]
        return boards[questId] and 1 or 0
    end
    GetQuestLogLeaderBoard = function(_, logIndex)
        local questId = loggedIds()[logIndex]
        local row = questId and boards[questId]
        if not row then
            return nil
        end
        return row[1], row[2], row[3]
    end
    local function pinned(step, x, y)
        return step ~= nil and step.map == 2548
            and math.abs((step.x or 0) - x) < 0.002
            and math.abs((step.y or 0) - y) < 0.002
    end
    logged[94907] = true
    boards[94907] = { "0/1 Twilight Thrall", "event", false }
    local favor = findStep(build(42, "Alliance"), 94907)
    check("krol'dok pins A Small Favor on the Twilight Thrall in Riverglades",
        pinned(favor, 0.2661, 0.4777))
    logged[94907] = nil
    boards[94907] = nil
    logged[94888] = true
    done[94888] = nil
    boards[94888] = { "0/5 Farholde Scouts rescued", "monster", false }
    local soldier = findStep(build(42, "Alliance"), 94888, "kill")
    check("krol'dok pins No Soldier Left Behind on a Farholde Scout in Riverglades",
        pinned(soldier, 0.281, 0.415))
    logged[94888] = nil
    boards[94888] = nil
    done[94888] = true
    logged[94890] = true
    boards[94890] = {
        "Defeat Overlord Kilgar within the Twilight's Shroud and bring his head to Sergeant Riftan.",
        "event",
        false,
    }
    local headStep = findStep(build(42, "Alliance"), 94890)
    check("krol'dok recommends Bring Me His Head at Overlord Kilgar when the log shows the objective sentence",
        pinned(headStep, 0.2595, 0.4424))
    boards[94890][3] = true
    local turningIn = build(42, "Alliance")
    check("krol'dok lists the Bring Me His Head turn-in and keeps Twilight Mementos off until that turn-in",
        findStep(turningIn, 94890, "turnin") ~= nil and findStep(turningIn, 94983, "pickup") == nil)
    logged[94890] = nil
    boards[94890] = nil
    done[94890] = true
    -- QUEST_TURNED_IN notes the completion before the pane splice. The earlier
    -- build cached the open flag, and that cache otherwise hides the turn-in.
    JustLevelGuides.NoteQuestCompleted(94890)
    local pruned = JustLevelData.PruneFinishedQuests(turningIn) or turningIn
    check("pruning the Bring Me His Head turn-in leaves Twilight Mementos for the splice",
        findStep(pruned, 94983, "pickup") == nil)
    local spliced = JustLevelData.SpliceDungeonPickups(pruned, {
        guide = "kroldok",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 42,
    })
    -- The follow-up stays off until the turn-in, so the splice adds it.
    local listed = spliced or pruned
    local mementos = findStep(listed, 94983, "pickup")
    check("turning in Bring Me His Head lists Twilight Mementos before the hub pause rebuilds",
        mementos ~= nil and mementos.map == 2548)
    local grabSettings = {
        guide = "kroldok",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 42,
        instancePickups = {},
        attunePickups = {},
    }
    local grab = JustLevelFilter.RecommendedLists(listed, function(step)
        return JustLevelData.AllowAutoGrab(step, grabSettings) == true
    end)
    local grabbedMementos = false
    for i = 1, #grab do
        if grab[i].questId == 94983 then
            grabbedMementos = true
        end
    end
    check("the krol'dok grab list takes Twilight Mementos as soon as Bring Me His Head is turned in",
        grabbedMementos and JustLevelData.AllowAutoGrab({
            questId = 94983,
            title = "Twilight Mementos",
            questLevel = 42,
        }, grabSettings) == true)
    C_QuestLog.GetQuestObjectives = previousObjectives
    C_QuestLog.GetInfo = previousInfo
    GetNumQuestLeaderBoards = previousBoardCount
    GetQuestLogLeaderBoard = previousBoard
    logged[94888] = nil
    logged[94890] = nil
    logged[94907] = nil
    done[94890] = true
    local unlocked = build(42, "Alliance")
    check("krol'dok offers Eye of Mugg once Bring Me His Head is turned in",
        findStep(unlocked, 94982, "pickup") ~= nil)
    check("krol'dok offers Twilight Mementos once Bring Me His Head is turned in",
        findStep(unlocked, 94983, "pickup") ~= nil)
    local moulding = findStep(unlocked, 94980, "pickup")
    check("krol'dok moulding pins the entrance when Tunk has no map pin",
        moulding and moulding.detail == "Pick up Krol'dok Moulding"
        and moulding.map == 2548
        and math.abs((moulding.x or 0) - 0.3745) < 0.0001
        and math.abs((moulding.y or 0) - 0.373) < 0.0001
        and moulding.insideDungeon)
    check("outside the instance, krol'dok lists outdoor steps before moulding", (function()
        local outdoorAt, enterAt, mouldAt
        for i = 1, #unlocked do
            local step = unlocked[i]
            if not outdoorAt and step.questId and step.questId ~= 94980 and not step.insideDungeon and step.kind ~= "enter" then
                outdoorAt = i
            end
            if step.kind == "enter" and not enterAt then
                enterAt = i
            end
            if step.questId == 94980 and not mouldAt then
                mouldAt = i
            end
        end
        return outdoorAt and enterAt and mouldAt and outdoorAt < enterAt and enterAt < mouldAt
    end)())
    check("navigate on unaccepted moulding walks to the dungeon entrance", (function()
        if not moulding or not JustLevelArrow or not JustLevelArrow.NavigateStop then
            return false
        end
        local stop = JustLevelArrow.NavigateStop(moulding)
        return stop and stop.map == 2548
            and math.abs((stop.x or 0) - 0.3745) < 0.0001
            and math.abs((stop.y or 0) - 0.373) < 0.0001
            and stop.questID == nil
    end)())
    check("a pinless moulding card still resolves the entrance", (function()
        local bare = {
            questId = 94980,
            kind = "pickup",
            title = "Krol'dok Moulding",
            detail = "Pick up Krol'dok Moulding",
        }
        local place = JustLevelData.PlaceOf(bare)
        return place and place.map == 2548
            and math.abs((place.x or 0) - 0.3745) < 0.0001
            and math.abs((bare.y or 0) - 0.373) < 0.0001
    end)())
    check("krol'dok keeps Curios of Curiosity off until Lingering Essence is turned in",
        findStep(unlocked, 94998, "pickup") == nil)
    done[94877] = true
    done[94879] = true
    done[94886] = true
    done[94888] = true
    done[94889] = true
    done[94983] = true
    done[94997] = true
    local curiosReady = build(42, "Alliance")
    check("krol'dok offers Curios of Curiosity once Saving Sunnyglade and Lingering Essence are done",
        findStep(curiosReady, 94998, "pickup") ~= nil)
    done[94877] = nil
    local curiosBlocked = build(42, "Alliance")
    check("krol'dok keeps Curios of Curiosity off while Saving Sunnyglade is unfinished",
        findStep(curiosBlocked, 94998, "pickup") == nil)
    done[94877] = true
    done[94980] = true
    local previousItems = C_Item
    local bags = { [4304] = 0, [3575] = 0 }
    C_Item = {
        GetItemCount = function(id)
            return bags[id] or 0
        end,
    }
    local keys = build(42, "Alliance")
    local ingredients = findStep(keys, 94981, "pickup")
    check("krol'dok offers Key Ingredients after Krol'dok Moulding",
        ingredients ~= nil and ingredients.map == 2548
        and math.abs((ingredients.x or 0) - 0.645) < 0.001)
    local notice = findStep(keys, 94981, "item")
    local noticeLines = notice and notice.questObjectives
    check("krol'dok notices Key Ingredients needs Thick Leather and Iron Bars before entering",
        notice ~= nil and notice.notice and notice.beforeDungeon
        and notice.detail and notice.detail:find("Thick Leather", 1, true)
        and notice.detail:find("Iron Bars", 1, true)
        and notice.detail:find("before entering", 1, true)
        and noticeLines and noticeLines[1] and noticeLines[1].detail
        and noticeLines[1].detail:find("0/4", 1, true)
        and noticeLines[2] and noticeLines[2].detail
        and noticeLines[2].detail:find("0/12", 1, true))
    check("outside the instance, Key Ingredients materials come before the door", (function()
        local noticeAt, enterAt
        for i = 1, #keys do
            if keys[i].questId == 94981 and keys[i].notice and not noticeAt then
                noticeAt = i
            end
            if keys[i].kind == "enter" and not enterAt then
                enterAt = i
            end
        end
        return noticeAt and (not enterAt or noticeAt < enterAt)
    end)())
    bags[4304] = 2
    bags[3575] = 5
    JustLevelData.SyncProgress(keys)
    notice = findStep(keys, 94981, "item")
    noticeLines = notice and notice.questObjectives
    check("krol'dok tracks Thick Leather and Iron Bars from inventory",
        noticeLines and noticeLines[1] and noticeLines[1].progress
        and noticeLines[1].progress.cur == 2 and noticeLines[1].progress.max == 4
        and noticeLines[2] and noticeLines[2].progress
        and noticeLines[2].progress.cur == 5 and noticeLines[2].progress.max == 12)
    bags[4304] = 4
    bags[3575] = 12
    local keysReady = build(42, "Alliance")
    check("krol'dok drops the Key Ingredients notice once the bags hold the recipe",
        findStep(keysReady, 94981, "item") == nil
        and findStep(keysReady, 94981, "pickup") ~= nil)
    logged[94981] = true
    bags[4304] = 1
    bags[3575] = 0
    local keysLogged = build(42, "Alliance")
    check("krol'dok keeps Key Ingredients when it is already in the log",
        findStep(keysLogged, 94981) ~= nil)
    check("logged Key Ingredients still tracks the missing materials from inventory",
        findStep(keysLogged, 94981, "item") ~= nil
        and findStep(keysLogged, 94981, "turnin") == nil)
    bags[4304] = 4
    bags[3575] = 12
    local keysTurnin = build(42, "Alliance")
    check("logged Key Ingredients turns in once inventory holds the recipe",
        findStep(keysTurnin, 94981, "turnin") ~= nil
        and findStep(keysTurnin, 94981, "item") == nil)
    logged[94981] = nil
    bags[4304] = 0
    bags[3575] = 0
    C_Item = previousItems
    done[94877] = nil
    done[94879] = nil
    done[94886] = nil
    done[94888] = nil
    done[94889] = nil
    done[94890] = nil
    done[94983] = nil
    done[94997] = nil
    done[94980] = nil
    local horde = build(42, "Horde")
    check("krol'dok offers A Message in Blood on the horde chain",
        findStep(horde, 93786, "pickup") ~= nil)
    check("krol'dok keeps the horde Eye of Mugg off until It Is Time, Brother is turned in",
        findStep(horde, 94968, "pickup") == nil)
    done[95278] = true
    local hordeOpen = build(42, "Horde")
    check("krol'dok offers the horde Eye of Mugg once It Is Time, Brother is turned in",
        findStep(hordeOpen, 94968, "pickup") ~= nil)
    done[95278] = nil
    done[94973] = true
    local hordeBags = { [4304] = 0, [3575] = 0 }
    local previousHordeItems = C_Item
    C_Item = {
        GetItemCount = function(id)
            return hordeBags[id] or 0
        end,
    }
    local hordeKeys = build(42, "Horde")
    local hordeNotice = findStep(hordeKeys, 94974, "item")
    check("krol'dok notices Horde Key Ingredients needs Thick Leather and Iron Bars",
        hordeNotice ~= nil and hordeNotice.notice
        and hordeNotice.detail and hordeNotice.detail:find("before entering", 1, true))
    C_Item = previousHordeItems
    done[94973] = nil
    local allianceAgain = build(42, "Alliance")
    local scraps = findStep(allianceAgain, 94879, "pickup")
    local grabSettings = {
        guide = "kroldok",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 42,
        hideEscorts = false,
        hideRepeatable = false,
        hidePvp = false,
        hideElite = false,
        instancePickups = {},
        attunePickups = {},
    }
    check("the krol'dok guide lists Scraps of Knowledge with no instance checked",
        scraps ~= nil and scraps.dungeonPickup)
    check("auto-grab takes Scraps of Knowledge on the krol'dok guide with no instance checked",
        scraps ~= nil and JustLevelData.AllowAutoGrab(scraps, grabSettings) == true)
    -- QUEST_DETAIL re-checks AllowAutoGrab with id/title/level only.
    check("auto-grab still takes Scraps of Knowledge from the detail frame on that guide",
        JustLevelData.AllowAutoGrab({
            questId = 94879,
            title = "Scraps of Knowledge",
            questLevel = 40,
        }, grabSettings) == true)
    local function kroldokAllow(step)
        return JustLevelData.AllowAutoGrab(step, grabSettings) == true
    end
    local kroldokGrab = JustLevelFilter.RecommendedLists(allianceAgain, kroldokAllow)
    local grabbedScraps = false
    for i = 1, #kroldokGrab do
        if kroldokGrab[i].questId == 94879 then
            grabbedScraps = true
        end
    end
    check("the krol'dok grab list keeps Scraps of Knowledge with no instance checked", grabbedScraps)
    grabSettings.guide = "dynamic"
    check("auto-grab still refuses Scraps of Knowledge on leveling when krol'dok is unchecked",
        not JustLevelData.AllowAutoGrab({
            questId = 94879,
            title = "Scraps of Knowledge",
            questLevel = 40,
            dungeonPickup = true,
        }, grabSettings))
    grabSettings.guide = "kroldok"
    grabSettings.instancePickups = { kroldok = true }
    grabSettings.playerLevel = 45
    -- Level 45 with ±(4, 2) is window 41–47. Scraps is quest level 40, and
    -- the Krol'dok guide still lists that lead-in. Checking the instance
    -- does not put it back inside the leveling window.
    check("auto-grab takes Scraps of Knowledge on the krol'dok guide when the instance is checked and the quest is outside the leveling window",
        JustLevelData.AllowAutoGrab({
            questId = 94879,
            title = "Scraps of Knowledge",
            questLevel = 40,
        }, grabSettings) == true)
    grabSettings.playerLevel = 37
    check("auto-grab takes Scraps of Knowledge on the krol'dok guide at the level that can accept it",
        JustLevelData.AllowAutoGrab({
            questId = 94879,
            title = "Scraps of Knowledge",
            questLevel = 40,
        }, grabSettings) == true)
    grabSettings.guide = "dynamic"
    grabSettings.playerLevel = 45
    check("auto-grab still refuses Scraps of Knowledge on leveling outside the window even when krol'dok is checked",
        not JustLevelData.AllowAutoGrab({
            questId = 94879,
            title = "Scraps of Knowledge",
            questLevel = 40,
            dungeonPickup = true,
        }, grabSettings))
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    GetNumQuestLogEntries = previousEntries
    GetQuestLogTitle = previousTitle
    IsInInstance = previousInside
    GetInstanceInfo = previousInfo
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkKroldokChain()

function checkScarletCathedralKill()
    local previousLib = ns.LibQuestieDB
    local previousLog = C_QuestLog
    local previousMap = C_Map
    local previousBoards = GetNumQuestLeaderBoards
    local previousBoard = GetQuestLogLeaderBoard
    local previousInside = IsInInstance
    local previousInfo = GetInstanceInfo
    local previousLevel = UnitLevel
    local boards = {
        { "0/1 High Inquisitor Whitemane slain", "monster", false },
        { "0/1 Scarlet Commander Mograine slain", "monster", false },
        { "1/1 Herod slain", "monster", true },
        { "1/1 Houndmaster Loksey slain", "monster", true },
    }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [796] = 796, [6109] = 6109, [6386] = 6386 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            name = function(id)
                if id == 1053 then
                    return "In the Name of the Light"
                end
            end,
            questLevel = function(id)
                if id == 1053 then
                    return 40
                end
            end,
            requiredLevel = function()
                return 34
            end,
            zoneOrSort = function(id)
                if id == 1053 then
                    return 796
                end
                return 0
            end,
            objectives = function(id)
                if id ~= 1053 then
                    return nil
                end
                return {
                    { { 3977 }, { 3976 }, { 3975 }, { 3974 } },
                }
            end,
        },
        Npc = {
            name = function(id)
                local names = {
                    [3977] = "High Inquisitor Whitemane",
                    [3976] = "Scarlet Commander Mograine",
                    [3975] = "Herod",
                    [3974] = "Houndmaster Loksey",
                }
                return names[id]
            end,
            IdsByName = function(name)
                local ids = {
                    ["High Inquisitor Whitemane"] = { 3977 },
                    ["Scarlet Commander Mograine"] = { 3976 },
                    ["Herod"] = { 3975 },
                    ["Houndmaster Loksey"] = { 3974 },
                }
                return ids[name]
            end,
            spawns = function(id)
                -- Forever QuestieDB stores Scarlet Monastery bosses as -1,-1.
                if id == 3977 or id == 3976 or id == 3975 or id == 3974 then
                    return { [796] = { { -1, -1 } } }
                end
            end,
        },
    }
    Questie = nil
    QuestieLoader = nil
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 1053, isHeader = false, title = "In the Name of the Light", isComplete = 0 }
        end,
        GetQuestObjectives = function(id)
            if id ~= 1053 then
                return nil
            end
            local list = {}
            for i = 1, #boards do
                local row = boards[i]
                local cur, max = row[1]:match("(%d+)%s*/%s*(%d+)")
                list[i] = {
                    text = row[1],
                    type = row[2],
                    finished = row[3] and true or false,
                    numFulfilled = tonumber(cur) or 0,
                    numRequired = tonumber(max) or 1,
                }
            end
            return list
        end,
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    GetNumQuestLeaderBoards = function()
        return #boards
    end
    GetQuestLogLeaderBoard = function(i)
        local row = boards[i]
        if not row then
            return nil
        end
        return row[1], row[2], row[3]
    end
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Tirisfal Glades"
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1420
        end,
        GetMapInfo = function(mapId)
            return { mapID = mapId, mapType = 4, name = "Scarlet Monastery" }
        end,
    }
    UnitLevel = function()
        return 40
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    JustLevelData.uiMapMemo = nil
    local steps = JustLevelData.Build({ guide = "sm", levelsBelow = 10, levelsAbove = 10 })
    local kills = {}
    local mograineOnly = false
    for i = 1, #steps do
        local step = steps[i]
        if step.questId == 1053 and step.kind == "kill" then
            kills[#kills + 1] = step
            local detail = step.detail or ""
            if detail:find("Mograine", 1, true) and not detail:find("Whitemane", 1, true) then
                mograineOnly = true
            end
        end
    end
    local cathedral = kills[1]
    local targets = {}
    for i = 1, #(cathedral and cathedral.targets or {}) do
        targets[cathedral.targets[i].npcId] = true
    end
    local lines = cathedral and cathedral.questObjectives
    local listed = {}
    for i = 1, #(lines or {}) do
        listed[i] = lines[i].detail or lines[i].text
    end
    check("scarlet monastery keeps one cathedral kill after the armory and library", #kills == 1 and cathedral ~= nil)
    check("the cathedral kill still targets Mograine", targets[3976] and targets[3977])
    check("no later step is only Scarlet Commander Mograine", not mograineOnly)
    check("the cathedral card still lists Mograine", listed[1] and listed[1]:find("Whitemane", 1, true)
        and listed[2] and listed[2]:find("Mograine", 1, true)
        and listed[3] and listed[3]:find("Herod", 1, true)
        and listed[4] and listed[4]:find("Loksey", 1, true))

    boards[1] = { "1/1 High Inquisitor Whitemane slain", "monster", true }
    JustLevelData.SyncProgress(steps)
    check("killing Whitemane leaves the shared stop while Mograine is up", cathedral and not cathedral.objectiveDone)

    ns.LibQuestieDB = previousLib
    C_QuestLog = previousLog
    C_Map = previousMap
    GetNumQuestLeaderBoards = previousBoards
    GetQuestLogLeaderBoard = previousBoard
    IsInInstance = previousInside
    GetInstanceInfo = previousInfo
    UnitLevel = previousLevel
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkScarletCathedralKill()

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

    local previousLib = ns.LibQuestieDB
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
        [7] = {
            name = "Kobold Camp Cleanup",
            level = 32,
            requiredLevel = 1,
            zone = 1,
        },
        [6481] = {
            name = "Earthen Arise",
            level = -20,
            requiredLevel = 15,
            zone = 1,
        },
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
        -- Forever Battle of Warsong Gulch: WSG zone, no tag 41 / 0x2000.
        [8368] = {
            name = "Battle of Warsong Gulch",
            level = 19,
            requiredLevel = 10,
            zone = 3277,
            objectivesText = "Bring 3 Warsong Marks of Honor to a Horde Warbringer outside the battlegrounds.",
            startedBy = { { 15350 } },
        },
        [8372] = {
            name = "Fight for Warsong Gulch",
            level = 19,
            requiredLevel = 10,
            zone = 3277,
            objectivesText = "Bring 3 Warsong Gulch Marks of Honor to an Alliance Brigadier General outside the battlegrounds.",
            startedBy = { { 15351 } },
        },
    }
    local function field(id, key)
        local row = quests[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 6141, 261, 1052, 88001, 8368, 8372 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            nextQuestInChain = function(id) return field(id, "nextQuestInChain") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "startedBy") end,
            objectivesText = function(id) return field(id, "objectivesText") end,
            questFlags = function() return 0 end,
            specialFlags = function() return 0 end,
        },
        Npc = {
            name = function(id)
                if id == 61410 then
                    return "Brother Anton"
                end
                if id == 15350 then
                    return "Horde Warbringer"
                end
                if id == 15351 then
                    return "Alliance Brigadier General"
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

    local scarletPickup = {
        questId = 261,
        kind = "pickup",
        title = "Down the Scarlet Path",
        questLevel = 34,
        dungeonPickup = true,
    }
    local baseGrab = {
        guide = "dynamic",
        levelsBelow = 10,
        levelsAbove = 10,
        playerLevel = 34,
        hideEscorts = false,
        hideRepeatable = false,
        hidePvp = false,
        hideElite = false,
        attunePickups = {},
    }
    baseGrab.instancePickups = {}
    check("auto-grab refuses an unchecked dungeon pickup",
        not JustLevelData.AllowAutoGrab(scarletPickup, baseGrab))
    baseGrab.guide = "sm"
    check("auto-grab takes an unchecked dungeon pickup on that dungeon guide",
        JustLevelData.AllowAutoGrab(scarletPickup, baseGrab) == true)
    baseGrab.guide = "kroldok"
    check("the open krol'dok guide does not auto-grab an unchecked scarlet pickup",
        JustLevelData.AllowAutoGrab(scarletPickup, baseGrab) == false)
    baseGrab.guide = "dynamic"
    baseGrab.instancePickups = { sm = true }
    check("auto-grab allows a checked dungeon pickup in the level window",
        JustLevelData.AllowAutoGrab(scarletPickup, baseGrab))
    scarletPickup.questLevel = 39
    baseGrab.levelsBelow = 4
    baseGrab.levelsAbove = 2
    -- QuestieDB level for 261 is 39; player 34 ±(4,2) is 30–36. The route
    -- may keep a checked dungeon pickup; auto-grab still applies the window.
    check("auto-grab refuses a checked dungeon pickup outside the level window",
        not JustLevelData.AllowAutoGrab(scarletPickup, baseGrab))
    local function listAllow(step)
        return JustLevelData.AllowAutoGrab(step, baseGrab) == true
    end
    local dungeonGrab = JustLevelFilter.RecommendedLists({ scarletPickup }, listAllow)
    check("recommended grab list drops a checked dungeon pickup outside the window",
        #dungeonGrab == 0)
    check("gossip does not auto-select a checked dungeon pickup outside the window",
        JustLevelFilter.PickOffered(
            { { index = 1, questId = 261, title = "Down the Scarlet Path", questLevel = 39 } },
            dungeonGrab
        ) == nil)
    local worldPickup = { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 32 }
    baseGrab.levelsBelow = 10
    baseGrab.levelsAbove = 10
    baseGrab.hidePvp = true
    -- questInfo for 7 is not PvP in this fixture; a tagged pvp row still gates.
    -- QuestieDB and gossip level are both 32, inside 34±10.
    check("auto-grab allows an ordinary world pickup", JustLevelData.AllowAutoGrab(worldPickup, baseGrab))
    local warsongPickup = {
        questId = 8368,
        kind = "pickup",
        title = "Battle of Warsong Gulch",
        questLevel = 19,
    }
    baseGrab.playerLevel = 17
    baseGrab.levelsBelow = 10
    baseGrab.levelsAbove = 10
    JustLevelData.Invalidate()
    check("auto-grab refuses untagged warsong when avoid pvp is on",
        not JustLevelData.AllowAutoGrab(warsongPickup, baseGrab))
    local allianceWarsong = {
        questId = 8372,
        kind = "pickup",
        title = "Fight for Warsong Gulch",
        questLevel = 19,
    }
    check("auto-grab refuses untagged alliance warsong when avoid pvp is on",
        not JustLevelData.AllowAutoGrab(allianceWarsong, baseGrab))
    baseGrab.hidePvp = false
    JustLevelData.Invalidate()
    check("auto-grab allows untagged warsong when avoid pvp is off",
        JustLevelData.AllowAutoGrab(warsongPickup, baseGrab) == true)
    baseGrab.hidePvp = true

    local elitePickup = {
        questId = 6481,
        kind = "pickup",
        title = "Earthen Arise",
        questLevel = 18,
    }
    baseGrab.playerLevel = 17
    baseGrab.levelsBelow = 2
    baseGrab.levelsAbove = 2
    baseGrab.hideElite = false
    baseGrab.hidePvp = false
    -- QuestieDB stores -20; abs 20 is outside 15–19 even with avoid elite off.
    check("auto-grab refuses a QuestieDB elite level outside the window",
        not JustLevelData.AllowAutoGrab(elitePickup, baseGrab))
    local previousElite = C_QuestLog.IsEliteQuest
    C_QuestLog.IsEliteQuest = function(id)
        return id == 6481
    end
    quests[6481].level = 18
    baseGrab.hideElite = true
    JustLevelData.Invalidate()
    check("auto-grab refuses a Forever IsEliteQuest mark with avoid elite on",
        not JustLevelData.AllowAutoGrab(elitePickup, baseGrab))
    baseGrab.hideElite = false
    baseGrab.levelsBelow = 10
    baseGrab.levelsAbove = 10
    JustLevelData.Invalidate()
    check("auto-grab allows a QuestieDB elite when avoid elite is off",
        JustLevelData.AllowAutoGrab(elitePickup, baseGrab))

    -- Level 17 ±2 is 15–19. QuestieDB alone gates the window; gossip/client
    -- under-reports must not refuse an in-window DB level (Harpy Lieutenants).
    baseGrab.playerLevel = 17
    baseGrab.levelsBelow = 2
    baseGrab.levelsAbove = 2
    baseGrab.hideElite = false
    quests[7].level = 14
    JustLevelData.Invalidate()
    local gossipHigh = { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 16 }
    check("auto-grab refuses when QuestieDB level is below the window",
        not JustLevelData.AllowAutoGrab(gossipHigh, baseGrab))
    local previousDifficulty = C_QuestLog.GetQuestDifficultyLevel
    C_QuestLog.GetQuestDifficultyLevel = function()
        return 17
    end
    JustLevelData.Invalidate()
    check("auto-grab still refuses when QuestieDB is below even if client is in window",
        not JustLevelData.AllowAutoGrab(gossipHigh, baseGrab))
    C_QuestLog.GetQuestDifficultyLevel = previousDifficulty
    quests[7].level = 16
    JustLevelData.Invalidate()
    check("auto-grab allows an in-window QuestieDB pickup at 17±2",
        JustLevelData.AllowAutoGrab({ questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 16 }, baseGrab))
    check("QuestieQuestLevel reads the absolute QuestieDB level",
        JustLevelData.QuestieQuestLevel(7) == 16)
    check("auto-grab allows when gossip is below while QuestieDB is in window",
        JustLevelData.AllowAutoGrab({ questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 14 }, baseGrab))
    C_QuestLog.GetQuestDifficultyLevel = function()
        return 14
    end
    JustLevelData.Invalidate()
    check("auto-grab allows when Forever difficulty is below while QuestieDB is in window",
        JustLevelData.AllowAutoGrab({ questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 16 }, baseGrab))
    C_QuestLog.GetQuestDifficultyLevel = previousDifficulty
    JustLevelData.Invalidate()
    quests[7].level = 0
    quests[7].requiredLevel = 0
    JustLevelData.Invalidate()
    check("auto-grab defers when QuestieDB has no quest level",
        JustLevelData.AllowAutoGrab(gossipHigh, baseGrab) == nil)
    check("auto-grab does not accept on gossip alone when QuestieDB is empty",
        JustLevelData.AllowAutoGrab(gossipHigh, baseGrab) ~= true)
    quests[7].level = 25
    quests[7].requiredLevel = 16
    JustLevelData.Invalidate()
    check("auto-grab refuses when QuestieDB quest level is above even if required level is in window",
        not JustLevelData.AllowAutoGrab(gossipHigh, baseGrab))
    quests[7].level = 32
    quests[7].requiredLevel = 1
    JustLevelData.Invalidate()

    -- Harpy Lieutenants (875): qdb 16 at player 18 ±2 (window 16–20). Forever
    -- difficulty/gossip often report 14 or required 12; those must not refuse.
    quests[875] = {
        name = "Harpy Lieutenants",
        level = 16,
        requiredLevel = 12,
        zone = 17,
    }
    JustLevelData.Invalidate()
    baseGrab.playerLevel = 18
    baseGrab.levelsBelow = 2
    baseGrab.levelsAbove = 2
    baseGrab.hideElite = true
    C_QuestLog.GetQuestDifficultyLevel = function(id)
        if id == 875 then
            return 14
        end
        return previousDifficulty and previousDifficulty(id)
    end
    JustLevelData.Invalidate()
    check("auto-grab takes Harpy Lieutenants at 18±2 despite client 14",
        JustLevelData.AllowAutoGrab({
            questId = 875,
            kind = "pickup",
            title = "Harpy Lieutenants",
            questLevel = 12,
        }, baseGrab))
    check("QuestieQuestLevel for Harpy Lieutenants is 16",
        JustLevelData.QuestieQuestLevel(875) == 16)
    C_QuestLog.GetQuestDifficultyLevel = previousDifficulty
    JustLevelData.Invalidate()
    quests[855] = {
        name = "Centaur Bracers",
        level = 14,
        requiredLevel = 9,
        zone = 17,
    }
    JustLevelData.Invalidate()
    check("auto-grab still refuses Centaur Bracers qdb 14 at 18±2",
        not JustLevelData.AllowAutoGrab({
            questId = 855,
            kind = "pickup",
            title = "Centaur Bracers",
            questLevel = 14,
        }, baseGrab))
    baseGrab.hideElite = false
    JustLevelData.Invalidate()

    C_QuestLog.IsEliteQuest = previousElite
    JustLevelData.Invalidate()
    baseGrab.hideElite = false
    baseGrab.playerLevel = 34
    baseGrab.levelsBelow = 10
    baseGrab.levelsAbove = 10

    quests[7848] = {
        name = "Attunement to the Core",
        level = 55,
        requiredLevel = 55,
        zone = 1584,
    }
    quests[4182] = {
        name = "Dragonkin Menace",
        level = 54,
        requiredLevel = 48,
        zone = 46,
    }
    JustLevelData.Invalidate()
    local attunePickup = {
        questId = 7848,
        kind = "pickup",
        title = "Attunement to the Core",
        questLevel = 55,
        dungeonPickup = true,
    }
    baseGrab.playerLevel = 55
    baseGrab.instancePickups = {}
    baseGrab.attunePickups = {}
    check("auto-grab takes an attune even when instances and attunes are unchecked",
        JustLevelData.AllowAutoGrab(attunePickup, baseGrab))
    local onyxiaPickup = {
        questId = 4182,
        kind = "pickup",
        title = "Dragonkin Menace",
        questLevel = 54,
    }
    baseGrab.playerLevel = 54
    check("auto-grab takes an onyxia attune with empty instance pickups",
        JustLevelData.AllowAutoGrab(onyxiaPickup, baseGrab))
    attunePickup.questLevel = 60
    baseGrab.playerLevel = 40
    baseGrab.levelsBelow = 4
    baseGrab.levelsAbove = 2
    check("auto-grab refuses an attune outside the level window",
        not JustLevelData.AllowAutoGrab(attunePickup, baseGrab))
    baseGrab.instancePickups = {}
    check("auto-grab still refuses an unchecked non-attune dungeon pickup",
        not JustLevelData.AllowAutoGrab(scarletPickup, baseGrab))

    -- Class / keys / race-guide pickups use the same window. A low class
    -- starter at 18±2 must not auto-grab even when that guide is open.
    quests[3100] = {
        name = "Simple Letter",
        level = 1,
        requiredLevel = 1,
        zone = 12,
    }
    JustLevelData.Invalidate()
    local classPickup = {
        questId = 3100,
        kind = "pickup",
        title = "Simple Letter",
        questLevel = 1,
        guide = "simple-letter",
    }
    check("auto-grab refuses a class-guide pickup outside the level window",
        not JustLevelData.AllowAutoGrab(classPickup, baseGrab))
    local classGrab = JustLevelFilter.RecommendedLists({ classPickup }, listAllow)
    check("recommended grab list drops a class pickup outside the window",
        #classGrab == 0)
    quests[7].level = 0
    quests[7].requiredLevel = 0
    JustLevelData.Invalidate()
    check("a missing QuestieDB level is not treated as in-window on the grab list",
        #JustLevelFilter.RecommendedLists({
            { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 16 },
        }, listAllow) == 0)
    quests[7].level = 32
    quests[7].requiredLevel = 1
    JustLevelData.Invalidate()

    ns.LibQuestieDB = previousLib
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

local function checkHighwayRobberyGather()
    local previousLib = ns.LibQuestieDB
    local previousLoader = QuestieLoader
    JustLevelData.Invalidate()
    JustLevelData.spawnRawMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.uiMapMemo = nil
    JustLevelData.forceDeferColdSpawns = nil
    JustLevelData.coldSpawnDeferActive = nil

    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [405] = 1443, [45] = 1417 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Object = {
            -- Forever game files omit object positions; force the community fallback.
            spawns = function()
                return nil
            end,
            name = function()
                return nil
            end,
        },
        Npc = {
            name = function(id)
                if id == 11438 then
                    return "Bibbly F'utzbuckle"
                end
                return "NPC " .. tostring(id)
            end,
            spawns = function(id)
                if id == 11438 then
                    return { [405] = { { 62.3, 39.0 } } }
                end
                return nil
            end,
        },
        Item = {
            name = function(id)
                if id == 212347 then
                    return "Illari's Key"
                end
                return "Item " .. tostring(id)
            end,
            npcDrops = function()
                return nil
            end,
            -- Forever hash table: ipairs would miss Dropped Pouch entirely.
            objectDrops = function(id)
                if id == 212347 then
                    return { [423569] = true }
                end
                return nil
            end,
        },
        Quest = {
            startedBy = function(id)
                if id == 79229 then
                    return { {}, { 417353 }, {} }
                end
                return nil
            end,
            finishedBy = function(id)
                if id == 79229 then
                    return { { 11438 }, {} }
                end
                if id == 79242 then
                    return { {}, { 418855 }, {} }
                end
                return nil
            end,
            name = function(id)
                if id == 79229 then
                    return "Highway Robbery"
                end
                if id == 79242 then
                    return "No Honor Among Thieves"
                end
                return "Quest " .. tostring(id)
            end,
            questLevel = function()
                return 40
            end,
            requiredLevel = function()
                return 30
            end,
            objectives = function()
                return {}
            end,
        },
    }
    QuestieLoader = nil

    local origin = { map = 1443, x = 0.50, y = 0.50 }
    local camp = JustLevelData.SpawnsFor("object", 417353, nil, origin)
    check("Highway Robbery campfire uses Forever Desolace coords",
        camp[1] and camp[1].map == 1443
        and math.abs(camp[1].x - 0.475) < 0.0001
        and math.abs(camp[1].y - 0.546) < 0.0001
        and camp[1].objectId == 417353)

    local pickup = {
        kind = "pickup",
        questId = 79229,
        title = "Highway Robbery",
        targets = { { objectId = 417353, name = "Extinguished Campfire" } },
    }
    local place = JustLevelData.PlaceOf(pickup, origin)
    check("PlaceOf pins an object pickup without Questie spawns",
        place and place.source == "object" and place.map == 1443
        and math.abs(place.x - 0.475) < 0.0001
        and pickup.objectId == 417353)

    local pouch = JustLevelData.SpawnsFor("object", 423569, nil, { map = 1417, x = 0.9, y = 0.7 })
    check("Illari's Key pouch uses Forever Arathi coords",
        pouch[1] and pouch[1].map == 1417
        and math.abs(pouch[1].x - 0.938) < 0.0001
        and pouch[1].objectId == 423569)

    local cache = JustLevelData.SpawnsFor("object", 418855, nil, { map = 1417, x = 0.9, y = 0.7 })
    check("Illari's Loot Cache turn-in uses Forever coords",
        cache[1] and cache[1].map == 1417
        and math.abs(cache[1].x - 0.941) < 0.0001)

    local turnin = {
        kind = "turnin",
        questId = 79242,
        title = "No Honor Among Thieves",
        targets = { { objectId = 418855, name = "Illari's Loot Cache" } },
    }
    local hand = JustLevelData.PlaceOf(turnin, { map = 1417, x = 0.9, y = 0.7 })
    check("PlaceOf pins an object turn-in",
        hand and hand.source == "object" and hand.map == 1417)

    local stop = JustLevelFilter.RouteStop({
        kind = "object",
        questId = 79229,
        title = "Highway Robbery",
        map = 1443,
        x = 0.475,
        y = 0.546,
        hold = true,
        radius = 45,
        stopKind = "objective",
        objectId = 417353,
    })
    check("an object gather stop holds on the leveling route",
        stop and stop.hold == true and stop.radius == 45 and stop.kind == "objective")

    ns.LibQuestieDB = previousLib
    QuestieLoader = previousLoader
    JustLevelData.spawnRawMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.uiMapMemo = nil
    JustLevelData.Invalidate()
end
checkHighwayRobberyGather()

function checkRescueKeyDrops()
    local previousLog = C_QuestLog
    local previousCount = GetItemCount
    local previousCItem = C_Item
    local previousLib = ns.LibQuestieDB
    local bags = {
        [3467] = 0,
        [3499] = 0,
        [9472] = 0,
        [5851] = 0,
        [3704] = 0,
        [6783] = 0,
    }
    local objectives = {
        [498] = {
            { text = "Rescue Drull", type = "object", numFulfilled = 0, numRequired = 1, finished = false },
            { text = "Rescue Tog'thar", type = "object", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [2994] = {
            { text = "Open Sharpbeak's Cage", type = "object", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [1182] = {
            { text = "Fuel Regulator Blueprints: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [1667] = {
            { text = "Marshal Haggard's Badge: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [503] = {
            { text = "Rusted Iron Key: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
    }
    local logRows = {
        { questID = 498, title = "The Rescue", isHeader = false, level = 22 },
    }
    GetItemCount = nil
    C_Item = {
        GetItemCount = function(id)
            return bags[id] or 0
        end,
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logRows
        end,
        GetInfo = function(i)
            return logRows[i]
        end,
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
        IsOnQuest = function(id)
            for i = 1, #logRows do
                if logRows[i].questID == id then
                    return true
                end
            end
            return false
        end,
    }
    ns.LibQuestieDB = {
        Npc = {
            name = function(id)
                local names = {
                    [2427] = "Jailor Eston",
                    [2428] = "Jailor Marlgen",
                    [2431] = "Jailor Borhuin",
                    [7995] = "Vile Priestess Hexx",
                    [4723] = "Foreman Cozzle",
                    [6093] = "Dead-Tooth Jack",
                }
                return names[id]
            end,
            spawns = function()
                return nil
            end,
        },
        Object = {
            name = function(id)
                local names = {
                    [1721] = "Locked ball and chain",
                    [1722] = "Locked ball and chain",
                    [144070] = "Sharpbeak's Cage",
                    [20691] = "Cozzle's Footlocker",
                    [85563] = "Dead-tooth's Strongbox",
                }
                return names[id] or ("Object " .. tostring(id))
            end,
            spawns = function()
                return nil
            end,
        },
        Item = {
            name = function(id)
                local names = {
                    [3467] = "Dull Iron Key",
                    [3499] = "Burnished Gold Key",
                    [9472] = "Hexx's Key",
                    [5851] = "Cozzle's Key",
                    [5852] = "Fuel Regulator Blueprints",
                    [3704] = "Rusted Iron Key",
                    [6782] = "Marshal Haggard's Badge",
                    [6783] = "Dead-tooth's Key",
                }
                return names[id]
            end,
            npcDrops = function(id)
                local drops = {
                    [3467] = { 2427 },
                    [3499] = { 2428 },
                    [9472] = { 7995 },
                    [5851] = { 4723 },
                    [3704] = { 2431 },
                    [6783] = { 6093 },
                }
                return drops[id]
            end,
            objectDrops = function(id)
                if id == 5852 then
                    return { 20691 }
                end
                if id == 6782 then
                    return { 85563 }
                end
                return nil
            end,
        },
        Quest = {
            name = function(id)
                local names = {
                    [498] = "The Rescue",
                    [2994] = "Saving Sharpbeak",
                    [1182] = "Goblin Sponsorship",
                    [1667] = "Dead-tooth Jack",
                    [503] = "Gol'dir",
                }
                return names[id]
            end,
            questLevel = function()
                return 22
            end,
            requiredLevel = function()
                return 17
            end,
            objectives = function(id)
                if id == 498 then
                    return { nil, { { 1721, "Rescue Drull" }, { 1722, "Rescue Tog'thar" } } }
                end
                if id == 2994 then
                    return { nil, { { 144070, "Open Sharpbeak's Cage" } } }
                end
                if id == 1182 then
                    return { nil, nil, { { 5852 } } }
                end
                if id == 1667 then
                    return { nil, nil, { { 6782 } } }
                end
                if id == 503 then
                    return { nil, nil, { { 3704 } } }
                end
                return {}
            end,
            requiredSourceItems = function(id)
                if id == 498 then
                    return { 3467, 3499 }
                end
                if id == 2994 then
                    return { 9472 }
                end
                if id == 1182 then
                    return { 5851 }
                end
                if id == 1667 then
                    return { 6783 }
                end
                return nil
            end,
            sourceItemId = function()
                return nil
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
        },
    }
    JustLevelData.Invalidate()

    local settings = { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 22 }
    local function stepsFor(questId, level)
        logRows[1] = { questID = questId, title = "Quest", isHeader = false, level = level or 22 }
        JustLevelData.Invalidate()
        local pane = JustLevelData.PatchLog({}, settings)
        local found = {}
        for i = 1, #(pane or {}) do
            if pane[i].questId == questId and pane[i].kind ~= "turnin" then
                found[#found + 1] = pane[i]
            end
        end
        return found
    end
    local function targetIds(steps)
        local ids = {}
        for i = 1, #steps do
            local targets = steps[i].targets or {}
            for j = 1, #targets do
                if targets[j].npcId then
                    ids[#ids + 1] = targets[j].npcId
                end
            end
        end
        table.sort(ids)
        return table.concat(ids, ",")
    end
    local function hasRequired(steps, itemId)
        for i = 1, #steps do
            if steps[i].requiredSource == itemId then
                return steps[i]
            end
        end
        return nil
    end

    local rescue = stepsFor(498)
    check("The Rescue lists both key-drop jailors while the keys are missing",
        targetIds(rescue) == "2427,2428")
    local dull = hasRequired(rescue, 3467)
    local gold = hasRequired(rescue, 3499)
    check("The Rescue key steps are collect camps, not Items rows",
        dull and dull.kind == "item" and dull.targets[1] and dull.targets[1].name == "Jailor Eston"
        and gold and gold.kind == "item" and gold.targets[1] and gold.targets[1].name == "Jailor Marlgen")
    local rescueItems = JustLevelData.TargetPaneItems({ 498 }, rescue)
    check("The Rescue keys stay off Target Pane Items", rescueItems and #rescueItems == 0)

    bags[3467] = 1
    local oneKey = stepsFor(498)
    check("a held Dull Iron Key drops Jailor Eston and keeps Jailor Marlgen",
        targetIds(oneKey) == "2428" and not hasRequired(oneKey, 3467) and hasRequired(oneKey, 3499))

    bags[3467] = 0
    bags[3499] = 0
    objectives[498][1].finished = true
    objectives[498][1].numFulfilled = 1
    local afterDrull = stepsFor(498)
    check("a finished Drull rescue drops Jailor Eston even after the key is used",
        targetIds(afterDrull) == "2428" and not hasRequired(afterDrull, 3467))
    objectives[498][1].finished = false
    objectives[498][1].numFulfilled = 0

    bags[3467] = 1
    bags[3499] = 1
    local bothKeys = stepsFor(498)
    check("both held keys leave the jailors off Targets",
        targetIds(bothKeys) == "" and not hasRequired(bothKeys, 3467) and not hasRequired(bothKeys, 3499))
    bags[3467] = 0
    bags[3499] = 0

    local sharp = stepsFor(2994)
    check("Saving Sharpbeak lists Vile Priestess Hexx while the key is missing",
        targetIds(sharp) == "7995" and hasRequired(sharp, 9472))

    local goblin = stepsFor(1182)
    local cozzle = hasRequired(goblin, 5851)
    check("Goblin Sponsorship lists Foreman Cozzle while the key is missing",
        cozzle and cozzle.targets[1] and cozzle.targets[1].npcId == 4723)

    local jack = stepsFor(1667)
    local jackKey = hasRequired(jack, 6783)
    check("Dead-tooth Jack lists Dead-Tooth Jack while the key is missing",
        jackKey and jackKey.targets[1] and jackKey.targets[1].npcId == 6093)

    local goldir = stepsFor(503)
    local goldirKeys = 0
    for i = 1, #goldir do
        if goldir[i].requiredSource then
            goldirKeys = goldirKeys + 1
        end
    end
    check("Gol'dir keeps the key as its item objective without a second collect",
        goldirKeys == 0 and targetIds(goldir) == "2431")

    local keyStep = {
        questId = 498,
        kind = "item",
        detail = "Collect Dull Iron Key",
        progress = { cur = 0, max = 1 },
        requiredSource = 3467,
        inLog = true,
    }
    local rescueStep = {
        questId = 498,
        kind = "object",
        detail = "Rescue Drull",
        progress = { cur = 0, max = 1 },
        inLog = true,
    }
    logRows[1] = { questID = 498, title = "The Rescue", isHeader = false, level = 22 }
    JustLevelData.SyncProgress({ keyStep, rescueStep })
    check("a full sync does not bind a missing rescue key to Rescue Drull",
        not keyStep.objectiveDone and keyStep.progress.cur == 0 and not rescueStep.objectiveDone)
    bags[3467] = 1
    JustLevelData.SyncProgress({ keyStep, rescueStep }, { unloggedOnly = true })
    check("looting a rescue key finishes the collect so Targets can drop the jailor",
        keyStep.objectiveDone and not rescueStep.objectiveDone)
    check("a finished key collect no longer needs a target",
        not JustLevelFilter.StepNeedsTarget(keyStep))

    C_QuestLog = previousLog
    GetItemCount = previousCount
    C_Item = previousCItem
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkRescueKeyDrops()

do
    local previousScan = JustLevelProfessions.Scan
    local previousLib = ns.LibQuestieDB
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousFaction = UnitFactionGroup
    local previousLevel = UnitLevel
    local previousSkill = C_SkillInfo
    ns.LibQuestieDB = {
        Quest = {
            questLevel = function()
                return 1
            end,
        },
    }
    UnitClass = function()
        return "Rogue", "ROGUE"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitLevel = function()
        return 20
    end

    JustLevelProfessions.Scan = function()
        return {
            { name = "Alchemy", rank = 96, maxRank = 150, active = true },
            { name = "Cooking", rank = 40, maxRank = 75, active = true },
        }
    end
    JustLevelData.Invalidate()
    local _, alchemy = JustLevelData.Build({ guide = "prof-alchemy", levelsBelow = 4, levelsAbove = 2 })
    check("alchemy guide banner shows the profession skill", alchemy.skillBanner == "96 / 150" and alchemy.skillRank == 96 and alchemy.skillMax == 150 and alchemy.skillKit == "Alchemy")
    local _, cooking = JustLevelData.Build({ guide = "prof-cooking", levelsBelow = 4, levelsAbove = 2 })
    check("cooking guide banner shows that profession's skill", cooking.skillBanner == "40 / 75" and cooking.skillKit == "Cooking")
    local missing = true
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession and guide.profession ~= "Alchemy" and guide.profession ~= "Cooking" then
            local _, meta = JustLevelData.Build({ guide = guide.id, levelsBelow = 4, levelsAbove = 2 })
            if meta.skillBanner ~= "Not learned" then
                missing = false
            end
        end
    end
    check("an unlearned profession banner says not learned", missing)
    JustLevelProfessions.Scan = function()
        return {}
    end
    JustLevelData.Invalidate()
    local _, unlearned = JustLevelData.Build({ guide = "prof-alchemy", levelsBelow = 4, levelsAbove = 2 })
    check("alchemy with no skill says not learned", unlearned.skillBanner == "Not learned")

    JustLevelProfessions.Scan = previousScan
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 91, maxRank = 150, modifier = 5, tempPoints = 0 }
            end
        end,
    }
    JustLevelProfessions.Invalidate()
    JustLevelData.Invalidate()
    local lockSteps, lockMeta = JustLevelData.Build({ guide = "lockpicking", levelsBelow = 4, levelsAbove = 2 })
    check("lockpicking banner includes skill-pane bonuses", lockMeta.skillBanner == "96 / 150" and lockMeta.skillRank == 96 and lockMeta.skillMax == 150 and lockMeta.skillKit == nil)
    check("lockpicking guide still lists practice steps", type(lockSteps) == "table" and #lockSteps > 0)
    check("lockpicking stamps step progress beside its skill banner", type(lockMeta.stepTotal) == "number" and lockMeta.stepTotal >= 1 and lockMeta.stepDone ~= nil)
    local bagSteps, bagMeta = JustLevelData.Build({ guide = "redbag", levelsBelow = 10, levelsAbove = 10 })
    check("an extra guide stamps step progress", type(bagMeta.stepTotal) == "number" and bagMeta.stepTotal >= 1 and type(bagSteps) == "table" and #bagSteps > 0)
    local _, mineMeta = JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10 })
    check("a dungeon guide stamps step progress", type(mineMeta.stepTotal) == "number" and mineMeta.stepTotal >= 1)
    check("a built extra guide total is the whole chain", bagMeta.stepTotal >= #bagSteps)
    do
        local savedChain, savedCount = JustLevelGuides.ClassChain, GetItemCount
        ns.LibQuestieDB.Quest.sourceItemId = function()
            return 11136
        end
        GetItemCount = function(id)
            return id == 11136 and 1 or 0
        end
        JustLevelGuides.ClassChain = function()
            return {
                { key = "pin", questId = 3912, kind = "use", title = "Meet at the Grave", detail = "Drink",
                    item = { id = 11243, name = "Videre Elixir" }, pinItem = true },
            }
        end
        JustLevelData.Invalidate()
        local pinned = JustLevelData.Build({ guide = "linkens-sword", levelsBelow = 4, levelsAbove = 2 })
        check("a pinned guide tool is not replaced by the quest's source item",
            pinned[1] and pinned[1].item and pinned[1].item.id == 11243 and pinned[1].item.held)
        JustLevelGuides.ClassChain, GetItemCount = savedChain, savedCount
        ns.LibQuestieDB.Quest.sourceItemId = nil
        JustLevelData.Invalidate()
    end
    local _, levelMeta = JustLevelData.Build({ guide = "dynamic", levelsBelow = 4, levelsAbove = 2 })
    check("the leveling guide has no step count", levelMeta.stepTotal == nil and levelMeta.stepDone == nil)
    local _, alchemyMeta = JustLevelData.Build({ guide = "prof-alchemy", levelsBelow = 4, levelsAbove = 2 })
    check("a profession guide has no step count", alchemyMeta.stepTotal == nil)
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 149, maxRank = 150, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    local nearSteps, nearMeta = JustLevelData.Build({ guide = "lockpicking", levelsBelow = 4, levelsAbove = 2 })
    local nearZoram = false
    for i = 1, #(nearSteps or {}) do
        if nearSteps[i].questId == -63321 then
            nearZoram = true
        end
    end
    check("lockpicking banner and guide stay on 149 until the skill goes up",
        nearMeta.skillBanner == "149 / 150" and nearMeta.skillRank == 149 and nearZoram)
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 150, maxRank = 150, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    local capSteps, capMeta = JustLevelData.Build({ guide = "lockpicking", levelsBelow = 4, levelsAbove = 2 })
    local capZoram, capAngor = false, false
    for i = 1, #(capSteps or {}) do
        if capSteps[i].questId == -63321 then
            capZoram = true
        elseif capSteps[i].questId == -63313 then
            capAngor = true
        end
    end
    check("a lockpicking rebuild at 150 shows the capped bar and the next guide step",
        capMeta.skillBanner == "150 / 150" and capMeta.skillRank == 150 and capMeta.skillMax == 150
        and not capZoram and capAngor)
    local previousMap = C_Map
    local previousMemo = JustLevelFilter.mapInfoMemo
    C_Map = {
        GetMapInfo = function(id)
            local names = {
                [1429] = "Elwynn Forest",
                [1433] = "Redridge Mountains",
                [1453] = "Stormwind City",
            }
            local name = names[id]
            if not name then
                return { mapType = 3 }
            end
            return { name = name, mapType = 3, mapID = id }
        end,
    }
    JustLevelFilter.mapInfoMemo = nil
    if not (JustLevelUI and JustLevelUI.ListedGuideRows) then
        dofile("JustLevelUI.lua")
    end
    local listed = JustLevelUI.ListedGuideRows(lockSteps, 1453)
    local zones, steps = 0, 0
    for i = 1, #listed do
        if listed[i].zone then
            zones = zones + 1
        elseif listed[i].step then
            steps = steps + 1
        end
    end
    check("the lockpicking guide lists its next steps and zone banners",
        steps == #lockSteps and steps > 0 and zones > 0)
    C_Map = previousMap
    JustLevelFilter.mapInfoMemo = previousMemo

    C_SkillInfo = {
        GetSkillLineInfoByID = function()
            return nil
        end,
    }
    JustLevelData.Invalidate()
    local _, unknownLock = JustLevelData.Build({ guide = "lockpicking", levelsBelow = 4, levelsAbove = 2 })
    check("unlearned lockpicking says not learned", unknownLock.skillBanner == "Not learned" and (unknownLock.skillMax or 0) == 0)

    local _, dungeon = JustLevelData.Build({ guide = "deadmines", levelsBelow = 10, levelsAbove = 10 })
    check("a dungeon guide has no skill banner", dungeon.skillBanner == nil)

    JustLevelProfessions.Scan = previousScan
    ns.LibQuestieDB = previousLib
    UnitClass = previousClass
    UnitRace = previousRace
    UnitFactionGroup = previousFaction
    UnitLevel = previousLevel
    C_SkillInfo = previousSkill
    JustLevelProfessions.Invalidate()
    JustLevelData.Invalidate()
end

do
    local previousFaction = UnitFactionGroup
    local previousLevel = UnitLevel
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousLib = ns.LibQuestieDB
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitLevel = function()
        return 20
    end
    UnitClass = function()
        return "Warrior", "WARRIOR"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    ns.LibQuestieDB = {
        Quest = {
            questLevel = function()
                return 1
            end,
            name = function()
                return "Quest"
            end,
        },
    }
    JustLevelData.Invalidate()
    local bag = JustLevelData.Build({ guide = "sleepingbag", levelsBelow = 10, levelsAbove = 10 })
    local first = bag[1]
    local skip = {}
    if first then
        JustLevelFilter.SetQuestSkipped(skip, first.questId, first.key, true)
    end
    JustLevelData.Invalidate()
    local skippedBag = JustLevelData.Build({
        guide = "sleepingbag",
        levelsBelow = 10,
        levelsAbove = 10,
        skip = skip,
    })
    local panel = JustLevelFilter.SplitSkipped(
        skippedBag,
        1429,
        JustLevelFilter.MapParent,
        JustLevelFilter.MapKind,
        JustLevelFilter.SkipPanelAnyZone("sleepingbag")
    )
    check("a skipped sleeping bag quest stays on the guide so it can be unskipped",
        first ~= nil and skippedBag[#skippedBag] and skippedBag[#skippedBag].skipped
        and skippedBag[#skippedBag].questId == first.questId)
    check("a skipped non-leveling guide quest has an unskip row while the player is elsewhere",
        #panel == 1 and panel[1].questId == (first and first.questId))
    check("that same skip stays off the leveling zone panel",
        first ~= nil and first.map ~= 1429
        and #JustLevelFilter.SplitSkipped(skippedBag, 1429, JustLevelFilter.MapParent, JustLevelFilter.MapKind) == 0)

    UnitFactionGroup = previousFaction
    UnitLevel = previousLevel
    UnitClass = previousClass
    UnitRace = previousRace
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end

do
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousFaction = UnitFactionGroup
    local previousLevel = UnitLevel
    local previousLog = C_QuestLog
    local previousLib = ns.LibQuestieDB
    local previousFlagged = IsQuestFlaggedCompleted
    local done = {
        [91858] = true, [91859] = true, [91860] = true, [91861] = true,
        [91862] = true, [96204] = true, [95034] = true,
    }
    UnitClass = function()
        return "Paladin", "PALADIN"
    end
    UnitRace = function()
        return "Undead", "Scourge"
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitLevel = function()
        return 40
    end
    IsQuestFlaggedCompleted = function(id)
        return done[id] and true or false
    end
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 95036, isHeader = false, title = "A Moon-Kissed Blade", isComplete = 0, level = 25 }
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    ns.LibQuestieDB = {
        Quest = {
            questLevel = function(id)
                if id == 95042 then
                    return 25
                end
                return 25
            end,
        },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local steps = JustLevelData.Build({
        guide = "class-95140-16",
        levelsBelow = 2,
        levelsAbove = 2,
        playerLevel = 40,
    })
    local korPickup
    for i = 1, #steps do
        if steps[i].questId == 95042 and steps[i].kind == "pickup" then
            korPickup = steps[i]
        end
    end
    check("the old fire-eye guide still lists seeking the kor gem outside the level window",
        korPickup and korPickup.npcId == 259649)
    check("auto-grab still refuses seeking the kor gem outside the level window",
        korPickup and not JustLevelData.AllowAutoGrab(korPickup, {
            playerLevel = 40,
            levelsBelow = 2,
            levelsAbove = 2,
        }))
    UnitClass = previousClass
    UnitRace = previousRace
    UnitFactionGroup = previousFaction
    UnitLevel = previousLevel
    C_QuestLog = previousLog
    ns.LibQuestieDB = previousLib
    IsQuestFlaggedCompleted = previousFlagged
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end

function checkJournalDungeonPickups()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local rows = {
        [4145] = {
            name = "Larion and Muigin",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 178,
            startedBy = { { 9118 } },
            finishedBy = { { 9118 } },
        },
        [4147] = {
            name = "Marvon's Workshop",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 178,
            preQuestSingle = { 4145 },
            startedBy = { { 9118 } },
            finishedBy = { { 8496 } },
        },
        [4146] = {
            name = "Zapper Fuel",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 178,
            preQuestSingle = { 4147 },
            startedBy = { { 8496 } },
            finishedBy = { { 9118 } },
            objectives = { nil, nil, { { 11318, 5 } } },
        },
        [4141] = {
            name = "Muigin and Larion",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 77,
            startedBy = { { 9119 } },
            finishedBy = { { 9119 } },
        },
        [4142] = {
            name = "A Visit to Gregan",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 77,
            preQuestSingle = { 4141 },
            startedBy = { { 9119 } },
            finishedBy = { { 7775 } },
        },
        [4143] = {
            name = "Haze of Evil",
            level = 52,
            requiredLevel = 47,
            zone = 490,
            races = 77,
            preQuestSingle = { 4142 },
            startedBy = { { 7775 } },
            finishedBy = { { 9119 } },
            objectives = { nil, nil, { { 11318, 5 } } },
        },
        [5527] = {
            name = "A Reliquary of Purity",
            level = 60,
            requiredLevel = 56,
            zone = 493,
            startedBy = { { 11801 } },
            finishedBy = { { 11801 } },
        },
        [5526] = {
            name = "Shards of the Felvine",
            level = 60,
            requiredLevel = 56,
            zone = 493,
            preQuestSingle = { 5527 },
            startedBy = { { 11801 } },
            finishedBy = { { 11801 } },
            objectives = { nil, nil, { { 18540, 1 } } },
        },
        [2927] = {
            name = "The Day After",
            level = 27,
            requiredLevel = 20,
            zone = 721,
            races = 77,
            startedBy = { { 6569 } },
            finishedBy = { { 1268 } },
        },
        [2926] = {
            name = "Gnogaine",
            level = 27,
            requiredLevel = 20,
            zone = 721,
            races = 77,
            startedBy = { { 1268 } },
            finishedBy = { { 1268 } },
        },
        [2962] = {
            name = "The Only Cure is More Green Glow",
            level = 30,
            requiredLevel = 20,
            zone = 721,
            races = 77,
            preQuestSingle = { 2926 },
            startedBy = { { 1268 } },
            finishedBy = { { 1268 } },
            objectives = { nil, nil, { { 9365, 1 } } },
        },
    }
    local npcs = {
        [9118] = { 490, 0.455, 0.087 },
        [9119] = { 490, 0.429, 0.096 },
        [8496] = { 17, 0.625, 0.387 },
        [7775] = { 357, 0.451, 0.256 },
        [11801] = { 493, 0.517, 0.451 },
        [5226] = { 1477, 0.400, 0.400 },
        [6569] = { 1537, 0.692, 0.505 },
        [1268] = { 1, 0.459, 0.494 },
        [6219] = { 721, 0.400, 0.500 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [490] = 1449, [17] = 1413, [357] = 1444, [493] = 1450, [1477] = 1435, [2557] = 1444, [1537] = 1455, [1] = 1426, [721] = 1426 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 4145, 4147, 4146, 4141, 4142, 4143, 5527, 5526, 2927, 2926, 2962 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
            objectives = function(id) return field(id, "objectives") end,
        },
        Npc = {
            name = function(id)
                local names = {
                    [9118] = "Larion",
                    [9119] = "Muigin",
                    [8496] = "Liv Rizzlefix",
                    [7775] = "Gregan Brewspewer",
                    [11801] = "Rabine Saturna",
                    [5226] = "Murk Worm",
                    [6569] = "Gnoarn",
                    [1268] = "Ozzie Togglevolt",
                    [6219] = "Corrosive Lurker",
                }
                return names[id] or "Someone"
            end,
            spawns = function(id)
                local spot = npcs[id]
                if not spot then
                    return nil
                end
                return { [spot[1]] = { { spot[2] * 100, spot[3] * 100 } } }
            end,
        },
        Item = {
            name = function(id)
                if id == 11318 then
                    return "Atal'ai Haze"
                end
                if id == 18501 then
                    return "Felvine Shard"
                end
                if id == 18540 then
                    return "Sealed Reliquary of Purity"
                end
                if id == 9365 then
                    return "High Potency Radioactive Fallout"
                end
            end,
            npcDrops = function(id)
                if id == 11318 then
                    return { 5226 }
                end
                if id == 9365 then
                    return { 6219 }
                end
            end,
            objectDrops = function(id)
                if id == 18501 then
                    return { 179559 }
                end
            end,
        },
        Object = {
            spawns = function(id)
                if id == 179559 then
                    return { [2557] = { { 59.0, 40.0 } } }
                end
            end,
            name = function(id)
                if id == 179559 then
                    return "Felvine Shard"
                end
            end,
        },
    }
    Questie = nil
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 1477 or areaId == 2557 or areaId == 721
                end,
                GetUiMapIdByAreaId = function(_, id)
                    local maps = {
                        [490] = 1449, [17] = 1413, [357] = 1444, [493] = 1450,
                        [1477] = 1435, [2557] = 1444, [1537] = 1455, [1] = 1426, [721] = 1426,
                    }
                    return maps[id]
                end,
            }
        end,
    }
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    local done = {}
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    local function build(guide, level, faction)
        UnitLevel = function()
            return level
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            if faction == "Horde" then
                return "Orc", "Orc"
            end
            return "Human", "Human"
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        return JustLevelData.Build({
            guide = guide,
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = level,
        })
    end
    local hordeStart = build("sunken-temple", 52, "Horde")
    check("the sunken temple recommends Larion and Muigin",
        findStep(hordeStart, 4145, "pickup") ~= nil)
    check("Zapper Fuel stays off until the Horde haze chain is turned in",
        findStep(hordeStart, 4146, "pickup") == nil)
    done[4145] = true
    local workshop = build("sunken-temple", 52, "Horde")
    check("the sunken temple recommends Marvon's Workshop after Larion and Muigin",
        findStep(workshop, 4147, "pickup") ~= nil)
    done[4147] = true
    local zapper = build("sunken-temple", 52, "Horde")
    check("the sunken temple recommends Zapper Fuel after the Horde haze chain",
        findStep(zapper, 4146, "pickup") ~= nil)
    local allianceStart = build("sunken-temple", 52, "Alliance")
    check("the sunken temple recommends Muigin and Larion",
        findStep(allianceStart, 4141, "pickup") ~= nil)
    check("Haze of Evil stays off until the Alliance haze chain is turned in",
        findStep(allianceStart, 4143, "pickup") == nil)
    done[4141] = true
    done[4142] = true
    local haze = build("sunken-temple", 52, "Alliance")
    check("the sunken temple recommends Haze of Evil after the Alliance haze chain",
        findStep(haze, 4143, "pickup") ~= nil)
    local maul = build("dire-maul", 56, "Alliance")
    check("Dire Maul recommends A Reliquary of Purity",
        findStep(maul, 5527, "pickup") ~= nil)
    check("Shards of the Felvine stays off until A Reliquary of Purity is turned in",
        findStep(maul, 5526, "pickup") == nil)
    done[5527] = true
    local felvine = build("dire-maul", 56, "Alliance")
    check("Dire Maul recommends Shards of the Felvine after the reliquary",
        findStep(felvine, 5526, "pickup") ~= nil)
    local felvineStep = findStep(felvine, 5526, "pickup")
    check("Shards of the Felvine stays a dungeon pickup",
        felvineStep and not felvineStep.beforeDungeon)
    local gnomer = build("gnomeregan", 30, "Alliance")
    check("Gnomeregan recommends The Day After",
        findStep(gnomer, 2927, "pickup") ~= nil)
    check("Gnomeregan recommends Gnogaine",
        findStep(gnomer, 2926, "pickup") ~= nil)
    check("The Only Cure is More Green Glow stays off until Gnogaine is turned in",
        findStep(gnomer, 2962, "pickup") == nil)
    done[2926] = true
    local glow = build("gnomeregan", 30, "Alliance")
    check("Gnomeregan recommends The Only Cure is More Green Glow after Gnogaine",
        findStep(glow, 2962, "pickup") ~= nil)
    local glowStep = findStep(glow, 2962, "pickup")
    check("The Only Cure is More Green Glow stays a dungeon pickup",
        glowStep and not glowStep.beforeDungeon)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkJournalDungeonPickups()

function checkRuinsFrightenedRequest()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousClass = UnitClass
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [130] = 1421, [16611] = 1458 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 92401 }
            end,
            name = function(id)
                if id == 92401 then
                    return "A Frightened Request"
                end
            end,
            questLevel = function(id)
                if id == 92401 then
                    return 22
                end
            end,
            requiredLevel = function(id)
                if id == 92401 then
                    return 15
                end
            end,
            zoneOrSort = function(id)
                if id == 92401 then
                    return 16611
                end
                return 0
            end,
            requiredRaces = function(id)
                if id == 92401 then
                    return 178
                end
            end,
            startedBy = function(id)
                if id == 92401 then
                    return { { 250686 } }
                end
            end,
            finishedBy = function(id)
                if id == 92401 then
                    return { { 250686 } }
                end
            end,
            triggerEnd = function(id)
                if id == 92401 then
                    return { "Investigate the disappearance of Edward Heartweaver in the Ruins of Lordaeron.", { [16611] = { { -1, -1 } } } }
                end
            end,
        },
        Npc = {
            name = function(id)
                if id == 250686 then
                    return "Tabitha Heartweaver"
                end
            end,
            spawns = function(id)
                if id == 250686 then
                    return { [130] = { { 44.52, 43.02 } } }
                end
            end,
        },
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = { [92401] = true } }
            end
        end,
    }
    C_QuestLog = {
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    local function build(faction, race)
        UnitLevel = function()
            return 15
        end
        UnitClass = function()
            return "WARRIOR", "WARRIOR"
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            return race, race
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 8 do
            local built, meta = JustLevelData.Build({
                guide = "ruins-of-lordaeron",
                levelsBelow = 4,
                levelsAbove = 2,
                playerLevel = 15,
            })
            steps = built
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}
    end
    check("ruins of lordaeron claims a frightened request",
        JustLevelData.DungeonOwnsQuest("ruins-of-lordaeron", 92401) == true)
    check("a horde character sees a frightened request on the ruins guide",
        findStep(build("Horde", "Orc"), 92401, "pickup") ~= nil)
    check("an alliance character does not see a frightened request",
        findStep(build("Alliance", "Human"), 92401) == nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    UnitClass = previousClass
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkRuinsFrightenedRequest()

function checkRuinsFollowUpsBeforeTurnIn()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousClass = UnitClass
    local horde = 8589934770
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [85] = 1420, [130] = 1421, [1497] = 1458 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 451, 95216, 99156, 92422, 92401 }
            end,
            name = function(id)
                if id == 451 then
                    return "A Recipe For Death"
                end
                if id == 95216 then
                    return "The New Plague"
                end
                if id == 99156 then
                    return "Rear Guard Patrol"
                end
                if id == 92422 then
                    return "The Wrath of Rath'mael"
                end
                if id == 92401 then
                    return "A Frightened Request"
                end
            end,
            questLevel = function(id)
                if id == 451 then
                    return 18
                end
                if id == 99156 then
                    return 13
                end
                if id == 95216 or id == 92422 or id == 92401 then
                    return 22
                end
            end,
            requiredLevel = function(id)
                if id == 451 or id == 99156 then
                    return 6
                end
                if id == 95216 or id == 92422 or id == 92401 then
                    return 15
                end
            end,
            zoneOrSort = function(id)
                if id == 451 then
                    return 130
                end
                if id == 99156 then
                    return 85
                end
                if id == 95216 or id == 92422 or id == 92401 then
                    return 16611
                end
                return 0
            end,
            requiredRaces = function(id)
                if id == 451 or id == 95216 or id == 99156 or id == 92422 or id == 92401 then
                    return horde
                end
            end,
            preQuestSingle = function(id)
                if id == 95216 then
                    return { 451 }
                end
                if id == 92422 then
                    return { 99156 }
                end
            end,
            startedBy = function(id)
                if id == 451 or id == 99156 then
                    return { { 1495 } }
                end
                if id == 95216 then
                    return { { 11835 } }
                end
                if id == 92422 then
                    return { { 251001 } }
                end
                if id == 92401 then
                    return { { 250686 } }
                end
            end,
            finishedBy = function(id)
                if id == 451 then
                    return { { 2055 } }
                end
                if id == 99156 then
                    return { { 1495 } }
                end
                if id == 95216 then
                    return { { 11835 } }
                end
                if id == 92422 then
                    return { { 251001 } }
                end
                if id == 92401 then
                    return { { 250686 } }
                end
            end,
        },
        Npc = {
            name = function(id)
                if id == 11835 then
                    return "Theodore Griffs"
                end
                if id == 251001 then
                    return "Deathguard Kristof"
                end
                if id == 250686 then
                    return "Tabitha Heartweaver"
                end
                if id == 1495 then
                    return "Deathguard Linnea"
                end
                if id == 2055 then
                    return "Master Apothecary Faranell"
                end
            end,
            spawns = function(id)
                if id == 11835 then
                    return { [1497] = { { 46.31, 71.91 } } }
                end
                if id == 251001 then
                    return { [85] = { { 65.25, 60.2 } } }
                end
                if id == 250686 then
                    return { [130] = { { 44.52, 43.02 } } }
                end
                if id == 1495 then
                    return { [85] = { { 65.5, 60.2 } } }
                end
                if id == 2055 then
                    return { [1497] = { { 48.8, 69.3 } } }
                end
            end,
        },
    }
    -- Questie omits a follow-up until its prerequisite is turned in.
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = { [451] = true, [99156] = true, [92401] = true } }
            end
        end,
    }
    C_QuestLog = {
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    local function build(faction, race, level)
        UnitLevel = function()
            return level or 18
        end
        UnitClass = function()
            return "WARRIOR", "WARRIOR"
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            return race, race
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.Invalidate()
        local steps, builtMeta
        for _ = 1, 8 do
            local built, meta = JustLevelData.Build({
                guide = "ruins-of-lordaeron",
                levelsBelow = 4,
                levelsAbove = 2,
                playerLevel = level or 18,
            })
            steps = built
            builtMeta = meta
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}, builtMeta
    end
    local hordeSteps = build("Horde", "Orc", 18)
    check("a horde character does not see The New Plague before A Recipe For Death is turned in",
        findStep(hordeSteps, 95216, "pickup") == nil)
    check("a horde character does not see The Wrath of Rath'mael before Rear Guard Patrol is turned in",
        findStep(hordeSteps, 92422, "pickup") == nil)
    check("auto-grab waits to take The New Plague until A Recipe For Death is turned in",
        JustLevelData.AllowAutoGrab({
            questId = 95216,
            title = "The New Plague",
            questLevel = 22,
            dungeonPickup = true,
        }, {
            guide = "ruins-of-lordaeron",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 18,
        }) == false)
    check("auto-grab waits to take The Wrath of Rath'mael until Rear Guard Patrol is turned in",
        JustLevelData.AllowAutoGrab({
            questId = 92422,
            title = "The Wrath of Rath'mael",
            questLevel = 22,
            dungeonPickup = true,
        }, {
            guide = "ruins-of-lordaeron",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 18,
        }) == false)
    C_QuestLog.IsQuestFlaggedCompleted = function(id)
        return id == 451 or id == 99156
    end
    local early, earlyMeta = build("Horde", "Orc", 14)
    check("The New Plague still shows before its required level",
        findStep(early, 95216, "pickup") ~= nil)
    check("The Wrath of Rath'mael still shows before its required level",
        findStep(early, 92422, "pickup") ~= nil)
    check("the ruins guide warns that level 15 is needed",
        earlyMeta and type(earlyMeta.levelWarning) == "string"
        and earlyMeta.levelWarning:find("You need to be level 15 to grab these quests:\n", 1, true) == 1
        and earlyMeta.levelWarning:find("\n- The New Plague", 1, true) ~= nil
        and earlyMeta.levelWarning:find("\n- The Wrath of Rath'mael", 1, true) ~= nil)
    check("auto-grab still waits for The New Plague's required level",
        JustLevelData.AllowAutoGrab(findStep(early, 95216, "pickup"), {
            guide = "ruins-of-lordaeron",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 14,
        }) == false)
    C_QuestLog.IsQuestFlaggedCompleted = function()
        return false
    end
    local alliance = build("Alliance", "Human", 18)
    check("an alliance character does not see The New Plague",
        findStep(alliance, 95216) == nil)
    check("an alliance character does not see The Wrath of Rath'mael",
        findStep(alliance, 92422) == nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    UnitClass = previousClass
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkRuinsFollowUpsBeforeTurnIn()

function checkGuideFollowUpsBeforeTurnIn()
    local previousLib = ns.LibQuestieDB
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousClass = UnitClass
    local previousScan = JustLevelProfessions.Scan
    local previousSkill = C_SkillInfo
    local previousFlagged = IsQuestFlaggedCompleted
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local warrior = 1
    local rogue = 8
    local quests = {
        [1638] = { name = "A Warrior's Training", level = 10, required = 10, classes = warrior },
        [1639] = { name = "Bartleby the Drunk", level = 10, required = 10, classes = warrior, pre = { 1638 } },
        [1640] = { name = "Beat Bartleby", level = 10, required = 10, classes = warrior, pre = { 1639 } },
        [1665] = { name = "Bartleby's Mug", level = 10, required = 10, classes = warrior, pre = { 1640 } },
        [1666] = { name = "Marshal Haggard", level = 10, required = 10, classes = warrior, pre = { 1665 } },
        [1667] = { name = "Dead-tooth Jack", level = 10, required = 10, classes = warrior, pre = { 1666 } },
        [2300] = { name = "SI:7", level = 16, required = 16, classes = rogue },
        [2281] = { name = "Redridge Rendezvous", level = 16, required = 16, classes = rogue, pre = { 2300 } },
        [2282] = { name = "Alther's Mill", level = 20, required = 16, classes = rogue, pre = { 2281 } },
        [6610] = { name = "Clamlette Surprise", level = 45, required = 35, pre = { 6609 }, skill = { 185, 225 } },
        [6609] = { name = "A Cooking Lead-in", level = 35, required = 35 },
    }
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 1638, 1639, 1640, 1665, 1666, 1667, 2300, 2281, 2282, 6610, 6609 }
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level
            end,
            requiredLevel = function(id)
                return quests[id] and quests[id].required
            end,
            requiredClasses = function(id)
                return quests[id] and quests[id].classes
            end,
            requiredSkill = function(id)
                return quests[id] and quests[id].skill
            end,
            preQuestSingle = function(id)
                return quests[id] and quests[id].pre
            end,
        },
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 0
        end,
        GetInfo = function()
            return nil
        end,
        IsQuestFlaggedCompleted = function()
            return false
        end,
        IsOnQuest = function()
            return false
        end,
    }
    IsQuestFlaggedCompleted = function()
        return false
    end
    local function asPlayer(className, classToken, race, faction, level)
        UnitClass = function()
            return className, classToken
        end
        UnitRace = function()
            return race, race
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitLevel = function()
            return level
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
    end
    local function build(guide, level)
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        return JustLevelData.Build({
            guide = guide,
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = level,
        }) or {}
    end

    asPlayer("Warrior", "WARRIOR", "Human", "Alliance", 10)
    local defense = build("class-1667-all", 10)
    check("the defensive guide keeps Dead-tooth Jack off until Marshal Haggard is turned in",
        findStep(defense, 1667) == nil and findStep(defense, 1639) == nil and findStep(defense, 1638) ~= nil)
    check("auto-grab waits to take Dead-tooth Jack until Marshal Haggard is turned in",
        JustLevelData.AllowAutoGrab({
            questId = 1667,
            title = "Dead-tooth Jack",
            questLevel = 10,
        }, {
            guide = "class-1667-all",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 10,
        }) == false)
    asPlayer("Warrior", "WARRIOR", "Human", "Alliance", 9)
    local earlyDefense, earlyMeta = JustLevelData.Build({
        guide = "class-1667-all",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 9,
    })
    check("the defensive guide still names its start level before the chain opens",
        earlyMeta and earlyMeta.note == "Starts at level 10." and findStep(earlyDefense or {}, 1667) == nil
        and findStep(earlyDefense or {}, 1639) == nil and findStep(earlyDefense or {}, 1638) ~= nil)
    asPlayer("Mage", "MAGE", "Human", "Alliance", 10)
    local mageDefense = build("class-1667-all", 10)
    check("a mage does not see the warrior defensive chain",
        findStep(mageDefense, 1667) == nil and findStep(mageDefense, 1639) == nil)

    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 1, maxRank = 80, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    asPlayer("Rogue", "ROGUE", "Human", "Alliance", 16)
    local locks = build("lockpicking", 16)
    check("the lockpicking guide keeps Alther's Mill off until Redridge Rendezvous is turned in",
        findStep(locks, 2282) == nil and findStep(locks, 2300) ~= nil)
    check("auto-grab waits to take Alther's Mill until Redridge Rendezvous is turned in",
        JustLevelData.AllowAutoGrab({
            questId = 2282,
            title = "Alther's Mill",
            questLevel = 20,
        }, {
            guide = "lockpicking",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 16,
        }) == false)
    asPlayer("Rogue", "ROGUE", "Dwarf", "Alliance", 16)
    local dwarfLocks = build("lockpicking", 16)
    check("a dwarf lockpicking guide does not list the human SI:7 quest",
        findStep(dwarfLocks, 2300) == nil)
    check("a dwarf lockpicking guide keeps Kingly Shakedown off until To Hulfdan is turned in",
        findStep(dwarfLocks, 2298) == nil and findStep(dwarfLocks, 2299) ~= nil)

    JustLevelProfessions.Scan = function()
        return {
            { name = "Cooking", rank = 225, maxRank = 225, active = true },
        }
    end
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = {} }
            end
        end,
    }
    asPlayer("Warrior", "WARRIOR", "Human", "Alliance", 35)
    local cooking = build("prof-cooking", 35)
    check("the cooking guide keeps Clamlette Surprise off until its prerequisite is turned in",
        findStep(cooking, 6610, "pickup") == nil)
    check("auto-grab waits to take Clamlette Surprise until its prerequisite is turned in",
        JustLevelData.AllowAutoGrab({
            questId = 6610,
            title = "Clamlette Surprise",
            questLevel = 45,
        }, {
            guide = "prof-cooking",
            levelsBelow = 4,
            levelsAbove = 2,
            playerLevel = 35,
        }) == false)
    asPlayer("Warrior", "WARRIOR", "Human", "Alliance", 34)
    local earlyCook = build("prof-cooking", 34)
    check("Clamlette Surprise stays off the cooking guide before level 35",
        findStep(earlyCook, 6610) == nil)
    JustLevelProfessions.Scan = function()
        return {
            { name = "Cooking", rank = 224, maxRank = 225, active = true },
        }
    end
    asPlayer("Warrior", "WARRIOR", "Human", "Alliance", 35)
    local lowSkill = build("prof-cooking", 35)
    check("Clamlette Surprise stays off the cooking guide before 225 cooking",
        findStep(lowSkill, 6610) == nil)

    ns.LibQuestieDB = previousLib
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    UnitClass = previousClass
    JustLevelProfessions.Scan = previousScan
    C_SkillInfo = previousSkill
    IsQuestFlaggedCompleted = previousFlagged
    Questie = previousQuestie
    QuestieLoader = previousLoader
    JustLevelProfessions.Invalidate()
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkGuideFollowUpsBeforeTurnIn()

check("dungeon drops claim the steps that are not zoned to the instance", (function()
    local items = JustLevelData.foreverQuestItems
    return items[1740] and items[1740][1] == 6914 and items[1740][2] == 6915
        and items[96264][1] == 274463 and items[79360][1] == 274463
        and items[7848][1] == 18412 and items[6821][1] == 17322
        and items[1956][1] == 8053 and items[95036][1] == 6994 and items[95036][2] == 267361
        and items[8232][1] == 20019 and items[9053][1] == 22444 and items[8258][1] == 18880
        and items[84330][1] == 227690
end)())

function checkUnendingTormentVendors()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousClass = UnitClass
    local previousMap = C_Map
    local horde = 8589934770
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [1497] = 1458, [16611] = 1458 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 97291 }
            end,
            name = function(id)
                if id == 97291 then
                    return "Unending Torment"
                end
            end,
            questLevel = function(id)
                if id == 97291 then
                    return 21
                end
            end,
            requiredLevel = function(id)
                if id == 97291 then
                    return 15
                end
            end,
            zoneOrSort = function(id)
                if id == 97291 then
                    return 16611
                end
                return 0
            end,
            requiredRaces = function(id)
                if id == 97291 then
                    return horde
                end
            end,
            startedBy = function(id)
                if id == 97291 then
                    return { { 2055 } }
                end
            end,
            finishedBy = function(id)
                if id == 97291 then
                    return { { 2055 } }
                end
            end,
            objectives = function(id)
                if id ~= 97291 then
                    return nil
                end
                return {
                    nil,
                    { { 673933 } },
                    { { 281246 }, { 281300 }, { 8923 } },
                }
            end,
        },
        Npc = {
            name = function(id)
                if id == 2055 then
                    return "Master Apothecary Faranell"
                end
                if id == 4554 then
                    return "Tawny Grisette"
                end
                if id == 4585 then
                    return "Ezekiel Graves"
                end
                if id == 1325 then
                    return "Jasper Fel"
                end
            end,
            friendlyToFaction = function(id)
                if id == 4554 or id == 4585 or id == 2055 then
                    return "H"
                end
                if id == 1325 then
                    return "A"
                end
            end,
            spawns = function(id)
                if id == 2055 then
                    return { [1497] = { { 48.8, 69.3 } } }
                end
                if id == 4554 then
                    return { [1497] = { { 65.2, 49.8 } } }
                end
                if id == 4585 then
                    return { [1497] = { { 75.2, 51.2 } } }
                end
                if id == 1325 then
                    return { [1519] = { { 80.3, 70.1 } } }
                end
            end,
        },
        Item = {
            name = function(id)
                if id == 281246 then
                    return "Toxic Skullcap"
                end
                if id == 281300 then
                    return "Blisterweed"
                end
                if id == 8923 then
                    return "Essence of Agony"
                end
            end,
            vendors = function(id)
                if id == 281246 then
                    return { 4554 }
                end
                if id == 8923 then
                    return { 1325, 4585 }
                end
            end,
            npcDrops = function()
                return nil
            end,
            objectDrops = function(id)
                if id == 281300 then
                    return { 673933 }
                end
            end,
        },
        Object = {
            name = function(id)
                if id == 673933 then
                    return "Blisterweed"
                end
            end,
            spawns = function(id)
                if id == 673933 then
                    return { [1497] = { { 54.0, 49.3 } } }
                end
            end,
        },
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = {} }
            end
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16611
                end,
                GetUiMapIdByAreaId = function(_, id)
                    if id == 1497 or id == 16611 then
                        return 1458
                    end
                end,
            }
        end,
    }
    C_Map = {
        GetBestMapForUnit = function()
            return 1458
        end,
        GetPlayerMapPosition = function()
            return { x = 0.50, y = 0.55, GetXY = function(self) return self.x, self.y end }
        end,
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return {
                questID = 97291,
                title = "Unending Torment",
                level = 21,
                isHeader = false,
                isComplete = 0,
            }
        end,
        GetQuestObjectives = function(id)
            if id ~= 97291 then
                return nil
            end
            return {
                { text = "Toxic Skullcap: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
                { text = "Blisterweed: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
                { text = "Essence of Agony: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end,
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    local function build(guide, faction, race)
        UnitLevel = function()
            return 18
        end
        UnitClass = function()
            return "WARRIOR", "WARRIOR"
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            return race, race
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 8 do
            local built, meta = JustLevelData.Build({
                guide = guide,
                levelsBelow = 4,
                levelsAbove = 2,
                playerLevel = 18,
            })
            steps = built
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}
    end
    local function buyStep(steps, text)
        for i = 1, #steps do
            local step = steps[i]
            if step.questId == 97291 and type(step.detail) == "string" and step.detail:find(text, 1, true) then
                return step
            end
        end
    end
    check("ruins of lordaeron claims Unending Torment",
        JustLevelData.DungeonOwnsQuest("ruins-of-lordaeron", 97291) == true)
    local ruins = build("ruins-of-lordaeron", "Horde", "Orc")
    local skull = buyStep(ruins, "Buy Toxic Skullcap from Tawny Grisette")
    local agony = buyStep(ruins, "Buy Essence of Agony from Ezekiel Graves")
    check("the ruins guide buys Toxic Skullcap from Tawny Grisette",
        skull ~= nil and skull.map == 1458
        and math.abs((skull.x or 0) - 0.652) < 0.002
        and math.abs((skull.y or 0) - 0.498) < 0.002)
    check("the ruins guide buys Essence of Agony from Ezekiel Graves",
        agony ~= nil and agony.map == 1458
        and math.abs((agony.x or 0) - 0.752) < 0.002
        and math.abs((agony.y or 0) - 0.512) < 0.002)
    check("the ruins guide does not send a horde player to an alliance poison vendor",
        buyStep(ruins, "Jasper Fel") == nil)
    check("the ruins guide still gathers Blisterweed",
        buyStep(ruins, "Blisterweed") ~= nil and buyStep(ruins, "Buy Blisterweed") == nil)
    JustLevelData.SyncProgress(ruins)
    check("a loot tick keeps the ruins vendor directions",
        buyStep(ruins, "Buy Toxic Skullcap from Tawny Grisette") ~= nil
        and buyStep(ruins, "Buy Essence of Agony from Ezekiel Graves") ~= nil)
    local leveling = build("dynamic", "Horde", "Orc")
    check("the leveling guide shows Unending Torment when it is in the log",
        findStep(leveling, 97291) ~= nil)
    check("the leveling guide buys Toxic Skullcap from Tawny Grisette",
        buyStep(leveling, "Buy Toxic Skullcap from Tawny Grisette") ~= nil)
    check("the leveling guide buys Essence of Agony from Ezekiel Graves",
        buyStep(leveling, "Buy Essence of Agony from Ezekiel Graves") ~= nil)
    C_QuestLog.GetNumQuestLogEntries = function()
        return 0
    end
    C_QuestLog.GetInfo = function()
        return nil
    end
    local alliance = build("ruins-of-lordaeron", "Alliance", "Human")
    check("an alliance character does not see Unending Torment",
        findStep(alliance, 97291) == nil)
    ns.LibQuestieDB.Item.vendors = function()
        return nil
    end
    C_QuestLog.GetNumQuestLogEntries = function()
        return 1
    end
    C_QuestLog.GetInfo = function()
        return {
            questID = 97291,
            title = "Unending Torment",
            level = 21,
            isHeader = false,
            isComplete = 0,
        }
    end
    local fallback = build("ruins-of-lordaeron", "Horde", "Orc")
    check("missing Questie vendors still name Tawny Grisette and Ezekiel Graves",
        buyStep(fallback, "Buy Toxic Skullcap from Tawny Grisette") ~= nil
        and buyStep(fallback, "Buy Essence of Agony from Ezekiel Graves") ~= nil)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    C_Map = previousMap
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    UnitClass = previousClass
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkUnendingTormentVendors()

do
    local previousFlagged = IsQuestFlaggedCompleted
    local previousLogFlag = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    local previousFaction = UnitFactionGroup
    local previousClass = UnitClass
    local previousRace = UnitRace
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitClass = function()
        return "Rogue", "ROGUE"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    IsQuestFlaggedCompleted = function()
        return false
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function()
            return false
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local freshMeta = { guide = "redbag" }
    JustLevelData.StampGuideProgress({}, freshMeta)
    local freshTotal = freshMeta.stepTotal
    check("an extra guide counts the whole chain before any step is done", type(freshTotal) == "number" and freshTotal >= 4 and freshMeta.stepDone == 0)
    IsQuestFlaggedCompleted = function(id)
        return id == 84137
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function(id)
            return id == 84137
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local bagMeta = { guide = "redbag" }
    JustLevelData.StampGuideProgress({ { key = "red-nami", kind = "turnin" } }, bagMeta)
    check("a finished extra step stays in the total after it leaves the pane",
        bagMeta.stepTotal == freshTotal and bagMeta.stepDone >= 1)
    local windowMeta = { guide = "redbag", stepWindow = true }
    JustLevelData.StampGuideProgress({ { key = "red-bag", kind = "turnin" } }, windowMeta)
    check("the pane window does not shrink the extra guide total", windowMeta.stepTotal == freshTotal and windowMeta.stepDone == bagMeta.stepDone)

    IsQuestFlaggedCompleted = function()
        return false
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function()
            return false
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local lockFresh = { guide = "lockpicking" }
    JustLevelData.StampGuideProgress({}, lockFresh)
    IsQuestFlaggedCompleted = function(id)
        return id == 2300
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function(id)
            return id == 2300
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local lockMeta = { guide = "lockpicking" }
    JustLevelData.StampGuideProgress({ { key = "lock-only", kind = "pickup" } }, lockMeta)
    check("lockpicking counts finished class quests and steps the pane is not showing",
        type(lockFresh.stepTotal) == "number" and lockFresh.stepTotal > 1
        and lockMeta.stepTotal == lockFresh.stepTotal and lockMeta.stepDone > 0)

    local mine = JustLevelGuides.DungeonById("deadmines")
    local prelude = mine and mine.outsideQuests and mine.outsideQuests[1]
    IsQuestFlaggedCompleted = function()
        return false
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function()
            return false
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local mineFresh = { guide = "deadmines", playerLevel = 20 }
    JustLevelData.StampGuideProgress({ { key = "mine-visible", questId = 999001, kind = "pickup" } }, mineFresh)
    IsQuestFlaggedCompleted = function(id)
        return id == prelude
    end
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = function(id)
            return id == prelude
        end
    end
    JustLevelGuides.ForgetQuestCache()
    local mineMeta = { guide = "deadmines", playerLevel = 20 }
    JustLevelData.StampGuideProgress({ { key = "mine-visible", questId = 999001, kind = "pickup" } }, mineMeta)
    check("a dungeon guide counts a finished prerequisite the pane no longer lists",
        type(prelude) == "number" and mineMeta.stepDone >= 1 and mineMeta.stepTotal == mineFresh.stepTotal and mineMeta.stepTotal > 1)
    local mineWindow = { guide = "deadmines", playerLevel = 20 }
    JustLevelData.StampGuideProgress({ { key = "mine-visible", questId = 999001, kind = "pickup" } }, mineWindow)
    check("a dungeon recount from the visible rows keeps the whole guide",
        mineWindow.stepTotal == mineMeta.stepTotal and mineWindow.stepDone == mineMeta.stepDone)

    IsQuestFlaggedCompleted = previousFlagged
    if C_QuestLog then
        C_QuestLog.IsQuestFlaggedCompleted = previousLogFlag
    end
    UnitFactionGroup = previousFaction
    UnitClass = previousClass
    UnitRace = previousRace
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end

do
    local previousLib = ns.LibQuestieDB
    local objectiveReads = 0
    local ids = {}
    for i = 1, 240 do
        ids[i] = 800000 + i
    end
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return ids
            end,
            questLevel = function()
                return 20
            end,
            zoneOrSort = function()
                return 12
            end,
            name = function(id)
                return "Catalog " .. tostring(id)
            end,
            objectives = function()
                objectiveReads = objectiveReads + 1
                return {}
            end,
        },
        Npc = {
            spawns = function()
                return nil
            end,
        },
        Object = {
            spawns = function()
                return nil
            end,
        },
        Item = {},
    }
    JustLevelData.Invalidate()
    JustLevelData.dungeonProgressQuestIds = nil
    JustLevelData.dungeonProgressQuestFresh = nil
    JustLevelData.dungeonProgressFill = nil
    JustLevelData.dungeonProgressFillId = nil
    local coldMeta = { guide = "deadmines", playerLevel = 20 }
    JustLevelData.StampGuideProgress({ { key = "mine-visible", questId = 999001, kind = "pickup" } }, coldMeta)
    check("a cold dungeon progress stamp does not scan the quest catalog",
        objectiveReads == 0 and JustLevelData.DungeonProgressFillPending())
    local guard = 0
    while JustLevelData.DungeonProgressFillPending() and guard < 400 do
        JustLevelData.ContinueDungeonProgressFill(8)
        guard = guard + 1
    end
    check("the sliced dungeon progress fill finishes",
        not JustLevelData.DungeonProgressFillPending()
        and type(JustLevelData.dungeonProgressQuestIds) == "table"
        and type(JustLevelData.dungeonProgressQuestIds.deadmines) == "table")
    local readsAfterFill = objectiveReads
    JustLevelData.Invalidate()
    objectiveReads = 0
    local warmMeta = { guide = "deadmines", playerLevel = 20 }
    JustLevelData.StampGuideProgress({ { key = "mine-visible", questId = 999001, kind = "pickup" } }, warmMeta)
    check("a quest-log progress stamp reuses cached dungeon quests",
        objectiveReads == 0 and warmMeta.stepTotal == coldMeta.stepTotal)
    check("the sliced fill is what reads the catalog objectives", readsAfterFill > 0)
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end

do
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local factReads = 0
    local ids = {}
    for i = 1, 240 do
        ids[i] = 810000 + i
    end
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return ids
            end,
            questLevel = function()
                return 20
            end,
            zoneOrSort = function()
                return 12
            end,
            name = function(id)
                return "Catalog " .. tostring(id)
            end,
            availableUntilCompleted = function()
                factReads = factReads + 1
                return nil
            end,
            preQuestSingle = function(id)
                if id == 810001 then
                    return { 810002 }
                end
                return {}
            end,
            objectives = function()
                return {}
            end,
        },
        Npc = {
            spawns = function()
                return nil
            end,
        },
        Object = {
            spawns = function()
                return nil
            end,
        },
        Item = {},
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = {} }
            end
            return nil
        end,
    }
    JustLevelData.Invalidate()
    JustLevelData.followUpQuestIds = nil
    JustLevelData.followUpQuestSource = nil
    JustLevelData.followUpFill = nil
    JustLevelData.followUpFillNeeded = nil
    factReads = 0
    JustLevelData.SpliceDungeonPickups({ { key = "mine-visible", questId = 999001, kind = "enter" } }, {
        guide = "deadmines",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 20,
    })
    check("a cold dungeon pickup splice does not read every catalog quest",
        factReads < 40 and JustLevelData.FollowUpFillPending())
    local guard = 0
    while JustLevelData.FollowUpFillPending() and guard < 400 do
        JustLevelData.ContinueFollowUpFill(8)
        guard = guard + 1
    end
    check("the sliced follow-up fill finishes",
        not JustLevelData.FollowUpFillPending()
        and type(JustLevelData.followUpQuestIds) == "table"
        and JustLevelData.followUpQuestIds[1] == 810001)
    local readsAfterFill = factReads
    JustLevelData.Invalidate()
    factReads = 0
    JustLevelData.SpliceDungeonPickups({ { key = "mine-visible", questId = 999001, kind = "enter" } }, {
        guide = "deadmines",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 20,
    })
    check("a later dungeon pickup splice reuses the follow-up list",
        factReads < 40 and not JustLevelData.FollowUpFillPending())
    check("the sliced fill is what reads the catalog quest facts", readsAfterFill >= 240)
    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    JustLevelData.Invalidate()
end

do
    local previousReward = GetQuestLogRewardXP
    GetQuestLogRewardXP = function(id)
        if id == 84135 then
            return 180
        end
        if id == 3100 then
            return 40
        end
        if id == 153 then
            return 975
        end
        return 0
    end
    check("known turn-in XP comes from the client reward", JustLevelData.KnownQuestTurnInXP(84135) == 180)
    check("a zero client reward stays unknown", JustLevelData.KnownQuestTurnInXP(84137) == nil)
    local previousLib = ns.LibQuestieDB
    local previousLevel = UnitLevel
    local previousHave = HaveQuestRewardData
    local previousLoader = QuestieLoader
    UnitLevel = function()
        return 20
    end
    HaveQuestRewardData = function()
        return false
    end
    GetQuestLogRewardXP = function()
        return 0
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "QuestXP" then
                    return nil
                end
                return {
                    db = {
                        [84150] = { 20, 1000 },
                        [84151] = { 13, 1000 },
                    },
                }
            end,
        },
    }
    check("an unaccepted quest still has Questie's XP before pickup",
        JustLevelData.KnownQuestTurnInXP(84150) == 1000)
    check("that unaccepted XP is scaled for the player's level",
        JustLevelData.KnownQuestTurnInXP(84151) == 600)
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "QuestXP" then
                return nil
            end
            return {
                GetQuestLogRewardXP = function(_, id)
                    if id == 84152 then
                        return 750
                    end
                    return 0
                end,
            }
        end,
    }
    check("Questie's own XP module answers before the quest is accepted",
        JustLevelData.KnownQuestTurnInXP(84152) == 750)
    QuestieLoader = previousLoader
    ns.LibQuestieDB = previousLib
    UnitLevel = previousLevel
    HaveQuestRewardData = previousHave
    GetQuestLogRewardXP = function(id)
        if id == 84135 then
            return 180
        end
        if id == 3100 then
            return 40
        end
        if id == 153 then
            return 975
        end
        return 0
    end
    local logged = { [84135] = true, [84137] = true, [3100] = true, [153] = true, [99901] = true }
    local function onQuest(id)
        return logged[id] and true or false
    end
    local extraTotal, extraKnown, extraMissing = JustLevelData.GuideTurnInXP("redbag", {
        { questId = 99901, kind = "turnin" },
    }, nil, onQuest)
    check("an Extra guide sums known logged turn-in XP and drops unknown quests",
        extraTotal == 180 and extraKnown == 1 and extraMissing == 2)
    local classTotal = JustLevelData.GuideTurnInXP("class-3100-1", nil, nil, onQuest)
    check("a class guide counts the logged chain quest", classTotal == 40)
    local dungeonTotal = JustLevelData.GuideTurnInXP("deadmines", {
        { questId = 153, kind = "turnin" },
        { questId = 65, kind = "pickup" },
    }, nil, onQuest)
    check("a dungeon guide counts logged quests on its steps", dungeonTotal == 975)
    local turninTotal, turninKnown, turninMissing = JustLevelData.GuideTurnInXP("turnin", {
        { questId = 153, kind = "turnin" },
        { questId = 84137, kind = "turnin" },
        { questId = 65, kind = "turnin" },
    }, nil, onQuest)
    check("Quest Turn In sums known logged turn-in XP from its steps",
        turninTotal == 975 and turninKnown == 1 and turninMissing == 1)
    check("the leveling guide adds no turn-in XP", JustLevelData.GuideTurnInXP("dynamic", {
        { questId = 153, kind = "turnin" },
    }, nil, onQuest) == 0)
    local skipped = JustLevelData.GuideTurnInXP("redbag", nil, { [84135] = true }, onQuest)
    check("a skipped Extra quest stays out of the shade", skipped == 0)
    GetQuestLogRewardXP = previousReward
end

do
    local previousLog = C_QuestLog
    local previousCount = GetNumQuestLogEntries
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 0
        end,
    }
    check("an empty quest log after reload is not ready to prune",
        JustLevelData.QuestLogReady() == false)
    C_QuestLog.GetNumQuestLogEntries = function()
        return 4
    end
    check("a populated quest log is ready to prune finished dungeon quests",
        JustLevelData.QuestLogReady() == true)
    C_QuestLog = previousLog
    GetNumQuestLogEntries = previousCount
end

function checkWailingNightmares()
    local previousLib = ns.LibQuestieDB
    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousRace = UnitRace
    local previousFlagged = IsQuestFlaggedCompleted
    local previousInside = IsInInstance
    local previousInfo = GetInstanceInfo
    local previousBoards = GetNumQuestLeaderBoards
    local previousBoard = GetQuestLogLeaderBoard
    local previousComplete = IsQuestComplete
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "The Barrens"
    end
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil
    IsQuestComplete = nil
    local rows = {
        [6981] = {
            name = "The Glowing Shard",
            level = 26,
            requiredLevel = 15,
            zone = 718,
            startedBy = { { 8418 } },
            finishedBy = { { 8418 } },
        },
        [3369] = {
            name = "In Nightmares",
            level = 25,
            requiredLevel = 15,
            zone = 17,
            races = 178,
            preQuestSingle = { 6981 },
            startedBy = { { 8418 } },
            finishedBy = { { 5769 } },
        },
        [3370] = {
            name = "In Nightmares",
            level = 25,
            requiredLevel = 15,
            zone = 17,
            races = 77,
            preQuestSingle = { 6981 },
            startedBy = { { 8418 } },
            -- A stale Classic turn-in must not move the guide's pin.
            finishedBy = { { 3516 } },
        },
    }
    local npcs = {
        [8418] = { name = "Falla Sagewind", area = 17, x = 48.2, y = 32.8 },
        [3516] = { name = "Arch Druid Fandral Staghelm", area = 1657, x = 34.8, y = 9.3 },
    }
    local maps = { [17] = 1413, [718] = 1413, [1657] = 1457, [1638] = 1456 }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [17] = 1413, [718] = 1413, [1657] = 1457, [1638] = 1456 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 3369, 3370, 6981 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return field(id, "requiredLevel") end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            preQuestSingle = function(id) return field(id, "preQuestSingle") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
        },
        Npc = {
            name = function(id)
                return npcs[id] and npcs[id].name
            end,
            spawns = function(id)
                local npc = npcs[id]
                return npc and { [npc.area] = { { npc.x, npc.y } } } or nil
            end,
        },
        Object = {},
        Item = {
            GetAllIds = function()
                return {}
            end,
        },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 718
                end,
                GetUiMapIdByAreaId = function(_, id)
                    return maps[id]
                end,
            }
        end,
    }
    Questie = nil
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    local done, logged = {}, {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            local n = 0
            for _ in pairs(logged) do
                n = n + 1
            end
            return n
        end,
        GetInfo = function(index)
            local seen = 0
            for questId in pairs(logged) do
                seen = seen + 1
                if seen == index then
                    return { questID = questId, title = field(questId, "name"), level = field(questId, "level"), isHeader = false }
                end
            end
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
    local function build(level, faction)
        UnitLevel = function()
            return level
        end
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            if faction == "Horde" then
                return "Orc", "Orc"
            end
            return "Human", "Human"
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        JustLevelData.dungeonProgressQuestIds = nil
        JustLevelData.dungeonProgressQuestFresh = nil
        local steps, meta
        for _ = 1, 8 do
            steps, meta = JustLevelData.Build({ guide = "wc", levelsBelow = 4, levelsAbove = 2 })
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}, meta or {}
    end
    local function indexOf(steps, kind, questId)
        for i = 1, #steps do
            if steps[i].kind == kind and (not questId or steps[i].questId == questId) then
                return i
            end
        end
    end
    local sides = {
        { faction = "Alliance", quest = 3370, other = 3369, npc = 4217, who = "Mathrengyl Bearwalker", map = 1457, x = 0.354, y = 0.084 },
        { faction = "Horde", quest = 3369, other = 3370, npc = 5769, who = "Arch Druid Hamuul Runetotem", map = 1456, x = 0.786, y = 0.286 },
    }
    for s = 1, #sides do
        local side = sides[s]
        done, logged = {}, {}
        local early = build(24, side.faction)
        local door = indexOf(early, "enter")
        local waiting = indexOf(early, "pickup", side.quest)
        check(side.faction .. " Wailing Caverns keeps In Nightmares off until The Glowing Shard is turned in",
            door ~= nil and waiting == nil)
        check(side.faction .. " Wailing Caverns leaves out the other faction's In Nightmares",
            findStep(early, side.other) == nil)

        done[6981] = true
        local offered = build(18, side.faction)
        local pickup = findStep(offered, side.quest, "pickup")
        check(side.faction .. " Wailing Caverns offers In Nightmares from Falla Sagewind after The Glowing Shard",
            pickup ~= nil and pickup.map == 1413 and pickup.targets[1] and pickup.targets[1].npcId == 8418)
        check(side.faction .. " In Nightmares pickup does not send the player back inside",
            indexOf(offered, "enter") == nil)
        check(side.faction .. " Wailing Caverns auto-grabs In Nightmares above the instance band",
            JustLevelData.AllowAutoGrab({ questId = side.quest, title = "In Nightmares", questLevel = 25 }, {
                guide = "wc", levelsBelow = 4, levelsAbove = 2, playerLevel = 18,
                instancePickups = {}, attunePickups = {},
            }) == true)

        logged[side.quest] = true
        local held, heldMeta = build(18, side.faction)
        local turnin = findStep(held, side.quest, "turnin")
        check(side.faction .. " In Nightmares turns in to " .. side.who,
            turnin ~= nil and turnin.detail == "Turn in to " .. side.who
            and turnin.targets[1] and turnin.targets[1].npcId == side.npc
            and turnin.map == side.map and turnin.x == side.x and turnin.y == side.y)
        check(side.faction .. " In Nightmares turn-in is the only step for that quest",
            findStep(held, side.quest, "explore") == nil and findStep(held, side.quest, "pickup") == nil
            and indexOf(held, "enter") == nil)
        check(side.faction .. " Wailing Caverns owns In Nightmares",
            JustLevelData.DungeonOwnsQuest("wc", side.quest))
        logged[side.quest] = nil
        done[side.quest] = true
        local finished, finishedMeta = build(18, side.faction)
        check(side.faction .. " Wailing Caverns finishes after In Nightmares",
            #finished == 0 and finishedMeta.finished == true
            and finishedMeta.stepTotal == heldMeta.stepTotal and finishedMeta.stepDone == finishedMeta.stepTotal)
    end

    done, logged = {}, {}
    local steps, meta = build(24, "Alliance")
    local withoutDoor = {}
    for i = 1, #steps do
        if steps[i].kind ~= "enter" then
            withoutDoor[#withoutDoor + 1] = steps[i]
        end
    end
    local bare = { guide = "wc", playerLevel = 24 }
    JustLevelData.StampGuideProgress(withoutDoor, bare)
    check("the visible entrance is left out of the dungeon step count",
        indexOf(steps, "enter") ~= nil and meta.stepTotal == bare.stepTotal and meta.stepDone == bare.stepDone)
    IsInInstance = function()
        return true
    end
    GetInstanceInfo = function()
        return "Wailing Caverns"
    end
    local inside = { guide = "wc", playerLevel = 24 }
    JustLevelData.StampGuideProgress(withoutDoor, inside)
    check("being inside the instance adds no dungeon step",
        inside.stepTotal == bare.stepTotal and inside.stepDone == bare.stepDone)
    local entry = JustLevelGuides.EntranceStep(JustLevelGuides.DungeonById("wc"), { map = 1413, x = 0.46, y = 0.365 })
    check("an instance entrance has no counted step key", JustLevelData.GuideStepKey(entry) == nil)
    local _, fallbackTotal = JustLevelData.MeasureGuideProgress({ entry, { key = "work", kind = "kill" } }, { guide = "no-such-guide" })
    check("a plain step list leaves out the instance entrance", fallbackTotal == 1)

    ns.LibQuestieDB = previousLib
    Questie = previousQuestie
    QuestieLoader = previousLoader
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitRace = previousRace
    IsQuestFlaggedCompleted = previousFlagged
    IsInInstance = previousInside
    GetInstanceInfo = previousInfo
    GetNumQuestLeaderBoards = previousBoards
    GetQuestLogLeaderBoard = previousBoard
    IsQuestComplete = previousComplete
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.Invalidate()
end
checkWailingNightmares()

function checkDungeonDatabaseAreas()
    local saved = {
        Questie = Questie,
        QuestieLoader = QuestieLoader,
        C_QuestLog = C_QuestLog,
        UnitLevel = UnitLevel,
        UnitFactionGroup = UnitFactionGroup,
        UnitRace = UnitRace,
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        IsInInstance = IsInInstance,
        GetInstanceInfo = GetInstanceInfo,
        GetNumQuestLeaderBoards = GetNumQuestLeaderBoards,
        GetQuestLogLeaderBoard = GetQuestLogLeaderBoard,
        IsQuestComplete = IsQuestComplete,
    }
    local previousLib = ns.LibQuestieDB
    Questie = nil
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Wetlands"
    end
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil
    IsQuestComplete = nil
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitRace = function()
        return "Orc", "Orc"
    end
    local function quest(name, level, zone, giver, kill)
        return {
            name = name,
            level = level,
            zone = zone,
            startedBy = { { giver } },
            finishedBy = { { giver } },
            objectives = kill and { { { kill } } } or nil,
        }
    end
    local rows = {
        [95663] = quest("Dragonmaw Rumors", 31, 16732, 13155),
        [95697] = quest("Changing Tastes", 31, 16732, 3368, 260801),
        [95682] = quest("Open the Maw", 31, 16732, 13155, 275045),
        [92343] = quest("Get to the Roots of It", 55, 16554, 5770, 900001),
        [97049] = quest("Essence of Seeping Slimes", 60, 16667, 900002, 900003),
    }
    local npcs = {
        [13155] = { name = "Deathstalker Agent", area = 11, x = 51.5, y = 59.3 },
        [3368] = { name = "Borstan", area = 1637, x = 57.2, y = 53.3 },
        [5770] = { name = "Nara Wildmane", area = 1638, x = 75.7, y = 31.6 },
        [900002] = { name = "Terrace Giver", area = 1638, x = 70, y = 30 },
        [260801] = { name = "Thicket Hunter", area = 16732, x = -1, y = -1 },
        [275045] = { name = "Dragonmaw Saboteur", area = 16732, x = -1, y = -1 },
        [900001] = { name = "Blackmaw Target", area = 16554, x = -1, y = -1 },
        [900003] = { name = "Seeping Slime", area = 16667, x = -1, y = -1 },
    }
    local maps = { [11] = 1437, [1637] = 1454, [1638] = 1456 }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [11] = 1437, [1637] = 1454, [1638] = 1456 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 92343, 95663, 95682, 95697, 97049 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return field(id, "level") end,
            requiredLevel = function(id) return rows[id] and 1 or nil end,
            zoneOrSort = function(id) return field(id, "zone") or 0 end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
            objectives = function(id) return field(id, "objectives") end,
        },
        Npc = {
            name = function(id)
                return npcs[id] and npcs[id].name
            end,
            spawns = function(id)
                local npc = npcs[id]
                return npc and { [npc.area] = { { npc.x, npc.y } } } or nil
            end,
        },
        Object = {},
        Item = {
            GetAllIds = function()
                return {}
            end,
        },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16732 or areaId == 16554 or areaId == 16667
                end,
                GetUiMapIdByAreaId = function(_, id)
                    return maps[id]
                end,
            }
        end,
    }
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.dungeonZoneMemo = nil
    local done, logged = {}, {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logged
        end,
        GetInfo = function(index)
            local questId = logged[index]
            return questId and { questID = questId, title = field(questId, "name"), level = field(questId, "level"), isHeader = false }
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
    local function build(guide, level)
        UnitLevel = function()
            return level
        end
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        JustLevelData.dungeonProgressQuestIds = nil
        JustLevelData.dungeonProgressQuestFresh = nil
        local steps, meta
        for _ = 1, 8 do
            steps, meta = JustLevelData.Build({ guide = guide, levelsBelow = 4, levelsAbove = 2 })
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}, meta or {}
    end
    local function entranceAt(steps)
        for i = 1, #steps do
            if steps[i].kind == "enter" then
                return i
            end
        end
    end
    local cases = {
        { guide = "excavation-site", level = 26, prelude = 95663, quests = { 95697, 95682 } },
        { guide = "blackmaw", level = 55, prelude = 92345, quests = { 92343 } },
        { guide = "shapers-terrace", level = 60, quests = { 97049 } },
    }
    for c = 1, #cases do
        local case = cases[c]
        local name = JustLevelGuides.DungeonById(case.guide).name
        done, logged = {}, {}
        if case.prelude then
            done[case.prelude] = true
        end
        local offered, offeredMeta = build(case.guide, case.level)
        local pickups = not offeredMeta.finished
        for q = 1, #case.quests do
            pickups = pickups and findStep(offered, case.quests[q], "pickup") ~= nil
        end
        check(name .. " offers the quests QuestieDB files under it", pickups)

        logged = case.quests
        local held, heldMeta = build(case.guide, case.level)
        local door = entranceAt(held)
        local inside = door ~= nil and not heldMeta.finished and not JustLevelData.DungeonFinished(case.guide)
        for q = 1, #case.quests do
            local questId = case.quests[q]
            local step = findStep(held, questId)
            inside = inside and step ~= nil and step.insideDungeon == true and step.inLog == true
                and JustLevelData.DungeonOwnsQuest(case.guide, questId)
        end
        check(name .. " stays open while its quests are in the log", inside)

        logged = {}
        for q = 1, #case.quests do
            done[case.quests[q]] = true
        end
        local finished, finishedMeta = build(case.guide, case.level)
        check(name .. " finishes once those quests are turned in", #finished == 0 and finishedMeta.finished == true)
    end

    ns.LibQuestieDB = previousLib
    for _, key in ipairs({ "Questie", "QuestieLoader", "C_QuestLog", "UnitLevel", "UnitFactionGroup", "UnitRace",
        "IsQuestFlaggedCompleted", "IsInInstance", "GetInstanceInfo", "GetNumQuestLeaderBoards",
        "GetQuestLogLeaderBoard", "IsQuestComplete" }) do
        _G[key] = saved[key]
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.dungeonZoneMemo = nil
    JustLevelData.dungeonProgressQuestIds = nil
    JustLevelData.dungeonProgressQuestFresh = nil
    JustLevelData.Invalidate()
end
checkDungeonDatabaseAreas()

function checkExcavationRelics()
    local globals = { "Questie", "QuestieLoader", "C_QuestLog", "UnitLevel", "UnitFactionGroup", "UnitRace",
        "IsQuestFlaggedCompleted", "IsInInstance", "GetInstanceInfo", "GetNumQuestLeaderBoards",
        "GetQuestLogLeaderBoard", "IsQuestComplete" }
    local saved = {}
    for _, key in ipairs(globals) do
        saved[key] = _G[key]
    end
    local previousLib = ns.LibQuestieDB
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Wetlands"
    end
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil
    IsQuestComplete = nil
    UnitLevel = function()
        return 26
    end
    local rows = {
        [95664] = { name = "Elder Knowledge", races = 178, startedBy = { nil, nil, { 270866 } }, finishedBy = { { 9087 } },
            nextChain = 98823, objectives = { nil, nil, { { 270866 } } } },
        [98823] = { name = "Earthen Echo", races = 178, startedBy = { { 9087 } }, finishedBy = { { 259118 } }, pre = { 95664 } },
        [95810] = { name = "Lost Relic Carry", races = 77, startedBy = { nil, nil, { 270865 } }, finishedBy = { { 1077 } },
            nextChain = 98824, objectives = { nil, nil, { { 270865 } } } },
        [98824] = { name = "Prehistoric Prism", races = 77, startedBy = { { 1077 } }, finishedBy = { { 5387 } }, pre = { 95810 },
            objectives = { nil, nil, { { 270865 } } } },
    }
    local npcs = {
        [9087] = { name = "Bashana Runetotem", area = 1638, x = 71.06, y = 34.19 },
        [259118] = { name = "Muln Earthfury", area = 215, x = 33.4, y = 22.58 },
        [1077] = { name = "Prospector Whelgar", area = 11, x = 38.81, y = 52.39 },
        [5387] = { name = "High Explorer Magellas", area = 1537, x = 69.93, y = 18.55 },
        [260326] = { name = "Relic Guardian", area = 16732, x = -1, y = -1 },
    }
    local maps = { [11] = 1437, [215] = 1412, [1537] = 1455, [1638] = 1456 }
    local starts = { [270865] = 95810, [270866] = 95664 }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [11] = 1437, [215] = 1412, [1537] = 1455, [1638] = 1456 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 95664, 95810, 98823, 98824 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return rows[id] and 31 or nil end,
            requiredLevel = function(id) return rows[id] and 24 or nil end,
            zoneOrSort = function(id) return rows[id] and 16732 or 0 end,
            requiredRaces = function(id) return field(id, "races") end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
            preQuestSingle = function(id) return field(id, "pre") end,
            nextQuestInChain = function(id) return field(id, "nextChain") end,
            objectives = function(id) return field(id, "objectives") end,
        },
        Npc = {
            name = function(id)
                return npcs[id] and npcs[id].name
            end,
            spawns = function(id)
                local npc = npcs[id]
                return npc and { [npc.area] = { { npc.x, npc.y } } } or nil
            end,
        },
        Object = {},
        Item = {
            GetAllIds = function()
                return { 270865, 270866 }
            end,
            name = function(id) return starts[id] and "Titan Relic" or nil end,
            startQuest = function(id) return starts[id] end,
            npcDrops = function(id) return starts[id] and { 260326 } or nil end,
        },
    }
    local available
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" and available then
                return { __availableQuests = available }
            end
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16732
                end,
                GetUiMapIdByAreaId = function(_, id)
                    return maps[id]
                end,
            }
        end,
    }
    local function forget()
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.dungeonZoneMemo = nil
        JustLevelData.dungeonProgressQuestIds = nil
        JustLevelData.dungeonProgressQuestFresh = nil
        JustLevelData.Invalidate()
    end
    local done, logged = {}, {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logged
        end,
        GetInfo = function(index)
            local questId = logged[index]
            return questId and { questID = questId, title = field(questId, "name"), level = 31, isHeader = false, isComplete = 1 }
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
    local function build(faction)
        UnitFactionGroup = function()
            return faction
        end
        UnitRace = function()
            local race = faction == "Horde" and "Orc" or "Human"
            return race, race
        end
        forget()
        local steps, meta
        for _ = 1, 8 do
            steps, meta = JustLevelData.Build({ guide = "excavation-site", levelsBelow = 4, levelsAbove = 2 })
            if not (meta and meta.routing) then
                break
            end
        end
        return steps or {}, meta or {}
    end
    local function at(steps, questId)
        for i = 1, #steps do
            if (questId and steps[i].questId == questId) or (not questId and steps[i].kind == "enter") then
                return i, steps[i]
            end
        end
    end
    local sides = {
        { faction = "Horde", found = 95664, follow = 98823, other = 98824, giver = 9087, keepAt = 1456,
            npc = 259118, who = "Muln Earthfury", map = 1412 },
        { faction = "Alliance", found = 95810, follow = 98824, other = 98823, giver = 1077, keepAt = 1437,
            npc = 5387, who = "High Explorer Magellas", map = 1455 },
    }
    for s = 1, #sides do
        local side = sides[s]
        local foundName, followName = rows[side.found].name, rows[side.follow].name
        for pass = 1, 2 do
            Questie = pass == 2 and { API = { isReady = true } } or nil
            available = pass == 2 and {} or nil
            done, logged = {}, {}
            local steps = build(side.faction)
            local door = at(steps)
            local foundAt, found = at(steps, side.found)
            local followAt = at(steps, side.follow)
            local label = side.faction .. (pass == 2 and " with Questie" or "")
            check(label .. " Excavation Site finds " .. foundName .. " inside the instance",
                found ~= nil and found.insideDungeon == true and door ~= nil and foundAt > door
                and found.detail == "Loot Titan Relic from Relic Guardian inside Excavation Site: Wetlands"
                and found.targets[1].npcId == 260326)
            check(label .. " Excavation Site keeps " .. followName .. " off until " .. foundName .. " is turned in",
                foundAt ~= nil and followAt == nil and at(steps, side.other) == nil)
        end
        Questie, available = nil, nil

        logged = { side.found }
        local held = build(side.faction)
        local handAt, hand = at(held, side.found)
        local followAt, follow = at(held, side.follow)
        check(followName .. " stays off while " .. foundName .. " is still in the log",
            hand ~= nil and hand.kind == "turnin" and hand.targets[1].npcId == side.giver
            and follow == nil and at(held) == nil)

        done[side.found], logged = true, {}
        local offeredFollow = findStep(build(side.faction), side.follow, "pickup")
        check(followName .. " is offered once " .. foundName .. " is turned in",
            offeredFollow ~= nil and offeredFollow.kind == "pickup")
        logged = { side.follow }
        local delivery = findStep(build(side.faction), side.follow)
        check(followName .. " is delivered to " .. side.who,
            delivery ~= nil and delivery.kind == "turnin" and delivery.map == side.map
            and delivery.targets[1].npcId == side.npc and delivery.detail == "Turn in to " .. side.who)

        done[side.follow], logged = true, {}
        local finished, finishedMeta = build(side.faction)
        check(side.faction .. " Excavation Site finishes after " .. followName,
            #finished == 0 and finishedMeta.finished == true)
    end

    ns.LibQuestieDB = previousLib
    for _, key in ipairs(globals) do
        _G[key] = saved[key]
    end
    forget()
end
checkExcavationRelics()

function checkDungeonStages()
    local globals = { "Questie", "QuestieLoader", "C_QuestLog", "UnitLevel", "UnitFactionGroup", "UnitRace",
        "UnitClass", "IsQuestFlaggedCompleted", "IsInInstance", "GetInstanceInfo", "GetNumQuestLeaderBoards",
        "GetQuestLogLeaderBoard", "IsQuestComplete", "debugprofilestop" }
    local saved = {}
    for _, key in ipairs(globals) do
        saved[key] = _G[key]
    end
    local previousLib = ns.LibQuestieDB
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Tirisfal Glades"
    end
    GetNumQuestLeaderBoards = nil
    GetQuestLogLeaderBoard = nil
    IsQuestComplete = nil
    local level = 20
    UnitLevel = function()
        return level
    end
    UnitClass = function()
        return "WARRIOR", "WARRIOR"
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitRace = function()
        return "Orc", "Orc"
    end
    local rows = {
        [880001] = { name = "Clear the Ruins", startedBy = { { 7001 } }, finishedBy = { { 7001 } },
            nextChain = 880002, objectives = { { { 7101 }, { 7102 } } },
            text = { "Ghoul slain", "Wraith slain" } },
        [880002] = { name = "Report the Ruins", startedBy = { { 7001 } }, finishedBy = { { 7002 } }, pre = { 880001 },
            objectives = { { { 7103 } } }, text = { "Banshee slain" } },
        [880003] = { name = "Next Level", req = 21, startedBy = { { 7001 } }, finishedBy = { { 7001 } } },
        [880004] = { name = "Later Level", req = 23, startedBy = { { 7001 } }, finishedBy = { { 7001 } } },
    }
    local npcs = {
        [7001] = { name = "Giver", area = 85, x = 60, y = 50 },
        [7002] = { name = "Captain", area = 85, x = 40, y = 40 },
        [7101] = { name = "Ghoul", area = 85, x = 20, y = 20 },
        [7102] = { name = "Wraith", area = 85, x = 80, y = 80 },
        [7103] = { name = "Banshee", area = 16919, x = 30, y = 70 },
    }
    local function field(id, key)
        local row = rows[id]
        return row and row[key]
    end
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [85] = 1420, [16919] = 16919 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 880001, 880002, 880003, 880004 }
            end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return rows[id] and 20 or nil end,
            requiredLevel = function(id) return rows[id] and (rows[id].req or 15) or nil end,
            zoneOrSort = function(id) return rows[id] and 16611 or 0 end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return field(id, "finishedBy") end,
            preQuestSingle = function(id) return field(id, "pre") end,
            nextQuestInChain = function(id) return field(id, "nextChain") end,
            objectives = function(id) return field(id, "objectives") end,
            objectivesText = function(id) return field(id, "text") end,
        },
        Npc = {
            name = function(id)
                return npcs[id] and npcs[id].name
            end,
            spawns = function(id)
                local npc = npcs[id]
                return npc and { [npc.area] = { { npc.x, npc.y } } } or nil
            end,
        },
        Object = {},
        Item = { GetAllIds = function() return {} end },
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = { [880001] = true } }
            end
            if name == "ZoneDB" then
                return {
                    IsDungeonZone = function(areaId)
                        return areaId == 16611 or areaId == 16919
                    end,
                    GetUiMapIdByAreaId = function(_, id)
                        return (id == 85 and 1420) or (id == 16919 and 16919) or nil
                    end,
                }
            end
        end,
    }
    local function forget()
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.dungeonZoneMemo = nil
        JustLevelData.dungeonProgressQuestIds = nil
        JustLevelData.dungeonProgressQuestFresh = nil
        JustLevelData.Invalidate()
    end
    local done, logged, ready, objectives = {}, {}, {}, {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logged
        end,
        GetInfo = function(index)
            local questId = logged[index]
            return questId and { questID = questId, title = field(questId, "name"), level = 20, isHeader = false,
                isComplete = ready[questId] and 1 or 0 }
        end,
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
        IsQuestFlaggedCompleted = function(id)
            return done[id] and true or false
        end,
    }
    IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
    local guide = "ruins-of-lordaeron"
    local function settings()
        return { guide = guide, levelsBelow = 4, levelsAbove = 2 }
    end
    forget()
    debugprofilestop = nil
    local steps, meta
    for _ = 1, 8 do
        steps, meta = JustLevelData.Build(settings())
        if not (meta and meta.routing) then
            break
        end
    end
    check("the dungeon stage fixture starts with a pickup", findStep(steps, 880001, "pickup") ~= nil)
    check("the dungeon stage fixture lists quests the player is too low to grab",
        findStep(steps, 880003, "pickup") ~= nil and findStep(steps, 880004, "pickup") ~= nil
        and meta and meta.levelWarning
            == "You need to be level 23 to grab these quests:\n- Next Level\n- Later Level")
    local _, early = JustLevelData.SwapDungeonStages(steps, settings(), meta)
    check("a quest event before the stages are ready falls back to a rebuild", early == false)

    local clock = 0
    debugprofilestop = function()
        clock = clock + 1
        return clock
    end
    local slices = 0
    while JustLevelData.ContinueDungeonStages(guide) and slices < 500 do
        slices = slices + 1
    end
    debugprofilestop = nil
    check("dungeon stages are prepared over several budgeted slices",
        slices > 1 and JustLevelData.DungeonStagesReady(guide))
    local plan = JustLevelData.dungeonGuide.stages.planFor(guide)
    local record = plan and plan.records[880001]
    check("a dungeon quest has its pickup, objectives, turn-in, and follow-up prepared",
        record ~= nil and record.pickup ~= nil and record.objectives ~= nil and #record.objectives == 2
        and record.turnin ~= nil and record.next[1] == 880002 and plan.records[880002] ~= nil)

    local same, covered = JustLevelData.SwapDungeonStages(steps, settings(), meta)
    check("an unchanged log is covered without a new list", same == nil and covered == true)

    local function swap(accepted, turnedIn)
        JustLevelGuides.ForgetQuestCache()
        local nextSteps, ok = JustLevelData.SwapDungeonStages(steps, settings(), meta, accepted, turnedIn)
        if nextSteps then
            steps = nextSteps
        end
        return nextSteps, ok
    end
    local function count(questId, kind)
        local n = 0
        for i = 1, #steps do
            if steps[i].questId == questId and (not kind or steps[i].kind == kind) then
                n = n + 1
            end
        end
        return n
    end

    logged = { 880001 }
    objectives[880001] = {
        { text = "Ghoul slain: 0/3", type = "monster", numFulfilled = 0, numRequired = 3, finished = false },
        { text = "Wraith slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
    }
    local accepted, ok = swap(880001)
    local kill = findStep(steps, 880001, "kill")
    check("accepting a dungeon quest swaps in its prepared objectives",
        ok and accepted ~= nil and count(880001, "pickup") == 0 and count(880001, "kill") == 2
        and kill.inLog == true and kill.progress and kill.progress.max > 0)

    objectives[880001][1].numFulfilled = 1
    objectives[880001][1].text = "Ghoul slain: 1/3"
    local partial, partialOk = swap()
    check("partial progress keeps the prepared objectives", partial == nil and partialOk)

    objectives[880001][1].numFulfilled = 3
    objectives[880001][1].text = "Ghoul slain: 3/3"
    objectives[880001][1].finished = true
    local moved, movedOk = swap()
    local left = findStep(steps, 880001, "kill")
    check("a finished dungeon objective moves on to the next one",
        movedOk and moved ~= nil and count(880001, "kill") == 1 and left.targets[1].npcId == 7102)

    objectives[880001][2].numFulfilled = 2
    objectives[880001][2].finished = true
    ready[880001] = true
    local finished, finishedOk = swap()
    check("completing a dungeon quest swaps in its prepared turn-in",
        finishedOk and finished ~= nil and count(880001, "kill") == 0 and count(880001, "turnin") == 1)

    done[880001] = true
    logged = {}
    local handed, handedOk = swap(nil, 880001)
    check("turning in a dungeon quest drops it and offers the follow-up",
        handedOk and handed ~= nil and count(880001) == 0 and count(880002, "pickup") == 1)

    local follow, followOk = swap(880002)
    check("an accepted follow-up swaps to its objectives before the log catches up",
        followOk and follow ~= nil and count(880002, "kill") == 1)
    logged = { 880002 }
    objectives[880002] = {
        { text = "Banshee slain: 0/1", type = "monster", numFulfilled = 0, numRequired = 1, finished = false },
    }
    local _, lateOk = swap()
    local banshee = findStep(steps, 880002, "kill")
    check("late log objectives bind onto the prepared stage",
        lateOk and banshee ~= nil and banshee.detail == "Banshee slain: 0/1")

    check("a dungeon quest above the player's level stays listed",
        count(880003, "pickup") == 1 and count(880004, "pickup") == 1
        and plan.records[880003] ~= nil and plan.records[880004] ~= nil)
    check("auto-grab still refuses a listed dungeon quest below its required level",
        JustLevelData.AllowAutoGrab(findStep(steps, 880003, "pickup"), {
            guide = guide, levelsBelow = 4, levelsAbove = 2, playerLevel = 20,
        }) == false)
    JustLevelData.NoteDungeonLevel(guide, 21)
    local _, upOk = swap()
    check("leveling up updates the dungeon warning without a rebuild",
        upOk and count(880003, "pickup") == 1 and count(880004, "pickup") == 1
        and meta.playerLevel == 21 and count(880002, "kill") == 1
        and meta.levelWarning == "You need to be level 23 to grab these quests:\n- Later Level")
    level = 23
    local _, jumpOk = swap()
    local unlockSlices = 0
    while JustLevelData.ContinueDungeonStages(guide) and unlockSlices < 500 do
        unlockSlices = unlockSlices + 1
    end
    local _, laterOk = swap()
    check("a later level-up clears the dungeon warning without a rebuild",
        jumpOk and laterOk and count(880004, "pickup") == 1 and count(880003, "pickup") == 1
        and meta.levelWarning == nil)

    local function door()
        for i = 1, #steps do
            if steps[i].kind == "enter" then
                return i
            end
        end
    end
    check("an interior objective keeps its coordinates outside the instance",
        banshee.insideDungeon == true and banshee.map == 16919 and type(banshee.x) == "number" and door() ~= nil)
    IsInInstance = function()
        return true, "party"
    end
    GetInstanceInfo = function()
        return "Ruins of Lordaeron", "party"
    end
    JustLevelData.NoteDungeonPortal(guide)
    local entered, enteredOk = swap()
    local insideBanshee = findStep(steps, 880002, "kill")
    check("entering the instance re-presents the prepared stages without the entrance",
        enteredOk and entered ~= nil and door() == nil and insideBanshee ~= nil and insideBanshee.map == 16919
        and steps[1].insideDungeon == true)
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Tirisfal Glades"
    end
    JustLevelData.NoteDungeonPortal(guide)
    local left, leftOk = swap()
    check("leaving the instance puts the entrance back",
        leftOk and left ~= nil and door() ~= nil and findStep(steps, 880002, "kill").map == 16919)

    local changedSettings = settings()
    changedSettings.levelsAbove = 5
    local _, settingsOk = JustLevelData.SwapDungeonStages(steps, changedSettings, meta)
    check("changed guide settings fall back to a rebuild", settingsOk == false)

    local fresh = JustLevelData.dungeonProgressQuestFresh
    JustLevelData.InvalidateLog()
    check("a quest-log change keeps the static dungeon caches and stages",
        JustLevelData.DungeonStagesReady(guide) and fresh ~= nil and JustLevelData.dungeonProgressQuestFresh == fresh)
    JustLevelData.Invalidate()
    check("a full invalidation drops the prepared dungeon stages", not JustLevelData.DungeonStagesReady(guide))

    ns.LibQuestieDB = previousLib
    for _, key in ipairs(globals) do
        _G[key] = saved[key]
    end
    forget()
end
checkDungeonStages()

function checkCapitalQuests()
    local globals = { "Questie", "QuestieLoader", "C_QuestLog", "UnitLevel", "UnitFactionGroup", "UnitRace",
        "UnitClass", "IsQuestFlaggedCompleted", "IsInInstance", "GetInstanceInfo", "GetNumQuestLeaderBoards",
        "GetQuestLogLeaderBoard", "IsQuestComplete", "debugprofilestop" }
    local saved = {}
    for _, key in ipairs(globals) do
        saved[key] = _G[key]
    end
    local previousLib = ns.LibQuestieDB
    IsInInstance = function() return false end
    GetInstanceInfo = function() return "Tirisfal Glades" end
    GetNumQuestLeaderBoards, GetQuestLogLeaderBoard, IsQuestComplete, debugprofilestop = nil, nil, nil, nil
    UnitLevel = function() return 20 end
    UnitClass = function() return "WARRIOR", "WARRIOR" end
    local faction = "Horde"
    UnitFactionGroup = function() return faction end
    UnitRace = function()
        local race = faction == "Horde" and "Orc" or "Human"
        return race, race
    end
    local rows = {
        [881001] = { name = "Local Errand", startedBy = { { 7201 } }, nextChain = 881003 },
        [881002] = { name = "Capital Errand", startedBy = { { 7202 } } },
        [881003] = { name = "Capital Follow-up", startedBy = { { 7202 } }, pre = { 881001 } },
        [881004] = { name = "Two Capitals", startedBy = { { 7202, 7203 } } },
        [881005] = { name = "Wandering Giver", startedBy = { { 7204 } } },
        [881006] = { name = "Elder", startedBy = { { 7202 } }, zone = -366 },
        [881007] = { name = "Capital Board", startedBy = { nil, { 7301 } } },
        [881008] = { name = "Item Start", startedBy = { { 7202 }, nil, { 7401 } } },
        [881009] = { name = "Horde Only", startedBy = { { 7202 } }, races = 178 },
    }
    local npcs = {
        [7201] = { name = "Local", area = 85 },
        [7202] = { name = "Dawnwatcher", area = 1657 },
        [7203] = { name = "Grunt", area = 1637 },
        [7204] = { name = "Wanderer", area = 1537, also = 85 },
    }
    local function field(id, key)
        return rows[id] and rows[id][key]
    end
    ns.LibQuestieDB = {
        Enum = { factionRaceMasks = { Alliance = 77, Horde = 178 } },
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [85] = 1420, [1657] = 1457, [1637] = 1454, [1537] = 1455 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function() return { 881001, 881002, 881003, 881004, 881005 } end,
            name = function(id) return field(id, "name") end,
            questLevel = function(id) return rows[id] and 20 or nil end,
            requiredLevel = function(id) return rows[id] and 15 or nil end,
            requiredRaces = function(id) return field(id, "races") end,
            zoneOrSort = function(id) return rows[id] and (rows[id].zone or 16611) or 0 end,
            startedBy = function(id) return field(id, "startedBy") end,
            finishedBy = function(id) return rows[id] and { { 7201 } } or nil end,
            preQuestSingle = function(id) return field(id, "pre") end,
            nextQuestInChain = function(id) return field(id, "nextChain") end,
        },
        Npc = {
            name = function(id) return npcs[id] and npcs[id].name end,
            zoneID = function(id) return npcs[id] and npcs[id].area end,
            spawns = function(id)
                local npc = npcs[id]
                if not npc then
                    return nil
                end
                local spawns = { [npc.area] = { { 50, 50 } } }
                if npc.also then
                    spawns[npc.also] = { { 40, 40 } }
                end
                return spawns
            end,
        },
        Object = {
            zoneID = function(id) return id == 7301 and 1519 or nil end,
            spawns = function(id) return id == 7301 and { [1519] = { { 50, 50 } } } or nil end,
        },
        Item = { GetAllIds = function() return {} end },
    }
    Questie = nil
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "ZoneDB" then
                return {
                    IsDungeonZone = function(areaId) return areaId == 16611 end,
                    GetUiMapIdByAreaId = function(_, id)
                        return ({ [85] = 1420, [1657] = 1457, [1637] = 1454, [1537] = 1455 })[id]
                    end,
                }
            end
        end,
    }
    local logged, done = {}, {}
    C_QuestLog = {
        GetNumQuestLogEntries = function() return #logged end,
        GetInfo = function(index)
            local questId = logged[index]
            return questId and { questID = questId, title = field(questId, "name"), level = 20, isHeader = false,
                isComplete = 1 }
        end,
        IsQuestFlaggedCompleted = function(id) return done[id] and true or false end,
    }
    IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
    local function forget()
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.dungeonZoneMemo = nil
        JustLevelData.dungeonProgressQuestIds = nil
        JustLevelData.dungeonProgressQuestFresh = nil
        JustLevelData.Invalidate()
    end
    local guide = "ruins-of-lordaeron"
    local function build()
        forget()
        local steps, meta
        for _ = 1, 8 do
            steps, meta = JustLevelData.Build({ guide = guide, levelsBelow = 4, levelsAbove = 2 })
            if not (meta and meta.routing) then
                break
            end
        end
        return steps
    end

    forget()
    local other = JustLevelData.OtherCapitalQuest
    check("a quest given in the other faction's capital is hidden", other(881002) and other(881007))
    check("a quest given outside a capital stays", not other(881001))
    check("a quest with a giver in each faction's capital stays", not other(881004))
    check("a giver that also stands outside the capital keeps its quest", not other(881005))
    check("Lunar Festival quests stay in the other faction's capital", not other(881006))
    check("a quest that can start from an item stays", not other(881008))
    check("a quest limited to this faction's races stays", not other(881009))
    check("the capital's own faction keeps its quests", not other(881002, "Alliance"))
    check("the acceptance check refuses a quest from the other faction's capital",
        not JustLevelFilter.QuestAcceptable({ questId = 881002 }, { otherCapital = other }))
    check("a held quest from the other faction's capital passes the acceptance check",
        JustLevelFilter.QuestAcceptable({ questId = 881002 }, { otherCapital = other, active = function(id) return id == 881002 end }))

    local horde = build()
    check("a Horde dungeon guide leaves out a quest given in an Alliance capital",
        findStep(horde, 881001, "pickup") ~= nil and findStep(horde, 881002) == nil and findStep(horde, 881003) == nil)
    local slices = 0
    while JustLevelData.ContinueDungeonStages(guide) and slices < 500 do
        slices = slices + 1
    end
    local plan = JustLevelData.dungeonGuide.stages.planFor(guide)
    local offered = false
    if plan then
        local wanted = JustLevelData.dungeonGuide.stages.wanted(plan, plan.log)
        offered = wanted[881002] ~= nil or wanted[881003] ~= nil
    end
    check("prepared dungeon stages and follow-ups leave out those quests", plan ~= nil and plan.ready and not offered)

    logged = { 881002 }
    check("a held quest from the other faction's capital stays on the guide", findStep(build(), 881002) ~= nil)
    logged = {}

    faction = "Alliance"
    local alliance = build()
    check("an Alliance dungeon guide lists a quest given in an Alliance capital",
        findStep(alliance, 881002, "pickup") ~= nil and findStep(alliance, 881003) == nil)
    done[881001] = true
    local allianceFollow = build()
    check("an Alliance dungeon guide offers the capital follow-up once the previous quest is turned in",
        findStep(allianceFollow, 881003, "pickup") ~= nil)
    done[881001] = nil

    faction = "Horde"
    forget()
    local found, finished = JustLevelData.CapitalQuestScan(1)
    check("the hidden capital quest scan runs in slices", not finished)
    while not finished do
        found, finished = JustLevelData.CapitalQuestScan(1)
    end
    check("the hidden capital quest scan finds the quests the rule hides",
        #found == 2 and found[1] == 881002 and found[2] == 881003)

    local savedDb = {}
    JustLevelGuides.UseCharacterGuides(savedDb, "Skipper")
    local shown = JustLevelGuides.CharacterShownCapital(savedDb)
    JustLevelData.capital.shown = shown
    local rowsNow = JustLevelGuides.Skipped.Rows({ skip = {}, capital = found, shown = shown,
        nameOf = JustLevelData.QuestTitle })
    check("hidden capital quests are listed by name",
        #rowsNow == 2 and rowsNow[1].title == "Capital Errand" and rowsNow[1].kind == "capital")
    check("unskipping a capital quest records the choice",
        JustLevelGuides.Skipped.Toggle(rowsNow[1], { shown = shown }) and savedDb.characters.Skipper.shownCapital[881002])
    check("an unskipped capital quest is back on the guide", findStep(build(), 881002, "pickup") ~= nil)
    JustLevelGuides.UseCharacterGuides(savedDb, "Other")
    check("the choice belongs to that character", not JustLevelGuides.CharacterShownCapital(savedDb)[881002])
    JustLevelGuides.UseCharacterGuides(savedDb, "Skipper")
    check("the choice survives a reload", JustLevelGuides.CharacterShownCapital(savedDb)[881002] == true)
    rowsNow = JustLevelGuides.Skipped.Rows({ skip = {}, capital = found, shown = shown,
        nameOf = JustLevelData.QuestTitle })
    check("a restored capital quest can be hidden again",
        rowsNow[1].shown and JustLevelGuides.Skipped.Toggle(rowsNow[1], { shown = shown })
        and findStep(build(), 881002) == nil)
    JustLevelData.capital.shown = nil
    JustLevelGuides.UseCharacterGuides({}, "Main")

    do
        local prevMap, prevMemo, prevXp = C_Map, JustLevelFilter.mapInfoMemo, GetQuestLogRewardXP
        local prevMoney, prevHave = GetQuestLogRewardMoney, HaveQuestRewardData
        local names = { [1420] = "Tirisfal Glades", [1457] = "Darnassus", [1454] = "Orgrimmar" }
        C_Map = { GetMapInfo = function(id) return names[id] and { name = names[id], mapType = 3 } end }
        JustLevelFilter.mapInfoMemo = nil
        forget()
        local lib = ns.LibQuestieDB
        local get = lib.Support.Get
        lib.Support.Get = function(name)
            if name == "QuestXP" then
                return { db = { [881002] = { 20, 1000 }, [881003] = { 13, 1000 } } }
            end
            return get(name)
        end
        GetQuestLogRewardXP = function() return 0 end
        local loaded, asked = {}, {}
        HaveQuestRewardData = function(id) return loaded[id] == true end
        GetQuestLogRewardMoney = function(id) return (loaded[id] and id == 881002) and 12345 or 0 end
        C_QuestLog.RequestLoadQuestByID = function(id) asked[#asked + 1] = id end
        lib.Npc.friendlyToFaction = function(id) return id == 7203 and "H" or "A" end
        local info = JustLevelData.QuestFacts(881002)
        check("skipped quest details name the level, giver, and giver's zone",
            info.level == 20 and info.giver == "Dawnwatcher" and info.zone == "Darnassus")
        check("skipped quest details read the giver's zone without decoding spawns",
            not (JustLevelData.spawnRawMemo and JustLevelData.spawnRawMemo.npc[7202]))
        check("skipped quest XP falls back to QuestieDB's XP table", info.xp == 1000)
        check("that XP is scaled for the player's level", JustLevelData.QuestFacts(881003).xp == 600)
        check("the leveling route can read that same XP before the quest is accepted",
            JustLevelData.KnownQuestTurnInXP(881002) == 1000
            and JustLevelData.KnownQuestTurnInXP(881003) == 600)
        check("money waits for the client to load the quest", info.money == nil and info.loading and asked[1] == 881002)
        JustLevelData.QuestFacts(881002)
        check("each quest's rewards are asked for once", #asked == 2)
        loaded[881002], loaded[881003] = true, true
        info = JustLevelData.QuestFacts(881002)
        check("loaded money is read from the client", info.money == 12345 and not info.loading)
        check("a loaded quest with no money reads zero", JustLevelData.QuestFacts(881003).money == 0)
        check("a giver friendly to the player is preferred", JustLevelData.QuestFacts(881004).giver == "Grunt")
        local missing = JustLevelData.QuestFacts(889999)
        check("an unknown quest leaves its details empty",
            missing.level == nil and missing.giver == nil and missing.zone == nil and missing.xp == nil)
        lib.Item.name = function(id) return id == 7401 and "Old Letter" or nil end
        lib.Item.npcDrops = function(id) return id == 7401 and { 7201 } or nil end
        rows[881010] = { name = "Letter", startedBy = { nil, nil, { 7401 } } }
        local letter = JustLevelData.QuestFacts(881010)
        check("an item start names the item and where it drops", letter.giver == "Old Letter" and letter.zone == "Tirisfal Glades")
        lib.Npc.zoneID = function() return 0 end
        JustLevelData.questFacts.decoded = nil
        local cold = JustLevelData.QuestFacts(881001)
        check("a giver without a zone falls back to its spawns", cold.zone == "Tirisfal Glades" and JustLevelData.questFacts.decoded)
        JustLevelData.questFacts.money, JustLevelData.questFacts.asked = {}, {}
        C_Map, JustLevelFilter.mapInfoMemo, GetQuestLogRewardXP = prevMap, prevMemo, prevXp
        GetQuestLogRewardMoney, HaveQuestRewardData = prevMoney, prevHave
    end

    ns.LibQuestieDB = previousLib
    for _, key in ipairs(globals) do
        _G[key] = saved[key]
    end
    forget()
end
checkCapitalQuests()

function checkSkippedQuestsTab()
    local S = JustLevelGuides.Skipped
    local skip = {}
    local nextOf = function(id) return id == 500 and 501 or nil end
    JustLevelFilter.SetQuestSkipped(skip, 500, "500:pickup", true, nextOf)
    JustLevelFilter.SetQuestSkipped(skip, 600, "custom-step", true)
    JustLevelFilter.SetQuestSkipped(skip, nil, "flight:12", true)
    JustLevelFilter.SetQuestSkipped(skip, 700, "700:pickup", true)
    local notes = {}
    S.Note(notes, { key = "custom-step", questId = 600, title = "Six" }, true)
    S.Note(notes, { key = "flight:12", title = "Crossroads" }, true)
    local opts = { skip = skip, notes = notes, nextOf = nextOf, faction = "Horde", shown = {},
        nameOf = function(id) return "Q" .. id end, done = function(id) return id == 700 end }
    local rows = S.Rows(opts)
    local titles = {}
    for i = 1, #rows do titles[i] = rows[i].title end
    check("skipped quests are listed once each, without finished ones",
        table.concat(titles, ",") == "Crossroads,Q500,Q501,Q600")
    check("unskipping a player skip leaves the capital choices alone", S.Toggle(rows[2], opts) == false)
    check("unskipping clears the quest, its step, and the chain skipped with it",
        not skip[500] and not skip["500:pickup"] and not skip[501])
    S.Toggle(rows[4], opts)
    S.Toggle(rows[1], opts)
    check("unskipping clears noted step keys",
        not skip[600] and not skip["custom-step"] and not skip["flight:12"] and next(notes) == nil)
    check("class guide step keys map to their quest",
        S.Owner(JustLevelGuides.CLASS[1].id .. ":123:pickup", {}) == 123)
    local both = S.Rows({ skip = { [800] = true }, capital = { 800 }, shown = {} })
    check("a quest both skipped and hidden is one row", #both == 1 and both[1].capital and both[1].kind == "skip")
    local bothOpts = { skip = { [800] = true }, shown = {} }
    check("unskipping that row clears both", S.Toggle(both[1], bothOpts) and not bothOpts.skip[800] and bothOpts.shown[800])

    local function widget()
        local w = { scripts = {}, shown = true }
        return setmetatable(w, { __index = function(_, name)
            if name == "CreateFontString" then return function() return widget() end end
            if name == "SetScript" then return function(self, k, f) self.scripts[k] = f end end
            if name == "SetText" then return function(self, t) self.text = t end end
            if name == "Show" then return function(self) self.shown = true end end
            if name == "Hide" then return function(self) self.shown = false end end
            if name == "Enable" then return function(self) self.enabled = true end end
            if name == "Disable" then return function(self) self.enabled = false end end
            return function() end
        end })
    end
    local prevFrame, prevLevel, prevTabs, prevCb = CreateFrame, JustLevel, JustLevelUI.optionsTabs, JustLevelUI.onSkippedRow
    CreateFrame = function() return widget() end
    local list = { { kind = "skip", questId = 1, title = "One", keys = { 1 } },
        { kind = "capital", questId = 2, title = "Two", keys = {}, capital = true },
        { kind = "skip", title = "Zeppelin", keys = { "flight:1" } } }
    local prevFacts, prevCached, prevClock = JustLevelData.QuestFacts, JustLevelData.CachedQuestFacts, debugprofilestop
    local prevStart = JustLevelData.QuestStartFacts
    local read, loaded, cache = 0, false, {}
    debugprofilestop = nil
    JustLevelData.CachedQuestFacts = function(id) return cache[id] end
    JustLevelData.QuestStartFacts = function(id)
        cache[id] = cache[id] or (id == 1 and { level = 24, giver = "Dawnwatcher", zone = "Darnassus" } or {})
        return cache[id]
    end
    JustLevelData.QuestFacts = function(id)
        read = read + 1
        local info = JustLevelData.QuestStartFacts(id)
        if id == 1 then
            info.xp, info.money, info.loading = 1950, loaded and 10205 or nil, not loaded
        else
            info.loading = false
        end
        return info
    end
    JustLevel = { SkippedRows = function() return list, true end }
    JustLevelUI.onSkippedRow = function(row)
        for i = 1, #list do
            if list[i] == row then table.remove(list, i) return end
        end
    end
    local general = widget()
    JustLevelUI.BuildOptionsTabs(widget(), general)
    local tabs = JustLevelUI.optionsTabs
    check("options open on the General tab", general.shown and not tabs.skipped.shown and tabs.skippedButton.text == "Skipped quests")
    tabs.skippedButton.scripts.OnClick()
    check("skipped quest zones start collapsed with their quest count",
        tabs.headers[1].label.text == "Darnassus (1)" and tabs.headers[2].label.text == "Unknown zone (2)"
        and tabs.headers[1].mark.text == "+  ")
    check("collapsed zones load no rows or rewards", #tabs.rows == 0 and tabs.page.scripts.OnUpdate == nil and read == 0)
    tabs.headers[1].scripts.OnClick()
    check("clicking a zone header expands only that zone",
        tabs.headers[1].mark.text == "-  " and #tabs.rows == 1 and #tabs.queue == 1)
    tabs.headers[2].scripts.OnClick()
    check("the Skipped quests tab lists each quest with an Unskip button",
        tabs.skipped.shown and not general.shown and tabs.rows[1].title.text == "One"
        and tabs.rows[2].button.text == "Unskip" and tabs.rows[2].detail.text == "Other faction's capital")
    check("a quest the player skipped has no skipped label", tabs.rows[1].detail.text == "")
    check("a quest both skipped and hidden keeps the capital marker",
        JustLevelUI.SkippedRowText({ kind = "skip", capital = true }) == "Other faction's capital")
    check("skipped quests sit under their starting zone, with unknown zones last",
        tabs.headers[1].zone == "Darnassus" and tabs.headers[2].zone == "Unknown zone")
    check("rewards wait for the next frame", read == 0 and tabs.rows[1].start.text == "Starts: Dawnwatcher, Darnassus"
        and tabs.rows[1].rewards.text == "Level 24   ·   Loading rewards...")
    check("rows without a quest leave out quest details", not tabs.rows[3].start.shown and not tabs.rows[3].rewards.shown)
    tabs.page.scripts.OnUpdate(tabs.page, 0.016)
    check("the next frame fills in the start, level, and XP",
        tabs.rows[1].start.text == "Starts: Dawnwatcher, Darnassus"
        and tabs.rows[1].rewards.text == "Level 24   ·   1950 XP   ·   Money loading...")
    check("missing quest details say so", tabs.rows[2].start.text == "Start unknown"
        and tabs.rows[2].rewards.text == "Level unknown   ·   XP unknown   ·   Money unknown")
    loaded = true
    tabs.page.scripts.OnUpdate(tabs.page, 0.5)
    check("money fills in once the client has it", tabs.rows[1].rewards.text == "Level 24   ·   1950 XP   ·   1g 2s 5c"
        and tabs.page.scripts.OnUpdate == nil)
    check("a quest with no money says so", JustLevelUI.SkippedMoneyText(0) == "No money")
    table.remove(list, 3)
    tabs.rows[1].button.scripts.OnClick()
    check("clicking Unskip removes that quest from the list", tabs.rows[1].title.text == "Two" and not tabs.rows[2].shown)
    check("an open zone stays open after unskipping", tabs.headers[1].mark.text == "-  " and tabs.headers[1].label.text == "Unknown zone (1)")
    tabs.headers[1].scripts.OnClick()
    check("clicking the header again collapses the zone", tabs.headers[1].mark.text == "+  " and not tabs.rows[1].shown
        and tabs.page.scripts.OnUpdate == nil)
    tabs.headers[1].scripts.OnClick()
    tabs.rows[1].button.scripts.OnClick()
    check("an empty list says so", tabs.status.shown and tabs.status.text == "No skipped quests." and not tabs.headers[1].shown)
    cache = {}
    for i = 1, 30 do list[i] = { kind = "skip", questId = 100 + i, title = "Q" .. i, keys = { 100 + i } } end
    JustLevelUI.RefreshSkippedQuests()
    check("reading many starting zones is spread over frames",
        tabs.status.text == "Sorting quests by zone..." and not tabs.rows[1].shown)
    tabs.page.scripts.OnUpdate(tabs.page, 0.016)
    check("the grouped list appears once the zones are read", tabs.rows[30].shown and tabs.headers[1].shown)
    tabs.generalButton.scripts.OnClick()
    check("the General tab comes back", general.shown and not tabs.skipped.shown)
    JustLevelData.QuestStartFacts = prevStart
    JustLevelData.QuestFacts, JustLevelData.CachedQuestFacts, debugprofilestop = prevFacts, prevCached, prevClock
    local facts = { [1] = { zone = "Westfall", level = 12 }, [2] = { zone = "Durotar", level = 8 },
        [3] = { zone = "Westfall", level = 10 }, [4] = { zone = "Westfall", level = 12 },
        [5] = { level = 5 }, [6] = { zone = "Durotar" } }
    local groups = S.Groups({
        { questId = 1, title = "B" }, { questId = 2, title = "C" }, { questId = 3, title = "Z" },
        { questId = 4, title = "a" }, { questId = 5, title = "E" }, { questId = 6, title = "A" },
        { title = "Flight path", keys = { "flight:1" } },
    }, function(id) return facts[id] end)
    local function titles(group)
        local out = {}
        for i = 1, #group.rows do out[i] = group.rows[i].title end
        return table.concat(out, ",")
    end
    check("skipped quest zones run alphabetically with unknown last",
        #groups == 3 and groups[1].name == "Durotar" and groups[2].name == "Westfall" and groups[3].unknown)
    check("quests in a zone run from the lowest level, then by name", titles(groups[2]) == "Z,a,B")
    check("quests without a level follow the rest of their zone", titles(groups[1]) == "C,A")
    check("rows with no zone or no quest share the last group", titles(groups[3]) == "E,Flight path")
    CreateFrame, JustLevel, JustLevelUI.optionsTabs, JustLevelUI.onSkippedRow = prevFrame, prevLevel, prevTabs, prevCb
end
checkSkippedQuestsTab()

function checkPatrolPlaces()
    local ns = JustLevelNS
    local previousLib = ns.LibQuestieDB
    local previousLog = C_QuestLog
    local previousMemo = JustLevelData.uiMapMemo
    JustLevelData.Invalidate()
    JustLevelData.uiMapMemo = nil
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [400] = 1441 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Npc = {
            name = function(id)
                if id == 4548 then
                    return "Steelsnap"
                end
                return nil
            end,
            spawns = function(id)
                if id == 4548 then
                    return { [400] = { { 17.79, 19.79 } } }
                end
                return nil
            end,
            waypoints = function(id)
                if id == 4548 then
                    return { [400] = { { { 17.68, 19.63 }, { 15.02, 31.62 }, { 18.74, 24.53 } } } }
                end
                return nil
            end,
        },
        Item = {
            name = function(id)
                if id == 5837 then
                    return "Steelsnap's Rib"
                end
                return nil
            end,
            npcDrops = function(id)
                if id == 5837 then
                    return { 4548 }
                end
                return nil
            end,
            objectDrops = function()
                return nil
            end,
        },
        Quest = {
            name = function(id)
                if id == 1131 then
                    return "Steelsnap"
                end
                return nil
            end,
            questLevel = function()
                return 30
            end,
            requiredLevel = function()
                return 20
            end,
            objectives = function(id)
                if id == 1131 then
                    return { nil, nil, { { 5837, "Steelsnap's Rib" } } }
                end
                return {}
            end,
            objectivesText = function()
                return { "Steelsnap's Rib" }
            end,
            finishedBy = function()
                return nil
            end,
            startedBy = function()
                return nil
            end,
        },
    }
    local flat = JustLevelData.WaypointsFor(4548)
    check("waypoints flatten to one place per patrol point", #flat == 3 and flat[1].map == 1441)
    check("a flattened patrol point keeps map percent", math.abs(flat[2].x - 0.1502) < 0.0001 and math.abs(flat[2].y - 0.3162) < 0.0001)
    check("an NPC with no waypoints stays empty", #JustLevelData.WaypointsFor(1) == 0)

    local logRows = {
        { questID = 1131, title = "Steelsnap", isHeader = false, level = 30, isComplete = 0 },
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logRows
        end,
        GetInfo = function(index)
            return logRows[index]
        end,
        GetQuestObjectives = function()
            return {
                { text = "Steelsnap's Rib: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end,
        IsOnQuest = function(id)
            return id == 1131
        end,
    }
    JustLevelData.Invalidate()
    JustLevelData.uiMapMemo = nil
    local pane = JustLevelData.PatchLog({}, { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 30 })
    local step
    for i = 1, #(pane or {}) do
        if pane[i].questId == 1131 and pane[i].kind == "item" then
            step = pane[i]
            break
        end
    end
    check("Steelsnap's collect step keeps the spawn pin",
        step and step.map == 1441 and math.abs(step.x - 0.1779) < 0.0001 and math.abs(step.y - 0.1979) < 0.0001)
    check("Steelsnap's spawn list stays the spawn, not the patrol",
        step and type(step.places) == "table" and #step.places == 1)
    check("Steelsnap's patrol points are stored for Targets",
        step and type(step.pathPlaces) == "table" and #step.pathPlaces == 3)
    local dataFile = io.open("JustLevelData.lua", "r")
    local data = dataFile:read("*a")
    dataFile:close()
    check("patrol points are not passed to ClosestPlace",
        data:find("choosePlace(places", 1, true) ~= nil
        and data:find("choosePlace(step.pathPlaces", 1, true) == nil
        and data:find("ClosestPlace(step.pathPlaces", 1, true) == nil
        and data:find("call(npc.waypoints", 1, true) ~= nil)
    check("route pin stamping does not read patrol points", (function()
        local filterFile = io.open("JustLevelFilter.lua", "r")
        local filter = filterFile:read("*a")
        filterFile:close()
        return filter:find("function JustLevelFilter.VisitPins", 1, true) ~= nil
            and filter:find("step.places", 1, true) ~= nil
            and filter:find("pathPlaces", 1, true) == nil
    end)())

    ns.LibQuestieDB.Npc.waypoints = function()
        return nil
    end
    JustLevelData.Invalidate()
    JustLevelData.uiMapMemo = nil
    pane = JustLevelData.PatchLog({}, { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 30 })
    step = nil
    for i = 1, #(pane or {}) do
        if pane[i].questId == 1131 and pane[i].kind == "item" then
            step = pane[i]
            break
        end
    end
    check("a patrol NPC with no waypoints stays spawn-only",
        step and step.map == 1441 and math.abs(step.x - 0.1779) < 0.0001
        and type(step.places) == "table" and #step.places == 1
        and step.pathPlaces == nil)

    ns.LibQuestieDB = previousLib
    C_QuestLog = previousLog
    JustLevelData.uiMapMemo = previousMemo
    JustLevelData.Invalidate()
end
checkPatrolPlaces()

function checkCollectDropTargets()
    local previousLib = ns.LibQuestieDB
    local previousLog = C_QuestLog
    local previousCount = GetItemCount
    local previousCItem = C_Item
    local objectives = {
        [544] = {
            { text = "Bloodstone Wedge: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
            { text = "Bloodstone Marble: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
            { text = "Bloodstone Shard: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
            { text = "Bloodstone Oval: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [92069] = {
            { text = "Claws of the Great Bear: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
            { text = "Tusks of the Unbroken: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [451] = {
            { text = "Lake Creeper Moss: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
            { text = "Lake Skullker Moss: 0/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
            { text = "Hardened Tumor: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
        },
        [90001] = {
            { text = "Bloodstone Wedge: 1/1", type = "item", numFulfilled = 1, numRequired = 1, finished = true },
            { text = "Shared Relic: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
        },
        [90002] = {
            { text = "Bloodstone Wedge: 0/1", type = "item", numFulfilled = 0, numRequired = 1 },
            { text = "Bloodstone Marble: 1/1", type = "item", numFulfilled = 1, numRequired = 1 },
            { text = "Bloodstone Shard: 1/1", type = "item", numFulfilled = 1, numRequired = 1 },
            { text = "Bloodstone Oval: 0/1", type = "item", numFulfilled = 0, numRequired = 1 },
        },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
        IsComplete = function()
            return false
        end,
    }
    GetItemCount = function()
        return 0
    end
    C_Item = {
        GetItemCount = function()
            return 0
        end,
    }
    ns.LibQuestieDB = {
        Npc = {
            name = function(id)
                local names = {
                    [2411] = "Ricter",
                    [2412] = "Alina",
                    [2413] = "Dermot",
                    [2414] = "Kegan Darkmar",
                    [1953] = "Lake Skullker",
                    [1954] = "Elder Lake Skullker",
                    [1955] = "Lake Creeper",
                    [1956] = "Elder Lake Creeper",
                    [1909] = "Vile Fin Lakestalker",
                    [247195] = "Withermaw",
                    [247198] = "Bonesnout the Unbroken",
                    [2358] = "Dalaran Summoner",
                }
                return names[id]
            end,
            spawns = function()
                return nil
            end,
        },
        Item = {
            name = function(id)
                local names = {
                    [3691] = "Bloodstone Wedge",
                    [3689] = "Bloodstone Marble",
                    [3690] = "Bloodstone Shard",
                    [3688] = "Bloodstone Oval",
                    [3256] = "Lake Skullker Moss",
                    [3257] = "Lake Creeper Moss",
                    [3258] = "Hardened Tumor",
                    [249697] = "Claws of the Great Bear",
                    [249696] = "Tusks of the Unbroken",
                    [90011] = "Shared Relic",
                }
                return names[id]
            end,
            npcDrops = function(id)
                if id == 3691 then return { 2413 } end
                if id == 3689 then return { 2411 } end
                if id == 3690 then return { 2412 } end
                if id == 3688 then return { 2414 } end
                if id == 3256 then return { 1953, 1954 } end
                if id == 3257 then return { 1955, 1956 } end
                if id == 3258 then return { 1909 } end
                if id == 249697 then return { 247195 } end
                if id == 249696 then return { 247198 } end
                if id == 90011 then return { 2413, 2411 } end
                return nil
            end,
        },
        Quest = {
            name = function(id)
                local names = {
                    [544] = "Prison Break In",
                    [92069] = "Claws That Rend, Tusks that Gore",
                    [451] = "A Recipe For Death",
                    [90001] = "Shared Relics",
                    [90002] = "Prison Break In",
                    [545] = "Dalaran Patrols",
                }
                return names[id]
            end,
            objectives = function(id)
                if id == 544 or id == 90002 then
                    return { nil, nil, { { 3691 }, { 3689 }, { 3690 }, { 3688 } } }
                end
                if id == 92069 then
                    return { nil, nil, { { 249697 }, { 249696 } } }
                end
                if id == 451 then
                    return { nil, nil, { { 3257 }, { 3256 }, { 3258 } } }
                end
                if id == 90001 then
                    return { nil, nil, { { 3691 }, { 90011 } } }
                end
                if id == 545 then
                    return { { { 2358 }, { 2359 } } }
                end
                return {}
            end,
            questLevel = function()
                return 33
            end,
            requiredLevel = function()
                return 30
            end,
        },
    }
    JustLevelData.Invalidate()

    local function namesOf(step)
        local names = {}
        for i = 1, #(step and step.targets or {}) do
            names[#names + 1] = step.targets[i].name
        end
        return table.concat(names, ",")
    end
    local function namesOfSteps(steps)
        local names = {}
        for i = 1, #(steps or {}) do
            local piece = namesOf(steps[i])
            if piece ~= "" then
                names[#names + 1] = piece
            end
        end
        return table.concat(names, ",")
    end

    local plan = {
        dungeon = { id = "dalaran", outside = { [544] = true, [451] = true, [90002] = true } },
        origin = { map = 1416, x = 0.19, y = 0.85 },
        level = 33,
    }
    local prison = JustLevelData.dungeonGuide.stages.objectives(plan, 544, 1, nil)
    check("leveling Prison Break In drops Ricter and Alina after those bloodstones",
        namesOfSteps(prison) == "Dermot,Kegan Darkmar")

    local counted = JustLevelData.dungeonGuide.stages.objectives(plan, 90002, 1, nil)
    check("a full collect count drops that mob even before the log marks finished",
        namesOfSteps(counted) == "Dermot,Kegan Darkmar")

    local recipe = JustLevelData.dungeonGuide.stages.objectives(plan, 451, 1, nil)
    check("A Recipe For Death drops Vile Fin after the Hardened Tumor",
        namesOfSteps(recipe) == "Lake Creeper,Elder Lake Creeper,Lake Skullker,Elder Lake Skullker")

    local camp = {
        {
            questId = 544,
            kind = "item",
            detail = "Recover the traitors' artifacts",
            title = "Prison Break In",
            targets = {
                { npcId = 2413, name = "Dermot" },
                { npcId = 2411, name = "Ricter" },
                { npcId = 2412, name = "Alina" },
                { npcId = 2414, name = "Kegan Darkmar" },
            },
        },
    }
    JustLevelData.FilterCollectSteps(camp)
    check("a merged Prison Break In card lists only the two remaining droppers",
        namesOf(camp[1]) == "Dermot,Kegan Darkmar")

    local timber = {
        {
            questId = 92069,
            kind = "item",
            detail = "Take the claws and tusks from the bosses inside Blackmaw Hold.",
            title = "Claws That Rend, Tusks that Gore",
            targets = {
                { npcId = 247195, name = "Withermaw" },
                { npcId = 247198, name = "Bonesnout the Unbroken" },
            },
        },
    }
    JustLevelData.FillGuideCollects(timber, { [92069] = true }, {}, { [92069] = 1 }, plan.origin)
    check("Claws That Rend keeps Bonesnout and drops Withermaw after the claws",
        namesOf(timber[1]) == "Bonesnout the Unbroken")

    local shared = {
        {
            questId = 90001,
            kind = "item",
            detail = "Collect the relics",
            targets = {
                { npcId = 2413, name = "Dermot" },
                { npcId = 2411, name = "Ricter" },
            },
        },
    }
    JustLevelData.FilterCollectSteps(shared)
    check("a mob that still drops a needed item stays after its other drop is collected",
        namesOf(shared[1]) == "Dermot,Ricter")

    local horde = { faction = "Horde", race = "Orc", class = "Mage", level = 33 }
    local keySteps = JustLevelGuides.ClassChain("dalaran-sewer-key", horde, {}, { [544] = true }, {})
    JustLevelData.SyncProgress(keySteps)
    JustLevelData.FilterCollectSteps(keySteps)
    local keyNames = {}
    for i = 1, #keySteps do
        local step = keySteps[i]
        if step.questId == 544 and step.kind == "kill" and JustLevelFilter.StepNeedsTarget(step) then
            keyNames[#keyNames + 1] = namesOf(step)
        end
    end
    check("the Dalaran Sewer Key guide keeps Dermot and Kegan Darkmar on Prison Break In",
        table.concat(keyNames, ",") == "Dermot,Kegan Darkmar")

    do
        local previousLog = C_QuestLog
        local previousFlag = IsQuestFlaggedCompleted
        local previousFaction = UnitFactionGroup
        local previousLevel = UnitLevel
        local previousCount = GetItemCount
        local previousCItem = C_Item
        local previousContainer = C_Container
        local turnedIn = { [544] = true, [93680] = true, [545] = true, [92434] = true }
        UnitFactionGroup = function()
            return "Horde"
        end
        UnitLevel = function()
            return 31
        end
        IsQuestFlaggedCompleted = function(id)
            return turnedIn[id] and true or false
        end
        C_QuestLog = {
            GetNumQuestLogEntries = function()
                return 1
            end,
            GetInfo = function()
                return { questID = 96984, isHeader = false, isComplete = false }
            end,
            IsQuestFlaggedCompleted = function(id)
                return turnedIn[id] and true or false
            end,
        }
        GetItemCount = function()
            return 0
        end
        C_Item = {
            GetItemCount = function()
                return 0
            end,
        }
        C_Container = {
            GetContainerNumSlots = function()
                return 0
            end,
            GetContainerItemID = function()
                return nil
            end,
        }
        JustLevelData.Invalidate()
        local openSteps, openMeta = JustLevelData.Build({ guide = "dalaran-sewer-key" })
        check("an accepted Heart of Disruption does not finish the sewer key guide without the key",
            openMeta.note ~= "Dalaran Sewer Key is finished." and not openMeta.finished
            and #openSteps == 1 and openSteps[1].item and openSteps[1].item.id == 277507
            and openMeta.stepDone == 15 and openMeta.stepTotal == 16)
        C_Container = {
            GetContainerNumSlots = function(bag)
                if bag == -1 then
                    return 2
                end
                return 0
            end,
            GetContainerItemID = function(bag, slot)
                if bag == -1 and slot == 1 then
                    return 277507
                end
            end,
        }
        JustLevelData.Invalidate()
        local heldSteps, heldMeta = JustLevelData.Build({ guide = "dalaran-sewer-key" })
        check("a keyring Dalaran Sewer Key finishes the guide at 16/16",
            #heldSteps == 0 and heldMeta.note == "Dalaran Sewer Key is finished."
            and heldMeta.finished and heldMeta.stepDone == 16 and heldMeta.stepTotal == 16)
        C_QuestLog = previousLog
        IsQuestFlaggedCompleted = previousFlag
        UnitFactionGroup = previousFaction
        UnitLevel = previousLevel
        GetItemCount = previousCount
        C_Item = previousCItem
        C_Container = previousContainer
        JustLevelData.Invalidate()
    end

    local patrol = {
        {
            questId = 545,
            kind = "kill",
            detail = "Kill 6 Dalaran Summoners on the east side of Dalaran.",
            targets = { { npcId = 2358, name = "Dalaran Summoner" } },
        },
    }
    objectives[545] = {
        { text = "Dalaran Summoner slain: 2/6", type = "monster", numFulfilled = 2, numRequired = 6, finished = false },
        { text = "Elemental Slave slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
    }
    JustLevelData.FilterCollectSteps(patrol)
    check("a kill objective keeps its mob when the quest has no item drops",
        namesOf(patrol[1]) == "Dalaran Summoner")

    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousMap = C_Map
    local previousVector = CreateVector2D
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return { RegisterEvent = function() end, SetScript = function() end }
    end
    JustLevelPath = JustLevelPath or {}
    JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
    if not JustLevel or not JustLevel.CampTargetBoard then
        dofile("JustLevel.lua")
    end
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    C_Map = {
        GetBestMapForUnit = function()
            return 1416
        end,
        GetPlayerMapPosition = function()
            return {
                x = 0.19,
                y = 0.85,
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
    local merged = {
        questId = 544,
        kind = "item",
        detail = "0/1 Bloodstone Wedge",
        progress = { cur = 0, max = 1 },
        map = 1416,
        x = 0.19,
        y = 0.85,
        targets = {
            { npcId = 2413, name = "Dermot" },
            { npcId = 2411, name = "Ricter" },
            { npcId = 2412, name = "Alina" },
            { npcId = 2414, name = "Kegan Darkmar" },
        },
    }
    local board = JustLevel.CampTargetBoard({ merged })
    check("Targets omits Ricter and Alina after those Prison Break In drops",
        board and board.names and board.names[1] == "Dermot" and board.names[2] == "Kegan Darkmar"
        and board.names[3] == nil)
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    C_Map = previousMap
    CreateVector2D = previousVector
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end

    ns.LibQuestieDB = previousLib
    C_QuestLog = previousLog
    GetItemCount = previousCount
    C_Item = previousCItem
    JustLevelData.Invalidate()
end
checkCollectDropTargets()

-- City of Dalaran, Horde: Blood in the Streets waits for Dalaran Patrols.
function checkDalaranPatrolsBeforeBlood()
    local saved = {
        lib = ns.LibQuestieDB, questie = Questie, loader = QuestieLoader, log = C_QuestLog,
        level = UnitLevel, faction = UnitFactionGroup, race = UnitRace, class = UnitClass,
        map = C_Map, vector = CreateVector2D, flagged = IsQuestFlaggedCompleted,
    }
    local horde = 8589934770
    local quests = {
        [544] = { name = "Prison Break In", level = 33, group = nil },
        [93680] = { name = "Key to the City", level = 33 },
        [545] = { name = "Dalaran Patrols", level = 35, group = { 544, 93680 }, next = 92434 },
        [92434] = { name = "Blood in the Streets", level = 34, pre = { 545 }, finish = 269127 },
    }
    local ids = { 544, 93680, 545, 92434 }
    local spawns = { [2410] = { 267, 61.6, 20.85 }, [269127] = { 130, 68.62, 45.13 } }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [36] = 1416, [130] = 1421, [267] = 1424 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return ids
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level
            end,
            requiredLevel = function(id)
                return quests[id] and 30
            end,
            requiredRaces = function(id)
                return quests[id] and horde
            end,
            zoneOrSort = function(id)
                return quests[id] and 36 or 0
            end,
            preQuestSingle = function(id)
                return quests[id] and quests[id].pre
            end,
            preQuestGroup = function(id)
                return quests[id] and quests[id].group
            end,
            nextQuestInChain = function(id)
                return quests[id] and quests[id].next
            end,
            startedBy = function(id)
                return quests[id] and { { 2410 } }
            end,
            finishedBy = function(id)
                return quests[id] and { { quests[id].finish or 2410 } }
            end,
        },
        Npc = {
            name = function(id)
                return spawns[id] and ("npc" .. id)
            end,
            spawns = function(id)
                local s = spawns[id]
                return s and { [s[1]] = { { s[2], s[3] } } }
            end,
            friendlyToFaction = function(id)
                return spawns[id] and "AH"
            end,
        },
    }
    Questie = { API = { isReady = true } }
    local done, log, available = {}, {}, {}
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = available }
            end
        end,
    }
    IsQuestFlaggedCompleted = function(id)
        return done[id] and true or false
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        GetNumQuestLogEntries = function()
            return #log
        end,
        GetInfo = function(i)
            local row = log[i]
            return row and { questID = row, title = quests[row].name, level = quests[row].level, isHeader = false, isComplete = 0 }
        end,
    }
    UnitLevel = function()
        return 33
    end
    UnitClass = function()
        return "PRIEST", "PRIEST"
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitRace = function()
        return "Troll", "Troll"
    end
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    local function build(map, x, y)
        C_Map = {
            GetBestMapForUnit = function()
                return map
            end,
            GetPlayerMapPosition = function()
                return { x = x, y = y, GetXY = function(self) return self.x, self.y end }
            end,
        }
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 12 do
            local meta
            steps, meta = JustLevelData.Build({
                guide = "dalaran", levelsBelow = 4, levelsAbove = 2, playerLevel = 33,
            })
            if not (meta and (meta.routing or meta.pending)) then
                break
            end
        end
        return steps or {}
    end
    local function at(steps, questId)
        for i = 1, #steps do
            if steps[i].questId == questId then
                return i
            end
        end
    end

    done = { [544] = true, [93680] = true }
    available = { [545] = true }
    log = {}
    local offered = build(1416, 0.24, 0.57)
    check("dalaran keeps Blood in the Streets off until Dalaran Patrols is turned in",
        at(offered, 545) ~= nil and at(offered, 92434) == nil)

    available = {}
    log = { 545 }
    local nearModera = build(1421, 0.686, 0.451)
    local blood = findStep(nearModera, 92434, "pickup")
    check("Blood in the Streets stays off while Dalaran Patrols is in the log", blood == nil)
    check("the dalaran guide turns in Dalaran Patrols before Blood in the Streets is offered",
        nearModera[1] and nearModera[1].questId == 545 and at(nearModera, 92434) == nil)

    log = { 545, 92434 }
    local both = build(1421, 0.686, 0.451)
    check("an early Blood in the Streets waits behind the Dalaran Patrols turn-in",
        at(both, 545) ~= nil and at(both, 92434) ~= nil and at(both, 545) < at(both, 92434))

    done = { [544] = true, [93680] = true, [545] = true }
    available = { [92434] = true }
    log = {}
    local after = build(1421, 0.686, 0.451)
    check("Blood in the Streets leads once Dalaran Patrols is turned in",
        after[1] and after[1].questId == 92434 and after[1].kind == "pickup")

    ns.LibQuestieDB = saved.lib
    Questie = saved.questie
    QuestieLoader = saved.loader
    C_QuestLog = saved.log
    UnitLevel = saved.level
    UnitFactionGroup = saved.faction
    UnitRace = saved.race
    UnitClass = saved.class
    C_Map = saved.map
    CreateVector2D = saved.vector
    IsQuestFlaggedCompleted = saved.flagged
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.spawnRawMemo = nil
    JustLevelData.Invalidate()
end
checkDalaranPatrolsBeforeBlood()

function checkRemainingKillTargets()
    local saved = {
        lib = ns.LibQuestieDB,
        questie = Questie,
        loader = QuestieLoader,
        log = C_QuestLog,
        level = UnitLevel,
        faction = UnitFactionGroup,
        race = UnitRace,
        class = UnitClass,
        map = C_Map,
        vector = CreateVector2D,
        flagged = IsQuestFlaggedCompleted,
        yards = JustLevelTravel and JustLevelTravel.Yards,
        frame = CreateFrame,
        slash = SlashCmdList,
    }
    local hordeMask = 8589934770
    local objectives = {
        [545] = {
            { text = "Dalaran Summoner slain: 2/6", type = "monster", numFulfilled = 2, numRequired = 6, finished = false },
            { text = "Elemental Slave slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
        },
        [226] = {
            { text = "Starving Dire Wolf slain: 11/12", type = "monster", numFulfilled = 11, numRequired = 12, finished = false },
            { text = "Rabid Dire Wolf slain: 6/8", type = "monster", numFulfilled = 6, numRequired = 8, finished = false },
        },
    }
    ns.LibQuestieDB = {
        Support = { Get = function(name)
            if name ~= "ZoneDB" then
                return nil
            end
            return { private = {
                areaIdToUiMapId = "return { [36] = 1416, [267] = 1424 }",
                areaIdToUiMapIdOverride = "return {}",
                subZoneToParentZone = "return {}",
                subZoneToParentZoneOverride = "return {}",
            } }
        end },
        Quest = {
            GetAllIds = function()
                return { 544, 93680, 545, 226 }
            end,
            name = function(id)
                return ({
                    [544] = "Prison Break In",
                    [93680] = "Key to the City",
                    [545] = "Dalaran Patrols",
                    [226] = "Wolves at Our Heels",
                })[id]
            end,
            questLevel = function(id)
                return id == 226 and 20 or 35
            end,
            requiredLevel = function()
                return 1
            end,
            requiredRaces = function(id)
                if id == 226 then
                    return 0
                end
                return hordeMask
            end,
            zoneOrSort = function(id)
                return id == 226 and 267 or 36
            end,
            preQuestGroup = function(id)
                if id == 545 then
                    return { 544, 93680 }
                end
            end,
            startedBy = function()
                return { { 2410 } }
            end,
            finishedBy = function()
                return { { 2410 } }
            end,
            objectives = function(id)
                if id == 545 then
                    return { { { 2358 }, { 2359 } } }
                end
                if id == 226 then
                    return { { { 2264 }, { 2265 } } }
                end
                return {}
            end,
        },
        Npc = {
            name = function(id)
                return ({
                    [2410] = "Magus Wordeen Voidglare",
                    [2358] = "Dalaran Summoner",
                    [2359] = "Elemental Slave",
                    [2264] = "Starving Dire Wolf",
                    [2265] = "Rabid Dire Wolf",
                })[id]
            end,
            spawns = function(id)
                if id == 2410 then
                    return { [267] = { { 61.6, 20.85 } } }
                end
                if id == 2358 then
                    return { [36] = { { 24.4, 57.1 }, { 25.6, 61.2 } } }
                end
                if id == 2359 then
                    return { [36] = { { 23.3, 54.8 }, { 25.6, 61.4 } } }
                end
                if id == 2264 then
                    return { [267] = { { 30.0, 40.0 }, { 30.2, 40.1 } } }
                end
                if id == 2265 then
                    return { [267] = { { 30.1, 40.2 }, { 30.3, 40.0 } } }
                end
            end,
            friendlyToFaction = function(id)
                if id == 2410 then
                    return "H"
                end
            end,
            IdsByName = function(name)
                local ids = {
                    ["Dalaran Summoner"] = { 2358 },
                    ["Elemental Slave"] = { 2359 },
                    ["Starving Dire Wolf"] = { 2264 },
                    ["Rabid Dire Wolf"] = { 2265 },
                }
                return ids[name]
            end,
        },
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = { ImportModule = function(_, name)
        if name == "AvailableQuests" then
            return { __availableQuests = {} }
        end
    end }
    IsQuestFlaggedCompleted = function(id)
        return id == 544 or id == 93680
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        GetQuestObjectives = function(id)
            return objectives[id]
        end,
        IsComplete = function()
            return false
        end,
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            local id = objectives._quest == 226 and 226 or 545
            return {
                questID = id,
                title = id == 226 and "Wolves at Our Heels" or "Dalaran Patrols",
                level = 35,
                isHeader = false,
            }
        end,
    }
    UnitLevel = function()
        return 35
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitRace = function()
        return "Orc", "Orc"
    end
    UnitClass = function()
        return "MAGE", "MAGE"
    end
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    C_Map = {
        GetBestMapForUnit = function()
            return objectives._quest == 226 and 1424 or 1416
        end,
        GetPlayerMapPosition = function()
            local x, y = 0.256, 0.613
            if objectives._quest == 226 then
                x, y = 0.301, 0.401
            end
            return {
                x = x,
                y = y,
                GetXY = function(self)
                    return self.x, self.y
                end,
            }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            return 1, { x = (vec.x or 0) * 10000, y = (vec.y or 0) * 10000 }
        end,
    }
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
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return { RegisterEvent = function() end, SetScript = function() end }
    end
    if not JustLevel or not JustLevel.CampTargetBoard then
        dofile("JustLevel.lua")
    end
    if not (JustLevelGuides.DungeonById and JustLevelGuides.DungeonById("dalaran")) then
        dofile("Dungeons/20-29/CityOfDalaran.lua")
    end

    local function namesOfBoard(board)
        return board and table.concat(board.names or {}, ",") or ""
    end
    local function build(guide)
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.uiMapMemo = nil
        JustLevelData.spawnPlaceMemo = nil
        JustLevelData.spawnLocalMemo = nil
        JustLevelData.spawnRawMemo = nil
        JustLevelData.Invalidate()
        local steps
        for _ = 1, 16 do
            local meta
            steps, meta = JustLevelData.Build({
                guide = guide, levelsBelow = 10, levelsAbove = 10, playerLevel = 35,
            })
            if not (meta and (meta.routing or meta.pending)) then
                break
            end
        end
        return steps or {}
    end
    local function finishSummoners(steps)
        JustLevelData.SyncProgress(steps)
        JustLevel.CampTargetBoard(steps)
        objectives[545] = {
            { text = "Dalaran Summoner slain: 6/6", type = "monster", numFulfilled = 6, numRequired = 6, finished = true },
            { text = "Elemental Slave slain: 5/8", type = "monster", numFulfilled = 5, numRequired = 8, finished = false },
        }
        JustLevelData.SyncProgress(steps)
        return JustLevel.RefreshCampProgress(steps)
    end

    objectives._quest = 545
    local leveling = build("dynamic")
    JustLevelData.SyncProgress(leveling)
    local openBoard = JustLevel.CampTargetBoard(leveling)
    check("leveling Targets offer Elemental Slave while both patrol kills are open",
        namesOfBoard(openBoard):find("Elemental Slave", 1, true) ~= nil
        and namesOfBoard(openBoard):find("Dalaran Summoner", 1, true) ~= nil)
    local after = finishSummoners(leveling)
    check("leveling Targets drop finished Summoners and keep Elemental Slave",
        namesOfBoard(after) == "Elemental Slave")

    local dungeon = build("dalaran")
    local dungeonAfter = finishSummoners(dungeon)
    check("City of Dalaran Targets drop finished Summoners and keep Elemental Slave",
        namesOfBoard(dungeonAfter) == "Elemental Slave")

    local key = build("dalaran-sewer-key")
    local keyAfter = finishSummoners(key)
    check("the Dalaran Sewer Key guide offers Elemental Slave after the Summoners",
        namesOfBoard(keyAfter) == "Elemental Slave")

    objectives._quest = 226
    objectives[545] = nil
    local wolves = {
        {
            questId = 226,
            kind = "kill",
            detail = "11/12 Starving Dire Wolf",
            progress = { cur = 11, max = 12 },
            map = 1424,
            x = 0.300,
            y = 0.400,
            targets = { { npcId = 2264, name = "Starving Dire Wolf" } },
            places = { { map = 1424, x = 0.300, y = 0.400 } },
            questObjectives = {
                { detail = "11/12 Starving Dire Wolf", finished = false },
                { detail = "6/8 Rabid Dire Wolf", finished = false },
            },
        },
    }
    objectives[226] = {
        { text = "Starving Dire Wolf slain: 12/12", type = "monster", numFulfilled = 12, numRequired = 12, finished = true },
        { text = "Rabid Dire Wolf slain: 6/8", type = "monster", numFulfilled = 6, numRequired = 8, finished = false },
    }
    JustLevelData.SyncProgress(wolves)
    local wolfBoard = JustLevel.CampTargetBoard(wolves)
    check("Wolves at Our Heels Targets offer Rabid Dire Wolf after the Starving kills",
        namesOfBoard(wolfBoard) == "Rabid Dire Wolf")

    ns.LibQuestieDB = saved.lib
    Questie = saved.questie
    QuestieLoader = saved.loader
    C_QuestLog = saved.log
    UnitLevel = saved.level
    UnitFactionGroup = saved.faction
    UnitRace = saved.race
    UnitClass = saved.class
    C_Map = saved.map
    CreateVector2D = saved.vector
    IsQuestFlaggedCompleted = saved.flagged
    if JustLevelTravel then
        JustLevelTravel.Yards = saved.yards
    end
    CreateFrame = saved.frame
    SlashCmdList = saved.slash
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.spawnRawMemo = nil
    JustLevelData.Invalidate()
end
checkRemainingKillTargets()

-- Hate the Hatefury folds nearby satyr kills onto one stop. After a
-- Shadowstalker tick the kept stop can still read Rogue 0/2, while the
-- quest pane lists Shadowstalker 1/2. Targets has to follow that line.
function checkHatefuryTargetCounts()
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    local previousLog = C_QuestLog
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return { RegisterEvent = function() end, SetScript = function() end }
    end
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
    local objectives = {
        { text = "Hatefury Trickster slain: 2/2", type = "monster", numFulfilled = 2, numRequired = 2, finished = true },
        { text = "Hatefury Hellcaller slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
        { text = "Hatefury Shadowstalker slain: 1/2", type = "monster", numFulfilled = 1, numRequired = 2, finished = false },
        { text = "Hatefury Felsworn slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
        { text = "Hatefury Rogue slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 97265 then
                return objectives
            end
            return previousLog and previousLog.GetQuestObjectives and previousLog.GetQuestObjectives(id) or {}
        end,
    }
    local step = {
        questId = 97265,
        kind = "kill",
        title = "Hate the Hatefury",
        detail = "0/2 Hatefury Rogue",
        progress = { cur = 0, max = 2 },
        map = 1,
        x = 0.50,
        y = 0.50,
        places = { { map = 1, x = 0.50, y = 0.50 } },
        clusterNames = {
            "Hatefury Trickster", "Hatefury Hellcaller", "Hatefury Shadowstalker",
            "Hatefury Felsworn", "Hatefury Rogue",
        },
        targets = {
            { name = "Hatefury Trickster", npcId = 4671 },
            { name = "Hatefury Hellcaller", npcId = 4675 },
            { name = "Hatefury Shadowstalker", npcId = 4674 },
            { name = "Hatefury Felsworn", npcId = 4672 },
            { name = "Hatefury Rogue", npcId = 4670 },
        },
        questObjectives = JustLevelFilter.FormatObjectiveLines(objectives),
    }
    local board = JustLevel.RefreshCampProgress({ step })
    local names = board and table.concat(board.names or {}, ",") or ""
    check("Hate the Hatefury Targets drop the finished Trickster",
        names == "Hatefury Hellcaller,Hatefury Shadowstalker,Hatefury Felsworn,Hatefury Rogue")
    check("Hate the Hatefury Targets keep Shadowstalker on the quest pane 1/2",
        board and board.progressByName
        and board.progressByName["Hatefury Shadowstalker"] == "1/2"
        and board.progressByName["Hatefury Hellcaller"] == "0/2"
        and board.progressByName["Hatefury Felsworn"] == "0/2"
        and board.progressByName["Hatefury Rogue"] == "0/2")
    check("the clustered Rogue stop does not paint every satyr 0/2",
        board and board.progressByName
        and board.progressByName["Hatefury Shadowstalker"] ~= "0/2")

    step.questObjectives = nil
    step.progress = { cur = 0, max = 2 }
    step.detail = "0/2 Hatefury Rogue"
    board = JustLevel.RefreshCampProgress({ step })
    check("a clustered kill with no questObjectives still reads the live quest log",
        board and board.progressByName
        and board.progressByName["Hatefury Shadowstalker"] == "1/2"
        and board.progressByName["Hatefury Hellcaller"] == "0/2"
        and board.progressByName["Hatefury Rogue"] == "0/2")

    step.targets = {
        { name = "Hatefury Hellcaller", npcId = 4675 },
        { name = "Hatefury Shadowstalker", npcId = 4674 },
        { name = "Hatefury Felsworn", npcId = 4672 },
        { name = "Hatefury Rogue", npcId = 4670 },
        { name = "Unknown Satyr" },
    }
    board = JustLevel.RefreshCampProgress({ step })
    check("a creature with no quest-log line stays without a count",
        board and board.progressByName
        and board.progressByName["Unknown Satyr"] == nil
        and board.progressByName["Hatefury Shadowstalker"] == "1/2")

    objectives[3].numFulfilled = 2
    objectives[3].text = "Hatefury Shadowstalker slain: 2/2"
    objectives[3].finished = true
    objectives[2].numFulfilled = 1
    objectives[2].text = "Hatefury Hellcaller slain: 1/2"
    board = JustLevel.RefreshCampProgress({ step })
    local laterNames = board and table.concat(board.names or {}, ",") or ""
    check("a later quest-log tick moves each clustered kill count",
        board and board.progressByName
        and board.progressByName["Hatefury Hellcaller"] == "1/2"
        and laterNames:find("Hatefury Shadowstalker", 1, true) == nil
        and board.progressByName["Hatefury Rogue"] == "0/2")

    C_QuestLog = previousLog
    C_Map = previousMap
    CreateVector2D = previousVector
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end
end
checkHatefuryTargetCounts()

-- Collect camps share one drop item. That count still has to come from the
-- live quest log when the kept stop and questObjectives disagree or are gone.
function checkCollectQuestLogCounts()
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    local previousLog = C_QuestLog
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return { RegisterEvent = function() end, SetScript = function() end }
    end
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
    local objectives = {
        { text = "Lake Skullker Moss: 0/6", type = "item", numFulfilled = 0, numRequired = 6, finished = false },
        { text = "Lake Creeper Moss: 5/6", type = "item", numFulfilled = 5, numRequired = 6, finished = false },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 451 then
                return objectives
            end
            return previousLog and previousLog.GetQuestObjectives and previousLog.GetQuestObjectives(id) or {}
        end,
    }
    local skullker = {
        questId = 451,
        kind = "item",
        detail = "4/6 Lake Skullker Moss",
        progress = { cur = 4, max = 6 },
        collectItemName = "Lake Skullker Moss",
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
        map = 1,
        x = 0.50,
        y = 0.50,
        targets = { { name = "Lake Creeper" }, { name = "Elder Lake Creeper" } },
    }
    local board = JustLevel.RefreshCampProgress({ creeper, skullker })
    check("collect Targets read each drop item from the live quest log",
        board and board.progressByName
        and board.progressByName["Lake Skullker"] == "0/6"
        and board.progressByName["Elder Lake Skullker"] == "0/6"
        and board.progressByName["Lake Creeper"] == "5/6"
        and board.progressByName["Elder Lake Creeper"] == "5/6")
    check("a collect camp does not keep the shared stop 4/6",
        board and board.progressByName
        and board.progressByName["Lake Skullker"] ~= "4/6"
        and board.progressByName["Lake Creeper"] ~= "4/6")
    skullker.collectItemName = "Missing Moss"
    skullker.detail = "4/6 Missing Moss"
    board = JustLevel.RefreshCampProgress({ skullker })
    check("an unmatched collect item stays without a count",
        board and board.names and board.names[1] == "Lake Skullker"
        and board.progressByName
        and board.progressByName["Lake Skullker"] == nil
        and board.progressByName["Elder Lake Skullker"] == nil)

    C_QuestLog = previousLog
    C_Map = previousMap
    CreateVector2D = previousVector
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end
end
checkCollectQuestLogCounts()

-- Hearts of Zeal drops from outdoor Scarlets and from Scarlet Monastery bosses.
-- Outside the instance, Targets must keep the outdoor droppers and leave the
-- bosses off. Inside, those bosses can show. The same filter applies on every
-- guide, including the leveling route.
function checkOutsideInstanceTargets()
    local previousLib = ns.LibQuestieDB
    local previousLoader = QuestieLoader
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousInside = IsInInstance
    local previousInfo = GetInstanceInfo
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousYards = JustLevelTravel and JustLevelTravel.Yards
    local zoneDb = {
        IsDungeonZone = function(areaId)
            return areaId == 796 or areaId == 1581
        end,
        GetUiMapIdByAreaId = function(_, areaId)
            if areaId == 796 then
                return 796
            end
            if areaId == 1581 then
                return 1581
            end
            if areaId == 85 then
                return 1420
            end
        end,
        private = {
            areaIdToUiMapId = "return { [796] = 796, [1581] = 1581, [85] = 1420 }",
            areaIdToUiMapIdOverride = "return {}",
            subZoneToParentZone = "return {}",
            subZoneToParentZoneOverride = "return {}",
        },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "ZoneDB" then
                return zoneDb
            end
        end,
    }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return zoneDb
            end,
        },
        Npc = {
            name = function(id)
                local names = {
                    [4281] = "Scarlet Scout",
                    [3974] = "Houndmaster Loksey",
                    [3975] = "Herod",
                    [639] = "Edwin VanCleef",
                }
                return names[id]
            end,
            IdsByName = function(name)
                local ids = {
                    ["Scarlet Scout"] = { 4281 },
                    ["Houndmaster Loksey"] = { 3974 },
                    ["Herod"] = { 3975 },
                    ["Edwin VanCleef"] = { 639 },
                }
                return ids[name]
            end,
            spawns = function(id)
                if id == 4281 then
                    return { [85] = { { 83.5, 34.5 } } }
                end
                if id == 3974 or id == 3975 then
                    return { [796] = { { -1, -1 } } }
                end
                if id == 639 then
                    return { [1581] = { { -1, -1 } } }
                end
            end,
        },
    }
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.spawnRawMemo = nil
    JustLevelData.npcInsideMemo = nil
    JustLevelData.dungeonZoneMemo = nil
    JustLevelData.Invalidate()

    check("an outdoor Scarlet Scout is not instance-only",
        JustLevelData.NpcOnlyInsideInstance(4281) == false)
    check("Houndmaster Loksey can only be killed inside Scarlet Monastery",
        JustLevelData.NpcOnlyInsideInstance(3974) == true)
    check("a Deadmines boss is instance-only",
        JustLevelData.NpcOnlyInsideInstance(639) == true)

    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Tirisfal Glades"
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1420
        end,
        GetPlayerMapPosition = function()
            return {
                x = 0.830,
                y = 0.338,
                GetXY = function(self)
                    return self.x, self.y
                end,
            }
        end,
        GetMapInfo = function(mapId)
            if mapId == 1420 then
                return { mapID = 1420, mapType = 3, name = "Tirisfal Glades" }
            end
            if mapId == 796 then
                return { mapID = 796, mapType = 4, name = "Scarlet Monastery" }
            end
            if mapId == 1581 then
                return { mapID = 1581, mapType = 4, name = "The Deadmines" }
            end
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
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return { RegisterEvent = function() end, SetScript = function() end }
    end
    JustLevelPath = JustLevelPath or {}
    JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
    if not JustLevel or not JustLevel.CampTargetBoard then
        dofile("JustLevel.lua")
    end

    local zeal = {
        questId = 1113,
        kind = "item",
        detail = "0/20 Heart of Zeal",
        progress = { cur = 0, max = 20 },
        map = 1420,
        x = 0.835,
        y = 0.345,
        places = { { map = 1420, x = 0.835, y = 0.345 } },
        targets = {
            { npcId = 3974, name = "Houndmaster Loksey" },
            { npcId = 3975, name = "Herod" },
            { npcId = 4281, name = "Scarlet Scout" },
            { npcId = 639, name = "Edwin VanCleef" },
        },
    }
    check("outside Scarlet Monastery, Loksey is not a reachable Target",
        JustLevelData.TargetReachableNow(zeal.targets[1], zeal) == false)
    check("outside Scarlet Monastery, the outdoor Scarlet Scout stays reachable",
        JustLevelData.TargetReachableNow(zeal.targets[3], zeal) == true)
    check("outside any instance, a Deadmines boss stays off Targets",
        JustLevelData.TargetReachableNow(zeal.targets[4], zeal) == false)

    local function namesOfBoard(board)
        if not board or type(board.names) ~= "table" then
            return ""
        end
        return table.concat(board.names, ",")
    end
    local outsideBoard = JustLevel.CampTargetBoard({ zeal })
    local outsideNames = namesOfBoard(outsideBoard)
    check("outside the instance, Targets lists the outdoor Scarlet Scout",
        outsideNames:find("Scarlet Scout", 1, true) ~= nil)
    check("outside the instance, Targets omits Scarlet Monastery bosses",
        outsideNames:find("Houndmaster Loksey", 1, true) == nil
        and outsideNames:find("Herod", 1, true) == nil)
    check("outside the instance, Targets omits a different instance boss",
        outsideNames:find("Edwin VanCleef", 1, true) == nil)

    IsInInstance = function()
        return true, "party"
    end
    GetInstanceInfo = function()
        return "Scarlet Monastery"
    end
    C_Map.GetBestMapForUnit = function()
        return 796
    end
    C_Map.GetPlayerMapPosition = function()
        return {
            x = 0.50,
            y = 0.50,
            GetXY = function(self)
                return self.x, self.y
            end,
        }
    end
    zeal.map = 796
    zeal.x = 0.50
    zeal.y = 0.50
    zeal.places = { { map = 796, x = 0.50, y = 0.50 } }
    check("inside Scarlet Monastery, Loksey is a reachable Target",
        JustLevelData.TargetReachableNow(zeal.targets[1], zeal) == true)
    check("inside Scarlet Monastery, a Deadmines boss stays unreachable",
        JustLevelData.TargetReachableNow(zeal.targets[4], zeal) == false)
    local insideBoard = JustLevel.CampTargetBoard({ zeal })
    local insideNames = namesOfBoard(insideBoard)
    check("inside Scarlet Monastery, Targets lists the instance bosses",
        insideNames:find("Houndmaster Loksey", 1, true) ~= nil
        and insideNames:find("Herod", 1, true) ~= nil)
    check("inside Scarlet Monastery, Targets still omits a Deadmines boss",
        insideNames:find("Edwin VanCleef", 1, true) == nil)

    local cathedral = {
        questId = 1053,
        kind = "kill",
        detail = "0/1 Houndmaster Loksey slain",
        progress = { cur = 0, max = 1 },
        insideDungeon = true,
        map = 796,
        x = 0.50,
        y = 0.50,
        targets = { { npcId = 3974, name = "Houndmaster Loksey" } },
    }
    IsInInstance = function()
        return false
    end
    GetInstanceInfo = function()
        return "Tirisfal Glades"
    end
    C_Map.GetBestMapForUnit = function()
        return 1420
    end
    check("an instance kill step stays off Targets while the player is outside",
        JustLevelData.TargetReachableNow(cathedral.targets[1], cathedral) == false)

    ns.LibQuestieDB = previousLib
    QuestieLoader = previousLoader
    C_Map = previousMap
    CreateVector2D = previousVector
    IsInInstance = previousInside
    GetInstanceInfo = previousInfo
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    if JustLevelTravel then
        JustLevelTravel.Yards = previousYards
    end
    JustLevelData.uiMapMemo = nil
    JustLevelData.spawnPlaceMemo = nil
    JustLevelData.spawnLocalMemo = nil
    JustLevelData.spawnRawMemo = nil
    JustLevelData.npcInsideMemo = nil
    JustLevelData.dungeonZoneMemo = nil
    JustLevelData.Invalidate()
end
checkOutsideInstanceTargets()

do
    local previousFlag = IsQuestFlaggedCompleted
    local previousLog = C_QuestLog
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousLib = ns.LibQuestieDB
    local turnedIn = {}
    ns.LibQuestieDB = {
        Quest = {
            name = function()
                return "quest"
            end,
            questLevel = function()
                return 40
            end,
        },
    }
    IsQuestFlaggedCompleted = function(id)
        return turnedIn[id] and true or false
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        GetNumQuestLogEntries = function()
            return 0
        end,
        GetInfo = function()
            return nil
        end,
    }
    UnitLevel = function()
        return 40
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local locked = JustLevelData.Build({ guide = "magram-blade", levelsBelow = 10, levelsAbove = 10 })
    check("a built Blade of the Magram Clan guide stays empty before A Conqueror's Crown",
        findStep(locked, 92841) == nil)
    turnedIn[92743] = true
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local opened = JustLevelData.Build({ guide = "magram-blade", levelsBelow = 10, levelsAbove = 10 })
    check("a built Blade of the Magram Clan guide offers Valley of Bones after A Conqueror's Crown",
        findStep(opened, 92841, "pickup") ~= nil)
    turnedIn[93224] = true
    turnedIn[93226] = true
    turnedIn[1385] = true
    turnedIn[1386] = true
    turnedIn[1369] = true
    turnedIn[1371] = true
    turnedIn[92754] = true
    turnedIn[92818] = true
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local magramWaiting = JustLevelData.Build({ guide = "magram-clan", levelsBelow = 10, levelsAbove = 10 })
    check("a built Magram Clan guide holds later Honored quests until Proof of Concept",
        findStep(magramWaiting, 92893) == nil and findStep(magramWaiting, 92894) == nil
        and findStep(magramWaiting, 92841) == nil)
    turnedIn[92873] = true
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local magramLater = JustLevelData.Build({ guide = "magram-clan", levelsBelow = 10, levelsAbove = 10 })
    check("a built Magram Clan guide offers later Honored quests after Proof of Concept",
        findStep(magramLater, 92893, "pickup") ~= nil and findStep(magramLater, 92894, "pickup") ~= nil)
    IsQuestFlaggedCompleted = previousFlag
    C_QuestLog = previousLog
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    ns.LibQuestieDB = previousLib
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end

do
    local previous = {
        lib = ns.LibQuestieDB,
        questie = Questie,
        loader = QuestieLoader,
        log = C_QuestLog,
        flag = IsQuestFlaggedCompleted,
        level = UnitLevel,
        faction = UnitFactionGroup,
        race = UnitRace,
        class = UnitClass,
        map = C_Map,
        vector = CreateVector2D,
    }
    local done = {}
    local logged = {}
    local available = { [1382] = true, [1385] = true, [1384] = true, [1370] = true }
    local quests = {
        [1382] = { name = "Strange Alliance", level = 35, required = 30, next = 1384, races = 1101, starter = 5396 },
        [1385] = { name = "Brutal Politics", level = 35, required = 30, next = 1386, races = 1101, starter = 5396 },
        [1384] = { name = "Raid on the Kolkar", level = 32, required = 30, pre = { 1382 }, next = 1370, races = 1101, starter = 5397 },
        [1370] = { name = "Stealing Supplies", level = 35, required = 30, pre = { 1384, 1368 }, starter = 5397 },
        [1386] = { name = "Assault on the Kolkar", level = 32, required = 30, pre = { 1385 }, races = 1101, starter = 5398 },
    }
    local spawns = {
        [5396] = { 405, 66.4, 10.8 },
        [5397] = { 405, 36.2, 79.2 },
        [5398] = { 405, 75.0, 68.2 },
    }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [405] = 1443 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return { 1382, 1385, 1384, 1370, 1386 }
            end,
            name = function(id) return quests[id] and quests[id].name end,
            questLevel = function(id) return quests[id] and quests[id].level end,
            requiredLevel = function(id) return quests[id] and quests[id].required end,
            requiredRaces = function(id) return quests[id] and quests[id].races or 0 end,
            zoneOrSort = function() return 405 end,
            preQuestSingle = function(id) return quests[id] and quests[id].pre end,
            nextQuestInChain = function(id) return quests[id] and quests[id].next end,
            startedBy = function(id)
                local row = quests[id]
                return row and { { row.starter } }
            end,
            finishedBy = function(id)
                local row = quests[id]
                return row and { { row.starter } }
            end,
        },
        Npc = {
            name = function(id) return "npc" .. id end,
            spawns = function(id)
                local s = spawns[id]
                return s and { [s[1]] = { { s[2], s[3] } } }
            end,
            friendlyToFaction = function() return "A" end,
        },
    }
    Questie = { API = { isReady = true } }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name == "AvailableQuests" then
                return { __availableQuests = available }
            end
        end,
    }
    IsQuestFlaggedCompleted = function(id) return done[id] and true or false end
    C_QuestLog = {
        IsQuestFlaggedCompleted = IsQuestFlaggedCompleted,
        GetNumQuestLogEntries = function()
            local n = 0
            for _ in pairs(logged) do n = n + 1 end
            return n
        end,
        GetInfo = function(index)
            local n = 0
            for id in pairs(logged) do
                n = n + 1
                if n == index then
                    return { questID = id, title = quests[id] and quests[id].name or "quest", level = 35, isHeader = false }
                end
            end
        end,
    }
    UnitLevel = function() return 35 end
    UnitFactionGroup = function() return "Alliance" end
    UnitRace = function() return "Human", "Human" end
    UnitClass = function() return "WARRIOR", "WARRIOR" end
    CreateVector2D = function(x, y) return { x = x, y = y } end
    C_Map = {
        GetBestMapForUnit = function() return 1443 end,
        GetPlayerMapPosition = function()
            return { x = 0.664, y = 0.108, GetXY = function(self) return self.x, self.y end }
        end,
    }
    local function build(guide)
        JustLevelGuides.ForgetQuestCache()
        JustLevelData.Invalidate()
        local steps, meta
        for _ = 1, 12 do
            steps, meta = JustLevelData.Build({ guide = guide, levelsBelow = 10, levelsAbove = 10, playerLevel = 35 })
            if not (meta and (meta.routing or meta.pending)) then
                break
            end
        end
        return steps or {}
    end
    local open = build("dynamic")
    check("Leveling offers both centaur alliances before either is turned in",
        findStep(open, 1382, "pickup") ~= nil and findStep(open, 1385, "pickup") ~= nil)
    done[1382] = true
    available = { [1385] = true, [1384] = true, [1370] = true }
    local afterGelkis = build("dynamic")
    check("Leveling skips Brutal Politics after Strange Alliance",
        findStep(afterGelkis, 1385, "pickup") == nil and findStep(afterGelkis, 1384, "pickup") ~= nil)
    check("Leveling still waits for Raid on the Kolkar before Stealing Supplies",
        findStep(afterGelkis, 1370, "pickup") == nil)
    check("auto-grab refuses the skipped Magram alliance quest",
        JustLevelData.AllowAutoGrab({ questId = 1385, kind = "pickup" }, { playerLevel = 35 }) == false)
    logged[1385] = true
    local kept = build("dynamic")
    check("Leveling keeps Brutal Politics when it is already in the log",
        findStep(kept, 1385) ~= nil)
    logged[1385] = nil
    done[1382] = nil
    done[1385] = true
    available = { [1382] = true, [1386] = true }
    local afterMagram = build("dynamic")
    check("Leveling skips Strange Alliance after Brutal Politics",
        findStep(afterMagram, 1382, "pickup") == nil)
    done[1385] = nil
    done[93224] = true
    done[93226] = true
    done[1382] = true
    local builtMagram = build("magram-clan")
    check("a built Magram Clan guide hides Brutal Politics after Strange Alliance",
        findStep(builtMagram, 1385, "pickup") == nil)
    local builtGelkis = build("gelkis-clan")
    check("a built Gelkis Clan guide still offers its own follow-up",
        findStep(builtGelkis, 1384, "pickup") ~= nil)

    ns.LibQuestieDB = previous.lib
    Questie = previous.questie
    QuestieLoader = previous.loader
    C_QuestLog = previous.log
    IsQuestFlaggedCompleted = previous.flag
    UnitLevel = previous.level
    UnitFactionGroup = previous.faction
    UnitRace = previous.race
    UnitClass = previous.class
    C_Map = previous.map
    CreateVector2D = previous.vector
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end

local function checkQuestTurnInGuide()
    local previous = {
        log = C_QuestLog,
        map = C_Map,
        vector = CreateVector2D,
        level = UnitLevel,
        faction = UnitFactionGroup,
        flagged = IsQuestFlaggedCompleted,
        complete = IsQuestComplete,
        title = GetQuestLogTitle,
        loader = QuestieLoader,
        lib = ns.LibQuestieDB,
        find = EasyFind,
    }
    local turnedIn = {}
    local log = {
        { questID = 9002, title = "Far Turn-in", isHeader = false, isComplete = 1, level = 50 },
        { questID = 9001, title = "Near Turn-in", isHeader = false, isComplete = 1, level = 12 },
        { questID = 9003, title = "Still Hunting", isHeader = false, isComplete = 0, level = 12 },
        { questID = 9005, title = "Later Chain", isHeader = false, isComplete = 1, level = 12 },
        { questID = 9006, title = "Filtered Ready", isHeader = false, isComplete = 1, level = 50, questTag = "Elite" },
    }
    local quests = {
        [9001] = { name = "Near Turn-in", level = 12, finishedBy = { { 9101 }, {} } },
        [9002] = { name = "Far Turn-in", level = 50, finishedBy = { { 9102 }, {} } },
        [9003] = { name = "Still Hunting", level = 12, finishedBy = { { 9103 }, {} } },
        [9004] = { name = "New Pickup", level = 12, startedBy = { { 9104 }, {} } },
        [9005] = { name = "Later Chain", level = 12, finishedBy = { { 9105 }, {} }, preSingle = { 9001 } },
        [9006] = { name = "Filtered Ready", level = 50, finishedBy = { { 9106 }, {} } },
    }
    local npcs = {
        [9101] = { name = "Near Guard", area = 12, x = 42, y = 50 },
        [9102] = { name = "Far Guard", area = 12, x = 85, y = 50 },
        [9103] = { name = "Hunt Guard", area = 12, x = 44, y = 50 },
        [9104] = { name = "Pickup Guard", area = 12, x = 41, y = 50 },
        [9105] = { name = "Chain Guard", area = 12, x = 43, y = 50 },
        [9106] = { name = "Filter Guard", area = 12, x = 46, y = 50 },
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #log
        end,
        GetInfo = function(i)
            return log[i]
        end,
        IsQuestFlaggedCompleted = function(id)
            return turnedIn[id] and true or false
        end,
        GetQuestObjectives = function()
            return {}
        end,
    }
    IsQuestFlaggedCompleted = function(id)
        return turnedIn[id] and true or false
    end
    IsQuestComplete = function()
        return false
    end
    GetQuestLogTitle = nil
    UnitLevel = function()
        return 20
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1429
        end,
        GetPlayerMapPosition = function()
            return { x = 0.40, y = 0.50, GetXY = function(self) return self.x, self.y end }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                GetUiMapIdByAreaId = function(_, id)
                    return id == 12 and 1429 or nil
                end,
            }
        end,
    }
    ns.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 9001, 9002, 9003, 9004, 9005, 9006 }
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level
            end,
            finishedBy = function(id)
                return quests[id] and quests[id].finishedBy
            end,
            startedBy = function(id)
                return quests[id] and quests[id].startedBy
            end,
            preQuestSingle = function(id)
                return quests[id] and quests[id].preSingle
            end,
        },
        Npc = {
            name = function(id)
                return npcs[id] and npcs[id].name
            end,
            spawns = function(id)
                local npc = npcs[id]
                return npc and { [npc.area] = { { npc.x, npc.y } } } or nil
            end,
        },
        Object = {},
        Item = { GetAllIds = function() return {} end },
    }
    if JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()

    local settings = {
        guide = "turnin",
        levelsBelow = 0,
        levelsAbove = 0,
        hideElite = true,
        hidePvp = true,
        hideEscorts = true,
        hideRepeatable = true,
    }
    local steps, meta = JustLevelData.Build(settings)
    local function ids(list)
        local out = {}
        for i = 1, #list do
            if list[i].questId and not list[i].skipped and not list[i].ride then
                out[#out + 1] = list[i].questId
            end
        end
        return table.concat(out, ",")
    end
    local function onlyTurnIns(list)
        for i = 1, #list do
            local step = list[i]
            if step.questId and not step.skipped and step.kind ~= "turnin" then
                return false
            end
            if step.kind == "pickup" or step.kind == "kill" or step.kind == "item" then
                return false
            end
        end
        return true
    end
    check("Quest Turn In lists only ready hand-ins",
        meta.guide == "turnin" and onlyTurnIns(steps)
        and findStep(steps, 9001, "turnin") and findStep(steps, 9002, "turnin")
        and findStep(steps, 9006, "turnin"))
    check("an unfinished quest stays off Quest Turn In", findStep(steps, 9003) == nil)
    check("a new pickup stays off Quest Turn In", findStep(steps, 9004) == nil)
    check("a later chain quest waits until the previous quest is turned in", findStep(steps, 9005) == nil)
    check("quest filters do not hide a ready turn-in", findStep(steps, 9006, "turnin") ~= nil)
    check("Quest Turn In orders the nearest turn-in first",
        steps[1] and (steps[1].questId == 9001 or (steps[1].ride and steps[2] and steps[2].questId == 9001))
        and ids(steps):find("9001", 1, true) and ids(steps):find("9002", 1, true)
        and (function()
            local nearAt, farAt
            for i = 1, #steps do
                if steps[i].questId == 9001 and not nearAt then nearAt = i end
                if steps[i].questId == 9002 and not farAt then farAt = i end
            end
            return nearAt and farAt and nearAt < farAt
        end)())

    turnedIn[9001] = true
    log[2].isComplete = 1
    for i = #log, 1, -1 do
        if log[i].questID == 9001 then
            table.remove(log, i)
        end
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local afterChain = JustLevelData.Build(settings)
    check("turning in the previous quest offers the later chain turn-in",
        findStep(afterChain, 9005, "turnin") ~= nil and findStep(afterChain, 9001) == nil)

    for i = 1, #log do
        if log[i].questID == 9003 then
            log[i].isComplete = 1
        end
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local afterReady = JustLevelData.Build(settings)
    check("a quest log change rebuilds Quest Turn In with the newly ready hand-in",
        findStep(afterReady, 9003, "turnin") ~= nil)

    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 0
        end,
        GetInfo = function()
            return nil
        end,
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local empty, emptyMeta = JustLevelData.Build(settings)
    check("an empty turn-in list says nothing is ready",
        #empty == 0 and emptyMeta.note == "No quests are ready to turn in.")

    C_QuestLog = previous.log
    C_Map = previous.map
    CreateVector2D = previous.vector
    UnitLevel = previous.level
    UnitFactionGroup = previous.faction
    IsQuestFlaggedCompleted = previous.flagged
    IsQuestComplete = previous.complete
    GetQuestLogTitle = previous.title
    QuestieLoader = previous.loader
    ns.LibQuestieDB = previous.lib
    EasyFind = previous.find
    if JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkQuestTurnInGuide()

function checkClockedSharedMobInject()
    local sharedNpc = 686
    local logQuest = 195
    local sharedPickup = 568
    local ids = { logQuest, sharedPickup }
    local quests = {}
    local spawns = {}
    for i = 1, 16 do
        local questId = 90000 + i
        local npcId = 80000 + i
        ids[#ids + 1] = questId
        quests[questId] = {
            name = "Closer " .. i,
            level = 21,
            startedBy = { { npcId } },
            finishedBy = { { npcId } },
            objectives = { { { npcId } } },
        }
        spawns[npcId] = { [40] = { { 50 + i * 0.1, 50 } } }
    end
    quests[logQuest] = {
        name = "Raptor Mastery",
        level = 21,
        startedBy = { { 9001 } },
        finishedBy = { { 9001 } },
        objectives = { { { sharedNpc } } },
        text = { "Lashtail Raptor slain" },
    }
    quests[sharedPickup] = {
        name = "The Defense of Grom'gol",
        level = 21,
        startedBy = { { 9002 } },
        finishedBy = { { 9002 } },
        objectives = { { { sharedNpc } } },
        text = { "Lashtail Raptor slain" },
    }
    spawns[9001] = { [40] = { { 50, 50 } } }
    spawns[9002] = { [40] = { { 90, 90 } } }
    spawns[sharedNpc] = { [40] = { { 55, 55 } } }

    local previous = {
        level = UnitLevel,
        faction = UnitFactionGroup,
        class = UnitClass,
        race = UnitRace,
        flagged = IsQuestFlaggedCompleted,
        log = C_QuestLog,
        map = C_Map,
        vector = CreateVector2D,
        loader = QuestieLoader,
        timer = C_Timer,
        clock = debugprofilestop,
        lib = ns.LibQuestieDB,
        over = JustLevelFilter.SliceLoadOver,
    }
    UnitLevel = function()
        return 21
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitClass = function()
        return "WARRIOR", "WARRIOR"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    IsQuestFlaggedCompleted = function()
        return false
    end
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = logQuest, title = "Raptor Mastery", isHeader = false, level = 21, isComplete = 0 }
        end,
        GetQuestObjectives = function()
            return { { text = "Lashtail Raptor slain: 2/10", type = "monster", finished = false, numFulfilled = 2, numRequired = 10 } }
        end,
        IsQuestFlaggedCompleted = function()
            return false
        end,
    }
    C_Map = {
        GetBestMapForUnit = function()
            return 1434
        end,
        GetPlayerMapPosition = function()
            return { x = 0.50, y = 0.50 }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            return 0, { x = (vec.x or 0) * 10000, y = (vec.y or 0) * 10000 }
        end,
        GetMapInfo = function()
            return { mapType = 3 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function()
                    return false
                end,
                GetUiMapIdByAreaId = function(_, id)
                    if id == 40 then
                        return 1434
                    end
                    return nil
                end,
            }
        end,
    }
    ns.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [40] = 1434 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Quest = {
            GetAllIds = function()
                return ids
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level
            end,
            requiredLevel = function()
                return 1
            end,
            zoneOrSort = function()
                return 40
            end,
            startedBy = function(id)
                return quests[id] and quests[id].startedBy
            end,
            finishedBy = function(id)
                return quests[id] and quests[id].finishedBy
            end,
            objectives = function(id)
                return quests[id] and quests[id].objectives
            end,
            objectivesText = function(id)
                return quests[id] and (quests[id].text or {})
            end,
        },
        Npc = {
            name = function(id)
                if id == sharedNpc then
                    return "Lashtail Raptor"
                end
                return "NPC " .. tostring(id)
            end,
            spawns = function(id)
                return spawns[id]
            end,
        },
        Object = {},
        Item = { GetAllIds = function() return {} end },
    }

    local ms = 0
    debugprofilestop = function()
        ms = ms + 0.01
        return ms
    end
    C_Timer = { After = function() end }
    JustLevelFilter.SliceLoadOver = function()
        return true
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    if JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    for id in pairs(spawns) do
        JustLevelData.RawSpawns("npc", id, nil, true)
    end
    local settings = {
        guide = "dynamic",
        levelsBelow = 4,
        levelsAbove = 2,
        playerLevel = 21,
        routeStrategy = "xpTravel",
    }
    local steps, meta, err
    local finished = false
    for _ = 1, 2000 do
        local ok, built, builtMeta = pcall(JustLevelData.Build, settings)
        if not ok then
            err = built
            break
        end
        steps, meta = built, builtMeta
        if not (meta and meta.routing) then
            finished = true
            break
        end
    end
    local pickupAt, killAt, closerPickups = nil, nil, 0
    for i = 1, #(steps or {}) do
        if steps[i].questId == sharedPickup and steps[i].kind == "pickup" then
            pickupAt = i
        end
        if steps[i].questId == logQuest and steps[i].kind == "kill" then
            killAt = i
        end
        local closerId = tonumber(steps[i].questId) or 0
        if steps[i].kind == "pickup" and closerId >= 90001 and closerId <= 90016 then
            closerPickups = closerPickups + 1
        end
    end
    check("a clocked score slice can gather a leftover shared-mob pickup",
        err == nil and finished and pickupAt ~= nil and killAt ~= nil and pickupAt < killAt)
    check("a clocked multi-slice Build keeps woven closer pickups",
        err == nil and finished and closerPickups > 0 and #(steps or {}) > 3)

    UnitLevel = previous.level
    UnitFactionGroup = previous.faction
    UnitClass = previous.class
    UnitRace = previous.race
    IsQuestFlaggedCompleted = previous.flagged
    C_QuestLog = previous.log
    C_Map = previous.map
    CreateVector2D = previous.vector
    QuestieLoader = previous.loader
    C_Timer = previous.timer
    debugprofilestop = previous.clock
    ns.LibQuestieDB = previous.lib
    JustLevelFilter.SliceLoadOver = previous.over
    if JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkClockedSharedMobInject()
