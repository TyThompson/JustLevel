-- Hearthstone bind, cooldown, and the hub bind suggestion.
-- The client names the inn and does not give coordinates, so the bind counts
-- after JustLevel sees a bind, a hearth landing, or a rest at that inn.
-- Routing spends the stone only through JustLevelTravel, and only when the
-- saved trip is at least five minutes.

JustLevelHearth = JustLevelHearth or {}

local ITEM_ID = 6948
local suggestedHub
local liveCache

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

-- One chat line when the route is working from this hub. Walking the next
-- stop in the same hub does not print it again.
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
