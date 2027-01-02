-- Travel times and walking.

function checkTravel()
    JustLevelTravel.Reset()
    local previousStub = LibStub
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousFind = EasyFind
    local hbdCalls = { zone = 0 }
    local hbd = {
        GetWorldCoordinatesFromZone = function(_, x, y, map)
            hbdCalls.zone = hbdCalls.zone + 1
            if map == 9001 then
                return nil
            end
            if map == 1429 then
                return 1000 + (x or 0) * 1000, 2000 + (y or 0) * 1000, 0
            end
            return nil
        end,
        GetZoneDistance = function()
            error("zone distance")
        end,
    }
    LibStub = function(name, silent)
        if name == "HereBeDragons-2.0" then
            return hbd
        end
        if silent then
            return nil
        end
        error("missing " .. tostring(name))
    end
    local stormwind = { map = 1453, x = 0.663, y = 0.627, wx = -8840.6, wy = 489.7, continent = 0 }
    local westfall = { map = 1436, x = 0.566, y = 0.527, wx = -10628.9, wy = 1036.7, continent = 0 }
    local walked = JustLevelTravel.Seconds(stormwind, westfall, { speed = 7 })
    local known = { ids = { [2] = true, [4] = true }, names = {} }
    local flown = JustLevelTravel.Seconds(stormwind, westfall, {
        speed = 7,
        faction = "Alliance",
        class = "WARRIOR",
        known = known,
    })
    check("a walk is world yards over run speed", walked and math.abs(walked - (JustLevelFlights.FlightSeconds(stormwind, westfall) * 32 / 7)) < 0.05)
    local previousSpeed = GetUnitSpeed
    local previousAccess = canaccessvalue
    local previousLevel = UnitLevel
    local previousClass = UnitClass
    local previousSpell = C_Spell
    local previousBook = C_SpellBook
    local previousPlayerSpell = IsPlayerSpell
    local previousSkill = C_SkillInfo
    local previousTraits = C_Traits
    local previousClassTalents = C_ClassTalents
    local previousSpec = C_SpecializationInfo
    GetUnitSpeed = function()
        return 0
    end
    canaccessvalue = function()
        return true
    end
    UnitLevel = function()
        return 20
    end
    UnitClass = function()
        return "Warrior", "WARRIOR"
    end
    C_Spell = nil
    C_SpellBook = nil
    IsPlayerSpell = nil
    C_SkillInfo = nil
    check("a standing warrior keeps the run rate", JustLevelTravel.RunSpeed() == 7)
    local standingWalk = JustLevelTravel.Seconds(stormwind, westfall, { faction = "Alliance" })
    check("a standing character is priced at the maximum speed they can reach",
        standingWalk and walked and math.abs(standingWalk - walked) < 0.05)
    GetUnitSpeed = function()
        return 14
    end
    check("live mount speed does not replace the standing maximum", JustLevelTravel.RunSpeed() == 7)
    GetUnitSpeed = function()
        error("tainted")
    end
    check("a failed live speed read does not change the maximum", JustLevelTravel.RunSpeed() == 7)
    canaccessvalue = function()
        return false
    end
    UnitLevel = function()
        return 40
    end
    C_SkillInfo = {
        GetSkillLineInfoByID = function()
            return { rank = 150 }
        end,
    }
    check("a secret riding rank stays the run rate", JustLevelTravel.RunSpeed() == 7)
    canaccessvalue = function()
        return true
    end
    GetUnitSpeed = function()
        return 0
    end
    local knownSpells = {}
    C_Spell = {
        GetSpellIDForSpellIdentifier = function(name)
            local ids = {
                ["Aspect of the Cheetah"] = 5118,
                ["Travel Form"] = 783,
                ["Ghost Wolf"] = 2645,
                ["Cat Form"] = 768,
                ["Apprentice Riding"] = 33388,
                ["Journeyman Riding"] = 33391,
            }
            return ids[name]
        end,
        GetSpellInfo = function(name)
            local id = C_Spell.GetSpellIDForSpellIdentifier(name)
            if id then
                return { name = name, spellID = id }
            end
        end,
    }
    C_SpellBook = {
        IsSpellKnown = function(spellId)
            return knownSpells[spellId] == true
        end,
        FindSpellBookSlotForSpell = function(name)
            local id = C_Spell.GetSpellIDForSpellIdentifier(name)
            if id and knownSpells[id] then
                return 1
            end
        end,
    }
    UnitLevel = function()
        return 25
    end
    UnitClass = function()
        return "Hunter", "HUNTER"
    end
    knownSpells[5118] = true
    check("a standing hunter with Aspect of the Cheetah uses that speed",
        JustLevelTravel.RunSpeed() == JustLevelTravel.CHEETAH_YARDS_PER_SECOND)
    knownSpells[5118] = nil
    check("a hunter without Aspect of the Cheetah keeps the run rate", JustLevelTravel.RunSpeed() == 7)
    UnitClass = function()
        return "Druid", "DRUID"
    end
    knownSpells[783] = true
    check("a standing druid with Travel Form uses that speed",
        JustLevelTravel.RunSpeed() == JustLevelTravel.FORM_YARDS_PER_SECOND)
    UnitLevel = function()
        return 39
    end
    check("a level 39 druid dump reads Travel Form",
        JustLevelTravel.SpeedLine() == "Max run speed: 140% Travel Form")
    UnitLevel = function()
        return 25
    end
    knownSpells[783] = nil
    check("a druid without Travel Form keeps the run rate", JustLevelTravel.RunSpeed() == 7)
    UnitClass = function()
        return "Shaman", "SHAMAN"
    end
    knownSpells[2645] = true
    check("a standing shaman with Ghost Wolf uses that speed",
        JustLevelTravel.RunSpeed() == JustLevelTravel.FORM_YARDS_PER_SECOND)
    knownSpells[2645] = nil
    UnitClass = function()
        return "Hunter", "HUNTER"
    end
    knownSpells[5118] = true
    UnitLevel = function()
        return 40
    end
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelTravel.RIDING_SKILL_ID then
                return { name = "Riding", rank = 0 }
            end
        end,
    }
    check("a level 40 hunter without riding stays on foot even with Cheetah",
        JustLevelTravel.RunSpeed() == 7)
    C_SkillInfo.GetSkillLineInfoByID = function(id)
        if id == JustLevelTravel.RIDING_SKILL_ID then
            return { name = "Riding", rank = 75 }
        end
    end
    check("riding 75 prices a level 40 mount",
        JustLevelTravel.RunSpeed() == JustLevelTravel.MOUNT_YARDS_PER_SECOND)
    C_SkillInfo.GetSkillLineInfoByID = function(id)
        if id == JustLevelTravel.RIDING_SKILL_ID then
            return { name = "Riding", rank = 150 }
        end
    end
    check("riding 150 prices a level 60 mount",
        JustLevelTravel.RunSpeed() == JustLevelTravel.EPIC_MOUNT_YARDS_PER_SECOND)
    UnitLevel = function()
        return 60
    end
    check("a level 60 epic mount dump reads Mount",
        JustLevelTravel.SpeedLine() == "Max run speed: 200% Mount")
    UnitLevel = function()
        return 40
    end
    local mountedWalk = JustLevelTravel.Seconds(stormwind, westfall, { faction = "Alliance" })
    check("a standing mounted character is priced at the mount speed",
        mountedWalk and walked and mountedWalk < walked - 1)
    C_SkillInfo = nil
    knownSpells[33391] = true
    check("Journeyman Riding still prices the level 60 mount when the skill list is missing",
        JustLevelTravel.RunSpeed() == JustLevelTravel.EPIC_MOUNT_YARDS_PER_SECOND)
    knownSpells[33391] = nil
    knownSpells[33388] = true
    check("Apprentice Riding still prices the level 40 mount when the skill list is missing",
        JustLevelTravel.RunSpeed() == JustLevelTravel.MOUNT_YARDS_PER_SECOND)
    knownSpells[33388] = nil
    UnitClass = function()
        return "Paladin", "PALADIN", 2
    end
    UnitLevel = function()
        return 30
    end
    C_SkillInfo = nil
    local pursuitRank = 0
    C_SpecializationInfo = {
        GetSpecializationInfo = function(specIndex)
            if specIndex == 3 then
                return 70
            end
        end,
        GetNumSpecializationsForClassID = function()
            return 3
        end,
        GetActiveSpecGroup = function()
            return 1
        end,
        GetTalentInfo = function()
            return nil
        end,
    }
    C_ClassTalents = {
        GetTraitTreeForSpec = function(specId)
            if specId == 70 then
                return 790
            end
        end,
    }
    C_Traits = {
        GetConfigIDByTreeID = function(treeId)
            if treeId == 790 then
                return 12
            end
        end,
        GetTreeNodes = function(treeId)
            if treeId == 790 then
                return { 501 }
            end
            return {}
        end,
        GetNodeInfo = function(_, nodeId)
            if nodeId == 501 then
                return {
                    currentRank = pursuitRank,
                    ranksPurchased = pursuitRank,
                    entryIDs = { 9001 },
                    activeEntry = { entryID = 9001, rank = pursuitRank },
                }
            end
        end,
        GetEntryInfo = function(_, entryId)
            if entryId == 9001 then
                return { definitionID = 8001 }
            end
        end,
        GetDefinitionInfo = function(definitionId)
            if definitionId == 8001 then
                return { spellID = 26023 }
            end
        end,
    }
    C_Spell.GetSpellInfo = function(idOrName)
        if idOrName == 26023 or idOrName == "Pursuit of Justice" then
            return { name = "Pursuit of Justice", spellID = 26023 }
        end
        local id = C_Spell.GetSpellIDForSpellIdentifier(idOrName)
        if id then
            return { name = idOrName, spellID = id }
        end
    end
    check("a paladin without Pursuit of Justice keeps the run rate", JustLevelTravel.RunSpeed() == 7)
    pursuitRank = 1
    check("Pursuit of Justice rank 1 prices the 8 percent pace",
        JustLevelTravel.RunSpeed() == JustLevelTravel.PURSUIT_RANK1_YARDS_PER_SECOND)
    pursuitRank = 2
    check("a standing paladin with Pursuit of Justice rank 2 uses that speed",
        JustLevelTravel.RunSpeed() == JustLevelTravel.PURSUIT_RANK2_YARDS_PER_SECOND)
    UnitLevel = function()
        return 40
    end
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelTravel.RIDING_SKILL_ID then
                return { name = "Riding", rank = 75 }
            end
        end,
    }
    check("a mounted paladin keeps the mount speed because Pursuit of Justice does not stack",
        JustLevelTravel.RunSpeed() == JustLevelTravel.MOUNT_YARDS_PER_SECOND)
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelTravel.RIDING_SKILL_ID then
                return { name = "Riding", rank = 0 }
            end
        end,
    }
    check("a level 40 paladin without riding still uses Pursuit of Justice",
        JustLevelTravel.RunSpeed() == JustLevelTravel.PURSUIT_RANK2_YARDS_PER_SECOND)
    C_Traits = nil
    C_ClassTalents = nil
    C_SpecializationInfo.GetTalentInfo = function(query)
        if query and query.specializationIndex == 3 and query.talentIndex == 12 then
            return { name = "Pursuit of Justice", rank = 1 }
        end
    end
    check("Pursuit of Justice rank still reads from GetTalentInfo when the trait tree is missing",
        JustLevelTravel.RunSpeed() == JustLevelTravel.PURSUIT_RANK1_YARDS_PER_SECOND)
    UnitClass = function()
        return "Druid", "DRUID", 11
    end
    UnitLevel = function()
        return 25
    end
    C_SkillInfo = nil
    local feralRank = 2
    C_SpecializationInfo.GetTalentInfo = function(query)
        if query and query.specializationIndex == 2 and query.talentIndex == 6 then
            return { name = "Feral Swiftness", rank = feralRank }
        end
    end
    check("a druid with Feral Swiftness but no Cat Form keeps the run rate",
        JustLevelTravel.RunSpeed() == 7)
    knownSpells[768] = true
    feralRank = 0
    check("Cat Form without Feral Swiftness keeps the run rate",
        JustLevelTravel.RunSpeed() == 7)
    feralRank = 1
    check("Cat Form with Feral Swiftness rank 1 prices the 15 percent pace",
        JustLevelTravel.RunSpeed() == JustLevelTravel.CAT_FORM_RANK1_YARDS_PER_SECOND)
    check("a Cat Form dump names Feral Swiftness",
        JustLevelTravel.SpeedLine() == "Max run speed: 115% Cat Form, Feral Swiftness")
    feralRank = 2
    check("Cat Form with Feral Swiftness rank 2 prices the 30 percent pace",
        JustLevelTravel.RunSpeed() == JustLevelTravel.CAT_FORM_RANK2_YARDS_PER_SECOND)
    knownSpells[783] = true
    check("Travel Form stays faster than Cat Form with Feral Swiftness",
        JustLevelTravel.RunSpeed() == JustLevelTravel.FORM_YARDS_PER_SECOND)
    knownSpells[783] = nil
    UnitLevel = function()
        return 40
    end
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelTravel.RIDING_SKILL_ID then
                return { name = "Riding", rank = 0 }
            end
        end,
    }
    check("a level 40 druid with Cat Form and no riding stays at run speed",
        JustLevelTravel.RunSpeed() == 7)
    C_SkillInfo.GetSkillLineInfoByID = function(id)
        if id == JustLevelTravel.RIDING_SKILL_ID then
            return { name = "Riding", rank = 75 }
        end
    end
    check("a mounted druid keeps the mount speed over Cat Form",
        JustLevelTravel.RunSpeed() == JustLevelTravel.MOUNT_YARDS_PER_SECOND)
    knownSpells[768] = nil
    GetUnitSpeed = previousSpeed
    canaccessvalue = previousAccess
    UnitLevel = previousLevel
    UnitClass = previousClass
    C_Spell = previousSpell
    C_SpellBook = previousBook
    IsPlayerSpell = previousPlayerSpell
    C_SkillInfo = previousSkill
    C_Traits = previousTraits
    C_ClassTalents = previousClassTalents
    C_SpecializationInfo = previousSpec
    local townBoat = {
        kind = "boat",
        faction = "Alliance",
        sec = 0,
        wait = 0,
        from = { m = 1453, wx = 0, wy = 0, ci = 0, x = 0.5, y = 0.5 },
        to = { m = 1453, wx = 10, wy = 0, ci = 0, x = 0.51, y = 0.5 },
    }
    EasyFind = { _ns = { GPSData = { edges = { townBoat } } } }
    local squareFrom = { map = 1453, x = 0.50, y = 0.50, wx = 0, wy = 0, continent = 0 }
    local squareTo = { map = 1453, x = 0.51, y = 0.50, wx = 10, wy = 0, continent = 0 }
    local acrossTheSquare = JustLevelTravel.Seconds(squareFrom, squareTo, {
        speed = 7,
        faction = "Alliance",
        known = known,
    })
    check("a hop across town stays a walk", acrossTheSquare and math.abs(acrossTheSquare - (10 / 7)) < 0.001)
    EasyFind = previousFind
    check("a known flight beats the walk", flown and walked and flown < walked - 1)
    check("the flight is the taxi time between those roosts", flown and math.abs(flown - 78) < 0.05)
    local hordeOnly = JustLevelTravel.Seconds(stormwind, westfall, {
        speed = 7,
        faction = "Horde",
        known = known,
    })
    check("another faction does not take this flight", hordeOnly and math.abs(hordeOnly - walked) < 0.05)

    local elwynnA = { map = 1429, x = 0.2, y = 0.4 }
    local elwynnB = { map = 1429, x = 0.5, y = 0.4 }
    C_Map = nil
    CreateVector2D = nil
    JustLevelTravel.Reset()
    hbdCalls.zone = 0
    local probe = JustLevelTravel.Prepare({ speed = 7, faction = "Alliance", known = known })
    check("probing matrix cells does not convert cold pins or price flights",
        probe(elwynnA, elwynnB, true) == nil and hbdCalls.zone == 0
        and probe(stormwind, westfall, true) == nil)
    local pinSeconds = JustLevelTravel.Seconds(elwynnA, elwynnB, { speed = 7 })
    check("here be dragons places a zone pin", hbdCalls.zone >= 2 and pinSeconds and math.abs(pinSeconds - (300 / 7)) < 0.001)
    local distant = { map = 1429, x = 0.9, y = 0.4, wx = 1900, wy = 2400, continent = 0 }
    check("only a known short walk can prefill the travel matrix",
        probe(elwynnA, elwynnB, true) == pinSeconds and probe(elwynnA, distant, true) == nil)
    check("zone distance is not the score", pinSeconds ~= nil)
    do
        local pin = { map = 9001, x = 0.1, y = 0.2 }
        check("repeated failed conversions return a single nil",
            JustLevelTravel.World(pin) == nil and select("#", JustLevelTravel.World(pin)) == 1)
    end

    C_Map = {
        GetWorldPosFromMapPos = function(_, vec)
            return 7, { x = (vec.x or 0) * 100, y = (vec.y or 0) * 100 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    JustLevelTravel.Reset()
    local customA = { map = 9001, x = 0.1, y = 0.2 }
    local customB = { map = 9001, x = 0.4, y = 0.2 }
    local customSeconds = JustLevelTravel.Seconds(customA, customB, { speed = 7 })
    check("a custom map falls back to the client", customSeconds and math.abs(customSeconds - (30 / 7)) < 0.001)
    do
        local pin = { map = 9001, x = 0.2, y = 4.296 }
        JustLevelTravel.World(pin)
        pin.x, pin.y = 0.201, 0.2
        check("out-of-range coordinates do not warm a different pin", JustLevelTravel.World(pin, true) == nil)
        local wx, wy = JustLevelTravel.World(pin)
        check("a reused pin resolves its new position", wx == 0.201 * 100 and wy == 20)
        pin.wx, pin.wy, pin.instance = 1, 2, 8
        local x, y, instance = JustLevelTravel.World(pin)
        check("explicit world coordinates replace a cached conversion", x == 1 and y == 2 and instance == 8)
        pin.continent = 9
        check("a changed continent overrides the cached instance", select(3, JustLevelTravel.World(pin)) == 9)
        pin.wx, pin.wy = nil, nil
        check("removing explicit coordinates restores the conversion", JustLevelTravel.World(pin, true) == wx)
        JustLevelTravel.Reset()
        check("reset drops the per-pin conversion too", JustLevelTravel.World(pin, true) == nil)
    end

    -- Coldridge is next to the character. HereBeDragons reports that pin as the
    -- long walk and Ironforge as the short one. The row uses the client, so the
    -- route has to as well.
    hbd.GetWorldCoordinatesFromZone = function(_, _, _, map)
        hbdCalls.zone = hbdCalls.zone + 1
        if map == 1426 then
            return 9000, 9000, 0
        end
        if map == 1455 then
            return 3100, 7400, 0
        end
        if map == 9001 then
            return nil
        end
        if map == 1429 then
            return 1000, 2000, 0
        end
        return nil
    end
    C_Map = {
        GetWorldPosFromMapPos = function(map, vec)
            local x = vec and vec.x or 0
            local y = vec and vec.y or 0
            if map == 1426 then
                return 0, { x = x * 10000, y = y * 10000 }
            end
            if map == 1455 then
                return 0, { x = 8000, y = 8000 }
            end
            return 7, { x = x * 100, y = y * 100 }
        end,
    }
    JustLevelTravel.Reset()
    local coldridge = { map = 1426, x = 0.30, y = 0.74, wx = 3000, wy = 7400, continent = 0 }
    local besideYou = { map = 1426, x = 0.3018, y = 0.74 }
    local ironforge = { map = 1455, x = 0.55, y = 0.48 }
    local besideYards = JustLevelTravel.Yards(coldridge, besideYou)
    local ironYards = JustLevelTravel.Yards(coldridge, ironforge)
    check("the quest beside you stays closer than Ironforge",
        besideYards and ironYards and besideYards < 50 and ironYards > 1000 and besideYards < ironYards)
    local besideSeconds = JustLevelTravel.Seconds(coldridge, besideYou, { speed = 7 })
    local ironSeconds = JustLevelTravel.Seconds(coldridge, ironforge, { speed = 7 })
    check("the walk to the quest beside you is the shorter one",
        besideSeconds and ironSeconds and besideSeconds < ironSeconds)
    local giver = JustLevelFilter.ClosestPlace({
        { map = 1455, x = 0.55, y = 0.48 },
        { map = 1426, x = 0.3018, y = 0.74 },
    }, { map = 9999, x = 0.5, y = 0.5, wx = 3000, wy = 7400, continent = 0 })
    check("the nearest giver wins when an earlier spawn is across the world",
        giver and giver.map == 1426)
    local sameMap = JustLevelFilter.ClosestPlace({
        { map = 1426, x = 0.90, y = 0.90 },
        { map = 1426, x = 0.3018, y = 0.74 },
    }, coldridge)
    check("a same-map giver still prefers the pin you are standing on",
        sameMap and sameMap.x == 0.3018)

    local east = { map = 9101, x = 0.5, y = 0.5, wx = 0, wy = 0, continent = 0 }
    local west = { map = 9102, x = 0.5, y = 0.5, wx = 500, wy = 0, continent = 1 }
    local blocked = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Alliance" })
    check("a continent gap is not a straight walk", blocked == JustLevelTravel.CROSS_SECONDS)
    EasyFind = {
        _ns = {
            GPSData = {
                edges = {
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 40,
                        wait = 20,
                        from = { m = 9101, wx = 0, wy = 0, ci = 0 },
                        to = { m = 9102, wx = 500, wy = 0, ci = 1 },
                    },
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 90,
                        wait = 20,
                        from = { m = 9102, wx = 500, wy = 0, ci = 1 },
                        to = { m = 9101, wx = 0, wy = 0, ci = 0 },
                    },
                },
            },
        },
    }
    local over = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Alliance" })
    local back = JustLevelTravel.Seconds(west, east, { speed = 7, faction = "Alliance" })
    check("an easyfind boat replaces the continent gap", over == 40 + 20 + JustLevelTravel.LOAD_SECONDS)
    check("the boat back is not the same ride", back == 90 + 20 + JustLevelTravel.LOAD_SECONDS and back ~= over)
    local hordeBoat = JustLevelTravel.Seconds(east, west, { speed = 7, faction = "Horde" })
    check("the other faction waits on its own boat", hordeBoat == JustLevelTravel.CROSS_SECONDS)
    check("a continent gap is a zeppelin-scale guess", JustLevelTravel.CROSS_SECONDS == 600)
    -- Brill / Tirisfal: local Silverpine, open Barrens, and far Westfall.
    -- Flat rankHop=10 used to flesh Grayson (low quest id) ahead of both.
    local brill = { map = 1420, x = 0.60, y = 0.52, wx = 1800, wy = 1600, continent = 0 }
    local silverpine = { map = 1421, x = 0.43, y = 0.41, wx = 1200, wy = 1400, continent = 0 }
    local westfallPin = { map = 1436, x = 0.30, y = 0.86, wx = -10628.9, wy = 1036.7, continent = 0 }
    local barrens = { map = 1413, x = 0.52, y = 0.30, wx = -441.8, wy = -2596.1, continent = 1 }
    local localYards = JustLevelTravel.RankYards(brill, silverpine)
    local westYards = JustLevelTravel.RankYards(brill, westfallPin)
    local barrenYards = JustLevelTravel.RankYards(brill, barrens)
    check("rank yards prefer Silverpine over Westfall from Tirisfal",
        localYards and westYards and localYards < westYards)
    check("rank yards prefer Barrens over Westfall when EasyFind has no boat",
        barrenYards and westYards and barrenYards < westYards)
    check("rank yards prefer local Silverpine over the Barrens hop",
        localYards and barrenYards and localYards < barrenYards)
    EasyFind = previousFind
    local toBarrens = JustLevelTravel.Seconds(brill, barrens, { speed = 7, faction = "Horde" })
    local toWestfall = JustLevelTravel.Seconds(brill, westfallPin, {
        speed = 7,
        faction = "Horde",
        known = { ids = { [11] = true, [20] = true }, names = {} },
    })
    -- Without a zeppelin edge, CROSS_SECONDS must still beat a long EK flight
    -- or CapScore keeps Westfall and never fleshes Barrens into a winning hop.
    check("a Barrens continent hop beats a long Eastern Kingdoms flight",
        toBarrens == JustLevelTravel.CROSS_SECONDS
        and type(toWestfall) == "number"
        and toBarrens < toWestfall)
    -- CapScore only sorts when the pool is over the stop budget; PlanRoute
    -- always beam-searches. Brill with Grayson first in the list must still
    -- start on Silverpine, and Barrens must beat Westfall when local is gone.
    local brillHere = brill
    -- Rank pins on a line so local work is cheapest end-to-end, not only as
    -- a first hop that ties Barrens when every dest cost ignores `from`.
    local function brillRank(place)
        if not place or not place.map then
            return 2400
        end
        if place.map == 1420 then
            return 0
        end
        if place.map == 1421 then
            return 140
        end
        if place.map == 1413 then
            return JustLevelTravel.CROSS_SECONDS
        end
        if place.map == 1436 then
            return 800
        end
        return 2400
    end
    local function brillTravel(from, to)
        local a = brillRank(from)
        local b = brillRank(to)
        if a > b then
            return a - b
        end
        return b - a
    end
    local silverQuest = {
        questId = 443,
        start = { questId = 443, kind = "pickup", map = 1421, x = 0.43, y = 0.41, continent = 0 },
    }
    local barrenQuest = {
        questId = 844,
        start = { questId = 844, kind = "pickup", map = 1413, x = 0.52, y = 0.30, continent = 1 },
    }
    local graysonQuest = {
        questId = 104,
        start = { questId = 104, kind = "pickup", map = 1436, x = 0.30, y = 0.86, continent = 0 },
    }
    local brillPath = JustLevelFilter.PlanRoute(
        { graysonQuest, barrenQuest, silverQuest },
        brillHere,
        brillTravel
    )
    check("the scored path starts on local Silverpine not Westfall",
        brillPath[1] and brillPath[1].questId == 443 and brillPath[1].map == 1421)
    local farPath = JustLevelFilter.PlanRoute(
        { graysonQuest, barrenQuest },
        brillHere,
        brillTravel
    )
    check("the scored path prefers Barrens over the Westfall hop",
        farPath[1] and farPath[1].questId == 844 and farPath[1].map == 1413)
    -- Seven local fillers fill 7 of 8 CapScore stops; Barrens (600) fits the
    -- last slot and Westfall (800) is dropped.
    local filler = {}
    for i = 1, 7 do
        filler[i] = {
            questId = 900 + i,
            start = {
                questId = 900 + i,
                kind = "pickup",
                map = 1421,
                x = 0.40 + i * 0.01,
                y = 0.40,
                continent = 0,
            },
        }
    end
    filler[#filler + 1] = graysonQuest
    filler[#filler + 1] = barrenQuest
    local capped = JustLevelFilter.CapScoreQuests(filler, brillHere, brillTravel, 8)
    local keptGrayson, keptBarrens = false, false
    for i = 1, #capped do
        if capped[i].questId == 104 then
            keptGrayson = true
        end
        if capped[i].questId == 844 then
            keptBarrens = true
        end
    end
    check("CapScore drops Westfall before Barrens when the budget is full",
        keptBarrens and not keptGrayson)
    local dataRank = io.open("JustLevelData.lua", "r")
    local dataRankText = dataRank:read("*a")
    dataRank:close()
    check("pickup ranking uses travel rank yards",
        dataRankText:find("JustLevelTravel.RankYards", 1, true) ~= nil
        and dataRankText:find("other map = 10", 1, true) ~= nil)
    EasyFind = {
        _ns = {
            GPSData = {
                edges = {
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 40,
                        wait = 20,
                        from = { m = 9101, wx = 0, wy = 0, ci = 0 },
                        to = { m = 9102, wx = 500, wy = 0, ci = 1 },
                    },
                    {
                        kind = "boat",
                        faction = "Alliance",
                        sec = 90,
                        wait = 20,
                        from = { m = 9102, wx = 500, wy = 0, ci = 1 },
                        to = { m = 9101, wx = 0, wy = 0, ci = 0 },
                    },
                },
            },
        },
    }
    JustLevelFilter.ResetSliceLoad()
    JustLevelFilter.BeginTickWork()
    local hopTravel = JustLevelTravel.Prepare({ speed = 7, faction = "Alliance" })
    JustLevelTravel.BeginHopSlice(function()
        return true
    end)
    local midHop = hopTravel(east, west)
    local midYielded = JustLevelTravel.EndHopSlice()
    JustLevelFilter.EndTickWork()
    check("a mid-hop travel slice can stop before the boat finishes",
        midYielded == true and midHop == nil)
    check("a finished hop after a yield still finds the boat",
        JustLevelTravel.Prepare({ speed = 7, faction = "Alliance" })(east, west)
            == 40 + 20 + JustLevelTravel.LOAD_SECONDS)
    -- Nearest cap: one cold flight-master scan per resume, even when the
    -- clock still has room (Moss 1.0.56 nearest×2 at 20 ms). Drop the
    -- boat stub so dock yards do not also trip SliceLoadOver on this pair.
    EasyFind = previousFind
    JustLevelFilter.ResetSliceLoad()
    JustLevelFilter.BeginTickWork()
    local nearTravel = JustLevelTravel.Prepare({
        speed = 7,
        faction = "Alliance",
        class = "WARRIOR",
        known = known,
    })
    JustLevelTravel.BeginHopSlice(function()
        return false
    end)
    local nearHop = nearTravel(stormwind, westfall)
    local nearYielded = JustLevelTravel.EndHopSlice()
    local nearCount = JustLevelFilter.sliceLoad.nearest
    JustLevelFilter.EndTickWork()
    check("a matrix hop yields after one cold nearest lookup",
        nearYielded == true and nearHop == nil and nearCount == 1)
    JustLevelFilter.ResetSliceLoad()
    JustLevelTravel.BeginHopSlice(function()
        return false
    end)
    local nearSecond = nearTravel(stormwind, westfall)
    local nearSecondYielded = JustLevelTravel.EndHopSlice()
    check("the next resume yields after the second nearest",
        nearSecondYielded == true and nearSecond == nil
        and JustLevelFilter.sliceLoad.nearest == 1)
    JustLevelFilter.ResetSliceLoad()
    JustLevelTravel.BeginHopSlice(function()
        return false
    end)
    local nearDone = nearTravel(stormwind, westfall)
    local nearDoneYielded = JustLevelTravel.EndHopSlice()
    check("a warmer resume finishes the flight after both nearest are cached",
        nearDoneYielded == false and type(nearDone) == "number"
        and math.abs(nearDone - flown) < 0.05)

    local together = JustLevelFilter.PlanRoute({
        {
            questId = 1,
            inLog = true,
            ready = true,
            turnin = { questId = 1, kind = "turnin", map = 1429, x = 0.2, y = 0.2, wx = 0, wy = 0, continent = 0 },
        },
        {
            questId = 2,
            inLog = true,
            ready = true,
            turnin = { questId = 2, kind = "turnin", map = 1429, x = 0.21, y = 0.2, wx = 40, wy = 0, continent = 0 },
        },
    }, { map = 1429, x = 0, y = 0, wx = -200, wy = 0, continent = 0 }, function(from, to)
        local yards = JustLevelTravel.Yards(from, to)
        if yards then
            return yards / 7
        end
        return 2400
    end)
    check("turn-ins inside the hub radius stay one stop apart in cost", together and #together == 2)

    -- A finished list of this size used to convert the player and every spawn
    -- again while painting. The route build already cached those pins.
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    SlashCmdList = SlashCmdList or {}
    CreateFrame = function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    if not JustLevel or not JustLevel.BeginRangePass then
        dofile("JustLevel.lua")
    end
    local mapCalls = 0
    C_Map = {
        GetBestMapForUnit = function()
            return 1420
        end,
        GetPlayerMapPosition = function()
            return {
                x = 0.341,
                y = 0.647,
                GetXY = function(self)
                    return self.x, self.y
                end,
            }
        end,
        GetWorldPosFromMapPos = function(_, vec)
            mapCalls = mapCalls + 1
            local x = vec and vec.x or 0
            local y = vec and vec.y or 0
            return 0, { x = x * 10000, y = y * 10000 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    JustLevelTravel.Reset()
    local stood = { map = 1420, x = 0.30, y = 0.60, wx = 3000, wy = 6000, continent = 0 }
    local spawns = {}
    for i = 1, 40 do
        spawns[i] = { map = 1420, x = 0.10 + i * 0.01, y = 0.50 }
        JustLevelTravel.Yards(stood, spawns[i])
    end
    local steps = {}
    for n = 1, 54 do
        local pin = { map = 1420, x = 0.40, y = 0.40 + n * 0.001 }
        JustLevelTravel.Yards(stood, pin)
        local places = (n == 1) and spawns or { pin }
        if n ~= 1 then
            JustLevelTravel.Yards(stood, places[1])
        end
        steps[n] = {
            kind = (n == 1) and "object" or "kill",
            title = (n == 1) and "Marla's Last Wish" or "Step",
            map = pin.map,
            x = pin.x,
            y = pin.y,
            places = places,
        }
    end
    mapCalls = 0
    JustLevel.BeginRangePass()
    for i = 1, #steps do
        JustLevel.StepYards(steps[i])
    end
    JustLevel.EndRangePass()
    check("a fifty-step object list does not convert the world again", mapCalls <= 1)

    -- The score used to place only the pin. The list then converted every
    -- spawn of an object step on the frame that published the route.
    JustLevelTravel.Reset()
    local cold = {
        map = 1420,
        x = 0.41,
        y = 0.54,
        places = {},
    }
    for i = 1, 40 do
        cold.places[i] = { map = 1420, x = 0.20 + i * 0.01, y = 0.48 }
    end
    mapCalls = 0
    JustLevelFilter.VisitPins(cold, function(pin)
        JustLevelTravel.Yards(stood, pin)
    end)
    local warmed = mapCalls
    mapCalls = 0
    JustLevel.BeginRangePass()
    JustLevel.StepYards(cold)
    JustLevel.EndRangePass()
    check("placing an object's spawns leaves the list paint on the cache", warmed >= 40 and mapCalls <= 1)

    CreateFrame = previousFrame
    SlashCmdList = previousSlash
    LibStub = previousStub
    C_Map = previousMap
    CreateVector2D = previousVector
    EasyFind = previousFind
    JustLevelTravel.Reset()
end
checkTravel()

local function checkPublishYield()
    local steps = {}
    for i = 1, 8 do
        local kind = "turnin"
        if i % 2 == 1 then
            kind = "kill"
        elseif i == 4 then
            kind = "item"
        end
        steps[i] = {
            kind = kind,
            questId = 7000 + i,
            title = "Step " .. i,
            targets = { { name = "Mob " .. i } },
            map = 1420,
            x = 0.4,
            y = 0.4,
        }
    end
    local calls = {}
    local camps = {}
    local realState = JustLevel.KillTargetState
    JustLevel.KillTargetState = function(step)
        local id = step.questId
        calls[id] = (calls[id] or 0) + 1
        local state = realState(step)
        if state then
            camps[id] = true
        end
        return state
    end
    local budget = 0
    local function stop()
        budget = budget + 1
        return budget >= 2
    end
    local at = 0
    local guard = 0
    local finished = false
    while guard < 20 do
        guard = guard + 1
        budget = 0
        local nextAt = JustLevel.PrepareCamp(steps, at, stop)
        if nextAt == nil then
            finished = true
            break
        end
        at = nextAt
    end
    JustLevel.KillTargetState = realState
    local function visited(id)
        return calls[id] == 1
    end
    check("camp prep yields before it walks every kill and item", guard > 1 and finished)
    check("every kill and item camp is still prepared",
        visited(7001) and visited(7003) and visited(7004) and visited(7005) and visited(7007))
    check("a turn-in stays on the list and is not a camp",
        #steps == 8 and calls[7002] == 1 and calls[7006] == 1 and calls[7008] == 1
        and not camps[7002] and not camps[7006] and not camps[7008])

    local mainFile = io.open("JustLevel.lua", "r")
    local mainText = mainFile:read("*a")
    mainFile:close()
    local dataFile = io.open("JustLevelData.lua", "r")
    local dataText = dataFile:read("*a")
    dataFile:close()
    check("the search still stops at 4 ms",
        JustLevelFilter.FRAME_BUDGET_MS == 4
        and dataText:find("job.budget or JustLevelFilter.FRAME_BUDGET_MS or 4", 1, true) ~= nil
        and dataText:find("job.spliceBudget or JustLevelFilter.FRAME_BUDGET_MS or 4", 1, true) ~= nil)
    local filterFile = io.open("JustLevelFilter.lua", "r")
    local filterText = filterFile:read("*a")
    filterFile:close()
    local travelFile = io.open("JustLevelTravel.lua", "r")
    local travelText = travelFile:read("*a")
    travelFile:close()
    check("matrix scoring yields before another travel hop",
        JustLevelFilter.SLICE_MATRIX_CAP == 1
        and JustLevelFilter.SLICE_NEAREST_CAP == 1
        and filterText:find("Yield before another hop when this slice is already on budget", 1, true) ~= nil
        and filterText:find("JustLevelFilter.NoteTickWork(\"matrix\", 1)", 1, true) ~= nil
        and filterText:find("JustLevelTravel.BeginHopSlice", 1, true) ~= nil
        and dataText:find("Matrix shares the same slice clock", 1, true) ~= nil
        and dataText:find("continueBest(job, shareStarted)", 1, true) ~= nil)
    check("walk prices use maximum speed instead of live GetUnitSpeed",
        travelText:find("Live GetUnitSpeed is the current pace", 1, true) ~= nil
        and travelText:find("GetUnitSpeed", 1, true) ~= nil
        and travelText:find("function JustLevelTravel.RunSpeed()", 1, true) ~= nil
        and not travelText:find("pcall(GetUnitSpeed, \"player\")", 1, true)
        and travelText:find("C_SkillInfo.GetSkillLineInfoByID", 1, true) ~= nil
        and travelText:find("Aspect of the Cheetah", 1, true) ~= nil
        and travelText:find("Travel Form", 1, true) ~= nil
        and travelText:find("Ghost Wolf", 1, true) ~= nil
        and travelText:find("Pursuit of Justice", 1, true) ~= nil
        and travelText:find("Cat Form", 1, true) ~= nil
        and travelText:find("Feral Swiftness", 1, true) ~= nil
        and travelText:find("function JustLevelTravel.SpeedLine()", 1, true) ~= nil
        and travelText:find("C_Traits.GetNodeInfo", 1, true) ~= nil
        and travelText:find("ranksPurchased", 1, true) ~= nil
        and travelText:find("C_ClassTalents.GetActiveConfigID", 1, true) ~= nil
        and dataText:find("JustLevelTravel.RunSpeed", 1, true) ~= nil)
    check("travel matrix boat yards are amortized per pin",
        travelText:find("Boat edges and per-pin dock yards are reused across the travel matrix", 1, true) ~= nil
        and travelText:find("local function boatCached(from, to, rival)", 1, true) ~= nil
        and travelText:find("local function flightCached(from, to)", 1, true) ~= nil
        and travelText:find("local function yardFromDock(place, index, list)", 1, true) ~= nil
        and travelText:find("function JustLevelTravel.BeginHopSlice", 1, true) ~= nil
        and travelText:find("Same-map pins stay on foot or flight", 1, true) ~= nil
        and travelText:find("SLICE_NEAREST_CAP", 1, true) ~= nil
        and travelText:find("JustLevelFilter.SliceLoadOver()", 1, true) ~= nil
        and dataText:find("JustLevelTravel.HopYielded()", 1, true) ~= nil)
    check("reading the quest log yields inside logPlan",
        dataText:find('job.scanNote = "reading the quest log"', 1, true) ~= nil
        and dataText:find("logPlan(questId, name, level, isReady(info, questId) or objectivesDone(questId), index, tick)", 1, true) ~= nil
        and dataText:find("objectiveSteps(questId, name, level, origin, logIndex, onStep)", 1, true) ~= nil
        and dataText:find("giverStep(questId, name, level, \"turnin\", origin, onStep)", 1, true) ~= nil)
    check("speak objectives match giver names with a place suffix",
        (function()
            local at = dataText:find("local function idsNamed(ids, name)", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at, at + 900)
            return body:find('name:sub(1, #npc) == npc', 1, true) ~= nil
                and body:find('next == " " or next == ","', 1, true) ~= nil
        end)())
    check("speak objectives strip the place before IdsByName",
        dataText:find('name:match("^(.-) in the .+$")', 1, true) ~= nil
        and dataText:find("speakIds(questId, speak, buckets, onStep)", 1, true) ~= nil
        and dataText:find("IdsByName walks the whole NPC table", 1, true) ~= nil
        and (function()
            local at = dataText:find("local function speakIds(questId, name, buckets, onStep)", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at, at + 1600)
            local tickAt = select(2, body:find("onStep()", 1, true))
            local idsAt = select(2, body:find("npcIdsByName(core)", 1, true))
            return tickAt and idsAt and tickAt < idsAt
                and body:find("Strip that before the catalog walk", 1, true) ~= nil
        end)())
    check("checking pickups yields inside addPickup",
        dataText:find('job.scanNote = "checking pickups"', 1, true) ~= nil
        and dataText:find("addPickup(questId, name, level, tick)", 1, true) ~= nil
        and dataText:find("giverStep(questId, name, level, \"pickup\", origin, onStep)", 1, true) ~= nil
        and dataText:find("giverStep(questId, name, level, \"pickup\", origin, tick)", 1, true) ~= nil)
    check("placing pickups yields inside fleshPickup",
        dataText:find('job.scanNote = "placing pickups"', 1, true) ~= nil
        and dataText:find("fleshPickup(stub, origin, questXp(stub.questId, stub.level, playerLevel), tick)", 1, true) ~= nil
        and dataText:find("fleshPickup(stub, origin, questXp(row.id, level, playerLevel), tick)", 1, true) ~= nil)
    check("leftover shared-mob inject flesh yields inside its own coroutine",
        dataText:find("job.injectCo = coroutine.create", 1, true) ~= nil
        and dataText:find("job.fleshInjectPlan(stub)", 1, true) ~= nil
        and dataText:find("plan = job.fleshInjectPlan(stub)", 1, true) == nil
        and dataText:find("local onStep = job.injectTick", 1, true) ~= nil)
    check("placing pickups memoizes NPC spawn expansion",
        dataText:find("spawnPlaceMemo", 1, true) ~= nil
        and dataText:find("function JustLevelData.SpawnsFor", 1, true) ~= nil
        and dataText:find("JustLevelData.spawnRawMemo", 1, true) ~= nil)
    check("checking pickups memoizes local prefer expands per origin map",
        dataText:find("JustLevelData.spawnLocalMemo", 1, true) ~= nil
        and dataText:find("byMap[originMap] = localFound", 1, true) ~= nil
        and dataText:find("re-walk the same giver", 1, true) ~= nil)
    check("spawn and ui-map memos survive Invalidate",
        (function()
            local at = dataText:find("function JustLevelData.Invalidate()", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at, at + 1800)
            return body:find("full-world spawn expansions", 1, true) ~= nil
                and body:find("stay valid for the", 1, true) ~= nil
                and body:find("JustLevelData.spawnPlaceMemo = nil", 1, true) == nil
                and body:find("JustLevelData.uiMapMemo = nil", 1, true) == nil
                and body:find("JustLevelData.dungeonZoneMemo = nil", 1, true) == nil
                and body:find("JustLevelData.spawnLocalMemo = nil", 1, true) ~= nil
                and body:find("Local-prefer", 1, true) ~= nil
        end)())
    check("ui map lookups are memoized for spawn expansion",
        dataText:find("JustLevelData.uiMapMemo", 1, true) ~= nil)
    check("checking pickups prefers local spawn maps",
        dataText:find("function JustLevelData.SpawnsFor(kind, id, onStep, origin)", 1, true) ~= nil
        and dataText:find("giverPlaces(questId, role, onStep, origin)", 1, true) ~= nil
        and dataText:find("Local pins are enough to rank a pickup", 1, true) ~= nil)
    check("the scan tick yields on slice work caps",
        dataText:find("JustLevelFilter.SliceLoadOver", 1, true) ~= nil
        and dataText:find("Work-unit caps stop checking pickups", 1, true) ~= nil
        and dataText:find("JustLevelFilter.ResetSliceLoad", 1, true) ~= nil
        and JustLevelFilter.SLICE_GIVER_CAP == 1
        and JustLevelFilter.SLICE_CLOSEST_CAP == 1
        and JustLevelFilter.SLICE_YARDS_CAP == 2
        and JustLevelFilter.SLICE_RAW_SPAWNS_CAP == 1
        and JustLevelFilter.SLICE_SPAWNS_CAP == 16)
    check("giverStep ticks again after noting so the giver cap yields before the expand",
        dataText:find("note this expand, then tick again so a one-giver", 1, true) ~= nil
        and dataText:find("JustLevelFilter.NoteTickWork(\"giverStep\", 1)", 1, true) ~= nil)
    check("mid-scan rebuilds skip arrow aim when the slice is already over budget",
        mainText:find("billed arrow aim and bag starters to \"reading the quest log\"", 1, true) ~= nil
        and mainText:find("not overBudget and not unchanged and JustLevelArrow", 1, true) ~= nil
        and mainText:find("not overBudget and considerHeldStarter", 1, true) ~= nil)
    check("the item-start index yields around GetAllIds",
        dataText:find("GetAllIds is one Questie call with no internal yield", 1, true) ~= nil
        and select(2, dataText:find("onStep()", dataText:find("GetAllIds is one Questie call", 1, true)))
            < select(2, dataText:find("pcall(item.GetAllIds)", 1, true)))
    check("checking pickups yields while activating bag starters",
        (function()
            local noteAt = select(2, dataText:find('job.scanNote = "checking pickups"', 1, true))
            local placeAt = select(2, dataText:find('job.scanNote = "placing pickups"', 1, true))
            local activateAt = select(2, dataText:find("local activate = {}", noteAt, true))
            return noteAt and placeAt and activateAt
                and activateAt > noteAt and activateAt < placeAt
                and dataText:find("for i = 1, #starterIds do\n        tick()", activateAt, true) ~= nil
        end)())
    check("reading the quest log defers flight travel until scoring",
        (function()
            local readAt = dataText:find('job.scanNote = "reading the quest log"', 1, true)
            local scoreAt = dataText:find('job.scanNote = scoreFar and "scoring far stops" or "scoring nearby stops"', 1, true)
            local travelAt = scoreAt and dataText:find("local travel = makeTravel(origin)", scoreAt, true)
            return readAt
                and dataText:find("Flight/boat travel is built later under the scoring note", 1, true) ~= nil
                and scoreAt and travelAt and travelAt > scoreAt and scoreAt > readAt
        end)())
    check("checking pickups builds bag starters under its own note",
        dataText:find('job.scanNote = "checking pickups"', 1, true) ~= nil
        and dataText:find("bagStarters = heldStarters(tick)", 1, true) ~= nil
        and select(2, dataText:find("bagStarters = heldStarters(tick)", 1, true))
            > select(2, dataText:find('job.scanNote = "checking pickups"', 1, true)))
    check("held starter stamps use bag contents without the item-start index",
        (function()
            local at = dataText:find("function JustLevelData.HeldStarterStamp()", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at, at + 700)
            return body:find("reuse.bagStampIds", 1, true) ~= nil
                and body:find("eachHeldItem", 1, true) ~= nil
                and not body:find("stampHeld(heldStarters()", 1, true)
                and dataText:find("GetAllIds walk was blamed on \"reading the quest log\"", 1, true) ~= nil
        end)())
    check("checking pickups resolves bag starters without GetAllIds",
        (function()
            local at = dataText:find("local function heldStarters(onStep)", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at, at + 900)
            return body:find("call(item.startQuest, itemId)", 1, true) ~= nil
                and body:find("ensureItemStarts", 1, true) == nil
                and body:find("GetAllIds", 1, true) == nil
                and dataText:find("cold GetAllIds index cannot blow this frame", 1, true) ~= nil
        end)())
    check("checking pickups skips cold quest.GetAllIds for dungeon extras",
        (function()
            -- The dynamic scan's note (after dungeon Build) owns outsideQuests.
            local placeAt = select(2, dataText:find('job.scanNote = "placing pickups"', 1, true))
            local noteAt
            local searchFrom = 1
            while true do
                local at, stop = dataText:find('job.scanNote = "checking pickups"', searchFrom, true)
                if not at or (placeAt and at > placeAt) then
                    break
                end
                noteAt = stop
                searchFrom = stop + 1
            end
            if not noteAt or not placeAt or placeAt <= noteAt then
                return false
            end
            local body = dataText:sub(noteAt, placeAt)
            return body:find("outsideQuests", 1, true) ~= nil
                and body:find("InstanceSelected(settings.instancePickups", 1, true) ~= nil
                and body:find("questIndex(tick)", 1, true) ~= nil
                and select(2, body:find("questIndex(tick)", 1, true))
                    < select(2, body:find("outsideQuests", 1, true))
                and body:find("quest.GetAllIds catalog under this note", 1, true) ~= nil
        end)())
    check("dungeon guide Build yields through keep and addNpc",
        (function()
            local buildAt = dataText:find("local dungeon = JustLevelGuides.DungeonById(guide)", 1, true)
            if not buildAt then
                return false
            end
            local body = dataText:sub(buildAt, buildAt + 2200)
            return body:find('job.scanNote = "checking pickups"', 1, true) ~= nil
                and body:find("buildDungeonGuide(dungeon, settings, origin, listTravel, playerLevel, tick)", 1, true) ~= nil
                and body:find('job.phase = "dungeon-done"', 1, true) ~= nil
                and body:find("coroutine.create", 1, true) ~= nil
                and dataText:find("keep → addNpc", 1, true) ~= nil
                and dataText:find("local function workZones(questId, onStep)", 1, true) ~= nil
                and dataText:find("local function discoverPickups(dungeon, settings, playerLevel, set, onStep)", 1, true) ~= nil
                and dataText:find("claimsDungeon(questId, dungeon, onStep)", 1, true) ~= nil
                and dataText:find("function JustLevelData.RawSpawns", 1, true) ~= nil
                and dataText:find("JustLevelData.RawSpawns(\"npc\", npcId, onStep)", 1, true) ~= nil
                and dataText:find("JustLevelFilter.NoteTickWork(\"rawSpawns\", 1)", 1, true) ~= nil
                and dataText:find("function JustLevelData.dungeonGuide.pickups(dungeon, settings, origin, playerLevel, onStep)", 1, true) ~= nil
        end)())
    check("raw Questie spawn fetches share one memo and yield before another",
        dataText:find("function JustLevelData.RawSpawns(kind, id, onStep, force)", 1, true) ~= nil
        and dataText:find("SLICE_RAW_SPAWNS_CAP", 1, true) ~= nil
        and dataText:find("JustLevelData.RawSpawns(kind, id, onStep)", 1, true) ~= nil
        and dataText:find("ShouldDeferColdSpawns", 1, true) ~= nil
        and dataText:find("PrefetchDrain", 1, true) ~= nil
        and filterText:find("JustLevelFilter.SLICE_RAW_SPAWNS_CAP = 1", 1, true) ~= nil
        and filterText:find('add("rawSpawns", work.rawSpawns)', 1, true) ~= nil)
    check("deferred cold RawSpawns queues idle prefetch without decoding",
        (function()
            JustLevelData.forceDeferColdSpawns = true
            JustLevelData.spawnRawMemo = nil
            JustLevelData.spawnPrefetch = nil
            local deferred = JustLevelData.RawSpawns("npc", 424242)
            local pending = JustLevelData.SpawnPrefetchPending()
            JustLevelData.forceDeferColdSpawns = false
            local drained = JustLevelData.PrefetchDrain(1)
            return deferred == nil
                and pending == true
                and drained == 1
                and JustLevelData.SpawnPrefetchPending() == false
        end)())
    check("a finished dungeon scan publishes without the beam",
        dataText:find('if job.phase == "dungeon-done" then', 1, true) ~= nil
        and dataText:find("return finishGuide(key, steps, meta)", 1, true) ~= nil
        and select(2, dataText:find('if job.phase == "dungeon-done" then', 1, true))
            < select(2, dataText:find("if job.phase ~= \"score\" then", 1, true)))
    check("an instance keeps dungeon scan slices after the first yield",
        (function()
            local rebuildAt = mainText:find("function JustLevel.Rebuild()", 1, true)
            if not rebuildAt then
                return false
            end
            local body = mainText:sub(rebuildAt, rebuildAt + 4500)
            return body:find("JustLevel.RoutingPaused() and not (meta and meta.scanning)", 1, true) ~= nil
                and body:find("after #226 dropped", 1, true) ~= nil
                and body:find("continueRebuild()", 1, true) ~= nil
                and body:find("guideView[meta.guide]", 1, true) ~= nil
                and mainText:find("rememberGuide(steps, meta)", 1, true) ~= nil
                and mainText:find("PLAYER_LOGOUT", 1, true) ~= nil
                and mainText:find("persistGuideViews()", 1, true) ~= nil
                and mainText:find("forgetGuideViews()", 1, true) ~= nil
                and mainText:find("JustLevel.WarmLoadGuide()", 1, true) ~= nil
                and mainText:find("JustLevel.RoutingPaused() and not dungeonOpen", 1, true) ~= nil
                and mainText:find("QuestLogReady()", 1, true) ~= nil
        end)())
    check("turned-in quests prune every guide view before the hub pause",
        mainText:find("JustLevelData.PruneFinishedQuests", 1, true) ~= nil
        and mainText:find("pruneGuideViews", 1, true) ~= nil
        and mainText:find("NoteQuestCompleted", 1, true) ~= nil
        and mainText:find('patchQuestPane(event == "QUEST_TURNED_IN" and arg1 or nil)', 1, true) ~= nil
        and mainText:find("patchQuestPane(arg1)", 1, true) ~= nil
        and dataText:find("function JustLevelData.PruneFinishedQuests", 1, true) ~= nil)
    check("learned flight paths prune the pane before TAXIMAP_CLOSED",
        mainText:find("JustLevelData.PruneKnownFlights", 1, true) ~= nil
        and mainText:find("pruneFlightGuideViews", 1, true) ~= nil
        and mainText:find("patchFlightPane()", 1, true) ~= nil
        and mainText:find("function learnFlights()", 1, true) ~= nil
        and dataText:find("function JustLevelData.PruneKnownFlights", 1, true) ~= nil
        and dataText:find("JustLevelFilter.DropFlightSteps", 1, true) ~= nil)
    check("the quest catalog yields around GetAllIds",
        (function()
            local at = dataText:find("local function questIndex(tick)", 1, true)
            if not at then
                return false
            end
            local body = dataText:sub(at - 400, at + 700)
            local tickAt = select(2, body:find("tick()", 1, true))
            local getAt = select(2, body:find("pcall(quest.GetAllIds)", 1, true))
            local noteAt = select(2, body:find('NoteTickWork("getAllIds"', 1, true))
            return body:find("cold catalog cannot spend", 1, true) ~= nil
                and tickAt and getAt and tickAt < getAt
                and noteAt and noteAt > tickAt and noteAt < getAt
        end)())
    check("the item-start index still yields when a later phase builds it",
        dataText:find("local function ensureItemStarts(onStep)", 1, true) ~= nil
        and dataText:find("pcall(item.GetAllIds)", 1, true) ~= nil
        and dataText:find("Checking pickups no longer builds this", 1, true) ~= nil)
    check("choosePlace prefers the zone map line before the world pool",
        dataText:find("parentPool", 1, true) ~= nil
        and dataText:find("JustLevelFilter.MapLine(originMap)", 1, true) ~= nil
        and dataText:find("nested keeps such as Bandarion Keep", 1, true) ~= nil)
    check("choosePlace classifies map relation before IsDungeonZone on far pins",
        dataText:find("Local pins win without decoding the rest of the world as outdoor", 1, true) ~= nil
        and dataText:find("Copper 1.0.68 Parts and", 1, true) ~= nil
        and dataText:find("far[#far + 1] = place", 1, true) ~= nil)
    check("choosePlace ranks same-map outdoor pins before a world MapParent walk",
        dataText:find("Rank same-map outdoor pins first and return", 1, true) ~= nil
        and dataText:find("Flint 1.0.71 WANTED: Baron Longshore", 1, true) ~= nil
        and dataText:find("NoteTickWork(\"closest\", 1)", dataText:find("local function choosePlace", 1, true), true) ~= nil)
    check("choosePlace only IsDungeonZones same-map pins that beat the best",
        dataText:find("IsDungeonZone a pin when it would beat the current best", 1, true) ~= nil
            and dataText:find("Desolace\n    -- Karnitol Trace", 1, true) ~= nil)
    check("item objectives prefer the player map on SpawnsFor",
        dataText:find("local function itemSource(itemId, onStep, origin)", 1, true) ~= nil
        and dataText:find("npcPlaces(ids, onStep, origin)", 1, true) ~= nil
        and dataText:find("itemSource(itemId, onStep, origin)", 1, true) ~= nil)
    check("item drop lists accept Forever hash tables",
        dataText:find("local function collectDropNpcIds(raw, limit)", 1, true) ~= nil
        and dataText:find("collectDropNpcIds(drops, 0)", 1, true) ~= nil
        and dataText:find("collectDropNpcIds(item and call(item.objectDrops, itemId), 0)", 1, true) ~= nil
        and dataText:find("Used for both npcDrops and objectDrops", 1, true) ~= nil)
    check("object click objectives hold like kill and collect camps",
        dataText:find('step.kind == "object"', dataText:find("local function finishStep", 1, true) or 1, true) ~= nil
        and dataText:find("Object clicks (chests, crates, campfires)", 1, true) ~= nil)
    check("Forever object spawn fallbacks cover Highway Robbery",
        dataText:find("JustLevelData.foreverObjectSpawns", 1, true) ~= nil
        and dataText:find("[417353]", 1, true) ~= nil
        and dataText:find("Extinguished Campfire", 1, true) ~= nil)
    check("empty kill rows resolve slain names to npc ids",
        dataText:find("ids = npcIdsByName(slain)", 1, true) ~= nil
        and dataText:find("Savannah Matriarch after #268", 1, true) ~= nil)
    check("IdsByName retries a plural slain name as singular",
        dataText:find("local function collectIdsByName(name, ids)", 1, true) ~= nil
        and dataText:find('local singular = name:match("^(.+)s$")', 1, true) ~= nil)
    check("MapInfo memos GetMapInfo for choosePlace and MapLine",
        filterText:find("JustLevelFilter.mapInfoMemo", 1, true) ~= nil
        and filterText:find("Flint 1.0.71 ClosestPlace", 1, true) ~= nil)
    check("spawn prefer uses the zone map line",
        dataText:find("prefer = JustLevelFilter.MapLine(originMap)", 1, true) ~= nil
        and dataText:find("Bandarion Keep and other nested micros", 1, true) ~= nil)
    check("giverStep yields before another expand",
        dataText:find("Yield before another giver expand when the slice is already on budget", 1, true) ~= nil
        and dataText:find("stacked two cold expands", 1, true) ~= nil)
    check("closest place yields before measuring each candidate",
        JustLevelFilter.ClosestPlace ~= nil
        and (function()
            local order = {}
            local places = {
                { map = 1420, x = 0.1, y = 0.1 },
                { map = 1420, x = 0.2, y = 0.2 },
                { map = 1420, x = 0.3, y = 0.3 },
            }
            local pick = JustLevelFilter.ClosestPlace(places, { map = 1420, x = 0.21, y = 0.21 }, function()
                order[#order + 1] = "tick"
            end)
            -- Opening tick, tick after noting, one before each candidate, plus a
            -- re-note tick after each CLOSEST_CANDIDATES_CAP batch.
            local renotes = math.floor(#places / JustLevelFilter.CLOSEST_CANDIDATES_CAP)
            return #order == #places + 2 + renotes and order[1] == "tick" and pick and pick.x == 0.2
        end)())
    check("closest place batches long pools so the closest cap can yield mid-call",
        JustLevelFilter.CLOSEST_CANDIDATES_CAP == 1
        and (function()
            local ticks = 0
            local yields = 0
            local previousCap = JustLevelFilter.CLOSEST_CANDIDATES_CAP
            JustLevelFilter.CLOSEST_CANDIDATES_CAP = 1
            JustLevelFilter.ResetSliceLoad()
            JustLevelFilter.BeginTickWork()
            local places = {}
            for i = 1, 5 do
                places[i] = { map = 1420, x = 0.1 * i, y = 0.2 }
            end
            -- Mimic the scan tick: yield when the closest slice cap is hit.
            JustLevelFilter.ClosestPlace(places, { map = 1420, x = 0.21, y = 0.21 }, function()
                ticks = ticks + 1
                if JustLevelFilter.SliceLoadOver() then
                    yields = yields + 1
                    JustLevelFilter.ResetSliceLoad()
                end
            end)
            local closest = JustLevelFilter.tickWork.closest
            JustLevelFilter.EndTickWork()
            JustLevelFilter.CLOSEST_CANDIDATES_CAP = previousCap
            -- Opening note + one re-note after each candidate when the cap is 1.
            return yields >= 5 and closest >= 6 and ticks >= 5 + 2
        end)())
    check("closest place keeps same-map pins in map space",
        (function()
            local calls = 0
            local previous = JustLevelTravel.Yards
            JustLevelTravel.Yards = function()
                calls = calls + 1
                return 1
            end
            local pick = JustLevelFilter.ClosestPlace({
                { map = 1420, x = 0.9, y = 0.9 },
                { map = 1420, x = 0.22, y = 0.22 },
            }, { map = 1420, x = 0.21, y = 0.21 })
            JustLevelTravel.Yards = previous
            return calls == 0 and pick and pick.x == 0.22
        end)())
    check("closest place caps off-map World/Yards reads",
        JustLevelFilter.CLOSEST_YARDS_CAP == 2
        and (function()
            local calls = 0
            local previous = JustLevelTravel.Yards
            JustLevelTravel.Yards = function(from, to)
                calls = calls + 1
                return (to.x or 0) * 1000
            end
            local places = {}
            for i = 1, 20 do
                places[i] = { map = 1415, x = 0.01 * i, y = 0.5 }
            end
            local pick = JustLevelFilter.ClosestPlace(places, { map = 1420, x = 0.2, y = 0.2 })
            JustLevelTravel.Yards = previous
            return calls == JustLevelFilter.CLOSEST_YARDS_CAP and pick and pick.x == 0.01
        end)())
    check("closest place ticks after each off-map Yards read",
        (function()
            local ticks = 0
            local previous = JustLevelTravel.Yards
            JustLevelTravel.Yards = function(from, to)
                return (to.x or 0) * 1000
            end
            JustLevelFilter.ResetSliceLoad()
            JustLevelFilter.BeginTickWork()
            local places = {
                { map = 1415, x = 0.1, y = 0.5 },
                { map = 1415, x = 0.2, y = 0.5 },
                { map = 1415, x = 0.3, y = 0.5 },
            }
            JustLevelFilter.ClosestPlace(places, { map = 1420, x = 0.2, y = 0.2 }, function()
                ticks = ticks + 1
            end)
            local yards = JustLevelFilter.tickWork.yards
            JustLevelFilter.EndTickWork()
            JustLevelTravel.Yards = previous
            -- Check time on all three pins, but only the two actual Yards
            -- reads spend a candidate slot.
            local renotes = math.floor(yards / JustLevelFilter.CLOSEST_CANDIDATES_CAP)
            return ticks == 2 + #places + JustLevelFilter.CLOSEST_YARDS_CAP + renotes
                and yards == JustLevelFilter.CLOSEST_YARDS_CAP
        end)())
    check("item source caps GPS drop-NPC expands under the quest-log note",
        dataText:find("Targets keep the full drop list. GPS only expands a few NPCs", 1, true) ~= nil
        and dataText:find("local placeCap = 1", 1, true) ~= nil)
    check("a finished score yields while preparing camps", mainText:find('"preparing camps"', 1, true) ~= nil)
    check("a finished score yields while showing the list", mainText:find('"showing the list"', 1, true) ~= nil)
    check("a finished score yields before the pathing handoff", mainText:find('"handing off the path"', 1, true) ~= nil)
    check("a finished score yields before the arrow", mainText:find('"aiming the arrow"', 1, true) ~= nil)
    local showBlock = mainText:match('if job%.phase == "show" then(.-)\n    end\n    if job%.phase == "path" then')
    check("list paint always yields before the pathing handoff",
        type(showBlock) == "string"
        and showBlock:find('job.phase = "path"', 1, true) ~= nil
        and showBlock:find("yieldPublish(job, stop() and \"showing the list\" or \"handing off the path\")", 1, true) ~= nil
        and showBlock:find("return", 1, true) ~= nil
        and showBlock:find("submitRoute", 1, true) == nil)
    local pathBlock = mainText:match('if job%.phase == "path" then(.-)\n    end\n    if job%.phase == "arrow" then')
    check("path handoff always yields before aiming",
        type(pathBlock) == "string"
        and pathBlock:find('job.phase = "arrow"', 1, true) ~= nil
        and pathBlock:find("yieldPublish(job, stop() and \"handing off the path\" or \"aiming the arrow\")", 1, true) ~= nil
        and pathBlock:find("return", 1, true) ~= nil
        and pathBlock:find("JustLevelArrow.Refresh", 1, true) == nil)
    check("path handoff defers NavigateRoute off the publish frame",
        type(pathBlock) == "string"
        and pathBlock:find("job.pendingRoute = true", 1, true) ~= nil
        and pathBlock:find("job.expandJourney = true", 1, true) ~= nil
        and pathBlock:find("submitRoute(steps, true, 1)", 1, true) == nil
        and pathBlock:find("submitRoute(steps, true)", 1, true) ~= nil)
    local arrowBlock = mainText:match('if job%.phase == "arrow" then(.-)\n    end\nend')
    check("path handoff submits the current step after publish",
        type(arrowBlock) == "string"
        and arrowBlock:find("job.pendingRoute", 1, true) ~= nil
        and arrowBlock:find("submitRoute(expandSteps, true, 1)", 1, true) ~= nil
        and arrowBlock:find("C_Timer.After(0", 1, true) ~= nil)
    check("a multi-stop journey expands after the deferred handoff",
        type(arrowBlock) == "string"
        and arrowBlock:find("job.expandJourney", 1, true) ~= nil
        and arrowBlock:find("submitRoute(expandSteps, true)", 1, true) ~= nil)
    local arrowFile = io.open("JustLevelArrow.lua", "r")
    local arrowText = arrowFile:read("*a")
    arrowFile:close()
    local refreshBody = arrowText:match("function JustLevelArrow%.Refresh%(%)(.-)\nend\n")
    check("arrow refresh skips the pathing paint",
        type(refreshBody) == "string"
        and refreshBody:find("_Paint", 1, true) == nil
        and refreshBody:find("stepAim", 1, true) ~= nil
        and refreshBody:find("showAim", 1, true) ~= nil)
    check("arrow refresh defers pathing bends for a full poll",
        type(refreshBody) == "string"
        and refreshBody:find("aimAccum = 0", 1, true) ~= nil
        and refreshBody:find("aimAccum = POLL", 1, true) == nil)
end
checkPublishYield()

-- Exercise the timer -> Rebuild -> Trace path, including the work done
-- outside the coroutine. Isolate the event handlers and per-character cache.
local function checkRebuildTrace(fromMap)
    local queue, onEvent = {}
    local ms, bags, decodes, paints = 0, 0, 0, 0
    local pins = {}
    for i = 1, 64 do
        pins[i] = { 51 + (64 - i) / 10, 50 }
    end
    local zone = {
        GetUiMapIdByAreaId = function() return 1443 end,
        IsDungeonZone = function(area)
            ms = ms + 2.1
            return area == 2
        end,
    }
    local env = setmetatable({
        JustLevel = {}, JustLevelData = {}, JustLevelFilter = {}, JustLevelGuides = {},
        JustLevelDB = { guide = "dynamic", trace = true }, JustLevelTraceDB = {},
        JustLevelFlights = false, JustLevelArrow = false, JustLevelTravel = false,
        JustLevelProfessions = { Audit = function() end },
        JustLevelPath = {
            Normalize = function() return "builtin" end, OnCleared = function() end,
            Ready = function() return true end, MissingText = function() return "" end,
        },
        JustLevelUI = { Show = function(steps, meta)
            if meta.routing and not steps[1] then paints = paints + 1 end
        end },
        SlashCmdList = {},
        CreateFrame = function()
            return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end }
        end,
        C_Timer = { After = function(_, f) queue[#queue + 1] = f end },
        debugprofilestop = function() return ms end,
        UnitLevel = function() return 36 end,
        C_Container = {
            GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end,
            GetContainerItemID = function()
                bags = bags + 1
                if bags == 1 then ms = ms + 3.6 end
                return 123
            end,
        },
        C_QuestLog = {
            GetNumQuestLogEntries = function() return 1 end,
            GetInfo = function() return { questID = 99001, title = "Turn in", isComplete = true } end,
            IsQuestFlaggedCompleted = function() return false end,
        },
        Questie = false, GetLibQuestieDB = false,
        QuestieLoader = { ImportModule = function() return zone end },
        LibQuestieDB = {
            Quest = {
                questLevel = function() ms = ms + 0.6; return 36 end,
                finishedBy = function() return { { 11, 12 } } end,
            },
            Npc = { spawns = function(id)
                decodes = decodes + 1
                if id == 11 then return { [1] = pins } end
                return { [2] = { { 50, 50 } } }
            end },
        },
    }, { __index = _G })
    env._G = env
    local ns = {}
    for _, file in ipairs({ "JustLevelFilter.lua", "JustLevelGuides.lua", "JustLevelData.lua", "JustLevel.lua" }) do
        local chunk = assert(loadfile(file, "t", env))
        if setfenv then setfenv(chunk, env) end
        chunk("JustLevel", ns)
    end
    local filter, guides = env.JustLevelFilter, env.JustLevelGuides
    filter.PlayerSpot = function() return { map = fromMap or 1443, x = 0.5, y = 0.5 } end
    if fromMap then
        env.C_Map = { GetMapInfo = function(id)
            if id == 9001 then return { mapType = 5, parentMapID = 1443 } end
            return { mapType = 3 }
        end }
        env.JustLevelTravel = { Yards = function(from, to)
            if to.x then return math.abs(to.x - from.x) * 1000 end
        end }
    end
    guides.UseCharacterGuides(env.JustLevelDB, "Runner")
    local function drain()
        for i = 1, 256 do
            if not queue[1] then return end
            table.remove(queue, 1)()
        end
        error("route did not finish")
    end
    env.JustLevel.Rebuild()
    drain()
    local score, parts = filter.Fitness.Score(filter.traceLive)
    local step = env.JustLevel.steps[1]
    if fromMap then
        local label = fromMap == 9001 and "parent" or "distant"
        check(label .. " map pins keep the best measured outdoor pin without yielding for each memo hit",
            score == 0 and parts.samples < #pins and step and step.map == 1443
            and step.x == pins[2][1] / 100 and #step.places == #pins + 1)
        return
    end
    check("timed rebuild includes bag setup and separates cold zone reads",
        parts.samples > 1 and parts.worstMs >= 3.6 and score == 0)
    check("prefetch replaces the unpinned route with the nearest outdoor pin and all alternatives",
        decodes == 2 and step and step.map == 1443 and step.x == 0.51
        and #step.places == #pins + 1 and not env.JustLevel.meta.routing)
    check("cached same-map pins do not cost a frame, bag walk or repaint each",
        parts.samples < #pins and bags == 2 and paints == 1)
    check("scoring does not serialize the displayed guide on each slice",
        env.JustLevelDB.characters.Runner.sessionCache == nil)

    env.JustLevelData.DropBuiltGuides()
    env.JustLevel.Rebuild()
    env.C_Container.GetContainerItemID = function() return 456 end
    env.LibQuestieDB.Item = { startQuest = function(id) if id == 456 then return 99002 end end }
    onEvent(nil, "BAG_UPDATE")
    drain()
    local first = env.JustLevel.steps[1]
    check("a bag update during a timed scan still adds the new starter",
        first and first.activateItem and first.item.id == 456 and first.questId == 99002)

    onEvent(nil, "PLAYER_LOGOUT")
    local saved = guides.RestoreSessionViews(env.JustLevelDB, "dev").dynamic
    local last = saved and saved.steps[#saved.steps]
    check("logout still saves the complete guide for warm load",
        last and last.x == 0.51 and #last.places == #pins + 1)
end
checkRebuildTrace()
checkRebuildTrace(9001)
checkRebuildTrace(9002)

-- Quest events on a dungeon guide swap prepared stages without a rebuild.
local function checkDungeonStageEvents()
    local queue, onEvent = {}
    local logged, done, objectives, ready = {}, {}, {}, {}
    local aims = 0
    local rows = {
        [881001] = { name = "Clear the Ruins", next = 881002 },
        [881002] = { name = "Report the Ruins", pre = { 881001 } },
    }
    local function field(id, key)
        return rows[id] and rows[id][key]
    end
    local zone = {
        GetUiMapIdByAreaId = function(_, id) return id == 85 and 1420 or nil end,
        IsDungeonZone = function(area) return area == 16611 end,
    }
    local env = setmetatable({
        JustLevel = {}, JustLevelData = {}, JustLevelFilter = {}, JustLevelGuides = {},
        JustLevelDB = { guide = "ruins-of-lordaeron", enabled = true, levelsBelow = 4, levelsAbove = 2 },
        JustLevelTraceDB = {},
        JustLevelFlights = false, JustLevelTravel = false,
        JustLevelArrow = { Refresh = function() aims = aims + 1 end },
        JustLevelProfessions = { Audit = function() end },
        JustLevelPath = {
            Normalize = function() return "builtin" end, OnCleared = function() end,
            Ready = function() return true end, MissingText = function() return "" end,
        },
        JustLevelUI = { Show = function() end, RefreshProgress = function() return true end,
            CompleteSequenceDuration = function() return 1.71 end },
        SlashCmdList = {},
        CreateFrame = function()
            return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end }
        end,
        C_Timer = { After = function(_, f) queue[#queue + 1] = f end },
        GetTime = function() return 100 end,
        UnitLevel = function() return 20 end,
        UnitClass = function() return "WARRIOR", "WARRIOR" end,
        UnitFactionGroup = function() return "Horde" end,
        UnitRace = function() return "Orc", "Orc" end,
        IsInInstance = function() return false end,
        GetInstanceInfo = function() return "Tirisfal Glades" end,
        IsQuestComplete = false, GetNumQuestLeaderBoards = false, GetQuestLogLeaderBoard = false,
        C_QuestLog = {
            GetNumQuestLogEntries = function() return #logged end,
            GetInfo = function(i)
                local id = logged[i]
                return id and { questID = id, title = field(id, "name"), level = 20, isComplete = ready[id] and 1 or 0 }
            end,
            GetQuestObjectives = function(id) return objectives[id] end,
            IsQuestFlaggedCompleted = function(id) return done[id] and true or false end,
        },
        IsQuestFlaggedCompleted = function(id) return done[id] and true or false end,
        Questie = false, GetLibQuestieDB = false,
        QuestieLoader = { ImportModule = function(_, name) return name == "ZoneDB" and zone or nil end },
        LibQuestieDB = {
            Quest = {
                GetAllIds = function() return { 881001, 881002 } end,
                name = function(id) return field(id, "name") end,
                questLevel = function(id) return rows[id] and 20 or nil end,
                requiredLevel = function(id) return rows[id] and 15 or nil end,
                zoneOrSort = function(id) return rows[id] and 16611 or 0 end,
                startedBy = function(id) return rows[id] and { { 7001 } } or nil end,
                finishedBy = function(id) return rows[id] and { { 7001 } } or nil end,
                preQuestSingle = function(id) return field(id, "pre") end,
                nextQuestInChain = function(id) return field(id, "next") end,
                objectives = function(id) return rows[id] and { { { 7101 }, { 7102 } } } or nil end,
                objectivesText = function(id) return rows[id] and { "Ghoul slain", "Wraith slain" } or nil end,
            },
            Npc = {
                name = function(id) return ({ [7001] = "Giver", [7101] = "Ghoul", [7102] = "Wraith" })[id] end,
                spawns = function(id)
                    local at = ({ [7001] = { 60, 50 }, [7101] = { 20, 20 }, [7102] = { 80, 80 } })[id]
                    return at and { [85] = { at } } or nil
                end,
            },
            Object = {},
            Item = { GetAllIds = function() return {} end },
        },
    }, { __index = _G })
    env._G = env
    local ns = {}
    for _, file in ipairs({ "JustLevelFilter.lua", "JustLevelGuides.lua", "Dungeons/1-19/RuinsOfLordaeron.lua",
        "JustLevelData.lua", "JustLevel.lua" }) do
        local chunk = assert(loadfile(file, "t", env))
        if setfenv then setfenv(chunk, env) end
        chunk("JustLevel", ns)
    end
    env.JustLevelFilter.PlayerSpot = function() return { map = 1420, x = 0.5, y = 0.5 } end
    env.JustLevelFilter.LivePlayerSpot = env.JustLevelFilter.PlayerSpot
    local function drain()
        for _ = 1, 2000 do
            if not queue[1] then return end
            table.remove(queue, 1)()
        end
        error("dungeon stages did not finish")
    end
    local function count(id, kind)
        local n = 0
        for _, step in ipairs(env.JustLevel.steps or {}) do
            if step.questId == id and (not kind or step.kind == kind) then n = n + 1 end
        end
        return n
    end
    env.JustLevelPath.SyncArrow = function() end
    env.JustLevelUI.NormalizeTheme = function(theme) return theme end
    env.JustLevelProfessions.Invalidate = function() end
    env.JustLevelGuides.UseCharacterGuides = function() return true end
    onEvent(nil, "PLAYER_ENTERING_WORLD", true, false)
    env.JustLevel.Rebuild()
    drain()
    check("a published dungeon guide prepares its stages in the background",
        env.JustLevelData.DungeonStagesReady("ruins-of-lordaeron") and count(881001, "pickup") == 1)
    local builds, fullDrops = 0, 0
    local build, invalidate = env.JustLevelData.Build, env.JustLevelData.Invalidate
    env.JustLevelData.Build = function(...) builds = builds + 1; return build(...) end
    env.JustLevelData.Invalidate = function() fullDrops = fullDrops + 1; return invalidate() end
    aims = 0

    logged = { 881001 }
    objectives[881001] = {
        { text = "Ghoul slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
        { text = "Wraith slain: 0/2", type = "monster", numFulfilled = 0, numRequired = 2, finished = false },
    }
    onEvent(nil, "QUEST_ACCEPTED", 881001)
    check("QUEST_ACCEPTED swaps to the dungeon objectives at once",
        count(881001, "kill") == 2 and aims > 0 and not env.JustLevel.HubPaused())
    onEvent(nil, "QUEST_LOG_UPDATE")
    drain()

    objectives[881001][1].numFulfilled = 2
    objectives[881001][1].text = "Ghoul slain: 2/2"
    objectives[881001][1].finished = true
    onEvent(nil, "QUEST_LOG_UPDATE")
    check("a finished dungeon objective leaves the list at once", count(881001, "kill") == 1)
    drain()

    objectives[881001][2].numFulfilled = 2
    objectives[881001][2].text = "Wraith slain: 2/2"
    objectives[881001][2].finished = true
    ready[881001] = true
    onEvent(nil, "QUEST_LOG_UPDATE")
    check("a completed dungeon quest shows its turn-in at once", count(881001, "turnin") == 1)
    drain()

    done[881001], logged = true, {}
    onEvent(nil, "QUEST_TURNED_IN", 881001)
    check("QUEST_TURNED_IN drops the dungeon quest and keeps the follow-up",
        count(881001) == 0 and count(881002, "pickup") == 1 and not env.JustLevel.HubPaused())
    onEvent(nil, "QUEST_REMOVED", 881001)
    drain()
    onEvent(nil, "PLAYER_LEVEL_UP", 21)
    drain()
    logged = { 881002 }
    onEvent(nil, "QUEST_ACCEPTED", 881002)
    check("a quest event after leveling up still swaps the prepared stage",
        count(881002, "kill") == 2 and not env.JustLevel.HubPaused() and env.JustLevel.meta.playerLevel == 21)
    drain()
    logged = {}
    onEvent(nil, "QUEST_LOG_UPDATE")
    drain()
    check("ordinary dungeon quest events do not rebuild the guide", builds == 0 and fullDrops == 0)

    local function hasDoor()
        for _, step in ipairs(env.JustLevel.steps or {}) do
            if step.kind == "enter" then return true end
        end
        return false
    end
    env.IsInInstance = function() return true, "party" end
    env.GetInstanceInfo = function() return "Ruins of Lordaeron", "party" end
    onEvent(nil, "QUEST_LOG_UPDATE")
    onEvent(nil, "PLAYER_ENTERING_WORLD", false, false)
    drain()
    check("entering an instance keeps the dungeon stages and drops the entrance",
        builds == 0 and fullDrops == 0 and not hasDoor() and env.JustLevelData.DungeonStagesReady("ruins-of-lordaeron"))
    env.IsInInstance = function() return false end
    env.GetInstanceInfo = function() return "Tirisfal Glades" end
    onEvent(nil, "PLAYER_ENTERING_WORLD", false, false)
    onEvent(nil, "ZONE_CHANGED_NEW_AREA")
    drain()
    check("leaving an instance keeps the dungeon stages and restores the entrance",
        builds == 0 and fullDrops == 0 and hasDoor() and env.JustLevelData.DungeonStagesReady("ruins-of-lordaeron"))

    env.JustLevelDB.levelsAbove = 5
    logged = { 881002 }
    onEvent(nil, "QUEST_ACCEPTED", 881002)
    check("an uncovered dungeon quest event falls back without dropping static caches",
        env.JustLevel.HubPaused() and fullDrops == 0)

    env.JustLevelDB.levelsAbove = 2
    env.IsInInstance = function() return true, "party" end
    env.GetInstanceInfo = function() return "Ruins of Lordaeron", "party" end
    onEvent(nil, "PLAYER_ENTERING_WORLD", false, true)
    check("a reload inside an instance still rebuilds the dungeon guide", fullDrops > 0)
end
checkDungeonStageEvents()

local function checkGuideRides()
    JustLevelTravel.Reset()
    local previousFind = EasyFind
    EasyFind = nil
    local hillsbrad = { map = 1424, x = 0.55, y = 0.35, wx = -400, wy = -700, continent = 0 }
    local westfall = { map = 1436, x = 0.371, y = 0.501, wx = -10800, wy = 1100, continent = 0 }
    local barrens = { map = 1413, x = 0.461, y = 0.743, wx = -2000, wy = -2800, continent = 1 }
    local nearby = { map = 1424, x = 0.56, y = 0.36, wx = -420, wy = -710, continent = 0 }
    local hordeKnown = { ids = { [11] = true, [13] = true, [18] = true, [20] = true, [21] = true }, names = {} }
    local allianceKnown = { ids = { [2] = true, [4] = true, [7] = true, [14] = true, [19] = true }, names = {} }
    local hordeRide = JustLevelTravel.SuggestRide(hillsbrad, westfall, {
        faction = "Horde",
        class = "WARRIOR",
        known = hordeKnown,
        speed = 7,
    })
    check("Horde Hillsbrad to Westfall flies toward Grom'gol",
        hordeRide and hordeRide.kind == "flight" and hordeRide.arrive and hordeRide.arrive.id == 20
        and hordeRide.depart and (hordeRide.depart.id == 13 or hordeRide.depart.id == 11))
    local allianceRide = JustLevelTravel.SuggestRide(hillsbrad, westfall, {
        faction = "Alliance",
        class = "WARRIOR",
        known = allianceKnown,
        speed = 7,
    })
    check("Alliance Hillsbrad to Westfall flies toward Sentinel Hill",
        allianceRide and allianceRide.kind == "flight" and allianceRide.arrive and allianceRide.arrive.id == 4
        and allianceRide.depart and (allianceRide.depart.id == 14 or allianceRide.depart.id == 2 or allianceRide.depart.id == 7))
    check("a short hop in Hillsbrad stays a walk",
        JustLevelTravel.SuggestRide(hillsbrad, nearby, {
            faction = "Horde", class = "WARRIOR", known = hordeKnown, speed = 7,
        }) == nil)
    check("an unknown Horde network does not invent a Westfall flight",
        JustLevelTravel.SuggestRide(hillsbrad, westfall, {
            faction = "Horde", class = "WARRIOR", known = { ids = {}, names = {} }, speed = 7,
        }) == nil)
    local continentRide = JustLevelTravel.SuggestRide(hillsbrad, barrens, {
        faction = "Horde",
        class = "WARRIOR",
        known = hordeKnown,
        speed = 7,
    })
    check("Horde Hillsbrad to the Barrens flies toward the Undercity zeppelin",
        continentRide and continentRide.kind == "flight" and continentRide.arrive
        and (continentRide.arrive.id == 11 or continentRide.arrive.id == 20 or continentRide.arrive.id == 18))
    local bag = JustLevelGuides.SleepingBag("Horde", {}, { [79007] = true })
    check("the Horde sleeping bag turn-in is Westfall", bag[1] and bag[1].map == 1436)
    local listed = JustLevelData.WithTravelRide({
        {
            map = 1436, x = 0.371, y = 0.501, wx = -10800, wy = 1100, continent = 0,
            kind = "turnin", title = "... and that note you found", questId = 79007,
        },
    }, hillsbrad, { faction = "Horde", class = "WARRIOR", known = hordeKnown, speed = 7 })
    check("the Cozy Sleeping Bag list starts with the Grom'gol flight",
        listed[1] and listed[1].ride and listed[1].kind == "flight"
        and listed[1].title == "Fly to Grom'gol" and listed[2] and listed[2].questId == 79007)
    local allianceBag = JustLevelGuides.SleepingBag("Alliance", {}, {})
    check("the Alliance sleeping bag starts in Westfall", allianceBag[1] and allianceBag[1].map == 1436)
    local allianceListed = JustLevelData.WithTravelRide({
        {
            map = 1436, x = 0.371, y = 0.501, wx = -10800, wy = 1100, continent = 0,
            kind = "pickup", title = "... and that note you found", questId = 79008,
        },
    }, hillsbrad, { faction = "Alliance", class = "WARRIOR", known = allianceKnown, speed = 7 })
    check("an Alliance Hillsbrad pickup list starts with the Sentinel Hill flight",
        allianceListed[1] and allianceListed[1].ride and allianceListed[1].title == "Fly to Sentinel Hill")
    check("a boat step labels Boat", JustLevelFilter.KindLabel("boat") == "Boat")
    check("a hearth step labels Hearth", JustLevelFilter.KindLabel("hearth") == "Hearth")
    check("using the hearth is the cast time", JustLevelFilter.WorkSeconds("hearth", 1) == 10)

    local hearthHub = { map = 1429, x = 0.40, y = 0.60, wx = 0, wy = 0, continent = 0 }
    local hearthFar = { map = 1436, x = 0.50, y = 0.50, wx = 7000, wy = 0, continent = 0 }
    local hearthNear = { map = 1436, x = 0.51, y = 0.50, wx = 2100, wy = 0, continent = 0 }
    local bound = {
        ready = true,
        cooldown = 0,
        bind = { map = 1429, x = 0.40, y = 0.60, wx = 0, wy = 0, continent = 0, name = "Goldshire" },
    }
    local hearthWalk = JustLevelTravel.Seconds(hearthFar, hearthHub, { speed = 7 })
    local hearthHop = JustLevelTravel.Seconds(hearthFar, hearthHub, {
        speed = 7,
        origin = hearthFar,
        hearth = bound,
    })
    check("a far walk is long enough that the hearth can save five minutes",
        hearthWalk and hearthWalk > 300)
    check("the hearth is used when it saves at least five minutes",
        hearthHop and hearthWalk and math.abs(hearthHop - (10 + 0)) < 0.05
        and (hearthWalk - hearthHop) >= 300)
    local cooled = JustLevelTravel.Seconds(hearthFar, hearthHub, {
        speed = 7,
        origin = hearthFar,
        hearth = { ready = true, cooldown = 800, bind = bound.bind },
    })
    check("hearth cooldown counts against the five minute saving",
        cooled and hearthWalk and math.abs(cooled - hearthWalk) < 0.05)
    local unknown = JustLevelTravel.Seconds(hearthFar, hearthHub, {
        speed = 7,
        origin = hearthFar,
        hearth = { ready = false, cooldown = 0 },
    })
    check("an unknown bind does not spend the hearth",
        unknown and hearthWalk and math.abs(unknown - hearthWalk) < 0.05)
    local shortWalk = JustLevelTravel.Seconds(hearthNear, hearthHub, { speed = 7 })
    local shortHearth = JustLevelTravel.Seconds(hearthNear, hearthHub, {
        speed = 7,
        origin = hearthNear,
        hearth = bound,
    })
    check("a saving under five minutes keeps the walk",
        shortWalk and shortHearth and (shortWalk - 10) < 300
        and math.abs(shortHearth - shortWalk) < 0.05)
    local floorFrom = { map = 1436, x = 0.51, y = 0.50, wx = 2170, wy = 0, continent = 0 }
    local floorWalk = JustLevelTravel.Seconds(floorFrom, hearthHub, { speed = 7 })
    local floorHearth = JustLevelTravel.Seconds(floorFrom, hearthHub, {
        speed = 7,
        origin = floorFrom,
        hearth = bound,
    })
    check("a saving of exactly five minutes spends the hearth",
        floorWalk and floorHearth and math.abs((floorWalk - 10) - 300) < 0.05
        and math.abs(floorHearth - 10) < 0.05)
    local midHop = JustLevelTravel.Seconds(hearthFar, hearthHub, {
        speed = 7,
        origin = hearthHub,
        hearth = bound,
    })
    check("a later hop does not spend the hearth again",
        midHop and hearthWalk and math.abs(midHop - hearthWalk) < 0.05)
    local hearthRide = JustLevelTravel.SuggestRide(hearthFar, hearthHub, {
        speed = 7,
        hearth = bound,
    })
    check("the pane ride is the hearth when that trip saves five minutes",
        hearthRide and hearthRide.kind == "hearth" and hearthRide.arrive
        and hearthRide.arrive.name == "Goldshire")
    local listedHearth = JustLevelData.WithTravelRide({
        { map = 1429, x = 0.42, y = 0.61, wx = 20, wy = 10, continent = 0, kind = "turnin", title = "Goldshire turn-in" },
    }, hearthFar, { speed = 7, hearth = bound })
    check("the route starts with Hearth to the bind",
        listedHearth[1] and listedHearth[1].ride and listedHearth[1].kind == "hearth"
        and listedHearth[1].title == "Hearth to Goldshire")
    local hubSteps = {
        { map = 1429, x = 0.41, y = 0.60, wx = 10, wy = 0, continent = 0, kind = "pickup", title = "A" },
        { map = 1429, x = 0.42, y = 0.61, wx = 20, wy = 10, continent = 0, kind = "turnin", title = "B" },
        { map = 1429, x = 0.39, y = 0.59, wx = -10, wy = -8, continent = 0, kind = "turnin", title = "C" },
        { map = 1436, x = 0.50, y = 0.50, wx = 7000, wy = 0, continent = 0, kind = "kill", title = "Far" },
    }
    local hub = JustLevelTravel.QuestingHub(hearthHub, hubSteps)
    check("three nearby pickup and turn-in stops are a questing hub",
        hub and hub.stops == 3 and hub.map == 1429)
    check("one kill stop is not a questing hub",
        JustLevelTravel.QuestingHub(hearthFar, hubSteps) == nil)

    local previousChat = DEFAULT_CHAT_FRAME
    local previousSpot = JustLevelFilter.LivePlayerSpot
    local previousBind = GetBindLocation
    local previousZone = GetMinimapZoneText
    local previousRest = IsResting
    local previousGuid = UnitGUID
    local chat = {}
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) chat[#chat + 1] = text end }
    JustLevelFilter.LivePlayerSpot = function()
        return hearthHub
    end
    GetBindLocation = function()
        return "Goldshire"
    end
    GetMinimapZoneText = function()
        return "Goldshire"
    end
    IsResting = function()
        return true
    end
    UnitGUID = function()
        return "Player-1-HEARTH"
    end
    JustLevelDB = JustLevelDB or {}
    JustLevelDB.hearthBind = nil
    JustLevelHearth.Forget()
    local placed = JustLevelHearth.NotePlace()
    check("resting at the bind inn records that pin",
        placed and placed.map == 1429 and placed.name == "Goldshire")
    GetBindLocation = function()
        return "Lion's Pride Inn"
    end
    local previousQuestie = JustLevelData.QuestieLib
    local previousUiMap = JustLevelData.UiMapForArea
    local previousUnitExists = UnitExists
    local previousInteract = CheckInteractDistance
    local previousGossip = C_GossipInfo
    local previousPlates = C_NamePlate
    local previousTip = C_TooltipInfo
    local innLib = {
        Enum = { npcFlags = { INNKEEPER = 128 } },
        Npc = {
            GetAllIds = function()
                return { 295, 6806 }
            end,
            npcFlags = function(id)
                if id == 295 or id == 6806 then
                    return 128
                end
                return 0
            end,
            subName = function(id)
                if id == 6806 then
                    return "Innkeeper Assistant"
                end
                if id == 295 then
                    return "Innkeeper"
                end
                return nil
            end,
            spawns = function(id)
                if id == 295 then
                    return { [12] = { { 40, 60 } } }
                end
                if id == 6806 then
                    return { [12] = { { 40.1, 60.1 } } }
                end
                return nil
            end,
        },
    }
    local farInnLib = {
        Enum = { npcFlags = { INNKEEPER = 128 } },
        Npc = {
            GetAllIds = function()
                return { 295 }
            end,
            npcFlags = function()
                return 128
            end,
            subName = function()
                return "Innkeeper"
            end,
            spawns = function()
                return { [12] = { { 10, 10 } } }
            end,
        },
    }
    JustLevelData.UiMapForArea = function(areaId)
        if areaId == 12 then
            return 1429
        end
        return nil
    end
    JustLevelData.QuestieLib = function()
        return nil
    end
    UnitExists = function()
        return false
    end
    C_GossipInfo = nil
    C_NamePlate = nil
    C_TooltipInfo = nil
    JustLevelHearth.Forget()
    JustLevelHearth.NoteRoute(hubSteps, { guide = "dynamic" })
    check("a hub with no nearby inn does not suggest a bind", #chat == 0)
    JustLevelData.QuestieLib = function()
        return farInnLib
    end
    JustLevelHearth.Forget()
    JustLevelHearth.NoteRoute(hubSteps, { guide = "dynamic" })
    check("an innkeeper across the zone does not suggest a bind", #chat == 0)
    JustLevelData.QuestieLib = function()
        return innLib
    end
    JustLevelHearth.Forget()
    JustLevelHearth.NoteRoute(hubSteps, { guide = "dynamic" })
    JustLevelHearth.NoteRoute(hubSteps, { guide = "dynamic" })
    check("a hub with an inn suggests a bind",
        #chat == 1 and chat[1]:find("Bind your hearthstone at Goldshire", 1, true) ~= nil)
    check("the hub bind suggestion prints once",
        #chat == 1 and chat[1]:find("Bind your hearthstone at Goldshire", 1, true) ~= nil)
    JustLevelHearth.NoteRoute({ hubSteps[4] }, { guide = "dynamic" })
    JustLevelFilter.LivePlayerSpot = previousSpot
    GetBindLocation = previousBind
    GetMinimapZoneText = previousZone
    IsResting = previousRest
    UnitGUID = previousGuid
    UnitExists = previousUnitExists
    CheckInteractDistance = previousInteract
    C_GossipInfo = previousGossip
    C_NamePlate = previousPlates
    C_TooltipInfo = previousTip
    JustLevelData.QuestieLib = previousQuestie
    JustLevelData.UiMapForArea = previousUiMap
    DEFAULT_CHAT_FRAME = previousChat
    JustLevelHearth.Forget()
    check("builtin rides cover the Forever boat and zeppelin docks",
        #JustLevelTravel.BuiltinRides() >= 6)
    local function builtinDock(fromName, toName)
        local rides = JustLevelTravel.BuiltinRides()
        for i = 1, #rides do
            local ride = rides[i]
            if ride.from and ride.to and ride.from.name == fromName and ride.to.name == toName then
                return ride.from, ride.to
            end
        end
    end
    local auberdineMenethil, menethilDock = builtinDock("Auberdine", "Menethil Harbor")
    check("the Auberdine boat to Menethil Harbor boards the south pier",
        auberdineMenethil and auberdineMenethil.map == 1439
        and auberdineMenethil.x == 0.323 and auberdineMenethil.y == 0.441
        and menethilDock and menethilDock.map == 1437
        and menethilDock.x == 0.045 and menethilDock.y == 0.567)
    local menethilFrom, auberdineArrive = builtinDock("Menethil Harbor", "Auberdine")
    check("the Menethil boat to Auberdine boards the north pier",
        menethilFrom and menethilFrom.x == 0.045 and menethilFrom.y == 0.567
        and auberdineArrive and auberdineArrive.x == 0.323 and auberdineArrive.y == 0.441)
    local auberdineRut, rutDock = builtinDock("Auberdine", "Rut'theran Village")
    check("the Auberdine boat to Rut'theran Village boards the north pier",
        auberdineRut and auberdineRut.x == 0.333 and auberdineRut.y == 0.398
        and rutDock and rutDock.x == 0.548 and rutDock.y == 0.972)
    local ratchetDock, bootyDock = builtinDock("Ratchet", "Booty Bay")
    check("Ratchet and Booty Bay board the ship docks",
        ratchetDock and ratchetDock.x == 0.638 and ratchetDock.y == 0.388
        and bootyDock and bootyDock.x == 0.257 and bootyDock.y == 0.731)
    local gromDock, orgGromDock = builtinDock("Grom'gol", "Orgrimmar")
    check("the Grom'gol zeppelin boards the Stranglethorn tower and lands on the Durotar tower",
        gromDock and gromDock.x == 0.312 and gromDock.y == 0.304
        and orgGromDock and orgGromDock.map == 1411
        and orgGromDock.x == 0.505 and orgGromDock.y == 0.127)
    local ucDock, orgUcDock = builtinDock("Undercity", "Orgrimmar")
    check("the Undercity zeppelin boards the Tirisfal tower and the Durotar tower",
        ucDock and ucDock.x == 0.606 and ucDock.y == 0.589
        and orgUcDock and orgUcDock.x == 0.510 and orgUcDock.y == 0.139)
    local featherDock, feralasDock = builtinDock("Feathermoon", "Feralas")
    check("the Feathermoon ferry boards the island dock and the mainland dock",
        featherDock and featherDock.x == 0.310 and featherDock.y == 0.395
        and feralasDock and feralasDock.x == 0.435 and feralasDock.y == 0.426)
    local travelDockFile = io.open("JustLevelTravel.lua", "r")
    local travelDockText = travelDockFile:read("*a")
    travelDockFile:close()
    check("builtin docks are not the nearby flight-master pins",
        travelDockText:find("0.3640, 0.4562", 1, true) == nil
        and travelDockText:find("0.0952, 0.5966", 1, true) == nil
        and travelDockText:find("Dock pins sit on the nearby flight-master catalog coords.", 1, true) == nil)
    local smGuide = io.open("Dungeons/30-39/ScarletMonastery.lua", "r")
    local smGuideText = smGuide:read("*a")
    smGuide:close()
    check("the Scarlet Monastery guide reads the shared dock table",
        smGuideText:find("0.323", 1, true) == nil
        and smGuideText:find("0.3640", 1, true) == nil
        and smGuideText:find("Menethil", 1, true) == nil)
    local auberdineTown = { map = 1439, x = 0.370, y = 0.420, wx = 6499.3, wy = 518.2, continent = 1 }
    local scarletDoor = { map = 1420, x = 0.826, y = 0.338, wx = 2819.3, wy = -699.2, continent = 0 }
    local smRides = JustLevelTravel.SuggestRides(auberdineTown, scarletDoor, {
        faction = "Alliance", class = "WARRIOR", known = { ids = {}, names = {} }, speed = 7,
    })
    check("an Alliance trip from Auberdine to Scarlet Monastery boards the Menethil boat",
        smRides and smRides[1] and smRides[1].kind == "boat"
        and smRides[1].titleDest == "Menethil Harbor"
        and smRides[1].depart and smRides[1].depart.map == 1439
        and smRides[1].depart.x == 0.323 and smRides[1].depart.y == 0.441)
    local smListed = JustLevelData.WithTravelRide({
        { map = 1420, x = 0.826, y = 0.338, wx = 2819.3, wy = -699.2, continent = 0, kind = "goto", title = "Scarlet Monastery" },
    }, auberdineTown, { faction = "Alliance", class = "WARRIOR", known = { ids = {}, names = {} }, speed = 7 })
    check("the Scarlet Monastery list from Auberdine starts with Boat to Menethil Harbor",
        smListed[1] and smListed[1].ride and smListed[1].title == "Boat to Menethil Harbor"
        and smListed[1].x == 0.323 and smListed[1].y == 0.441)
    local dataRide = io.open("JustLevelData.lua", "r")
    local dataRideText = dataRide:read("*a")
    dataRide:close()
    check("every finished guide can prepend a travel ride",
        dataRideText:find("JustLevelData.WithTravelRide(steps)", 1, true) ~= nil
        and dataRideText:find("function JustLevelData.WithTravelRide", 1, true) ~= nil
        and dataRideText:find("JustLevelTravel.SuggestRides", 1, true) ~= nil)
    local stonetalonKnown = {
        ids = { [10] = true, [11] = true, [13] = true, [18] = true, [20] = true, [21] = true, [23] = true, [25] = true, [29] = true },
        names = {},
    }
    local sepulcher = { map = 1421, x = 0.4556, y = 0.4242, wx = 478.9, wy = 1536.6, continent = 0 }
    local undercity = { map = 1458, x = 0.6309, y = 0.4832, wx = 1568.6, wy = 268.0, continent = 0 }
    local undercityTown = { map = 1458, x = 0.62, y = 0.40, wx = 1500, wy = 350, continent = 0 }
    local camp = { map = 1442, x = 0.406, y = 0.524, wx = 700, wy = 1400, continent = 1, title = "Stepping Stones", questId = 79192 }
    local rideCtx = { faction = "Horde", class = "WARRIOR", known = stonetalonKnown, speed = 7 }
    local fromSepulcher = JustLevelTravel.SuggestRides(sepulcher, camp, rideCtx)
    check("Sepulcher to Stonetalon flies to Undercity, then takes the zeppelin",
        fromSepulcher and fromSepulcher[1] and fromSepulcher[1].kind == "flight"
        and fromSepulcher[1].arrive and fromSepulcher[1].arrive.id == 11
        and fromSepulcher[2] and fromSepulcher[2].kind == "zeppelin"
        and fromSepulcher[2].arrive and fromSepulcher[2].arrive.name == "Orgrimmar"
        and fromSepulcher[3] and fromSepulcher[3].kind == "flight"
        and fromSepulcher[3].arrive and fromSepulcher[3].arrive.id == 29)
    local fromUndercity = JustLevelTravel.SuggestRides(undercityTown, camp, rideCtx)
    check("Undercity to Stonetalon takes the Orgrimmar zeppelin, then flies to Sun Rock",
        fromUndercity and fromUndercity[1] and fromUndercity[1].kind == "zeppelin"
        and fromUndercity[1].arrive and fromUndercity[1].arrive.name == "Orgrimmar"
        and fromUndercity[2] and fromUndercity[2].kind == "flight"
        and fromUndercity[2].arrive and fromUndercity[2].arrive.id == 29)
    local landed = JustLevelData.WithTravelRide({
        {
            ride = true, kind = "flight", map = 1421, x = 0.4556, y = 0.4242,
            title = "Fly to Undercity", arriveMap = 1458,
        },
        camp,
    }, undercityTown, rideCtx)
    check("landing in Undercity replaces Fly to Undercity with the Stonetalon rides",
        landed[1] and landed[1].ride and landed[1].kind == "boat"
        and landed[1].title == "Zeppelin to Orgrimmar"
        and landed[1].detail == "Take the zeppelin from Undercity to Orgrimmar"
        and landed[2] and landed[2].ride and landed[2].title == "Fly to Sun Rock Retreat"
        and landed[3] and landed[3].questId == 79192
        and landed[1].title ~= "Fly to Grom'gol")
    local listedCamp = JustLevelData.WithTravelRide({ camp }, sepulcher, rideCtx)
    check("the Stonetalon list names each remaining ride in order",
        listedCamp[1] and listedCamp[1].title == "Fly to Undercity"
        and listedCamp[2] and listedCamp[2].title == "Zeppelin to Orgrimmar"
        and listedCamp[3] and listedCamp[3].title == "Fly to Sun Rock Retreat"
        and listedCamp[4] and listedCamp[4].questId == 79192)
    local arrived = JustLevelTravel.SuggestRides(undercity, camp, rideCtx)
    check("standing in Undercity does not suggest flying to Grom'gol",
        arrived and arrived[1] and arrived[1].kind == "zeppelin"
        and arrived[1].titleDest == "Orgrimmar")
    local gromgol = { map = 1434, x = 0.3251, y = 0.2928, wx = -12414.2, wy = 146.3, continent = 0 }
    local fromGromgol = JustLevelTravel.SuggestRides(gromgol, camp, rideCtx)
    check("a player already in Grom'gol still takes that zeppelin to Orgrimmar",
        fromGromgol and fromGromgol[1] and fromGromgol[1].kind == "zeppelin"
        and fromGromgol[1].depart and fromGromgol[1].depart.name == "Grom'gol")
    local previousMap = C_Map
    local previousMemo = JustLevelFilter.mapInfoMemo
    C_Map = {
        GetMapInfo = function(id)
            local names = {
                [1411] = "Durotar",
                [1420] = "Tirisfal Glades",
                [1421] = "Silverpine Forest",
                [1424] = "Hillsbrad Foothills",
                [1434] = "Stranglethorn Vale",
                [1436] = "Westfall",
                [1442] = "Stonetalon Mountains",
                [1454] = "Orgrimmar",
                [1458] = "Undercity",
            }
            local name = names[id]
            if not name then
                return { mapType = 3 }
            end
            return { name = name, mapType = 3 }
        end,
    }
    JustLevelFilter.mapInfoMemo = nil
    if not (JustLevelUI and JustLevelUI.ListedGuideRows) then
        dofile("JustLevelUI.lua")
    end
    local nearbyListed = JustLevelUI.ListedGuideRows({
        { map = 1424, kind = "kill", title = "Hillsbrad wolves" },
        { map = 1424, kind = "pickup", title = "Hillsbrad pickup" },
    }, hillsbrad.map)
    check("a same-zone Hillsbrad list shows no zone card",
        nearbyListed[1] and not nearbyListed[1].zone and nearbyListed[2] and not nearbyListed[2].zone)
    local bagCards = JustLevelUI.ListedGuideRows(listed, hillsbrad.map)
    check("the Cozy Sleeping Bag list from Hillsbrad names Stranglethorn before the flight",
        bagCards[1] and bagCards[1].zone and bagCards[1].title == "Stranglethorn Vale"
        and bagCards[2] and bagCards[2].step and bagCards[2].step.title == "Fly to Grom'gol"
        and bagCards[3] and bagCards[3].zone and bagCards[3].title == "Westfall"
        and bagCards[4] and bagCards[4].step and bagCards[4].step.questId == 79007
        and listed[1] and listed[1].title == "Fly to Grom'gol")
    local undercityCards = JustLevelUI.ListedGuideRows(
        JustLevelData.WithTravelRide({ camp }, undercityTown, rideCtx),
        undercityTown.map)
    check("Undercity to Stonetalon shows Durotar, then Stonetalon, without dropping rides",
        undercityCards[1] and undercityCards[1].zone and undercityCards[1].title == "Durotar"
        and undercityCards[2] and undercityCards[2].step and undercityCards[2].step.title == "Zeppelin to Orgrimmar"
        and undercityCards[3] and undercityCards[3].zone and undercityCards[3].title == "Stonetalon Mountains"
        and undercityCards[4] and undercityCards[4].step and undercityCards[4].step.title == "Fly to Sun Rock Retreat"
        and undercityCards[5] and undercityCards[5].step and undercityCards[5].step.questId == 79192)
    local sepulcherCards = JustLevelUI.ListedGuideRows(listedCamp, sepulcher.map)
    check("Sepulcher to Stonetalon names Undercity, Durotar, and Stonetalon",
        sepulcherCards[1] and sepulcherCards[1].zone and sepulcherCards[1].title == "Undercity"
        and sepulcherCards[2] and sepulcherCards[2].step and sepulcherCards[2].step.title == "Fly to Undercity"
        and sepulcherCards[3] and sepulcherCards[3].zone and sepulcherCards[3].title == "Durotar"
        and sepulcherCards[4] and sepulcherCards[4].step and sepulcherCards[4].step.title == "Zeppelin to Orgrimmar"
        and sepulcherCards[5] and sepulcherCards[5].zone and sepulcherCards[5].title == "Stonetalon Mountains"
        and sepulcherCards[6] and sepulcherCards[6].step and sepulcherCards[6].step.title == "Fly to Sun Rock Retreat"
        and sepulcherCards[7] and sepulcherCards[7].step and sepulcherCards[7].step.questId == 79192)
    C_Map = previousMap
    JustLevelFilter.mapInfoMemo = previousMemo
    EasyFind = previousFind
    JustLevelTravel.Reset()
end
checkGuideRides()

local function checkHillsbradWetJob()
    JustLevelTravel.Reset()
    local previousFind = EasyFind
    EasyFind = nil
    local previousMap = C_Map
    local previousVector = CreateVector2D
    local previousMemo = JustLevelFilter.mapInfoMemo
    -- Classic WorldMapArea: width, height, left (world Y), top (world X).
    local bounds = {
        [1411] = { 5287.5, 3525, -1962.5, 1808.33 },
        [1417] = { 3600.00, 2400.00, -866.667, -133.333 },
        [1420] = { 4518.75, 3012.5, 3033.33, 3837.5 },
        [1424] = { 3200.00, 2133.33, 1066.67, 400 },
        [1432] = { 2758.33, 1839.58, -1993.75, -4487.5 },
        [1442] = { 4883.33, 3256.25, 3245.83, 2916.67 },
        [1454] = { 1402.61, 935.42, -3680.6, 2273.88 },
        [1458] = { 959.38, 640.1, 873.193, 1877.94 },
    }
    C_Map = {
        GetWorldPosFromMapPos = function(map, vec)
            local box = bounds[map]
            if not box or type(vec) ~= "table" then
                return nil
            end
            local wx = box[4] - vec.y * box[2]
            local wy = box[3] - vec.x * box[1]
            local continent = JustLevelFlights.ContinentOf(map) or 0
            return continent, { x = wx, y = wy }
        end,
        GetMapInfo = function(id)
            local names = {
                [1411] = "Durotar",
                [1417] = "Arathi Highlands",
                [1420] = "Tirisfal Glades",
                [1424] = "Hillsbrad Foothills",
                [1432] = "Loch Modan",
                [1442] = "Stonetalon Mountains",
                [1454] = "Orgrimmar",
                [1458] = "Undercity",
            }
            local name = names[id]
            if not name then
                return { mapType = 3 }
            end
            return { name = name, mapType = 3 }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end
    JustLevelFilter.mapInfoMemo = nil
    JustLevelTravel.Reset()

    -- East of Tarren Mill, matching the reported 575 yd flight, 4.8k yd
    -- Wet Job turn-in, and nearby Arathi satchel.
    local hillsbrad = { map = 1424, x = 0.78, y = 0.24 }
    local known = {
        ids = { [10] = true, [11] = true, [13] = true, [17] = true, [18] = true, [20] = true, [21] = true, [23] = true, [25] = true, [29] = true },
        names = {},
    }
    local ctx = { faction = "Horde", class = "WARRIOR", known = known, speed = 7 }
    local bag = JustLevelGuides.SleepingBag("Horde", {
        [79007] = true, [79192] = true, [79980] = true,
    }, { [79974] = true, [80001] = true })
    check("Horde Wet Job turn-in stays in Loch Modan",
        bag[1] and bag[1].questId == 79974 and bag[1].map == 1432
        and bag[2] and bag[2].map == 1417
        and bag[1].questId ~= 80001 and bag[1].map ~= 1442)
    local rekindleOnList = false
    for i = 1, #bag do
        if bag[i].questId == 80001 or bag[i].key == "bag-rekindle" or bag[i].map == 1442 then
            rekindleOnList = true
        end
    end
    check("Rekindle in the log does not put a Stonetalon pin on Wet Job", not rekindleOnList)
    local listed = JustLevelData.WithTravelRide(bag, hillsbrad, ctx)
    local lead = listed[1]
    local stonetalonLead = lead and lead.ride and (
        lead.title == "Fly to Undercity"
        or lead.title == "Zeppelin to Orgrimmar"
        or lead.title == "Fly to Sun Rock Retreat"
        or lead.arriveMap == 1442
        or lead.arriveMap == 1458
        or lead.arriveMap == 1411
    )
    check("Hillsbrad on Wet Job does not lead with the Stonetalon rides",
        lead and not stonetalonLead
        and (lead.questId == 79974 or (lead.ride and lead.arriveMap ~= 1442)))
    local wetAt
    for i = 1, #listed do
        if listed[i].questId == 79974 then
            wetAt = i
            break
        end
        check("a ride before Wet Job is not a Stonetalon hop",
            not listed[i].ride or (listed[i].title ~= "Fly to Sun Rock Retreat"
                and listed[i].title ~= "Zeppelin to Orgrimmar"
                and listed[i].arriveMap ~= 1442))
    end
    check("Wet Job is on the Hillsbrad list before any Stonetalon camp step",
        wetAt ~= nil and listed[wetAt].map == 1432)
    local cards = JustLevelUI.ListedGuideRows(listed, hillsbrad.map)
    local firstZone, firstStep
    for i = 1, #cards do
        if cards[i].zone and not firstZone then
            firstZone = cards[i].title
        end
        if cards[i].step and not firstStep then
            firstStep = cards[i].step
        end
    end
    check("Hillsbrad Wet Job zone cards describe the Loch Modan trip",
        firstZone ~= "Undercity" and firstZone ~= "Durotar" and firstZone ~= "Stonetalon Mountains"
        and firstStep and (firstStep.questId == 79974 or firstStep.ride)
        and (firstZone == "Loch Modan" or (firstStep.ride and firstStep.arriveMap ~= 1442)))

    local stale = {
        {
            ride = true, kind = "flight", map = 1424, x = 0.6021, y = 0.1875,
            title = "Fly to Undercity", arriveMap = 1458, arriveX = 0.6309, arriveY = 0.4832,
        },
        {
            ride = true, kind = "boat", map = 1420, x = 0.607, y = 0.589,
            title = "Zeppelin to Orgrimmar", arriveMap = 1411,
        },
        {
            ride = true, kind = "flight", map = 1454, x = 0.4528, y = 0.6375,
            title = "Fly to Sun Rock Retreat", arriveMap = 1442,
        },
        {
            key = "bag-rekindle", questId = 80001, title = "Rekindle", kind = "object",
            map = 1442, x = 0.406, y = 0.524, inLog = true,
        },
        bag[1],
        bag[2],
    }
    local previousCompleted = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    C_QuestLog = C_QuestLog or {}
    C_QuestLog.IsQuestFlaggedCompleted = function(id)
        return id == 80001
    end
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    local pruned, didPrune = JustLevelData.PruneFinishedQuests(stale)
    check("finishing Rekindle drops the leftover Stonetalon rides",
        didPrune and pruned[1] and pruned[1].questId == 79974
        and pruned[1].title ~= "Fly to Undercity"
        and (not pruned[1].ride or pruned[1].arriveMap ~= 1442))
    C_QuestLog.IsQuestFlaggedCompleted = previousCompleted
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end

    C_Map = previousMap
    CreateVector2D = previousVector
    JustLevelFilter.mapInfoMemo = previousMemo
    EasyFind = previousFind
    JustLevelTravel.Reset()
end
checkHillsbradWetJob()

-- Leveling up updates every prebuilt guide in place.
local function checkPrebuiltLevelUp()
    local queue, onEvent = {}, nil
    local level, class, faction, race = 1, "WARRIOR", "Horde", "Orc"
    local clock = 100
    local skills = { { "Cooking", 225, 225 }, { "Lockpicking", 80, 100 }, { "Swords", 50, 100 } }
    local shown = 0
    local env = setmetatable({
        JustLevel = {}, JustLevelData = {}, JustLevelFilter = {}, JustLevelGuides = {},
        JustLevelProfessions = {}, JustLevelClass = {}, JustLevelAttune = {}, JustLevelKeys = {}, JustLevelReps = {},
        JustLevelDB = { guide = "prof-cooking", enabled = true, levelsBelow = 4, levelsAbove = 2 },
        JustLevelTraceDB = {},
        JustLevelFlights = false, JustLevelTravel = false, JustLevelLockboxes = false, JustLevelTooltips = false,
        JustLevelArrow = { Refresh = function() end },
        JustLevelPath = {
            Normalize = function() return "builtin" end, OnCleared = function() end,
            Ready = function() return true end, MissingText = function() return "" end,
            SyncArrow = function() end,
        },
        JustLevelUI = { Show = function() shown = shown + 1 end, RefreshProgress = function() return true end,
            CompleteSequenceDuration = function() return 1.71 end, NormalizeTheme = function(theme) return theme end },
        SlashCmdList = {},
        CreateFrame = function()
            return { RegisterEvent = function() end, SetScript = function(_, _, f) onEvent = f end }
        end,
        C_Timer = { After = function(_, f) queue[#queue + 1] = f end },
        GetTime = function() return clock end,
        UnitLevel = function() return level end,
        UnitClass = function() return class, class end,
        UnitFactionGroup = function() return faction end,
        UnitRace = function() return race, race end,
        IsInInstance = function() return false end,
        GetInstanceInfo = function() return "Tirisfal Glades" end,
        C_SkillInfo = false, GetProfessions = false, GetProfessionInfo = false,
        GetNumSkillLines = function() return #skills end,
        GetSkillLineInfo = function(i)
            local s = skills[i]
            return s[1], false, false, s[2], 0, 0, s[3]
        end,
        IsQuestComplete = false, GetNumQuestLeaderBoards = false, GetQuestLogLeaderBoard = false,
        GetQuestLogRewardXP = false, GetItemCount = function() return 0 end, C_Item = false,
        C_QuestLog = {
            GetNumQuestLogEntries = function() return 0 end,
            GetInfo = function() return nil end,
            GetQuestObjectives = function() return {} end,
            IsQuestFlaggedCompleted = function() return false end,
        },
        IsQuestFlaggedCompleted = function() return false end,
        Questie = false, GetLibQuestieDB = false,
        QuestieLoader = { ImportModule = function() return nil end },
        LibQuestieDB = {
            Quest = { GetAllIds = function() return {} end, name = function() return nil end,
                questLevel = function() return nil end },
            Npc = {}, Object = {}, Item = { GetAllIds = function() return {} end },
        },
    }, { __index = _G })
    env._G = env
    local ns = {}
    local function load(file)
        local chunk = assert(loadfile(file, "t", env))
        if setfenv then setfenv(chunk, env) end
        chunk("JustLevel", ns)
    end
    for line in io.lines("JustLevel.toc") do
        line = line:gsub("%s+$", "")
        if line == "JustLevelPath.lua" then break end
        if line:match("%.lua$") and line ~= "GazetteProvider.lua" then load(line) end
    end
    load("JustLevelData.lua")
    load("JustLevel.lua")
    env.JustLevelFilter.PlayerSpot = function() return { map = 1420, x = 0.5, y = 0.5 } end
    env.JustLevelFilter.LivePlayerSpot = env.JustLevelFilter.PlayerSpot
    env.JustLevelGuides.UseCharacterGuides = function() return true end
    local function drain()
        for _ = 1, 2000 do
            if not queue[1] then return end
            table.remove(queue, 1)()
        end
        error("prebuilt guide did not settle")
    end
    local function open(id, at)
        level = at
        env.JustLevelData.Invalidate()
        env.JustLevelDB.guide = id
        env.JustLevel.Rebuild()
        drain()
    end
    local function snapshot(steps, meta)
        local parts = { tostring(meta.playerLevel), tostring(meta.note), tostring(meta.emptyTitle) }
        for _, step in ipairs(steps) do
            parts[#parts + 1] = tostring(step.key) .. "|" .. tostring(step.detail) .. "|" .. tostring(step.xp)
        end
        return table.concat(parts, "\n")
    end
    onEvent(nil, "PLAYER_ENTERING_WORLD", true, false)
    drain()

    local guides = {}
    for _, g in ipairs(env.JustLevelGuides.LIST) do guides[#guides + 1] = g end
    for _, g in ipairs(env.JustLevelGuides.CLASS or {}) do guides[#guides + 1] = g end
    local seen, mismatch, rebuilt = {}, nil, nil
    local build = env.JustLevelData.Build
    for _, g in ipairs(guides) do
        local kind = g.lockpick and "Lockpicking" or (g.class and "Class") or g.group
        if g.id ~= "dynamic" and g.id ~= "turnin" and not env.JustLevelGuides.DungeonById(g.id) and (seen[kind] or 0) < 12 then
            seen[kind] = (seen[kind] or 0) + 1
            class = g.class or (g.classes and g.classes[1]) or "WARRIOR"
            faction = g.faction or "Horde"
            race = (g.races and g.races[1]) or "Orc"
            local target = g.level or 35
            if g.profession == "Alchemy" then
                skills[#skills + 1] = { "Alchemy", 60, 75 }
                env.JustLevelProfessions.Invalidate()
                target = 10
            end
            if g.early then
                target = 1
                while g.early(faction, target) and target < 60 do target = target + 1 end
            end
            if target < 2 then target = 20 end
            open(g.id, target - 1)
            local before = env.JustLevel.steps
            local builds = 0
            env.JustLevelData.Build = function(...) builds = builds + 1; return build(...) end
            shown = 0
            onEvent(nil, "PLAYER_LEVEL_UP", target)
            onEvent(nil, "SKILL_LINES_CHANGED")
            drain()
            env.JustLevelData.Build = build
            if builds > 0 or shown == 0 or env.JustLevel.meta.playerLevel ~= target then
                rebuilt = rebuilt or g.id
            end
            if not g.profession and env.JustLevel.steps ~= before then
                rebuilt = rebuilt or g.id
            end
            local updated = snapshot(env.JustLevel.steps, env.JustLevel.meta)
            level = target
            env.JustLevelData.Invalidate()
            local fresh, freshMeta = build({ guide = g.id, levelsBelow = 4, levelsAbove = 2, skip = env.JustLevel.skip })
            if updated ~= snapshot(fresh, freshMeta) then
                mismatch = mismatch or (g.id .. "\n" .. updated .. "\n---\n" .. snapshot(fresh, freshMeta))
            end
        end
    end
    if mismatch then io.write(mismatch, "\n") end
    if rebuilt then io.write(rebuilt, "\n") end
    check("every prebuilt guide type updates on level-up without a rebuild", rebuilt == nil
        and seen.Professions and seen.Class and seen.Reputations and seen.Extra and seen.Keys
        and seen.Attunements and seen.Transmogs and seen.Legendary and seen.Lockpicking)
    check("an in-place level-up matches a fresh build of each prebuilt guide", mismatch == nil)

    class, faction, race = "WARRIOR", "Horde", "Orc"
    open("prof-cooking", 34)
    check("Cooking waits for level 35 before Clamlette Surprise",
        #env.JustLevel.steps == 0 and env.JustLevel.meta.emptyTitle == "Reach level 35")
    onEvent(nil, "PLAYER_LEVEL_UP", 35)
    drain()
    check("reaching level 35 adds Clamlette Surprise in place",
        env.JustLevel.steps[1] and env.JustLevel.steps[1].questId == 6610 and env.JustLevel.meta.emptyTitle == nil)

    class = "ROGUE"
    open("lockpicking", 20)
    local builds = 0
    env.JustLevelData.Build = function(...) builds = builds + 1; return build(...) end
    skills[2][3] = 105
    skills[3][3] = 105
    onEvent(nil, "SKILL_LINES_CHANGED")
    onEvent(nil, "PLAYER_LEVEL_UP", 21)
    drain()
    check("a higher Lockpicking cap updates the rank bar in place",
        builds == 0 and env.JustLevel.meta.skillMax == 105 and env.JustLevel.meta.skillBanner == "80 / 105")
    skills[2][2] = 81
    onEvent(nil, "SKILL_LINES_CHANGED")
    drain()
    check("a Lockpicking skill-up still rebuilds the guide", builds > 0 and env.JustLevel.meta.skillRank == 81)
    env.JustLevelData.Build = build

    local meta = { guide = "dynamic", playerLevel = 20 }
    check("the Leveling guide is left out of the in-place level-up",
        env.JustLevelData.RelevelGuide({}, meta, 21) == nil and meta.playerLevel == 20
        and not env.JustLevelData.GuideSkillsUnchanged("dynamic", meta))

    open("turnin", 20)
    local turnBuilds = 0
    env.JustLevelData.Build = function(...) turnBuilds = turnBuilds + 1; return build(...) end
    onEvent(nil, "PLAYER_LEVEL_UP", 21)
    drain()
    env.JustLevelData.Build = build
    check("leveling up does not rebuild the Quest Turn In guide", turnBuilds == 0)
    check("Quest Turn In is left out of the in-place level-up",
        env.JustLevelData.PrebuiltGuide("turnin") == nil)

    open("turnin", 20)
    local logBuilds = 0
    env.JustLevelData.Build = function(...) logBuilds = logBuilds + 1; return build(...) end
    env.C_QuestLog.GetNumQuestLogEntries = function()
        return 1
    end
    env.C_QuestLog.GetInfo = function()
        return { questID = 9001, title = "Ready Hand-in", isHeader = false, isComplete = 1, level = 12 }
    end
    onEvent(nil, "QUEST_LOG_UPDATE")
    clock = clock + 20
    drain()
    env.JustLevelData.Build = build
    check("a quest log change rebuilds the Quest Turn In guide", logBuilds > 0)
end
checkPrebuiltLevelUp()
