-- Transmog guides.

do
    local names = {}
    for name in toc:gmatch("Transmogs/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local attuneAt = toc:find("JustLevelAttune.lua", 1, true)
    local fileAt = toc:find("Transmogs/SpectralMagistersCommission.lua", 1, true)
    local quelAt = toc:find("Transmogs/QuelShalla.lua", 1, true)
    local guide = JustLevelGuides.ById("spectral-magisters-commission")
    check("toc loads the Transmogs folder after the attune helpers",
        #names == 2 and names[1] == "SpectralMagistersCommission.lua"
        and names[2] == "QuelShalla.lua"
        and attuneAt and fileAt and quelAt and attuneAt < fileAt and fileAt < quelAt)
    check("spectral commission is a Transmogs card",
        guide.id == "spectral-magisters-commission"
        and guide.group == "Transmogs"
        and not guide.attune
        and guide.item == 272180
        and guide.itemFinishes
        and guide.icon == "Interface\\Icons\\INV_Sword_41"
        and guide.level == 35)
    check("a transmog card names Transmogs",
        JustLevelUI.GuideSection(guide) == "Transmogs")
    check("slash finds the ghost katana",
        JustLevelGuides.Find("ghost katana").id == "spectral-magisters-commission"
        and JustLevelGuides.Find("spectral magister's commission").id == "spectral-magisters-commission")
end

local human = { class = "WARRIOR", race = "Human", faction = "Alliance" }
local chain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {}, {}, {})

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

check("the ghost katana starts at the western pylon",
    chain[1] and chain[1].questId == 92914 and chain[1].kind == "pickup"
    and chain[1].map == 2652 and math.abs(chain[1].x - 0.437) < 0.001)

check("the skipped pylon chain stays on the card", (function()
    local guide = JustLevelGuides.ById("spectral-magisters-commission")
    local want = { 92914, 96010, 96018, 93016, 93394, 93450, 93546, 96060 }
    if not guide or #guide.quests ~= #want then
        return false
    end
    for i = 1, #want do
        if guide.quests[i].id ~= want[i] then
            return false
        end
    end
    return hasQuest(chain, 92914) and not hasQuest(chain, 96010) and not hasQuest(chain, 96060)
end)())

local fragmentsChain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, { [92914] = true }, {}, {})
local fragments = stepText(fragmentsChain, 96010)
check("fragments send the player to Desolace",
    fragments:find("Pylon Fragment", 1, true) and fragments:find("Pylon Shard", 1, true)
    and (function()
        for i = 1, #fragmentsChain do
            if fragmentsChain[i].questId == 96010 and fragmentsChain[i].kind ~= "pickup" and fragmentsChain[i].kind ~= "turnin" then
                if fragmentsChain[i].map ~= 1443 then
                    return false
                end
            end
        end
        return hasQuest(fragmentsChain, 96010) and not hasQuest(fragmentsChain, 96018)
    end)())

local powerChain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {
    [92914] = true, [96010] = true,
}, {}, {})
local power = stepText(powerChain, 96018)
check("powering the pylons names the sieve, crystals, and both repairs",
    power:find("Mana Sieve", 1, true)
    and power:find("4 Coalesced Mana Crystals", 1, true)
    and power:find("Pile of Pylon Parts", 1, true))

local deathChain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {
    [92914] = true, [96010] = true, [96018] = true, [93016] = true, [93394] = true,
}, {}, {})
local death = stepText(deathChain, 93450)
check("phantasmal problems loots the sword, jumps, and releases",
    death:find("Unfinished Masterwork Sword", 1, true)
    and death:find("jump down", 1, true)
    and death:find("Release Spirit", 1, true)
    and death:find("Phantasmal Blade", 1, true))

local oreChain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {
    [92914] = true, [96010] = true, [96018] = true, [93016] = true, [93394] = true, [93450] = true,
}, {}, {})
local ore = stepText(oreChain, 93546)
check("spectral iron ore gives the pickaxe and asks for 10 ore",
    ore:find("Vindael's Spectral Pickaxe", 1, true)
    and ore:find("10 Spectral Iron Ore", 1, true)
    and ore:find("Miners can track Spectral Iron Ore", 1, true))

local temperChain = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {
    [92914] = true, [96010] = true, [96018] = true, [93016] = true,
    [93394] = true, [93450] = true, [93546] = true,
}, {}, {})
local temper = stepText(temperChain, 96060)
check("tempered expectations uses the blade and names the sword reward",
    temper:find("Phantasmal Blade", 1, true)
    and temper:find("Spectral Magister's Commission", 1, true)
    and temper:find("Phantasmal Shiv", 1, true)
    and temper:find("Greatsword of Great Pasts", 1, true))

local pickup
for i = 1, #chain do
    if chain[i].questId == 92914 and chain[i].kind == "pickup" then
        pickup = chain[i]
        break
    end
end
check("the opening step stays a pickup the player can accept",
    pickup and pickup.kind == "pickup")

local afterTemple = JustLevelGuides.ClassChain("spectral-magisters-commission", human, {
    [92914] = true, [96010] = true, [96018] = true, [93016] = true, [93394] = true,
}, {}, {})
check("meeting the magister leads to Vindael",
    afterTemple[1] and afterTemple[1].questId == 93450 and afterTemple[1].kind == "pickup")

local finished = {
    [92914] = true, [96010] = true, [96018] = true, [93016] = true,
    [93394] = true, [93450] = true, [93546] = true, [96060] = true,
}
check("turning in tempered expectations finishes the chain",
    #JustLevelGuides.ClassChain("spectral-magisters-commission", human, finished, {}, {}) == 0
    and JustLevelGuides.IsFinished(JustLevelGuides.ById("spectral-magisters-commission"), human, finished))

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 272180 and 1 or 0
    end
    check("owning Spectral Magister's Commission finishes the card",
        JustLevelGuides.IsFinished(JustLevelGuides.ById("spectral-magisters-commission"), human, {}))
    GetItemCount = saved
end

local openRows = JustLevelGuides.Query("", human, {})
local sawHeader, sawGuide = false, false
for i = 1, #openRows do
    local row = openRows[i]
    if row.kind == "header" and row.text == "Transmogs" then
        sawHeader = true
    end
    if row.guide and row.guide.id == "spectral-magisters-commission" then
        sawGuide = true
    end
end
check("the guide list shows Transmogs and the ghost katana", sawHeader and sawGuide)

local searchRows = JustLevelGuides.Query("ghost katana", human, {})
local foundSearch = false
for i = 1, #searchRows do
    if searchRows[i].guide and searchRows[i].guide.id == "spectral-magisters-commission" then
        foundSearch = true
    end
end
check("search finds the ghost katana under Transmogs",
    foundSearch and searchRows[1] and searchRows[1].text == "Transmogs")

do
    local quel = JustLevelGuides.ById("quel-shalla")
    check("quel'shalla is a Transmogs card",
        quel.id == "quel-shalla"
        and quel.group == "Transmogs"
        and not quel.attune
        and quel.item == 276786
        and quel.itemFinishes
        and quel.icon == "Interface\\Icons\\INV_Sword_1H_RaidBarrowC60_D_01"
        and quel.level == 60)
    check("slash finds quel'shalla and the darkened glaive",
        JustLevelGuides.Find("quel'shalla").id == "quel-shalla"
        and JustLevelGuides.Find("darkened glaive").id == "quel-shalla"
        and JustLevelGuides.Find("umbrinoth").id == "quel-shalla"
        and JustLevelGuides.Find("glaive").id == "quel-shalla"
        and JustLevelGuides.Find("maiev").id == "quel-shalla"
        and JustLevelGuides.Find("transmog").id == "quel-shalla")
end

local quelChain = JustLevelGuides.ClassChain("quel-shalla", human, {}, {}, {})

check("quel'shalla starts at the barrow deeps door",
    quelChain[1] and quelChain[1].questId == -269027
    and quelChain[1].kind ~= "pickup" and quelChain[1].kind ~= "turnin"
    and quelChain[1].map == 2482 and math.abs(quelChain[1].x - 0.701) < 0.001)

local function syntheticQuestLines(list, id)
    for i = 1, #list do
        local step = list[i]
        local detail = tostring(step.detail or "")
        if step.questId == id and (detail:find("Accept it from", 1, true) or detail:find("Turn it in to", 1, true)) then
            return true
        end
    end
    return false
end

local maerionChain = JustLevelGuides.ClassChain("quel-shalla", human, { [-269027] = true }, {}, {})
local lydrosChain = JustLevelGuides.ClassChain("quel-shalla", human, {
    [-269027] = true, [-267097] = true,
}, {}, {})
check("the glaive loot steps do not ask the player to accept or turn in a quest",
    not syntheticQuestLines(quelChain, -269027)
    and not syntheticQuestLines(maerionChain, -267097))

local lydrosPickup
for i = 1, #lydrosChain do
    if lydrosChain[i].questId == 97269 and lydrosChain[i].kind == "pickup" then
        lydrosPickup = lydrosChain[i]
        break
    end
end
check("the darkened glaive quest still starts with an accept",
    lydrosPickup and lydrosPickup.detail == "Accept it from Lorekeeper Lydros")

check("the darkened glaive chain stays on the card", (function()
    local quel = JustLevelGuides.ById("quel-shalla")
    local want = { -269027, -267097, 97269, 96769, 97272, 97273 }
    if not quel or #quel.quests ~= #want then
        return false
    end
    for i = 1, #want do
        if quel.quests[i].id ~= want[i] then
            return false
        end
    end
    return hasQuest(quelChain, -269027) and not hasQuest(quelChain, -267097)
        and not hasQuest(quelChain, 97269) and hasQuest(maerionChain, -267097)
        and not hasQuest(maerionChain, 97269)
end)())

local loot = stepText(quelChain, -269027)
check("the loot step names sonya, the cache, and the brooch",
    loot:find("Sonya Darkhallow", 1, true)
    and loot:find("Cache of the Warden", 1, true)
    and loot:find("Brooch of the Wardens", 1, true)
    and loot:find("Do not disenchant", 1, true)
    and loot:find("Sonya's Darkened Glaive", 1, true))

do
    local entries = 0
    for i = 1, #quelChain do
        if JustLevelGuides.IsInstanceEntry(quelChain[i]) then
            entries = entries + 1
        end
    end
    local _, total = JustLevelGuides.CountChainProgress("quel-shalla", human, {}, {}, {})
    local door = JustLevelGuides.ById("quel-shalla").quests[1].objectives[3]
    door.instanceEntry = nil
    local _, counted = JustLevelGuides.CountChainProgress("quel-shalla", human, {}, {}, {})
    door.instanceEntry = true
    check("quel'shalla shows the Winterspring entrance without counting it",
        entries == 1 and total == counted - 1)
end

local maerion = stepText(maerionChain, -267097)
check("maerion wants the glaive equipped at dae'gun",
    maerion:find("Equip Sonya's Darkened Glaive", 1, true)
    and maerion:find("Maerion Thaelemaches", 1, true)
    and maerion:find("63.3, 25.9", 1, true)
    and maerion:find("Dae'gun", 1, true))

local lydros = stepText(lydrosChain, 97269)
check("lydros inspects the glaive and names quel'shalla",
    lydros:find("Lorekeeper Lydros", 1, true)
    and lydros:find("Lydros' Inspection", 1, true)
    and lydros:find("10 seconds", 1, true)
    and lydros:find("Quel'Shalla", 1, true)
    and lydros:find("Dire Maul", 1, true))

local backChain = JustLevelGuides.ClassChain("quel-shalla", human, { [97269] = true }, {}, {})
local back = stepText(backChain, 96769)
check("lydros sends the player back to maerion",
    back:find("Maerion Thaelemaches", 1, true)
    and back:find("63.3, 25.9", 1, true))

local storyChain = JustLevelGuides.ClassChain("quel-shalla", human, {
    [97269] = true, [96769] = true,
}, {}, {})
local story = stepText(storyChain, 97272)
check("maerion sends the player after the pit lord",
    story:find("Pit Lord", 1, true)
    and story:find("Barrow Deeps", 1, true))

local raidChain = JustLevelGuides.ClassChain("quel-shalla", human, {
    [97269] = true, [96769] = true, [97272] = true,
}, {}, {})
local raid = stepText(raidChain, 97273)
check("umbrinoth needs a resurrection, the equipped glaive, and pit lord siphoned",
    raid:find("Resurrection", 1, true)
    and raid:find("Umbrinoth", 1, true)
    and raid:find("Sonya's Darkened Glaive", 1, true)
    and raid:find("Quel'Shalla Hungers", 1, true)
    and raid:find("Pit Lord Siphoned", 1, true)
    and raid:find("Fel Imps", 1, true)
    and raid:find("Infernals", 1, true)
    and raid:find("Quel'Shalla, the Perfect Darkness", 1, true))

local afterLydros = JustLevelGuides.ClassChain("quel-shalla", human, {
    [97269] = true,
}, {}, {})
check("after lydros the chain returns to maerion",
    afterLydros[1] and afterLydros[1].questId == 96769
    and not hasQuest(afterLydros, -269027) and not hasQuest(afterLydros, -267097))

local quelFinished = {
    [97269] = true, [96769] = true, [97272] = true, [97273] = true,
}
check("turning in the raid darkened glaive finishes the chain",
    #JustLevelGuides.ClassChain("quel-shalla", human, quelFinished, {}, {}) == 0
    and JustLevelGuides.IsFinished(JustLevelGuides.ById("quel-shalla"), human, quelFinished))

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 276786 and 1 or 0
    end
    check("owning Quel'Shalla, the Perfect Darkness finishes the card",
        JustLevelGuides.IsFinished(JustLevelGuides.ById("quel-shalla"), human, {}))
    GetItemCount = saved
end

local quelOpen = JustLevelGuides.Query("", human, {})
local sawQuelHeader, sawQuelGuide = false, false
for i = 1, #quelOpen do
    local row = quelOpen[i]
    if row.kind == "header" and row.text == "Transmogs" then
        sawQuelHeader = true
    end
    if row.guide and row.guide.id == "quel-shalla" then
        sawQuelGuide = true
    end
end
check("the guide list shows Transmogs and quel'shalla", sawQuelHeader and sawQuelGuide)

local quelSearch = JustLevelGuides.Query("quel'shalla", human, {})
local foundQuel = false
for i = 1, #quelSearch do
    if quelSearch[i].guide and quelSearch[i].guide.id == "quel-shalla" then
        foundQuel = true
    end
end
check("search finds quel'shalla under Transmogs",
    foundQuel and quelSearch[1] and quelSearch[1].text == "Transmogs")

local transmogSearch = JustLevelGuides.Query("transmog", human, {})
local foundGlaiveSearch, foundKatanaSearch = false, false
for i = 1, #transmogSearch do
    local id = transmogSearch[i].guide and transmogSearch[i].guide.id
    if id == "quel-shalla" then
        foundGlaiveSearch = true
    end
    if id == "spectral-magisters-commission" then
        foundKatanaSearch = true
    end
end
check("search transmog finds both transmog guides",
    foundGlaiveSearch and foundKatanaSearch)
