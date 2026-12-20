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
check("slash finds nightclaw", JustLevelGuides.Find("nightclaw").id == "nightclaw-druids")
check("slash finds hydraxian", JustLevelGuides.Find("hydraxian").id == "hydraxian-waterlords")
check("slash finds argent dawn", JustLevelGuides.Find("argent dawn").id == "argent-dawn")
check("a reputation card names Reputations",
    JustLevelUI.GuideSection(JustLevelGuides.ById("timbermaw-hold")) == "Reputations")
