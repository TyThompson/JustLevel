-- Class chains.

local function checkClassIcons()
    local classIconOk = true
    local classIconCount = 0
    local seenClassIcon = {}
    for i = 1, #JustLevelGuides.CLASS do
        local guide = JustLevelGuides.CLASS[i]
        local icon = JustLevelGuides.ClassIcon(guide.class)
        if guide.icon ~= icon or type(icon) ~= "string" then
            classIconOk = false
        else
            classIconCount = classIconCount + 1
            seenClassIcon[guide.class] = icon
        end
    end
    local classIconClasses = 0
    for _ in pairs(seenClassIcon) do
        classIconClasses = classIconClasses + 1
    end
    check("every class chain carries its class icon", classIconOk and classIconCount == #JustLevelGuides.CLASS and classIconClasses == 9)
    check("class icons are the class crests",
        JustLevelGuides.ById("class-3100-1").icon == "Interface\\Icons\\ClassIcon_Warrior"
        and seenClassIcon.WARRIOR == "Interface\\Icons\\ClassIcon_Warrior"
        and seenClassIcon.PALADIN == "Interface\\Icons\\ClassIcon_Paladin"
        and seenClassIcon.HUNTER == "Interface\\Icons\\ClassIcon_Hunter"
        and seenClassIcon.ROGUE == "Interface\\Icons\\ClassIcon_Rogue"
        and seenClassIcon.PRIEST == "Interface\\Icons\\ClassIcon_Priest"
        and seenClassIcon.SHAMAN == "Interface\\Icons\\ClassIcon_Shaman"
        and seenClassIcon.MAGE == "Interface\\Icons\\ClassIcon_Mage"
        and seenClassIcon.WARLOCK == "Interface\\Icons\\ClassIcon_Warlock"
        and seenClassIcon.DRUID == "Interface\\Icons\\ClassIcon_Druid"
        and JustLevelGuides.ClassIcon("DEATHKNIGHT") == nil
        and JustLevelGuides.ClassIcon(nil) == nil)
    check("a class tab keeps room beside its icon",
        JustLevelUI.TabWidth("Simple Letter", JustLevelGuides.ById("class-3100-1").icon) == JustLevelUI.TabWidth("Simple Letter") + 18)
end
checkClassIcons()

local bart = classGuides(human, "bartleby")
check("bartleby is the human defensive chain", #bart == 1 and bart[1].id == "class-1667-all")
check("horde warriors do not get bartleby", #classGuides(orc, "bartleby") == 0)

local defense = JustLevelGuides.ClassChain(bart[1].id, human, {}, {}, {})
check("defensive chain starts with the training letter", defense[1].map == 1453 and defense[1].kind == "pickup" and defense[1].questId == 1638)
check("defensive chain ends on Dead-tooth Jack", defense[#defense].questId == 1667)

local accepted = JustLevelGuides.ClassChain(bart[1].id, human, { [1638] = true }, { [1639] = true }, {})
check("an accepted bartleby quest skips the accept", accepted[1].questId == 1639 and accepted[1].kind == "turnin")

local defenseDone = { [1638] = true, [1639] = true, [1640] = true, [1665] = true, [1666] = true, [1667] = true }
check("a finished defensive chain is empty", #JustLevelGuides.ClassChain(bart[1].id, human, defenseDone, {}, {}) == 0)

do
    local function sameQuestIds(id, expected)
        local guide = JustLevelGuides.ById(id)
        if not guide or guide.id ~= id or #guide.quests ~= #expected then
            return false
        end
        for i = 1, #expected do
            if guide.quests[i].id ~= expected[i] then
                return false
            end
        end
        return true
    end
    local function rewardOf(id)
        local guide = JustLevelGuides.ById(id)
        return guide and guide.reward
    end

    check("the training letter opens the defensive chain", JustLevelGuides.ById("class-1638-all").id == "class-1667-all")
    local oldLetter = JustLevelGuides.ClassChain("class-1638-all", human, {}, {}, {})
    check("an old training tab still walks the chain", oldLetter[1] and oldLetter[1].questId == 1638 and oldLetter[#oldLetter].questId == 1667)
    local training = classGuides(human, "a warrior's training")
    check("search finds the training letter on the defensive chain", #training == 1 and training[1].id == "class-1667-all")
    check("the defensive chain is one card", sameQuestIds("class-1667-all", { 1638, 1639, 1640, 1665, 1666, 1667 }))

    local stance = rewardOf("class-1667-all")
    check("defensive stance sits beside the class icon",
        JustLevelGuides.ById("class-1667-all").icon == "Interface\\Icons\\ClassIcon_Warrior"
        and stance and stance.kind == "spell" and stance.id == 71)
    check("a reward icon widens the class tab",
        JustLevelUI.TabWidth("Dead-tooth Jack", JustLevelGuides.ById("class-1667-all").icon, JustLevelGuides.RewardTexture(stance))
            == JustLevelUI.TabWidth("Dead-tooth Jack") + 36)
    check("the other defensive chains teach the stance",
        rewardOf("class-1682-all") and rewardOf("class-1682-all").id == 71
        and rewardOf("class-1693-all") and rewardOf("class-1693-all").id == 71
        and rewardOf("class-1503-all") and rewardOf("class-1503-all").id == 71
        and rewardOf("class-1822-all") and rewardOf("class-1822-all").id == 71)
    check("a starter letter has no reward icon", rewardOf("class-3100-1") == nil)

    check("the charger quests are one card",
        JustLevelGuides.ById("class-7640-all").id == "class-7666-all"
        and JustLevelGuides.ById("class-7648-all").id == "class-7666-all"
        and sameQuestIds("class-7666-all", { 7637, 7639, 7640, 7641, 7642, 7648, 7643, 7644, 7646, 7647, 7666 }))
    local charger = rewardOf("class-7666-all")
    check("the charger card teaches summon charger", charger and charger.kind == "spell" and charger.id == 23215)
    check("the horse feed stays its own card", JustLevelGuides.ById("class-7645-all").id == "class-7645-all")

    check("the fel orb and infernal orb stay separate", JustLevelGuides.ById("class-4964-all").id ~= JustLevelGuides.ById("class-4975-all").id)
    check("each orb card keeps the cleansed orb lead-in",
        sameQuestIds("class-4964-all", { 4965, 1799, 4962, 4961, 4976, 4964 })
        and sameQuestIds("class-4975-all", { 4965, 1799, 4963, 4961, 4976, 4975 }))
    check("the cleansed orb card opens the fel orb", JustLevelGuides.ById("class-4976-all").id == "class-4964-all")

    check("the earth sapta stays its own card", JustLevelGuides.ById("class-1463-all").id == "class-1463-all")
    check("essence of the exile stays its own card", JustLevelGuides.ById("class-1714-all").id == "class-1714-all")
    check("whirlwind shows berserker stance", rewardOf("class-1792-all") and rewardOf("class-1792-all").kind == "spell" and rewardOf("class-1792-all").id == 2458)
    check("call of earth shows stoneskin totem", rewardOf("class-1518-all") and rewardOf("class-1518-all").id == 8071)
    check("call of air shows the air totem", rewardOf("class-1531-all") and rewardOf("class-1531-all").kind == "item" and rewardOf("class-1531-all").id == 5178)
    check("desperate prayer shows the spell", rewardOf("class-5634-5") and rewardOf("class-5634-5").id == 19338)
    check("desperate prayer is one card for every starter",
        JustLevelGuides.ById("class-5634-5").id == "class-5634-5"
        and JustLevelGuides.ById("class-5635-5").id ~= "class-5635-5"
        and JustLevelGuides.ById("class-5640-5").id ~= "class-5640-5"
        and sameQuestIds("class-5634-5", { 5634 })
        and #JustLevelGuides.ById("class-5634-5").quests[1].ids == 7)
    check("dreamwalker wristguards show the bracers", rewardOf("class-9093-all") and rewardOf("class-9093-all").kind == "item" and rewardOf("class-9093-all").id == 22495)
    check("mirror lake has no single reward", rewardOf("class-1861-all") == nil)
end

local priest = { class = "PRIEST", race = "Human", faction = "Alliance" }
local prayer = classGuides(priest, "desperate prayer")
check("desperate prayer is one priest chain", #prayer == 1 and prayer[1].id == "class-5634-5")
local atLaurena = { class = "PRIEST", race = "Human", faction = "Alliance", map = 1453, x = 0.386, y = 0.261 }
local humanPrayer = JustLevelGuides.ClassChain(prayer[1].id, atLaurena, {}, {}, {})
check("desperate prayer picks the starter you are standing on",
    humanPrayer[1] and humanPrayer[1].map == 1453 and humanPrayer[1].npcId == 376
    and humanPrayer[1].detail == "Speak to High Priestess Laurena in Stormwind.")
check("desperate prayer does not list every starter",
    humanPrayer[1] and not string.find(humanPrayer[1].detail or "", "Josetta", 1, true)
    and not string.find(humanPrayer[1].detail or "", "Rohan", 1, true)
    and not string.find(humanPrayer[1].title or "", "Josetta", 1, true))
local atRohan = { class = "PRIEST", race = "Human", faction = "Alliance", map = 1455, x = 0.247, y = 0.082 }
local nearRohan = JustLevelGuides.ClassChain(prayer[1].id, atRohan, {}, {}, {})
check("desperate prayer routes to the closest starter by travel",
    nearRohan[1] and nearRohan[1].map == 1455 and nearRohan[1].npcId == 11406
    and nearRohan[1].kind == "pickup")
local atJosetta = { class = "PRIEST", race = "Dwarf", faction = "Alliance", map = 1429, x = 0.433, y = 0.657 }
local nearJosetta = JustLevelGuides.ClassChain(prayer[1].id, atJosetta, {}, {}, {})
check("desperate prayer prefers Josetta when you are in Elwynn",
    nearJosetta[1] and nearJosetta[1].map == 1429 and nearJosetta[1].npcId == 377
    and nearJosetta[1].kind == "pickup")
check("any desperate prayer id finishes the card",
    #JustLevelGuides.ClassChain(prayer[1].id, priest, { [5639] = true }, {}, {}) == 0)

local trollPriest = { class = "PRIEST", race = "Troll", faction = "Horde" }
local shadow = classGuides(trollPriest, "shadowguard")
check("shadowguard is one troll priest chain", #shadow == 1 and shadow[1].id == "class-5642-128")
check("shadowguard is one card for every starter",
    JustLevelGuides.ById("class-5642-128").id == "class-5642-128"
    and JustLevelGuides.ById("class-5643-128").id ~= "class-5643-128"
    and JustLevelGuides.ById("class-5680-128").id ~= "class-5680-128"
    and JustLevelGuides.ById("class-5642-128").quests[1].id == 5642
    and #JustLevelGuides.ById("class-5642-128").quests[1].ids == 3)
local atUrkyo = { class = "PRIEST", race = "Troll", faction = "Horde", map = 1454, x = 0.356, y = 0.878 }
local urkyoShadow = JustLevelGuides.ClassChain(shadow[1].id, atUrkyo, {}, {}, {})
check("shadowguard talks to Ur'kyo when you are standing there",
    urkyoShadow[1] and urkyoShadow[1].npcId == 6018
    and urkyoShadow[1].detail == "Speak to Ur'kyo in Orgrimmar.")
local atWelsh = { class = "PRIEST", race = "Troll", faction = "Horde", map = 1456, x = 0.253, y = 0.153 }
local welshShadow = JustLevelGuides.ClassChain(shadow[1].id, atWelsh, {}, {}, {})
check("shadowguard routes to Miles Welsh when you are in Thunder Bluff",
    welshShadow[1] and welshShadow[1].npcId == 3044 and welshShadow[1].kind == "pickup")
check("any shadowguard id finishes the card",
    #JustLevelGuides.ClassChain(shadow[1].id, trollPriest, { [5680] = true }, {}, {}) == 0)
check("hex of weakness is one troll priest chain", #classGuides(trollPriest, "hex of weakness") == 1)
local undeadPriest = { class = "PRIEST", race = "Scourge", faction = "Horde" }
check("touch of weakness is one undead priest chain", #classGuides(undeadPriest, "touch of weakness") == 1)
check("devouring plague is one undead priest chain", #classGuides(undeadPriest, "devouring plague") == 1)
local nightPriest = { class = "PRIEST", race = "NightElf", faction = "Alliance" }
check("returning home is one night elf priest chain", #classGuides(nightPriest, "returning home") == 1)
check("elune's grace is one night elf priest chain", #classGuides(nightPriest, "elune's grace") == 1)
check("stars of elune stays its own night elf priest chain", #classGuides(nightPriest, "stars of elune") == 1)
local humanPriest = { class = "PRIEST", race = "Human", faction = "Alliance" }
check("arcane feedback is one human priest chain", #classGuides(humanPriest, "arcane feedback") == 1)
check("arcane feedback shows feedback",
    JustLevelGuides.ById("class-5676-1").reward and JustLevelGuides.ById("class-5676-1").reward.id == 19345)
local dwarfPriest = { class = "PRIEST", race = "Dwarf", faction = "Alliance" }
check("a lack of fear is one dwarf priest chain", #classGuides(dwarfPriest, "a lack of fear") == 1)
local orcShaman = { class = "SHAMAN", race = "Orc", faction = "Horde" }
check("call of air is one shaman chain", #classGuides(orcShaman, "call of air") == 1
    and JustLevelGuides.ById("class-1531-all").id == "class-1531-all"
    and #JustLevelGuides.ById("class-1531-all").quests[1].ids == 2)
local paladinA = { class = "PALADIN", race = "Human", faction = "Alliance" }
local valorPickup = classGuides(paladinA, "the tome of valor")
local valorCards = 0
for i = 1, #valorPickup do
    if valorPickup[i].name == "The Tome of Valor" then
        valorCards = valorCards + 1
    end
end
check("the tome of valor pickup is one paladin chain", valorCards == 1
    and JustLevelGuides.ById("class-1793-all").id == "class-1793-all"
    and #JustLevelGuides.ById("class-1793-all").quests[1].ids == 2)
local divinity = classGuides(paladinA, "tome of divinity")
local divinityBreadcrumbs = 0
for i = 1, #divinity do
    if divinity[i].name == "Tome of Divinity" then
        divinityBreadcrumbs = divinityBreadcrumbs + 1
    end
end
check("tome of divinity breadcrumbs are one human paladin chain", divinityBreadcrumbs == 1
    and #JustLevelGuides.ById("class-2998-1").quests[1].ids == 2)
check("lord grayson is one paladin chain", #classGuides(paladinA, "lord grayson") == 1)
check("tome of nobility keeps the reward step after the breadcrumbs",
    #classGuides(paladinA, "the tome of nobility") == 2
    and #JustLevelGuides.ById("class-4485-all").quests[1].ids == 2)

local affray = classGuides(orc, "the affray")
check("the affray is a warrior chain", #affray >= 1 and affray[1].class == "WARRIOR")
local orcAffray = JustLevelGuides.ClassChain(affray[1].id, orc, {}, {}, {})
check("an orc starts the affray in Orgrimmar", orcAffray[1].map == 1454 and orcAffray[1].kind == "pickup")
local humanAffray = JustLevelGuides.ClassChain(affray[1].id, human, {}, {}, {})
check("a human starts the affray in Stormwind", humanAffray[1].map == 1453 and humanAffray[1].kind == "pickup")

local warlock = { class = "WARLOCK", race = "Orc", faction = "Horde" }
local fel = classGuides({ class = "WARLOCK", race = "Human", faction = "Alliance" }, "felsteed")
check("felsteed is one warlock chain", #fel == 1)
local allianceFel = JustLevelGuides.ClassChain(fel[1].id, { class = "WARLOCK", race = "Human", faction = "Alliance" }, {}, {}, {})
check("alliance felsteed starts in Stormwind", allianceFel[1].map == 1453)
local hordeFel = JustLevelGuides.ClassChain(fel[1].id, warlock, {}, {}, {})
check("horde felsteed starts in Orgrimmar", hordeFel[1].map == 1454)
local dread = classGuides(warlock, "dreadsteed")
check("dreadsteed is one warlock chain", #dread == 1)
local dreadReward = JustLevelGuides.ById(dread[1].id)
check("dreadsteed teaches summon dreadsteed",
    dreadReward and dreadReward.reward and dreadReward.reward.id == 23161)
local function classQuestIds(id, expected)
    local guide = JustLevelGuides.ById(id)
    if not guide or guide.id ~= id or #guide.quests ~= #expected then
        return false
    end
    for i = 1, #expected do
        if guide.quests[i].id ~= expected[i] then
            return false
        end
    end
    return true
end
check("dreadsteed lists the outdoor reagents before Imp Delivery",
    classQuestIds(dread[1].id, { 7562, 7563, 7564, 7623, 7624, 7625, 7626, 7627, 7628, 7630, 7629, 7631 }))
do
    local paladinA = { class = "PALADIN", race = "Human", faction = "Alliance" }
    local cloak = classGuides(paladinA, "divine storm")
    check("the cloak chain is one alliance paladin card", #cloak == 1
        and classQuestIds(cloak[1].id, { 78088, 78089, 78090, 78091, 78092, 78093 }))
    local brother = classGuides(paladinA, "brother in need")
    check("the Aeonas chain stops after the Scarlet Monastery heal", #brother == 1
        and classQuestIds(brother[1].id, { 96438, 79939, 79940, 79945, 79946, 79963 }))
    local paladinH = { class = "PALADIN", race = "Scourge", faction = "Horde" }
    local orthasA = classGuides(paladinA, "necromancy")
    local orthasH = classGuides(paladinH, "necromancy")
    check("the Orthas chain is on both paladin factions",
        #orthasA == 1 and #orthasH == 1
        and classQuestIds(orthasA[1].id, { 84318, 84319, 84330 }))
end

do
    local function bindingKill(id)
        local guide = JustLevelGuides.ById(id)
        if not guide or not guide.quests then
            return nil
        end
        for i = 1, #guide.quests do
            local quest = guide.quests[i]
            if quest.name == "The Binding" and quest.objectives and quest.objectives[1] then
                return quest.objectives[1]
            end
        end
        return nil
    end
    local function near(a, b)
        return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 0.0005
    end
    local function atCircle(pin, map, x, y, npcId)
        return pin and pin.kind == "kill" and pin.map == map and near(pin.x, x) and near(pin.y, y) and pin.npcId == npcId
    end

    check("undercity voidwalker binds at Carendin's circle",
        atCircle(bindingKill("class-1471-all"), 1458, 0.866, 0.271, 5676))
    check("orgrimmar voidwalker binds in Neeru's tent",
        atCircle(bindingKill("class-1504-all"), 1454, 0.494, 0.500, 5676))
    check("stormwind voidwalker binds in Gakin's crypt",
        atCircle(bindingKill("class-1689-all"), 1453, 0.391, 0.844, 5676))
    check("undercity succubus binds at Carendin's circle",
        atCircle(bindingKill("class-1474-all"), 1458, 0.866, 0.271, 5677))
    check("orgrimmar succubus binds in Neeru's tent",
        atCircle(bindingKill("class-1513-all"), 1454, 0.494, 0.500, 5677))
    check("stormwind succubus binds in Gakin's crypt",
        atCircle(bindingKill("class-1739-all"), 1453, 0.391, 0.844, 5677))
    check("horde felhunter binds at Strahad's circle",
        atCircle(bindingKill("class-1795-178"), 1413, 0.626, 0.353, 6268))
    check("alliance felhunter binds at Strahad's circle",
        atCircle(bindingKill("class-1795-77"), 1413, 0.626, 0.353, 6268))

    local gakin = JustLevelGuides.ById("class-1689-all")
    local binding = gakin and gakin.quests and gakin.quests[#gakin.quests]
    check("stormwind Binding turns in at Forever Gakin",
        binding and binding.id == 1689
            and near(binding.ends.x, 0.392) and near(binding.ends.y, 0.852)
            and binding.ends.npcId == 6122)
    check("stormwind Binding carries Bloodstone Choker",
        binding and binding.item and binding.item.id == 6928
            and binding.item.name == "Bloodstone Choker")

    local function bindingQuest(id)
        local guide = JustLevelGuides.ById(id)
        if not guide or not guide.quests then
            return nil
        end
        for i = 1, #guide.quests do
            if guide.quests[i].name == "The Binding" then
                return guide.quests[i]
            end
        end
        return nil
    end
    check("undercity voidwalker Binding carries Runes of Summoning",
        (bindingQuest("class-1471-all") or {}).item
            and bindingQuest("class-1471-all").item.id == 6284)
    check("orgrimmar voidwalker Binding carries Glyphs of Summoning",
        (bindingQuest("class-1504-all") or {}).item
            and bindingQuest("class-1504-all").item.id == 7464)

    local chain = JustLevelGuides.ClassChain("class-1689-all", { faction = "Alliance", class = "WARLOCK" }, {}, { [1689] = true }, {})
    local kill
    for i = 1, #chain do
        if chain[i].kind == "kill" and chain[i].questId == 1689 then
            kill = chain[i]
            break
        end
    end
    check("ClassChain Binding kill step carries Bloodstone Choker",
        kill and kill.item and kill.item.id == 6928 and kill.item.name == "Bloodstone Choker")
end

local nextId = JustLevelGuides.NextClass(human, {})
local nextGuide = JustLevelGuides.ById(nextId)
check("the next class chain is the lowest level one", nextGuide.class == "WARRIOR" and nextGuide.level == 1)

function hasIndex(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

do
    local paladin = { class = "PALADIN", race = "Scourge", faction = "Horde" }
    local guide = JustLevelGuides.ById("class-95140-16")
    local blade
    for q = 1, #guide.quests do
        if guide.quests[q].id == 95036 then
            blade = guide.quests[q]
            break
        end
    end
    local korAt, bladeAt, talentAt
    for q = 1, #guide.quests do
        local questId = guide.quests[q].id
        if questId == 95036 then
            bladeAt = q
        elseif questId == 95042 then
            korAt = q
        elseif questId == 95111 then
            talentAt = q
        end
    end
    check("seeking the kor gem sits on the old fire-eye guide after the blade and before the next quest",
        bladeAt and korAt == bladeAt + 1 and talentAt == korAt + 1
        and guide.quests[korAt].starts.npcId == 259649
        and guide.quests[korAt].ends.npcId == 259649
        and guide.quests[korAt].objectives and guide.quests[korAt].objectives[1].kind == "item")
    check("moon-kissed blade note lists each material",
        blade and blade.note == "Whitestone Oak Lumber (Deadmines, drops from goblins; need Trevan note in bag)\nEnchanted Silver Ingot (Shadowfang Keep, next to Arugal)\nPurified Kor Gem (Quest: Seeking the Kor Gem)\nTrevan's Weapon Notes (Trevan dialogue)")
    check("moon-kissed blade note leaves the pathing instruction off the card",
        blade and not blade.note:find("-------", 1, true)
        and not blade.note:find("depending on what we need", 1, true)
        and not blade.note:find("Gather these items:", 1, true)
        and not blade.note:find("\n- ", 1, true))
    check("the gather note wraps as its own lines",
        JustLevelUI.DetailWrapLines(blade.note, 180, function(piece)
            return #piece * 6
        end) > 4)

    local savedCount = GetItemCount
    local bags = {}
    GetItemCount = function(id)
        return bags[id] or 0
    end
    local logged = { [95036] = true }
    local function gatherStep()
        local steps = JustLevelGuides.ClassChain("class-95140-16", paladin, {}, logged, {})
        for i = 1, #steps do
            if steps[i].questId == 95036 and steps[i].gatherQuest then
                return steps[i]
            end
        end
        return nil
    end
    local fresh = JustLevelGuides.ClassChain("class-95140-16", paladin, {}, {}, {})
    local korBeforeBlade = false
    for i = 1, #fresh do
        if fresh[i].questId == 95042 then
            korBeforeBlade = true
        end
    end
    check("seeking the kor gem stays off the old fire-eye guide until the blade is accepted",
        not korBeforeBlade)
    local missing = gatherStep()
    check("moon-kissed blade paths to seeking the kor gem while the gem is missing",
        missing and missing.map == 1440 and missing.kind == "pickup" and missing.npcId == 259649
        and not missing.detail:find("Gather these items:", 1, true)
        and missing.detail:find("|r0/1 Whitestone Oak Lumber (Deadmines, drops from goblins; need Trevan note in bag)", 1, true)
        and not missing.detail:find("·", 1, true)
        and missing.detail:find("|cff73edb8", 1, true) == nil
        and missing.keepDetail
        and not JustLevelUI.ShowsQuestObjectives(missing))
    local missingPin = missing and JustLevelFilter.PinLabel(missing)
    check("a fresh gather waypoint names the missing gem and prints no color code",
        missingPin and missingPin:find("Purified Kor Gem", 1, true)
        and not missingPin:find("Whitestone Oak Lumber", 1, true)
        and not missingPin:find("|c", 1, true)
        and not missingPin:find("|r", 1, true))
    bags[267454] = 1
    bags[6994] = 1
    local partial = gatherStep()
    check("a finished gather line turns the same green as other objectives",
        partial and partial.detail:find("|cff73edb81/1 Whitestone Oak Lumber (Deadmines, drops from goblins; need Trevan note in bag)|r", 1, true)
        and partial.detail:find("|cff73edb81/1 Trevan's Weapon Notes (Trevan dialogue)|r", 1, true)
        and partial.detail:find("|r0/1 Enchanted Silver Ingot (Shadowfang Keep, next to Arugal)", 1, true)
        and partial.detail:find("|r0/1 Purified Kor Gem (Quest: Seeking the Kor Gem)", 1, true)
        and not partial.detail:find("·", 1, true)
        and not partial.detail:find("Gather these items:", 1, true))
    local leaked = partial and JustLevelFilter.ObjectiveLabel(partial.detail)
    check("the gather card label strips the leaked color code",
        leaked and not leaked:find("|c", 1, true) and not leaked:find("|cff73edb", 1, true)
        and not leaked:find("|r", 1, true))
    local partialPin = partial and JustLevelFilter.PinLabel(partial)
    local partialStop = partial and JustLevelFilter.RouteStop(partial)
    check("the gather waypoint hides materials already in bags",
        partialPin and not partialPin:find("Whitestone Oak Lumber", 1, true)
        and not partialPin:find("Trevan's Weapon Notes", 1, true)
        and partialPin:find("Purified Kor Gem", 1, true)
        and not partialPin:find("|c", 1, true)
        and not partialPin:find("|cff73edb", 1, true)
        and partialStop and partialStop.title == partialPin)
    bags[267454] = nil
    bags[6994] = nil
    local savedObjectives = C_QuestLog
    C_QuestLog = {
        GetQuestObjectives = function(questId)
            if questId ~= 95036 then
                return {}
            end
            return {
                { text = "Collect the note from Trevan: 1/1", numFulfilled = 1, numRequired = 1, finished = true },
                { text = "Whitestone Oak Lumber: 0/1", numFulfilled = 0, numRequired = 1, finished = false },
                { text = "Enchanted Silver Ingot: 0/1", numFulfilled = 0, numRequired = 1, finished = false },
                { text = "Purified Kor Gem: 0/1", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end,
    }
    local fromLog = gatherStep()
    check("a finished quest-log gather line turns green before the bag count",
        fromLog and fromLog.detail:find("|cff73edb81/1 Trevan's Weapon Notes (Trevan dialogue)|r", 1, true)
        and fromLog.detail:find("|r0/1 Whitestone Oak Lumber (Deadmines, drops from goblins; need Trevan note in bag)", 1, true)
        and not fromLog.detail:find("Gather these items:", 1, true))
    C_QuestLog = savedObjectives
    local korSteps = JustLevelGuides.ClassChain("class-95140-16", paladin, {}, logged, {})
    local korPickup, korItem, korTurnin, bladeTurnin
    for i = 1, #korSteps do
        local step = korSteps[i]
        if step.questId == 95042 and step.kind == "pickup" then
            korPickup = i
        elseif step.questId == 95042 and step.kind == "item" then
            korItem = i
        elseif step.questId == 95042 and step.kind == "turnin" then
            korTurnin = i
        elseif step.questId == 95036 and step.kind == "turnin" then
            bladeTurnin = i
        end
    end
    check("seeking the kor gem lists pickup, the gem, and the turn-in before the blade turn-in",
        korPickup and korItem and korTurnin and korPickup < korItem and korItem < korTurnin
        and (not bladeTurnin or korTurnin < bladeTurnin)
        and korSteps[korPickup].npcId == 259649
        and korSteps[korItem].map == 1440 and korSteps[korItem].x == 0.136
        and korSteps[korTurnin].npcId == 259649
        and korSteps[korPickup].detail == "Accept it from Ulric Frostveil"
        and korSteps[korTurnin].detail == "Turn it in to Ulric Frostveil"
        and korSteps[korPickup - 1] and korSteps[korPickup - 1].gatherQuest)
    logged[95042] = true
    local hunting = gatherStep()
    check("an accepted kor gem quest paths to the naga",
        hunting and hunting.map == 1440 and hunting.kind == "item" and hunting.x == 0.136)
    bags[6995] = 1
    local purify = gatherStep()
    check("a corrupted kor gem paths back to ulric",
        purify and purify.kind == "turnin" and purify.npcId == 259649)
    bags[6995] = nil
    bags[272448] = 1
    logged[95042] = nil
    local lumber = gatherStep()
    check("with the gem in bags the blade paths to the deadmines",
        lumber and lumber.map == 1436 and lumber.kind == "item" and lumber.x == 0.425)
    bags[6994] = 1
    local ingot = gatherStep()
    check("with the lumber held the blade paths to shadowfang keep",
        ingot and ingot.map == 1421 and ingot.kind == "object" and ingot.y == 0.678)
    bags[267361] = 1
    local notes = gatherStep()
    check("with the dungeon parts held the blade paths to trevan for the notes",
        notes and notes.kind == "talk" and notes.npcId == 248840)
    bags[267454] = 1
    local ready = JustLevelGuides.ClassChain("class-95140-16", paladin, {}, { [95036] = true }, { [95036] = true })
    local turnin
    for i = 1, #ready do
        if ready[i].questId == 95036 then
            turnin = ready[i]
        end
    end
    check("a ready moon-kissed blade turns in to trevan",
        turnin and turnin.kind == "turnin" and turnin.npcId == 248840)
    local readySteps = JustLevelGuides.ClassChain("class-95140-16", paladin, {}, { [95036] = true }, { [95036] = true })
    local readyKor, readyBlade
    for i = 1, #readySteps do
        if readySteps[i].questId == 95042 and not readyKor then
            readyKor = i
        elseif readySteps[i].questId == 95036 and readySteps[i].kind == "turnin" then
            readyBlade = i
        end
    end
    check("a ready blade still lists seeking the kor gem before its turn-in",
        readyKor and readyBlade and readyKor < readyBlade)
    bags[272448] = nil
    bags[6994] = nil
    bags[267361] = nil
    bags[267454] = nil
    local live = { gatherStep() }
    bags[272448] = 1
    local moved = JustLevelGuides.RetargetGather(live, { [95036] = true }, {}, {})
    check("looting the gem retargets the open blade step",
        moved and live[1].map == 1436 and live[1].kind == "item"
        and live[1].detail:find("|cff73edb81/1 Purified Kor Gem (Quest: Seeking the Kor Gem)|r", 1, true)
        and live[1].detail:find("|r0/1 Whitestone Oak Lumber", 1, true))
    GetItemCount = savedCount
end

do
    local function bladeSteps()
        return {
            { detail = "Collect the note from Trevan", questObjectives = { {}, {} } },
            { detail = "Whitestone Oak Lumber", questObjectives = { {}, {} } },
            { detail = "Enchanted Silver Ingot", questObjectives = { {}, {} } },
            { detail = "Purified Kor Gem", questObjectives = { {}, {} } },
        }
    end
    local mines = JustLevelGuides.ScopeDungeonGather("deadmines", 95036, bladeSteps())
    check("the deadmines guide keeps only the lumber objective",
        #mines == 1 and mines[1].detail == "Whitestone Oak Lumber"
        and mines[1].keepDetail and mines[1].dungeonGather == "Whitestone Oak Lumber"
        and mines[1].questObjectives == nil)
    local keep = JustLevelGuides.ScopeDungeonGather("sfk", 95036, bladeSteps())
    check("shadowfang keep keeps only the ingot objective",
        #keep == 1 and keep[1].detail == "Enchanted Silver Ingot" and keep[1].keepDetail)
    local other = JustLevelGuides.ScopeDungeonGather("bfd", 95036, bladeSteps())
    check("another instance lists no moon-kissed gather objective", #other == 0)
    local plain = bladeSteps()
    check("other quests stay on every objective",
        JustLevelGuides.ScopeDungeonGather("deadmines", 6, plain) == plain and #plain == 4)
end
