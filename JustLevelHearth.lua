-- Hearthstone bind, cooldown, and the hub bind suggestion.
-- The client names the inn and does not give coordinates, so the bind counts
-- after JustLevel sees a bind, a hearth landing, or a rest at that inn.
-- Routing spends the stone only through JustLevelTravel, and only when the
-- saved trip is at least five minutes.

JustLevelHearth = JustLevelHearth or {}

local ITEM_ID = 6948
-- Binding is a talk with the innkeeper, so the nearby check stays inside the
-- inn rather than the 800-yard questing hub.
local INN_YARDS = 80
-- Classic and Forever set this bit. Later flavors moved the same flag.
local INNKEEPER_FLAG = 128
local INNKEEPER_FLAG_LATER = 65536
local suggestedHub
local liveCache
local innkeeperIds

local function readableNumber(value)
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

local function readableText(value)
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, value)
        if not allowed or not readable then
            return nil
        end
    end
    if type(value) == "string" and value ~= "" then
        return value
    end
    return nil
end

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

local function bindName()
    if type(GetBindLocation) ~= "function" then
        return nil
    end
    local ok, name = pcall(GetBindLocation)
    return ok and readableText(name) or nil
end

local function zoneText()
    if type(GetMinimapZoneText) == "function" then
        local ok, name = pcall(GetMinimapZoneText)
        local text = ok and readableText(name) or nil
        if text then
            return text
        end
    end
    if type(GetRealZoneText) == "function" then
        local ok, name = pcall(GetRealZoneText)
        return ok and readableText(name) or nil
    end
    return nil
end

local function playerSpot()
    if JustLevelFilter and JustLevelFilter.LivePlayerSpot then
        return JustLevelFilter.LivePlayerSpot()
    end
    if JustLevelFilter and JustLevelFilter.PlayerSpot then
        return JustLevelFilter.PlayerSpot()
    end
    return nil
end

local function copyPlace(spot, name)
    if type(spot) ~= "table" or not spot.map or type(spot.x) ~= "number" then
        return nil
    end
    return {
        name = name,
        map = spot.map,
        x = spot.x,
        y = spot.y,
        wx = spot.wx,
        wy = spot.wy,
        continent = spot.continent,
    }
end

local function savedBind()
    local guid = characterKey()
    if not guid or type(JustLevelDB) ~= "table" or type(JustLevelDB.hearthBind) ~= "table" then
        return nil
    end
    local row = JustLevelDB.hearthBind[guid]
    if type(row) ~= "table" then
        return nil
    end
    return row
end

local function storeBind(place)
    local guid = characterKey()
    if not guid or type(place) ~= "table" then
        return false
    end
    JustLevelDB = JustLevelDB or {}
    if type(JustLevelDB.hearthBind) ~= "table" then
        JustLevelDB.hearthBind = {}
    end
    JustLevelDB.hearthBind[guid] = place
    liveCache = nil
    return true
end

local function itemCount()
    if C_Item and type(C_Item.GetItemCount) == "function" then
        local ok, count = pcall(C_Item.GetItemCount, ITEM_ID)
        count = ok and readableNumber(count) or nil
        if type(count) == "number" then
            return count
        end
    end
    if type(GetItemCount) == "function" then
        local ok, count = pcall(GetItemCount, ITEM_ID)
        count = ok and readableNumber(count) or nil
        if type(count) == "number" then
            return count
        end
    end
    return nil
end

local function cooldownLeft()
    local startTime, duration
    if C_Container and type(C_Container.GetItemCooldown) == "function" then
        local ok, start, dur = pcall(C_Container.GetItemCooldown, ITEM_ID)
        if ok then
            startTime, duration = readableNumber(start), readableNumber(dur)
        end
    end
    if (not duration or duration <= 0) and C_Item and type(C_Item.GetItemCooldown) == "function" then
        local ok, start, dur = pcall(C_Item.GetItemCooldown, ITEM_ID)
        if ok then
            startTime, duration = readableNumber(start), readableNumber(dur)
        end
    end
    if not startTime or not duration or duration <= 0 then
        return 0
    end
    local now = GetTime and GetTime() or 0
    local left = startTime + duration - now
    if left < 0 then
        return 0
    end
    return left
end

local function namesMatch(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then
        return false
    end
    return a:lower() == b:lower()
end

-- Resting at the inn whose name is the bind is enough to place it. A later
-- login away from that inn keeps the saved pin when the bind name still matches.
function JustLevelHearth.NotePlace()
    local name = bindName()
    local spot = playerSpot()
    local zone = zoneText()
    local resting = false
    if type(IsResting) == "function" then
        local ok, rest = pcall(IsResting)
        resting = ok and rest and true or false
    end
    if name and resting and zone and namesMatch(name, zone) then
        local place = copyPlace(spot, name)
        if place then
            storeBind(place)
            return place
        end
    end
    local saved = savedBind()
    if saved and name and namesMatch(saved.name, name) and saved.map and type(saved.x) == "number" then
        return saved
    end
    -- A hearth lands at the bind. If the zone text matches, record this pin.
    if name and zone and namesMatch(name, zone) then
        local place = copyPlace(spot, name)
        if place then
            storeBind(place)
            return place
        end
    end
    return nil
end

function JustLevelHearth.NoteBound()
    local name = bindName() or zoneText()
    local place = copyPlace(playerSpot(), name)
    if place then
        storeBind(place)
    end
    suggestedHub = nil
    return place
end

function JustLevelHearth.Live()
    if liveCache then
        liveCache.cooldown = cooldownLeft()
        return liveCache
    end
    local bind = JustLevelHearth.NotePlace()
    local count = itemCount()
    -- Tests and a client without bag APIs still route when a bind is known.
    -- A live zero count means the stone is not in the bags.
    local ready = bind ~= nil and (count == nil or count > 0)
    liveCache = {
        bind = bind,
        cooldown = cooldownLeft(),
        ready = ready and true or false,
        name = bind and bind.name or bindName(),
    }
    return liveCache
end

function JustLevelHearth.Forget()
    liveCache = nil
    suggestedHub = nil
    innkeeperIds = nil
end

local function say(text)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  " .. text)
    end
end

local function boundHere(hub, origin)
    local live = JustLevelHearth.Live()
    local bind = live and live.bind
    if type(bind) ~= "table" or type(origin) ~= "table" then
        return false
    end
    if bind.map and origin.map and bind.map == origin.map then
        local yards = JustLevelTravel and JustLevelTravel.Yards and JustLevelTravel.Yards(origin, bind)
        if type(yards) == "number" then
            return yards <= (JustLevelTravel.HUB_YARDS or 800)
        end
        return true
    end
    local name = bind.name or live.name
    local zone = zoneText()
    return namesMatch(name, zone) or (hub and namesMatch(name, hub.name))
end

local function questieLib()
    if JustLevelData and type(JustLevelData.QuestieLib) == "function" then
        local lib = JustLevelData.QuestieLib()
        if type(lib) == "table" then
            return lib
        end
    end
    if type(GetLibQuestieDB) == "function" then
        local ok, lib = pcall(GetLibQuestieDB, 6, "JustLevel")
        if ok and type(lib) == "table" then
            return lib
        end
    end
    return nil
end

local function callField(fn, id)
    if type(fn) ~= "function" or id == nil then
        return nil
    end
    local ok, value = pcall(fn, id)
    if ok then
        return value
    end
    return nil
end

local function flagSet(flags, bit)
    flags = readableNumber(flags)
    bit = readableNumber(bit)
    if not flags or not bit or bit == 0 then
        return false
    end
    return math.floor(flags / bit) % 2 == 1
end

local function innkeeperBit(lib)
    local fromLib = lib and lib.Enum and lib.Enum.npcFlags and lib.Enum.npcFlags.INNKEEPER
    local fromClient = Enum and Enum.npcFlags and Enum.npcFlags.INNKEEPER
    return readableNumber(fromLib) or readableNumber(fromClient) or INNKEEPER_FLAG
end

local function titleIsAssistant(title)
    title = readableText(title)
    if not title then
        return false
    end
    return title:lower():find("assistant", 1, true) ~= nil
end

local function titleIsInnkeeper(title)
    title = readableText(title)
    if not title or titleIsAssistant(title) then
        return false
    end
    return title:lower():find("innkeeper", 1, true) ~= nil
end

local function npcIsInnkeeper(lib, id)
    if type(id) ~= "number" or id <= 0 then
        return false
    end
    local npc = lib and lib.Npc
    if type(npc) ~= "table" then
        return false
    end
    local flags = callField(npc.npcFlags, id)
    local title = callField(npc.subName, id)
    if titleIsAssistant(title) then
        return false
    end
    if flagSet(flags, innkeeperBit(lib)) or flagSet(flags, INNKEEPER_FLAG) or flagSet(flags, INNKEEPER_FLAG_LATER) then
        return true
    end
    return titleIsInnkeeper(title)
end

local function uiMapForArea(areaId)
    if JustLevelData and type(JustLevelData.UiMapForArea) == "function" then
        local ok, map = pcall(JustLevelData.UiMapForArea, areaId)
        if ok and type(map) == "number" and map > 0 then
            return map
        end
    end
    return nil
end

local function innPlace(map, x, y)
    if type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    if x > 1 then
        x = x / 100
    end
    if y > 1 then
        y = y / 100
    end
    if x < 0 or y < 0 or x > 1.02 or y > 1.02 then
        return nil
    end
    return { map = map, x = x, y = y }
end

local function yardsToInn(origin, place)
    if type(origin) ~= "table" or type(place) ~= "table" then
        return nil
    end
    if origin.map and place.map and origin.map == place.map
        and type(origin.x) == "number" and type(place.x) == "number" then
        local dx = origin.x - place.x
        local dy = (origin.y or 0) - (place.y or 0)
        return math.sqrt(dx * dx + dy * dy) * ((JustLevelTravel and JustLevelTravel.SAME_MAP_SCALE) or 600)
    end
    if JustLevelTravel and JustLevelTravel.Yards then
        return JustLevelTravel.Yards(origin, place)
    end
    return nil
end

local function nearInnPlace(origin, place)
    local yards = yardsToInn(origin, place)
    return type(yards) == "number" and yards <= INN_YARDS
end

local function rememberInnkeepers(lib)
    if innkeeperIds then
        return innkeeperIds
    end
    local npc = lib and lib.Npc
    if type(npc) ~= "table" or type(npc.GetAllIds) ~= "function" then
        return nil
    end
    local ok, ids = pcall(npc.GetAllIds, npc)
    if not ok or type(ids) ~= "table" then
        ok, ids = pcall(npc.GetAllIds)
    end
    if not ok or type(ids) ~= "table" then
        return nil
    end
    local found = {}
    local count = 0
    for key, value in pairs(ids) do
        local id = readableNumber(value) or readableNumber(key)
        if id and npcIsInnkeeper(lib, id) then
            count = count + 1
            found[count] = id
        end
    end
    innkeeperIds = found
    return found
end

local function spawnNearInn(origin, lib, id)
    local npc = lib and lib.Npc
    local spawns = npc and callField(npc.spawns, id)
    if type(spawns) ~= "table" then
        return false
    end
    for areaId, coords in pairs(spawns) do
        local map = uiMapForArea(areaId) or (origin and origin.map and tonumber(areaId) == origin.map and origin.map)
        if map and type(coords) == "table" then
            for i = 1, #coords do
                local coord = coords[i]
                if type(coord) == "table" then
                    local place = innPlace(map, coord[1], coord[2])
                    if place and nearInnPlace(origin, place) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function unitNpcId(unit)
    if type(UnitGUID) ~= "function" then
        return nil
    end
    local ok, guid = pcall(UnitGUID, unit)
    if not ok then
        return nil
    end
    guid = readableText(guid)
    if not guid or not JustLevelFilter or type(JustLevelFilter.PortraitNpcId) ~= "function" then
        return nil
    end
    return JustLevelFilter.PortraitNpcId(guid)
end

local function unitInTalkRange(unit, closeToken)
    if type(CheckInteractDistance) == "function" then
        local ok, near = pcall(CheckInteractDistance, unit, 4)
        if ok then
            return near and true or false
        end
    end
    return closeToken and true or false
end

local function tooltipTitle(unit)
    if not (C_TooltipInfo and type(C_TooltipInfo.GetUnit) == "function") then
        return nil
    end
    local ok, data = pcall(C_TooltipInfo.GetUnit, unit)
    if not ok or type(data) ~= "table" or type(data.lines) ~= "table" then
        return nil
    end
    local parts = {}
    for i = 1, #data.lines do
        local line = data.lines[i]
        if type(line) == "table" then
            local left = readableText(line.leftText)
            local right = readableText(line.rightText)
            if left then
                parts[#parts + 1] = left
            end
            if right then
                parts[#parts + 1] = right
            end
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, " ")
end

local function unitIsInnkeeper(unit, lib)
    local id = unitNpcId(unit)
    if id and npcIsInnkeeper(lib, id) then
        return true
    end
    local title = tooltipTitle(unit)
    return titleIsInnkeeper(title)
end

local function liveInnkeeperNear(lib)
    local tokens = { "npc", "target", "mouseover" }
    for i = 1, #tokens do
        local unit = tokens[i]
        if type(UnitExists) == "function" then
            local ok, exists = pcall(UnitExists, unit)
            if ok and exists and unitInTalkRange(unit, true) and unitIsInnkeeper(unit, lib) then
                return true
            end
        end
    end
    if C_NamePlate and type(C_NamePlate.GetNamePlates) == "function" then
        local ok, plates = pcall(C_NamePlate.GetNamePlates)
        if ok and type(plates) == "table" then
            for i = 1, #plates do
                local plate = plates[i]
                local unit = plate and plate.namePlateUnitToken
                if type(unit) ~= "string" and plate and plate.GetAttribute then
                    local attrOk, attrUnit = pcall(plate.GetAttribute, plate, "unit")
                    if attrOk then
                        unit = attrUnit
                    end
                end
                if type(unit) == "string" and type(UnitExists) == "function" then
                    local existsOk, exists = pcall(UnitExists, unit)
                    if existsOk and exists and unitInTalkRange(unit, false) and unitIsInnkeeper(unit, lib) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function gossipCanBind()
    if not (C_GossipInfo and type(C_GossipInfo.GetOptions) == "function") then
        return false
    end
    local ok, options = pcall(C_GossipInfo.GetOptions)
    if not ok or type(options) ~= "table" then
        return false
    end
    local binder = Enum and Enum.GossipNpcOption and Enum.GossipNpcOption.Binder
    for i = 1, #options do
        local option = options[i]
        if type(option) == "table" then
            if option.type == "binder" or option.type == binder then
                return true
            end
        end
    end
    return false
end

-- Binding needs the innkeeper. A quest hub, a city rest, or IsResting is not
-- enough. The innkeeper is a Questie spawn within 80 yards, a live unit in
-- talk range, or the binder gossip option while that talk is open.
function JustLevelHearth.NearbyInnkeeper(origin)
    origin = origin or playerSpot()
    if gossipCanBind() then
        return true
    end
    local lib = questieLib()
    if liveInnkeeperNear(lib) then
        return true
    end
    if type(origin) ~= "table" or not origin.map then
        return false
    end
    local ids = rememberInnkeepers(lib)
    if type(ids) ~= "table" then
        return false
    end
    for i = 1, #ids do
        if spawnNearInn(origin, lib, ids[i]) then
            return true
        end
    end
    return false
end

-- One chat line when the route is working from this hub and an innkeeper
-- who can set the hearth is nearby. Walking the next stop in the same hub
-- does not print it again. A hub with no inn waits until that inn is near.
function JustLevelHearth.NoteRoute(steps, meta)
    if type(meta) == "table" and meta.routing then
        return nil
    end
    local origin = playerSpot()
    local hub = JustLevelTravel and JustLevelTravel.QuestingHub and JustLevelTravel.QuestingHub(origin, steps)
    if not hub then
        suggestedHub = nil
        return nil
    end
    local zone = zoneText()
    if type(zone) == "string" and zone ~= "" then
        hub.name = zone
        hub.key = tostring(hub.map) .. ":" .. zone
    end
    if suggestedHub == hub.key then
        return nil
    end
    if not JustLevelHearth.NearbyInnkeeper(origin) then
        return nil
    end
    suggestedHub = hub.key
    if boundHere(hub, origin) then
        return nil
    end
    local where = hub.name or "this hub"
    say("Bind your hearthstone at " .. where .. ". The route is questing from here.")
    return hub
end

function JustLevelHearth.Watch()
    if JustLevelHearth._watching or type(CreateFrame) ~= "function" then
        return
    end
    JustLevelHearth._watching = true
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("HEARTHSTONE_BOUND")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("BAG_UPDATE_COOLDOWN")
    frame:RegisterEvent("BAG_UPDATE")
    frame:SetScript("OnEvent", function(_, event)
        liveCache = nil
        if event == "HEARTHSTONE_BOUND" then
            JustLevelHearth.NoteBound()
        else
            JustLevelHearth.NotePlace()
        end
        if event == "HEARTHSTONE_BOUND" or event == "ZONE_CHANGED_NEW_AREA" then
            if JustLevel and JustLevel.Refresh then
                JustLevel.Refresh()
            end
        end
    end)
end

JustLevelHearth.Watch()
