-- Named guides the leveling pane can switch to.
-- Places are uiMapID and 0-1 coordinates, the same shape the pathing addons expect.
-- Extra guides live in Extra/. Profession guides live in Professions/.
-- Attune guides live in Attunements/. Instance key guides live in Keys/.
-- Reputation guides live in Reputations/. Transmog guides live in Transmogs/.
-- Legendary guides live in Legendary/. Class extras live in Class/.
-- Extra holds toys, bag chains of 14 slots or more, and ClassChain extras
-- such as Eluvi'tor, Coldflame Saber, Wit's Edge, and Linken's Sword of
-- Mastery. Lockpicking sits with the Rogue class guides.
-- Extra, Keys, and Onyxia each carry the reward item's icon and item id. The list
-- and the tab draw the icon; hovering it shows the item tooltip.
-- Professions lists the ones this character has. A profession at 300 sits in Completed.
-- The rest sit in Inactive.

JustLevelGuides = JustLevelGuides or {}

JustLevelGuides.DYNAMIC = "dynamic"
JustLevelGuides.TURNIN = "turnin"
JustLevelGuides.SLEEPING_BAG = "sleepingbag"
JustLevelGuides.KNAPSACK = "knapsack"
JustLevelGuides.DISCS = "discs"
JustLevelGuides.DEMON = "demon"
JustLevelGuides.RED_BAG = "redbag"
JustLevelGuides.POST = "post"
-- Closed until the player opens it. The professions they have stay in Professions.
JustLevelGuides.INACTIVE_FOLDER = "Professions/Inactive"

-- Filled by the files in Dungeons/. Each record is one instance.
JustLevelGuides.DUNGEON_LIST = {}
JustLevelGuides.BY_DUNGEON = {}

JustLevelGuides.LIST = {
    {
        id = "dynamic",
        name = "Leveling",
        blurb = "Shortest route that still finishes every objective",
        group = "Leveling",
    },
    {
        id = "turnin",
        name = "Quest Turn In",
        blurb = "Quests ready to hand in, nearest turn-in first",
        group = "Leveling",
        aliases = { "turnin", "turn in", "quest turn in" },
    },
}

function JustLevelGuides.ProfessionId(name)
    return "prof-" .. string.lower(name or ""):gsub("%s+", "-")
end

function JustLevelGuides.DefineProfession(name)
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = {
        id = JustLevelGuides.ProfessionId(name),
        name = name,
        blurb = "Closest trainer or book",
        group = "Professions",
        profession = name,
        icon = JustLevelProfessions.Icon(name),
    }
end

-- Shown when the character has not reached the chain yet. The files in Extra/ use it.
function JustLevelGuides.LevelNote(need)
    return function(_, level)
        if level < need then
            return "The chain starts at level " .. need .. "."
        end
    end
end

-- Filled by the files in Extra/. Quest ids each named guide checks for completion.
JustLevelGuides.QUESTS = {}

function JustLevelGuides.DefineExtra(guide)
    if type(guide) ~= "table" or type(guide.id) ~= "string" or guide.id == "" then
        error("JustLevel extra guide is missing an id")
    end
    local ids = guide.quests
    guide.quests = nil
    guide.group = "Extra"
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = guide
    if type(ids) == "table" then
        JustLevelGuides.QUESTS[guide.id] = ids
    end
end

-- Builds the step function for a linear chain in Extra/.
-- Each spec is { key, questId, title, detail, kind, where, level, xp } with an optional gate.
-- got = id drops the step once id is done or logged. done = id drops it once id is done.
-- side = "Horde" or "Alliance" keeps it for one faction only.
-- finish is the quest that ends the chain, or a table of them by side.
function JustLevelGuides.Chain(guide, finish, specs)
    return function(faction, done, logged)
        local side = JustLevelGuides.SideOf(faction)
        done = done or {}
        logged = logged or {}
        if done[type(finish) == "table" and finish[side] or finish] then
            return {}
        end
        local steps = {}
        for i = 1, #specs do
            local s = specs[i]
            local skip = (s.side and s.side ~= side)
                or (s.got and (done[s.got] or logged[s.got]))
                or (s.done and done[s.done])
            if not skip then
                steps[#steps + 1] = JustLevelGuides.Place(guide, s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8])
            end
        end
        return steps
    end
end

local function copyPlace(place)
    return { map = place.map, x = place.x, y = place.y, where = place.where }
end

-- A class card that was folded into the chain it requires keeps its old id here.
function JustLevelGuides.Canonical(id)
    if type(id) ~= "string" then
        return id
    end
    local alias = JustLevelGuides.CLASS_ALIAS
    local nextId = type(alias) == "table" and alias[id] or nil
    if type(nextId) == "string" then
        return nextId
    end
    return id
end

-- Step bar sits on every open guide except Leveling, Quest Turn In, and the
-- profession guides. Lockpicking is a rogue class guide, so it keeps the bar.
function JustLevelGuides.ShowsStepBar(id)
    if type(id) ~= "string" or id == "" or id == JustLevelGuides.DYNAMIC or id == JustLevelGuides.TURNIN then
        return false
    end
    id = JustLevelGuides.Canonical(id)
    if id == JustLevelGuides.DYNAMIC or id == JustLevelGuides.TURNIN then
        return false
    end
    local guide = JustLevelGuides.ById(id)
    if type(guide) ~= "table" or guide.id ~= id then
        return false
    end
    if guide.profession or guide.group == "Professions" then
        return false
    end
    return true
end

-- Turn-in XP shade sits on the Blizzard experience bar for class, dungeon,
-- Extra, and Quest Turn In guides. Leveling, professions, and the other
-- folders stay off.
function JustLevelGuides.ShowsTurnInShade(id)
    if type(id) ~= "string" or id == "" or id == JustLevelGuides.DYNAMIC then
        return false
    end
    id = JustLevelGuides.Canonical(id)
    if id == JustLevelGuides.DYNAMIC then
        return false
    end
    if id == JustLevelGuides.TURNIN then
        return true
    end
    local guide = JustLevelGuides.ById(id)
    if type(guide) ~= "table" or guide.id ~= id then
        return false
    end
    if guide.dungeon or guide.group == "Extra" then
        return true
    end
    if guide.class or guide.classes or guide.lockpick then
        return true
    end
    return false
end

function JustLevelGuides.ById(id)
    id = JustLevelGuides.Canonical(id)
    for i = 1, #JustLevelGuides.LIST do
        if JustLevelGuides.LIST[i].id == id then
            return JustLevelGuides.LIST[i]
        end
    end
    local classGuides = JustLevelGuides.CLASS
    if classGuides then
        for i = 1, #classGuides do
            if classGuides[i].id == id then
                return classGuides[i]
            end
        end
    end
    return JustLevelGuides.LIST[1]
end

-- Texture for a spell or item a class chain hands out. The live client wins
-- when the icon is cached; the stored path covers the first paint.
function JustLevelGuides.RewardTexture(reward)
    if type(reward) ~= "table" or type(reward.id) ~= "number" or reward.id <= 0 then
        return nil
    end
    local texture
    if reward.kind == "spell" then
        if GetSpellTexture then
            local ok, tex = pcall(GetSpellTexture, reward.id)
            if ok then
                texture = tex
            end
        end
        if (type(texture) ~= "string" or texture == "") and C_Spell and C_Spell.GetSpellTexture then
            local ok, tex = pcall(C_Spell.GetSpellTexture, reward.id)
            if ok then
                texture = tex
            end
        end
    elseif reward.kind == "item" then
        if GetItemIcon then
            texture = GetItemIcon(reward.id)
        elseif C_Item and C_Item.GetItemIconByID then
            texture = C_Item.GetItemIconByID(reward.id)
        end
    end
    if type(texture) == "string" and texture ~= "" then
        return texture
    end
    if type(reward.icon) == "string" and reward.icon ~= "" then
        return reward.icon
    end
    return nil
end

function JustLevelGuides.Note(id, faction, playerLevel, done, logged, count)
    local guide = JustLevelGuides.ById(id)
    if count == 0 then
        return guide.doneNote
    end
    if not guide.early then
        return nil
    end
    local anchors = guide.anchor
    if anchors then
        for i = 1, #anchors do
            local questId = anchors[i]
            if done[questId] or logged[questId] then
                return nil
            end
        end
    end
    return guide.early(faction, playerLevel)
end

local function knownId(id)
    if type(id) ~= "string" then
        return nil
    end
    local guide = JustLevelGuides.ById(id)
    if guide.id == id then
        return id
    end
    return nil
end

-- tabs nil means this character has never saved a tab list, so open the
-- current guide. An empty list means they closed every tab.
function JustLevelGuides.NormalizeTabs(tabs, active)
    if type(tabs) ~= "table" then
        local id = knownId(active) or JustLevelGuides.DYNAMIC
        return { id }, id
    end
    local seen = {}
    local out = {}
    for i = 1, #tabs do
        local id = knownId(tabs[i])
        if id and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    if #out == 0 then
        return {}, nil
    end
    if not seen[active] then
        active = out[1]
    end
    return out, active
end

-- "Dungeon quests" used to be its own guide. A saved copy becomes the pickup
-- setting, and that tab becomes Leveling.
function JustLevelGuides.MigrateSaved(db)
    if type(db) ~= "table" then
        return
    end
    local had = db.guide == "dungeon"
    if type(db.tabs) == "table" then
        local kept = {}
        local seen = {}
        local changed = false
        for i = 1, #db.tabs do
            local id = db.tabs[i]
            if id == "dungeon" then
                had = true
                changed = true
                id = JustLevelGuides.DYNAMIC
            end
            if type(id) == "string" and id ~= "" and not seen[id] then
                seen[id] = true
                kept[#kept + 1] = id
            end
        end
        if changed then
            db.tabs = kept
        end
    end
    if not had then
        return
    end
    db.dungeonPickups = true
    if db.guide ~= "dungeon" then
        return
    end
    db.guide = JustLevelGuides.DYNAMIC
    local tabs = db.tabs
    if type(tabs) ~= "table" then
        return
    end
    for i = 1, #tabs do
        if tabs[i] == JustLevelGuides.DYNAMIC then
            return
        end
    end
    table.insert(tabs, 1, JustLevelGuides.DYNAMIC)
end

-- Open tabs belong to one character. The account list from older versions is
-- lifted off once and kept by the first character who logs in.
local activeCharacter

local function copyList(list)
    if type(list) ~= "table" then
        return nil
    end
    local out = {}
    for i = 1, #list do
        out[i] = list[i]
    end
    return out
end

-- Same identity the flight cache uses, so one character keeps one saved list.
local function characterKey()
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, "player")
        if ok and type(guid) == "string" and guid ~= "" then
            return guid
        end
    end
    if not UnitName then
        return nil
    end
    local name = UnitName("player")
    if type(name) ~= "string" or name == "" then
        return nil
    end
    local realm = (GetRealmName and GetRealmName()) or ""
    return name .. "-" .. realm
end

-- Take the shared tabs off the account fields once. A later character's list
-- must not be read as that old shared list.
local function detachAccountGuides(db)
    if db.characterGuides then
        return
    end
    db.characterGuides = true
    if not db.guidesClaimed then
        db.legacyGuideTabs = copyList(db.tabs)
        db.legacyGuide = db.guide
    end
    db.tabs = nil
    db.guide = nil
end

local function bindCharacter(db, key)
    if type(db.characters) ~= "table" then
        db.characters = {}
    end
    local record = db.characters[key]
    if type(record) ~= "table" then
        record = {}
        if not db.guidesClaimed then
            record.tabs = copyList(db.legacyGuideTabs)
            record.guide = db.legacyGuide
            db.guidesClaimed = true
            db.legacyGuideTabs = nil
            db.legacyGuide = nil
        end
        db.characters[key] = record
    end
    db.tabs = copyList(record.tabs)
    db.guide = record.guide
    activeCharacter = key
end

-- Writes the open tabs and the selected guide back to that character.
function JustLevelGuides.StoreCharacter(db, key)
    if type(db) ~= "table" then
        return false
    end
    if type(key) ~= "string" or key == "" then
        key = activeCharacter
    end
    if type(key) ~= "string" or key == "" then
        key = characterKey()
    end
    if type(key) ~= "string" or key == "" then
        return false
    end
    if type(db.characters) ~= "table" then
        db.characters = {}
    end
    local record = db.characters[key]
    if type(record) ~= "table" then
        record = {}
        db.characters[key] = record
    end
    record.tabs = copyList(db.tabs)
    record.guide = db.guide
    activeCharacter = key
    return true
end

-- Puts this character's open guides on db.tabs and db.guide.
-- A character who has never saved a list starts on Leveling.
-- The account-wide list from older versions is kept by the first character
-- who logs in, then dropped, so the rest of the account does not inherit it.
-- When the character is not known yet, the pane shows Leveling and that list waits.
-- key nil asks who is logged in. Returns false when nobody is.
function JustLevelGuides.UseCharacterGuides(db, key)
    if type(db) ~= "table" then
        return false
    end
    JustLevelGuides.MigrateSaved(db)
    detachAccountGuides(db)
    if key == nil then
        key = characterKey()
    end
    if type(key) ~= "string" or key == "" then
        activeCharacter = nil
        local tabs, active = JustLevelGuides.NormalizeTabs(nil, nil)
        db.tabs = tabs
        db.guide = active
        return false
    end
    bindCharacter(db, key)
    JustLevelGuides.MigrateSaved(db)
    local tabs, active = JustLevelGuides.NormalizeTabs(db.tabs, db.guide)
    db.tabs = tabs
    db.guide = active
    JustLevelGuides.StoreCharacter(db, key)
    return true
end

-- The skip set saved for the character UseCharacterGuides just bound.
-- Nil when that character is not known yet.
-- The returned table is the saved one. Writing it is what persists.
function JustLevelGuides.CharacterSkip(db)
    if type(db) ~= "table" or type(activeCharacter) ~= "string" or activeCharacter == "" then
        return nil
    end
    local characters = db.characters
    local record = type(characters) == "table" and characters[activeCharacter]
    if type(record) ~= "table" then
        return nil
    end
    if type(record.skip) ~= "table" then
        record.skip = {}
    end
    return JustLevelFilter.NormalizeSkip(record.skip)
end

-- Last-session guide presentation for a warm load. Kept on the same
-- character record as tabs and skips, never account-wide.
-- SavedVariables can only store plain values; strip anything else.
local SESSION_COPY_DEPTH = 6
local SESSION_MAX_STEPS = 80

local function characterRecord(db)
    if type(db) ~= "table" or type(activeCharacter) ~= "string" or activeCharacter == "" then
        return nil
    end
    local characters = db.characters
    local record = type(characters) == "table" and characters[activeCharacter]
    if type(record) ~= "table" then
        return nil
    end
    return record
end

-- Capital-city quests this character chose to see again. The returned table
-- is the saved one.
function JustLevelGuides.CharacterShownCapital(db)
    local record = characterRecord(db)
    if not record then
        return nil
    end
    if type(record.shownCapital) ~= "table" then
        record.shownCapital = {}
    end
    return record.shownCapital
end

-- Which quest and title a saved skip key belonged to.
function JustLevelGuides.CharacterSkipNotes(db)
    local record = characterRecord(db)
    if not record then
        return nil
    end
    if type(record.skipNotes) ~= "table" then
        record.skipNotes = {}
    end
    return record.skipNotes
end

local function copyPlain(value, depth)
    local valueType = type(value)
    if valueType == "string" or valueType == "number" or valueType == "boolean" then
        return value
    end
    if valueType ~= "table" then
        return nil
    end
    depth = depth or SESSION_COPY_DEPTH
    if depth < 1 then
        return nil
    end
    local out = {}
    for key, child in pairs(value) do
        local keyType = type(key)
        if keyType == "string" or keyType == "number" then
            local copied = copyPlain(child, depth - 1)
            if copied ~= nil then
                out[key] = copied
            end
        end
    end
    return out
end

local function copySessionSteps(steps)
    if type(steps) ~= "table" then
        return nil
    end
    local out = {}
    local limit = math.min(#steps, SESSION_MAX_STEPS)
    for i = 1, limit do
        local step = copyPlain(steps[i], SESSION_COPY_DEPTH)
        if type(step) == "table" then
            out[#out + 1] = step
        end
    end
    if not out[1] then
        return nil
    end
    return out
end

local function copySessionMeta(meta, guideId)
    if type(meta) ~= "table" then
        return nil
    end
    local saved = copyPlain(meta, SESSION_COPY_DEPTH)
    if type(saved) ~= "table" then
        return nil
    end
    saved.guide = guideId
    -- Store the presentation, not in-flight score flags.
    saved.routing = nil
    saved.scanning = nil
    saved.scanNote = nil
    saved.waiting = nil
    return saved
end

-- Drop a character's warm-load cache. Used on version mismatch or bad shape.
function JustLevelGuides.ClearSessionCache(db)
    local record = characterRecord(db)
    if not record then
        return false
    end
    record.sessionCache = nil
    return true
end

-- Write one guide's last shown steps onto this character. version is the
-- TOC Version string; a mismatch on the next login drops the cache.
function JustLevelGuides.StoreSessionView(db, guideId, steps, meta, version)
    local record = characterRecord(db)
    if not record then
        return false
    end
    if type(guideId) ~= "string" or guideId == "" then
        return false
    end
    if type(version) ~= "string" or version == "" then
        return false
    end
    local savedSteps = copySessionSteps(steps)
    local savedMeta = copySessionMeta(meta, guideId)
    if not savedSteps or not savedMeta then
        return false
    end
    local cache = record.sessionCache
    if type(cache) ~= "table" or cache.version ~= version or type(cache.views) ~= "table" then
        cache = { version = version, views = {} }
        record.sessionCache = cache
    end
    cache.views[guideId] = {
        steps = savedSteps,
        meta = savedMeta,
    }
    return true
end

-- Replace this character's warm-load views with the in-memory guideView map.
-- Missing or empty entries are skipped; a clean write still stamps version.
function JustLevelGuides.StoreSessionViews(db, views, version)
    local record = characterRecord(db)
    if not record then
        return false
    end
    if type(version) ~= "string" or version == "" then
        return false
    end
    local nextViews = {}
    if type(views) == "table" then
        for guideId, saved in pairs(views) do
            if type(guideId) == "string" and guideId ~= "" and type(saved) == "table" then
                local savedSteps = copySessionSteps(saved.steps)
                local savedMeta = copySessionMeta(saved.meta, guideId)
                if savedSteps and savedMeta then
                    nextViews[guideId] = {
                        steps = savedSteps,
                        meta = savedMeta,
                    }
                end
            end
        end
    end
    if not next(nextViews) then
        record.sessionCache = nil
        return true
    end
    record.sessionCache = {
        version = version,
        views = nextViews,
    }
    return true
end

-- Load this character's warm-load views when version matches and the shape
-- is still usable. Returns a fresh guideView map, or empty on invalidate.
function JustLevelGuides.RestoreSessionViews(db, version)
    local record = characterRecord(db)
    if not record then
        return {}
    end
    local cache = record.sessionCache
    if type(cache) ~= "table" then
        return {}
    end
    if type(version) ~= "string" or version == "" or cache.version ~= version then
        record.sessionCache = nil
        return {}
    end
    if type(cache.views) ~= "table" then
        record.sessionCache = nil
        return {}
    end
    local out = {}
    for guideId, saved in pairs(cache.views) do
        if type(guideId) == "string" and guideId ~= "" and type(saved) == "table" then
            -- Reject before copySessionMeta rewrites guide to the map key.
            local rawGuide = type(saved.meta) == "table" and saved.meta.guide or nil
            if rawGuide == guideId then
                local savedSteps = copySessionSteps(saved.steps)
                local savedMeta = copySessionMeta(saved.meta, guideId)
                if savedSteps and savedMeta then
                    out[guideId] = {
                        steps = savedSteps,
                        meta = savedMeta,
                    }
                end
            end
        end
    end
    if not next(out) then
        record.sessionCache = nil
        return {}
    end
    -- Rewrite cleaned views so junk does not grow across sessions.
    record.sessionCache = {
        version = version,
        views = out,
    }
    return out
end

local function contains(haystack, needle)
    if needle == "" then
        return true
    end
    if type(haystack) ~= "string" or haystack == "" then
        return false
    end
    return string.find(string.lower(haystack), needle, 1, true) ~= nil
end

-- The class a chain is written for. `class` is one token; `classes` is a list.
-- Nil race or faction means every one of that class. A `classes` list still
-- shows with no character yet (same as faction-split attunes); a single `class`
-- card stays hidden until the character is known.
function JustLevelGuides.Matches(guide, player)
    if not guide or (not guide.class and not guide.classes) then
        return true
    end
    if guide.classes then
        if type(player) ~= "table" or type(player.class) ~= "string" then
            return true
        end
        local ok = false
        for i = 1, #guide.classes do
            if guide.classes[i] == player.class then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    else
        if type(player) ~= "table" or type(player.class) ~= "string" then
            return false
        end
        if player.class ~= guide.class then
            return false
        end
    end
    if guide.faction and player.faction ~= guide.faction then
        return false
    end
    if guide.races then
        local race = player.race
        if race == "Undead" then
            race = "Scourge"
        end
        local ok = false
        for i = 1, #guide.races do
            if guide.races[i] == race then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    end
    return true
end

-- Quest ids that belong to a class chain. Built from CLASS the first time a
-- dungeon guide asks, so a paladin step stays off a warrior's monastery list.
local function classQuestOwners()
    local owners = JustLevelGuides.CLASS_QUEST
    if type(owners) == "table" then
        return owners
    end
    owners = {}
    local classGuides = JustLevelGuides.CLASS
    if type(classGuides) == "table" then
        for i = 1, #classGuides do
            local guide = classGuides[i]
            local quests = guide and guide.quests
            if type(quests) == "table" then
                for q = 1, #quests do
                    local quest = quests[q]
                    local ids = (type(quest) == "table" and type(quest.ids) == "table" and quest.ids[1]) and quest.ids or { quest and quest.id }
                    for n = 1, #ids do
                        local questId = tonumber(ids[n])
                        if questId and questId > 0 then
                            local row = owners[questId]
                            if not row then
                                row = {}
                                owners[questId] = row
                            end
                            if type(guide.class) == "string" then
                                row[guide.class] = true
                            end
                            if type(guide.classes) == "table" then
                                for c = 1, #guide.classes do
                                    if type(guide.classes[c]) == "string" then
                                        row[guide.classes[c]] = true
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    JustLevelGuides.CLASS_QUEST = owners
    return owners
end

-- A class-chain quest shows on a dungeon guide only for that class. Quests
-- that are not on a class chain stay visible. An unknown class leaves them
-- listed, the same way an unknown race leaves a faction quest listed.
function JustLevelGuides.QuestFitsClass(questId, class)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return true
    end
    local owners = classQuestOwners()[questId]
    if not owners then
        return true
    end
    if type(class) ~= "string" or class == "" then
        local player = JustLevelGuides.Player and JustLevelGuides.Player()
        class = player and player.class
    end
    if type(class) ~= "string" or class == "" then
        return true
    end
    return owners[class] == true
end

-- A saved false stays shut. Inactive starts shut. A search opens every folder
-- that has a match so the hit is not hidden inside it.
function JustLevelGuides.FolderOpen(path, folders, searching)
    if searching then
        return true
    end
    if type(folders) == "table" and folders[path] ~= nil then
        return not not folders[path]
    end
    return path ~= JustLevelGuides.INACTIVE_FOLDER
end

-- No profession map means the skills have not been read, so every profession
-- stays in the Professions folder. A missing skill, or one marked inactive, goes below.
local function professionIsActive(guide, player)
    if not guide.profession then
        return true
    end
    local known = type(player) == "table" and player.professions
    if type(known) ~= "table" then
        return true
    end
    local skill = known[guide.profession]
    if type(skill) ~= "table" then
        return false
    end
    return skill.active ~= false
end

local function wantsInactive(needle)
    return #needle >= 4 and string.find("inactive", needle, 1, true) == 1
end

local function professionBlurb(guide, player)
    local known = type(player) == "table" and player.professions
    if type(known) ~= "table" then
        return nil
    end
    local skill = known[guide.profession]
    if type(skill) ~= "table" then
        return "Learn it"
    end
    local rank = tonumber(skill.rank) or 0
    local maxRank = tonumber(skill.maxRank) or 0
    return rank .. " / " .. maxRank
end

local function considerGuide(guide, needle, seen, order, buckets, player, done)
    if (guide.attune or guide.key or guide.reputation) and guide.faction and type(player) == "table" and player.faction and player.faction ~= guide.faction then
        return
    end
    if (guide.class or guide.classes) and not JustLevelGuides.Matches(guide, player) then
        return
    end
    local group = guide.group or "Guides"
    if JustLevelGuides.IsFinished(guide, player, done) then
        group = "Completed"
    end
    local matched = contains(guide.name or "", needle)
        or contains(guide.blurb or "", needle)
        or contains(guide.search or "", needle)
        or contains(group, needle)
        or contains(guide.folder or "", needle)
    if not matched and guide.profession and wantsInactive(needle) and not professionIsActive(guide, player) then
        matched = true
    end
    if not matched then
        local aliases = guide.aliases
        if type(aliases) == "table" then
            for j = 1, #aliases do
                if contains(aliases[j], needle) then
                    matched = true
                    break
                end
            end
        end
    end
    if matched then
        if not seen[group] then
            seen[group] = true
            order[#order + 1] = group
            buckets[group] = {}
        end
        local bucket = buckets[group]
        bucket[#bucket + 1] = guide
    end
end

-- Quest-log reads are remembered until the log changes or the API function is
-- replaced. Opening the guide list asks about every chain, and switching guides
-- used to ask again on every click.
-- `notedCompleted` survives ForgetQuestCache: QUEST_TURNED_IN can land before
-- IsQuestFlaggedCompleted flips, and invalidateGuideData clears the soft cache.
local completedCache
local completedFn
local completedGlobal
local notedCompleted
local questCacheStamp = 0

function JustLevelGuides.ForgetQuestCache()
    completedCache = nil
    completedFn = nil
    completedGlobal = nil
    questCacheStamp = questCacheStamp + 1
end

function JustLevelGuides.QuestCacheStamp()
    return questCacheStamp
end

-- Remember a turn-in for this session so Build/prune do not resurrect it while
-- the client flag catches up. ForgetQuestCache does not clear these.
function JustLevelGuides.NoteQuestCompleted(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return false
    end
    if not notedCompleted then
        notedCompleted = {}
    end
    if notedCompleted[questId] then
        return false
    end
    notedCompleted[questId] = true
    if not completedCache then
        completedCache = {}
    end
    completedCache[questId] = true
    questCacheStamp = questCacheStamp + 1
    return true
end

local function askCompleted(fn, questId)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, result = pcall(fn, questId)
    if not ok then
        return nil
    end
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, result)
        if not allowed or not readable then
            return nil
        end
    end
    local truthy, done = pcall(function()
        return result and true or false
    end)
    if not truthy then
        return nil
    end
    return done
end

-- True when the quest log has this quest turned in.
function JustLevelGuides.QuestCompleted(questId)
    if type(questId) ~= "number" or questId <= 0 then
        -- Lockpicking bands and similar guide rows use negative ids. Those are
        -- not real quests, and a completed flag on them would hide the list.
        return false
    end
    if notedCompleted and notedCompleted[questId] then
        return true
    end
    local fn = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or nil
    local globalFn = IsQuestFlaggedCompleted
    if completedFn ~= fn or completedGlobal ~= globalFn then
        completedCache = nil
        completedFn = fn
        completedGlobal = globalFn
    end
    if completedCache and completedCache[questId] ~= nil then
        return completedCache[questId]
    end
    local result = askCompleted(fn, questId)
    if result == nil then
        result = askCompleted(globalFn, questId)
    end
    if result == nil then
        return false
    end
    if not completedCache then
        completedCache = {}
    end
    completedCache[questId] = result
    return result
end

-- The level band under Dungeons, such as "1-19". Nil for every other group.
local function dungeonBand(name)
    return string.match(name or "", "^Dungeons (%d+%-%d+)$")
end

-- Leveling, then each dungeon band. Everything else keeps the order it first
-- appears. Completed is always last.
local function groupRank(name)
    if name == "Leveling" then
        return 0
    end
    if name == "Dungeons" then
        return 1
    end
    local band = dungeonBand(name)
    if band then
        return tonumber(band:match("^(%d+)")) + 1
    end
    if name == "Extra" then
        return 80
    end
    if name == "Professions" then
        return 90
    end
    if name == "Keys" then
        return 94
    end
    if name == "Attunements" then
        return 95
    end
    if name == "Reputations" then
        return 96
    end
    if name == "Transmogs" then
        return 97
    end
    if name == "Legendary" then
        return 98
    end
    if name == "Completed" then
        return 1000
    end
    return 100
end

local function orderedGroups(order)
    local ranked = {}
    for i = 1, #order do
        ranked[i] = { name = order[i], rank = groupRank(order[i]), index = i }
    end
    table.sort(ranked, function(a, b)
        if a.rank ~= b.rank then
            return a.rank < b.rank
        end
        return a.index < b.index
    end)
    local names = {}
    for i = 1, #ranked do
        names[i] = ranked[i].name
    end
    return names
end

local function addFolder(rows, text, depth, path, folders, searching)
    local open = JustLevelGuides.FolderOpen(path, folders, searching)
    rows[#rows + 1] = { kind = "header", text = text, depth = depth, path = path, open = open }
    return open
end

local function addProfession(rows, guide, depth, player)
    local row = { kind = "guide", guide = guide, depth = depth }
    local blurb = professionBlurb(guide, player)
    if blurb then
        row.blurb = blurb
    end
    rows[#rows + 1] = row
end

local function addGuides(rows, bucket, depth)
    for j = 1, #bucket do
        rows[#rows + 1] = { kind = "guide", guide = bucket[j], depth = depth }
    end
end

-- A guide that names a folder is listed there, under its section.
-- Folders sit above the remaining cards. Tier folders sort lowest first
-- (Tier 0.5 before Tier 1.5); other folder names sort alphabetically.
-- Guides without a folder keep the order they already have in the bucket.
local function folderSortKey(name)
    local tier = tonumber(string.match(name or "", "^Tier%s+([%d%.]+)"))
    if tier then
        return 0, tier, name
    end
    return 1, 0, name or ""
end

local function addSectionGuides(rows, bucket, depth, parentPath, folders, searching)
    local grouped = {}
    local folderNames = {}
    for j = 1, #bucket do
        local folder = bucket[j].folder
        if type(folder) == "string" and folder ~= "" then
            local list = grouped[folder]
            if not list then
                list = {}
                grouped[folder] = list
                folderNames[#folderNames + 1] = folder
            end
            list[#list + 1] = bucket[j]
        end
    end
    table.sort(folderNames, function(a, b)
        local ak, an, as = folderSortKey(a)
        local bk, bn, bs = folderSortKey(b)
        if ak ~= bk then
            return ak < bk
        end
        if an ~= bn then
            return an < bn
        end
        return as < bs
    end)
    for i = 1, #folderNames do
        local folder = folderNames[i]
        local path = parentPath .. "/" .. folder
        if addFolder(rows, folder, depth, path, folders, searching) then
            addGuides(rows, grouped[folder], depth + 1)
        end
    end
    for j = 1, #bucket do
        local guide = bucket[j]
        local folder = guide.folder
        if type(folder) ~= "string" or folder == "" then
            rows[#rows + 1] = { kind = "guide", guide = guide, depth = depth }
        end
    end
end

-- Each level bracket. A closed Dungeons folder hides them.
local function addDungeonFolders(rows, buckets, order, folders, searching)
    local bands = {}
    for i = 1, #order do
        local group = order[i]
        if dungeonBand(group) and buckets[group] then
            bands[#bands + 1] = group
        end
    end
    local quests = buckets["Dungeons"]
    if not quests and #bands == 0 then
        return false
    end
    if not addFolder(rows, "Dungeons", 0, "Dungeons", folders, searching) then
        return true
    end
    if quests then
        addGuides(rows, quests, 1)
    end
    for i = 1, #bands do
        local group = bands[i]
        local label = dungeonBand(group)
        if addFolder(rows, label, 1, "Dungeons/" .. label, folders, searching) then
            addGuides(rows, buckets[group], 2)
        end
    end
    return true
end

-- Rows for the guide window. Headers are folders, in the order groups first appear.
-- player limits class chains to that character. Without one, class chains stay hidden.
-- done is a questId set or a function. Omit it to ask the quest log.
-- folders remembers which folders are open. Inactive starts closed.
-- A class chain with a folder is listed in that folder under its class,
-- with those folders above the remaining cards in that section.
-- A finished chain or a maxed profession leaves its section and is listed under Completed.
function JustLevelGuides.Query(text, player, done, folders)
    local needle = string.lower(text or "")
    local searching = needle ~= ""
    local rows = {}
    local seen = {}
    local order = {}
    local buckets = {}
    for i = 1, #JustLevelGuides.LIST do
        considerGuide(JustLevelGuides.LIST[i], needle, seen, order, buckets, player, done)
    end
    local classGuides = JustLevelGuides.CLASS
    if classGuides and type(player) == "table" then
        for i = 1, #classGuides do
            considerGuide(classGuides[i], needle, seen, order, buckets, player, done)
        end
    end
    local groups = orderedGroups(order)
    local dungeonsDrawn = false
    for i = 1, #groups do
        local group = groups[i]
        local bucket = buckets[group]
        if group == "Completed" then
            -- Rendered last, after every open section.
        elseif group == "Dungeons" or dungeonBand(group) then
            if not dungeonsDrawn then
                addDungeonFolders(rows, buckets, groups, folders, searching)
                dungeonsDrawn = true
            end
        elseif group == "Professions" then
            local active, inactive = {}, {}
            for j = 1, #bucket do
                local guide = bucket[j]
                if guide.profession and not professionIsActive(guide, player) then
                    inactive[#inactive + 1] = guide
                else
                    active[#active + 1] = guide
                end
            end
            if addFolder(rows, group, 0, group, folders, searching) then
                for j = 1, #active do
                    addProfession(rows, active[j], 1, player)
                end
                if #inactive > 0 and addFolder(rows, "Inactive", 1, JustLevelGuides.INACTIVE_FOLDER, folders, searching) then
                    for j = 1, #inactive do
                        addProfession(rows, inactive[j], 2, player)
                    end
                end
            end
        elseif addFolder(rows, group, 0, group, folders, searching) then
            addSectionGuides(rows, bucket, 1, group, folders, searching)
        end
    end
    local finished = buckets["Completed"]
    if finished and #finished > 0 and addFolder(rows, "Completed", 0, "Completed", folders, searching) then
        for j = 1, #finished do
            local guide = finished[j]
            if guide.profession then
                addProfession(rows, guide, 1, player)
            else
                rows[#rows + 1] = { kind = "guide", guide = guide, depth = 1 }
            end
        end
    end
    return rows
end

local function normName(text)
    local value = string.lower(text or "")
    value = value:gsub("^%s+", ""):gsub("%s+$", "")
    value = value:gsub("%s+", " ")
    value = value:gsub("^the ", "")
    return value
end

-- Exact guide for a slash word: id, name, or alias. "the" is optional.
-- One-off chains, the ones in QUESTS, open from the guide window only.
function JustLevelGuides.Find(text)
    local needle = normName(text)
    if needle == "" then
        return nil
    end
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if not JustLevelGuides.QUESTS[guide.id] then
            if normName(guide.id) == needle or normName(guide.name) == needle then
                return guide
            end
            local aliases = guide.aliases
            if type(aliases) == "table" then
                for j = 1, #aliases do
                    if normName(aliases[j]) == needle then
                        return guide
                    end
                end
            end
        end
    end
    return nil
end

function JustLevelGuides.DungeonById(id)
    return JustLevelGuides.BY_DUNGEON[id]
end

function JustLevelGuides.DungeonIdList()
    local list = JustLevelGuides.DUNGEON_LIST or {}
    local ids = {}
    for i = 1, #list do
        ids[i] = list[i].id
    end
    return ids
end

-- A quest already in the log can still wait on a previous quest. Its steps
-- move behind the last step of each quest it waits on, so the route finishes
-- the prerequisite first.
function JustLevelGuides.HoldAfterPrerequisites(dungeon, steps)
    local after = type(dungeon) == "table" and dungeon.after
    if type(after) ~= "table" or type(steps) ~= "table" then
        return steps
    end
    local out, held = {}, {}
    local function needs(step, questId)
        local waits = after[step.questId]
        if type(waits) ~= "table" then
            return false
        end
        for w = 1, #waits do
            if waits[w] == questId then
                return true
            end
        end
        return false
    end
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not step.skipped and type(after[step.questId]) == "table" then
            held[#held + 1] = step
        else
            out[#out + 1] = step
        end
        -- A held step joins the route once none of its prerequisites has a
        -- later step. Inside the loop the check also sees held prerequisites,
        -- which are placed before this step is released.
        for h = #held, 1, -1 do
            local waiting = held[h]
            local blocked = false
            for s = i + 1, #steps do
                local later = steps[s]
                if type(later) == "table" and not later.skipped and needs(waiting, later.questId) then
                    blocked = true
                    break
                end
            end
            if not blocked then
                for h2 = 1, #held do
                    if held[h2] ~= waiting and needs(waiting, held[h2].questId) then
                        blocked = true
                        break
                    end
                end
            end
            if not blocked then
                table.remove(held, h)
                out[#out + 1] = waiting
            end
        end
    end
    return out
end

-- One row per dungeon for the Instances settings list, grouped by bracket.
function JustLevelGuides.DungeonChoices()
    local list = JustLevelGuides.DUNGEON_LIST or {}
    local rows = {}
    for i = 1, #list do
        local dungeon = list[i]
        rows[i] = {
            id = dungeon.id,
            name = dungeon.name,
            minLevel = dungeon.minLevel,
            maxLevel = dungeon.maxLevel,
            faction = dungeon.faction,
            band = JustLevelGuides.LevelBracket(dungeon.minLevel),
        }
    end
    table.sort(rows, function(a, b)
        if a.minLevel ~= b.minLevel then
            return (a.minLevel or 0) < (b.minLevel or 0)
        end
        return (a.name or "") < (b.name or "")
    end)
    return rows
end

-- Settings list and pickup filter share these chain keys.
local ATTUNE_CHOICES = {
    { id = "onyxia", name = "Onyxia" },
    { id = "moltencore", name = "Molten Core" },
    { id = "naxxramas", name = "Naxxramas" },
}

function JustLevelGuides.AttuneChoices()
    local copy = {}
    for i = 1, #ATTUNE_CHOICES do
        copy[i] = ATTUNE_CHOICES[i]
    end
    return copy
end

function JustLevelGuides.AttuneIdList()
    local ids = {}
    for i = 1, #ATTUNE_CHOICES do
        ids[i] = ATTUNE_CHOICES[i].id
    end
    return ids
end

-- Slash aliases that are too short or too common to treat as an instance
-- mention in guide text. Full names and longer aliases still match.
local INSTANCE_ALIAS_SKIP = {
    hall = true,
    thanes = true,
    vc = true,
    vancleef = true,
    ruins = true,
    lordaeron = true,
    wailing = true,
    excavation = true,
    whelgar = true,
    kraul = true,
    stocks = true,
    drowned = true,
    downs = true,
    scarlet = true,
    ["sm gy"] = true,
    ["sm library"] = true,
    ["sm armory"] = true,
    ["sm cathedral"] = true,
    stronghold = true,
    mara = true,
    princess = true,
    ulda = true,
    uld = true,
    depths = true,
    spire = true,
    dire = true,
    dme = true,
    dmw = true,
    dmn = true,
    scholo = true,
    shaper = true,
    strat = true,
    sunken = true,
    st = true,
    gnomer = true,
    alcaz = true,
    blackmaw = true,
    dalaran = true,
    ony = true,
}

local function instanceWordChar(ch)
    return ch ~= "" and string.find(ch, "%w") ~= nil
end

local function addInstanceNeedle(list, seen, needle, token)
    if type(needle) ~= "string" or needle == "" or type(token) ~= "string" then
        return
    end
    local key = string.lower(needle)
    if seen[key] then
        return
    end
    seen[key] = true
    list[#list + 1] = { needle = key, token = token, len = #key }
end

-- Every detail line uses the same longest-name-first search order.
local cachedInstanceNeedles
local function instanceNeedles()
    if cachedInstanceNeedles then
        return cachedInstanceNeedles
    end
    local list = {}
    local seen = {}
    local dungeons = JustLevelGuides.LIST or {}
    for i = 1, #dungeons do
        local guide = dungeons[i]
        if guide.dungeon and type(guide.name) == "string" and type(guide.id) == "string" then
            addInstanceNeedle(list, seen, guide.name, guide.id)
            local stripped = normName(guide.name)
            if stripped ~= "" then
                addInstanceNeedle(list, seen, stripped, guide.id)
                addInstanceNeedle(list, seen, "the " .. stripped, guide.id)
            end
            local aliases = guide.aliases
            if type(aliases) == "table" then
                for j = 1, #aliases do
                    local alias = aliases[j]
                    if type(alias) == "string" then
                        local key = string.lower(alias)
                        local spaced = string.find(key, " ", 1, true) ~= nil
                        if not INSTANCE_ALIAS_SKIP[key] and (spaced or #key >= 8) then
                            addInstanceNeedle(list, seen, alias, guide.id)
                        end
                    end
                end
            end
        end
    end
    for i = 1, #ATTUNE_CHOICES do
        local raid = ATTUNE_CHOICES[i]
        addInstanceNeedle(list, seen, raid.name, raid.id)
        addInstanceNeedle(list, seen, "the " .. raid.name, raid.id)
    end
    table.sort(list, function(a, b)
        if a.len ~= b.len then
            return a.len > b.len
        end
        return a.needle < b.needle
    end)
    cachedInstanceNeedles = list
    return list
end

-- Non-overlapping instance mentions in guide text. Longer names win, so
-- "Upper Blackrock Spire" stays one hit for the Blackrock Spire guide.
function JustLevelGuides.InstanceHits(text)
    local hits = {}
    if type(text) ~= "string" or text == "" then
        return hits
    end
    local lower = string.lower(text)
    local taken = {}
    local needles = instanceNeedles()
    for n = 1, #needles do
        local needle = needles[n].needle
        local startAt = 1
        while startAt <= #lower do
            local from, to = string.find(lower, needle, startAt, true)
            if not from then
                break
            end
            local before = from > 1 and string.sub(text, from - 1, from - 1) or ""
            local after = to < #text and string.sub(text, to + 1, to + 1) or ""
            local free = true
            for i = from, to do
                if taken[i] then
                    free = false
                    break
                end
            end
            if free and not instanceWordChar(before) and not instanceWordChar(after) then
                hits[#hits + 1] = {
                    start = from,
                    stop = to,
                    token = needles[n].token,
                }
                for i = from, to do
                    taken[i] = true
                end
            end
            startAt = from + 1
        end
    end
    table.sort(hits, function(a, b)
        return a.start < b.start
    end)
    return hits
end

-- Guide id a click should open. Onyxia picks the faction chain. Nil when
-- that instance has no guide.
function JustLevelGuides.InstanceGuideToOpen(token, faction)
    if type(token) ~= "string" or token == "" then
        return nil
    end
    if token == "onyxia" then
        if faction == "Horde" then
            return knownId("onyxia-horde")
        end
        return knownId("onyxia-alliance")
    end
    return knownId(token)
end

function JustLevelGuides.InstanceLinkToken(link)
    if type(link) ~= "string" then
        return nil
    end
    return string.match(link, "jlguide:([%w%-]+)")
end

local function linkInstanceNames(text)
    local hits = JustLevelGuides.InstanceHits(text)
    if #hits == 0 then
        return text
    end
    local parts = {}
    local cursor = 1
    for i = 1, #hits do
        local hit = hits[i]
        if hit.start > cursor then
            parts[#parts + 1] = string.sub(text, cursor, hit.start - 1)
        end
        local label = string.sub(text, hit.start, hit.stop)
        local link = "|cff71d5ff|Hjlguide:" .. hit.token .. "|h" .. label .. "|h|r"
        -- A finished objective line is already green. The link's own |r would
        -- drop that color for the rest of the line, so put it back.
        local open = string.sub(text, 1, hit.start - 1)
        local color = open:match(".*|cff(%x%x%x%x%x%x)")
        local reset = open:match(".*|r()")
        local colorAt = open:match(".*|cff%x%x%x%x%x%x()")
        if color and (not reset or (colorAt and colorAt > reset)) then
            link = link .. "|cff" .. color
        end
        parts[#parts + 1] = link
        cursor = hit.stop + 1
    end
    if cursor <= #text then
        parts[#parts + 1] = string.sub(text, cursor)
    end
    return table.concat(parts)
end

-- Linking is deterministic for a given text and the instance needle list is
-- built once, so a repaint of the same guide detail skips the whole scan.
-- The scan is one find per needle per line, and every row detail passes
-- through here on each paint. Bounded so progress-varying lines cannot grow
-- the cache without limit; a reset only costs one rescan pass.
local linkedTextCache = {}
local linkedTextCount = 0
local LINKED_TEXT_KEEP = 1024

-- Turn known instance names into guide links. Unknown names stay plain text.
function JustLevelGuides.LinkInstanceNames(text)
    if type(text) ~= "string" or text == "" then
        return text or ""
    end
    local cached = linkedTextCache[text]
    if cached then
        return cached
    end
    local linked = linkInstanceNames(text)
    linkedTextCount = linkedTextCount + 1
    if linkedTextCount > LINKED_TEXT_KEEP then
        linkedTextCache = {}
        linkedTextCount = 1
    end
    linkedTextCache[text] = linked
    return linked
end

-- Keep every open tab and add this guide when it is not already open.
function JustLevelGuides.TabsAfterOpen(tabs, id)
    local out = {}
    if type(tabs) == "table" then
        for i = 1, #tabs do
            out[i] = tabs[i]
        end
    end
    id = knownId(id)
    if not id then
        return out
    end
    for i = 1, #out do
        if out[i] == id then
            return out
        end
    end
    out[#out + 1] = id
    return out
end

local function attuneChainKey(guideId)
    if type(guideId) ~= "string" or guideId == "" then
        return nil
    end
    if guideId:find("^onyxia", 1, false) then
        return "onyxia"
    end
    if guideId == "moltencore" then
        return "moltencore"
    end
    if guideId == "naxxramas" then
        return "naxxramas"
    end
    return nil
end

local attuneQuestCache
local attuneQuestCount = -1

-- questId -> attune chain id (onyxia, moltencore, naxxramas).
local function attuneQuestMap()
    local guides = JustLevelGuides.LIST or {}
    if attuneQuestCache and attuneQuestCount == #guides then
        return attuneQuestCache
    end
    local set = {}
    for i = 1, #guides do
        local guide = guides[i]
        if guide and guide.attune then
            local chain = attuneChainKey(guide.id)
            if chain then
                local quests = guide.quests
                if type(quests) == "table" then
                    for q = 1, #quests do
                        local row = quests[q]
                        local ids = row and (row.ids or { row.id })
                        if type(ids) == "table" then
                            for n = 1, #ids do
                                local questId = tonumber(ids[n])
                                if questId and questId > 0 then
                                    set[questId] = chain
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    attuneQuestCache = set
    attuneQuestCount = #guides
    return set
end

function JustLevelGuides.AttuneIdForQuest(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    return attuneQuestMap()[questId]
end

function JustLevelGuides.IsAttuneQuest(questId)
    return JustLevelGuides.AttuneIdForQuest(questId) ~= nil
end

-- zone id -> dungeon ids that claim it. Rebuilt when a dungeon file registers.
local zoneOwners
local zoneOwnerCount = -1

local function zoneOwnerMap()
    local list = JustLevelGuides.DUNGEON_LIST or {}
    if zoneOwners and zoneOwnerCount == #list then
        return zoneOwners
    end
    local owners = {}
    for i = 1, #list do
        local dungeon = list[i]
        local areas = dungeon.areas or {}
        for a = 1, #areas do
            local zoneId = areas[a]
            local bucket = owners[zoneId]
            if not bucket then
                bucket = {}
                owners[zoneId] = bucket
            end
            bucket[#bucket + 1] = dungeon.id
        end
    end
    zoneOwners = owners
    zoneOwnerCount = #list
    return owners
end

-- Group quest ids by the dungeon whose areas contain the zone, its parent,
-- where a starter item drops, or where the quest is completed.
-- Each quest is listed once per dungeon. entries are { id, zone, parent, drops, work }.
function JustLevelGuides.QuestsByDungeon(entries)
    local owners = zoneOwnerMap()
    local grouped = {}
    local seen = {}
    local list = JustLevelGuides.DUNGEON_LIST or {}
    for i = 1, #list do
        grouped[list[i].id] = {}
    end
    local function claim(zoneId, questId)
        local bucket = zoneId and owners[zoneId]
        if not bucket then
            return
        end
        for i = 1, #bucket do
            local dungeonId = bucket[i]
            local bag = seen[dungeonId]
            if not bag then
                bag = {}
                seen[dungeonId] = bag
            end
            if not bag[questId] then
                bag[questId] = true
                local quests = grouped[dungeonId]
                quests[#quests + 1] = questId
            end
        end
    end
    for i = 1, #(entries or {}) do
        local entry = entries[i]
        local questId = entry and entry.id
        if type(questId) == "number" then
            claim(entry.zone, questId)
            if entry.parent and entry.parent ~= entry.zone then
                claim(entry.parent, questId)
            end
            local drops = entry.drops
            if type(drops) == "table" then
                for d = 1, #drops do
                    claim(drops[d], questId)
                end
            end
            -- Where the quest is completed, when the starter itself drops outside.
            local work = entry.work
            if type(work) == "table" then
                for w = 1, #work do
                    claim(work[w], questId)
                end
            end
        end
    end
    return grouped
end

-- A quest belongs to the dungeon when its zone is one of the dungeon's areas,
-- or when that zone's parent is. parentZoneId comes from Questie's ZoneDB.
function JustLevelGuides.Owns(dungeon, zoneId, parentZoneId)
    local areas = dungeon and dungeon.areaSet
    if not areas then
        return false
    end
    if zoneId and areas[zoneId] then
        return true
    end
    if parentZoneId and areas[parentZoneId] then
        return true
    end
    return false
end

-- Dungeon ids that claim this quest's zone. Empty when the zone is unknown.
function JustLevelGuides.DungeonsOwning(zoneId, parentZoneId)
    local owners = zoneOwnerMap()
    local seen, list = {}, {}
    local function claim(id)
        local bucket = id and owners[id]
        if not bucket then
            return
        end
        for i = 1, #bucket do
            local dungeonId = bucket[i]
            if not seen[dungeonId] then
                seen[dungeonId] = true
                list[#list + 1] = dungeonId
            end
        end
    end
    claim(zoneId)
    if parentZoneId and parentZoneId ~= zoneId then
        claim(parentZoneId)
    end
    return list
end

-- quest id -> dungeon ids whose outside chain contains it. The chain that
-- leads to the door is part of that dungeon even when the giver stands in
-- another zone. Brother Anton is Scarlet Monastery.
local outsideOwners
local outsideStamp = ""

local function outsideOwnerMap()
    local list = JustLevelGuides.DUNGEON_LIST or {}
    local sum = #list
    for i = 1, #list do
        local outside = list[i].outside
        if type(outside) == "table" then
            for questId, on in pairs(outside) do
                if on and type(questId) == "number" and questId > 0 then
                    sum = sum + questId
                end
            end
        end
    end
    local stamp = tostring(sum)
    if outsideOwners and outsideStamp == stamp then
        return outsideOwners
    end
    local owners = {}
    for i = 1, #list do
        local dungeon = list[i]
        local outside = dungeon.outside
        if type(outside) == "table" then
            for questId, on in pairs(outside) do
                if on and type(questId) == "number" and questId > 0 then
                    local bucket = owners[questId]
                    if not bucket then
                        bucket = {}
                        owners[questId] = bucket
                    end
                    bucket[#bucket + 1] = dungeon.id
                end
            end
        end
    end
    outsideOwners = owners
    outsideStamp = stamp
    return owners
end

-- Zone owners plus the dungeons that list this quest on the way to the door.
function JustLevelGuides.DungeonsForQuest(questId, zoneId, parentZoneId)
    local seen, list = {}, {}
    local function add(id)
        if type(id) == "string" and id ~= "" and not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    local zones = JustLevelGuides.DungeonsOwning(zoneId, parentZoneId)
    for i = 1, #zones do
        add(zones[i])
    end
    questId = tonumber(questId)
    local outside = questId and outsideOwnerMap()[questId]
    if outside then
        for i = 1, #outside do
            add(outside[i])
        end
    end
    return list
end

local function levelBlurb(def)
    local range = tostring(def.minLevel) .. "-" .. tostring(def.maxLevel)
    if def.faction == "Horde" or def.faction == "Alliance" then
        return def.faction .. ", levels " .. range
    end
    return "Levels " .. range
end

-- Guide-window band for a dungeon, from the level you can enter.
-- 1-19, then decades through 40-49, and 50-60 for the endgame instances.
-- The files live in Dungeons/<band>/.
function JustLevelGuides.LevelBracket(minLevel)
    local level = minLevel
    if type(level) ~= "number" then
        level = 1
    end
    level = math.floor(level)
    if level < 1 then
        level = 1
    elseif level > 60 then
        level = 60
    end
    if level < 20 then
        return "1-19"
    end
    if level >= 50 then
        return "50-60"
    end
    local start = math.floor(level / 10) * 10
    return start .. "-" .. (start + 9)
end

-- Register one dungeon guide. Called from the files in Dungeons/.
-- entrances are uiMapID and 0-1 coordinates. areas are zone ids whose quests
-- belong to this instance, including Questie's alternate dungeon areas.
function JustLevelGuides.DefineDungeon(def)
    local entrances = {}
    for i = 1, #(def.entrances or {}) do
        local door = def.entrances[i]
        entrances[i] = {
            map = door.map,
            x = door.x,
            y = door.y,
            where = door.where,
        }
    end
    local areaSet = {}
    local areas = {}
    for i = 1, #(def.areas or {}) do
        local areaId = def.areas[i]
        if not areaSet[areaId] then
            areaSet[areaId] = true
            areas[#areas + 1] = areaId
        end
    end
    -- Quests finished in the world before the entrance. The instance comes after.
    local outsideSet = {}
    local outsideQuests = {}
    for i = 1, #(def.outside or {}) do
        local questId = def.outside[i]
        if type(questId) == "number" and questId > 0 and not outsideSet[questId] then
            outsideSet[questId] = true
            outsideQuests[#outsideQuests + 1] = questId
        end
    end
    -- Deliveries that follow a dungeon quest. They belong to this guide like
    -- the outdoor chain, and each one names its turn-in.
    local followups = {}
    for i = 1, #(def.followups or {}) do
        local row = def.followups[i]
        local questId = row and row.quest
        if type(questId) == "number" and questId > 0 then
            followups[questId] = row
            if not outsideSet[questId] then
                outsideSet[questId] = true
                outsideQuests[#outsideQuests + 1] = questId
            end
        end
    end
    -- Quest-starting items looted inside the instance.
    local insideFinds = {}
    for i = 1, #(def.insideFinds or {}) do
        local row = def.insideFinds[i]
        local questId = row and row.quest
        if type(questId) == "number" and questId > 0 then
            insideFinds[questId] = row
        end
    end
    local record = {
        id = def.id,
        name = def.name,
        minLevel = def.minLevel,
        maxLevel = def.maxLevel,
        faction = def.faction,
        areas = areas,
        areaSet = areaSet,
        entrances = entrances,
        outside = outsideSet,
        outsideQuests = outsideQuests,
        followups = followups,
        after = type(def.after) == "table" and def.after or nil,
        insideFinds = insideFinds,
        prep = def.prep,
    }
    JustLevelGuides.BY_DUNGEON[def.id] = record
    JustLevelGuides.DUNGEON_LIST[#JustLevelGuides.DUNGEON_LIST + 1] = record
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = {
        id = def.id,
        name = def.name,
        blurb = levelBlurb(def),
        group = "Dungeons " .. JustLevelGuides.LevelBracket(def.minLevel),
        aliases = def.aliases,
        dungeon = true,
    }
    cachedInstanceNeedles = nil
    -- The linked-text memo keys on the needle list, so a new dungeon
    -- invalidates it the same way it invalidates the needles.
    linkedTextCache = {}
    linkedTextCount = 0
    return record
end

function JustLevelGuides.ClosestEntrance(dungeon, from, travel)
    local best, bestHop
    local doors = dungeon.entrances or {}
    for i = 1, #doors do
        local hop = travel(from, doors[i])
        if type(hop) ~= "number" or hop < 0 then
            hop = 2400
        end
        if not best or hop < bestHop then
            best, bestHop = doors[i], hop
        end
    end
    return best
end

function JustLevelGuides.EntranceStep(dungeon, entrance)
    local detail = "Go to the entrance"
    if entrance.where and entrance.where ~= "" then
        detail = "Enter from " .. entrance.where
    end
    return {
        key = "enter:" .. dungeon.id,
        title = dungeon.name,
        detail = detail,
        kind = "enter",
        map = entrance.map,
        x = entrance.x,
        y = entrance.y,
        questLevel = dungeon.minLevel,
        xp = 0,
        workSeconds = 30,
        stopKind = "objective",
        hold = true,
        radius = 45,
        guide = dungeon.id,
    }
end

-- Walking into an instance stays on the list and is not a counted step.
function JustLevelGuides.IsInstanceEntry(step)
    return type(step) == "table" and (step.kind == "enter" or step.instanceEntry == true)
end

local function appendSteps(path, list)
    for i = 1, #list do
        path[#path + 1] = list[i]
    end
end

-- A quest item already in the bags is used first, wherever you are: using it
-- accepts that quest. Outdoor steps you can do now, including the chain that
-- leads in, turn-ins, and dungeon quests, are nearest first. The closest
-- entrance follows. Quests you finish inside are that entrance: they are
-- listed after it and are not separate places to path to. A follow-up that
-- still waits on a dungeon quest comes last.
-- skip[key] drops a step until reload, the same as the other guides.
-- omitEntrance is set once the player is already inside.
function JustLevelGuides.DungeonRoute(dungeon, pickups, origin, travel, skip, omitEntrance)
    local outdoor, inside, activate, later = {}, {}, {}, {}
    for i = 1, #pickups do
        local step = pickups[i]
        if not JustLevelFilter.IsSkipped(step, skip) then
            if step.activateItem then
                activate[#activate + 1] = step
            elseif step.afterRun then
                later[#later + 1] = step
            elseif step.insideDungeon then
                inside[#inside + 1] = step
            else
                outdoor[#outdoor + 1] = step
            end
        end
    end
    local path = {}
    appendSteps(path, activate)
    local function appendNearest(list, from)
        local picked = JustLevelFilter.NearestPath(list, from, travel, #list)
        appendSteps(path, picked)
        return path[#path] or from
    end
    -- Outside, inside work is the entrance. Once you are in, the pins are the work.
    if omitEntrance then
        local from = appendNearest(inside, origin)
        appendNearest(outdoor, from)
        appendSteps(path, later)
        return path
    end
    local from = appendNearest(outdoor, origin)
    local entrance = JustLevelGuides.ClosestEntrance(dungeon, from, travel)
    if entrance then
        local step = JustLevelGuides.EntranceStep(dungeon, entrance)
        if not JustLevelFilter.IsSkipped(step, skip) then
            path[#path + 1] = step
        end
    end
    appendSteps(path, inside)
    appendSteps(path, later)
    return path
end

-- Capitals and starter zones: fallback when the player spot is unknown.
local CLASS_HOME = {
    Human = { [1453] = 1, [1429] = 2 },
    Dwarf = { [1455] = 1, [1426] = 2 },
    Gnome = { [1455] = 1, [1426] = 2 },
    NightElf = { [1457] = 1, [1438] = 2 },
    Orc = { [1454] = 1, [1411] = 2 },
    Troll = { [1454] = 1, [1411] = 2 },
    Tauren = { [1456] = 1, [1412] = 2 },
    Scourge = { [1458] = 1, [1420] = 2 },
    Undead = { [1458] = 1, [1420] = 2 },
}

-- Forever skill-spell 633 is Pick Lock. The Lockpicking skill line uses that id.
-- Profession scans skip it, because Lockpicking is a rogue skill, not a profession.
JustLevelGuides.LOCKPICKING_SKILL_ID = 633

-- Banner text for a profession or Lockpicking guide. A missing skill says so
-- instead of inventing 0 / 0.
function JustLevelGuides.SkillRankText(rank, maxRank)
    maxRank = tonumber(maxRank) or 0
    if maxRank <= 0 then
        return "Not learned"
    end
    return tostring(tonumber(rank) or 0) .. " / " .. tostring(maxRank)
end

local function lockNumber(value)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if not ok or secret then
            return nil
        end
    end
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, value)
        if not allowed or not readable then
            return nil
        end
    end
    local ok, number = pcall(tonumber, value)
    if ok and type(number) == "number" then
        return number
    end
    return nil
end

-- Rank plus the bonuses the skill pane shows. A missing line stays unknown.
local function lockSkillFromInfo(info)
    if type(info) ~= "table" then
        return nil
    end
    local okHeader, isHeader = pcall(function()
        return info.isHeader
    end)
    if not okHeader or isHeader then
        return nil
    end
    local rank = lockNumber(info.rank) or 0
    local maxRank = lockNumber(info.maxRank) or 0
    if maxRank <= 0 and rank <= 0 then
        return nil
    end
    local bonus = (lockNumber(info.modifier) or 0) + (lockNumber(info.tempPoints) or 0)
    if maxRank <= 0 then
        maxRank = rank
    end
    return rank + bonus, maxRank
end

local function readLockpicking()
    local id = JustLevelGuides.LOCKPICKING_SKILL_ID
    if C_SkillInfo and type(C_SkillInfo.GetSkillLineInfoByID) == "function" then
        local ok, info = pcall(C_SkillInfo.GetSkillLineInfoByID, id)
        if ok then
            local rank, maxRank = lockSkillFromInfo(info)
            if rank then
                return rank, maxRank
            end
        end
    end
    local countFn = (C_SkillInfo and C_SkillInfo.GetNumSkillLines) or GetNumSkillLines
    local infoFn = C_SkillInfo and C_SkillInfo.GetSkillLineInfo
    if type(countFn) == "function" and type(infoFn) == "function" then
        local okCount, count = pcall(countFn)
        count = okCount and lockNumber(count) or nil
        if count and count > 0 then
            for i = 1, count do
                local ok, info = pcall(infoFn, i)
                local header = true
                if ok and type(info) == "table" then
                    local okHeader, isHeader = pcall(function()
                        return info.isHeader
                    end)
                    header = not okHeader or isHeader
                end
                if ok and type(info) == "table" and not header then
                    local skillId = lockNumber(info.skillID)
                    local named = false
                    if skillId ~= id then
                        local okName, match = pcall(function()
                            return info.name == "Lockpicking"
                        end)
                        named = okName and match == true
                    end
                    if skillId == id or named then
                        local rank, maxRank = lockSkillFromInfo(info)
                        if rank then
                            return rank, maxRank
                        end
                    end
                end
            end
        end
    end
    if type(GetNumSkillLines) == "function" and type(GetSkillLineInfo) == "function" then
        local okCount, count = pcall(GetNumSkillLines)
        count = okCount and lockNumber(count) or nil
        if count and count > 0 then
            for i = 1, count do
                local ok, name, isHeader, _, rank, tempPoints, modifier, maxRank = pcall(GetSkillLineInfo, i)
                local named = false
                local header = true
                if ok then
                    local okHeader, flagged = pcall(function()
                        return isHeader
                    end)
                    header = not okHeader or flagged
                end
                if ok and not header then
                    local okName, match = pcall(function()
                        return name == "Lockpicking"
                    end)
                    named = okName and match == true
                end
                if named then
                    local skill, cap = lockSkillFromInfo({
                        rank = rank,
                        tempPoints = tempPoints,
                        modifier = modifier,
                        maxRank = maxRank,
                    })
                    if skill then
                        return skill, cap
                    end
                end
            end
        end
    end
    return nil
end

-- Current Lockpicking rank, including skill-pane bonuses. Marker colors and
-- the skill bar both use this read.
function JustLevelGuides.LockpickingSkill()
    return readLockpicking()
end

function JustLevelGuides.Player()
    local class, race, faction
    if UnitClass then
        local _, token = UnitClass("player")
        class = token
    end
    if UnitRace then
        local _, token = UnitRace("player")
        race = token
    end
    if UnitFactionGroup then
        faction = UnitFactionGroup("player")
    end
    local player = { class = class, race = race, faction = faction }
    if JustLevelProfessions and JustLevelProfessions.Scan and JustLevelProfessions.Index then
        if GetNumSkillLines or GetProfessions or (C_SkillInfo and C_SkillInfo.GetNumSkillLines) then
            player.professions = JustLevelProfessions.Index(JustLevelProfessions.Scan())
        end
    end
    local rank, maxRank = readLockpicking()
    if rank then
        player.lockpicking = rank
        player.lockpickingMax = maxRank
    else
        local lock = player.professions and player.professions.Lockpicking
        if type(lock) == "table" then
            player.lockpicking = lockNumber(lock.rank) or 0
            player.lockpickingMax = lockNumber(lock.maxRank) or 0
        end
    end
    if GetSubZoneText then
        local ok, sub = pcall(GetSubZoneText)
        if ok and type(sub) == "string" then
            local okName, onStrand = pcall(function()
                return sub == "The Zoram Strand" or sub == "Zoram Strand"
            end)
            if okName and onStrand then
                player.zoramStrand = true
            end
        end
    end
    return player
end

local function placeList(value)
    if type(value) ~= "table" then
        return {}
    end
    if value.map then
        return { value }
    end
    return value
end

local function hasOrigin(origin)
    return type(origin) == "table" and origin.map
        and (type(origin.x) == "number" or type(origin.wx) == "number")
end

local function placeOrigin(player)
    if hasOrigin(player) then
        return player
    end
    if JustLevelFilter and JustLevelFilter.PlayerSpot then
        local spot = JustLevelFilter.PlayerSpot()
        if hasOrigin(spot) then
            return spot
        end
    end
    return nil
end

-- Faction filter, then the closest place by travel from `origin` (RankYards /
-- ClosestPlace). Without a player spot, race-home capitals still break ties.
function JustLevelGuides.PickPlace(places, faction, race, origin)
    local list = placeList(places)
    if race == "Undead" then
        race = "Scourge"
    end
    local pool = {}
    for i = 1, #list do
        local place = list[i]
        local fac = place.fac
        local ok = place.map and true or false
        if faction == "Alliance" and fac == "H" then
            ok = false
        end
        if faction == "Horde" and fac == "A" then
            ok = false
        end
        if ok then
            pool[#pool + 1] = place
        end
    end
    if #pool == 0 then
        for i = 1, #list do
            if list[i].map then
                pool[#pool + 1] = list[i]
            end
        end
    end
    if #pool == 0 then
        return nil
    end
    if #pool == 1 then
        return pool[1]
    end
    if hasOrigin(origin) then
        if JustLevelTravel and type(JustLevelTravel.RankYards) == "function" then
            local best, bestYards, bestId
            for i = 1, #pool do
                local place = pool[i]
                local yards = JustLevelTravel.RankYards(origin, place)
                local id = place.npcId or 0
                if type(yards) ~= "number" then
                    yards = 1e9
                end
                if not best or yards < bestYards or (yards == bestYards and id < bestId) then
                    best, bestYards, bestId = place, yards, id
                end
            end
            return best
        end
        if JustLevelFilter and type(JustLevelFilter.ClosestPlace) == "function" then
            return JustLevelFilter.ClosestPlace(pool, origin) or pool[1]
        end
    end
    local homes = race and CLASS_HOME[race]
    local best, bestRank, bestId
    for i = 1, #pool do
        local place = pool[i]
        local rank = (homes and homes[place.map]) or 9
        local id = place.npcId or 0
        if not best or rank < bestRank or (rank == bestRank and id < bestId) then
            best, bestRank, bestId = place, rank, id
        end
    end
    return best
end

local function chainIds(quest)
    if type(quest.ids) == "table" and quest.ids[1] then
        return quest.ids
    end
    return { quest.id }
end

local function flagged(set, ids)
    if type(set) ~= "table" then
        return nil
    end
    for i = 1, #ids do
        if set[ids[i]] then
            return ids[i]
        end
    end
    return nil
end

local function sameGiver(a, b)
    if not a or not b or not a.map or not b.map or a.map ~= b.map then
        return false
    end
    if a.npcId and b.npcId then
        return a.npcId == b.npcId
    end
    local dx = (a.x or 0) - (b.x or 0)
    local dy = (a.y or 0) - (b.y or 0)
    if dx < 0 then dx = -dx end
    if dy < 0 then dy = -dy end
    return dx < 0.002 and dy < 0.002
end

local function classStep(guide, quest, questId, key, title, detail, kind, place)
    local step = {
        key = guide.id .. ":" .. key,
        questId = questId,
        title = title,
        detail = detail,
        kind = kind,
        questLevel = quest.questLevel or quest.level,
        xp = 0,
        guide = guide.id,
    }
    if place and place.map then
        step.map = place.map
        step.x = place.x
        step.y = place.y
    end
    if place and place.npcId then
        step.npcId = place.npcId
    end
    if place and place.where and place.target ~= false then
        step.targets = { { npcId = place.npcId, name = place.where } }
    end
    -- Kill Binding steps need the summon item on the card and under Targets
    -- Items the same way use/pickup rows carry quest.item.
    if quest.item and (kind == "pickup" or kind == "use" or kind == "kill" or kind == "explore" or kind == "item") then
        step.item = { id = quest.item.id, name = quest.item.name }
    end
    step.workSeconds = JustLevelFilter.WorkSeconds(kind, 1)
    if kind == "kill" or kind == "item" or kind == "use" or kind == "explore" or kind == "object" or kind == "escort" then
        step.hold = true
        step.radius = (kind == "object") and 8 or 45
        step.stopKind = "objective"
    elseif kind == "pickup" then
        step.hold = false
        step.stopKind = "pickup"
    else
        step.hold = false
        step.stopKind = "turnin"
        step.handins = { questId }
    end
    return step
end

-- A reputation quest this character can still walk. Other classes, the other
-- faction, and a profession the character does not have stay off the list.
local function raceListed(races, race)
    if race == "Undead" then
        race = "Scourge"
    end
    for i = 1, #races do
        if races[i] == race or (races[i] == "Scourge" and race == "Undead") then
            return true
        end
    end
    return false
end

local function questOpen(quest, player)
    if quest.faction and player.faction and quest.faction ~= player.faction then
        return false
    end
    if quest.races and player.race and not raceListed(quest.races, player.race) then
        return false
    end
    -- Lockpicking bands. An unknown skill leaves every band listed.
    local skill = player.lockpicking
    -- A rogue already on Zoram Strand stays on that route. The starter
    -- lockboxes and the other 70-150 practice spots wait until they leave.
    if player.zoramStrand and (quest.starterPractice or quest.awayPractice) then
        return false
    end
    if type(skill) == "number" then
        local need = quest.needSkill
        -- Shore footlockers open from 70. On the strand, do not send the
        -- rogue back to the starter locks just to reach 100 first.
        if quest.zoramRoute and player.zoramStrand then
            need = nil
        end
        if need and skill < need then
            return false
        end
        if quest.skillBelow and skill >= quest.skillBelow then
            return false
        end
    end
    if quest.needLearned and type(player.lockpickingMax) == "number" and player.lockpickingMax > 0 then
        return false
    end
    local class = player.class
    if quest.class and class and quest.class ~= class then
        return false
    end
    if quest.classes and class then
        local ok = false
        for i = 1, #quest.classes do
            if quest.classes[i] == class then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    end
    if quest.profession and type(player.professions) == "table" and type(player.professions[quest.profession]) ~= "table" then
        return false
    end
    return true
end

local function idFinished(guide, done, questId)
    if done[questId] then
        return true
    end
    for q = 1, #guide.quests do
        local quest = guide.quests[q]
        local ids = chainIds(quest)
        for i = 1, #ids do
            if ids[i] == questId and (flagged(done, ids) or JustLevelGuides.QuestItemDone(quest)) then
                return true
            end
        end
    end
    return false
end

-- A chain quest stays hidden until its prerequisites are turned in,
-- unless it is already in the log. afterAny means any one prerequisite is
-- enough. This applies to every guide that walks a quest card.
local function afterReady(guide, quest, done, logged)
    if flagged(logged, chainIds(quest)) then
        return true
    end
    local after = quest.after
    if type(after) ~= "table" or #after == 0 then
        return true
    end
    if quest.afterAny then
        for i = 1, #after do
            if idFinished(guide, done, after[i]) then
                return true
            end
        end
        return false
    end
    for i = 1, #after do
        if not idFinished(guide, done, after[i]) then
            return false
        end
    end
    return true
end

local function flagOn(set, questId)
    return type(set) == "table" and questId and set[questId] and true or false
end

-- Next place for a gather quest that is already in the log. Bags and the
-- prerequisite quest decide the stop. Nil means every listed item is held.
function JustLevelGuides.GatherTarget(quest, logged, ready, done)
    local gather = quest and quest.gather
    if type(gather) ~= "table" then
        return nil
    end
    local korId = gather.korQuest
    local haveGem = gather.gem and JustLevelGuides.HasItem(gather.gem)
    if not haveGem then
        if flagOn(ready, korId) or (gather.corrupted and JustLevelGuides.HasItem(gather.corrupted)) then
            return gather.korPickup, "turnin"
        end
        if flagOn(logged, korId) then
            return gather.korHunt, "item"
        end
        return gather.korPickup, "pickup"
    end
    if gather.lumber and not JustLevelGuides.HasItem(gather.lumber) then
        return gather.lumberPlace, "item"
    end
    if gather.ingot and not JustLevelGuides.HasItem(gather.ingot) then
        return gather.ingotPlace, "object"
    end
    if gather.notes and not JustLevelGuides.HasItem(gather.notes) then
        return gather.notesPlace, "talk"
    end
    return nil
end

local function applyGatherPlace(step, place, kind)
    if not step or not place or not place.map then
        return false
    end
    local changed = step.map ~= place.map or step.x ~= place.x or step.y ~= place.y or step.kind ~= kind
    step.map = place.map
    step.x = place.x
    step.y = place.y
    step.kind = kind
    step.npcId = place.npcId
    if place.where then
        step.targets = { { npcId = place.npcId, name = place.where } }
    else
        step.targets = nil
    end
    step.keepDetail = true
    step.gatherList = true
    if kind == "pickup" then
        step.hold = false
        step.stopKind = "pickup"
        step.handins = nil
    elseif kind == "turnin" or kind == "talk" then
        step.hold = false
        step.stopKind = kind == "talk" and "pickup" or "turnin"
        step.handins = nil
    else
        step.hold = true
        step.radius = (kind == "object") and 8 or 45
        step.stopKind = "objective"
        step.handins = nil
    end
    step.workSeconds = JustLevelFilter.WorkSeconds(kind, 1)
    return changed
end

-- Live steps follow bag and quest changes without waiting for a new chain.
function JustLevelGuides.RetargetGather(steps, logged, ready, done)
    if type(steps) ~= "table" then
        return false
    end
    local changed = false
    for i = 1, #steps do
        local step = steps[i]
        local quest = step and step.gatherQuest
        if type(quest) == "table" and quest.gather and not step.skipped then
            local place, kind = JustLevelGuides.GatherTarget(quest, logged, ready, done)
            if not place and step.gatherEnd then
                place, kind = step.gatherEnd, "turnin"
            end
            if place and kind and applyGatherPlace(step, place, kind) then
                changed = true
            end
            local text = JustLevelGuides.GatherCardText(quest)
            if type(text) == "string" and text ~= "" and step.detail ~= text then
                step.detail = text
                changed = true
            end
        end
    end
    return changed
end

-- Quest-log and bag progress for one gather material. A held item counts even
-- when the log line is still short, the same way other item objectives do.
function JustLevelGuides.GatherItemProgress(questId, itemId, names)
    local need = 1
    local cur = 0
    local finished = false
    local have = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, true) or 0
    if have > cur then
        cur = have
    end
    if have >= need then
        finished = true
    end
    local objectives
    if C_QuestLog and C_QuestLog.GetQuestObjectives and type(questId) == "number" then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, questId)
        if ok then
            objectives = list
        end
    end
    if type(objectives) == "table" and type(names) == "table" then
        for i = 1, #objectives do
            local obj = objectives[i]
            local text = type(obj) == "table" and obj.text or nil
            local matched = false
            if type(text) == "string" then
                for n = 1, #names do
                    if text:find(names[n], 1, true) then
                        matched = true
                        break
                    end
                end
            end
            if matched then
                local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, text)
                if progress then
                    need = progress.max or need
                    if progress.cur > cur then
                        cur = progress.cur
                    end
                    if progress.cur >= progress.max then
                        finished = true
                    end
                end
                if obj.finished then
                    finished = true
                end
                break
            end
        end
    end
    if cur > need then
        cur = need
    end
    if finished and cur < need then
        cur = need
    end
    return cur, need, finished
end

-- The class-guide gather list, with each material showing the same count and
-- finished color as the other objective lines. The stored note stays the
-- wording; this is only the live card.
function JustLevelGuides.GatherCardText(quest)
    local note = quest and quest.note
    if type(note) ~= "string" or note == "" or not quest.gather then
        return note
    end
    if not note:find("Whitestone Oak Lumber", 1, true) then
        return note
    end
    local materials = {
        { id = quest.gather.lumber, name = "Whitestone Oak Lumber", names = { "Whitestone Oak Lumber" } },
        { id = quest.gather.ingot, name = "Enchanted Silver Ingot", names = { "Enchanted Silver Ingot" } },
        { id = quest.gather.gem, name = "Purified Kor Gem", names = { "Purified Kor Gem" } },
        { id = quest.gather.notes, name = "Trevan's Weapon Notes", names = { "Trevan's Weapon Notes", "note from Trevan" } },
    }
    local lines = {}
    local startAt = 1
    while startAt <= #note do
        local stop = string.find(note, "\n", startAt, true)
        local line
        if stop then
            line = string.sub(note, startAt, stop - 1)
            startAt = stop + 1
        else
            line = string.sub(note, startAt)
            startAt = #note + 1
        end
        local painted = line
        -- The rest of the addon lists objectives as plain lines, count first.
        if line:sub(1, #"· ") == "· " then
            line = line:sub(#"· " + 1)
            painted = line
        end
        for i = 1, #materials do
            local material = materials[i]
            if material.id and line:find(material.name, 1, true) then
                local cur, need, finished = JustLevelGuides.GatherItemProgress(quest.id, material.id, material.names)
                local counted = line:gsub(material.name, tostring(cur) .. "/" .. tostring(need) .. " " .. material.name, 1)
                if finished then
                    painted = JustLevelFilter.ObjectiveLineText({ detail = counted, finished = true }) or counted
                else
                    -- A finished line above can leave the card green after an
                    -- instance link. Reset so an unfinished line stays the note color.
                    painted = "|r" .. counted
                end
                break
            end
        end
        lines[#lines + 1] = painted
    end
    return table.concat(lines, "\n")
end

local function gatherNoteLine(note, name)
    if type(note) ~= "string" or type(name) ~= "string" or name == "" then
        return nil
    end
    local startAt = 1
    while startAt <= #note do
        local stop = string.find(note, "\n", startAt, true)
        local line
        if stop then
            line = string.sub(note, startAt, stop - 1)
            startAt = stop + 1
        else
            line = string.sub(note, startAt)
            startAt = #note + 1
        end
        if line:sub(1, #"· ") == "· " then
            line = line:sub(#"· " + 1)
        end
        if line:find(name, 1, true) then
            return line
        end
    end
    return nil
end

-- Waypoint text for a gather quest: the first material still missing, in the
-- same order GatherTarget walks. Held or finished lines stay off the pin.
function JustLevelGuides.GatherPinText(quest)
    local gather = quest and quest.gather
    if type(gather) ~= "table" then
        return nil
    end
    local materials = {
        { id = gather.gem, name = "Purified Kor Gem", names = { "Purified Kor Gem" } },
        { id = gather.lumber, name = "Whitestone Oak Lumber", names = { "Whitestone Oak Lumber" } },
        { id = gather.ingot, name = "Enchanted Silver Ingot", names = { "Enchanted Silver Ingot" } },
        { id = gather.notes, name = "Trevan's Weapon Notes", names = { "Trevan's Weapon Notes", "note from Trevan" } },
    }
    for i = 1, #materials do
        local material = materials[i]
        if material.id then
            local _, _, finished = JustLevelGuides.GatherItemProgress(quest.id, material.id, material.names)
            if not finished then
                local line = gatherNoteLine(quest.note, material.name) or material.name
                return JustLevelFilter.ObjectiveLabel(line) or line
            end
        end
    end
    return nil
end

-- Instance guides that can list A Moon-Kissed Blade. Each one gathers one
-- material. The notes and the Kor Gem are not gathered in an instance.
function JustLevelGuides.DungeonGatherLabel(questId, dungeonId)
    if questId ~= 95036 or type(dungeonId) ~= "string" then
        return nil
    end
    if dungeonId == "deadmines" then
        return "Whitestone Oak Lumber"
    end
    if dungeonId == "sfk" then
        return "Enchanted Silver Ingot"
    end
    return false
end

-- Keep only the material this instance gathers. Other quests are unchanged.
function JustLevelGuides.ScopeDungeonGather(dungeonId, questId, steps)
    local label = JustLevelGuides.DungeonGatherLabel(questId, dungeonId)
    if label == nil or type(steps) ~= "table" then
        return steps
    end
    local kept = {}
    if label then
        for i = 1, #steps do
            local step = steps[i]
            local detail = step and step.detail
            if type(detail) == "string" and detail:find(label, 1, true) then
                step.keepDetail = true
                step.dungeonGather = label
                step.questObjectives = nil
                kept[#kept + 1] = step
            end
        end
    end
    return kept
end

function JustLevelGuides.GatherStamp()
    local ids = { 267454, 6994, 267361, 272448, 6995 }
    local parts = {}
    for i = 1, #ids do
        local id = ids[i]
        local count = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(id, true) or 0
        parts[#parts + 1] = id .. ":" .. tostring(count or 0)
    end
    local kor = 95042
    parts[#parts + 1] = JustLevelGuides.QuestCompleted(kor) and "kor:done" or "kor:open"
    return table.concat(parts, ",")
end

local function appendQuestSteps(steps, guide, quest, player, logged, ready, done)
    local ids = chainIds(quest)
    local inLog = flagged(logged, ids)
    local isReady = flagged(ready, ids)
    local questId = inLog or ids[1]
    local origin = placeOrigin(player)
    local startPlace = JustLevelGuides.PickPlace(quest.starts, player.faction, player.race, origin)
    local endPlace = JustLevelGuides.PickPlace(quest.ends, player.faction, player.race, origin)
    local objectives = quest.objectives or {}
    if #objectives == 0 and sameGiver(startPlace, endPlace) then
        local place = endPlace or startPlace
        local who = (place and place.where) or "the quest giver"
        local detail = quest.note or ("Talk to " .. who)
        local kind = (inLog or isReady) and "turnin" or "talk"
        steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":talk", quest.name, detail, kind, place)
    else
        if not inLog and startPlace then
            local who = startPlace.where or "the quest giver"
            steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":pickup", quest.name,
                quest.pickupNote or ("Accept it from " .. who), "pickup", startPlace)
        end
        if inLog and not isReady and quest.gather then
            local place, kind = JustLevelGuides.GatherTarget(quest, logged, ready, done)
            if place and kind then
                local step = classStep(guide, quest, questId, quest.id .. ":gather", quest.name,
                    JustLevelGuides.GatherCardText(quest) or quest.note or "Gather the materials.", kind, place)
                applyGatherPlace(step, place, kind)
                step.gatherQuest = quest
                step.gatherEnd = endPlace
                steps[#steps + 1] = step
            elseif endPlace then
                local who = endPlace.where or "the quest giver"
                local detail = quest.note or ("Turn it in to " .. who)
                steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":turnin", quest.name,
                    detail, "turnin", endPlace)
            end
        elseif not isReady then
            local fallback = endPlace or startPlace
            for o = 1, #objectives do
                local obj = objectives[o]
                local place = {
                    map = obj.map,
                    x = obj.x,
                    y = obj.y,
                    where = obj.where,
                    npcId = obj.npcId,
                    target = obj.target,
                }
                if not place.map and fallback then
                    place.map = fallback.map
                    place.x = fallback.x
                    place.y = fallback.y
                end
                local detail = obj.detail or obj.where or "Do the objective"
                local step = classStep(guide, quest, questId, quest.id .. ":obj:" .. o, quest.name,
                    detail, obj.kind or "kill", place)
                if obj.instanceEntry then
                    step.instanceEntry = true
                end
                -- An instruction explains how to do the objective. The log
                -- count alone would hide it.
                if obj.instruction then
                    step.instruction = true
                    step.keepDetail = true
                end
                -- A step's own tool wins over the item the quest handed out.
                if obj.item then
                    step.item = { id = obj.item.id, name = obj.item.name }
                    step.pinItem = true
                end
                steps[#steps + 1] = step
            end
        end
        if not (inLog and not isReady and quest.gather) and endPlace and (inLog or isReady or #objectives > 0 or not sameGiver(startPlace, endPlace)) then
            local who = endPlace.where or "the quest giver"
            local detail = quest.turninNote or (#objectives == 0 and quest.note) or ("Turn it in to " .. who)
            steps[#steps + 1] = classStep(guide, quest, questId, quest.id .. ":turnin", quest.name,
                detail, "turnin", endPlace)
        end
    end
end

local STEP_PHASES = { "pickup", "work", "turnin" }

local function stepPhase(kind)
    if kind == "pickup" or kind == "talk" then
        return "pickup"
    end
    if kind == "turnin" then
        return "turnin"
    end
    return "work"
end

-- Remaining steps for one class chain.
-- done[questId] is turned in. logged[questId] is in the log.
-- ready[questId] is in the log and complete.
-- Reputation guides hold repeatable turn-ins until the unique quests that are
-- open now are done. A step you can do now — a pickup, the objective of a
-- quest already in the log, or a ready turn-in — comes before a step that
-- still waits on an earlier one. When the player spot is known, those current
-- steps are nearest first. Without a spot, the card keeps pickups, then
-- objectives, then turn-ins.
-- A guide's completed set only lists that card. The other centaur clan's
-- turn-in still counts, so ask the quest log when the set does not have it.
local function centaurTurnedIn(done, questId)
    if type(done) == "table" and done[questId] then
        return true
    end
    if type(done) == "function" and done(questId) then
        return true
    end
    return JustLevelGuides.QuestCompleted(questId)
end

local function centaurSkipped(questId, done)
    return JustLevelFilter and JustLevelFilter.CentaurAllianceSkipped
        and JustLevelFilter.CentaurAllianceSkipped(questId, function(id)
            return centaurTurnedIn(done, id)
        end)
end

function JustLevelGuides.ClassChain(id, player, done, logged, ready)
    id = JustLevelGuides.Canonical(id)
    local guide = JustLevelGuides.ById(id)
    if not guide or guide.id ~= id or not guide.quests then
        return {}
    end
    player = player or {}
    done = done or {}
    logged = logged or {}
    ready = ready or {}
    local open = {}
    local uniqueOpen = false
    for q = 1, #guide.quests do
        local quest = guide.quests[q]
        local ids = chainIds(quest)
        local closed = false
        if type(quest.closedBy) == "table" then
            for c = 1, #quest.closedBy do
                if done[quest.closedBy[c]] then
                    closed = true
                    break
                end
            end
        end
        -- The other centaur alliance stays off this card once that side is
        -- turned in. A quest already in the log stays listed.
        if not closed and not flagged(logged, ids) and centaurSkipped(quest.id, done) then
            closed = true
        end
        -- Seeking the Kor Gem is only offered while A Moon-Kissed Blade is in
        -- the log. Level and avoid filters do not hide the step; they only
        -- stop auto-grab.
        local korWaiting = quest.id == 95042 and not flagged(logged, ids) and not flagged(done, { 95036 })
            and not flagged(logged, { 95036 })
        if not closed and not korWaiting and questOpen(quest, player) and not flagged(done, ids) and not JustLevelGuides.QuestItemDone(quest)
            and afterReady(guide, quest, done, logged) then
            open[#open + 1] = quest
            -- Standing-gated and drop-started quests stay listed, but they do
            -- not hold the repeatable turn-ins the player can do now.
            if guide.reputation and not quest.repeatable and not quest.optional then
                uniqueOpen = true
            end
        end
    end
    local steps = {}
    if not guide.reputation then
        local i = 1
        while i <= #open do
            local together = open[i].together
            if together and open[i + 1] and open[i + 1].together == together then
                -- Quests done on one trip: every pickup, then every
                -- objective, then every turn-in.
                local chunk = {}
                while open[i] and open[i].together == together do
                    appendQuestSteps(chunk, guide, open[i], player, logged, ready, done)
                    i = i + 1
                end
                for p = 1, #STEP_PHASES do
                    local phase = STEP_PHASES[p]
                    for s = 1, #chunk do
                        if stepPhase(chunk[s].kind) == phase then
                            steps[#steps + 1] = chunk[s]
                        end
                    end
                end
            else
                appendQuestSteps(steps, guide, open[i], player, logged, ready, done)
                i = i + 1
            end
        end
        -- The blade cannot be turned in until the Kor Gem quest is done. When
        -- the blade turn-in is on the list, the Kor Gem steps move in front of it.
        local turninAt, kor = nil, {}
        for i = 1, #steps do
            local step = steps[i]
            if step.questId == 95042 then
                kor[#kor + 1] = step
            elseif step.questId == 95036 and step.kind == "turnin" and not turninAt then
                turninAt = i
            end
        end
        if #kor > 0 and turninAt then
            local kept = {}
            for i = 1, #steps do
                if steps[i].questId ~= 95042 then
                    kept[#kept + 1] = steps[i]
                end
            end
            local insertAt = nil
            for i = 1, #kept do
                if kept[i].questId == 95036 and kept[i].kind == "turnin" then
                    insertAt = i
                    break
                end
            end
            local ordered = {}
            for i = 1, insertAt - 1 do
                ordered[#ordered + 1] = kept[i]
            end
            for i = 1, #kor do
                ordered[#ordered + 1] = kor[i]
            end
            for i = insertAt, #kept do
                ordered[#ordered + 1] = kept[i]
            end
            steps = ordered
        end
        return steps
    end
    local origin = placeOrigin(player)
    local function guideYards(from, to)
        if JustLevelTravel and type(JustLevelTravel.RankYards) == "function" then
            return JustLevelTravel.RankYards(from, to)
        end
        if not from or not to or not from.map or not to.map or not from.x or not to.x then
            return 2400
        end
        if from.map ~= to.map then
            return 100000
        end
        local dx = from.x - to.x
        local dy = (from.y or 0) - (to.y or 0)
        return math.sqrt(dx * dx + dy * dy) * 10000
    end
    local function nearest(list, from)
        if origin and #list > 1 then
            return JustLevelFilter.NearestPath(list, from or origin, guideYards, #list)
        end
        return list
    end
    -- The Commission has to be worn before Scourgestones drop, so it stays
    -- ahead of the other Argent Dawn steps you can do now.
    local function takeCommission(list)
        local lead, rest = {}, {}
        if guide.id ~= "argent-dawn" then
            return lead, list
        end
        for s = 1, #list do
            local questId = list[s].questId
            if questId == 5401 or questId == 5405 or questId == 5503 then
                lead[#lead + 1] = list[s]
            else
                rest[#rest + 1] = list[s]
            end
        end
        return lead, rest
    end
    local buckets = { pickup = {}, work = {}, turnin = {} }
    local now, later = {}, { pickup = {}, work = {}, turnin = {} }
    for i = 1, #open do
        local quest = open[i]
        if not (quest.repeatable and uniqueOpen) then
            local chunk = {}
            appendQuestSteps(chunk, guide, quest, player, logged, ready, done)
            local ids = chainIds(quest)
            local inLog = flagged(logged, ids)
            local isReady = flagged(ready, ids)
            local hasWork = false
            for s = 1, #chunk do
                if stepPhase(chunk[s].kind) == "work" then
                    hasWork = true
                end
            end
            for s = 1, #chunk do
                local step = chunk[s]
                local phase = stepPhase(step.kind)
                buckets[phase][#buckets[phase] + 1] = step
                local current = false
                if not inLog then
                    current = phase == "pickup"
                elseif isReady or not hasWork then
                    current = phase == "turnin"
                else
                    current = phase == "work"
                end
                if current then
                    now[#now + 1] = step
                else
                    later[phase][#later[phase] + 1] = step
                end
            end
        end
    end
    if origin then
        local lead, rest = takeCommission(now)
        rest = nearest(rest, origin)
        for s = 1, #lead do
            steps[#steps + 1] = lead[s]
        end
        for s = 1, #rest do
            steps[#steps + 1] = rest[s]
        end
        local from = steps[#steps] or origin
        for _, phase in ipairs({ "pickup", "work", "turnin" }) do
            local bucket = nearest(later[phase], from)
            for s = 1, #bucket do
                steps[#steps + 1] = bucket[s]
            end
            from = steps[#steps] or from
        end
        return steps
    end
    for _, phase in ipairs({ "pickup", "work", "turnin" }) do
        local lead, bucket = takeCommission(buckets[phase])
        if phase ~= "pickup" then
            lead, bucket = {}, buckets[phase]
        end
        for s = 1, #lead do
            steps[#steps + 1] = lead[s]
        end
        for s = 1, #bucket do
            steps[#steps + 1] = bucket[s]
        end
    end
    return steps
end

-- Lowest-level chain this character has not finished.
function JustLevelGuides.NextClass(player, done)
    local rows = JustLevelGuides.Query("", player, done)
    local best
    for i = 1, #rows do
        local guide = rows[i].guide
        if guide and guide.class and guide.quests and not guide.lockpick and not JustLevelGuides.IsFinished(guide, player, done) then
            if not best or guide.level < best.level then
                best = guide
            end
        end
    end
    return best and best.id
end

function JustLevelGuides.Place(guide, key, questId, title, detail, kind, where, level, xp)
    local spot = copyPlace(where)
    spot.key = key
    spot.questId = questId
    spot.title = title
    spot.detail = detail
    spot.kind = kind
    spot.xp = xp or 0
    spot.questLevel = level
    spot.workSeconds = 30
    spot.guide = guide
    if where and where.npcId then
        spot.npcId = where.npcId
    end
    if where and type(where.where) == "string" and where.where ~= "" and where.target ~= false
        and (kind == "pickup" or kind == "turnin" or kind == "talk" or kind == "kill") then
        spot.targets = { { npcId = where.npcId, name = where.where } }
    end
    if kind == "kill" or kind == "item" or kind == "object" then
        spot.hold = true
        spot.radius = 45
        spot.stopKind = "objective"
    elseif kind == "pickup" then
        spot.hold = false
        spot.stopKind = "pickup"
    else
        spot.hold = false
        spot.stopKind = "turnin"
    end
    return spot
end

function JustLevelGuides.SideOf(faction)
    return (faction == "Horde") and "Horde" or "Alliance"
end

local function completionSet(done, ids)
    if type(done) == "table" then
        return done
    end
    local set = {}
    for i = 1, #(ids or {}) do
        local questId = ids[i]
        local yes
        if type(done) == "function" then
            yes = done(questId)
        else
            yes = JustLevelGuides.QuestCompleted(questId)
        end
        if yes then
            set[questId] = true
        end
    end
    return set
end

-- Answers from the client, kept until the spellbook changes. Opening the
-- guide list asks once per spell instead of once per card.
local knownSpells = {}

function JustLevelGuides.ForgetSpells()
    knownSpells = {}
end

local function askSpellKnown(spellId)
    if C_SpellBook and C_SpellBook.IsSpellKnown then
        local ok, known = pcall(C_SpellBook.IsSpellKnown, spellId)
        if ok then
            return true, known and true or false
        end
    end
    if IsPlayerSpell then
        local ok, known = pcall(IsPlayerSpell, spellId)
        if ok then
            return true, known and true or false
        end
    end
    return false, false
end

function JustLevelGuides.KnowsSpell(spellId)
    if type(spellId) ~= "number" or spellId <= 0 then
        return false
    end
    local cached = knownSpells[spellId]
    if cached ~= nil then
        return cached
    end
    local asked, known = askSpellKnown(spellId)
    if not asked then
        return false
    end
    knownSpells[spellId] = known
    return known
end

-- The spell drawn beside the class icon. Already knowing it finishes the card.
function JustLevelGuides.SpellFinished(guide)
    local reward = type(guide) == "table" and guide.reward
    if type(reward) ~= "table" or reward.kind ~= "spell" then
        return false
    end
    return JustLevelGuides.KnowsSpell(reward.id)
end

-- Forever keys live on the keyring (bag -1). A count of zero still walks the
-- backpack, equipped bags, and that keyring, because the key can sit there
-- when the item count has not caught up.
local function heldItemCount(itemId)
    local slotsFn = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local idFn = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
    if type(slotsFn) ~= "function" or type(idFn) ~= "function" then
        return 0
    end
    local keyring = -1
    if Enum and Enum.BagIndex and type(Enum.BagIndex.Keyring) == "number" then
        keyring = Enum.BagIndex.Keyring
    elseif type(KEYRING_CONTAINER) == "number" then
        keyring = KEYRING_CONTAINER
    end
    local bags = { 0, 1, 2, 3, 4, keyring }
    local count = 0
    for b = 1, #bags do
        local bag = bags[b]
        local okSlots, slots = pcall(slotsFn, bag)
        slots = okSlots and tonumber(slots) or 0
        if slots < 0 then
            slots = 0
        elseif slots > 40 then
            slots = 40
        end
        for slot = 1, slots do
            local ok, id = pcall(idFn, bag, slot)
            local same = false
            if ok then
                local compared, equal = pcall(function()
                    return id == itemId
                end)
                same = compared and equal
            end
            if same then
                count = count + 1
            end
        end
    end
    return count
end

-- True when the character already holds this item id (bags, bank, or keyring).
-- `need` defaults to 1; Tears of Anguish and similar stacks pass a higher count.
function JustLevelGuides.HasItem(itemId, need)
    itemId = tonumber(itemId)
    need = tonumber(need) or 1
    if not itemId or itemId <= 0 or need <= 0 then
        return false
    end
    local count = JustLevelFilter.ItemCount and JustLevelFilter.ItemCount(itemId, true) or 0
    if count >= need then
        return true
    end
    return heldItemCount(itemId) >= need
end

-- A quest row can finish by inventory instead of (or as well as) a quest flag.
function JustLevelGuides.QuestItemDone(quest)
    if type(quest) ~= "table" or not quest.doneItem then
        return false
    end
    return JustLevelGuides.HasItem(quest.doneItem, quest.doneCount)
end

-- A key, or a card with itemFinishes, ends when the reward item is held.
-- finishItems lists alternate rewards, such as Linken's Sword of Mastery or
-- Spirit of Aquementas.
function JustLevelGuides.HasFinishItem(guide)
    if type(guide) ~= "table" or not (guide.key or guide.itemFinishes) then
        return false
    end
    if not JustLevelGuides.HasItem then
        return false
    end
    if guide.item and JustLevelGuides.HasItem(guide.item) then
        return true
    end
    local extra = guide.finishItems
    if type(extra) ~= "table" then
        return false
    end
    for i = 1, #extra do
        if JustLevelGuides.HasItem(extra[i]) then
            return true
        end
    end
    return false
end

-- Faction, race, class, and profession decide whether a chain quest is this
-- character's. Skill windows only hide a practice row for now.
function JustLevelGuides.QuestBelongs(quest, player)
    if type(quest) ~= "table" then
        return false
    end
    player = player or {}
    if quest.faction and player.faction and quest.faction ~= player.faction then
        return false
    end
    if quest.races and player.race and not raceListed(quest.races, player.race) then
        return false
    end
    local class = player.class
    if quest.class and class and quest.class ~= class then
        return false
    end
    if quest.classes and class then
        local ok = false
        for i = 1, #quest.classes do
            if quest.classes[i] == class then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    end
    if quest.profession and type(player.professions) == "table" and type(player.professions[quest.profession]) ~= "table" then
        return false
    end
    return true
end

-- A practice band the guide has already moved past counts as finished.
function JustLevelGuides.QuestPracticeDone(quest, player)
    if type(quest) ~= "table" or type(player) ~= "table" then
        return false
    end
    if quest.needLearned and type(player.lockpickingMax) == "number" and player.lockpickingMax > 0 then
        return true
    end
    local skill = player.lockpicking
    if type(skill) == "number" and quest.skillBelow and skill >= quest.skillBelow then
        return true
    end
    if player.zoramStrand and (quest.starterPractice or quest.awayPractice) then
        return true
    end
    return false
end

-- Whole-chain step count. Completed quests, practice already passed, and the
-- pickup or objectives already behind the player stay in the total.
-- done, logged, and ready are quest-id sets. Nil asks the caller to fill them.
function JustLevelGuides.CountChainProgress(guideId, player, done, logged, ready)
    guideId = JustLevelGuides.Canonical(guideId)
    local guide = JustLevelGuides.ById(guideId)
    if type(guide) ~= "table" or guide.id ~= guideId or type(guide.quests) ~= "table" then
        return nil
    end
    player = player or (JustLevelGuides.Player and JustLevelGuides.Player()) or {}
    if not JustLevelGuides.Matches(guide, player) then
        return 0, 0
    end
    if guide.faction and player.faction and guide.faction ~= player.faction then
        return 0, 0
    end
    done = done or {}
    logged = logged or {}
    ready = ready or {}
    local guideDone = false
    if JustLevelGuides.SpellFinished and JustLevelGuides.SpellFinished(guide) then
        guideDone = true
    elseif JustLevelGuides.HasFinishItem and JustLevelGuides.HasFinishItem(guide) then
        guideDone = true
    elseif guide.lockpick and type(player.lockpicking) == "number" and player.lockpicking >= 300 then
        guideDone = true
    end
    local total, completed = 0, 0
    for q = 1, #guide.quests do
        local quest = guide.quests[q]
        if JustLevelGuides.QuestBelongs(quest, player) then
            local ids = chainIds(quest)
            local closed = false
            if type(quest.closedBy) == "table" and not flagged(done, ids) then
                for c = 1, #quest.closedBy do
                    if done[quest.closedBy[c]] then
                        closed = true
                        break
                    end
                end
            end
            if not closed and not flagged(done, ids) and not flagged(logged, ids)
                and centaurSkipped(quest.id, done) then
                closed = true
            end
            if not closed then
                local steps = {}
                appendQuestSteps(steps, guide, quest, player, {}, {}, {})
                local n = 0
                for s = 1, #steps do
                    if not JustLevelGuides.IsInstanceEntry(steps[s]) then
                        n = n + 1
                    end
                end
                if #steps < 1 then
                    n = 1
                end
                total = total + n
                local questDone = guideDone or flagged(done, ids) or JustLevelGuides.QuestItemDone(quest)
                    or JustLevelGuides.QuestPracticeDone(quest, player)
                if questDone then
                    completed = completed + n
                elseif flagged(ready, ids) then
                    if n > 1 then
                        completed = completed + (n - 1)
                    end
                elseif flagged(logged, ids) and n > 1 then
                    completed = completed + 1
                end
            end
        end
    end
    if completed > total then
        completed = total
    end
    return completed, total
end

-- A chain is finished when every quest the character has to turn in is turned in.
-- A class card is also finished when the character already knows the spell it
-- teaches. A key card finishes when the key item is already in bags or bank.
-- Attune cards with itemFinishes do the same for their reward item.
-- Faction splits count the side this character walks, which is the
-- same end the step list uses. done is a questId set, a function, or nil to
-- ask the log. A profession is finished once its skill cap is 300. A dungeon
-- is finished once its guide has cleared its quests. Guides without a fixed
-- chain, such as Leveling, stay unfinished.
function JustLevelGuides.IsFinished(guide, player, done)
    if type(guide) ~= "table" then
        return false
    end
    if guide.dungeon then
        return JustLevelData and JustLevelData.DungeonFinished and JustLevelData.DungeonFinished(guide.id) or false
    end
    if guide.profession then
        local known = type(player) == "table" and player.professions
        if type(known) ~= "table" then
            return false
        end
        local skill = known[guide.profession]
        if type(skill) ~= "table" then
            return false
        end
        return (tonumber(skill.maxRank) or 0) >= 300
    end
    if JustLevelGuides.HasFinishItem(guide) then
        return true
    end
    if type(guide.quests) == "table" and #guide.quests > 0 then
        if JustLevelGuides.SpellFinished(guide) then
            return true
        end
        if guide.lockpick then
            local skill = type(player) == "table" and tonumber(player.lockpicking)
            if not skill or skill < 300 then
                return false
            end
        end
        local ids = {}
        for q = 1, #guide.quests do
            local group = chainIds(guide.quests[q])
            for i = 1, #group do
                local questId = group[i]
                -- Drop-only key guides use a negative sentinel. Skip it so
                -- owning the key (above) is what finishes the card in-game.
                if type(questId) == "number" and questId > 0 then
                    ids[#ids + 1] = questId
                end
            end
        end
        local set = completionSet(done, ids)
        local any = false
        for q = 1, #guide.quests do
            local quest = guide.quests[q]
            if quest.faction and player and player.faction and quest.faction ~= player.faction then
                -- Other faction's step does not block finish.
            elseif quest.races and player and player.race and not raceListed(quest.races, player.race) then
                -- Another race's breadcrumb does not block finish.
            elseif quest.needSkill or quest.skillBelow or quest.needLearned then
                -- A lockpicking band stays open until the skill reaches 300.
            elseif quest.repeatable then
                -- A repeatable turn-in stays available after the unique quests.
            elseif guide.reputation and player and not questOpen(quest, player) then
                -- Another class or a missing profession does not block finish.
            elseif JustLevelGuides.QuestItemDone(quest) then
                any = true
            elseif centaurSkipped(quest.id, done) then
                -- The other centaur alliance does not block finish.
            else
                local group = chainIds(quest)
                local positive = {}
                for i = 1, #group do
                    if type(group[i]) == "number" and group[i] > 0 then
                        positive[#positive + 1] = group[i]
                    end
                end
                if #positive > 0 then
                    any = true
                    if not flagged(set, positive) then
                        return false
                    end
                elseif quest.doneItem then
                    any = true
                    return false
                end
            end
        end
        return any
    end
    local chain = JustLevelGuides.QUESTS[guide.id]
    if not chain then
        return false
    end
    local faction = player and player.faction
    return #JustLevelGuides.Steps(guide.id, faction, completionSet(done, chain), {}) == 0
end

function JustLevelGuides.Steps(id, faction, done, logged)
    if id == JustLevelGuides.SLEEPING_BAG then
        return JustLevelGuides.SleepingBag(faction, done, logged)
    end
    if id == JustLevelGuides.KNAPSACK then
        return JustLevelGuides.Knapsack(faction, done, logged)
    end
    if id == JustLevelGuides.DISCS then
        return JustLevelGuides.Discs(faction, done, logged)
    end
    if id == JustLevelGuides.DEMON then
        return JustLevelGuides.Demon(faction, done, logged)
    end
    if id == JustLevelGuides.RED_BAG then
        return JustLevelGuides.RedBag(faction, done, logged)
    end
    if id == JustLevelGuides.POST then
        return JustLevelGuides.Post(faction, done, logged)
    end
    return {}
end

-- Rows for the Skipped quests settings tab.
JustLevelGuides.Skipped = {}

function JustLevelGuides.Skipped.Note(notes, step, on)
    if type(notes) ~= "table" or type(step) ~= "table" or type(step.key) ~= "string" or step.key == "" then
        return
    end
    if on then
        local id = tonumber(step.questId)
        notes[step.key] = {
            questId = (id and id > 0) and id or nil,
            title = type(step.title) == "string" and step.title or nil,
        }
    else
        notes[step.key] = nil
    end
end

-- The quest a saved skip key belongs to, or nil for a step with no quest.
function JustLevelGuides.Skipped.Owner(key, owners)
    if type(key) == "number" then
        return key
    end
    if type(key) ~= "string" then
        return nil
    end
    local known = owners and owners[key]
    if type(known) == "table" then
        local id = tonumber(known.questId)
        return (id and id > 0) and id or nil
    end
    local id = tonumber(key) or tonumber(key:match("^(%d+):"))
    if id and id > 0 then
        return id
    end
    local guideId, nested = key:match("^([^:]+):(%d+):")
    if guideId and JustLevelGuides.ById(guideId).id == guideId then
        return tonumber(nested)
    end
    return nil
end

function JustLevelGuides.Skipped.Owners(notes, steps, faction)
    local owners = {}
    for id in pairs(JustLevelGuides.QUESTS) do
        local list = JustLevelGuides.Steps(id, faction or "Alliance", {}, {})
        for i = 1, #list do
            local step = list[i]
            if type(step) == "table" and type(step.key) == "string" then
                owners[step.key] = { questId = step.questId, title = step.title }
            end
        end
    end
    if type(notes) == "table" then
        for key, note in pairs(notes) do
            owners[key] = note
        end
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and type(step.key) == "string" then
            owners[step.key] = { questId = step.questId, title = step.title }
        end
    end
    return owners
end

function JustLevelGuides.Skipped.KeyTitle(key)
    local dungeonId = key:match("^enter:(.+)$")
    local dungeon = dungeonId and JustLevelGuides.DungeonById(dungeonId)
    if dungeon then
        return "Enter " .. dungeon.name
    end
    if key:match("^flight:") then
        return "Flight path"
    end
    local profession = key:match("^prof%-([^%-]+)")
    if profession then
        return profession .. " step"
    end
    return key
end

-- One row per skipped quest, then one per capital-city quest the rule hides.
-- `opts` holds skip, notes, steps, faction, capital (ids), shown, nameOf, done.
function JustLevelGuides.Skipped.Rows(opts)
    local skipped = JustLevelGuides.Skipped
    local skip = type(opts.skip) == "table" and opts.skip or {}
    local nameOf = opts.nameOf or function(id) return "Quest " .. id end
    local done = opts.done or function() return false end
    local owners = skipped.Owners(opts.notes, opts.steps, opts.faction)
    local byId, rows = {}, {}
    for key, on in pairs(skip) do
        if on then
            local id = skipped.Owner(key, owners)
            if id then
                local row = byId[id]
                if not row then
                    row = { kind = "skip", questId = id, title = nameOf(id), keys = {} }
                    byId[id] = row
                    if not done(id) then
                        rows[#rows + 1] = row
                    end
                end
                row.keys[#row.keys + 1] = key
            elseif type(key) == "string" then
                local note = owners[key]
                local title = type(note) == "table" and note.title or nil
                rows[#rows + 1] = { kind = "skip", title = title or skipped.KeyTitle(key), keys = { key } }
            end
        end
    end
    local shown = type(opts.shown) == "table" and opts.shown or {}
    for i = 1, #(opts.capital or {}) do
        local id = opts.capital[i]
        if not done(id) then
            local row = byId[id]
            if row then
                row.capital = true
                row.shown = shown[id] and true or false
            else
                rows[#rows + 1] = { kind = "capital", questId = id, title = nameOf(id), keys = {},
                    capital = true, shown = shown[id] and true or false }
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.kind ~= b.kind then
            return a.kind == "skip"
        end
        if a.title ~= b.title then
            return a.title < b.title
        end
        return tostring(a.questId or a.keys[1]) < tostring(b.questId or b.keys[1])
    end)
    return rows
end

-- Clear one skipped row and the chain steps that were skipped with it.
function JustLevelGuides.Skipped.Unskip(row, skip, notes, nextOf, steps, faction)
    if type(row) ~= "table" or type(skip) ~= "table" then
        return
    end
    local cleared = {}
    if row.questId then
        cleared[row.questId] = true
        local dependents = JustLevelFilter.DependentQuestIds(row.questId, nextOf, steps)
        for i = 1, #dependents do
            cleared[dependents[i]] = true
        end
    end
    local owners = JustLevelGuides.Skipped.Owners(notes, steps, faction)
    local drop = {}
    for key in pairs(skip) do
        local id = JustLevelGuides.Skipped.Owner(key, owners)
        if id and cleared[id] then
            drop[#drop + 1] = key
        end
    end
    for i = 1, #(row.keys or {}) do
        drop[#drop + 1] = row.keys[i]
    end
    for i = 1, #drop do
        skip[drop[i]] = nil
        if type(notes) == "table" then
            notes[drop[i]] = nil
        end
    end
end

-- Apply a row's button. Returns true when the capital-city choices changed.
function JustLevelGuides.Skipped.Toggle(row, opts)
    if type(row) ~= "table" then
        return false
    end
    if row.kind == "skip" then
        JustLevelGuides.Skipped.Unskip(row, opts.skip, opts.notes, opts.nextOf, opts.steps, opts.faction)
    end
    if not (row.capital and row.questId and type(opts.shown) == "table") then
        return false
    end
    if row.kind == "capital" and row.shown then
        opts.shown[row.questId] = nil
    else
        opts.shown[row.questId] = true
    end
    return true
end

-- Group skipped rows by starting zone. Zones run A to Z, and rows with no
-- zone come last. Inside a zone, lower levels come first, then names.
-- `factsOf` returns a table with zone and level for a quest id.
function JustLevelGuides.Skipped.Groups(rows, factsOf)
    local groups, byZone, unknown = {}, {}, { name = "Unknown zone", rows = {}, unknown = true }
    for i = 1, #(rows or {}) do
        local row = rows[i]
        local info = row.questId and factsOf and factsOf(row.questId) or nil
        local zone = type(info) == "table" and info.zone or nil
        row.level = type(info) == "table" and tonumber(info.level) or nil
        local group = unknown
        if type(zone) == "string" and zone ~= "" then
            group = byZone[zone]
            if not group then
                group = { name = zone, rows = {} }
                byZone[zone] = group
                groups[#groups + 1] = group
            end
        end
        group.rows[#group.rows + 1] = row
    end
    table.sort(groups, function(a, b)
        local x, y = a.name:lower(), b.name:lower()
        if x ~= y then
            return x < y
        end
        return a.name < b.name
    end)
    if #unknown.rows > 0 then
        groups[#groups + 1] = unknown
    end
    local function order(a, b)
        if a.level ~= b.level then
            if not a.level or not b.level then
                return a.level ~= nil
            end
            return a.level < b.level
        end
        local x, y = tostring(a.title or ""):lower(), tostring(b.title or ""):lower()
        if x ~= y then
            return x < y
        end
        return tostring(a.questId or (a.keys and a.keys[1])) < tostring(b.questId or (b.keys and b.keys[1]))
    end
    for i = 1, #groups do
        table.sort(groups[i].rows, order)
    end
    return groups
end
