-- Instance key chains.

do
    local keyByFile = {
        WorkshopKey = { "workshop-key" },
        DalaranSewerKey = { "dalaran-sewer-key" },
        Celebras = { "celebras" },
        Shadowforge = { "shadowforge" },
        CrescentKey = { "crescent-key" },
        Scholomance = { "scholo-alliance", "scholo-horde" },
        SealOfAscension = { "seal-of-ascension" },
        KeyToTheCity = { "key-to-the-city" },
    }
    local names = {}
    for name in toc:gmatch("Keys/([%w_]+%.lua)") do
        names[#names + 1] = name
    end
    local apiAt = toc:find("JustLevelKeys.lua", 1, true)
    local keysOk = #names == 8 and apiAt ~= nil
    for i = 1, #names do
        local base = names[i]:match("^([%w_]+)%.lua$")
        local ids = keyByFile[base]
        local fileAt = toc:find("Keys/" .. names[i], 1, true)
        if not ids or not fileAt or fileAt < apiAt then
            keysOk = false
        else
            for j = 1, #ids do
                local guide = JustLevelGuides.ById(ids[j])
                if guide.id ~= ids[j] or guide.group ~= "Keys" or not guide.key or type(guide.item) ~= "number" then
                    keysOk = false
                end
            end
        end
    end
    check("toc loads the Keys folder", keysOk)
end

local alliancePlayer = { faction = "Alliance" }
local hordePlayer = { faction = "Horde" }

local bothScholo = guideIds(nil, "scholomance")
check("both scholo key chains show until a character is known",
    hasId(bothScholo, "scholo-alliance") and hasId(bothScholo, "scholo-horde"))

local allianceKeys = guideIds(alliancePlayer, "keys")
local hordeKeys = guideIds(hordePlayer, "keys")
check("alliance keys hide the horde scholo chain",
    hasId(allianceKeys, "scholo-alliance") and not hasId(allianceKeys, "scholo-horde")
    and hasId(allianceKeys, "shadowforge") and hasId(allianceKeys, "seal-of-ascension"))
check("horde keys hide the alliance scholo chain",
    hasId(hordeKeys, "scholo-horde") and not hasId(hordeKeys, "scholo-alliance")
    and hasId(hordeKeys, "crescent-key") and hasId(hordeKeys, "workshop-key"))

local scholo = JustLevelGuides.ClassChain("scholo-alliance", alliancePlayer, {}, {}, {})
check("alliance scholo starts at Chillwind",
    scholo[1].kind == "pickup" and scholo[1].questId == 5533 and scholo[1].map == 1422)
check("skeletal fragments are next", findStep(scholo, 5537, "pickup") ~= nil)
local forged = findStep(scholo, 5801, "object")
check("the unfinished key is forged at Fire Plume Ridge",
    forged and forged.map == 1449 and forged.x > 0.48 and forged.x < 0.50)
check("araj ends the mold chain", findStep(scholo, 5803, "kill") ~= nil)
check("the skeleton key is the last turn-in", findStep(scholo, 5505, "talk") ~= nil)

local scholoDone = {}
local scholoGuide = JustLevelGuides.ById("scholo-alliance")
for i = 1, #scholoGuide.quests do
    scholoDone[scholoGuide.quests[i].id] = true
end
check("a finished scholo chain is empty",
    #JustLevelGuides.ClassChain("scholo-alliance", alliancePlayer, scholoDone, {}, {}) == 0)
check("finishing scholo moves it to Completed",
    JustLevelGuides.IsFinished(scholoGuide, alliancePlayer, scholoDone))

local shadow = JustLevelGuides.ClassChain("shadowforge", alliancePlayer, {}, {}, {})
check("shadowforge starts with Franclorn",
    shadow[1].kind == "talk" and shadow[1].questId == 3801 and shadow[1].map == 1428)
check("fineous is inside the mountain",
    findStep(shadow, 3802, "kill") and findStep(shadow, 3802, "kill").map == 1428)

local seal = JustLevelGuides.ClassChain("seal-of-ascension", alliancePlayer, {}, {}, {})
check("the seal starts at the infiltrator",
    seal[1].kind == "pickup" and seal[1].questId == 4742)
check("emberstrife forges the seal",
    findStep(seal, 4743, "kill") and findStep(seal, 4743, "kill").map == 1445)

local crescent = JustLevelGuides.ClassChain("crescent-key", alliancePlayer, {}, {}, {})
check("the crescent key is a pusillin kill",
    #crescent >= 1 and crescent[1].kind == "kill" and crescent[1].map == 1444)
check("a missing crescent key stays open",
    not JustLevelGuides.IsFinished(JustLevelGuides.ById("crescent-key"), alliancePlayer, {}))

do
    local saved = GetItemCount
    GetItemCount = function(id)
        return id == 18249 and 1 or 0
    end
    check("owning the crescent key finishes the card",
        JustLevelGuides.IsFinished(JustLevelGuides.ById("crescent-key"), alliancePlayer, {}))
    GetItemCount = saved
end

check("slash finds the shadowforge key", JustLevelGuides.Find("shadowforge").id == "shadowforge")
check("slash finds the seal of ascension", JustLevelGuides.Find("ubrs").id == "seal-of-ascension")
check("slash finds the workshop key", JustLevelGuides.Find("gnomer key").id == "workshop-key")

local celebras = JustLevelGuides.ClassChain("celebras", alliancePlayer, {}, {}, {})
check("celebras starts with Cavindra",
    celebras[1].kind == "pickup" and celebras[1].questId == 7044 and celebras[1].map == 1443)

do
    local expected = {
        ["workshop-key"] = 6893,
        ["dalaran-sewer-key"] = 277507,
        celebras = 17191,
        shadowforge = 11000,
        ["crescent-key"] = 18249,
        ["scholo-alliance"] = 13704,
        ["scholo-horde"] = 13704,
        ["seal-of-ascension"] = 12344,
        ["key-to-the-city"] = 12382,
    }
    local ok, count = true, 0
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.group == "Keys" then
            count = count + 1
            if expected[guide.id] ~= guide.item or type(guide.icon) ~= "string" then
                ok = false
            end
        end
    end
    check("every Keys guide carries its key item icon", ok and count == 9)
end

do
    local id = "dalaran-sewer-key"
    local guide = JustLevelGuides.ById(id)
    local function order(steps)
        local out = {}
        for i = 1, #steps do
            out[i] = steps[i].questId .. ":" .. steps[i].kind
        end
        return table.concat(out, " ")
    end

    check("both factions see the dalaran sewer key",
        hasId(allianceKeys, id) and hasId(hordeKeys, id))
    check("slash finds the dalaran sewer key", JustLevelGuides.Find("dalaran key").id == id)

    local alliance = JustLevelGuides.ClassChain(id, alliancePlayer, {}, {}, {})
    check("alliance dalaran sewer key walks An Alarming Request to Heart of Disruption",
        order(alliance) == "92432:pickup 92432:turnin 92458:pickup")
    check("alliance dalaran sewer key starts with Emissary Jacques",
        alliance[1].npcId == 247264 and alliance[1].map == 1424)
    check("alliance dalaran sewer key ends at Modera",
        alliance[2].npcId == 269127 and alliance[3].npcId == 269127 and alliance[3].map == 1421
        and alliance[3].detail:find("Dalaran Sewer Key", 1, true) ~= nil)

    local horde = JustLevelGuides.ClassChain(id, hordePlayer, {}, {}, {})
    check("horde dalaran sewer key does Prison Break In and Key to the City on one trip",
        order(horde) == "544:pickup 93680:pickup 544:kill 544:kill 544:kill 544:kill 93680:object "
            .. "544:turnin 93680:turnin 545:pickup 545:kill 545:kill 545:turnin "
            .. "92434:pickup 92434:turnin 96984:pickup")
    check("horde dalaran sewer key starts with Magus Wordeen Voidglare",
        horde[1].npcId == 2410 and horde[1].map == 1424)
    local locker = findStep(horde, 93680, "object")
    check("the grimy key comes from Warden's Footlocker",
        locker and locker.map == 1416 and locker.instruction and locker.detail:find("Grimy Key", 1, true) ~= nil)
    local blood = findStep(horde, 92434, "turnin")
    check("blood in the streets goes to Modera", blood and blood.npcId == 269127 and blood.map == 1421)

    local midway = JustLevelGuides.ClassChain(id, hordePlayer, {}, { [544] = true, [93680] = true }, { [544] = true })
    check("a finished Prison Break In waits for the grimy key",
        midway[1].questId == 93680 and midway[1].kind == "object"
        and midway[2].questId == 544 and midway[2].kind == "turnin")
    local patrolsOpen = JustLevelGuides.ClassChain(id, hordePlayer,
        { [544] = true, [93680] = true }, { [545] = true, [92434] = true }, {})
    check("the dalaran sewer key finishes Dalaran Patrols before an accepted Blood in the Streets",
        order(patrolsOpen) == "545:kill 545:kill 545:turnin 92434:turnin 96984:pickup")
    local alone = JustLevelGuides.ClassChain(id, hordePlayer, { [544] = true }, {}, {})
    check("key to the city still leads once Prison Break In is done",
        alone[1].questId == 93680 and alone[1].kind == "pickup" and alone[4].questId == 545)

    local _, allianceTotal = JustLevelGuides.CountChainProgress(id, alliancePlayer, {}, {}, {})
    local _, hordeTotal = JustLevelGuides.CountChainProgress(id, hordePlayer, {}, {}, {})
    check("dalaran sewer key progress counts only this faction",
        allianceTotal == #alliance and hordeTotal == #horde)

    check("the dalaran sewer key stays open before Heart of Disruption",
        not JustLevelGuides.IsFinished(guide, alliancePlayer, { [92432] = true }))
    check("a turned-in Heart of Disruption finishes the alliance dalaran sewer key",
        JustLevelGuides.IsFinished(guide, alliancePlayer, { [92432] = true, [92458] = true }))
    check("a turned-in Heart of Disruption finishes the horde dalaran sewer key",
        JustLevelGuides.IsFinished(guide, hordePlayer, {
            [544] = true, [93680] = true, [545] = true, [92434] = true, [96984] = true,
        }))

    local saved = GetItemCount
    GetItemCount = function(itemId)
        return itemId == 277507 and 1 or 0
    end
    check("holding the dalaran sewer key finishes the card",
        JustLevelGuides.IsFinished(guide, hordePlayer, {}))
    GetItemCount = saved

    local prior = { [544] = true, [93680] = true, [545] = true, [92434] = true }
    local accepted, hordeTotal = JustLevelGuides.CountChainProgress(id, hordePlayer, prior, { [96984] = true }, {})
    check("accepting Heart of Disruption leaves the horde sewer key one step short",
        accepted == 15 and hordeTotal == 16
        and #JustLevelGuides.ClassChain(id, hordePlayer, prior, { [96984] = true }, {}) == 0
        and not JustLevelGuides.IsFinished(guide, hordePlayer, prior))
    local allianceAccepted, allianceTotal = JustLevelGuides.CountChainProgress(id, alliancePlayer, { [92432] = true }, { [92458] = true }, {})
    check("accepting Heart of Disruption leaves the alliance sewer key one step short",
        allianceAccepted == 2 and allianceTotal == 3
        and not JustLevelGuides.IsFinished(guide, alliancePlayer, { [92432] = true }))

    local previousCount = GetItemCount
    local previousCItem = C_Item
    local previousContainer = C_Container
    GetItemCount = function()
        return 0
    end
    C_Item = {
        GetItemCount = function()
            return 0
        end,
    }
    C_Container = {
        GetContainerNumSlots = function(bag)
            if bag == -1 then
                return 4
            end
            return 0
        end,
        GetContainerItemID = function(bag, slot)
            if bag == -1 and slot == 1 then
                return 277507
            end
        end,
    }
    check("a dalaran sewer key on the keyring finishes the horde card",
        JustLevelGuides.HasItem(277507) and JustLevelGuides.IsFinished(guide, hordePlayer, prior))
    local held, heldTotal = JustLevelGuides.CountChainProgress(id, hordePlayer, prior, { [96984] = true }, {})
    check("a keyring dalaran sewer key fills horde step progress",
        held == 16 and heldTotal == 16)
    GetItemCount = previousCount
    C_Item = previousCItem
    C_Container = previousContainer
end
