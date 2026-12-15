-- The quest pane and collect steps.

function checkQuestPane()
    local previousLog = C_QuestLog
    local previousTimer = C_Timer
    local previousClock = debugprofilestop
    local ns = JustLevelNS
    local previousLib = ns.LibQuestieDB
    JustLevelData.Invalidate()
    ns.LibQuestieDB = {
        Quest = {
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
        },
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

    local dungeonPane = {
        { questId = 5724, kind = "turnin", title = "Returning the Lost Satchel", inLog = true },
        { questId = 5725, kind = "turnin", title = "The Power to Destroy...", inLog = true },
        { questId = 7, kind = "kill", title = "Other", inLog = true },
    }
    logRows = { { questID = 7, title = "Other", isHeader = false, level = 5 } }
    local previousCompleted = C_QuestLog.IsQuestFlaggedCompleted
    C_QuestLog.IsQuestFlaggedCompleted = function(id)
        return id == 5724 or id == 5725
    end
    JustLevelGuides.ForgetQuestCache()
    local pruned, didPrune, droppedIds = JustLevelData.PruneFinishedQuests(dungeonPane)
    check("completed turn-ins leave a dungeon pane without PatchLog",
        didPrune and kindOf(pruned, 5724) == nil and kindOf(pruned, 5725) == nil
        and kindOf(pruned, 7) == "kill"
        and droppedIds and droppedIds[1] == 5724 and droppedIds[2] == 5725)
    JustLevelGuides.NoteQuestCompleted(99)
    JustLevelGuides.ForgetQuestCache()
    C_QuestLog.IsQuestFlaggedCompleted = function()
        return false
    end
    local notedPane = {
        { questId = 99, kind = "turnin", title = "Noted", inLog = true },
        { questId = 7, kind = "kill", title = "Other", inLog = true },
    }
    local notedPruned, notedDid = JustLevelData.PruneFinishedQuests(notedPane)
    check("a noted turn-in is pruned even when the flag is still false",
        notedDid and kindOf(notedPruned, 99) == nil and kindOf(notedPruned, 7) == "kill")
    C_QuestLog.IsQuestFlaggedCompleted = previousCompleted
    JustLevelGuides.ForgetQuestCache()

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
    ticks = 0
    local _, dungeonScan = JustLevelData.Build({
        guide = "hall-of-thanes",
        levelsBelow = 10,
        levelsAbove = 10,
        playerLevel = 10,
    })
    check("a dungeon guide yields before keep walks every spawn",
        dungeonScan and dungeonScan.scanning and dungeonScan.routing
        and dungeonScan.scanNote == "checking pickups")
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
    check("objective progress syncs before the quiet log gate",
        quietText:find("JustLevel.SyncQuestProgress()", 1, true) ~= nil
        and quietText:find("Paint the pane before quiet/signature gates", 1, true) ~= nil)
    do
        local flushBody = quietText:match("local function flushHeldStarters%(%)(.-)\nend")
        check("bag updates sync pre-accept reagent counts on the quest card",
            quietText:find("Profession rank quests list reagents before accept", 1, true) ~= nil
            and flushBody
            and flushBody:find("JustLevel.SyncQuestProgress", 1, true) ~= nil
            and flushBody:find("unloggedOnly", 1, true) ~= nil)
    end
    check("forever quest-log unit and criteria events refresh the pane",
        quietText:find('RegisterEvent("UNIT_QUEST_LOG_CHANGED")', 1, true) ~= nil
        and quietText:find('RegisterEvent("QUEST_LOG_CRITERIA_UPDATE")', 1, true) ~= nil
        and quietText:find('event == "UNIT_QUEST_LOG_CHANGED" and arg1 == "player"', 1, true) ~= nil
        and quietText:find('event == "QUEST_LOG_CRITERIA_UPDATE"', 1, true) ~= nil)
    check("questie quest updates sync objective counts before scoring",
        quietText:find("finishing one line of a multi-", 1, true) ~= nil
        and quietText:find("paint objective counts first", 1, true) ~= nil)
    check("partial objective finishes do not rebuild after the green blink",
        quietText:find("finishing only green-blinks; the card stays put", 1, true) ~= nil
        and quietText:find("finished is only set for whole-quest ready", 1, true) ~= nil)
    local dataFile = io.open("JustLevelData.lua", "r")
    local dataText = dataFile:read("*a")
    dataFile:close()
    local invalidateBody = dataText:match("function JustLevelData%.Invalidate%(%)(.-)\nfunction JustLevelData%.DropBuiltGuides")
    check("a quest tick keeps the spot you are standing on",
        invalidateBody and not invalidateBody:find("ResetPlayerSpot", 1, true))
    check("partial finishes leave the card put without a rebuild",
        dataText:find("without dropping the card or sliding neighbors", 1, true) ~= nil
        and dataText:find("Multi-objective card: one line done, siblings", 1, true) ~= nil
        and dataText:find("Finished on an earlier partial tick; still slide now", 1, true) ~= nil)

    C_QuestLog = previousLog
    C_Timer = previousTimer
    debugprofilestop = previousClock
    ns.LibQuestieDB = previousLib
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
        check("savannah patriarch has a classic display id", tableText:find("[3241]=1977", 1, true) ~= nil)
        check("savannah matriarch has a classic display id", tableText:find("[3416]=1058", 1, true) ~= nil)
        check("drywhisker kobold has a classic display id", tableText:find("[2572]=2153", 1, true) ~= nil)
        check("drywhisker surveyor has a classic display id", tableText:find("[2573]=371", 1, true) ~= nil)
        check("drywhisker digger has a classic display id", tableText:find("[2574]=511", 1, true) ~= nil)
        check("mana eater has a classic display id", tableText:find("[4678]=1913", 1, true) ~= nil)
        check("nether maiden has a classic display id", tableText:find("[4679]=159", 1, true) ~= nil)
        check("mage hunter has a classic display id", tableText:find("[4681]=6172", 1, true) ~= nil)
        check("nether sister has a classic display id", tableText:find("[4682]=2834", 1, true) ~= nil)
        check("nether sorceress has a classic display id", tableText:find("[4684]=2737", 1, true) ~= nil)
        check("ley hunter has a classic display id", tableText:find("[4685]=6173", 1, true) ~= nil)

        local uiFile = io.open("JustLevelUI.lua", "r")
        local ui = uiFile:read("*a")
        uiFile:close()
        check("a kill row can show the client model before a click",
            ui:find("if card.showCreature(button, npc, unit, display) then", 1, true) ~= nil
            and ui:find("Prefer the animated PlayerModel for every row:", 1, true) ~= nil
            and ui:find("SetUnit for a live nameplate/target", 1, true) ~= nil
            and ui:find('button.mode ~= "kill" and', 1, true) == nil)
        check("camp rows wire Questie npc ids for portraits",
            ui:find("board.npcIdByName and board.npcIdByName[name]", 1, true) ~= nil)
    end
    checkPortraitCache()
end
checkQuestPane()

function checkHatefuryHorns()
    local previousLog = C_QuestLog
    local ns = JustLevelNS
    local previousLib = ns.LibQuestieDB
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
    ns.LibQuestieDB = {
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
    check("the horn step keeps GPS pins for the first drop NPCs",
        typedItems[2] and type(typedItems[2].places) == "table" and #typedItems[2].places >= 1)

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
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkHatefuryHorns()
