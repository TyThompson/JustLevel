-- Route strategy, held objectives, and route stops.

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
local droppedFlight, didDropFlight = JustLevelFilter.DropFlightSteps({
    { kind = "flight", flightNode = 10, key = "flight:10" },
    { questId = 2, kind = "kill" },
    { kind = "flight", flightNode = 10, key = "flight:10", skipped = true },
}, 10)
check("learning a roost drops its flight steps", didDropFlight and #droppedFlight == 2 and droppedFlight[1].questId == 2)
check("a skipped flight step stays after the roost is learned",
    droppedFlight[2].skipped and droppedFlight[2].flightNode == 10)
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
local closeQuest = { questId = 1 }
local awayQuest = { questId = 2 }
local keptNear, later = JustLevelFilter.ScoreFrontier({ closeQuest }, { awayQuest })
check("a nearby quest leaves farther stops out of the score", keptNear[1] == closeQuest and later[1] == awayQuest)
local scoredFar, noFarLeft = JustLevelFilter.ScoreFrontier({}, { awayQuest, closeQuest })
check("nothing nearby still scores the farther stops", scoredFar[1] == awayQuest and scoredFar[2] == closeQuest and not noFarLeft[1])
local noQuests, noRest = JustLevelFilter.ScoreFrontier({}, {})
check("an empty frontier stays empty", not noQuests[1] and not noRest[1])
local pumpkin = { map = 1420, x = 0.41, y = 0.54, places = { { map = 1420, x = 0.42, y = 0.55 }, { map = 1420, x = 0.40, y = 0.53 } } }
local placed = {}
local pauses = 0
local placedCount = JustLevelFilter.VisitPins(pumpkin, function(pin)
    placed[#placed + 1] = pin
    pauses = pauses + 1
end)
check("a step places its pin and every spawn", placedCount == 3 and placed[1] == pumpkin and placed[2] == pumpkin.places[1] and pauses == 3)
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
check("route strategy defaults to travel time saver",
    JustLevelFilter.NormalizeRouteStrategy(nil) == "travel"
    and JustLevelFilter.RouteStrategyLabel("travel") == "Travel Time Saver")
check("route strategy labels stay exact",
    JustLevelFilter.RouteStrategyLabel("xpTravel") == "Exp / Travel Time"
    and JustLevelFilter.RouteStrategyLabel("nearest") == "Nearest objective")
check("route strategy aliases normalize",
    JustLevelFilter.NormalizeRouteStrategy("Exp / Travel Time") == "xpTravel"
    and JustLevelFilter.NormalizeRouteStrategy("Nearest objective") == "nearest"
    and JustLevelFilter.NormalizeRouteStrategy("nope") == "travel")
check("there are three route strategies", #JustLevelFilter.RouteStrategyChoices() == 3)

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

local nearTurn = {
    questId = 11,
    inLog = true,
    ready = true,
    turnin = spot(11, "turnin", 1),
}
nearTurn.turnin.xp = 10
local farTurn = {
    questId = 12,
    inLog = true,
    ready = true,
    turnin = spot(12, "turnin", 20),
}
farTurn.turnin.xp = 400
local xpOrder, _, xpTag = JustLevelFilter.PlanRoute({ nearTurn, farTurn }, here, alongX, "xpTravel")
check("exp / travel time prefers the better xp rate",
    xpTag == "xpTravel" and xpOrder[1].questId == 12 and xpOrder[2].questId == 11)
local travelOrder, _, travelTag = JustLevelFilter.PlanRoute({ nearTurn, farTurn }, here, alongX, "travel")
check("travel time saver still prefers the nearer turn-in",
    travelTag == "least" and travelOrder[1].questId == 11)

local nearPickup = {
    questId = 31,
    start = spot(31, "pickup", 1),
    turnin = spot(31, "turnin", 1),
}
nearPickup.turnin.xp = 40
local farPickup = {
    questId = 32,
    start = spot(32, "pickup", 8),
    turnin = spot(32, "turnin", 8),
}
farPickup.turnin.xp = 800
local xpPickup, _, xpPickupTag = JustLevelFilter.PlanRoute({ nearPickup, farPickup }, here, alongX, "xpTravel")
check("exp / travel prefers a richer quest before it is accepted",
    xpPickupTag == "xpTravel" and xpPickup[1].questId == 32 and xpPickup[1].kind == "pickup")
local nearPickupOrder = JustLevelFilter.PlanRoute({ nearPickup, farPickup }, here, alongX, "travel")
check("travel time saver still grabs the nearer unaccepted quest first",
    nearPickupOrder[1].questId == 31)

local nearKill = logged(21, 2, 40, false)
local farReady = logged(22, nil, 30, true)
local nearestOrder, _, nearestTag = JustLevelFilter.PlanRoute({ farReady, nearKill }, here, alongX, "nearest")
check("nearest objective picks the closest legal stop",
    nearestTag == "nearest" and nearestOrder[1].questId == 21 and nearestOrder[1].kind == "kill")
local nearestJob = JustLevelFilter.StartBestPath({ farReady, nearKill }, here, alongX, true, nil, "nearest")
check("nearest objective skips the travel matrix",
    nearestJob.phase == "greedy" and #(nearestJob.fills or {}) == 0)
local xpJob = JustLevelFilter.StartBestPath({ nearTurn, farTurn }, here, alongX, true, nil, "xpTravel")
check("exp / travel time also skips the travel matrix",
    xpJob.phase == "greedy" and xpJob.strategy == "xpTravel")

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

-- Barrens: Consumed by Hatred (899, quilboar tusks) and Tribes at War (878,
-- named Bristlebacks). Same npc ids — gather the open pickup before the kill.
do
    local waterSeeker, thornweaver, geomancer = 3260, 3261, 3263
    local hatredKill = spot(899, "kill", 5)
    hatredKill.targets = {
        { name = "Bristleback Water Seeker", npcId = waterSeeker },
        { name = "Bristleback Geomancer", npcId = geomancer },
    }
    local hatredTurn = spot(899, "turnin", 0)
    local tribesPickup = spot(878, "pickup", 40)
    local tribesKill = spot(878, "kill", 5)
    tribesKill.targets = {
        { name = "Bristleback Water Seeker", npcId = waterSeeker },
        { name = "Bristleback Thornweaver", npcId = thornweaver },
        { name = "Bristleback Geomancer", npcId = geomancer },
    }
    local tribesTurn = spot(878, "turnin", 45)
    local hatredLogged = {
        questId = 899,
        inLog = true,
        objectives = { hatredKill },
        turnin = hatredTurn,
    }
    local tribesOffer = {
        questId = 878,
        start = tribesPickup,
        objectives = { tribesKill },
        turnin = tribesTurn,
    }
    local hatredFirst = JustLevelFilter.PlanRoute({ hatredLogged }, here, alongX)
    local barrens = JustLevelFilter.SpliceQuestChains(hatredFirst, { tribesOffer }, here, alongX, 4)
    local tribesPickAt = indexOf(barrens, 878, "pickup")
    local hatredKillAt = indexOf(barrens, 899, "kill")
    local tribesKillAt = indexOf(barrens, 878, "kill")
    check("Consumed by Hatred kill lists Bristleback npc ids",
        JustLevelFilter.NpcSetsOverlap(
            JustLevelFilter.MobNpcSet(hatredKill),
            { [waterSeeker] = true, [geomancer] = true }))
    check("Tribes at War shares those quilboar npc ids",
        JustLevelFilter.NpcSetsOverlap(
            JustLevelFilter.MobNpcSet(hatredKill),
            JustLevelFilter.QuestMobNpcSet(barrens, 878)))
    check("Tribes at War is gathered before Consumed by Hatred kills",
        tribesPickAt and hatredKillAt and tribesPickAt < hatredKillAt)
    check("Tribes at War keeps pickup before its own kill",
        tribesPickAt and tribesKillAt and tribesPickAt < tribesKillAt)

    local alreadyAhead = {
        tribesPickup,
        hatredKill,
        tribesKill,
        hatredTurn,
        tribesTurn,
    }
    local stay = JustLevelFilter.PreferSharedMobPickups(alreadyAhead)
    check("a shared-mob pickup already ahead of the camp stays put",
        stay[1] == tribesPickup and stay[2] == hatredKill)

    local unrelatedPickup = spot(900, "pickup", 50)
    local unrelatedKill = spot(900, "kill", 55)
    unrelatedKill.targets = { { name = "Zhevra", npcId = 3242 } }
    local withUnrelated = {
        hatredKill,
        unrelatedPickup,
        unrelatedKill,
        tribesPickup,
        tribesKill,
    }
    local pulled = JustLevelFilter.PreferSharedMobPickups(withUnrelated)
    check("only the overlapping pickup is pulled before the camp",
        pulled[1] == tribesPickup and pulled[2] == hatredKill and pulled[3] == unrelatedPickup)

    local starter = spot(901, "pickup", 0)
    starter.activateItem = { id = 1, name = "Starter" }
    local withStarter = { starter, hatredKill, tribesPickup, tribesKill }
    local keepStarter = JustLevelFilter.PreferSharedMobPickups(withStarter)
    check("a quest-item starter stays ahead of a pulled shared-mob pickup",
        keepStarter[1] == starter and keepStarter[2] == tribesPickup and keepStarter[3] == hatredKill)
end

do
    local lashtailId = 686
    local savedQuestKillNpcIds = JustLevelData.QuestKillNpcIds
    JustLevelData.QuestKillNpcIds = function(questId)
        questId = tonumber(questId)
        if questId == 195 or questId == 568 then
            return { [lashtailId] = true }
        end
        return savedQuestKillNpcIds(questId)
    end
    local function raptorKill(id, max)
        return {
            questId = id,
            kind = "kill",
            inLog = true,
            detail = "0/" .. max .. " Lashtail Raptor",
            progress = { cur = 0, max = max },
            map = 1,
            x = 0.5,
            y = 0.5,
            targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
        }
    end
    local merged = JustLevelFilter.MergeSharedMobKills({
        raptorKill(195, 10),
        raptorKill(568, 15),
    })
    check("two in-log quests on one mob fold to one kill stop", #merged == 1 and merged[1].questId == 195)
    check("the folded stop remembers the other quest", merged[1].sharedMobQuests and merged[1].sharedMobQuests[1] == 568)
    local killCamp = raptorKill(568, 15)
    local collectCamp = {
        questId = 301,
        kind = "item",
        inLog = true,
        targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
    }
    local mergedKinds = JustLevelFilter.MergeSharedMobKills({ killCamp, collectCamp })
    check("kill and collect camps on one mob fold to one stop", #mergedKinds == 1 and mergedKinds[1].questId == 301)
    local skippedPair = JustLevelFilter.MergeSharedMobKills({
        raptorKill(195, 10),
        raptorKill(568, 15),
    }, { [195] = true })
    check("a skipped overlapping quest is not folded into the farm", #skippedPair == 2)
    local lists = {
        { { text = "Lashtail Raptor slain: 10/10", numFulfilled = 10, numRequired = 10, finished = true } },
        { { text = "Lashtail Raptor slain: 10/15", numFulfilled = 10, numRequired = 15, finished = false } },
    }
    check("a shared kill stays open for the higher count", JustLevelFilter.SharedMobKillStillOpen(merged[1], lists))

    local campKill = raptorKill(568, 15)
    local pickup = {
        questId = 195,
        kind = "pickup",
        inLog = false,
        map = 1,
        x = 0.2,
        y = 0.2,
    }
    local offer = {
        questId = 195,
        inLog = false,
        start = pickup,
        objectives = { raptorKill(195, 10) },
        turnin = { questId = 195, kind = "turnin", map = 1, x = 0.2, y = 0.2 },
    }
    local injected = JustLevelFilter.InjectSharedMobPickups({ campKill }, { offer }, function()
        return false
    end)
    check("an off-route shared pickup injects before the kill camp",
        injected[1] == pickup and injected[2] == campKill)

    local lashtailItem = {
        questId = 300,
        kind = "item",
        inLog = true,
        targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
    }
    local dualCamp = JustLevelFilter.InjectSharedMobPickups({ campKill, lashtailItem }, { offer }, function()
        return false
    end)
    local injectPickups = 0
    for di = 1, #dualCamp do
        if dualCamp[di] == pickup then
            injectPickups = injectPickups + 1
        end
    end
    check("two unfolded camps on the same mob inject the pickup once",
        injectPickups == 1 and dualCamp[1] == pickup and dualCamp[2] == campKill and dualCamp[3] == lashtailItem)

    local offLogCamp = {
        questId = 900,
        kind = "kill",
        inLog = false,
        map = 1,
        x = 0.8,
        y = 0.8,
        targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
    }
    local inLogPlusOff = JustLevelFilter.InjectSharedMobPickups({ campKill, offLogCamp }, { offer }, function()
        return false
    end)
    injectPickups = 0
    for di = 1, #inLogPlusOff do
        if inLogPlusOff[di] == pickup then
            injectPickups = injectPickups + 1
        end
    end
    check("in-log and off-log overlapping camps inject the shared pickup once",
        injectPickups == 1 and inLogPlusOff[1] == pickup and inLogPlusOff[2] == campKill and inLogPlusOff[3] == offLogCamp)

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
            key = "568:kill",
            map = 1,
            x = 0.1,
            y = 0.1,
            progress = { cur = 10, max = 15 },
            targets = { { name = "Lashtail Raptor", npcId = lashtailId } },
        } },
        turnin = spot(568, "turnin", 0),
    }
    masteryReady.turnin = spot(195, "turnin", 5)
    defenseShort.objectives[1].x = 0.1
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
    local closerPath, _ = JustLevelFilter.PlanRoute({ closerReady, fartherFarm }, here, alongX)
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

    local path, _ = JustLevelFilter.PlanRoute({
        { questId = 568, inLog = true, objectives = { raptorKill(568, 15) }, turnin = spot(568, "turnin", 0) },
        { questId = 195, inLog = true, objectives = { raptorKill(195, 10) }, turnin = spot(195, "turnin", 0) },
    }, here, alongX, "xpTravel")
    local killCount = 0
    for i = 1, #path do
        if path[i].kind == "kill" and path[i].targets and path[i].targets[1].npcId == lashtailId then
            killCount = killCount + 1
        end
    end
    check("exp travel folds shared lashtail kills in the planned path", killCount == 1)

    local hordeOnlyPickup = {
        questId = 999,
        kind = "pickup",
        inLog = false,
        map = 1,
        x = 0.1,
        y = 0.1,
    }
    local hordePlan = {
        questId = 999,
        inLog = false,
        start = hordeOnlyPickup,
        objectives = { {
            questId = 999,
            kind = "kill",
            targets = { { npcId = lashtailId } },
        } },
    }
    local notInjected = JustLevelFilter.InjectSharedMobPickups({ campKill }, { hordePlan }, function()
        return false
    end, { [999] = true })
    check("a skipped pickup plan is not injected before the shared camp", #notInjected == 1 and notInjected[1] == campKill)

    local farKillStep = raptorKill(568, 15)
    local fromFar = JustLevelFilter.RouteSharedMobNpcSet({}, { farKillStep })
    check("a far kill step contributes npc ids for inject overlap",
        fromFar[lashtailId] and true or false)
    local fromPlan = JustLevelFilter.RouteSharedMobNpcSet({}, { offer })
    check("a far quest plan still contributes objective npc ids",
        fromPlan[lashtailId] and true or false)
end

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

do
    local summoner = {
        questId = 545,
        kind = "kill",
        detail = "Dalaran Summoner slain: 2/6",
        map = 1416,
        x = 0.256,
        y = 0.612,
        targets = { { npcId = 2358, name = "Dalaran Summoner" } },
        places = { { map = 1416, x = 0.256, y = 0.612 } },
    }
    local slave = {
        questId = 545,
        kind = "kill",
        detail = "Elemental Slave slain: 0/8",
        map = 1416,
        x = 0.256,
        y = 0.614,
        targets = { { npcId = 2359, name = "Elemental Slave" } },
        places = { { map = 1416, x = 0.256, y = 0.614 } },
    }
    local patrol = JustLevelFilter.ClusterObjectives({ summoner, slave }, alongX, 25)
    local names = {}
    for i = 1, #(patrol[1] and patrol[1].targets or {}) do
        names[patrol[1].targets[i].name] = true
    end
    check("nearby kills of one quest stay one stop", #patrol == 1 and patrol[1] == summoner)
    check("the kept patrol stop still targets Elemental Slave",
        names["Dalaran Summoner"] and names["Elemental Slave"])
end

do
    local whitemane = {
        questId = 1053,
        kind = "kill",
        detail = "High Inquisitor Whitemane slain: 0/1",
        insideDungeon = true,
        map = 796,
        x = 0.50,
        y = 0.50,
        targets = { { npcId = 3977, name = "High Inquisitor Whitemane" } },
        places = { { map = 796, x = 0.50, y = 0.50 } },
        workSeconds = 60,
    }
    local mograine = {
        questId = 1053,
        kind = "kill",
        detail = "Scarlet Commander Mograine slain: 0/1",
        insideDungeon = true,
        targets = { { npcId = 3976, name = "Scarlet Commander Mograine" } },
        places = { { map = 796, x = 0.52, y = 0.51 } },
        workSeconds = 60,
    }
    local herod = {
        questId = 1053,
        kind = "kill",
        detail = "Herod slain: 0/1",
        insideDungeon = true,
        map = 796,
        x = 0.10,
        y = 0.10,
        targets = { { npcId = 3975, name = "Herod" } },
        places = { { map = 796, x = 0.10, y = 0.10 } },
    }
    local merged = JustLevelFilter.MergeNearbyKills({ whitemane, mograine, herod })
    local names = {}
    for i = 1, #(merged[1] and merged[1].targets or {}) do
        names[merged[1].targets[i].name] = true
    end
    check("cathedral bosses share one kill stop", #merged == 2 and merged[1] == whitemane and merged[2] == herod)
    check("the shared stop still targets Mograine", names["High Inquisitor Whitemane"] and names["Scarlet Commander Mograine"])
    check("a far wing boss stays its own stop", merged[2].targets[1].npcId == 3975)
    check("the shared stop stays open while Mograine lives", JustLevelFilter.ClusterStillOpen(whitemane, {
        { text = "High Inquisitor Whitemane slain: 1/1", numFulfilled = 1, numRequired = 1, finished = true },
        { text = "Scarlet Commander Mograine slain: 0/1", numFulfilled = 0, numRequired = 1, finished = false },
    }))
    check("the shared stop closes when both cathedral bosses are dead", not JustLevelFilter.ClusterStillOpen(whitemane, {
        { text = "High Inquisitor Whitemane slain: 1/1", numFulfilled = 1, numRequired = 1, finished = true },
        { text = "Scarlet Commander Mograine slain: 1/1", numFulfilled = 1, numRequired = 1, finished = true },
    }))
end

do
    local whitemane = {
        questId = 1053,
        kind = "kill",
        detail = "0/1 High Inquisitor Whitemane slain",
        insideDungeon = true,
        targets = { { npcId = 3977, name = "High Inquisitor Whitemane" } },
        workSeconds = 60,
    }
    local mograine = {
        questId = 1053,
        kind = "kill",
        detail = "0/1 Scarlet Commander Mograine slain",
        insideDungeon = true,
        targets = { { npcId = 3976, name = "Scarlet Commander Mograine" } },
        workSeconds = 60,
    }
    local herod = {
        questId = 1053,
        kind = "kill",
        detail = "0/1 Herod slain",
        insideDungeon = true,
        targets = { { npcId = 3975, name = "Herod" } },
    }
    local merged = JustLevelFilter.MergeNearbyKills({ whitemane, mograine, herod })
    local names = {}
    for i = 1, #(merged[1] and merged[1].targets or {}) do
        names[merged[1].targets[i].name] = true
    end
    check("pinless cathedral bosses still share one kill stop", #merged == 2 and merged[1] == whitemane and merged[2] == herod)
    check("the pinless shared stop still targets Mograine", names["High Inquisitor Whitemane"] and names["Scarlet Commander Mograine"])
    check("a pinless wing boss stays its own stop", merged[2].targets[1].npcId == 3975)
    check("the pinless shared stop stays open while Mograine lives", JustLevelFilter.ClusterStillOpen(whitemane, {
        { text = "1/1 High Inquisitor Whitemane slain", numFulfilled = 1, numRequired = 1, finished = true },
        { text = "0/1 Scarlet Commander Mograine slain", numFulfilled = 0, numRequired = 1, finished = false },
    }))
end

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

do
    local first, work, hand = beside[1].turnin, beside[2].objectives[1], beside[2].turnin
    local expected = {
        [camp] = { [first] = true, [work] = true },
        [first] = { [work] = true, [hand] = true },
        [work] = { [first] = true, [hand] = true },
        [hand] = { [first] = true },
    }
    local function counted(from, to)
        assert(expected[from][to], "duplicate, backwards or unreachable travel pair")
        expected[from][to] = nil
        return alongX(from, to)
    end
    local path, seconds = JustLevelFilter.PlanRoute(beside, camp, counted)
    check("the beam prices each reachable directed pair once and never returns to the player",
        not next(expected[camp]) and not next(expected[first]) and not next(expected[work])
        and not next(expected[hand]) and path[1] == work and seconds == beamSeconds)

    local function known(from, to)
        if from ~= camp then return alongX(from, to) end
    end
    local function cold(from, to)
        assert(from == camp, "re-priced a warm pair")
        return alongX(from, to)
    end
    local job = JustLevelFilter.StartBestPath(beside, camp, cold, true, nil, nil, known)
    local function steady() return 0 end
    local done
    for i = 1, 3 do
        JustLevelFilter.ResetSliceLoad()
        path, seconds, done = JustLevelFilter.StepBestPath(job, 4, steady)
        if done then break end
    end
    check("warm prices leave only cold hops to slice and preserve the full route",
        done and job.prefilled == 5 and seconds == beamSeconds
        and path[1] == beamPath[1] and path[2] == beamPath[2] and path[3] == beamPath[3])
end

do
    -- The warm matrix leaves enough time to start a layer, but not to
    -- compare every possible combination of nearby turn-ins.
    local plans = {}
    for i = 1, 6 do
        plans[i] = logged(i, nil, i * 10, true)
        plans[i].turnin.wx = i * 100
    end
    local previous = JustLevelTravel.Yards
    local ms = 0
    JustLevelTravel.Yards = function(a, b)
        ms = ms + 0.02
        return math.abs(a.wx - b.wx)
    end
    local full, fullSeconds = JustLevelFilter.PlanRoute(plans, here, alongX)
    local job = JustLevelFilter.StartBestPath(plans, here, alongX, true, nil, nil, alongX)
    local function clock() return ms end
    local path, seconds, done
    local peak, slices = 0, 0
    repeat
        local start = ms
        path, seconds, done = JustLevelFilter.StepBestPath(job, JustLevelFilter.SLICE_BUDGET_MS, clock)
        peak = math.max(peak, ms - start)
        slices = slices + 1
    until done or slices > 20
    JustLevelTravel.Yards = previous
    local same = done and seconds == fullSeconds and #path == #full
    for i = 1, #full do
        same = same and path[i] == full[i]
    end
    check("a busy beam pauses inside a layer without losing candidates",
        same and slices > 1 and peak < JustLevelFilter.FRAME_BUDGET_MS)
end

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
JustLevelFilter.ResetRecalcWorst()
check("the first slice for a note is a new worst",
    JustLevelFilter.RecalcNewWorst("Pebble", "checking pickups", 3.8) == true)
check("a quieter resume for that note stays silent",
    JustLevelFilter.RecalcNewWorst("Pebble", "checking pickups", 3.5) == false)
check("a tied resume for that note stays silent",
    JustLevelFilter.RecalcNewWorst("Pebble", "checking pickups", 3.8) == false)
check("a slower resume for that note is a new worst",
    JustLevelFilter.RecalcNewWorst("Pebble", "checking pickups", 12.1) == true)
check("a different note keeps its own worst",
    JustLevelFilter.RecalcNewWorst("Pebble", "placing pickups", 2.5) == true
    and JustLevelFilter.RecalcNewWorst("Pebble", "checking pickups", 11) == false)
check("a new nickname clears the previous pass highs",
    JustLevelFilter.RecalcNewWorst("Moss", "checking pickups", 1) == true
    and JustLevelFilter.RecalcNewWorst("Moss", "checking pickups", 1) == false)
check("a debug link is the report id", JustLevelFilter.DebugLinkId("justlevel:3") == 3
    and JustLevelFilter.DebugLinkId("|Hjustlevel:4|h[copy]|h") == 4
    and JustLevelFilter.DebugLinkId("|cff88ccff|Hjustlevel:5|h[copy]|h|r") == 5
    and JustLevelFilter.DebugLinkId("item:3") == nil
    and JustLevelFilter.DebugLinkId("justlevel:0") == nil)
local report = JustLevelFilter.DebugReport({
    name = "Bramble",
    ms = 12.04,
    note = "still routing",
    version = "1.0.6",
    work = "Last tick work: GetAllIds×1, giverStep×3, ClosestPlace×8, spawns×120",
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
    speed = "Max run speed: 100%",
    steps = 3,
    holds = "hub pause",
})
check("a debug report names the slice and the route", report == table.concat({
    "JustLevel debug",
    "Version: 1.0.6",
    "Name: Bramble",
    "Time: 12.0 ms",
    string.format("Frame budget: %.1f ms", JustLevelFilter.FRAME_BUDGET_MS),
    "Over budget: yes",
    "Note: still routing",
    "Last tick work: GetAllIds×1, giverStep×3, ClosestPlace×8, spawns×120",
    "Route: Leveling",
    "Route strategy: Travel Time Saver",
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
    "Max run speed: 100%",
    "Steps: 3",
    "Holds: hub pause",
}, "\n"))
check("a debug report version line matches the helper",
    JustLevelFilter.DebugVersionLine("1.0.6") == "Version: 1.0.6"
    and string.find(report, JustLevelFilter.DebugVersionLine("1.0.6"), 1, true) == string.find(report, "Version: 1.0.6", 1, true))
check("a route step dump names yards and continent",
    JustLevelFilter.RouteDebugStepLine({
        title = "Keeper of the Flame",
        kind = "pickup",
        questId = 104,
        map = 1436,
        x = 0.30,
        y = 0.86,
        continent = 0,
        yards = 13500,
        hopSeconds = 800.5,
        inLog = false,
    }, 1) == "1. | Keeper of the Flame | pickup | quest 104 | map 1436 at 30.0%, 86.0% | continent 0 | yards 13500 | hop 800.5s")
check("a quest log dump names level and ready",
    JustLevelFilter.RouteDebugLogLine({
        questId = 443,
        title = "Rot Hide Ichor",
        level = 14,
        ready = true,
    }) == "443 | Rot Hide Ichor | level 14 | ready")
check("a log dump tags Centaur Bracers below a ±2 window at 17",
    JustLevelFilter.RouteDebugLogLine({
        questId = 855,
        title = "Centaur Bracers",
        level = 14,
    }, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "855 | Centaur Bracers | level 14 | below window")
check("a log dump tags a high quest above the window",
    JustLevelFilter.RouteDebugLogLine({
        questId = 92421,
        title = "Light's Justice",
        level = 22,
    }, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "92421 | Light's Justice | level 22 | above window")
check("an in-window log dump stays unmarked",
    JustLevelFilter.RouteDebugLogLine({
        questId = 850,
        title = "Kolkar Leaders",
        level = 16,
    }, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "850 | Kolkar Leaders | level 16")
check("a log dump shows QuestieDB level beside the client level",
    JustLevelFilter.RouteDebugLogLine({
        questId = 855,
        title = "Centaur Bracers",
        level = 14,
        questieLevel = 14,
    }, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "855 | Centaur Bracers | level 14 | qdb 14 | below window")
check("a pickup dump tags a below-window step",
    JustLevelFilter.RouteDebugStepLine({
        title = "Centaur Bracers",
        kind = "pickup",
        questId = 855,
        questLevel = 14,
    }, 1, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "1. | Centaur Bracers | pickup | quest 855 | below window")
check("a pickup dump shows QuestieDB level and tags a qdb miss",
    JustLevelFilter.RouteDebugStepLine({
        title = "Centaur Bracers",
        kind = "pickup",
        questId = 855,
        questLevel = 16,
        questieLevel = 14,
    }, 1, { playerLevel = 17, levelsBelow = 2, levelsAbove = 2 })
        == "1. | Centaur Bracers | pickup | quest 855 | qdb 14 | below window")
check("Centaur Bracers is in ±2 at level 16",
    JustLevelFilter.RouteDebugWindowTag(14, 16, 2, 2) == nil
    and JustLevelFilter.RouteDebugWindowTag(14, 17, 2, 2) == "below window")
local routeDump = JustLevelFilter.RouteDebugReport({
    version = "1.0.65",
    playerLevel = 16,
    faction = "Horde",
    class = "WARRIOR",
    race = "Orc",
    speed = "Max run speed: 100%",
    map = "Tirisfal Glades (map 1420 at 60.0%, 50.0%)",
    continent = 0,
    world = "1700.0, 500.0",
    route = "Leveling",
    routeStrategy = "travel",
    routeStrategyLabel = "Travel Time Saver",
    scoreFar = "yes",
    contextSwitchYards = 0,
    pathing = "builtin",
    levelsBelow = 4,
    levelsAbove = 2,
    hideEscorts = false,
    hideRepeatable = true,
    hidePvp = true,
    hideElite = true,
    autoGrab = true,
    autoComplete = false,
    questAcceptDelayMs = 0,
    questTurnInDelayMs = 100,
    instancePickups = { sm = true },
    attunePickups = {},
    addons = {
        { name = "JustLevel", version = "1.0.83", enabled = true, loaded = true },
        { name = "Questie", version = "11.0.0", enabled = true, loaded = true },
        { name = "AutoQuestAccept", version = "2.1", enabled = true, loaded = true },
    },
    clicked = "1. | Keeper of the Flame | pickup | quest 104",
    flight = "Fly to Grom'gol | from Undercity | 13:20",
    front = "Keeper of the Flame, pickup, quest 104",
    search = "finished",
    bestCost = 900.5,
    filled = 56,
    fillCount = 56,
    nodes = 8,
    log = { "443 | Rot Hide Ichor | level 14" },
    steps = { "1. | Keeper of the Flame | pickup | quest 104 | yards 13500" },
})
check("a route debug dump names the player and quest log",
    string.find(routeDump, "JustLevel route debug", 1, true) == 1
    and string.find(routeDump, "Version: 1.0.65", 1, true) ~= nil
    and string.find(routeDump, "Faction: Horde", 1, true) ~= nil
    and string.find(routeDump, "Max run speed: 100%", 1, true) ~= nil
    and string.find(routeDump, "Quest log:", 1, true) ~= nil
    and string.find(routeDump, "443 | Rot Hide Ichor | level 14", 1, true) ~= nil
    and string.find(routeDump, "Fly to Grom'gol | from Undercity | 13:20", 1, true) ~= nil
    and string.find(routeDump, "Score far: yes", 1, true) ~= nil
    and string.find(routeDump, "Route strategy: Travel Time Saver", 1, true) ~= nil)
check("a route debug dump names the quest filters",
    string.find(routeDump, "Level filter: -4 / +2 (window 12–18)", 1, true) ~= nil
    and string.find(routeDump, "Avoid: repeatable, pvp, elite", 1, true) ~= nil
    and string.find(routeDump, "Auto-grab: yes", 1, true) ~= nil
    and string.find(routeDump, "Auto-complete: no", 1, true) ~= nil
    and string.find(routeDump, "Accept delay: 0 ms", 1, true) ~= nil
    and string.find(routeDump, "Turn-in delay: 100 ms", 1, true) ~= nil
    and string.find(routeDump, "Instances: sm", 1, true) ~= nil
    and string.find(routeDump, "Attunes: none", 1, true) ~= nil)
check("a route debug dump lists enabled addons",
    string.find(routeDump, "Addons:", 1, true) ~= nil
    and string.find(routeDump, "JustLevel | 1.0.83 | loaded", 1, true) ~= nil
    and string.find(routeDump, "AutoQuestAccept | 2.1 | loaded", 1, true) ~= nil
    and string.find(routeDump, "Questie | 11.0.0 | loaded", 1, true) ~= nil)
local filterLines = JustLevelFilter.RouteDebugFilterLines({
    playerLevel = 17,
    levelsBelow = 2,
    levelsAbove = 2,
    hideElite = false,
    autoGrab = false,
    instancePickups = true,
    attunePickups = { onyxia = true },
})
check("route debug filters compute a ±2 window",
    filterLines[1] == "Level filter: -2 / +2 (window 15–19)")
check("route debug filters list every instance when all are on",
    filterLines[7] == "Instances: all")
check("route debug filters list checked attunes",
    filterLines[8] == "Attunes: onyxia")
check("route debug filters name the quest delays",
    filterLines[5] == "Accept delay: 0 ms"
    and filterLines[6] == "Turn-in delay: 100 ms")
check("an addon dump line names version and loaded",
    JustLevelFilter.RouteDebugAddonLine({
        name = "JustLevel",
        version = "1.0.83",
        enabled = true,
        loaded = true,
    }) == "JustLevel | 1.0.83 | loaded")
check("an enabled-only addon dump line says enabled",
    JustLevelFilter.RouteDebugAddonLine({
        name = "LoadOnDemandThing",
        version = "1.0",
        enabled = true,
        loaded = false,
    }) == "LoadOnDemandThing | 1.0 | enabled")
check("a disabled addon dump line is omitted",
    JustLevelFilter.RouteDebugAddonLine({ name = "Off", enabled = false, loaded = false }) == nil)
local collected = JustLevelFilter.CollectRouteDebugAddons({
    GetNumAddOns = function()
        return 4
    end,
    GetAddOnInfo = function(index)
        if index == 1 then
            return "JustLevel", "JustLevel", "", true, nil
        end
        if index == 2 then
            return "Blizzard_CombatLog", "Combat Log", "", true, nil
        end
        if index == 3 then
            return "DisabledAuto", "Disabled Auto", "", false, "DISABLED"
        end
        if index == 4 then
            return "QuestHelperish", "Quest Helperish", "", true, nil
        end
    end,
    IsAddOnLoaded = function(name)
        return name == "JustLevel" or name == "Blizzard_CombatLog"
    end,
    GetAddOnMetadata = function(name, field)
        if field ~= "Version" then
            return nil
        end
        if name == "JustLevel" then
            return "1.0.83"
        end
        if name == "QuestHelperish" then
            return " 9.9 "
        end
        return nil
    end,
})
check("collecting addons skips Blizzard and disabled",
    #collected == 2
    and collected[1].name == "JustLevel"
    and collected[1].version == "1.0.83"
    and collected[1].loaded == true
    and collected[2].name == "QuestHelperish"
    and collected[2].version == "9.9"
    and collected[2].loaded == false
    and collected[2].enabled == true)
local addonBlock = JustLevelFilter.RouteDebugAddonLines(collected)
check("addon dump block lists collected rows",
    addonBlock[1] == "Addons:"
    and addonBlock[2] == "  JustLevel | 1.0.83 | loaded"
    and addonBlock[3] == "  QuestHelperish | 9.9 | enabled")
check("an empty addon dump block says none",
    JustLevelFilter.RouteDebugAddonLines({})[2] == "  none")
local mainRoute = io.open("JustLevel.lua", "r")
local mainRouteText = mainRoute:read("*a")
mainRoute:close()
check("right-click debug opens a route dump",
    mainRouteText:find("function JustLevel.OpenRouteDebugDump", 1, true) ~= nil
    and mainRouteText:find("JustLevelFilter.RouteDebugReport", 1, true) ~= nil
    and mainRouteText:find("JustLevelFilter.CollectRouteDebugAddons", 1, true) ~= nil)
check("gossip accepts remaining offered quests before any turn-in",
    (function()
        local gossipAt = mainRouteText:find('if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" then', 1, true)
        local detailAt = mainRouteText:find('elseif event == "QUEST_DETAIL" then', 1, true)
        if not gossipAt or not detailAt or gossipAt >= detailAt then
            return false
        end
        local gossipBody = mainRouteText:sub(gossipAt, detailAt)
        local grabAt = gossipBody:find("JustLevelFilter.PickOffered(untriedOffers(available), grab)", 1, true)
        local readyAt = gossipBody:find("questAuto.markActiveReady(active)", 1, true)
        local completeAt = gossipBody:find("JustLevelFilter.PickCompleteOffer(untriedOffers(active), complete)", 1, true)
        local nextAt = gossipBody:find("JustLevelFilter.NextGossipSelect(grabRow, grabHold, completeRow)", 1, true)
        return grabAt ~= nil
            and readyAt ~= nil
            and completeAt ~= nil
            and nextAt ~= nil
            and readyAt < grabAt
            and grabAt < completeAt
            and completeAt < nextAt
            and gossipBody:find("selectOffer(\"available\", api, picked)", 1, true) ~= nil
            and gossipBody:find("Turning in", 1, true) ~= nil
    end)())
check("collection and turn-in stamp active NPC quests from the quest log",
    mainRouteText:find("function auto.markActiveReady(active)", 1, true) ~= nil
    and mainRouteText:find("C_QuestLog.ReadyForTurnIn", 1, true) ~= nil
    and mainRouteText:find("GetActiveQuestID", 1, true) ~= nil)
check("gossip refuses to select an incomplete active quest",
    mainRouteText:find("if which == \"active\" and not JustLevelFilter.CompleteOfferReady(row) then", 1, true) ~= nil)
check("auto-grab defers QUEST_DETAIL and retries while the route is still building",
    mainRouteText:find('event == "GOSSIP_SHOW" or event == "QUEST_GREETING" or event == "QUEST_DETAIL"', 1, true) ~= nil
    and mainRouteText:find("questAuto.grabRetryCount", 1, true) ~= nil
    and mainRouteText:find("questAuto.routeStillBuilding", 1, true) ~= nil
    and mainRouteText:find("rawAllowGrab", 1, true) ~= nil
    and mainRouteText:find("questAuto.retryMax", 1, true) ~= nil)
check("auto-grab waits for DialogueUI detail and retries pending identity",
    mainRouteText:find("function auto.detailDelay()", 1, true) ~= nil
    and mainRouteText:find("function auto.hookDialogueUi(onDetail)", 1, true) ~= nil
    and mainRouteText:find('key = key and ("detail:" .. key) or "detail:pending"', 1, true) ~= nil
    and mainRouteText:find("function auto.dialogueUiLoaded()", 1, true) ~= nil
    and mainRouteText:find('arg1 == "DialogueUI"', 1, true) ~= nil)
check("DialogueUI auto-accept is gated by AllowAutoGrab",
    mainRouteText:find("gateDialogueUiAutoAccept", 1, true) ~= nil
    and mainRouteText:find("HandleQuestDetail", 1, true) ~= nil
    and mainRouteText:find("ScrollDownOrAcceptQuest", 1, true) ~= nil
    and mainRouteText:find("JustLevelGrabGated", 1, true) ~= nil)
check("DialogueUI OnShow auto-grab requires a quest id",
    mainRouteText:find("Gossip also shows DUIQuestFrame", 1, true) ~= nil
    and mainRouteText:find("id and id > 0", 1, true) ~= nil)
check("party share confirm uses the same auto-grab window",
    mainRouteText:find('event == "QUEST_ACCEPT_CONFIRM"', 1, true) ~= nil
    and mainRouteText:find("ConfirmAcceptQuest", 1, true) ~= nil)
check("turn-in waits the saved delay and rechecks the same quest",
    mainRouteText:find("function auto.turnInDelay()", 1, true) ~= nil
    and mainRouteText:find('event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE"', 1, true) ~= nil
    and mainRouteText:find("questAuto.turnInDelay()", 1, true) ~= nil
    and mainRouteText:find("questAuto.sameTurnInQuest(turnInExpect, questId, title)", 1, true) ~= nil
    and mainRouteText:find("questTurnInDelayMs = 100", 1, true) ~= nil
    and mainRouteText:find("considerAutomation(event, expect)", 1, true) ~= nil)
check("accept delay stays on QUEST_DETAIL and reads the saved setting",
    mainRouteText:find("function auto.acceptDelayMs()", 1, true) ~= nil
    and mainRouteText:find("return dialogueUiLoaded() and 50 or 0", 1, true) ~= nil
    and mainRouteText:find("C_Timer.After(auto.detailDelay() or 0, run)", 1, true) ~= nil
    and mainRouteText:find('if event == "QUEST_DETAIL" and questAuto.detailDelay then', 1, true) ~= nil
    and mainRouteText:find("questAcceptDelayMs = 50", 1, true) == nil
    and mainRouteText:find("questAcceptDelayMs = 0", 1, true) == nil)
check("auto accept/complete use SecureCall so tracker MarkDirty stays untainted",
    mainRouteText:find("local function secureGame(fn, ...)", 1, true) ~= nil
    and mainRouteText:find("secureGame(AcceptQuest)", 1, true) ~= nil
    and mainRouteText:find("secureGame(ConfirmAcceptQuest)", 1, true) ~= nil
    and mainRouteText:find("secureGame(CompleteQuest)", 1, true) ~= nil
    and mainRouteText:find("secureGame(GetQuestReward, choice)", 1, true) ~= nil
    and mainRouteText:find("JustLevelUI.SecureCall", 1, true) ~= nil)
check("unknown QuestieDB level is not fail-opened onto the grab list",
    mainRouteText:find("return rawAllowGrab(step) == true", 1, true) ~= nil
    and mainRouteText:find("if allowed == nil then", 1, true) == nil)
check("filters gate auto-grab only — no Accept disable or auto-abandon",
    mainRouteText:find("questAuto.applyAcceptGate", 1, true) == nil
    and mainRouteText:find("disableAcceptButton", 1, true) == nil
    and mainRouteText:find("questAuto.maybeAbandonBlockedAccept", 1, true) == nil
    and mainRouteText:find("questAuto.hookAcceptQuestGate", 1, true) == nil
    and mainRouteText:find('setAcceptButtonState(QuestFrameAcceptButton, false, "Out of range")', 1, true) == nil
    and mainRouteText:find("Dropped quest", 1, true) == nil
    and mainRouteText:find("rawAllowGrab", 1, true) ~= nil
    and mainRouteText:find("JustLevelData.AllowAutoGrab", 1, true) ~= nil
    and mainRouteText:find("stillAllowGrab", 1, true) ~= nil)
local dataRoute = io.open("JustLevelData.lua", "r")
local dataRouteText = dataRoute:read("*a")
dataRoute:close()
check("auto-grab applies the level window after dungeon and attune gates",
    dataRouteText:find("auto-grab follows that exception", 1, true) == nil
    and dataRouteText:find("but not the level window", 1, true) ~= nil
    and dataRouteText:find("JustLevelFilter.IncludeQuest(false, dbLevel, playerLevel, settings.levelsBelow, settings.levelsAbove)", 1, true) ~= nil)
local uiRoute = io.open("JustLevelUI.lua", "r")
local uiRouteText = uiRoute:read("*a")
uiRoute:close()
check("the quest menu offers debug while timing is on",
    uiRouteText:find("JustLevelDB and JustLevelDB.debug and true or false", 1, true) ~= nil
    and uiRouteText:find('label == "Debug"', 1, true) ~= nil
    and uiRouteText:find("JustLevel.OpenRouteDebugDump(step)", 1, true) ~= nil)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.BeginTickWork()
JustLevelFilter.NoteTickWork("getAllIds", 1)
JustLevelFilter.NoteTickWork("giverStep", 2)
JustLevelFilter.NoteTickWork("closest", 4)
JustLevelFilter.NoteTickWork("yards", 2)
JustLevelFilter.NoteTickWork("rawSpawns", 1)
JustLevelFilter.NoteTickWork("spawns", 9)
JustLevelFilter.NoteTickWork("matrix", 1)
JustLevelFilter.NoteTickWork("nearest", 2)
JustLevelFilter.NoteTickWork("flight", 1)
JustLevelFilter.NoteTickWork("boat", 1)
check("tick work names the hot helpers",
    JustLevelFilter.TickWorkLine() == "Last tick work: GetAllIds×1, giverStep×2, ClosestPlace×4, yards×2, rawSpawns×1, spawns×9, matrix×1, nearest×2, flight×1, boat×1")
JustLevelFilter.NoteTickWork("claims", 3)
check("tick work names dungeon claim scans",
    JustLevelFilter.TickWorkLine() == "Last tick work: GetAllIds×1, giverStep×2, ClosestPlace×4, yards×2, rawSpawns×1, spawns×9, claims×3, matrix×1, nearest×2, flight×1, boat×1")
check("slice load tracks helpers with debug off or on",
    JustLevelFilter.sliceLoad.giverStep == 2
    and JustLevelFilter.sliceLoad.closest == 4
    and JustLevelFilter.sliceLoad.yards == 2
    and JustLevelFilter.sliceLoad.rawSpawns == 1
    and JustLevelFilter.sliceLoad.spawns == 9
    and JustLevelFilter.sliceLoad.matrix == 1
    and JustLevelFilter.sliceLoad.nearest == 2
    and JustLevelFilter.sliceLoad.flight == 1
    and JustLevelFilter.sliceLoad.boat == 1)
JustLevelFilter.EndTickWork()
check("tick work stays quiet while counters are off", JustLevelFilter.TickWorkLine() == nil)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("giverStep", JustLevelFilter.SLICE_GIVER_CAP)
check("slice load is over after the giver cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("closest", JustLevelFilter.SLICE_CLOSEST_CAP)
check("slice load is over after the closest cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("yards", JustLevelFilter.SLICE_YARDS_CAP)
check("slice load is over after the yards cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("rawSpawns", JustLevelFilter.SLICE_RAW_SPAWNS_CAP)
check("slice load is over after the rawSpawns cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("spawns", JustLevelFilter.SLICE_SPAWNS_CAP)
check("slice load is over after the spawns cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("matrix", JustLevelFilter.SLICE_MATRIX_CAP)
check("slice load is over after the matrix cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
JustLevelFilter.NoteTickWork("nearest", JustLevelFilter.SLICE_NEAREST_CAP)
check("slice load is over after the nearest cap", JustLevelFilter.SliceLoadOver() == true)
JustLevelFilter.ResetSliceLoad()
check("slice load is clear after reset", JustLevelFilter.SliceLoadOver() == false)
check("a quiet slice omits the tick work line",
    string.find(JustLevelFilter.DebugReport({ ms = 1, note = "paused" }), "Last tick work:", 1, true) == nil)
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
-- Chat only prints new worsts, but a climb still stores several dumps; keep
-- enough that older [copy] links in that window still open. Quiet resumes still
-- refresh latest for /jl debug copy.
local keepAt = debugText:find("local DEBUG_REPORT_KEEP = ", 1, true)
local keepVal = keepAt and tonumber(debugText:match("local DEBUG_REPORT_KEEP = (%d+)", keepAt))
check("debug dumps keep a full recalc of ticks",
    keepVal and keepVal >= 256
    and debugText:find("local keep = DEBUG_REPORT_KEEP", 1, true) ~= nil)
check("debug copy reopens that report without toggling debug",
    debugText:find('which == "copy" or which == "last"', 1, true) ~= nil
    and debugText:find("JustLevel.OpenLatestDebugDump()", 1, true) ~= nil)
check("debug dumps name last tick work",
    debugText:find("JustLevelFilter.BeginTickWork()", 1, true) ~= nil
    and debugText:find("JustLevelFilter.EndTickWork()", 1, true) ~= nil
    and debugText:find("work = JustLevelFilter.TickWorkLine", 1, true) ~= nil)
local filterFile = io.open("JustLevelFilter.lua", "r")
local filterText = filterFile:read("*a")
filterFile:close()
local dataFile = io.open("JustLevelData.lua", "r")
local dataTickText = dataFile:read("*a")
dataFile:close()
check("debug chat prints only a new worst per section",
    filterText:find("function JustLevelFilter.RecalcNewWorst", 1, true) ~= nil
    and debugText:find("JustLevelFilter.RecalcNewWorst(name, note, ms)", 1, true) ~= nil
    and debugText:find("debugReports.latest = dump", 1, true) ~= nil)
check("tick work counts the hot helpers",
    filterText:find('JustLevelFilter.NoteTickWork("closest", 1)', 1, true) ~= nil
    and filterText:find('function JustLevelFilter.TickWorkLine', 1, true) ~= nil
    and dataTickText:find('JustLevelFilter.NoteTickWork("giverStep", 1)', 1, true) ~= nil
    and dataTickText:find('JustLevelFilter.NoteTickWork("getAllIds", 1)', 1, true) ~= nil
    and dataTickText:find('JustLevelFilter.NoteTickWork("rawSpawns", 1)', 1, true) ~= nil
    and dataTickText:find('JustLevelFilter.NoteTickWork("spawns", 1)', 1, true) ~= nil)
check("tick work stays under the Data local budget",
    filterText:find("Hung on the filter table so", 1, true) ~= nil
    and filterText:find("JustLevelFilter.tickWork = JustLevelFilter.tickWork or", 1, true) ~= nil)
check("slice load caps keep checking pickups near the frame budget",
    filterText:find("JustLevelFilter.SLICE_GIVER_CAP = 1", 1, true) ~= nil
    and filterText:find("JustLevelFilter.SLICE_CLOSEST_CAP = 1", 1, true) ~= nil
    and filterText:find("JustLevelFilter.SLICE_YARDS_CAP = 2", 1, true) ~= nil
    and filterText:find("JustLevelFilter.SLICE_RAW_SPAWNS_CAP = 1", 1, true) ~= nil
    and filterText:find("JustLevelFilter.SLICE_MATRIX_CAP = 1", 1, true) ~= nil
    and filterText:find("JustLevelFilter.SLICE_NEAREST_CAP = 1", 1, true) ~= nil
    and filterText:find("function JustLevelFilter.SliceLoadOver", 1, true) ~= nil
    and filterText:find("function JustLevelFilter.ResetSliceLoad", 1, true) ~= nil
    and dataTickText:find("JustLevelFilter.SliceLoadOver()", 1, true) ~= nil)
check("closest place counts off-map Yards in tick work",
    filterText:find('JustLevelFilter.NoteTickWork("yards", 1)', 1, true) ~= nil
    and filterText:find('add("yards", work.yards)', 1, true) ~= nil
    and JustLevelFilter.CLOSEST_YARDS_CAP == 2)
check("closest place ticks after noting and batches candidates under the slice cap",
    filterText:find("JustLevelFilter.CLOSEST_CANDIDATES_CAP = 1", 1, true) ~= nil
    and filterText:find("Same pattern as giverStep: note, then tick so SLICE_CLOSEST_CAP", 1, true) ~= nil
    and filterText:find("Re-note so SliceLoadOver trips after ResetSliceLoad", 1, true) ~= nil
    and JustLevelFilter.CLOSEST_CANDIDATES_CAP == 1)
local openAt = debugText:find("function JustLevel.OpenDebugDump(id)", 1, true)
local openEnd = openAt and debugText:find("\nend\n\n-- The chat link", openAt, true)
local openBody = openAt and openEnd and debugText:sub(openAt, openEnd)
check("a missing report stays quiet while debug is off",
    openBody
    and openBody:find("if not (JustLevelDB and JustLevelDB.debug) then", 1, true) ~= nil
    and openBody:find("No debug report yet.", 1, true) ~= nil
    and openBody:find("DEFAULT_CHAT_FRAME:AddMessage(text)", 1, true) ~= nil)
-- A missing id must not replace the dump with reports.latest (that mixed slices).
check("a clicked copy link keeps its own dump",
    openBody
    and openBody:find("This debug report has scrolled off.", 1, true) ~= nil
    and openBody:find("debugReports.text[wantId]", 1, true) ~= nil
    and openBody:find("wantId and wantId > 0", 1, true) ~= nil
    and debugText:find('RegisterLinkHandler("justlevel"', 1, true) ~= nil
    and not openBody:find("text = debugReports.latest\n    end", 1, true))
local uiFile = io.open("JustLevelUI.lua", "r")
local uiText = uiFile:read("*a")
uiFile:close()
check("the copy window waits for him to close it",
    uiText:find("The window stays up until the close button or Escape.", 1, true) ~= nil
    and uiText:find("A later chat line", 1, true) ~= nil)
check("the copy window has a right-side scrollbar",
    uiText:find('"JustLevelDebugCopyScrollBar"', 1, true) ~= nil
    and uiText:find("Leave room on the right for the panel scrollbar", 1, true) ~= nil)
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

check("matrix fills stop at the slice cell cap", JustLevelFilter.SLICE_MATRIX_CAP == 1)
JustLevelFilter.ResetSliceLoad()
local capped = JustLevelFilter.StartBestPath(beside, camp, alongX)
local beforeFill = capped.fillAt
local _, _, cappedDone = JustLevelFilter.StepBestPath(capped, 1000, function()
    return 0
end)
check("a matrix slice fills at most the cell cap",
    cappedDone == false
    and capped.phase == "matrix"
    and (capped.fillAt - beforeFill) == JustLevelFilter.SLICE_MATRIX_CAP
    and JustLevelFilter.sliceLoad.matrix == JustLevelFilter.SLICE_MATRIX_CAP)
local sharedTicks = 0
local function sharedClock()
    sharedTicks = sharedTicks + 1
    return sharedTicks
end
local shared = JustLevelFilter.StartBestPath(beside, camp, alongX)
local sharedStart = sharedClock()
-- Arrive already over a 1 ms budget, as after a long quest-log scan.
sharedTicks = sharedStart + 2
local sharedBefore = shared.fillAt
local _, _, sharedDone = JustLevelFilter.StepBestPath(shared, 1, sharedClock, sharedStart)
check("a shared over-budget clock starts no matrix cells",
    sharedDone == false
    and shared.phase == "matrix"
    and shared.fillAt == sharedBefore)
-- Mid-hop yield: a travel fn that honors BeginHopSlice stops before the cell
-- is written, so fillsAt stays put for the next resume. Travel loads later in
-- the suite; stub the hop-slice hooks routing already expects.
JustLevelFilter.ResetSliceLoad()
JustLevelTravel = JustLevelTravel or {}
function JustLevelTravel.BeginHopSlice(shouldStop)
    JustLevelTravel._hopShouldStop = shouldStop
    JustLevelTravel._hopYielded = false
end
function JustLevelTravel.EndHopSlice()
    JustLevelTravel._hopShouldStop = nil
    local yielded = JustLevelTravel._hopYielded == true
    JustLevelTravel._hopYielded = false
    return yielded
end
local function yieldingTravel(from, to)
    local stop = JustLevelTravel._hopShouldStop
    if type(stop) == "function" then
        local ok, should = pcall(stop)
        if ok and should then
            JustLevelTravel._hopYielded = true
            return 2400
        end
    end
    return alongX(from, to)
end
local midHop = JustLevelFilter.StartBestPath(beside, camp, yieldingTravel)
local midBefore = midHop.fillAt
local midCalls = 0
local function midClock()
    midCalls = midCalls + 1
    if midCalls == 1 then
        return 0
    end
    return 100
end
local _, _, midDone = JustLevelFilter.StepBestPath(midHop, 1, midClock)
check("a mid-hop yield leaves the matrix cell unfilled",
    midDone == false
    and midHop.phase == "matrix"
    and midHop.fillAt == midBefore
    and JustLevelFilter.sliceLoad.matrix == 0)
check("tick work lists matrix hop helpers",
    filterText:find('add("nearest", work.nearest)', 1, true) ~= nil
    and filterText:find('add("flight", work.flight)', 1, true) ~= nil
    and filterText:find('add("boat", work.boat)', 1, true) ~= nil
    and filterText:find("JustLevelTravel.BeginHopSlice", 1, true) ~= nil)
check("matrix hops cap cold nearest lookups per resume",
    JustLevelFilter.SLICE_NEAREST_CAP == 1
    and filterText:find("(tonumber(load.nearest) or 0) >= nearestCap", 1, true) ~= nil)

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

do
    local session = JustLevelFilter.TraceSessionNew()
    local fitness = JustLevelFilter.Fitness.TabSwitch
    session.pendingTab = { guide = "dynamic", started = 100 }
    JustLevelFilter.TraceTabPaint(session, { {} }, { guide = "turnin" }, 101)
    JustLevelFilter.TraceTabPaint(session, {}, { guide = "dynamic", waiting = true }, 102)
    JustLevelFilter.TraceTabPaint(session, {}, { guide = "dynamic", routing = true }, 103)
    check("a stale guide or empty scan preview cannot score a tab switch", fitness(session) == nil)
    JustLevelFilter.TraceTabPaint(session, { {} }, { guide = "dynamic" }, 120)
    JustLevelFilter.TraceTabPaint(session, { {} }, { guide = "dynamic" }, 190)
    check("only the first complete paint counts and includes the wait", fitness(session) == 20)
    for ms = 19, 1, -1 do
        session.pendingTab = { guide = "turnin", started = 200 }
        JustLevelFilter.TraceTabPaint(session, {}, { guide = "turnin" }, 200 + ms)
    end
    local p95, parts = fitness(session)
    check("tab fitness measures the slow tail separately from route frames",
        p95 == 19 and parts.samples == 20 and parts.medianMs == 10.5 and parts.worstMs == 20
        and session.tabSwitches[1] == 20 and session.sampleCount == 0 and session.overrunCount == 0
        and JustLevelFilter.TraceReport(session):find("Tab switch fitness: p95 19.000 ms", 1, true))
end

do
    local session = JustLevelFilter.TraceSessionNew({ version = "1.1.18", startedAt = 100 })
    JustLevelFilter.TraceRecord(session, {
        name = "Bramble",
        ms = 12.04,
        note = "checking pickups",
        work = "Last tick work: ClosestPlace×1",
        route = "Leveling",
        quest = "Kill Defias",
        search = "still running",
        map = "Elwynn Forest (map 1429 at 45.2%, 62.1%)",
        front = "Kill Defias, kill, quest 18",
    })
    JustLevelFilter.TraceRecord(session, {
        name = "Bramble",
        ms = 2.1,
        note = "checking pickups",
        route = "Leveling",
    })
    JustLevelFilter.TraceRecord(session, {
        name = "Moss",
        ms = 17.2,
        note = "still routing",
        work = "Last tick work: matrix×1",
        route = "Leveling",
    })
    check("trace counts every timed sample", session.sampleCount == 3 and session.overrunCount == 2)
    check("trace keeps overruns in their own ring", #session.overruns == 2 and session.overruns[2].name == "Moss")
    check("trace hotspot names the worst phase", (function()
        local hot = JustLevelFilter.TraceHotspotList(session)
        return #hot >= 2
            and hot[1].note == "still routing"
            and hot[1].overruns == 1
            and hot[2].note == "checking pickups"
            and hot[2].count == 2
    end)())
    local Fitness = JustLevelFilter.Fitness
    local fitScore, fitParts = Fitness.Score(session)
    check("frame fitness scores a trace session",
        type(fitScore) == "number"
            and fitScore > 0
            and fitParts.samples == 3
            and fitParts.overruns == 2
            and fitParts.worstMs == 17.2
            and math.abs(fitParts.peakExcessMs - (17.2 - JustLevelFilter.FRAME_BUDGET_MS)) < 1e-9
            and fitParts.topHotspotNote == "still routing")
    local clean = JustLevelFilter.TraceSessionNew({ version = "1.1.18" })
    JustLevelFilter.TraceRecord(clean, { name = "Cedar", ms = 1.5, note = "placing pickups" })
    JustLevelFilter.TraceRecord(clean, { name = "Cedar", ms = 2.0, note = "placing pickups" })
    local cleanScore = Fitness.Score(clean)
    check("fewer overruns scores a better frame fitness",
        Fitness.Delta(session, clean) < 0 and cleanScore < fitScore)

    -- Dustwallow Hungry! (Bramble 1.1.18) from Project store JA-167 notes.
    local dustBefore = Fitness.SessionFromSummary({
        samples = 365,
        overruns = 365,
        hotspots = {
            {
                note = "reading the quest log",
                count = 332,
                maxMs = 34.0,
                overruns = 332,
                lastWork = "Last tick work: rawSpawns×1",
            },
            {
                note = "checking pickups",
                count = 33,
                maxMs = 26.8,
                overruns = 33,
                lastWork = "Last tick work: giverStep×1",
            },
        },
    })
    local dustScore, dustParts = Fitness.Score(dustBefore)
    check("Dustwallow Hungry baseline is fully over budget",
        dustParts.samples == 365
            and dustParts.overruns == 365
            and dustParts.worstMs == 34.0
            and dustParts.topHotspotNote == "reading the quest log"
            and dustParts.topHotspotOverruns == 332
            and dustScore > 1500)
    -- Projected after GPS placeCap 4→2: ~half the quest-log rawSpawns resumes.
    local dustAfterPlaceCap = Fitness.SessionFromSummary({
        samples = 213,
        overruns = 213,
        hotspots = {
            {
                note = "reading the quest log",
                count = 180,
                maxMs = 34.0,
                overruns = 180,
            },
            {
                note = "checking pickups",
                count = 33,
                maxMs = 26.8,
                overruns = 33,
            },
        },
    })
    local dustPlaceCapScore = Fitness.Score(dustAfterPlaceCap)
    check("Dustwallow GPS placeCap cut improves frame fitness",
        Fitness.Delta(dustBefore, dustAfterPlaceCap) < 0
            and dustPlaceCapScore < dustScore)

    -- After deferring cold Questie decodes off clocked scan ticks, every
    -- simulated phase peak is under the 4 ms frame budget.
    local dustDefer = Fitness.ProjectAfterDeferCold({
        samples = 365,
        hotspots = {
            {
                note = "reading the quest log",
                count = 332,
                maxMs = 34.0,
                overruns = 332,
                lastWork = "Last tick work: rawSpawns×1",
            },
            {
                note = "checking pickups",
                count = 33,
                maxMs = 26.8,
                overruns = 33,
                lastWork = "Last tick work: giverStep×1",
            },
        },
    })
    local dustDeferScore, dustDeferParts = Fitness.Score(dustDefer)
    local dustOk = Fitness.PhasesUnderBudget(dustDefer)
    check("Dustwallow defer-cold projects every phase under 4 ms",
        dustOk == true
            and dustDeferParts.overruns == 0
            and dustDeferParts.worstMs < JustLevelFilter.FRAME_BUDGET_MS
            and dustDeferParts.worstMs <= 3.9 + 1e-9
            and Fitness.Delta(dustAfterPlaceCap, dustDefer) < 0
            and dustDeferScore < 1)

    -- Desolace Karnitol Trace (1.1.28): ClosestPlace×1 after defer-cold.
    local desoBefore = Fitness.SessionFromSummary({
        samples = 2324,
        overruns = 1234,
        hotspots = {
            { note = "placing pickups", count = 882, maxMs = 13.0, sumMs = 3798.1, overruns = 675 },
            { note = "reading the quest log", count = 785, maxMs = 18.3, sumMs = 2670.2, overruns = 315 },
            { note = "checking pickups", count = 597, maxMs = 14.4, sumMs = 1957.3, overruns = 197 },
            { note = "placing pins", count = 18, maxMs = 16.9, sumMs = 210.0, overruns = 18 },
        },
    })
    local desoScore, desoParts = Fitness.Score(desoBefore)
    check("Desolace ClosestPlace Trace is still over budget after defer-cold",
        desoParts.worstMs == 18.3
            and desoParts.topHotspotNote == "placing pickups"
            and desoParts.topHotspotOverruns == 675
            and desoScore > 1800)
    local desoAfter = Fitness.ProjectAfterDeferCold({
        samples = 2324,
        hotspots = {
            { note = "placing pickups", count = 882, maxMs = 13.0, overruns = 675 },
            { note = "reading the quest log", count = 785, maxMs = 18.3, overruns = 315 },
            { note = "checking pickups", count = 597, maxMs = 14.4, overruns = 197 },
            { note = "placing pins", count = 18, maxMs = 16.9, overruns = 18 },
        },
    })
    local desoAfterScore, desoAfterParts = Fitness.Score(desoAfter)
    local desoOk = Fitness.PhasesUnderBudget(desoAfter)
    check("Desolace ClosestPlace cut projects scan phases under 4 ms",
        desoOk == true
            and desoAfterParts.overruns == 0
            and desoAfterParts.worstMs < JustLevelFilter.FRAME_BUDGET_MS
            and Fitness.Delta(desoBefore, desoAfter) < 0
            and desoAfterScore < desoScore)

    local dataDeferFile = io.open("JustLevelData.lua", "r")
    local dataDeferText = dataDeferFile:read("*a")
    dataDeferFile:close()
    local mainFile = io.open("JustLevel.lua", "r")
    local mainText = mainFile:read("*a")
    mainFile:close()
    check("cold spawn defer is armed only on clocked scan resumes",
        dataDeferText:find("JustLevelData.coldSpawnDeferActive = type(job.started) == \"number\"", 1, true) ~= nil
            and dataDeferText:find("function JustLevelData.ShouldDeferColdSpawns()", 1, true) ~= nil
            and dataDeferText:find("function JustLevelData.PrefetchDrain", 1, true) ~= nil
            and mainText:find("scheduleSpawnPrefetch", 1, true) ~= nil)

    local report = JustLevelFilter.TraceReport(session, { version = "1.1.18", exportedAt = 200 })
    check("trace export names the separate file",
        string.find(report, "JustLevel trace", 1, true) == 1
        and string.find(report, "Version: 1.1.18", 1, true) ~= nil
        and string.find(report, "JustLevelTrace.lua", 1, true) ~= nil
        and string.find(report, "not JustLevel.lua settings", 1, true) ~= nil
        and string.find(report, "Hotspots:", 1, true) ~= nil
        and string.find(report, "Overruns:", 1, true) ~= nil
        and string.find(report, "Last tick work: matrix×1", 1, true) ~= nil
        and string.find(report, "Frame fitness:", 1, true) ~= nil
        and string.find(report, "Fitness weights:", 1, true) ~= nil)
    local dest = { leftover = true, text = "old" }
    local flushed = JustLevelFilter.TraceFlush(session, dest, { version = "1.1.18", exportedAt = 200 })
    check("trace flush replaces old keys and keeps only export fields",
        dest.leftover == nil
        and dest.text == flushed
        and dest.sampleCount == 3
        and dest.overrunCount == 2
        and type(dest.samples) ~= "table"
        and type(dest.fitnessScore) == "number"
        and type(dest.fitness) == "table"
        and dest.fitness.overruns == 2)
    local optionsFile = io.open("JustLevelUI.lua", "r")
    local optionsText = optionsFile:read("*a")
    optionsFile:close()
    check("main wires quiet trace timing and a dedicated dump",
        mainText:find("function JustLevel.TimingOn()", 1, true) ~= nil
        and mainText:find("JustLevelDB.debug or JustLevelDB.trace", 1, true) ~= nil
        and mainText:find("function JustLevel.OpenTraceDump()", 1, true) ~= nil
        and mainText:find('addSlash({ "trace" }', 1, true) ~= nil
        and mainText:find("function JustLevel.WipeTraceFile()", 1, true) ~= nil
        and mainText:find("function JustLevel.TraceCompanionLoaded()", 1, true) ~= nil
        and mainText:find("function JustLevel.TraceDest()", 1, true) ~= nil
        and mainText:find("JustLevelTraceDB", 1, true) ~= nil
        and mainText:find("JustLevelFilter.traceLive", 1, true) ~= nil)
    check("options offer a Trace session checkbox",
        optionsText:find('placeCheck(timing, "Trace session", "trace"', 1, true) ~= nil)
    check("options Debug offers a Quest Pane version checkbox",
        optionsText:find('placeCheck(tracing, "Show version on Quest Pane", "showPaneVersion"', 1, true) ~= nil)
    check("options Debug shows the speed line with timing off",
        optionsText:find('sectionUnder(fadeEnd, "Debug")', 1, true) ~= nil
        and optionsText:find("JustLevelUI.OptionsSpeedLine()", 1, true) ~= nil
        and optionsText:find('placeCheck(speedText, "Recalculation timing", "debug"', 1, true) ~= nil
        and optionsText:find("JustLevelUI.syncSpeed()", 1, true) ~= nil
        and not optionsText:find("db.debug and JustLevelUI.OptionsSpeedLine", 1, true))
    check("settings Debug speed matches the dump speed line",
        JustLevelUI.OptionsSpeedLine() == JustLevelFilter.DebugSpeedLine()
        and JustLevelUI.OptionsSpeedLine() == JustLevelTravel.SpeedLine())
end
