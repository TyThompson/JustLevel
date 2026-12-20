-- Drop-chance tooltips when Questie is not loaded.
-- Questie already writes these lines. A second copy would repeat the percent.
-- On a mob tooltip the percent is appended to Blizzard's existing quest-item
-- FontString so the check, complete color, and grey fade stay. A separate
-- line is used only when that FontString cannot be edited.
-- Rates come from QuestieDB's Classic drop tables, in the same order Questie
-- uses: a correction, then cmangos, then Wowhead. A missing rate stays blank.

JustLevelTooltips = JustLevelTooltips or {}

local WOWHEAD = -1
local PSERVER = -2
local RATE_COLOR = "|cFF999999"

local dropWowhead
local dropPserver
local dropCorrections
local dropLoaded = false
local index
local indexDirty = true
local installed = false
local shownTip
local shownKey

local function secret(value)
    return type(issecretvalue) == "function" and issecretvalue(value) and true or false
end

local function questieLoaded()
    if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "Questie")
        if ok then
            return loaded and true or false
        end
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, "Questie")
        if ok then
            return loaded and true or false
        end
    end
    return false
end

function JustLevelTooltips.QuestieLoaded()
    return questieLoaded()
end

local function lib()
    if JustLevelData and type(JustLevelData.QuestieLib) == "function" then
        return JustLevelData.QuestieLib()
    end
    if GetLibQuestieDB then
        return GetLibQuestieDB(6, "JustLevel")
    end
    return _G.LibQuestieDB
end

local function call(fn, id)
    if type(fn) ~= "function" or id == nil then
        return nil
    end
    local ok, value = pcall(fn, id)
    if ok then
        return value
    end
    return nil
end

local function loadDataTable(value)
    if type(value) == "table" then
        return value
    end
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local loader = loadstring or load
    if not loader then
        return nil
    end
    local chunk = loader(value)
    if type(chunk) ~= "function" then
        return nil
    end
    if setfenv then
        pcall(setfenv, chunk, {})
    end
    local ran, tableValue = pcall(chunk)
    if ran and type(tableValue) == "table" then
        return tableValue
    end
    return nil
end

local function supportGet(name)
    local LibQuestieDB = lib()
    if not (LibQuestieDB and LibQuestieDB.Support and type(LibQuestieDB.Support.Get) == "function") then
        return nil
    end
    local ok, mod = pcall(LibQuestieDB.Support.Get, name)
    if ok and type(mod) == "table" then
        return mod
    end
    return nil
end

-- Decode once. A missing support table is retried on the next hover, because
-- QuestieDB can finish publishing after JustLevel has already loaded.
local function loadDropTables()
    if dropLoaded then
        return true
    end
    local drops = supportGet("QuestieClassicItemDrops")
    if type(drops) ~= "table" then
        return false
    end
    dropWowhead = loadDataTable(drops.wowheadData) or {}
    dropPserver = loadDataTable(drops.cmangosData) or {}
    local corrections = supportGet("QuestieItemDropCorrections")
    dropCorrections = corrections and corrections.Era or {}
    local dropDB = supportGet("DropDB")
    local keys = dropDB and dropDB.correctionKeys
    if type(keys) == "table" then
        WOWHEAD = tonumber(keys.WOWHEAD) or WOWHEAD
        PSERVER = tonumber(keys.PSERVER) or PSERVER
    end
    dropLoaded = true
    return true
end

local function rateFrom(tableForItem, npcId)
    if type(tableForItem) ~= "table" then
        return nil
    end
    local rate = tableForItem[npcId]
    if type(rate) == "number" then
        return rate
    end
    return nil
end

-- Same lookup Questie's DropDB uses. Nil when no table lists this item and NPC.
function JustLevelTooltips.DropRate(itemId, npcId)
    itemId = tonumber(itemId)
    npcId = tonumber(npcId)
    if not itemId or not npcId or itemId <= 0 or npcId <= 0 then
        return nil
    end
    if not loadDropTables() then
        return nil
    end
    local corrections = dropCorrections and dropCorrections[itemId]
    local correction = corrections and corrections[npcId]
    if type(correction) == "number" then
        if correction >= 0 then
            return correction
        end
        if correction == WOWHEAD then
            local rate = rateFrom(dropWowhead and dropWowhead[itemId], npcId)
            if rate then
                return rate
            end
        elseif correction == PSERVER then
            local rate = rateFrom(dropPserver and dropPserver[itemId], npcId)
            if rate then
                return rate
            end
        end
    end
    local pserver = rateFrom(dropPserver and dropPserver[itemId], npcId)
    if pserver then
        return pserver
    end
    return rateFrom(dropWowhead and dropWowhead[itemId], npcId)
end

-- Questie keeps more decimals on a rare drop so it does not round to 0.
function JustLevelTooltips.FormatDropRate(rate)
    rate = tonumber(rate)
    if not rate then
        return nil
    end
    if rate >= 10 then
        return string.format("%.0f", rate)
    end
    if rate >= 2 then
        return string.format("%.1f", rate)
    end
    if rate >= 0.01 then
        return string.format("%.2f", rate)
    end
    return string.format("%.3f", rate)
end

local function rateSuffix(itemId, npcId)
    local rate = JustLevelTooltips.DropRate(itemId, npcId)
    local text = JustLevelTooltips.FormatDropRate(rate)
    if not text then
        return ""
    end
    return " " .. RATE_COLOR .. "[" .. text .. "%]|r"
end

local function stripMarkup(text)
    if type(text) ~= "string" then
        return nil
    end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")
    text = text:gsub("|T.-|t", "")
    return text
end

local function lineHasChance(text)
    local plain = stripMarkup(text)
    if not plain then
        return false
    end
    return plain:find("%[%d[%d%.]*%%]") ~= nil or plain:find("%(%d[%d%.]*%%%)") ~= nil
end

local function lineMentionsItem(text, itemName, objective)
    local plain = stripMarkup(text)
    if not plain then
        return false
    end
    if type(itemName) == "string" and itemName ~= "" and plain:find(itemName, 1, true) then
        return true
    end
    local objectivePlain = stripMarkup(objective)
    if type(objectivePlain) == "string" and objectivePlain ~= "" and plain:find(objectivePlain, 1, true) then
        return true
    end
    return false
end

local function tooltipLineCount(tooltip)
    if type(tooltip.NumLines) ~= "function" then
        return 0
    end
    local ok, count = pcall(tooltip.NumLines, tooltip)
    if ok and type(count) == "number" and count > 0 then
        return count
    end
    return 0
end

local function tooltipSideLine(tooltip, index, side)
    local getter = side == "Right" and tooltip.GetRightLine or tooltip.GetLeftLine
    if type(getter) == "function" then
        local ok, line = pcall(getter, tooltip, index)
        if ok and line then
            return line
        end
    end
    local name
    if type(tooltip.GetName) == "function" then
        local ok, tooltipName = pcall(tooltip.GetName, tooltip)
        if ok then
            name = tooltipName
        end
    end
    if type(name) == "string" then
        return _G[name .. "Text" .. side .. index]
    end
    return tooltip["Text" .. side .. index]
end

local function readLineText(line)
    if not line or type(line.GetText) ~= "function" then
        return nil
    end
    local ok, text = pcall(line.GetText, line)
    if not ok or secret(text) or type(text) ~= "string" then
        return nil
    end
    return text
end

local function hideTooltipLine(tooltip, index)
    local left = tooltipSideLine(tooltip, index, "Left")
    local right = tooltipSideLine(tooltip, index, "Right")
    if left then
        if type(left.SetText) == "function" then
            pcall(left.SetText, left, "")
        end
        if type(left.Hide) == "function" then
            pcall(left.Hide, left)
        end
    end
    if right then
        if type(right.SetText) == "function" then
            pcall(right.SetText, right, "")
        end
        if type(right.Hide) == "function" then
            pcall(right.Hide, right)
        end
    end
end

local function appendChance(line, suffix)
    local text = readLineText(line)
    if not text or suffix == "" or lineHasChance(text) then
        return text ~= nil
    end
    if type(line.SetText) ~= "function" then
        return false
    end
    local ok = pcall(line.SetText, line, text .. suffix)
    return ok and true or false
end

local function collectIds(raw)
    local ids, seen = {}, {}
    if type(raw) ~= "table" then
        return ids
    end
    local function add(id)
        id = tonumber(id)
        if not id or id <= 0 or seen[id] then
            return
        end
        seen[id] = true
        ids[#ids + 1] = id
    end
    for _, id in ipairs(raw) do
        add(id)
    end
    if #ids == 0 then
        for key, value in pairs(raw) do
            if type(key) == "number" then
                add(key)
            end
            if type(value) == "number" then
                add(value)
            end
        end
        table.sort(ids)
    end
    return ids
end

local function eachLog(fn)
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local count = C_QuestLog.GetNumQuestLogEntries()
        for i = 1, count do
            local info = C_QuestLog.GetInfo(i)
            if type(info) == "table" and not info.isHeader and info.questID and info.questID > 0 then
                fn(info.questID, info)
            end
        end
        return
    end
    if not GetNumQuestLogEntries or not GetQuestLogTitle then
        return
    end
    for i = 1, GetNumQuestLogEntries() do
        local title, level, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(i)
        if not isHeader and questID and questID > 0 then
            fn(questID, { title = title, level = level, questID = questID })
        end
    end
end

local function clientObjectives(questId)
    if C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, questId)
        if ok and type(list) == "table" then
            return list
        end
    end
    return nil
end

local function itemNameOf(itemId)
    local LibQuestieDB = lib()
    local item = LibQuestieDB and LibQuestieDB.Item
    local name = item and call(item.name, itemId)
    if type(name) == "string" and name ~= "" then
        return name
    end
    return nil
end

local function npcNameOf(npcId)
    local LibQuestieDB = lib()
    local npc = LibQuestieDB and LibQuestieDB.Npc
    local name = npc and call(npc.name, npcId)
    if type(name) == "string" and name ~= "" then
        return name
    end
    return "NPC " .. tostring(npcId)
end

local function questTitle(questId, info)
    local LibQuestieDB = lib()
    local quest = LibQuestieDB and LibQuestieDB.Quest
    local name = quest and call(quest.name, questId)
    if type(name) ~= "string" or name == "" then
        name = info and info.title
    end
    if type(name) ~= "string" or name == "" then
        name = "Quest"
    end
    local level = quest and call(quest.questLevel, questId)
    if type(level) ~= "number" then
        level = info and tonumber(info.level)
    end
    if type(level) == "number" then
        if level < 0 then
            level = -level
        end
        return "[" .. tostring(level) .. "] " .. name
    end
    return name
end

local function objectiveText(questId, itemId, itemName, needed)
    local objectives = clientObjectives(questId)
    if type(objectives) == "table" and type(itemName) == "string" then
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" and type(obj.text) == "string" and obj.text:find(itemName, 1, true) then
                return obj.text
            end
        end
    end
    itemName = itemName or "Quest item"
    needed = tonumber(needed)
    if needed and needed > 0 then
        return "0/" .. tostring(needed) .. " " .. itemName
    end
    return itemName
end

local function itemRows(questId)
    local LibQuestieDB = lib()
    local quest = LibQuestieDB and LibQuestieDB.Quest
    local objectives = quest and call(quest.objectives, questId)
    if type(objectives) ~= "table" then
        return {}
    end
    local group = objectives[3]
    local rows = {}
    if type(group) ~= "table" then
        return rows
    end
    for _, row in ipairs(group) do
        if type(row) == "table" then
            local itemId = tonumber(row[1])
            if itemId and itemId > 0 then
                rows[#rows + 1] = { itemId = itemId, needed = tonumber(row[3]) }
            end
        end
    end
    return rows
end

local function npcDropsOf(itemId)
    local LibQuestieDB = lib()
    local item = LibQuestieDB and LibQuestieDB.Item
    return collectIds(item and call(item.npcDrops, itemId))
end

local function dropsFrom(npcIds, npcId)
    for i = 1, #npcIds do
        if npcIds[i] == npcId then
            return true
        end
    end
    return false
end

local function rebuildIndex()
    if index and not indexDirty then
        return index
    end
    local byNpc, byItem = {}, {}
    eachLog(function(questId, info)
        local rows = itemRows(questId)
        for i = 1, #rows do
            local itemId = rows[i].itemId
            local npcIds = npcDropsOf(itemId)
            if #npcIds > 0 then
                local entry = {
                    questId = questId,
                    title = questTitle(questId, info),
                    itemId = itemId,
                    itemName = itemNameOf(itemId),
                    needed = rows[i].needed,
                    npcIds = npcIds,
                }
                local itemList = byItem[itemId]
                if not itemList then
                    itemList = {}
                    byItem[itemId] = itemList
                end
                itemList[#itemList + 1] = entry
                for n = 1, #npcIds do
                    local npcId = npcIds[n]
                    local npcList = byNpc[npcId]
                    if not npcList then
                        npcList = {}
                        byNpc[npcId] = npcList
                    end
                    npcList[#npcList + 1] = entry
                end
            end
        end
    end)
    index = { npc = byNpc, item = byItem }
    indexDirty = false
    return index
end

function JustLevelTooltips.Invalidate()
    indexDirty = true
    index = nil
    shownTip = nil
    shownKey = nil
end

-- Tests replace QuestieDB between cases. Live play keeps the decoded tables.
function JustLevelTooltips.ForgetDropTables()
    dropLoaded = false
    dropWowhead = nil
    dropPserver = nil
    dropCorrections = nil
    JustLevelTooltips.Invalidate()
end

local function unitDropRows(npcId)
    npcId = tonumber(npcId)
    if not npcId or npcId <= 0 or questieLoaded() then
        return {}
    end
    local built = rebuildIndex()
    local rows = built.npc[npcId]
    if type(rows) ~= "table" then
        return {}
    end
    return rows
end

-- Mob tooltip: the quest item this creature drops, with Questie's grey [N%].
function JustLevelTooltips.UnitLines(npcId)
    npcId = tonumber(npcId)
    if not npcId or npcId <= 0 or questieLoaded() then
        return {}
    end
    local rows = unitDropRows(npcId)
    if #rows == 0 then
        return {}
    end
    local lines, seenQuest = {}, {}
    for i = 1, #rows do
        local row = rows[i]
        if not seenQuest[row.questId] then
            seenQuest[row.questId] = true
            lines[#lines + 1] = { text = row.title, title = true }
        end
        local text = objectiveText(row.questId, row.itemId, row.itemName, row.needed)
        lines[#lines + 1] = { text = " " .. text .. rateSuffix(row.itemId, npcId), title = false }
    end
    return lines
end

-- Item tooltip: the creatures that drop this logged quest item, each with its rate.
function JustLevelTooltips.ItemLines(itemId)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 or questieLoaded() then
        return {}
    end
    local built = rebuildIndex()
    local rows = built.item[itemId]
    if type(rows) ~= "table" or #rows == 0 then
        return {}
    end
    local lines, seenQuest, seenNpc = {}, {}, {}
    for i = 1, #rows do
        local row = rows[i]
        if not seenQuest[row.questId] then
            seenQuest[row.questId] = true
            lines[#lines + 1] = { text = row.title, title = true }
        end
    end
    local npcIds = rows[1].npcIds
    for i = 1, #npcIds do
        local npcId = npcIds[i]
        if not seenNpc[npcId] then
            seenNpc[npcId] = true
            lines[#lines + 1] = {
                text = " " .. npcNameOf(npcId) .. rateSuffix(itemId, npcId),
                title = false,
            }
        end
    end
    return lines
end

local function addLines(tooltip, lines)
    if not tooltip or type(tooltip.AddLine) ~= "function" or type(lines) ~= "table" then
        return
    end
    for i = 1, #lines do
        local line = lines[i]
        if line.title then
            tooltip:AddLine(line.text, 1, 0.82, 0)
        else
            tooltip:AddLine(line.text, 1, 1, 1)
        end
    end
    if type(tooltip.Show) == "function" then
        tooltip:Show()
    end
end

local function alreadyShown(tooltip, key)
    return shownTip == tooltip and shownKey == key
end

local function markShown(tooltip, key)
    shownTip = tooltip
    shownKey = key
end

local function npcIdFromGuid(guid)
    if type(guid) ~= "string" then
        return nil
    end
    local kind, npcId = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if kind ~= "Creature" and kind ~= "Vehicle" then
        return nil
    end
    return tonumber(npcId)
end

-- Put the drop chance on Blizzard's existing quest-item line. That keeps the
-- check texture, complete color, and grey fade. A second AddLine is only used
-- when that FontString cannot be edited; then the matching Blizzard line is
-- hidden so the objective appears once.
function JustLevelTooltips.ApplyUnitDropChances(tooltip, npcId)
    if questieLoaded() or not tooltip then
        return false
    end
    local rows = unitDropRows(npcId)
    if #rows == 0 then
        return false
    end
    local count = tooltipLineCount(tooltip)
    local changed = false
    local seenItem = {}
    local pending = {}
    for i = 1, #rows do
        local row = rows[i]
        if not seenItem[row.itemId] then
            seenItem[row.itemId] = true
            local objective = objectiveText(row.questId, row.itemId, row.itemName, row.needed)
            local suffix = rateSuffix(row.itemId, npcId)
            local matches = {}
            for lineIndex = 1, count do
                local left = tooltipSideLine(tooltip, lineIndex, "Left")
                local text = readLineText(left)
                if lineMentionsItem(text, row.itemName, objective) then
                    matches[#matches + 1] = { index = lineIndex, line = left, text = text }
                end
            end
            if #matches > 0 then
                local appended = true
                for m = 1, #matches do
                    if suffix ~= "" and not appendChance(matches[m].line, suffix) then
                        appended = false
                    end
                end
                if appended then
                    if suffix ~= "" then
                        changed = true
                    end
                else
                    for m = 1, #matches do
                        hideTooltipLine(tooltip, matches[m].index)
                    end
                    pending[#pending + 1] = {
                        text = " " .. objective .. suffix,
                        title = false,
                    }
                    changed = true
                end
            else
                local titleSeen = false
                if type(row.title) == "string" and row.title ~= "" then
                    for lineIndex = 1, count do
                        local text = readLineText(tooltipSideLine(tooltip, lineIndex, "Left"))
                        local plain = stripMarkup(text)
                        if plain and plain:find(row.title, 1, true) then
                            titleSeen = true
                            break
                        end
                    end
                    if not titleSeen then
                        pending[#pending + 1] = { text = row.title, title = true }
                    end
                end
                pending[#pending + 1] = {
                    text = " " .. objective .. suffix,
                    title = false,
                }
                changed = true
            end
        end
    end
    if #pending > 0 then
        addLines(tooltip, pending)
    elseif changed and type(tooltip.Show) == "function" then
        tooltip:Show()
    end
    return changed
end

local function onUnitTooltip(tooltip)
    if questieLoaded() or not tooltip then
        return
    end
    if tooltip.IsForbidden and tooltip:IsForbidden() then
        return
    end
    if type(tooltip.GetUnit) ~= "function" then
        return
    end
    local name, unit = tooltip:GetUnit()
    if secret(name) or secret(unit) then
        return
    end
    local guid
    if type(unit) == "string" and type(UnitGUID) == "function" then
        guid = UnitGUID(unit)
    end
    if secret(guid) then
        return
    end
    if not guid and type(UnitGUID) == "function" then
        guid = UnitGUID("mouseover")
        if secret(guid) then
            return
        end
    end
    local npcId = npcIdFromGuid(guid)
    if not npcId then
        return
    end
    local key = "unit:" .. tostring(npcId)
    if alreadyShown(tooltip, key) then
        return
    end
    if not JustLevelTooltips.ApplyUnitDropChances(tooltip, npcId) then
        return
    end
    markShown(tooltip, key)
end

local function itemIdFromTooltip(tooltip)
    if type(tooltip.GetItem) ~= "function" then
        return nil
    end
    local name, link = tooltip:GetItem()
    if secret(name) or secret(link) then
        return nil
    end
    if type(link) == "string" then
        local itemId = tonumber(link:match("item:(%d+)"))
        if itemId then
            return itemId
        end
    end
    if type(name) == "string" and C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        local ok, itemId = pcall(C_Item.GetItemInfoInstant, name)
        if ok then
            return tonumber(itemId)
        end
    end
    return nil
end

local function onItemTooltip(tooltip)
    if questieLoaded() or not tooltip then
        return
    end
    if tooltip.IsForbidden and tooltip:IsForbidden() then
        return
    end
    local itemId = itemIdFromTooltip(tooltip)
    if not itemId then
        return
    end
    local key = "item:" .. tostring(itemId) .. ":" .. tostring(tooltip.GetName and tooltip:GetName() or "")
    if alreadyShown(tooltip, key) then
        return
    end
    local lines = JustLevelTooltips.ItemLines(itemId)
    if #lines == 0 then
        return
    end
    addLines(tooltip, lines)
    markShown(tooltip, key)
end

local function clearShown()
    shownTip = nil
    shownKey = nil
end

function JustLevelTooltips.Install()
    if installed then
        return
    end
    if not GameTooltip then
        return
    end
    installed = true
    local usesTooltipData = type(GameTooltip.GetPrimaryTooltipData) == "function"
        and TooltipDataProcessor and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
        and Enum and Enum.TooltipDataType
    if usesTooltipData then
        if Enum.TooltipDataType.Unit then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
                if tooltip == GameTooltip then
                    onUnitTooltip(tooltip)
                end
            end)
        end
        if Enum.TooltipDataType.Item then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
                if tooltip == GameTooltip or tooltip == ItemRefTooltip then
                    onItemTooltip(tooltip)
                end
            end)
        end
    else
        if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetUnit") then
            GameTooltip:HookScript("OnTooltipSetUnit", onUnitTooltip)
        end
        if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetItem") then
            GameTooltip:HookScript("OnTooltipSetItem", onItemTooltip)
        end
        if ItemRefTooltip and ItemRefTooltip.HasScript and ItemRefTooltip:HasScript("OnTooltipSetItem") then
            ItemRefTooltip:HookScript("OnTooltipSetItem", onItemTooltip)
        end
    end
    if GameTooltip.HookScript then
        GameTooltip:HookScript("OnTooltipCleared", clearShown)
        GameTooltip:HookScript("OnHide", clearShown)
    end
    if ItemRefTooltip and ItemRefTooltip.HookScript then
        ItemRefTooltip:HookScript("OnTooltipCleared", clearShown)
        ItemRefTooltip:HookScript("OnHide", clearShown)
    end
end
