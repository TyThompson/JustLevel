-- Legendary guides.

do
    local names = {}
    for name in toc:gmatch("Legendary/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local transmogAt = toc:find("Transmogs/SpectralMagistersCommission.lua", 1, true)
    local fileAt = toc:find("Legendary/TaldramirTheWhisperingWood.lua", 1, true)
    local guide = JustLevelGuides.ById("taldramir")
    check("toc loads the Legendary folder after Transmogs",
        #names == 1 and names[1] == "TaldramirTheWhisperingWood.lua"
        and transmogAt and fileAt and transmogAt < fileAt)
    check("taldramir is a Legendary card",
        guide.id == "taldramir"
        and guide.group == "Legendary"
        and not guide.attune
        and guide.item == 266153
        and guide.itemFinishes
        and guide.icon == "Interface\\Icons\\INV_Staff_16"
        and guide.level == 60)
    check("a legendary card names Legendary",
        JustLevelUI.GuideSection(guide) == "Legendary")
    check("slash finds the whispering wood",
        JustLevelGuides.Find("taldramir").id == "taldramir"
        and JustLevelGuides.Find("whispering wood").id == "taldramir"
        and JustLevelGuides.Find("legendary staff").id == "taldramir")
end

local priest = { class = "PRIEST", race = "Human", faction = "Alliance" }
local druid = { class = "DRUID", race = "NightElf", faction = "Alliance" }
local shaman = { class = "SHAMAN", race = "Orc", faction = "Horde" }
local warrior = { class = "WARRIOR", race = "Human", faction = "Alliance" }
local paladin = { class = "PALADIN", race = "Human", faction = "Alliance" }
local guide = JustLevelGuides.ById("taldramir")

check("druid, priest, and shaman can see taldramir",
    JustLevelGuides.Matches(guide, priest)
    and JustLevelGuides.Matches(guide, druid)
    and JustLevelGuides.Matches(guide, shaman))
check("warrior and paladin cannot see taldramir",
    not JustLevelGuides.Matches(guide, warrior)
    and not JustLevelGuides.Matches(guide, paladin))

local chain = JustLevelGuides.ClassChain("taldramir", priest, {}, {}, {})

local function hasQuest(list, id)
    for i = 1, #list do
        if list[i].questId == id then
            return true
        end
    end
    return false
end

local function stepText(list, id)
    local bits = {}
    for i = 1, #list do
        local step = list[i]
        if step.questId == id then
            bits[#bits + 1] = tostring(step.title or "")
            bits[#bits + 1] = tostring(step.detail or "")
            bits[#bits + 1] = tostring(step.where or "")
        end
    end
    return table.concat(bits, "\n")
end

check("the legendary staff starts at Hyjal Summit",
    chain[1] and chain[1].questId == -266151
    and chain[1].map == 2482 and math.abs(chain[1].x - 0.896) < 0.001)

check("the confirmed chain stays on the card", (function()
    local want = {
        -266151, 94859, 94862, 94874, 95073, 94916, 94922, 95013, 95249,
        100246, 94915, 95057, -266153,
    }
    local seen = {}
    for i = 1, #guide.quests do
        seen[guide.quests[i].id] = true
    end
    for i = 1, #want do
        if not seen[want[i]] then
            return false
        end
    end
    return hasQuest(chain, -266151) and not hasQuest(chain, 94859) and not hasQuest(chain, -266153)
end)())
check("alliance does not list the Horde letter quests",
    not hasQuest(chain, 95256) and not hasQuest(chain, 95323))

local function taldramirDone(extra)
    local done = {
        [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
        [95073] = true, [94916] = true, [94922] = true, [95013] = true,
        [95249] = true, [100246] = true, [94915] = true, [95057] = true,
    }
    if extra then
        for id, value in pairs(extra) do
            done[id] = value
        end
    end
    return done
end

local raid = stepText(chain, -266151)
check("the raid step names Nythus and the twisted bough",
    raid:find("Nythus the Dreambound", 1, true)
    and raid:find("Twisted Bough of the World Tree", 1, true)
    and raid:find("equip", 1, true))
check("the raid drop does not ask to accept or turn in a quest",
    not raid:find("Accept it from", 1, true)
    and not raid:find("Turn it in to", 1, true))

local seedChain = JustLevelGuides.ClassChain("taldramir", priest, { [-266151] = true }, {}, {})
local seed = stepText(seedChain, 94859)
check("saturated power dives for the seed under Nordrassil",
    seed:find("Seed of the World Tree", 1, true)
    and seed:find("74.4, 36.4", 1, true)
    and seed:find("Well of Eternity", 1, true)
    and (function()
        for i = 1, #seedChain do
            if seedChain[i].questId == 94859 and seedChain[i].kind ~= "pickup" and seedChain[i].kind ~= "turnin" then
                if seedChain[i].map ~= 2482 or math.abs(seedChain[i].x - 0.744) > 0.001 then
                    return false
                end
            end
        end
        return hasQuest(seedChain, 94859) and not hasQuest(seedChain, 94862)
    end)())

local communeChain = JustLevelGuides.ClassChain("taldramir", priest, {
    [-266151] = true, [94859] = true, [94862] = true,
}, {}, {})
local commune = stepText(communeChain, 94874)
check("communing with dreamers uses Commune on slumbering druids",
    commune:find("Commune", 1, true)
    and commune:find("Slumbering Druid", 1, true)
    and commune:find("Stormrage Barrow Den", 1, true))

local thiefChain = JustLevelGuides.ClassChain("taldramir", priest, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
    [95073] = true, [94916] = true, [94922] = true,
}, {}, {})
local thief = stepText(thiefChain, 95013)
check("the book thief names the spores and the stolen book",
    thief:find("Wisp Rituals and You", 1, true)
    and thief:find("green is poison", 1, true)
    and thief:find("orange is disease", 1, true)
    and thief:find("purple is curse", 1, true))

local dealChain = JustLevelGuides.ClassChain("taldramir", priest, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
    [95073] = true, [94916] = true, [94922] = true, [95013] = true,
}, {}, {})
local deal = stepText(dealChain, 95249)
check("alliance make a deal goes to Redridge",
    deal:find("Elaren's Ritual Notes", 1, true)
    and deal:find("Azeroth Commerce Authority", 1, true)
    and (function()
        for i = 1, #dealChain do
            if dealChain[i].questId == 95249 and dealChain[i].kind ~= "pickup" then
                if dealChain[i].map ~= 1433 then
                    return false
                end
            end
        end
        return hasQuest(dealChain, 95249)
    end)())

local hordeDealChain = JustLevelGuides.ClassChain("taldramir", shaman, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
    [95073] = true, [94916] = true, [94922] = true, [95013] = true,
}, {}, {})
local hordeDeal = stepText(hordeDealChain, 95249)
check("horde make a deal goes to Jornah in the Barrens",
    hordeDeal:find("Jornah", 1, true)
    and hordeDeal:find("Durotar Supply and Logistics", 1, true)
    and (function()
        for i = 1, #hordeDealChain do
            if hordeDealChain[i].questId == 95249 and hordeDealChain[i].kind ~= "pickup" then
                if hordeDealChain[i].map ~= 1413 then
                    return false
                end
            end
        end
        return hasQuest(hordeDealChain, 95249)
    end)())
local hordeLetters = JustLevelGuides.ClassChain("taldramir", shaman, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
    [95073] = true, [94916] = true, [94922] = true, [95013] = true, [95249] = true,
}, {}, {})
check("horde letter quests name the Barrens crafters",
    hasQuest(hordeLetters, 100246) and hasQuest(hordeLetters, 95256) and hasQuest(hordeLetters, 95257)
    and hasQuest(hordeLetters, 95258) and hasQuest(hordeLetters, 95310) and hasQuest(hordeLetters, 95311)
    and hasQuest(hordeLetters, 95323)
    and stepText(hordeLetters, 95256):find("Apothecary Durelle", 1, true)
    and stepText(hordeLetters, 95256):find("Major Mana Potion", 1, true)
    and stepText(hordeLetters, 95323):find("Jim'bek", 1, true)
    and not hasQuest(hordeLetters, -268605))
local allianceLetters = JustLevelGuides.ClassChain("taldramir", priest, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true,
    [95073] = true, [94916] = true, [94922] = true, [95013] = true, [95249] = true,
}, {}, {})
check("alliance letter steps name the Redridge crafters",
    stepText(allianceLetters, -268605):find("Nina Surefire", 1, true)
    and stepText(allianceLetters, -268605):find("Check the quest log", 1, true)
    and stepText(allianceLetters, 100246):find("Elaren Stargrove", 1, true)
    and not stepText(allianceLetters, 100246):find("Accept it from", 1, true))

local leavesChain = JustLevelGuides.ClassChain("taldramir", priest, {
    [-266151] = true, [94859] = true, [94862] = true, [94874] = true, [95073] = true,
}, {}, {})
local leaves = stepText(leavesChain, 94915)
check("undying leaves asks for 25 from Hyjal Summit",
    leaves:find("25 Undying Leaf", 1, true)
    and leaves:find("Hyjal Summit", 1, true))

local vesselsChain = JustLevelGuides.ClassChain("taldramir", priest, taldramirDone({ [95057] = false }), {}, {})
local vessels = stepText(vesselsChain, 95057)
check("necessary preparations names the six vessels and the staff cleanse",
    vessels:find("Blessed Moonwell Water", 1, true)
    and vessels:find("Dark Iron Brazier", 1, true)
    and vessels:find("Wisplight Lantern", 1, true)
    and vessels:find("Moongazer's Lens", 1, true)
    and vessels:find("Drums of Glory", 1, true)
    and vessels:find("Shroud of Stars", 1, true)
    and vessels:find("Bough of the World Tree", 1, true)
    and vessels:find("Alchemy 300", 1, true))

local endingChain = JustLevelGuides.ClassChain("taldramir", priest, taldramirDone(), {}, {})
local ending = stepText(endingChain, -266153)
check("the last step marks Archimonde and the Wild King unconfirmed",
    ending:find("Unconfirmed WIP", 1, true)
    and ending:find("Archimonde's Fall", 1, true)
    and ending:find("The Wild King", 1, true))

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 266151 and 1 or 0
    end
    local afterStaff = JustLevelGuides.ClassChain("taldramir", priest, {}, {}, {})
    check("owning the twisted bough skips the raid loot step",
        afterStaff[1] and afterStaff[1].questId == 94859)
    GetItemCount = saved
end

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return (id == 266217 or id == 267307 or id == 267309 or id == 266436) and 1 or 0
    end
    local logged = { [94859] = true, [95013] = true, [95249] = true, [94915] = true }
    local held = JustLevelGuides.ClassChain("taldramir", priest, {}, logged, {})
    check("holding a collect item keeps the turn-in",
        hasQuest(held, 94859) and stepText(held, 94859):find("Turn it in to Noruu", 1, true)
        and hasQuest(held, 95013) and stepText(held, 95013):find("Turn it in to Elaren Stargrove", 1, true)
        and hasQuest(held, 95249) and stepText(held, 95249):find("Turn it in to Azeroth Commerce Authority", 1, true)
        and hasQuest(held, 94915) and stepText(held, 94915):find("Turn it in to Zavirax", 1, true))
    GetItemCount = saved
end

local finished = {
    [94859] = true, [94862] = true, [94874] = true, [95073] = true,
    [94916] = true, [94922] = true, [95013] = true, [95249] = true,
    [100246] = true, [94915] = true, [95057] = true,
}
check("confirmed quests do not finish the card without the staff",
    not JustLevelGuides.IsFinished(guide, priest, finished)
    and hasQuest(JustLevelGuides.ClassChain("taldramir", priest, finished, {}, {}), -266153))

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 266153 and 1 or 0
    end
    check("owning Taldramir, the Whispering Wood finishes the card",
        JustLevelGuides.IsFinished(guide, priest, {}))
    GetItemCount = saved
end

local openRows = JustLevelGuides.Query("", priest, {})
local sawHeader, sawGuide = false, false
for i = 1, #openRows do
    local row = openRows[i]
    if row.kind == "header" and row.text == "Legendary" then
        sawHeader = true
    end
    if row.guide and row.guide.id == "taldramir" then
        sawGuide = true
    end
end
check("the guide list shows Legendary and the whispering wood", sawHeader and sawGuide)

local warriorRows = JustLevelGuides.Query("", warrior, {})
local warriorSaw = false
for i = 1, #warriorRows do
    if warriorRows[i].guide and warriorRows[i].guide.id == "taldramir" then
        warriorSaw = true
    end
end
check("a warrior does not see the legendary staff card", not warriorSaw)

local searchRows = JustLevelGuides.Query("whispering wood", priest, {})
local foundSearch = false
for i = 1, #searchRows do
    if searchRows[i].guide and searchRows[i].guide.id == "taldramir" then
        foundSearch = true
    end
end
check("search finds the whispering wood under Legendary",
    foundSearch and searchRows[1] and searchRows[1].text == "Legendary")
