-- JustLevel: one leveling path for WoW Forever.
-- Dynamic scoring uses QuestieDB for the quests and world-yard travel time for the order.

local ADDON = "JustLevel"
local OWNER = "JustLevel"

local DEFAULTS = {
    levelsBelow = 4,
    levelsAbove = 2,
    hideEscorts = false,
    hideRepeatable = true,
    hidePvp = true,
    hideElite = true,
    autoGrab = false,
    autoComplete = false,
    -- Turn-in waits this many milliseconds so DialogueUI can show the page.
    -- Accept delay stays unset until Options saves one, so the current
    -- DialogueUI 50 ms / otherwise 0 ms accept timing stays the default.
    questTurnInDelayMs = 100,
    -- Party chat line after a quest turn-in. Off until Options turns it on.
    announceQuestComplete = false,
    announceQuestCompleteFormat = "completed -questlink- (JustLevel)",
    announceQuestObjectiveFormat = "-objective- of -questlink- is complete (JustLevel)",
    announceQuestCompleteChannel = "party",
    pathing = "builtin",
    routeStrategy = "travel",
    arrow = true,
    -- After EasyFind places Blizzard's map waypoint, clear it so objectives under
    -- the pin stay visible. Off by default; only applies when EasyFind is loaded.
    clearEasyFindWaypoint = false,
    showQuestLevel = true,
    transparency = 0,
    targetTransparency = 0,
    theme = "gold",
    contextSwitchYards = 0,
    guide = JustLevelGuides.DYNAMIC,
    enabled = true,
    debug = false,
    -- Session Trace: quiet timing into JustLevelTrace.lua for AI review.
    trace = false,
    -- TOC version in the Quest Pane corner. Off until Options Debug turns it on.
    showPaneVersion = false,
}

JustLevel = JustLevel or {}
-- Replaced on login with this character's saved skip table.
JustLevel.skip = {}

-- Key Bindings UI labels (Bindings.xml). The category attribute is the
-- global name below. This file runs before ADDON_LOADED, which is when
-- the keybindings window reads it, so the section title is "JustLevel".
_G["BINDING_HEADER_JUSTLEVEL"] = "JustLevel"
_G["BINDING_NAME_JUSTLEVEL_RECALCULATE"] = "Recalculate route"
_G["BINDING_NAME_CLICK JustLevelCycleTarget:LeftButton"] = "Cycle targets"
_G["BINDING_NAME_CLICK_JustLevelCycleTarget_LeftButton"] = "Cycle targets"

local routeKey
local clearedKey
local blockedKey
local triedKey
local retryCount = 0
local retryArmed = false
local submitBurst = 0
local submitting = false
local pathWatch
local questieHooked = false
local refreshSerial = 0
local refreshArmed = false
local refreshFirst = 0
local publishSerial = 0
-- Set while a finished score is still publishing, so a pane tick does not
-- paint the whole list again on top of that slice.
local publishJob
local instancePaused = false
local ignorePathClear = false
local hubPauseUntil = 0
local recalcResumeArmed = false
local scheduleRecalcResume
local lastRouteOrigin
local lastRecalcAt = 0
local scoreFarPending = false
local recalcSerial = 0
local recalcName
local recalcSame = false
local noteRouteOrigin
local invalidateGuideData
local considerHeldStarter
local bagStamp
local gatherStamp
local playerWorldSpot
local movedFromRecalc
local flightsDirty
local airborne
-- Forced guide switches may rebuild while airborne. Automatic rescoring
-- still waits on the ground; path handoff and the arrow stay gated too.
local airborneRebuild = false
local logSignature
local logGenN, logGenSum, logGenProg
local platesDirty = false
local bagFlushArmed = false
-- Marker events only stamp this. QUEST_LOG_UPDATE (or one coalesced follow-up)
-- walks the log. Packed on a table so the file stays under Lua 5.1's local cap.
local questLogTick = { catchUpArmed = false }

local RETRY_LIMIT = 6
local SUBMIT_BURST = 4

local function copyDefaults()
    JustLevelDB = JustLevelDB or {}
    JustLevelGuides.MigrateSaved(JustLevelDB)
    local legacyInstances = JustLevelDB.instancePickups
    if legacyInstances == nil then
        legacyInstances = JustLevelDB.dungeonPickups
    end
    local legacyAttune = JustLevelDB.attunePickups
    for key, value in pairs(DEFAULTS) do
        if JustLevelDB[key] == nil then
            JustLevelDB[key] = value
        end
    end
    local span = JustLevelFilter.LEVEL_SPAN
    local below = tonumber(JustLevelDB.levelsBelow) or DEFAULTS.levelsBelow
    local above = tonumber(JustLevelDB.levelsAbove) or DEFAULTS.levelsAbove
    JustLevelDB.levelsBelow = math.max(0, math.min(span, math.floor(below)))
    JustLevelDB.levelsAbove = math.max(0, math.min(span, math.floor(above)))
    JustLevelDB.instancePickups = JustLevelFilter.NormalizeInstancePickups(
        legacyInstances,
        JustLevelGuides.DungeonIdList()
    )
    JustLevelDB.attunePickups = JustLevelFilter.NormalizeInstancePickups(
        legacyAttune,
        JustLevelGuides.AttuneIdList()
    )
    JustLevelDB.pathing = JustLevelPath.Normalize(JustLevelDB.pathing)
    JustLevelDB.routeStrategy = JustLevelFilter.NormalizeRouteStrategy(JustLevelDB.routeStrategy)
    JustLevelPath.SyncArrow(JustLevelDB)
    JustLevelDB.theme = JustLevelUI.NormalizeTheme(JustLevelDB.theme)
    local transparency = tonumber(JustLevelDB.transparency) or DEFAULTS.transparency
    JustLevelDB.transparency = math.max(0, math.min(100, math.floor(transparency + 0.5)))
    local targetTransparency = tonumber(JustLevelDB.targetTransparency) or DEFAULTS.targetTransparency
    JustLevelDB.targetTransparency = math.max(0, math.min(100, math.floor(targetTransparency + 0.5)))
    JustLevelDB.contextSwitchYards = JustLevelFilter.ClampContextSwitch(
        JustLevelDB.contextSwitchYards or DEFAULTS.contextSwitchYards
    )
    JustLevelDB.questTurnInDelayMs = JustLevelFilter.ClampQuestDelayMs(
        JustLevelDB.questTurnInDelayMs,
        DEFAULTS.questTurnInDelayMs
    )
    if JustLevelDB.questAcceptDelayMs ~= nil then
        JustLevelDB.questAcceptDelayMs = JustLevelFilter.ClampQuestDelayMs(JustLevelDB.questAcceptDelayMs, 0)
    end
    local formatSeeded = JustLevelDB.announceQuestCompleteFormatSeed == 2
    JustLevelDB.announceQuestCompleteFormat = JustLevelFilter.QuestCompleteAnnounceFormat(
        JustLevelDB.announceQuestCompleteFormat,
        JustLevelDB.announceQuestCompleteFormatEdited,
        formatSeeded
    )
    if not formatSeeded then
        JustLevelDB.announceQuestCompleteFormatSeed = 2
        if JustLevelDB.announceQuestCompleteFormat == JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT then
            JustLevelDB.announceQuestCompleteFormatEdited = nil
        end
    end
    JustLevelDB.announceQuestCompleteChannel = JustLevelFilter.QuestCompleteAnnounceChannel(
        JustLevelDB.announceQuestCompleteChannel
    )
    local objectiveSeeded = JustLevelDB.announceQuestObjectiveFormatSeed == 2
    if not objectiveSeeded
        and not JustLevelDB.announceQuestObjectiveFormatEdited
        and JustLevelDB.announceQuestObjectiveFormat == JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT_PREVIOUS then
        JustLevelDB.announceQuestObjectiveFormat = JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT
    end
    JustLevelDB.announceQuestObjectiveFormat = JustLevelFilter.QuestObjectiveAnnounceFormat(
        JustLevelDB.announceQuestObjectiveFormat,
        JustLevelDB.announceQuestObjectiveFormatEdited,
        objectiveSeeded
    )
    if not objectiveSeeded then
        JustLevelDB.announceQuestObjectiveFormatSeed = 2
        if JustLevelDB.announceQuestObjectiveFormat == JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT then
            JustLevelDB.announceQuestObjectiveFormatEdited = nil
        end
    end
    -- Open guides are saved for this character. The account fields are the live copy.
    JustLevelGuides.UseCharacterGuides(JustLevelDB)
    -- Skipped quests are saved on that same character and kept across reloads.
    local savedSkip = JustLevelGuides.CharacterSkip(JustLevelDB)
    if savedSkip then
        JustLevel.skip = savedSkip
    end
    JustLevel.skipNotes = JustLevelGuides.CharacterSkipNotes(JustLevelDB) or JustLevel.skipNotes or {}
    if JustLevelData and JustLevelData.capital then
        JustLevelData.capital.shown = JustLevelGuides.CharacterShownCapital(JustLevelDB)
            or JustLevelData.capital.shown or {}
    end
end

local function say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  " .. text)
end

local function nowMs()
    if type(debugprofilestop) == "function" then
        return debugprofilestop()
    end
    if GetTime then
        return GetTime() * 1000
    end
    return nil
end

-- Recent debug reports, keyed by the id in the chat link. Older ones drop off.
-- Chat only prints a new worst per note, but a climb still stores several
-- dumps; keep enough that those [copy] links still open. /jl debug copy still
-- uses latest (including quiet resumes). Bounded so dumps do not grow forever.
local DEBUG_REPORT_KEEP = 512
local debugReports = { nextId = 0, text = {}, order = {}, hooked = false }

-- Filled in after the map reader exists. sayRecalc runs later, on a rebuild.
local fillRecalcDebug

local function keepDebugReport(text)
    local reports = debugReports
    reports.nextId = reports.nextId + 1
    local id = reports.nextId
    reports.text[id] = text
    -- Chat only keeps a few lines. The newest dump stays after those links go.
    reports.latest = text
    reports.order[#reports.order + 1] = id
    local keep = DEBUG_REPORT_KEEP
    while #reports.order > keep do
        local old = table.remove(reports.order, 1)
        reports.text[old] = nil
    end
    return id
end

-- A chat [copy] link always opens that id's dump. A missing id must not
-- silently show a later slice's report (that was the mismatch bug).
function JustLevel.OpenDebugDump(id)
    local wantId = tonumber(id)
    local text
    if wantId and wantId > 0 then
        text = debugReports.text[wantId]
        if type(text) ~= "string" or text == "" then
            if not (JustLevelDB and JustLevelDB.debug) then
                return
            end
            say("This debug report has scrolled off. Recalculate again with debug on.")
            return
        end
    else
        text = debugReports.latest
        if type(text) ~= "string" or text == "" then
            if not (JustLevelDB and JustLevelDB.debug) then
                return
            end
            say("No debug report yet.")
            return
        end
    end
    if JustLevelUI and JustLevelUI.ShowDebugCopy then
        JustLevelUI.ShowDebugCopy(text)
        return
    end
    if not (JustLevelDB and JustLevelDB.debug) then
        return
    end
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(text)
    end
end

-- The chat link is gone once the line scrolls. This opens the newest dump
-- without printing another line. An open copy window stays until it is closed.
function JustLevel.OpenLatestDebugDump()
    JustLevel.OpenDebugDump(nil)
end

-- Forever routes clicks through LinkUtil when the type is registered.
-- Never replace the global SetItemRef. Every chat link would then run under
-- JustLevel taint, and a world map ping or event link would open the map and
-- write WorldMapFrame.mapID tainted. The next AREA_POIS_UPDATED then blocks
-- Frame:SetPropagateMouseClicks on Blizzard's map pins.
function JustLevel.ClaimDebugLinks()
    local function openFromLink(link, text, linkData)
        local id = JustLevelFilter and JustLevelFilter.DebugLinkId and JustLevelFilter.DebugLinkId(link)
        if not id and JustLevelFilter and JustLevelFilter.DebugLinkId then
            id = JustLevelFilter.DebugLinkId(text)
        end
        if not id and type(linkData) == "table" then
            id = tonumber(linkData.options)
            if not id or id < 1 then
                id = nil
            end
        end
        if id then
            JustLevel.OpenDebugDump(id)
            return true
        end
        return false
    end
    if LinkUtil and LinkUtil.RegisterLinkHandler then
        local taken = LinkUtil.IsLinkHandlerRegistered and LinkUtil.IsLinkHandlerRegistered("justlevel")
        if not taken then
            LinkUtil.RegisterLinkHandler("justlevel", function(link, text, linkData)
                openFromLink(link, text, linkData)
            end)
        end
        return "linkutil"
    end
    -- Older clients have only SetItemRef. A secure post-hook leaves Blizzard's
    -- own link handling untainted.
    if type(SetItemRef) == "function" and type(hooksecurefunc) == "function" then
        hooksecurefunc("SetItemRef", function(link, text)
            openFromLink(link, text)
        end)
        return "hook"
    end
    return "none"
end

local function hookDebugLinks()
    if debugReports.hooked then
        return
    end
    debugReports.hooked = true
    JustLevel.ClaimDebugLinks()
end

-- Timing / Trace helpers hang on JustLevel* tables (not file locals) so this
-- chunk stays under Lua 5.1's 200-local limit. Live session is memory-only;
-- JustLevelTrace.lua is a separate SavedVariables file — safe to delete.
-- JustLevelTrace is always optional: JustLevel loads and runs without it.

function JustLevel.TimingOn()
    return JustLevelDB and (JustLevelDB.debug or JustLevelDB.trace) and true or false
end

function JustLevel.TraceClock()
    if type(time) == "function" then
        local ok, value = pcall(time)
        if ok and value ~= nil then
            return value
        end
    end
    if GetTime then
        return GetTime()
    end
    return nil
end

function JustLevel.TraceVersion()
    if JustLevelUI and type(JustLevelUI.AddonVersion) == "function" then
        return JustLevelUI.AddonVersion()
    end
    return nil
end

-- True when the optional JustLevelTrace companion is loaded (owns JustLevelTraceDB).
function JustLevel.TraceCompanionLoaded()
    if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "JustLevelTrace")
        if ok then
            return loaded and true or false
        end
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, "JustLevelTrace")
        if ok then
            return loaded and true or false
        end
    end
    return false
end

-- Dest for TraceFlush: companion SavedVariables when present, else a scratch
-- table so /jl trace copy still works without persisting a file.
function JustLevel.TraceDest()
    if JustLevel.TraceCompanionLoaded() then
        JustLevelTraceDB = JustLevelTraceDB or {}
        return JustLevelTraceDB
    end
    if type(JustLevelTraceDB) == "table" then
        return JustLevelTraceDB
    end
    return {}
end

function JustLevel.EnsureTraceSession()
    local session = JustLevelFilter.traceLive
    if type(session) == "table" then
        return session
    end
    session = JustLevelFilter.TraceSessionNew({
        version = JustLevel.TraceVersion(),
        startedAt = JustLevel.TraceClock(),
    })
    JustLevelFilter.traceLive = session
    return session
end

function JustLevel.FlushTraceFile()
    local session = JustLevel.EnsureTraceSession()
    return JustLevelFilter.TraceFlush(session, JustLevel.TraceDest(), {
        version = JustLevel.TraceVersion() or session.version,
        exportedAt = JustLevel.TraceClock(),
    })
end

function JustLevel.WipeTraceFile()
    if not JustLevel.TraceCompanionLoaded() and type(JustLevelTraceDB) ~= "table" then
        return
    end
    JustLevelTraceDB = JustLevelTraceDB or {}
    for key in pairs(JustLevelTraceDB) do
        JustLevelTraceDB[key] = nil
    end
    JustLevelTraceDB.version = JustLevel.TraceVersion()
    JustLevelTraceDB.sampleCount = 0
    JustLevelTraceDB.overrunCount = 0
    JustLevelTraceDB.text = ""
    JustLevelTraceDB.exportedAt = JustLevel.TraceClock()
end

function JustLevel.TraceRecord(info)
    if not (JustLevelDB and JustLevelDB.trace) then
        return
    end
    if not (JustLevelFilter and JustLevelFilter.TraceRecord) then
        return
    end
    -- Memory only while playing; dump/logout writes JustLevelTrace.lua.
    JustLevelFilter.TraceRecord(JustLevel.EnsureTraceSession(), info)
end

function JustLevel.OpenTraceDump()
    local text = JustLevel.FlushTraceFile()
    if type(text) ~= "string" or text == "" then
        say("No Trace yet. Turn Trace on, play, then /jl trace copy.")
        return
    end
    if JustLevelUI and JustLevelUI.ShowDebugCopy then
        JustLevelUI.ShowDebugCopy(
            text,
            "JustLevel Trace",
            "Select all to copy if needed. /reload writes JustLevelTrace.lua; the local Trace watcher hands it to Cursor. File is not settings — safe to delete."
        )
        return
    end
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(text)
    end
end

function JustLevel.ClearTrace()
    JustLevelFilter.traceLive = JustLevelFilter.TraceSessionNew({
        version = JustLevel.TraceVersion(),
        startedAt = JustLevel.TraceClock(),
    })
    JustLevel.WipeTraceFile()
end

-- Started is set while debug or Trace is on. Debug chat stays quiet unless
-- recalculation timing is on. Quiet resumes still refresh /jl debug copy
-- latest; chat only speaks a new worst for that nickname + note.
local function sayRecalc(started, note, name)
    if not started then
        return
    end
    local finished = nowMs()
    if not finished then
        return
    end
    local ms = finished - started
    local info
    if fillRecalcDebug then
        info = fillRecalcDebug(name, ms, note)
    end
    local dump = JustLevelFilter.DebugReport(info)
    if JustLevelFilter.EndTickWork then
        JustLevelFilter.EndTickWork()
    end
    -- Always keep the newest dump for /jl debug copy, even when chat is quiet.
    debugReports.latest = dump
    if JustLevelDB and JustLevelDB.trace then
        JustLevel.TraceRecord(info)
    end
    if not (JustLevelDB and JustLevelDB.debug) then
        return
    end
    if JustLevelFilter.RecalcNewWorst and not JustLevelFilter.RecalcNewWorst(name, note, ms) then
        return
    end
    local id = keepDebugReport(dump)
    hookDebugLinks()
    -- Leave an open copy window alone. A new slice must not replace the text
    -- he is copying, and it must not hide that window.
    say(JustLevelFilter.RecalcChat(name, ms, note, id))
end

-- One nickname per score. Later slices of that score keep it, so a hitch
-- on the scan and the beam that follows it share a name in chat.
local function recalcLabel()
    if recalcSame and type(recalcName) == "string" then
        recalcSame = false
        return recalcName
    end
    recalcSame = false
    recalcSerial = recalcSerial + 1
    recalcName = JustLevelFilter.RecalcName(recalcSerial)
    return recalcName
end

local function pathApi()
    local api = ShortestPathForever and ShortestPathForever.API
    if type(api) ~= "table" then
        return nil
    end
    if type(api.version) ~= "number" or api.version < 1 or api.version > 2 then
        return nil
    end
    return api
end

local function routeSignature(stops)
    local parts = {}
    for i = 1, #stops do
        local stop = stops[i]
        local handins = stop.handins and table.concat(stop.handins, ",") or ""
        parts[#parts + 1] = string.format(
            "%d:%.4f:%.4f:%s:%s:%s:%s:%s:%s:%s:%s",
            stop.map,
            stop.x,
            stop.y,
            stop.title or "",
            stop.tooltip or "",
            stop.kind or "",
            stop.hold and "1" or "0",
            tostring(stop.radius or ""),
            tostring(stop.questID or ""),
            tostring(stop.npc or ""),
            handins
        )
    end
    return table.concat(parts, "|")
end

local function ownsRoute(api)
    if not api or type(api.CurrentStop) ~= "function" then
        return false
    end
    local ok, index = pcall(api.CurrentStop, OWNER)
    return ok and type(index) == "number"
end

local function pathLoading(api)
    if not api or type(api.CurrentStop) ~= "function" then
        return false
    end
    local ok, index, reason = pcall(api.CurrentStop, OWNER)
    return ok and index == nil and reason == "loading"
end

local function journeysDisabled(api)
    if not api or type(api.Guidance) ~= "function" then
        return false
    end
    local ok, point, reason = pcall(api.Guidance)
    return ok and point == nil and reason == "disabled"
end

local function cancelRoute(api)
    if ownsRoute(api) and type(api.Cancel) == "function" then
        pcall(api.Cancel, OWNER)
    end
    if JustLevelPath.ClearPin then
        JustLevelPath.ClearPin()
    end
end

local submitRoute

local function scheduleRouteRetry()
    if retryArmed or retryCount >= RETRY_LIMIT or not (C_Timer and C_Timer.After) then
        return
    end
    retryArmed = true
    retryCount = retryCount + 1
    C_Timer.After(1, function()
        retryArmed = false
        if JustLevel.routePending then
            submitRoute(JustLevel.steps or {})
        end
    end)
end

local function watchPath(api)
    if pathWatch or type(api.Subscribe) ~= "function" then
        return
    end
    local ok, unsub = pcall(api.Subscribe, function(changes)
        if submitting or not JustLevelDB or not JustLevelDB.enabled then
            return
        end
        -- Dropping the route on the way into an instance is our cancel, not the player.
        if ignorePathClear then
            local droppedOk, droppedWhy = pcall(api.Ended, OWNER)
            if droppedOk and droppedWhy == "cleared" then
                ignorePathClear = false
                return
            end
        end
        if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
            return
        end
        if changes and not (changes.ended or changes.stop or changes.changed or changes.started) then
            return
        end
        if ownsRoute(api) or pathLoading(api) then
            return
        end
        local endedOk, why = pcall(api.Ended, OWNER)
        if endedOk and why == "loading" then
            return
        end
        if endedOk and why == "cleared" then
            -- Replacing the route while a navigate pin is being sent is our
            -- submit, not the player picking a different waypoint.
            if JustLevel.retargeting then
                return
            end
            if JustLevelArrow and JustLevelArrow.ReleaseManual and JustLevelArrow.ReleaseManual() then
                JustLevel.Retarget()
                return
            end
            clearedKey = triedKey or routeKey
            return
        end
        routeKey = nil
        JustLevel.routePending = true
        submitRoute(JustLevel.steps or {})
    end)
    if ok then
        pathWatch = unsub or true
    end
end

local sentPath

local function selectedPath()
    return JustLevelPath.Normalize(JustLevelDB and JustLevelDB.pathing)
end

-- A dungeon guide is already ordered. Shortest Path reorders a multi-stop
-- route toward the nearest pin, so the arrow would leave step 1, and the
-- search is the slow part of a refresh that only has a few steps. Send the
-- first place. The next refresh sends whatever step 1 is then.
-- EasyFind plans a multi-stop trip in quest-log order. The score already
-- picked the closest legal step, so the GPS only walks that one.
-- A context switch tax made the same choice for the quest log. The arrow
-- follows that step instead of a nearer pin in another zone.
local function routeStopLimit()
    local guide = JustLevel.meta and JustLevel.meta.guide
    local pinned = guide and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guide)
    if pinned or (JustLevelPath.OneStep and JustLevelPath.OneStep(selectedPath())) then
        return 1
    end
    return JustLevelFilter.GuidedStopLimit(JustLevelDB and JustLevelDB.contextSwitchYards)
end

-- EasyFind's target button wants the creature's name. Shortest Path uses the npc id.
-- `limit` overrides the usual stop count so a publish handoff can send only the
-- current step while a later tick expands a multi-stop SPF journey.
local function namedStops(steps, limit)
    -- Navigate replaces step 1 with that card. One stop, so the pathing addon
    -- cannot walk past it or reorder toward a nearer pin. A finished card
    -- clears here and the list below is step 1 again.
    local navStop = JustLevelArrow and JustLevelArrow.RouteStop and JustLevelArrow.RouteStop()
    if navStop then
        return { navStop }
    end
    -- Ready fly: pathing walks to the boarding roost before the land step.
    -- The stop title names the land roost ("Fly to …"); quietArrival is always
    -- set so EasyFind skips its arrival sound at the board pin.
    local board = JustLevelFlights and JustLevelFlights.BoardPlace and JustLevelFlights.BoardPlace()
    if board then
        local stop = {
            map = board.map,
            x = board.x,
            y = board.y,
            title = board.title,
            kind = "talk",
            source = "flight",
            quietArrival = true,
        }
        if type(board.npcName) == "string" and board.npcName ~= "" then
            stop.npcName = board.npcName
        end
        return { stop }
    end
    if limit == nil then
        limit = routeStopLimit()
    end
    local showLevel = JustLevelDB and JustLevelDB.showQuestLevel and true or false
    local stops = JustLevelFilter.RouteStops(steps, limit, showLevel)
    if selectedPath() ~= "easyfind" or type(steps) ~= "table" then
        return stops
    end
    local filled = 0
    for i = 1, #steps do
        if JustLevelFilter.RouteStop(steps[i]) then
            filled = filled + 1
            local step = steps[i]
            local who = step.npcName
            if type(who) ~= "string" or who == "" then
                local target = step.targets and step.targets[1]
                who = target and target.name
            end
            if type(who) == "string" and who ~= "" and stops[filled] then
                stops[filled].npcName = who
            end
            if filled >= #stops then
                break
            end
        end
    end
    return stops
end

local function stopKey(stops)
    local key = routeSignature(stops)
    if selectedPath() ~= "easyfind" then
        return key
    end
    local names = {}
    for i = 1, #stops do
        names[i] = stops[i].npcName or ""
    end
    return key .. "#" .. table.concat(names, ",")
end

-- Drop the previous Route provider's pin before another one engages.
local function clearPathProvider(id)
    id = JustLevelPath.Normalize(id)
    if id == "easyfind" or id == "pathlab" or id == "zugzuggo" then
        JustLevelPath.Clear(id)
        return
    end
    if id == "spf" then
        local api = pathApi()
        if api and type(api.Cancel) == "function" then
            ignorePathClear = true
            pcall(api.Cancel, OWNER)
            ignorePathClear = false
        end
        if JustLevelPath.ClearPin then
            JustLevelPath.ClearPin()
        end
        return
    end
    if id == "builtin" then
        if JustLevelPath.ClearPin then
            JustLevelPath.ClearPin()
        end
        if JustLevelArrow then
            if JustLevelArrow.ReleaseManual then
                JustLevelArrow.ReleaseManual()
            end
            if JustLevelArrow.Refresh then
                JustLevelArrow.Refresh()
            end
        end
    end
end

-- Route / /jl path: clear the prior provider, then store the new choice.
-- Returns true when the selection changed.
function JustLevel.SetPathing(pick)
    pick = JustLevelPath.Normalize(pick)
    local previous = JustLevelPath.Normalize(JustLevelDB and JustLevelDB.pathing)
    if previous == pick then
        return false
    end
    local guiding = sentPath or previous
    JustLevelDB.pathing = pick
    JustLevelPath.SyncArrow(JustLevelDB)
    clearPathProvider(guiding)
    if sentPath and sentPath ~= guiding and sentPath ~= pick then
        clearPathProvider(sentPath)
    end
    sentPath = nil
    routeKey = nil
    clearedKey = nil
    blockedKey = nil
    triedKey = nil
    retryCount = 0
    submitBurst = 0
    return true
end

local function adoptPath(id)
    if sentPath == id then
        return
    end
    if sentPath then
        clearPathProvider(sentPath)
    end
    sentPath = id
    routeKey = nil
    clearedKey = nil
    blockedKey = nil
    triedKey = nil
    retryCount = 0
    submitBurst = 0
end

-- The arrow is Shortest Path Forever's. A held objective used to carry its
-- quest id, and the quest blob then counted as arrival, so the arrow never
-- drew while you were still in that area. RouteStop leaves the quest id off.
local function submitShortest(steps, resetBurst, limit)
    local api = pathApi()
    if not api then
        JustLevel.routePending = true
        scheduleRouteRetry()
        return
    end
    watchPath(api)
    if not JustLevelDB.enabled then
        routeKey = ""
        clearedKey = nil
        blockedKey = nil
        JustLevel.routePending = false
        cancelRoute(api)
        return
    end
    local stops = namedStops(steps, limit)
    local key = stopKey(stops)
    if key ~= triedKey then
        triedKey = key
        retryCount = 0
    end
    if resetBurst then
        submitBurst = 0
    end
    if key == clearedKey then
        JustLevel.routePending = false
        return
    end
    -- The full list was refused and the current step is already guiding.
    -- Sending the list again would restart that arrow on every refresh.
    if key == blockedKey and routeKey and (ownsRoute(api) or pathLoading(api)) then
        JustLevel.routePending = false
        return
    end
    if key == routeKey and (ownsRoute(api) or pathLoading(api)) then
        if ownsRoute(api) then
            retryCount = 0
            submitBurst = 0
        end
        JustLevel.routePending = false
        return
    end
    if key == "" then
        routeKey = ""
        JustLevel.routePending = false
        cancelRoute(api)
        return
    end
    if submitBurst >= SUBMIT_BURST then
        JustLevel.routePending = true
        return
    end
    submitBurst = submitBurst + 1
    submitting = true
    local accepted = false
    if type(api.NavigateRoute) == "function" then
        local ok, result = pcall(api.NavigateRoute, OWNER, stops)
        accepted = ok and result == true
        -- One stop the client cannot place refuses the whole list. The
        -- current step is the arrow, so try it on its own.
        if not accepted and #stops > 1 and not journeysDisabled(api) then
            ok, result = pcall(api.NavigateRoute, OWNER, { stops[1] })
            if ok and result == true then
                accepted = true
                blockedKey = triedKey
                stops = { stops[1] }
                key = stopKey(stops)
            end
        end
    elseif type(api.Navigate) == "function" then
        local stop = stops[1]
        local ok, result = pcall(api.Navigate, OWNER, stop.map, stop.x, stop.y, stop.title, stop.kind)
        accepted = ok and result == true
    end
    submitting = false
    if accepted then
        routeKey = key
        clearedKey = nil
        if key == triedKey then
            blockedKey = nil
        end
        JustLevel.routePending = false
        if ownsRoute(api) then
            retryCount = 0
            submitBurst = 0
        end
        if JustLevelPath.PinOverlayReady and JustLevelPath.PinOverlayReady() then
            JustLevelPath.StylePin(stops)
        end
        return
    end
    routeKey = nil
    JustLevel.routePending = true
    if not journeysDisabled(api) then
        scheduleRouteRetry()
    end
end

local function markAccepted(key)
    routeKey = key
    clearedKey = nil
    if key == triedKey then
        blockedKey = nil
    end
    JustLevel.routePending = false
    retryCount = 0
    submitBurst = 0
end

-- EasyFind's GPS plans these stops in quest-log order. It has no owner id,
-- so a route the player clears stays cleared until the steps change. The
-- line on the map is the previous order until that plan starts.
-- PathLab's SetGoal and ZugZugGo's SetStops are the same shape: one
-- destination, no owner id, and a clear that we detect by the pin/route
-- vanishing. WaypointUI styles that pin when loaded (StylePin), not as Route.
local function submitGoalPath(provider, steps, resetBurst, limit)
    if not JustLevelPath.Ready(provider) then
        JustLevel.routePending = true
        scheduleRouteRetry()
        return
    end
    if not JustLevelDB.enabled then
        routeKey = ""
        clearedKey = nil
        blockedKey = nil
        JustLevel.routePending = false
        JustLevelPath.Release(provider)
        return
    end
    local stops = namedStops(steps, limit)
    local key = stopKey(stops)
    if key ~= triedKey then
        triedKey = key
        retryCount = 0
    end
    if resetBurst then
        submitBurst = 0
    end
    if key == clearedKey then
        JustLevel.routePending = false
        return
    end
    if key == blockedKey and routeKey and JustLevelPath.Leading() then
        JustLevel.routePending = false
        return
    end
    if key == routeKey and JustLevelPath.Leading() then
        JustLevel.routePending = false
        retryCount = 0
        submitBurst = 0
        return
    end
    if key == "" then
        routeKey = ""
        JustLevel.routePending = false
        JustLevelPath.Release(provider)
        return
    end
    if submitBurst >= SUBMIT_BURST then
        JustLevel.routePending = true
        return
    end
    submitBurst = submitBurst + 1
    local accepted = JustLevelPath.Navigate(provider, stops)
    if not accepted and #stops > 1 then
        -- One place the GPS cannot reach refuses the trip. The current step still goes.
        accepted = JustLevelPath.Navigate(provider, { stops[1] })
        if accepted then
            markAccepted(stopKey({ stops[1] }))
            blockedKey = triedKey
            return
        end
    end
    if accepted then
        markAccepted(key)
        return
    end
    routeKey = nil
    JustLevel.routePending = true
    scheduleRouteRetry()
end

local function submitEasyFind(steps, resetBurst, limit)
    submitGoalPath("easyfind", steps, resetBurst, limit)
end

local function submitPathLab(steps, resetBurst, limit)
    submitGoalPath("pathlab", steps, resetBurst, limit)
end

local function submitZugZugGo(steps, resetBurst, limit)
    submitGoalPath("zugzuggo", steps, resetBurst, limit)
end

local function instanceKind()
    local inside = false
    local kind
    if type(IsInInstance) == "function" then
        local ok, inInstance, instanceType = pcall(IsInInstance)
        if ok and inInstance then
            inside = true
            kind = instanceType
        end
    end
    if type(GetInstanceInfo) == "function" and (not inside or not JustLevelFilter.PausesRouting(kind)) then
        local ok, _, instanceType = pcall(GetInstanceInfo)
        if ok and type(instanceType) == "string" and instanceType ~= "" and instanceType ~= "none" then
            if not inside then
                inside = JustLevelFilter.PausesRouting(instanceType)
            end
            if inside then
                kind = instanceType
            end
        end
    end
    if not inside then
        return nil
    end
    return kind
end

function JustLevel.RoutingPaused()
    return JustLevelFilter.PausesRouting(instanceKind())
end

-- A taxi ride is not a new place. Zone lines and the relocate check would
-- otherwise rescore from the air on the way to the hop you already took.
function JustLevel.InFlight()
    if not (JustLevelFlights and JustLevelFlights.OnTaxi and JustLevelFlights.OnTaxi()) then
        return false
    end
    airborne = true
    return true
end

local function resumeAfterFlight()
    if not airborne or JustLevel.InFlight() then
        return false
    end
    airborne = false
    airborneRebuild = false
    lastRouteOrigin = nil
    lastRecalcAt = 0
    routeKey = nil
    if JustLevelFilter and JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    if JustLevelData and JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    elseif invalidateGuideData then
        invalidateGuideData()
    end
    -- Forced: a landing must republish even when the post-recalc cooldown
    -- would otherwise keep the ride card from the roost the player left.
    JustLevel.Refresh(true)
    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, function()
            if JustLevel.InFlight and JustLevel.InFlight() then
                return
            end
            if JustLevelFilter and JustLevelFilter.ResetPlayerSpot then
                JustLevelFilter.ResetPlayerSpot()
            end
            lastRouteOrigin = nil
            lastRecalcAt = 0
            routeKey = nil
            if JustLevelData and JustLevelData.DropBuiltGuides then
                JustLevelData.DropBuiltGuides()
            end
            JustLevel.Refresh(true)
        end)
    end
    return true
end

function JustLevel.HubPaused()
    return ((GetTime and GetTime()) or 0) < hubPauseUntil
end

local function recalcCooldownLeft()
    local cooldown = JustLevelFilter.RECALC_COOLDOWN_SECONDS or 5
    local left = (lastRecalcAt + cooldown) - ((GetTime and GetTime()) or 0)
    if left < 0 then
        return 0
    end
    return left
end

function JustLevel.RecalcCooling()
    return recalcCooldownLeft() > 0
end

-- Automatic recalculation waits out a flight already in the air, the hub
-- pause, the post-recalc cooldown, and about RELOCATE_YARDS from the last
-- finished score.
function JustLevel.RecalcBlocked()
    if JustLevel.InFlight() then
        return true
    end
    if JustLevel.HubPaused() then
        return true
    end
    if JustLevel.RecalcCooling() then
        return true
    end
    -- A quest-log change is queued. It does not wait until you walk away.
    if scoreQueued then
        return false
    end
    if lastRouteOrigin and not movedFromRecalc() then
        return true
    end
    return false
end

-- Accepting or turning in waits so a hub stop is not rescored mid-handoff.
local function pauseHubRouting(seconds)
    seconds = tonumber(seconds) or JustLevelFilter.HUB_PAUSE_SECONDS or 5
    if seconds < 0 then
        seconds = 0
    end
    hubPauseUntil = ((GetTime and GetTime()) or 0) + seconds
    if scheduleRecalcResume then
        scheduleRecalcResume()
    end
end

-- Entering a dungeon, raid, or battleground drops the live path once.
-- Leaving lets the next refresh send it again.
local function noteInstancePause()
    local paused = JustLevel.RoutingPaused()
    if paused == instancePaused then
        return paused
    end
    instancePaused = paused
    local keepStages = JustLevel.DungeonGuideOpen and JustLevel.DungeonGuideOpen()
        and JustLevelData and JustLevelData.DungeonStagesReady and JustLevelData.DungeonStagesReady(JustLevelDB.guide)
    if keepStages then
        JustLevel.portalCrossed = (GetTime and GetTime()) or 0
    end
    if not paused then
        return false
    end
    -- A best-path slice in progress would keep asking the pathing addon.
    if keepStages and JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    elseif JustLevelData and JustLevelData.Invalidate then
        JustLevelData.Invalidate()
    end
    clearPathProvider(selectedPath())
    sentPath = nil
    routeKey = nil
    JustLevel.routePending = true
    return true
end

submitRoute = function(steps, resetBurst, limit)
    if JustLevel.InFlight() then
        return
    end
    if noteInstancePause() then
        JustLevel.routePending = true
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        JustLevel.routePending = true
        return
    end
    local id = selectedPath()
    adoptPath(id)
    if id == "builtin" then
        JustLevel.routePending = false
        if JustLevelDB.enabled and JustLevelPath.PinOverlayReady and JustLevelPath.PinOverlayReady() then
            local stops = namedStops(steps, limit or 1)
            if #stops > 0 then
                JustLevelPath.StylePin(stops)
            else
                JustLevelPath.ClearPin()
            end
        elseif JustLevelPath.ClearPin then
            JustLevelPath.ClearPin()
        end
        return
    end
    if id == "easyfind" then
        submitEasyFind(steps, resetBurst, limit)
        return
    end
    if id == "pathlab" then
        submitPathLab(steps, resetBurst, limit)
        return
    end
    if id == "zugzuggo" then
        submitZugZugGo(steps, resetBurst, limit)
        return
    end
    submitShortest(steps, resetBurst, limit)
end

function JustLevel.Retarget()
    if JustLevel.retargeting then
        return
    end
    if not JustLevelDB or not JustLevelDB.enabled then
        return
    end
    JustLevel.retargeting = true
    routeKey = nil
    clearedKey = nil
    blockedKey = nil
    triedKey = nil
    JustLevel.routePending = true
    submitRoute(JustLevel.steps or {}, true)
    JustLevel.retargeting = false
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    end
end

JustLevelPath.OnCleared(function()
    if sentPath ~= "easyfind" and sentPath ~= "pathlab" and sentPath ~= "zugzuggo" then
        return
    end
    if JustLevel.retargeting then
        return
    end
    if JustLevelArrow and JustLevelArrow.ReleaseManual and JustLevelArrow.ReleaseManual() then
        JustLevel.Retarget()
        return
    end
    clearedKey = triedKey or routeKey
end)

local campInArea = {}

local function stepInCamp(step)
    return campInArea[step] and true or false
end

-- Standing on Thalon, Catch of the Day is still inside the 150-yard camp.
-- True when this row is the unlearned master underfoot, not a taxi ride.
local function flightMasterAtFeet(step)
    if type(step) ~= "table" or step.skipped or step.ride or step.kind ~= "flight" then
        return false
    end
    local limit = (JustLevelFlights and JustLevelFlights.AT_MASTER_YARDS) or 20
    local yards = JustLevel.StepYards and JustLevel.StepYards(step)
    if type(yards) == "number" then
        return yards <= limit
    end
    local origin
    if JustLevelFilter and JustLevelFilter.LivePlayerSpot then
        origin = JustLevelFilter.LivePlayerSpot()
    end
    if not origin and playerWorldSpot then
        origin = playerWorldSpot()
    end
    if JustLevelFlights and JustLevelFlights.MapSeconds then
        local seconds = JustLevelFlights.MapSeconds(origin, step)
        local speed = (JustLevelTravel and JustLevelTravel.RUN_YARDS_PER_SECOND) or 7
        if type(seconds) == "number" and speed > 0 then
            return (seconds * speed) <= limit
        end
    end
    return false
end

local function settleFront(steps)
    if JustLevelFilter.PreferKillArea then
        JustLevelFilter.PreferKillArea(steps, stepInCamp)
    end
    -- Put the unlearned flight path back in front so the pane tick does
    -- not wait for a 100-yard relocation to recommend it.
    if JustLevelFilter.PreferAtFeetFlight then
        JustLevelFilter.PreferAtFeetFlight(steps, flightMasterAtFeet)
    end
    if JustLevel.MergeCamp then
        JustLevel.PublishCamp(JustLevel.MergeCamp(steps), steps)
    end
end

local function orderFront(steps)
    if not JustLevelFilter.PreferKillArea then
        return
    end
    if JustLevel.PrepareCamp then
        JustLevel.PrepareCamp(steps)
    end
    settleFront(steps)
end

-- The last list each guide showed. Switching away while Leveling is still
-- scoring, or while its cache key no longer matches, would otherwise paint
-- the dungeon or profession list in Leveling's place. Inside an instance,
-- dungeon Build yields (#226); this cache restores a guide you already saw
-- until its fresh scan finishes. Across sessions the same map lives on the
-- character's SavedVariables record (see JustLevelGuides.StoreSessionViews).
local guideView = {}
-- True only while login/reload is painting the prior session's list. A
-- restore must not play the guide-select clip.
local restoringSession = false

local function sessionVersion()
    if JustLevelUI and JustLevelUI.AddonVersion then
        return JustLevelUI.AddonVersion()
    end
    return "dev"
end

local function copyStepList(steps)
    local copy = {}
    if type(steps) ~= "table" then
        return copy
    end
    for i = 1, #steps do
        copy[i] = steps[i]
    end
    return copy
end

local function copyMeta(meta)
    local copy = {}
    if type(meta) ~= "table" then
        return copy
    end
    for key, value in pairs(meta) do
        copy[key] = value
    end
    return copy
end

-- Strip finished quests and learned flight paths before a list is cached or painted.
local function pruneStepList(steps, logged)
    if type(steps) ~= "table" or not JustLevelData then
        return steps, false
    end
    local changed = false
    -- Reload paints the saved list before the quest log is readable. Pruning
    -- then treats every logged dungeon quest as gone and leaves one pickup.
    local logReady = logged or not JustLevelData.QuestLogReady or JustLevelData.QuestLogReady()
    if logReady and JustLevelData.PruneFinishedQuests then
        local pruned, did = JustLevelData.PruneFinishedQuests(steps, logged)
        if did then
            steps = pruned
            changed = true
        end
    end
    if JustLevelData.PruneKnownFlights then
        local pruned, did = JustLevelData.PruneKnownFlights(steps)
        if did then
            steps = pruned
            changed = true
        end
    end
    return steps, changed
end

local persistGuideViews
local pruneGuideViews
local pruneFlightGuideViews
local routeSettings

local function rememberGuide(steps, meta, logged)
    if type(meta) ~= "table" or type(meta.guide) ~= "string" or meta.guide == "" then
        return
    end
    if meta.waiting then
        return
    end
    if type(steps) ~= "table" then
        return
    end
    -- An empty score preview is not the list the player was reading.
    if meta.routing and not steps[1] then
        return
    end
    steps = pruneStepList(steps, logged)
    local savedMeta = copyMeta(meta)
    -- Store the presentation, not the in-flight score flags. ShownRoute puts
    -- routing/scanning back on while a fresh Build is still running.
    savedMeta.routing = nil
    savedMeta.scanning = nil
    savedMeta.scanNote = nil
    -- Tab switches only need the in-memory view. PLAYER_LOGOUT already
    -- serializes all views, including every spawn on every step.
    guideView[meta.guide] = {
        steps = copyStepList(steps),
        meta = savedMeta,
    }
end

-- Drop the in-memory presentation map. The character's SavedVariables keep
-- the warm-load copy until the next login restores it.
local function forgetGuideViews()
    guideView = {}
end

persistGuideViews = function()
    if not JustLevelDB or not JustLevelGuides.StoreSessionViews then
        return
    end
    JustLevelGuides.StoreSessionViews(JustLevelDB, guideView, sessionVersion())
end

-- Drop turned-in quests from every guide's presentation cache so switching
-- tabs cannot resurrect a hand-in the player already finished.
pruneGuideViews = function(questIds)
    if type(questIds) ~= "table" or not questIds[1] then
        return false
    end
    if not (JustLevelFilter and JustLevelFilter.DropQuestSteps) then
        return false
    end
    local any = false
    for guideId, saved in pairs(guideView) do
        if type(saved) == "table" and type(saved.steps) == "table" then
            local steps = saved.steps
            local changed = false
            for i = 1, #questIds do
                local id = questIds[i]
                local nextSteps, dropped = JustLevelFilter.DropQuestSteps(steps, id, "all")
                if dropped then
                    steps = nextSteps
                    changed = true
                end
            end
            if changed then
                any = true
                if steps[1] then
                    saved.steps = copyStepList(steps)
                else
                    guideView[guideId] = nil
                end
            end
        end
    end
    if any then
        persistGuideViews()
    end
    return any
end

-- Drop learned flight paths from every guide's presentation cache so a tab
-- switch or warm restore cannot resurrect "get the flight path".
pruneFlightGuideViews = function(flightIds)
    if type(flightIds) ~= "table" or not flightIds[1] then
        return false
    end
    if not (JustLevelFilter and JustLevelFilter.DropFlightSteps) then
        return false
    end
    local any = false
    for guideId, saved in pairs(guideView) do
        if type(saved) == "table" and type(saved.steps) == "table" then
            local steps = saved.steps
            local changed = false
            for i = 1, #flightIds do
                local id = flightIds[i]
                local nextSteps, dropped = JustLevelFilter.DropFlightSteps(steps, id)
                if dropped then
                    steps = nextSteps
                    changed = true
                end
            end
            if changed then
                any = true
                if steps[1] then
                    saved.steps = copyStepList(steps)
                else
                    guideView[guideId] = nil
                end
            end
        end
    end
    if any then
        persistGuideViews()
    end
    return any
end

-- Pull this character's last-session views into memory. Version mismatch or
-- a bad shape leaves guideView empty and clears the saved cache.
local function restoreGuideViews()
    if not JustLevelDB or not JustLevelGuides.RestoreSessionViews then
        guideView = {}
        return
    end
    guideView = JustLevelGuides.RestoreSessionViews(JustLevelDB, sessionVersion()) or {}
    local dirty = false
    for guideId, saved in pairs(guideView) do
        if type(saved) == "table" and type(saved.steps) == "table" then
            local pruned, changed = pruneStepList(saved.steps)
            if changed then
                dirty = true
                if type(pruned) == "table" and pruned[1] then
                    saved.steps = pruned
                else
                    guideView[guideId] = nil
                end
            end
        end
    end
    if dirty then
        persistGuideViews()
    end
end

-- Guide-switch paint helpers compile in their own function so this file stays
-- under Lua 5.1's 200-local limit on the main chunk.
(function()
    local function pruneSavedGuideSteps(steps, logged)
        if type(steps) ~= "table" then
            return steps
        end
        local pruned = pruneStepList(steps, logged)
        if type(pruned) ~= "table" or not pruned[1] then
            return pruned
        end
        if JustLevelData.PruneLockedChainSteps then
            local chainPruned, changed = JustLevelData.PruneLockedChainSteps(pruned, logged)
            if changed and type(chainPruned) == "table" then
                pruned = chainPruned
            end
        end
        return pruned
    end

    local function playerLevelNow(fallback)
        if UnitLevel then
            local ok, level = pcall(UnitLevel, "player")
            if ok and type(level) == "number" and level > 0 then
                return level
            end
        end
        return tonumber(fallback) or 1
    end

    local function relevelSavedGuide(id, steps, meta)
        if type(steps) ~= "table" or type(meta) ~= "table" then
            return nil, nil, false
        end
        local level = playerLevelNow(meta.playerLevel)
        local before = tonumber(meta.playerLevel) or 1
        if level <= before then
            return steps, meta, true
        end
        if JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(id) then
            if JustLevelData.NoteDungeonLevel then
                JustLevelData.NoteDungeonLevel(id, level)
            end
            if not JustLevelData.SwapDungeonStages then
                return nil, nil, false
            end
            local copiedMeta = copyMeta(meta)
            copiedMeta.playerLevel = level
            local settings = routeSettings()
            settings.guide = id
            local ok, swapped, covered = pcall(
                JustLevelData.SwapDungeonStages,
                copyStepList(steps),
                settings,
                copiedMeta
            )
            if not ok or not covered then
                return nil, nil, false
            end
            if swapped then
                if JustLevelData.SyncProgress then
                    JustLevelData.SyncProgress(swapped)
                end
                return swapped, copiedMeta, true
            end
            return steps, copiedMeta, true
        end
        if JustLevelData.PrebuiltGuide and JustLevelData.PrebuiltGuide(id) then
            local copiedSteps = copyStepList(steps)
            local copiedMeta = copyMeta(meta)
            local ok, updated = pcall(JustLevelData.RelevelGuide, copiedSteps, copiedMeta, level, JustLevel.skip)
            if ok and type(updated) == "table" then
                copiedMeta.playerLevel = level
                return updated, copiedMeta, true
            end
            return nil, nil, false
        end
        return steps, meta, true
    end

    local function paintSwitchRows(steps, meta, from)
        -- A fresh publish (even for the same guide) owns the row pool now.
        -- Resuming the saved list would restart both paints at row one.
        if JustLevel.steps ~= steps or JustLevel.meta ~= meta or JustLevelDB.guide ~= meta.guide then
            return
        end
        local started = nowMs()
        local function stop()
            return nowMs() - started >= JustLevelFilter.SLICE_BUDGET_MS
        end
        local nextRow = JustLevelUI.Show(steps, meta, from, stop)
        if type(nextRow) == "number" then
            C_Timer.After(0, function()
                paintSwitchRows(steps, meta, nextRow)
            end)
        end
    end

    function JustLevel.PaintSavedGuide(id, sliceRows, logged)
        if type(id) ~= "string" or id == "" then
            return false
        end
        local saved = guideView[id]
        if type(saved) ~= "table" or type(saved.steps) ~= "table" or not saved.steps[1] then
            return false
        end
        if type(saved.meta) ~= "table" or saved.meta.guide ~= id then
            return false
        end
        local steps = pruneSavedGuideSteps(saved.steps, logged)
        if type(steps) ~= "table" or not steps[1] then
            guideView[id] = nil
            return false
        end
        local meta = copyMeta(saved.meta)
        local releveled, releveledMeta, ok = relevelSavedGuide(id, steps, meta)
        if not ok then
            return false
        end
        steps, meta = releveled, releveledMeta
        -- PLAYER_LOGOUT writes the views. Don't deep-copy every guide's
        -- spawn lists here just because one guide changed.
        if steps ~= saved.steps then
            saved.steps = copyStepList(steps)
            saved.meta = copyMeta(meta)
        elseif meta.playerLevel and meta.playerLevel ~= saved.meta.playerLevel then
            saved.meta.playerLevel = meta.playerLevel
        end
        JustLevel.steps = copyStepList(steps)
        JustLevel.meta = meta
        if JustLevelUI and JustLevelUI.Show then
            if sliceRows and C_Timer and C_Timer.After and type(debugprofilestop) == "function" then
                paintSwitchRows(JustLevel.steps, meta)
            else
                JustLevelUI.Show(JustLevel.steps, JustLevel.meta)
            end
        end
        return true
    end

    function JustLevel.WarmLoadGuide()
        if not (JustLevelDB and JustLevelDB.guide) then
            return false
        end
        restoringSession = true
        local painted = JustLevel.PaintSavedGuide(JustLevelDB.guide, false)
        restoringSession = false
        return painted
    end
end)()

-- The pane tick calls this so a kill or collect camp you walk into leads,
-- and its target row shows, without waiting for a quest event.
function JustLevel.SyncFront()
    if publishJob or JustLevel.InFlight() then
        return false
    end
    local steps = JustLevel.steps
    local meta = JustLevel.meta
    if type(steps) ~= "table" or type(meta) ~= "table" or meta.guide ~= JustLevelGuides.DYNAMIC then
        return false
    end
    local first = steps[1]
    if not first or first.skipped then
        return false
    end
    orderFront(steps)
    if steps[1] == first then
        return false
    end
    JustLevelUI.Show(steps, meta)
    submitRoute(steps)
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    end
    return true
end

-- The list on screen is the order the map line should follow. A full score
-- can still replace it later. This sends the order already showing.
local function pushLogRoute(steps)
    if type(steps) ~= "table" then
        steps = {}
    end
    local meta = JustLevel.meta
    if meta and meta.guide == JustLevelGuides.DYNAMIC then
        orderFront(steps)
    end
    JustLevel.steps = steps
    rememberGuide(steps, meta)
    if JustLevelUI and JustLevelUI.Show then
        JustLevelUI.Show(steps, meta)
    end
    submitRoute(steps)
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    end
end

routeSettings = function()
    return {
        levelsBelow = JustLevelDB.levelsBelow,
        levelsAbove = JustLevelDB.levelsAbove,
        hideEscorts = JustLevelDB.hideEscorts and true or false,
        hideRepeatable = JustLevelDB.hideRepeatable and true or false,
        hidePvp = JustLevelDB.hidePvp and true or false,
        hideElite = JustLevelDB.hideElite and true or false,
        instancePickups = JustLevelDB.instancePickups,
        attunePickups = JustLevelDB.attunePickups,
        guide = JustLevelDB.guide,
        skip = JustLevel.skip,
        scoreFar = scoreFarPending and true or false,
        routeStrategy = JustLevelDB.routeStrategy,
    }
end

local spawnPrefetchArmed = false

-- Warm deferred Questie spawn tables only when no route job is open. One
-- decode per idle tick; a huge cold table can still hitch this frame
-- (residual risk — not billed to scan Trace phases).
local function scheduleSpawnPrefetch()
    if spawnPrefetchArmed or not (C_Timer and C_Timer.After) then
        return
    end
    if not (JustLevelData and JustLevelData.SpawnPrefetchPending and JustLevelData.SpawnPrefetchPending()) then
        return
    end
    spawnPrefetchArmed = true
    C_Timer.After(0, function()
        spawnPrefetchArmed = false
        if JustLevelData.coldSpawnDeferActive
            or (JustLevelData.RouteJobActive and JustLevelData.RouteJobActive())
            or publishJob then
            scheduleSpawnPrefetch()
            return
        end
        if JustLevelData.PrefetchDrain then
            JustLevelData.PrefetchDrain(1)
        end
        if JustLevelData.SpawnPrefetchPending and JustLevelData.SpawnPrefetchPending() then
            scheduleSpawnPrefetch()
            return
        end
        if JustLevelData.SpawnPrefetchNeedsRefresh and JustLevelData.SpawnPrefetchNeedsRefresh() then
            if JustLevelData.ClearSpawnPrefetchRefresh then
                JustLevelData.ClearSpawnPrefetchRefresh()
            end
            JustLevel.Refresh(true)
        end
    end)
end

-- Finish a cold dungeon progress scan off the quest-log refresh. Each
-- resume stays near the frame budget, then the step bar recounts.
-- The armed flag lives on JustLevel so this file stays under Lua 5.1's
-- 200 locals.
function JustLevel.ScheduleDungeonProgressFill()
    if JustLevel.progressFillArmed or not (C_Timer and C_Timer.After) then
        return
    end
    if not (JustLevelData and JustLevelData.DungeonProgressFillPending and JustLevelData.DungeonProgressFillPending()) then
        return
    end
    JustLevel.progressFillArmed = true
    C_Timer.After(0, function()
        JustLevel.progressFillArmed = false
        if JustLevelData.coldSpawnDeferActive
            or (JustLevelData.RouteJobActive and JustLevelData.RouteJobActive())
            or publishJob then
            JustLevel.ScheduleDungeonProgressFill()
            return
        end
        if JustLevelData.ContinueDungeonProgressFill then
            JustLevelData.ContinueDungeonProgressFill()
        end
        if JustLevelData.DungeonProgressFillPending and JustLevelData.DungeonProgressFillPending() then
            JustLevel.ScheduleDungeonProgressFill()
            return
        end
        if JustLevel.steps and JustLevel.meta and JustLevelUI and JustLevelUI.SyncGuideStepProgress then
            JustLevelUI.SyncGuideStepProgress(JustLevel.steps, JustLevel.meta)
            if JustLevelUI.RefreshProgress then
                JustLevelUI.RefreshProgress()
            end
        end
    end)
end

-- Finish the follow-up candidate list off the quest-log splice, then add
-- any pickup that list unlocked.
-- The armed flag lives on JustLevel so this file stays under Lua 5.1's
-- 200 locals.
function JustLevel.ScheduleFollowUpFill()
    if JustLevel.followUpFillArmed or not (C_Timer and C_Timer.After) then
        return
    end
    if not (JustLevelData and JustLevelData.FollowUpFillPending and JustLevelData.FollowUpFillPending()) then
        return
    end
    JustLevel.followUpFillArmed = true
    C_Timer.After(0, function()
        JustLevel.followUpFillArmed = false
        if JustLevelData.coldSpawnDeferActive
            or (JustLevelData.RouteJobActive and JustLevelData.RouteJobActive())
            or publishJob then
            JustLevel.ScheduleFollowUpFill()
            return
        end
        if JustLevelData.ContinueFollowUpFill then
            JustLevelData.ContinueFollowUpFill()
        end
        if JustLevelData.FollowUpFillPending and JustLevelData.FollowUpFillPending() then
            JustLevel.ScheduleFollowUpFill()
            return
        end
        if JustLevel.SwapDungeonStages and JustLevel.SwapDungeonStages() then
            return
        end
        if JustLevel.steps and JustLevelData.SpliceDungeonPickups and JustLevelDB
            and JustLevelDB.guide ~= JustLevelGuides.DYNAMIC then
            local spliced, didSplice = JustLevelData.SpliceDungeonPickups(JustLevel.steps, routeSettings())
            if didSplice then
                pushLogRoute(spliced)
            end
        end
    end)
end

local function continueRebuild()
    if not (C_Timer and C_Timer.After) then
        return
    end
    local serial = publishSerial
    C_Timer.After(0, function()
        if serial ~= publishSerial then
            return
        end
        local dungeonOpen = JustLevelDB and JustLevelGuides and JustLevelGuides.DungeonById
            and JustLevelGuides.DungeonById(JustLevelDB.guide)
        if (JustLevel.InFlight() and not airborneRebuild)
            or (JustLevel.RoutingPaused() and not dungeonOpen)
            or JustLevel.HubPaused() then
            if JustLevelData.Invalidate then
                JustLevelData.Invalidate()
            end
            airborneRebuild = false
            return
        end
        recalcSame = true
        JustLevel.Rebuild()
    end)
end

-- The search and publish share the frame that started in Rebuild.
local function publishOver(job)
    if type(job.sliceAt) ~= "number" then
        return false
    end
    if type(debugprofilestop) ~= "function" or not (C_Timer and C_Timer.After) then
        return false
    end
    local now = nowMs()
    return type(now) == "number" and (now - job.sliceAt) >= JustLevelFilter.SLICE_BUDGET_MS
end

local runPublish

local function yieldPublish(job, note)
    local serial = job.serial
    if not job.armed and C_Timer and C_Timer.After then
        job.armed = true
        C_Timer.After(0, function()
            local current = publishJob
            if not current or current.serial ~= serial then
                return
            end
            current.armed = false
            current.sliceAt = nowMs()
            if JustLevel.TimingOn() then
                current.debugStarted = current.sliceAt
                if JustLevelFilter.BeginTickWork then
                    JustLevelFilter.BeginTickWork()
                end
            else
                current.debugStarted = nil
            end
            runPublish()
        end)
    end
    sayRecalc(job.debugStarted, note, job.label)
end

-- Camps, every row, the pathing handoff, and the arrow. Each one waits for
-- the next frame once this slice has spent the budget. The list stays whole.
runPublish = function()
    local job = publishJob
    if not job then
        return
    end
    local steps = job.steps
    local meta = job.meta
    local function stop()
        return publishOver(job)
    end
    if job.phase == "camp" then
        JustLevel.BeginRangePass()
        local nextAt = JustLevel.PrepareCamp(steps, job.index, stop)
        JustLevel.EndRangePass()
        if type(nextAt) == "number" then
            job.index = nextAt
            yieldPublish(job, "preparing camps")
            return
        end
        if stop() then
            job.phase = "front"
            yieldPublish(job, "preparing camps")
            return
        end
        job.phase = "front"
    end
    if job.phase == "front" then
        if meta and meta.guide == JustLevelGuides.DYNAMIC then
            settleFront(steps)
        end
        job.phase = "show"
        job.index = nil
    end
    if job.phase == "show" then
        if not job.listed then
            -- The full route is the list, even while later rows are still painting.
            JustLevel.steps = steps
            JustLevel.meta = meta
            job.listed = true
            -- Remember as soon as the list is published so switching guides
            -- inside an instance can restore it while the next Build yields.
            rememberGuide(steps, meta)
        end
        local nextRow = JustLevelUI.Show(steps, meta, job.index, stop)
        if type(nextRow) == "number" then
            job.index = nextRow
            yieldPublish(job, "showing the list")
            return
        end
        job.phase = "path"
        -- List paint can spend this frame. Always hand the path off on the
        -- next one so showing rows is not labeled "handing off the path".
        yieldPublish(job, stop() and "showing the list" or "handing off the path")
        return
    end
    if job.phase == "path" then
        if stop() then
            yieldPublish(job, "handing off the path")
            return
        end
        if JustLevel.RoutingPaused() or JustLevel.HubPaused() then
            job.pauseNote = "paused"
        elseif not JustLevel.InFlight() then
            -- Even one NavigateRoute / EasyFind call can blow past the budget
            -- (Pebble still saw ~14 ms under this note after #195). Queue the
            -- handoff for after this publish; the arrow aims from the quest-log
            -- step without waiting on the pathing addon.
            if noteRouteOrigin then
                noteRouteOrigin()
            end
            if C_Timer and C_Timer.After then
                job.pendingRoute = true
                local want = routeStopLimit()
                if want == nil or want > 1 then
                    job.expandJourney = true
                end
            else
                submitRoute(steps, true)
            end
        end
        job.phase = "arrow"
        -- Pathing is deferred. Always aim on the next frame so Refresh stays
        -- inside the budget and is not labeled with the handoff note.
        yieldPublish(job, stop() and "handing off the path" or "aiming the arrow")
        return
    end
    if job.phase == "arrow" then
        if not JustLevel.InFlight() and stop() then
            yieldPublish(job, "aiming the arrow")
            return
        end
        if not JustLevel.InFlight() and JustLevelArrow and JustLevelArrow.Refresh then
            JustLevelArrow.Refresh()
        end
        if considerHeldStarter then
            considerHeldStarter()
        end
        if JustLevelHearth and JustLevelHearth.NoteRoute then
            JustLevelHearth.NoteRoute(steps, meta)
        end
        if JustLevel.SyncLockboxTracking then
            -- A lockbox tooltip or pin error must not drop the guide list.
            pcall(JustLevel.SyncLockboxTracking, steps, meta)
        end
        local pending = job.pendingRoute
        local expand = job.expandJourney
        local expandSteps = steps
        local serial = job.serial
        publishJob = nil
        airborneRebuild = false
        sayRecalc(job.debugStarted, job.pauseNote, job.label)
        if JustLevel.ScheduleDungeonStages then
            JustLevel.ScheduleDungeonStages()
        end
        if pending and C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                if publishSerial ~= serial then
                    return
                end
                if JustLevel.InFlight and JustLevel.InFlight() then
                    return
                end
                -- Current step first so SPF starts guiding; a multi-stop
                -- journey expands on the following tick.
                submitRoute(expandSteps, true, 1)
                if expand then
                    C_Timer.After(0, function()
                        if publishSerial ~= serial then
                            return
                        end
                        if JustLevel.InFlight and JustLevel.InFlight() then
                            return
                        end
                        submitRoute(expandSteps, true)
                    end)
                end
            end)
        end
    end
end

function JustLevel.Rebuild()
    publishSerial = publishSerial + 1
    publishJob = nil
    if JustLevel.InFlight() and not airborneRebuild then
        recalcSame = false
        return
    end
    if not JustLevelDB then
        recalcSame = false
        airborneRebuild = false
        return
    end
    local sliceAt = nowMs()
    local started = JustLevel.TimingOn() and sliceAt or nil
    if started and JustLevelFilter.BeginTickWork then
        JustLevelFilter.BeginTickWork()
    end
    local resuming = recalcSame and JustLevel.meta and JustLevel.meta.guide == JustLevelDB.guide
    local label = recalcLabel()
    if not JustLevelDB.guide then
        JustLevel.steps = {}
        JustLevel.meta = {
            blurb = "Open a guide.",
            guide = nil,
            waiting = false,
            missingPath = false,
        }
        JustLevelUI.Show({}, JustLevel.meta)
        if JustLevel.SyncLockboxTracking then
            pcall(JustLevel.SyncLockboxTracking, {}, JustLevel.meta)
        end
        if JustLevelArrow and JustLevelArrow.Refresh then
            JustLevelArrow.Refresh()
        end
        sayRecalc(started, "no guide", label)
        return
    end
    -- This slice is the queued score. A quest change during it sets the flag again.
    scoreQueued = false
    -- A continuation holds the same list. Don't prune and copy it or walk
    -- every bag slot again for each pin. BAG_UPDATE can arrive mid-scan.
    if not resuming then
        rememberGuide(JustLevel.steps, JustLevel.meta)
    end
    if not resuming or bagFlushArmed then
        bagStamp = JustLevelData.HeldStarterStamp()
    end
    local settings = routeSettings()
    settings.heldStamp = bagStamp
    local steps, meta = JustLevelData.Build(settings, sliceAt)
    if meta and meta.scoredFar then
        scoreFarPending = false
    end
    local routing = meta and meta.routing
    if routing then
        -- The beam's best guess changes every slice. Painting that guess makes
        -- the log bounce while you stand still. The list stays until the score
        -- is finished. The keep's pin can flicker the whole time.
        -- A different guide's list is not that list. The saved one for this
        -- guide is.
        local saved = type(meta.guide) == "string" and guideView[meta.guide] or nil
        local shownSteps, shownMeta = JustLevelFilter.ShownRoute(
            JustLevel.steps, JustLevel.meta, steps, meta,
            saved and saved.steps, saved and saved.meta
        )
        if saved and shownSteps == saved.steps then
            shownSteps = copyStepList(shownSteps)
        end
        local unchanged = shownSteps == JustLevel.steps
            and JustLevel.meta
            and JustLevel.meta.note == shownMeta.note
            and JustLevel.meta.routing == shownMeta.routing
        JustLevel.steps = shownSteps
        JustLevel.meta = shownMeta
        if not unchanged and JustLevelUI and JustLevelUI.Show then
            JustLevelUI.Show(shownSteps, shownMeta)
        end
        if JustLevel.HubPaused() then
            if JustLevelData.Invalidate then
                JustLevelData.Invalidate()
            end
            sayRecalc(started, "paused", label)
            return
        end
        -- Inside an instance the pathing addon stays quiet, but dungeon Build
        -- still needs its coroutine slices. Invalidating here after #226 dropped
        -- the job on the first yield and left "Nothing to do" until logout.
        if JustLevel.RoutingPaused() and not (meta and meta.scanning) then
            if JustLevelData.Invalidate then
                JustLevelData.Invalidate()
            end
            sayRecalc(started, "paused", label)
            return
        end
        continueRebuild()
        -- The scan slice already spent the frame under its note (Otter 1.0.42
        -- billed arrow aim and bag starters to "reading the quest log"). Skip
        -- both when this Rebuild is already over budget; the next tick can aim.
        local now = nowMs()
        local overBudget = type(sliceAt) == "number" and type(now) == "number"
            and (now - sliceAt) >= JustLevelFilter.SLICE_BUDGET_MS
        if not overBudget and not unchanged and JustLevelArrow and JustLevelArrow.Refresh then
            JustLevelArrow.Refresh()
        end
        if not overBudget and considerHeldStarter then
            considerHeldStarter()
        end
        sayRecalc(started, (shownMeta and (shownMeta.scanNote or shownMeta.note)) or "still routing", label)
        scheduleSpawnPrefetch()
        return
    end
    -- Publish camps, every row, the pathing handoff, and the arrow.
    local phase = "show"
    local index
    if type(steps) == "table" and meta and meta.guide == JustLevelGuides.DYNAMIC then
        phase = "camp"
        index = 0
    end
    publishJob = {
        serial = publishSerial,
        steps = type(steps) == "table" and steps or {},
        meta = meta,
        phase = phase,
        index = index,
        label = label,
        debugStarted = started,
        sliceAt = sliceAt,
    }
    runPublish()
    scheduleSpawnPrefetch()
end

-- A click updates the tab immediately. The route waits until the clicks pause,
-- and a stream of updates still rebuilds within half a second.
-- force also unlocks guide switches while airborne (taxi); automatic refresh
-- still waits out the flight.
function JustLevel.Refresh(force, guideSwitch)
    if JustLevel.InFlight() and not force then
        return
    end
    if noteInstancePause() and not force then
        return
    end
    if not force and JustLevel.RecalcBlocked() then
        if scheduleRecalcResume then
            scheduleRecalcResume()
        end
        return
    end
    refreshSerial = refreshSerial + 1
    local serial = refreshSerial
    local now = (GetTime and GetTime()) or 0
    local delay = 0.2
    if guideSwitch then
        delay = 0
    else
        if not refreshArmed then
            refreshArmed = true
            refreshFirst = now
        end
        if now - refreshFirst >= 0.4 then
            delay = 0
        end
    end
    local function run()
        if serial ~= refreshSerial then
            return
        end
        refreshArmed = false
        if not force and noteInstancePause() then
            return
        end
        if not force and JustLevel.RecalcBlocked() then
            if scheduleRecalcResume then
                scheduleRecalcResume()
            end
            return
        end
        airborneRebuild = force and JustLevel.InFlight() or false
        JustLevel.Rebuild()
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(delay, run)
    else
        refreshArmed = false
        run()
    end
end

invalidateGuideData = function()
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    if JustLevelData.Invalidate then
        JustLevelData.Invalidate()
    end
end

-- Rows for the Skipped quests settings tab, and whether the capital-city
-- scan has finished.
function JustLevel.SkippedRows(maxRows)
    local capital, finished = {}, true
    if JustLevelData.CapitalQuestScan then
        capital, finished = JustLevelData.CapitalQuestScan(maxRows)
    end
    local rows = JustLevelGuides.Skipped.Rows({
        skip = JustLevel.skip,
        notes = JustLevel.skipNotes,
        steps = JustLevel.steps,
        faction = UnitFactionGroup and UnitFactionGroup("player") or nil,
        capital = capital,
        shown = JustLevelData.capital and JustLevelData.capital.shown,
        nameOf = JustLevelData.QuestTitle,
        done = JustLevelGuides.QuestCompleted,
    })
    return rows, finished
end

-- Unskip a row, or hide a restored capital-city quest again.
function JustLevel.ToggleSkippedRow(row)
    local capital = JustLevelData.capital
    capital.shown = capital.shown or {}
    if JustLevelGuides.Skipped.Toggle(row, {
        skip = JustLevel.skip,
        notes = JustLevel.skipNotes,
        steps = JustLevel.steps,
        nextOf = JustLevelData.NextInChain,
        faction = UnitFactionGroup and UnitFactionGroup("player") or nil,
        shown = capital.shown,
    }) then
        invalidateGuideData()
    end
end

function JustLevel.DungeonGuideOpen()
    local guide = JustLevelDB and JustLevelDB.guide
    return guide and JustLevelGuides and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guide) and true or false
end

-- A quest-log change on a dungeon guide keeps the caches that do not depend
-- on the log. Other guides drop everything as before.
function JustLevel.InvalidateLogData()
    if not (JustLevel.DungeonGuideOpen() and JustLevelData and JustLevelData.InvalidateLog) then
        invalidateGuideData()
        return
    end
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    JustLevelData.InvalidateLog()
end

-- Prepare the next dungeon stages one budgeted slice per frame.
function JustLevel.ScheduleDungeonStages()
    if JustLevel.dungeonStagesArmed or not (C_Timer and C_Timer.After) then
        return
    end
    if not (JustLevel.DungeonGuideOpen() and JustLevelData and JustLevelData.ContinueDungeonStages) then
        return
    end
    JustLevel.dungeonStagesArmed = true
    C_Timer.After(0, function()
        JustLevel.dungeonStagesArmed = false
        if not JustLevel.DungeonGuideOpen() then
            return
        end
        if JustLevelData.coldSpawnDeferActive
            or (JustLevelData.RouteJobActive and JustLevelData.RouteJobActive())
            or publishJob
            or (JustLevelData.SpawnPrefetchPending and JustLevelData.SpawnPrefetchPending()) then
            JustLevel.ScheduleDungeonStages()
            return
        end
        local guide = JustLevelDB.guide
        local wasReady = JustLevelData.DungeonStagesReady(guide)
        local more = JustLevelData.ContinueDungeonStages(guide)
        if not more and JustLevelData.DungeonStagesReady(guide) then
            if not wasReady or JustLevel.dungeonStagesRefine then
                JustLevel.dungeonStagesRefine = nil
                JustLevel.SwapDungeonStages()
            end
            return
        end
        if more then
            JustLevel.ScheduleDungeonStages()
        end
    end)
end

-- Swap the prepared dungeon stages in now. True when they covered the event.
function JustLevel.SwapDungeonStages(accepted, turnedIn)
    if not (JustLevel.DungeonGuideOpen() and JustLevelData and JustLevelData.SwapDungeonStages) then
        return false
    end
    if type(JustLevel.steps) ~= "table" or type(JustLevel.meta) ~= "table" then
        return false
    end
    local steps, meta = JustLevel.steps, JustLevel.meta
    if publishJob and not publishJob.listed then
        steps, meta = publishJob.steps, publishJob.meta
    end
    if JustLevelGuides.ForgetQuestCache then
        JustLevelGuides.ForgetQuestCache()
    end
    local ok, swapped, covered = pcall(JustLevelData.SwapDungeonStages, steps, routeSettings(), meta, accepted, turnedIn)
    if not ok or not covered then
        return false
    end
    if swapped then
        -- An older score must not publish over the swapped list.
        publishSerial = publishSerial + 1
        publishJob = nil
        if JustLevelData.InvalidateLog then
            JustLevelData.InvalidateLog()
        end
        if meta.routing then
            local saved = guideView[meta.guide]
            meta = (saved and saved.meta and not saved.meta.routing) and saved.meta or meta
            if meta.routing then
                meta.routing = nil
                meta.scanning = nil
            end
        end
        JustLevel.meta = meta
        if JustLevelData.SyncProgress then
            JustLevelData.SyncProgress(swapped)
        end
        if JustLevel.RoutingPaused() then
            JustLevel.steps = swapped
            rememberGuide(swapped, meta)
            if JustLevelUI and JustLevelUI.Show then
                JustLevelUI.Show(swapped, meta)
            end
            if JustLevelArrow and JustLevelArrow.Refresh then
                JustLevelArrow.Refresh()
            end
        else
            routeKey = nil
            pushLogRoute(swapped)
        end
        JustLevel.dungeonStagesRefine = true
        JustLevel.ScheduleDungeonStages()
    elseif JustLevelData.DungeonStagesPending and JustLevelData.DungeonStagesPending(JustLevelDB.guide) then
        JustLevel.dungeonStagesRefine = true
        JustLevel.ScheduleDungeonStages()
    end
    return true
end

-- Entering or leaving an instance re-presents the prepared dungeon stages.
function JustLevel.CrossDungeonPortal(entered)
    if not (JustLevel.DungeonGuideOpen() and JustLevelData.NoteDungeonPortal
        and JustLevelData.NoteDungeonPortal(JustLevelDB.guide)) then
        return false
    end
    if not entered and JustLevelFilter and JustLevelFilter.ResetPlayerSpot then
        JustLevelFilter.ResetPlayerSpot()
    end
    if not JustLevel.SwapDungeonStages() then
        return false
    end
    JustLevel.portalAt = (GetTime and GetTime()) or 0
    if not entered then
        if noteRouteOrigin then
            noteRouteOrigin()
        end
    end
    return true
end

-- A level-up updates the open prebuilt guide's level colors, XP, notes, and
-- rank unlocks in place.
function JustLevel.RelevelGuide(level)
    if not (JustLevelDB and JustLevelData and JustLevelData.RelevelGuide) then
        return false
    end
    local guide = JustLevelData.PrebuiltGuide(JustLevelDB.guide)
    if not guide then
        return false
    end
    local steps, meta = JustLevel.steps, JustLevel.meta
    local job = publishJob
    if job and not job.listed then
        steps, meta = job.steps, job.meta
    end
    if type(meta) ~= "table" or meta.guide ~= guide.id then
        return false
    end
    local ok, updated, added = pcall(JustLevelData.RelevelGuide, steps, meta, level, JustLevel.skip)
    if not ok or not updated then
        return false
    end
    if job and job.meta == meta then
        job.steps = updated
    end
    JustLevel.steps = updated
    JustLevel.meta = meta
    rememberGuide(updated, meta)
    if added and not job then
        if JustLevel.RoutingPaused() or JustLevel.InFlight() then
            if JustLevelUI and JustLevelUI.Show then
                JustLevelUI.Show(updated, meta)
            end
            if JustLevelArrow and JustLevelArrow.Refresh then
                JustLevelArrow.Refresh()
            end
        else
            routeKey = nil
            pushLogRoute(updated)
        end
        return true
    end
    if added then
        routeKey = nil
    end
    if JustLevelUI and JustLevelUI.Show then
        JustLevelUI.Show(updated, meta)
    end
    return true
end

-- Leveling up raises weapon skill caps. A prebuilt guide that reads none of
-- the changed skills keeps its list.
function JustLevel.KeepGuideOnSkillChange()
    if not (JustLevelDB and JustLevelData and JustLevelData.GuideSkillsUnchanged) then
        return false
    end
    local steps, meta = JustLevel.steps, JustLevel.meta
    if publishJob and not publishJob.listed then
        steps, meta = publishJob.steps, publishJob.meta
    end
    local cap = type(meta) == "table" and meta.skillMax or nil
    local ok, same = pcall(JustLevelData.GuideSkillsUnchanged, JustLevelDB.guide, meta)
    if not ok or not same then
        return false
    end
    if type(meta) == "table" and meta.skillMax ~= cap and JustLevelUI and JustLevelUI.Show then
        rememberGuide(steps, meta)
        JustLevelUI.Show(steps, meta)
    end
    if JustLevel.PaintLockboxes then
        JustLevel.PaintLockboxes()
    end
    return true
end

-- True while this slice has not published a finished route. Relocation must
-- leave that score alone; the spot it would compare against is the previous one.
local function scoreStillRunning()
    return type(JustLevel.meta) == "table" and JustLevel.meta.routing and true or false
end

-- Hub handoffs and the post-recalc cooldown use a timer. Distance waits for
-- CheckRelocation once the timers are clear.
scheduleRecalcResume = function()
    if JustLevel.InFlight and JustLevel.InFlight() then
        return
    end
    if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
        return
    end
    local hubLeft = hubPauseUntil - ((GetTime and GetTime()) or 0)
    if hubLeft < 0 then
        hubLeft = 0
    end
    local wait = math.max(hubLeft, recalcCooldownLeft())
    if wait <= 0 then
        if not scoreQueued and lastRouteOrigin and not movedFromRecalc() then
            return
        end
        if scoreStillRunning() and not scoreQueued then
            return
        end
        JustLevel.InvalidateLogData()
        JustLevel.Refresh()
        return
    end
    if not (C_Timer and C_Timer.After) then
        return
    end
    if recalcResumeArmed then
        return
    end
    recalcResumeArmed = true
    C_Timer.After(wait, function()
        recalcResumeArmed = false
        if JustLevel.InFlight and JustLevel.InFlight() then
            return
        end
        if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
            return
        end
        if JustLevel.HubPaused() or JustLevel.RecalcCooling() then
            scheduleRecalcResume()
            return
        end
        if not scoreQueued and lastRouteOrigin and not movedFromRecalc() then
            return
        end
        if scoreStillRunning() and not scoreQueued then
            return
        end
        JustLevel.InvalidateLogData()
        JustLevel.Refresh()
    end)
end

local function logQuiet()
    if not (JustLevelData and JustLevelData.LogGeneration) then
        return false
    end
    local n, sum, prog = JustLevelData.LogGeneration()
    if n == logGenN and sum == logGenSum and prog == logGenProg then
        return true
    end
    logGenN, logGenSum, logGenProg = n, sum, prog
    return false
end

-- Questie Auto Accept / Auto Complete would take quests and rewards outside
-- JustLevel's grab window and extra logic. Turn those two off when JustLevel
-- loads. Leave every other Questie setting alone, including Protect breadcrumb
-- and missable quests. Do not copy Questie's toggles into JustLevel autoGrab
-- or autoComplete, and do not turn Questie's toggles back on later.
function JustLevel.PreferOwnQuestAutomation()
    local questie = Questie
    local db = type(questie) == "table" and questie.db
    local profile = type(db) == "table" and db.profile
    if type(profile) ~= "table" then
        return false
    end
    local autoAccept = profile.autoAccept
    if type(autoAccept) == "table" then
        autoAccept.enabled = false
    end
    profile.autocomplete = false
    return true
end

local function hookQuestie()
    if questieHooked or not (Questie and Questie.API and Questie.API.RegisterOnReady) then
        return
    end
    questieHooked = true
    Questie.API.RegisterOnReady(function()
        if JustLevel.RoutingPaused() or JustLevel.RecalcBlocked() then
            if scheduleRecalcResume then
                scheduleRecalcResume()
            end
            return
        end
        invalidateGuideData()
        JustLevel.Refresh()
    end)
    if Questie.API.RegisterForQuestUpdates then
        Questie.API.RegisterForQuestUpdates(function()
            -- Questie reports a tick when its own tracker redraws. Always
            -- paint objective counts first: finishing one line of a multi-
            -- objective quest changes LogSignature, and a quiet generation
            -- gate alone used to skip the pane refresh (11/12 stuck).
            if JustLevel.SyncQuestProgress then
                JustLevel.SyncQuestProgress()
            end
            if JustLevel.DungeonGuideOpen and JustLevel.DungeonGuideOpen() and JustLevel.SwapDungeonStages() then
                logQuiet()
                logSignature = JustLevelData.LogSignature and JustLevelData.LogSignature() or logSignature
                return
            end
            if logQuiet() then
                return
            end
            local signature = JustLevelData.LogSignature and JustLevelData.LogSignature()
            if signature and signature == logSignature then
                return
            end
            if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
                return
            end
            if JustLevel.RecalcBlocked() then
                if scheduleRecalcResume then
                    scheduleRecalcResume()
                end
                return
            end
            if signature then
                logSignature = signature
            end
            JustLevel.InvalidateLogData()
            JustLevel.Refresh()
        end)
    end
end

local function currentTargets()
    local step = JustLevel.steps and JustLevel.steps[1]
    if not step or step.skipped or not step.targets then
        return nil
    end
    return step.targets
end

local function noteNameplate(unit)
    if not unit or not UnitName or not UnitGUID then
        return
    end
    -- UnitName from a nameplate can be secret in instances. Comparing it or
    -- using it as a table key throws; only a readable name is kept.
    local name = JustLevelUI.ReadableUnitName(UnitName(unit))
    local targets = currentTargets()
    if not name or not targets then
        return
    end
    local matched = false
    for i = 1, #targets do
        if targets[i].name == name then
            matched = true
            break
        end
    end
    if not matched then
        return
    end
    local texture
    if Questie and Questie.API and Questie.API.GetQuestObjectiveIconForUnit and Questie.API.isReady then
        texture = Questie.API.GetQuestObjectiveIconForUnit(UnitGUID(unit))
    end
    if texture then
        JustLevelUI.SetTargetIcon(name, texture)
    end
end

local KILL_AREA_YARDS = 150
local KILL_AREA_MAP = 0.05

local function playerMapPosition()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then
        return nil
    end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then
        return nil
    end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not pos then
        return map
    end
    local x, y
    if pos.GetXY then
        x, y = pos:GetXY()
    else
        x, y = pos.x, pos.y
    end
    return map, x, y, pos
end

-- Right-click Debug on a route card. Captures level, quest filters, enabled
-- addons, quest log, scored steps, and the flight hop so a bad ranking or
-- unexpected auto-grab (level window / avoid / instances / other addons)
-- can be replayed.
function JustLevel.OpenRouteDebugDump(clicked)
    if not (JustLevelDB and JustLevelDB.debug) then
        return
    end
    local spot = JustLevelFilter and JustLevelFilter.PlayerSpot and JustLevelFilter.PlayerSpot()
    if type(spot) ~= "table" then
        local map, x, y = playerMapPosition()
        spot = { map = map, x = x, y = y }
    end
    if type(spot) == "table" and spot.map and C_Map and C_Map.GetMapInfo then
        local ok, mapInfo = pcall(C_Map.GetMapInfo, spot.map)
        if ok and type(mapInfo) == "table" and type(mapInfo.name) == "string" then
            spot.name = mapInfo.name
        end
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    local class, race
    if UnitClass then
        local ok, _, token = pcall(UnitClass, "player")
        if ok then
            class = token
        end
    end
    if UnitRace then
        local ok, name = pcall(UnitRace, "player")
        if ok then
            race = name
        end
    end
    local playerLevel
    if UnitLevel then
        local ok, level = pcall(UnitLevel, "player")
        if ok then
            playerLevel = level
        end
    end
    local meta = JustLevel.meta
    local state = JustLevelData and JustLevelData.DebugState and JustLevelData.DebugState()
    if type(state) == "table" and type(meta) == "table" and state.guide and meta.guide and state.guide ~= meta.guide then
        state = nil
    end
    if type(playerLevel) ~= "number" and type(state) == "table" then
        playerLevel = state.playerLevel
    end
    local route = "none"
    local routing = false
    if type(meta) == "table" then
        if type(meta.title) == "string" and meta.title ~= "" then
            route = meta.title
        elseif type(meta.blurb) == "string" and meta.blurb ~= "" then
            route = meta.blurb
        elseif type(meta.guide) == "string" and meta.guide ~= "" then
            route = meta.guide
        end
        routing = meta.routing and true or false
    end
    local steps = JustLevel.steps
    local front = type(steps) == "table" and steps[1] or nil
    local filterCtx = {
        playerLevel = playerLevel,
        levelsBelow = JustLevelDB and JustLevelDB.levelsBelow,
        levelsAbove = JustLevelDB and JustLevelDB.levelsAbove,
    }
    local function questieLevel(questId)
        if not (JustLevelData and JustLevelData.QuestieQuestLevel) then
            return nil
        end
        local ok, value = pcall(JustLevelData.QuestieQuestLevel, questId)
        if ok then
            return tonumber(value)
        end
        return nil
    end
    local function withQuestie(step)
        if type(step) ~= "table" then
            return step
        end
        local dbLevel = questieLevel(step.questId)
        if not dbLevel then
            return step
        end
        local copy = {}
        for key, value in pairs(step) do
            copy[key] = value
        end
        copy.questieLevel = dbLevel
        return copy
    end
    local stepLines = {}
    if type(steps) == "table" then
        local limit = #steps
        if limit > 40 then
            limit = 40
        end
        for i = 1, limit do
            local line = JustLevelFilter.RouteDebugStepLine(withQuestie(steps[i]), i, filterCtx)
            if line then
                stepLines[#stepLines + 1] = line
            end
        end
        if #steps > limit then
            stepLines[#stepLines + 1] = "... +" .. tostring(#steps - limit) .. " more"
        end
    end
    local logLines = {}
    local function noteLog(questId, info)
        local line = JustLevelFilter.RouteDebugLogLine({
            questId = questId,
            title = info and (info.title or info.questName),
            level = info and info.level,
            questieLevel = questieLevel(questId),
            ready = info and (info.isComplete == true or info.isComplete == 1
                or info.readyForTurnIn or info.isComplete == -1),
            failed = info and info.isFailed,
        }, filterCtx)
        if line then
            logLines[#logLines + 1] = line
        end
    end
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local count = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, count do
            local info = C_QuestLog.GetInfo(i)
            if type(info) == "table" and not info.isHeader and info.questID and info.questID > 0 then
                noteLog(info.questID, info)
            end
        end
    elseif GetNumQuestLogEntries and GetQuestLogTitle then
        for i = 1, GetNumQuestLogEntries() do
            local title, level, _, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
            if not isHeader and questID and questID > 0 then
                noteLog(questID, { title = title, level = level, isComplete = isComplete })
            end
        end
    end
    local world = "none"
    if type(spot) == "table" and type(spot.wx) == "number" and type(spot.wy) == "number" then
        world = string.format("%.1f, %.1f", spot.wx, spot.wy)
    end
    local flight = "none"
    local hop = JustLevelFlights and JustLevelFlights.Noted and JustLevelFlights.Noted()
    if type(hop) == "table" then
        local parts = {}
        if type(hop.title) == "string" and hop.title ~= "" then
            parts[#parts + 1] = hop.title
        end
        if type(hop.origin) == "string" and hop.origin ~= "" then
            parts[#parts + 1] = "from " .. hop.origin
        end
        if type(hop.clock) == "string" and hop.clock ~= "" then
            parts[#parts + 1] = hop.clock
        elseif type(hop.seconds) == "number" then
            parts[#parts + 1] = string.format("%.0fs", hop.seconds)
        end
        if type(hop.reason) == "string" and hop.reason ~= "" then
            parts[#parts + 1] = "for " .. hop.reason
        end
        if #parts > 0 then
            flight = table.concat(parts, " | ")
        end
    end
    local phase = type(state) == "table" and state.phase or nil
    local text = JustLevelFilter.RouteDebugReport({
        version = JustLevelUI and JustLevelUI.AddonVersion and JustLevelUI.AddonVersion() or nil,
        playerLevel = playerLevel,
        faction = faction,
        class = class,
        race = race,
        speed = JustLevelFilter.DebugSpeedLine and JustLevelFilter.DebugSpeedLine() or nil,
        map = JustLevelFilter.DebugPlace(spot),
        continent = type(spot) == "table" and spot.continent or nil,
        world = world,
        route = route,
        routeStrategy = JustLevelDB and JustLevelDB.routeStrategy or nil,
        routeStrategyLabel = JustLevelFilter.RouteStrategyLabel
            and JustLevelFilter.RouteStrategyLabel(JustLevelDB and JustLevelDB.routeStrategy)
            or nil,
        scoreFar = ((type(state) == "table" and state.scoreFar)
            or (type(meta) == "table" and meta.scoredFar)) and "yes" or "no",
        contextSwitchYards = JustLevelDB and JustLevelDB.contextSwitchYards or 0,
        pathing = JustLevelDB and JustLevelDB.pathing or nil,
        levelsBelow = JustLevelDB and JustLevelDB.levelsBelow,
        levelsAbove = JustLevelDB and JustLevelDB.levelsAbove,
        hideEscorts = JustLevelDB and JustLevelDB.hideEscorts and true or false,
        hideRepeatable = JustLevelDB and JustLevelDB.hideRepeatable and true or false,
        hidePvp = JustLevelDB and JustLevelDB.hidePvp and true or false,
        hideElite = JustLevelDB and JustLevelDB.hideElite and true or false,
        autoGrab = JustLevelDB and JustLevelDB.autoGrab and true or false,
        autoComplete = JustLevelDB and JustLevelDB.autoComplete and true or false,
        questAcceptDelayMs = JustLevel.QuestAcceptDelayMs and JustLevel.QuestAcceptDelayMs() or nil,
        questTurnInDelayMs = JustLevel.QuestTurnInDelayMs and JustLevel.QuestTurnInDelayMs() or nil,
        instancePickups = JustLevelDB and JustLevelDB.instancePickups,
        attunePickups = JustLevelDB and JustLevelDB.attunePickups,
        addons = JustLevelFilter.CollectRouteDebugAddons(),
        clicked = JustLevelFilter.RouteDebugStepLine(withQuestie(clicked), nil, filterCtx)
            or JustLevelFilter.DebugFront(clicked),
        flight = flight,
        front = JustLevelFilter.DebugFront(front),
        search = JustLevelFilter.DebugSearch(routing, phase),
        bestCost = type(state) == "table" and state.bestCost or nil,
        filled = type(state) == "table" and state.filled or nil,
        fillCount = type(state) == "table" and state.fillCount or nil,
        nodes = type(state) == "table" and state.nodes or nil,
        log = logLines,
        steps = stepLines,
    })
    if JustLevelUI and JustLevelUI.ShowDebugCopy then
        JustLevelUI.ShowDebugCopy(text)
        return
    end
    say(text)
end

fillRecalcDebug = function(name, ms, note)
    local meta = JustLevel.meta
    local state = JustLevelData and JustLevelData.DebugState and JustLevelData.DebugState()
    if type(state) == "table" and type(meta) == "table" and state.guide and meta.guide and state.guide ~= meta.guide then
        state = nil
    end
    local route = "none"
    local routing = false
    if type(meta) == "table" then
        if type(meta.title) == "string" and meta.title ~= "" then
            route = meta.title
        elseif type(meta.blurb) == "string" and meta.blurb ~= "" then
            route = meta.blurb
        elseif type(meta.guide) == "string" and meta.guide ~= "" then
            route = meta.guide
        end
        routing = meta.routing and true or false
    end
    local steps = JustLevel.steps
    local step = type(steps) == "table" and steps[1] or nil
    local quest = "none"
    if type(step) == "table" and type(step.title) == "string" and step.title ~= "" then
        quest = step.title
    end
    local phase = type(state) == "table" and state.phase or nil
    local map, x, y = playerMapPosition()
    local spot = { map = map, x = x, y = y }
    if map and C_Map and C_Map.GetMapInfo then
        local ok, mapInfo = pcall(C_Map.GetMapInfo, map)
        if ok and type(mapInfo) == "table" and type(mapInfo.name) == "string" then
            spot.name = mapInfo.name
        end
    end
    local holds
    local holdList = {}
    if airborne then
        holdList[#holdList + 1] = "in flight"
    end
    if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
        holdList[#holdList + 1] = "routing paused"
    end
    if hubPauseUntil > ((GetTime and GetTime()) or 0) then
        holdList[#holdList + 1] = "hub pause"
    end
    if #holdList > 0 then
        holds = table.concat(holdList, ", ")
    end
    return {
        name = name,
        ms = ms,
        note = note,
        route = route,
        routeStrategy = JustLevelDB and JustLevelDB.routeStrategy or nil,
        routeStrategyLabel = JustLevelFilter.RouteStrategyLabel
            and JustLevelFilter.RouteStrategyLabel(JustLevelDB and JustLevelDB.routeStrategy)
            or nil,
        quest = quest,
        search = JustLevelFilter.DebugSearch(routing, phase),
        beamWidth = type(state) == "table" and state.beamWidth or nil,
        bestCost = type(state) == "table" and state.bestCost or nil,
        map = JustLevelFilter.DebugPlace(spot),
        front = JustLevelFilter.DebugFront(step),
        filled = type(state) == "table" and state.filled or nil,
        fillCount = type(state) == "table" and state.fillCount or nil,
        nodes = type(state) == "table" and state.nodes or nil,
        beamCount = type(state) == "table" and state.beamCount or nil,
        playerLevel = type(state) == "table" and state.playerLevel or nil,
        speed = JustLevelFilter.DebugSpeedLine and JustLevelFilter.DebugSpeedLine() or nil,
        steps = type(steps) == "table" and #steps or nil,
        holds = holds,
        work = JustLevelFilter.TickWorkLine and JustLevelFilter.TickWorkLine() or nil,
    }
end

local function worldYards(playerMap, playerPos, stepMap, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and playerPos and CreateVector2D) then
        return nil
    end
    local ok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, playerMap, playerPos)
    if not ok or not world then
        return nil
    end
    local stepPos = CreateVector2D(x, y)
    local okStep, stepContinent, stepWorld = pcall(C_Map.GetWorldPosFromMapPos, stepMap, stepPos)
    if not okStep or not stepWorld then
        return nil
    end
    if continent and stepContinent and continent ~= stepContinent then
        return nil
    end
    local x1, y1 = world.x or world[1], world.y or world[2]
    local x2, y2 = stepWorld.x or stepWorld[1], stepWorld.y or stepWorld[2]
    if type(x1) ~= "number" or type(y1) ~= "number" or type(x2) ~= "number" or type(y2) ~= "number" then
        return nil
    end
    local dx, dy = x1 - x2, y1 - y2
    return math.sqrt(dx * dx + dy * dy)
end

local scanMeasures = {}
local measureRows = {}
local measureCount = 0
-- One player read for a whole list. A finished route of about fifty steps
-- was asking the map again for every row and every spawn on it. An object
-- step can carry dozens of spawns, so that second walk was the whole frame.
-- The route already placed those pins. The yards come from that cache.
local rangePass = { depth = 0, distances = {}, limits = {} }

local function readRangePlayer()
    local map, x, y, pos = playerMapPosition()
    if not map or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local spot = { map = map, x = x, y = y, pos = pos }
    if JustLevelTravel and JustLevelTravel.World then
        local wx, wy, instance = JustLevelTravel.World(spot)
        if type(wx) == "number" and type(wy) == "number" then
            spot.wx = wx
            spot.wy = wy
            spot.continent = instance
        end
    end
    return spot
end

function JustLevel.BeginRangePass()
    if rangePass.depth == 0 then
        rangePass.spot = readRangePlayer() or false
    end
    rangePass.depth = rangePass.depth + 1
end

function JustLevel.EndRangePass()
    if rangePass.depth > 0 then
        rangePass.depth = rangePass.depth - 1
    end
    if rangePass.depth == 0 then
        rangePass.spot = nil
        for step in pairs(rangePass.distances) do
            rangePass.distances[step] = nil
            rangePass.limits[step] = nil
        end
    end
end

local function rangePlayer()
    if rangePass.depth > 0 then
        if not rangePass.spot then
            return nil
        end
        return rangePass.spot
    end
    return readRangePlayer()
end

local function addMeasure(player, point)
    if type(point) ~= "table" then
        return false
    end
    local pointMap, pointX, pointY = point.map, point.x, point.y
    if not pointMap or type(pointX) ~= "number" or type(pointY) ~= "number" then
        return false
    end
    local distance, limit
    if JustLevelTravel and JustLevelTravel.Yards and type(player.wx) == "number" then
        local yards = JustLevelTravel.Yards(player, point)
        if type(yards) == "number" then
            distance, limit = yards, KILL_AREA_YARDS
        end
    elseif player.pos then
        local yards = worldYards(player.map, player.pos, pointMap, pointX, pointY)
        if yards then
            distance, limit = yards, KILL_AREA_YARDS
        end
    end
    if not distance and player.map == pointMap then
        local dx, dy = player.x - pointX, player.y - pointY
        distance = math.sqrt(dx * dx + dy * dy)
        limit = KILL_AREA_MAP
    end
    if not distance then
        return false
    end
    measureCount = measureCount + 1
    local row = measureRows[measureCount]
    if not row then
        row = {}
        measureRows[measureCount] = row
    end
    row.distance = distance
    row.limit = limit
    scanMeasures[measureCount] = row
    if limit == KILL_AREA_YARDS and distance <= KILL_AREA_YARDS then
        return true
    end
    return false
end

-- The route pin plus every spawn stored on the step. A satyr camp is much
-- wider than 150 yards around one pin, so the nearest spawn is the camp.
-- Always measure every point, then ClosestCamp: returning the first in-range
-- pin hid a nearer spawn and made Targets / StepWithin follow only the GPS
-- waypoint when other spawns were away from that pin.
local function objectiveRange(step)
    if not step then
        return false, nil, nil
    end
    local player = rangePlayer()
    if not player then
        return false, nil, nil
    end
    -- The row, its camp and Targets share a player position for this paint.
    if rangePass.distances[step] then
        return true, rangePass.distances[step], rangePass.limits[step]
    end
    for i = #scanMeasures, 1, -1 do
        scanMeasures[i] = nil
    end
    measureCount = 0
    addMeasure(player, step)
    local places = step.places
    if type(places) == "table" then
        for i = 1, #places do
            local place = places[i]
            if type(place) == "table" then
                addMeasure(player, place)
            end
        end
    end
    -- Patrol points count for the 150 yard camp and the 132 yard Targets
    -- check. They stay off step.places so route scoring and ClosestPlace
    -- keep using the spawn pin.
    local pathPlaces = step.pathPlaces
    if type(pathPlaces) == "table" then
        for i = 1, #pathPlaces do
            local place = pathPlaces[i]
            if type(place) == "table" then
                addMeasure(player, place)
            end
        end
    end
    local best, bestLimit = JustLevelFilter.ClosestCamp(scanMeasures, KILL_AREA_YARDS)
    if not best then
        return false, nil, nil
    end
    if rangePass.depth > 0 and (places or pathPlaces) then
        rangePass.distances[step] = best
        rangePass.limits[step] = bestLimit
    end
    return true, best, bestLimit
end

function JustLevel.StepYards(step)
    local known, yards, limit = objectiveRange(step)
    if not known or type(yards) ~= "number" or limit ~= KILL_AREA_YARDS then
        return nil
    end
    return yards
end

-- True when the character is within `yardsLimit` of the step pin, any
-- stored spawn, or a stored patrol point. World yards use that limit; when
-- only a map fraction is available, the same camp map-fraction radius as
-- kill areas counts.
function JustLevel.StepWithin(step, yardsLimit)
    yardsLimit = tonumber(yardsLimit) or 132
    local known, distance, limit = objectiveRange(step)
    if not known or type(distance) ~= "number" or type(limit) ~= "number" then
        return false
    end
    if limit == KILL_AREA_YARDS then
        return distance <= yardsLimit
    end
    return distance <= limit
end

playerWorldSpot = function()
    if JustLevelFilter and JustLevelFilter.PlayerSpot then
        return JustLevelFilter.PlayerSpot()
    end
    return nil
end

movedFromRecalc = function(spot)
    if not lastRouteOrigin then
        return true
    end
    spot = spot or playerWorldSpot()
    if not spot then
        return false
    end
    local limit = JustLevelFilter.RELOCATE_YARDS or 100
    if lastRouteOrigin.continent and spot.continent and lastRouteOrigin.continent ~= spot.continent then
        return true
    end
    if type(lastRouteOrigin.wx) == "number" and type(spot.wx) == "number"
        and type(lastRouteOrigin.wy) == "number" and type(spot.wy) == "number" then
        local dx = spot.wx - lastRouteOrigin.wx
        local dy = spot.wy - lastRouteOrigin.wy
        return math.sqrt(dx * dx + dy * dy) >= limit
    end
    if lastRouteOrigin.map and spot.map and lastRouteOrigin.map ~= spot.map then
        return true
    end
    return false
end

noteRouteOrigin = function()
    lastRouteOrigin = playerWorldSpot()
    lastRecalcAt = (GetTime and GetTime()) or 0
end

function JustLevel.PlayerSpot()
    if not playerWorldSpot then
        return nil
    end
    return playerWorldSpot()
end

-- Rescore once the player is about RELOCATE_YARDS from the last finished score,
-- the post-recalc cooldown has passed, and no hub handoff is waiting.
function JustLevel.CheckRelocation()
    if not JustLevelDB or not JustLevelDB.enabled then
        return false
    end
    if JustLevel.InFlight() then
        return false
    end
    if resumeAfterFlight() then
        return true
    end
    if JustLevel.RoutingPaused and JustLevel.RoutingPaused() then
        return false
    end
    local spot = playerWorldSpot()
    if not spot then
        return false
    end
    -- A finished taxi can leave the old "Fly to Undercity" row up after the
    -- player is already on the arrival map. Yards update from the live pin,
    -- but the ride text stays until the list is scored again.
    local live = JustLevelFilter and JustLevelFilter.LivePlayerSpot and JustLevelFilter.LivePlayerSpot()
    local first = JustLevel.steps and JustLevel.steps[1]
    local landedRide = type(first) == "table" and first.ride and first.arriveMap
        and first.map ~= first.arriveMap
        and type(live) == "table" and live.map == first.arriveMap
    if not landedRide then
        if not lastRouteOrigin then
            lastRouteOrigin = spot
            return false
        end
        if not movedFromRecalc(spot) and not (live and live.map and spot.map and live.map ~= spot.map) then
            return false
        end
    end
    -- The score already running started from this walk. Its saved spot is
    -- still the place the player left, so standing in town looks like another
    -- move on every poll. Weaving pickups then starts over and never finishes.
    if scoreStillRunning() and not scoreQueued then
        return false
    end
    if JustLevel.HubPaused() or JustLevel.RecalcCooling() then
        if scheduleRecalcResume then
            scheduleRecalcResume()
        end
        return false
    end
    routeKey = nil
    if JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    else
        invalidateGuideData()
    end
    JustLevel.Refresh()
    return true
end

local completionSerial = 0

-- Drop finished objectives from the list already on screen. The pathing addon
-- stays quiet: this runs while routing is paused inside an instance.
local function advanceFinishedSteps()
    local kept, dropped = JustLevelFilter.DropFinishedObjectives(JustLevel.steps)
    if not dropped then
        return false
    end
    JustLevel.steps = kept
    local meta = JustLevel.meta
    if meta and meta.guide == JustLevelGuides.DYNAMIC then
        orderFront(kept)
    end
    rememberGuide(kept, meta)
    if JustLevelUI and JustLevelUI.Show then
        JustLevelUI.Show(kept, meta)
    end
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    end
    return true
end

-- Quest-log ticks refresh counts, including inside an instance where routing
-- stays paused. Finishing the whole quest plays that card's completion, then
-- the cards below slide up and the route rebuilds. One of several objectives
-- finishing only green-blinks; the card stays put (no drop/reflow).
-- Inside an instance the finished card leaves the list and the pathing addon
-- stays quiet.
-- A blocked recalc still drops the finished step and sends that order to the
-- map. The full score waits for the existing resume.
function JustLevel.SyncQuestProgress(opts)
    if not JustLevel.steps or not JustLevelData.SyncProgress then
        return false
    end
    local changed, finished, completed, gatherMoved = JustLevelData.SyncProgress(JustLevel.steps, opts)
    local painted = false
    if (changed or completed) and JustLevelUI and JustLevelUI.RefreshProgress then
        painted = JustLevelUI.RefreshProgress(changed, completed) and true or false
    end
    if JustLevel.ScheduleDungeonProgressFill then
        JustLevel.ScheduleDungeonProgressFill()
    end
    if gatherMoved then
        if JustLevelUI and JustLevelUI.Show then
            JustLevelUI.Show(JustLevel.steps, JustLevel.meta)
        end
        if JustLevelArrow and JustLevelArrow.Refresh then
            JustLevelArrow.Refresh()
        end
    end
    if (finished or changed) and not (type(opts) == "table" and opts.unloggedOnly)
        and JustLevel.DungeonGuideOpen and JustLevel.DungeonGuideOpen() then
        -- A dungeon guide moves to the prepared next stage at once.
        if JustLevel.SwapDungeonStages() then
            completionSerial = completionSerial + 1
            return true
        end
    end
    if finished then
        local routingPaused = JustLevel.RoutingPaused and JustLevel.RoutingPaused()
        completionSerial = completionSerial + 1
        local serial = completionSerial
        local function rebuild()
            if serial ~= completionSerial then
                return
            end
            if routingPaused then
                advanceFinishedSteps()
                return
            end
            if JustLevel.RecalcBlocked and JustLevel.RecalcBlocked() then
                local kept = JustLevelFilter.DropFinishedObjectives(JustLevel.steps)
                pushLogRoute(kept)
                if scheduleRecalcResume then
                    scheduleRecalcResume()
                end
                return
            end
            routeKey = nil
            JustLevel.InvalidateLogData()
            JustLevel.Refresh()
        end
        -- finished is only set for whole-quest ready; wait for fade+slide.
        local hold = nil
        if painted and JustLevelUI and JustLevelUI.CompleteSequenceDuration then
            hold = tonumber(JustLevelUI.CompleteSequenceDuration())
        end
        if hold and hold > 0 and C_Timer and C_Timer.After then
            C_Timer.After(hold, rebuild)
        else
            rebuild()
        end
        return true
    end
    if changed or completed then
        return true
    end
    return false
end

local function plateUnit(plate)
    if not plate or (plate.IsForbidden and plate:IsForbidden()) then
        return nil
    end
    if type(plate.namePlateUnitToken) == "string" then
        return plate.namePlateUnitToken
    end
    if plate.GetAttribute then
        local ok, unit = pcall(plate.GetAttribute, plate, "unit")
        if ok and type(unit) == "string" then
            return unit
        end
    end
    return nil
end

local plateTokens = {}
for plateIndex = 1, 40 do
    plateTokens[plateIndex] = "nameplate" .. plateIndex
end

local function eachNameplate(fn)
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local plates = C_NamePlate.GetNamePlates()
        if type(plates) == "table" then
            for i = 1, #plates do
                local unit = plateUnit(plates[i])
                if unit and UnitExists and UnitExists(unit) then
                    fn(unit)
                end
            end
            return
        end
    end
    if not UnitExists then
        return
    end
    for i = 1, 40 do
        local unit = plateTokens[i]
        if UnitExists(unit) then
            fn(unit)
        end
    end
end

local function deadUnit(unit)
    if UnitIsDead and UnitIsDead(unit) then
        return true
    end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit) then
        return true
    end
    return false
end

-- true: tagged by someone else. false: still ours. nil: no tap call answered.
-- UnitIsTapDenied is checked first. Forever still answers UnitIsTapped, so a
-- gray mob is caught when the newer call is missing or says it is free.
local function readTap(unit)
    local modern
    if UnitIsTapDenied then
        local ok, value = pcall(UnitIsTapDenied, unit)
        if ok then
            modern = value and true or false
            if modern then
                return true
            end
        end
    end
    if UnitIsTapped then
        local ok, tapped = pcall(UnitIsTapped, unit)
        if ok then
            if not tapped then
                return false
            end
            if UnitIsTappedByPlayer then
                local okMine, mine = pcall(UnitIsTappedByPlayer, unit)
                if okMine and mine then
                    return false
                end
            end
            if UnitIsTappedByAllThreatList then
                local okAll, shared = pcall(UnitIsTappedByAllThreatList, unit)
                if okAll and shared then
                    return false
                end
            end
            return true
        end
    end
    if modern ~= nil then
        return modern
    end
    return nil
end

local function untapped(unit)
    return JustLevelFilter.Untapped(readTap(unit))
end

function JustLevel.TargetIsTapDenied(name)
    if type(name) ~= "string" or name == "" then
        return false
    end
    if not UnitExists or not UnitExists("target") or not UnitName then
        return false
    end
    if not JustLevelUI.UnitNameMatches(UnitName("target"), name) then
        return false
    end
    return readTap("target") == true
end

-- Portraits are remembered for the whole account. A later character, or the
-- next login, can draw a mob that is not on screen yet.
local function portraitStore()
    if type(JustLevelDB) ~= "table" then
        return nil
    end
    local cache = JustLevelDB.portraits
    if type(cache) ~= "table" then
        cache = {}
        JustLevelDB.portraits = cache
    end
    if type(cache.npc) ~= "table" then
        cache.npc = {}
    end
    if type(cache.name) ~= "table" then
        cache.name = {}
    end
    if type(cache.face) ~= "table" then
        cache.face = {}
    end
    return cache
end

local function unitNpcId(unit)
    if UnitCreatureID then
        local ok, id = pcall(UnitCreatureID, unit)
        id = ok and tonumber(id) or nil
        if id and id > 0 then
            return id
        end
    end
    if not UnitGUID then
        return nil
    end
    local ok, guid = pcall(UnitGUID, unit)
    if not ok then
        return nil
    end
    return JustLevelFilter.PortraitNpcId(guid)
end

-- Forever has no unit-to-display call. A hidden model reports the display id
-- after SetUnit, and that id is what redraws the portrait later.
local portraitProbe

local function modelDisplay(unit)
    if portraitProbe == false or not CreateFrame then
        return nil
    end
    if not portraitProbe then
        local ok, frame
        if UIParent then
            ok, frame = pcall(CreateFrame, "PlayerModel", nil, UIParent)
        else
            ok, frame = pcall(CreateFrame, "PlayerModel")
        end
        if not ok or type(frame) ~= "table" or type(frame.SetUnit) ~= "function" or type(frame.GetDisplayInfo) ~= "function" then
            portraitProbe = false
            return nil
        end
        portraitProbe = frame
        frame:SetAlpha(0)
        frame:SetSize(2, 2)
        if UIParent and frame.SetPoint then
            frame:SetPoint("BOTTOMLEFT", UIParent, "TOPLEFT", 0, 8)
        end
        if frame.EnableMouse then
            frame:EnableMouse(false)
        end
        frame:Hide()
    end
    local frame = portraitProbe
    frame:Show()
    -- Leave the model up across refreshes. GetDisplayInfo stays 0 until it loads.
    if frame.watched ~= unit then
        if not pcall(frame.SetUnit, frame, unit) then
            return nil
        end
        frame.watched = unit
    end
    local readOk, id = pcall(frame.GetDisplayInfo, frame)
    id = readOk and tonumber(id) or nil
    if not id or id <= 0 then
        return nil
    end
    frame:Hide()
    frame.watched = nil
    if frame.ClearModel then
        pcall(frame.ClearModel, frame)
    end
    return id
end

local function unitDisplayId(unit)
    if UnitDisplayId then
        local ok, id = pcall(UnitDisplayId, unit)
        id = ok and tonumber(id) or nil
        if id and id > 0 then
            return id
        end
    end
    if UnitCreatureDisplayID then
        local ok, id = pcall(UnitCreatureDisplayID, unit)
        id = ok and tonumber(id) or nil
        if id and id > 0 then
            return id
        end
    end
    return modelDisplay(unit)
end

function JustLevel.NotePortrait(name, unit, npcId)
    local cache = portraitStore()
    if not cache or type(unit) ~= "string" then
        return false
    end
    if UnitIsPlayer then
        local ok, player = pcall(UnitIsPlayer, unit)
        if ok and player then
            return false
        end
    end
    local id = unitNpcId(unit) or tonumber(npcId)
    local known = JustLevelFilter.LookupPortrait(cache, name, id)
    local display
    if not (known and known.display) then
        display = unitDisplayId(unit)
    end
    return JustLevelFilter.RememberPortrait(cache, name, id, display)
end

function JustLevel.LookupPortrait(name, npcId)
    return JustLevelFilter.LookupPortrait(portraitStore(), name, npcId)
end

local function exactDistance(unit)
    if UnitDistanceSquared then
        local ok, dist = pcall(UnitDistanceSquared, "player", unit)
        if ok and type(dist) == "number" and dist >= 0 then
            return math.sqrt(dist)
        end
    end
    if not UnitPosition then
        return nil
    end
    local ok, y1, x1, z1, instance = pcall(UnitPosition, "player")
    if not ok or type(y1) ~= "number" then
        return nil
    end
    local okUnit, y2, x2, z2, unitInstance = pcall(UnitPosition, unit)
    if not okUnit or type(y2) ~= "number" or instance ~= unitInstance then
        return nil
    end
    local dx = (type(x1) == "number" and x1 or 0) - (type(x2) == "number" and x2 or 0)
    local dy = y1 - y2
    local dz = (type(z1) == "number" and z1 or 0) - (type(z2) == "number" and z2 or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function nearUnit(unit, index)
    local ok, value = pcall(CheckInteractDistance, unit, index)
    return ok and value and true or false
end

local function closenessBand(unit)
    if not CheckInteractDistance then
        return 0
    end
    if nearUnit(unit, 3) then return 3 end
    if nearUnit(unit, 2) then return 2 end
    if nearUnit(unit, 1) or nearUnit(unit, 4) then return 1 end
    return 0
end

local scanSet = {}
local scanNames = {}
local scanBuckets = {}
local scanSeen = {}
local scanByName = {}
local scanResult = {}
local bucketPool = {}
local mobPool = {}
local bucketCount = 0
local mobCount = 0
local scanSeenAny = false
local statePool = {}
local stateUsed = 0
local campState = {}
local mergeEntries = {}
local mergedBoard = {
    inArea = true,
    names = {},
    byName = {},
    seenByName = {},
    progressByName = {},
    doneByName = {},
    areaSteps = {},
    npcIdByName = {},
}

local function clearKeys(t)
    for key in pairs(t) do
        t[key] = nil
    end
end

local function clearArray(t)
    for i = #t, 1, -1 do
        t[i] = nil
    end
end

local function fillObjectiveNames(step)
    clearKeys(scanSet)
    clearArray(scanNames)
    local targets = step and step.targets
    if type(targets) ~= "table" then
        return 0
    end
    for i = 1, #targets do
        local target = targets[i]
        local name = target and target.name
        if type(name) == "string" and name ~= "" and not scanSet[name] then
            -- Instance-only mobs stay off Targets until the player is inside
            -- that instance. Outdoor targets for this step still list.
            local reachable = true
            if JustLevelData and JustLevelData.TargetReachableNow then
                reachable = JustLevelData.TargetReachableNow(target, step)
            end
            if reachable then
                scanSet[name] = true
                scanNames[#scanNames + 1] = name
            end
        end
    end
    return #scanNames
end

local function visitPlate(unit)
    if deadUnit(unit) or (UnitIsPlayer and UnitIsPlayer(unit)) then
        return
    end
    if UnitCanAttack and not UnitCanAttack("player", unit) then
        return
    end
    -- Secret nameplate names cannot be compared or used as table keys.
    local name = JustLevelUI.ReadableUnitName(UnitName and UnitName(unit))
    if not name or not scanSet[name] then
        return
    end
    scanSeenAny = true
    scanSeen[name] = true
    if not untapped(unit) then
        return
    end
    if type(unit) ~= "string" or not unit:match("^nameplate%d+$") then
        return
    end
    local bucket = scanBuckets[name]
    if not bucket then
        bucketCount = bucketCount + 1
        bucket = bucketPool[bucketCount]
        if not bucket then
            bucket = {}
            bucketPool[bucketCount] = bucket
        else
            clearArray(bucket)
        end
        scanBuckets[name] = bucket
    end
    mobCount = mobCount + 1
    local mob = mobPool[mobCount]
    if not mob then
        mob = {}
        mobPool[mobCount] = mob
    end
    mob.unit = unit
    mob.name = name
    mob.distance = exactDistance(unit)
    mob.band = closenessBand(unit)
    bucket[#bucket + 1] = mob
end

-- Kill steps and collect-from-mob item steps: named droppers get the target
-- row once you are in their camp (Polestar's kill/collect target list).
function JustLevel.KillTargetState(step)
    if not step or not JustLevelFilter.IsMobCamp or not JustLevelFilter.IsMobCamp(step.kind) then
        return nil
    end
    -- Droppers of items already collected stay off Targets, even when this
    -- card still lists every creature for the quest.
    if JustLevelData and JustLevelData.KeepNeededDropTargets then
        JustLevelData.KeepNeededDropTargets(step)
    end
    -- A finished kill leaves the list. The creature still short on the same
    -- quest stays, including when both camps share the field.
    if JustLevelData and JustLevelData.KeepNeededKillTargets and JustLevelData.KeepNeededKillTargets(step) then
        -- A newly uncovered target can append spawns during this same paint.
        rangePass.distances[step] = nil
        rangePass.limits[step] = nil
    end
    if fillObjectiveNames(step) == 0 then
        return nil
    end
    clearKeys(scanBuckets)
    clearKeys(scanSeen)
    clearKeys(scanByName)
    bucketCount = 0
    mobCount = 0
    scanSeenAny = false
    eachNameplate(visitPlate)
    for i = 1, #scanNames do
        local picked = JustLevelFilter.PickKillTarget(scanBuckets[scanNames[i]])
        if picked then
            mobCount = mobCount + 1
            local row = mobPool[mobCount]
            if not row then
                row = {}
                mobPool[mobCount] = row
            end
            row.unit = picked.unit
            row.name = picked.name
            scanByName[scanNames[i]] = row
        end
    end
    -- The pane shows eight rows. Put creatures on a nearby nameplate first so
    -- a later camp, such as Bleakheart for Satyr Horns, is not pushed off.
    if scanSeenAny then
        local ordered = scanResult.ordered
        if type(ordered) ~= "table" then
            ordered = {}
            scanResult.ordered = ordered
        end
        local orderedCount = 0
        for i = 1, #scanNames do
            if scanSeen[scanNames[i]] then
                orderedCount = orderedCount + 1
                ordered[orderedCount] = scanNames[i]
            end
        end
        for i = 1, #scanNames do
            if not scanSeen[scanNames[i]] then
                orderedCount = orderedCount + 1
                ordered[orderedCount] = scanNames[i]
            end
        end
        for i = 1, orderedCount do
            scanNames[i] = ordered[i]
        end
        for i = orderedCount + 1, #ordered do
            ordered[i] = nil
        end
    end
    local sameMap, distance, limit = objectiveRange(step)
    scanResult.inArea = JustLevelFilter.InKillArea(step.kind, sameMap, distance, limit, scanSeenAny)
    scanResult.names = scanNames
    scanResult.byName = scanByName
    scanResult.seenByName = scanSeen
    scanResult.seen = scanSeenAny
    scanResult.progress = step.progress
    return scanResult
end

local function campStepWanted(steps, step)
    return JustLevelFilter.StepNeedsTarget(step)
        and not (JustLevelFilter.PendingPickup and JustLevelFilter.PendingPickup(steps, step.questId))
end

local function copyCampState(state)
    stateUsed = stateUsed + 1
    local rec = statePool[stateUsed]
    if not rec then
        rec = { names = {}, byName = {}, seenByName = {}, rows = {} }
        statePool[stateUsed] = rec
    end
    local names = rec.names
    for n = 1, #state.names do
        names[n] = state.names[n]
    end
    for n = #state.names + 1, #names do
        names[n] = nil
    end
    clearKeys(rec.byName)
    clearKeys(rec.seenByName)
    local rowCount = 0
    for name, row in pairs(state.byName) do
        rowCount = rowCount + 1
        local copy = rec.rows[rowCount]
        if not copy then
            copy = {}
            rec.rows[rowCount] = copy
        end
        copy.unit = row.unit
        copy.name = row.name
        rec.byName[name] = copy
    end
    for name in pairs(state.seenByName) do
        rec.seenByName[name] = true
    end
    rec.inArea = state.inArea
    rec.seen = state.seen
    rec.progress = state.progress
    return rec
end

-- `from` resumes a slice that already stored earlier camps. Nil runs the
-- whole list, which is what a pane tick still does. `stop` returns the next
-- index once this frame has spent its budget, before the following kill or
-- item step. Nil means every camp was prepared.
function JustLevel.PrepareCamp(steps, from, stop)
    local list = steps or {}
    if type(from) ~= "number" or from < 1 then
        if stop and stop() then
            return 0
        end
        platesDirty = false
        clearKeys(campInArea)
        clearKeys(campState)
        stateUsed = 0
        from = 1
    elseif stop and stop() then
        return from
    end
    if not JustLevelFilter.IsMobCamp then
        return nil
    end
    for i = from, #list do
        local step = list[i]
        if campStepWanted(list, step) then
            local state = JustLevel.KillTargetState(step)
            if state then
                campState[step] = copyCampState(state)
                if state.inArea then
                    campInArea[step] = true
                end
            end
        end
        local nextAt = i + 1
        if nextAt <= #list and stop and stop() then
            return nextAt
        end
    end
    return nil
end

function JustLevel.MergeCamp(steps)
    if not JustLevelFilter.MergeCampNames then
        return nil
    end
    clearKeys(mergedBoard.byName)
    clearKeys(mergedBoard.seenByName)
    clearKeys(mergedBoard.npcIdByName)
    clearArray(mergedBoard.areaSteps)
    if not mergedBoard.lineCache then
        mergedBoard.lineCache = {}
    end
    clearKeys(mergedBoard.lineCache)
    local count = 0
    for i = 1, #(steps or {}) do
        local step = steps[i]
        local state = campState[step]
        if state and state.inArea and campStepWanted(steps, step) then
            count = count + 1
            local entry = mergeEntries[count]
            if not entry then
                entry = {}
                mergeEntries[count] = entry
            end
            entry.names = state.names
            entry.progress = nil
            -- Kill and collect counts come from the live quest log. The kept
            -- stop's shared count is not a fallback when a name does not match.
            local lines
            local questId = tonumber(step.questId)
            if questId and questId > 0 then
                local cached = mergedBoard.lineCache[questId]
                if cached == nil and JustLevelData and JustLevelData.QuestLogLines then
                    cached = JustLevelData.QuestLogLines(questId) or false
                    mergedBoard.lineCache[questId] = cached
                end
                if cached then
                    lines = cached
                end
            end
            if not lines then
                lines = step.questObjectives
            end
            if JustLevelFilter.QuestLineProgress then
                entry.lineProgress = JustLevelFilter.QuestLineProgress(lines)
            else
                entry.lineProgress = nil
            end
            if JustLevelFilter.CampCollectName then
                entry.collectName = JustLevelFilter.CampCollectName(step)
            else
                entry.collectName = nil
            end
            mergedBoard.areaSteps[count] = step
            for name, row in pairs(state.byName) do
                if not mergedBoard.byName[name] then
                    mergedBoard.byName[name] = row
                end
            end
            for name in pairs(state.seenByName) do
                mergedBoard.seenByName[name] = true
            end
        end
    end
    for i = #mergeEntries, count + 1, -1 do
        mergeEntries[i] = nil
    end
    local names, progressByName, doneByName = JustLevelFilter.MergeCampNames(mergeEntries)
    if #names == 0 then
        return nil
    end
    mergedBoard.inArea = true
    mergedBoard.names = names
    mergedBoard.progressByName = progressByName
    mergedBoard.doneByName = doneByName
    -- Questie npc ids on the camp steps paint portraits before a click.
    if JustLevelFilter.CampNpcIds then
        local npcIds = JustLevelFilter.CampNpcIds(mergedBoard.areaSteps)
        for name, npcId in pairs(npcIds) do
            mergedBoard.npcIdByName[name] = npcId
        end
    end
    -- Name-only targets (empty Questie monster row, plural slain text) still
    -- need an id for SetCreature / Wago. Resolve the board names Questie left
    -- without one — Savannah Matriarch after #268.
    if JustLevelData and JustLevelData.NpcIdByName then
        for i = 1, #names do
            local name = names[i]
            if type(name) == "string" and name ~= "" and not mergedBoard.npcIdByName[name] then
                local npcId = JustLevelData.NpcIdByName(name)
                if npcId then
                    mergedBoard.npcIdByName[name] = npcId
                end
            end
        end
    end
    return mergedBoard
end

function JustLevel.PublishCamp(board, steps)
    JustLevel.campBoard = board
    JustLevel.campSteps = steps
end

function JustLevel.CampBoardFor(steps)
    if JustLevel.campSteps == steps then
        return JustLevel.campBoard
    end
    return nil
end

-- Every kill/collect camp you are standing in, including overlapping quests:
-- one shared target list with each mob's progress from the first camp that
-- named it. A finished objective stays off, and so does a camp whose quest
-- is still waiting on its pickup.
function JustLevel.CampTargetBoard(steps)
    JustLevel.PrepareCamp(steps)
    return JustLevel.MergeCamp(steps)
end

-- Cached camps keep the progress table from the last PrepareCamp. SyncProgress
-- replaces step.progress, and MergeCamp snapshots "5/6" into progressByName,
-- so a later 6/6 on the Quest Pane would leave Targets on the old count.
-- Re-read the live step counts, drop camps that no longer need a target, and
-- republish. Nameplate membership stays until the next PrepareCamp.
function JustLevel.RefreshCampProgress(steps)
    local list = steps or {}
    -- Counts and names both come from the live step. A kill that just
    -- finished has to leave, and a camp that was never prepared has to
    -- open when its creature is the one still short.
    for i = 1, #list do
        local step = list[i]
        if campStepWanted(list, step) then
            local state = JustLevel.KillTargetState(step)
            if state then
                campState[step] = copyCampState(state)
                if state.inArea then
                    campInArea[step] = true
                else
                    campInArea[step] = nil
                end
            else
                campState[step] = nil
                campInArea[step] = nil
            end
        else
            campState[step] = nil
            campInArea[step] = nil
        end
    end
    local board = JustLevel.MergeCamp(list)
    JustLevel.PublishCamp(board, list)
    return board
end

local GUIDE_ALIAS = {
    dynamic = JustLevelGuides.DYNAMIC,
    turnin = JustLevelGuides.TURNIN,
}

-- Last guide setGuide actually applied. closeTab may assign db.guide before
-- calling onGuide, so matching db.guide alone is not enough to skip a rebuild.
local appliedGuide

-- Random UI clips for a real guide switch or close. Paths are addon-relative
-- for PlaySoundFile; new files need a full client restart, not only /reload.
local GUIDE_SELECT_SOUNDS = {
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_01.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_02.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_03.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_04.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_05.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_06.ogg",
    "Interface\\AddOns\\JustLevel\\Sounds\\ui_herocard_hover_07.ogg",
}

local function playGuideSelect()
    if not PlaySoundFile then
        return
    end
    local n = #GUIDE_SELECT_SOUNDS
    if n < 1 then
        return
    end
    PlaySoundFile(GUIDE_SELECT_SOUNDS[math.random(1, n)], "SFX")
end
-- closeTab in the UI plays from this same pool without a new local.
JustLevel.PlayGuideSelect = playGuideSelect

-- Selecting the guide that is already open must not clear the route or force
-- a rebuild. Pass force to rebuild the same guide on purpose.
-- quiet skips the select clip (warm restore / same-session reload paint /
-- closeTab already played from the same pool).
local function setGuide(id, force, quiet)
    local requested = id
    if JustLevelGuides.Canonical then
        id = JustLevelGuides.Canonical(id)
    end
    local guide = JustLevelGuides.ById(id)
    if type(id) ~= "string" or guide.id ~= id then
        id = JustLevelGuides.DYNAMIC
    end
    if not force and appliedGuide == id and JustLevelDB and JustLevelDB.guide == id then
        return
    end
    if JustLevelDB.trace and JustLevelDB.enabled and type(debugprofilestop) == "function" then
        -- A newer click supersedes any destination that never reached the pane.
        JustLevel.EnsureTraceSession().pendingTab = { guide = id, started = nowMs() }
    end
    if not quiet and not restoringSession then
        playGuideSelect()
    end
    -- Both views and the chain check see the same log, only for this click.
    local logged
    if guideView[id] and JustLevelData and JustLevelData.LoggedQuestIds and JustLevelData.QuestLogReady() then
        logged = JustLevelData.LoggedQuestIds()
    end
    rememberGuide(JustLevel.steps, JustLevel.meta, logged)
    local tabs = JustLevelDB.tabs
    if type(tabs) ~= "table" then
        tabs = {}
        JustLevelDB.tabs = tabs
    end
    if type(requested) == "string" and requested ~= id then
        for i = #tabs, 1, -1 do
            if tabs[i] == requested then
                table.remove(tabs, i)
            end
        end
    end
    local seen = false
    for i = 1, #tabs do
        if tabs[i] == id then
            seen = true
            break
        end
    end
    if not seen then
        tabs[#tabs + 1] = id
    end
    appliedGuide = id
    JustLevelDB.guide = id
    JustLevelGuides.StoreCharacter(JustLevelDB)
    -- Cancel old scan, paint and path callbacks before the next frame's rebuild.
    publishSerial = publishSerial + 1
    publishJob = nil
    routeKey = nil
    if JustLevelUI.RefreshChrome then
        JustLevelUI.RefreshChrome()
    end
    JustLevel.PaintSavedGuide(id, true, logged)
    JustLevel.Refresh(true, true)
    if JustLevelReps and JustLevelReps.ShowGuideBar then
        JustLevelReps.ShowGuideBar(JustLevelGuides.ById(id))
    end
end

-- Each slash word maps to its handler, called as handler(rest, command).
local SLASH_COMMANDS = {}

local function addSlash(words, handler)
    for i = 1, #words do
        SLASH_COMMANDS[words[i]] = handler
    end
end

addSlash({ "prof", "profession", "professions" }, function(rest)
    local named = rest ~= "" and JustLevelGuides.Find(rest)
    if named and named.profession then
        setGuide(named.id)
        return
    end
    if JustLevelUI.OpenGuides then
        JustLevelUI.OpenGuides()
    end
end)

addSlash({ "onyxia", "ony" }, function()
    local who = JustLevelGuides.Player()
    local id = (who.faction == "Horde") and "onyxia-horde" or "onyxia-alliance"
    setGuide(id)
end)

addSlash({ "mc", "molten", "moltencore", "core" }, function()
    setGuide("moltencore")
end)

addSlash({ "naxx", "naxxramas" }, function()
    setGuide("naxxramas")
end)

addSlash({ "class" }, function()
    local player = JustLevelGuides.Player()
    local done = {}
    if JustLevelGuides.CLASS then
        for i = 1, #JustLevelGuides.CLASS do
            local chain = JustLevelGuides.CLASS[i]
            local quests = JustLevelGuides.Matches(chain, player) and chain.quests
            if quests then
                for q = 1, #quests do
                    local ids = quests[q].ids or { quests[q].id }
                    for n = 1, #ids do
                        local questId = ids[n]
                        if JustLevelGuides.QuestCompleted(questId) then
                            done[questId] = true
                        end
                    end
                end
            end
        end
    end
    local id = JustLevelGuides.NextClass(player, done)
    if not id then
        say("No class quests left for this character.")
        return
    end
    setGuide(id)
end)

addSlash({ "below", "above" }, function(rest, command)
    local value = tonumber(rest)
    local span = JustLevelFilter.LEVEL_SPAN
    if not value then
        say("Use /jl " .. command .. " 0-" .. span .. ".")
        return
    end
    value = math.max(0, math.min(span, math.floor(value)))
    if command == "below" then
        JustLevelDB.levelsBelow = value
    else
        JustLevelDB.levelsAbove = value
    end
    routeKey = nil
    JustLevel.Refresh(true)
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    say(command .. " is " .. value .. ".")
end)

addSlash({ "escort", "repeat", "repeatable", "pvp", "elite", "group", "groups" }, function(rest, command)
    local key, onText, offText
    if command == "escort" then
        key = "hideEscorts"
        onText = "Escort quests are hidden."
        offText = "Escort quests are included."
    elseif command == "pvp" then
        key = "hidePvp"
        onText = "PvP quests are hidden."
        offText = "PvP quests are included."
    elseif command == "elite" or command == "group" or command == "groups" then
        key = "hideElite"
        onText = "Elite and group quests out in the world are hidden."
        offText = "Elite and group quests out in the world are included."
    else
        key = "hideRepeatable"
        onText = "Repeatable quests are hidden."
        offText = "Repeatable quests are included."
    end
    JustLevelDB[key] = not JustLevelDB[key]
    routeKey = nil
    JustLevel.Refresh(true)
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    say(JustLevelDB[key] and onText or offText)
end)

addSlash({ "grab", "complete" }, function(rest, command)
    local key = command == "grab" and "autoGrab" or "autoComplete"
    JustLevelDB[key] = not JustLevelDB[key]
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    if command == "grab" then
        say(JustLevelDB.autoGrab and "Recommended pickups are accepted when their window opens. A quest item in your bags is used first. Ctrl, Shift, or Alt leaves the accept for you." or "Recommended pickups wait for you.")
    else
        say(JustLevelDB.autoComplete and "Turn-ins complete when their window opens. Ctrl, Shift, or Alt leaves the complete for you." or "Turn-ins wait for you.")
    end
end)

addSlash({ "theme" }, function(rest)
    local name = (rest or ""):match("^%s*(.-)%s*$")
    if name == "" then
        say("Theme is " .. JustLevelUI.ThemeLabel(JustLevelDB.theme) .. ". Choices: " .. JustLevelUI.ThemeList() .. ".")
        return
    end
    local theme = JustLevelUI.ThemeById(name)
    if not theme then
        say("Themes: " .. JustLevelUI.ThemeList() .. ".")
        return
    end
    JustLevelDB.theme = theme.id
    if JustLevelUI.ApplyTheme then
        JustLevelUI.ApplyTheme()
    end
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    say("Theme is " .. theme.label .. ".")
end)

addSlash({ "tax", "context" }, function(rest)
    local maxYards = JustLevelFilter.CONTEXT_SWITCH_MAX
    local step = JustLevelFilter.CONTEXT_SWITCH_STEP
    local value = tonumber(rest)
    if not value then
        say("Context switch is " .. JustLevelDB.contextSwitchYards .. " yards. Use /jl tax 0-" .. maxYards .. ", in steps of " .. step .. ".")
        return
    end
    local yards = JustLevelFilter.ClampContextSwitch(value)
    JustLevelDB.contextSwitchYards = yards
    routeKey = nil
    JustLevel.Refresh(true)
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    say("Leaving a zone adds " .. yards .. " yards.")
end)

addSlash({ "fade" }, function(rest)
    local value = JustLevelUI.ClampTransparency(rest)
    if not value then
        say("Use /jl fade 0-100. That sets both windows.")
        return
    end
    JustLevelDB.transparency = value
    JustLevelDB.targetTransparency = value
    if JustLevelUI.ApplyTransparency then
        JustLevelUI.ApplyTransparency()
    end
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
    say("Both windows are " .. value .. "% transparent.")
end)

addSlash({ "path", "pathing" }, function(rest)
    local name = (rest or ""):match("^%s*(.-)%s*$")
    local pick
    if name == "" then
        pick = JustLevelPath.Next(JustLevelDB.pathing)
    else
        local choice = JustLevelPath.ByName(name)
        if not choice then
            say("Pathing: Built-in, EasyFind, Shortest Path Forever, PathLab, or ZugZugGo.")
            return
        end
        pick = choice.id
    end
    JustLevel.SetPathing(pick)
    JustLevel.Refresh(true)
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    end
    local label = JustLevelPath.Label(pick)
    if JustLevelPath.Ready(pick) then
        say("Pathing is " .. label .. ".")
    else
        say(label .. " is not loaded. The list still shows.")
    end
    if JustLevelUI.syncPath then
        JustLevelUI.syncPath()
    end
end)

addSlash({ "arrow" }, function(rest)
    local restName = (rest or ""):match("^%s*(.-)%s*$")
    if restName == "status" or restName == "why" then
        if not JustLevelArrow or not JustLevelArrow.Status then
            say("Pathing arrow module is not loaded. Update the addon files and /reload.")
            return
        end
        local status = JustLevelArrow.Status()
        if not status.enabled then
            say("Built-in arrow is off. Pick Built-in under Route, or /jl path builtin.")
            return
        end
        if status.shown and status.aim then
            say(string.format(
                "Arrow on (%s) aiming at %s via %s.",
                tostring(status.art or "?"),
                status.aim.title or "step",
                status.aim.source or "?"
            ))
            return
        end
        if status.aim then
            say(string.format(
                "Arrow on, aiming at %s via %s (waiting to paint).",
                status.aim.title or "step",
                status.aim.source or "?"
            ))
            return
        end
        say("Arrow is on but hidden: " .. tostring(status.reason or "no step yet") .. ".")
        return
    end
    if JustLevelPath.UsesArrow(JustLevelDB.pathing) then
        JustLevel.SetPathing(JustLevelPath.Next("builtin"))
    else
        JustLevel.SetPathing("builtin")
    end
    JustLevel.Refresh(true)
    if JustLevelArrow and JustLevelArrow.Refresh then
        JustLevelArrow.Refresh()
    elseif JustLevelDB.arrow then
        say("Pathing arrow module is not loaded. Update the addon files and /reload.")
        return
    end
    if JustLevelUI.syncPath then
        JustLevelUI.syncPath()
    end
    if JustLevelDB.arrow then
        say("Built-in arrow is on. /jl arrow status explains it.")
    else
        say("Built-in arrow is off. Pathing is " .. JustLevelPath.Label(JustLevelDB.pathing) .. ".")
    end
end)

addSlash({ "dungeon", "dungeons", "dungeonpickups", "instances" }, function()
    local ids = JustLevelGuides.DungeonIdList()
    local selected = JustLevelDB.instancePickups
    if JustLevelFilter.AnyInstanceSelected(selected, ids) then
        JustLevelDB.instancePickups = JustLevelFilter.SelectNoInstances()
        say("Instance quests stay off the dynamic route.")
    else
        JustLevelDB.instancePickups = JustLevelFilter.SelectAllInstances(ids)
        say("Every dungeon quest in range is picked up on the dynamic route.")
    end
    routeKey = nil
    JustLevel.Refresh(true)
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
end)

addSlash({ "attune", "attunement" }, function()
    local ids = JustLevelGuides.AttuneIdList()
    local selected = JustLevelDB.attunePickups
    if JustLevelFilter.AnyInstanceSelected(selected, ids) then
        JustLevelDB.attunePickups = JustLevelFilter.SelectNoInstances()
        say("Attunement chains stay off the dynamic route.")
    else
        JustLevelDB.attunePickups = JustLevelFilter.SelectAllInstances(ids)
        say("Attunement chains are picked up on the dynamic route.")
    end
    routeKey = nil
    JustLevel.Refresh(true)
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
end)

addSlash({ "debug" }, function(rest)
    local which = (rest or ""):match("^%s*(%S+)")
    if which == "copy" or which == "last" then
        JustLevel.OpenLatestDebugDump()
        return
    end
    JustLevelDB.debug = not JustLevelDB.debug
    say(JustLevelDB.debug and "Debug is on. Each recalculation prints its name and timing in chat. Click [copy] on that line, or /jl debug copy for the latest. Right-click a route suggestion and choose Debug for a quest-log dump." or "Debug is off.")
end)

addSlash({ "trace" }, function(rest)
    local which = (rest or ""):match("^%s*(%S+)")
    if which == "copy" or which == "dump" or which == "export" or which == "last" then
        JustLevel.OpenTraceDump()
        return
    end
    if which == "clear" or which == "reset" then
        JustLevel.ClearTrace()
        say("Trace cleared. JustLevelTrace.lua stays empty after /reload — or delete that file; settings are untouched.")
        return
    end
    if which == "status" then
        local on = JustLevelDB.trace and true or false
        local samples = 0
        local overs = 0
        local live = JustLevelFilter.traceLive
        if type(live) == "table" then
            samples = tonumber(live.sampleCount) or 0
            overs = tonumber(live.overrunCount) or 0
        elseif JustLevelTraceDB then
            samples = tonumber(JustLevelTraceDB.sampleCount) or 0
            overs = tonumber(JustLevelTraceDB.overrunCount) or 0
        end
        say(string.format(
            "Trace is %s. Samples %d, over budget %d. /jl trace copy dumps; logout writes JustLevelTrace.lua (separate from settings).",
            on and "on" or "off",
            samples,
            overs
        ))
        return
    end
    if which == "on" then
        JustLevelDB.trace = true
    elseif which == "off" then
        JustLevelDB.trace = false
    else
        JustLevelDB.trace = not JustLevelDB.trace
    end
    if JustLevelDB.trace then
        JustLevel.EnsureTraceSession()
        say("Trace is on (quiet). Play, then /jl trace copy, then /reload (or logout) so JustLevelTrace.lua updates for the watcher. Separate from settings — safe to delete.")
    else
        if type(JustLevelFilter.traceLive) == "table" then
            JustLevel.FlushTraceFile()
        end
        say("Trace is off. Last dump stays in JustLevelTrace.lua until /jl trace clear or you delete that file.")
    end
    if JustLevelUI and JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
end)

addSlash({ "recalc", "rebuild" }, function()
    JustLevel.Recalculate()
end)

function JustLevel.Slash(text)
    text = (text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local command, rest = text:match("^(%S+)%s*(.*)$")
    command = command or ""
    if command == "" then
        JustLevelUI.Toggle()
        return
    end
    if command == "options" or command == "config" then
        JustLevelUI.OpenOptions()
        return
    end
    if GUIDE_ALIAS[command] then
        setGuide(GUIDE_ALIAS[command])
        return
    end
    local handler = SLASH_COMMANDS[command]
    if handler then
        handler(rest, command)
        return
    end
    local named = JustLevelGuides.Find(text) or JustLevelGuides.Find(command)
    if named then
        setGuide(named.id)
        return
    end
    say("/jl toggles the pane. /jl options opens the filters.")
    say("/jl dynamic, /jl turnin, and /jl class switch guides. /jl rfc opens that dungeon.")
    say("/jl dungeon selects every instance, or none. /jl attune toggles attunement chains.")
    say("/jl prof opens the profession list. /jl <profession> opens that profession.")
    say("/jl onyxia, /jl mc, and /jl naxx open the attunement chains.")
    say("/jl below N and /jl above N set the level window (0-" .. JustLevelFilter.LEVEL_SPAN .. ").")
    say("/jl escort, /jl repeat, and /jl pvp toggle those quests.")
    say("/jl grab and /jl complete toggle accepting and turning in recommended quests.")
    say("/jl path cycles Built-in, EasyFind, Shortest Path Forever, PathLab, and ZugZugGo. /jl path builtin sets one.")
    say("/jl tax N adds that many yards when a step leaves the zone (0-" .. JustLevelFilter.CONTEXT_SWITCH_MAX .. ").")
    say("/jl arrow toggles the Built-in arrow (same as picking Built-in under Route). /jl arrow status explains it.")
    say("/jl theme lists the colors for the quest log and the Targets window. /jl fade N sets both windows.")
    say("/jl debug toggles recalculation timing in chat. Click [copy] on a line, or /jl debug copy, for the latest report. With debug on, right-click a route suggestion and choose Debug for a quest-log dump. The Debug section of the options does the same.")
    say("/jl trace toggles a quiet session Trace. /jl trace copy opens the dump; /reload or logout writes WTF/.../JustLevelTrace.lua for the optional local watcher (separate from settings — safe to delete). /jl trace clear wipes it.")
    say("/jl recalc scores the route now. Set that key under Key Bindings, JustLevel.")
    say("Key Bindings, Cycle targets, steps through the Targets window.")
end

-- Scores the route from where you are now. /jl recalc and the key binding
-- both call this. Which quests belong to the dungeon stays as it is, and a
-- path already drawn to the same door stays put.
function JustLevel.Recalculate()
    lastRouteOrigin = nil
    lastRecalcAt = 0
    if JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    else
        invalidateGuideData()
    end
    JustLevel.Refresh(true)
    say("Recalculating.")
end

function JustLevelBindingRecalculate()
    JustLevel.Recalculate()
end

-- Automation only touches a quest the open guide is recommending.
-- Grab uses a quest item in your bags, then accepts that pickup when its
-- window is open, and only when JustLevelData.AllowAutoGrab passes — the same
-- include gates as route pickups (level window, avoid toggles, instance
-- checkboxes). On a giver with more than one quest, every remaining offered
-- pickup is accepted before any turn-in. Complete turns a ready quest in.
-- A reward with several choices stays on screen. Ctrl, Shift, or Alt leaves
-- that accept and that complete for the player.
local autoTried = {}
local actionTried = {}
local automating = false

local function offerKey(row)
    if type(row) ~= "table" then
        return nil
    end
    local id = tonumber(row.questId)
    if id and id > 0 then
        return "id:" .. id
    end
    local title = JustLevelFilter.QuestTitleKey(row.title)
    if title then
        return "title:" .. title
    end
    return nil
end

local function untriedOffers(offered)
    local list = {}
    if type(offered) ~= "table" then
        return list
    end
    for i = 1, #offered do
        local row = offered[i]
        local key = offerKey(row)
        if key and not autoTried[key] then
            list[#list + 1] = row
        end
    end
    return list
end

local function markTried(row)
    local key = offerKey(row)
    if key then
        autoTried[key] = true
    end
end

local function callPacked(fn)
    if type(fn) ~= "function" then
        return nil
    end
    local packed = { pcall(fn) }
    if not packed[1] then
        return nil
    end
    table.remove(packed, 1)
    return packed
end

local function gossipOffers(which)
    if C_GossipInfo then
        local fn = which == "active" and C_GossipInfo.GetActiveQuests or C_GossipInfo.GetAvailableQuests
        if type(fn) == "function" then
            local packed = callPacked(fn)
            if packed then
                local list = JustLevelFilter.GossipQuests(packed[1])
                if which == "active" then
                    JustLevelFilter.ApplyGossipActiveComplete(list, packed[1])
                end
                return list, "cinfo"
            end
        end
    end
    local fn = which == "active" and GetGossipActiveQuests or GetGossipAvailableQuests
    local packed = callPacked(fn)
    if not packed then
        return {}, "classic"
    end
    local list = JustLevelFilter.GossipQuests(unpack(packed))
    if which == "active" then
        JustLevelFilter.ApplyGossipActiveComplete(list, packed)
    end
    return list, "classic"
end

local function greetingOffers(which)
    local countFn = which == "active" and GetNumActiveQuests or GetNumAvailableQuests
    local titleFn = which == "active" and GetActiveTitle or GetAvailableTitle
    local levelFn = which == "active" and GetActiveLevel or GetAvailableLevel
    local idFn = which == "active" and GetActiveQuestID or GetAvailableQuestID
    if type(countFn) ~= "function" or type(titleFn) ~= "function" then
        return {}
    end
    local ok, count = pcall(countFn)
    count = ok and tonumber(count) or 0
    local list = {}
    for i = 1, count do
        local titleOk, title, isComplete = pcall(titleFn, i)
        local questLevel
        if type(levelFn) == "function" then
            local levelOk, level = pcall(levelFn, i)
            if levelOk then
                questLevel = tonumber(level)
            end
        end
        local questId
        if type(idFn) == "function" then
            local idOk, id = pcall(idFn, i)
            if idOk then
                questId = tonumber(id)
            end
        end
        list[i] = {
            index = i,
            questId = questId,
            title = titleOk and title or nil,
            questLevel = questLevel,
            isComplete = which == "active" and isComplete or nil,
        }
    end
    return list
end

-- Accept / select / complete from addon code can MarkDirty ObjectiveTracker
-- while JustLevel is tainted; Forever then blocks secret GetAuraDataByIndex
-- in ShouldShowMawBuffs on the next DirtiableMixin RunNextFrame. Prefer
-- JustLevelUI.SecureCall (securecallfunction) like OpenOptions / quest open.
local function secureGame(fn, ...)
    if JustLevelUI and type(JustLevelUI.SecureCall) == "function" then
        return JustLevelUI.SecureCall(fn, ...)
    end
    if type(fn) ~= "function" then
        return false
    end
    local ok = pcall(fn, ...)
    return ok and true or false
end

local function selectOffer(which, api, row)
    if not row then
        return false
    end
    -- Collection and turn-in must not open an accepted quest that is still
    -- incomplete. Ready turn-ins keep an explicit complete flag.
    if which == "active" and not JustLevelFilter.CompleteOfferReady(row) then
        return false
    end
    markTried(row)
    if api == "cinfo" and C_GossipInfo then
        local fn = which == "active" and C_GossipInfo.SelectActiveQuest or C_GossipInfo.SelectAvailableQuest
        local arg = row.questId or row.index
        if type(fn) == "function" and arg then
            return secureGame(fn, arg)
        end
    end
    if api == "greeting" then
        local fn = which == "active" and SelectActiveQuest or SelectAvailableQuest
        if type(fn) == "function" and row.index then
            return secureGame(fn, row.index)
        end
        return false
    end
    local fn = which == "active" and SelectGossipActiveQuest or SelectGossipAvailableQuest
    if type(fn) == "function" and row.index then
        return secureGame(fn, row.index)
    end
    return false
end

local function openQuestIdentity()
    local id, title, questLevel
    if type(GetQuestID) == "function" then
        local ok, value = pcall(GetQuestID)
        if ok and type(value) == "number" and value > 0 then
            id = value
        end
    end
    if not id and C_QuestLog and type(C_QuestLog.GetSelectedQuest) == "function" then
        local ok, value = pcall(C_QuestLog.GetSelectedQuest)
        if ok and type(value) == "number" and value > 0 then
            id = value
        end
    end
    if type(GetTitleText) == "function" then
        local ok, value = pcall(GetTitleText)
        if ok and type(value) == "string" then
            title = value
        end
    end
    if id and C_QuestLog and type(C_QuestLog.GetQuestDifficultyLevel) == "function" then
        local ok, value = pcall(C_QuestLog.GetQuestDifficultyLevel, id)
        if ok then
            questLevel = JustLevelFilter.QuestLevel(value)
        end
    end
    return id, title, questLevel
end

local function questIsWanted(questId, title, wanted, questLevel)
    return JustLevelFilter.PickOffered(
        { { questId = questId, title = title, questLevel = questLevel, index = 1 } },
        wanted
    ) ~= nil
end

-- A held Ctrl, Shift, or Alt skips accept and complete.
local function questModifierHeld()
    if type(IsControlKeyDown) == "function" and IsControlKeyDown() then
        return true
    end
    if type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
        return true
    end
    if type(IsAltKeyDown) == "function" and IsAltKeyDown() then
        return true
    end
    return false
end

-- Re-run AllowAutoGrab on the offered/detail row so QuestieDB level, avoid
-- toggles, and dungeon/attune gates cannot diverge from the grab list.
-- Fail closed when AllowAutoGrab is missing — a bare playerLevel number used
-- to fail open and auto-accept everything on the grab list.
-- true / false / nil (nil = levels not ready yet; caller should retry).
local function stillAllowGrab(row, allowGrab)
    if type(allowGrab) ~= "function" then
        return false
    end
    if type(row) ~= "table" then
        return false
    end
    return allowGrab({
        questId = row.questId,
        title = row.title,
        questLevel = row.questLevel,
    })
end

local function noteAutoGrabSkip(row, reason)
    if not (JustLevelDB and JustLevelDB.debug) then
        return
    end
    if type(row) ~= "table" then
        return
    end
    local title = type(row.title) == "string" and row.title or "quest"
    local questId = tonumber(row.questId)
    local level = tonumber(row.questLevel)
    local parts = { "skip auto-grab " .. title }
    if questId and questId > 0 then
        parts[#parts + 1] = "quest " .. tostring(questId)
    end
    if level then
        parts[#parts + 1] = "level " .. tostring(level)
    end
    if type(reason) == "string" and reason ~= "" then
        parts[#parts + 1] = reason
    end
    say(table.concat(parts, " | "))
end

-- Auto-grab retries and DialogueUI detail delay. Helpers live in a nested
-- function so their locals stay off the main chunk (Lua 5.1's 200-local limit).
-- Level / avoid filters gate auto-grab only — never disable Accept or abandon.
local questAuto = {
    grabRetryCount = {},
    retryMax = 20,
    retryDelay = 0.1,
    progressSerial = 0,
    rewardSerial = 0,
}
local function installQuestAuto(auto)
    local function dialogueUiLoaded()
        if _G.DUIQuestFrame then
            return true
        end
        if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function" then
            local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "DialogueUI")
            if ok and loaded then
                return true
            end
        end
        if type(IsAddOnLoaded) == "function" then
            local ok, loaded = pcall(IsAddOnLoaded, "DialogueUI")
            if ok and loaded then
                return true
            end
        end
        return false
    end

    -- DialogueUI replaces QuestFrame and finishes ShowUI after QUEST_DETAIL.
    -- A zero-delay accept often runs before GetQuestID is ready (Verog 851).
    -- An unset Accept delay keeps that 50 ms DialogueUI wait and 0 otherwise.
    function auto.acceptDelayMs()
        local saved = JustLevelDB and JustLevelDB.questAcceptDelayMs
        if saved ~= nil then
            return JustLevelFilter.ClampQuestDelayMs(saved, 0)
        end
        return dialogueUiLoaded() and 50 or 0
    end

    function auto.detailDelay()
        return (auto.acceptDelayMs() or 0) / 1000
    end

    function auto.turnInDelayMs()
        local saved = JustLevelDB and JustLevelDB.questTurnInDelayMs
        return JustLevelFilter.ClampQuestDelayMs(saved, 100)
    end

    function auto.turnInDelay()
        return (auto.turnInDelayMs() or 0) / 1000
    end

    function auto.cancelTurnIn()
        auto.progressSerial = (auto.progressSerial or 0) + 1
        auto.rewardSerial = (auto.rewardSerial or 0) + 1
    end

    -- After the turn-in delay, the open window must still be the same quest.
    -- A blank snapshot may fill in during the wait; a different id or title
    -- is a different turn-in and is left alone.
    function auto.sameTurnInQuest(expect, questId, title)
        if type(expect) ~= "table" then
            return true
        end
        local expectId = tonumber(expect.questId)
        local nowId = tonumber(questId)
        if expectId and expectId > 0 then
            return nowId == expectId
        end
        local expectTitle = JustLevelFilter.QuestTitleKey(expect.title)
        local nowTitle = JustLevelFilter.QuestTitleKey(title)
        if expectTitle then
            if nowTitle then
                return nowTitle == expectTitle
            end
            return nowId ~= nil and nowId > 0
        end
        return JustLevelFilter.AllowAutoComplete(questId, title)
    end

    function auto.dialogueUiLoaded()
        return dialogueUiLoaded()
    end

    local function openQuestId()
        if type(GetQuestID) ~= "function" then
            return nil
        end
        local ok, value = pcall(GetQuestID)
        if ok then
            return tonumber(value)
        end
        return nil
    end

    -- DialogueUI HandleQuestDetail can AcceptQuest via ShouldAutoAcceptQuest
    -- without stillAllowGrab. Skip that auto path when the ±2 window refuses.
    -- Leave ScrollDownOrAcceptQuest in place for a later manual Accept click.
    local function gateDialogueUiAutoAccept(frame)
        if type(frame) ~= "table" or type(frame.HandleQuestDetail) ~= "function" then
            return
        end
        if frame.JustLevelGrabGated then
            return
        end
        frame.JustLevelGrabGated = true
        local origDetail = frame.HandleQuestDetail
        frame.HandleQuestDetail = function(self, playFadeIn)
            local blockAuto = false
            if JustLevelDB and JustLevelDB.autoGrab and JustLevelData and JustLevelData.AllowAutoGrab then
                local settings = routeSettings()
                if type(UnitLevel) == "function" then
                    local ok, level = pcall(UnitLevel, "player")
                    if ok and type(level) == "number" and level > 0 then
                        settings.playerLevel = level
                    end
                end
                if JustLevelData.AllowAutoGrab({ questId = openQuestId() }, settings) ~= true then
                    blockAuto = true
                end
            end
            if not blockAuto then
                return origDetail(self, playFadeIn)
            end
            local origScroll = self.ScrollDownOrAcceptQuest
            if type(origScroll) == "function" then
                self.ScrollDownOrAcceptQuest = function()
                    return true
                end
            end
            local ok, result = pcall(origDetail, self, playFadeIn)
            if type(origScroll) == "function" then
                self.ScrollDownOrAcceptQuest = origScroll
            end
            if ok then
                return result
            end
        end
    end

    local dialogueUiHooked = false
    function auto.hookDialogueUi(onDetail)
        local frame = _G.DUIQuestFrame
        if type(frame) == "table" then
            gateDialogueUiAutoAccept(frame)
        end
        if dialogueUiHooked or type(onDetail) ~= "function" then
            return
        end
        if type(frame) ~= "table" or type(frame.HookScript) ~= "function" then
            return
        end
        dialogueUiHooked = true
        frame:HookScript("OnShow", function()
            if not JustLevelDB or not JustLevelDB.autoGrab then
                return
            end
            -- Gossip also shows DUIQuestFrame. Only auto-grab on a real
            -- QUEST_DETAIL identity so leftover GetQuestID cannot accept.
            local function run()
                local id = openQuestId()
                if id and id > 0 then
                    onDetail()
                end
            end
            if C_Timer and C_Timer.After then
                C_Timer.After(auto.detailDelay() or 0, run)
            else
                run()
            end
        end)
    end

    function auto.routeStillBuilding()
        if type(JustLevel.meta) == "table" and JustLevel.meta.routing then
            return true
        end
        if type(JustLevel.steps) ~= "table" or not JustLevel.steps[1] then
            return true
        end
        return false
    end

    -- Gossip isComplete is optional. Fill each active NPC row from the quest
    -- log so collection and turn-in open only quests that are ready.
    function auto.markActiveReady(active)
        if type(active) ~= "table" then
            return active
        end
        local byKey = {}
        local function noteLog(questId, title, ready)
            questId = tonumber(questId)
            if questId and questId > 0 then
                byKey["id:" .. questId] = ready and true or false
            end
            local key = JustLevelFilter.QuestTitleKey(title)
            if key then
                byKey["title:" .. key] = ready and true or false
            end
        end
        local function clientReady(questId)
            questId = tonumber(questId)
            if not questId or questId <= 0 then
                return false
            end
            if C_QuestLog and type(C_QuestLog.ReadyForTurnIn) == "function" then
                local ok, value = pcall(C_QuestLog.ReadyForTurnIn, questId)
                if ok and value then
                    return true
                end
            end
            if C_QuestLog and type(C_QuestLog.IsComplete) == "function" then
                local ok, value = pcall(C_QuestLog.IsComplete, questId)
                if ok and value then
                    return true
                end
            end
            if type(IsQuestComplete) == "function" then
                local ok, value = pcall(IsQuestComplete, questId)
                if ok and value then
                    return true
                end
            end
            return false
        end
        if C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function"
            and type(C_QuestLog.GetInfo) == "function" then
            local count = C_QuestLog.GetNumQuestLogEntries() or 0
            for i = 1, count do
                local info = C_QuestLog.GetInfo(i)
                if type(info) == "table" and not info.isHeader and info.questID and info.questID > 0 then
                    local ready = info.isComplete == true or info.isComplete == 1
                        or info.readyForTurnIn or clientReady(info.questID)
                    if info.isComplete == -1 then
                        ready = false
                    end
                    noteLog(info.questID, info.title or info.questName, ready)
                end
            end
        elseif type(GetNumQuestLogEntries) == "function" and type(GetQuestLogTitle) == "function" then
            for i = 1, GetNumQuestLogEntries() do
                local title, _, _, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
                if not isHeader and questID and questID > 0 then
                    local ready = isComplete == true or isComplete == 1 or clientReady(questID)
                    if isComplete == -1 then
                        ready = false
                    end
                    noteLog(questID, title, ready)
                end
            end
        end
        for i = 1, #active do
            local row = active[i]
            if type(row) == "table" then
                local logged
                local questId = tonumber(row.questId)
                if questId and questId > 0 then
                    logged = byKey["id:" .. questId]
                    if logged == nil and JustLevelData and type(JustLevelData.QuestIsLogged) == "function"
                        and JustLevelData.QuestIsLogged(questId) then
                        logged = clientReady(questId)
                    elseif logged == nil and clientReady(questId) then
                        logged = true
                    end
                end
                if logged == nil then
                    local key = JustLevelFilter.QuestTitleKey(row.title)
                    if key then
                        logged = byKey["title:" .. key]
                    end
                end
                if logged ~= nil then
                    row.isComplete = logged
                else
                    row.isComplete = row.isComplete == true or row.isComplete == 1
                end
            end
        end
        return active
    end
end
installQuestAuto(questAuto)

function JustLevel.QuestAcceptDelayMs()
    if questAuto.acceptDelayMs then
        return questAuto.acceptDelayMs()
    end
    return 0
end

function JustLevel.QuestTurnInDelayMs()
    if questAuto.turnInDelayMs then
        return questAuto.turnInDelayMs()
    end
    return 100
end

local function considerAutomation(event, turnInExpect)
    if automating or not JustLevelDB then
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if event == "GOSSIP_CLOSED" or event == "QUEST_FINISHED" then
        autoTried = {}
        actionTried = {}
        questAuto.grabRetryCount = {}
        if questAuto.cancelTurnIn then
            questAuto.cancelTurnIn()
        end
        return
    end
    local grabOn = JustLevelDB.autoGrab and true or false
    local completeOn = JustLevelDB.autoComplete and true or false
    if not grabOn and not completeOn then
        return
    end
    local grabSettings = routeSettings()
    if type(UnitLevel) == "function" then
        local ok, level = pcall(UnitLevel, "player")
        if ok and type(level) == "number" and level > 0 then
            grabSettings.playerLevel = level
        end
    end
    -- Unknown QuestieDB level stays off the grab list (fail closed). Accept
    -- still uses rawAllowGrab so nil defers instead of accepting.
    local listAllowGrab
    local rawAllowGrab
    if JustLevelData and JustLevelData.AllowAutoGrab then
        rawAllowGrab = function(step)
            return JustLevelData.AllowAutoGrab(step, grabSettings)
        end
        listAllowGrab = function(step)
            return rawAllowGrab(step) == true
        end
    end
    -- Auto-grab reuses AllowAutoGrab so it cannot diverge from route filters.
    local grab, complete = JustLevelFilter.RecommendedLists(
        JustLevel.steps,
        listAllowGrab,
        grabSettings.levelsBelow,
        grabSettings.levelsAbove
    )
    local handsOff = questModifierHeld()
    local function retryWhenReady(key, again)
        if not key or not (C_Timer and C_Timer.After) then
            return false
        end
        local n = (questAuto.grabRetryCount[key] or 0) + 1
        if n > questAuto.retryMax then
            return false
        end
        questAuto.grabRetryCount[key] = n
        C_Timer.After(questAuto.retryDelay, again)
        return true
    end
    local function refuseGrab(row, key, reason)
        if key then
            actionTried[key] = true
        end
        if row then
            markTried(row)
            noteAutoGrabSkip(row, reason)
        end
    end
    automating = true
    if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" then
        local api = event == "QUEST_GREETING" and "greeting" or nil
        local active, available
        if api == "greeting" then
            active = greetingOffers("active")
            available = greetingOffers("available")
        else
            active, api = gossipOffers("active")
            available = gossipOffers("available")
        end
        -- Optional gossip isComplete used to count as ready. Stamp each active
        -- row from the quest log before grab or turn-in selects anything.
        if type(questAuto.markActiveReady) == "function" then
            questAuto.markActiveReady(active)
        end
        -- Accept every remaining offered pickup before any turn-in. Turning in
        -- first on a giver with more than one quest, when one is already
        -- accepted, opens that active quest and never reaches the other offers.
        local grabRow, grabHold
        if grabOn and not handsOff then
            while true do
                local picked = JustLevelFilter.PickOffered(untriedOffers(available), grab)
                if not picked then
                    break
                end
                local allowed = stillAllowGrab(picked, rawAllowGrab)
                if allowed then
                    grabRow = picked
                    break
                elseif allowed == false then
                    refuseGrab(picked, nil, "outside level window or avoid filter")
                else
                    local key = offerKey(picked)
                    if retryWhenReady(key, function()
                        considerAutomation(event)
                    end) then
                        grabHold = true
                        break
                    end
                    refuseGrab(picked, nil, "levels not ready")
                end
            end
            if not grabRow and not grabHold and questAuto.routeStillBuilding() and available and available[1] then
                local key = offerKey(available[1])
                if retryWhenReady(key and ("gossip:" .. key), function()
                    considerAutomation(event)
                end) then
                    grabHold = true
                end
            end
        end
        local completeRow
        if completeOn and not handsOff then
            -- Prefer route-ready turn-ins, then any ready active offer. Pickup
            -- filters (AllowAutoGrab / IncludeQuest / QuestTypeHidden) must not
            -- block completing a quest already in the log.
            completeRow = JustLevelFilter.PickCompleteOffer(untriedOffers(active), complete)
        end
        local whichSelect, picked = JustLevelFilter.NextGossipSelect(grabRow, grabHold, completeRow)
        if whichSelect == "available" then
            selectOffer("available", api, picked)
            automating = false
            return
        elseif whichSelect == "hold" then
            automating = false
            return
        elseif whichSelect == "active" then
            selectOffer("active", api, picked)
            automating = false
            return
        end
    elseif event == "QUEST_DETAIL" then
        if grabOn and not handsOff then
            local questId, title, questLevel = openQuestIdentity()
            local key = offerKey({ questId = questId, title = title })
            key = key and ("detail:" .. key) or "detail:pending"
            local detail = { questId = questId, title = title, questLevel = questLevel }
            if not actionTried[key] then
                -- DialogueUI often opens before GetQuestID / title are filled.
                if (not questId or questId <= 0) and (type(title) ~= "string" or title == "") then
                    if not retryWhenReady(key, function()
                        considerAutomation("QUEST_DETAIL")
                    end) then
                        noteAutoGrabSkip(detail, "quest identity not ready")
                    end
                elseif questIsWanted(questId, title, grab, questLevel) then
                    local allowed = stillAllowGrab(detail, rawAllowGrab)
                    if allowed then
                        actionTried[key] = true
                        if type(AcceptQuest) == "function" then
                            -- QUEST_ACCEPTED → AddQuestWatch MarkDirty must not
                            -- keep JustLevel taint onto the next tracker Update.
                            secureGame(AcceptQuest)
                        end
                    elseif allowed == false then
                        refuseGrab(detail, key, "outside level window or avoid filter")
                    else
                        if not retryWhenReady(key, function()
                            considerAutomation("QUEST_DETAIL")
                        end) then
                            refuseGrab(detail, key, "levels not ready")
                        end
                    end
                elseif questAuto.routeStillBuilding() then
                    -- Route may still be scoring when DialogueUI shows detail
                    -- (Verog 851). Do not retry just because DialogueUI is
                    -- loaded: that kept trying title matches on out-of-window
                    -- offers until retries ran out.
                    if not retryWhenReady(key, function()
                        considerAutomation("QUEST_DETAIL")
                    end) then
                        noteAutoGrabSkip(detail, "not on grab list")
                    end
                else
                    noteAutoGrabSkip(detail, "not on grab list")
                end
            end
        end
    elseif event == "QUEST_ACCEPT_CONFIRM" then
        -- Party share / escort confirm. Same AllowAutoGrab window as gossip.
        if grabOn and not handsOff then
            local questId, title, questLevel = openQuestIdentity()
            local detail = { questId = questId, title = title, questLevel = questLevel }
            local allowed = stillAllowGrab(detail, rawAllowGrab)
            if allowed then
                if type(ConfirmAcceptQuest) == "function" then
                    secureGame(ConfirmAcceptQuest)
                end
            elseif allowed == false then
                noteAutoGrabSkip(detail, "share outside level window or avoid filter")
            end
        end
    elseif event == "QUEST_PROGRESS" and completeOn and not handsOff then
        local questId, title = openQuestIdentity()
        if questAuto.sameTurnInQuest and not questAuto.sameTurnInQuest(turnInExpect, questId, title) then
            automating = false
            return
        end
        local key = offerKey({ questId = questId, title = title })
        key = key and ("progress:" .. key)
        local ready = true
        if type(IsQuestCompletable) == "function" then
            local ok, value = pcall(IsQuestCompletable)
            ready = ok and value and true or false
        end
        -- Turn-in ignores route pickup filters; the open dialog is enough.
        if key and not actionTried[key] and ready and JustLevelFilter.AllowAutoComplete(questId, title)
            and type(CompleteQuest) == "function" then
            actionTried[key] = true
            secureGame(CompleteQuest)
        end
    elseif event == "QUEST_COMPLETE" and completeOn and not handsOff then
        local questId, title = openQuestIdentity()
        if questAuto.sameTurnInQuest and not questAuto.sameTurnInQuest(turnInExpect, questId, title) then
            automating = false
            return
        end
        local key = offerKey({ questId = questId, title = title })
        key = key and ("reward:" .. key)
        if key and not actionTried[key] and JustLevelFilter.AllowAutoComplete(questId, title)
            and type(GetQuestReward) == "function" then
            local count = 0
            if type(GetNumQuestChoices) == "function" then
                local ok, value = pcall(GetNumQuestChoices)
                if ok then
                    count = tonumber(value) or 0
                end
            end
            local choice = JustLevelFilter.AutoRewardChoice(count)
            if choice then
                actionTried[key] = true
                secureGame(GetQuestReward, choice)
            end
        end
    end
    automating = false
end

considerHeldStarter = function()
    if automating or not JustLevelDB or not JustLevelDB.autoGrab then
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if questModifierHeld() then
        return
    end
    local grabSettings = routeSettings()
    if type(UnitLevel) == "function" then
        local ok, level = pcall(UnitLevel, "player")
        if ok and type(level) == "number" and level > 0 then
            grabSettings.playerLevel = level
        end
    end
    local allowGrab
    if JustLevelData and JustLevelData.AllowAutoGrab then
        allowGrab = function(step)
            return JustLevelData.AllowAutoGrab(step, grabSettings) == true
        end
    end
    local step = JustLevelFilter.StarterToActivate(
        JustLevel.steps,
        allowGrab,
        grabSettings.levelsBelow,
        grabSettings.levelsAbove
    )
    if not step or not (JustLevelData and JustLevelData.FindBagItem) then
        return
    end
    local itemId = step.item.id
    local key = "item:" .. itemId
    if autoTried[key] then
        return
    end
    local bag, slot = JustLevelData.FindBagItem(itemId)
    if type(bag) ~= "number" or type(slot) ~= "number" then
        return
    end
    local fn = (C_Container and C_Container.UseContainerItem) or UseContainerItem
    if type(fn) ~= "function" then
        return
    end
    autoTried[key] = true
    -- The quest window opens from this call. Leave automating clear so the
    -- detail handler can accept the quest it just opened.
    pcall(fn, bag, slot)
end

local function noteHeldStarters()
    if not JustLevelDB or not (JustLevelData and JustLevelData.HeldStarterStamp) then
        return
    end
    local stamp = JustLevelData.HeldStarterStamp()
    if stamp == bagStamp then
        return
    end
    bagStamp = stamp
    JustLevel.Refresh(true)
end

local function flushHeldStarters()
    bagFlushArmed = false
    noteHeldStarters()
    -- Profession rank quests list reagents before accept. Bag moves must
    -- refresh those card counts. Skip logged quests: loot Sync used to
    -- republish stale 0/N rows and wipe real progress on the pane.
    if JustLevel.SyncQuestProgress then
        JustLevel.SyncQuestProgress({ unloggedOnly = true })
    end
    -- Gather stops follow bag counts. A loot tick does not rebuild the class chain.
    if JustLevelGuides and JustLevelGuides.GatherStamp then
        local stamp = JustLevelGuides.GatherStamp()
        if stamp ~= gatherStamp then
            gatherStamp = stamp
            if JustLevel.SyncQuestProgress then
                JustLevel.SyncQuestProgress()
            end
        end
    end
    -- Key Ingredients and similar prep notices follow bag counts. A finished
    -- recipe needs a rebuild so the turn-in replaces the notice.
    if JustLevelData and JustLevelData.PrepStamp then
        local stamp = JustLevelData.PrepStamp()
        if stamp ~= JustLevel.prepStamp then
            JustLevel.prepStamp = stamp
            local watching = false
            local steps = JustLevel.steps
            if type(steps) == "table" then
                for i = 1, #steps do
                    if steps[i] and steps[i].bagTrack then
                        watching = true
                        break
                    end
                end
            end
            if watching and JustLevel.Rebuild then
                JustLevel.Rebuild()
            elseif JustLevel.SyncQuestProgress then
                JustLevel.SyncQuestProgress({ unloggedOnly = true })
            end
        end
    end
    -- Targets pane Items rows use bag counts; refresh even when the card
    -- stamp did not change.
    if JustLevelUI and JustLevelUI.RefreshTargetItems then
        JustLevelUI.RefreshTargetItems()
    end
    -- A key card finishes when the key arrives. Bag moves do not rebuild
    -- other guides.
    local meta = JustLevel.meta
    local guide = meta and JustLevelGuides and JustLevelGuides.ById and JustLevelGuides.ById(meta.guide)
    if type(guide) == "table" and guide.key and guide.item and JustLevelGuides.HasFinishItem
        and JustLevelGuides.HasFinishItem(guide)
        and (meta.stepDone ~= meta.stepTotal or #(JustLevel.steps or {}) > 0)
        and JustLevel.Rebuild then
        JustLevel.Rebuild()
    end
end

local function considerAutomationSoon(event)
    -- Defer gossip and detail so GetQuestID / difficulty / QuestieDB are
    -- populated. DialogueUI replaces QuestFrame and needs a short extra delay
    -- after QUEST_DETAIL before AcceptQuest sticks (Verog 851). Turn-in waits
    -- the saved turn-in delay so the progress and reward pages can show.
    if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" or event == "QUEST_DETAIL" then
        if C_Timer and C_Timer.After then
            local delay = 0
            if event == "QUEST_DETAIL" and questAuto.detailDelay then
                delay = questAuto.detailDelay() or 0
            end
            C_Timer.After(delay, function()
                considerAutomation(event)
            end)
            return
        end
    end
    if event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        local questId, title = openQuestIdentity()
        local expect = { questId = questId, title = title }
        local serialKey = event == "QUEST_PROGRESS" and "progressSerial" or "rewardSerial"
        questAuto[serialKey] = (questAuto[serialKey] or 0) + 1
        local serial = questAuto[serialKey]
        local delay = 0
        if questAuto.turnInDelay then
            delay = questAuto.turnInDelay() or 0
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(delay, function()
                if serial ~= questAuto[serialKey] then
                    return
                end
                considerAutomation(event, expect)
            end)
            return
        end
        considerAutomation(event, expect)
        return
    end
    considerAutomation(event)
end

-- Drop learned flight-path detours from the live pane and every cached guide
-- view the moment the taxi map records them. A full Refresh still runs when
-- the map closes so the scored route can rebuild without that stop.
local function patchFlightPane()
    if type(JustLevel.steps) ~= "table" or not (JustLevelData and JustLevelData.PruneKnownFlights) then
        return false
    end
    local pruned, didPrune, droppedIds = JustLevelData.PruneKnownFlights(JustLevel.steps)
    if not didPrune then
        return false
    end
    pushLogRoute(pruned)
    pruneFlightGuideViews(droppedIds)
    return true
end

-- Drop finished turn-ins from the live pane and every cached guide view.
-- Leveling still splices new accepts through PatchLog. A dungeon guide adds
-- the pickups that turn-in just unlocked, so the open gossip can auto-grab
-- them before the hub pause rebuilds the route.
local function patchQuestPane(turnedInId)
    local changed = false
    turnedInId = tonumber(turnedInId)
    if turnedInId and turnedInId > 0 and JustLevelGuides.NoteQuestCompleted then
        JustLevelGuides.NoteQuestCompleted(turnedInId)
    end
    JustLevel.dungeonSwapped = false
    if JustLevel.SwapDungeonStages and JustLevel.SwapDungeonStages(JustLevel.dungeonAccepted, turnedInId) then
        JustLevel.dungeonSwapped = true
        if turnedInId and turnedInId > 0 then
            pruneGuideViews({ turnedInId })
        end
        return true
    end
    if type(JustLevel.steps) == "table" and JustLevelData and JustLevelData.PruneFinishedQuests then
        local pruned, didPrune, droppedIds = JustLevelData.PruneFinishedQuests(JustLevel.steps)
        if didPrune then
            pushLogRoute(pruned)
            pruneGuideViews(droppedIds)
            changed = true
        elseif turnedInId and turnedInId > 0 and JustLevelFilter and JustLevelFilter.DropQuestSteps then
            local nextSteps, dropped = JustLevelFilter.DropQuestSteps(JustLevel.steps, turnedInId, "all")
            if dropped then
                pushLogRoute(nextSteps)
                pruneGuideViews({ turnedInId })
                changed = true
            else
                pruneGuideViews({ turnedInId })
            end
        end
    elseif turnedInId and turnedInId > 0 then
        pruneGuideViews({ turnedInId })
    end
    if not JustLevelDB or JustLevelDB.guide ~= JustLevelGuides.DYNAMIC then
        if JustLevelDB and JustLevelData and JustLevelData.SpliceDungeonPickups
            and type(JustLevel.steps) == "table" then
            local spliced, didSplice = JustLevelData.SpliceDungeonPickups(JustLevel.steps, routeSettings())
            if didSplice then
                pushLogRoute(spliced)
                changed = true
            end
            if JustLevel.ScheduleFollowUpFill then
                JustLevel.ScheduleFollowUpFill()
            end
        end
        return changed
    end
    if type(JustLevel.steps) ~= "table" or not (JustLevelData and JustLevelData.PatchLog) then
        return changed
    end
    local patched, more = JustLevelData.PatchLog(JustLevel.steps, routeSettings())
    if patched then
        -- The pane already shows this order. The map line follows it now.
        -- The queued score can still pick a better one.
        pushLogRoute(patched)
        changed = true
    end
    if more and C_Timer and C_Timer.After then
        C_Timer.After(0, patchQuestPane)
    end
    return changed
end

local function enqueueScore()
    scoreQueued = true
    JustLevel.InvalidateLogData()
    if JustLevel.RecalcBlocked() then
        if scheduleRecalcResume then
            scheduleRecalcResume()
        end
        return
    end
    JustLevel.Refresh()
end

-- Party chat only. Solo play is not a party, and a raid is not a party.
function JustLevel.PlayerInPartyChat()
    local inRaid = false
    if type(IsInRaid) == "function" then
        local ok, raid = pcall(IsInRaid)
        if ok and raid then
            inRaid = true
        end
    elseif type(GetNumRaidMembers) == "function" then
        local ok, count = pcall(GetNumRaidMembers)
        if ok and type(count) == "number" and count > 0 then
            inRaid = true
        end
    end
    local inParty = false
    if type(IsInGroup) == "function" then
        local ok, grouped = pcall(IsInGroup)
        if ok then
            inParty = grouped and true or false
        end
    elseif type(GetNumPartyMembers) == "function" then
        local ok, count = pcall(GetNumPartyMembers)
        if ok and type(count) == "number" then
            inParty = count > 0
        end
    elseif type(GetNumSubgroupMembers) == "function" then
        local ok, count = pcall(GetNumSubgroupMembers)
        if ok and type(count) == "number" then
            inParty = count > 0
        end
    end
    return JustLevelFilter.QuestCompleteAnnounceInParty(inParty, inRaid)
end

function JustLevel.QuestCompleteLink(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    if type(GetQuestLink) == "function" then
        local ok, link = pcall(GetQuestLink, questId)
        if ok and type(link) == "string" and link ~= "" then
            return link
        end
    end
    local title
    if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
        local ok, name = pcall(C_QuestLog.GetTitleForQuestID, questId)
        if ok and type(name) == "string" and name ~= "" then
            title = name
        end
    end
    if type(title) ~= "string" or title == "" then
        title = "Quest " .. tostring(questId)
    end
    local level = 0
    if JustLevelData and type(JustLevelData.QuestieQuestLevel) == "function" then
        level = tonumber(JustLevelData.QuestieQuestLevel(questId)) or 0
    end
    return string.format("|cffffff00|Hquest:%d:%d|h[%s]|h|r", questId, level, title)
end

-- Quest ids currently in the log, skipping headers.
function JustLevel.QuestCompleteLogIds()
    local ids = {}
    if C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function"
        and type(C_QuestLog.GetInfo) == "function" then
        local count = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, count do
            local info = C_QuestLog.GetInfo(i)
            local questId = type(info) == "table" and tonumber(info.questID) or nil
            if questId and questId > 0 and not info.isHeader then
                ids[#ids + 1] = questId
            end
        end
        return ids
    end
    if type(GetNumQuestLogEntries) == "function" and type(GetQuestLogTitle) == "function" then
        for i = 1, GetNumQuestLogEntries() do
            local _, _, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(i)
            questID = tonumber(questID)
            if not isHeader and questID and questID > 0 then
                ids[#ids + 1] = questID
            end
        end
    end
    return ids
end

-- Options Test button: print the format with a random quest from the log.
-- This does not send Party chat, and it does not require the announce toggle.
function JustLevel.TestQuestCompleteAnnounce()
    local saved = JustLevelDB
    if type(saved) ~= "table" then
        return false
    end
    local ids = JustLevel.QuestCompleteLogIds()
    if #ids < 1 then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            DEFAULT_CHAT_FRAME:AddMessage("JustLevel: no quests in the quest log to test.")
        end
        return false
    end
    local roll = 1
    if type(math.random) == "function" then
        roll = math.random(#ids)
    end
    local questId = JustLevelFilter.QuestCompleteAnnouncePick(ids, roll)
    local format = saved.announceQuestCompleteFormat
    local message = JustLevelFilter.QuestCompleteAnnounceMessage(
        true,
        format,
        questId and JustLevel.QuestCompleteLink(questId) or nil
    )
    if not message then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            DEFAULT_CHAT_FRAME:AddMessage("JustLevel: the quest complete format is blank.")
        end
        return false
    end
    if not (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage) then
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage(message)
    local objectives = questId and JustLevel.QuestObjectiveList(questId) or nil
    local objective = type(objectives) == "table" and objectives[1] or "Killed 8 Defias Thugs"
    local objectiveMessage = JustLevelFilter.QuestObjectiveAnnounceMessage(
        true,
        saved.announceQuestObjectiveFormat,
        objective,
        questId and JustLevel.QuestCompleteLink(questId) or nil
    )
    if objectiveMessage then
        DEFAULT_CHAT_FRAME:AddMessage(objectiveMessage)
    elseif DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("JustLevel: the objective complete format is blank.")
    end
    return true
end

-- Print Message writes to the local chat frame. Party Chat still needs a party.
function JustLevel.SendQuestAnnounce(message)
    local saved = JustLevelDB
    if type(saved) ~= "table" or type(message) ~= "string" or message == "" then
        return false
    end
    local channel = JustLevelFilter.QuestCompleteAnnounceChannel(saved.announceQuestCompleteChannel)
    if channel == JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PRINT then
        if not (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage) then
            return false
        end
        DEFAULT_CHAT_FRAME:AddMessage(message)
        return true
    end
    -- Solo and raid skip Party chat.
    if not JustLevel.PlayerInPartyChat() then
        return false
    end
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if type(send) ~= "function" then
        return false
    end
    local ok = pcall(send, message, "PARTY")
    return ok and true or false
end

-- QUEST_TURNED_IN: send the Options format when that option is on.
function JustLevel.AnnounceQuestComplete(questId)
    local saved = JustLevelDB
    if type(saved) ~= "table" then
        return false
    end
    local message = JustLevelFilter.QuestCompleteAnnounceMessage(
        saved.announceQuestComplete and true or false,
        saved.announceQuestCompleteFormat,
        JustLevel.QuestCompleteLink(questId)
    )
    if not message then
        return false
    end
    return JustLevel.SendQuestAnnounce(message)
end

function JustLevel.QuestObjectiveReadableText(value)
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, value)
        if not allowed or not readable then
            return nil
        end
    end
    if type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function JustLevel.QuestObjectiveList(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return nil
    end
    if C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, questId)
        if ok and type(list) == "table" then
            return list
        end
    end
    return nil
end

function JustLevel.QuestObjectiveAnnounceState()
    local state = JustLevel._questObjectiveAnnounce
    if type(state) ~= "table" then
        state = {}
        JustLevel._questObjectiveAnnounce = state
    end
    return state
end

-- Drop a turned-in or abandoned quest so a later accept seeds again.
function JustLevel.ForgetQuestObjectiveAnnounce(questId)
    questId = tonumber(questId)
    if not questId or questId <= 0 then
        return
    end
    local state = JustLevel._questObjectiveAnnounce
    if type(state) == "table" then
        state[questId] = nil
    end
end

-- One objective became complete. Same toggle and channel as the turn-in line.
function JustLevel.AnnounceQuestObjective(questId, objective)
    local saved = JustLevelDB
    if type(saved) ~= "table" then
        return false
    end
    local text
    if type(objective) == "table" then
        text = JustLevel.QuestObjectiveReadableText(objective.text or objective.detail)
    else
        text = JustLevel.QuestObjectiveReadableText(objective)
    end
    local message = JustLevelFilter.QuestObjectiveAnnounceMessage(
        saved.announceQuestComplete and true or false,
        saved.announceQuestObjectiveFormat,
        text,
        JustLevel.QuestCompleteLink(questId)
    )
    if not message then
        return false
    end
    return JustLevel.SendQuestAnnounce(message)
end

-- Snapshot every logged quest. First sight records finished objectives.
-- A later flip from open to done announces that objective.
function JustLevel.WatchQuestObjectiveAnnounce()
    local saved = JustLevelDB
    if type(saved) ~= "table" then
        return 0
    end
    local state = JustLevel.QuestObjectiveAnnounceState()
    local seen = {}
    local announced = 0
    local ids = JustLevel.QuestCompleteLogIds()
    for i = 1, #ids do
        local questId = ids[i]
        seen[questId] = true
        local objectives = JustLevel.QuestObjectiveList(questId)
        if type(objectives) == "table" and #objectives > 0 then
            local previous = state[questId]
            local now, newly = JustLevelFilter.QuestObjectiveAnnounceScan(previous, objectives)
            state[questId] = now
            if previous then
                for n = 1, #newly do
                    if JustLevel.AnnounceQuestObjective(questId, newly[n]) then
                        announced = announced + 1
                    end
                end
            end
        end
    end
    for questId in pairs(state) do
        if not seen[questId] then
            state[questId] = nil
        end
    end
    return announced
end

-- Quest-log ids this dungeon guide owns. Other quests in the log stay out.
function JustLevel.DungeonShareLogIds(guideId)
    if type(guideId) ~= "string" or guideId == "" then
        guideId = JustLevelDB and JustLevelDB.guide
    end
    return JustLevelFilter.DungeonShareQuestIds(JustLevel.QuestCompleteLogIds(), function(questId)
        return JustLevelData and JustLevelData.DungeonOwnsQuest and JustLevelData.DungeonOwnsQuest(guideId, questId)
    end)
end

-- Readable share-result or unit name. Secret chat and unit names stay unread.
function JustLevel.DungeonShareReadableText(value)
    if JustLevelUI and type(JustLevelUI.ReadableUnitName) == "function" then
        return JustLevelUI.ReadableUnitName(value)
    end
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, value)
        if not allowed or not readable then
            return nil
        end
    end
    if type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function JustLevel.DungeonShareState()
    local state = JustLevel._dungeonShare
    if type(state) ~= "table" then
        state = { skip = {}, serial = 0 }
        JustLevel._dungeonShare = state
    end
    if type(state.skip) ~= "table" then
        state.skip = {}
    end
    return state
end

-- Other party members, keyed for the session skip list.
function JustLevel.DungeonSharePartyKeys()
    local keys = {}
    local seen = {}
    if type(UnitExists) ~= "function" or type(UnitName) ~= "function" then
        return keys
    end
    for i = 1, 4 do
        local unit = "party" .. i
        local existsOk, exists = pcall(UnitExists, unit)
        if existsOk and exists then
            local nameOk, name = pcall(UnitName, unit)
            local readable = nameOk and JustLevel.DungeonShareReadableText(name) or nil
            local key = JustLevelFilter.DungeonShareNameKey(readable)
            if key and not seen[key] then
                seen[key] = true
                keys[#keys + 1] = key
            end
        end
    end
    return keys
end

-- Other party members, matching the quest log's GetNumSubgroupMembers loop.
function JustLevel.DungeonSharePartyMemberCount()
    if type(GetNumSubgroupMembers) == "function" then
        local ok, count = pcall(GetNumSubgroupMembers)
        if ok and type(count) == "number" then
            return count
        end
    end
    if type(GetNumPartyMembers) == "function" then
        local ok, count = pcall(GetNumPartyMembers)
        if ok and type(count) == "number" then
            return count
        end
    end
    return nil
end

-- Same count the quest log prefixes as [N]: party1..partyN on this quest.
-- The local player is not included.
function JustLevel.DungeonSharePartyOnQuestCount(questId)
    questId = tonumber(questId)
    if not questId then
        return nil
    end
    if type(QuestUtils_GetNumPartyMembersOnQuest) == "function" then
        local ok, count = pcall(QuestUtils_GetNumPartyMembersOnQuest, questId)
        if ok and type(count) == "number" then
            return count
        end
    end
    local members = JustLevel.DungeonSharePartyMemberCount()
    if type(members) ~= "number" then
        return nil
    end
    if members < 1 then
        return 0
    end
    if not (C_QuestLog and type(C_QuestLog.IsUnitOnQuest) == "function") then
        return nil
    end
    local count = 0
    for i = 1, members do
        local ok, onQuest = pcall(C_QuestLog.IsUnitOnQuest, "party" .. i, questId)
        if ok and onQuest then
            count = count + 1
        end
    end
    return count
end

-- Skip sharing when the quest-log count equals the other party members.
function JustLevel.DungeonSharePartyAlreadyHas(questId)
    return JustLevelFilter.DungeonSharePartyAlreadyHas(
        JustLevel.DungeonSharePartyOnQuestCount(questId),
        JustLevel.DungeonSharePartyMemberCount()
    )
end

-- QuestLogPushQuest shares with the whole party, so a recorded skip for
-- anyone still grouped skips that quest on later Share clicks.
function JustLevel.DungeonShareQuestBlocked(questId)
    questId = tonumber(questId)
    if not questId then
        return false
    end
    local skipped = JustLevel.DungeonShareState().skip[questId]
    return JustLevelFilter.DungeonShareSkipQuest(JustLevel.DungeonSharePartyKeys(), skipped)
end

-- Remember a completed-quest or missing-prereq result for the quest just shared.
function JustLevel.NoteDungeonShareCannotTake(message, errorType)
    local state = JustLevel.DungeonShareState()
    local questId = tonumber(state.questId)
    if not questId then
        return false
    end
    local text = JustLevel.DungeonShareReadableText(message)
    if not text then
        return false
    end
    local errName
    if errorType ~= nil and type(GetGameMessageInfo) == "function" then
        local ok, name = pcall(GetGameMessageInfo, errorType)
        if ok then
            errName = JustLevel.DungeonShareReadableText(name) or (type(name) == "string" and name or nil)
        end
    end
    if errName and errName ~= "ERR_QUEST_PUSH_ALREADY_DONE_S" and errName ~= "ERR_QUEST_PUSH_PREREQUISITE_S" then
        return false
    end
    local player = JustLevelFilter.DungeonShareCannotTakeName(
        text,
        ERR_QUEST_PUSH_ALREADY_DONE_S,
        ERR_QUEST_PUSH_PREREQUISITE_S
    )
    local key = JustLevelFilter.DungeonShareNameKey(player)
    if not key then
        return false
    end
    local skipped = state.skip[questId]
    if type(skipped) ~= "table" then
        skipped = {}
        state.skip[questId] = skipped
    end
    skipped[key] = true
    return true
end

-- Local chat line for the dungeon quest that just went out. The player's
-- own chat frame shows it. Party, raid, and instance chat stay unused.
function JustLevel.PrintDungeonShare(questId)
    local link = JustLevel.QuestCompleteLink(questId)
    if type(link) ~= "string" or link == "" then
        return false
    end
    if not (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage) then
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage("Sharing " .. link)
    return true
end

-- Local chat line after a dungeon Share pass has gone through its queue.
-- Party, raid, and instance chat stay unused.
function JustLevel.PrintDungeonShareFinished()
    if not (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage) then
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage("JustLevel: finished sharing quests.")
    return true
end

-- Game quest share for each dungeon quest the player holds. Solo play
-- and a raid share nothing. Quest filters do not drop a held quest.
-- Forever Share is QuestUtil.ShareQuest, which looks up the quest-log
-- index and calls QuestLogPushQuest. That push is party-wide. Quests
-- go out one at a time, with a 2 second wait before the next quest.
-- After a quest is shared, a local chat line names that quest. The
-- line stays in this player's chat frame. When the pass finishes, a
-- local chat line says sharing finished. A held quest is skipped when
-- the quest-log party count already matches the other party members.
function JustLevel.ShareDungeonQuests(guideId)
    local function shareHeldQuest(questId)
        if QuestUtil and type(QuestUtil.ShareQuest) == "function" then
            if JustLevelUI and type(JustLevelUI.SecureCall) == "function" then
                return JustLevelUI.SecureCall(QuestUtil.ShareQuest, questId)
            end
            local ok = pcall(QuestUtil.ShareQuest, questId)
            return ok and true or false
        end
        local index
        if C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function" then
            local ok, value = pcall(C_QuestLog.GetLogIndexForQuestID, questId)
            if ok then
                index = tonumber(value)
            end
        end
        if type(index) ~= "number" or index < 1 or type(QuestLogPushQuest) ~= "function" then
            return false
        end
        if JustLevelUI and type(JustLevelUI.SecureCall) == "function" then
            return JustLevelUI.SecureCall(QuestLogPushQuest, index)
        end
        local ok = pcall(QuestLogPushQuest, index)
        return ok and true or false
    end

    if not JustLevel.PlayerInPartyChat() then
        return false
    end
    if type(guideId) ~= "string" or guideId == "" then
        if JustLevelUI and type(JustLevelUI.CurrentGuideId) == "function" then
            guideId = JustLevelUI.CurrentGuideId()
        end
        if type(guideId) ~= "string" or guideId == "" then
            guideId = JustLevelDB and JustLevelDB.guide
        end
    end
    local dungeon = JustLevelGuides and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)
    if not dungeon then
        return false
    end
    local state = JustLevel.DungeonShareState()
    if state.running then
        return false
    end
    local ids = JustLevel.DungeonShareLogIds(guideId)
    if #ids < 1 then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            DEFAULT_CHAT_FRAME:AddMessage("JustLevel: no " .. (dungeon.name or "dungeon") .. " quests in the quest log to share.")
        end
        return false
    end
    local queue = {}
    for i = 1, #ids do
        local questId = ids[i]
        local pushable = true
        if C_QuestLog and type(C_QuestLog.IsPushableQuest) == "function" then
            local ok, value = pcall(C_QuestLog.IsPushableQuest, questId)
            if ok then
                pushable = value and true or false
            end
        end
        if pushable and not JustLevel.DungeonShareQuestBlocked(questId)
            and not JustLevel.DungeonSharePartyAlreadyHas(questId) then
            queue[#queue + 1] = questId
        end
    end
    if #queue < 1 then
        return false
    end
    state.running = true
    state.serial = (tonumber(state.serial) or 0) + 1
    local serial = state.serial
    local function finishShare(current)
        current.running = false
        JustLevel.PrintDungeonShareFinished()
    end
    local function shareAt(index)
        local current = JustLevel.DungeonShareState()
        if current.serial ~= serial then
            return
        end
        if index > #queue then
            finishShare(current)
            return
        end
        if not JustLevel.PlayerInPartyChat() then
            current.running = false
            return
        end
        local questId = queue[index]
        if JustLevel.DungeonSharePartyAlreadyHas(questId) then
            if index >= #queue then
                finishShare(current)
                return
            end
            shareAt(index + 1)
            return
        end
        current.questId = questId
        if shareHeldQuest(questId) then
            JustLevel.PrintDungeonShare(questId)
        end
        if index >= #queue then
            finishShare(current)
            return
        end
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(2, function()
                shareAt(index + 1)
            end)
        else
            shareAt(index + 1)
        end
    end
    shareAt(1)
    return true
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_XP_UPDATE")
frame:RegisterEvent("PLAYER_LEVEL_UP")
frame:RegisterEvent("QUEST_ACCEPTED")
frame:RegisterEvent("QUEST_REMOVED")
frame:RegisterEvent("QUEST_TURNED_IN")
frame:RegisterEvent("QUEST_LOG_UPDATE")
frame:RegisterEvent("QUEST_WATCH_UPDATE")
-- Forever's quest map listens to these for objective progress; QUEST_LOG_UPDATE
-- alone can miss a kill that only bumps criteria / the unit quest log.
frame:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
frame:RegisterEvent("QUEST_LOG_CRITERIA_UPDATE")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("ZONE_CHANGED")
frame:RegisterEvent("SKILL_LINES_CHANGED")
frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("GOSSIP_SHOW")
frame:RegisterEvent("GOSSIP_CLOSED")
frame:RegisterEvent("QUEST_GREETING")
frame:RegisterEvent("QUEST_DETAIL")
frame:RegisterEvent("QUEST_ACCEPT_CONFIRM")
frame:RegisterEvent("QUEST_PROGRESS")
frame:RegisterEvent("QUEST_COMPLETE")
frame:RegisterEvent("QUEST_FINISHED")
frame:RegisterEvent("BAG_UPDATE")
frame:RegisterEvent("PLAYER_MONEY")
frame:RegisterEvent("TAXIMAP_OPENED")
frame:RegisterEvent("TAXIMAP_CLOSED")
frame:RegisterEvent("PLAYER_CONTROL_LOST")
frame:RegisterEvent("PLAYER_CONTROL_GAINED")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
-- Forever quest-share results arrive as UI error or info text, and some
-- clients also print the same line as a system message.
frame:RegisterEvent("UI_ERROR_MESSAGE")
frame:RegisterEvent("UI_INFO_MESSAGE")
frame:RegisterEvent("CHAT_MSG_SYSTEM")

local function learnFlights()
    if not (JustLevelFlights and JustLevelFlights.ObserveOpen) then
        return false
    end
    if not JustLevelFlights.ObserveOpen() then
        return false
    end
    flightsDirty = true
    -- Known roosts are already in the character cache. Clear the recommend
    -- step from the pane and warm views now; do not wait for TAXIMAP_CLOSED.
    if JustLevelData and JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    end
    patchFlightPane()
    return true
end

-- Arm the session against GetTaxiNodesForMap probes, then drop grab-FP rows
-- this character's taxi-open SavedVariables cache already knows. Runs before
-- the first Build so a prior ObserveOpen is enough without reopening a master.
local function hydrateKnownFlights()
    if not (JustLevelFlights and JustLevelFlights.HydrateKnown) then
        return false
    end
    local changed = JustLevelFlights.HydrateKnown()
    if not changed then
        -- Even a no-op hydrate still leaves Saved() ready for prune / Detours.
        if type(JustLevel.steps) == "table" then
            patchFlightPane()
        end
        return false
    end
    flightsDirty = true
    if JustLevelData and JustLevelData.DropBuiltGuides then
        JustLevelData.DropBuiltGuides()
    end
    patchFlightPane()
    return true
end

-- Player unit, watch, and criteria ticks only mark that the log may have
-- changed. They do not walk the quest log or repaint the pane. The next
-- QUEST_LOG_UPDATE does that work. QUEST_LOG_UPDATE alone can miss a kill,
-- so a marker still queues one next-frame catch-up.
function questLogTick.isMarker(event, unit)
    if event == "QUEST_WATCH_UPDATE" or event == "QUEST_LOG_CRITERIA_UPDATE" then
        return true
    end
    return event == "UNIT_QUEST_LOG_CHANGED" and unit == "player"
end

-- Forever can fire criteria / unit quest-log ticks a frame before
-- GetQuestObjectives publishes the new counts. Several events share one
-- follow-up. The follow-up only syncs counts; the score still waits on
-- QUEST_LOG_UPDATE.
function questLogTick.catchUp()
    questLogTick.catchUpArmed = false
    if JustLevel.SyncQuestProgress then
        JustLevel.SyncQuestProgress()
    end
    JustLevel.WatchQuestObjectiveAnnounce()
end

function questLogTick.scheduleCatchUp()
    if questLogTick.catchUpArmed then
        return
    end
    if not (C_Timer and C_Timer.After) then
        return
    end
    questLogTick.catchUpArmed = true
    C_Timer.After(0, questLogTick.catchUp)
end

-- One quest-log scan: paint changed counts, then score only when the log set
-- actually changed. Standing-still ticks with the same quests do not rescore.
function questLogTick.apply()
    -- Entering still drops the live path. Objective counts still update.
    -- A quest whose objectives were not published yet is filled in here,
    -- without waiting for the next full score.
    -- Paint the pane before quiet/signature gates. Finishing one objective
    -- (Wolves at Our Heels 11/12 → 12/12) changes LogSignature; Questie or
    -- a prior tick can mark the generation quiet and used to skip Sync,
    -- leaving the card stuck until a full score finished.
    -- The client also fires this while you stand still, and a score that
    -- reads the log can fire it again. The same quests do not start
    -- another score.
    noteInstancePause()
    if JustLevelTooltips and JustLevelTooltips.Invalidate then
        JustLevelTooltips.Invalidate()
    end
    JustLevel.SyncQuestProgress()
    JustLevel.WatchQuestObjectiveAnnounce()
    if JustLevel.AutoSharePartyQuests then
        JustLevel.AutoSharePartyQuests()
    end
    questLogTick.scheduleCatchUp()
    if logQuiet() then
        return
    end
    local signature = JustLevelData.LogSignature and JustLevelData.LogSignature()
    -- The same quests do not start another score.
    if signature and signature == logSignature then
        return
    end
    if signature then
        logSignature = signature
    end
    -- Quest Turn In is a live list of ready hand-ins. A log change that
    -- does not drop a finished row still has to rebuild that list.
    if JustLevelDB and JustLevelDB.guide == JustLevelGuides.TURNIN and not JustLevel.dungeonSwapped then
        patchQuestPane()
        scoreFarPending = true
        enqueueScore()
    elseif patchQuestPane() and not JustLevel.dungeonSwapped and not JustLevel.HubPaused() and not JustLevel.RoutingPaused() then
        scoreFarPending = true
        enqueueScore()
    end
end

frame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "UI_ERROR_MESSAGE" or event == "UI_INFO_MESSAGE" then
        if JustLevel.NoteDungeonShareCannotTake then
            JustLevel.NoteDungeonShareCannotTake(arg2, arg1)
        end
        return
    end
    if event == "CHAT_MSG_SYSTEM" then
        if JustLevel.NoteDungeonShareCannotTake then
            JustLevel.NoteDungeonShareCannotTake(arg1)
        end
        return
    end
    if event == "TAXIMAP_OPENED" then
        -- The node list is filled in this same event. Read now, and once more
        -- after the client finishes laying the map out. The suggested hop is
        -- marked the same way, once the pins exist. Newly learned paths leave
        -- the recommend-grab step on the first successful read.
        local function paintFlight()
            learnFlights()
            if JustLevelFlights and JustLevelFlights.PaintSuggestion then
                JustLevelFlights.PaintSuggestion(JustLevel and JustLevel.steps)
            end
        end
        paintFlight()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, paintFlight)
            C_Timer.After(0.2, paintFlight)
        end
        return
    end
    if event == "TAXIMAP_CLOSED" then
        if JustLevelFlights and JustLevelFlights.ClearSuggestion then
            JustLevelFlights.ClearSuggestion()
        end
        -- One more observe in case the last pin settled after OPENED. Then
        -- rebuild the scored route without the learned roosts.
        learnFlights()
        if flightsDirty then
            flightsDirty = false
            if JustLevelData and JustLevelData.DropBuiltGuides then
                JustLevelData.DropBuiltGuides()
            end
            routeKey = nil
            JustLevel.Refresh(true)
        end
        return
    end
    if event == "GOSSIP_SHOW" or event == "GOSSIP_CLOSED" or event == "QUEST_GREETING"
        or event == "QUEST_DETAIL" or event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE"
        or event == "QUEST_FINISHED" or event == "QUEST_ACCEPT_CONFIRM" then
        considerAutomationSoon(event)
        return
    end
    if event == "PLAYER_MONEY" then
        if JustLevelUI and JustLevelUI.RefreshVendorPrices then
            JustLevelUI.RefreshVendorPrices()
        end
        return
    end
    if event == "GROUP_ROSTER_UPDATE" then
        if JustLevelUI and JustLevelUI.SyncDungeonShare then
            JustLevelUI.SyncDungeonShare()
        end
        if JustLevel.AutoSharePartyQuests then
            JustLevel.AutoSharePartyQuests()
        end
        return
    end
    if event == "BAG_UPDATE" then
        if bagFlushArmed then
            return
        end
        bagFlushArmed = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0.2, flushHeldStarters)
        else
            flushHeldStarters()
        end
        return
    end
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            copyDefaults()
            JustLevel.PreferOwnQuestAutomation()
            -- JustLevelTrace loads after JustLevel (optional companion) and
            -- owns JustLevelTraceDB. Do not create that global here.
            if JustLevelDB and JustLevelDB.trace then
                JustLevel.EnsureTraceSession()
            end
            -- The saved guide is already the open one; re-selecting it must not rebuild.
            appliedGuide = JustLevelDB and JustLevelDB.guide or nil
            -- Character-keyed last-session views so a reload paints the prior
            -- list while the first Build runs. Invalid when version differs.
            restoreGuideViews()
            JustLevelUI.Init(JustLevelDB, {
                onGuide = setGuide,
                onSkip = function(step)
                    if not step or not (step.key or step.questId) then
                        return
                    end
                    local on = not JustLevelFilter.IsSkipped(step, JustLevel.skip)
                    local nextOf
                    if JustLevelData and JustLevelData.NextInChain then
                        nextOf = JustLevelData.NextInChain
                    end
                    JustLevelFilter.SetQuestSkipped(
                        JustLevel.skip,
                        step.questId,
                        step.key,
                        on,
                        nextOf,
                        JustLevel.steps
                    )
                    JustLevelGuides.Skipped.Note(JustLevel.skipNotes, step, on)
                    routeKey = nil
                    -- The score reads the whole quest list, so the pane would
                    -- sit still until that finished. Move this quest on the
                    -- list already showing. The score can still replace it.
                    if type(JustLevel.steps) == "table" then
                        pushLogRoute(JustLevelFilter.WithSkipped(JustLevel.steps, JustLevel.skip))
                    end
                    JustLevel.Refresh(true)
                end,
                onChanged = function()
                    routeKey = nil
                    JustLevel.Refresh(true)
                end,
                onSkippedRow = function(row)
                    JustLevel.ToggleSkippedRow(row)
                    routeKey = nil
                    if type(JustLevel.steps) == "table" then
                        pushLogRoute(JustLevelFilter.WithSkipped(JustLevel.steps, JustLevel.skip))
                    end
                    JustLevel.Refresh(true)
                end,
            })
            -- Paint the prior list now so /reload is not an empty pane before
            -- PLAYER_LOGIN. Fresh Build still replaces it when the scan finishes.
            JustLevel.WarmLoadGuide()
            if JustLevelEasyFind and JustLevelEasyFind.Register then
                JustLevelEasyFind.Register()
            end
        elseif arg1 == "Questie" or arg1 == "QuestieDB" or arg1 == "EasyFind" or arg1 == "EasyFind_GPS"
            or arg1 == "PathLab" or arg1 == "ShortestPathForever" or arg1 == "ZugZugGo"
            or arg1 == "WaypointUI" then
            if arg1 == "Questie" then
                JustLevel.PreferOwnQuestAutomation()
                if JustLevelTooltips and JustLevelTooltips.Invalidate then
                    JustLevelTooltips.Invalidate()
                end
            end
            hookQuestie()
            if JustLevelEasyFind and JustLevelEasyFind.Register then
                JustLevelEasyFind.Register()
            end
            -- EasyFind load can reveal the clear-waypoint option while Options is open.
            if JustLevelUI and JustLevelUI.SyncOptions then
                JustLevelUI.SyncOptions()
            end
            JustLevel.Refresh()
        elseif arg1 == "DialogueUI" then
            -- DialogueUI may load after JustLevel; re-hook OnShow for auto-grab.
            questAuto.hookDialogueUi(function()
                considerAutomation("QUEST_DETAIL")
            end)
        end
        return
    end
    if event == "PLAYER_LOGOUT" then
        -- Keep the character's warm-load cache; only drop the in-memory map.
        rememberGuide(JustLevel.steps, JustLevel.meta)
        persistGuideViews()
        forgetGuideViews()
        if type(JustLevelFilter.traceLive) == "table" then
            JustLevel.FlushTraceFile()
        end
        return
    end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        copyDefaults()
        JustLevel.WatchQuestObjectiveAnnounce()
        appliedGuide = JustLevelDB and JustLevelDB.guide or nil
        if event == "PLAYER_LOGIN" then
            JustLevel.PreferOwnQuestAutomation()
            if JustLevelHearth and JustLevelHearth.Watch then
                JustLevelHearth.Watch()
            end
            if JustLevel.WatchPartyQuestShare then
                JustLevel.WatchPartyQuestShare()
            end
            -- Character bind can land after ADDON_LOADED; restore again then.
            -- Prune from the taxi-open character cache before warm load / first
            -- Build so a known flight path is not painted as "get the flight path".
            if JustLevelFlights and JustLevelFlights.ForgetMapHydration then
                JustLevelFlights.ForgetMapHydration()
            end
            hydrateKnownFlights()
            restoreGuideViews()
            JustLevel.WarmLoadGuide()
            questAuto.hookDialogueUi(function()
                considerAutomation("QUEST_DETAIL")
            end)
        end
        hookQuestie()
        if JustLevelTooltips and JustLevelTooltips.Install then
            JustLevelTooltips.Install()
        end
        questAuto.hookDialogueUi(function()
            considerAutomation("QUEST_DETAIL")
        end)
        if JustLevelProfessions.Invalidate then
            JustLevelProfessions.Invalidate()
        end
        if JustLevelGuides.ForgetSpells then
            JustLevelGuides.ForgetSpells()
        end
        if JustLevelFlights and JustLevelFlights.ForgetFrequentFlier then
            JustLevelFlights.ForgetFrequentFlier()
        end
        -- Zoning into an instance keeps the list already on screen. A reload
        -- inside one still builds that list, without asking the pathing addon.
        local enteredInstance = noteInstancePause()
        local crossed = JustLevel.portalCrossed
        JustLevel.portalCrossed = nil
        local portal = crossed and event == "PLAYER_ENTERING_WORLD" and not arg1 and not arg2
            and JustLevel.CrossDungeonPortal(enteredInstance)
        if portal and enteredInstance then
            return
        end
        if enteredInstance and event == "PLAYER_ENTERING_WORLD" then
            -- The saved dungeon list can be short until the quest log is back.
            -- Rebuild it from the log the character still has. Pathing stays paused.
            if JustLevelDB and JustLevelGuides and JustLevelGuides.DungeonById
                and JustLevelGuides.DungeonById(JustLevelDB.guide) then
                invalidateGuideData()
                JustLevel.Refresh(true)
            end
            return
        end
        -- PEW without a prior LOGIN (or a zone change) still needs the
        -- taxi-open character cache armed before Refresh builds detours.
        if event == "PLAYER_ENTERING_WORLD" then
            hydrateKnownFlights()
        end
        if not portal then
            invalidateGuideData()
            if JustLevelFilter and JustLevelFilter.ResetPlayerSpot then
                JustLevelFilter.ResetPlayerSpot()
            end
            JustLevel.Refresh(enteredInstance)
        end
        if JustLevelUI and JustLevelUI.RefreshTurnInShade then
            JustLevelUI.RefreshTurnInShade()
        end
        if JustLevel.AutoSharePartyQuests then
            JustLevel.AutoSharePartyQuests()
        end
        if event == "PLAYER_ENTERING_WORLD" and C_Timer and C_Timer.After then
            -- Shortest Path resumes a kept journey two seconds after the
            -- loading screen. Send again after that, unless the arrow is
            -- already on this route or the player cleared it.
            C_Timer.After(3, function()
                if not JustLevelDB or not JustLevelDB.enabled
                    or JustLevel.RoutingPaused() or JustLevel.HubPaused() then
                    return
                end
                local id = selectedPath()
                if id == "easyfind" or id == "pathlab" or id == "zugzuggo" then
                    if JustLevelPath.Leading() then
                        return
                    end
                else
                    local api = pathApi()
                    if api and ownsRoute(api) then
                        return
                    end
                end
                local key = stopKey(namedStops(JustLevel.steps or {}))
                if key == clearedKey then
                    return
                end
                retryCount = 0
                routeKey = nil
                submitRoute(JustLevel.steps or {}, true)
            end)
        end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if JustLevelUI.PaneDragPending and JustLevelUI.PaneDragPending() then
            JustLevelUI.ApplyPaneDrag()
        end
        if JustLevelUI.TargetDragPending and JustLevelUI.TargetDragPending() then
            JustLevelUI.ApplyTargetDrag()
        end
        if JustLevelUI.PaneVisibilityPending() then
            JustLevelUI.ApplyPaneVisibility()
        end
        if JustLevelUI.SecurePending() then
            JustLevelUI.ApplySecure()
        end
        if JustLevelUI.OptionsPending() then
            JustLevelUI.OpenOptions()
        end
        if JustLevel.routePending then
            retryCount = 0
            routeKey = nil
            submitRoute(JustLevel.steps or {}, true)
        end
        if considerHeldStarter then
            considerHeldStarter()
        end
        if JustLevelUI.RefreshKillWindow then
            JustLevelUI.RefreshKillWindow()
        end
        if JustLevel.AutoSharePartyQuests then
            JustLevel.AutoSharePartyQuests()
        end
        return
    end
    if event == "NAME_PLATE_UNIT_ADDED" then
        noteNameplate(arg1)
        platesDirty = true
        return
    end
    if event == "NAME_PLATE_UNIT_REMOVED" then
        platesDirty = true
        return
    end
    if event == "PLAYER_TARGET_CHANGED" then
        JustLevelUI.RefreshTargetState()
        return
    end
    if event == "PLAYER_XP_UPDATE" or event == "PLAYER_LEVEL_UP" then
        if event == "PLAYER_LEVEL_UP" and JustLevel.DungeonGuideOpen()
            and JustLevelData and JustLevelData.NoteDungeonLevel then
            JustLevelData.NoteDungeonLevel(JustLevelDB.guide, arg1)
            local shown = JustLevel.steps
            if JustLevel.SwapDungeonStages() and JustLevel.steps == shown and JustLevelUI and JustLevelUI.Show then
                JustLevelUI.Show(JustLevel.steps, JustLevel.meta)
            end
        elseif event == "PLAYER_LEVEL_UP" then
            JustLevel.RelevelGuide(arg1)
        end
        if JustLevelUI and JustLevelUI.RefreshTurnInShade then
            JustLevelUI.RefreshTurnInShade()
        end
        return
    end
    if questLogTick.isMarker(event, arg1) then
        questLogTick.scheduleCatchUp()
        return
    end
    if event == "QUEST_LOG_UPDATE" then
        questLogTick.apply()
        return
    end
    -- Party, raid, and target ticks are not this character's quest log.
    -- A normal guide must not rebuild from them.
    if event == "UNIT_QUEST_LOG_CHANGED" then
        return
    end
    if event == "QUEST_REMOVED" then
        local inside = noteInstancePause()
        -- arg1 is the quest id. Prune even inside an instance so a hand-in
        -- does not sit on the pane until the next full scan.
        patchQuestPane(arg1)
        JustLevel.ForgetQuestObjectiveAnnounce(arg1)
        if inside or JustLevel.dungeonSwapped then
            return
        end
        enqueueScore()
        return
    end
    if event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" then
        local inside = noteInstancePause()
        -- The pane drops the hand-in (or shows new objectives) now. The route
        -- score waits out the hub handoff, then runs one slice at a time.
        -- QUEST_TURNED_IN passes the quest id so every guideView entry clears.
        JustLevel.dungeonAccepted = event == "QUEST_ACCEPTED" and (tonumber(arg2) or tonumber(arg1)) or nil
        patchQuestPane(event == "QUEST_TURNED_IN" and arg1 or nil)
        JustLevel.dungeonAccepted = nil
        if event == "QUEST_TURNED_IN" then
            JustLevel.AnnounceQuestComplete(arg1)
            JustLevel.ForgetQuestObjectiveAnnounce(arg1)
        elseif event == "QUEST_ACCEPTED" then
            JustLevel.WatchQuestObjectiveAnnounce()
            if JustLevel.AutoSharePartyQuests then
                JustLevel.AutoSharePartyQuests()
            end
        end
        if inside or JustLevel.dungeonSwapped then
            return
        end
        if event == "QUEST_ACCEPTED" then
            scoreFarPending = true
        end
        scoreQueued = true
        JustLevel.InvalidateLogData()
        pauseHubRouting(JustLevelFilter.HUB_PAUSE_SECONDS)
        return
    end
    if event == "PLAYER_CONTROL_LOST" then
        if not JustLevel.InFlight() and C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                JustLevel.InFlight()
            end)
        end
        return
    end
    if event == "PLAYER_CONTROL_GAINED" then
        -- UnitOnTaxi can still read true on the same frame the client gives
        -- control back. A short retry scores from the landing spot.
        if not resumeAfterFlight() and airborne and C_Timer and C_Timer.After then
            C_Timer.After(0, resumeAfterFlight)
            C_Timer.After(0.5, resumeAfterFlight)
        end
        return
    end
    if event == "ZONE_CHANGED" then
        -- Zoram Strand is a subzone of Ashenvale. Walking onto the strand
        -- changes the Lockpicking route without a new area load.
        if JustLevelDB and JustLevelDB.guide == "lockpicking" then
            if JustLevelData and JustLevelData.DropBuiltGuides then
                JustLevelData.DropBuiltGuides()
            else
                invalidateGuideData()
            end
            JustLevel.Refresh()
        end
        return
    end
    if event == "ZONE_CHANGED_NEW_AREA" then
        if noteInstancePause() then
            return
        end
        -- The zone change that comes with leaving an instance belongs to that crossing.
        if JustLevel.portalCrossed and ((GetTime and GetTime()) or 0) - JustLevel.portalCrossed < 30 then
            return
        end
        if JustLevel.portalAt and ((GetTime and GetTime()) or 0) - JustLevel.portalAt < 5
            and JustLevel.DungeonGuideOpen() then
            JustLevel.portalAt = nil
            return
        end
        if JustLevel.InFlight() then
            return
        end
        -- Hearthstones and zone portals leave the old score behind.
        lastRouteOrigin = nil
        lastRecalcAt = 0
        routeKey = nil
        if JustLevelFilter and JustLevelFilter.ResetPlayerSpot then
            JustLevelFilter.ResetPlayerSpot()
        end
    end
    if event == "SPELLS_CHANGED" then
        -- Rebuild the open chain only when its spell was gained or lost.
        -- The guide list still rereads, and those answers stay cached.
        local current = JustLevelDB and JustLevelGuides.ById(JustLevelDB.guide)
        local reward = current and current.reward
        local spellId = type(reward) == "table" and reward.kind == "spell" and reward.id or nil
        local wasKnown = spellId and JustLevelGuides.KnowsSpell and JustLevelGuides.KnowsSpell(spellId)
        if JustLevelGuides.ForgetSpells then
            JustLevelGuides.ForgetSpells()
        end
        local nowKnown = spellId and JustLevelGuides.KnowsSpell and JustLevelGuides.KnowsSpell(spellId)
        if spellId and wasKnown ~= nowKnown then
            if JustLevelData and JustLevelData.DropBuiltGuides then
                JustLevelData.DropBuiltGuides()
            end
            routeKey = nil
            JustLevel.Refresh(true)
        end
        if JustLevelFlights and JustLevelFlights.NoteFrequentFlier and JustLevelFlights.NoteFrequentFlier() then
            routeKey = nil
            JustLevel.Refresh(true)
        end
        if JustLevelUI.RefreshGuides then
            JustLevelUI.RefreshGuides()
        end
        return
    end
    if event == "TRAIT_CONFIG_UPDATED" then
        if JustLevelFlights and JustLevelFlights.NoteFrequentFlier and JustLevelFlights.NoteFrequentFlier() then
            routeKey = nil
            JustLevel.Refresh(true)
        end
        return
    end
    if event == "SKILL_LINES_CHANGED" then
        -- Expanding skill headers fires this while a profession scan is reading.
        if JustLevelProfessions.Scanning and JustLevelProfessions.Scanning() then
            return
        end
        if JustLevelProfessions.Invalidate then
            JustLevelProfessions.Invalidate()
        end
        -- Picking a lock or crafting while standing still does not move far
        -- enough to rescore. The relocate gate must not leave the skill bar
        -- and the open Lockpicking or profession guide on the old rank.
        if noteInstancePause() then
            return
        end
        if JustLevel.KeepGuideOnSkillChange() then
            return
        end
        if JustLevelData and JustLevelData.DropBuiltGuides then
            JustLevelData.DropBuiltGuides()
        else
            invalidateGuideData()
        end
        routeKey = nil
        JustLevel.Refresh(true)
        if JustLevel.PaintLockboxes then
            JustLevel.PaintLockboxes()
        end
        return
    end
    if noteInstancePause() then
        return
    end
    if JustLevel.RecalcBlocked() then
        scheduleRecalcResume()
        return
    end
    invalidateGuideData()
    JustLevel.Refresh()
end)

SLASH_JUSTLEVEL1 = "/jl"
SLASH_JUSTLEVEL2 = "/justlevel"
SlashCmdList.JUSTLEVEL = function(text)
    JustLevel.Slash(text)
end

JustLevelProfessions.Audit()
hookDebugLinks()
