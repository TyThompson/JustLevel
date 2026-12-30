-- Where to raise a profession's skill cap on WoW Forever.
-- One stop per profession: the closest viable trainer, book vendor, or rank quest
-- for the player's faction. Each profession is its own guide. Learned ones sit in
-- Professions. Maxed ones sit in Completed. The rest sit in Inactive.
-- Coordinates are uiMapID and 0-1, the same shape the pathing addons expect.
-- Trainer ranks and pins follow the Warcraft Tavern Forever trainer list.
-- Expert Cooking, Fishing, and First Aid are books. Artisan for those three is a quest.
-- Each profession's trainers live in Professions/.
-- Book vendor prices are Forever ItemSparse BuyPrice, in copper. A book with no
-- listed buy price keeps the old sentence.

JustLevelProfessions = JustLevelProfessions or {}

local MAP = {
    Elwynn = 1429,
    DunMorogh = 1426,
    Teldrassil = 1438,
    Durotar = 1411,
    Mulgore = 1412,
    Tirisfal = 1420,
    Redridge = 1433,
    Duskwood = 1431,
    LochModan = 1432,
    Wetlands = 1437,
    Darkshore = 1439,
    Ashenvale = 1440,
    Barrens = 1413,
    Silverpine = 1421,
    Stonetalon = 1442,
    Desolace = 1443,
    Feralas = 1444,
    Tanaris = 1446,
    Felwood = 1448,
    Moonglade = 1450,
    Dustwallow = 1445,
    Stranglethorn = 1434,
    Swamp = 1435,
    Badlands = 1418,
    Hinterlands = 1425,
    Hillsbrad = 1424,
    Arathi = 1417,
    Alterac = 1416,
    Stormwind = 1453,
    Ironforge = 1455,
    Darnassus = 1457,
    Orgrimmar = 1454,
    ThunderBluff = 1456,
    Undercity = 1458,
    Hyjal = 2482,
    Zephras = 2521,
    Riverglades = 2548,
}

-- Continent 0 = Eastern Kingdoms, 1 = Kalimdor. hub is the capital or town that
-- zone feeds into, so a Goldshire player prefers Stormwind over Darnassus when
-- C_Map world yards are unavailable. Same-map hops use world yards when C_Map
-- is live so a city trainer is not compared on a different scale than the
-- neighboring town.
local LAND = {
    [MAP.Elwynn] = { continent = 0, hub = MAP.Stormwind },
    [MAP.Redridge] = { continent = 0, hub = MAP.Stormwind },
    [MAP.Duskwood] = { continent = 0, hub = MAP.Stormwind },
    [MAP.Stormwind] = { continent = 0, hub = MAP.Stormwind },
    [MAP.Stranglethorn] = { continent = 0, hub = MAP.Stranglethorn },
    [MAP.Swamp] = { continent = 0, hub = MAP.Swamp },
    [MAP.Badlands] = { continent = 0, hub = MAP.Ironforge },
    [MAP.DunMorogh] = { continent = 0, hub = MAP.Ironforge },
    [MAP.LochModan] = { continent = 0, hub = MAP.Ironforge },
    [MAP.Wetlands] = { continent = 0, hub = MAP.Ironforge },
    [MAP.Ironforge] = { continent = 0, hub = MAP.Ironforge },
    [MAP.Tirisfal] = { continent = 0, hub = MAP.Undercity },
    [MAP.Silverpine] = { continent = 0, hub = MAP.Undercity },
    [MAP.Undercity] = { continent = 0, hub = MAP.Undercity },
    [MAP.Hillsbrad] = { continent = 0, hub = MAP.Hillsbrad },
    [MAP.Alterac] = { continent = 0, hub = MAP.Alterac },
    [MAP.Arathi] = { continent = 0, hub = MAP.Arathi },
    [MAP.Hinterlands] = { continent = 0, hub = MAP.Hinterlands },
    [MAP.Teldrassil] = { continent = 1, hub = MAP.Darnassus },
    [MAP.Darkshore] = { continent = 1, hub = MAP.Darnassus },
    [MAP.Ashenvale] = { continent = 1, hub = MAP.Ashenvale },
    [MAP.Darnassus] = { continent = 1, hub = MAP.Darnassus },
    [MAP.Durotar] = { continent = 1, hub = MAP.Orgrimmar },
    [MAP.Barrens] = { continent = 1, hub = MAP.Orgrimmar },
    [MAP.Orgrimmar] = { continent = 1, hub = MAP.Orgrimmar },
    [MAP.Mulgore] = { continent = 1, hub = MAP.ThunderBluff },
    [MAP.ThunderBluff] = { continent = 1, hub = MAP.ThunderBluff },
    [MAP.Stonetalon] = { continent = 1, hub = MAP.Stonetalon },
    [MAP.Desolace] = { continent = 1, hub = MAP.Desolace },
    [MAP.Feralas] = { continent = 1, hub = MAP.Feralas },
    [MAP.Dustwallow] = { continent = 1, hub = MAP.Dustwallow },
    [MAP.Tanaris] = { continent = 1, hub = MAP.Tanaris },
    [MAP.Felwood] = { continent = 1, hub = MAP.Felwood },
    [MAP.Moonglade] = { continent = 1, hub = MAP.Moonglade },
    [MAP.Hyjal] = { continent = 1, hub = MAP.Hyjal },
    [MAP.Zephras] = { continent = 1, hub = MAP.Zephras },
    [MAP.Riverglades] = { continent = 1, hub = MAP.Riverglades },
}

-- up: this trainer can open every bracket through that cap.
-- only: a book or a quest opens that one bracket and nothing under it.
-- questId / quest name a rank quest for the Quest Guide. Those rows wait for
-- both the skill and level gates so eligibility is never ambiguous.
local function pin(name, map, x, y, place, faction, up, only, kind, book, inside, questId, quest)
    return {
        name = name,
        map = MAP[map],
        x = x,
        y = y,
        place = place,
        faction = faction,
        up = up,
        only = only,
        kind = kind or "train",
        book = book,
        inside = inside,
        questId = questId,
        quest = quest,
    }
end

JustLevelProfessions.Pin = pin

-- Neutral vendor buy price. Reputation discounts can lower what the merchant asks.
local VENDOR_COPPER = {
    ["Expert Cookbook"] = 10000,
    ["Expert Fishing - The Bass and You"] = 10000,
    ["Expert First Aid - Under Wraps"] = 10000,
}

local function coinText(copper)
    copper = tonumber(copper)
    if not copper or copper <= 0 then
        return nil
    end
    copper = math.floor(copper)
    local gold = math.floor(copper / 10000)
    local rest = copper - gold * 10000
    local silver = math.floor(rest / 100)
    local coins = rest - silver * 100
    local parts = {}
    if gold > 0 then
        parts[#parts + 1] = gold .. " gold"
    end
    if silver > 0 then
        parts[#parts + 1] = silver .. " silver"
    end
    if coins > 0 then
        parts[#parts + 1] = coins .. " copper"
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, " ")
end

function JustLevelProfessions.VendorPrice(book)
    if type(book) ~= "string" then
        return nil
    end
    return coinText(VENDOR_COPPER[book])
end

local SOURCES = {}

-- Previous cap, new cap. Primary professions train Artisan at 200.
-- Cooking, Fishing, and First Aid reach the Expert book and the Artisan quest on their own gates.
local DEFAULT_GATE = {
    [150] = { skill = 50, level = 10 },
    [225] = { skill = 125, level = 20 },
    [300] = { skill = 200, level = 35 },
}

local PROF_GATE = {}

-- Spellbook icons. The guide list and the open tab draw these on the left of the name.
local PROFESSION_ICON = {
    Alchemy = "Interface\\Icons\\Trade_Alchemy",
    Blacksmithing = "Interface\\Icons\\Trade_BlackSmithing",
    Enchanting = "Interface\\Icons\\Trade_Engraving",
    Engineering = "Interface\\Icons\\Trade_Engineering",
    Herbalism = "Interface\\Icons\\Spell_Nature_NatureTouchGrow",
    Leatherworking = "Interface\\Icons\\Trade_LeatherWorking",
    Mining = "Interface\\Icons\\Trade_Mining",
    Skinning = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",
    Tailoring = "Interface\\Icons\\Trade_Tailoring",
    Cooking = "Interface\\Icons\\INV_Misc_Food_15",
    Fishing = "Interface\\Icons\\Trade_Fishing",
    ["First Aid"] = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
}

function JustLevelProfessions.Icon(name)
    if type(name) ~= "string" then
        return nil
    end
    return PROFESSION_ICON[name]
end

-- sources is the trainer list. gates replaces the default rank gates for that profession.
function JustLevelProfessions.Define(name, sources, gates)
    if type(name) ~= "string" or name == "" then
        error("JustLevel profession is missing a name")
    end
    if SOURCES[name] then
        error("JustLevel lists " .. name .. " twice")
    end
    if type(sources) ~= "table" or sources[1] == nil then
        error("JustLevel is missing trainers for " .. name)
    end
    SOURCES[name] = sources
    if type(gates) == "table" then
        PROF_GATE[name] = gates
    end
    JustLevelGuides.DefineProfession(name)
end

local function gateFor(profession, cap)
    local gates = PROF_GATE[profession] or DEFAULT_GATE
    return gates[cap]
end

local function bracketCap(maxRank)
    maxRank = tonumber(maxRank) or 0
    if maxRank >= 300 then
        return nil
    end
    if maxRank >= 225 then
        return 300
    end
    if maxRank >= 150 then
        return 225
    end
    if maxRank >= 75 then
        return 150
    end
    return nil
end

local function bracketFloor(cap)
    if cap == 150 then return 75 end
    if cap == 225 then return 150 end
    if cap == 300 then return 225 end
    return 0
end

function JustLevelProfessions.Known(name)
    return SOURCES[name] ~= nil
end

local function serves(source, faction)
    return source.faction == "Both" or source.faction == faction
end

local function teaches(source, cap)
    if source.only then
        return source.only == cap
    end
    return source.up ~= nil and source.up >= cap
end

local function sameMapSeconds(from, to)
    local dx = (from.x or 0) - (to.x or 0)
    local dy = (from.y or 0) - (to.y or 0)
    return math.sqrt(dx * dx + dy * dy) * 600
end

local function worldSeconds(from, to)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    local fromWx, fromWy, fromCont = from.wx, from.wy, from.continent
    if type(fromWx) ~= "number" or type(fromWy) ~= "number" then
        local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, from.map, CreateVector2D(from.x or 0.5, from.y or 0.5))
        if not ok or type(world) ~= "table" then
            return nil
        end
        fromWx, fromWy = world.x or world[1], world.y or world[2]
        fromCont = continent
        if type(fromWx) ~= "number" or type(fromWy) ~= "number" then
            return nil
        end
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, to.map, CreateVector2D(to.x or 0.5, to.y or 0.5))
    if not ok or type(world) ~= "table" then
        return nil
    end
    local toWx, toWy = world.x or world[1], world.y or world[2]
    if type(toWx) ~= "number" or type(toWy) ~= "number" then
        return nil
    end
    if fromCont and continent and fromCont ~= continent then
        return 4800
    end
    local dx = fromWx - toWx
    local dy = fromWy - toWy
    return math.sqrt(dx * dx + dy * dy) / 7.0
end

local function landSeconds(from, to)
    if not from or not to or not from.map or not to.map then
        return 2400
    end
    -- Same-map and cross-map hops share world yards when the client can
    -- convert pins. Map-fraction * 600 made Stormwind walks look longer than
    -- the road to Goldshire, so Cooking sent a Stormwind player to Tomas.
    local world = worldSeconds(from, to)
    if world then
        return world
    end
    if from.map == to.map then
        return sameMapSeconds(from, to)
    end
    local fa = LAND[from.map]
    local ta = LAND[to.map]
    if fa and ta then
        if fa.continent ~= ta.continent then
            return 4800
        end
        local fromHub = fa.hub or from.map
        local toHub = ta.hub or to.map
        if fromHub == to.map or from.map == toHub or fromHub == toHub then
            return 450
        end
        return 1200
    end
    return 1500
end

-- Geographic seconds to a trainer pin. Profession guides use this so the closest
-- viable faction trainer wins even when a pathing addon has no travel estimate.
function JustLevelProfessions.LandSeconds(from, to)
    return landSeconds(from, to)
end

local function hopSeconds(travel, from, to)
    local hop
    if travel then
        hop = travel(from, to)
    end
    if type(hop) ~= "number" or hop < 0 then
        hop = landSeconds(from, to)
    end
    if JustLevelFilter and JustLevelFilter.ContextSwitchSeconds then
        hop = hop + JustLevelFilter.ContextSwitchSeconds(
            from,
            to,
            JustLevelDB and JustLevelDB.contextSwitchYards,
            JustLevelFilter.MapParent,
            JustLevelFilter.MapKind
        )
    end
    return hop
end

local function defaultTravel(from, to)
    return landSeconds(from, to)
end

local function nearer(hop, name, bestHop, bestName)
    if not bestHop then
        return true
    end
    if hop < bestHop - 1e-9 then
        return true
    end
    if math.abs(hop - bestHop) <= 1e-9 and name < bestName then
        return true
    end
    return false
end

-- Closest trainer, book, or quest that can open `cap` for this faction.
-- A pin on the player's current map wins when it teaches that rank, so a
-- Stormwind cook is not replaced by Goldshire. Later Artisan-only pins
-- (`only=300`) stay out of Expert, and the other faction stays out.
local function nearestSource(name, cap, faction, origin, travel)
    local best, bestHop
    local localBest, localHop
    local list = SOURCES[name]
    local originMap = origin and origin.map
    for s = 1, #list do
        local source = list[s]
        if serves(source, faction) and teaches(source, cap) and source.map then
            local hop = hopSeconds(travel, origin, source)
            if originMap and source.map == originMap then
                if nearer(hop, source.name, localHop, localBest and localBest.name) then
                    localBest, localHop = source, hop
                end
            end
            if nearer(hop, source.name, bestHop, best and best.name) then
                best, bestHop = source, hop
            end
        end
    end
    if localBest then
        return localBest, localHop
    end
    return best, bestHop
end

local function sentence(source, profession, floor, cap, playerLevel, needLevel, needSkill, rank)
    local range = floor .. " - " .. cap
    local where
    if source.inside then
        where = "inside " .. source.place
    else
        where = "here in " .. source.place
    end
    local line
    if source.kind == "buy" then
        local price = JustLevelProfessions.VendorPrice(source.book)
        if price then
            line = string.format("Buy %s from %s %s for %s to go from %s %s", source.book, source.name, where, price, range, profession)
        else
            line = string.format("Buy %s from %s %s to go from %s %s", source.book, source.name, where, range, profession)
        end
    elseif source.kind == "talk" and source.quest then
        line = string.format("Complete %s with %s %s to go from %s %s", source.quest, source.name, where, range, profession)
    elseif source.kind == "talk" then
        line = string.format("Talk to %s %s to go from %s %s", source.name, where, range, profession)
    else
        line = string.format("Train with %s %s to go from %s %s", source.name, where, range, profession)
    end
    if needSkill and (tonumber(rank) or 0) < needSkill then
        line = line .. ". Opens at " .. needSkill
    end
    if needLevel and playerLevel < needLevel then
        line = line .. ". Requires level " .. needLevel
    end
    return line
end

-- Rank quests with a questId wait for skill and level together.
local function questReady(source, gate, rank, playerLevel)
    if not source or not source.questId then
        return true
    end
    if not gate then
        return false
    end
    if gate.skill and (tonumber(rank) or 0) < gate.skill then
        return false
    end
    if gate.level and (tonumber(playerLevel) or 0) < gate.level then
        return false
    end
    return true
end

local function makeStep(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
    local detail = sentence(source, profession, floor, cap, playerLevel, needLevel, needSkill, rank)
    local step = {
        key = "prof-" .. profession .. "-" .. cap,
        title = profession .. " " .. floor .. " - " .. cap,
        detail = detail,
        routeTitle = source.name,
        kind = source.kind,
        map = source.map,
        x = source.x,
        y = source.y,
        where = source.place,
        profession = profession,
        npcName = source.name,
        targets = { { name = source.name } },
        stopKind = "talk",
        hold = true,
        guide = JustLevelGuides.ProfessionId(profession),
        workSeconds = 20,
        xp = 0,
        hopSeconds = hop,
    }
    if source.questId then
        step.questId = source.questId
        if type(source.quest) == "string" and source.quest ~= "" then
            step.title = source.quest
            step.routeTitle = source.quest
        end
    end
    return step
end

-- Accept line for a profession rank quest (Clamlette Surprise). Long travel to
-- the giver; the next card lists reagents so players can gather on the way.
local function acceptSentence(source, playerLevel, needLevel, needSkill, rank)
    local where
    if source.inside then
        where = "inside " .. source.place
    else
        where = "here in " .. source.place
    end
    local quest = source.quest
    if type(quest) ~= "string" or quest == "" then
        quest = "the quest"
    end
    local line = string.format("Talk to %s %s to accept %s", source.name, where, quest)
    if needSkill and (tonumber(rank) or 0) < needSkill then
        line = line .. ". Opens at " .. needSkill
    end
    if needLevel and playerLevel < needLevel then
        line = line .. ". Requires level " .. needLevel
    end
    return line
end

local function questIsLogged(questId)
    if JustLevelData and JustLevelData.QuestIsLogged then
        return JustLevelData.QuestIsLogged(questId)
    end
    -- Profession specs load before JustLevelData; still honor a live IsOnQuest.
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, on = pcall(C_QuestLog.IsOnQuest, questId)
        if ok then
            return on and true or false
        end
    end
    return false
end

-- Nat Pagle, Angler Extreme. Each fish is caught only in the named water.
-- Coordinates are Forever fishing spots (uiMap 0-1).
local ANGLER_QUEST = 6607
local ANGLER_FISH = {
    {
        item = 16967,
        name = "Feralas Ahi",
        names = { "Feralas Ahi" },
        location = "Verdantis River in Feralas; small lake south of Dire Maul",
        map = 1444,
        x = 0.626,
        y = 0.501,
    },
    {
        item = 16970,
        name = "Mist Reed Mahi Mahi",
        names = { "Mist Reed Mahi Mahi", "Misty Reed Mahi Mahi" },
        location = "Misty Reed Strand in Swamp of Sorrows",
        map = 1435,
        x = 0.938,
        y = 0.378,
    },
    {
        item = 16968,
        name = "Sar'theris Striker",
        names = { "Sar'theris Striker" },
        location = "Sar'theris Strand in Desolace",
        map = 1443,
        x = 0.262,
        y = 0.764,
    },
    {
        item = 16969,
        name = "Savage Coast Blue Sailfin",
        names = { "Savage Coast Blue Sailfin" },
        location = "Savage Coast in Stranglethorn Vale",
        map = 1434,
        x = 0.320,
        y = 0.315,
    },
}

local function anglerLine(fish)
    return fish.name .. " - " .. fish.location
end

local function anglerNameHit(text, fish)
    if type(text) ~= "string" then
        return false
    end
    for i = 1, #fish.names do
        if text:find(fish.names[i], 1, true) then
            return true
        end
    end
    return false
end

local function anglerCaught(fish)
    local have = JustLevelFilter and JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(fish.item, false) or 0
    if have and have >= 1 then
        return true
    end
    if C_QuestLog and C_QuestLog.GetQuestObjectives then
        local ok, objectives = pcall(C_QuestLog.GetQuestObjectives, ANGLER_QUEST)
        if ok and type(objectives) == "table" then
            for i = 1, #objectives do
                local obj = objectives[i]
                if type(obj) == "table" and anglerNameHit(obj.text, fish) then
                    if obj.finished then
                        return true
                    end
                    local progress = JustLevelFilter and JustLevelFilter.ObjectiveProgress
                        and JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
                    if progress and progress.cur >= progress.max then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function JustLevelProfessions.AnglerFish()
    return ANGLER_FISH
end

function JustLevelProfessions.AnglerLine(index)
    local fish = ANGLER_FISH[tonumber(index) or 0]
    if not fish then
        return nil
    end
    return anglerLine(fish)
end

function JustLevelProfessions.AnglerLines()
    local lines = {}
    for i = 1, #ANGLER_FISH do
        local fish = ANGLER_FISH[i]
        local caught = anglerCaught(fish)
        local detail = (caught and "1/1 " or "0/1 ") .. anglerLine(fish)
        lines[i] = {
            detail = detail,
            finished = caught,
            itemId = fish.item,
            text = detail,
        }
    end
    return lines
end

function JustLevelProfessions.LinkAnglerLocations(text)
    if type(text) ~= "string" or text == "" then
        return text or ""
    end
    for i = 1, #ANGLER_FISH do
        local location = ANGLER_FISH[i].location
        local startAt, stopAt = text:find(location, 1, true)
        if startAt and not text:find("|Hjlspot:" .. i .. "|h", 1, true) then
            local link = "|cff71d5ff|Hjlspot:" .. i .. "|h" .. location .. "|h|r"
            local open = string.sub(text, 1, startAt - 1)
            local color = open:match(".*|cff(%x%x%x%x%x%x)")
            local reset = open:match(".*|r()")
            local colorAt = open:match(".*|cff%x%x%x%x%x%x()")
            if color and (not reset or (colorAt and colorAt > reset)) then
                link = link .. "|cff" .. color
            end
            text = string.sub(text, 1, startAt - 1) .. link .. string.sub(text, stopAt + 1)
        end
    end
    return text
end

function JustLevelProfessions.AnglerLinkIndex(link)
    if type(link) ~= "string" then
        return nil
    end
    local index = tonumber(string.match(link, "jlspot:(%d+)"))
    if not index or not ANGLER_FISH[index] then
        return nil
    end
    return index
end

-- Waypoint for one fish. The title is that fish and its location, not the
-- full list and not the quest name.
function JustLevelProfessions.AnglerNavigateStep(index)
    local fish = ANGLER_FISH[tonumber(index) or 0]
    if not fish then
        return nil
    end
    local line = anglerLine(fish)
    return {
        key = "prof-Fishing-300-angler-" .. index,
        questId = ANGLER_QUEST,
        title = line,
        detail = line,
        routeTitle = line,
        kind = "item",
        stopKind = "objective",
        hold = true,
        map = fish.map,
        x = fish.x,
        y = fish.y,
        guide = "prof-fishing",
        profession = "Fishing",
        targets = { { name = fish.name } },
    }
end

local function anglerLinesMatch(have, want)
    if type(have) ~= "table" or type(want) ~= "table" or #have ~= #want then
        return false
    end
    for i = 1, #want do
        if type(have[i]) ~= "table" or have[i].detail ~= want[i].detail or have[i].finished ~= want[i].finished then
            return false
        end
    end
    return true
end

local function rememberAnglerHome(step)
    if step.anglerHome then
        return
    end
    step.anglerHome = {
        map = step.map,
        x = step.x,
        y = step.y,
        detail = step.detail,
        routeTitle = step.routeTitle,
        kind = step.kind,
        stopKind = step.stopKind,
        npcName = step.npcName,
        hold = step.hold,
    }
end

local function restoreAnglerHome(step)
    local home = step.anglerHome
    if not home then
        return false
    end
    local changed = step.map ~= home.map or step.x ~= home.x or step.y ~= home.y
        or step.detail ~= home.detail or step.kind ~= home.kind
    step.map = home.map
    step.x = home.x
    step.y = home.y
    step.detail = home.detail
    step.routeTitle = home.routeTitle
    step.kind = home.kind
    step.stopKind = home.stopKind
    step.npcName = home.npcName
    step.hold = home.hold
    step.targets = home.npcName and { { name = home.npcName } } or step.targets
    return changed
end

-- After the quest is accepted, the card lists every fish. The pin walks to
-- the first fish still missing. A location click uses AnglerNavigateStep.
function JustLevelProfessions.RetargetAngler(steps)
    if type(steps) ~= "table" then
        return false
    end
    local changed = false
    local logged = questIsLogged(ANGLER_QUEST)
    local lines = JustLevelProfessions.AnglerLines()
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and step.questId == ANGLER_QUEST and step.kind ~= "pickup" and not step.skipped then
            rememberAnglerHome(step)
            if not anglerLinesMatch(step.questObjectives, lines) then
                step.questObjectives = lines
                changed = true
            end
            if logged then
                local nextFish, nextIndex
                for n = 1, #ANGLER_FISH do
                    if not lines[n].finished then
                        nextFish, nextIndex = ANGLER_FISH[n], n
                        break
                    end
                end
                if nextFish then
                    local line = anglerLine(nextFish)
                    if step.map ~= nextFish.map or step.x ~= nextFish.x or step.y ~= nextFish.y
                        or step.detail ~= line or step.kind ~= "item" then
                        changed = true
                    end
                    step.map = nextFish.map
                    step.x = nextFish.x
                    step.y = nextFish.y
                    step.detail = line
                    step.routeTitle = line
                    step.kind = "item"
                    step.stopKind = "objective"
                    step.hold = true
                    step.npcName = nil
                    step.targets = { { name = nextFish.name } }
                    step.anglerIndex = nextIndex
                else
                    local home = step.anglerHome
                    local turnin = "Return to Nat Pagle here in Dustwallow Marsh to turn in Nat Pagle, Angler Extreme"
                    if step.map ~= home.map or step.detail ~= turnin or step.kind ~= "talk" then
                        changed = true
                    end
                    step.map = home.map
                    step.x = home.x
                    step.y = home.y
                    step.detail = turnin
                    step.routeTitle = "Nat Pagle, Angler Extreme"
                    step.kind = "talk"
                    step.stopKind = "talk"
                    step.hold = true
                    step.npcName = "Nat Pagle"
                    step.targets = { { name = "Nat Pagle" } }
                    step.anglerIndex = nil
                end
            elseif restoreAnglerHome(step) then
                changed = true
            end
        end
    end
    return changed
end

-- Rank quests emit accept first, then the quest card (bag reagent lines). The
-- Cooking guide shows both so Clamlette mats stay visible while traveling to Dirge.
-- A rank quest stays off until its previous quests are turned in, unless it
-- is already in the log. Skill and level gates still decide whether the rank
-- is ready. Manual Accept stays available.
local function questRankSteps(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
    local out = {}
    local questId = source.questId
    if JustLevelGuides and JustLevelGuides.QuestCompleted and JustLevelGuides.QuestCompleted(questId) then
        return out
    end
    local logged = questIsLogged(questId)
    if not logged and JustLevelData and JustLevelData.ChainPrerequisitesMet
        and not JustLevelData.ChainPrerequisitesMet(questId) then
        return out
    end
    if not logged then
        local pickup = makeStep(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
        pickup.kind = "pickup"
        pickup.stopKind = "pickup"
        pickup.hold = false
        pickup.detail = acceptSentence(source, playerLevel, needLevel, needSkill, rank)
        pickup.key = "prof-" .. profession .. "-" .. cap .. "-pickup"
        if JustLevelFilter and JustLevelFilter.WorkSeconds then
            pickup.workSeconds = JustLevelFilter.WorkSeconds("pickup", 1)
        end
        out[#out + 1] = pickup
    end
    local card = makeStep(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
    card.key = "prof-" .. profession .. "-" .. cap .. "-quest"
    out[#out + 1] = card
    if questId == ANGLER_QUEST then
        JustLevelProfessions.RetargetAngler(out)
    end
    return out
end

local function appendRankSteps(list, profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
    local added
    if source.questId then
        added = questRankSteps(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank)
    else
        added = { makeStep(profession, source, floor, cap, playerLevel, needLevel, hop, needSkill, rank) }
    end
    for i = 1, #added do
        list[#list + 1] = added[i]
    end
end

-- skills: { name, rank, maxRank } for each profession the character has.
-- faction is "Horde" or anything else (treated as Alliance).
-- Returns the nearest next-rank stop for each profession that can train it now,
-- closest first, and a note when the list is empty.
function JustLevelProfessions.Steps(skills, faction, playerLevel, origin, travel)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    playerLevel = tonumber(playerLevel) or 1
    if playerLevel < 1 then
        playerLevel = 1
    end
    travel = travel or defaultTravel
    origin = origin or {}

    local steps = {}
    local known, capped = 0, 0
    local seen = {}

    for i = 1, #(skills or {}) do
        local skill = skills[i]
        local name = skill and skill.name
        if name and SOURCES[name] and not seen[name] then
            seen[name] = true
            known = known + 1
            local rank = tonumber(skill.rank) or 0
            local maxRank = tonumber(skill.maxRank) or 0
            local cap = bracketCap(maxRank)
            local gate = cap and gateFor(name, cap)
            if not cap then
                capped = capped + 1
            elseif not gate or rank < gate.skill then
                -- Still working the current bracket. Each profession guide previews the stop.
            else
                local best, bestHop = nearestSource(name, cap, faction, origin, travel)
                if best and questReady(best, gate, rank, playerLevel) then
                    appendRankSteps(steps, name, best, bracketFloor(cap), cap, playerLevel, gate.level, bestHop)
                end
            end
        end
    end

    table.sort(steps, function(a, b)
        if a.hopSeconds ~= b.hopSeconds then
            return a.hopSeconds < b.hopSeconds
        end
        if a.title ~= b.title then
            return a.title < b.title
        end
        -- Same quest: accept before the reagent card.
        local aPickup = a.kind == "pickup"
        local bPickup = b.kind == "pickup"
        if aPickup ~= bPickup then
            return aPickup
        end
        return (a.key or "") < (b.key or "")
    end)

    local note
    if #steps == 0 then
        if known == 0 then
            note = "No professions to train."
        elseif capped == known then
            note = "Every profession is already at 300."
        else
            note = "No profession is ready for the next rank."
        end
    end
    JustLevelProfessions.RetargetAngler(steps)
    return steps, note
end

local function headerInactive(name)
    if type(name) ~= "string" then
        return false
    end
    return string.find(string.lower(name), "inactive", 1, true) ~= nil
end

local function rememberSkill(found, name, rank, maxRank, active)
    if type(name) ~= "string" or not SOURCES[name] then
        return
    end
    rank = tonumber(rank) or 0
    maxRank = tonumber(maxRank) or 0
    if maxRank <= 0 and rank <= 0 then
        return
    end
    if maxRank <= 0 then
        maxRank = rank
    end
    local current = found[name]
    if not current or maxRank > current.maxRank or (maxRank == current.maxRank and rank > current.rank) then
        found[name] = {
            name = name,
            rank = rank,
            maxRank = maxRank,
            active = active ~= false,
        }
        return
    end
    if active ~= false then
        current.active = true
    end
end

-- A collapsed header hides its skills from GetSkillLineInfo, including an Inactive header.
local function expandSkillHeaders()
    if not (ExpandSkillHeader and GetNumSkillLines and GetSkillLineInfo) then
        return
    end
    local guard = 0
    local index = 1
    while index <= GetNumSkillLines() and guard < 80 do
        guard = guard + 1
        local _, isHeader, isExpanded = GetSkillLineInfo(index)
        if isHeader and not isExpanded then
            ExpandSkillHeader(index)
        else
            index = index + 1
        end
    end
end

-- Expanding skill headers fires SKILL_LINES_CHANGED. The event handler must
-- not scan again while this read is in progress.
local scanning = false
local skillCache
local skillDirty = true
local skillStamp = 0

function JustLevelProfessions.Scanning()
    return scanning
end

function JustLevelProfessions.Invalidate()
    skillDirty = true
    skillCache = nil
    skillStamp = skillStamp + 1
end

function JustLevelProfessions.CacheStamp()
    return skillStamp
end

local function readSkills()
    local found = {}
    expandSkillHeaders()
    if GetNumSkillLines and GetSkillLineInfo then
        local inactive = false
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
            local info
            if C_SkillInfo and C_SkillInfo.GetSkillLineInfo then
                info = C_SkillInfo.GetSkillLineInfo(i)
            end
            if type(info) == "table" and info.isHeader then
                inactive = headerInactive(info.name)
            elseif isHeader then
                inactive = headerInactive(name)
            else
                local active = not inactive
                if type(info) == "table" and info.isActive == false then
                    active = false
                end
                local skillName, skillRank, skillMax = name, rank, maxRank
                if type(info) == "table" and info.name then
                    skillName = info.name
                    skillRank = info.rank or rank
                    skillMax = info.maxRank or maxRank
                end
                rememberSkill(found, skillName, skillRank, skillMax, active)
            end
        end
    end
    if GetProfessions and GetProfessionInfo then
        local first, second, archaeology, fishing, cooking = GetProfessions()
        local indexes = { first, second, archaeology, fishing, cooking }
        for i = 1, #indexes do
            local index = indexes[i]
            if index then
                local name, _, rank, maxRank = GetProfessionInfo(index)
                rememberSkill(found, name, rank, maxRank, true)
            end
        end
    end
    local skills = {}
    for _, skill in pairs(found) do
        skills[#skills + 1] = skill
    end
    table.sort(skills, function(a, b)
        return a.name < b.name
    end)
    return skills
end

function JustLevelProfessions.Scan()
    if skillCache and not skillDirty then
        return skillCache
    end
    if scanning then
        return skillCache or {}
    end
    scanning = true
    local ok, skills = pcall(readSkills)
    scanning = false
    if not ok then
        error(skills)
    end
    skillCache = skills
    skillDirty = false
    return skills
end

function JustLevelProfessions.Index(skills)
    local map = {}
    for i = 1, #(skills or {}) do
        local skill = skills[i]
        if skill and skill.name then
            map[skill.name] = skill
        end
    end
    return map
end

local function learnSentence(source, profession)
    local where
    if source.inside then
        where = "inside " .. source.place
    else
        where = "here in " .. source.place
    end
    return string.format("Train with %s %s to learn %s", source.name, where, profession)
end

local function learnSteps(name, faction, playerLevel, origin, travel)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    travel = travel or defaultTravel
    origin = origin or {}
    local best, bestHop = nearestSource(name, 75, faction, origin, travel)
    if not best then
        return {}, "No trainer found for " .. name .. "."
    end
    local step = makeStep(name, best, 1, 75, playerLevel, nil, bestHop)
    step.title = name
    step.detail = learnSentence(best, name)
    step.key = "prof-" .. name .. "-learn"
    return { step }, nil
end

local RANK_CAPS = { 150, 225, 300 }

local function capsAbove(maxRank)
    local caps = {}
    maxRank = tonumber(maxRank) or 0
    for i = 1, #RANK_CAPS do
        if RANK_CAPS[i] > maxRank then
            caps[#caps + 1] = RANK_CAPS[i]
        end
    end
    return caps
end

local function rankSteps(name, rank, maxRank, faction, playerLevel, origin, travel)
    local caps = capsAbove(maxRank)
    local steps = {}
    for i = 1, #caps do
        local cap = caps[i]
        local gate = gateFor(name, cap)
        if gate then
            local best, bestHop = nearestSource(name, cap, faction, origin, travel)
            if best and questReady(best, gate, rank, playerLevel) then
                appendRankSteps(steps, name, best, bracketFloor(cap), cap, playerLevel, gate.level, bestHop, gate.skill, rank)
            end
        end
    end
    return steps
end

-- Empty quest-pane title while the next profession rank is gated on skill or
-- level. Nil when the guide is not waiting on a gate.
function JustLevelProfessions.WaitingHeader(name, skill, playerLevel)
    if type(name) ~= "string" or not SOURCES[name] then
        return nil
    end
    local rank = skill and tonumber(skill.rank) or 0
    local maxRank = skill and tonumber(skill.maxRank) or 0
    if maxRank <= 0 or maxRank >= 300 then
        return nil
    end
    local cap = bracketCap(maxRank)
    local gate = cap and gateFor(name, cap)
    if not gate then
        return nil
    end
    playerLevel = tonumber(playerLevel) or 1
    if gate.skill and rank < gate.skill then
        return string.format("Reach %d %s", gate.skill, name)
    end
    if gate.level and playerLevel < gate.level then
        return string.format("Reach level %d", gate.level)
    end
    return nil
end

-- One profession's remaining ranks, through 300. A missing skill starts with the
-- trainer who teaches it. A rank that is still closed stays in the list, and the
-- note says when the next one opens.
function JustLevelProfessions.Guide(name, skill, faction, playerLevel, origin, travel)
    if not SOURCES[name] then
        return {}, nil
    end
    faction = (faction == "Horde") and "Horde" or "Alliance"
    playerLevel = tonumber(playerLevel) or 1
    if playerLevel < 1 then
        playerLevel = 1
    end
    travel = travel or defaultTravel
    origin = origin or {}
    local rank = skill and tonumber(skill.rank) or 0
    local maxRank = skill and tonumber(skill.maxRank) or 0
    if maxRank <= 0 then
        local learned, missing = learnSteps(name, faction, playerLevel, origin, travel)
        if missing then
            return learned, missing
        end
        local rest = rankSteps(name, 0, 0, faction, playerLevel, origin, travel)
        for i = 1, #rest do
            learned[#learned + 1] = rest[i]
        end
        return learned, nil
    end
    if maxRank >= 300 then
        return {}, name .. " is already at 300."
    end
    local steps = rankSteps(name, rank, maxRank, faction, playerLevel, origin, travel)
    local cap = bracketCap(maxRank)
    local gate = cap and gateFor(name, cap)
    local note
    if gate and gate.skill and rank < gate.skill then
        note = string.format("%s is %d / %d. The next rank opens at %d.", name, rank, maxRank, gate.skill)
        if gate.level and playerLevel < gate.level then
            note = note .. " Requires level " .. gate.level .. "."
        end
    elseif gate and gate.level and playerLevel < gate.level then
        note = string.format("%s is %d / %d. Requires level %d.", name, rank, maxRank, gate.level)
    end
    if #steps == 0 then
        return steps, note or (name .. " is " .. rank .. " / " .. maxRank .. ".")
    end
    JustLevelProfessions.RetargetAngler(steps)
    return steps, note
end

-- Update a profession guide's cards for a new player level. Cards already
-- listed stay; a rank quest the new level opens is added in its place.
function JustLevelProfessions.Relevel(name, steps, skill, faction, before, playerLevel, origin, travel)
    if not SOURCES[name] or type(steps) ~= "table" then
        return steps, nil, false
    end
    faction = (faction == "Horde") and "Horde" or "Alliance"
    before = tonumber(before) or 1
    playerLevel = tonumber(playerLevel) or before
    travel = travel or defaultTravel
    origin = origin or {}
    local rank = skill and tonumber(skill.rank) or 0
    local maxRank = skill and tonumber(skill.maxRank) or 0
    local prefix = "prof-" .. name .. "-"
    local function capOf(step)
        local key = type(step) == "table" and step.key
        if type(key) ~= "string" or key:sub(1, #prefix) ~= prefix then
            return nil
        end
        return tonumber(key:sub(#prefix + 1):match("^(%d+)"))
    end
    local have = {}
    for i = 1, #steps do
        local step = steps[i]
        local cap = capOf(step)
        if cap then
            have[cap] = true
        end
        if type(step) == "table" and type(step.detail) == "string" then
            local need = tonumber(step.detail:match("%. Requires level (%d+)$"))
            if need and playerLevel >= need then
                step.detail = step.detail:gsub("%. Requires level %d+$", "")
            end
        end
    end
    local added = false
    local caps = capsAbove(maxRank)
    for i = 1, #caps do
        local cap = caps[i]
        local gate = gateFor(name, cap)
        if gate and gate.level and not have[cap] and before < gate.level and playerLevel >= gate.level then
            local best, bestHop = nearestSource(name, cap, faction, origin, travel)
            if best and best.questId and questReady(best, gate, rank, playerLevel) then
                local fresh = {}
                appendRankSteps(fresh, name, best, bracketFloor(cap), cap, playerLevel, gate.level, bestHop, gate.skill, rank)
                local at = #steps + 1
                for n = 1, #steps do
                    local other = capOf(steps[n])
                    if (other and other > cap) or (type(steps[n]) == "table" and steps[n].skipped) then
                        at = n
                        break
                    end
                end
                for n = 1, #fresh do
                    table.insert(steps, at + n - 1, fresh[n])
                    added = true
                end
            end
        end
    end
    local note
    if maxRank > 0 and maxRank < 300 then
        local cap = bracketCap(maxRank)
        local gate = cap and gateFor(name, cap)
        if gate and gate.skill and rank < gate.skill then
            note = string.format("%s is %d / %d. The next rank opens at %d.", name, rank, maxRank, gate.skill)
            if gate.level and playerLevel < gate.level then
                note = note .. " Requires level " .. gate.level .. "."
            end
        elseif gate and gate.level and playerLevel < gate.level then
            note = string.format("%s is %d / %d. Requires level %d.", name, rank, maxRank, gate.level)
        end
        if not note and #steps == 0 then
            note = name .. " is " .. rank .. " / " .. maxRank .. "."
        end
    end
    return steps, note, added
end

function JustLevelProfessions.Audit()
    local listed = {}
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession then
            if listed[guide.profession] then
                error("JustLevel lists " .. guide.profession .. " twice")
            end
            listed[guide.profession] = true
            if guide.name ~= guide.profession then
                error("JustLevel profession guide name must be " .. guide.profession)
            end
            if not SOURCES[guide.profession] then
                error("JustLevel is missing trainers for " .. guide.profession)
            end
            local icon = PROFESSION_ICON[guide.profession]
            if type(icon) ~= "string" or guide.icon ~= icon then
                error("JustLevel is missing an icon for " .. guide.profession)
            end
        end
    end
    for name in pairs(SOURCES) do
        if not listed[name] then
            error("JustLevel is missing a profession folder entry for " .. name)
        end
    end
    for name in pairs(PROFESSION_ICON) do
        if not SOURCES[name] then
            error("JustLevel has an icon for an unknown profession " .. name)
        end
    end
end
