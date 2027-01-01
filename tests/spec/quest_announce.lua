-- Party chat quest-complete announcements. Default off, default format, link, edit.

check("quest complete party announcements start off", (function()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    return main:find("announceQuestComplete = false", 1, true) ~= nil
end)())

check("the default quest complete format is completed -questlink- (JustLevel)",
    JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT == "completed -questlink- (JustLevel)"
    and (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find('announceQuestCompleteFormat = "completed -questlink- (JustLevel)"', 1, true) ~= nil
    end)())

check("a missing format starts as completed -questlink- (JustLevel)",
    JustLevelFilter.QuestCompleteAnnounceFormat(nil, nil) == "completed -questlink- (JustLevel)")

check("an empty unedited format starts as completed -questlink- (JustLevel)",
    JustLevelFilter.QuestCompleteAnnounceFormat("", nil) == "completed -questlink- (JustLevel)")

check("a blank format the player typed stays blank",
    JustLevelFilter.QuestCompleteAnnounceFormat("", true) == "")

check("an edited format is kept",
    JustLevelFilter.QuestCompleteAnnounceFormat("done -questlink-", true) == "done -questlink-")

check("a blank format saved before the seed starts as the default line",
    JustLevelFilter.QuestCompleteAnnounceFormat("", true, false) == "completed -questlink- (JustLevel)"
    and JustLevelFilter.QuestCompleteAnnounceFormat("", nil, false) == "completed -questlink- (JustLevel)")

check("a custom format saved before the seed is kept",
    JustLevelFilter.QuestCompleteAnnounceFormat("done -questlink-", true, false) == "done -questlink-")

check("the default format stays quiet while the option is off",
    JustLevelFilter.QuestCompleteAnnounceMessage(false, nil, "|cffffff00|Hquest:123:10|h[A Test Quest]|h|r") == nil)

check("quest link substitution fills the default format",
    JustLevelFilter.QuestCompleteAnnounceMessage(
        true,
        JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT,
        "|cffffff00|Hquest:123:10|h[A Test Quest]|h|r"
    ) == "completed |cffffff00|Hquest:123:10|h[A Test Quest]|h|r (JustLevel)")

check("an edited format replaces -questlink- and keeps the rest",
    JustLevelFilter.QuestCompleteAnnounceMessage(
        true,
        "done -questlink-",
        "|cffffff00|Hquest:99:5|h[Edited Quest]|h|r"
    ) == "done |cffffff00|Hquest:99:5|h[Edited Quest]|h|r")

check("a blank format sends nothing",
    JustLevelFilter.QuestCompleteAnnounceMessage(true, "   ", "|cffffff00|Hquest:1:1|h[Q]|h|r") == nil
    and JustLevelFilter.QuestCompleteAnnounceMessage(true, "", "|cffffff00|Hquest:1:1|h[Q]|h|r") == nil)

check("options expose the announce checkbox, channel list, format box, and test button", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find('placeCheck(shareHint, "Quest Complete announcements", "announceQuestComplete"', 1, true) ~= nil
        and ui:find('"Quest Complete announcements in"', 1, true) ~= nil
        and ui:find('label = "Party Chat"', 1, true) ~= nil
        and ui:find('label = "Print Message"', 1, true) ~= nil
        and ui:find('CreateFrame("EditBox", "JustLevelQuestCompleteFormat"', 1, true) ~= nil
        and ui:find('CreateFrame("EditBox", "JustLevelQuestObjectiveFormat"', 1, true) ~= nil
        and ui:find('objectiveLabel:SetText("Objective format")', 1, true) ~= nil
        and ui:find('CreateFrame("Button", "JustLevelQuestCompleteTest"', 1, true) ~= nil
        and ui:find('testButton:SetText("Test")', 1, true) ~= nil
        and ui:find("JustLevel.TestQuestCompleteAnnounce()", 1, true) ~= nil
        and ui:find("formatBox:SetCursorPosition(0)", 1, true) ~= nil
        and ui:find("showFormatStartSoon", 1, true) ~= nil
        and ui:find("db.announceQuestCompleteFormat = text", 1, true) ~= nil
        and ui:find("db.announceQuestObjectiveFormat = text", 1, true) ~= nil
        and ui:find("formatReady = true", 1, true) ~= nil
        and ui:find("if not formatReady or not formatTyped then", 1, true) ~= nil
        and ui:find("announceQuestCompleteFormatSeed", 1, true) ~= nil
        and ui:find("announceQuestObjectiveFormatSeed", 1, true) ~= nil
        and ui:find("saveObjectiveBox()", 1, true) ~= nil
end)())

check("a random quest log roll picks that quest",
    JustLevelFilter.QuestCompleteAnnouncePick({ 11, 22, 33 }, 2) == 22
    and JustLevelFilter.QuestCompleteAnnouncePick({}, 1) == nil
    and JustLevelFilter.QuestCompleteAnnouncePick({ 11, 22 }, 9) == 22)

check("the announce channel defaults to Party Chat",
    JustLevelFilter.QuestCompleteAnnounceChannel(nil) == "party"
    and JustLevelFilter.QuestCompleteAnnounceChannel("party") == "party"
    and JustLevelFilter.QuestCompleteAnnounceChannel("print") == "print"
    and (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find('announceQuestCompleteChannel = "party"', 1, true) ~= nil
    end)())

check("a turn-in announces only through the party helper", (function()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    local turnedAt = main:find('if event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" then', 1, true)
    local body = turnedAt and main:sub(turnedAt, turnedAt + 900)
    return body ~= nil
        and body:find("JustLevel.AnnounceQuestComplete(arg1)", 1, true) ~= nil
        and main:find('pcall(send, message, "PARTY")', 1, true) ~= nil
        and main:find("JustLevel.PlayerInPartyChat()", 1, true) ~= nil
        and not main:find('pcall(send, message, "RAID")', 1, true)
        and main:find("JustLevel.WatchQuestObjectiveAnnounce()", 1, true) ~= nil
end)())

check("the default objective complete format is -objective- of -questlink- is complete (JustLevel)",
    JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT == "-objective- of -questlink- is complete (JustLevel)"
    and (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find('announceQuestObjectiveFormat = "-objective- of -questlink- is complete (JustLevel)"', 1, true) ~= nil
            and main:find("QUEST_OBJECTIVE_ANNOUNCE_FORMAT_PREVIOUS", 1, true) ~= nil
            and main:find("announceQuestObjectiveFormatSeed == 2", 1, true) ~= nil
    end)())

check("a missing objective format starts as the default line",
    JustLevelFilter.QuestObjectiveAnnounceFormat(nil, nil) == "-objective- of -questlink- is complete (JustLevel)")

check("an empty unedited objective format starts as the default line",
    JustLevelFilter.QuestObjectiveAnnounceFormat("", nil) == "-objective- of -questlink- is complete (JustLevel)")

check("a blank objective format the player typed stays blank",
    JustLevelFilter.QuestObjectiveAnnounceFormat("", true) == "")

check("an edited objective format is kept",
    JustLevelFilter.QuestObjectiveAnnounceFormat("done -objective-", true) == "done -objective-")

check("a blank objective format saved before the seed starts as the default line",
    JustLevelFilter.QuestObjectiveAnnounceFormat("", true, false) == "-objective- of -questlink- is complete (JustLevel)"
    and JustLevelFilter.QuestObjectiveAnnounceFormat("", nil, false) == "-objective- of -questlink- is complete (JustLevel)")

check("the default objective format stays quiet while the option is off",
    JustLevelFilter.QuestObjectiveAnnounceMessage(
        false,
        nil,
        "Killed 8 Defias Thugs",
        "|cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r"
    ) == nil)

check("objective and quest link fill the default objective format",
    JustLevelFilter.QuestObjectiveAnnounceMessage(
        true,
        JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT,
        "Killed 8 Defias Thugs",
        "|cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r"
    ) == "Killed 8 Defias Thugs of |cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r is complete (JustLevel)")

check("an edited objective format replaces both placeholders and keeps the rest",
    JustLevelFilter.QuestObjectiveAnnounceMessage(
        true,
        "done -objective- for -questlink-",
        "Wolf Meat: 4/4",
        "|cffffff00|Hquest:99:5|h[Edited Quest]|h|r"
    ) == "done Wolf Meat: 4/4 for |cffffff00|Hquest:99:5|h[Edited Quest]|h|r")

check("a blank objective format sends nothing",
    JustLevelFilter.QuestObjectiveAnnounceMessage(true, "   ", "Killed 8 Defias Thugs", "|cffffff00|Hquest:1:1|h[Q]|h|r") == nil
    and JustLevelFilter.QuestObjectiveAnnounceMessage(true, "", "Killed 8 Defias Thugs", "|cffffff00|Hquest:1:1|h[Q]|h|r") == nil)

check("a finished count marks the objective complete",
    JustLevelFilter.QuestObjectiveIsComplete({ text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = false })
    and JustLevelFilter.QuestObjectiveIsComplete({ text = "Use the beacon", finished = true })
    and not JustLevelFilter.QuestObjectiveIsComplete({ text = "Defias Thug slain: 7/8", numFulfilled = 7, numRequired = 8, finished = false }))

check("the first look at a quest records finished objectives and announces nothing", (function()
    local now, newly = JustLevelFilter.QuestObjectiveAnnounceScan(nil, {
        { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true },
        { text = "Defias Messenger slain: 1/5", numFulfilled = 1, numRequired = 5, finished = false },
    })
    return now[1] == true and now[2] == false and #newly == 0
end)())

check("an objective that flips from open to done is listed once", (function()
    local previous = { false, false }
    local now, newly = JustLevelFilter.QuestObjectiveAnnounceScan(previous, {
        { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true },
        { text = "Defias Messenger slain: 1/5", numFulfilled = 1, numRequired = 5, finished = false },
    })
    local againNow, again = JustLevelFilter.QuestObjectiveAnnounceScan(now, {
        { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true },
        { text = "Defias Messenger slain: 1/5", numFulfilled = 1, numRequired = 5, finished = false },
    })
    return now[1] == true and #newly == 1 and newly[1].text == "Defias Thug slain: 8/8"
        and againNow[1] == true and #again == 0
end)())

check("solo play does not use the party announcement",
    JustLevelFilter.QuestCompleteAnnounceInParty(false, false) == false)

check("a raid does not use the party announcement",
    JustLevelFilter.QuestCompleteAnnounceInParty(true, true) == false
    and JustLevelFilter.QuestCompleteAnnounceInParty(false, true) == false)

check("a party uses the announcement",
    JustLevelFilter.QuestCompleteAnnounceInParty(true, false) == true)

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
    if not JustLevel or not JustLevel.AnnounceQuestComplete then
        dofile("JustLevel.lua")
    end
    CreateFrame = previousFrame
    SlashCmdList = previousSlash

    local previousDb = JustLevelDB
    local previousRaid = IsInRaid
    local previousGroup = IsInGroup
    local previousLink = GetQuestLink
    local previousChat = C_ChatInfo
    local previousFrameChat = DEFAULT_CHAT_FRAME
    local sent = {}
    local printed = {}
    JustLevelDB = {
        announceQuestComplete = true,
        announceQuestCompleteFormat = JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT,
        announceQuestCompleteChannel = "party",
    }
    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, message)
            printed[#printed + 1] = message
        end,
    }
    GetQuestLink = function()
        return "|cffffff00|Hquest:42:12|h[Party Quest]|h|r"
    end
    C_ChatInfo = {
        SendChatMessage = function(message, chatType)
            sent[#sent + 1] = { message = message, chatType = chatType }
        end,
    }

    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return false
    end
    sent = {}
    check("AnnounceQuestComplete stays quiet when not in a party",
        JustLevel.AnnounceQuestComplete(42) == false and #sent == 0)

    IsInRaid = function()
        return true
    end
    IsInGroup = function()
        return true
    end
    sent = {}
    check("AnnounceQuestComplete stays quiet in a raid",
        JustLevel.AnnounceQuestComplete(42) == false and #sent == 0)

    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return true
    end
    sent = {}
    check("AnnounceQuestComplete sends Party chat while in a party",
        JustLevel.AnnounceQuestComplete(42) == true
        and #sent == 1
        and sent[1].chatType == "PARTY"
        and sent[1].message == "completed |cffffff00|Hquest:42:12|h[Party Quest]|h|r (JustLevel)")

    JustLevelDB.announceQuestCompleteChannel = "print"
    IsInGroup = function()
        return false
    end
    sent = {}
    printed = {}
    check("Print Message writes the format while solo",
        JustLevel.AnnounceQuestComplete(42) == true
        and #sent == 0
        and printed[1] == "completed |cffffff00|Hquest:42:12|h[Party Quest]|h|r (JustLevel)")

    local previousInfo = C_QuestLog
    local previousRandom = math.random
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 3
        end,
        GetInfo = function(index)
            if index == 1 then
                return { isHeader = true, questID = 0 }
            end
            if index == 2 then
                return { questID = 77, title = "Log Quest" }
            end
            return { questID = 88, title = "Other Quest" }
        end,
    }
    math.random = function()
        return 2
    end
    JustLevelDB.announceQuestComplete = false
    JustLevelDB.announceQuestCompleteFormat = JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT
    printed = {}
    GetQuestLink = function(questId)
        return "|cffffff00|Hquest:" .. tostring(questId) .. ":12|h[Log Quest]|h|r"
    end
    check("Test prints a random quest log link even when announcements are off",
        JustLevel.TestQuestCompleteAnnounce() == true
        and printed[1] == "completed |cffffff00|Hquest:88:12|h[Log Quest]|h|r (JustLevel)")

    C_QuestLog.GetNumQuestLogEntries = function()
        return 0
    end
    printed = {}
    check("Test says when the quest log is empty",
        JustLevel.TestQuestCompleteAnnounce() == false
        and printed[1] == "JustLevel: no quests in the quest log to test.")

    JustLevelDB = previousDb
    IsInRaid = previousRaid
    IsInGroup = previousGroup
    GetQuestLink = previousLink
    C_ChatInfo = previousChat
    DEFAULT_CHAT_FRAME = previousFrameChat
    C_QuestLog = previousInfo
    math.random = previousRandom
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
    if not JustLevel or not JustLevel.WatchQuestObjectiveAnnounce then
        dofile("JustLevel.lua")
    end
    CreateFrame = previousFrame
    SlashCmdList = previousSlash

    local previousDb = JustLevelDB
    local previousRaid = IsInRaid
    local previousGroup = IsInGroup
    local previousLink = GetQuestLink
    local previousChat = C_ChatInfo
    local previousFrameChat = DEFAULT_CHAT_FRAME
    local previousInfo = C_QuestLog
    local sent = {}
    local printed = {}
    local objectives = {
        { text = "Defias Thug slain: 7/8", numFulfilled = 7, numRequired = 8, finished = false },
        { text = "Defias Messenger slain: 1/5", numFulfilled = 1, numRequired = 5, finished = false },
    }
    JustLevel._questObjectiveAnnounce = {}
    JustLevelDB = {
        announceQuestComplete = true,
        announceQuestCompleteFormat = JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT,
        announceQuestObjectiveFormat = JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT,
        announceQuestCompleteChannel = "party",
    }
    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, message)
            printed[#printed + 1] = message
        end,
    }
    GetQuestLink = function()
        return "|cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r"
    end
    C_ChatInfo = {
        SendChatMessage = function(message, chatType)
            sent[#sent + 1] = { message = message, chatType = chatType }
        end,
    }
    C_QuestLog = {
        GetNumQuestLogEntries = function()
            return 1
        end,
        GetInfo = function()
            return { questID = 123, title = "The Defias Brotherhood" }
        end,
        GetQuestObjectives = function()
            return objectives
        end,
    }
    IsInRaid = function()
        return false
    end
    IsInGroup = function()
        return true
    end

    sent = {}
    check("the first objective snapshot does not announce",
        JustLevel.WatchQuestObjectiveAnnounce() == 0 and #sent == 0)

    objectives[1] = { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true }
    sent = {}
    check("a finished objective announces the default objective line in party",
        JustLevel.WatchQuestObjectiveAnnounce() == 1
        and #sent == 1
        and sent[1].chatType == "PARTY"
        and sent[1].message == "Defias Thug slain: 8/8 of |cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r is complete (JustLevel)")

    sent = {}
    check("the same finished objective does not announce again",
        JustLevel.WatchQuestObjectiveAnnounce() == 0 and #sent == 0)

    JustLevelDB.announceQuestObjectiveFormat = "done -objective-"
    objectives[2] = { text = "Defias Messenger slain: 5/5", numFulfilled = 5, numRequired = 5, finished = true }
    sent = {}
    check("an edited objective format is used when the next objective finishes",
        JustLevel.WatchQuestObjectiveAnnounce() == 1
        and sent[1].message == "done Defias Messenger slain: 5/5")

    JustLevelDB.announceQuestComplete = false
    JustLevel._questObjectiveAnnounce = {}
    objectives[1] = { text = "Defias Thug slain: 7/8", numFulfilled = 7, numRequired = 8, finished = false }
    objectives[2] = { text = "Defias Messenger slain: 1/5", numFulfilled = 1, numRequired = 5, finished = false }
    JustLevel.WatchQuestObjectiveAnnounce()
    objectives[1] = { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true }
    sent = {}
    check("objective complete stays quiet while announcements are off",
        JustLevel.WatchQuestObjectiveAnnounce() == 0 and #sent == 0)

    JustLevelDB.announceQuestComplete = true
    JustLevelDB.announceQuestCompleteChannel = "print"
    JustLevelDB.announceQuestObjectiveFormat = JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT
    JustLevel._questObjectiveAnnounce = {}
    objectives[1] = { text = "Defias Thug slain: 7/8", numFulfilled = 7, numRequired = 8, finished = false }
    JustLevel.WatchQuestObjectiveAnnounce()
    objectives[1] = { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true }
    IsInGroup = function()
        return false
    end
    sent = {}
    printed = {}
    check("Print Message writes the objective line while solo",
        JustLevel.WatchQuestObjectiveAnnounce() == 1
        and #sent == 0
        and printed[1] == "Defias Thug slain: 8/8 of |cffffff00|Hquest:123:10|h[The Defias Brotherhood]|h|r is complete (JustLevel)")

    JustLevelDB.announceQuestCompleteChannel = "party"
    JustLevel._questObjectiveAnnounce = {}
    objectives[1] = { text = "Defias Thug slain: 7/8", numFulfilled = 7, numRequired = 8, finished = false }
    JustLevel.WatchQuestObjectiveAnnounce()
    objectives[1] = { text = "Defias Thug slain: 8/8", numFulfilled = 8, numRequired = 8, finished = true }
    IsInRaid = function()
        return true
    end
    IsInGroup = function()
        return true
    end
    sent = {}
    check("objective complete stays quiet in a raid",
        JustLevel.WatchQuestObjectiveAnnounce() == 0 and #sent == 0)

    JustLevelDB = previousDb
    IsInRaid = previousRaid
    IsInGroup = previousGroup
    GetQuestLink = previousLink
    C_ChatInfo = previousChat
    DEFAULT_CHAT_FRAME = previousFrameChat
    C_QuestLog = previousInfo
    JustLevel._questObjectiveAnnounce = nil
end
