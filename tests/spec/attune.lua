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
    local linkenAt = toc:find("Extra/LinkensSword.lua", 1, true)
    local magramBladeAt = toc:find("Extra/BladeOfTheMagramClan.lua", 1, true)
    local attuneFilesOk = #names == 3 and apiAt and onyxiaAt and coreAt and naxxAt
        and apiAt < onyxiaAt and onyxiaAt < coreAt and coreAt < naxxAt
        and eluvitorAt and naxxAt < eluvitorAt
        and coldflameAt and witsAt and linkenAt and magramBladeAt
        and eluvitorAt < coldflameAt and coldflameAt < witsAt and witsAt < linkenAt
        and linkenAt < magramBladeAt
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
        and guide.itemFinishes)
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

do
    local guide = JustLevelGuides.ById("linkens-sword")
    local warrior = { class = "WARRIOR", faction = "Alliance" }
    local mage = { class = "MAGE", faction = "Horde" }
    local priest = { class = "PRIEST", faction = "Alliance" }
    check("Linken's Sword of Mastery is an Extra card for every class",
        guide.group == "Extra" and not guide.attune and guide.item == 11902
        and guide.itemFinishes and guide.level == 47
        and guide.icon == "Interface\\Icons\\INV_Sword_39"
        and not guide.classes and not guide.class)
    check("warrior, mage, and priest can see Linken's Sword of Mastery",
        JustLevelGuides.Matches(guide, warrior) and JustLevelGuides.Matches(guide, mage)
        and JustLevelGuides.Matches(guide, priest))
    check("slash finds Linken's Sword of Mastery",
        JustLevelGuides.Find("linken").id == "linkens-sword"
        and JustLevelGuides.Find("linken's sword").id == "linkens-sword"
        and JustLevelGuides.Find("zelda sword").id == "linkens-sword"
        and JustLevelGuides.Find("blazerunner").id == "linkens-sword"
        and JustLevelGuides.Find("aquementas").id == "linkens-sword"
        and JustLevelGuides.Find("secret to everybody").id == "linkens-sword"
        and JustLevelGuides.Find("dangerous to go alone").id == "linkens-sword"
        and JustLevelGuides.Find("linken's boomerang").id == "linkens-sword")

    local chain = JustLevelGuides.ClassChain("linkens-sword", warrior, {}, {}, {})
    check("Linken's Sword starts at A Wrecked Raft",
        chain[1] and chain[1].questId == 3844 and chain[1].kind == "pickup"
        and chain[1].map == 1449 and chain[1].npcId == 161505
        and chain[1].detail == "Accept it from A Wrecked Raft")
    local packTurnin = findStep(chain, 3844, "turnin")
    check("the first raft quest turns in at A Small Pack",
        packTurnin and packTurnin.map == 1449 and packTurnin.npcId == 161504)

    local ids = {
        3844, 3845, 3908, 3909, 3912, 3913, 3914, 3941, 3942, 4084, 4005, 3961, 3962,
    }
    local listed = {}
    for i = 1, #guide.quests do
        listed[guide.quests[i].id] = true
    end
    local allPresent = #guide.quests == 13
    for i = 1, #ids do
        if not listed[ids[i]] then
            allPresent = false
        end
    end
    check("Linken's Sword lists the 13 chain quests", allPresent)

    local fakeHandin = false
    local text = ""
    for i = 1, #chain do
        local step = chain[i]
        text = text .. tostring(step.detail or "") .. "\n"
        if step.kind ~= "pickup" and step.kind ~= "turnin" and step.kind ~= "talk" then
            if type(step.detail) == "string" and (step.detail:find("^Accept it from ") or step.detail:find("^Turn it in to ")) then
                fakeHandin = true
            end
        end
    end
    check("Linken work steps do not use pickup or turn-in lines", not fakeHandin)
    check("Linken's Sword walks Donova, Gregan, Gaeriyan, Eridan, and Blazerunner",
        text:find("Donova Snowden", 1, true)
        and text:find("Gregan Brewspewer", 1, true)
        and text:find("Miblon Snarltooth", 1, true)
        and text:find("Videre Elixir", 1, true)
        and text:find("Gaeriyan", 1, true)
        and text:find("Linken's Tempered Sword", 1, true)
        and text:find("J.D. Collie", 1, true)
        and text:find("Eridan Bluewind", 1, true)
        and text:find("Silvery Claws", 1, true)
        and text:find("Irontree Heart", 1, true)
        and text:find("Book of Aquor", 1, true)
        and text:find("Silver Totem of Aquementas", 1, true)
        and text:find("Blazerunner", 1, true)
        and text:find("Golden Flame", 1, true)
        and text:find("Elite group fight", 1, true)
        and text:find("level 53+", 1, true)
        and text:find("Spirit of Aquementas", 1, true))

    local raftReady = JustLevelGuides.ClassChain("linkens-sword", warrior, {}, { [3844] = true }, { [3844] = true })
    check("the raft quest names A Small Pack once it is ready",
        raftReady[1] and raftReady[1].kind == "turnin" and raftReady[1].detail:find("A Small Pack", 1, true))

    local grave = findStep(chain, 3912, "use")
    check("Meet at the Grave offers the Videre Elixir",
        grave and grave.item and grave.item.id == 11243 and grave.pinItem and not grave.targets)
    local ghost = JustLevelGuides.ClassChain("linkens-sword", warrior,
        { [3844] = true, [3845] = true, [3908] = true, [3909] = true }, { [3912] = true }, { [3912] = true })
    check("after the elixir, Meet at the Grave says to stay a ghost",
        ghost[1] and ghost[1].questId == 3912 and ghost[1].kind == "turnin"
        and ghost[1].detail:find("Stay a ghost", 1, true))

    local gregan = findStep(chain, 3909, "use")
    check("The Videre Elixir offers Bait", gregan and gregan.item and gregan.item.id == 11141)
    local summon = findStep(chain, 4005, "use")
    local aquementas = findStep(chain, 4005, "kill")
    check("Aquementas offers the Book of Aquor and keeps the player in the circle",
        summon and summon.item and summon.item.id == 11169
        and summon.detail:find("Silvery Claws", 1, true) and summon.detail:find("Irontree Heart", 1, true)
        and aquementas and aquementas.detail:find("Stay inside the circle", 1, true))
    local blaze = findStep(chain, 3962, "kill")
    local finale = findStep(chain, 3962, "turnin")
    check("It's Dangerous to Go Alone keeps the Blazerunner instructions and reward choice",
        blaze and blaze.instruction and blaze.keepDetail and blaze.item and blaze.item.id == 11522
        and finale and finale.detail:find("Spirit of Aquementas", 1, true))
    local claws = findStep(chain, 4084, "kill")
    check("Silver Heart keeps its quest log counts", claws and not claws.instruction)

    local hordeChain = JustLevelGuides.ClassChain("linkens-sword", mage, {}, {}, {})
    check("horde Linken's Sword uses the same raft start",
        hordeChain[1] and hordeChain[1].questId == 3844 and hordeChain[1].map == 1449)

    local afterRaft = JustLevelGuides.ClassChain("linkens-sword", warrior, { [3844] = true }, {}, {})
    check("turning in the raft quest leads to A Small Pack",
        afterRaft[1] and afterRaft[1].questId == 3845 and afterRaft[1].kind == "pickup"
        and afterRaft[1].npcId == 161504)

    local done = {}
    for i = 1, #ids do
        done[ids[i]] = true
    end
    check("finishing It's Dangerous to Go Alone empties the chain",
        #JustLevelGuides.ClassChain("linkens-sword", warrior, done, {}, {}) == 0)
    check("quest 3962 finishes Linken's Sword of Mastery",
        JustLevelGuides.IsFinished(guide, warrior, done))

    do
        local saved = GetItemCount
        GetItemCount = function(id)
            return id == 11902 and 1 or 0
        end
        check("owning Linken's Sword of Mastery finishes the card",
            JustLevelGuides.IsFinished(guide, warrior, {}))
        GetItemCount = function(id)
            return id == 11904 and 1 or 0
        end
        check("owning Spirit of Aquementas finishes the card",
            JustLevelGuides.IsFinished(guide, mage, {}))
        GetItemCount = function(id)
            return id == 11905 and 1 or 0
        end
        check("owning only Linken's Boomerang does not finish the card",
            not JustLevelGuides.IsFinished(guide, priest, {}))
        GetItemCount = saved
    end
end

do
    local guide = JustLevelGuides.ById("magram-blade")
    local warrior = { class = "WARRIOR", faction = "Alliance" }
    local mage = { class = "MAGE", faction = "Horde" }
    local priest = { class = "PRIEST", faction = "Alliance" }
    check("Blade of the Magram Clan is an Extra card for every class",
        guide.group == "Extra" and not guide.attune and guide.item == 271796
        and guide.itemFinishes and guide.level == 35
        and guide.icon == "Interface\\Icons\\INV_Sword_07"
        and not guide.classes and not guide.class)
    check("warrior, mage, and priest can see Blade of the Magram Clan",
        JustLevelGuides.Matches(guide, warrior) and JustLevelGuides.Matches(guide, mage)
        and JustLevelGuides.Matches(guide, priest))
    check("slash finds Blade of the Magram Clan",
        JustLevelGuides.Find("blade of the magram clan").id == "magram-blade"
        and JustLevelGuides.Find("magram blade").id == "magram-blade"
        and JustLevelGuides.Find("magram sword").id == "magram-blade"
        and JustLevelGuides.Find("valley of bones").id == "magram-blade"
        and JustLevelGuides.Find("proof of concept").id == "magram-blade")

    local chain = JustLevelGuides.ClassChain("magram-blade", warrior, { [92743] = true }, {}, {})
    check("Blade of the Magram Clan starts at Valley of Bones",
        chain[1] and chain[1].questId == 92841 and chain[1].kind == "pickup")
    check("Blade of the Magram Clan stays open after A Conqueror's Crown",
        findStep(JustLevelGuides.ClassChain("magram-blade", warrior, { [92743] = true, [1382] = true }, {}, {}), 92841, "pickup") ~= nil)
    check("Blade of the Magram Clan stays when Valley of Bones is already in the log",
        findStep(JustLevelGuides.ClassChain("magram-blade", warrior, { [1382] = true }, { [92841] = true }, {}), 92841) ~= nil)
    check("Blade of the Magram Clan waits for A Conqueror's Crown",
        #JustLevelGuides.ClassChain("magram-blade", warrior, {}, {}, {}) == 0)
    local afterCrown = { [92743] = true, [92841] = true }
    local bonesOpen = JustLevelGuides.ClassChain("magram-blade", warrior, afterCrown, {}, {})
    check("Outcast Necromancers and Mountain of Bones open together after Valley of Bones",
        findStep(bonesOpen, 92846, "pickup") ~= nil and findStep(bonesOpen, 92844, "pickup") ~= nil
        and findStep(bonesOpen, 92847, "pickup") == nil)
    check("Corrupting Tears waits for both bone quests",
        findStep(JustLevelGuides.ClassChain("magram-blade", warrior,
            { [92743] = true, [92841] = true, [92846] = true }, {}, {}), 92847, "pickup") == nil
        and findStep(JustLevelGuides.ClassChain("magram-blade", warrior,
            { [92743] = true, [92841] = true, [92844] = true }, {}, {}), 92847, "pickup") == nil)
    check("Proof of Concept waits for Corrupting Tears",
        findStep(JustLevelGuides.ClassChain("magram-blade", warrior,
            { [92743] = true, [92841] = true, [92846] = true, [92844] = true }, {}, {}), 92873, "pickup") == nil
        and findStep(JustLevelGuides.ClassChain("magram-blade", warrior,
            { [92743] = true, [92841] = true, [92846] = true, [92844] = true, [92847] = true },
            {}, {}), 92873, "pickup") ~= nil)

    local ids = { 92841, 92846, 92844, 92847, 92873 }
    local listed = {}
    for i = 1, #guide.quests do
        listed[guide.quests[i].id] = true
    end
    local allPresent = #guide.quests == 5
    for i = 1, #ids do
        if not listed[ids[i]] then
            allPresent = false
        end
    end
    check("Blade of the Magram Clan lists the Valley of Bones chain", allPresent)

    local text = ""
    for i = 1, #chain do
        text = text .. tostring(chain[i].detail or "") .. "\n"
    end
    local bones = JustLevelGuides.ClassChain("magram-blade", warrior,
        { [92743] = true, [92841] = true }, {}, {})
    for i = 1, #bones do
        text = text .. tostring(bones[i].detail or "") .. "\n"
    end
    local tears = JustLevelGuides.ClassChain("magram-blade", warrior,
        { [92743] = true, [92841] = true, [92846] = true, [92844] = true }, { [92847] = true }, {})
    for i = 1, #tears do
        text = text .. tostring(tears[i].detail or "") .. "\n"
    end
    local proof = JustLevelGuides.ClassChain("magram-blade", warrior,
        { [92743] = true, [92841] = true, [92846] = true, [92844] = true, [92847] = true },
        { [92873] = true }, {})
    for i = 1, #proof do
        text = text .. tostring(proof[i].detail or "") .. "\n"
    end
    local finale = JustLevelGuides.ClassChain("magram-blade", warrior,
        { [92743] = true, [92841] = true, [92846] = true, [92844] = true, [92847] = true },
        { [92873] = true }, { [92873] = true })
    local proofTurnin = findStep(finale, 92873, "turnin")
    check("Blade of the Magram Clan walks bones, tears, the staff, and the reward choice",
        text:find("Honored", 1, true)
        and text:find("Magram Clan reputation guide", 1, true)
        and text:find("426 Gently Cursed Bones", 1, true)
        and text:find("Undead Ravagers", 1, true)
        and text:find("Valley Bone", 1, true)
        and text:find("6 Outcast Necromancers", 1, true)
        and text:find("3 Petrified Bark", 1, true)
        and text:find("45.2, 37.8", 1, true)
        and text:find("Trade 5 Carved Centaur Totems", 1, true)
        and text:find("3 Imbued Tears", 1, true)
        and not text:find("Warug sells", 1, true)
        and text:find("Rudimentary Necromancy Staff", 1, true)
        and text:find("Two raised skeletons", 1, true)
        and text:find("426 Well Cursed Bones", 1, true)
        and proofTurnin and proofTurnin.detail:find("Blade of the Magram Clan", 1, true)
        and proofTurnin.detail:find("Staff of Revelations", 1, true)
        and proofTurnin.detail:find("Desperate Barrier", 1, true))

    local staff = findStep(proof, 92873, "use")
    check("Proof of Concept offers the Rudimentary Necromancy Staff",
        staff and staff.instruction and staff.keepDetail and staff.item and staff.item.id == 254870)

    local done = { [92841] = true, [92846] = true, [92844] = true, [92847] = true, [92873] = true }
    check("finishing Proof of Concept empties the chain",
        #JustLevelGuides.ClassChain("magram-blade", warrior, done, {}, {}) == 0)
    check("quest 92873 finishes Blade of the Magram Clan",
        JustLevelGuides.IsFinished(guide, warrior, done))

    do
        local saved = GetItemCount
        GetItemCount = function(id)
            return id == 271796 and 1 or 0
        end
        check("owning Blade of the Magram Clan finishes the card",
            JustLevelGuides.IsFinished(guide, warrior, {}))
        GetItemCount = function(id)
            return id == 271797 and 1 or 0
        end
        check("owning Staff of Revelations finishes the card",
            JustLevelGuides.IsFinished(guide, mage, {}))
        GetItemCount = function(id)
            return id == 271798 and 1 or 0
        end
        check("owning Desperate Barrier finishes the card",
            JustLevelGuides.IsFinished(guide, priest, {}))
        GetItemCount = saved
    end
end
