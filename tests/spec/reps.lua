-- Reputation chains.

do
    local repByFile = {
        GuardiansOfHyjal = "guardians-of-hyjal",
        BrotherhoodOfTheHorse = "brotherhood-of-the-horse",
        TimbermawHold = "timbermaw-hold",
        Shendralar = "shendralar",
        MagramClan = "magram-clan",
        GelkisClan = "gelkis-clan",
        NightclawDruids = "nightclaw-druids",
        HydraxianWaterlords = "hydraxian-waterlords",
        ArgentDawn = "argent-dawn",
    }
    local names = {}
    for name in toc:gmatch("Reputations/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local apiAt = toc:find("JustLevelReps.lua", 1, true)
    local repsOk = #names == 9 and apiAt ~= nil
    for i = 1, #names do
        local base = names[i]:match("^([%w_]+)%.lua$")
        local id = repByFile[base]
        local fileAt = toc:find("Reputations/" .. names[i], 1, true)
        local guide = id and JustLevelGuides.ById(id)
        if not id or not fileAt or fileAt < apiAt or not guide or guide.id ~= id
            or guide.group ~= "Reputations" or not guide.reputation or guide.icon then
            repsOk = false
        end
    end
    check("toc loads the Reputations folder", repsOk)
end

local alliancePlayer = { faction = "Alliance", class = "WARRIOR" }
local hordePlayer = { faction = "Horde", class = "WARRIOR" }
local mage = { faction = "Alliance", class = "MAGE" }

local bothReps = guideIds(nil, "reputation")
check("reputation search lists the nine chains before a character is known",
    hasId(bothReps, "guardians-of-hyjal") and hasId(bothReps, "brotherhood-of-the-horse")
    and hasId(bothReps, "timbermaw-hold") and hasId(bothReps, "shendralar")
    and hasId(bothReps, "magram-clan") and hasId(bothReps, "gelkis-clan")
    and hasId(bothReps, "nightclaw-druids") and hasId(bothReps, "hydraxian-waterlords")
    and hasId(bothReps, "argent-dawn"))

local allianceReps = guideIds(alliancePlayer, "reputations")
local hordeReps = guideIds(hordePlayer, "reputations")
check("alliance reputations include Brotherhood", hasId(allianceReps, "brotherhood-of-the-horse"))
check("horde reputations hide Brotherhood", not hasId(hordeReps, "brotherhood-of-the-horse")
    and hasId(hordeReps, "timbermaw-hold"))

local headers = {}
local rows = JustLevelGuides.Query("", alliancePlayer)
for i = 1, #rows do
    if rows[i].kind == "header" then
        headers[#headers + 1] = rows[i].text
    end
end
local reputationsAt, attuneAt, warriorAt
for i = 1, #headers do
    if headers[i] == "Reputations" then
        reputationsAt = i
    elseif headers[i] == "Attunements" then
        attuneAt = i
    elseif headers[i] == "Warrior" then
        warriorAt = i
    end
end
check("Reputations follows Attunements and comes before class sections",
    attuneAt and reputationsAt and warriorAt and attuneAt < reputationsAt and reputationsAt < warriorAt)

local timber = JustLevelGuides.ClassChain("timbermaw-hold", alliancePlayer, {}, {}, {})
check("timbermaw starts by picking up Timbermaw Ally",
    timber[1] and timber[1].kind == "pickup" and timber[1].questId == 8460)
local timberNear = JustLevelGuides.ClassChain("timbermaw-hold", {
    faction = "Alliance", map = 1448, x = 0.620, y = 0.080,
}, {}, {}, {})
check("timbermaw picks up the nearer ritual totem before the farther ally",
    timberNear[1] and timberNear[1].questId == 8470 and timberNear[1].kind == "pickup")
local horseHere = JustLevelGuides.ClassChain("brotherhood-of-the-horse", {
    faction = "Alliance", class = "WARRIOR", map = 2548, x = 0.549, y = 0.730,
}, {}, { [94613] = true }, { [94613] = true })
check("brotherhood turns in the ready quest beside you before a farther pickup",
    horseHere[1] and horseHere[1].questId == 94613 and horseHere[1].kind == "turnin")
check("timbermaw holds feather turn-ins while unique quests are open",
    findStep(timber, 8466, "pickup") == nil and findStep(timber, 8466, "item") == nil)

local timberUnique = {}
local timberGuide = JustLevelGuides.ById("timbermaw-hold")
for i = 1, #timberGuide.quests do
    local quest = timberGuide.quests[i]
    if not quest.repeatable and not quest.optional then
        timberUnique[quest.id] = true
    end
end
local timberFarm = JustLevelGuides.ClassChain("timbermaw-hold", alliancePlayer, timberUnique, {}, {})
check("timbermaw offers feather turn-ins after the unique Felwood quests",
    findStep(timberFarm, 8466, "pickup") ~= nil or findStep(timberFarm, 8466, "item") ~= nil)

local night = JustLevelGuides.ClassChain("nightclaw-druids", alliancePlayer, {}, {}, {})
check("nightclaw starts at Unnerving Silence",
    night[1] and night[1].questId == 94484)
local nightOpen = { [94484] = true }
local nightPick = JustLevelGuides.ClassChain("nightclaw-druids", alliancePlayer, nightOpen, {}, {})
check("nightclaw picks up Mercy Falls with the collect quests",
    findStep(nightPick, 93165, "pickup") ~= nil and findStep(nightPick, 94485, "pickup") ~= nil)
check("nightclaw holds the repeatable ear turn-in",
    findStep(nightPick, 93459, "pickup") == nil)

local magram = JustLevelGuides.ClassChain("magram-clan", alliancePlayer, {}, {}, {})
check("magram starts with Carved Centaur Totems",
    magram[1] and magram[1].questId == 93224)
check("magram hides Economic Warfare before Buying Friendship",
    findStep(magram, 92811, "pickup") == nil)
local magramFriendly = {
    [93224] = true,
    [93226] = true,
    [1385] = true,
    [1386] = true,
    [1369] = true,
    [1371] = true,
    [92754] = true,
    [92818] = true,
    [92743] = true,
}
local magramFarm = JustLevelGuides.ClassChain("magram-clan", alliancePlayer, magramFriendly, {}, {})
check("magram offers Economic Warfare after the Friendly quests",
    findStep(magramFarm, 92811, "pickup") ~= nil or findStep(magramFarm, 92811, "turnin") ~= nil)
check("magram starter chain leaves the Honored blade quests to the Extra guide",
    findStep(magram, 92841) == nil and findStep(magram, 92844) == nil
    and findStep(magram, 92846) == nil and findStep(magram, 92847) == nil
    and findStep(magram, 92873) == nil)
local magramCrown = JustLevelGuides.ClassChain("magram-clan", alliancePlayer, {
    [93224] = true, [93226] = true, [1385] = true, [1386] = true, [1369] = true,
}, { [92743] = true }, { [92743] = true })
local magramCrownTurnin = findStep(magramCrown, 92743, "turnin")
check("magram points to Blade of the Magram Clan after A Conqueror's Crown",
    magramCrownTurnin and magramCrownTurnin.detail
    and magramCrownTurnin.detail:find("Blade of the Magram Clan", 1, true) ~= nil)
check("magram holds later Honored quests until Proof of Concept",
    findStep(magramFarm, 92893, "pickup") == nil and findStep(magramFarm, 92894, "pickup") == nil)
local magramAfterBlade = {
    [93224] = true, [93226] = true, [1385] = true, [1386] = true, [1369] = true,
    [1371] = true, [92754] = true, [92818] = true, [92743] = true, [92873] = true,
}
local magramLater = JustLevelGuides.ClassChain("magram-clan", alliancePlayer, magramAfterBlade, {}, {})
check("magram offers No Mercy for the Weak and Bone Raising after Proof of Concept",
    findStep(magramLater, 92893, "pickup") ~= nil and findStep(magramLater, 92894, "pickup") ~= nil)

local gelkisOpen = JustLevelGuides.ClassChain("gelkis-clan", alliancePlayer, {
    [93224] = true, [93227] = true,
}, {}, {})
check("gelkis offers Strange Alliance after Buying Friendship",
    findStep(gelkisOpen, 1382, "pickup") ~= nil)
check("gelkis holds Stealing Supplies until Raid on the Kolkar",
    findStep(JustLevelGuides.ClassChain("gelkis-clan", alliancePlayer, {
        [93224] = true, [93227] = true, [1382] = true,
    }, {}, {}), 1370, "pickup") == nil
    and findStep(JustLevelGuides.ClassChain("gelkis-clan", alliancePlayer, {
        [93224] = true, [93227] = true, [1382] = true,
    }, {}, {}), 1384, "pickup") ~= nil)
local magramAfterGelkis = JustLevelGuides.ClassChain("magram-clan", alliancePlayer, {
    [93224] = true, [93226] = true, [1382] = true,
}, {}, {})
check("completing Strange Alliance hides Brutal Politics on the Magram guide",
    findStep(magramAfterGelkis, 1385, "pickup") == nil
    and findStep(magramAfterGelkis, 1369, "pickup") == nil
    and findStep(magramAfterGelkis, 92811, "pickup") ~= nil)
check("a Magram quest already in the log stays after the Gelkis alliance",
    findStep(JustLevelGuides.ClassChain("magram-clan", alliancePlayer, {
        [93224] = true, [93226] = true, [1382] = true,
    }, { [1385] = true }, {}), 1385, "pickup") ~= nil
    or findStep(JustLevelGuides.ClassChain("magram-clan", alliancePlayer, {
        [93224] = true, [93226] = true, [1382] = true,
    }, { [1385] = true }, {}), 1385) ~= nil)
local gelkisAfterMagram = JustLevelGuides.ClassChain("gelkis-clan", alliancePlayer, {
    [93224] = true, [93227] = true, [1385] = true,
}, {}, {})
check("completing Brutal Politics hides Strange Alliance on the Gelkis guide",
    findStep(gelkisAfterMagram, 1382, "pickup") == nil
    and findStep(gelkisAfterMagram, 1370, "pickup") == nil
    and findStep(gelkisAfterMagram, 92812, "pickup") ~= nil)
check("the Gelkis guide finishes its skipped Magram work without the other clan's quests",
    JustLevelGuides.IsFinished(JustLevelGuides.ById("magram-clan"), alliancePlayer, {
        [93224] = true, [93226] = true, [1382] = true,
    }))
local hordeGelkis = JustLevelGuides.ClassChain("gelkis-clan", hordePlayer, {
    [93225] = true, [94873] = true, [1367] = true,
}, {}, {})
check("completing Magram Alliance hides Gelkis Alliance on the Horde Gelkis guide",
    findStep(hordeGelkis, 1368, "pickup") == nil)
local _, magramTotal = JustLevelGuides.CountChainProgress("magram-clan", alliancePlayer, {
    [1382] = true,
}, {}, {})
local _, magramOpenTotal = JustLevelGuides.CountChainProgress("magram-clan", alliancePlayer, {}, {}, {})
check("the Magram progress total drops the skipped alliance quests",
    magramTotal < magramOpenTotal)

local horse = JustLevelGuides.ClassChain("brotherhood-of-the-horse", alliancePlayer, {}, {}, {})
local horsePickup, horseWork, horseTurnin = false, false, false
local sawWork, sawTurnin = false, false
local orderOk = #horse > 0
for i = 1, #horse do
    local kind = horse[i].kind
    if kind == "pickup" or kind == "talk" then
        horsePickup = true
        if sawWork or sawTurnin then
            orderOk = false
        end
    elseif kind == "turnin" then
        horseTurnin = true
        sawTurnin = true
    else
        horseWork = true
        sawWork = true
        if sawTurnin then
            orderOk = false
        end
    end
end
check("brotherhood lists pickups, then objectives, then turn-ins",
    orderOk and horsePickup and horseWork and horseTurnin)
check("brotherhood holds Krol'dok until Bring Me His Head",
    findStep(horse, 94982, "pickup") == nil)
check("brotherhood holds Curios of Curiosity until Lingering Essence and Saving Sunnyglade",
    findStep(horse, 94998, "pickup") == nil)
local horseCuriosDone = {
    [94877] = true,
    [94983] = true,
    [94997] = true,
}
local horseCurios = JustLevelGuides.ClassChain("brotherhood-of-the-horse", alliancePlayer, horseCuriosDone, {}, {})
check("brotherhood offers Curios of Curiosity after Saving Sunnyglade and Lingering Essence",
    findStep(horseCurios, 94998, "pickup") ~= nil or findStep(horseCurios, 94998, "talk") ~= nil)
local horseNoSunny = {
    [94983] = true,
    [94997] = true,
}
local horseBlocked = JustLevelGuides.ClassChain("brotherhood-of-the-horse", alliancePlayer, horseNoSunny, {}, {})
check("brotherhood holds Curios of Curiosity while Saving Sunnyglade is unfinished",
    findStep(horseBlocked, 94998) == nil)
local horseKeysDone = { [94980] = true }
local horseKeys = JustLevelGuides.ClassChain("brotherhood-of-the-horse", alliancePlayer, horseKeysDone, {}, {})
check("brotherhood offers Key Ingredients after Krol'dok Moulding",
    findStep(horseKeys, 94981, "pickup") ~= nil or findStep(horseKeys, 94981, "item") ~= nil)

local shen = JustLevelGuides.ClassChain("shendralar", alliancePlayer, {}, {}, {})
check("shendralar starts with Elven Legends",
    shen[1] and shen[1].questId == 7482)
check("shendralar holds libram turn-ins until Elven Legends",
    findStep(shen, 7483, "pickup") == nil)
local shenMage = JustLevelGuides.ClassChain("shendralar", mage, { [7482] = true }, {}, {})
check("a mage sees the mage book and not the warrior book",
    findStep(shenMage, 7500, "talk") ~= nil and findStep(shenMage, 7499, "talk") == nil)
check("librams open after Elven Legends",
    findStep(shenMage, 7483, "pickup") ~= nil or findStep(shenMage, 7483, "turnin") ~= nil
    or findStep(shenMage, 7483, "talk") ~= nil)

local hyjal = JustLevelGuides.ClassChain("guardians-of-hyjal", alliancePlayer, {}, {}, {})
check("hyjal starts at The Dying God",
    hyjal[1] and hyjal[1].questId == 96321)
check("hyjal holds Paying Back the Pact until the staff",
    findStep(hyjal, 92169, "pickup") == nil)

local hydrax = JustLevelGuides.ClassChain("hydraxian-waterlords", alliancePlayer, {}, {}, {})
check("hydraxian starts by picking up both opening quests",
    findStep(hydrax, 6805, "pickup") ~= nil and findStep(hydrax, 6804, "pickup") ~= nil)
check("hydraxian holds Eye of the Emberseer until both opening quests are turned in",
    findStep(hydrax, 6821, "pickup") == nil)
local hydraxPickup, hydraxWork, hydraxTurnin = false, false, false
local hydraxSawWork, hydraxSawTurnin = false, false
local hydraxOrder = #hydrax > 0
for i = 1, #hydrax do
    local kind = hydrax[i].kind
    if kind == "pickup" or kind == "talk" then
        hydraxPickup = true
        if hydraxSawWork or hydraxSawTurnin then
            hydraxOrder = false
        end
    elseif kind == "turnin" then
        hydraxTurnin = true
        hydraxSawTurnin = true
    else
        hydraxWork = true
        hydraxSawWork = true
        if hydraxSawTurnin then
            hydraxOrder = false
        end
    end
end
check("hydraxian lists pickups, then objectives, then turn-ins",
    hydraxOrder and hydraxPickup and hydraxWork and hydraxTurnin)
local hydraxOpen = { [6804] = true, [6805] = true }
local hydraxEye = JustLevelGuides.ClassChain("hydraxian-waterlords", alliancePlayer, hydraxOpen, {}, {})
check("hydraxian offers Eye of the Emberseer after both opening turn-ins",
    findStep(hydraxEye, 6821, "pickup") ~= nil)
check("hydraxian holds A Hero's Reward until Hands of the Enemy",
    findStep(hydraxEye, 7486, "pickup") == nil)

local argent = JustLevelGuides.ClassChain("argent-dawn", alliancePlayer, {}, {}, {})
check("argent dawn starts with the Commission",
    argent[1] and argent[1].questId == 5401 and (argent[1].kind == "talk" or argent[1].kind == "pickup"))
check("argent dawn holds scourgestone turn-ins while unique quests are open",
    findStep(argent, 5510, "pickup") == nil and findStep(argent, 5402, "pickup") == nil)
local argentUnique = {}
local argentGuide = JustLevelGuides.ById("argent-dawn")
check("argent dawn cauldron buys name the Arcane Quickener price", (function()
    local priced, focuser = 0, false
    for i = 1, #argentGuide.quests do
        local quest = argentGuide.quests[i]
        local objectives = quest.objectives or {}
        for n = 1, #objectives do
            local detail = objectives[n].detail or ""
            if detail:find("Arcane Quickener", 1, true) then
                if not detail:find("50 silver", 1, true) then
                    return false
                end
                priced = priced + 1
            end
            if detail:find("Vitreous Focuser", 1, true) then
                focuser = detail:find("Buy a Vitreous Focuser from the camp alchemist if you do not have one.", 1, true) ~= nil
                    and detail:find("Focuser (", 1, true) == nil
            end
        end
    end
    return priced == 4 and focuser
end)())
for i = 1, #argentGuide.quests do
    local quest = argentGuide.quests[i]
    if not quest.repeatable and not quest.optional then
        argentUnique[quest.id] = true
        if quest.ids then
            for n = 1, #quest.ids do
                argentUnique[quest.ids[n]] = true
            end
        end
    end
end
local argentFarm = JustLevelGuides.ClassChain("argent-dawn", alliancePlayer, argentUnique, {}, {})
check("argent dawn offers scourgestone turn-ins after the unique quests",
    findStep(argentFarm, 5402, "pickup") ~= nil or findStep(argentFarm, 5402, "item") ~= nil)
local hordeArgent = JustLevelGuides.ClassChain("argent-dawn", hordePlayer, {}, {}, {})
check("horde argent dawn opens Scarlet Diversions and hides Clear the Way",
    findStep(hordeArgent, 5096, "pickup") ~= nil and findStep(hordeArgent, 5092, "pickup") == nil)
check("the lights hope Commission finishes the Commission card",
    findStep(JustLevelGuides.ClassChain("argent-dawn", alliancePlayer, { [5503] = true }, {}, {}), 5401, "pickup") == nil)

check("slash finds timbermaw", JustLevelGuides.Find("timbermaw").id == "timbermaw-hold")
check("slash finds magram", JustLevelGuides.Find("magram").id == "magram-clan")
check("slash finds nightclaw", JustLevelGuides.Find("nightclaw").id == "nightclaw-druids")
check("slash finds hydraxian", JustLevelGuides.Find("hydraxian").id == "hydraxian-waterlords")
check("slash finds argent dawn", JustLevelGuides.Find("argent dawn").id == "argent-dawn")
check("a reputation card names Reputations",
    JustLevelUI.GuideSection(JustLevelGuides.ById("timbermaw-hold")) == "Reputations")

-- Show as Experience Bar follows a reputation guide open.
do
    local previousRep = C_Reputation
    local previousBars = StatusTrackingBarManager
    local watched = 111
    local listed = {
        [576] = { factionID = 576, name = "Timbermaw Hold" },
        [529] = { factionID = 529, name = "Argent Dawn" },
        [2826] = { factionID = 2826, name = "Brotherhood of the Horse" },
    }
    local setCalls = 0
    C_Reputation = {
        GetFactionDataByID = function(factionId)
            return listed[factionId]
        end,
        SetWatchedFactionByID = function(factionId)
            setCalls = setCalls + 1
            watched = factionId
        end,
    }
    local barUpdates = 0
    StatusTrackingBarManager = {
        UpdateBarsShown = function()
            barUpdates = barUpdates + 1
        end,
    }

    check("a listed faction can take the experience bar without touching Blizzard bar state",
        JustLevelReps.ShowAsExperienceBar(576) and watched == 576 and setCalls == 1 and barUpdates == 0)
    check("opening timbermaw shows Timbermaw Hold on the bar",
        JustLevelReps.ShowGuideBar(JustLevelGuides.ById("timbermaw-hold"), alliancePlayer) and watched == 576)
    check("switching to argent dawn shows Argent Dawn on the bar",
        JustLevelReps.ShowGuideBar(JustLevelGuides.ById("argent-dawn"), alliancePlayer) and watched == 529)
    local beforeLeave = watched
    local callsBeforeLeave = setCalls
    check("a dungeon guide leaves the experience bar alone",
        not JustLevelReps.ShowGuideBar(JustLevelGuides.ById("rfc"), alliancePlayer)
        and watched == beforeLeave and setCalls == callsBeforeLeave)
    check("the leveling guide leaves the experience bar alone",
        not JustLevelReps.ShowGuideBar(JustLevelGuides.ById("dynamic"), alliancePlayer)
        and watched == beforeLeave and setCalls == callsBeforeLeave)

    listed[576] = nil
    local beforeMissing = watched
    local callsBeforeMissing = setCalls
    local missingOk, missingErr = pcall(JustLevelReps.ShowGuideBar, JustLevelGuides.ById("timbermaw-hold"), alliancePlayer)
    check("a missing faction leaves the bar unchanged and does not error",
        missingOk and missingErr == false and watched == beforeMissing and setCalls == callsBeforeMissing)
    listed[576] = { factionID = 576, name = "Timbermaw Hold" }

    C_Reputation.GetFactionDataByID = function()
        error("faction list unavailable")
    end
    local boomOk, boomResult = pcall(JustLevelReps.ShowGuideBar, JustLevelGuides.ById("argent-dawn"), alliancePlayer)
    check("a faction lookup error leaves the bar unchanged",
        boomOk and boomResult == false and watched == beforeMissing)
    C_Reputation.GetFactionDataByID = function(factionId)
        return listed[factionId]
    end

    local beforeHorde = watched
    local callsBeforeHorde = setCalls
    check("brotherhood stays off the bar for Horde",
        not JustLevelReps.ShowGuideBar(JustLevelGuides.ById("brotherhood-of-the-horse"), hordePlayer)
        and watched == beforeHorde and setCalls == callsBeforeHorde)
    check("brotherhood can take the bar for Alliance",
        JustLevelReps.ShowGuideBar(JustLevelGuides.ById("brotherhood-of-the-horse"), alliancePlayer) and watched == 2826)

    JustLevelReps.ShowGuideBar(JustLevelGuides.ById("timbermaw-hold"), alliancePlayer)
    watched = 749
    check("the player can still change the bar after a reputation guide",
        watched == 749 and setCalls > 0)

    C_Reputation = previousRep
    StatusTrackingBarManager = previousBars
end

do
    local mainFile = io.open("JustLevel.lua", "r")
    local mainText = mainFile:read("*a")
    mainFile:close()
    local setGuideBody = mainText:match("local function setGuide%(id, force, quiet%)(.-)\nend\n\n%-%- Each slash word")
    local earlyAt = setGuideBody and setGuideBody:find(
        "if not force and appliedGuide == id and JustLevelDB and JustLevelDB.guide == id then",
        1,
        true
    )
    local barAt = setGuideBody and setGuideBody:find("JustLevelReps.ShowGuideBar(JustLevelGuides.ById(id))", 1, true)
    local refreshAt = setGuideBody and setGuideBody:find("JustLevel.Refresh(true, true)", 1, true)
    check("guide open sets the reputation experience bar after the route refresh",
        earlyAt and barAt and refreshAt and earlyAt < refreshAt and refreshAt < barAt)
    check("reselecting the open guide returns before the bar changes",
        earlyAt and barAt and earlyAt < barAt)
end

-- Slash open goes through setGuide, including a switch and leaving the guide.
do
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    local previousTimer = C_Timer
    local previousDb = JustLevelDB
    local previousRep = C_Reputation
    local previousFaction = UnitFactionGroup
    local previousClass = UnitClass
    local previousChat = DEFAULT_CHAT_FRAME
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    JustLevelPath = JustLevelPath or {}
    JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
    C_Timer = { After = function() end }
    DEFAULT_CHAT_FRAME = { AddMessage = function() end }
    if not JustLevel or not JustLevel.Slash then
        dofile("JustLevel.lua")
    end
    JustLevelDB = { guide = "dynamic", tabs = { "dynamic" }, enabled = true }
    UnitFactionGroup = function()
        return "Alliance"
    end
    UnitClass = function()
        return "Warrior", "WARRIOR"
    end
    local watched = 111
    local listed = {
        [576] = { factionID = 576, name = "Timbermaw Hold" },
        [529] = { factionID = 529, name = "Argent Dawn" },
    }
    local setCalls = 0
    C_Reputation = {
        GetFactionDataByID = function(factionId)
            return listed[factionId]
        end,
        SetWatchedFactionByID = function(factionId)
            setCalls = setCalls + 1
            watched = factionId
        end,
    }

    JustLevel.Slash("timbermaw")
    check("slash timbermaw opens the guide and shows Timbermaw Hold",
        JustLevelDB.guide == "timbermaw-hold" and watched == 576)
    JustLevel.Slash("argent")
    check("slash argent dawn switches the bar to Argent Dawn",
        JustLevelDB.guide == "argent-dawn" and watched == 529)
    watched = 749
    JustLevel.Slash("deadmines")
    check("opening a dungeon after a reputation guide leaves the bar",
        JustLevelDB.guide == "deadmines" and watched == 749)
    JustLevel.Slash("timbermaw")
    check("opening timbermaw again shows Timbermaw Hold",
        JustLevelDB.guide == "timbermaw-hold" and watched == 576)
    watched = 749
    local callsAfterChange = setCalls
    JustLevel.Slash("timbermaw")
    check("reselecting the open timbermaw guide keeps the player's bar",
        watched == 749 and setCalls == callsAfterChange)

    listed[576] = nil
    JustLevelDB.guide = "dynamic"
    JustLevel.Slash("timbermaw")
    check("opening timbermaw with a missing faction leaves the bar",
        JustLevelDB.guide == "timbermaw-hold" and watched == 749)

    C_Reputation = previousRep
    C_Timer = previousTimer
    JustLevelDB = previousDb
    UnitFactionGroup = previousFaction
    UnitClass = previousClass
    DEFAULT_CHAT_FRAME = previousChat
    CreateFrame = previousFrame
    SlashCmdList = previousSlash
end
