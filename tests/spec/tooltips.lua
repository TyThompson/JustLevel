-- Drop-chance tooltips when Questie is not loaded.

if not JustLevelTooltips then
    dofile("JustLevelTooltips.lua")
end

local previousLib = JustLevelNS and JustLevelNS.LibQuestieDB
local previousQuestLog = C_QuestLog
local previousQuestieLoaded = IsAddOnLoaded
local previousCAddOns = C_AddOns
local previousQuestie = Questie

C_AddOns = nil
IsAddOnLoaded = function()
    return false
end
Questie = nil

JustLevelNS.LibQuestieDB = {
    Support = {
        Get = function(name)
            if name == "QuestieClassicItemDrops" then
                return {
                    wowheadData = "return { [5055] = { [3256] = 17.4, [3257] = 9.54 }, [9991] = { [11] = 4 } }",
                    cmangosData = "return { [5055] = { [3256] = 60 }, [7777] = { [22] = 12.5 } }",
                }
            end
            if name == "QuestieItemDropCorrections" then
                return {
                    Era = {
                        [5055] = { [3257] = -1, [5842] = 20 },
                        [8888] = { [33] = -2 },
                    },
                }
            end
            if name == "DropDB" then
                return { correctionKeys = { WOWHEAD = -1, PSERVER = -2 } }
            end
            return nil
        end,
    },
    Quest = {
        name = function(id)
            if id == 890 then
                return "The Missing Orders"
            end
            if id == 891 then
                return "Plain Feathers"
            end
            return nil
        end,
        questLevel = function(id)
            if id == 890 then
                return 12
            end
            if id == 891 then
                return 14
            end
            return nil
        end,
        objectives = function(id)
            if id == 890 then
                return { {}, {}, { { 5055, nil, 10 } } }
            end
            if id == 891 then
                return { {}, {}, { { 9992, nil, 1 } } }
            end
            return nil
        end,
    },
    Item = {
        name = function(id)
            if id == 5055 then
                return "Intact Raptor Horn"
            end
            if id == 9991 then
                return "Speckled Feather"
            end
            if id == 9992 then
                return "Plain Feather"
            end
            return nil
        end,
        npcDrops = function(id)
            if id == 5055 then
                return { 3256, 3257, 5842 }
            end
            if id == 9991 then
                return { 11 }
            end
            if id == 9992 then
                return { 44 }
            end
            return nil
        end,
    },
    Npc = {
        name = function(id)
            local names = {
                [3256] = "Sunscale Scytheclaw",
                [3257] = "Sunscale Lashtail",
                [5842] = "Takk the Leaper",
                [11] = "Young Goretusk",
                [44] = "Mottled Boar",
            }
            return names[id]
        end,
    },
}

C_QuestLog = {
    GetNumQuestLogEntries = function()
        return 2
    end,
    GetInfo = function(i)
        if i == 1 then
            return { questID = 890, title = "The Missing Orders", level = 12 }
        end
        if i == 2 then
            return { questID = 891, title = "Plain Feathers", level = 14 }
        end
        return nil
    end,
    GetQuestObjectives = function(id)
        if id == 890 then
            return {
                { text = "Intact Raptor Horn: 3/10", type = "item", numFulfilled = 3, numRequired = 10, finished = false },
            }
        end
        if id == 891 then
            return {
                { text = "Plain Feather: 0/1", type = "item", numFulfilled = 0, numRequired = 1, finished = false },
            }
        end
        return nil
    end,
}

JustLevelTooltips.ForgetDropTables()

check("a common drop rate rounds to a whole percent", JustLevelTooltips.FormatDropRate(17.4) == "17")
check("a middling drop rate keeps one decimal", JustLevelTooltips.FormatDropRate(9.54) == "9.5")
check("a rare drop rate keeps two decimals", JustLevelTooltips.FormatDropRate(1.254) == "1.25")
check("a very rare drop rate keeps three decimals", JustLevelTooltips.FormatDropRate(0.005) == "0.005")

check("cmangos wins over Wowhead when both list the drop", JustLevelTooltips.DropRate(5055, 3256) == 60)
check("a Wowhead correction uses the Wowhead percent", JustLevelTooltips.DropRate(5055, 3257) == 9.54)
check("a numeric correction is the percent", JustLevelTooltips.DropRate(5055, 5842) == 20)
check("a missing pair has no invented rate", JustLevelTooltips.DropRate(5055, 1) == nil)
check("Wowhead fills in when cmangos has no row", JustLevelTooltips.DropRate(9991, 11) == 4)

local mobLines = JustLevelTooltips.UnitLines(3256)
check("a drop mob names the logged quest", mobLines[1] and mobLines[1].text == "[12] The Missing Orders")
check("a drop mob shows the item progress and the cmangos percent",
    mobLines[2] and mobLines[2].text == " Intact Raptor Horn: 3/10 |cFF999999[60%]|r")
check("a mob that drops nothing for the log has no drop lines", #JustLevelTooltips.UnitLines(999) == 0)

local unknownMob = JustLevelTooltips.UnitLines(44)
check("an unknown rate still names the quest item",
    unknownMob[2] and unknownMob[2].text == " Plain Feather: 0/1")
check("an unknown rate does not invent a percent",
    unknownMob[2] and unknownMob[2].text:find("%", 1, true) == nil)

local itemLines = JustLevelTooltips.ItemLines(5055)
check("an item tooltip names the logged quest", itemLines[1] and itemLines[1].text == "[12] The Missing Orders")
check("an item tooltip lists the first drop mob with its rate",
    itemLines[2] and itemLines[2].text == " Sunscale Scytheclaw |cFF999999[60%]|r")
check("an item tooltip lists a Wowhead-corrected mob with one decimal",
    itemLines[3] and itemLines[3].text == " Sunscale Lashtail |cFF999999[9.5%]|r")
check("an item tooltip lists a corrected whole percent",
    itemLines[4] and itemLines[4].text == " Takk the Leaper |cFF999999[20%]|r")
check("an item the log does not need has no drop lines", #JustLevelTooltips.ItemLines(12345) == 0)

IsAddOnLoaded = function(name)
    return name == "Questie"
end
check("a loaded Questie adds no second mob drop line", #JustLevelTooltips.UnitLines(3256) == 0)
check("a loaded Questie adds no second item drop line", #JustLevelTooltips.ItemLines(5055) == 0)

IsAddOnLoaded = previousQuestieLoaded
C_AddOns = previousCAddOns
Questie = previousQuestie
C_QuestLog = previousQuestLog
JustLevelNS.LibQuestieDB = previousLib
JustLevelTooltips.ForgetDropTables()
