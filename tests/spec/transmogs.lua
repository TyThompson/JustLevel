-- Transmog guides.

do
    local names = {}
    for name in toc:gmatch("Transmogs/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local attuneAt = toc:find("JustLevelAttune.lua", 1, true)
    local fileAt = toc:find("Transmogs/SpectralMagistersCommission.lua", 1, true)
    local guide = JustLevelGuides.ById("spectral-magisters-commission")
    check("toc loads the Transmogs folder after the attune helpers",
        #names == 1 and names[1] == "SpectralMagistersCommission.lua"
        and attuneAt and fileAt and attuneAt < fileAt)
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

check("the skipped pylon chain is on the guide",
    hasQuest(chain, 92914) and hasQuest(chain, 96010) and hasQuest(chain, 96018)
    and hasQuest(chain, 93016) and hasQuest(chain, 93394)
    and hasQuest(chain, 93450) and hasQuest(chain, 93546) and hasQuest(chain, 96060))

local fragments = stepText(chain, 96010)
check("fragments send the player to Desolace",
    fragments:find("Pylon Fragment", 1, true) and fragments:find("Pylon Shard", 1, true)
    and (function()
        for i = 1, #chain do
            if chain[i].questId == 96010 and chain[i].kind ~= "pickup" and chain[i].kind ~= "turnin" then
                if chain[i].map ~= 1443 then
                    return false
                end
            end
        end
        return true
    end)())

local power = stepText(chain, 96018)
check("powering the pylons names the sieve, crystals, and both repairs",
    power:find("Mana Sieve", 1, true)
    and power:find("4 Coalesced Mana Crystals", 1, true)
    and power:find("Pile of Pylon Parts", 1, true))

local death = stepText(chain, 93450)
check("phantasmal problems loots the sword, jumps, and releases",
    death:find("Unfinished Masterwork Sword", 1, true)
    and death:find("jump down", 1, true)
    and death:find("Release Spirit", 1, true)
    and death:find("Phantasmal Blade", 1, true))

local ore = stepText(chain, 93546)
check("spectral iron ore gives the pickaxe and asks for 10 ore",
    ore:find("Vindael's Spectral Pickaxe", 1, true)
    and ore:find("10 Spectral Iron Ore", 1, true)
    and ore:find("Miners can track Spectral Iron Ore", 1, true))

local temper = stepText(chain, 96060)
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
