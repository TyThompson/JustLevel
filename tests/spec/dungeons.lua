-- Dungeon guides, brackets, toc folders, and dungeon pickups.

local tocFile = io.open("JustLevel.toc", "r")
toc = tocFile:read("*a")
tocFile:close()
local beforeDungeons = JustLevelGuides.LinkInstanceNames("Deadmines")
local listed = {}
for name in toc:gmatch("Dungeons/(%d+%-%d+/[%w_]+%.lua)") do
    listed[#listed + 1] = name
    dofile("Dungeons/" .. name)
end
check("toc loads a guide for each dungeon file", #listed == #JustLevelGuides.DUNGEON_LIST and #listed >= 28)
check("registering dungeons refreshes links after an early guide paint",
    beforeDungeons == "Deadmines" and JustLevelGuides.LinkInstanceNames("Deadmines"):find("|Hjlguide:deadmines|h", 1, true))

local seenId = {}
local levelOrder = true
local previousLevel = 0
for i = 1, #JustLevelGuides.DUNGEON_LIST do
    local dungeon = JustLevelGuides.DUNGEON_LIST[i]
    if seenId[dungeon.id] or type(dungeon.id) ~= "string" then
        levelOrder = false
    end
    seenId[dungeon.id] = true
    if dungeon.minLevel < previousLevel then
        levelOrder = false
    end
    previousLevel = dungeon.minLevel
    local door = dungeon.entrances and dungeon.entrances[1]
    local doorOk = door and type(door.map) == "number" and door.x > 0 and door.x < 1 and door.y > 0 and door.y < 1
    if not doorOk or not dungeon.areaSet[dungeon.areas[1]] then
        levelOrder = false
    end
    local guide = JustLevelGuides.ById(dungeon.id)
    local band = JustLevelGuides.LevelBracket(dungeon.minLevel)
    local folder = listed[i]:match("^(%d+%-%d+)/")
    if guide.id ~= dungeon.id or guide.group ~= "Dungeons " .. band or folder ~= band then
        levelOrder = false
    end
end
check("dungeon guides are unique, leveled, and have an entrance", levelOrder)

do
local dungeonIds = JustLevelGuides.DungeonIdList()
check("dungeon ids match the registered list", #dungeonIds == #JustLevelGuides.DUNGEON_LIST and dungeonIds[1] == JustLevelGuides.DUNGEON_LIST[1].id)
local choices = JustLevelGuides.DungeonChoices()
check("instance choices cover every dungeon", #choices == #JustLevelGuides.DUNGEON_LIST)
check("instance choices start in the first bracket", choices[1].band == "1-19" and choices[1].id ~= nil)
local rfcOwners = JustLevelGuides.DungeonsOwning(2437)
check("ragefire owns its area", #rfcOwners == 1 and rfcOwners[1] == "rfc")
check("an outdoor zone owns no dungeon", #JustLevelGuides.DungeonsOwning(12) == 0)
check("molten core attune is an attune quest", JustLevelGuides.IsAttuneQuest(7848) and JustLevelGuides.IsAttuneQuest(7487))
check("a normal dungeon quest is not attune", not JustLevelGuides.IsAttuneQuest(109) and not JustLevelGuides.IsAttuneQuest(nil))
check("onyxia quests share the onyxia attune id", JustLevelGuides.AttuneIdForQuest(4182) == "onyxia")
check("molten core quests use the moltencore id", JustLevelGuides.AttuneIdForQuest(7848) == "moltencore")
local attuneChoices = JustLevelGuides.AttuneChoices()
check("naxxramas quests use the naxxramas id", JustLevelGuides.AttuneIdForQuest(9121) == "naxxramas" and JustLevelGuides.AttuneIdForQuest(9123) == "naxxramas")
check("attune choices are Onyxia, Molten Core, and Naxxramas", #attuneChoices == 3 and attuneChoices[1].id == "onyxia" and attuneChoices[2].id == "moltencore" and attuneChoices[3].id == "naxxramas")
end

check("a dungeon enters its decade", JustLevelGuides.LevelBracket(1) == "1-19" and JustLevelGuides.LevelBracket(19) == "1-19" and JustLevelGuides.LevelBracket(20) == "20-29")
check("endgame dungeons share 50-60", JustLevelGuides.LevelBracket(50) == "50-60" and JustLevelGuides.LevelBracket(60) == "50-60")

local profFilesOk = #professionFiles == 12
for i = 1, #professionFiles do
    local base = professionFiles[i]:match("^([%w_]+)%.lua$")
    local name = (base == "FirstAid") and "First Aid" or base
    local guide = name and JustLevelGuides.ById(JustLevelGuides.ProfessionId(name))
    if not guide or guide.group ~= "Professions" or guide.profession ~= name or not JustLevelProfessions.Known(name) then
        profFilesOk = false
    end
end
check("toc loads a file for each profession", profFilesOk)

local extraIds = {
    CozySleepingBag = "sleepingbag",
    ExplorersKnapsack = "knapsack",
    ThawpeltSack = "discs",
    DemonHideSack = "demon",
    RedBag = "redbag",
    HyjalPostalSatchel = "post",
    Eluvitor = "eluvitor",
    ColdflameSaber = "coldflame-saber",
    WitsEdge = "wits-edge",
    LinkensSword = "linkens-sword",
    BladeOfTheMagramClan = "magram-blade",
}
local extraFilesOk = #extraFiles == 11
for i = 1, #extraFiles do
    local base = extraFiles[i]:match("^([%w_]+)%.lua$")
    local id = extraIds[base]
    local guide = id and JustLevelGuides.ById(id)
    local bagExtra = JustLevelGuides.QUESTS[guide and guide.id]
    local classExtra = guide and type(guide.quests) == "table" and #guide.quests > 0
    if not guide or guide.group ~= "Extra" or not (bagExtra or classExtra) then
        extraFilesOk = false
    end
end
check("toc loads a file for each extra guide", extraFilesOk)

local function headerTexts(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "header" then
            list[#list + 1] = rows[i].text
        end
    end
    return list
end

local function bracketIds(rows)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end

check("dungeon brackets follow Leveling", sameList(headerTexts(JustLevelGuides.Query("")), {
    "Leveling",
    "Dungeons",
    "1-19",
    "20-29",
    "30-39",
    "40-49",
    "50-60",
    "Extra",
    "Professions",
    "Keys",
    "Attunements",
    "Reputations",
    "Transmogs",
    "Legendary",
}))

function rowFor(rows, text, id)
    for i = 1, #rows do
        local row = rows[i]
        if text and row.kind == "header" and row.text == text then
            return row
        end
        if id and row.guide and row.guide.id == id then
            return row
        end
    end
end

local openTree = JustLevelGuides.Query("")
local dungeonsHeader = rowFor(openTree, "Dungeons")
local earlyHeader = rowFor(openTree, "1-19")
local rfcRow = rowFor(openTree, nil, "rfc")
check("dungeon brackets sit under Dungeons",
    dungeonsHeader and dungeonsHeader.depth == 0 and dungeonsHeader.path == "Dungeons" and dungeonsHeader.open
    and earlyHeader and earlyHeader.depth == 1 and earlyHeader.path == "Dungeons/1-19"
    and rfcRow and rfcRow.depth == 2
    and rowFor(openTree, nil, "dungeon") == nil)

local shutBands = JustLevelGuides.Query("", nil, nil, { Dungeons = false })
check("a closed Dungeons folder hides the brackets", not rowFor(shutBands, "1-19") and not rowFor(shutBands, nil, "rfc"))

local shutEarly = JustLevelGuides.Query("", nil, nil, { ["Dungeons/1-19"] = false })
check("a closed bracket hides its dungeons",
    rowFor(shutEarly, "1-19") and not rowFor(shutEarly, "1-19").open
    and not rowFor(shutEarly, nil, "rfc")
    and rowFor(shutEarly, nil, "sfk"))

check("the 1-19 bracket is the early dungeons", sameList(bracketIds(JustLevelGuides.Query("Dungeons 1-19")), {
    "hall-of-thanes",
    "rfc",
    "ruins-of-lordaeron",
    "wc",
    "deadmines",
}))

check("the 30-39 bracket is the mid dungeons", sameList(bracketIds(JustLevelGuides.Query("Dungeons 30-39")), {
    "sm",
    "drowned-city",
    "rfd",
}))

;(function()
    local function dungeonRange(id, minLevel, maxLevel, band)
        local dungeon = JustLevelGuides.DungeonById(id)
        local guide = JustLevelGuides.ById(id)
        return dungeon and guide
            and dungeon.minLevel == minLevel and dungeon.maxLevel == maxLevel
            and guide.group == "Dungeons " .. band
    end

    check("hall of thanes is 13-18 in 1-19", dungeonRange("hall-of-thanes", 13, 18, "1-19"))
    check("ragefire chasm is 13-18 in 1-19", dungeonRange("rfc", 13, 18, "1-19"))
    check("ruins of lordaeron is 15-20 in 1-19", dungeonRange("ruins-of-lordaeron", 15, 20, "1-19"))
    check("wailing caverns is 17-24 in 1-19", dungeonRange("wc", 17, 24, "1-19"))
    check("wailing caverns lists In Nightmares for both factions", (function()
        local wc = JustLevelGuides.DungeonById("wc")
        local alliance, horde = wc.followups[3370], wc.followups[3369]
        return alliance and horde and wc.outside[3370] and wc.outside[3369]
            and alliance.faction == "Alliance" and alliance.after == 6981
            and alliance.npcId == 4217 and alliance.map == 1457 and alliance.x == 0.354 and alliance.y == 0.084
            and horde.faction == "Horde" and horde.after == 6981
            and horde.npcId == 5769 and horde.map == 1456 and horde.x == 0.786 and horde.y == 0.286
            and JustLevelGuides.DungeonsForQuest(3370, 17)[1] == "wc"
            and JustLevelGuides.DungeonsForQuest(3369, 17)[1] == "wc"
    end)())
    check("the deadmines is 17-26 in 1-19", dungeonRange("deadmines", 17, 26, "1-19"))
    check("shadowfang keep is 22-30 in 20-29", dungeonRange("sfk", 22, 30, "20-29"))
    check("blackfathom deeps is 24-32 in 20-29", dungeonRange("bfd", 24, 32, "20-29"))
    check("the stockade is 24-32 in 20-29", dungeonRange("stockade", 24, 32, "20-29"))
    check("excavation site is 26-31 in 20-29", dungeonRange("excavation-site", 26, 31, "20-29"))
    check("city of dalaran is 28-35 in 20-29", dungeonRange("dalaran", 28, 35, "20-29"))
    check("gnomeregan is 29-38 in 20-29", dungeonRange("gnomeregan", 29, 38, "20-29"))
    check("gnomeregan lists Gnogaine before the door", (function()
        local gnomer = JustLevelGuides.DungeonById("gnomeregan")
        return gnomer and gnomer.outside[2926] and gnomer.outside[2927]
            and not gnomer.outside[2962] and not gnomer.outside[2945]
            and gnomer.outside[2947] and gnomer.outside[2949] and not gnomer.outside[2948] and not gnomer.outside[2950]
    end)())
    check("razorfen kraul is 29-38 in 20-29", dungeonRange("rfk", 29, 38, "20-29"))
    check("scarlet monastery is 33-41 in 30-39", dungeonRange("sm", 33, 41, "30-39"))
    check("the drowned city is 35-40 in 30-39", dungeonRange("drowned-city", 35, 40, "30-39"))
    check("the drowned city lists The Second Rebellion chain in order", (function()
        local drowned = JustLevelGuides.DungeonById("drowned-city")
        local chain = drowned and drowned.outsideQuests
        return chain
            and chain[1] == 203 and chain[2] == 204 and chain[3] == 207
            and chain[4] == 205 and chain[5] == 95786
            and chain[6] == 629 and chain[7] == 95748 and chain[8] == 95770
            and chain[9] == 95773
            and drowned.outside[203] and drowned.outside[204] and drowned.outside[207]
            and drowned.outside[205] and drowned.outside[95786]
            and drowned.outside[629] and drowned.outside[95748]
            and drowned.outside[95770] and drowned.outside[95773]
            and not drowned.outside[95787] and not drowned.outside[95788]
            and not drowned.outside[95798] and not drowned.outside[95799]
            and not drowned.outside[96078] and not drowned.outside[598]
            and not drowned.outside[574] and not drowned.outside[202] and not drowned.outside[206]
            and not drowned.outside[95789] and not drowned.outside[95791]
            and not drowned.outside[97130] and not drowned.outside[95775]
            and not drowned.outside[95776] and not drowned.outside[96774]
            and not drowned.outside[95791]
    end)())
    check("dungeon guides list the outdoor chains that unlock a single run", (function()
        local ruins = JustLevelGuides.DungeonById("ruins-of-lordaeron")
        local bfd = JustLevelGuides.DungeonById("bfd")
        local dalaran = JustLevelGuides.DungeonById("dalaran")
        local zf = JustLevelGuides.DungeonById("zf")
        local mara = JustLevelGuides.DungeonById("maraudon")
        local alcaz = JustLevelGuides.DungeonById("alcaz")
        local hold = JustLevelGuides.DungeonById("blackmaw")
        local temple = JustLevelGuides.DungeonById("sunken-temple")
        return ruins.outside[447] and ruins.outside[450] and ruins.outside[451]
            and ruins.outside[356] and ruins.outside[99156]
            and not ruins.outside[95216] and not ruins.outside[92422]
            and not ruins.outside[97289] and not ruins.outside[95161]
            and bfd.outside[968] and not bfd.outside[971]
            and not bfd.outside[3765] and not bfd.outside[6562]
            and not bfd.outside[1275] and not bfd.outside[6563]
            and dalaran.outside[92432] and dalaran.outside[544] and dalaran.outside[93680]
            and dalaran.outside[545] and dalaran.outside[92434]
            and not dalaran.outside[92457] and not dalaran.outside[92458]
            and not dalaran.outside[96984] and not dalaran.outside[92459]
            and not dalaran.outside[97287]
            and zf.outside[2933] and zf.outside[2934] and zf.outside[2935]
            and not zf.outside[2936] and not zf.outside[2769] and not zf.outside[2864]
            and not zf.outside[2861]
            and mara.outside[92914] and mara.outside[96010] and mara.outside[96018]
            and mara.outside[93016] and mara.outside[93394] and mara.outside[93341]
            and mara.outside[93594] and not mara.outside[93404] and not mara.outside[93601]
            and alcaz.outside[95194] and alcaz.outside[95196] and alcaz.outside[95198]
            and alcaz.outside[95283] and alcaz.outside[95284] and alcaz.outside[95285]
            and not alcaz.outside[95262] and not alcaz.outside[96381]
            and not alcaz.outside[95309] and not alcaz.outside[95263]
            and not alcaz.outside[96337]
            and hold.outside[92345] and hold.outside[92346] and hold.outside[86746]
            and hold.outside[86814] and not hold.outside[92065]
            and not hold.outside[92343] and not hold.outside[86747]
            and not hold.outside[96246]
            and temple.outside[3380] and temple.outside[3445] and temple.outside[3444]
            and temple.outside[4145] and temple.outside[4147]
            and not temple.outside[3446] and not temple.outside[1475]
            and not temple.outside[4143] and not temple.outside[4146]
            and JustLevelGuides.DungeonById("dire-maul").outside[5527]
            and not JustLevelGuides.DungeonById("dire-maul").outside[5526]
            and not JustLevelGuides.DungeonById("dire-maul").outside[5247]
    end)())
    check("razorfen downs is 37-46 in 30-39", dungeonRange("rfd", 37, 46, "30-39"))
end)()

local warriorHeaders = headerTexts(JustLevelGuides.Query("", human))
check("class chains follow the dungeon brackets",
    warriorHeaders[8] == "Extra"
    and warriorHeaders[#warriorHeaders - 2] == "Warrior"
    and warriorHeaders[#warriorHeaders - 1] == "Tier 0.5"
    and warriorHeaders[#warriorHeaders] == "Tier 1.5")

rfc = JustLevelGuides.DungeonById("rfc")
check("ragefire is horde", rfc.faction == "Horde" and rfc.areaSet[2437])
check("the deadmines is for both factions", JustLevelGuides.DungeonById("deadmines").faction == nil)
check("hall of thanes is alliance", JustLevelGuides.DungeonById("hall-of-thanes").faction == "Alliance")
check("the stockade is alliance", JustLevelGuides.DungeonById("stockade").faction == "Alliance")
local grouped = JustLevelGuides.QuestsByDungeon({
    { id = 10, zone = 2437 },
    { id = 11, zone = 1, parent = 1581 },
    { id = 11, zone = 1581 },
    { id = 12, zone = 99999 },
})
check("a zone quest is grouped under its dungeon", #grouped.rfc == 1 and grouped.rfc[1] == 10)
check("a quest matched by zone and parent is kept once", #grouped.deadmines == 1 and grouped.deadmines[1] == 11)
check("an unrelated quest is not grouped", #grouped.rfc == 1 and #grouped.deadmines == 1)
grouped = JustLevelGuides.QuestsByDungeon({
    { id = 96391, zone = 12, drops = { 16919 } },
    { id = 3000, zone = 0, drops = { 1581 } },
    { id = 4000, zone = 12, drops = { 12 } },
})
check("an item drop area claims its dungeon", #grouped["hall-of-thanes"] == 1 and grouped["hall-of-thanes"][1] == 96391)
check("another instance claims its own drop", #grouped.deadmines == 1 and grouped.deadmines[1] == 3000)
check("a world drop claims no dungeon", #grouped["hall-of-thanes"] == 1 and #grouped.deadmines == 1)
grouped = JustLevelGuides.QuestsByDungeon({
    { id = 96392, zone = 1, work = { 16919 } },
    { id = 3001, zone = 12, work = { 12 } },
})
check("work inside a dungeon claims it", #grouped["hall-of-thanes"] == 1 and grouped["hall-of-thanes"][1] == 96392)
check("work outside a dungeon claims none", #grouped["hall-of-thanes"] == 1 and #grouped.deadmines == 0)
check("slash finds ragefire", JustLevelGuides.Find("rfc").id == "rfc")
check("dungeon quests is not a guide name", JustLevelGuides.Find("dungeon") == nil and JustLevelGuides.Find("dungeon quests") == nil)
check("slash finds the deadmines", JustLevelGuides.Find("the deadmines").id == "deadmines")
check("the deadmines chain is finished outside", (function()
    local dead = JustLevelGuides.DungeonById("deadmines")
    return dead.outside[153] and dead.outside[65] and dead.outside[2041] and dead.outside[92742]
        and not dead.outside[167] and not dead.outside[168] and not dead.outside[214]
end)())
check("the scarlet chain starts at brother anton", (function()
    local sm = JustLevelGuides.DungeonById("sm")
    return sm.outside[6141] and sm.outside[261] and sm.outside[1052]
        and not sm.outside[1053]
end)())
check("scarlet lists the horde lore chain before the library book", (function()
    local sm = JustLevelGuides.DungeonById("sm")
    return sm.outside[1149] and sm.outside[1150] and sm.outside[1151] and sm.outside[1152]
        and sm.outside[1154] and sm.outside[6627] and sm.outside[1159]
        and not sm.outside[1160] and not sm.outside[6628] and not sm.outside[1394]
end)())
check("blackrock depths lists the torch chain before bael'gar", (function()
    local brd = JustLevelGuides.DungeonById("brd")
    return brd.outside[3441] and brd.outside[3442] and brd.outside[3443] and brd.outside[3452]
        and brd.outside[3453] and brd.outside[3454] and brd.outside[3462] and brd.outside[3463]
        and brd.outside[3481] and brd.outside[4022]
        and not brd.outside[4024] and not brd.outside[4023]
end)())
check("stratholme lists the restless souls lead-in", (function()
    local strat = JustLevelGuides.DungeonById("stratholme")
    return strat.outside[5281] and not strat.outside[5282]
        and strat.outside[84318] and strat.outside[84319] and strat.outside[84330]
        and not strat.outside[84414] and not strat.outside[84332]
end)())
check("scarlet lists the paladin chain before Aeonas", (function()
    local sm = JustLevelGuides.DungeonById("sm")
    return sm.outside[96438] and sm.outside[79939] and sm.outside[79940]
        and sm.outside[79945] and sm.outside[79946]
        and not sm.outside[79963] and not sm.outside[79970] and not sm.outside[78088]
end)())
check("the hall chain keeps the underground map", (function()
    local hall = JustLevelGuides.DungeonById("hall-of-thanes")
    return hall.outside[96391] and not hall.outside[96408]
end)())
check("scourge of the downs is finished inside", (function()
    local downs = JustLevelGuides.DungeonById("rfd")
    return downs.outside[6522] and not downs.outside[3523]
end)())
check("lost in the thicket is finished inside", (function()
    local dig = JustLevelGuides.DungeonById("excavation-site")
    return dig.areaSet[16732] and dig.areaSet[17732] and dig.outside[95663] and not dig.outside[95647]
        and not dig.outside[95697] and not dig.outside[95682]
end)())
check("forever dungeon guides keep their exterior and instance areas", (function()
    local ruins = JustLevelGuides.DungeonById("ruins-of-lordaeron")
    local krol = JustLevelGuides.DungeonById("kroldok")
    local hold = JustLevelGuides.DungeonById("blackmaw")
    local terrace = JustLevelGuides.DungeonById("shapers-terrace")
    return ruins.areaSet[153] and ruins.areaSet[16611] and ruins.areaSet[16612]
        and krol.areaSet[17780] and krol.areaSet[16842]
        and hold.areaSet[1216] and hold.areaSet[17311] and hold.areaSet[16554]
        and terrace.areaSet[16985] and terrace.areaSet[16619] and terrace.areaSet[16667]
end)())
function checkQuestieDungeonAreas()
    -- QuestieDB's Forever dungeon table: each instance and its alternate areas.
    local areas = {
        ["deadmines"] = { 1581, 10029 },
        ["hall-of-thanes"] = { 16919 },
        ["rfc"] = { 2437 },
        ["ruins-of-lordaeron"] = { 16611 },
        ["wc"] = { 718 },
        ["bfd"] = { 719, 10020, 10021 },
        ["dalaran"] = { 16544 },
        ["excavation-site"] = { 16732, 16877, 16878, 16879, 16880 },
        ["gnomeregan"] = { 721, 133, 10030, 10031, 10032 },
        ["rfk"] = { 491, 1717 },
        ["sfk"] = { 209, 10014, 10015, 10016, 10017, 10018, 10019 },
        ["stockade"] = { 717 },
        ["drowned-city"] = { 16550 },
        ["rfd"] = { 722 },
        ["sm"] = { 796, 6109, 6386, 10008, 10009, 10010 },
        ["alcaz"] = { 16620 },
        ["kroldok"] = { 16842 },
        ["maraudon"] = { 2100, 10000 },
        ["uldaman"] = { 1337, 1517, 10033 },
        ["zf"] = { 1176, 978 },
        ["blackmaw"] = { 16554 },
        ["brd"] = { 1584, 1585 },
        ["brs"] = { 1583, 10003, 10004, 10005, 10006, 10007 },
        ["dire-maul"] = { 2557, 10022, 10023, 10024, 10025, 10026, 10027 },
        ["scholomance"] = { 2057, 10011, 10012, 10013 },
        ["shapers-terrace"] = { 16667 },
        ["stratholme"] = { 2017, 10001 },
        ["sunken-temple"] = { 1477, 1417 },
    }
    for i = 1, #JustLevelGuides.DUNGEON_LIST do
        local dungeon = JustLevelGuides.DUNGEON_LIST[i]
        local want = areas[dungeon.id]
        local ok = type(want) == "table"
        for a = 1, #(want or {}) do
            local owners = JustLevelGuides.DungeonsForQuest(0, want[a])
            if not JustLevelGuides.Owns(dungeon, want[a]) or #owners ~= 1 or owners[1] ~= dungeon.id then
                ok = false
            end
        end
        check(dungeon.name .. " claims the areas QuestieDB files its quests under", ok)
    end
end
checkQuestieDungeonAreas()
check("krol'dok lists the chains that unlock the dungeon quests", (function()
    local krol = JustLevelGuides.DungeonById("kroldok")
    return krol.outside[94877] and krol.outside[94879] and krol.outside[94881] and krol.outside[94907]
        and krol.outside[94886] and krol.outside[94888] and krol.outside[94889] and krol.outside[94890]
        and krol.outside[94983] and krol.outside[94997] and krol.outside[94998]
        and not krol.outside[94980] and krol.outside[94981]
        and not krol.outside[94982] and not krol.outside[94984] and not krol.outside[96771]
        and krol.outside[93786] and krol.outside[94744] and krol.outside[94768]
        and krol.outside[95278] and not krol.outside[94973] and krol.outside[94974]
        and krol.prep and krol.prep[1].quest == 94981 and krol.prep[1].items[1].id == 4304
        and krol.prep[1].items[1].need == 4 and krol.prep[1].items[2].id == 3575
        and krol.prep[1].items[2].need == 12
        and not krol.outside[94968] and not krol.outside[94975]
        and not krol.outside[94972]
        and not krol.outside[95432]
end)())
check("dungeon chains list the outdoor steps that unlock a dungeon objective", (function()
    local rfk = JustLevelGuides.DungeonById("rfk")
    local bfd = JustLevelGuides.DungeonById("bfd")
    local sfk = JustLevelGuides.DungeonById("sfk")
    local deadmines = JustLevelGuides.DungeonById("deadmines")
    local uldaman = JustLevelGuides.DungeonById("uldaman")
    local brd = JustLevelGuides.DungeonById("brd")
    local brs = JustLevelGuides.DungeonById("brs")
    local maul = JustLevelGuides.DungeonById("dire-maul")
    local scholo = JustLevelGuides.DungeonById("scholomance")
    local temple = JustLevelGuides.DungeonById("sunken-temple")
    return rfk.outside[94789] and rfk.outside[1531] and rfk.outside[96136]
        and rfk.outside[96264] and rfk.outside[79360]
        and bfd.outside[1740] and sfk.outside[1740] and sfk.outside[95036]
        and deadmines.outside[95036]
        and uldaman.outside[1953] and uldaman.outside[1956] and not uldaman.outside[1957]
        and brd.outside[4182] and brd.outside[4224] and brd.outside[4242] and brd.outside[7848]
        and not brd.outside[4241] and not brd.outside[4264] and not brd.outside[4282]
        and not brd.outside[4322]
        and brs.outside[6402] and brs.outside[6403] and brs.outside[6501]
        and brs.outside[4941] and brs.outside[6568] and brs.outside[6601]
        and brs.outside[6804] and brs.outside[6805] and brs.outside[6821]
        and not brs.outside[6502] and not brs.outside[4903] and not brs.outside[4974]
        and not brs.outside[6569] and not brs.outside[6602]
        and not brs.outside[4742] and not brs.outside[7761]
        and maul.outside[7638] and maul.outside[7648] and maul.outside[7645]
        and maul.outside[97174] and maul.outside[97180] and maul.outside[7643]
        and maul.outside[97182] and not maul.outside[7644] and not maul.outside[97183]
        and scholo.outside[7646] and scholo.outside[97184] and scholo.outside[7667]
        and scholo.outside[97168] and not scholo.outside[7647] and not scholo.outside[97185]
        and not scholo.outside[8258] and not scholo.outside[5091]
        and scholo.outside[7562] and scholo.outside[7625] and scholo.outside[7630] and scholo.outside[7629]
        and maul.outside[7562] and maul.outside[7630] and maul.outside[7631]
        and not maul.outside[7629]
        and temple.outside[8151] and temple.outside[8231] and temple.outside[8250]
        and temple.outside[8256] and temple.outside[8235] and temple.outside[8416]
        and temple.outside[8421] and temple.outside[8424] and temple.outside[9051]
        and temple.outside[8412]
        and not temple.outside[8232] and not temple.outside[8253] and not temple.outside[8236]
        and not temple.outside[8257] and not temple.outside[8418] and not temple.outside[8422]
        and not temple.outside[8425] and not temple.outside[9053] and not temple.outside[8413]
end)())
check("one-off chains have no slash command",
    JustLevelGuides.Find("knapsack") == nil
    and JustLevelGuides.Find("bag") == nil
    and JustLevelGuides.Find("cozy sleeping bag") == nil
    and JustLevelGuides.Find("red bag") == nil)
local lbrsRows = JustLevelGuides.Query("lbrs")
check("search finds an alias",
    lbrsRows[1].text == "Dungeons" and lbrsRows[1].depth == 0
    and lbrsRows[2].text == "50-60" and lbrsRows[2].depth == 1
    and lbrsRows[3].guide.id == "brs" and lbrsRows[3].depth == 2)

local function hop(from, to)
    if not from or not to or not from.map or not to.map or from.map ~= to.map then
        return 5000
    end
    local dx = (from.x or 0) - (to.x or 0)
    local dy = (from.y or 0) - (to.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return (dx + dy) * 1000
end

local origin = { map = 1454, x = 0.1, y = 0.5 }
local route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "far", map = 1454, x = 0.9, y = 0.5, kind = "pickup" },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("dungeon pickups are nearest first", route[1].key == "near" and route[2].key == "far")
check("entrance follows the pickups", route[3].kind == "enter" and route[3].key == "enter:rfc" and route[3].map == 1454)

local already = JustLevelGuides.DungeonRoute(rfc, {}, origin, hop, nil, true)
check("being inside drops the entrance", #already == 0)

local skipped = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, { ["enter:rfc"] = true, near = true })
check("skip drops the pickup and the entrance", #skipped == 0)

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("an inside drop follows the entrance", route[1].key == "near" and route[2].kind == "enter" and route[3].key == "loot")

origin.calls = 0
route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "one", map = 2437, x = 0.2, y = 0.2, kind = "kill", insideDungeon = true },
    { key = "two", map = 2437, x = 0.8, y = 0.8, kind = "item", insideDungeon = true },
}, origin, function(from, to)
    origin.calls = origin.calls + 1
    return hop(from, to)
end, nil)
check("inside quests are the entrance, not extra hops",
    route[1].kind == "enter" and route[2].key == "one" and route[3].key == "two" and origin.calls == 1)
origin.calls = nil

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "use", kind = "pickup", activateItem = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("a held starter is used before the other pickups and the door",
    route[1].key == "use" and route[2].key == "near" and route[3].kind == "enter" and route[4].key == "loot")

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
    { key = "hand", map = 1454, x = 0.9, y = 0.5, kind = "turnin" },
}, origin, hop, nil)
check("a closer pickup comes before a farther turn-in",
    route[1].key == "near" and route[2].key == "hand" and route[3].kind == "enter")

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "turnin" },
    { key = "chain", map = 1454, x = 0.9, y = 0.5, kind = "turnin", beforeDungeon = true },
}, origin, hop, nil)
check("a closer turn-in comes before a farther dungeon chain turn-in",
    route[1].key == "near" and route[2].key == "chain" and route[3].kind == "enter")

local uldaman = JustLevelGuides.DungeonById("uldaman")
route = JustLevelGuides.DungeonRoute(uldaman, {
    { key = "739:turnin", questId = 739, map = 1432, x = 0.659, y = 0.656, kind = "turnin", beforeDungeon = true },
    { key = "709:item", questId = 709, map = 1418, x = 0.393, y = 0.190, kind = "item" },
}, { map = 1418, x = 0.393, y = 0.188 }, function(from, to)
    if not from or not to or not from.map or not to.map then
        return 5000
    end
    if from.map ~= to.map then
        return 1500
    end
    return hop(from, to)
end, nil)
check("uldaman grabs the nearby Solution to Doom collect before the far Murdaloc turn-in",
    route[1].key == "709:item" and route[2].key == "739:turnin" and route[3].kind == "enter")

already = JustLevelGuides.DungeonRoute(rfc, {
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, { map = 2437, x = 0.4, y = 0.4 }, hop, nil, true)
check("inside, the drop leads and the entrance is gone", already[1].key == "loot" and already[2].key == "near" and #already == 2)

route = JustLevelGuides.DungeonRoute(rfc, {
    { key = "later", map = 1454, x = 0.1, y = 0.5, kind = "pickup", afterRun = true },
    { key = "loot", map = 2437, x = 0.4, y = 0.4, kind = "item", insideDungeon = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil)
check("a follow-up waiting on a dungeon quest comes after the run",
    route[1].key == "near" and route[2].kind == "enter" and route[3].key == "loot" and route[4].key == "later")
already = JustLevelGuides.DungeonRoute(rfc, {
    { key = "later", map = 1454, x = 0.1, y = 0.5, kind = "pickup", afterRun = true },
    { key = "near", map = 1454, x = 0.2, y = 0.5, kind = "pickup" },
}, origin, hop, nil, true)
check("inside, a waiting follow-up stays last", already[1].key == "near" and already[2].key == "later")
check("the entrance is an instance entry", JustLevelGuides.IsInstanceEntry(route[2])
    and not JustLevelGuides.IsInstanceEntry(route[1]))

local brd = JustLevelGuides.DungeonById("brd")
local gorge = JustLevelGuides.DungeonRoute(brd, {}, { map = 1427, x = 0.3, y = 0.8 }, hop, nil)
local steppes = JustLevelGuides.DungeonRoute(brd, {}, { map = 1428, x = 0.3, y = 0.4 }, hop, nil)
check("blackrock uses the nearer mountain door", gorge[1].map == 1427 and steppes[1].map == 1428)

function guideIds(player, text)
    local rows = JustLevelGuides.Query(text or "", player)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" then
            list[#list + 1] = rows[i].guide.id
        end
    end
    return list
end

function hasId(list, id)
    for i = 1, #list do
        if list[i] == id then
            return true
        end
    end
    return false
end

function findStep(steps, questId, kind)
    for i = 1, #steps do
        if steps[i].questId == questId and (not kind or steps[i].kind == kind) then
            return steps[i]
        end
    end
end

local attuneRows = JustLevelGuides.Query("attune")
local attuneHeader = false
for i = 1, #attuneRows do
    if attuneRows[i].kind == "header" and attuneRows[i].text == "Attunements" then
        attuneHeader = true
    end
end
check("attunements is a guide section", attuneHeader)

do
    local note
    for i = 1, #JustLevelGuides.CLASS do
        local quests = JustLevelGuides.CLASS[i].quests or {}
        for q = 1, #quests do
            if quests[q].id == 95036 and type(quests[q].note) == "string" and quests[q].note:find("Deadmines", 1, true) then
                note = quests[q].note
            end
        end
    end
    check("the live Moon-Kissed Blade note is present", type(note) == "string" and note ~= "")
    local linked = JustLevelGuides.LinkInstanceNames(note or "")
    check("the Moon-Kissed Blade note links Deadmines",
        linked:find("|Hjlguide:deadmines|hDeadmines|h", 1, true) ~= nil)
    check("the Moon-Kissed Blade note links Shadowfang Keep",
        linked:find("|Hjlguide:sfk|hShadowfang Keep|h", 1, true) ~= nil)
    check("a reworded gather note still links the same instance names",
        JustLevelGuides.LinkInstanceNames("Bring lumber from Deadmines and an ingot from Shadowfang Keep.")
            :find("|Hjlguide:sfk|h", 1, true) ~= nil
        and JustLevelGuides.LinkInstanceNames("Bring lumber from Deadmines and an ingot from Shadowfang Keep.")
            :find("|Hjlguide:deadmines|h", 1, true) ~= nil)
    local listed = "0/1 Whitestone Oak Lumber (Deadmines, drops from goblins)\n0/1 Enchanted Silver Ingot (Shadowfang Keep, next to Arugal)"
    check("a listed gather note still links Deadmines and Shadowfang Keep",
        JustLevelGuides.LinkInstanceNames(listed):find("|Hjlguide:deadmines|hDeadmines|h", 1, true) ~= nil
        and JustLevelGuides.LinkInstanceNames(listed):find("|Hjlguide:sfk|hShadowfang Keep|h", 1, true) ~= nil)
    local finishedLink = JustLevelGuides.LinkInstanceNames("|cff73edb81/1 Whitestone Oak Lumber (Deadmines, drops from goblins)|r")
    check("a finished gather line keeps its green after the Deadmines link",
        finishedLink:find("|Hjlguide:deadmines|hDeadmines|h|r|cff73edb8", 1, true) ~= nil
        and finishedLink:find("drops from goblins)|r", 1, true) ~= nil)
    check("an instance with no guide stays plain text",
        JustLevelGuides.LinkInstanceNames("Meet them outside Zul'Gurub and Blackwing Lair.")
            == "Meet them outside Zul'Gurub and Blackwing Lair.")
    check("a short slash alias is not a guide link",
        JustLevelGuides.LinkInstanceNames("Ask in the hall before you ride.")
            == "Ask in the hall before you ride.")
    check("Upper Blackrock Spire opens the Blackrock Spire guide",
        JustLevelGuides.LinkInstanceNames("Kill Rend in Upper Blackrock Spire.")
            :find("|Hjlguide:brs|hUpper Blackrock Spire|h", 1, true) ~= nil)
    local spireHits = JustLevelGuides.InstanceHits("Kill Rend in Upper Blackrock Spire.")
    check("Upper Blackrock Spire is one Blackrock Spire hit",
        #spireHits == 1 and JustLevelGuides.ById(spireHits[1].token).name == "Blackrock Spire")
    check("Scholomance's possessive still links the dungeon",
        JustLevelGuides.LinkInstanceNames("Use the Divination Scryer in Scholomance's Great Ossuary.")
            :find("|Hjlguide:scholomance|hScholomance|h", 1, true) ~= nil)
    local scholo = JustLevelGuides.InstanceHits("Use the Divination Scryer in Scholomance's Great Ossuary.")
    check("the Scholomance hit is the dungeon guide",
        #scholo == 1 and JustLevelGuides.ById(scholo[1].token).dungeon == true
        and JustLevelGuides.ById(scholo[1].token).name == "Scholomance")
    check("Molten Core opens the attunement guide",
        JustLevelGuides.InstanceGuideToOpen("moltencore") == "moltencore")
    check("Onyxia opens the Alliance attunement",
        JustLevelGuides.InstanceGuideToOpen("onyxia", "Alliance") == "onyxia-alliance")
    check("Onyxia opens the Horde attunement",
        JustLevelGuides.InstanceGuideToOpen("onyxia", "Horde") == "onyxia-horde")
    check("a missing instance guide does not open Leveling",
        JustLevelGuides.InstanceGuideToOpen("blackwing") == nil
        and JustLevelGuides.InstanceGuideToOpen(nil) == nil)
    local opened = JustLevelGuides.TabsAfterOpen({ "dynamic", "class-1" }, "deadmines")
    check("opening an instance guide adds a tab and keeps the current ones",
        sameList(opened, { "dynamic", "class-1", "deadmines" }))
    check("opening a guide that is already a tab leaves the tab list",
        sameList(JustLevelGuides.TabsAfterOpen({ "dynamic", "deadmines" }, "deadmines"), { "dynamic", "deadmines" }))
    check("an unknown guide id does not change the tabs",
        sameList(JustLevelGuides.TabsAfterOpen({ "dynamic" }, "no-such-guide"), { "dynamic" }))
    local painted = JustLevelUI.LinkedGuideText(note)
    local visible = JustLevelUI.VisibleGuideText(painted)
    local visAt = visible:find("Deadmines", 1, true)
    check("the visible Deadmines letters map back to the dungeon guide",
        visAt ~= nil and JustLevelUI.InstanceTokenAt(painted, visAt) == "deadmines")
    check("visible guide text drops the link codes",
        visible == note)
end
