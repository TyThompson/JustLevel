-- Automatic party quest share: nearby, pushable, once per member.

check("nearby share uses a 10 yard check", JustLevelFilter.PARTY_SHARE_YARDS == 10)
check("10 yards is close enough to share", JustLevelFilter.PartyShareNearby(100, true) == true)
check("just past 10 yards is not nearby", JustLevelFilter.PartyShareNearby(100.01, true) == false)
check("an unchecked distance is not nearby", JustLevelFilter.PartyShareNearby(1, false) == false)
check("a missing distance check is not nearby", JustLevelFilter.PartyShareNearby(1, nil) == false)
check("a guid keys the member", JustLevelFilter.PartyShareMemberKey("Player-1", "Ann") == "Player-1")
check("a missing guid falls back to the name", JustLevelFilter.PartyShareMemberKey(nil, "Ann-Realm") == "ann")
check("party share runs in a group out of combat and outside",
    JustLevelFilter.PartyShareCanRun(true, false, false) == true)
check("party share stays off solo", JustLevelFilter.PartyShareCanRun(false, false, false) == false)
check("party share stays off in combat", JustLevelFilter.PartyShareCanRun(true, true, false) == false)
check("party share stays off inside an instance", JustLevelFilter.PartyShareCanRun(true, false, true) == false)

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
    local pushable = { [153] = true, [42] = false }

    JustLevelDB = { guide = "dynamic", autoGrab = true }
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

    check("a nearby member without the quest gets one share",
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
    check("an instance does not share", JustLevel.AutoSharePartyQuests() == 0 and #shared == 0 and #printed == 0)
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

    check("auto share does not abandon or accept", abandoned == 0 and accepted == 0)
    check("auto share leaves quest filters on auto-grab only", (function()
        local shareFile = io.open("JustLevelPartyShare.lua", "r")
        local share = shareFile:read("*a")
        shareFile:close()
        return share:find("QuestLogPushQuest", 1, true) ~= nil
            and share:find("JustLevelUI.SecureCall", 1, true) ~= nil
            and share:find("AbandonQuest", 1, true) == nil
            and share:find("AcceptQuest", 1, true) == nil
            and share:find("DropBuiltGuides", 1, true) == nil
            and share:find("QuestFilter", 1, true) == nil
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
    JustLevel._partyShare = nil
end
