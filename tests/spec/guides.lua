-- Guide tabs, the guide list, search, and Extra icons.

local freshTabs, freshActive = JustLevelGuides.NormalizeTabs(nil, nil)
check("first run opens dynamic", sameList(freshTabs, { "dynamic" }) and freshActive == "dynamic")

local keptTabs, keptActive = JustLevelGuides.NormalizeTabs(nil, "sleepingbag")
check("saved guide becomes the first tab", sameList(keptTabs, { "sleepingbag" }) and keptActive == "sleepingbag")

local cleaned, cleanedActive = JustLevelGuides.NormalizeTabs(
    { "knapsack", "nope", "knapsack", "sleepingbag" },
    "missing"
)
check("tabs drop unknown ids and duplicates", sameList(cleaned, { "knapsack", "sleepingbag" }) and cleanedActive == "knapsack")

local sweep = { guide = "dungeon", tabs = { "dungeon", "sleepingbag" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(sweep)
check("a saved dungeon quests guide becomes the pickup setting",
    sweep.dungeonPickups == true and sweep.guide == "dynamic" and sameList(sweep.tabs, { "dynamic", "sleepingbag" }))

local beside = { guide = "rfc", tabs = { "rfc", "dungeon" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(beside)
check("a dungeon quests tab turns pickups on",
    beside.dungeonPickups == true and beside.guide == "rfc" and sameList(beside.tabs, { "rfc", "dynamic" }))

local untouched = { guide = "dynamic", tabs = { "dynamic" }, dungeonPickups = false }
JustLevelGuides.MigrateSaved(untouched)
check("a dynamic route keeps its pickup setting",
    untouched.dungeonPickups == false and untouched.guide == "dynamic" and sameList(untouched.tabs, { "dynamic" }))

local bagTabs, bagActive = JustLevelGuides.NormalizeTabs({ "knapsack", "nope" }, "knapsack")
check("a bag chain stays open as a tab", sameList(bagTabs, { "knapsack" }) and bagActive == "knapsack")

local closed, closedActive = JustLevelGuides.NormalizeTabs({}, "dynamic")
check("closing every tab stays empty", #closed == 0 and closedActive == nil)

do
local shared = { guide = "sleepingbag", tabs = { "sleepingbag", "knapsack" } }
check("a guide list waits until a character is known", not JustLevelGuides.UseCharacterGuides(shared))
check("an unknown character shows Leveling", sameList(shared.tabs, { "dynamic" }) and shared.guide == "dynamic")
check("an unknown character does not claim the shared list", shared.guidesClaimed ~= true)
JustLevelGuides.UseCharacterGuides(shared)
check("looking again still leaves the shared list for the first character", shared.guidesClaimed ~= true)
JustLevelGuides.UseCharacterGuides(shared, "Main")
check("the first character keeps the guides that used to be shared",
    shared.guide == "sleepingbag" and sameList(shared.tabs, { "sleepingbag", "knapsack" }) and shared.guidesClaimed == true and shared.legacyGuideTabs == nil)
JustLevelGuides.UseCharacterGuides(shared, "Alt")
check("another character starts on Leveling", shared.guide == "dynamic" and sameList(shared.tabs, { "dynamic" }))
shared.tabs[#shared.tabs + 1] = "discs"
shared.guide = "discs"
JustLevelGuides.StoreCharacter(shared)
JustLevelGuides.UseCharacterGuides(shared, "Main")
check("opening a guide on one character leaves the other character's tabs",
    shared.guide == "sleepingbag" and sameList(shared.tabs, { "sleepingbag", "knapsack" }))
JustLevelGuides.UseCharacterGuides(shared, "Alt")
check("the character who opened a guide keeps it", shared.guide == "discs" and sameList(shared.tabs, { "dynamic", "discs" }))

local owned = {
    guide = "rfc",
    tabs = { "rfc" },
    characterGuides = true,
    guidesClaimed = true,
    characters = {
        Alt = { tabs = { "knapsack" }, guide = "knapsack" },
    },
}
JustLevelGuides.UseCharacterGuides(owned, "Alt")
check("a saved character keeps their own guides", owned.guide == "knapsack" and sameList(owned.tabs, { "knapsack" }))
JustLevelGuides.UseCharacterGuides(owned, "New")
check("a new character does not inherit another character's guides", owned.guide == "dynamic" and sameList(owned.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(owned, "Alt")
check("the saved character still has their guides", owned.guide == "knapsack" and sameList(owned.tabs, { "knapsack" }))

local fresh = {}
JustLevelGuides.UseCharacterGuides(fresh, "One")
check("a first character with nothing saved opens Leveling", fresh.guide == "dynamic" and sameList(fresh.tabs, { "dynamic" }))
fresh.tabs[#fresh.tabs + 1] = "sleepingbag"
fresh.guide = "sleepingbag"
JustLevelGuides.StoreCharacter(fresh)
JustLevelGuides.UseCharacterGuides(fresh, "Two")
check("a second new character stays on Leveling", fresh.guide == "dynamic" and sameList(fresh.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(fresh, "One")
check("the first character still has the guide they opened", fresh.guide == "sleepingbag" and sameList(fresh.tabs, { "dynamic", "sleepingbag" }))

local shut = { tabs = {}, guide = "dynamic" }
JustLevelGuides.UseCharacterGuides(shut, "Main")
check("a character who closed every tab stays closed", #shut.tabs == 0 and shut.guide == nil)
JustLevelGuides.UseCharacterGuides(shut, "Alt")
check("a closed list is not how the next character starts", shut.guide == "dynamic" and sameList(shut.tabs, { "dynamic" }))
JustLevelGuides.UseCharacterGuides(shut, "Main")
check("the character who closed every tab is still closed", #shut.tabs == 0 and shut.guide == nil)

local legacyDungeon = { guide = "dungeon", tabs = { "dungeon", "sleepingbag" }, dungeonPickups = false }
JustLevelGuides.UseCharacterGuides(legacyDungeon, "Main")
check("the character who claims an old dungeon tab gets Leveling",
    legacyDungeon.dungeonPickups == true and legacyDungeon.guide == "dynamic" and sameList(legacyDungeon.tabs, { "dynamic", "sleepingbag" }))
JustLevelGuides.UseCharacterGuides(legacyDungeon, "Alt")
check("the next character does not inherit that old dungeon tab",
    legacyDungeon.guide == "dynamic" and sameList(legacyDungeon.tabs, { "dynamic" }))
end

do
local skipDb = {}
check("skip waits until a character is known",
    not JustLevelGuides.UseCharacterGuides(skipDb) and JustLevelGuides.CharacterSkip(skipDb) == nil)
JustLevelGuides.UseCharacterGuides(skipDb, "Main")
local mainSkip = JustLevelGuides.CharacterSkip(skipDb)
check("a character starts with no skipped quests", type(mainSkip) == "table" and next(mainSkip) == nil)
JustLevelFilter.SetQuestSkipped(mainSkip, 10, "10:kill", true)
check("skipping writes onto that character",
    skipDb.characters.Main.skip == mainSkip and mainSkip[10] == true and mainSkip["10:kill"] == true)
JustLevelGuides.UseCharacterGuides(skipDb, "Alt")
local altSkip = JustLevelGuides.CharacterSkip(skipDb)
check("another character starts with their own skips", altSkip and altSkip ~= mainSkip and next(altSkip) == nil)
JustLevelFilter.SetQuestSkipped(altSkip, 20, "20:turnin", true)
JustLevelGuides.UseCharacterGuides(skipDb, "Main")
local again = JustLevelGuides.CharacterSkip(skipDb)
check("a character keeps the quests they skipped", again == mainSkip and again[10] == true and again[20] == nil)
check("the other character still has their skip", skipDb.characters.Alt.skip[20] == true and skipDb.characters.Alt.skip[10] == nil)
local junk = { [2] = true, ["2:kill"] = 1, bad = false, [0] = true, [""] = true }
skipDb.characters.Main.skip = junk
local cleaned = JustLevelGuides.CharacterSkip(skipDb)
check("loading a character cleans the saved skips",
    cleaned == junk and cleaned[2] == true and cleaned["2:kill"] == true and cleaned.bad == nil and cleaned[0] == nil and cleaned[""] == nil)
local mainFile = io.open("JustLevel.lua", "r")
local mainText = mainFile:read("*a")
mainFile:close()
local defaultsBody = mainText:match("local function copyDefaults%(%)\n(.-)\nlocal function say%(")
check("login binds this character's skips",
    defaultsBody and defaultsBody:find("JustLevelGuides.CharacterSkip(JustLevelDB)", 1, true)
    and defaultsBody:find("JustLevel.skip = savedSkip", 1, true))
end

do
local sessionDb = {}
check("session cache waits until a character is known",
    not JustLevelGuides.UseCharacterGuides(sessionDb)
    and JustLevelGuides.StoreSessionView(sessionDb, "dynamic", { { questId = 1 } }, { guide = "dynamic" }, "1.0.49") == false)
JustLevelGuides.UseCharacterGuides(sessionDb, "Main")
local steps = {
    { questId = 167, title = "Oh Brother", kind = "pickup", map = 1415, x = 0.2, y = 0.3 },
}
local meta = { guide = "deadmines", note = "Go to the entrance", playerLevel = 18, routing = true, scanning = true }
check("session views store on the bound character",
    JustLevelGuides.StoreSessionView(sessionDb, "deadmines", steps, meta, "1.0.49")
    and type(sessionDb.characters.Main.sessionCache) == "table"
    and sessionDb.characters.Main.sessionCache.version == "1.0.49"
    and sessionDb.characters.Main.sessionCache.views.deadmines.steps[1].questId == 167
    and sessionDb.characters.Main.sessionCache.views.deadmines.meta.routing == nil
    and sessionDb.characters.Main.sessionCache.views.deadmines.meta.scanning == nil)
JustLevelGuides.UseCharacterGuides(sessionDb, "Alt")
local altViews = JustLevelGuides.RestoreSessionViews(sessionDb, "1.0.49")
check("another character does not see the first character's session cache",
    next(altViews) == nil
    and sessionDb.characters.Alt.sessionCache == nil
    and sessionDb.characters.Main.sessionCache.views.deadmines.steps[1].questId == 167)
JustLevelGuides.UseCharacterGuides(sessionDb, "Main")
local restored = JustLevelGuides.RestoreSessionViews(sessionDb, "1.0.49")
check("matching version restores the character's guide view",
    restored.deadmines
    and restored.deadmines.steps[1].questId == 167
    and restored.deadmines.meta.guide == "deadmines"
    and restored.deadmines.meta.note == "Go to the entrance")
local staleVersion = JustLevelGuides.RestoreSessionViews(sessionDb, "1.0.48")
check("version mismatch clears the character session cache",
    next(staleVersion) == nil
    and sessionDb.characters.Main.sessionCache == nil)
JustLevelGuides.StoreSessionView(sessionDb, "deadmines", steps, meta, "1.0.49")
sessionDb.characters.Main.sessionCache.views.deadmines.meta.guide = "stockades"
check("guide id mismatch drops a stale view",
    JustLevelGuides.RestoreSessionViews(sessionDb, "1.0.49").deadmines == nil
    and sessionDb.characters.Main.sessionCache == nil)
JustLevelGuides.StoreSessionView(
    sessionDb,
    "dynamic",
    { { questId = 1, title = "A", fn = function() end } },
    { guide = "dynamic", note = "ok" },
    "1.0.49"
)
local plain = JustLevelGuides.RestoreSessionViews(sessionDb, "1.0.49")
check("session cache strips non-plain step fields",
    plain.dynamic and plain.dynamic.steps[1].questId == 1 and plain.dynamic.steps[1].fn == nil)
local mainWarm = io.open("JustLevel.lua", "r")
local mainWarmText = mainWarm:read("*a")
mainWarm:close()
check("login restores character session views before warm paint",
    mainWarmText:find("restoreGuideViews()", 1, true) ~= nil
    and mainWarmText:find("JustLevel.WarmLoadGuide()", 1, true) ~= nil
    and mainWarmText:find("JustLevelGuides.RestoreSessionViews", 1, true) ~= nil
    and mainWarmText:find("JustLevelGuides.StoreSessionViews", 1, true) ~= nil
    and mainWarmText:find("restoringSession", 1, true) ~= nil)
check("session restore prunes completed quests before warm paint",
    mainWarmText:find("pruneStepList", 1, true) ~= nil
    and mainWarmText:find("PruneFinishedQuests", 1, true) ~= nil
    and mainWarmText:find("QuestLogReady()", 1, true) ~= nil)
check("saved guide paint prunes locked chain steps",
    mainWarmText:find("pruneSavedGuideSteps", 1, true) ~= nil
    and mainWarmText:find("PruneLockedChainSteps", 1, true) ~= nil
    and mainWarmText:find("JustLevel.PaintSavedGuide", 1, true) ~= nil)
check("switch paint relevels a saved prebuilt guide in place",
    mainWarmText:find("relevelSavedGuide", 1, true) ~= nil
    and mainWarmText:find("JustLevelData.RelevelGuide", 1, true) ~= nil)
local logoutAt = mainWarmText:find('if event == "PLAYER_LOGOUT" then', 1, true)
local logoutBody = logoutAt and mainWarmText:sub(logoutAt, logoutAt + 400)
check("logout persists session views instead of wiping SavedVariables",
    logoutBody
    and logoutBody:find("persistGuideViews()", 1, true) ~= nil
    and logoutBody:find("forgetGuideViews()", 1, true) ~= nil
    and select(2, logoutBody:find("persistGuideViews()", 1, true))
        < select(2, logoutBody:find("forgetGuideViews()", 1, true))
    and logoutBody:find("sessionCache", 1, true) == nil)
end

local allRows = JustLevelGuides.Query("")
local guideRows = 0
for i = 1, #allRows do
    if allRows[i].kind == "guide" then
        guideRows = guideRows + 1
    end
end
local listedGuides = 0
for i = 1, #JustLevelGuides.LIST do
    local guide = JustLevelGuides.LIST[i]
    if not guide.class or JustLevelGuides.Matches(guide, nil) then
        listedGuides = listedGuides + 1
    end
end
check("empty search lists every guide", guideRows == listedGuides and allRows[1].kind == "header")

local bagRows = JustLevelGuides.Query("bag")
local foundSleeping = false
for i = 1, #bagRows do
    if bagRows[i].guide and bagRows[i].guide.id == "sleepingbag" then
        foundSleeping = true
    end
end
check("search finds the sleeping bag in Extra", foundSleeping and bagRows[1].kind == "header" and bagRows[1].text == "Extra")

local noneRows = JustLevelGuides.Query("zzzz")
check("search can miss", #noneRows == 0)

local function checkProfessionFolders()
    local function guidesUntilHeader(rows, header)
        local names = {}
        local started
        for i = 1, #rows do
            local row = rows[i]
            if not started then
                if row.kind == "header" and row.text == header then
                    started = row
                end
            elseif row.kind == "header" then
                break
            elseif row.kind == "guide" then
                names[#names + 1] = row.guide.name
            end
        end
        return names, started
    end

    local function hasName(list, name)
        for i = 1, #list do
            if list[i] == name then
                return true
            end
        end
        return false
    end

    local learned = {
        professions = {
            Alchemy = { name = "Alchemy", rank = 60, maxRank = 75, active = true },
            Cooking = { name = "Cooking", rank = 20, maxRank = 75, active = true },
            Mining = { name = "Mining", rank = 40, maxRank = 75, active = false },
            Enchanting = { name = "Enchanting", rank = 300, maxRank = 300, active = true },
        },
    }
    local tree = JustLevelGuides.Query("", learned)
    local activeNames, profHeader = guidesUntilHeader(tree, "Professions")
    local inactiveNames, inactiveHeader = guidesUntilHeader(tree, "Inactive")
    local completedNames = guidesUntilHeader(tree, "Completed")
    check("learned professions are listed by name", profHeader and profHeader.open and activeNames[1] == "Alchemy" and activeNames[2] == "Cooking" and #activeNames == 2)
    check("inactive starts closed", inactiveHeader and not inactiveHeader.open and inactiveHeader.depth == 1 and #inactiveNames == 0)
    check("a maxed profession is listed under Completed", hasName(completedNames, "Enchanting") and not hasName(activeNames, "Enchanting"))

    local opened = JustLevelGuides.Query("", learned, nil, { ["Professions/Inactive"] = true })
    local openedInactive = guidesUntilHeader(opened, "Inactive")
    check("inactive holds the other professions", openedInactive[1] == "Blacksmithing" and hasName(openedInactive, "Mining") and hasName(openedInactive, "First Aid") and not hasName(openedInactive, "Alchemy") and not hasName(openedInactive, "Cooking") and not hasName(openedInactive, "Enchanting") and #openedInactive == 9)

    local alchemyRow, miningRow, smithRow
    for i = 1, #opened do
        local row = opened[i]
        if row.guide and row.guide.name == "Alchemy" then
            alchemyRow = row
        elseif row.guide and row.guide.name == "Mining" then
            miningRow = row
        elseif row.guide and row.guide.name == "Blacksmithing" then
            smithRow = row
        end
    end
    check("profession rows use the profession name and rank", alchemyRow.guide.name == "Alchemy" and alchemyRow.depth == 1 and alchemyRow.blurb == "60 / 75" and miningRow.depth == 2 and miningRow.blurb == "40 / 75" and smithRow.blurb == "Learn it")

    local searched = JustLevelGuides.Query("inact", learned)
    local searchedNames, searchedHeader = guidesUntilHeader(searched, "Inactive")
    check("searching inactive opens that folder", searchedHeader and searchedHeader.open and hasName(searchedNames, "Blacksmithing") and not hasName(guidesUntilHeader(searched, "Professions"), "Alchemy"))

    local shut = JustLevelGuides.Query("", nil, nil, { Extra = false })
    local sawBag, sawExtra = false, false
    for i = 1, #shut do
        if shut[i].kind == "header" and shut[i].text == "Extra" and shut[i].open == false then
            sawExtra = true
        end
        if shut[i].guide and shut[i].guide.id == "sleepingbag" then
            sawBag = true
        end
    end
    check("a closed folder hides its guides", sawExtra and not sawBag)

    local maxedProf = {
        class = "WARRIOR",
        race = "Human",
        faction = "Alliance",
        professions = {
            Alchemy = { name = "Alchemy", rank = 300, maxRank = 300, active = true },
            Cooking = { name = "Cooking", rank = 200, maxRank = 225, active = true },
            Mining = { name = "Mining", rank = 300, maxRank = 300, active = false },
        },
    }
    local maxedTree = JustLevelGuides.Query("", maxedProf, {})
    local maxedActive = guidesUntilHeader(maxedTree, "Professions")
    local maxedDone = guidesUntilHeader(maxedTree, "Completed")
    check("a maxed profession leaves Professions", not hasName(maxedActive, "Alchemy") and hasName(maxedActive, "Cooking"))
    check("a maxed profession is under Completed", hasName(maxedDone, "Alchemy") and hasName(maxedDone, "Mining"))
    check("a finished profession card keeps Professions", JustLevelUI.GuideSection(JustLevelGuides.ById("prof-alchemy")) == "Professions")
    local alchemyDoneRow
    for i = 1, #maxedTree do
        if maxedTree[i].guide and maxedTree[i].guide.id == "prof-alchemy" then
            alchemyDoneRow = maxedTree[i]
            break
        end
    end
    check("a finished profession keeps its rank blurb", alchemyDoneRow and alchemyDoneRow.blurb == "300 / 300")
    local alchemySearch = JustLevelGuides.Query("alchemy", maxedProf, {})
    check("search finds a maxed profession under Completed",
        alchemySearch[1].text == "Completed" and alchemySearch[2].guide.id == "prof-alchemy")

    local profCount = 0
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession then
            profCount = profCount + 1
            if guide.name ~= guide.profession or guide.name:find("Active", 1, true) or guide.name:find("Inactive", 1, true) then
                profCount = -100
            end
        end
    end
    check("twelve professions and no active label", profCount == 12)

    local iconCount = 0
    local iconsOk = true
    local seenIcon = {}
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.profession then
            local icon = JustLevelProfessions.Icon(guide.profession)
            if guide.icon ~= icon or type(icon) ~= "string" or seenIcon[icon] then
                iconsOk = false
            else
                iconCount = iconCount + 1
                seenIcon[icon] = true
            end
        elseif guide.group ~= "Extra" and guide.group ~= "Attunements" and guide.group ~= "Keys" and guide.group ~= "Transmogs" and guide.group ~= "Legendary" and guide.id ~= "lockpicking" and guide.icon then
            iconsOk = false
        end
    end
    check("each profession guide carries its own icon", iconsOk and iconCount == 12)
    check("profession icons are the spellbook textures",
        JustLevelGuides.ById("prof-alchemy").icon == "Interface\\Icons\\Trade_Alchemy"
        and JustLevelGuides.ById("prof-first-aid").icon == "Interface\\Icons\\Spell_Holy_SealOfSacrifice"
        and JustLevelGuides.ById("prof-herbalism").icon == "Interface\\Icons\\Spell_Nature_NatureTouchGrow"
        and JustLevelGuides.ById("prof-skinning").icon == "Interface\\Icons\\INV_Misc_Pelt_Wolf_01"
        and JustLevelProfessions.Icon("Basket Weaving") == nil
        and JustLevelGuides.ById("dynamic").icon == nil)
    local scanned = JustLevelProfessions.Scan()
    check("skill scan is empty outside the game", #scanned == 0)
    check("a skill scan is reused until skills change", JustLevelProfessions.Scan() == scanned)
    JustLevelProfessions.Invalidate()
    check("dropping the skill cache reads them again", JustLevelProfessions.Scan() ~= scanned)
end
checkProfessionFolders()

do
    local expected = {
        sleepingbag = { icon = "Interface\\Icons\\INV_Misc_Bag_BigBagofEnchantments", item = 211527 },
        knapsack = { icon = "Interface\\Icons\\INV_Misc_Bag_19", item = 11324 },
        discs = { icon = "Interface\\Icons\\INV_Misc_Bag_17", item = 9587 },
        demon = { icon = "Interface\\Icons\\INV_Misc_Bag_13", item = 10959 },
        redbag = { icon = "Interface\\Icons\\INV_Misc_Bag_22", item = 226697 },
        post = { icon = "Interface\\Icons\\INV_Misc_Bag_18", item = 260307 },
        eluvitor = { icon = "Interface\\Icons\\trade_archaeology_engravedscimitarpommel", item = 284042 },
        ["coldflame-saber"] = { icon = "Interface\\Icons\\INV_Sword_05", item = 276631 },
        ["wits-edge"] = { icon = "Interface\\Icons\\INV_Sword_11", item = 276632 },
        ["linkens-sword"] = { icon = "Interface\\Icons\\INV_Sword_39", item = 11902 },
        ["magram-blade"] = { icon = "Interface\\Icons\\INV_Sword_07", item = 271796 },
    }
    local ok = true
    local count = 0
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.group == "Extra" then
            count = count + 1
            local want = expected[guide.id]
            if not want or guide.icon ~= want.icon or guide.item ~= want.item then
                ok = false
            end
        end
    end
    check("every Extra guide carries its reward item icon", ok and count == 11)
    check("Extra icons are the reward item textures",
        JustLevelGuides.ById("sleepingbag").icon == expected.sleepingbag.icon
        and JustLevelGuides.ById("knapsack").icon == expected.knapsack.icon
        and JustLevelGuides.ById("discs").icon == expected.discs.icon
        and JustLevelGuides.ById("demon").icon == expected.demon.icon
        and JustLevelGuides.ById("redbag").icon == expected.redbag.icon
        and JustLevelGuides.ById("post").icon == expected.post.icon
        and JustLevelGuides.ById("eluvitor").icon == expected.eluvitor.icon
        and JustLevelGuides.ById("coldflame-saber").icon == expected["coldflame-saber"].icon
        and JustLevelGuides.ById("wits-edge").icon == expected["wits-edge"].icon
        and JustLevelGuides.ById("linkens-sword").icon == expected["linkens-sword"].icon
        and JustLevelGuides.ById("magram-blade").icon == expected["magram-blade"].icon)
    check("Extra guides name the reward item for the icon tooltip",
        JustLevelGuides.ById("sleepingbag").item == 211527
        and JustLevelGuides.ById("knapsack").item == 11324
        and JustLevelGuides.ById("discs").item == 9587
        and JustLevelGuides.ById("demon").item == 10959
        and JustLevelGuides.ById("redbag").item == 226697
        and JustLevelGuides.ById("post").item == 260307
        and JustLevelGuides.ById("eluvitor").item == 284042
        and JustLevelGuides.ById("coldflame-saber").item == 276631
        and JustLevelGuides.ById("wits-edge").item == 276632
        and JustLevelGuides.ById("linkens-sword").item == 11902
        and JustLevelGuides.ById("magram-blade").item == 271796)
    check("an Extra tab keeps room beside its icon",
        JustLevelUI.TabWidth("Cozy Sleeping Bag", expected.sleepingbag.icon)
            == JustLevelUI.TabWidth("Cozy Sleeping Bag") + 18)
end

function classGuides(player, text)
    local rows = JustLevelGuides.Query(text, player)
    local list = {}
    for i = 1, #rows do
        if rows[i].kind == "guide" and rows[i].guide.class then
            list[#list + 1] = rows[i].guide
        end
    end
    return list
end

local hidden = classGuides(nil, "")
check("class chains stay hidden until a character is known", #hidden == 0)

human = { class = "WARRIOR", race = "Human", faction = "Alliance" }
orc = { class = "WARRIOR", race = "Orc", faction = "Horde" }
local warriorGuides = classGuides(human, "")
local foreign = false
for i = 1, #warriorGuides do
    if warriorGuides[i].class ~= "WARRIOR" then
        foreign = true
    end
end
check("a human warrior gets warrior chains", #warriorGuides > 0 and not foreign)
check("a mage does not get warrior chains", #classGuides({ class = "MAGE", race = "Human", faction = "Alliance" }, "bartleby") == 0)

do
    local function listed(player, id)
        local rows = JustLevelGuides.Query("", player)
        for i = 1, #rows do
            if rows[i].kind == "guide" and rows[i].guide and rows[i].guide.id == id then
                return true
            end
        end
        return false
    end
    local function hasQuest(steps, questId)
        for i = 1, #steps do
            if steps[i].questId == questId then
                return steps[i]
            end
        end
    end
    local rogueA = { class = "ROGUE", race = "Human", faction = "Alliance" }
    local rogueH = { class = "ROGUE", race = "Orc", faction = "Horde" }
    local mage = { class = "MAGE", race = "Human", faction = "Alliance" }
    local guide = JustLevelGuides.ById("lockpicking")
    local function listedSection(player, id)
        local rows = JustLevelGuides.Query("", player)
        local section
        for i = 1, #rows do
            local row = rows[i]
            if row.kind == "header" and (row.depth or 0) == 0 then
                section = row.text
            elseif row.kind == "guide" and row.guide and row.guide.id == id then
                return section
            end
        end
    end
    check("lockpicking is a rogue class guide",
        guide and guide.id == "lockpicking" and guide.group == "Rogue" and guide.class == "ROGUE" and guide.lockpick)
    check("a rogue sees Lockpicking", listed(rogueA, "lockpicking") and listed(rogueH, "lockpicking"))
    check("a mage does not see Lockpicking", not listed(mage, "lockpicking"))
    check("Lockpicking stays hidden until a character is known", not listed(nil, "lockpicking"))
    check("Lockpicking is listed with Rogue guides",
        listedSection(rogueA, "lockpicking") == "Rogue" and listedSection(rogueH, "lockpicking") == "Rogue"
        and JustLevelUI.GuideSection(guide) == "Rogue")
    check("Lockpicking is not listed under Extra",
        listedSection(rogueA, "lockpicking") ~= "Extra" and listedSection(rogueH, "lockpicking") ~= "Extra")

    local alliance = JustLevelGuides.ClassChain("lockpicking", rogueA, {}, {}, {})
    check("alliance lockpicking starts at the trainer, then SI:7",
        alliance[1] and alliance[1].questId == -63301 and alliance[1].map == 1453)
    check("human lockpicking takes SI:7 from Keryn Sylvius to Renzik",
        hasQuest(alliance, 2300) and hasQuest(alliance, 2300).map == 1429
        and not hasQuest(alliance, 2299) and not hasQuest(alliance, 2259))
    check("Redridge Rendezvous stays off until SI:7 is turned in",
        not hasQuest(alliance, 2281) and not hasQuest(alliance, 2282)
        and not hasQuest(alliance, 2298))
    local allianceMill = JustLevelGuides.ClassChain("lockpicking", rogueA, {
        [2300] = true, [2281] = true,
    }, { [2282] = true }, {})
    local mill = hasQuest(allianceMill, 2282)
    check("Alther's Mill is Lucius in Lakeshire and the lockbox at the mill",
        mill and mill.map == 1433 and hasQuest(allianceMill, -63310))
    local trained = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 40, lockpickingMax = 300 }
    local mid = JustLevelGuides.ClassChain("lockpicking", trained, {
        [-63301] = true, [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("skill 40 stays on the starter practice locks",
        mid[1] and mid[1].questId == -63310 and mid[1].map == 1433
        and not hasQuest(mid, -63321) and not hasQuest(mid, -63311) and not hasQuest(mid, -63313))
    local water = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 80, lockpickingMax = 300 }
    local wet = JustLevelGuides.ClassChain("lockpicking", water, {
        [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("skill 80 stays on the starter practice locks until 100",
        wet[1] and wet[1].questId == -63310 and wet[1].map == 1433
        and not hasQuest(wet, -63321) and not hasQuest(wet, -63311))
    local ready = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 100, lockpickingMax = 300 }
    local strand = JustLevelGuides.ClassChain("lockpicking", ready, {
        [2300] = true, [2281] = true, [2282] = true, [-63301] = true,
    }, {}, {})
    check("skill 100 goes to Zoram Strand",
        strand[1] and strand[1].questId == -63321 and strand[1].map == 1440
        and strand[1].detail == "Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150.")
    local almost = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 149, lockpickingMax = 150 }
    local shore = JustLevelGuides.ClassChain("lockpicking", almost, {
        [2300] = true, [2281] = true, [2282] = true, [-63301] = true,
    }, {}, {})
    check("skill 149 stays on Zoram Strand",
        shore[1] and shore[1].questId == -63321 and shore[1].map == 1440)
    local capped = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 150, lockpickingMax = 150 }
    local afterCap = JustLevelGuides.ClassChain("lockpicking", capped, {
        [2300] = true, [2281] = true, [2282] = true, [-63301] = true,
    }, {}, {})
    check("skill 150 leaves Zoram Strand for Angor Fortress",
        afterCap[1] and afterCap[1].questId == -63313 and afterCap[1].map == 1418
        and not hasQuest(afterCap, -63321))
    local onStrand = {
        class = "ROGUE", race = "Human", faction = "Alliance",
        lockpicking = 40, lockpickingMax = 300, zoramStrand = true,
    }
    local stay = JustLevelGuides.ClassChain("lockpicking", onStrand, {
        [-63301] = true, [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("a rogue already on Zoram Strand stays there instead of the starter locks",
        stay[1] and stay[1].questId == -63321 and stay[1].map == 1440
        and not hasQuest(stay, -63310) and not hasQuest(stay, -63311))
    local hordeStrand = {
        class = "ROGUE", race = "Orc", faction = "Horde",
        lockpicking = 40, lockpickingMax = 300, zoramStrand = true,
    }
    local hordeStay = JustLevelGuides.ClassChain("lockpicking", hordeStrand, {
        [-63302] = true, [2380] = true, [2379] = true, [2382] = true, [2381] = true,
    }, {}, {})
    check("a Horde rogue already on Zoram Strand skips the Ratchet strongboxes",
        hordeStay[1] and hordeStay[1].questId == -63321 and hordeStay[1].map == 1440
        and not hasQuest(hordeStay, -63320))
    local angor = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 160, lockpickingMax = 300 }
    local high = JustLevelGuides.ClassChain("lockpicking", angor, {
        [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("skill 160 goes to Angor Fortress",
        high[1] and high[1].questId == -63313 and high[1].map == 1418)
    local cap = { class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 230, lockpickingMax = 300 }
    local late = JustLevelGuides.ClassChain("lockpicking", cap, {
        [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("skill 230 goes to Searing Gorge or Tanaris",
        late[1] and late[1].questId == -63316 and (late[1].map == 1427 or late[1].map == 1446))

    local horde = JustLevelGuides.ClassChain("lockpicking", rogueH, {}, {}, {})
    check("horde lockpicking starts at Shenthul, then To Orgrimmar",
        horde[1] and horde[1].questId == -63302 and hasQuest(horde, 2380) and not hasQuest(horde, 2378))
    local plunder = JustLevelGuides.ClassChain("lockpicking", rogueH, {
        [2380] = true, [2379] = true, [2382] = true,
    }, { [2381] = true }, {})
    check("Plundering the Plunderers opens the Jewel of the Southsea",
        hasQuest(plunder, 2381) and hasQuest(plunder, -63320))
    local undead = { class = "ROGUE", race = "Scourge", faction = "Horde" }
    local undeadSteps = JustLevelGuides.ClassChain("lockpicking", undead, {}, {}, {})
    check("undead lockpicking uses Find the Shattered Hand and Tools of the Trade",
        hasQuest(undeadSteps, 2378) and hasQuest(undeadSteps, 1998) and not hasQuest(undeadSteps, 2380))
    check("Tools of the Trade stays off until Fenwick Thatros is turned in",
        not hasQuest(undeadSteps, 1999) and hasQuest(undeadSteps, 1998))
    check("a finished lockpicking skill leaves the guide",
        JustLevelGuides.IsFinished(guide, {
            class = "ROGUE", race = "Human", faction = "Alliance", lockpicking = 300,
        }, { [2300] = true, [2281] = true, [2282] = true }))
    check("slash finds lockpicking", JustLevelGuides.Find("lockpicking").id == "lockpicking")

    local previousSkill = C_SkillInfo
    local previousClass = UnitClass
    local previousRace = UnitRace
    local previousFaction = UnitFactionGroup
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 96, maxRank = 100, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    UnitClass = function()
        return "Rogue", "ROGUE"
    end
    UnitRace = function()
        return "Human", "Human"
    end
    UnitFactionGroup = function()
        return "Alliance"
    end
    local live = JustLevelGuides.Player()
    check("a rogue's Lockpicking skill is read from the skill line",
        live.lockpicking == 96 and live.lockpickingMax == 100)
    local liveSteps = JustLevelGuides.ClassChain("lockpicking", live, {
        [-63301] = true, [2300] = true, [2281] = true, [2282] = true,
    }, {}, {})
    check("skill 96 stays on the starter locks and leaves the trainer",
        liveSteps[1] and liveSteps[1].questId == -63310 and liveSteps[1].map == 1433
        and not hasQuest(liveSteps, -63301) and not hasQuest(liveSteps, -63321)
        and not hasQuest(liveSteps, -63312))
    local previousSub = GetSubZoneText
    GetSubZoneText = function()
        return "The Zoram Strand"
    end
    local ashore = JustLevelGuides.Player()
    check("the Zoram Strand subzone is read for the lockpicking route", ashore.zoramStrand == true)
    GetSubZoneText = previousSub
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == JustLevelGuides.LOCKPICKING_SKILL_ID then
                return { skillID = id, name = "Lockpicking", rank = 91, maxRank = 100, modifier = 5, tempPoints = 0 }
            end
        end,
    }
    local boosted = JustLevelGuides.Player()
    check("Lockpicking bonuses count toward the skill the locks use", boosted.lockpicking == 96)
    check("a learned skill banner is current over max", JustLevelGuides.SkillRankText(96, 150) == "96 / 150")
    check("a missing skill banner says not learned", JustLevelGuides.SkillRankText(nil, nil) == "Not learned"
        and JustLevelGuides.SkillRankText(0, 0) == "Not learned")
    check("a learned skill of zero still shows the max", JustLevelGuides.SkillRankText(0, 75) == "0 / 75")
    check("the lockpicking banner uses the bonus skill",
        JustLevelGuides.SkillRankText(boosted.lockpicking, boosted.lockpickingMax) == "96 / 100")
    local previousFlag = IsQuestFlaggedCompleted
    local previousQuestLog = C_QuestLog
    IsQuestFlaggedCompleted = function(id)
        return id == -63310 or id == -63301
    end
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id)
            return id == -63310 or id == -63301
        end,
    }
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    check("a lockpicking band id is not treated as a finished quest",
        JustLevelGuides.QuestCompleted(-63310) == false and JustLevelGuides.QuestCompleted(-63301) == false)
    IsQuestFlaggedCompleted = previousFlag
    C_QuestLog = previousQuestLog
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    GetSubZoneText = function()
        error("subzone unavailable")
    end
    local okSecret, secretPlayer = pcall(JustLevelGuides.Player)
    check("a failed subzone read still returns the lockpicking player",
        okSecret and type(secretPlayer) == "table" and secretPlayer.lockpicking == 96)
    GetSubZoneText = previousSub
    C_SkillInfo = previousSkill
    UnitClass = previousClass
    UnitRace = previousRace
    UnitFactionGroup = previousFaction
end
