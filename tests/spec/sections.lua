-- Guide sections, skips, quest menus, themes, gossip, and instance pickups.

check("a quest zone can belong to the dungeon", JustLevelGuides.Owns(rfc, 2437, nil))
check("another zone does not", not JustLevelGuides.Owns(rfc, 40, nil))
check("a parent zone counts", JustLevelGuides.Owns(rfc, 99999, 2437))

local function sectionIds(player, done, group, text)
    local rows = JustLevelGuides.Query(text or "", player, done)
    local list = {}
    local on = false
    local depth
    for i = 1, #rows do
        local row = rows[i]
        if row.kind == "header" then
            if row.text == group then
                on = true
                depth = row.depth or 0
            elseif on and (row.depth or 0) <= depth then
                on = false
            end
        elseif on and row.guide then
            list[#list + 1] = row.guide.id
        end
    end
    return list
end

local function countGuides(rows)
    local n = 0
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            n = n + 1
        end
    end
    return n
end

local letter = { [3100] = true }
local openRows = JustLevelGuides.Query("", human, {})
local doneRows = JustLevelGuides.Query("", human, letter)
check("a finished quest leaves its section", not hasId(sectionIds(human, letter, "Warrior"), "class-3100-1"))
check("a finished quest is listed under Completed", hasId(sectionIds(human, letter, "Completed"), "class-3100-1"))
check("finishing a quest moves the guide", countGuides(openRows) == countGuides(doneRows))

local lastHeader, completedHeaders = nil, 0
for i = 1, #doneRows do
    if doneRows[i].kind == "header" then
        lastHeader = doneRows[i].text
        if lastHeader == "Completed" then
            completedHeaders = completedHeaders + 1
        end
    end
end
check("Completed is one section at the end", completedHeaders == 1 and lastHeader == "Completed")

local function finishedChainChecks()
local partialBart = { [1639] = true, [1640] = true }
check("a partial chain stays in its section", hasId(sectionIds(human, partialBart, "Warrior"), "class-1667-all"))
check("a partial chain is not completed", not hasId(sectionIds(human, partialBart, "Completed"), "class-1667-all"))

local fullBart = { [1638] = true, [1639] = true, [1640] = true, [1665] = true, [1666] = true, [1667] = true }
check("a finished chain leaves Warrior", not hasId(sectionIds(human, fullBart, "Warrior"), "class-1667-all"))
check("a finished chain is under Completed", hasId(sectionIds(human, fullBart, "Completed"), "class-1667-all"))

do
    local savedBook, savedPlayer = C_SpellBook, IsPlayerSpell
    local calls = 0
    C_SpellBook = {
        IsSpellKnown = function(id)
            calls = calls + 1
            return id == 71
        end,
    }
    JustLevelGuides.ForgetSpells()
    check("defensive stance already known finishes the chain", JustLevelGuides.IsFinished(JustLevelGuides.ById("class-1667-all"), human, {}))
    check("a known stance leaves Warrior", not hasId(sectionIds(human, {}, "Warrior"), "class-1667-all"))
    check("a known stance is under Completed", hasId(sectionIds(human, {}, "Completed"), "class-1667-all"))
    check("an item reward stays open when spells are known", not JustLevelGuides.IsFinished(JustLevelGuides.ById("class-9093-all"), human, {}))
    check("a card with no spell stays open", not JustLevelGuides.IsFinished(JustLevelGuides.ById("class-3100-1"), human, {}))
    local first = calls
    check("the known spell is cached", JustLevelGuides.KnowsSpell(71) and calls == first)
    JustLevelGuides.ForgetSpells()
    check("forgetting the cache asks the client again", JustLevelGuides.KnowsSpell(71) and calls == first + 1)
    check("an unknown spell is cached as missing", not JustLevelGuides.KnowsSpell(2458) and calls == first + 2)
    check("the missing spell is not asked again", not JustLevelGuides.KnowsSpell(2458) and calls == first + 2)
    C_SpellBook = { IsSpellKnown = function() error("unavailable") end }
    JustLevelGuides.ForgetSpells()
    IsPlayerSpell = function(id) return id == 2458 end
    check("a failed spellbook query uses the older check", JustLevelGuides.KnowsSpell(2458))
    check("whirlwind finishes once berserker stance is known", JustLevelGuides.IsFinished(JustLevelGuides.ById("class-1792-all"), human, {}))
    C_SpellBook = savedBook
    IsPlayerSpell = savedPlayer
    JustLevelGuides.ForgetSpells()
end

local namedDone = JustLevelGuides.Query("simple letter", human, letter)
check("search finds a finished quest under Completed", namedDone[1].text == "Completed" and namedDone[2].guide.id == "class-3100-1")
check("a guide card names its section", JustLevelUI.GuideSection(JustLevelGuides.ById("class-3100-1")) == "Warrior")
check("a finished card keeps the section it came from", JustLevelUI.GuideSection(namedDone[2].guide) == "Warrior")
check("a dungeon card names its bracket", JustLevelUI.GuideSection(JustLevelGuides.ById("rfc")) == "Dungeons 1-19")
check("an extra card names Extra", JustLevelUI.GuideSection(JustLevelGuides.ById("knapsack")) == "Extra")
check("a key card names Keys", JustLevelUI.GuideSection(JustLevelGuides.ById("shadowforge")) == "Keys")
check("an attune card names Attunements", JustLevelUI.GuideSection(JustLevelGuides.ById("moltencore")) == "Attunements")
check("a missing guide has no section", JustLevelUI.GuideSection(nil) == "" and JustLevelUI.GuideSection({}) == "Guides")
check("searching the old section hides the finished quest",
    not hasId(sectionIds(human, letter, "Warrior", "warrior"), "class-3100-1")
    and not hasId(sectionIds(human, letter, "Completed", "warrior"), "class-3100-1"))

local hunter = { class = "HUNTER", race = "Orc", faction = "Horde" }
local beast = JustLevelGuides.ById("class-6081-130")
local beastDone = {}
for q = 1, #beast.quests do
    local quest = beast.quests[q]
    local id = (q == 1 and quest.ids and quest.ids[2]) or quest.id
    beastDone[id] = true
end
check("any breadcrumb id finishes that quest", hasId(sectionIds(hunter, beastDone, "Completed"), beast.id))
beastDone[beast.quests[#beast.quests].id] = nil
check("one open quest keeps the chain in its section", hasId(sectionIds(hunter, beastDone, "Hunter"), beast.id))

local knapsackDone = { [626] = true }
check("a finished bag chain leaves Extra", not hasId(sectionIds(human, knapsackDone, "Extra"), "knapsack"))
check("a finished bag chain is under Completed", hasId(sectionIds(human, knapsackDone, "Completed"), "knapsack"))
check("an unfinished sibling stays in Extra", hasId(sectionIds(human, knapsackDone, "Extra"), "sleepingbag"))

check("alliance discs finish on the alliance voucher", hasId(sectionIds(human, { [2439] = true }, "Completed"), "discs"))
check("the alliance voucher does not finish horde discs", hasId(sectionIds(orc, { [2439] = true }, "Extra"), "discs"))
check("horde discs finish on the horde voucher", hasId(sectionIds(orc, { [2440] = true }, "Completed"), "discs"))

local bagDone = {
    [79008] = true, [79192] = true, [79980] = true, [79974] = true,
    [79975] = true, [79976] = true, [80001] = true,
}
check("a finished sleeping bag leaves Extra", not hasId(sectionIds(human, bagDone, "Extra"), "sleepingbag"))
check("a finished sleeping bag is under Completed", hasId(sectionIds(human, bagDone, "Completed"), "sleepingbag"))
check("the alliance note does not finish the horde bag", hasId(sectionIds(orc, { [79008] = true }, "Extra"), "sleepingbag"))
check("the bag quest finishes the horde chain", hasId(sectionIds(orc, { [79976] = true }, "Completed"), "sleepingbag"))
bagDone[80001] = nil
check("skipping rekindle still completes the bag", hasId(sectionIds(human, bagDone, "Completed"), "sleepingbag"))
check("skipping rekindle leaves Extra", not hasId(sectionIds(human, bagDone, "Extra"), "sleepingbag"))

local coreDone = { [7487] = true }
check("either core quest finishes Molten Core", hasId(sectionIds(human, coreDone, "Completed"), "moltencore"))
check("a finished key leaves Attunements", not hasId(sectionIds(human, coreDone, "Attunements"), "moltencore"))
check("onyxia stays in Attunements", hasId(sectionIds(human, coreDone, "Attunements"), "onyxia-alliance"))

local onyxia = JustLevelGuides.ById("onyxia-alliance")
local onyxiaDone = {}
for q = 1, #onyxia.quests do
    onyxiaDone[onyxia.quests[q].id] = true
end
check("a finished onyxia chain leaves Attunements", not hasId(sectionIds(human, onyxiaDone, "Attunements"), "onyxia-alliance"))
check("a finished onyxia chain is under Completed", hasId(sectionIds(human, onyxiaDone, "Completed"), "onyxia-alliance"))
onyxiaDone[onyxia.quests[#onyxia.quests].id] = nil
check("an open onyxia quest keeps the chain in Attunements", hasId(sectionIds(human, onyxiaDone, "Attunements"), "onyxia-alliance"))

local function everyQuest()
    return true
end
check("dynamic stays in Leveling", hasId(sectionIds(human, everyQuest, "Leveling"), "dynamic"))
check("quest turn in stays in Leveling", hasId(sectionIds(human, everyQuest, "Leveling"), "turnin"))
check("quest turn in is not listed under Completed", not hasId(sectionIds(human, everyQuest, "Completed"), "turnin"))
check("open professions stay put", hasId(sectionIds(human, everyQuest, "Professions"), "prof-alchemy"))
check("a dungeon guide stays in its bracket", hasId(sectionIds(human, everyQuest, "1-19"), "rfc")
    and not hasId(sectionIds(human, everyQuest, "Completed"), "rfc"))
check("bag extras leave Extra when their quests are done",
    not hasId(sectionIds(human, everyQuest, "Extra"), "knapsack")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "sleepingbag")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "discs")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "demon")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "redbag")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "post"))
check("quest key chains leave Keys when done", not hasId(sectionIds(human, everyQuest, "Keys"), "shadowforge")
    and not hasId(sectionIds(human, everyQuest, "Keys"), "scholo-alliance")
    and not hasId(sectionIds(human, everyQuest, "Keys"), "celebras"))
check("drop keys stay until the item is held", hasId(sectionIds(human, everyQuest, "Keys"), "crescent-key")
    and hasId(sectionIds(human, everyQuest, "Keys"), "key-to-the-city")
    and hasId(sectionIds(human, everyQuest, "Keys"), "workshop-key"))
check("quest attunes leave Attunements when done",
    not hasId(sectionIds(human, everyQuest, "Attunements"), "onyxia-alliance")
    and not hasId(sectionIds(human, everyQuest, "Attunements"), "moltencore")
    and #sectionIds(human, everyQuest, "Attunements") == 0)
check("eluvitor stays in Extra until the sword is held",
    hasId(sectionIds(human, everyQuest, "Extra"), "eluvitor"))
check("a warrior does not see the Mage melee swords",
    not hasId(sectionIds(human, everyQuest, "Extra"), "coldflame-saber")
    and not hasId(sectionIds(human, everyQuest, "Extra"), "wits-edge"))
check("Linken's Sword of Mastery leaves Extra when the chain is done",
    not hasId(sectionIds(human, everyQuest, "Extra"), "linkens-sword"))
check("a warrior sees Linken's Sword of Mastery in Extra",
    hasId(sectionIds(human, {}, "Extra"), "linkens-sword"))
check("Blade of the Magram Clan leaves Extra when the chain is done",
    not hasId(sectionIds(human, everyQuest, "Extra"), "magram-blade"))
check("a warrior sees Blade of the Magram Clan in Extra",
    hasId(sectionIds(human, {}, "Extra"), "magram-blade"))
do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 284042 and 1 or 0
    end
    check("owning Eluvi'tor clears Extra", #sectionIds(human, everyQuest, "Extra") == 0)
    GetItemCount = saved
end
check("finished class quests leave Warrior", #sectionIds(human, everyQuest, "Warrior") == 0)

local mage = { class = "MAGE", race = "Human", faction = "Alliance" }
check("a mage sees the melee swords in Extra",
    hasId(sectionIds(mage, everyQuest, "Extra"), "coldflame-saber")
    and hasId(sectionIds(mage, everyQuest, "Extra"), "wits-edge"))
local function rowIndex(rows, text, id)
    for i = 1, #rows do
        local row = rows[i]
        if text and row.kind == "header" and row.text == text then
            return i
        end
        if id and row.guide and row.guide.id == id then
            return i
        end
    end
end
local function guidesInFolder(rows, path)
    local list = {}
    local depth
    for i = 1, #rows do
        local row = rows[i]
        if row.kind == "header" and row.path == path then
            depth = row.depth
        elseif depth then
            if (row.depth or 0) <= depth then
                break
            elseif row.guide then
                list[#list + 1] = row.guide.id
            end
        end
    end
    return list
end
local function idsOf(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end
local frostfireIds = {
    "class-9101-all",
    "class-9102-all",
    "class-9097-all",
    "class-9100-all",
    "class-9096-all",
    "class-9095-all",
    "class-9099-all",
    "class-9098-all",
}
local mageTier15Ids = {
    "class-8060-all",
    "class-8104-all",
    "class-8699-all",
    "class-8707-all",
    "class-8691-all",
    "class-8068-all",
    "class-8069-all",
}
local mageRows = JustLevelGuides.Query("", mage, {})
local mageHeader = rowFor(mageRows, "Mage")
local tierHeader = rowFor(mageRows, "Tier 0.5")
local zandalarHeader = rowFor(mageRows, "Tier 1.5")
local beltRow = rowFor(mageRows, nil, "class-9101-all")
local glyphRow = rowFor(mageRows, nil, "class-3104-1")
local beforeRow = rowFor(mageRows, nil, "class-9364-all")
local wrapsRow = rowFor(mageRows, nil, "class-8060-all")
local beforeIndex = rowIndex(mageRows, nil, "class-9364-all")
local tierIndex = rowIndex(mageRows, "Tier 0.5")
local zandalarIndex = rowIndex(mageRows, "Tier 1.5")
local beltIndex = rowIndex(mageRows, nil, "class-9101-all")
local lastFrost = rowIndex(mageRows, nil, "class-9098-all")
check("frostfire sits in Tier 0.5 under Mage",
    mageHeader and mageHeader.depth == 0 and mageHeader.path == "Mage" and mageHeader.open
    and tierHeader and tierHeader.depth == 1 and tierHeader.path == "Mage/Tier 0.5" and tierHeader.open
    and beltRow and beltRow.depth == 2
    and glyphRow and glyphRow.depth == 1)
check("Tier 0.5 holds every frostfire piece", sameList(guidesInFolder(mageRows, "Mage/Tier 0.5"), frostfireIds))
check("tier folders sit above the remaining mage chains",
    beforeIndex and tierIndex and beltIndex and lastFrost and zandalarIndex
    and tierIndex < beltIndex and beltIndex <= lastFrost
    and lastFrost < zandalarIndex and zandalarIndex < beforeIndex
    and beforeRow and beforeRow.depth == 1
    and glyphRow and glyphRow.depth == 1)
check("illusionist sits in Tier 1.5 under Mage",
    zandalarHeader and zandalarHeader.depth == 1 and zandalarHeader.path == "Mage/Tier 1.5" and zandalarHeader.open
    and wrapsRow and wrapsRow.depth == 2)
check("Tier 1.5 holds every mage Zandalar and AQ20 piece", sameList(guidesInFolder(mageRows, "Mage/Tier 1.5"), mageTier15Ids))
local vaulted = rowFor(mageRows, nil, "class-8699-all")
check("vaulted secrets sits in Tier 1.5 under Mage", vaulted and vaulted.depth == 2)
local shutTier = JustLevelGuides.Query("", mage, {}, { ["Mage/Tier 0.5"] = false })
check("a closed Tier 0.5 folder hides frostfire",
    rowFor(shutTier, "Tier 0.5") and not rowFor(shutTier, "Tier 0.5").open
    and not rowFor(shutTier, nil, "class-9101-all")
    and rowFor(shutTier, nil, "class-3104-1")
    and rowFor(shutTier, nil, "class-8068-all"))
local shutZandalar = JustLevelGuides.Query("", mage, {}, { ["Mage/Tier 1.5"] = false })
check("a closed Tier 1.5 folder hides illusionist",
    rowFor(shutZandalar, "Tier 1.5") and not rowFor(shutZandalar, "Tier 1.5").open
    and not rowFor(shutZandalar, nil, "class-8060-all")
    and rowFor(shutZandalar, nil, "class-9101-all"))
local shutMage = JustLevelGuides.Query("", mage, {}, { Mage = false })
check("a closed Mage folder hides Tier 0.5",
    not rowFor(shutMage, "Tier 0.5") and not rowFor(shutMage, nil, "class-9101-all") and not rowFor(shutMage, nil, "class-3104-1"))
check("a closed Mage folder hides Tier 1.5",
    not rowFor(shutMage, "Tier 1.5") and not rowFor(shutMage, nil, "class-8060-all"))
local tierSearch = JustLevelGuides.Query("tier 0.5", mage, {})
check("searching tier 0.5 finds the frostfire pieces", sameList(idsOf(tierSearch), frostfireIds))
local foundShut = JustLevelGuides.Query("frostfire belt", mage, {}, { ["Mage/Tier 0.5"] = false })
check("a search opens Tier 0.5",
    rowFor(foundShut, "Tier 0.5") and rowFor(foundShut, "Tier 0.5").open and rowFor(foundShut, nil, "class-9101-all"))
local zandalarSearch = JustLevelGuides.Query("tier 1.5", mage, {})
check("searching tier 1.5 finds the mage Zandalar and AQ20 pieces", sameList(idsOf(zandalarSearch), mageTier15Ids))
local warriorRows = JustLevelGuides.Query("", human, {})
local warriorTier = rowFor(warriorRows, "Tier 0.5")
local warriorZandalar = rowFor(warriorRows, "Tier 1.5")
local dread = rowFor(warriorRows, nil, "class-9042-all")
local vindicator = rowFor(warriorRows, nil, "class-8058-all")
local unyielding = rowFor(warriorRows, nil, "class-8556-all")
check("dreadnaught sits in Tier 0.5 under Warrior",
    warriorTier and warriorTier.depth == 1 and warriorTier.path == "Warrior/Tier 0.5"
    and dread and dread.depth == 2)
check("vindicator sits in Tier 1.5 under Warrior",
    warriorZandalar and warriorZandalar.path == "Warrior/Tier 1.5"
    and vindicator and vindicator.depth == 2)
check("unyielding strength sits in Tier 1.5 under Warrior", unyielding and unyielding.depth == 2)
local paladin = { class = "PALADIN", race = "Human", faction = "Alliance" }
local paladinRows = JustLevelGuides.Query("", paladin, {})
local paladinTier = rowFor(paladinRows, "Tier 0.5")
local paladinZandalar = rowFor(paladinRows, "Tier 1.5")
local redemption = rowFor(paladinRows, nil, "class-9047-all")
local freethinker = rowFor(paladinRows, nil, "class-8053-all")
check("redemption sits in Tier 0.5 under Paladin",
    paladinTier and paladinTier.path == "Paladin/Tier 0.5"
    and redemption and redemption.depth == 2)
check("freethinker sits in Tier 1.5 under Paladin",
    paladinZandalar and paladinZandalar.path == "Paladin/Tier 1.5"
    and freethinker and freethinker.depth == 2)
local paladinHeaderIndex = rowIndex(paladinRows, "Paladin")
local paladinTierIndex = rowIndex(paladinRows, "Tier 0.5")
local paladinZandalarIndex = rowIndex(paladinRows, "Tier 1.5")
local paladinGuideIndex
for i = (paladinHeaderIndex or 0) + 1, #paladinRows do
    local row = paladinRows[i]
    if row.kind == "header" and (row.depth or 0) == 0 then
        break
    end
    if row.kind == "guide" and row.depth == 1 then
        paladinGuideIndex = i
        break
    end
end
check("paladin tier folders sit above the remaining cards",
    paladinHeaderIndex and paladinTierIndex and paladinZandalarIndex and paladinGuideIndex
    and paladinHeaderIndex < paladinTierIndex
    and paladinTierIndex < paladinZandalarIndex
    and paladinZandalarIndex < paladinGuideIndex)
local forsakenPaladin = { class = "PALADIN", race = "Scourge", faction = "Horde" }
local lesson = classGuides(forsakenPaladin, "a lesson in divinity")
check("forsaken paladins get a lesson in divinity", #lesson == 1 and lesson[1].id == "class-94441-16")
local lessonReward = JustLevelGuides.ById("class-94441-16")
check("a lesson in divinity teaches redemption",
    lessonReward and lessonReward.reward and lessonReward.reward.kind == "spell" and lessonReward.reward.id == 7328)
check("alliance paladins do not get a lesson in divinity", #classGuides(paladin, "a lesson in divinity") == 0)
local oldFire = classGuides(forsakenPaladin, "old fire-eye")
check("forsaken paladins get old fire-eye", #oldFire == 1 and oldFire[1].id == "class-95140-16")
local wolfsbane = JustLevelGuides.ById("class-95140-16")
check("old fire-eye rewards wolfsbane",
    wolfsbane and wolfsbane.reward and wolfsbane.reward.kind == "item" and wolfsbane.reward.id == 267369)
local korGem = classGuides(forsakenPaladin, "seeking the kor gem")
local korCard, korOnFireEye = false, false
for i = 1, #korGem do
    if korGem[i].id == "class-95042-16" then
        korCard = true
    elseif korGem[i].id == "class-95140-16" then
        korOnFireEye = true
    end
end
check("forsaken kor gem stays its own card and is also on old fire-eye", korCard and korOnFireEye)
local steed = classGuides(forsakenPaladin, "a paladin's steed")
check("forsaken paladins get a paladin's steed", #steed == 1 and steed[1].id == "class-94971-16")
local steedReward = JustLevelGuides.ById("class-94971-16")
check("a paladin's steed teaches summon warhorse",
    steedReward and steedReward.reward and steedReward.reward.kind == "spell" and steedReward.reward.id == 1279399)
check("alliance paladins do not get a paladin's steed", #classGuides(paladin, "a paladin's steed") == 0)
local forsakenCharger = classGuides(forsakenPaladin, "justice and retribution")
check("forsaken charger is one card", #forsakenCharger == 1 and forsakenCharger[1].id == "class-97185-16")
local forsakenChargerReward = JustLevelGuides.ById("class-97185-16")
check("justice and retribution teaches forsaken charger",
    forsakenChargerReward and forsakenChargerReward.reward and forsakenChargerReward.reward.kind == "spell"
        and forsakenChargerReward.reward.id == 1296534)
check("alliance paladins do not get justice and retribution", #classGuides(paladin, "justice and retribution") == 0)
local beltDone = { [9101] = true }
local beltDoneRows = JustLevelGuides.Query("", mage, beltDone)
check("a finished frostfire piece leaves Tier 0.5", not hasId(guidesInFolder(beltDoneRows, "Mage/Tier 0.5"), "class-9101-all"))
check("a finished frostfire piece is under Completed", hasId(sectionIds(mage, beltDone, "Completed"), "class-9101-all"))
check("the other frostfire pieces stay in Tier 0.5", hasId(guidesInFolder(beltDoneRows, "Mage/Tier 0.5"), "class-9095-all"))
check("finished class quests leave Mage", #sectionIds(mage, everyQuest, "Mage") == 0)
check("a finished mage list has no Tier 0.5 folder", not rowFor(JustLevelGuides.Query("", mage, everyQuest), "Tier 0.5"))

check("no completion api means a quest is open", JustLevelGuides.QuestCompleted(3100) == false)
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 3100 end }
check("the quest log moves a finished quest", hasId(sectionIds(human, nil, "Completed"), "class-3100-1"))
check("the quest log hides it from Warrior", not hasId(sectionIds(human, nil, "Warrior"), "class-3100-1"))
C_QuestLog = { IsQuestFlaggedCompleted = function() error("unavailable") end }
check("a failed completion query leaves the quest open", JustLevelGuides.QuestCompleted(3100) == false)
C_QuestLog = nil
function IsQuestFlaggedCompleted(id)
    return id == 626
end
check("the global completion query finishes the knapsack", hasId(sectionIds(human, nil, "Completed"), "knapsack"))
check("the global query hides the knapsack from Extra", not hasId(sectionIds(human, nil, "Extra"), "knapsack"))
IsQuestFlaggedCompleted = nil

local skipped = JustLevelGuides.ById(JustLevelGuides.NextClass(human, letter))
check("the next class chain skips a finished one", skipped.class == "WARRIOR" and skipped.id ~= "class-3100-1")

check("a short range is yards", JustLevelFilter.FormatRange(83.6) == "84 yd")
check("a long range is thousands of yards", JustLevelFilter.FormatRange(1400) == "1.4k yd")
check("a missing range is blank", JustLevelFilter.FormatRange(nil) == nil)

logOrigin = { map = 1, x = 0, y = 0 }
logSteps = JustLevelFilter.OrderLog({
    { questId = 3, kind = "kill", map = 1, x = 0.2, y = 0 },
    { questId = 1, kind = "turnin", map = 1, x = 0.5, y = 0 },
    { questId = 2, kind = "turnin", map = 1, x = 0.1, y = 0 },
    { questId = 4, kind = "item", map = 2, x = 0.1, y = 0 },
}, logOrigin)
check("turn-ins come before other goals", logSteps[1].kind == "turnin" and logSteps[2].kind == "turnin" and logSteps[3].kind == "kill")
check("the nearer turn-in is first", logSteps[1].questId == 2 and logSteps[2].questId == 1)
check("a goal on this map comes before one on another", logSteps[3].questId == 3 and logSteps[4].questId == 4)

skipBag = { ["a:kill"] = true }
keptSteps = JustLevelFilter.WithSkipped({
    { key = "a:kill", kind = "kill" },
    { key = "b:turnin", kind = "turnin" },
}, skipBag)
check("a skipped quest stays, after the ones still to do", #keptSteps == 2 and keptSteps[1].key == "b:turnin" and keptSteps[2].skipped)
check("clearing skip drops the flag", not JustLevelFilter.WithSkipped(keptSteps, nil)[2].skipped)

local function zoneParent(id)
    if id == 50 or id == 51 then return 1429 end
    if id == 36 then return 1436 end
    if id == 1429 or id == 1436 then return 1415 end
    return nil
end
local function zoneKind(id)
    if id == 1415 then return "continent" end
    if id == 1429 or id == 1436 then return "zone" end
    if id == 36 then return "dungeon" end
    if id == 50 or id == 51 then return "micro" end
    return nil
end
check("the map you are on is this zone", JustLevelFilter.SameZone(1429, 1429, zoneParent, zoneKind))
check("another zone is not this one", not JustLevelFilter.SameZone(1436, 1429, zoneParent, zoneKind))
check("a cave matches the zone you are in", JustLevelFilter.SameZone(50, 1429, zoneParent, zoneKind))
check("standing in a cave matches the zone step", JustLevelFilter.SameZone(1429, 50, zoneParent, zoneKind))
check("two caves of one zone match", JustLevelFilter.SameZone(50, 51, zoneParent, zoneKind))
check("the continent is not every zone", not JustLevelFilter.SameZone(1429, 1415, zoneParent, zoneKind))
check("a dungeon is not the zone outside", not JustLevelFilter.SameZone(36, 1436, zoneParent, zoneKind))
check("the zone outside is not the dungeon you are in", not JustLevelFilter.SameZone(1436, 36, zoneParent, zoneKind))
check("without a map type, a shared continent does not match", not JustLevelFilter.SameZone(1436, 1429, zoneParent))
check("without a map type, a cave still matches its zone", JustLevelFilter.SameZone(50, 1429, zoneParent))
check("a missing map is not this zone", not JustLevelFilter.SameZone(nil, 1429, zoneParent, zoneKind))

do
    local previousInfo = JustLevelFilter.MapInfo
    local infoOf = {
        [60] = { parentMapID = 50, mapType = 5 },
        [50] = { parentMapID = 1429, mapType = 5 },
        [1429] = { parentMapID = 1415, mapType = 3 },
        [1415] = { mapType = 2 },
    }
    JustLevelFilter.MapInfo = function(mapId)
        return infoOf[tonumber(mapId)]
    end
    local line = JustLevelFilter.MapLine(60)
    check("a nested keep map line reaches its zone",
        line and line[60] and line[50] and line[1429] and not line[1415])
    check("a zone map line stops at that zone",
        (function()
            local zoneLine = JustLevelFilter.MapLine(1429)
            return zoneLine and zoneLine[1429] and not zoneLine[1415] and not zoneLine[50]
        end)())
    check("a cave zone map is the parent zone", JustLevelFilter.ZoneMap(50) == 1429)
    check("a zone map stays that zone", JustLevelFilter.ZoneMap(1429) == 1429)
    JustLevelFilter.MapInfo = previousInfo
end

check("context switch yards step by fifty", JustLevelFilter.ClampContextSwitch(325) == 350)
check("context switch yards stay in range",
    JustLevelFilter.ClampContextSwitch(-10) == 0
    and JustLevelFilter.ClampContextSwitch(99999) == JustLevelFilter.CONTEXT_SWITCH_MAX)
check("a cave is not a context switch",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 50 }, 700, zoneParent, zoneKind) == 0)
check("leaving the zone costs the tax in yards",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 1436 }, 700, zoneParent, zoneKind) == 700)
check("leaving the zone costs the tax in seconds",
    JustLevelFilter.ContextSwitchSeconds({ map = 1429 }, { map = 1436 }, 700, zoneParent, zoneKind) == 100)
check("a dungeon door is a context switch",
    JustLevelFilter.ContextSwitchYards({ map = 1436 }, { map = 36 }, 700, zoneParent, zoneKind) == 700)
check("zero yards adds nothing",
    JustLevelFilter.ContextSwitchSeconds({ map = 1429 }, { map = 1436 }, 0, zoneParent, zoneKind) == 0)
check("no tax hands the arrow the whole route", JustLevelFilter.GuidedStopLimit(0) == nil)
check("a context switch tax hands the arrow the current step",
    JustLevelFilter.GuidedStopLimit(700) == 1 and JustLevelFilter.GuidedStopLimit(25) == 1)
check("a tax under half a step adds nothing to the arrow", JustLevelFilter.GuidedStopLimit(24) == nil)
check("a dungeon list hands the arrow the current step", JustLevelFilter.GuidedStopLimit(0, true) == 1)
local routeFile = io.open("JustLevel.lua", "r")
local routeText = routeFile:read("*a")
routeFile:close()
check("the pathing route uses the taxed stop limit", routeText:find("JustLevelFilter.GuidedStopLimit", 1, true) ~= nil)
check("a missing map is not a context switch",
    not JustLevelFilter.LeavesZone({ map = 1429 }, { x = 1 }, zoneParent, zoneKind))
local previousMapInfo = C_Map
C_Map = {
    GetMapInfo = function(id)
        if id == 1429 then return { mapType = 3, parentMapID = 1415 } end
        if id == 50 then return { mapType = 5, parentMapID = 1429 } end
        if id == 1415 then return { mapType = 2, parentMapID = 0 } end
        return nil
    end,
}
check("map kind reads the client", JustLevelFilter.MapKind(1429) == "zone" and JustLevelFilter.MapKind(50) == "micro")
check("the client parent keeps a cave in the zone",
    JustLevelFilter.ContextSwitchYards({ map = 50 }, { map = 1429 }, 400) == 0)
check("the client parent still taxes another zone",
    JustLevelFilter.ContextSwitchYards({ map = 1429 }, { map = 1436 }, 400) == 400)
C_Map = previousMapInfo

local liveStep = { key = "1:kill", questId = 1, title = "Wolves", map = 1429 }
local elwynnKill = { key = "2:kill", questId = 2, title = "Kobold Candles", map = 1429, skipped = true }
local elwynnTurn = { key = "2:turnin", questId = 2, title = "Kobold Candles", map = 1429, skipped = true }
local westfall = { key = "3:kill", questId = 3, title = "The Defias", map = 1436, skipped = true }
local caveStep = { key = "4:kill", questId = 4, title = "Cave", map = 50, skipped = true }
local mapless = { key = "5:talk", questId = 5, title = "No map", skipped = true }
local deadmines = { key = "6:kill", questId = 6, title = "Deadmines", map = 36, skipped = true }
local skipPanel, skipHidden = JustLevelFilter.SplitSkipped({
    liveStep, elwynnKill, elwynnTurn, westfall, caveStep, mapless, deadmines,
}, 1429, zoneParent, zoneKind)
check("a skipped quest in this zone leaves the route", skipHidden[elwynnKill] and skipHidden[elwynnTurn] and not skipHidden[liveStep])
check("one skipped quest in this zone is one row", #skipPanel == 2 and skipPanel[1] == elwynnKill and skipPanel[2] == caveStep)
check("a skipped quest in another zone leaves both lists", skipHidden[westfall] and skipPanel[1] ~= westfall and skipPanel[2] ~= westfall)
check("a dungeon skip stays off the zone outside", skipHidden[deadmines] and skipPanel[1] ~= deadmines and skipPanel[2] ~= deadmines)
check("a skipped quest with no map stays on the route", not skipHidden[mapless])
check("no skipped quests in this zone leaves the panel empty", #JustLevelFilter.SplitSkipped({ liveStep }, 1429, zoneParent, zoneKind) == 0)
local bagSkip = { key = "bag-note-start", questId = 79008, title = "Note", map = 1436, skipped = true }
local bagPanel, bagHidden = JustLevelFilter.SplitSkipped({ bagSkip }, 1429, zoneParent, zoneKind, JustLevelFilter.SkipPanelAnyZone("sleepingbag"))
check("a skipped non-leveling guide quest keeps an unskip row",
    #bagPanel == 1 and bagPanel[1] == bagSkip and bagHidden[bagSkip])
check("leveling still hides a skip from another zone",
    #JustLevelFilter.SplitSkipped({ bagSkip }, 1429, zoneParent, zoneKind, JustLevelFilter.SkipPanelAnyZone("dynamic")) == 0)
check("the skip panel treats only Leveling as zone-only",
    JustLevelFilter.SkipPanelAnyZone("sleepingbag")
    and JustLevelFilter.SkipPanelAnyZone("class-1667-all")
    and JustLevelFilter.SkipPanelAnyZone("deadmines")
    and JustLevelFilter.SkipPanelAnyZone("prof-alchemy")
    and JustLevelFilter.SkipPanelAnyZone("lockpicking")
    and JustLevelFilter.SkipPanelAnyZone("workshop-key")
    and JustLevelFilter.SkipPanelAnyZone("onyxia")
    and JustLevelFilter.SkipPanelAnyZone("argent-dawn")
    and not JustLevelFilter.SkipPanelAnyZone("dynamic")
    and not JustLevelFilter.SkipPanelAnyZone(nil))
do
    local uiSkipFile = io.open("JustLevelUI.lua", "r")
    local uiSkipPanel = uiSkipFile:read("*a")
    uiSkipFile:close()
    check("the quest pane asks for the other-guide skip panel",
        uiSkipPanel:find("JustLevelFilter.SkipPanelAnyZone(shownMeta.guide)", 1, true) ~= nil)
    check("skipped-list rows still say Unskip",
        uiSkipPanel:find('row.action:SetText("Unskip")', 1, true) ~= nil)
end
local fromCave = JustLevelFilter.SplitSkipped({ elwynnKill, westfall }, 50, zoneParent, zoneKind)
check("standing in a cave still lists that zone's skips", #fromCave == 1 and fromCave[1] == elwynnKill)
check("a quest id skip covers every step of that quest",
    JustLevelFilter.IsSkipped({ key = "9:kill", questId = 9 }, { [9] = true }))
check("a step key skip still matches that step",
    JustLevelFilter.IsSkipped({ key = "a:kill", questId = 1 }, { ["a:kill"] = true }))
local chainMap = { [10] = 11, [11] = 12, [12] = 13 }
local dependents = JustLevelFilter.DependentQuestIds(10, function(id)
    return chainMap[id]
end, { { questId = 99, afterQuest = 10 } })
check("skip dependents follow the chain", dependents[1] == 11 and dependents[2] == 12 and dependents[3] == 13)
check("skip dependents include afterQuest links", (function()
    for i = 1, #dependents do
        if dependents[i] == 99 then return true end
    end
    return false
end)())
local cascadeSkip = {}
JustLevelFilter.SetQuestSkipped(cascadeSkip, 10, "10:kill", true, function(id)
    return chainMap[id]
end)
check("skipping a quest marks its id", cascadeSkip[10] == true and cascadeSkip["10:kill"] == true)
check("skipping a quest marks the next in chain", cascadeSkip[11] == true and cascadeSkip[12] == true and cascadeSkip[13] == true)
JustLevelFilter.SetQuestSkipped(cascadeSkip, 10, "10:kill", false, function(id)
    return chainMap[id]
end)
check("unskip clears the chain", cascadeSkip[10] == nil and cascadeSkip[11] == nil and cascadeSkip["10:kill"] == nil)
local showingNow = {
    { key = "1:kill", questId = 1, title = "Wolves", map = 1429 },
    { key = "2:kill", questId = 2, title = "Kobold Candles", map = 1429 },
    { key = "2:turnin", questId = 2, title = "Kobold Candles", map = 1429 },
}
local skipNow = {}
JustLevelFilter.SetQuestSkipped(skipNow, 2, "2:kill", true)
local parkedNow = JustLevelFilter.WithSkipped(showingNow, skipNow)
local panelNow, hiddenNow = JustLevelFilter.SplitSkipped(parkedNow, 1429, zoneParent, zoneKind)
check("skip parks the quest on the list already showing",
    parkedNow[1].questId == 1 and not parkedNow[1].skipped
    and #panelNow == 1 and panelNow[1].questId == 2
    and hiddenNow[parkedNow[2]] and hiddenNow[parkedNow[3]])
local skipMain = io.open("JustLevel.lua", "r")
local skipMainText = skipMain:read("*a")
skipMain:close()
local skipBody = skipMainText:match("onSkip = function%(step%)(.-)\n                end,")
local parkAt = skipBody and skipBody:find("WithSkipped", 1, true)
local refreshAt = skipBody and skipBody:find("JustLevel.Refresh(true)", 1, true)
check("skip paints the pane before the route score", parkAt and refreshAt and parkAt < refreshAt)
do
    local setGuideBody = skipMainText:match("local function setGuide%(id, force, quiet%)(.-)\nend\n\n%-%- Each slash word")
    local earlyAt = setGuideBody and setGuideBody:find(
        "if not force and appliedGuide == id and JustLevelDB and JustLevelDB.guide == id then",
        1,
        true
    )
    local rebuildAt = setGuideBody and setGuideBody:find("JustLevel.Refresh(true, true)", 1, true)
    local clearAt = setGuideBody and setGuideBody:find("routeKey = nil", 1, true)
    local appliedAt = skipMainText:find("local appliedGuide", 1, true)
    local soundAt = setGuideBody and setGuideBody:find("playGuideSelect()", 1, true)
    local soundTableAt = skipMainText:find("GUIDE_SELECT_SOUNDS", 1, true)
    local soundPathAt = skipMainText:find(
        "Interface\\\\AddOns\\\\JustLevel\\\\Sounds\\\\ui_herocard_hover.ogg",
        1,
        true
    )
    check("selecting the open guide returns before a rebuild",
        appliedAt and earlyAt and rebuildAt and clearAt and earlyAt < clearAt and earlyAt < rebuildAt)
    local rememberAt = setGuideBody and setGuideBody:find("rememberGuide(JustLevel.steps, JustLevel.meta, logged)", 1, true)
    local appliedAtSet = setGuideBody and setGuideBody:find("appliedGuide = id", 1, true)
    local paintAt = setGuideBody and setGuideBody:find("JustLevel.PaintSavedGuide(id, true, logged)", 1, true)
    check("guide switch saves the outgoing list before changing guides",
        rememberAt and appliedAtSet and rememberAt < appliedAtSet)
    check("guide switch paints the saved destination list before rebuild",
        paintAt and rebuildAt and appliedAtSet and appliedAtSet < paintAt and paintAt < rebuildAt)
    check("guide select plays a sound after the same-guide early-out",
        earlyAt and soundAt and earlyAt < soundAt and soundAt < clearAt)
    check("guide select sounds are registered as addon Sound paths",
        soundTableAt and soundPathAt)
    local quietAt = setGuideBody and setGuideBody:find("not quiet and not restoringSession", 1, true)
    local warmBody = skipMainText:match(
        "function JustLevel%.WarmLoadGuide%(%)\n(.-)restoringSession = false\n        return painted\n    end\nend%)%(%)\n\n%-%- The pane tick"
    )
    local paintBody = skipMainText:match(
        "function JustLevel%.PaintSavedGuide%(id, sliceRows, logged%)\n(.-)return true\n    end\n\n    function JustLevel%.WarmLoadGuide"
    )
    check("saved guide switch paint does not hand off the route",
        paintBody and paintBody:find("submitRoute", 1, true) == nil)
    local refreshBody = skipMainText:match(
        "function JustLevel%.Refresh%(force, guideSwitch%)\n(.-)\nend\n\ninvalidateGuideData"
    )
    check("guide switch rebuild skips the refresh debounce",
        refreshBody and refreshBody:find("if guideSwitch then", 1, true) ~= nil
        and refreshBody:find("delay = 0", 1, true) ~= nil)
    check("warm restore skips the guide-select sound",
        quietAt and soundAt and quietAt < soundAt
        and warmBody
        and warmBody:find("restoringSession = true", 1, true) ~= nil
        and not warmBody:find("playGuideSelect", 1, true)
        and not warmBody:find("setGuide(", 1, true))
    check("guide select sound is shared for close",
        skipMainText:find("JustLevel.PlayGuideSelect = playGuideSelect", 1, true) ~= nil)
end
local uiSkip = io.open("JustLevelUI.lua", "r")
local uiSkipText = uiSkip:read("*a")
uiSkip:close()
local combatSecure = uiSkipText:match("if combatLocked%(%) then\n        secureDirty = true\n(.-)\n        return")
check("combat still lays out the skipped list", combatSecure and combatSecure:find("layout()", 1, true) ~= nil)
do
    local closeBody = uiSkipText:match("local function closeTab%(id%)(.-)\nend\n\nlocal function paintArrowIdle")
    local playAt = closeBody and closeBody:find("JustLevel.PlayGuideSelect()", 1, true)
    local quietGuideAt = closeBody and closeBody:find("onGuide(db.guide, nil, true)", 1, true)
    local wasActiveAt = closeBody and closeBody:find("local wasActive = db.guide == id", 1, true)
    check("closing a guide plays the select sound pool", playAt ~= nil)
    check("closing the active guide switches quietly",
        playAt and quietGuideAt and wasActiveAt and playAt < quietGuideAt)
end

parkedKill = { key = "parked", kind = "kill", skipped = true }
openTalk = { key = "open", kind = "talk" }
liveKill = { key = "live", kind = "kill" }
pulledKill = JustLevelFilter.PreferKillArea({ openTalk, parkedKill, liveKill }, function(step)
    return step.kind == "kill"
end)
check("the camp kill comes first and a skipped kill stays back", pulledKill[1] == liveKill and pulledKill[2] == openTalk and pulledKill[3] == parkedKill)
check("finished objectives are ready to turn in", JustLevelFilter.ObjectivesComplete({
    { finished = true },
    { numFulfilled = 8, numRequired = 8 },
}))
check("an open objective is not ready to turn in", not JustLevelFilter.ObjectivesComplete({
    { finished = true },
    { text = "Riverpaw Gnoll slain: 2/8", numRequired = 8 },
}))
check("no objectives yet is not a turn-in", not JustLevelFilter.ObjectivesComplete({}))
local turnin = JustLevelFilter.NpcTargetMacro("Marshal McBride")
check("turn-in macro targets the npc", turnin and turnin:find("/targetexact Marshal McBride", 1, true) == 1)
check("turn-in macro marks a friendly with a star", turnin and turnin:find("/tm [@target,noharm,nodead] !1", 1, true))
local injected = JustLevelFilter.NpcTargetMacro('McBride; /quit')
check("a turn-in name cannot add a macro line", injected and injected:find("/targetexact McBride quit", 1, true) == 1 and not injected:find("/quit", 1, true))
local hostileRow = JustLevelFilter.HostileTargetMacro("Savannah Matriarch")
check("hostile row macro marks a skull",
    hostileRow and hostileRow:find("/tm [@target,harm,nodead] !8", 1, true)
    and not hostileRow:find("/tm [@target,noharm,nodead] !1", 1, true))
check("hostile row macro clears before targeting",
    hostileRow and hostileRow:find("/cleartarget\n/targetexact Savannah Matriarch\n", 1, true) == 1)
check("friendly star is not the skull mark",
    turnin and not turnin:find("/tm [@target,harm,nodead] !8", 1, true))

paneW, paneH = JustLevelFilter.DefaultPaneSize(1920, 1080)
check("the window starts at a third of the screen", paneW == 640 and paneH == 360)
smallW, smallH = JustLevelFilter.DefaultPaneSize(300, 200)
check("a small screen keeps a usable window", smallW == 240 and smallH == 160)
clampedW, clampedH = JustLevelFilter.ClampPaneSize(100, 4000, 1920, 1080)
check("a saved size stays on the screen", clampedW == 240 and clampedH == 1080)
savedW, savedH = JustLevelFilter.ClampPaneSize(nil, nil, 1920, 1080)
check("a new character uses the third of the screen", savedW == 640 and savedH == 360)
menuBoth = JustLevelFilter.QuestMenu(true, true)
check("a shareable quest offers share and abandon", menuBoth[1] == "Share" and menuBoth[2] == "Abandon")
menuMine = JustLevelFilter.QuestMenu(true, false)
check("a quest that cannot be shared only abandons", #menuMine == 1 and menuMine[1] == "Abandon")
check("a quest you do not have has no menu", #JustLevelFilter.QuestMenu(false, true) == 0)
menuSkip = JustLevelFilter.QuestMenu(true, true, true, false)
check("skip sits on the quest menu", menuSkip[1] == "Share" and menuSkip[2] == "Abandon" and menuSkip[3] == "Skip")
menuHeld = JustLevelFilter.QuestMenu(true, false, true, true)
check("a skipped quest offers abandon and unskip", menuHeld[1] == "Abandon" and menuHeld[2] == "Unskip")
menuOnly = JustLevelFilter.QuestMenu(false, false, true, false)
check("a step you do not have can still be skipped", #menuOnly == 1 and menuOnly[1] == "Skip")
menuCopy = JustLevelFilter.QuestMenu(true, false, true, false, true)
check("copy follows abandon and skip", menuCopy[1] == "Abandon" and menuCopy[2] == "Skip" and menuCopy[3] == "Copy Wowhead URL")
check("a quest you do not have can still copy its url", JustLevelFilter.QuestMenu(false, false, false, false, true)[1] == "Copy Wowhead URL")
menuNav = JustLevelFilter.QuestMenu(true, true, true, false, true, true)
check("navigate sits with the other quest actions",
    menuNav[1] == "Share" and menuNav[2] == "Abandon" and menuNav[3] == "Navigate"
    and menuNav[4] == "Skip" and menuNav[5] == "Copy Wowhead URL")
check("navigate is offered on a step you do not have", JustLevelFilter.QuestMenu(false, false, false, false, false, true)[1] == "Navigate")
check("the aimed card says stop navigating",
    JustLevelFilter.QuestMenu(true, false, false, false, false, true, true)[2] == "Stop Navigating")
check("a card that is not aimed still says navigate",
    JustLevelFilter.QuestMenu(true, false, false, false, false, true, false)[2] == "Navigate")
local menuNoDebug = JustLevelFilter.QuestMenu(true, false, true, false, true, true, false, false)
check("debug stays off the quest menu until timing is on",
    menuNoDebug[#menuNoDebug] ~= "Debug")
local menuDebug = JustLevelFilter.QuestMenu(true, false, true, false, true, true, false, true)
check("debug sits on the quest menu when timing is on",
    menuDebug[#menuDebug] == "Debug")
check("a skipped step can still be navigated",
    JustLevelFilter.RouteStop({ skipped = true, map = 1429, x = 0.2, y = 0.3, title = "Held" }, false, true) ~= nil)
check("a skipped step stays off the walked route",
    JustLevelFilter.RouteStop({ skipped = true, map = 1429, x = 0.2, y = 0.3, title = "Held" }) == nil)
local wolfCard = { key = "2:kill:1", questId = 2, kind = "kill", progress = { cur = 1, max = 6 } }
local wolfNav = { key = "2:kill:1", questId = 2, kind = "kill", label = "Wolf", index = 1 }
check("an open navigate card stays put", JustLevelFilter.NavigateCardState(wolfNav, { wolfCard }) == "open")
wolfCard.objectiveDone = true
check("a finished navigate card is done", JustLevelFilter.NavigateCardState(wolfNav, { wolfCard }) == "done")
wolfCard.objectiveDone = nil
wolfCard.progress = { cur = 6, max = 6 }
check("a full count finishes the navigate card", JustLevelFilter.NavigateCardState(wolfNav, { wolfCard }) == "done")
check("a card that left the pane is not finished by itself", JustLevelFilter.NavigateCardState(wolfNav, {}) == "absent")
check("turning the quest in finishes the navigate card",
    JustLevelFilter.NavigateCardState(wolfNav, {}, { complete = true }) == "done")
check("that objective finishing clears it after the card leaves",
    JustLevelFilter.NavigateCardState(wolfNav, {}, { objectiveFinished = true }) == "done")
local giver = { key = "3:pickup", questId = 3, kind = "pickup" }
local giverNav = { key = "3:pickup", questId = 3, kind = "pickup" }
check("a pickup still on the pane stays", JustLevelFilter.NavigateCardState(giverNav, { giver }) == "open")
check("accepting the quest finishes a navigate pickup",
    JustLevelFilter.NavigateCardState(giverNav, {}, { inLog = true }) == "done")
local handNav = { key = "3:turnin", questId = 3, kind = "turnin" }
check("a turn-in stays until the quest is handed in",
    JustLevelFilter.NavigateCardState(handNav, {}, { objectiveFinished = true }) == "absent")
check("handing the quest in finishes a navigate turn-in",
    JustLevelFilter.NavigateCardState(handNav, {}, { complete = true }) == "done")
local uiMenu = io.open("JustLevelUI.lua", "r")
local uiMenuText = uiMenu:read("*a")
uiMenu:close()
check("the quest menu runs navigate", uiMenuText:find('label == "Navigate" or label == "Stop Navigating"', 1, true) ~= nil)
check("the quest menu passes the aimed card", uiMenuText:find("navigating and true or false", 1, true) ~= nil)
check("navigate is limited to a place on the map", uiMenuText:find("NavigateStop(step)", 1, true) ~= nil)
check("an unaccepted pickup is a navigate pin without a quest waypoint", (function()
    local stop = JustLevelFilter.PickupNavigateStop({
        kind = "pickup", questId = 77, map = 1429, x = 0.4, y = 0.5, title = "Giver",
    })
    return stop and stop.map == 1429 and stop.x == 0.4 and stop.questID == nil and stop.kind == "pickup"
end)())
check("an indoor pickup can still be navigated", JustLevelFilter.PickupNavigateStop({
    kind = "pickup", questId = 78, map = 1581, x = 0.2, y = 0.3, title = "Inside", insideDungeon = true,
}) ~= nil)
check("the walked route still skips that indoor pickup", JustLevelFilter.RouteStop({
    kind = "pickup", questId = 78, map = 1581, x = 0.2, y = 0.3, title = "Inside", insideDungeon = true,
}) == nil)
check("navigate finds the pickup card for a later step of the same quest", JustLevelFilter.NavigatePickupStep(
    { questId = 79, kind = "kill" },
    { { questId = 79, kind = "pickup", map = 1429, x = 0.1, y = 0.2 }, { questId = 79, kind = "kill" } }
).kind == "pickup")
check("summon imp is the spell url", JustLevelFilter.WowheadUrl("spell", 688, "Summon Imp") == "https://www.wowhead.com/forever/spell=688/summon-imp")
check("an apostrophe drops out of the wowhead slug", JustLevelFilter.WowheadUrl("quest", 465, "Nek'rosh's Gambit") == "https://www.wowhead.com/forever/quest=465/nekroshs-gambit")
check("a sea lion keeps its words", JustLevelFilter.WowheadUrl("quest", 272, "Trial of the Sea Lion") == "https://www.wowhead.com/forever/quest=272/trial-of-the-sea-lion")
check("a quest url can be just the id", JustLevelFilter.WowheadUrl("quest", 1486) == "https://www.wowhead.com/forever/quest=1486")
check("a blank name leaves the id", JustLevelFilter.WowheadUrl("quest", 1486, "  ") == "https://www.wowhead.com/forever/quest=1486")
check("a missing id has no url", JustLevelFilter.WowheadUrl("quest", nil, "Summon Imp") == nil)
check("the wowhead address opens in an edit box", JustLevelUI.WowheadCopyPlan({ popup = true }) == "popup")
check("a clipboard function still opens the edit box", JustLevelUI.WowheadCopyPlan({ popup = true, copy = true }) == "popup")
check("no edit box prints the wowhead address", JustLevelUI.WowheadCopyPlan({ copy = true }) == "chat")
check("a missing copy plan prints the address", JustLevelUI.WowheadCopyPlan(nil) == "chat")
local abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("The Hunt", nil, false)
check("a quest with no items uses the plain abandon dialog", abandonWhich == "ABANDON_QUEST" and abandonTitle == "The Hunt" and abandonExtra == nil)
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("The Relics", "Crate of Relics", true)
check("items the quest destroys are named in the dialog", abandonWhich == "ABANDON_QUEST_WITH_ITEMS" and abandonTitle == "The Relics" and abandonExtra == "Crate of Relics")
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt(nil, nil, true)
check("unnamed items still warn before abandon", abandonWhich == "ABANDON_QUEST_WITH_ITEMS" and abandonTitle == "this quest" and abandonExtra == "quest items")
abandonWhich, abandonTitle, abandonExtra = JustLevelFilter.AbandonPrompt("", "", false)
check("a missing title still fills the abandon dialog", abandonWhich == "ABANDON_QUEST" and abandonTitle == "this quest" and abandonExtra == nil)
check("item names join for the abandon dialog", JustLevelFilter.AbandonItemList({ "Crate", "Torch" }) == "Crate, Torch")
check("a blank item list stays off the dialog", JustLevelFilter.AbandonItemList({}) == nil)
check("a classic item string is kept", JustLevelFilter.AbandonItemList("Crate, Torch") == "Crate, Torch")
check("a plain quest is not sharable", JustLevelFilter.QuestSharable(0) == false)
check("the sharable flag is bit 8", JustLevelFilter.QuestSharable(8) == true and JustLevelFilter.QuestSharable(15) == true)
check("other flags do not make a quest sharable", JustLevelFilter.QuestSharable(7) == false)
check("an unknown flag stays unknown", JustLevelFilter.QuestSharable(nil) == nil)
check("the quest log has to allow the share", JustLevelFilter.CanShareQuest(true, true) == true)
check("the quest log refusing a share hides it", JustLevelFilter.CanShareQuest(false, true) == false)
check("an unknown share check hides share", JustLevelFilter.CanShareQuest(nil, true) == false)
check("nothing about the log hides share", JustLevelFilter.CanShareQuest(nil, nil) == false)
local reads = 0
C_QuestLog = { IsQuestFlaggedCompleted = function(id)
    reads = reads + 1
    return id == 1
end }
check("the first completion read asks the log", JustLevelGuides.QuestCompleted(1) == true and reads == 1)
check("a repeated completion read is remembered", JustLevelGuides.QuestCompleted(1) == true and reads == 1)
JustLevelGuides.ForgetQuestCache()
check("forgetting the completion cache asks again", JustLevelGuides.QuestCompleted(1) == true and reads == 2)
JustLevelGuides.NoteQuestCompleted(9)
reads = 0
JustLevelGuides.ForgetQuestCache()
check("a noted turn-in survives forgetting the soft cache",
    JustLevelGuides.QuestCompleted(9) == true and reads == 0)
C_QuestLog = {
    IsQuestFlaggedCompleted = function()
        reads = reads + 1
        return false
    end,
}
check("a noted turn-in wins over a late false flag",
    JustLevelGuides.QuestCompleted(9) == true and reads == 0)
C_QuestLog = nil

check("share stays hidden when you are not in a group", JustLevelFilter.CanShareQuest(true, false) == false)
check("a missing group check does not hide a share the log allows", JustLevelFilter.CanShareQuest(true, nil) == true)
check("a solid quest log keeps its background", JustLevelUI.BackdropAlpha(1, 0) == 1)
check("a solid painted alpha stays opaque", JustLevelUI.BackdropAlpha(0.94, 0) == 0.94)
check("halfway transparency halves the background", JustLevelUI.BackdropAlpha(1, 50) == 0.5)
check("a clear quest log drops the background", JustLevelUI.BackdropAlpha(0.94, 100) == 0)
check("transparency below zero stays solid", JustLevelUI.BackdropAlpha(0.8, -10) == 0.8)
check("transparency above 100 is clear", JustLevelUI.BackdropAlpha(0.8, 140) == 0)
check("a missing transparency is solid", JustLevelUI.BackdropAlpha(0.95) == 0.95)
check("backdrop alpha above one is clamped", JustLevelUI.BackdropAlpha(1.4, 0) == 1)
check("backdrop alpha below zero is clamped", JustLevelUI.BackdropAlpha(-0.2, 0) == 0)
check("a typed transparency is clamped", JustLevelUI.ClampTransparency("40") == 40 and JustLevelUI.ClampTransparency(140) == 100 and JustLevelUI.ClampTransparency(-4) == 0)
check("a blank transparency is ignored", JustLevelUI.ClampTransparency("") == nil and JustLevelUI.ClampTransparency("nope") == nil)
check("a quest title keeps its name when levels are off", JustLevelUI.QuestTitle("Gather Boar Meat", 5, false) == "Gather Boar Meat")
check("a quest title appends the level when levels are on", JustLevelUI.QuestTitle("Gather Boar Meat", 5, true) == "Gather Boar Meat (5)")
check("a missing quest level leaves the title alone", JustLevelUI.QuestTitle("Train Apprentice", nil, true) == "Train Apprentice")
check("a blank quest title still gets a level", JustLevelUI.QuestTitle(nil, 12, true) == "Quest (12)")
check("an elite quest marks its level with a plus", JustLevelUI.QuestTitle("The Legend of Stalvan", 19, true, true) == "The Legend of Stalvan (19)+")
check("a negative level is shown as an elite", JustLevelUI.QuestTitle("The Legend of Stalvan", -19, true) == "The Legend of Stalvan (19)+")
check("levels off hide the elite mark", JustLevelUI.QuestTitle("The Legend of Stalvan", 19, false, true) == "The Legend of Stalvan")
provingStep = {
    questId = 31,
    kind = "kill",
    detail = "0/15 Skeletal Raider",
    progress = { cur = 0, max = 15 },
    questObjectives = provingLines,
}
provingText = JustLevelUI.StepObjectiveLines(provingStep, true)
check("the quest log lists every objective", #provingText == 3
    and provingText[1] == "0/15 Skeletal Raider"
    and provingText[2] == "0/3 Skeletal Healer"
    and (provingText[3] or ""):find("15/15 Skeletal Warder", 1, true) ~= nil)
check("a later stop keeps its own objective", #JustLevelUI.StepObjectiveLines(provingStep, false) == 1
    and JustLevelUI.StepObjectiveLines(provingStep, false)[1] == "0/15 Skeletal Raider")
do
    local instructed = { questId = 3962, kind = "kill", detail = "Use the totem on Blazerunner.",
        instruction = true, keepDetail = true, progress = { cur = 0, max = 1 } }
    check("a guide instruction card shows its own wording",
        JustLevelUI.StepObjectiveText(instructed, JustLevelUI.ShowsAllObjectives(instructed, {})) == "Use the totem on Blazerunner.")
end
check("one objective stays one row tall", JustLevelUI.ObjectiveRowHeight(1) == 36)
check("two objectives sit on the card without a blank row", JustLevelUI.ObjectiveRowHeight(2) == 48)
check("three objectives make the row taller", JustLevelUI.ObjectiveRowHeight(3) == 60)
check("detail width clears the kind column", JustLevelUI.DetailTextWidth(400, 32, -88) == 280)
check("a narrow pane still keeps a readable detail strip", JustLevelUI.DetailTextWidth(100, 32, -88) == 40)
do
    local function chars(text)
        return #text * 10
    end
    check("a short detail stays one wrapped line", JustLevelUI.DetailWrapLines("Talk to Dirge", 200, chars) == 1)
    check("a long detail wraps once the pane runs out", JustLevelUI.DetailWrapLines("Talk to Dirge Quikcleave here in Gadgetzan", 200, chars) == 3)
    check("explicit returns still count as their own rows", JustLevelUI.DetailWrapLines("0/8 Boar\n0/6 Wolf", 400, chars) == 2)
    check("wrap count caps at twenty lines", JustLevelUI.DetailWrapLines(string.rep("W", 400), 50, chars) == 20)
end
check("empty guide title keeps the old copy", JustLevelUI.EmptyGuideTitle({}) == "Nothing to do")
check("a skill gate uses the waiting header", JustLevelUI.EmptyGuideTitle({ emptyTitle = "Reach 225 Cooking" }) == "Reach 225 Cooking")
reagentStep = {
    questId = 1458,
    kind = "item",
    detail = "0/7 Scorpashi Venom",
    questObjectives = {
        { detail = "0/7 Scorpashi Venom", finished = false },
        { detail = "0/3 Aged Kodo Hide\n", finished = false },
        { detail = "\n", finished = false },
    },
}
reagentCard = JustLevelUI.StepObjectiveLines(reagentStep, true)
check("step 1 does not grow a row for a trailing return", #reagentCard == 2
    and reagentCard[1] == "0/7 Scorpashi Venom"
    and reagentCard[2] == "0/3 Aged Kodo Hide")
check("objective text stays clear of the kind and XP", JustLevelUI.ObjectiveInset({
    kind = { GetStringWidth = function() return 30 end },
    range = { GetStringWidth = function() return 40 end, IsShown = function() return true end },
    xp = { GetStringWidth = function() return 50 end },
}) == -98)
check("a narrow corner still keeps a margin", JustLevelUI.ObjectiveInset({}) == -88)
check("a kill lists the quest objectives", JustLevelUI.ShowsQuestObjectives({ kind = "kill" }))
check("a turn-in does not list the quest objectives", not JustLevelUI.ShowsQuestObjectives({ kind = "turnin" }))
check("a pickup does not list the quest objectives", not JustLevelUI.ShowsQuestObjectives({ kind = "pickup", questId = 31 }))
seenObjectives = {}
check("the first card of a quest lists every objective", JustLevelUI.ShowsAllObjectives({ questId = 31, kind = "kill" }, seenObjectives))
check("the next stop of that quest stays on its own objective", not JustLevelUI.ShowsAllObjectives({ questId = 31, kind = "item" }, seenObjectives))
check("another quest lists its own objectives", JustLevelUI.ShowsAllObjectives({ questId = 32, kind = "kill" }, seenObjectives))
check("the range reads below and above", JustLevelUI.LevelRangePlain(3, 4) == "-3 to +4 levels")
check("the range colors the two ends", JustLevelUI.LevelRangeColored(3, 4) == "|cff3dcc6c-3|r |cffb4b4b4to|r |cffff8a26+4|r |cffb4b4b4levels|r")
local hingeLow, hingeWord, hingeHigh, hingeTail = JustLevelUI.LevelRangeParts(2, 10)
check("the range hinges on the word to", hingeLow == "-2" and hingeWord == "to" and hingeHigh == "+10" and hingeTail == "levels")
check("absolute levels follow the player", JustLevelUI.AbsoluteLevelText(35, 3, 4) == "(Levels 32 - 39)")
check("absolute levels do not go below 1", JustLevelUI.AbsoluteLevelText(2, 10, 1) == "(Levels 1 - 3)")
check("the legend names the player level", JustLevelUI.LevelLegend(35) == "Your level (35)")
check("the track ends are the span", JustLevelUI.LevelTickLabel(-10) == "-10" and JustLevelUI.LevelTickLabel(0) == "0" and JustLevelUI.LevelTickLabel(5) == "+5")
check("the center of the track is the player", math.abs(JustLevelUI.LevelTrackFraction(0) - 0.5) < 0.001)
check("ten below sits on the left end", JustLevelUI.LevelTrackFraction(-10) == 0 and JustLevelUI.LevelTrackFraction(10) == 1)
check("a low drag cannot cross the player", JustLevelUI.HandleOffset("below", 0.8) == 0 and JustLevelUI.HandleOffset("below", 0.35) == 3)
check("a high drag cannot cross the player", JustLevelUI.HandleOffset("above", 0.2) == 0 and JustLevelUI.HandleOffset("above", 0.7) == 4)
check("gold is the default theme", JustLevelUI.NormalizeTheme(nil) == "gold" and JustLevelUI.NormalizeTheme("nope") == "gold")
check("a theme name finds its color", JustLevelUI.ThemeById("Horde").id == "horde" and JustLevelUI.ThemeLabel("alliance") == "Alliance")
check("an unknown theme is not a choice", JustLevelUI.ThemeById("pink") == nil)
local goldR, goldG, goldB = JustLevelUI.ThemeColor("gold")
check("gold matches the old header color", goldR == 1 and goldG == 0.82 and goldB == 0)
local washR = JustLevelUI.ThemeWash("gold")
check("the gold tab wash stays dark", washR > 0.15 and washR < 0.25)
local tabWashR, tabWashG, tabWashB = JustLevelUI.ThemeTabWash("gold")
local idleR, idleG, idleB = 0.11, 0.11, 0.12
check("the selected gold tab fill is brighter than the old open-tab wash", tabWashR > washR + 0.1 and tabWashR < 0.5)
check("the selected gold tab fill is warmer than an idle tab", tabWashR > idleR and tabWashG > idleG and tabWashB < idleB)
local tabBorderR, tabBorderG, tabBorderB = JustLevelUI.ThemeTabBorder("gold")
check("the selected gold tab border uses the full gold theme", tabBorderR == 1 and tabBorderG == 0.82 and tabBorderB == 0)
local priestBorderR, priestBorderG, priestBorderB = JustLevelUI.ThemeTabBorder("priest")
check("a priest theme paints the selected tab border white", priestBorderR == 1 and priestBorderG == 1 and priestBorderB == 1)
local priestWashR = JustLevelUI.ThemeTabWash("priest")
check("the selected priest tab fill stays dark enough for white text", priestWashR > 0.3 and priestWashR < 0.5)
local paneR, paneG, paneB = JustLevelUI.ThemePaneWash("gold")
check("the gold pane wash is lighter than near-black", paneR > 0.2 and paneR < 0.35 and paneG > 0.15 and paneB > 0.1)
local rowR = JustLevelUI.ThemeRowWash("gold", false)
local rowHotR = JustLevelUI.ThemeRowWash("gold", true)
check("row wash sits above the pane fill", rowR > paneR and rowHotR > rowR)
local classThemes = { "warrior", "paladin", "hunter", "rogue", "priest", "shaman", "mage", "warlock", "druid" }
local classThemeOk = true
for i = 1, #classThemes do
    local theme = JustLevelUI.ThemeById(classThemes[i])
    if not theme or theme.id ~= classThemes[i] then
        classThemeOk = false
        break
    end
end
check("every class color is a theme", classThemeOk)
check("a mage theme is still available by name", JustLevelUI.ThemeLabel("MAGE") == "Mage")
local shamanR, shamanG, shamanB = JustLevelUI.ThemeColor("shaman")
check("shaman uses the classic blue", shamanR == 0 and shamanG == 0.44 and shamanB == 0.87)
local priestR, priestG, priestB = JustLevelUI.ThemeColor("priest")
check("priest is white", priestR == 1 and priestG == 1 and priestB == 1)
local themeEntries = JustLevelUI.ThemeEntries()
local themeEntryOk = #themeEntries == #JustLevelUI.THEMES
for i = 1, #themeEntries do
    local theme = JustLevelUI.THEMES[i]
    local entry = themeEntries[i]
    if entry.value ~= theme.id or entry.label ~= theme.label
        or entry.r ~= theme.r or entry.g ~= theme.g or entry.b ~= theme.b then
        themeEntryOk = false
        break
    end
end
check("each theme in the list carries its color", themeEntryOk)
local xmas = JustLevelUI.ThemeById("xmas")
check("xmas is a theme choice", xmas and xmas.id == "xmas" and JustLevelUI.ThemeLabel("XMAS") == "Xmas")
local xmasR, xmasG, xmasB = JustLevelUI.ThemeColor("xmas")
check("xmas uses a christmas red", xmasR == 0.78 and xmasG == 0.16 and xmasB == 0.22)
local snowyXmas = JustLevelUI.ThemeById("Snowy Xmas")
check("snowy xmas is a theme choice", snowyXmas and snowyXmas.id == "snowyxmas" and JustLevelUI.ThemeLabel("snowyxmas") == "Snowy Xmas")
local snowyXmasR, snowyXmasG, snowyXmasB = JustLevelUI.ThemeColor("snowyxmas")
check("snowy xmas uses a frosted green", snowyXmasR == 0.55 and snowyXmasG == 0.78 and snowyXmasB == 0.72)
local snowy = JustLevelUI.ThemeById("Snowy")
check("snowy is a theme choice", snowy and snowy.id == "snowy" and JustLevelUI.ThemeLabel("snowy") == "Snowy")
local snowyR, snowyG, snowyB = JustLevelUI.ThemeColor("snowy")
check("snowy uses a winter white", snowyR == 0.82 and snowyG == 0.9 and snowyB == 0.96)
check("snowy does not steal snowy xmas", JustLevelUI.ThemeById("snowy").id == "snowy"
    and JustLevelUI.ThemeById("Snowy Xmas").id == "snowyxmas")
check("festive mode follows the theme id", JustLevelUI.FestiveMode("xmas") == "xmas"
    and JustLevelUI.FestiveMode("snowyxmas") == "snowyxmas"
    and JustLevelUI.FestiveMode("snowy") == "snowy"
    and JustLevelUI.FestiveMode("gold") == nil)
check("xmas themes carry decor and snow flags", JustLevelUI.FestiveHasDecor("xmas")
    and JustLevelUI.FestiveHasDecor("snowyxmas")
    and not JustLevelUI.FestiveHasDecor("snowy")
    and JustLevelUI.FestiveHasSnow("snowy")
    and JustLevelUI.FestiveHasSnow("snowyxmas")
    and not JustLevelUI.FestiveHasSnow("xmas"))
check("theme menu lists the festive picks", (function()
    local foundXmas, foundSnowyXmas, foundSnowy = false, false, false
    local entries = JustLevelUI.ThemeEntries()
    for i = 1, #entries do
        if entries[i].value == "xmas" and entries[i].label == "Xmas" then
            foundXmas = true
        end
        if entries[i].value == "snowyxmas" and entries[i].label == "Snowy Xmas" then
            foundSnowyXmas = true
        end
        if entries[i].value == "snowy" and entries[i].label == "Snowy" then
            foundSnowy = true
        end
    end
    return foundXmas and foundSnowyXmas and foundSnowy
end)())
check("festive lights hang from a scalloped garland", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("JustLevelUI.FestiveGarlandHang", 1, true) ~= nil
        and ui:find("festive.garland", 1, true) ~= nil
        and ui:find('light.socket', 1, true) ~= nil
        and ui:find("FestiveSampleShake", 1, true) ~= nil
        and ui:find('CreateFrame("Frame", "JustLevelFestiveLights", host)', 1, true) ~= nil
        and not ui:find("JustLevelFestiveMarquee", 1, true)
        and not ui:find("Happy Holidays!", 1, true)
end)())
check("festive gifts sit under a centered tree", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find('FestiveMakeTree(giftBar, 0, 2)', 1, true) ~= nil
        and ui:find('FestiveMakePresent(giftBar, "BOTTOM", -22, 2', 1, true) ~= nil
        and ui:find('FestiveMakePresent(giftBar, "BOTTOM", 18, 2', 1, true) ~= nil
end)())
check("santa sleigh has rudolph leading in front", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("JustLevelUI.FestiveMakeSanta", 1, true) ~= nil
        and ui:find("JustLevelUI.FestiveMakeDeer", 1, true) ~= nil
        and ui:find("santa.rudolph", 1, true) ~= nil
        and ui:find("santa.leadRope", 1, true) ~= nil
        and ui:find("santaLoopX", 1, true) ~= nil
        and ui:find("santaLoopSpeed", 1, true) ~= nil
        and ui:find("FestiveLayoutSanta", 1, true) ~= nil
end)())
check("festive overlays clip to the quest pane", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local hostAt = ui:find('CreateFrame("Frame", "JustLevelFestiveHost", pane)', 1, true)
    local clipAt = ui:find("host:SetClipsChildren(true)", 1, true)
    return hostAt and clipAt and clipAt > hostAt
end)())
do
    local layers = JustLevelUI.FestiveLayerLevels(10)
    check("festive host sits above a solid pane fill", layers.host == 11 and layers.snow == 11)
    check("quest scroll sits above festive snow", layers.scroll == 12 and layers.scroll > layers.snow)
    check("Santa and lights sit above the quest scroll",
        layers.santa > layers.scroll and layers.lights > layers.scroll and layers.gifts > layers.scroll)
end
check("festive layers use the shared level helper", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("JustLevelUI.FestiveLayerLevels(base)", 1, true) ~= nil
        and ui:find("JustLevelUI.FestiveLayerLevels(pane:GetFrameLevel() or 0)", 1, true) ~= nil
        and ui:find("questScroll:SetFrameLevel(layers.scroll)", 1, true) ~= nil
end)())
check("the guide subtitle stays cleared for every theme", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("function JustLevelUI.ClearGuideSubtitle", 1, true) ~= nil
        and ui:find("JustLevelUI.ClearGuideSubtitle()", 1, true) ~= nil
        and not ui:find("pane.sub:SetText(sub)", 1, true)
end)())
check("plain quest top sits under the tabs", JustLevelUI.FestiveQuestTop() == -32)
check("a skill banner sits above the profession list",
    JustLevelUI.SkillBannerText({ skillBanner = "96 / 150" }) == "96 / 150"
    and JustLevelUI.SkillBannerText({ skillBanner = "Not learned" }) == "Not learned"
    and JustLevelUI.SkillBannerText({ guide = "deadmines" }) == nil
    and JustLevelUI.GuideListTop({ skillBanner = "96 / 150" }) == -65
    and JustLevelUI.GuideListTop({ guide = "prof-alchemy", skillBanner = "96 / 150" }) == -65
    and JustLevelUI.GuideListTop({ guide = "dynamic" }) == -32
    and JustLevelUI.GuideListTop({ guide = "deadmines" }) == -52
    and JustLevelUI.GuideListTop({ guide = "lockpicking", skillBanner = "96 / 150" }) == -85
    and JustLevelUI.LevelWarningText({
        levelWarning = "You need to be level 23 to grab these quests:\n- Later Level",
    }) == "You need to be level 23 to grab these quests:\n- Later Level"
    and JustLevelUI.GuideListTop({
        guide = "deadmines",
        levelWarning = "You need to be level 23 to grab these quests:\n- Later Level",
    }) == -84
    and JustLevelUI.GuideListTop({
        guide = "deadmines",
        levelWarning = "You need to be level 23 to grab these quests:\n- Next Level\n- Later Level",
    }) == -98)
check("the step bar stays off leveling and profession guides",
    not JustLevelGuides.ShowsStepBar("dynamic")
    and not JustLevelGuides.ShowsStepBar("turnin")
    and not JustLevelGuides.ShowsStepBar("prof-alchemy")
    and not JustLevelUI.GuideShowsStepBar({ guide = "prof-cooking", skillBanner = "40 / 75" })
    and JustLevelGuides.ShowsStepBar("deadmines")
    and JustLevelGuides.ShowsStepBar("lockpicking")
    and JustLevelGuides.ShowsStepBar("redbag")
    and JustLevelGuides.ShowsStepBar("onyxia-alliance")
    and JustLevelUI.StepProgressText(4, 10) == "Step Progress: 4/10"
    and JustLevelUI.StepBarPercent(4, 10) == 40
    and JustLevelUI.StepBarPercent(1, 3) == 33
    and JustLevelUI.StepBarRatio(4, 10) == 0.4
    and JustLevelUI.StepBarPercent(0, 0) == 0)
check("the turn-in XP shade stays on class, dungeon, Extra, and Quest Turn In guides",
    JustLevelGuides.ShowsTurnInShade("deadmines")
    and JustLevelGuides.ShowsTurnInShade("lockpicking")
    and JustLevelGuides.ShowsTurnInShade("redbag")
    and JustLevelGuides.ShowsTurnInShade("sleepingbag")
    and JustLevelGuides.ShowsTurnInShade("eluvitor")
    and JustLevelGuides.ShowsTurnInShade("class-3100-1")
    and JustLevelGuides.ShowsTurnInShade("turnin")
    and not JustLevelGuides.ShowsTurnInShade("dynamic")
    and not JustLevelGuides.ShowsTurnInShade("prof-alchemy")
    and not JustLevelGuides.ShowsTurnInShade("onyxia-alliance")
    and not JustLevelGuides.ShowsTurnInShade("workshop-key")
    and not JustLevelGuides.ShowsTurnInShade("magram-clan")
    and not JustLevelGuides.ShowsTurnInShade("quel-shalla")
    and not JustLevelGuides.ShowsTurnInShade("taldramir"))
check("turn-in XP that stays on this level shades after the current fill", (function()
    local layout = JustLevelUI.TurnInShadeLayout(1000, 2800, 400, 5)
    return layout and not layout.overflow and layout.levelsGained == 0
        and math.abs(layout.fillFrom - 1000 / 2800) < 0.0001
        and math.abs(layout.fillTo - 1400 / 2800) < 0.0001
        and JustLevelUI.TurnInShadeLabel(layout) == nil
end)())
check("turn-in XP that crosses a level shades from the current fill to the end of this bar", (function()
    local layout = JustLevelUI.TurnInShadeLayout(2500, 2800, 900, 5)
    return layout and layout.overflow and layout.levelsGained == 1
        and math.abs(layout.fillFrom - 2500 / 2800) < 0.0001
        and layout.fillTo == 1
        and math.abs(layout.overflowTo - 600 / 3600) < 0.0001
        and JustLevelUI.TurnInShadeLabel(layout) == "+17% of level 6"
end)())
check("turn-in XP that covers two levels marks the landing level and leftover percent", (function()
    local layout = JustLevelUI.TurnInShadeLayout(2500, 2800, 4200, 5)
    -- 300 to finish level 5, 3600 for level 6, leftover 300 of 4500 on level 7
    return layout and layout.overflow and layout.levelsGained == 2
        and math.abs(layout.overflowTo - 300 / 4500) < 0.0001
        and JustLevelUI.TurnInShadeLabel(layout) == "+7% of level 7"
end)())
check("turn-in XP that finishes a level with nothing left marks the next level", (function()
    local layout = JustLevelUI.TurnInShadeLayout(2500, 2800, 3900, 5)
    -- 300 to finish level 5, then all 3600 of level 6
    return layout and layout.overflow and layout.overflowLevel == 6
        and layout.leftover == 0
        and JustLevelUI.TurnInShadeLabel(layout) == "+0% of level 7"
end)())
check("unknown or empty turn-in XP draws no shade",
    JustLevelUI.TurnInShadeLayout(100, 400, 0, 1) == nil
    and JustLevelUI.TurnInShadeLayout(100, 0, 50, 1) == nil)
check("the step bar uses the experience bar colors", (function()
    local previous = GetRestState
    GetRestState = function()
        return 2
    end
    local r, g, b = JustLevelUI.StepBarColor()
    local purple = r == 0.58 and g == 0 and b == 0.55
    GetRestState = function()
        return 1
    end
    r, g, b = JustLevelUI.StepBarColor()
    local rested = r == 0 and g == 0.39 and b == 0.88
    GetRestState = previous
    return purple and rested
end)())
check("the step bar sits under the tabs and shows the percent on hover", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("card.stepBar = CreateFrame", 1, true) ~= nil
        and ui:find("card.paintStepBar()", 1, true) ~= nil
        and ui:find("Step Progress: ", 1, true) ~= nil
        and ui:find("JustLevelUI.StepBarPercent(done, total)", 1, true) ~= nil
        and ui:find("card.stepBar.hover = true", 1, true) ~= nil
        and ui:find("JustLevelUI.SyncGuideStepProgress(shown, shownMeta)", 1, true) ~= nil
        and ui:find("0.58, 0.0, 0.55", 1, true) ~= nil
end)())
check("the skill bar fills by current skill against the max",
    JustLevelUI.SkillBarRatio(96, 150) == 96 / 150
    and JustLevelUI.SkillBarRatio(150, 150) == 1
    and JustLevelUI.SkillBarRatio(0, 75) == 0
    and JustLevelUI.SkillBarRatio(nil, nil) == 0
    and JustLevelUI.SkillBarRatio(200, 150) == 1
    and JustLevelUI.SkillBarMaskWidth(300, 96, 150) == 300 * (96 / 150)
    and JustLevelUI.SkillBarRatio(175, 225) == 175 / 225
    and JustLevelUI.SkillBarMaskWidth(300, 175, 225) == 300 * (175 / 225)
    and JustLevelUI.SkillBarMaskWidth(300, 0, 0) == 0
    and JustLevelUI.SkillBarUsesFlatFill({ guide = "lockpicking" })
    and not JustLevelUI.SkillBarUsesFlatFill({ guide = "prof-alchemy", skillKit = "Alchemy" })
    and not JustLevelUI.SkillBarUsesFlatFill({ guide = "deadmines" })
    and JustLevelUI.SkillBarFadeTexture() == "Interface\\AddOns\\JustLevel\\JustLevelFadeBottom"
    and (function()
        local r, g, b = JustLevelUI.SkillBarFlatFillColor()
        return r == 1 and g == 1 and b == 0
    end)()
    and (function()
        local previous = PowerBarColor
        PowerBarColor = { ENERGY = { r = 1, g = 1, b = 0 } }
        local r, g, b = JustLevelUI.SkillBarFlatFillColor()
        PowerBarColor = previous
        return r == 1 and g == 1 and b == 0
    end)()
    and (function()
        local previousColor = PowerBarColor
        local previousGet = GetPowerBarColor
        PowerBarColor = nil
        GetPowerBarColor = function(powerType)
            if powerType == "ENERGY" then
                return { r = 1, g = 1, b = 0 }
            end
        end
        local r, g, b = JustLevelUI.SkillBarFlatFillColor()
        PowerBarColor = previousColor
        GetPowerBarColor = previousGet
        return r == 1 and g == 1 and b == 0
    end)()
    and JustLevelUI.SkillBarKit("First Aid") == "FirstAid"
    and JustLevelUI.SkillBarKit("Alchemy") == "Alchemy"
    and JustLevelUI.SkillBarFillAtlas("Alchemy") == "Skillbar_Fill_Flipbook_DefaultBlue"
    and JustLevelUI.SkillBarFlareAtlas("Alchemy") == nil
    and (function()
        local previous = C_Texture
        C_Texture = {
            GetAtlasInfo = function(name)
                if name == "Skillbar_Fill_Flipbook_Alchemy" or name == "Skillbar_Flare_Alchemy" then
                    return { width = 64, height = 34 }
                end
            end,
        }
        local fill = JustLevelUI.SkillBarFillAtlas("Alchemy")
        local flare = JustLevelUI.SkillBarFlareAtlas("Alchemy")
        local fallback = JustLevelUI.SkillBarFillAtlas("Lockpicking")
        C_Texture = previous
        return fill == "Skillbar_Fill_Flipbook_Alchemy"
            and flare == "Skillbar_Flare_Alchemy"
            and fallback == "Skillbar_Fill_Flipbook_DefaultBlue"
    end)())
check("the skill banner uses the crafting page rank bar art", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("card.skillBanner = CreateFrame", 1, true) ~= nil
        and ui:find("card.paintSkillBanner()", 1, true) ~= nil
        and ui:find("JustLevelUI.GuideListTop(shownMeta)", 1, true) ~= nil
        and ui:find("Professions-skillbar-bg", 1, true) ~= nil
        and ui:find("Professions-skillbar-frame", 1, true) ~= nil
        and ui:find("Professions-skillbar-mask", 1, true) ~= nil
        and ui:find("Skillbar_Fill_Flipbook_DefaultBlue", 1, true) ~= nil
        and ui:find("CreateMaskTexture", 1, true) ~= nil
        and ui:find("JustLevelUI.SkillBarMaskWidth(width, shownMeta.skillRank, shownMeta.skillMax)", 1, true) ~= nil
        and ui:find("CLAMPTOBLACKADDITIVE", 1, true) ~= nil
        and ui:find("JustLevelUI.SkillBarUsesFlatFill(shownMeta)", 1, true) ~= nil
        and ui:find("JustLevelUI.SkillBarFlatFillColor()", 1, true) ~= nil
        and ui:find("JustLevelUI.SkillBarApplyFadeFill(banner.fill, r, g, b)", 1, true) ~= nil
        and ui:find("Interface\\\\AddOns\\\\JustLevel\\\\JustLevelFadeBottom", 1, true) ~= nil
        and ui:find("Profession-ProgressBar-BG", 1, true) == nil
        and ui:find("Profession-ProgressBar-frame", 1, true) == nil
end)())
check("decor quest top leaves room for Santa above the lights", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find("questTop = -84", 1, true) ~= nil
        and ui:find("questTopPlain = -32", 1, true) ~= nil
        and ui:find("santaTop = -30", 1, true) ~= nil
        and ui:find("lightTop = -54", 1, true) ~= nil
        and ui:find("holidayHeight = 26", 1, true) ~= nil
end)())
check("garland hang follows a scalloped curve", math.abs(JustLevelUI.FestiveGarlandHang(0) - 1) < 0.01
    and JustLevelUI.FestiveGarlandHang(0.125) > 6)
local swatchTextures = {}
local swatchPoint
local swatchButton = {
    leftTexture1 = { GetWidth = function() return 16 end },
    fontString = {
        GetUnboundedStringWidth = function() return 40 end,
        SetPoint = function(_, ...) swatchPoint = { ... } end,
    },
    AttachTexture = function()
        local tex = {
            points = {},
            SetSize = function(self, w, h) self.w, self.h = w, h end,
            SetPoint = function(self, ...) self.points[#self.points + 1] = { ... } end,
            SetColorTexture = function(self, r, g, b, a) self.color = { r, g, b, a } end,
            SetDrawLayer = function(self, layer) self.layer = layer end,
        }
        swatchTextures[#swatchTextures + 1] = tex
        return tex
    end,
}
local swatchWidth, swatchHeight = JustLevelUI.AttachThemeSwatch(swatchButton, 0.9, 0.22, 0.16)
check("a theme row paints a color block", swatchTextures[2]
    and swatchTextures[2].w == 10 and swatchTextures[2].h == 10
    and swatchTextures[2].color[1] == 0.9
    and swatchTextures[2].color[2] == 0.22
    and swatchTextures[2].color[3] == 0.16
    and swatchTextures[2].layer == "OVERLAY")
check("the color block sits beside the name", swatchPoint
    and swatchPoint[1] == "LEFT" and swatchPoint[2] == swatchTextures[1] and swatchPoint[4] == 6)
check("the row grows to fit the color block", swatchWidth == (16 - 3) + 4 + 14 + 6 + 40 + 2 and swatchHeight == 20)
check("a row without a color is left alone", JustLevelUI.AttachThemeSwatch(swatchButton) == nil and #swatchTextures == 2)
local plainSwatch = {}
function plainSwatch:SetTexture(path) self.path = path end
function plainSwatch:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
JustLevelUI.FillSwatch(plainSwatch, 0.3, 0.86, 0.28)
check("a color block tints a texture when it cannot paint a solid color", plainSwatch.path == "Interface\\ChatFrame\\ChatFrameBackground"
    and plainSwatch.vertex[1] == 0.3 and plainSwatch.vertex[2] == 0.86 and plainSwatch.vertex[3] == 0.28 and plainSwatch.vertex[4] == 1)
check("the options page is taller than the AddOns canvas", JustLevelUI.OptionsContentHeight() > 600)
check("a note under a nudged checkbox lines up with the heading", JustLevelUI.NoteOffset(-4) == 4)
check("a note with no nudge stays on the checkbox", JustLevelUI.NoteOffset(0) == 0)
check("a checkbox on the section edge uses the shared nudge", JustLevelUI.CheckBackset(0, -4) == -4)
check("a checkbox under an indented note backs up to the heading", JustLevelUI.CheckBackset(8, -4) == -12)
check("a short options page does not scroll", JustLevelUI.OptionsScrollRange(400, 500) == 0)
check("a tall options page scrolls the overflow", JustLevelUI.OptionsScrollRange(900, 500) == 400)
check("a missing options view does not scroll past the page", JustLevelUI.OptionsScrollRange(900) == 900)
check("scroll stays inside the list", JustLevelFilter.ScrollBy(10, 1, 100, 36) == 0)
check("scroll moves down the list", JustLevelFilter.ScrollBy(0, -1, 100, 36) == 36)
check("scroll stops at the end", JustLevelFilter.ScrollBy(90, -1, 100, 36) == 100)

local offered = {
    { index = 1, title = "Riverpaw Gnoll Bounty" },
    { index = 2, questId = 18, title = "Brotherhood of Thieves" },
}
local wanted = {
    { questId = 18, title = "Brotherhood of Thieves" },
    { questId = 7, title = "Kobold Camp Cleanup" },
}
local picked = JustLevelFilter.PickOffered(offered, wanted)
check("the offered recommended quest is the one on the route", picked and picked.questId == 18 and picked.index == 2)
check("a title match covers a gossip row with no id", JustLevelFilter.PickOffered({ { index = 1, title = "kobold camp cleanup" } }, wanted).index == 1)
check("an unrelated offer is left alone", JustLevelFilter.PickOffered({ { title = "The Barrens" } }, wanted) == nil)
local classicGossip = JustLevelFilter.GossipQuests("Riverpaw Gnoll Bounty", 8, false, false, false, false, "The Fargodeep Mine", 6, false, false, false, false)
check("classic gossip keeps the quest titles in order", #classicGossip == 2 and classicGossip[1].title == "Riverpaw Gnoll Bounty" and classicGossip[2].index == 2)
check("classic gossip keeps each quest level", classicGossip[1].questLevel == 8 and classicGossip[2].questLevel == 6)
local modernGossip = JustLevelFilter.GossipQuests({ { questID = 18, title = "Brotherhood of Thieves" } })
check("modern gossip keeps the quest id", #modernGossip == 1 and modernGossip[1].questId == 18)
local steps = {
    { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup" },
    { questId = 7, kind = "kill", title = "Kobold Camp Cleanup" },
    { questId = 7, kind = "turnin", title = "Kobold Camp Cleanup" },
    { questId = 18, kind = "turnin", title = "Brotherhood of Thieves" },
    { questId = 40, kind = "pickup", title = "A Fishy Peril", skipped = true },
}
local grab, complete = JustLevelFilter.RecommendedLists(steps)
check("a pickup is recommended to grab", #grab == 1 and grab[1].questId == 7)
local levelSteps = {
    { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 32 },
    { questId = 261, kind = "pickup", title = "Down the Scarlet Path", questLevel = 39 },
    { questId = 18, kind = "turnin", title = "Brotherhood of Thieves", questLevel = 39 },
}
local inWindow, ready = JustLevelFilter.RecommendedLists(levelSteps, 34, 4, 2)
check("a pickup inside the level window is auto-grabbed", #inWindow == 1 and inWindow[1].questId == 7)
check("a pickup outside the level window is not auto-grabbed", not (function()
    for i = 1, #inWindow do
        if inWindow[i].questId == 261 then
            return true
        end
    end
end)())
check("a turn-in outside the level window still auto-completes", #ready == 1 and ready[1].questId == 18)
local rejectAllGrab, rejectAllComplete = JustLevelFilter.RecommendedLists(levelSteps, function()
    return false
end)
check("allow-reject keeps the out-of-window turn-in for auto-complete",
    #rejectAllGrab == 0 and #rejectAllComplete == 1 and rejectAllComplete[1].questId == 18)
check("filtered-out gossip turn-in still picks an active offer",
    JustLevelFilter.PickCompleteOffer(
        { { index = 1, questId = 18, title = "Brotherhood of Thieves", isComplete = true } },
        {}
    ).questId == 18)
check("open complete dialog ignores pickup filters", JustLevelFilter.AllowAutoComplete(18, "Brotherhood of Thieves"))
local filteredGrab = JustLevelFilter.RecommendedLists(levelSteps, 34, 4, 2)
check("gossip pick-offered skips the out-of-window route stop",
    JustLevelFilter.PickOffered({ { index = 1, questId = 261, title = "Down the Scarlet Path" } }, filteredGrab) == nil)
check("gossip pick-offered still takes the in-window pickup",
    JustLevelFilter.PickOffered({ { index = 1, questId = 7, title = "Kobold Camp Cleanup" } }, filteredGrab).questId == 7)
local avoidSteps = {
    { questId = 7, kind = "pickup", title = "Kobold Camp Cleanup", questLevel = 32 },
    { questId = 261, kind = "pickup", title = "Down the Scarlet Path", questLevel = 34, dungeonPickup = true },
}
local avoidGrab = JustLevelFilter.RecommendedLists(avoidSteps, function(step)
    if not JustLevelFilter.IncludeQuest(false, step.questLevel, 34, 4, 2) then
        return false
    end
    if step.dungeonPickup then
        return JustLevelFilter.AllowInstancePickup({
            dungeonIds = { "sm" },
            instancePickups = {},
        })
    end
    return not JustLevelFilter.QuestTypeHidden({ name = step.title }, { hideEscorts = true })
end)
check("auto-grab skips an unchecked dungeon stop on the route", #avoidGrab == 1 and avoidGrab[1].questId == 7)
local escortOnly = JustLevelFilter.RecommendedLists({
    { questId = 9, kind = "pickup", title = "The Escort", questLevel = 32 },
}, function(step)
    return JustLevelFilter.IncludeQuest(false, step.questLevel, 34, 4, 2)
        and not JustLevelFilter.QuestTypeHidden({ name = step.title }, { hideEscorts = true })
end)
check("auto-grab skips a hidden escort pickup", #escortOnly == 0)
local starterSteps = {
    { questId = 96391, kind = "pickup", title = "The Underground Map", questLevel = 15, activateItem = true, item = { id = 274268, name = "Dark Iron Map" } },
    { questId = 2, kind = "kill", title = "Camp" },
}
local starterGrab = JustLevelFilter.RecommendedLists(starterSteps)
check("using a quest item is a recommended pickup", #starterGrab == 1 and starterGrab[1].questId == 96391)
check("the held starter is the one to activate", JustLevelFilter.StarterToActivate(starterSteps).questId == 96391)
check("a starter outside the level window is not activated", JustLevelFilter.StarterToActivate(starterSteps, 40, 4, 2) == nil)
check("a starter inside the level window is activated", JustLevelFilter.StarterToActivate(starterSteps, 14, 4, 2).questId == 96391)
check("a skipped starter is not activated", JustLevelFilter.StarterToActivate({
    { questId = 96391, kind = "pickup", activateItem = true, skipped = true, item = { id = 274268 } },
}) == nil)
local heldRoute = {
    { questId = 96391, kind = "pickup", activateItem = true, item = { id = 274268 } },
    { questId = 222, kind = "pickup", map = 1426, x = 0.3, y = 0.4 },
    { kind = "enter", map = 1455, x = 0.2, y = 0.4 },
    { questId = 7000, kind = "item", map = 16919, x = 0.5, y = 0.5, insideDungeon = true },
}
local heldStops = JustLevelFilter.RouteStops(heldRoute, 8)
check("the door stays off the route until the quest item is used", #heldStops == 1 and heldStops[1].map == 1426)
JustLevelFilter.PreferKillArea(starterSteps, function()
    return true
end)
check("a starter item stays in front of a camp", starterSteps[1].activateItem and starterSteps[1].questId == 96391)
check("a turn-in with work left is not ready", complete[1].questId == 18 and #complete == 1)
check("one reward is taken", JustLevelFilter.AutoRewardChoice(0) == 1 and JustLevelFilter.AutoRewardChoice(1) == 1)
check("several rewards wait", JustLevelFilter.AutoRewardChoice(3) == nil)

local none = JustLevelFilter.NormalizeInstancePickups(false, { "rfc", "wc" })
check("false instance pickups are none", next(none) == nil)
local all = JustLevelFilter.NormalizeInstancePickups(true, { "rfc", "wc" })
check("true instance pickups are every dungeon", all.rfc and all.wc and not all.deadmines)
local kept = JustLevelFilter.NormalizeInstancePickups({ rfc = true, gone = true }, { "rfc", "wc" })
check("unknown instance ids are dropped", kept.rfc and not kept.gone and not kept.wc)
check("select all fills the list", JustLevelFilter.AllInstancesSelected(JustLevelFilter.SelectAllInstances({ "rfc", "wc" }), { "rfc", "wc" }))
check("select none clears the list", not JustLevelFilter.AnyInstanceSelected(JustLevelFilter.SelectNoInstances(), { "rfc" }))
check("an attune pickup needs that chain", JustLevelFilter.AllowInstancePickup({ attuneId = "onyxia", attunePickups = { onyxia = true } }) and not JustLevelFilter.AllowInstancePickup({ attuneId = "onyxia", attunePickups = { moltencore = true } }))
check("a legacy attune boolean still works", JustLevelFilter.AllowInstancePickup({ attune = true, attunePickups = true }) and not JustLevelFilter.AllowInstancePickup({ attune = true, attunePickups = false }))
check("a dungeon pickup needs that instance", JustLevelFilter.AllowInstancePickup({ dungeonIds = { "rfc" }, instancePickups = { rfc = true } }))
check("an unselected dungeon is ignored", not JustLevelFilter.AllowInstancePickup({ dungeonIds = { "rfc" }, instancePickups = { wc = true } }))
check("an unknown dungeon owner is ignored", not JustLevelFilter.AllowInstancePickup({ dungeonIds = {}, instancePickups = { rfc = true } }))
check("attune wins over dungeon ownership", not JustLevelFilter.AllowInstancePickup({ attuneId = "moltencore", dungeonIds = { "brd" }, instancePickups = { brd = true }, attunePickups = {} }))
check("the instance stamp names the selection", JustLevelFilter.InstancePickupStamp({ wc = true, rfc = true }, { onyxia = true }) == "rfc,wc|onyxia")
check("an empty instance stamp is blank", JustLevelFilter.InstancePickupStamp({}, {}) == "|")
end
finishedChainChecks()
