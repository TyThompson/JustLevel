-- Automatic party quest share: nearby, pushable, once per member.

check("automatic party share starts off", (function()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    return main:find("autoShare = false", 1, true) ~= nil
        and main:find("if JustLevelDB[key] == nil then", 1, true) ~= nil
end)())
check("options store and label automatic party share", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find('placeCheck(complete, "Share party quests automatically", "autoShare"', 1, true) ~= nil
        and JustLevelUI.OptionHelp.autoShare == "Shares a pushable quest with a nearby grouped member who lacks it."
        and ui:find("Starts off. When it is on, JustLevel shares a pushable quest", 1, true) == nil
end)())
check("quest menu Share and dungeon Share do not read autoShare", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    local shareQuest = ui:match("local function shareQuest%(questId%)\n(.-)\nend")
    local dungeonAt = main:find("function JustLevel.ShareDungeonQuests(guideId)", 1, true)
    local dungeonEnd = dungeonAt and main:find("\nlocal frame = CreateFrame", dungeonAt, true)
    local dungeonShare = dungeonAt and dungeonEnd and main:sub(dungeonAt, dungeonEnd)
    return type(shareQuest) == "string"
        and shareQuest:find("autoShare", 1, true) == nil
        and shareQuest:find("QuestLogPushQuest", 1, true) ~= nil
        and type(dungeonShare) == "string"
        and dungeonShare:find("autoShare", 1, true) == nil
        and dungeonShare:find("QuestUtil.ShareQuest", 1, true) ~= nil
end)())
check("nearby share uses a 10 yard check", JustLevelFilter.PARTY_SHARE_YARDS == 10)
check("10 yards is close enough to share", JustLevelFilter.PartyShareNearby(100, true) == true)
check("just past 10 yards is not nearby", JustLevelFilter.PartyShareNearby(100.01, true) == false)
check("an unchecked distance is not nearby", JustLevelFilter.PartyShareNearby(1, false) == false)
check("a missing distance check is not nearby", JustLevelFilter.PartyShareNearby(1, nil) == false)
check("a party share quest uses a 50 yard check", JustLevelFilter.PARTY_SHARE_QUEST_YARDS == 50)
check("50 yards is close enough to offer the quest", JustLevelFilter.PartyShareQuestNear(50) == true)
check("just past 50 yards does not offer the quest", JustLevelFilter.PartyShareQuestNear(50.01) == false)
check("a missing quest distance does not offer the quest", JustLevelFilter.PartyShareQuestNear(nil) == false)
check("leveling share uses the 50 yard pin", JustLevelFilter.PartyShareNeedsQuestNear(false) == true)
check("an open dungeon guide skips the 50 yard pin", JustLevelFilter.PartyShareNeedsQuestNear(true) == false)
check("a guid keys the member", JustLevelFilter.PartyShareMemberKey("Player-1", "Ann") == "Player-1")
check("a missing guid falls back to the name", JustLevelFilter.PartyShareMemberKey(nil, "Ann-Realm") == "ann")
check("party share runs in a group out of combat and outside",
    JustLevelFilter.PartyShareCanRun(true, false, false) == true)
check("party share stays off solo", JustLevelFilter.PartyShareCanRun(false, false, false) == false)
check("party share stays off in combat", JustLevelFilter.PartyShareCanRun(true, true, false) == false)
check("party share stays off inside an instance on leveling", JustLevelFilter.PartyShareCanRun(true, false, true) == false)
check("an open dungeon guide can share inside an instance", JustLevelFilter.PartyShareCanRun(true, false, true, true) == true)
check("an open dungeon guide still stays off in combat inside an instance", JustLevelFilter.PartyShareCanRun(true, true, true, true) == false)

do
    local tried = {}
    check("a fresh quest and member have not been tried",
        JustLevelFilter.PartyShareAlreadyTried(tried, 153, "Player-1") == false)
    JustLevelFilter.PartyShareMarkTried(tried, 153, "Player-1")
    check("the same quest and member stay tried",
        JustLevelFilter.PartyShareAlreadyTried(tried, 153, "Player-1") == true)
    check("a different member is still open",
        JustLevelFilter.PartyShareAlreadyTried(tried, 153, "Player-2") == false)
    check("a different quest is still open",
        JustLevelFilter.PartyShareAlreadyTried(tried, 42, "Player-1") == false)
end

do
    local previousFrame = CreateFrame
    local previousSlash = SlashCmdList
    SlashCmdList = SlashCmdList or {}
    CreateFrame = CreateFrame or function()
        return {
            RegisterEvent = function() end,
            SetScript = function() end,
        }
    end
    if not JustLevel or not JustLevel.QuestCompleteLogIds then
        dofile("JustLevel.lua")
    end
    if not JustLevel.AutoSharePartyQuests then
        dofile("JustLevelPartyShare.lua")
    end
    CreateFrame = previousFrame
    SlashCmdList = previousSlash

    local previous = {
        db = JustLevelDB,
        group = IsInGroup,
        raid = IsInRaid,
        combat = InCombatLockdown,
        fighting = UnitAffectingCombat,
        inside = IsInInstance,
        info = GetInstanceInfo,
        subgroup = GetNumSubgroupMembers,
        members = GetNumGroupMembers,
        exists = UnitExists,
        guid = UnitGUID,
        name = UnitName,
        same = UnitIsUnit,
        distance = UnitDistanceSquared,
        log = C_QuestLog,
        pushable = GetQuestLogPushable,
        select = SelectQuestLogEntry,
        selection = GetQuestLogSelection,
        push = QuestLogPushQuest,
        time = GetTime,
        abandon = AbandonQuest,
        accept = AcceptQuest,
        link = GetQuestLink,
        chat = DEFAULT_CHAT_FRAME,
        send = C_ChatInfo,
        live = JustLevelFilter.LivePlayerSpot,
        places = JustLevelData and JustLevelData.PartyShareQuestPlaces,
        yardsFn = JustLevelTravel and JustLevelTravel.Yards,
        owns = JustLevelData and JustLevelData.DungeonOwnsQuest,
        dungeonById = JustLevelGuides and JustLevelGuides.DungeonById,
    }

    local shared = {}
    local printed = {}
    local sent = {}
    local abandoned = 0
    local accepted = 0
    local selected = 1
    local now = 10
    local onQuest = {}
    local yards = { party1 = 25, party2 = 400 }
    local pushable = { [153] = true, [42] = false, [77] = true }
    local questYards = { [153] = 40, [42] = 40, [77] = 80 }
    JustLevelData = JustLevelData or {}
    JustLevelFilter.LivePlayerSpot = function()
        return { map = 1429, x = 0.4, y = 0.5, wx = 0, wy = 0, continent = 0 }
    end
    JustLevelData.PartyShareQuestPlaces = function(questId)
        local dist = questYards[questId]
        if type(dist) ~= "number" then
            return {}
        end
        return { { map = 1429, x = 0.4, y = 0.5, yards = dist } }
    end
    JustLevelTravel.Yards = function(_, place)
        return place and place.yards
    end

    JustLevelDB = { guide = "dynamic", autoGrab = true, autoShare = true }
    JustLevel._partyShare = nil
    IsInGroup = function() return true end
    IsInRaid = function() return false end
    InCombatLockdown = function() return false end
    UnitAffectingCombat = function() return false end
    IsInInstance = function() return false end
    GetInstanceInfo = function() return "World", "none" end
    GetNumSubgroupMembers = function() return 2 end
    GetNumGroupMembers = function() return 2 end
    UnitExists = function(unit) return unit == "party1" or unit == "party2" end
    UnitGUID = function(unit)
        if unit == "party1" then return "Player-1" end
        if unit == "party2" then return "Player-2" end
    end
    UnitName = function(unit)
        if unit == "party1" then return "Ann" end
        if unit == "party2" then return "Bob" end
    end
    UnitIsUnit = function() return false end
    UnitDistanceSquared = function(unit)
        local dist = yards[unit]
        if not dist then
            return 0, false
        end
        return dist, true
    end
    C_QuestLog = {
        GetNumQuestLogEntries = function() return 2 end,
        GetInfo = function(index)
            if index == 1 then
                return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
            end
            return { questID = 42, title = "Boars", isHeader = false }
        end,
        GetLogIndexForQuestID = function(questId)
            if questId == 153 then return 1 end
            if questId == 42 then return 2 end
        end,
        IsUnitOnQuest = function(unit, questId)
            return onQuest[unit .. ":" .. questId] == true
        end,
        IsPushableQuest = function(questId)
            return pushable[questId] == true
        end,
    }
    GetQuestLogSelection = function() return selected end
    SelectQuestLogEntry = function(index) selected = index end
    GetQuestLogPushable = function()
        local questId = selected == 1 and 153 or 42
        return pushable[questId] == true
    end
    QuestLogPushQuest = function(index)
        shared[#shared + 1] = index
    end
    GetTime = function() return now end
    AbandonQuest = function() abandoned = abandoned + 1 end
    AcceptQuest = function() accepted = accepted + 1 end
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 42 then
            return "|cff40c040|Hquest:42:5|h[Boars]|h|r"
        end
    end
    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, message)
            printed[#printed + 1] = message
        end,
    }
    C_ChatInfo = {
        SendChatMessage = function(message, chatType)
            sent[#sent + 1] = { message = message, chatType = chatType }
        end,
    }

    JustLevelDB.autoShare = nil
    check("a missing auto share setting does not share",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    JustLevelDB.autoShare = false
    check("auto share off does not share a nearby quest",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    JustLevelDB.autoShare = true
    check("a nearby member without the quest gets one share",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 1)

    C_QuestLog.GetNumQuestLogEntries = function() return 3 end
    C_QuestLog.GetInfo = function(index)
        if index == 1 then
            return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
        end
        if index == 3 then
            return { questID = 77, title = "Far Boars", isHeader = false }
        end
        return { questID = 42, title = "Boars", isHeader = false }
    end
    C_QuestLog.GetLogIndexForQuestID = function(questId)
        if questId == 153 then return 1 end
        if questId == 42 then return 2 end
        if questId == 77 then return 3 end
    end
    GetQuestLogPushable = function()
        local questId = selected == 1 and 153 or (selected == 3 and 77 or 42)
        return pushable[questId] == true
    end
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 42 then
            return "|cff40c040|Hquest:42:5|h[Boars]|h|r"
        end
        if questId == 77 then
            return "|cff40c040|Hquest:77:8|h[Far Boars]|h|r"
        end
    end
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 11
    questYards[153] = 80
    questYards[77] = 40
    check("a far quest in the log is not shared while a nearby quest is",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 3
        and printed[1] == "Sharing |cff40c040|Hquest:77:8|h[Far Boars]|h|r")
    questYards[153] = 50
    questYards[77] = 80
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 12
    check("50 yards still offers the quest you are standing at",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 1)
    questYards[153] = 50.01
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 13
    check("just past 50 yards leaves that quest unshared",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    questYards[153] = nil
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 14
    check("a quest with no measured pin is not shared",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0)

    C_QuestLog.GetNumQuestLogEntries = function() return 2 end
    C_QuestLog.GetInfo = function(index)
        if index == 1 then
            return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
        end
        return { questID = 42, title = "Boars", isHeader = false }
    end
    C_QuestLog.GetLogIndexForQuestID = function(questId)
        if questId == 153 then return 1 end
        if questId == 42 then return 2 end
    end
    GetQuestLogPushable = function()
        local questId = selected == 1 and 153 or 42
        return pushable[questId] == true
    end
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 42 then
            return "|cff40c040|Hquest:42:5|h[Boars]|h|r"
        end
    end
    questYards[153] = 40
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 15
    check("the original nearby share still goes out after the 50 yard checks",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 1)
    check("that share prints the dungeon Sharing line once",
        #printed == 1
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        and #sent == 0)
    check("the far member is not marked by that share",
        JustLevelFilter.PartyShareAlreadyTried(JustLevel.PartyShareState().tried, 153, "Player-1") == true
        and JustLevelFilter.PartyShareAlreadyTried(JustLevel.PartyShareState().tried, 153, "Player-2") == false)
    now = 20
    check("the same quest is not pushed again to that member",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 1 and #printed == 1 and #sent == 0)
    check("a quest the log will not share stays unshared",
        shared[1] == 1 and pushable[42] == false)

    yards.party2 = 64
    now = 30
    check("the same quest can share later to a member who was not nearby",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 2 and shared[2] == 1
        and #printed == 2
        and printed[2] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        and #sent == 0)
    now = 40
    check("that later member is not pushed the same quest again",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 2 and #printed == 2)

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    yards.party1 = 25
    yards.party2 = 400
    onQuest["party1:153"] = true
    now = 50
    check("a nearby member who already has the quest is not shared",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    onQuest["party1:153"] = nil

    JustLevelData = JustLevelData or {}
    JustLevelGuides = JustLevelGuides or {}
    JustLevelGuides.DungeonById = function(id)
        if id == "deadmines" or id == "wailing" then
            return { id = id }
        end
    end
    JustLevelData.DungeonOwnsQuest = function(guideId, questId)
        if guideId == "deadmines" and questId == 77 then
            return true
        end
        if guideId == "wailing" and questId == 88 then
            return true
        end
        return false
    end
    C_QuestLog.GetNumQuestLogEntries = function() return 3 end
    C_QuestLog.GetInfo = function(index)
        if index == 1 then
            return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
        end
        if index == 2 then
            return { questID = 77, title = "The Defias Brotherhood", isHeader = false }
        end
        return { questID = 88, title = "Leaders of the Fang", isHeader = false }
    end
    C_QuestLog.GetLogIndexForQuestID = function(questId)
        if questId == 153 then return 1 end
        if questId == 77 then return 2 end
        if questId == 88 then return 3 end
    end
    pushable[153] = true
    pushable[77] = true
    pushable[88] = true
    GetQuestLogPushable = function()
        local questId = selected == 1 and 153 or (selected == 2 and 77 or 88)
        return pushable[questId] == true
    end
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 77 then
            return "|cff40c040|Hquest:77:18|h[The Defias Brotherhood]|h|r"
        end
        if questId == 88 then
            return "|cff40c040|Hquest:88:18|h[Leaders of the Fang]|h|r"
        end
    end
    questYards[153] = 80
    questYards[77] = 80
    questYards[88] = 80
    JustLevelDB.guide = "dynamic"
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 51
    check("leveling does not share a far dungeon quest",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    questYards[88] = 20
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 51.5
    check("leveling still shares a dungeon quest whose pin is within 50 yards",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 3
        and printed[1] == "Sharing |cff40c040|Hquest:88:18|h[Leaders of the Fang]|h|r")

    JustLevelDB.guide = "deadmines"
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    yards.party1 = 25
    yards.party2 = 400
    now = 52
    check("an open dungeon guide shares its own far quest",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 2
        and printed[1] == "Sharing |cff40c040|Hquest:77:18|h[The Defias Brotherhood]|h|r")

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    pushable[77] = false
    now = 53
    check("an open dungeon guide does not share another dungeon or the rest of the log",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    pushable[77] = true

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    IsInInstance = function() return true, "party" end
    GetInstanceInfo = function() return "The Deadmines", "party" end
    yards.party1 = 25
    yards.party2 = 400
    now = 54
    check("an open dungeon guide inside the instance shares only that guide's quest",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 2
        and printed[1] == "Sharing |cff40c040|Hquest:77:18|h[The Defias Brotherhood]|h|r")

    JustLevelDB.guide = "dynamic"
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 55
    check("leveling does not share inside an instance",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    IsInInstance = function() return false end
    GetInstanceInfo = function() return "World", "none" end

    JustLevelDB.guide = "dynamic"
    C_QuestLog.GetNumQuestLogEntries = function() return 2 end
    C_QuestLog.GetInfo = function(index)
        if index == 1 then
            return { questID = 153, title = "Red Silk Bandanas", isHeader = false }
        end
        return { questID = 42, title = "Boars", isHeader = false }
    end
    C_QuestLog.GetLogIndexForQuestID = function(questId)
        if questId == 153 then return 1 end
        if questId == 42 then return 2 end
    end
    pushable[42] = false
    GetQuestLogPushable = function()
        local questId = selected == 1 and 153 or 42
        return pushable[questId] == true
    end
    GetQuestLink = function(questId)
        if questId == 153 then
            return "|cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        end
        if questId == 42 then
            return "|cff40c040|Hquest:42:5|h[Boars]|h|r"
        end
    end
    questYards[153] = 40

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    InCombatLockdown = function() return true end
    now = 60
    check("combat does not share", JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    InCombatLockdown = function() return false end

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    IsInInstance = function() return true, "party" end
    now = 70
    check("leveling does not share inside an instance with a nearby quest", JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    IsInInstance = function() return false end

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    IsInGroup = function() return false end
    now = 80
    check("solo play does not share", JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    IsInGroup = function() return true end

    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    IsInRaid = function() return true end
    GetNumGroupMembers = function() return 2 end
    UnitExists = function(unit) return unit == "raid1" or unit == "raid2" end
    UnitIsUnit = function(unit, other) return unit == "raid1" and other == "player" end
    UnitGUID = function(unit)
        if unit == "raid2" then return "Player-9" end
        if unit == "raid1" then return "Player-self" end
    end
    UnitDistanceSquared = function(unit)
        if unit == "raid2" then return 16, true end
        return 0, false
    end
    C_QuestLog.IsUnitOnQuest = function() return false end
    now = 90
    check("a raid shares with a nearby member who lacks the quest",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1
        and #printed == 1
        and printed[1] == "Sharing |cff40c040|Hquest:153:15|h[Red Silk Bandanas]|h|r"
        and #sent == 0)

    JustLevelDB.autoShare = false
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    yards.party1 = 25
    yards.party2 = 400
    now = 100
    IsInRaid = function() return false end
    GetNumSubgroupMembers = function() return 2 end
    UnitExists = function(unit) return unit == "party1" or unit == "party2" end
    UnitGUID = function(unit)
        if unit == "party1" then return "Player-1" end
        if unit == "party2" then return "Player-2" end
    end
    UnitDistanceSquared = function(unit)
        local dist = yards[unit]
        if not dist then
            return 0, false
        end
        return dist, true
    end
    C_QuestLog.IsUnitOnQuest = function(unit, questId)
        return onQuest[unit .. ":" .. questId] == true
    end
    check("auto share off still leaves a nearby quest unshared",
        JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
    JustLevelDB.autoShare = true
    JustLevelDB.hideEscorts = true
    JustLevelDB.hideRepeatable = true
    JustLevelDB.hidePvp = true
    JustLevelDB.hideElite = true
    JustLevel._partyShare = nil
    shared = {}
    printed = {}
    sent = {}
    now = 110
    check("auto share on still shares a nearby quest when quest filters are on",
        JustLevel.AutoSharePartyQuests() == 1 and #shared == 1 and shared[1] == 1)

    check("auto share does not abandon or accept", abandoned == 0 and accepted == 0)
    check("auto share leaves quest filters on auto-grab only", (function()
        local shareFile = io.open("JustLevelPartyShare.lua", "r")
        local share = shareFile:read("*a")
        shareFile:close()
        return share:find("QuestLogPushQuest", 1, true) ~= nil
            and share:find("JustLevelUI.SecureCall", 1, true) ~= nil
            and share:find("PartyShareQuestNear", 1, true) ~= nil
            and share:find("PartyShareQuestPlaces", 1, true) ~= nil
            and share:find("DungeonShareLogIds", 1, true) ~= nil
            and share:find("PartyShareNeedsQuestNear", 1, true) ~= nil
            and share:find("AbandonQuest", 1, true) == nil
            and share:find("AcceptQuest", 1, true) == nil
            and share:find("DropBuiltGuides", 1, true) == nil
            and share:find("QuestFilter", 1, true) == nil
            and share:find("hideEscorts", 1, true) == nil
            and share:find("hideRepeatable", 1, true) == nil
            and share:find("hidePvp", 1, true) == nil
            and share:find("hideElite", 1, true) == nil
            and share:find("JustLevelDB.autoShare == true", 1, true) ~= nil
            and share:find("QuestUtil.ShareQuest", 1, true) == nil
    end)())
    check("party share prints Sharing on the local chat frame and does not post party chat", (function()
        local shareFile = io.open("JustLevelPartyShare.lua", "r")
        local share = shareFile:read("*a")
        shareFile:close()
        return share:find('"Sharing " .. link', 1, true) ~= nil
            and share:find("DEFAULT_CHAT_FRAME:AddMessage", 1, true) ~= nil
            and share:find("partySharePrint(questId)", 1, true) ~= nil
            and share:find("SendChatMessage", 1, true) == nil
            and share:find("C_ChatInfo", 1, true) == nil
            and share:find('"PARTY"', 1, true) == nil
            and share:find('"RAID"', 1, true) == nil
            and share:find('"INSTANCE_CHAT"', 1, true) == nil
    end)())
    check("the share scan does not retry a marked member", (function()
        local shareFile = io.open("JustLevelPartyShare.lua", "r")
        local share = shareFile:read("*a")
        shareFile:close()
        return share:find("PartyShareAlreadyTried", 1, true) ~= nil
            and share:find("PartyShareMarkTried", 1, true) ~= nil
            and share:find("the same quest to the same member again", 1, true) ~= nil
    end)())

    JustLevelDB = previous.db
    IsInGroup = previous.group
    IsInRaid = previous.raid
    InCombatLockdown = previous.combat
    UnitAffectingCombat = previous.fighting
    IsInInstance = previous.inside
    GetInstanceInfo = previous.info
    GetNumSubgroupMembers = previous.subgroup
    GetNumGroupMembers = previous.members
    UnitExists = previous.exists
    UnitGUID = previous.guid
    UnitName = previous.name
    UnitIsUnit = previous.same
    UnitDistanceSquared = previous.distance
    C_QuestLog = previous.log
    GetQuestLogPushable = previous.pushable
    SelectQuestLogEntry = previous.select
    GetQuestLogSelection = previous.selection
    QuestLogPushQuest = previous.push
    GetTime = previous.time
    AbandonQuest = previous.abandon
    AcceptQuest = previous.accept
    GetQuestLink = previous.link
    DEFAULT_CHAT_FRAME = previous.chat
    C_ChatInfo = previous.send
    JustLevelFilter.LivePlayerSpot = previous.live
    if JustLevelData then
        JustLevelData.PartyShareQuestPlaces = previous.places
    end
    if JustLevelTravel then
        JustLevelTravel.Yards = previous.yardsFn
    end
    if JustLevelData then
        JustLevelData.DungeonOwnsQuest = previous.owns
    end
    if JustLevelGuides then
        JustLevelGuides.DungeonById = previous.dungeonById
    end
    JustLevel._partyShare = nil
end

do
    if not (JustLevelNS and JustLevelData and JustLevelData.PartyShareQuestPlaces) then
        dofile("JustLevelFlights.lua")
        local ns = JustLevelNS or {}
        assert(loadfile("JustLevelData.lua"))("JustLevel", ns)
        JustLevelNS = ns
    end
    local previousLib = JustLevelNS and JustLevelNS.LibQuestieDB
    local previousLog = C_QuestLog
    local previousComplete = IsQuestComplete
    JustLevelData.Invalidate()
    JustLevelNS.LibQuestieDB = {
        Support = {
            Get = function(name)
                if name ~= "ZoneDB" then
                    return nil
                end
                return {
                    private = {
                        areaIdToUiMapId = "return { [12] = 1429, [38] = 1432 }",
                        areaIdToUiMapIdOverride = "return {}",
                        subZoneToParentZone = "return {}",
                        subZoneToParentZoneOverride = "return {}",
                    },
                }
            end,
        },
        Npc = {
            spawns = function(id)
                if id == 501 then
                    return { [12] = { { 40.0, 50.0 } } }
                end
                if id == 502 then
                    return { [12] = { { 41.0, 51.0 } } }
                end
                return nil
            end,
            name = function(id)
                if id == 501 then return "Bandit" end
                if id == 502 then return "Deputy Willem" end
                return "NPC"
            end,
        },
        Quest = {
            objectives = function(id)
                if id == 783 then
                    return { { { 501 } }, {}, {}, {}, {}, {} }
                end
                return nil
            end,
            finishedBy = function(id)
                if id == 783 then
                    return { { 502 }, {} }
                end
                return nil
            end,
            startedBy = function()
                return nil
            end,
        },
    }
    C_QuestLog = {
        GetQuestObjectives = function(id)
            if id == 783 then
                return {
                    { text = "Bandit slain: 0/8", type = "monster", numFulfilled = 0, numRequired = 8, finished = false },
                }
            end
            return nil
        end,
        IsComplete = function()
            return false
        end,
        ReadyForTurnIn = function()
            return false
        end,
    }
    IsQuestComplete = function()
        return false
    end
    local openPlaces = JustLevelData.PartyShareQuestPlaces(783)
    local sawKill, sawTurnin = false, false
    for i = 1, #openPlaces do
        local place = openPlaces[i]
        if place.map == 1429 and math.abs(place.x - 0.40) < 0.0001 then
            sawKill = true
        end
        if place.map == 1429 and math.abs(place.x - 0.41) < 0.0001 then
            sawTurnin = true
        end
    end
    check("an open quest offers its current objective pin and its turn-in pin",
        sawKill and sawTurnin)

    C_QuestLog.GetQuestObjectives = function(id)
        if id == 783 then
            return {
                { text = "Bandit slain: 8/8", type = "monster", numFulfilled = 8, numRequired = 8, finished = true },
            }
        end
        return nil
    end
    C_QuestLog.IsComplete = function()
        return true
    end
    IsQuestComplete = function()
        return true
    end
    local readyPlaces = JustLevelData.PartyShareQuestPlaces(783)
    local readyKill, readyTurnin = false, false
    for i = 1, #readyPlaces do
        local place = readyPlaces[i]
        if place.map == 1429 and math.abs(place.x - 0.40) < 0.0001 then
            readyKill = true
        end
        if place.map == 1429 and math.abs(place.x - 0.41) < 0.0001 then
            readyTurnin = true
        end
    end
    check("a ready quest offers the turn-in and leaves the finished objective camp",
        readyTurnin and not readyKill)

    C_QuestLog = previousLog
    IsQuestComplete = previousComplete
    if JustLevelNS then
        JustLevelNS.LibQuestieDB = previousLib
    end
    JustLevelData.Invalidate()
end
