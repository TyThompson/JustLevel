-- Level windows, acceptance, prerequisites, task labels and icons, and greedy paths.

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
    local steps = {
        { questId = 7, kind = "pickup", title = "In window", questLevel = 32 },
        { questId = 261, kind = "pickup", title = "High", questLevel = 39 },
    }
    local grab = JustLevelFilter.RecommendedLists(steps, 34, 4, 2)
    check("auto-grab keeps an in-window pickup", #grab == 1 and grab[1].questId == 7)
    check("auto-grab drops an out-of-window pickup", grab[1] and grab[1].questId ~= 261)
    local all = JustLevelFilter.RecommendedLists(steps)
    check("auto-grab without a player level keeps every pickup", #all == 2)
    local gated = JustLevelFilter.RecommendedLists(steps, function(step)
        return step.questId == 7
    end)
    check("auto-grab allow callback can drop a route pickup", #gated == 1 and gated[1].questId == 7)
end

do
    -- Turn-ins must ignore pickup filters (level window, avoid toggles, dungeon
    -- gates). An allow callback that rejects every step still keeps completes.
    local steps = {
        { questId = 84, kind = "turnin", title = "The Escort", questLevel = 1 },
        { questId = 41, kind = "turnin", title = "PvP Flag", questLevel = 50 },
        { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 32 },
    }
    local grab, complete = JustLevelFilter.RecommendedLists(steps, function()
        return false
    end)
    check("auto-complete keeps turn-ins when allow rejects every pickup", #complete == 2
        and complete[1].questId == 84 and complete[2].questId == 41)
    check("auto-grab allow still drops pickups for complete lists", #grab == 0)
    check("open progress may auto-complete by quest id", JustLevelFilter.AllowAutoComplete(84, nil))
    check("open progress may auto-complete by title alone", JustLevelFilter.AllowAutoComplete(nil, "The Escort"))
    check("blank progress is not auto-completed", not JustLevelFilter.AllowAutoComplete(nil, nil)
        and not JustLevelFilter.AllowAutoComplete(0, "")
        and not JustLevelFilter.AllowAutoComplete(nil, ""))
    check("a blank turn-in delay uses the 100 ms default", JustLevelFilter.ClampQuestDelayMs(nil, 100) == 100)
    check("a typed quest delay is clamped to 0 through 5000 ms",
        JustLevelFilter.ClampQuestDelayMs("80", 100) == 80
        and JustLevelFilter.ClampQuestDelayMs(-4, 100) == 0
        and JustLevelFilter.ClampQuestDelayMs(9000, 100) == 5000
        and JustLevelFilter.ClampQuestDelayMs("nope", 50) == 50)
    local active = {
        { index = 1, questId = 84, title = "The Escort", isComplete = true },
        { index = 2, questId = 99, title = "Not On Route", isComplete = true },
    }
    local routeComplete = { { questId = 41, title = "PvP Flag" } }
    local preferred = JustLevelFilter.PickCompleteOffer(active, {
        { questId = 84, title = "The Escort" },
    })
    check("gossip complete prefers the route turn-in", preferred and preferred.questId == 84)
    local fallback = JustLevelFilter.PickCompleteOffer(active, routeComplete)
    check("gossip complete falls back when filters drop the route match",
        fallback and fallback.questId == 84)
    check("gossip complete with no active offers stays nil",
        JustLevelFilter.PickCompleteOffer({}, routeComplete) == nil)
    local mixedActive = {
        { index = 1, questId = 7, title = "Kobold Camp Cleanup", isComplete = false },
        { index = 2, questId = 84, title = "The Escort", isComplete = true },
    }
    local readyPick = JustLevelFilter.PickCompleteOffer(mixedActive, {
        { questId = 7, title = "Kobold Camp Cleanup" },
    })
    check("gossip complete skips an incomplete active quest",
        readyPick and readyPick.questId == 84)
    check("gossip complete with only an incomplete active stays nil",
        JustLevelFilter.PickCompleteOffer({
            { index = 1, questId = 7, title = "Kobold Camp Cleanup", isComplete = 0 },
        }, routeComplete) == nil)
    check("a missing gossip complete flag is not ready",
        not JustLevelFilter.CompleteOfferReady({
            index = 1, questId = 6441, title = "Satyr Horns",
        }))
    check("gossip complete with a missing complete flag stays nil",
        JustLevelFilter.PickCompleteOffer({
            { index = 1, questId = 6441, title = "Satyr Horns" },
        }, { { questId = 6441, title = "Satyr Horns" } }) == nil)
end

do
    -- Giver offers two quests; one is already accepted and the other is still
    -- available. Turning in first opens the accepted quest and never reaches
    -- the remaining offer.
    local remaining = { index = 1, questId = 18, title = "Brotherhood of Thieves" }
    local accepted = { index = 1, questId = 7, title = "Kobold Camp Cleanup", isComplete = false }
    local grabPick = JustLevelFilter.PickOffered(
        { remaining },
        { { questId = 18, title = "Brotherhood of Thieves" } }
    )
    local completePick = JustLevelFilter.PickCompleteOffer(
        { accepted },
        { { questId = 7, title = "Kobold Camp Cleanup" } }
    )
    local which, row = JustLevelFilter.NextGossipSelect(grabPick, false, completePick)
    check("multi-quest giver with one already accepted grabs the remaining offer first",
        which == "available" and row and row.questId == 18)
    check("incomplete already-accepted quest is not the next gossip action",
        completePick == nil)
    which, row = JustLevelFilter.NextGossipSelect(nil, true, {
        index = 1, questId = 84, title = "The Escort", isComplete = true,
    })
    check("gossip holds a turn-in while the remaining grab is still waiting",
        which == "hold" and row == nil)
    which, row = JustLevelFilter.NextGossipSelect(nil, false, {
        index = 1, questId = 84, title = "The Escort", isComplete = true,
    })
    check("gossip turns in after every remaining offered quest is accepted",
        which == "active" and row and row.questId == 84)
    local classicActive = JustLevelFilter.GossipQuests(
        "Kobold Camp Cleanup", 14, false, false, false, false
    )
    JustLevelFilter.ApplyGossipActiveComplete(classicActive, {
        "Kobold Camp Cleanup", 14, false, false, false, false,
    })
    check("classic active gossip records an incomplete quest",
        classicActive[1] and classicActive[1].isComplete == false)
    local modernActive = JustLevelFilter.GossipQuests({
        { questID = 7, title = "Kobold Camp Cleanup", questLevel = 14, isComplete = false },
        { questID = 18, title = "Brotherhood of Thieves", questLevel = 10, isComplete = true },
    })
    check("modern active gossip keeps isComplete",
        modernActive[1] and modernActive[1].isComplete == false
        and modernActive[2] and modernActive[2].isComplete == true)
end

do
    -- Collection / turn-in on an NPC that still has an accepted incomplete
    -- collect quest. Offered pickups can still be accepted. Ready turn-ins
    -- can still open. The incomplete accepted quest must stay closed.
    local offered = { index = 1, questId = 18, title = "Brotherhood of Thieves" }
    local incomplete = { index = 1, questId = 6441, title = "Satyr Horns" }
    local ready = { index = 2, questId = 84, title = "The Escort", isComplete = true }
    local grabPick = JustLevelFilter.PickOffered(
        { offered },
        { { questId = 18, title = "Brotherhood of Thieves" } }
    )
    local incompletePick = JustLevelFilter.PickCompleteOffer(
        { incomplete },
        { { questId = 6441, title = "Satyr Horns" } }
    )
    local which, row = JustLevelFilter.NextGossipSelect(grabPick, false, incompletePick)
    check("collection still accepts an offered quest that is not yet accepted",
        which == "available" and row and row.questId == 18)
    check("collection does not open an accepted incomplete collect quest",
        incompletePick == nil)
    which, row = JustLevelFilter.NextGossipSelect(nil, false, incompletePick)
    check("turn-in does not open an accepted incomplete collect quest",
        which == nil and row == nil)
    local readyPick = JustLevelFilter.PickCompleteOffer(
        { incomplete, ready },
        { { questId = 6441, title = "Satyr Horns" }, { questId = 84, title = "The Escort" } }
    )
    which, row = JustLevelFilter.NextGossipSelect(nil, false, readyPick)
    check("turn-in still opens a finished quest beside an incomplete collect quest",
        which == "active" and row and row.questId == 84)
    local omittedModern = JustLevelFilter.GossipQuests({
        { questID = 6441, title = "Satyr Horns", questLevel = 26 },
    })
    check("modern active gossip with no complete flag stays unselected",
        JustLevelFilter.PickCompleteOffer(omittedModern, {
            { questId = 6441, title = "Satyr Horns" },
        }) == nil)
end

check("hidden escort matches the avoid toggle", JustLevelFilter.QuestTypeHidden({ tagId = 84 }, { hideEscorts = true }))
check("shown escort when the toggle is off", not JustLevelFilter.QuestTypeHidden({ tagId = 84 }, { hideEscorts = false }))
check("hidden pvp matches the avoid toggle", JustLevelFilter.QuestTypeHidden({ tagId = 41 }, { hidePvp = true }))
check("hidden repeatable matches the avoid toggle", JustLevelFilter.QuestTypeHidden({ flags = 0x1000 }, { hideRepeatable = true }))
check("keepRepeatable leaves a daily on the route", not JustLevelFilter.QuestTypeHidden({ flags = 0x1000 }, { hideRepeatable = true }, true))
check("hidden world elite on the dynamic route", JustLevelFilter.QuestTypeHidden(
    { level = -20 },
    { hideElite = true, guide = "dynamic" }
))
check("dungeon elite stays off the world elite avoid gate", not JustLevelFilter.QuestTypeHidden(
    { level = -20, dungeon = true },
    { hideElite = true, guide = "sm" }
))
check("world elite is not hidden when the toggle is off", not JustLevelFilter.QuestTypeHidden(
    { level = -20 },
    { hideElite = false, guide = "dynamic" }
))
check("client elite mark hides on the dynamic route", JustLevelFilter.QuestTypeHidden(
    { level = 20, elite = true },
    { hideElite = true, guide = "dynamic" }
))
do
    local eliteStep = { questId = 6481, kind = "pickup", title = "Earthen Arise", questLevel = -20 }
    local grabElite = JustLevelFilter.RecommendedLists({ eliteStep }, 17, 2, 2)
    check("auto-grab drops a negative elite level outside the window", #grabElite == 0)
    local lowStep = { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 14 }
    local grabLow = JustLevelFilter.RecommendedLists({ lowStep }, 17, 2, 2)
    check("auto-grab drops a below-window pickup", #grabLow == 0)
    local dungeonOut = {
        questId = 261,
        kind = "pickup",
        title = "Down the Scarlet Path",
        questLevel = 39,
        dungeonPickup = true,
    }
    check("auto-grab drops a dungeon pickup outside the level window",
        #JustLevelFilter.RecommendedLists({ dungeonOut }, 34, 4, 2) == 0)
    local missingLevel = { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup" }
    check("auto-grab drops a pickup with no quest level", #JustLevelFilter.RecommendedLists({ missingLevel }, 17, 2, 2) == 0)
    local gossip = JustLevelFilter.GossipQuests({
        { questID = 6481, title = "Earthen Arise", questLevel = 20 },
    })
    check("gossip keeps the client quest level", gossip[1] and gossip[1].questLevel == 20 and gossip[1].questId == 6481)
    local classicLow = JustLevelFilter.GossipQuests("Kobold Camp Cleanup", 14, false, false, false, false)
    check("classic gossip keeps a below-window quest level", classicLow[1] and classicLow[1].questLevel == 14)
    local picked = JustLevelFilter.PickOffered(
        { { index = 1, title = "Earthen Arise", questLevel = 20 } },
        { { questId = 6481, title = "Earthen Arise", questLevel = 18 } }
    )
    check("pick-offered fills quest id and keeps client level",
        picked and picked.questId == 6481 and picked.questLevel == 20)
    local pickedLow = JustLevelFilter.PickOffered(
        { { index = 1, title = "Kobold Camp Cleanup", questLevel = 14 } },
        { { questId = 7, title = "Kobold Camp Cleanup", questLevel = 16 } }
    )
    check("pick-offered prefers the gossip level when below the route step",
        pickedLow and pickedLow.questId == 7 and pickedLow.questLevel == 14)
    local titleCollision = JustLevelFilter.PickOffered(
        { { index = 1, questId = 855, title = "Kobold Camp Cleanup", questLevel = 14 } },
        { { questId = 7, title = "Kobold Camp Cleanup", questLevel = 16 } }
    )
    check("pick-offered does not title-match an offer whose quest id is not wanted",
        titleCollision == nil)
    local titleOnly = JustLevelFilter.PickOffered(
        { { index = 1, title = "Kobold Camp Cleanup", questLevel = 14 } },
        { { questId = 7, title = "Kobold Camp Cleanup", questLevel = 16 } }
    )
    check("pick-offered still title-matches a gossip row with no quest id",
        titleOnly and titleOnly.questId == 7)
end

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
do
    local function turnedIn(ids)
        return function(id)
            return ids[id] and true or false
        end
    end
    local gelkisDone = turnedIn({ [1382] = true })
    local magramDone = turnedIn({ [1367] = true })
    local bothDone = turnedIn({ [1382] = true, [1385] = true })
    check("completing Strange Alliance skips Brutal Politics",
        JustLevelFilter.CentaurAllianceSkipped(1385, gelkisDone)
        and not JustLevelFilter.QuestAcceptable({ questId = 1385, requiredLevel = 30 }, {
            playerLevel = 35, done = gelkisDone, active = function() return false end,
        }))
    check("completing Gelkis Alliance skips Magram Alliance",
        JustLevelFilter.CentaurAllianceSkipped(1367, turnedIn({ [1368] = true })))
    check("completing Brutal Politics skips Strange Alliance",
        JustLevelFilter.CentaurAllianceSkipped(1382, turnedIn({ [1385] = true })))
    check("completing Magram Alliance skips Gelkis Alliance",
        JustLevelFilter.CentaurAllianceSkipped(1368, magramDone))
    check("a Gelkis follow-up is skipped after the Magram alliance",
        JustLevelFilter.CentaurAllianceSkipped(1370, magramDone)
        and JustLevelFilter.CentaurAllianceSkipped(93128, magramDone)
        and JustLevelFilter.CentaurAllianceSkipped(1374, magramDone))
    check("a Magram follow-up is skipped after the Gelkis alliance",
        JustLevelFilter.CentaurAllianceSkipped(1369, gelkisDone)
        and JustLevelFilter.CentaurAllianceSkipped(92743, gelkisDone)
        and JustLevelFilter.CentaurAllianceSkipped(92873, gelkisDone)
        and JustLevelFilter.CentaurAllianceSkipped(1381, gelkisDone))
    check("Buying Friendship stays available after either alliance",
        not JustLevelFilter.CentaurAllianceSkipped(93226, gelkisDone)
        and not JustLevelFilter.CentaurAllianceSkipped(93227, magramDone)
        and not JustLevelFilter.CentaurAllianceSkipped(92811, gelkisDone))
    check("accepting the other alliance does not skip it",
        not JustLevelFilter.CentaurAllianceSkipped(1385, turnedIn({})))
    check("a skipped alliance quest already in the log stays acceptable",
        JustLevelFilter.QuestAcceptable({ questId = 1385, requiredLevel = 30 }, {
            playerLevel = 35, done = gelkisDone, active = function(id) return id == 1385 end,
        }))
    check("completing both alliances leaves the remaining steps",
        not JustLevelFilter.CentaurAllianceSkipped(1369, bothDone)
        and not JustLevelFilter.CentaurAllianceSkipped(1370, bothDone))
    check("Stealing Supplies still waits on its previous Gelkis quest",
        not JustLevelFilter.QuestAcceptable({
            questId = 1370, requiredLevel = 30, preSingle = { 1384, 1368 },
        }, {
            playerLevel = 35, done = turnedIn({ [1382] = true }), active = function() return false end,
        }))
end
check("required level blocks a pickup", not accept({ requiredLevel = 25 }))
check("a dungeon guide still lists a quest below its required level",
    JustLevelFilter.QuestListedOnDungeon({ requiredLevel = 25, races = 1, classes = 1 }, {
        playerLevel = 20, raceMask = 1, classMask = 1,
    }))
check("a dungeon guide hides a later chain quest until its prerequisite is turned in",
    not JustLevelFilter.QuestListedOnDungeon({ requiredLevel = 25, races = 1, classes = 1, preSingle = { 101 } }, {
        playerLevel = 20, raceMask = 1, classMask = 1, done = function() return false end,
    }))
check("prerequisites are turned in when the grouped quests are done",
    JustLevelFilter.PrerequisitesTurnedIn({ preGroup = { 100 } }, function(id) return id == 100 end))
check("an unfinished grouped prerequisite stays locked",
    not JustLevelFilter.PrerequisitesTurnedIn({ preGroup = { 100, 101 } }, function(id) return id == 100 end))
check("a dungeon guide still hides a quest for the other faction",
    not JustLevelFilter.QuestListedOnDungeon({ requiredLevel = 25, races = 2, classes = 1 }, {
        playerLevel = 20, raceMask = 1, classMask = 1, factionMask = 1,
    }))
check("one required level still names every locked quest",
    JustLevelFilter.DungeonLevelWarning({
        { name = "Brother Anton", level = 34 },
        { name = "Down the Scarlet Path", level = 34 },
    }) == "You need to be level 34 to grab these quests:\n- Brother Anton\n- Down the Scarlet Path")
check("one quest uses the same warning format",
    JustLevelFilter.DungeonLevelWarning({ { name = "Later Level", level = 23 } })
        == "You need to be level 23 to grab these quests:\n- Later Level")
check("the warning uses the highest required level and lists every locked quest",
    JustLevelFilter.DungeonLevelWarning({
        { name = "Next Level", level = 21 },
        { name = "Later Level", level = 23 },
    }) == "You need to be level 23 to grab these quests:\n- Next Level\n- Later Level")
check("no blocked quests means no dungeon warning",
    JustLevelFilter.DungeonLevelWarning({}) == nil)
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
local curios = JustLevelFilter.WithExtraPrequests(94998, { preSingle = { 94997 } })
check("curios of curiosity also requires saving sunnyglade",
    curios.preGroup and curios.preGroup[1] == 94877 and curios.preSingle and curios.preSingle[1] == 94997)
check("curios stays locked until saving sunnyglade and lingering essence",
    not accept(curios, { done = function(id) return id == 94997 end })
    and not accept(curios, { done = function(id) return id == 94877 end })
    and accept(curios, { done = function(id) return id == 94877 or id == 94997 end }))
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
check("seeking refuge description is an escort", JustLevelFilter.IsEscort({
    name = "Seeking Refuge",
    texts = { "Help Bareth Dawnstone escape Crusader's Outpost, and report his safety to Shari Stilwell in Brill." },
}))
check("seeking refuge objective is an escort", JustLevelFilter.IsEscort({
    name = "Seeking Refuge",
    texts = JustLevelFilter.EscortTexts(
        { "Report to Shari Stilwell in Brill." },
        { "Escort Bareth Dawnstone out of Crusader's Outpost" },
        { { { 275954, "Escort Bareth Dawnstone out of Crusader's Outpost" } } },
        nil,
        { { text = "Escort Bareth Dawnstone out of Crusader's Outpost", type = "monster" } }
    ),
}))
check("a kill line that mentions escape is not an escort", not JustLevelFilter.IsEscort({
    name = "Riverpaw Gnoll Bounty",
    texts = { "Kill 8 Riverpaw Gnolls before they escape" },
}))
check("helping by killing escapees is not an escort", not JustLevelFilter.IsEscort({
    name = "The Stockade",
    texts = { "Help the guards by killing the escaped prisoners" },
}))
check("a creature kill objective is not an escort", not JustLevelFilter.IsEscort({
    name = "Riverpaw Gnoll Bounty",
    texts = JustLevelFilter.EscortTexts(
        { "Kill 8 Riverpaw Gnolls" },
        nil,
        { { { 475, "Riverpaw Gnoll slain" } } }
    ),
}))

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
-- Forever omits tag 41 / 0x2000 on Mark of Honor turn-ins; title and text must still match.
check("untagged warsong gulch title is pvp", JustLevelFilter.IsPvP({ name = "Battle of Warsong Gulch" }))
check("untagged alliance warsong title is pvp", JustLevelFilter.IsPvP({ name = "Fight for Warsong Gulch" }))
check("untagged arathi basin title is pvp", JustLevelFilter.IsPvP({ name = "Conquering Arathi Basin" }))
check("untagged alliance arathi title is pvp", JustLevelFilter.IsPvP({ name = "Claiming Arathi Basin" }))
check("untagged alterac valley title is pvp", JustLevelFilter.IsPvP({ name = "Invaders of Alterac Valley" }))
check("for great honor title is pvp", JustLevelFilter.IsPvP({ name = "For Great Honor" }))
check("concerted efforts title is pvp", JustLevelFilter.IsPvP({ name = "Concerted Efforts" }))
check("mark of honor objective text is pvp", JustLevelFilter.IsPvP({
    texts = { "Bring 3 Warsong Marks of Honor to a Horde Warbringer outside the battlegrounds." },
}))
check("warsong gulch zoneOrSort is pvp", JustLevelFilter.IsPvP({ zone = 3277 }))
check("arathi basin zoneOrSort is pvp", JustLevelFilter.IsPvP({ zoneOrSort = 3358 }))
check("alterac valley zoneOrSort is pvp", JustLevelFilter.IsPvP({ zone = 2597 }))
check("ashenvale warsong lumber is not pvp by short name", not JustLevelFilter.IsPvP({ name = "The Warsong Reports" }))
check("alterac mountains quest is not pvp by short name", not JustLevelFilter.IsPvP({ name = "Crushridge Warmongers" }))
check("hidden untagged warsong matches avoid pvp", JustLevelFilter.QuestTypeHidden(
    { name = "Battle of Warsong Gulch" },
    { hidePvp = true }
))
check("shown untagged warsong when avoid pvp is off", not JustLevelFilter.QuestTypeHidden(
    { name = "Battle of Warsong Gulch" },
    { hidePvp = false }
))
do
    local warsong = {
        questId = 8368,
        kind = "pickup",
        title = "Battle of Warsong Gulch",
        questLevel = 19,
    }
    local grab = JustLevelFilter.RecommendedLists({ warsong }, function(step)
        return not JustLevelFilter.QuestTypeHidden(
            { name = step.title },
            { hidePvp = true }
        )
    end)
    check("auto-grab drops untagged warsong when avoid pvp is on", #grab == 0)
end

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

function alongX(from, to)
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

ordered = JustLevelFilter.NearestPath({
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
