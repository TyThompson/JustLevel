-- Instance key chains.

do
    local keyByFile = {
        WorkshopKey = { "workshop-key" },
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
    local keysOk = #names == 7 and apiAt ~= nil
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
    check("every Keys guide carries its key item icon", ok and count == 8)
end
