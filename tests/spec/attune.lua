-- Attune chains.

do
    local attuneByFile = {
        Onyxia = { "onyxia-alliance", "onyxia-horde" },
        MoltenCore = { "moltencore" },
        Naxxramas = { "naxxramas" },
    }
    local names = {}
    for name in toc:gmatch("Attunements/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local apiAt = toc:find("JustLevelAttune.lua", 1, true)
    local onyxiaAt = toc:find("Attunements/Onyxia.lua", 1, true)
    local coreAt = toc:find("Attunements/MoltenCore.lua", 1, true)
    local naxxAt = toc:find("Attunements/Naxxramas.lua", 1, true)
    local eluvitorAt = toc:find("Extra/Eluvitor.lua", 1, true)
    local coldflameAt = toc:find("Extra/ColdflameSaber.lua", 1, true)
    local witsAt = toc:find("Extra/WitsEdge.lua", 1, true)
    local attuneFilesOk = #names == 3 and apiAt and onyxiaAt and coreAt and naxxAt
        and apiAt < onyxiaAt and onyxiaAt < coreAt and coreAt < naxxAt
        and eluvitorAt and naxxAt < eluvitorAt
        and coldflameAt and witsAt and eluvitorAt < coldflameAt and coldflameAt < witsAt
    for i = 1, #names do
        local base = names[i]:match("^([%w_]+)%.lua$")
        local ids = attuneByFile[base]
        if not ids then
            attuneFilesOk = false
        else
            for j = 1, #ids do
                local guide = JustLevelGuides.ById(ids[j])
                if guide.id ~= ids[j] or guide.group ~= "Attunements" or not guide.attune then
                    attuneFilesOk = false
                end
            end
        end
    end
    check("toc loads Onyxia, Molten Core, and Naxxramas under Attunements", attuneFilesOk)
end

local both = guideIds(nil, "onyxia")
check("both onyxia chains show until a character is known", hasId(both, "onyxia-alliance") and hasId(both, "onyxia-horde"))

local alliancePlayer = { faction = "Alliance" }
local hordePlayer = { faction = "Horde" }
local allianceIds = guideIds(alliancePlayer, "attune")
local hordeIds = guideIds(hordePlayer, "attune")
check("alliance attune is Onyxia, Molten Core, and Naxxramas", hasId(allianceIds, "onyxia-alliance") and hasId(allianceIds, "moltencore") and hasId(allianceIds, "naxxramas") and not hasId(allianceIds, "onyxia-horde"))
check("horde attune is Onyxia, Molten Core, and Naxxramas", hasId(hordeIds, "onyxia-horde") and hasId(hordeIds, "moltencore") and hasId(hordeIds, "naxxramas") and not hasId(hordeIds, "onyxia-alliance"))

local allianceChain = JustLevelGuides.ClassChain("onyxia-alliance", alliancePlayer, {}, {}, {})
check("alliance onyxia starts with Helendis", allianceChain[1].map == 1428 and allianceChain[1].kind == "pickup" and allianceChain[1].questId == 4182)
check("the dragonkin are the next step", allianceChain[2].kind == "kill" and allianceChain[2].map == 1428)
local haleh = findStep(allianceChain, 6501, "turnin")
check("the dragon's eye goes to Haleh", haleh and haleh.map == 1452 and haleh.x > 0.54 and haleh.x < 0.55)
local jail = findStep(allianceChain, 4322, "escort")
local masquerade = findStep(allianceChain, 6403, "escort")
check("windsor's walks stay in the chain", jail and masquerade and jail.map == 1428 and masquerade.map == 1453)
local amulet = findStep(allianceChain, 6502, "kill")
check("the amulet ends on Drakkisath", amulet and amulet.targets and amulet.targets[1].name == "General Drakkisath")

local allianceDone = {}
local allianceGuide = JustLevelGuides.ById("onyxia-alliance")
for i = 1, #allianceGuide.quests do
    allianceDone[allianceGuide.quests[i].id] = true
end
check("a finished alliance chain is empty", #JustLevelGuides.ClassChain("onyxia-alliance", alliancePlayer, allianceDone, {}, {}) == 0)

local hordeChain = JustLevelGuides.ClassChain("onyxia-horde", hordePlayer, {}, {}, {})
check("horde onyxia starts in Kargath", hordeChain[1].map == 1418 and hordeChain[1].questId == 98325 and hordeChain[1].kind == "talk")
local command = findStep(hordeChain, 4903, "pickup")
check("warlord's command uses Goretooth's item", command and command.item and command.item.id == 12563)
local axtroz = findStep(hordeChain, 6585, "kill")
check("axtroz is on the wetlands road", axtroz and axtroz.map == 1437 and axtroz.x > 0.8)
local ember = findStep(hordeChain, 6570, "turnin")
check("emberstrife is a talk, not an item button", ember and ember.map == 1445 and not ember.item)
check("the horde amulet comes from Rexxar", findStep(hordeChain, 6602, "turnin") and findStep(hordeChain, 6602, "turnin").npcId == 10182)

local coreChain = JustLevelGuides.ClassChain("moltencore", alliancePlayer, {}, {}, {})
check("molten core starts at Lothos", coreChain[1].kind == "pickup" and coreChain[1].questId == 7848 and coreChain[1].npcId == 14387)
check("the core fragment is a click inside the mountain", coreChain[2].kind == "object" and coreChain[2].map == 1428)
check("questie's duplicate id finishes the core", #JustLevelGuides.ClassChain("moltencore", hordePlayer, { [7487] = true }, {}, {}) == 0)
check("slash finds molten core", JustLevelGuides.Find("mc").id == "moltencore" and JustLevelGuides.Find("molten core").id == "moltencore")
local naxxChain = JustLevelGuides.ClassChain("naxxramas", alliancePlayer, {}, {}, {})
check("naxxramas starts at Angela", naxxChain[1] and naxxChain[1].questId == 9121 and naxxChain[1].npcId == 16116)
check("the revered attunement finishes Naxxramas", #JustLevelGuides.ClassChain("naxxramas", alliancePlayer, { [9122] = true }, {}, {}) == 0)
check("slash finds naxxramas", JustLevelGuides.Find("naxx").id == "naxxramas" and JustLevelGuides.Find("naxxramas").id == "naxxramas")

do
    local amuletIcon = "Interface\\Icons\\INV_Jewelry_Talisman_11"
    local alliance = JustLevelGuides.ById("onyxia-alliance")
    local horde = JustLevelGuides.ById("onyxia-horde")
    check("onyxia carries the Drakefire Amulet icon",
        alliance.icon == amuletIcon and horde.icon == amuletIcon
        and JustLevelGuides.ById("moltencore").icon == nil)
    check("onyxia names the Drakefire Amulet for the icon tooltip",
        alliance.item == 16309 and horde.item == 16309
        and JustLevelGuides.ById("moltencore").item == nil)
    check("an Onyxia tab keeps room beside its icon",
        JustLevelUI.TabWidth("Onyxia", amuletIcon) == JustLevelUI.TabWidth("Onyxia") + 18)
end

do
    local guide = JustLevelGuides.ById("eluvitor")
    local warrior = { class = "WARRIOR", faction = "Alliance" }
    local hunter = { class = "HUNTER", faction = "Horde" }
    local mage = { class = "MAGE", faction = "Alliance" }
    local priest = { class = "PRIEST", faction = "Horde" }
    check("eluvitor is an Extra card for sword classes",
        guide.group == "Extra" and not guide.attune and guide.item == 284042
        and guide.itemFinishes and guide.source
        and guide.source:find("warcraft-secrets.com/guides/eluvitor-the-dawn-waker", 1, true))
    check("warrior and hunter can see eluvitor",
        JustLevelGuides.Matches(guide, warrior) and JustLevelGuides.Matches(guide, hunter))
    check("mage and priest cannot see eluvitor",
        not JustLevelGuides.Matches(guide, mage) and not JustLevelGuides.Matches(guide, priest))
    check("slash finds the dawn waker", JustLevelGuides.Find("dawn waker").id == "eluvitor")

    local allianceChain = JustLevelGuides.ClassChain("eluvitor", warrior, {}, {}, {})
    check("alliance eluvitor starts at the heirloom",
        allianceChain[1] and allianceChain[1].questId == 92460 and allianceChain[1].map == 2521)
    local hordeChain = JustLevelGuides.ClassChain("eluvitor", hunter, { [92460] = true, [93161] = true, [97029] = true }, {}, {})
    local foundAquanis = false
    for i = 1, #hordeChain do
        if hordeChain[i].questId == 6922 then
            foundAquanis = true
            break
        end
    end
    local foundMarinous = false
    for i = 1, #hordeChain do
        if hordeChain[i].questId == 98028 then
            foundMarinous = true
            break
        end
    end
    check("horde walks Baron Aquanis for the globe", foundAquanis and not foundMarinous)

    local withRing = JustLevelGuides.ClassChain("eluvitor", warrior, {}, {}, {})
    do
        local saved = GetItemCount
        GetItemCount = function(id)
            return id == 264908 and 1 or 0
        end
        local afterRing = JustLevelGuides.ClassChain("eluvitor", warrior, {}, {}, {})
        check("owning the heirloom skips Coming of Age",
            afterRing[1] and afterRing[1].questId == 93161)
        GetItemCount = function(id)
            return id == 284042 and 1 or 0
        end
        check("owning Eluvi'tor finishes the card",
            JustLevelGuides.IsFinished(guide, warrior, {}))
        GetItemCount = saved
    end

    local tears = nil
    for i = 1, #guide.quests do
        if guide.quests[i].doneItem == 282431 then
            tears = guide.quests[i]
            break
        end
    end
    check("tears of anguish need a stack of 20", tears and tears.doneCount == 20)
    do
        local saved = GetItemCount
        GetItemCount = function(id)
            return id == 282431 and 19 or 0
        end
        check("19 tears do not clear the tear step", not JustLevelGuides.QuestItemDone(tears))
        GetItemCount = function(id)
            return id == 282431 and 20 or 0
        end
        check("20 tears clear the tear step", JustLevelGuides.QuestItemDone(tears))
        GetItemCount = saved
    end
end

do
    local cold = JustLevelGuides.ById("coldflame-saber")
    local wit = JustLevelGuides.ById("wits-edge")
    local mageA = { class = "MAGE", faction = "Alliance" }
    local mageH = { class = "MAGE", faction = "Horde" }
    local warrior = { class = "WARRIOR", faction = "Alliance" }
    check("coldflame saber is an Extra card for Mages",
        cold.group == "Extra" and not cold.attune and cold.item == 276631
        and cold.itemFinishes and cold.level == 21
        and cold.icon == "Interface\\Icons\\INV_Sword_05")
    check("wit's edge is an Extra card for Mages",
        wit.group == "Extra" and not wit.attune and wit.item == 276632
        and wit.itemFinishes and wit.level == 57
        and wit.icon == "Interface\\Icons\\INV_Sword_11")
    check("mages can see the melee swords",
        JustLevelGuides.Matches(cold, mageA) and JustLevelGuides.Matches(wit, mageH))
    check("warriors cannot see the melee swords",
        not JustLevelGuides.Matches(cold, warrior) and not JustLevelGuides.Matches(wit, warrior))
    check("slash finds coldflame saber",
        JustLevelGuides.Find("coldflame").id == "coldflame-saber"
        and JustLevelGuides.Find("coldflame saber").id == "coldflame-saber"
        and JustLevelGuides.Find("scroll of the saber").id == "coldflame-saber")
    check("slash finds wit's edge",
        JustLevelGuides.Find("wits edge").id == "wits-edge"
        and JustLevelGuides.Find("wit's edge").id == "wits-edge"
        and JustLevelGuides.Find("scroll of wit").id == "wits-edge")
    check("shared slash words do not open only Coldflame Saber",
        JustLevelGuides.Find("melee mage") == nil
        and JustLevelGuides.Find("comprehension") == nil)

    local allianceCold = JustLevelGuides.ClassChain("coldflame-saber", mageA, {}, {}, {})
    check("coldflame starts with Comprehend Scroll, not a librarian",
        allianceCold[1] and allianceCold[1].detail
        and allianceCold[1].detail:find("Scroll of the Saber", 1, true)
        and allianceCold[1].detail:find("Comprehension to 15", 1, true)
        and allianceCold[1].detail:find("Comprehend Scroll", 1, true)
        and allianceCold[1].detail:find("does not contain Scroll of the Saber", 1, true)
        and not allianceCold[1].detail:find("Garion Wendell", 1, true)
        and not allianceCold[1].detail:find("Owen Thadd", 1, true)
        and allianceCold[1].map == nil)
    local hordeCold = JustLevelGuides.ClassChain("coldflame-saber", mageH, {}, {}, {})
    check("horde coldflame uses the same scroll step",
        hordeCold[1] and hordeCold[1].detail
        and hordeCold[1].detail:find("Comprehend Scroll", 1, true)
        and hordeCold[1].map == nil)
    local coldText = ""
    for i = 1, #allianceCold do
        coldText = coldText .. tostring(allianceCold[i].detail or "") .. "\n"
    end
    check("coldflame walks Silverlaine and Imbue Blade",
        coldText:find("Baron Silverlaine", 1, true)
        and coldText:find("Blade of Silverlaine", 1, true)
        and coldText:find("Imbue Blade", 1, true)
        and coldText:find("Coldflame Saber", 1, true))

    local allianceWit = JustLevelGuides.ClassChain("wits-edge", mageA, {}, {}, {})
    check("wit's edge starts with Comprehend Scroll, not a librarian",
        allianceWit[1] and allianceWit[1].detail
        and allianceWit[1].detail:find("Scroll of Wit", 1, true)
        and allianceWit[1].detail:find("Comprehension to 175", 1, true)
        and allianceWit[1].detail:find("does not contain Scroll of Wit", 1, true)
        and not allianceWit[1].detail:find("Garion Wendell", 1, true)
        and allianceWit[1].map == nil)
    local hordeWit = JustLevelGuides.ClassChain("wits-edge", mageH, {}, {}, {})
    check("horde wit's edge uses the same scroll step",
        hordeWit[1] and hordeWit[1].detail
        and hordeWit[1].detail:find("Comprehend Scroll", 1, true)
        and hordeWit[1].map == nil)
    local witText = ""
    for i = 1, #allianceWit do
        witText = witText .. tostring(allianceWit[i].detail or "") .. "\n"
    end
    check("wit's edge walks Gandling and Imbue Blade",
        witText:find("Darkmaster Gandling", 1, true)
        and witText:find("Witchblade", 1, true)
        and witText:find("Skeleton Key", 1, true)
        and witText:find("Imbue Blade", 1, true)
        and witText:find("Wit's Edge", 1, true))

    do
        local saved = GetItemCount
        GetItemCount = function(id)
            return id == 277490 and 1 or 0
        end
        local afterScroll = JustLevelGuides.ClassChain("coldflame-saber", mageA, {}, {}, {})
        check("owning Scroll of the Saber skips the scroll step",
            afterScroll[1] and afterScroll[1].detail
            and afterScroll[1].detail:find("Baron Silverlaine", 1, true))
        GetItemCount = function(id)
            return id == 277504 and 1 or 0
        end
        local afterWit = JustLevelGuides.ClassChain("wits-edge", mageH, {}, {}, {})
        check("owning Scroll of Wit skips the scroll step",
            afterWit[1] and afterWit[1].detail
            and afterWit[1].detail:find("Darkmaster Gandling", 1, true))
        GetItemCount = function(id)
            return id == 276631 and 1 or 0
        end
        check("owning Coldflame Saber finishes the card",
            JustLevelGuides.IsFinished(cold, mageA, {}))
        GetItemCount = function(id)
            return id == 276632 and 1 or 0
        end
        check("owning Wit's Edge finishes the card",
            JustLevelGuides.IsFinished(wit, mageA, {}))
        GetItemCount = saved
    end
end
