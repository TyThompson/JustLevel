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
    check("forever quest-log unit and criteria events stay registered as markers",
        quietText:find('RegisterEvent("UNIT_QUEST_LOG_CHANGED")', 1, true) ~= nil
        and quietText:find('RegisterEvent("QUEST_LOG_CRITERIA_UPDATE")', 1, true) ~= nil
        and quietText:find('RegisterEvent("QUEST_WATCH_UPDATE")', 1, true) ~= nil
        and quietText:find('return event == "UNIT_QUEST_LOG_CHANGED" and unit == "player"', 1, true) ~= nil
        and quietText:find('event == "QUEST_LOG_CRITERIA_UPDATE"', 1, true) ~= nil
        and quietText:find("if questLogTick.isMarker(event, arg1) then", 1, true) ~= nil
        and quietText:find("questLogTick.scheduleCatchUp()", 1, true) ~= nil)
    check("a marker event does not walk the quest log on the tick itself",
        quietText:find("They do not walk the quest log or repaint the pane", 1, true) ~= nil
        and quietText:find('if event == "QUEST_LOG_UPDATE" then', 1, true) ~= nil
        and quietText:find("questLogTick.apply()", 1, true) ~= nil)
    check("several quest-log ticks queue one next-frame catch-up",
        quietText:find("if questLogTick.catchUpArmed then", 1, true) ~= nil
        and quietText:find("C_Timer.After(0, questLogTick.catchUp)", 1, true) ~= nil)
    check("a non-player quest-log tick does not rebuild a normal guide",
        quietText:find('if event == "UNIT_QUEST_LOG_CHANGED" then', 1, true) ~= nil
        and quietText:find("A normal guide must not rebuild from them", 1, true) ~= nil)
    do
        local uiFile = io.open("JustLevelUI.lua", "r")
        local uiText = uiFile:read("*a")
        uiFile:close()
        check("a quest-log tick paints only the cards whose counts changed",
            uiText:find("Paint only those cards", 1, true) ~= nil
            and uiText:find("local selective = flash ~= nil or done ~= nil", 1, true) ~= nil
            and uiText:find("if not selective or marked or textChanged then", 1, true) ~= nil)
    end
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

function checkSatyrHornCollects()
    local previousLog = C_QuestLog
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousFaction = UnitFactionGroup
    local previousLevel = UnitLevel
    local previousDone = IsQuestFlaggedCompleted
    local ns = JustLevelNS
    local previousLib = ns.LibQuestieDB
    JustLevelData.Invalidate()
    local satyrIds = { 3752, 3754, 3755, 3757, 3758, 3759, 3762, 3763, 3765, 3767, 3770, 3771, 3898, 3899, 3900, 4619, 10647, 228920 }
    local hoofIds = { 3752, 3754, 3755, 3757, 3758, 3759, 3762, 3763, 3765, 3767, 3770, 3771, 228920 }
    local names = {
        [3752] = "Xavian Rogue",
        [3754] = "Xavian Betrayer",
        [3755] = "Xavian Felsworn",
        [3757] = "Xavian Hellcaller",
        [3758] = "Felmusk Satyr",
        [3759] = "Felmusk Rogue",
        [3762] = "Felmusk Felsworn",
        [3763] = "Felmusk Shadowstalker",
        [3765] = "Bleakheart Satyr",
        [3767] = "Bleakheart Trickster",
        [3770] = "Bleakheart Shadowstalker",
        [3771] = "Bleakheart Hellcaller",
        [3898] = "Aligar the Tormentor",
        [3899] = "Balizar the Umbrage",
        [3900] = "Caedakar the Vicious",
        [4619] = "Geltharis",
        [10647] = "Prince Raze",
        [228920] = "Bleakheart Trickster",
        [12724] = "Pixel",
        [3901] = "Illiyana",
        [6408] = "Ula'elek",
        [6200] = "Legashi Satyr",
        [6201] = "Legashi Rogue",
        [6202] = "Legashi Hellcaller",
        [236867] = "Legashi Soulstealer",
        [236874] = "Legashi Hellraiser",
        [236876] = "Legashi Blackguard",
        [235903] = "Ekkal",
        [5810] = "Uzzek",
        [3130] = "Thunder Lizard",
        [3131] = "Lightning Hide",
    }
    local items = {
        [5481] = { name = "Satyr Horns", npcs = satyrIds },
        [7128] = { name = "Uncloven Satyr Hoof", npcs = hoofIds },
        [235256] = { name = "Severed Legashi Horn", npcs = { 6200, 6201, 6202, 236867, 236874, 236876 } },
        [6486] = { name = "Singed Scale", npcs = { 3130, 3131 } },
    }
    local quests = {
        [6441] = { name = "Satyr Horns", item = 5481, endNpc = 12724, level = 26 },
        [1032] = { name = "Satyr Slaying!", item = 5481, endNpc = 3901, level = 32 },
        [1842] = { name = "Satyr Hooves", item = 7128, endNpc = 6408, level = 30 },
        [86747] = { name = "Legashi Horns", endNpc = 235903, level = 53 },
        [1498] = { name = "Path of Defense", item = 6486, endNpc = 5810, level = 10 },
    }
    local spawns = {}
    for id in pairs(names) do
        spawns[id] = { [331] = { { 73, 61 } } }
    end
    ns.LibQuestieDB = {
        Quest = {
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level or 20
            end,
            requiredLevel = function()
                return 20
            end,
            objectives = function(id)
                local row = quests[id]
                if row and row.item then
                    return { nil, nil, { { row.item } } }
                end
                return nil
            end,
            finishedBy = function(id)
                local row = quests[id]
                if row then
                    return { { row.endNpc } }
                end
                return nil
            end,
            startedBy = function(id)
                local row = quests[id]
                if row then
                    return { { row.endNpc } }
                end
                return nil
            end,
        },
        Item = {
            name = function(id)
                return items[id] and items[id].name
            end,
            npcDrops = function(id)
                return items[id] and items[id].npcs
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
                    return { private = { areaIdToUiMapId = { [331] = 1440 } } }
                end
                return nil
            end,
        },
    }
    local objectives = {}
    local logRows = {}
    local completed = {}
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
        IsQuestFlaggedCompleted = function(id)
            return completed[id] and true or false
        end,
    }
    IsQuestFlaggedCompleted = function(id)
        return completed[id] and true or false
    end
    local function named(step, name)
        for i = 1, #(step and step.targets or {}) do
            if step.targets[i].name == name then
                return true
            end
        end
        return false
    end
    local function itemStep(list, questId)
        for i = 1, #(list or {}) do
            if list[i].questId == questId and list[i].kind == "item" then
                return list[i]
            end
        end
        return nil
    end
    local settings = { guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 26 }
    local base = { { questId = 7, kind = "kill", title = "Other", map = 1, x = 0, y = 0 } }

    logRows = { { questID = 6441, title = "Satyr Horns", isHeader = false, level = 26, isComplete = 0 } }
    objectives[6441] = {
        { text = "Satyr Horns: 0/16", type = "item", numFulfilled = 0, numRequired = 16, finished = false },
    }
    local horns = itemStep(JustLevelData.PatchLog(base, settings), 6441)
    check("Satyr Horns names the Xavian satyrs", horns and named(horns, "Xavian Rogue") and named(horns, "Felmusk Satyr"))
    check("Satyr Horns names the Bleakheart satyrs the old drop cut left off",
        horns and named(horns, "Bleakheart Satyr") and named(horns, "Bleakheart Hellcaller") and named(horns, "Prince Raze"))
    check("Satyr Horns keeps a GPS pin for the first drop camp",
        horns and type(horns.places) == "table" and #horns.places >= 1)
    check("Satyr Horns lists each satyr name once", horns and #horns.targets == 17)

    logRows = { { questID = 1032, title = "Satyr Slaying!", isHeader = false, level = 32, isComplete = 0 } }
    objectives[1032] = {
        { text = "Satyr Horns: 0/16", type = "item", numFulfilled = 0, numRequired = 16, finished = false },
    }
    local slaying = itemStep(JustLevelData.PatchLog(base, settings), 1032)
    check("Satyr Slaying names the same Bleakheart horn camps",
        slaying and named(slaying, "Bleakheart Shadowstalker") and named(slaying, "Geltharis"))

    logRows = { { questID = 86747, title = "Legashi Horns", isHeader = false, level = 53, isComplete = 0 } }
    objectives[86747] = {
        { text = "Severed Legashi Horn: 0/5", type = "item", numFulfilled = 0, numRequired = 5, finished = false },
    }
    local legashi = itemStep(JustLevelData.PatchLog(base, settings), 86747)
    check("Legashi Horns names the Legashi satyrs when Questie has no item row",
        legashi and named(legashi, "Legashi Satyr") and named(legashi, "Legashi Blackguard") and not named(legashi, "Legashi satyrs"))

    UnitClass = function()
        return "Warrior", "WARRIOR"
    end
    UnitRace = function()
        return "Orc", "Orc"
    end
    UnitFactionGroup = function()
        return "Horde"
    end
    UnitLevel = function()
        return 25
    end
    completed = { [1823] = true, [1824] = true, [1825] = true, [1838] = true, [1839] = true }
    logRows = { { questID = 1842, title = "Satyr Hooves", isHeader = false, level = 30, isComplete = 0 } }
    objectives[1842] = {
        { text = "Uncloven Satyr Hoof: 0/7", type = "item", numFulfilled = 0, numRequired = 7, finished = false },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local hoofSteps = JustLevelData.Build({ guide = "class-1843-all", levelsBelow = 10, levelsAbove = 10 })
    local hooves = itemStep(hoofSteps, 1842)
    check("the Brutal Gauntlets guide collects Satyr Hooves from the satyrs",
        hooves and named(hooves, "Xavian Hellcaller") and named(hooves, "Bleakheart Satyr") and not named(hooves, "Ula'elek"))
    local hoofTurnin
    for i = 1, #hoofSteps do
        if hoofSteps[i].questId == 1842 and hoofSteps[i].kind == "turnin" then
            hoofTurnin = hoofSteps[i]
        end
    end
    check("Satyr Hooves still turns in to Ula'elek after the collect step",
        hoofTurnin and hoofTurnin.npcId == 6408)

    logRows = { { questID = 1842, title = "Satyr Hooves", isHeader = false, level = 30, isComplete = 1 } }
    objectives[1842] = {
        { text = "Uncloven Satyr Hoof: 7/7", type = "item", numFulfilled = 7, numRequired = 7, finished = true },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local readyHooves = JustLevelData.Build({ guide = "class-1843-all", levelsBelow = 10, levelsAbove = 10 })
    check("finished Satyr Hooves stays a turn-in",
        readyHooves[1] and readyHooves[1].questId == 1842 and readyHooves[1].kind == "turnin" and not itemStep(readyHooves, 1842))

    completed = {}
    logRows = { { questID = 1498, title = "Path of Defense", isHeader = false, level = 10, isComplete = 0 } }
    objectives[1498] = {
        { text = "Singed Scale: 0/5", type = "item", numFulfilled = 0, numRequired = 5, finished = false },
    }
    UnitLevel = function()
        return 12
    end
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local defense = JustLevelData.Build({ guide = "class-1503-all", levelsBelow = 10, levelsAbove = 10 })
    local scales = itemStep(defense, 1498)
    check("Path of Defense names the Singed Scale droppers",
        scales and named(scales, "Thunder Lizard") and named(scales, "Lightning Hide") and not named(scales, "Uzzek"))

    UnitClass = function()
        return "Hunter", "HUNTER"
    end
    UnitRace = function()
        return "NightElf", "NightElf"
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitLevel = function()
        return 53
    end
    completed = {}
    local timber = JustLevelGuides.ById("timbermaw-hold")
    if timber and timber.quests then
        for i = 1, #timber.quests do
            local quest = timber.quests[i]
            if quest.id ~= 86747 and not quest.repeatable then
                completed[quest.id] = true
            end
        end
    end
    logRows = { { questID = 86747, title = "Legashi Horns", isHeader = false, level = 53, isComplete = 0 } }
    objectives[86747] = {
        { text = "Severed Legashi Horn: 0/5", type = "item", numFulfilled = 0, numRequired = 5, finished = false },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local timberSteps = JustLevelData.Build({ guide = "timbermaw-hold", levelsBelow = 20, levelsAbove = 20 })
    local timberHorns = itemStep(timberSteps, 86747)
    check("Timbermaw Legashi Horns names the satyrs instead of the camp label",
        timberHorns and named(timberHorns, "Legashi Hellraiser") and named(timberHorns, "Legashi Soulstealer") and not named(timberHorns, "Legashi satyrs"))

    C_QuestLog = previousLog
    UnitClass = previousClass
    UnitRace = previousRace
    UnitFactionGroup = previousFaction
    UnitLevel = previousLevel
    IsQuestFlaggedCompleted = previousDone
    ns.LibQuestieDB = previousLib
    JustLevelData.Invalidate()
end
checkSatyrHornCollects()

do
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    if not JustLevel or not JustLevel.ShareDungeonQuests then
        dofile("JustLevel.lua")
    end
    CreateFrame = previousFrame
    SlashCmdList = previousSlash

    check("dungeon share keeps only quests that dungeon owns", (function()
        local ids = JustLevelFilter.DungeonShareQuestIds({ 153, 42, 65, 42 }, function(questId)
            return JustLevelData.DungeonOwnsQuest("deadmines", questId)
        end)
        return #ids == 2 and ids[1] == 153 and ids[2] == 65
    end)())
    check("a leveling quest stays out of a dungeon share",
        JustLevelData.DungeonOwnsQuest("deadmines", 42) == false)
    check("Deadmines owns its outdoor chain quest",
        JustLevelData.DungeonOwnsQuest("deadmines", 153) == true)
    check("Scarlet Monastery does not own a Deadmines outdoor quest",
        JustLevelData.DungeonOwnsQuest("sm", 153) == false)
    check("quest filters do not decide dungeon share membership", (function()
        local hidden = JustLevelFilter.QuestTypeHidden({ tagId = 84 }, { hideEscorts = true })
        local ids = JustLevelFilter.DungeonShareQuestIds({ 153 }, function(questId)
            return JustLevelData.DungeonOwnsQuest("deadmines", questId)
        end)
        return hidden == true and #ids == 1 and ids[1] == 153
    end)())

    local previousDb = JustLevelDB
    local previousRaid = IsInRaid
    local previousGroup = IsInGroup
    local previousLink = GetQuestLink
    local previousChat = C_ChatInfo
    local previousFrameChat = DEFAULT_CHAT_FRAME
    local previousLog = C_QuestLog
    local previousUtil = QuestUtil
    local previousPush = QuestLogPushQuest
    local sent = {}
    local shared = {}
    local printed = {}
    JustLevelDB = { guide = "deadmines" }
    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, message)
            printed[#printed + 1] = message
        end,
    }
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 65 then
            return "|cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
        end
        if questId == 42 then
            return "|cff40c040|Hquest:42:5|h[Boars]|h|r"
        end
    end
    C_ChatInfo = {
        SendChatMessage = function(message, chatType)
            sent[#sent + 1] = { message = message, chatType = chatType }
        end,
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 2
        end,
        GetInfo = function(index)
            if index == 1 then
                return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
            end
            return { questID = 42, title = "Boars", isHeader = false }
        end,
        IsPushableQuest = function(questId)
            return questId == 153
        end,
    }
    QuestUtil = {
        ShareQuest = function(questId)
            shared[#shared + 1] = questId
        end,
    }
    QuestLogPushQuest = function()
        shared[#shared + 1] = "QuestLogPushQuest"
    end
    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return false
    end
    sent = {}
    shared = {}
    printed = {}
    check("ShareDungeonQuests stays quiet when not in a party",
        JustLevel.ShareDungeonQuests("deadmines") == false and #sent == 0 and #shared == 0 and #printed == 0)

    IsInRaid = function()
        return true
    end
    IsInGroup = function()
        return true
    end
    sent = {}
    shared = {}
    printed = {}
    check("ShareDungeonQuests stays quiet in a raid",
        JustLevel.ShareDungeonQuests("deadmines") == false and #sent == 0 and #shared == 0 and #printed == 0)

    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return true
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    check("ShareDungeonQuests shares only the dungeon quest through QuestUtil.ShareQuest",
        JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 153
        and #sent == 0
        and #printed == 2
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        and printed[2] == "JustLevel: finished sharing quests.")
    check("dungeon share leaves the rest of the quest log out",
        JustLevel.DungeonShareLogIds("deadmines")[1] == 153
        and JustLevel.DungeonShareLogIds("deadmines")[2] == nil)
    sent = {}
    shared = {}
    printed = {}
    check("ShareDungeonQuests stays quiet on a guide that is not a dungeon",
        JustLevel.ShareDungeonQuests("dynamic") == false and #sent == 0 and #shared == 0 and #printed == 0)
    check("dungeon Share names QuestUtil.ShareQuest and does not post party chat", (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        local printAt = main:find("function JustLevel.PrintDungeonShare(questId)", 1, true)
        local finishAt = main:find("function JustLevel.PrintDungeonShareFinished()", 1, true)
        local shareAt = main:find("function JustLevel.ShareDungeonQuests(guideId)", 1, true)
        local nextAt = main:find("\nlocal frame = CreateFrame(\"Frame\")", shareAt or 1, true)
        if not printAt or not finishAt or not shareAt or not nextAt or printAt > finishAt or finishAt > shareAt then
            return false
        end
        local printBody = main:sub(printAt, shareAt - 1)
        local finishBody = main:sub(finishAt, shareAt - 1)
        local body = main:sub(shareAt, nextAt - 1)
        return body:find("QuestUtil.ShareQuest", 1, true) ~= nil
            and body:find("C_Timer.After(2", 1, true) ~= nil
            and body:find("DungeonSharePartyAlreadyHas", 1, true) ~= nil
            and body:find("PrintDungeonShare", 1, true) ~= nil
            and body:find("PrintDungeonShareFinished", 1, true) ~= nil
            and body:find("SendChatMessage", 1, true) == nil
            and body:find("C_ChatInfo", 1, true) == nil
            and printBody:find('"Sharing " .. link', 1, true) ~= nil
            and printBody:find("DEFAULT_CHAT_FRAME:AddMessage", 1, true) ~= nil
            and printBody:find("SendChatMessage", 1, true) == nil
            and printBody:find("C_ChatInfo", 1, true) == nil
            and printBody:find('"PARTY"', 1, true) == nil
            and printBody:find('"RAID"', 1, true) == nil
            and printBody:find('"INSTANCE_CHAT"', 1, true) == nil
            and finishBody:find('"JustLevel: finished sharing quests."', 1, true) ~= nil
            and finishBody:find("DEFAULT_CHAT_FRAME:AddMessage", 1, true) ~= nil
            and finishBody:find("SendChatMessage", 1, true) == nil
            and finishBody:find("C_ChatInfo", 1, true) == nil
            and finishBody:find('"PARTY"', 1, true) == nil
            and finishBody:find('"RAID"', 1, true) == nil
            and finishBody:find('"INSTANCE_CHAT"', 1, true) == nil
    end)())
    check("the quest-log party count excludes the local player", (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        local countAt = main:find("function JustLevel.DungeonSharePartyOnQuestCount(questId)", 1, true)
        local nextAt = main:find("function JustLevel.DungeonSharePartyAlreadyHas(questId)", countAt or 1, true)
        if not countAt or not nextAt then
            return false
        end
        local body = main:sub(countAt, nextAt - 1)
        return body:find("QuestUtils_GetNumPartyMembersOnQuest", 1, true) ~= nil
            and body:find('C_QuestLog.IsUnitOnQuest, "party" .. i, questId', 1, true) ~= nil
            and body:find('"player"', 1, true) == nil
    end)())
    check("Share skips a quest when the quest-log count equals the other party members",
        JustLevelFilter.DungeonSharePartyAlreadyHas(1, 1) == true
        and JustLevelFilter.DungeonSharePartyAlreadyHas(4, 4) == true
        and JustLevelFilter.DungeonSharePartyAlreadyHas(0, 1) == false
        and JustLevelFilter.DungeonSharePartyAlreadyHas(1, 2) == false
        and JustLevelFilter.DungeonSharePartyAlreadyHas(0, 0) == false
        and JustLevelFilter.DungeonSharePartyAlreadyHas(nil, 1) == false
        and JustLevelFilter.DungeonSharePartyAlreadyHas(1, nil) == false)
    check("completed and missing-prereq share results name the party member",
        JustLevelFilter.DungeonShareCannotTakeName("Bob has completed that quest.") == "Bob"
        and JustLevelFilter.DungeonShareCannotTakeName("Bob hasn't completed all of the prerequisite quests required for that quest.") == "Bob"
        and JustLevelFilter.DungeonShareCannotTakeName("Bob is already on that quest.") == nil)
    check("a party-wide share skips a quest when a grouped member cannot take it",
        JustLevelFilter.DungeonShareSkipQuest({ "bob" }, { bob = true }) == true
        and JustLevelFilter.DungeonShareSkipQuest({ "ann" }, { bob = true }) == false
        and JustLevelFilter.DungeonShareSkipQuest({}, { bob = true }) == true)

    local previousTimer = C_Timer
    local previousExists = UnitExists
    local previousName = UnitName
    local previousMessage = GetGameMessageInfo
    local timers = {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 3
        end,
        GetInfo = function(index)
            if index == 1 then
                return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
            end
            if index == 2 then
                return { questID = 65, title = "The Defias Brotherhood", isHeader = false }
            end
            return { questID = 42, title = "Boars", isHeader = false }
        end,
        IsPushableQuest = function(questId)
            return questId == 153 or questId == 65
        end,
    }
    C_Timer = {
        After = function(delay, fn)
            timers[#timers + 1] = { delay = delay, fn = fn }
        end,
    }
    UnitExists = function(unit)
        return unit == "party1"
    end
    UnitName = function(unit)
        if unit == "party1" then
            return "Bob"
        end
    end
    JustLevel._dungeonShare = nil
    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return true
    end
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("ShareDungeonQuests shares the first dungeon quest, then waits 2 seconds",
        JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 153
        and #timers == 1
        and timers[1].delay == 2
        and #sent == 0
        and #printed == 1
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r")
    check("a second Share click waits for the quests already going out",
        JustLevel.ShareDungeonQuests("deadmines") == false and #shared == 1 and #printed == 1)
    timers[1].fn()
    check("the next dungeon quest shares after the 2 second wait",
        #shared == 2
        and shared[2] == 65
        and #sent == 0
        and #printed == 3
        and printed[2] == "Sharing |cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
        and printed[3] == "JustLevel: finished sharing quests.")

    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    JustLevel.ShareDungeonQuests("deadmines")
    check("a completed-quest share result skips that quest for the rest of the session", (function()
        JustLevel.NoteDungeonShareCannotTake("Bob has completed that quest.")
        timers[1].fn()
        sent = {}
        shared = {}
        printed = {}
        timers = {}
        return JustLevel.ShareDungeonQuests("deadmines") == true
            and #shared == 1
            and shared[1] == 65
            and #sent == 0
            and #printed == 2
            and printed[1] == "Sharing |cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
            and printed[2] == "JustLevel: finished sharing quests."
    end)())

    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    JustLevel.ShareDungeonQuests("deadmines")
    check("a missing-prereq share result skips that quest for the rest of the session", (function()
        JustLevel.NoteDungeonShareCannotTake("Bob hasn't completed all of the prerequisite quests required for that quest.")
        timers[1].fn()
        sent = {}
        shared = {}
        printed = {}
        timers = {}
        return JustLevel.ShareDungeonQuests("deadmines") == true
            and #shared == 1
            and shared[1] == 65
            and #sent == 0
            and #printed == 2
            and printed[1] == "Sharing |cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
            and printed[2] == "JustLevel: finished sharing quests."
    end)())

    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    timers = {}
    JustLevel.ShareDungeonQuests("deadmines")
    GetGameMessageInfo = function()
        return "ERR_QUEST_PUSH_ONQUEST_S"
    end
    check("already-on-quest is not a session skip", (function()
        JustLevel.NoteDungeonShareCannotTake("Bob is already on that quest.", 12)
        timers[1].fn()
        sent = {}
        shared = {}
        timers = {}
        return JustLevel.ShareDungeonQuests("deadmines") == true
            and #shared == 1
            and shared[1] == 153
    end)())

    local previousSubgroup = GetNumSubgroupMembers
    local previousParty = GetNumPartyMembers
    local previousQuestUtils = QuestUtils_GetNumPartyMembersOnQuest
    GetNumSubgroupMembers = function()
        return 1
    end
    GetNumPartyMembers = function()
        return 1
    end
    QuestUtils_GetNumPartyMembersOnQuest = function(questId)
        if questId == 153 then
            return 1
        end
        return 0
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("Share skips a dungeon quest the whole party already has",
        JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 65
        and #timers == 0
        and #sent == 0
        and #printed == 2
        and printed[1] == "Sharing |cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
        and printed[2] == "JustLevel: finished sharing quests.")

    QuestUtils_GetNumPartyMembersOnQuest = function()
        return 1
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("Share stays quiet when every held dungeon quest is already on the whole party",
        JustLevel.ShareDungeonQuests("deadmines") == false
        and #shared == 0
        and #sent == 0
        and #printed == 0)

    QuestUtils_GetNumPartyMembersOnQuest = function(questId)
        if questId == 153 then
            return 0
        end
        return 1
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("Share still offers a dungeon quest a party member is missing",
        JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 153
        and #sent == 0
        and #printed == 2
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        and printed[2] == "JustLevel: finished sharing quests.")

    QuestUtils_GetNumPartyMembersOnQuest = nil
    C_QuestLog.IsUnitOnQuest = function(unit, questId)
        return unit == "party1" and questId == 153
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("without the quest-log helper, Share counts party units on the quest",
        JustLevel.DungeonSharePartyOnQuestCount(153) == 1
        and JustLevel.DungeonSharePartyOnQuestCount(65) == 0
        and JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 65
        and #sent == 0
        and #printed == 2
        and printed[1] == "Sharing |cff40c040|Hquest:65:18|h[The Defias Brotherhood]|h|r"
        and printed[2] == "JustLevel: finished sharing quests.")

    GetNumSubgroupMembers = function()
        return 2
    end
    C_QuestLog.IsUnitOnQuest = function(unit, questId)
        return questId == 153 and (unit == "party1" or unit == "party2")
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    timers = {}
    check("two party members on the quest skip Share only when both are grouped",
        JustLevel.DungeonSharePartyMemberCount() == 2
        and JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 1
        and shared[1] == 65)

    GetNumSubgroupMembers = function()
        return 1
    end
    QuestUtils_GetNumPartyMembersOnQuest = function()
        return 0
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    JustLevel.ShareDungeonQuests("deadmines")
    QuestUtils_GetNumPartyMembersOnQuest = function(questId)
        if questId == 65 then
            return 1
        end
        return 0
    end
    check("a later Share wait skips a quest the party picked up during the wait", (function()
        timers[1].fn()
        return #shared == 1
            and shared[1] == 153
            and #sent == 0
            and #printed == 2
            and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
            and printed[2] == "JustLevel: finished sharing quests."
    end)())

    local previousShareQuest = QuestUtil.ShareQuest
    QuestUtil.ShareQuest = function()
        error("share failed")
    end
    QuestUtils_GetNumPartyMembersOnQuest = function()
        return 0
    end
    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    check("a failed game share does not print Sharing",
        JustLevel.ShareDungeonQuests("deadmines") == true
        and #shared == 0
        and #sent == 0
        and #printed == 0
        and #timers == 1)
    timers[1].fn()
    check("a dungeon Share pass prints that sharing finished after the last quest",
        #shared == 0
        and #sent == 0
        and #printed == 1
        and printed[1] == "JustLevel: finished sharing quests.")
    QuestUtil.ShareQuest = previousShareQuest

    JustLevel._dungeonShare = nil
    sent = {}
    shared = {}
    printed = {}
    timers = {}
    JustLevel.ShareDungeonQuests("deadmines")
    IsInGroup = function()
        return false
    end
    timers[1].fn()
    check("leaving the party mid-share does not print that sharing finished",
        #shared == 1
        and #sent == 0
        and #printed == 1
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r")
    IsInGroup = function()
        return true
    end

    GetNumSubgroupMembers = previousSubgroup
    GetNumPartyMembers = previousParty
    QuestUtils_GetNumPartyMembersOnQuest = previousQuestUtils
    C_QuestLog.IsUnitOnQuest = nil

    JustLevelDB = previousDb
    IsInRaid = previousRaid
    IsInGroup = previousGroup
    GetQuestLink = previousLink
    C_ChatInfo = previousChat
    DEFAULT_CHAT_FRAME = previousFrameChat
    C_QuestLog = previousLog
    QuestUtil = previousUtil
    QuestLogPushQuest = previousPush
    C_Timer = previousTimer
    UnitExists = previousExists
    UnitName = previousName
    GetGameMessageInfo = previousMessage
    JustLevel._dungeonShare = nil
end

-- A dungeon guide lists that instance and its outdoor lead-in. Accepting a
-- quest that is not part of the open guide must not splice it onto the pane.
function checkDungeonPaneAccept()
    local previousLog = C_QuestLog
    local previousLib = JustLevelNS.LibQuestieDB
    local previousLoader = QuestieLoader
    local previousLevel = UnitLevel
    local previousFaction = UnitFactionGroup
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousMap = C_Map
    if not JustLevelGuides.DungeonById("hall-of-thanes") then
        local tocFile = io.open("JustLevel.toc", "r")
        local tocText = tocFile:read("*a")
        tocFile:close()
        for name in tocText:gmatch("Dungeons/(%d+%-%d+/[%w_]+%.lua)") do
            dofile("Dungeons/" .. name)
        end
    end
    UnitLevel = function()
        return 16
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitClass = function()
        return "Warrior", "WARRIOR"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    C_Map = {
        GetBestMapForUnit = function()
            return 1426
        end,
        GetPlayerMapPosition = function()
            return { x = 0.4, y = 0.5 }
        end,
    }
    local quests = {
        [222] = {
            name = "Ironforge Summons",
            zone = 16919,
            level = 16,
            startedBy = { { 80 }, {}, {} },
        },
        [96391] = {
            name = "The Underground Map",
            zone = 1,
            level = 16,
            startedBy = { {}, {}, { 274268 } },
            objectives = { { { 82, 8 } } },
        },
        [42] = {
            name = "Boars",
            zone = 12,
            level = 16,
            startedBy = { { 15 }, {}, {} },
            objectives = { { { 113, 8 } } },
        },
        [347] = {
            name = "Rethban Ore",
            zone = 44,
            level = 16,
            startedBy = { { 15 }, {}, {} },
            objectives = { nil, nil, { { 2798, 1 } } },
        },
    }
    local logRows = {}
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return #logRows
        end,
        GetInfo = function(index)
            return logRows[index]
        end,
        GetQuestObjectives = function()
            return {}
        end,
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "ZoneDB" then
                return nil
            end
            return {
                IsDungeonZone = function(areaId)
                    return areaId == 16919
                end,
                GetUiMapIdByAreaId = function(_, id)
                    return ({ [16919] = 16919, [1] = 1426, [12] = 1429, [44] = 1433 })[id]
                end,
                GetParentZoneId = function()
                    return nil
                end,
            }
        end,
    }
    JustLevelNS.LibQuestieDB = {
        Quest = {
            GetAllIds = function()
                return { 222, 96391, 42, 347 }
            end,
            name = function(id)
                return quests[id] and quests[id].name
            end,
            questLevel = function(id)
                return quests[id] and quests[id].level or 1
            end,
            requiredLevel = function()
                return 1
            end,
            zoneOrSort = function(id)
                return quests[id] and quests[id].zone or 0
            end,
            startedBy = function(id)
                return quests[id] and quests[id].startedBy
            end,
            finishedBy = function()
                return nil
            end,
            objectives = function(id)
                return quests[id] and quests[id].objectives
            end,
        },
        Item = {
            GetAllIds = function()
                return { 274268, 2798 }
            end,
            name = function(id)
                if id == 274268 then
                    return "Underground Map"
                end
                if id == 2798 then
                    return "Rethban Ore"
                end
            end,
            startQuest = function(id)
                if id == 274268 then
                    return 96391
                end
            end,
            npcDrops = function(id)
                if id == 274268 then
                    return { 82 }
                end
            end,
            objectDrops = function(id)
                if id == 2798 then
                    return { 1732 }
                end
            end,
        },
        Npc = {
            name = function(id)
                return "NPC " .. tostring(id)
            end,
            spawns = function(id)
                if id == 80 then
                    return { [1] = { { 30, 40 } } }
                end
                if id == 15 then
                    return { [12] = { { 20, 20 } } }
                end
                if id == 82 then
                    return { [1] = { { 28, 36 } } }
                end
                if id == 113 then
                    return { [12] = { { 22, 24 } } }
                end
            end,
        },
        Object = {
            name = function(id)
                if id == 1732 then
                    return "Tin Vein"
                end
            end,
            spawns = function(id)
                -- The same tin vein stands in Redridge and inside the hall.
                if id == 1732 then
                    return { [44] = { { 18, 20 } }, [16919] = { { 40, 40 } } }
                end
            end,
        },
    }
    local function hasQuest(steps, questId)
        for i = 1, #(steps or {}) do
            if steps[i].questId == questId then
                return true
            end
        end
        return false
    end
    local settings = { guide = "hall-of-thanes", levelsBelow = 10, levelsAbove = 10, playerLevel = 16 }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local before = JustLevelData.Build(settings)
    check("a dungeon guide lists its outdoor lead-in before any extra accept",
        hasQuest(before, 96391) and hasQuest(before, 222))
    check("a shared world drop is not a dungeon pickup",
        not hasQuest(before, 347) and not hasQuest(before, 42))

    logRows = {
        { questID = 42, title = "Boars", isHeader = false, level = 16 },
        { questID = 347, title = "Rethban Ore", isHeader = false, level = 16 },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local after = JustLevelData.Build(settings)
    check("accepting a non-dungeon quest while a dungeon guide is open does not add it to the Quest Pane",
        not hasQuest(after, 42) and not hasQuest(after, 347)
        and hasQuest(after, 96391) and hasQuest(after, 222))
    check("PatchLog does not splice a random accept onto a dungeon pane",
        JustLevelData.PatchLog(before, settings) == nil)
    check("the dungeon guide does not own the accepted outdoor quests",
        JustLevelData.DungeonOwnsQuest("hall-of-thanes", 42) == false
        and JustLevelData.DungeonOwnsQuest("hall-of-thanes", 347) == false
        and JustLevelData.DungeonOwnsQuest("hall-of-thanes", 96391) == true)

    logRows = {
        { questID = 96391, title = "The Underground Map", isHeader = false, level = 16 },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local leadin = JustLevelData.Build(settings)
    check("accepting the dungeon lead-in keeps it on the Quest Pane",
        hasQuest(leadin, 96391))

    logRows = {
        { questID = 42, title = "Boars", isHeader = false, level = 16 },
    }
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
    local leveling = JustLevelData.Build({ guide = "dynamic", levelsBelow = 10, levelsAbove = 10, playerLevel = 16 })
    check("the leveling pane still lists an accepted outdoor quest",
        hasQuest(leveling, 42))

    C_QuestLog = previousLog
    JustLevelNS.LibQuestieDB = previousLib
    QuestieLoader = previousLoader
    UnitLevel = previousLevel
    UnitFactionGroup = previousFaction
    UnitClass = previousClass
    UnitRace = previousRace
    C_Map = previousMap
    JustLevelGuides.ForgetQuestCache()
    JustLevelData.Invalidate()
end
checkDungeonPaneAccept()

-- Marker events stay cheap; QUEST_LOG_UPDATE syncs once; a party tick
-- must not rebuild the Leveling pane.
local function checkCheapQuestLogTick()
    local queue, onEvent = {}, nil
    local logged = { 42, 43 }
    local objectives = {
        [42] = {
            { text = "Boar slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
        },
        [43] = {
            { text = "Wolf slain: 0/6", type = "monster", numFulfilled = 0, numRequired = 6, finished = false },
        },
    }
    local objectiveReads = 0
    local env = setmetatable({
        JustLevel = {}, JustLevelData = {}, JustLevelFilter = {}, JustLevelGuides = {},
        JustLevelDB = { guide = "dynamic", enabled = true, levelsBelow = 4, levelsAbove = 2 },
        JustLevelTraceDB = {},
        JustLevelFlights = false, JustLevelTravel = false, JustLevelLockboxes = false, JustLevelTooltips = false,
        JustLevelArrow = { Refresh = function() end },
        JustLevelProfessions = { Audit = function() end, Invalidate = function() end },
        JustLevelPath = {
            Normalize = function() return "builtin" end, OnCleared = function() end,
            Ready = function() return true end, MissingText = function() return "" end,
            SyncArrow = function() end,
        },
        JustLevelUI = {
            Show = function() end,
            RefreshProgress = function() return true end,
            CompleteSequenceDuration = function() return 1.71 end,
            NormalizeTheme = function(theme) return theme end,
            RefreshTurnInShade = function() end,
        },
        SlashCmdList = {},
        CreateFrame = function()
            return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end }
        end,
        C_Timer = { After = function(_, f) queue[#queue + 1] = f end },
        GetTime = function() return 100 end,
        UnitLevel = function() return 10 end,
        UnitClass = function() return "WARRIOR", "WARRIOR" end,
        UnitFactionGroup = function() return "Horde" end,
        UnitRace = function() return "Orc", "Orc" end,
        IsInInstance = function() return false end,
        GetInstanceInfo = function() return "Durotar" end,
        C_QuestLog = {
            GetNumQuestLogEntries = function()
                return #logged
            end,
            GetInfo = function(index)
                local id = logged[index]
                return id and { questID = id, title = "Quest " .. id, isHeader = false, level = 5, isComplete = 0 }
            end,
            GetQuestObjectives = function(id)
                objectiveReads = objectiveReads + 1
                return objectives[id]
            end,
            IsQuestFlaggedCompleted = function()
                return false
            end,
        },
        IsQuestFlaggedCompleted = function()
            return false
        end,
        Questie = false, GetLibQuestieDB = false,
    }, { __index = _G })
    env._G = env
    local ns = {}
    for _, file in ipairs({ "JustLevelFilter.lua", "JustLevelGuides.lua", "JustLevelData.lua", "JustLevel.lua" }) do
        local chunk = assert(loadfile(file, "t", env))
        if setfenv then setfenv(chunk, env) end
        chunk("JustLevel", ns)
    end
    ns.LibQuestieDB = {
        Quest = {
            name = function(id)
                return "Quest " .. tostring(id)
            end,
            questLevel = function()
                return 5
            end,
            requiredLevel = function()
                return 1
            end,
            objectives = function()
                return {}
            end,
            startedBy = function()
                return nil
            end,
            finishedBy = function()
                return nil
            end,
        },
        Npc = {
            name = function()
                return nil
            end,
            spawns = function()
                return nil
            end,
        },
        Item = {},
        Object = {},
    }
    env.JustLevel.steps = {
        { questId = 42, kind = "kill", title = "Boars", detail = "0/8 Boar slain", progress = { cur = 0, max = 8 }, map = 1, x = 0.2, y = 0.2 },
        { questId = 43, kind = "kill", title = "Wolves", detail = "0/6 Wolf slain", progress = { cur = 0, max = 6 }, map = 1, x = 0.4, y = 0.4 },
    }
    env.JustLevel.meta = { guide = "dynamic", playerLevel = 10 }
    local syncs, refreshes, paints = 0, 0, 0
    local paintedChanged
    local sync = env.JustLevel.SyncQuestProgress
    env.JustLevel.SyncQuestProgress = function(...)
        syncs = syncs + 1
        return sync(...)
    end
    local refresh = env.JustLevel.Refresh
    env.JustLevel.Refresh = function(...)
        refreshes = refreshes + 1
        return refresh(...)
    end
    env.JustLevelUI.RefreshProgress = function(changed)
        paints = paints + 1
        paintedChanged = changed
        return true
    end
    local function drain()
        local n = 0
        while queue[1] and n < 50 do
            n = n + 1
            table.remove(queue, 1)()
        end
    end
    local function resetCounts()
        syncs, refreshes, paints, objectiveReads = 0, 0, 0, 0
        paintedChanged = nil
        for i = #queue, 1, -1 do
            queue[i] = nil
        end
    end

    resetCounts()
    onEvent(nil, "QUEST_WATCH_UPDATE")
    onEvent(nil, "QUEST_LOG_CRITERIA_UPDATE", 42)
    onEvent(nil, "UNIT_QUEST_LOG_CHANGED", "player")
    check("marker events do not sync or walk the quest log on the tick",
        syncs == 0 and paints == 0 and objectiveReads == 0 and refreshes == 0)
    check("several marker events queue one catch-up", #queue == 1)
    objectives[42][1].numFulfilled = 1
    objectives[42][1].text = "Boar slain: 1/8"
    drain()
    check("the marker catch-up still updates a finished count a frame later",
        syncs == 1 and env.JustLevel.steps[1].progress.cur == 1)
    check("the catch-up paints the card whose count changed",
        paints == 1 and paintedChanged and paintedChanged[1] and not paintedChanged[2])

    resetCounts()
    objectives[42][1].numFulfilled = 2
    objectives[42][1].text = "Boar slain: 2/8"
    onEvent(nil, "UNIT_QUEST_LOG_CHANGED", "player")
    onEvent(nil, "QUEST_WATCH_UPDATE")
    onEvent(nil, "QUEST_LOG_UPDATE")
    check("the following quest-log update syncs once before the catch-up",
        syncs == 1 and paints >= 1 and env.JustLevel.steps[1].progress.cur == 2)
    local queuedAfterUpdate = 0
    for i = 1, #queue do
        if queue[i] then
            queuedAfterUpdate = queuedAfterUpdate + 1
        end
    end
    check("marker events plus the log update still queue one catch-up", queuedAfterUpdate >= 1)
    drain()
    check("the coalesced catch-up syncs once more after the log update", syncs == 2)

    resetCounts()
    objectives[42][1].numFulfilled = 8
    objectives[42][1].text = "Boar slain: 8/8"
    objectives[42][1].finished = true
    onEvent(nil, "QUEST_LOG_UPDATE")
    local finished
    for i = 1, #(env.JustLevel.steps or {}) do
        local step = env.JustLevel.steps[i]
        if step and step.questId == 42 and step.kind == "kill" then
            finished = step
        end
    end
    check("finishing an objective updates the pane from the quest-log update",
        finished and finished.progress and finished.progress.cur == 8 and finished.objectiveDone)
    drain()

    resetCounts()
    onEvent(nil, "UNIT_QUEST_LOG_CHANGED", "party1")
    onEvent(nil, "UNIT_QUEST_LOG_CHANGED", "target")
    check("a non-player quest-log tick does not refresh a normal guide",
        syncs == 0 and refreshes == 0 and paints == 0 and #queue == 0)
end
checkCheapQuestLogTick()
