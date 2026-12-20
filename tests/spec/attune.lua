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
    local attuneFilesOk = #names == 3 and apiAt and onyxiaAt and coreAt and naxxAt
        and apiAt < onyxiaAt and onyxiaAt < coreAt and coreAt < naxxAt
        and eluvitorAt and naxxAt < eluvitorAt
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
