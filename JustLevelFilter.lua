-- Pure leveling rules: level window, escort checks, XP-per-hour paths, and route order.
-- Travel times and quest facts are passed in. Map parent and kind are read from
-- C_Map when the client has it, so a cave stays in the zone around it.

JustLevelFilter = JustLevelFilter or {}

local KIND_LABELS = {
    pickup = "Pick up",
    turnin = "Turn in",
    kill = "Kill",
    talk = "Talk",
    item = "Collect",
    object = "Click",
    use = "Use",
    explore = "Explore",
    escort = "Escort",
    enter = "Enter",
    train = "Train",
    buy = "Buy",
    flight = "Flight",
    boat = "Boat",
    hearth = "Hearth",
}

function JustLevelFilter.InLevelWindow(questLevel, playerLevel, below, above)
    if type(questLevel) ~= "number" or type(playerLevel) ~= "number" then
        return false
    end
    below = tonumber(below) or 0
    above = tonumber(above) or 0
    if below < 0 then below = 0 end
    if above < 0 then above = 0 end
    return questLevel >= (playerLevel - below) and questLevel <= (playerLevel + above)
end

-- A negative level is an elite of that absolute level. Zero means the source
-- did not know. The quest log level is the last resort.
function JustLevelFilter.QuestLevel(level, requiredLevel, logLevel)
    local function positive(value)
        value = tonumber(value)
        if not value then
            return nil
        end
        if value < 0 then
            value = -value
        end
        if value <= 0 then
            return nil
        end
        return value
    end
    return positive(level) or positive(requiredLevel) or positive(logLevel)
end

-- The level window chooses pickups. A quest already in the log is a goal,
-- including when you are standing in its camp outside that window.
function JustLevelFilter.IncludeQuest(inLog, level, playerLevel, below, above)
    if inLog then
        return true
    end
    return JustLevelFilter.InLevelWindow(level, playerLevel, below, above)
end

-- "Kurzen Commando slain: 2/10", "Kill 8 Riverpaw Gnolls", and
-- "Slay 8 Riverpaw Gnolls" name the mob. Item lines such as
-- "Lean Wolf Flank: 0/8" do not.
function JustLevelFilter.KillTargetName(text)
    if type(text) ~= "string" then
        return nil
    end
    local name = text:match("^(.-)%s+slain%s*:")
    if not name then
        -- Forever can lead with the count: "0/1 Scarlet Commander Mograine slain".
        name = text:match("^%d+%s*/%s*%d+%s+(.-)%s+[Ss]lain%s*$")
    end
    if not name then
        name = text:match("^[Kk]ill%s+%d+%s+(.-)%s*$")
    end
    if not name then
        name = text:match("^[Ss]lay%s+%d+%s+(.-)%s*$")
    end
    if not name then
        name = text:match("^[Dd]efeat%s+%d+%s+(.-)%s*$")
    end
    if name then
        name = name:gsub("%.$", ""):gsub("^%s+", ""):gsub("%s+$", "")
    end
    if not name or name == "" then
        return nil
    end
    return name
end

-- Kill steps and collect-from-mob item steps farm named creatures in a camp.
function JustLevelFilter.IsMobCamp(kind)
    return kind == "kill" or kind == "item"
end

-- True when this quest still has a pickup on the route. Collecting or killing
-- for it before that stop would ask for objectives you do not have yet.
function JustLevelFilter.PendingPickup(steps, questId)
    if not questId then
        return false
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if step and not step.skipped and step.questId == questId and step.kind == "pickup" then
            return true
        end
    end
    return false
end

-- A pickup for another quest that shares this camp's npc ids still has to be
-- accepted before kills count on both quests.
function JustLevelFilter.PendingSharedMobPickup(steps, camp)
    if type(steps) ~= "table" or type(camp) ~= "table" then
        return false
    end
    local campNpcs = JustLevelFilter.MobNpcSet(camp)
    if not next(campNpcs) then
        return false
    end
    for i = 1, #steps do
        local step = steps[i]
        if step and not step.skipped and step.kind == "pickup" and not step.activateItem
            and not step.inLog then
            local id = tonumber(step.questId) or 0
            if id > 0 and id ~= tonumber(camp.questId)
                and JustLevelFilter.NpcSetsOverlap(campNpcs, JustLevelFilter.QuestMobNpcSet(steps, id)) then
                return true
            end
        end
    end
    return false
end

local function campPullBlocked(steps, camp)
    return JustLevelFilter.PendingPickup(steps, camp and camp.questId)
        or JustLevelFilter.PendingSharedMobPickup(steps, camp)
end

-- Npc ids on a kill or collect-from-mob step. Empty when the step is not a
-- camp or has no Questie targets yet.
function JustLevelFilter.MobNpcSet(step)
    local set = {}
    if not JustLevelFilter.IsMobCamp(step and step.kind) then
        return set
    end
    local targets = step.targets
    if type(targets) ~= "table" then
        return set
    end
    for i = 1, #targets do
        local npcId = tonumber(targets[i] and targets[i].npcId)
        if npcId and npcId > 0 then
            set[npcId] = true
        end
    end
    return set
end

-- Every kill/item npc id still on the route for this quest. Used to spot a
-- pickup whose objectives share mobs with a camp you are about to work.
-- Kill and collect-from-mob npc ids on a quest plan or a path slice.
function JustLevelFilter.QuestKillNpcSet(plan)
    local set = {}
    if type(plan) ~= "table" then
        return set
    end
    local objectives = plan.objectives
    if type(objectives) == "table" then
        for i = 1, #objectives do
            local targets = JustLevelFilter.MobNpcSet(objectives[i])
            for npcId in pairs(targets) do
                set[npcId] = true
            end
        end
    end
    if type(plan.start) == "table" then
        -- Pickup-only stubs have no objectives yet.
    end
    return set
end

function JustLevelFilter.QuestMobNpcSet(steps, questId)
    local set = {}
    questId = tonumber(questId)
    if not questId then
        return set
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if step and not step.skipped and tonumber(step.questId) == questId then
            local targets = JustLevelFilter.MobNpcSet(step)
            for npcId in pairs(targets) do
                set[npcId] = true
            end
            if step.kind == "pickup" and type(step.sharedMobNpcIds) == "table" then
                for npcId in pairs(step.sharedMobNpcIds) do
                    set[npcId] = true
                end
            end
        end
    end
    return set
end

function JustLevelFilter.NpcSetsOverlap(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    for npcId in pairs(a) do
        if b[npcId] then
            return true
        end
    end
    return false
end

-- When the next kill/collect camp shares mobs with another available pickup,
-- gather that pickup first so kills count on both quests (Barrens: Consumed
-- by Hatred + Tribes at War). Quest-item starters stay in front. Skipped rows
-- and filters are left alone — filters only gate auto-grab.
function JustLevelFilter.PreferSharedMobPickups(steps)
    if type(steps) ~= "table" then
        return steps or {}
    end
    local i = 1
    while i <= #steps do
        local camp = steps[i]
        if camp and not camp.skipped and JustLevelFilter.IsMobCamp(camp.kind) then
            local campNpcs = JustLevelFilter.MobNpcSet(camp)
            if next(campNpcs) then
                local pullAt = {}
                for j = i + 1, #steps do
                    local step = steps[j]
                    if step and not step.skipped and step.kind == "pickup"
                        and not step.activateItem
                        and tonumber(step.questId)
                        and tonumber(step.questId) ~= tonumber(camp.questId) then
                        local other = JustLevelFilter.QuestMobNpcSet(steps, step.questId)
                        if JustLevelFilter.NpcSetsOverlap(campNpcs, other) then
                            pullAt[#pullAt + 1] = j
                        end
                    end
                end
                if #pullAt > 0 then
                    local moved = {}
                    for p = #pullAt, 1, -1 do
                        table.insert(moved, 1, table.remove(steps, pullAt[p]))
                    end
                    for p = 1, #moved do
                        table.insert(steps, i + p - 1, moved[p])
                    end
                    i = i + #moved
                end
            end
        end
        i = i + 1
    end
    return steps
end

-- The kill or collect camp you are already among becomes the current step,
-- so its target row shows. A skipped quest stays where it was put, at the
-- bottom of the list. A camp for a quest you have not picked up yet stays
-- behind its pickup.
function JustLevelFilter.PreferKillArea(steps, inArea)
    if type(steps) ~= "table" or type(inArea) ~= "function" then
        return steps or {}
    end
    local first = steps[1]
    -- A quest item in the bags starts its quest where you stand. Leave it in
    -- front of a camp so the Items row stays up until the quest is accepted.
    if first and not first.skipped and first.activateItem then
        return steps
    end
    if first and not first.skipped and JustLevelFilter.IsMobCamp(first.kind) and inArea(first)
        and not campPullBlocked(steps, first) then
        return steps
    end
    for i = 1, #steps do
        local step = steps[i]
        if step and not step.skipped and JustLevelFilter.IsMobCamp(step.kind) and inArea(step)
            and not campPullBlocked(steps, step) then
            if i ~= 1 then
                table.remove(steps, i)
                table.insert(steps, 1, step)
            end
            return steps
        end
    end
    return steps
end

-- An unlearned flight master you are already standing on is the current step.
-- PreferKillArea can pull a collect that sits inside the 150-yard camp: at
-- Shadowprey, Catch of the Day is about 40 yards from Thalon, so the fish
-- lead even while the flight row already reads 0 yd. Relocation also waits
-- 100 yards, so the pane tick has to put that flight back in front.
function JustLevelFilter.PreferAtFeetFlight(steps, atFeet)
    if type(steps) ~= "table" or type(atFeet) ~= "function" then
        return steps or {}
    end
    local first = steps[1]
    if first and not first.skipped and first.activateItem then
        return steps
    end
    if first and not first.skipped and first.kind == "flight" and not first.ride and atFeet(first) then
        return steps
    end
    for i = 2, #steps do
        local step = steps[i]
        if step and not step.skipped and step.kind == "flight" and not step.ride and atFeet(step) then
            table.remove(steps, i)
            table.insert(steps, 1, step)
            return steps
        end
    end
    return steps
end

function JustLevelFilter.FormatRange(yards)
    yards = tonumber(yards)
    if not yards or yards < 0 then
        return nil
    end
    if yards >= 1000 then
        return string.format("%.1fk yd", yards / 1000)
    end
    return string.format("%d yd", math.floor(yards + 0.5))
end

-- Off-map World/Yards reads per ClosestPlace call. A keep nested under a zone
-- can still hand ClosestPlace a long outdoor list; capping keeps one giver
-- placement near the frame budget when map-fraction scoring does not apply.
-- Otter 1.0.42 still spent ~13 ms under "reading the quest log" with only
-- giverStep×2 / ClosestPlace×1 after Invalidate cleared Travel's world cache;
-- two cold Yards reads are enough to rank an off-map turn-in for the scan.
JustLevelFilter.CLOSEST_YARDS_CAP = 2
-- Same-map / fallback candidates scored per ClosestPlace resume after the
-- one-call slice cap yields. Copper 1.0.68 still spent 17.2 ms under
-- "reading the quest log" with only ClosestPlace×1: choosePlace had already
-- paid IsDungeonZone across a cached world list, then ClosestPlace noted and
-- finished the pool in one resume once ResetSliceLoad cleared the cap.
-- Flint 1.0.71 still hit 17.7 ms with ClosestPlace×1 on WANTED: Baron
-- Longshore after #256; keep batches small so a long same-map pool cannot
-- own the frame after ResetSliceLoad.
-- Bramble 1.1.18 Hungry! Trace still finished ClosestPlace×1 at 7–25 ms with
-- batches of 8; JA-167 cut to 4. Dustwallow placeCap left ClosestPlace after
-- rawSpawns. Desolace Karnitol Trace (1.1.28) then showed ClosestPlace×1 at
-- 4–18 ms under placing pickups with batches of 2 — one candidate per resume.
JustLevelFilter.CLOSEST_CANDIDATES_CAP = 1

-- The spawn closest to the character. World yards win, including a spawn on
-- another map. A pin the client cannot place falls back to this map, then to
-- list order. The first off-map spawn is not closer just because it is first.
-- `onStep` runs before the scan, after noting this call, before each candidate,
-- and after each Yards read so a slice already on the budget can yield before
-- another World read. Same-map pins use map fractions so a dense spawn list
-- does not call GetWorldPosFromMapPos once per row. Off-map reads stop after
-- CLOSEST_YARDS_CAP. Only measured candidates spend the candidate cap; keep
-- checking time on fallback rows in case a later same-map pin can still win.
function JustLevelFilter.ClosestPlace(list, origin, onStep)
    if type(list) ~= "table" then
        return nil
    end
    if type(onStep) == "function" then
        onStep()
    end
    JustLevelFilter.NoteTickWork("closest", 1)
    -- Same pattern as giverStep: note, then tick so SLICE_CLOSEST_CAP yields
    -- before measuring when this resume already spent the slice on placement.
    if type(onStep) == "function" then
        onStep()
    end
    origin = type(origin) == "table" and origin or {}
    local best, bestScore
    local yardsLeft = JustLevelFilter.CLOSEST_YARDS_CAP
    if type(yardsLeft) ~= "number" or yardsLeft < 0 then
        yardsLeft = 2
    end
    local candLeft = JustLevelFilter.CLOSEST_CANDIDATES_CAP
    if type(candLeft) ~= "number" or candLeft < 1 then
        candLeft = 4
    end
    for i = 1, #list do
        if type(onStep) == "function" then
            onStep()
        end
        local place = list[i]
        if type(place) == "table" then
            local score
            if origin.map and place.map == origin.map
                and type(origin.x) == "number" and type(place.x) == "number" then
                local dx = place.x - origin.x
                local dy = (place.y or 0) - (origin.y or 0)
                score = math.sqrt(dx * dx + dy * dy) * 10000
                candLeft = candLeft - 1
            elseif yardsLeft > 0 and JustLevelTravel and type(JustLevelTravel.Yards) == "function" then
                yardsLeft = yardsLeft - 1
                candLeft = candLeft - 1
                JustLevelFilter.NoteTickWork("yards", 1)
                local yards = JustLevelTravel.Yards(origin, place)
                if type(onStep) == "function" then
                    onStep()
                end
                if type(yards) == "number" then
                    score = yards
                end
            end
            if not score then
                score = 1000000 + i
            end
            if not best or score < bestScore then
                best, bestScore = place, score
            end
            if candLeft <= 0 then
                -- Re-note so SliceLoadOver trips after ResetSliceLoad cleared the
                -- opening closest×1 yield; the next onStep ends this resume.
                JustLevelFilter.NoteTickWork("closest", 1)
                if type(onStep) == "function" then
                    onStep()
                end
                candLeft = JustLevelFilter.CLOSEST_CANDIDATES_CAP
                if type(candLeft) ~= "number" or candLeft < 1 then
                    candLeft = 4
                end
            end
        end
    end
    return best
end

-- Same-map distance, or nil when the step has no spot on this map.
function JustLevelFilter.LogDistance(origin, step)
    if type(origin) ~= "table" or type(step) ~= "table" then
        return nil
    end
    if type(step.x) ~= "number" or type(origin.x) ~= "number" or not step.map or step.map ~= origin.map then
        return nil
    end
    local dx = origin.x - step.x
    local dy = (origin.y or 0) - (step.y or 0)
    return math.sqrt(dx * dx + dy * dy)
end

-- Turn-ins first, then the other goals, nearest on this map before the rest.
function JustLevelFilter.OrderLog(steps, origin)
    local list = {}
    for i = 1, #(steps or {}) do
        list[i] = steps[i]
    end
    table.sort(list, function(a, b)
        local aTurn = (a.kind == "turnin") and 0 or 1
        local bTurn = (b.kind == "turnin") and 0 or 1
        if aTurn ~= bTurn then
            return aTurn < bTurn
        end
        local da = JustLevelFilter.LogDistance(origin, a)
        local db = JustLevelFilter.LogDistance(origin, b)
        if da and db and da ~= db then
            return da < db
        end
        if da and not db then
            return true
        end
        if db and not da then
            return false
        end
        return (tonumber(a.questId) or 0) < (tonumber(b.questId) or 0)
    end)
    return list
end

-- True when this step, or its whole quest, sits in the skip set.
function JustLevelFilter.IsSkipped(step, skip)
    if type(step) ~= "table" or type(skip) ~= "table" then
        return false
    end
    if step.key and skip[step.key] then
        return true
    end
    local id = tonumber(step.questId)
    if id and id > 0 and (skip[id] or skip[tostring(id)]) then
        return true
    end
    return false
end

-- Quest ids that depend on this one: nextQuestInChain, then any afterQuest links.
function JustLevelFilter.DependentQuestIds(questId, nextOf, plans)
    local out = {}
    local seen = {}
    questId = tonumber(questId) or 0
    if questId <= 0 then
        return out
    end
    local function remember(id)
        id = tonumber(id) or 0
        if id <= 0 or id == questId or seen[id] then
            return
        end
        seen[id] = true
        out[#out + 1] = id
    end
    if type(nextOf) == "function" then
        local id = questId
        local guard = 32
        while guard > 0 do
            guard = guard - 1
            local nxt = tonumber(nextOf(id)) or 0
            if nxt <= 0 or seen[nxt] or nxt == questId then
                break
            end
            remember(nxt)
            id = nxt
        end
    end
    if type(plans) == "table" then
        for i = 1, #plans do
            local plan = plans[i]
            if type(plan) == "table" then
                local need = tonumber(plan.afterQuest) or 0
                if need == questId then
                    remember(plan.questId)
                end
            end
        end
    end
    return out
end

-- Mark or clear a quest skip, and the chain steps that depend on it.
function JustLevelFilter.SetQuestSkipped(skip, questId, stepKey, on, nextOf, plans)
    if type(skip) ~= "table" then
        return skip
    end
    local id = tonumber(questId) or 0
    local dependents = JustLevelFilter.DependentQuestIds(id, nextOf, plans)
    local function write(key, value)
        if key == nil then
            return
        end
        if value then
            skip[key] = true
        else
            skip[key] = nil
        end
    end
    if id > 0 then
        write(id, on)
    end
    if type(stepKey) == "string" and stepKey ~= "" then
        write(stepKey, on)
    end
    for i = 1, #dependents do
        write(dependents[i], on)
    end
    return skip
end

-- The saved skip set for one character. Quest ids and step keys stay.
-- Anything else is dropped so a bad saved value cannot match a quest.
function JustLevelFilter.NormalizeSkip(skip)
    if type(skip) ~= "table" then
        return {}
    end
    local drop = {}
    for key, on in pairs(skip) do
        local keep = false
        if on then
            if type(key) == "number" and key > 0 and key == math.floor(key) then
                keep = true
            elseif type(key) == "string" and key ~= "" then
                keep = true
            end
        end
        if keep then
            if skip[key] ~= true then
                skip[key] = true
            end
        else
            drop[#drop + 1] = key
        end
    end
    for i = 1, #drop do
        skip[drop[i]] = nil
    end
    return skip
end

-- Skipped steps stay on the list, after the ones still to do, with skipped set.
function JustLevelFilter.WithSkipped(steps, skip)
    local active, held = {}, {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if JustLevelFilter.IsSkipped(step, skip) then
            step.skipped = true
            held[#held + 1] = step
        else
            if type(step) == "table" then
                step.skipped = nil
            end
            active[#active + 1] = step
        end
    end
    for i = 1, #held do
        active[#active + 1] = held[i]
    end
    return active
end

-- The zone the player is standing in. A cave matches that zone. A dungeon
-- does not borrow the zone outside its door, and the continent is not a zone.
-- typeOf returns "zone", "dungeon", "micro", "continent", or nil.
function JustLevelFilter.SameZone(stepMap, playerMap, parentOf, typeOf)
    stepMap = tonumber(stepMap)
    playerMap = tonumber(playerMap)
    if not stepMap or not playerMap or stepMap <= 0 or playerMap <= 0 then
        return false
    end
    if stepMap == playerMap then
        return true
    end
    if type(parentOf) ~= "function" then
        return false
    end
    local function parent(id)
        local above = tonumber(parentOf(id))
        if not above or above <= 0 or above == id then
            return nil
        end
        return above
    end
    local function kindOf(id)
        if type(typeOf) ~= "function" then
            return nil
        end
        return typeOf(id)
    end
    local function countsAsZone(id)
        local kind = kindOf(id)
        if kind == nil then
            return true
        end
        return kind == "zone" or kind == "dungeon"
    end
    local stepParent = parent(stepMap)
    local playerParent = parent(playerMap)
    if stepParent == playerMap and countsAsZone(playerMap) then
        local stepKind = kindOf(stepMap)
        if stepKind ~= "dungeon" then
            return true
        end
    end
    if playerParent == stepMap and countsAsZone(stepMap) then
        if kindOf(playerMap) ~= "dungeon" then
            return true
        end
    end
    if stepParent and playerParent and stepParent == playerParent and countsAsZone(stepParent) then
        -- No type: that shared parent is as likely a continent as a zone.
        if type(typeOf) ~= "function" then
            return false
        end
        local stepKind = kindOf(stepMap)
        local playerKind = kindOf(playerMap)
        if stepKind == "dungeon" or playerKind == "dungeon" then
            return false
        end
        return true
    end
    return false
end

-- Run speed used when a yard penalty is added to a route scored in seconds.
JustLevelFilter.RUN_YARDS_PER_SECOND = 7
-- Extra yards charged each time a step leaves one zone for another.
-- 0 adds nothing. The slider and /jl tax share this range and step.
JustLevelFilter.CONTEXT_SWITCH_MAX = 3000
JustLevelFilter.CONTEXT_SWITCH_STEP = 50

-- Quest accept and turn-in delays, in milliseconds. Options, SavedVariables,
-- and the automation timers share this range.
JustLevelFilter.QUEST_DELAY_MAX_MS = 5000

function JustLevelFilter.ClampQuestDelayMs(value, fallback)
    value = tonumber(value)
    if not value then
        value = tonumber(fallback) or 0
    end
    value = math.floor(value + 0.5)
    if value < 0 then
        value = 0
    elseif value > JustLevelFilter.QUEST_DELAY_MAX_MS then
        value = JustLevelFilter.QUEST_DELAY_MAX_MS
    end
    return value
end

function JustLevelFilter.ClampContextSwitch(value)
    local step = JustLevelFilter.CONTEXT_SWITCH_STEP
    local maxYards = JustLevelFilter.CONTEXT_SWITCH_MAX
    value = tonumber(value) or 0
    if step > 1 then
        value = math.floor((value / step) + 0.5) * step
    else
        value = math.floor(value + 0.5)
    end
    if value < 0 then
        value = 0
    elseif value > maxYards then
        value = maxYards
    end
    return value
end

function JustLevelFilter.MapInfo(mapId, onColdRead)
    mapId = tonumber(mapId)
    if not mapId or mapId <= 0 or not (C_Map and C_Map.GetMapInfo) then
        return nil
    end
    -- Session memo: choosePlace / MapLine used to pcall GetMapInfo once per
    -- far pin on a cached world list (Flint 1.0.71 ClosestPlace×1 at 17.7 ms).
    local memo = JustLevelFilter.mapInfoMemo
    if not memo then
        memo = {}
        JustLevelFilter.mapInfoMemo = memo
    end
    local cached = memo[mapId]
    if cached ~= nil then
        if cached == false then
            return nil
        end
        return cached
    end
    local ok, info = pcall(C_Map.GetMapInfo, mapId)
    memo[mapId] = ok and type(info) == "table" and info or false
    if type(onColdRead) == "function" then
        onColdRead()
    end
    return memo[mapId] or nil
end

function JustLevelFilter.MapParent(mapId, onColdRead)
    local info = JustLevelFilter.MapInfo(mapId, onColdRead)
    if not info then
        return nil
    end
    return info.parentMapID or info.parentMapId
end

-- Maps from this pin up through its zone or dungeon. Continents stay out so a
-- keep nested under Tirisfal still prefers Tirisfal pins, not every Eastern
-- Kingdoms spawn. `into` is reused when the caller already has a set.
function JustLevelFilter.MapLine(mapId, into)
    into = type(into) == "table" and into or {}
    local id = tonumber(mapId)
    if not id or id <= 0 then
        return into
    end
    for _ = 1, 8 do
        if into[id] then
            break
        end
        local kind = JustLevelFilter.MapKind(id)
        if kind == "continent" then
            break
        end
        into[id] = true
        if kind == "zone" or kind == "dungeon" then
            break
        end
        local parent = tonumber(JustLevelFilter.MapParent(id))
        if not parent or parent <= 0 or parent == id then
            break
        end
        id = parent
    end
    return into
end

-- The zone or dungeon map that owns this pin. A cave reports its parent zone.
-- A map with no kind stays itself so a name can still be read.
function JustLevelFilter.ZoneMap(mapId)
    mapId = tonumber(mapId)
    if not mapId or mapId <= 0 then
        return nil
    end
    local id = mapId
    for _ = 1, 8 do
        local kind = JustLevelFilter.MapKind(id)
        if kind == "zone" or kind == "dungeon" then
            return id
        end
        if kind == "continent" then
            return mapId
        end
        local parent = tonumber(JustLevelFilter.MapParent(id))
        if not parent or parent <= 0 or parent == id then
            return mapId
        end
        id = parent
    end
    return mapId
end

function JustLevelFilter.MapKind(mapId)
    local info = JustLevelFilter.MapInfo(mapId)
    if not info then
        return nil
    end
    local kind = info.mapType
    if kind == 2 or kind == "Continent" then
        return "continent"
    end
    if kind == 3 or kind == "Zone" then
        return "zone"
    end
    if kind == 4 or kind == "Dungeon" then
        return "dungeon"
    end
    if kind == 5 or kind == "Micro" then
        return "micro"
    end
    if kind == 6 or kind == "Orphan" then
        return "orphan"
    end
    return nil
end

-- True when the step is outside the zone `from` is in. A cave matches that
-- zone. A missing map is not a change, so an unknown pin is not taxed.
function JustLevelFilter.LeavesZone(from, to, parentOf, typeOf)
    if type(from) ~= "table" or type(to) ~= "table" then
        return false
    end
    local fromMap = tonumber(from.map)
    local toMap = tonumber(to.map)
    if not fromMap or not toMap or fromMap <= 0 or toMap <= 0 then
        return false
    end
    if type(parentOf) ~= "function" then
        parentOf = JustLevelFilter.MapParent
    end
    if type(typeOf) ~= "function" then
        typeOf = JustLevelFilter.MapKind
    end
    return not JustLevelFilter.SameZone(toMap, fromMap, parentOf, typeOf)
end

local function contextYards(yards)
    if type(yards) == "function" then
        yards = yards()
    end
    return JustLevelFilter.ClampContextSwitch(yards)
end

-- Yards added to a hop that leaves the zone. `yards` is the setting, or a
-- function that returns it. Same-zone hops, including caves, add 0.
function JustLevelFilter.ContextSwitchYards(from, to, yards, parentOf, typeOf)
    yards = contextYards(yards)
    if yards <= 0 or not JustLevelFilter.LeavesZone(from, to, parentOf, typeOf) then
        return 0
    end
    return yards
end

-- The same tax, in seconds, so it adds to a path scored by travel time.
function JustLevelFilter.ContextSwitchSeconds(from, to, yards, parentOf, typeOf)
    local extra = JustLevelFilter.ContextSwitchYards(from, to, yards, parentOf, typeOf)
    if extra <= 0 then
        return 0
    end
    return extra / JustLevelFilter.RUN_YARDS_PER_SECOND
end

-- Wrap a travel function that returns seconds. Each zone change adds the tax.
function JustLevelFilter.TaxedSeconds(travel, yards, parentOf, typeOf)
    return function(from, to)
        local hop
        if type(travel) == "function" then
            hop = travel(from, to)
        end
        if type(hop) ~= "number" or hop < 0 then
            hop = 2400
        end
        return hop + JustLevelFilter.ContextSwitchSeconds(from, to, yards, parentOf, typeOf)
    end
end

-- Wrap a travel function that returns yards. Dungeon lists score in yards.
function JustLevelFilter.TaxedYards(travel, yards, parentOf, typeOf)
    return function(from, to)
        local hop
        if type(travel) == "function" then
            hop = travel(from, to)
        end
        if type(hop) ~= "number" or hop < 0 then
            hop = 0
        end
        return hop + JustLevelFilter.ContextSwitchYards(from, to, yards, parentOf, typeOf)
    end
end

-- How many places to hand the pathing addon. nil keeps the usual eight.
-- A dungeon list is already ordered. A context switch tax picked the quest
-- log's first step over a nearer pin in another zone. Shortest Path Forever
-- reorders a longer list toward that nearer pin, and the arrow follows it.
-- Send the current step so the arrow stays on the quest log.
function JustLevelFilter.GuidedStopLimit(taxYards, pinned)
    if pinned then
        return 1
    end
    if contextYards(taxYards) > 0 then
        return 1
    end
    return nil
end

-- Leveling keeps skipped quests from other zones off the pane. Every other
-- guide lists work that is often outside the zone the player is standing in,
-- so those skips stay on the same bottom Unskip list.
function JustLevelFilter.SkipPanelAnyZone(guide)
    return type(guide) == "string" and guide ~= "" and guide ~= "dynamic"
end

-- One row per manually skipped quest, in list order. Leveling keeps only the
-- skips whose work is in this zone. Other guides pass anyZone so a skip from
-- another zone still gets an Unskip row. Those steps leave the main list.
-- A skipped step with no map at all stays on the list so it can still be
-- restored. hidden is keyed by the step table.
function JustLevelFilter.SplitSkipped(steps, playerMap, parentOf, typeOf, anyZone)
    local panel, hidden = {}, {}
    local inZone, hasMap = {}, {}
    local function token(step, index)
        local id = tonumber(step.questId) or 0
        if id > 0 then
            return "q" .. id
        end
        if type(step.key) == "string" and step.key ~= "" then
            return "k" .. step.key
        end
        return "i" .. index
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and step.skipped then
            local key = token(step, i)
            local map = tonumber(step.map)
            if map and map > 0 then
                hasMap[key] = true
                if not inZone[key] and (anyZone or JustLevelFilter.SameZone(map, playerMap, parentOf, typeOf)) then
                    inZone[key] = step
                end
            end
        end
    end
    local emitted = {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and step.skipped then
            local key = token(step, i)
            if inZone[key] then
                hidden[step] = true
                if not emitted[key] then
                    emitted[key] = true
                    panel[#panel + 1] = inZone[key]
                end
            elseif hasMap[key] then
                hidden[step] = true
            end
        end
    end
    return panel, hidden
end

-- The pane opens at a third of the screen, and never smaller than a short list.
function JustLevelFilter.DefaultPaneSize(screenW, screenH)
    screenW = tonumber(screenW) or 0
    screenH = tonumber(screenH) or 0
    local w = math.floor(screenW / 3)
    local h = math.floor(screenH / 3)
    if w < 240 then
        w = 240
    end
    if h < 160 then
        h = 160
    end
    if screenW > 0 and w > screenW then
        w = math.floor(screenW)
    end
    if screenH > 0 and h > screenH then
        h = math.floor(screenH)
    end
    return w, h
end

function JustLevelFilter.ClampPaneSize(width, height, screenW, screenH)
    local dw, dh = JustLevelFilter.DefaultPaneSize(screenW, screenH)
    local w = tonumber(width)
    local h = tonumber(height)
    if not w or w <= 0 then
        w = dw
    end
    if not h or h <= 0 then
        h = dh
    end
    local maxW = tonumber(screenW) or w
    local maxH = tonumber(screenH) or h
    if maxW < 240 then
        maxW = 240
    end
    if maxH < 160 then
        maxH = 160
    end
    if w < 240 then
        w = 240
    end
    if h < 160 then
        h = 160
    end
    if w > maxW then
        w = maxW
    end
    if h > maxH then
        h = maxH
    end
    return math.floor(w + 0.5), math.floor(h + 0.5)
end

-- Bit 8 is the sharable quest flag. Unknown flags stay unknown.
function JustLevelFilter.QuestSharable(flags)
    flags = tonumber(flags)
    if not flags or flags < 0 then
        return nil
    end
    return math.floor(flags / 8) % 2 == 1
end

-- Dungeon-guide Share sits on the quest pane only while a dungeon guide is
-- open and the player is in a party. Solo play and a raid hide it.
function JustLevelFilter.DungeonShareShown(isDungeon, inParty)
    return isDungeon == true and inParty == true
end

-- Keep quest-log order. `owns(questId)` is the dungeon guide's own claim,
-- not a quest filter. Filters only block auto-grab.
function JustLevelFilter.DungeonShareQuestIds(logIds, owns)
    local ids = {}
    local seen = {}
    if type(logIds) ~= "table" or type(owns) ~= "function" then
        return ids
    end
    for i = 1, #logIds do
        local questId = tonumber(logIds[i])
        if questId and questId > 0 and not seen[questId] and owns(questId) then
            seen[questId] = true
            ids[#ids + 1] = questId
        end
    end
    return ids
end

-- Party and share-result names compare without realm or letter case.
function JustLevelFilter.DungeonShareNameKey(name)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    local short = name:match("^([^%-]+)") or name
    if short == "" then
        return nil
    end
    return string.lower(short)
end

-- Pull the player name out of a "%s …" share-result format.
function JustLevelFilter.DungeonShareNameFromFormat(message, fmt)
    if type(message) ~= "string" or message == "" or type(fmt) ~= "string" or fmt == "" then
        return nil
    end
    local at = fmt:find("%s", 1, true)
    if not at then
        return nil
    end
    local prefix = fmt:sub(1, at - 1)
    local suffix = fmt:sub(at + 2)
    if prefix ~= "" and message:sub(1, #prefix) ~= prefix then
        return nil
    end
    if suffix ~= "" then
        if #message < #prefix + #suffix or message:sub(-#suffix) ~= suffix then
            return nil
        end
    end
    local name = message:sub(#prefix + 1, #message - #suffix)
    if name == "" then
        return nil
    end
    return name
end

-- Forever reports these share results as UI error or info text:
-- "%s has completed that quest."
-- "%s hasn't completed all of the prerequisite quests required for that quest."
function JustLevelFilter.DungeonShareCannotTakeName(message, doneFmt, prereqFmt)
    doneFmt = doneFmt or "%s has completed that quest."
    prereqFmt = prereqFmt or "%s hasn't completed all of the prerequisite quests required for that quest."
    return JustLevelFilter.DungeonShareNameFromFormat(message, doneFmt)
        or JustLevelFilter.DungeonShareNameFromFormat(message, prereqFmt)
end

-- Native Share is party-wide, so one blocked member means the quest
-- stays skipped for the rest of the session. With no party names, any
-- recorded skip still holds.
function JustLevelFilter.DungeonShareSkipQuest(partyKeys, skippedKeys)
    if type(skippedKeys) ~= "table" then
        return false
    end
    local anySkip = false
    for _, flag in pairs(skippedKeys) do
        if flag then
            anySkip = true
            break
        end
    end
    if not anySkip then
        return false
    end
    if type(partyKeys) ~= "table" or #partyKeys < 1 then
        return true
    end
    for i = 1, #partyKeys do
        local key = partyKeys[i]
        if type(key) == "string" and skippedKeys[key] then
            return true
        end
    end
    return false
end

-- Quest-log [N] is other party members on that quest, not the local player.
-- GetNumSubgroupMembers is that same other-member count. When N equals it,
-- every other member already has the quest, so Share can skip it.
function JustLevelFilter.DungeonSharePartyAlreadyHas(onQuestCount, partyMembers)
    onQuestCount = tonumber(onQuestCount)
    partyMembers = tonumber(partyMembers)
    if not onQuestCount or not partyMembers or partyMembers < 1 then
        return false
    end
    return onQuestCount == partyMembers
end

-- Share follows the quest log. The log has to report the quest pushable, and
-- a sharable flag from the database cannot turn Share on by itself. When the
-- player is known to be out of a group, the log leaves Share disabled.
function JustLevelFilter.CanShareQuest(pushable, inGroup)
    if pushable ~= true then
        return false
    end
    if inGroup == false then
        return false
    end
    return true
end

-- Forever still says a member is too far away to accept a shared quest, and
-- the client does not publish that yard count. Nearby is this short check.
JustLevelFilter.PARTY_SHARE_YARDS = 10

-- Leveling auto share offers a quest only while you stand this close to its
-- current objective or its turn-in. World yards are the same pins the route
-- uses. A dungeon guide skips that check and shares only its own quests.
JustLevelFilter.PARTY_SHARE_QUEST_YARDS = 50

-- UnitDistanceSquared is yards squared, and only when the client checked it.
function JustLevelFilter.PartyShareNearby(distanceSquared, checked)
    if checked ~= true then
        return false
    end
    distanceSquared = tonumber(distanceSquared)
    if not distanceSquared or distanceSquared < 0 then
        return false
    end
    local yards = JustLevelFilter.PARTY_SHARE_YARDS
    return distanceSquared <= yards * yards
end

-- Missing yards stay far. A quest with no measured pin is not offered.
function JustLevelFilter.PartyShareQuestNear(yards)
    yards = tonumber(yards)
    if not yards or yards < 0 then
        return false
    end
    return yards <= JustLevelFilter.PARTY_SHARE_QUEST_YARDS
end

-- Leveling uses the 50 yard pin. An open dungeon guide does not.
function JustLevelFilter.PartyShareNeedsQuestNear(dungeonOpen)
    return dungeonOpen ~= true
end

-- A grouped member stays the same person when the unit token moves.
function JustLevelFilter.PartyShareMemberKey(guid, name)
    if type(guid) == "string" and guid ~= "" then
        return guid
    end
    return JustLevelFilter.DungeonShareNameKey(name)
end

-- The same quest is pushed to the same member only once.
function JustLevelFilter.PartyShareAlreadyTried(tried, questId, memberKey)
    questId = tonumber(questId)
    if type(tried) ~= "table" or not questId or type(memberKey) ~= "string" or memberKey == "" then
        return false
    end
    local row = tried[questId]
    return type(row) == "table" and row[memberKey] == true
end

function JustLevelFilter.PartyShareMarkTried(tried, questId, memberKey)
    questId = tonumber(questId)
    if type(tried) ~= "table" or not questId or type(memberKey) ~= "string" or memberKey == "" then
        return false
    end
    local row = tried[questId]
    if type(row) ~= "table" then
        row = {}
        tried[questId] = row
    end
    row[memberKey] = true
    return true
end

-- Auto share runs in a party or a raid, out of combat. Leveling stays outside
-- an instance. An open dungeon guide can share that guide's quests inside.
function JustLevelFilter.PartyShareCanRun(inGroup, inCombat, inInstance, dungeonOpen)
    if inGroup ~= true or inCombat == true then
        return false
    end
    if inInstance == true and dungeonOpen ~= true then
        return false
    end
    return true
end

-- Share only when the quest can be pushed. Abandon is every quest in the log.
-- Navigate points the arrow at this card. The same card already aimed says
-- Stop Navigating. Skip is any step that can be set aside. A step already set
-- aside says Unskip. Copy Wowhead URL is any step whose quest the site can open.
function JustLevelFilter.QuestMenu(inLog, pushable, canSkip, skipped, canLink, canNavigate, navigating, canDebug)
    local options = {}
    if inLog then
        if pushable then
            options[#options + 1] = "Share"
        end
        options[#options + 1] = "Abandon"
    end
    if canNavigate then
        options[#options + 1] = navigating and "Stop Navigating" or "Navigate"
    end
    if canSkip then
        options[#options + 1] = skipped and "Unskip" or "Skip"
    end
    if canLink then
        options[#options + 1] = "Copy Wowhead URL"
    end
    -- Off unless recalculation timing is on. Right-click Debug then dumps the
    -- player, quest log, and scored route for a bad suggestion.
    if canDebug then
        options[#options + 1] = "Debug"
    end
    return options
end

-- The navigate pin remembers one card. A key is the card. Without one, the
-- quest and its objective name are the card. A coordinate match is the last
-- resort, for a guide step that has a place and nothing else to name it.
function JustLevelFilter.SameNavigateCard(step, nav)
    if type(step) ~= "table" or type(nav) ~= "table" then
        return false
    end
    if type(nav.key) == "string" and nav.key ~= "" then
        return step.key == nav.key
    end
    if nav.questId and step.questId == nav.questId and (not nav.kind or step.kind == nav.kind) then
        if not nav.label then
            return true
        end
        local have = JustLevelFilter.KillTargetName(step.detail) or JustLevelFilter.ObjectiveLabel(step.detail)
        return have == nav.label
    end
    if type(nav.map) ~= "number" or type(step.map) ~= "number" then
        return false
    end
    return step.map == nav.map and step.x == nav.x and step.y == nav.y and (not nav.kind or step.kind == nav.kind)
end

-- "open" still wants the pin. "done" means that card's objective is finished,
-- so step 1 should lead again. "absent" means the card is off the pane and
-- the quest log has not proved the objective finished. A guide change leaves
-- the pin up; it is not the objective completing.
function JustLevelFilter.NavigateCardState(nav, steps, quest)
    if type(nav) ~= "table" then
        return "open"
    end
    local found
    if type(steps) == "table" then
        for i = 1, #steps do
            if JustLevelFilter.SameNavigateCard(steps[i], nav) then
                found = steps[i]
                break
            end
        end
    end
    if found then
        if found.objectiveDone then
            return "done"
        end
        local progress = found.progress
        local max = progress and tonumber(progress.max)
        local cur = progress and tonumber(progress.cur)
        if max and max > 0 and cur and cur >= max then
            return "done"
        end
        return "open"
    end
    if type(quest) ~= "table" then
        return "absent"
    end
    if quest.complete then
        return "done"
    end
    if nav.kind == "pickup" and quest.inLog then
        return "done"
    end
    if nav.kind == "turnin" or nav.kind == "enter" then
        return "absent"
    end
    if quest.objectiveFinished then
        return "done"
    end
    return "absent"
end

-- Wowhead Forever addresses are type=id/slug. Summon Imp is
-- https://www.wowhead.com/forever/spell=688/summon-imp
-- The slug is the name in lowercase, apostrophes removed, and every other
-- gap turned into a single hyphen. A missing name still links the id.
function JustLevelFilter.WowheadSlug(name)
    if type(name) ~= "string" then
        return nil
    end
    local slug = name:lower():gsub("'", "")
    slug = slug:gsub("[^%w]+", "-"):gsub("^-+", ""):gsub("-+$", "")
    if slug == "" then
        return nil
    end
    return slug
end

function JustLevelFilter.WowheadUrl(kind, id, name)
    if type(kind) ~= "string" or not kind:match("^[%a]+$") then
        return nil
    end
    id = tonumber(id)
    if not id or id <= 0 or id ~= math.floor(id) then
        return nil
    end
    local url = "https://www.wowhead.com/forever/" .. kind .. "=" .. tostring(id)
    local slug = JustLevelFilter.WowheadSlug(name)
    if slug then
        url = url .. "/" .. slug
    end
    return url
end

-- Names the abandon dialog will print. A classic client hands back one string.
-- A list of names is joined. Blank entries are left out.
function JustLevelFilter.AbandonItemList(names)
    if type(names) == "string" then
        if names == "" then
            return nil
        end
        return names
    end
    if type(names) ~= "table" then
        return nil
    end
    local parts = {}
    for i = 1, #names do
        local name = names[i]
        if type(name) == "string" and name ~= "" then
            parts[#parts + 1] = name
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, ", ")
end

-- The game's abandon dialog formats the quest name into its text. A missing
-- name makes that format fail and the popup never appears. Items use the
-- dialog that warns they will be destroyed. hadItems covers a quest whose
-- item names are not loaded yet.
function JustLevelFilter.AbandonPrompt(title, items, hadItems)
    if type(title) ~= "string" or title == "" then
        title = "this quest"
    end
    if type(items) ~= "string" or items == "" then
        items = nil
    end
    if not items and hadItems then
        items = "quest items"
    end
    if items then
        return "ABANDON_QUEST_WITH_ITEMS", title, items
    end
    return "ABANDON_QUEST", title, nil
end

function JustLevelFilter.ScrollBy(current, delta, range, step)
    local nextScroll = (tonumber(current) or 0) - (tonumber(delta) or 0) * (tonumber(step) or 36)
    local maxScroll = tonumber(range) or 0
    if maxScroll < 0 then
        maxScroll = 0
    end
    if nextScroll < 0 then
        nextScroll = 0
    end
    if nextScroll > maxScroll then
        nextScroll = maxScroll
    end
    return nextScroll
end

-- Quest flags that never belong on a leveling route.
-- 64 raid, 1024 hidden tracking, 16384 unavailable.
local SKIP_FLAGS = { 64, 1024, 16384 }

local function flagSet(mask, flag)
    if type(mask) ~= "number" or type(flag) ~= "number" or flag <= 0 or mask <= 0 then
        return false
    end
    return math.floor(mask / flag) % 2 == 1
end

-- A required mask of 0 means every race or class. An unknown player mask
-- does not hide the quest: the caller could not read the character.
local function maskAllows(required, player)
    required = tonumber(required) or 0
    if required == 0 then
        return true
    end
    player = tonumber(player) or 0
    if player == 0 then
        return true
    end
    return flagSet(required, player)
end

-- True when two masks share a bit. Used when the race id is unknown and only
-- the faction's combined mask is available. Masks can sit above 32 bits.
local function masksOverlap(required, faction)
    required = tonumber(required) or 0
    faction = tonumber(faction) or 0
    if required == 0 or faction == 0 then
        return true
    end
    local bit = 1
    for _ = 0, 52 do
        if flagSet(required, bit) and flagSet(faction, bit) then
            return true
        end
        if bit >= required and bit >= faction then
            break
        end
        bit = bit * 2
    end
    return false
end

JustLevelFilter.MasksOverlap = masksOverlap

local function raceAllows(required, raceMask, factionMask)
    required = tonumber(required) or 0
    if required == 0 then
        return true
    end
    raceMask = tonumber(raceMask) or 0
    if raceMask ~= 0 then
        return flagSet(required, raceMask)
    end
    return masksOverlap(required, factionMask)
end

local function listed(value)
    return type(value) == "table" and value or {}
end

-- Whether a quest can be picked up. `facts` is plain quest data. `ctx` holds
-- the player and two predicates: done(id) and active(id). `rep(factionId)`
-- is optional and returns the reputation bar, or nil when it is unknown.
function JustLevelFilter.QuestAcceptable(facts, ctx)
    if type(facts) ~= "table" or type(ctx) ~= "table" then
        return false
    end
    local playerLevel = tonumber(ctx.playerLevel) or 1
    local req = tonumber(facts.requiredLevel) or 0
    if req > playerLevel then
        return false
    end
    local maxLevel = tonumber(facts.requiredMaxLevel) or 0
    if maxLevel > 0 and playerLevel > maxLevel then
        return false
    end
    if not raceAllows(facts.races, ctx.raceMask, ctx.factionMask) then
        return false
    end
    if not maskAllows(facts.classes, ctx.classMask) then
        return false
    end
    local flags = tonumber(facts.flags) or 0
    for i = 1, #SKIP_FLAGS do
        if flagSet(flags, SKIP_FLAGS[i]) then
            return false
        end
    end
    if facts.skill then
        return false
    end
    local done = ctx.done or function()
        return false
    end
    local active = ctx.active or function()
        return false
    end
    local function finished(id)
        id = tonumber(id) or 0
        if id <= 0 then
            return false
        end
        return done(id) and true or false
    end
    local function taken(id)
        if finished(id) then
            return true
        end
        return active(id) and true or false
    end
    local group = listed(facts.preGroup)
    for i = 1, #group do
        if not finished(group[i]) then
            return false
        end
    end
    local single = listed(facts.preSingle)
    if #single > 0 then
        local any = false
        for i = 1, #single do
            if finished(single[i]) then
                any = true
                break
            end
        end
        if not any then
            return false
        end
    end
    local exclusive = listed(facts.exclusive)
    for i = 1, #exclusive do
        if taken(exclusive[i]) then
            return false
        end
    end
    -- Completing one Desolace centaur alliance skips the other side.
    -- A quest already in the log stays acceptable so Accept is not blocked
    -- and the quest is not abandoned.
    if facts.questId and not active(facts.questId)
        and JustLevelFilter.CentaurAllianceSkipped(facts.questId, finished) then
        return false
    end
    local parent = tonumber(facts.parent) or 0
    if parent > 0 and not active(parent) then
        return false
    end
    local starting = tonumber(facts.startingWith) or 0
    if starting > 0 and not taken(starting) then
        return false
    end
    if taken(facts.nextChain) or taken(facts.breadcrumb) then
        return false
    end
    if finished(facts.untilDone) then
        return false
    end
    local disabled = tonumber(facts.disabledBy) or 0
    if disabled > 0 and active(disabled) then
        return false
    end
    local function reputationFails(pair, tooLow)
        if type(pair) ~= "table" or type(ctx.rep) ~= "function" then
            return false
        end
        local have = ctx.rep(pair[1])
        local need = tonumber(pair[2])
        if type(have) ~= "number" or not need then
            return false
        end
        if tooLow then
            return have < need
        end
        return have > need
    end
    if reputationFails(facts.minRep, true) or reputationFails(facts.maxRep, false) then
        return false
    end
    -- Checked last: finding where the giver stands costs more than the masks.
    if type(ctx.otherCapital) == "function" and facts.questId and not active(facts.questId)
        and ctx.otherCapital(facts.questId) then
        return false
    end
    return true
end

-- Required previous quests are turned in. preGroup needs every id. preSingle
-- needs any one id. A missing list is already met.
function JustLevelFilter.PrerequisitesTurnedIn(facts, done)
    if type(facts) ~= "table" then
        return true
    end
    done = done or function()
        return false
    end
    local function finished(id)
        id = tonumber(id) or 0
        return id > 0 and done(id) and true or false
    end
    local group = listed(facts.preGroup)
    for i = 1, #group do
        if not finished(group[i]) then
            return false
        end
    end
    local single = listed(facts.preSingle)
    if #single > 0 then
        local any = false
        for i = 1, #single do
            if finished(single[i]) then
                any = true
                break
            end
        end
        if not any then
            return false
        end
    end
    return true
end

-- A dungeon guide still lists a quest the player is too low to accept.
-- A later chain quest stays off until its previous quests are turned in.
-- Faction, class, max level, and the other acceptance rules stay. Auto-grab
-- still uses QuestAcceptable, so the required level keeps blocking the grab.
-- Quest filters only block auto-grab; Accept stays available.
function JustLevelFilter.QuestListedOnDungeon(facts, ctx)
    if type(facts) ~= "table" then
        return false
    end
    local open = {}
    for key, value in pairs(facts) do
        open[key] = value
    end
    open.requiredLevel = 0
    return JustLevelFilter.QuestAcceptable(open, ctx)
end

-- Warning at the top of a dungeon guide. `quests` is one row per listed quest
-- the player cannot pick up yet: { name, level }. The header uses the highest
-- required level among those quests, then every locked quest is named.
function JustLevelFilter.DungeonLevelWarning(quests)
    if type(quests) ~= "table" or #quests == 0 then
        return nil
    end
    local highest = 0
    local lines = {}
    for i = 1, #quests do
        local row = quests[i]
        local level = type(row) == "table" and tonumber(row.level or row.requiredLevel) or nil
        local name = type(row) == "table" and row.name or nil
        if level and level > 0 and type(name) == "string" and name ~= "" then
            if level > highest then
                highest = level
            end
            lines[#lines + 1] = "- " .. name
        end
    end
    if highest <= 0 or #lines == 0 then
        return nil
    end
    return "You need to be level " .. highest .. " to grab these quests:\n" .. table.concat(lines, "\n")
end

-- Gelkis and Magram alliances are a player choice. QuestieDB does not mark
-- Strange Alliance, Gelkis Alliance, Brutal Politics, or Magram Alliance
-- exclusive, and later steps of the other clan stay offerable if reputation
-- is ground back. Completing one side skips the other side's alliance quests
-- and the follow-ups that only exist because that alliance was chosen.
-- Buying Friendship, Carved Centaur Totems, and Economic Warfare stay, because
-- those quests are not the alliance choice.
local GELKIS_SIDE = {
    1382, 1368, -- Strange Alliance, Gelkis Alliance
    1384, 1370, 1373, -- Raid on the Kolkar, Stealing Supplies, Ongeku
    92755, 92814, 92817, -- Mysterious Mysticism, I Need a Tailor, Leather Technique
    1374, 1380, -- Khan Jehn, Khan Hratha
    93034, 93035, 93037, 93041, 93044, 93045, 93058, 93062, 93125, 93122, 93128,
}
local MAGRAM_SIDE = {
    1385, 1367, -- Brutal Politics, Magram Alliance
    1386, 1369, -- Assault on the Kolkar, Broken Tears
    1371, 92754, 92818, 92743, -- Gizmo for Warug, Shadow Protection, Iron Axes, Conqueror's Crown
    1375, 1381, -- Khan Shaka, Khan Hratha
    92841, 92846, 92844, 92847, 92873, -- Blade of the Magram Clan
    92893, 92894, 93066, 93072, 93129, 93188, 93196,
}
local gelkisSide, magramSide = {}, {}
for i = 1, #GELKIS_SIDE do
    gelkisSide[GELKIS_SIDE[i]] = true
end
for i = 1, #MAGRAM_SIDE do
    magramSide[MAGRAM_SIDE[i]] = true
end

local function sideChosen(ids, done)
    for i = 1, #ids do
        if done(ids[i]) then
            return true
        end
    end
    return false
end

function JustLevelFilter.ForEachCentaurAllianceQuest(visit)
    if type(visit) ~= "function" then
        return
    end
    for i = 1, #GELKIS_SIDE do
        visit(GELKIS_SIDE[i])
    end
    for i = 1, #MAGRAM_SIDE do
        visit(MAGRAM_SIDE[i])
    end
end

-- True when this quest belongs to the centaur alliance the player did not
-- finish. Completing both sides leaves the remaining steps of each side.
-- `done(id)` is true when that quest is turned in.
function JustLevelFilter.CentaurAllianceSkipped(questId, done)
    questId = tonumber(questId) or 0
    if questId <= 0 or type(done) ~= "function" then
        return false
    end
    if gelkisSide[questId] then
        return sideChosen(MAGRAM_SIDE, done) and not sideChosen(GELKIS_SIDE, done)
    end
    if magramSide[questId] then
        return sideChosen(GELKIS_SIDE, done) and not sideChosen(MAGRAM_SIDE, done)
    end
    return false
end

-- Prerequisites the game enforces and QuestieDB does not list.
-- An Apple Treat is accepted only after Applejack Still is flagged complete.
-- Curios of Curiosity also waits on Saving Sunnyglade. QuestieDB lists only
-- Lingering Essence.
local EXTRA_PREQUESTS = {
    [91738] = { 91736 },
    [94998] = { group = { 94877 } },
}

local function mergeIds(existing, additions)
    local list, seen = {}, {}
    local function add(id)
        id = tonumber(id) or 0
        if id > 0 and not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    if type(existing) == "table" then
        for i = 1, #existing do
            add(existing[i])
        end
    end
    if type(additions) == "table" then
        for i = 1, #additions do
            add(additions[i])
        end
    end
    return list
end

local function sameIds(left, right)
    left = type(left) == "table" and left or {}
    right = type(right) == "table" and right or {}
    if #left ~= #right then
        return false
    end
    for i = 1, #left do
        if left[i] ~= right[i] then
            return false
        end
    end
    return true
end

function JustLevelFilter.WithExtraPrequests(questId, facts)
    local extra = EXTRA_PREQUESTS[tonumber(questId) or 0]
    if type(facts) ~= "table" or type(extra) ~= "table" then
        return facts
    end
    local extraSingle = extra
    local extraGroup = extra.group
    if extra.group then
        extraSingle = extra.single
    end
    local single = mergeIds(facts.preSingle, extraSingle)
    local group = mergeIds(facts.preGroup, extraGroup)
    if sameIds(single, facts.preSingle) and sameIds(group, facts.preGroup) then
        return facts
    end
    local copy = {}
    for key, value in pairs(facts) do
        copy[key] = value
    end
    copy.preSingle = single
    copy.preGroup = group
    return copy
end

-- A follow-up the player cannot accept yet is replaced by prerequisites they
-- can be sent to do. Nil keeps the follow-up off the route: another rule
-- blocks it, or a required prerequisite has no place (canGet is false).
function JustLevelFilter.PrerequisitePickups(facts, ctx, canGet)
    if type(facts) ~= "table" or type(ctx) ~= "table" or type(canGet) ~= "function" then
        return nil
    end
    if JustLevelFilter.QuestAcceptable(facts, ctx) then
        return nil
    end
    local open = {}
    for key, value in pairs(facts) do
        open[key] = value
    end
    open.preGroup = nil
    open.preSingle = nil
    if not JustLevelFilter.QuestAcceptable(open, ctx) then
        return nil
    end
    local done = ctx.done or function()
        return false
    end
    local function finished(id)
        id = tonumber(id) or 0
        return id > 0 and done(id) and true or false
    end
    local group = listed(facts.preGroup)
    local single = listed(facts.preSingle)
    local unfinished = {}
    for i = 1, #group do
        if not finished(group[i]) then
            unfinished[#unfinished + 1] = tonumber(group[i])
        end
    end
    local anySingle = false
    for i = 1, #single do
        if finished(single[i]) then
            anySingle = true
            break
        end
    end
    if #unfinished == 0 and (#single == 0 or anySingle) then
        return nil
    end
    local offer = {}
    local seen = {}
    local function take(id)
        id = tonumber(id) or 0
        if id <= 0 or seen[id] or not canGet(id) then
            return false
        end
        seen[id] = true
        offer[#offer + 1] = id
        return true
    end
    for i = 1, #unfinished do
        if not take(unfinished[i]) then
            return nil
        end
    end
    if #single > 0 and not anySingle then
        local found = false
        for i = 1, #single do
            if take(single[i]) then
                found = true
            end
        end
        if not found then
            return nil
        end
    end
    if #offer == 0 then
        return nil
    end
    return offer
end

-- "Help Bareth Dawnstone escape ..." is Seeking Refuge. The log description
-- never says Escort; the objective line does, once it is on the tracker.
local function helpEscape(text)
    return text:find("^[Hh]elp %u[%a%'%-]* escape%f[%A]")
        or text:find("^[Hh]elp %u[%a%'%-]* %u[%a%'%-]* escape%f[%A]")
        or text:find("^[Hh]elp %u[%a%'%-]* %u[%a%'%-]* %u[%a%'%-]* escape%f[%A]")
end

local function escortLine(text)
    if type(text) ~= "string" then
        return false
    end
    if text:find("^[Ee]scort ") or text:find("Escort ", 1, true) then
        return true
    end
    return helpEscape(text) and true or false
end

local function addEscortLine(texts, text)
    if type(text) == "string" and text ~= "" then
        texts[#texts + 1] = text
    end
end

local function addEscortRows(texts, list)
    if type(list) == "string" then
        addEscortLine(texts, list)
        return
    end
    if type(list) ~= "table" then
        return
    end
    for i = 1, #list do
        local row = list[i]
        if type(row) == "string" then
            addEscortLine(texts, row)
        elseif type(row) == "table" then
            addEscortLine(texts, row.text)
            addEscortLine(texts, row[2])
            addEscortLine(texts, row[3])
        end
    end
end

-- The log description, the completion trigger, each stored objective line,
-- and the tracker's live lines. Seeking Refuge keeps "Escort Bareth Dawnstone..."
-- on the objective, and "Help Bareth Dawnstone escape ..." on the description.
function JustLevelFilter.EscortTexts(description, trigger, objectives, extra, client)
    local texts = {}
    addEscortRows(texts, description)
    if type(trigger) == "table" then
        addEscortLine(texts, trigger[1])
        addEscortLine(texts, trigger.text)
    else
        addEscortLine(texts, trigger)
    end
    if type(objectives) == "table" then
        for group = 1, 6 do
            addEscortRows(texts, objectives[group])
        end
    end
    addEscortRows(texts, extra)
    addEscortRows(texts, client)
    return texts
end

-- info.tagId 84 and the name "Escort" are the client quest tag.
-- Objective lines such as "Escort Miran to ..." cover quests the tag misses.
function JustLevelFilter.IsEscort(info)
    if type(info) ~= "table" then
        return false
    end
    if info.tagId == 84 or info.tagName == "Escort" then
        return true
    end
    if type(info.name) == "string" and info.name:find("Escort", 1, true) then
        return true
    end
    local texts = info.texts
    if type(texts) == "string" then
        return escortLine(texts)
    end
    if type(texts) == "table" then
        for i = 1, #texts do
            if escortLine(texts[i]) then
                return true
            end
        end
    end
    return false
end

-- The visible level window, in levels below and above the player.
-- The settings track draws this same span, from -LEVEL_SPAN to +LEVEL_SPAN.
JustLevelFilter.LEVEL_SPAN = 10

function JustLevelFilter.ClampLevelOffset(value)
    value = math.floor((tonumber(value) or 0) + 0.5)
    local span = JustLevelFilter.LEVEL_SPAN
    if value < 0 then
        value = 0
    elseif value > span then
        value = span
    end
    return value
end

local function flagBit(value, mask)
    value = tonumber(value) or 0
    mask = tonumber(mask) or 0
    if value < 0 or mask <= 0 then
        return false
    end
    return math.floor(value / mask) % 2 == 1
end

-- Cloth turn-ins in the capitals. Wool and the rest drop all over the world,
-- including inside instances, but the donation itself is not a dungeon quest.
local CLOTH_DONATIONS = {
    linen = true,
    wool = true,
    silk = true,
    mageweave = true,
    runecloth = true,
    felcloth = true,
    mooncloth = true,
}

function JustLevelFilter.IsClothDonation(name)
    if type(name) ~= "string" then
        return false
    end
    local lower = name:lower()
    local cloth = lower:match("donation of%s+([%a]+)") or lower:match("^additional%s+([%a]+)$")
    return cloth ~= nil and CLOTH_DONATIONS[cloth] == true
end

-- A dungeon pickup joins the leveling route only when the giver is already
-- nearby, including the chain that leads to the door. The level window does
-- not remove it. Farther ones stay off that route; the dungeon guide walks
-- you to them.
function JustLevelFilter.IsFarDungeonPickup(quest, limit)
    local start = type(quest) == "table" and quest.start
    if type(start) ~= "table" or not start.dungeonPickup then
        return false
    end
    limit = tonumber(limit) or JustLevelFilter.NEAR_YARDS or 200
    local yards = tonumber(start.yards)
    if not yards or yards > limit then
        return true
    end
    return false
end

function JustLevelFilter.WithoutFarDungeonPickups(quests, limit)
    local kept = {}
    for i = 1, #(quests or {}) do
        if not JustLevelFilter.IsFarDungeonPickup(quests[i], limit) then
            kept[#kept + 1] = quests[i]
        end
    end
    return kept
end

-- Nearby dungeon pickups the weave left out. The giver is already next to you,
-- so the pickup leads the route. A quest already on the path is left where it is.
function JustLevelFilter.WithNearDungeonPickups(path, quests, limit)
    local result = {}
    for i = 1, #(path or {}) do
        result[i] = path[i]
    end
    limit = tonumber(limit) or JustLevelFilter.NEAR_YARDS or 200
    local seen = {}
    for i = 1, #result do
        local id = tonumber(result[i] and result[i].questId) or 0
        if id > 0 then
            seen[id] = true
        end
    end
    local add = {}
    for i = 1, #(quests or {}) do
        local quest = quests[i]
        local start = type(quest) == "table" and quest.start
        local id = tonumber(quest and quest.questId) or 0
        if id > 0 and not seen[id] and type(start) == "table" and start.dungeonPickup
            and not start.skipped then
            local yards = tonumber(start.yards)
            if yards and yards <= limit then
                add[#add + 1] = start
                seen[id] = true
            end
        end
    end
    table.sort(add, function(a, b)
        local ay = tonumber(a.yards) or 0
        local by = tonumber(b.yards) or 0
        if ay == by then
            return (tonumber(a.questId) or 0) < (tonumber(b.questId) or 0)
        end
        return ay < by
    end)
    for i = #add, 1, -1 do
        table.insert(result, 1, add[i])
    end
    return result
end

-- Questie specialFlags: 1 repeatable, 4 monthly. Daily and weekly live on
-- questFlags (0x1000 and 0x8000) and count here too: a leveling route skips
-- quests you can do again.
function JustLevelFilter.IsRepeatable(info)
    if type(info) ~= "table" then
        return false
    end
    local special = tonumber(info.specialFlags) or 0
    if flagBit(special, 1) or flagBit(special, 4) then
        return true
    end
    local flags = tonumber(info.flags) or tonumber(info.questFlags) or 0
    if flagBit(flags, 0x1000) or flagBit(flags, 0x8000) then
        return true
    end
    local tag = info.tagName
    return tag == "Daily" or tag == "Weekly" or tag == "Repeatable"
end

-- Classic battleground area ids (Questie zoneOrSort). Forever mark turn-ins
-- often sit in these zones without tag 41 or questFlags 0x2000.
local BATTLEGROUND_ZONES = {
    [2597] = true, -- Alterac Valley
    [3277] = true, -- Warsong Gulch
    [3358] = true, -- Arathi Basin
}

-- Multi-BG honor turn-ins whose titles omit a battleground name.
local PVP_HONOR_TITLES = {
    ["for great honor"] = true,
    ["concerted efforts"] = true,
}

-- Title or objective lines Forever leaves untagged: Marks of Honor turn-ins
-- and Warbringer / Brigadier General battleground quests.
local function pvpLine(text)
    if type(text) ~= "string" or text == "" then
        return false
    end
    if text:find("Mark of Honor", 1, true) or text:find("Marks of Honor", 1, true) then
        return true
    end
    if text:find("[Bb]attleground") then
        return true
    end
    local lower = text:lower()
    if PVP_HONOR_TITLES[lower] then
        return true
    end
    -- Full battleground names only: "Warsong" alone hits Ashenvale lumber
    -- quests, and bare "Alterac" hits mountains / cooking.
    if lower:find("warsong gulch", 1, true)
        or lower:find("arathi basin", 1, true)
        or lower:find("alterac valley", 1, true) then
        return true
    end
    return false
end

-- Tag 41 and questFlags 0x2000 are the PvP marks. Forever often omits both on
-- Warsong / Arathi / Alterac Mark of Honor quests, so titles, objective text,
-- and battleground zoneOrSort cover the same gap IsEscort covers for escorts.
-- A battleground pause is a different check and does not make a quest PvP.
function JustLevelFilter.IsPvP(info)
    if type(info) ~= "table" then
        return false
    end
    if info.tagId == 41 or info.tagName == "PvP" then
        return true
    end
    local flags = tonumber(info.flags) or tonumber(info.questFlags) or 0
    if flagBit(flags, 0x2000) then
        return true
    end
    local zone = tonumber(info.zone) or tonumber(info.zoneOrSort)
    if zone and BATTLEGROUND_ZONES[zone] then
        return true
    end
    if pvpLine(info.name) then
        return true
    end
    local texts = info.texts
    if type(texts) == "string" then
        return pvpLine(texts)
    end
    if type(texts) == "table" then
        for i = 1, #texts do
            if pvpLine(texts[i]) then
                return true
            end
        end
    end
    return false
end

-- Questie stores an elite as a negative quest level. The client also reports
-- isElite, the name "Elite", or a negative level on the quest log.
function JustLevelFilter.IsElite(info)
    if type(info) ~= "table" then
        return false
    end
    if info.elite == true or info.tagName == "Elite" then
        return true
    end
    local level = tonumber(info.level)
    if level and level < 0 then
        return true
    end
    local logLevel = tonumber(info.logLevel)
    return logLevel ~= nil and logLevel < 0
end

-- Tag 1 is the group quest. A suggested party of two or more is the same mark.
function JustLevelFilter.IsGroup(info)
    if type(info) ~= "table" then
        return false
    end
    if info.tagId == 1 or info.tagName == "Group" then
        return true
    end
    local size = tonumber(info.suggestedGroup)
    return size ~= nil and size >= 2
end

-- Dungeon and raid quests stay with the instance list. This is an elite or a
-- group quest whose work is out in the world.
function JustLevelFilter.IsWorldEliteOrGroup(info)
    if type(info) ~= "table" then
        return false
    end
    if info.dungeon or info.raid then
        return false
    end
    if info.tagId == 81 or info.tagName == "Dungeon" then
        return false
    end
    if info.tagId == 62 or info.tagName == "Raid" then
        return false
    end
    return JustLevelFilter.IsElite(info) or JustLevelFilter.IsGroup(info)
end

local function titleKey(text)
    if type(text) ~= "string" then
        return nil
    end
    text = text:lower():match("^%s*(.-)%s*$")
    if not text or text == "" then
        return nil
    end
    return text
end

function JustLevelFilter.QuestTitleKey(text)
    return titleKey(text)
end

-- Gossip and greeting lists. A table is the modern C_GossipInfo row list.
-- Classic returns a flat sequence: title, level, isTrivial, frequency,
-- isRepeatable, isLegendary [, isIgnored] per quest. Keep the level so
-- AllowAutoGrab can reject below- and above-window offers at accept time.
function JustLevelFilter.GossipQuests(first, ...)
    local list = {}
    if type(first) == "table" then
        local rows = first
        if first.questID or first.questId or first.title or first.name then
            rows = { first }
        end
        for i = 1, #rows do
            local row = rows[i]
            if type(row) == "table" then
                local title = row.title or row.name
                if type(title) ~= "string" then
                    title = type(row[2]) == "string" and row[2] or nil
                end
                local questId = tonumber(row.questID or row.questId)
                if not questId and type(row[1]) == "number" then
                    questId = row[1]
                end
                local questLevel = tonumber(row.questLevel or row.level or row.difficultyLevel)
                list[#list + 1] = {
                    index = #list + 1,
                    questId = questId,
                    title = title,
                    questLevel = questLevel,
                    isComplete = row.isComplete,
                }
            end
        end
        return list
    end
    local flat = { first, ... }
    local i = 1
    while i <= #flat do
        local title = flat[i]
        if type(title) == "string" and title ~= "" then
            local questLevel = tonumber(flat[i + 1])
            list[#list + 1] = {
                index = #list + 1,
                title = title,
                questLevel = questLevel,
            }
            -- title, level, isTrivial, frequency, isRepeatable, isLegendary
            i = i + 6
            -- Optional trailing isIgnored boolean before the next title.
            if type(flat[i]) == "boolean" then
                i = i + 1
            end
        else
            i = i + 1
        end
    end
    return list
end

-- Classic GetGossipActiveQuests packs title, level, isTrivial, isComplete, ...
-- Available packs use the same stride, but the fourth field is not isComplete.
function JustLevelFilter.ApplyGossipActiveComplete(list, packed)
    if type(list) ~= "table" or type(packed) ~= "table" then
        return list
    end
    if type(packed[1]) == "table" then
        return list
    end
    local i = 1
    local n = 1
    while i <= #packed and n <= #list do
        local title = packed[i]
        if type(title) == "string" and title ~= "" then
            list[n].isComplete = packed[i + 3]
            n = n + 1
            i = i + 6
            if type(packed[i]) == "boolean" then
                i = i + 1
            end
        else
            i = i + 1
        end
    end
    return list
end

-- Incomplete active offers must not be selected. Opening QUEST_PROGRESS for
-- a quest that is not ready leaves a multi-quest greeting stuck.
-- GossipQuestUIInfo.isComplete is optional: a missing flag is not ready.
function JustLevelFilter.CompleteOfferReady(row)
    if type(row) ~= "table" then
        return false
    end
    local flag = row.isComplete
    return flag == true or flag == 1
end

function JustLevelFilter.ReadyCompleteOffers(offered)
    local list = {}
    if type(offered) ~= "table" then
        return list
    end
    for i = 1, #offered do
        local row = offered[i]
        if JustLevelFilter.CompleteOfferReady(row) then
            list[#list + 1] = row
        end
    end
    return list
end

-- offered and wanted are arrays of { questId, title, index [, questLevel] }.
-- The earliest wanted row that is on offer wins. The returned row keeps the
-- offer's client questLevel when present, and fills questId from the wanted
-- match so AllowAutoGrab can re-check the same gates at accept time.
function JustLevelFilter.PickOffered(offered, wanted)
    if type(offered) ~= "table" or type(wanted) ~= "table" then
        return nil
    end
    local byId, byTitle = {}, {}
    for i = 1, #wanted do
        local row = wanted[i]
        if type(row) == "table" then
            local id = tonumber(row.questId)
            if id and id > 0 and not byId[id] then
                byId[id] = i
            end
            local key = titleKey(row.title)
            if key and not byTitle[key] then
                byTitle[key] = i
            end
        end
    end
    local best, bestRank, bestWanted
    for i = 1, #offered do
        local row = offered[i]
        if type(row) == "table" then
            local rank
            local id = tonumber(row.questId)
            if id and id > 0 then
                -- A known offer id must be on the grab list. Title fallback
                -- with a different id selected the wrong gossip row, then
                -- DialogueUI / QUEST_DETAIL accepted it outside the window.
                rank = byId[id]
            else
                local key = titleKey(row.title)
                if key then
                    rank = byTitle[key]
                end
            end
            if rank and (not bestRank or rank < bestRank) then
                best = row
                bestRank = rank
                bestWanted = wanted[rank]
            end
        end
    end
    if not best then
        return nil
    end
    local offerId = tonumber(best.questId)
    local wantedId = bestWanted and tonumber(bestWanted.questId) or nil
    local offerLevel = tonumber(best.questLevel)
    local wantedLevel = bestWanted and tonumber(bestWanted.questLevel) or nil
    if (offerId and offerId > 0 and offerId == wantedId) and offerLevel then
        return best
    end
    return {
        index = best.index,
        questId = (offerId and offerId > 0 and offerId) or wantedId,
        title = best.title or (bestWanted and bestWanted.title) or nil,
        questLevel = offerLevel or wantedLevel,
    }
end

-- Pickup level for the auto-grab window. Negative Questie elite levels use
-- their absolute value. Missing levels fail closed (IncludeQuest rejects nil)
-- so a blank questLevel cannot pretend to be the player level and sneak a
-- below-window grab onto the list.
local function pickupLevel(step)
    return JustLevelFilter.QuestLevel(type(step) == "table" and step.questLevel or nil)
end

-- True when auto-grab may take this pickup. Without a player level, every
-- recommended pickup stays eligible (tests and callers that only need the list).
local function grabInLevelWindow(step, playerLevel, below, above)
    if playerLevel == nil then
        return true
    end
    return JustLevelFilter.IncludeQuest(false, pickupLevel(step), playerLevel, below, above)
end

-- Avoid toggles from settings: escort, repeatable, PvP, and (on the dynamic
-- route) world elite/group. Same rules the leveling route uses to drop a quest.
-- keepRepeatable skips the repeatable hide, matching route bag-starter paths.
function JustLevelFilter.QuestTypeHidden(info, settings, keepRepeatable)
    if type(settings) ~= "table" then
        return false
    end
    if settings.hideEscorts and JustLevelFilter.IsEscort(info) then
        return true
    end
    if settings.hideRepeatable and not keepRepeatable and JustLevelFilter.IsRepeatable(info) then
        return true
    end
    if settings.hidePvp and JustLevelFilter.IsPvP(info) then
        return true
    end
    local guide = settings.guide
    local onDynamic = type(guide) ~= "string" or guide == (JustLevelGuides and JustLevelGuides.DYNAMIC)
    if settings.hideElite and onDynamic and JustLevelFilter.IsWorldEliteOrGroup(info) then
        return true
    end
    return false
end

-- Resolve playerLevel / below / above, or a full allow(step) callback.
-- A function as the second argument owns every auto-grab gate.
local function grabAllowFromArgs(playerLevelOrAllow, below, above)
    if type(playerLevelOrAllow) == "function" then
        return playerLevelOrAllow
    end
    local playerLevel = playerLevelOrAllow
    return function(step)
        return grabInLevelWindow(step, playerLevel, below, above)
    end
end

-- The first quest-starting item the open guide wants used. Nil when none is waiting.
-- playerLevel / below / above apply the pickup level window, or pass allow(step)
-- as the second argument to reuse every route include gate.
function JustLevelFilter.StarterToActivate(steps, playerLevelOrAllow, below, above)
    if type(steps) ~= "table" then
        return nil
    end
    local allow = grabAllowFromArgs(playerLevelOrAllow, below, above)
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not step.skipped and step.activateItem and step.kind == "pickup"
            and allow(step) then
            local item = step.item
            local id = type(item) == "table" and tonumber(item.id) or nil
            if id and id > 0 then
                return step
            end
        end
    end
    return nil
end

-- True while a quest-starting item is still waiting, so the route stops at
-- the dungeon door instead of leading inside.
function JustLevelFilter.HoldingStarter(steps, playerLevelOrAllow, below, above)
    return JustLevelFilter.StarterToActivate(steps, playerLevelOrAllow, below, above) ~= nil
end

-- Pickups on the open guide, and turn-ins whose objectives are already gone.
-- A turn-in that still has a kill or collect step ahead of it is not ready.
-- Using a quest item counts as a pickup: the quest is accepted from that item.
-- When playerLevel is set, grab only keeps pickups inside levelsBelow/Above.
-- Pass allow(step) as the second argument to apply every route include gate
-- (level, avoid toggles, instance checkboxes) so auto-grab cannot diverge.
-- Turn-ins never call allow: IncludeQuest / AllowAutoGrab / QuestTypeHidden /
-- level filters gate pickups and auto-accept only, not completing a logged quest.
function JustLevelFilter.RecommendedLists(steps, playerLevelOrAllow, below, above)
    local grab, complete, pending = {}, {}, {}
    if type(steps) ~= "table" then
        return grab, complete
    end
    local allow
    if playerLevelOrAllow ~= nil then
        allow = grabAllowFromArgs(playerLevelOrAllow, below, above)
    end
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" then
            local id = tonumber(step.questId) or 0
            if id > 0 then
                local row = { questId = id, title = step.title, questLevel = step.questLevel }
                if not step.skipped and step.kind == "pickup" then
                    if not allow or allow(step) then
                        grab[#grab + 1] = row
                    end
                elseif not step.skipped and step.kind == "turnin" then
                    if not pending[id] then
                        complete[#complete + 1] = row
                    end
                elseif step.kind ~= "pickup" and step.kind ~= "turnin" and step.kind ~= "enter" then
                    pending[id] = true
                end
            end
        end
    end
    return grab, complete
end

-- Open QUEST_PROGRESS / QUEST_COMPLETE may auto-finish when the quest is
-- identified. Pickup filters must not block turning in a quest already in the
-- log (route avoid toggles can drop its turn-in from RecommendedLists).
function JustLevelFilter.AllowAutoComplete(questId, title)
    questId = tonumber(questId)
    if questId and questId > 0 then
        return true
    end
    return type(title) == "string" and title ~= ""
end

-- Gossip / greeting active rows: prefer the route complete list for order,
-- then any remaining ready active offer so a filtered-out logged quest still
-- turns in. Incomplete actives are skipped so a giver that also has another
-- quest does not open a progress window that cannot finish.
function JustLevelFilter.PickCompleteOffer(offered, wanted)
    offered = JustLevelFilter.ReadyCompleteOffers(offered)
    local picked = JustLevelFilter.PickOffered(offered, wanted)
    if picked then
        return picked
    end
    if type(offered) == "table" and type(offered[1]) == "table" then
        return offered[1]
    end
    return nil
end

-- Gossip / greeting: accept a remaining offered pickup before any turn-in.
-- grabHold waits while levels or the route are not ready, so a multi-quest
-- giver cannot turn in first and leave the other offer stuck.
function JustLevelFilter.NextGossipSelect(grabRow, grabHold, completeRow)
    if type(grabRow) == "table" then
        return "available", grabRow
    end
    if grabHold then
        return "hold"
    end
    if type(completeRow) == "table" then
        return "active", completeRow
    end
    return nil
end

-- One reward, or none, is taken automatically. Several choices wait.
function JustLevelFilter.AutoRewardChoice(count)
    count = tonumber(count) or 0
    if count > 1 then
        return nil
    end
    return 1
end

-- Saved instance pickups: true is every dungeon, false or nil is none,
-- and a table keeps only ids that still exist.
function JustLevelFilter.NormalizeInstancePickups(value, dungeonIds)
    local selected = {}
    if type(dungeonIds) ~= "table" then
        return selected
    end
    if value == true then
        for i = 1, #dungeonIds do
            local id = dungeonIds[i]
            if type(id) == "string" and id ~= "" then
                selected[id] = true
            end
        end
        return selected
    end
    if type(value) ~= "table" then
        return selected
    end
    local known = {}
    for i = 1, #dungeonIds do
        local id = dungeonIds[i]
        if type(id) == "string" and id ~= "" then
            known[id] = true
        end
    end
    for id, on in pairs(value) do
        if on and known[id] then
            selected[id] = true
        end
    end
    return selected
end

function JustLevelFilter.SelectAllInstances(dungeonIds)
    return JustLevelFilter.NormalizeInstancePickups(true, dungeonIds)
end

function JustLevelFilter.SelectNoInstances()
    return {}
end

function JustLevelFilter.InstanceSelected(selected, dungeonId)
    return type(selected) == "table" and type(dungeonId) == "string" and selected[dungeonId] and true or false
end

function JustLevelFilter.AnyInstanceSelected(selected, dungeonIds)
    if type(selected) ~= "table" or type(dungeonIds) ~= "table" then
        return false
    end
    for i = 1, #dungeonIds do
        if selected[dungeonIds[i]] then
            return true
        end
    end
    return false
end

function JustLevelFilter.AllInstancesSelected(selected, dungeonIds)
    if type(dungeonIds) ~= "table" or #dungeonIds == 0 then
        return false
    end
    if type(selected) ~= "table" then
        return false
    end
    for i = 1, #dungeonIds do
        if not selected[dungeonIds[i]] then
            return false
        end
    end
    return true
end

-- Attune chains win over dungeon ownership. A dungeon quest with no known
-- owner stays out until the player can name it in the Instances list.
function JustLevelFilter.AllowInstancePickup(info)
    if type(info) ~= "table" then
        return false
    end
    local attuneId = info.attuneId
    if not attuneId and info.attune then
        attuneId = true
    end
    if attuneId then
        local selected = info.attunePickups
        if type(selected) == "boolean" then
            return selected
        end
        if attuneId == true then
            return JustLevelFilter.AnyInstanceSelected(selected, info.attuneIds)
        end
        return JustLevelFilter.InstanceSelected(selected, attuneId)
    end
    local ids = info.dungeonIds
    if type(ids) ~= "table" or #ids == 0 then
        return false
    end
    local selected = info.instancePickups
    for i = 1, #ids do
        if JustLevelFilter.InstanceSelected(selected, ids[i]) then
            return true
        end
    end
    return false
end

local function selectionStamp(selected)
    local parts = {}
    if type(selected) == "table" then
        for id, on in pairs(selected) do
            if on and type(id) == "string" then
                parts[#parts + 1] = id
            end
        end
        table.sort(parts)
    elseif selected then
        parts[1] = "all"
    end
    return table.concat(parts, ",")
end

-- Stable cache key for which instances and attunes are on.
function JustLevelFilter.InstancePickupStamp(selected, attunePickups)
    return selectionStamp(selected) .. "|" .. selectionStamp(attunePickups)
end

function JustLevelFilter.KindLabel(kind, dungeonPickup)
    if dungeonPickup then
        return "Dungeon"
    end
    return KIND_LABELS[kind] or "Go"
end

function JustLevelFilter.WorkSeconds(kind, count)
    count = tonumber(count) or 1
    if count < 1 then count = 1 end
    if kind == "turnin" then return 40 end
    if kind == "pickup" then return 25 end
    if kind == "talk" then return 30 end
    if kind == "flight" then return 20 end
    if kind == "boat" then return 20 end
    if kind == "hearth" then return 10 end
    if kind == "kill" then return 70 + 25 * count end
    if kind == "item" then return 90 + 20 * count end
    if kind == "object" then return 50 end
    if kind == "use" then return 60 end
    if kind == "explore" then return 80 end
    return 60
end

function JustLevelFilter.FormatRate(perHour)
    perHour = tonumber(perHour) or 0
    if perHour >= 10000 then
        return string.format("%.1fk XP/hr", perHour / 1000)
    end
    if perHour < 0 then perHour = 0 end
    return string.format("%d XP/hr", math.floor(perHour + 0.5))
end

local function macroName(name)
    if type(name) ~= "string" then
        return nil
    end
    name = name:gsub('[%c";\\/]', "")
    name = name:match("^%s*(.-)%s*$")
    if not name or name == "" then
        return nil
    end
    return name
end

-- Whether a scanned mob is still worth a kill click.
-- `denied` is true when another group tagged it. false means it is untagged,
-- tagged by us, or a shared tap. nil means the tap could not be read, and the
-- mob is still taken: being in combat is not the same as being tagged.
function JustLevelFilter.Untapped(denied)
    return denied ~= true
end

-- Creature id from a unit guid. Modern clients write
-- "Creature-0-server-instance-zone-id-spawn". Anything else is not an npc.
function JustLevelFilter.PortraitNpcId(guid)
    if type(guid) ~= "string" or guid == "" then
        return nil
    end
    local id = guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
        or guid:match("^Vehicle%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    id = tonumber(id)
    if not id or id <= 0 then
        return nil
    end
    return id
end

-- Account cache: `name` maps a mob name to an npc id, `npc` maps that id to a
-- display id (0 until one is known), and `face` keeps a display id seen
-- without an npc id. Returns whether anything new was stored.
function JustLevelFilter.RememberPortrait(cache, name, npcId, displayId)
    if type(cache) ~= "table" then
        return false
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
    npcId = tonumber(npcId)
    displayId = tonumber(displayId)
    if npcId and npcId <= 0 then
        npcId = nil
    end
    if displayId and displayId <= 0 then
        displayId = nil
    end
    local changed = false
    if npcId and type(name) == "string" and name ~= "" and cache.name[name] ~= npcId then
        cache.name[name] = npcId
        changed = true
    end
    if npcId and displayId and cache.npc[npcId] ~= displayId then
        cache.npc[npcId] = displayId
        changed = true
    elseif npcId and cache.npc[npcId] == nil then
        cache.npc[npcId] = 0
        changed = true
    end
    if displayId and type(name) == "string" and name ~= "" and cache.face[name] ~= displayId then
        cache.face[name] = displayId
        changed = true
    end
    return changed
end

-- The npc id on the row wins. A saved name fills it in after that mob has
-- been targeted once. `display` is omitted until one has been seen.
function JustLevelFilter.LookupPortrait(cache, name, npcId)
    npcId = tonumber(npcId)
    if npcId and npcId <= 0 then
        npcId = nil
    end
    local display
    if type(cache) == "table" then
        if not npcId and type(cache.name) == "table" then
            npcId = tonumber(cache.name[name])
            if npcId and npcId <= 0 then
                npcId = nil
            end
        end
        if npcId and type(cache.npc) == "table" then
            display = tonumber(cache.npc[npcId])
        end
        if (not display or display <= 0) and type(cache.face) == "table" then
            display = tonumber(cache.face[name])
        end
    end
    if display and display <= 0 then
        display = nil
    end
    if not npcId and not display then
        return nil
    end
    return { npc = npcId, display = display }
end

-- First model from the merged Wago creature tables. A display learned from
-- a unit is the fallback when this npc was not in either table.
function JustLevelFilter.WagoDisplay(npcId)
    npcId = tonumber(npcId)
    if not npcId or npcId <= 0 or type(JustLevelDisplays) ~= "table" then
        return nil
    end
    local display = tonumber(JustLevelDisplays[npcId])
    if not display or display <= 0 then
        return nil
    end
    return display
end

-- A tagged mob, and a dead camp mob's skull, are cleared by the secure click
-- macro (/tm and /cleartarget). The same click puts the skull on. Neither
-- runs from addon Lua: SetRaidTarget and a slash mark only work from a secure
-- hardware click or key. A world click reports the new target from inside
-- CameraOrSelectOrMoveStop, so those calls are tainted there and one frame
-- later they are still tainted. The client shows ADDON_ACTION_FORBIDDEN.
-- pcall does not hide that message.
function JustLevelFilter.TapClearPlan()
    return "macro"
end

-- Lower `distance` is closer, in yards when the client could measure it.
-- `band` is a fallback rank (higher is closer) used only when nobody has a distance.
function JustLevelFilter.PickKillTarget(candidates)
    if type(candidates) ~= "table" then
        return nil
    end
    local anyDistance = false
    for i = 1, #candidates do
        local mob = candidates[i]
        if type(mob) == "table" and type(tonumber(mob.distance)) == "number" then
            anyDistance = true
            break
        end
    end
    local best, bestDist, bestBand
    for i = 1, #candidates do
        local mob = candidates[i]
        if type(mob) == "table" and type(mob.unit) == "string" and mob.unit ~= "" then
            local dist = tonumber(mob.distance)
            local band = tonumber(mob.band) or 0
            local take = false
            if not best then
                take = true
            elseif anyDistance then
                if dist and (not bestDist or dist < bestDist) then
                    take = true
                end
            elseif band > bestBand then
                take = true
            end
            if take then
                best, bestDist, bestBand = mob, dist, band
            end
        end
    end
    return best
end

-- Compare like units only. The first yard measurement replaces any map fraction.
function JustLevelFilter.PickCamp(best, bestLimit, distance, limit, yardLimit)
    if limit == yardLimit then
        if bestLimit ~= yardLimit or distance < best then
            return distance, limit
        end
    elseif not best or (bestLimit ~= yardLimit and distance < best) then
        return distance, limit
    end
    return best, bestLimit
end

-- measures: { { distance = number, limit = number }, ... }
function JustLevelFilter.ClosestCamp(measures, yardLimit)
    if type(measures) ~= "table" then
        return nil, nil
    end
    local best, bestLimit
    for i = 1, #measures do
        local row = measures[i]
        if type(row) == "table" and type(row.distance) == "number" and type(row.limit) == "number" then
            best, bestLimit = JustLevelFilter.PickCamp(best, bestLimit, row.distance, row.limit, yardLimit)
        end
    end
    return best, bestLimit
end

-- The front step, unless it is already finished. Then the next kill or
-- collect camp that still has something to fight, so a done claw objective
-- does not leave the horn mobs off the target window.
function JustLevelFilter.TargetStep(steps)
    local first = steps and steps[1]
    if JustLevelFilter.StepNeedsTarget(first) then
        return first
    end
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if JustLevelFilter.StepNeedsTarget(step) and JustLevelFilter.IsMobCamp(step.kind)
            and type(step.targets) == "table" and step.targets[1] then
            return step
        end
    end
    return nil
end

-- `distance` and `limit` share a unit: yards, or a map fraction when yards are unavailable.
-- A matching nameplate means you are already among the mobs. Kill and
-- collect-from-mob item steps both count as a camp.
function JustLevelFilter.InKillArea(kind, sameMap, distance, limit, nameplateSeen)
    if not JustLevelFilter.IsMobCamp(kind) then
        return false
    end
    if nameplateSeen then
        return true
    end
    if not sameMap or type(distance) ~= "number" or type(limit) ~= "number" then
        return false
    end
    return distance <= limit
end

-- Merge every in-area camp's mob names into one target list. Earlier entries
-- keep their order and their progress when the same name shows up twice
-- (overlapping quests that share a mob). Counts come from lineProgress, which
-- is indexed from the quest log. A name that does not match stays without a
-- count.
-- entries: { { names = { "Boar", ... }, lineProgress = { Boar = { cur, max } }, collectName = "Boar Meat" }, ... }
-- -> names, progressByName (name -> "2/10"), doneByName (name -> bool)
local mergeSet = {}
local mergeNames = {}
local mergeProgress = {}
local mergeDone = {}

local function clearMerge(t)
    for key in pairs(t) do
        t[key] = nil
    end
end

local function lineProgressFor(entry, name)
    if not JustLevelFilter.KillProgressForName then
        return nil
    end
    local progress = JustLevelFilter.KillProgressForName(entry.lineProgress, name)
    if not progress and entry.collectName then
        progress = JustLevelFilter.KillProgressForName(entry.lineProgress, entry.collectName)
    end
    return progress
end

local function progressDone(progress)
    if type(progress) ~= "table" then
        return false
    end
    local cur, max = tonumber(progress.cur), tonumber(progress.max)
    return max and max > 0 and cur and cur >= max
end

local function mergeMobProgress(left, right)
    if not left then
        return right
    end
    if not right then
        return left
    end
    local leftDone = progressDone(left)
    local rightDone = progressDone(right)
    if leftDone and rightDone then
        return (tonumber(left.max) or 0) >= (tonumber(right.max) or 0) and left or right
    end
    if leftDone then
        return right
    end
    if rightDone then
        return left
    end
  return (tonumber(left.max) or 0) >= (tonumber(right.max) or 0) and left or right
end

function JustLevelFilter.MergeCampNames(entries)
    clearMerge(mergeSet)
    for i = #mergeNames, 1, -1 do
        mergeNames[i] = nil
    end
    clearMerge(mergeProgress)
    clearMerge(mergeDone)
    local set, names, progressByName, doneByName = mergeSet, mergeNames, mergeProgress, mergeDone
    for i = 1, #(entries or {}) do
        local entry = entries[i]
        local list = entry and entry.names
        if type(list) == "table" then
            for j = 1, #list do
                local name = list[j]
                if type(name) == "string" and name ~= "" then
                    local progress = lineProgressFor(entry, name)
                    if not set[name] then
                        set[name] = true
                        names[#names + 1] = name
                        local text = JustLevelFilter.KillProgressText(progress)
                        if text then
                            progressByName[name] = text
                        end
                        doneByName[name] = progressDone(progress)
                    elseif progress then
                        local priorText = progressByName[name]
                        local prior
                        if priorText then
                            local a, b = priorText:match("^(%d+)%s*/%s*(%d+)$")
                            prior = { cur = tonumber(a), max = tonumber(b) }
                        end
                        local merged = mergeMobProgress(prior, progress)
                        local text = JustLevelFilter.KillProgressText(merged)
                        if text then
                            progressByName[name] = text
                        end
                        doneByName[name] = progressDone(merged)
                    end
                end
            end
        end
    end
    return names, progressByName, doneByName
end

-- First Questie npc id for each camp mob name. Later camps keep the first id
-- so overlapping kill/collect steps share one portrait lookup.
function JustLevelFilter.CampNpcIds(steps)
    local byName = {}
    for i = 1, #(steps or {}) do
        local targets = steps[i] and steps[i].targets
        if type(targets) == "table" then
            for j = 1, #targets do
                local target = targets[j]
                local name = target and target.name
                local npcId = tonumber(target and target.npcId)
                if type(name) == "string" and name ~= "" and npcId and npcId > 0 and not byName[name] then
                    byName[name] = npcId
                end
            end
        end
    end
    return byName
end

-- A finished objective does not keep its mobs or NPC in the target window.
-- A turn-in still does: handing the quest in is the work that is left.
-- A multi-objective card still needs targets while any log line is open, even
-- when this stop's own count is already full.
function JustLevelFilter.StepNeedsTarget(step)
    if type(step) ~= "table" or step.skipped or step.objectiveDone then
        return false
    end
    local lines = step.questObjectives
    if type(lines) == "table" and #lines >= 2 then
        for i = 1, #lines do
            local line = lines[i]
            if type(line) == "table" and not line.finished then
                local progress = line.progress
                local cur = progress and tonumber(progress.cur)
                local max = progress and tonumber(progress.max)
                if not cur or not max or max <= 0 or cur < max then
                    return true
                end
            end
        end
        return false
    end
    local progress = step.progress
    local cur = progress and tonumber(progress.cur)
    local max = progress and tonumber(progress.max)
    if cur and max and max > 0 and cur >= max then
        return false
    end
    return true
end

-- Bags (and optional bank) for an item id. Forever documents C_Item.GetItemCount;
-- the global GetItemCount is missing there, so prefer C_Item and fall back.
function JustLevelFilter.ItemCount(itemId, includeBank)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 then
        return 0
    end
    includeBank = includeBank and true or false
    if C_Item and C_Item.GetItemCount then
        local ok, count = pcall(C_Item.GetItemCount, itemId, includeBank)
        if ok then
            count = tonumber(count) or 0
            if count < 0 then
                count = 0
            end
            return count
        end
    end
    if GetItemCount then
        local ok, count = pcall(GetItemCount, itemId, includeBank)
        if ok then
            count = tonumber(count) or 0
            if count < 0 then
                count = 0
            end
            return count
        end
    end
    return 0
end

-- True when an ItemIcon / GetItemIcon result can be passed to SetTexture.
-- Forever's C_Item.GetItemIconByID sometimes returns 0 for Unique quest tools
-- (Digging Claw) before the icon is cached; 0 is truthy in Lua and blanks the
-- Target Pane Items row while GetItemIcon still returns a usable path.
function JustLevelFilter.UsableItemIcon(icon)
    if type(icon) == "number" then
        return icon > 0
    end
    return type(icon) == "string" and icon ~= ""
end

-- Texture path for an item id. Forever prefers C_Item.GetItemIconByID.
function JustLevelFilter.ItemIcon(itemId)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 then
        return nil
    end
    if C_Item and C_Item.GetItemIconByID then
        local ok, icon = pcall(C_Item.GetItemIconByID, itemId)
        if ok and JustLevelFilter.UsableItemIcon(icon) then
            return icon
        end
    end
    if GetItemIcon then
        local ok, icon = pcall(GetItemIcon, itemId)
        if ok and JustLevelFilter.UsableItemIcon(icon) then
            return icon
        end
    end
    return nil
end

-- Have/need for a kill row ("2/10"). Explicit counts and the objective line
-- both contribute ("Kurzen Commando slain: 2/10"). When they disagree, keep
-- the higher fulfilled count so a stale numFulfilled of 0 cannot wipe a
-- "5/6" line during BAG_UPDATE / loot sync before the log settles.
function JustLevelFilter.ObjectiveProgress(cur, max, text)
    cur, max = tonumber(cur), tonumber(max)
    local have, need
    if type(text) == "string" then
        have, need = text:match("(%d+)%s*/%s*(%d+)")
        have, need = tonumber(have), tonumber(need)
    end
    if not cur then cur = have end
    if not max then max = need end
    if cur and have and have > cur then
        cur = have
    end
    if max and need and need > max then
        max = need
    end
    if not max or max <= 0 then
        return nil
    end
    cur = cur or 0
    if cur < 0 then cur = 0 end
    if cur > max then cur = max end
    return { cur = math.floor(cur), max = math.floor(max) }
end

-- A log line is done when the client marks it finished or the count is full.
-- Forever sometimes publishes 1/1 before finished=true.
function JustLevelFilter.ObjectiveLineDone(obj)
    if type(obj) ~= "table" then
        return false
    end
    if obj.finished then
        return true
    end
    local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
    return progress and progress.cur >= progress.max or false
end

-- Every listed objective is done, so the quest is ready to hand to its NPC.
-- An empty list is not done: the log may not have published objectives yet.
function JustLevelFilter.ObjectivesComplete(list)
    if type(list) ~= "table" or #list == 0 then
        return false
    end
    for i = 1, #list do
        local obj = list[i]
        if type(obj) ~= "table" then
            return false
        end
        if not obj.finished then
            local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
            if not progress or progress.cur < progress.max then
                return false
            end
        end
    end
    return true
end

function JustLevelFilter.KillProgressText(progress)
    if type(progress) ~= "table" then
        return nil
    end
    local cur, max = tonumber(progress.cur), tonumber(progress.max)
    if not cur or not max or max <= 0 then
        return nil
    end
    return string.format("%d/%d", math.floor(cur), math.floor(max))
end

-- Index each quest-log line by the creature or item it names. Targets paints
-- those counts. A single objective line is enough.
function JustLevelFilter.QuestLineProgress(lines)
    if type(lines) ~= "table" or #lines < 1 then
        return nil
    end
    local byName, any = {}, false
    for i = 1, #lines do
        local line = lines[i]
        if type(line) == "table" then
            local progress = line.progress
            if type(progress) ~= "table" then
                progress = JustLevelFilter.ObjectiveProgress(line.numFulfilled, line.numRequired, line.text or line.detail)
            end
            if type(progress) == "table" then
                local killName = JustLevelFilter.KillTargetName(line.text)
                    or JustLevelFilter.KillTargetName(line.detail)
                local label = JustLevelFilter.ObjectiveLabel(line.detail or line.text)
                if type(killName) == "string" and killName ~= "" and not byName[killName] then
                    byName[killName] = progress
                    any = true
                end
                if type(label) == "string" and label ~= "" and not byName[label] then
                    byName[label] = progress
                    any = true
                end
            end
        end
    end
    if not any then
        return nil
    end
    return byName
end

-- Collect camps share one drop-item line. The item name is how Targets
-- matches that line when the creature name is not on the quest log.
function JustLevelFilter.CampCollectName(step)
    if type(step) ~= "table" or step.kind ~= "item" then
        return nil
    end
    local name = step.collectItemName
    if type(name) == "string" and name ~= "" then
        return name
    end
    return JustLevelFilter.ObjectiveLabel(step.detail)
end

local function sameKillName(left, right)
    if type(left) ~= "string" or type(right) ~= "string" or left == "" or right == "" then
        return false
    end
    if left == right then
        return true
    end
    return left .. "s" == right or right .. "s" == left
end

function JustLevelFilter.KillProgressForName(byName, name)
    if type(byName) ~= "table" or type(name) ~= "string" or name == "" then
        return nil
    end
    if byName[name] then
        return byName[name]
    end
    for lineName, progress in pairs(byName) do
        if sameKillName(name, lineName) then
            return progress
        end
    end
    return nil
end

-- Strip the "2/10" and trailing "slain" so the pane can show "2/10 Lean Wolf Flank".
-- Color codes come off first. A finished green "|cff73edb81/1 Name|r" would
-- otherwise lose "81/1" as if it were the count, and the pin would print "|cff73edb".
function JustLevelFilter.ObjectiveLabel(text)
    if type(text) ~= "string" then
        return nil
    end
    local label = text
    label = label:gsub("|c%x%x%x%x%x%x%x%x", "")
    label = label:gsub("|r", "")
    label = label:gsub("|H.-|h(.-)|h", "%1")
    label = label:gsub("%d+%s*/%s*%d+", " ")
    label = label:gsub("%s*:%s*", " ")
    label = label:gsub("%s+[Ss]lain%s*$", "")
    label = label:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if label == "" then
        return nil
    end
    return label
end

-- The quest log often ends an objective with a return. That return is not
-- another goal, and leaving it on the card paints a blank row.
function JustLevelFilter.TrimObjectiveText(text)
    if type(text) ~= "string" then
        return nil
    end
    local clean = text:gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then
        return nil
    end
    return clean
end

function JustLevelFilter.ObjectiveDetail(text, progress)
    local counts = JustLevelFilter.KillProgressText(progress)
    local label = JustLevelFilter.ObjectiveLabel(text)
    if counts and label then
        return counts .. " " .. label
    end
    if counts then
        return counts
    end
    return JustLevelFilter.TrimObjectiveText(text)
end

-- Every quest-log objective, in log order, including ones this stop is not
-- walking to. A finished count stays on the list so the card matches the log.
function JustLevelFilter.FormatObjectiveLines(objectives)
    if type(objectives) ~= "table" then
        return nil
    end
    local lines = {}
    for i = 1, #objectives do
        local obj = objectives[i]
        local text, progress, finished
        if type(obj) == "string" then
            text = obj
        elseif type(obj) == "table" then
            text = obj.text or obj.detail
            progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, text)
            finished = obj.finished and true or false
            if not finished and progress and progress.max > 0 and progress.cur >= progress.max then
                finished = true
            end
        end
        local detail = JustLevelFilter.ObjectiveDetail(text, progress)
        if detail and detail ~= "" then
            local itemId = type(obj) == "table" and tonumber(obj.itemId) or nil
            if itemId and itemId <= 0 then
                itemId = nil
            end
            lines[#lines + 1] = {
                detail = detail,
                progress = progress,
                finished = finished and true or false,
                text = text,
                itemId = itemId,
            }
        end
    end
    if #lines == 0 then
        return nil
    end
    return lines
end

function JustLevelFilter.ObjectiveLinesStamp(lines)
    if type(lines) ~= "table" then
        return ""
    end
    local parts = {}
    for i = 1, #lines do
        local line = lines[i]
        if type(line) == "table" then
            parts[#parts + 1] = (line.finished and "1|" or "0|") .. (line.detail or "")
        end
    end
    return table.concat(parts, "\n")
end

-- Finished counts are green. Open counts stay in the card's detail color.
-- A trailing return is dropped so the card does not grow a blank row.
function JustLevelFilter.ObjectiveLineText(line)
    if type(line) == "string" then
        return JustLevelFilter.TrimObjectiveText(line)
    end
    if type(line) ~= "table" then
        return nil
    end
    local detail = JustLevelFilter.TrimObjectiveText(line.detail)
    if not detail then
        return nil
    end
    if line.finished then
        return "|cff73edb8" .. detail .. "|r"
    end
    return detail
end

-- How far the player must move before the route is scored from the new spot.
JustLevelFilter.RELOCATE_YARDS = 100
-- Walking rescores stops inside this range. Farther ones wait for a quest accept.
JustLevelFilter.NEAR_YARDS = 200

-- Stormwind Keep reports another map, or no pin at all, while you stand on the
-- king. A new reading has to stay put before it replaces the spot the route
-- was scored from. One flicker does not.
local STABLE_READS = 3
local stableSpot
local stablePending
local stablePendingAt

local scratchSpot = {}
local pendingSpot = {}

local function fillSpot(dest, spot)
    dest.map = spot and spot.map or nil
    dest.x = spot and spot.x or 0
    dest.y = spot and spot.y or 0
    dest.wx = spot and spot.wx or nil
    dest.wy = spot and spot.wy or nil
    dest.continent = spot and spot.continent or nil
    return dest
end

local function copySpot(spot)
    if type(spot) ~= "table" then
        return nil
    end
    return fillSpot({}, spot)
end

-- World yards, when both pins have them on the same continent.
local function spotYards(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return nil
    end
    if type(a.wx) ~= "number" or type(a.wy) ~= "number" or type(b.wx) ~= "number" or type(b.wy) ~= "number" then
        return nil
    end
    if a.continent and b.continent and a.continent ~= b.continent then
        return nil
    end
    local dx = a.wx - b.wx
    local dy = a.wy - b.wy
    return math.sqrt(dx * dx + dy * dy)
end

local function spotFixed(spot)
    if type(spot) ~= "table" then
        return false
    end
    if type(spot.wx) == "number" and type(spot.wy) == "number" then
        return true
    end
    return type(spot.x) == "number" and type(spot.y) == "number" and (spot.x ~= 0 or spot.y ~= 0)
end

local function absDelta(a, b)
    local d = (tonumber(a) or 0) - (tonumber(b) or 0)
    if d < 0 then
        d = -d
    end
    return d
end

-- Still the same place. A keep that flips between the city map and the
-- continent, or drops the pin, is not a walk.
local function spotSettled(previous, spot)
    if type(previous) ~= "table" or type(spot) ~= "table" then
        return false
    end
    if not spotFixed(spot) then
        return not spot.map or spot.map == previous.map
    end
    local yards = spotYards(previous, spot)
    if yards then
        return yards < (JustLevelFilter.RELOCATE_YARDS or 100)
    end
    if previous.map and spot.map == previous.map then
        return absDelta(previous.x, spot.x) < 0.002 and absDelta(previous.y, spot.y) < 0.002
    end
    return false
end

local function sameReading(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or a.map ~= b.map then
        return false
    end
    if type(a.wx) == "number" and type(b.wx) == "number" then
        local dx = a.wx - b.wx
        local dy = (a.wy or 0) - (b.wy or 0)
        return dx * dx + dy * dy < 0.25
    end
    return absDelta(a.x, b.x) < 0.0001 and absDelta(a.y, b.y) < 0.0001
end

local function nowSeconds()
    if type(GetTime) ~= "function" then
        return nil
    end
    local ok, value = pcall(GetTime)
    if ok and type(value) == "number" then
        return value
    end
    return nil
end

function JustLevelFilter.ResetPlayerSpot()
    stableSpot = nil
    stablePending = nil
    stablePendingAt = nil
end

-- The spot the route should trust. `spot` is this frame's raw pin.
local function adoptScratch()
    stableSpot = copySpot(scratchSpot)
    return stableSpot
end

function JustLevelFilter.NotePlayerSpot(spot)
    if spot ~= scratchSpot then
        fillSpot(scratchSpot, spot)
    end
    spot = scratchSpot
    if not stableSpot then
        stablePending = nil
        stablePendingAt = nil
        return adoptScratch()
    end
    -- The position API just woke up. Take the first real pin.
    if spotFixed(spot) and not spotFixed(stableSpot) then
        stablePending = nil
        stablePendingAt = nil
        return adoptScratch()
    end
    if spotSettled(stableSpot, spot) then
        stablePending = nil
        stablePendingAt = nil
        return stableSpot
    end
    local now = nowSeconds()
    if stablePending and sameReading(pendingSpot, spot) then
        -- Build and the relocation check can both read the pin in one frame.
        if now and stablePendingAt and (now - stablePendingAt) < 0.01 then
            return stableSpot
        end
        stablePending.reads = (stablePending.reads or 1) + 1
        stablePendingAt = now
        if stablePending.reads >= STABLE_READS then
            stablePending = nil
            stablePendingAt = nil
            return adoptScratch()
        end
        return stableSpot
    end
    fillSpot(pendingSpot, spot)
    stablePending = stablePending or { reads = 1 }
    stablePending.spot = pendingSpot
    stablePending.reads = 1
    stablePendingAt = now
    return stableSpot
end

local function readPlayerSpot()
    local spot = fillSpot(scratchSpot, nil)
    if not (C_Map and C_Map.GetBestMapForUnit) then
        return spot
    end
    local okMap, map = pcall(C_Map.GetBestMapForUnit, "player")
    if not okMap then
        return spot
    end
    spot.map = map
    if not (map and C_Map.GetPlayerMapPosition) then
        return spot
    end
    local okPos, pos = pcall(C_Map.GetPlayerMapPosition, map, "player")
    if not okPos or not pos then
        return spot
    end
    local x, y
    if pos.GetXY then
        x, y = pos:GetXY()
    else
        x, y = pos.x, pos.y
    end
    spot.x = x or 0
    spot.y = y or 0
    if not (C_Map.GetWorldPosFromMapPos and pos) then
        return spot
    end
    local okWorld, continent, world = pcall(C_Map.GetWorldPosFromMapPos, map, pos)
    if okWorld and type(world) == "table" then
        spot.continent = continent
        spot.wx = world.x or world[1]
        spot.wy = world.y or world[2]
    end
    return spot
end

function JustLevelFilter.PlayerSpot()
    return JustLevelFilter.NotePlayerSpot(readPlayerSpot())
end

-- The pin from this frame, without waiting for the stable spot to catch up.
function JustLevelFilter.LivePlayerSpot()
    return copySpot(readPlayerSpot())
end

-- While the beam is still searching, the list already on screen stays put.
-- A partial route changes every slice, so painting it makes the log bounce
-- even when the player is standing still.
-- That list has to be the guide being scored. Opening a dungeon or a profession
-- and coming back to Leveling must not leave the other guide on screen.
-- savedSteps is the last list that guide showed, for when the screen is a
-- different guide. Without one, the score's own steps show instead.
function JustLevelFilter.ShownRoute(currentSteps, currentMeta, nextSteps, nextMeta, savedSteps, savedMeta)
    if type(nextMeta) ~= "table" or not nextMeta.routing then
        return nextSteps, nextMeta
    end
    local nextGuide = nextMeta.guide
    local currentGuide = type(currentMeta) == "table" and currentMeta.guide or nil
    if type(currentGuide) == "string" and type(nextGuide) == "string" and currentGuide ~= nextGuide then
        currentSteps = savedSteps
        currentMeta = savedMeta
        local savedGuide = type(savedMeta) == "table" and savedMeta.guide or nil
        if savedGuide ~= nextGuide then
            return nextSteps, nextMeta
        end
    end
    -- Scan previews allocate an empty list on each resume. Keep the same
    -- placeholder on screen, but still report the current phase to Trace.
    if currentGuide == nextGuide and type(currentSteps) == "table" and not currentSteps[1]
        and type(nextSteps) == "table" and not nextSteps[1] then
        return currentSteps, nextMeta
    end
    if type(currentSteps) ~= "table" or not currentSteps[1] then
        return nextSteps, nextMeta
    end
    local held = {}
    if type(currentMeta) == "table" then
        for key, value in pairs(currentMeta) do
            held[key] = value
        end
    end
    held.note = nextMeta.note or "Scoring the best path."
    held.routing = true
    held.guide = nextGuide or held.guide
    if nextMeta.playerLevel then
        held.playerLevel = nextMeta.playerLevel
    end
    if nextMeta.scanning then
        held.scanning = true
        held.scanNote = nextMeta.scanNote
    else
        held.scanning = nil
        held.scanNote = nil
    end
    return currentSteps, held
end

-- Secure macros are capped at 255 characters. Drop the retry line when a long
-- name would overflow, and refuse anything that still does not fit.
local MACRO_LIMIT = 255

-- Skull is raid icon 8; star is 1. /tm is the client's marker command, and
-- !n puts the icon on without toggling it off. harm marks a kill; noharm
-- marks a friendly turn-in, pickup, or talk NPC. A dead target loses the
-- skull before the next mob is taken, including during combat.
local SKULL_MARK = "/tm [@target,harm,nodead] !8"
local CLEAR_DEAD_SKULL = "/tm [@target,dead] 0"
local STAR_MARK = "/tm [@target,noharm,nodead] !1"

-- Click the turn-in, pickup, or talk row to select that NPC and mark a
-- living friendly with a star.
function JustLevelFilter.NpcTargetMacro(name)
    name = macroName(name)
    if not name then
        return nil
    end
    local text = "/targetexact " .. name .. "\n" .. STAR_MARK
    if #text > MACRO_LIMIT then
        return "/targetexact " .. name
    end
    return text
end

-- Click a kill or collect-from-mob row to select that creature and mark a
-- living hostile with a skull (raid icon 8).
-- Without `keep`, clear the current target first so a failed /targetexact
-- cannot leave /tm marking the previous hostile (wrong skull). With `keep`,
-- skip the clear so a second press on the same name can cycle to the next.
function JustLevelFilter.HostileTargetMacro(name, keep)
    name = macroName(name)
    if not name then
        return nil
    end
    local lines = {}
    if not keep then
        lines[#lines + 1] = "/cleartarget"
    end
    lines[#lines + 1] = "/targetexact " .. name
    lines[#lines + 1] = SKULL_MARK
    local text = table.concat(lines, "\n")
    if #text > MACRO_LIMIT then
        return "/targetexact " .. name
    end
    return text
end

function JustLevelFilter.KillTargetMacro(name, keep)
    name = macroName(name)
    if not name then
        return nil
    end
    local function build(retry)
        local lines = {}
        if not keep then
            lines[#lines + 1] = CLEAR_DEAD_SKULL
            lines[#lines + 1] = "/cleartarget [nocombat][dead]"
        end
        lines[#lines + 1] = "/targetexact " .. name
        lines[#lines + 1] = "/cleartarget [dead]"
        if retry then
            lines[#lines + 1] = "/targetexact [noexists] " .. name
            lines[#lines + 1] = "/cleartarget [dead]"
        end
        lines[#lines + 1] = SKULL_MARK
        return table.concat(lines, "\n")
    end
    local text = build(true)
    if #text > MACRO_LIMIT then
        text = build(false)
    end
    if #text > MACRO_LIMIT then
        return nil
    end
    return text
end

-- A nameplate token is only valid for the click that read it. The stored
-- macro stays on the name.
function JustLevelFilter.KillPlateMacro(unit)
    if type(unit) ~= "string" or not unit:match("^nameplate%d+$") then
        return nil
    end
    local text = CLEAR_DEAD_SKULL .. "\n/cleartarget [nocombat][dead]\n/target " .. unit .. "\n/cleartarget [dead]\n" .. SKULL_MARK
    if #text > MACRO_LIMIT then
        return nil
    end
    return text
end

function JustLevelFilter.KillClick(name, unit, keep)
    if keep then
        return JustLevelFilter.KillTargetMacro(name, true)
    end
    return JustLevelFilter.KillPlateMacro(unit) or JustLevelFilter.KillTargetMacro(name, false)
end

-- A tagged mob keeps the skull until something clears it. Drop the mark
-- first, while it is still the target, then drop the target.
function JustLevelFilter.ReleaseTargetMacro()
    local text = "/tm [@target,harm,exists] 0\n/cleartarget [@target,exists]"
    if #text > MACRO_LIMIT then
        return nil
    end
    return text
end

-- Leave a tagged mob, then take a scanned plate and mark that one.
function JustLevelFilter.RetakeTargetMacro(unit)
    local plate = JustLevelFilter.KillPlateMacro(unit)
    local drop = JustLevelFilter.ReleaseTargetMacro()
    if not plate or not drop then
        return plate
    end
    local text = drop .. "\n" .. plate
    if #text > MACRO_LIMIT then
        return plate
    end
    return text
end

-- `plate` is a scanned unit that is still free to credit.
-- `denied` means the current target is this name and someone else tagged it.
function JustLevelFilter.KillPress(name, plate, denied, keep)
    if denied then
        if type(plate) == "string" and plate ~= "" then
            return JustLevelFilter.RetakeTargetMacro(plate) or JustLevelFilter.ReleaseTargetMacro()
        end
        return JustLevelFilter.ReleaseTargetMacro()
    end
    return JustLevelFilter.KillClick(name, (not keep) and plate or nil, keep and true or false)
end

-- Plain name targeting with no raid mark. Kill rows and the cycle key use
-- HostileTargetMacro / CycleTargetMacros instead when a skull is wanted.
function JustLevelFilter.TargetMacro(name)
    name = macroName(name)
    if not name then
        return nil
    end
    local text = "/targetexact " .. name
    if #text > MACRO_LIMIT then
        return nil
    end
    return text
end

-- Kill rows get a skull mark; friendly cycle rows use the same star mark as
-- the row's NpcTargetMacro click so the Cycle targets keybind stars NPCs.
-- Fresh clears first so the skull cannot stick to the prior target; keep
-- leaves the target so the same name can advance to the next match.
function JustLevelFilter.CycleTargetMacros(name, kill)
    if kill then
        local fresh = JustLevelFilter.HostileTargetMacro(name, false)
        if not fresh then
            return nil
        end
        local keep = JustLevelFilter.HostileTargetMacro(name, true) or fresh
        return fresh, keep
    end
    local macro = JustLevelFilter.NpcTargetMacro(name)
    if not macro then
        return nil
    end
    return macro, macro
end

-- The press at `index` targets that row. `previous` is the name the last
-- press targeted. The same name keeps the current body. `nextIndex` is the
-- following press, wrapping to the first row.
function JustLevelFilter.CycleTarget(names, index, previous)
    if type(names) ~= "table" or #names == 0 then
        return nil
    end
    index = math.floor(tonumber(index) or 1)
    if index < 1 or index > #names then
        index = 1
    end
    local name = names[index]
    if type(name) ~= "string" or name == "" then
        return nil
    end
    local nextIndex = index + 1
    if nextIndex > #names then
        nextIndex = 1
    end
    return {
        index = index,
        name = name,
        keep = previous == name,
        nextIndex = nextIndex,
    }
end

-- Runs after the secure click, once the current macro has fired. Prepares
-- the following row. A repeated name uses the keep macro. The wrap pre-body
-- must return a message (`return nil, true`) or this post snippet never runs.
JustLevelFilter.CYCLE_TARGET_AFTER = [[
if down and not self:GetAttribute("useOnKeyDown") then
    return
end
local count = self:GetAttribute("count") or 0
if count < 1 then
    return
end
local index = self:GetAttribute("index") or 1
if index < 1 or index > count then
    index = 1
end
local name = self:GetAttribute("name" .. index)
local nextIndex = index + 1
if nextIndex > count then
    nextIndex = 1
end
local nextName = self:GetAttribute("name" .. nextIndex)
local which = "fresh"
if name and name ~= "" and name == nextName then
    which = "keep"
end
local macro = self:GetAttribute(which .. nextIndex)
if macro and macro ~= "" then
    self:SetAttribute("macrotext", macro)
end
self:SetAttribute("index", nextIndex)
]]

-- Same advance as CYCLE_TARGET_AFTER, for gamepad code that cannot Button:Click
-- a SecureHandler-wrapped frame (Invalid 'header' frame handle).
function JustLevelFilter.AdvanceCycleButton(button, down)
    if not button or type(button.GetAttribute) ~= "function" then
        return
    end
    if down and not button:GetAttribute("useOnKeyDown") then
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    local count = button:GetAttribute("count") or 0
    if count < 1 then
        return
    end
    local index = button:GetAttribute("index") or 1
    if index < 1 or index > count then
        index = 1
    end
    local name = button:GetAttribute("name" .. index)
    local nextIndex = index + 1
    if nextIndex > count then
        nextIndex = 1
    end
    local nextName = button:GetAttribute("name" .. nextIndex)
    local which = "fresh"
    if name and name ~= "" and name == nextName then
        which = "keep"
    end
    local macro = button:GetAttribute(which .. nextIndex)
    if macro and macro ~= "" then
        button:SetAttribute("macrotext", macro)
    end
    button:SetAttribute("index", nextIndex)
end

local function hopSeconds(travel, from, to)
    local hop = travel(from, to)
    if type(hop) ~= "number" or hop < 0 then
        return 2400
    end
    return hop
end

local function workOf(step)
    local work = tonumber(step and step.workSeconds) or 60
    if work < 1 then work = 1 end
    return work
end

-- Greedy maximum XP per hour. `travel(from, to)` returns seconds.
-- `from` and `to` are places with whatever fields travel needs; steps are places too.
function JustLevelFilter.GreedyPath(candidates, origin, travel, limit)
    local pool = {}
    for i = 1, #candidates do
        pool[i] = candidates[i]
    end
    local path = {}
    local cursor = origin
    local totalXp, totalSeconds = 0, 0
    limit = limit or #pool
    while #path < limit and #pool > 0 do
        local bestAt, bestRate, bestXp, bestHop
        for i = 1, #pool do
            local step = pool[i]
            local hop = hopSeconds(travel, cursor, step)
            local seconds = hop + workOf(step)
            local xp = tonumber(step.xp) or 0
            if xp < 0 then xp = 0 end
            local rate = xp / seconds
            local take = false
            if not bestAt then
                take = true
            elseif rate > bestRate + 1e-9 then
                take = true
            elseif math.abs(rate - bestRate) <= 1e-9 and (xp > bestXp or (xp == bestXp and hop < bestHop)) then
                take = true
            end
            if take then
                bestAt, bestRate, bestXp, bestHop = i, rate, xp, hop
            end
        end
        local chosen = table.remove(pool, bestAt)
        chosen.hopSeconds = bestHop
        path[#path + 1] = chosen
        totalXp = totalXp + (tonumber(chosen.xp) or 0)
        totalSeconds = totalSeconds + bestHop + workOf(chosen)
        cursor = chosen
    end
    local perHour = 0
    if totalSeconds > 0 then
        perHour = (totalXp / totalSeconds) * 3600
    end
    return path, perHour
end

-- Nearest-neighbor order. A dungeon guide walks its pickups this way.
function JustLevelFilter.NearestPath(candidates, origin, travel, limit)
    local pool = {}
    for i = 1, #candidates do
        pool[i] = candidates[i]
    end
    local path = {}
    local cursor = origin
    limit = limit or #pool
    while #path < limit and #pool > 0 do
        local bestAt, bestHop
        for i = 1, #pool do
            local hop = hopSeconds(travel, cursor, pool[i])
            if not bestAt or hop < bestHop then
                bestAt, bestHop = i, hop
            end
        end
        local chosen = table.remove(pool, bestAt)
        chosen.hopSeconds = bestHop
        path[#path + 1] = chosen
        cursor = chosen
    end
    return path
end

-- The steps nearest to `origin`, then walked in nearest-neighbor order.
-- The first step is the closest quest. `limit` caps how many are kept.
function JustLevelFilter.ClosestSteps(candidates, origin, travel, limit)
    if type(candidates) ~= "table" then
        return {}
    end
    limit = tonumber(limit) or #candidates
    if limit < 1 then
        return {}
    end
    local scored = {}
    for i = 1, #candidates do
        local step = candidates[i]
        scored[#scored + 1] = {
            step = step,
            hop = hopSeconds(travel, origin, step),
            questId = tonumber(step and step.questId) or 0,
        }
    end
    table.sort(scored, function(a, b)
        if a.hop == b.hop then
            return a.questId < b.questId
        end
        return a.hop < b.hop
    end)
    local pool = {}
    for i = 1, math.min(limit, #scored) do
        pool[i] = scored[i].step
    end
    return JustLevelFilter.NearestPath(pool, origin, travel, #pool)
end

local function placeAt(path, origin, index)
    if index <= 0 then
        return origin
    end
    return path[index]
end

local function cheapestInsert(path, origin, detour, travel, onStep)
    local bestExtra, bestPos = math.huge, 1
    local n = #path
    for insertAt = 1, n + 1 do
        local prev = placeAt(path, origin, insertAt - 1)
        local nxt = path[insertAt]
        local extra
        if nxt then
            extra = hopSeconds(travel, prev, detour) + hopSeconds(travel, detour, nxt) - hopSeconds(travel, prev, nxt)
        else
            extra = hopSeconds(travel, prev, detour)
        end
        if extra < 0 then extra = 0 end
        if extra < bestExtra then
            bestExtra, bestPos = extra, insertAt
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    return bestExtra, bestPos
end

-- A quest left the log, or it should leave the pane.
-- "logged" drops in-log rows and leaves a pickup you have not accepted.
-- "all" drops every row of that quest that is not skipped.
function JustLevelFilter.DropQuestSteps(steps, questId, mode)
    questId = tonumber(questId) or 0
    if questId <= 0 or type(steps) ~= "table" then
        return steps or {}, false
    end
    local kept = {}
    local dropped = false
    for i = 1, #steps do
        local step = steps[i]
        local match = type(step) == "table" and step.questId == questId and not step.skipped
        if match and mode == "logged" then
            match = step.inLog and true or false
        end
        if match then
            dropped = true
        else
            kept[#kept + 1] = step
        end
    end
    if not dropped then
        return steps, false
    end
    return kept, true
end

-- A flight path this character just learned should leave the pane now.
function JustLevelFilter.DropFlightSteps(steps, flightNode)
    flightNode = tonumber(flightNode) or 0
    if flightNode <= 0 or type(steps) ~= "table" then
        return steps or {}, false
    end
    local key = "flight:" .. flightNode
    local kept = {}
    local dropped = false
    for i = 1, #steps do
        local step = steps[i]
        local match = type(step) == "table" and not step.skipped and step.kind == "flight"
            and (tonumber(step.flightNode) == flightNode or step.key == key)
        if match then
            dropped = true
        else
            kept[#kept + 1] = step
        end
    end
    if not dropped then
        return steps, false
    end
    return kept, true
end

-- The log gained a quest. The pickup row leaves. Each new stop, already in
-- quest order, sits where it adds the least walk and never ahead of the
-- previous stop of that quest. Skipped rows stay at the end.
function JustLevelFilter.SpliceLoggedQuest(steps, stops, origin, travel)
    if type(stops) ~= "table" or #stops == 0 then
        return steps or {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    if type(origin) ~= "table" then
        origin = {}
    end
    local questId = tonumber(stops[1] and stops[1].questId) or 0
    local active, held = {}, {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and step.skipped then
            held[#held + 1] = step
        elseif questId > 0 and type(step) == "table" and step.questId == questId then
            -- The new stops replace the pickup and any earlier rows.
        else
            active[#active + 1] = step
        end
    end
    local floorAt = 1
    for s = 1, #stops do
        local _, pos = cheapestInsert(active, origin, stops[s], travel)
        if pos < floorAt then
            pos = floorAt
        end
        if pos < 1 then
            pos = 1
        elseif pos > #active + 1 then
            pos = #active + 1
        end
        table.insert(active, pos, stops[s])
        floorAt = pos + 1
    end
    for i = 1, #held do
        active[#active + 1] = held[i]
    end
    return active
end

-- Shortest Path Forever refuses the whole route when one stop is not a place
-- it can draw. A held stop that names its quest also arrives on the client's
-- quest blob, which is the whole objective area, so the arrow hides while the
-- pin is still ahead. The radius is the arrival, and the quest id stays off.
local function finiteNumber(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function wholeId(value)
    return finiteNumber(value) and value >= 1 and value % 1 == 0
end

local function unitFraction(value)
    if not finiteNumber(value) then
        return nil
    end
    if value > 1 then
        value = value / 100
    end
    if value < 0 or value > 1.02 then
        return nil
    end
    if value > 1 then
        return 1
    end
    return value
end

local function idList(list)
    if type(list) ~= "table" then
        return nil
    end
    local copy = {}
    for i = 1, #list do
        if wholeId(list[i]) then
            copy[#copy + 1] = list[i]
        end
    end
    if #copy == 0 then
        return nil
    end
    return copy
end

-- Quest-log task name. A level is appended when the quest-log option is on.
function JustLevelFilter.TaskName(title, questLevel, showLevel)
    if type(title) ~= "string" or title == "" then
        return nil
    end
    if not showLevel then
        return title
    end
    local level = tonumber(questLevel)
    if not level then
        return title
    end
    return title .. " (" .. tostring(math.floor(level)) .. ")"
end

-- The map pin is named for the work at this step: kill the boars, turn the
-- quest in, train the rank. The quest-log task name sits on the tooltip.
-- A live 2/10 is left off, so a kill does not rename the pin. The trainer's
-- name is not the task.
function JustLevelFilter.PinLabel(step, showLevel)
    if type(step) ~= "table" then
        return nil, nil
    end
    local task = JustLevelFilter.TaskName(step.title, step.questLevel, showLevel)
    local work
    -- A gather card lists every material. The pin names the one still missing.
    if step.gatherQuest and JustLevelGuides and JustLevelGuides.GatherPinText then
        work = JustLevelGuides.GatherPinText(step.gatherQuest)
    end
    if not work then
        work = JustLevelFilter.ObjectiveLabel(step.detail)
    end
    if work and task and work == task then
        work = nil
    end
    if work then
        return work, task
    end
    if task then
        return task, nil
    end
    if type(step.routeTitle) == "string" and step.routeTitle ~= "" then
        return step.routeTitle, nil
    end
    return nil, nil
end

function JustLevelFilter.RouteStop(step, showLevel, keepSkipped)
    if type(step) ~= "table" or (step.skipped and not keepSkipped) then
        return nil
    end
    -- Using a quest item happens where you stand. It is not a place to walk to.
    if step.activateItem then
        return nil
    end
    -- A pin inside an instance is not a world stop. One of those makes
    -- Shortest Path Forever refuse the whole route. The guide still lists it.
    if step.insideDungeon then
        return nil
    end
    if not wholeId(step.map) and JustLevelData and JustLevelData.PlaceOf then
        JustLevelData.PlaceOf(step)
    end
    if not wholeId(step.map) then
        return nil
    end
    local x, y = unitFraction(step.x), unitFraction(step.y)
    if not x or not y then
        return nil
    end
    local stop = { map = step.map, x = x, y = y }
    local title, tooltip = JustLevelFilter.PinLabel(step, showLevel)
    if title then
        stop.title = title
    end
    if tooltip then
        stop.tooltip = tooltip
    end
    if type(step.stopKind) == "string" and step.stopKind ~= "" then
        stop.kind = step.stopKind
    end
    if step.hold == true then
        stop.hold = true
        if finiteNumber(step.radius) and step.radius >= 0 then
            stop.radius = step.radius
        end
    elseif wholeId(step.questId) then
        stop.questID = step.questId
    end
    if wholeId(step.npcId) then
        stop.npc = step.npcId
    end
    local handins = idList(step.handins)
    if handins then
        stop.handins = handins
    end
    return stop
end

-- Navigate to a quest you have not accepted walks to the pickup. The walked
-- route still skips an indoor pin; a manual Navigate may use that pin.
-- The quest id stays off so pathing follows the coordinates, not a quest
-- waypoint the log does not have yet.
function JustLevelFilter.PickupNavigateStop(step, showLevel)
    if type(step) ~= "table" or step.activateItem then
        return nil
    end
    if step.kind ~= "pickup" and step.kind ~= "talk" then
        return nil
    end
    if not wholeId(step.map) and JustLevelData and JustLevelData.PlaceOf and not step.skipped then
        JustLevelData.PlaceOf(step)
    end
    if not wholeId(step.map) then
        return nil
    end
    local x, y = unitFraction(step.x), unitFraction(step.y)
    if not x or not y then
        return nil
    end
    local stop = { map = step.map, x = x, y = y, kind = "pickup" }
    local title, tooltip = JustLevelFilter.PinLabel(step, showLevel)
    if title then
        stop.title = title
    end
    if tooltip then
        stop.tooltip = tooltip
    end
    if wholeId(step.npcId) then
        stop.npc = step.npcId
    end
    return stop
end

-- The pickup card for this quest, when the pane still lists one.
function JustLevelFilter.NavigatePickupStep(step, steps)
    if type(step) ~= "table" then
        return nil
    end
    if (step.kind == "pickup" or step.kind == "talk") and not step.activateItem then
        return step
    end
    local questId = step.questId
    if type(questId) ~= "number" or type(steps) ~= "table" then
        return nil
    end
    for i = 1, #steps do
        local other = steps[i]
        if type(other) == "table" and other.questId == questId
            and (other.kind == "pickup" or other.kind == "talk") and not other.activateItem then
            return other
        end
    end
    return nil
end

function JustLevelFilter.RouteStops(steps, limit, showLevel)
    local stops = {}
    if type(steps) ~= "table" then
        return stops
    end
    if limit == nil then
        limit = 8
        -- A profession guide lists every rank through 300. The arrow stays on the next one.
        local first = steps[1]
        if first and type(first.guide) == "string" and string.sub(first.guide, 1, 5) == "prof-" then
            limit = 1
        end
    end
    limit = math.floor(tonumber(limit) or 8)
    if limit < 1 then
        return stops
    end
    -- A quest item you still have to use keeps the door off the route.
    -- Other pickups stay, so you can gather them, and the entrance waits.
    local holding = JustLevelFilter.HoldingStarter(steps)
    for i = 1, #steps do
        local step = steps[i]
        if holding and type(step) == "table" and step.kind == "enter" then
            break
        end
        local stop = JustLevelFilter.RouteStop(step, showLevel)
        if stop then
            stops[#stops + 1] = stop
            if #stops >= limit then
                break
            end
        end
    end
    return stops
end

-- Insert dungeon pickups where the extra travel stays under capSeconds.
-- The XP-per-hour order of the world steps is kept; pickups are detours.
function JustLevelFilter.SpliceDetours(path, detours, origin, travel, capSeconds, onStep)
    local result = {}
    for i = 1, #path do
        result[i] = path[i]
    end
    local pending = {}
    for i = 1, #detours do
        pending[i] = detours[i]
    end
    capSeconds = tonumber(capSeconds) or 0
    local guard = #pending + 1
    while guard > 0 and #pending > 0 do
        guard = guard - 1
        local bestIndex, bestExtra, bestPos
        for i = 1, #pending do
            local extra, pos = cheapestInsert(result, origin, pending[i], travel, onStep)
            if extra <= capSeconds and (not bestExtra or extra < bestExtra) then
                bestIndex, bestExtra, bestPos = i, extra, pos
            end
        end
        if not bestIndex then
            break
        end
        table.insert(result, bestPos, table.remove(pending, bestIndex))
    end
    return result
end

-- Turn-ins this close count as one stop, so handing several in at a camp
-- does not pay the walk between them twice.
JustLevelFilter.SAME_PLACE_SECONDS = 45
-- Objectives inside this many yards share one stop.
JustLevelFilter.CLUSTER_YARDS = 100
-- The same radius as travel seconds, at run speed, for a score that has no yards.
JustLevelFilter.CLUSTER_SECONDS = JustLevelFilter.CLUSTER_YARDS / JustLevelFilter.RUN_YARDS_PER_SECOND
-- Turn-ins inside this radius hand in together instead of walking back after each one.
JustLevelFilter.HUB_YARDS = 80
-- Rolling chain horizon: up to three turn-ins ahead of the active quest.
JustLevelFilter.LOOKAHEAD_TURNINS = 3
-- Precedence-constrained beam. Width stays in 6–10; 8 is the default.
JustLevelFilter.BEAM_WIDTH = 8
JustLevelFilter.BEAM_WIDTH_MIN = 6
JustLevelFilter.BEAM_WIDTH_MAX = 10
-- Leveling-route order: travel time (default), experience per travel, or nearest.
JustLevelFilter.ROUTE_STRATEGY_TRAVEL = "travel"
JustLevelFilter.ROUTE_STRATEGY_XP = "xpTravel"
JustLevelFilter.ROUTE_STRATEGY_NEAREST = "nearest"
JustLevelFilter.ROUTE_STRATEGY_CHOICES = {
    {
        id = "travel",
        label = "Travel Time Saver",
        aliases = { "travel", "time", "saver", "travel time", "travel time saver" },
    },
    {
        id = "xpTravel",
        label = "Exp / Travel Time",
        aliases = { "xp", "exp", "xptravel", "xp travel", "exp travel", "experience" },
    },
    {
        id = "nearest",
        label = "Nearest objective",
        aliases = { "nearest", "near", "closest", "nearest objective" },
    },
}
-- One slice of the quest scan, the travel matrix, or the search.
-- WoW's Lua budget is about 3–5 ms a frame. A newer request waits
-- until the slice already running finishes, then takes its place.
JustLevelFilter.FRAME_BUDGET_MS = 4
-- Trace counts equality as an overrun. Leave time for the last unit of work
-- and the return from the coroutine before Rebuild records the whole slice.
JustLevelFilter.SLICE_BUDGET_MS = JustLevelFilter.FRAME_BUDGET_MS - 0.5
-- Debug prints one of these beside the timing, so a hitch has a name.
-- The same score keeps its name across slices. The list repeats with a number.
JustLevelFilter.RECALC_NAMES = {
    "Bramble", "Cedar", "Flint", "Moss", "Pebble",
    "Lark", "Thistle", "Otter", "Quartz", "Yarrow",
    "Badger", "Spruce", "Cinder", "Willow", "Heron",
    "Moth", "Brook", "Aspen", "Newt", "Copper",
}

function JustLevelFilter.RecalcName(index)
    local names = JustLevelFilter.RECALC_NAMES
    local count = type(names) == "table" and #names or 0
    if count < 1 then
        return "Recalc"
    end
    index = math.floor(tonumber(index) or 1)
    if index < 1 then
        index = 1
    end
    local name = names[((index - 1) % count) + 1]
    local round = math.floor((index - 1) / count) + 1
    if round == 1 then
        return name
    end
    return name .. " " .. tostring(round)
end

-- "Bramble took 49.2 ms." A slice note is added in parentheses.
-- The time is always printed, including when a score finishes with no note.
-- A slice at or over the frame budget adds "(too high)" after that.
function JustLevelFilter.RecalcLine(name, ms, note)
    local who = name
    if type(who) ~= "string" or who == "" then
        who = "Recalculation"
    end
    local taken = tonumber(ms)
    if not taken then
        taken = 0
    end
    local high = ""
    if taken >= JustLevelFilter.FRAME_BUDGET_MS then
        high = " (too high)"
    end
    if note then
        return string.format("%s took %.1f ms (%s)%s.", who, taken, note, high)
    end
    return string.format("%s took %.1f ms%s.", who, taken, high)
end

-- Clickable chat text for one stored report. The id is the link payload.
function JustLevelFilter.DebugLink(id)
    id = math.floor(tonumber(id) or 0)
    if id < 1 then
        return ""
    end
    return "|cff88ccff|Hjustlevel:" .. id .. "|h[copy]|h|r"
end

-- The id from a clicked chat link. Item links and other payloads stay nil.
-- Forever may pass the bare payload or the full colored |H...|h string.
function JustLevelFilter.DebugLinkId(link)
    if type(link) ~= "string" then
        return nil
    end
    local id = string.match(link, "^justlevel:(%d+)$")
    if not id then
        id = string.match(link, "|Hjustlevel:(%d+)|h")
    end
    id = tonumber(id)
    if not id or id < 1 then
        return nil
    end
    return id
end

-- The recalc sentence plus its copy link. No id leaves the sentence alone.
function JustLevelFilter.RecalcChat(name, ms, note, dumpId)
    local line = JustLevelFilter.RecalcLine(name, ms, note)
    local link = JustLevelFilter.DebugLink(dumpId)
    if link == "" then
        return line
    end
    return line .. " " .. link
end

-- One nickname's scan/publish notes share a table of max slice times. Chat
-- only prints when a resume sets a new worst for that note, so "checking
-- pickups" is one line (or a short climb) instead of every yield.
JustLevelFilter.recalcWorst = JustLevelFilter.recalcWorst or {
    name = nil,
    max = {},
}

function JustLevelFilter.ResetRecalcWorst()
    local worst = JustLevelFilter.recalcWorst
    if not worst then
        worst = { name = nil, max = {} }
        JustLevelFilter.recalcWorst = worst
        return
    end
    worst.name = nil
    local max = worst.max
    if type(max) ~= "table" then
        worst.max = {}
        return
    end
    for key in pairs(max) do
        max[key] = nil
    end
end

-- True when this slice is a new high for (name, note). A new nickname clears
-- the previous pass so each recalculation reports its own section highs.
function JustLevelFilter.RecalcNewWorst(name, note, ms)
    if type(name) ~= "string" then
        name = ""
    end
    if type(note) ~= "string" then
        note = ""
    end
    local taken = tonumber(ms)
    if not taken then
        taken = 0
    end
    local worst = JustLevelFilter.recalcWorst
    if type(worst) ~= "table" then
        worst = { name = nil, max = {} }
        JustLevelFilter.recalcWorst = worst
    end
    local max = worst.max
    if type(max) ~= "table" then
        max = {}
        worst.max = max
    end
    if worst.name ~= name then
        worst.name = name
        for key in pairs(max) do
            max[key] = nil
        end
    end
    local prev = tonumber(max[note])
    if prev and taken <= prev then
        return false
    end
    max[note] = taken
    return true
end

-- "still running (matrix)" while a slice is open, otherwise "finished".
function JustLevelFilter.DebugSearch(routing, phase)
    if routing then
        if type(phase) == "string" and phase ~= "" then
            return "still running (" .. phase .. ")"
        end
        return "still running"
    end
    return "finished"
end

-- Map id and percent, with the zone name when the client has one.
function JustLevelFilter.DebugPlace(spot)
    if type(spot) ~= "table" or spot.map == nil or spot.map == "" then
        return "none"
    end
    local text = "map " .. tostring(spot.map)
    if type(spot.x) == "number" and type(spot.y) == "number" then
        text = string.format("%s at %.1f%%, %.1f%%", text, spot.x * 100, spot.y * 100)
    end
    if type(spot.name) == "string" and spot.name ~= "" then
        text = spot.name .. " (" .. text .. ")"
    end
    return text
end

-- The step on screen: title, kind, quest, and where it sits.
function JustLevelFilter.DebugFront(step)
    if type(step) ~= "table" then
        return "none"
    end
    local parts = {}
    local title = step.title
    if type(title) == "string" and title ~= "" then
        parts[#parts + 1] = title
    end
    if type(step.kind) == "string" and step.kind ~= "" and step.kind ~= title then
        parts[#parts + 1] = step.kind
    end
    local questId = tonumber(step.questId)
    if questId and questId > 0 then
        parts[#parts + 1] = "quest " .. questId
    end
    if step.map ~= nil and step.map ~= "" then
        local where = "map " .. tostring(step.map)
        if type(step.x) == "number" and type(step.y) == "number" then
            where = string.format("%s at %.1f%%, %.1f%%", where, step.x * 100, step.y * 100)
        end
        parts[#parts + 1] = where
    end
    if #parts == 0 then
        return "none"
    end
    return table.concat(parts, ", ")
end

-- One Version line for every debug dump so the chat copy and panel match.
function JustLevelFilter.DebugVersionLine(version)
    if type(version) == "string" then
        version = version:match("^%s*(.-)%s*$")
    end
    if type(version) ~= "string" or version == "" or version == "@project-version@" then
        version = "dev"
    end
    return "Version: " .. version
end

-- One Speed line for debug dumps. Prefer a caller-supplied line so tests
-- can pin the dump; otherwise read the live maximum the walk price uses.
function JustLevelFilter.DebugSpeedLine(speed)
    if type(speed) == "string" then
        speed = speed:match("^%s*(.-)%s*$")
        if speed ~= "" then
            return speed
        end
    end
    if JustLevelTravel and type(JustLevelTravel.SpeedLine) == "function" then
        local ok, line = pcall(JustLevelTravel.SpeedLine)
        if ok and type(line) == "string" and line ~= "" then
            return line
        end
    end
    return nil
end

-- Hot-helper counters for one RecalcChat slice. Hung on the filter table so
-- JustLevelData stays under Lua 5.1's 200 locals. Begin only while debug is
-- on for the dump line; sliceLoad always counts so checking pickups can yield
-- on work volume even when debug is off.
JustLevelFilter.tickWork = JustLevelFilter.tickWork or {
    on = false,
    getAllIds = 0,
    giverStep = 0,
    closest = 0,
    yards = 0,
    rawSpawns = 0,
    spawns = 0,
    claims = 0,
    matrix = 0,
    nearest = 0,
    flight = 0,
    boat = 0,
}

-- Hard caps for one scan/publish resume. Time alone still let checking
-- pickups stack giverStep×11 / ClosestPlace×17 / spawns×158 in one hitch
-- (Heron 1.0.18, Tirisfal). Otter 1.0.42 then showed giverStep×2 /
-- ClosestPlace×1 at 13.4 ms under "reading the quest log" — two giver
-- expands per resume after a cold Travel.World cache. One giver and one
-- ClosestPlace per slice, plus a yards cap, keep that note near 4 ms.
-- Copper 1.0.68 then showed ClosestPlace×1 at 17.2 ms on Barrens Parts and
-- Pieces: choosePlace IsDungeonZone'd a cached world list before ClosestPlace,
-- and the closest cap reset mid-call let the pool finish in one resume.
-- Flint 1.0.71 still showed ClosestPlace×1 at 17.7 ms on WANTED: Baron
-- Longshore: choosePlace still classified every far pin before ClosestPlace.
-- Yarrow 1.0.45 then showed only spawns×1 at 15.1 ms under "checking
-- pickups" on Ragefire: one cold Questie npc.spawns (raw table fetch),
-- billed after the call as a pin counter. Cap raw fetches separately
-- from pin expands so the dump names the real work.
-- Yield when any of these is hit, then reset.
JustLevelFilter.SLICE_GIVER_CAP = 1
JustLevelFilter.SLICE_CLOSEST_CAP = 1
JustLevelFilter.SLICE_YARDS_CAP = 2
JustLevelFilter.SLICE_RAW_SPAWNS_CAP = 1
-- Bramble 1.1.18 Hungry! Trace still expanded spawns×28 beside ClosestPlace×1
-- at 12 ms under "reading the quest log"; sixteen pins are enough to rank a
-- camp and let SliceLoadOver end the resume before the rest of the table.
JustLevelFilter.SLICE_SPAWNS_CAP = 16
-- Travel-matrix cells per StepBestPath resume. Spruce 1.0.53 still spent
-- 10.8 ms filling matrix×4 on Tirisfal→Silverpine; one cross-zone hop can
-- burn most of the frame, so the cap is one completed cell. Mid-hop yield
-- inside Travel can also stop before flight/boat finishes that cell.
JustLevelFilter.SLICE_MATRIX_CAP = 1
-- Cold nearest-flight-master lookups per resume while a matrix hop is open.
-- Moss 1.0.56 still finished nearest×2 inside one cell at 20 ms (budget 4)
-- on Silverpine→Sepulcher; one World/scan pair can own the slice, so the
-- second nearest waits for the next frame with a warmer cache.
JustLevelFilter.SLICE_NEAREST_CAP = 1

JustLevelFilter.sliceLoad = JustLevelFilter.sliceLoad or {
    getAllIds = 0,
    giverStep = 0,
    closest = 0,
    yards = 0,
    rawSpawns = 0,
    spawns = 0,
    claims = 0,
    matrix = 0,
    nearest = 0,
    flight = 0,
    boat = 0,
}

function JustLevelFilter.ResetSliceLoad()
    local load = JustLevelFilter.sliceLoad
    if not load then
        load = {}
        JustLevelFilter.sliceLoad = load
    end
    load.getAllIds = 0
    load.giverStep = 0
    load.closest = 0
    load.yards = 0
    load.rawSpawns = 0
    load.spawns = 0
    load.claims = 0
    load.matrix = 0
    load.nearest = 0
    load.flight = 0
    load.boat = 0
end

function JustLevelFilter.SliceLoadOver()
    local load = JustLevelFilter.sliceLoad
    if type(load) ~= "table" then
        return false
    end
    local giverCap = tonumber(JustLevelFilter.SLICE_GIVER_CAP) or 1
    local closestCap = tonumber(JustLevelFilter.SLICE_CLOSEST_CAP) or 1
    local yardsCap = tonumber(JustLevelFilter.SLICE_YARDS_CAP) or 2
    local rawCap = tonumber(JustLevelFilter.SLICE_RAW_SPAWNS_CAP) or 1
    local spawnsCap = tonumber(JustLevelFilter.SLICE_SPAWNS_CAP) or 48
    local matrixCap = tonumber(JustLevelFilter.SLICE_MATRIX_CAP) or 1
    local nearestCap = tonumber(JustLevelFilter.SLICE_NEAREST_CAP) or 1
    if (tonumber(load.giverStep) or 0) >= giverCap then
        return true
    end
    if (tonumber(load.closest) or 0) >= closestCap then
        return true
    end
    if (tonumber(load.yards) or 0) >= yardsCap then
        return true
    end
    if (tonumber(load.rawSpawns) or 0) >= rawCap then
        return true
    end
    if (tonumber(load.spawns) or 0) >= spawnsCap then
        return true
    end
    if (tonumber(load.matrix) or 0) >= matrixCap then
        return true
    end
    if (tonumber(load.nearest) or 0) >= nearestCap then
        return true
    end
    return false
end

function JustLevelFilter.BeginTickWork()
    local work = JustLevelFilter.tickWork
    if not work then
        work = {}
        JustLevelFilter.tickWork = work
    end
    work.on = true
    work.getAllIds = 0
    work.giverStep = 0
    work.closest = 0
    work.yards = 0
    work.rawSpawns = 0
    work.spawns = 0
    work.claims = 0
    work.matrix = 0
    work.nearest = 0
    work.flight = 0
    work.boat = 0
end

function JustLevelFilter.EndTickWork()
    local work = JustLevelFilter.tickWork
    if not work then
        return
    end
    work.on = false
    work.getAllIds = 0
    work.giverStep = 0
    work.closest = 0
    work.yards = 0
    work.rawSpawns = 0
    work.spawns = 0
    work.claims = 0
    work.matrix = 0
    work.nearest = 0
    work.flight = 0
    work.boat = 0
end

function JustLevelFilter.NoteTickWork(field, n)
    if type(field) ~= "string" then
        return
    end
    n = tonumber(n)
    if not n then
        n = 1
    end
    if n == 0 then
        return
    end
    local load = JustLevelFilter.sliceLoad
    if not load then
        load = {}
        JustLevelFilter.sliceLoad = load
    end
    load[field] = (tonumber(load[field]) or 0) + n
    local work = JustLevelFilter.tickWork
    if work and work.on then
        work[field] = (tonumber(work[field]) or 0) + n
    end
end

-- "Last tick work: GetAllIds×1, giverStep×3, ClosestPlace×8, yards×2, rawSpawns×1, spawns×120, matrix×1, nearest×2, flight×1, boat×1"
-- Zero counters stay off the line so a quiet slice does not pad the dump.
function JustLevelFilter.TickWorkLine(work)
    if type(work) ~= "table" then
        work = JustLevelFilter.tickWork
    end
    if type(work) ~= "table" then
        return nil
    end
    local parts = {}
    local function add(label, n)
        n = tonumber(n) or 0
        if n > 0 then
            parts[#parts + 1] = label .. "×" .. tostring(n)
        end
    end
    add("GetAllIds", work.getAllIds)
    add("giverStep", work.giverStep)
    add("ClosestPlace", work.closest)
    add("yards", work.yards)
    add("rawSpawns", work.rawSpawns)
    add("spawns", work.spawns)
    add("claims", work.claims)
    add("matrix", work.matrix)
    add("nearest", work.nearest)
    add("flight", work.flight)
    add("boat", work.boat)
    if #parts == 0 then
        return nil
    end
    return "Last tick work: " .. table.concat(parts, ", ")
end

-- Plain text for the copy window. The chat line stays the short sentence.
function JustLevelFilter.DebugReport(info)
    info = type(info) == "table" and info or {}
    local taken = tonumber(info.ms)
    if not taken then
        taken = 0
    end
    local budget = JustLevelFilter.FRAME_BUDGET_MS
    local function plain(value)
        if value == nil or value == "" then
            return "none"
        end
        return tostring(value)
    end
    local costText = "none"
    if type(info.bestCost) == "number" then
        costText = string.format("%.1f", info.bestCost)
    end
    local version = info.version
    if version == nil and JustLevelUI and type(JustLevelUI.AddonVersion) == "function" then
        version = JustLevelUI.AddonVersion()
    end
    local work = info.work
    if type(work) ~= "string" or work == "" then
        work = JustLevelFilter.TickWorkLine(info.tickWork)
    end
    local lines = {
        "JustLevel debug",
        JustLevelFilter.DebugVersionLine(version),
        "Name: " .. plain(info.name),
        string.format("Time: %.1f ms", taken),
        string.format("Frame budget: %.1f ms", budget),
        "Over budget: " .. (taken >= budget and "yes" or "no"),
        "Note: " .. plain(info.note),
    }
    if type(work) == "string" and work ~= "" then
        lines[#lines + 1] = work
    end
    lines[#lines + 1] = "Route: " .. plain(info.route)
    lines[#lines + 1] = "Route strategy: " .. plain(
        info.routeStrategyLabel
            or (JustLevelFilter.RouteStrategyLabel and JustLevelFilter.RouteStrategyLabel(info.routeStrategy))
            or info.routeStrategy
    )
    lines[#lines + 1] = "Quest: " .. plain(info.quest)
    lines[#lines + 1] = "Search: " .. plain(info.search)
    lines[#lines + 1] = "Beam width: " .. plain(info.beamWidth)
    lines[#lines + 1] = "Best cost: " .. costText
    lines[#lines + 1] = "Player map: " .. plain(info.map)
    lines[#lines + 1] = "Front step: " .. plain(info.front)
    if type(info.filled) == "number" and type(info.fillCount) == "number" then
        lines[#lines + 1] = string.format("Matrix: %d / %d", info.filled, info.fillCount)
    end
    if type(info.nodes) == "number" then
        lines[#lines + 1] = "Stops: " .. tostring(info.nodes)
    end
    if type(info.beamCount) == "number" then
        lines[#lines + 1] = "Beam count: " .. tostring(info.beamCount)
    end
    if type(info.playerLevel) == "number" then
        lines[#lines + 1] = "Level: " .. tostring(info.playerLevel)
    end
    local speedLine = JustLevelFilter.DebugSpeedLine(info.speed)
    if speedLine then
        lines[#lines + 1] = speedLine
    end
    if type(info.steps) == "number" then
        lines[#lines + 1] = "Steps: " .. tostring(info.steps)
    end
    if type(info.holds) == "string" and info.holds ~= "" then
        lines[#lines + 1] = "Holds: " .. info.holds
    end
    return table.concat(lines, "\n")
end

-- Session Trace: ring of recent slices plus every frame overrun, rolled into
-- one export string. JustLevelTraceDB is owned by the JustLevelTrace companion
-- addon so WoW writes SavedVariables/JustLevelTrace.lua (one SV file per TOC).
-- Never JustLevelDB — delete that file anytime.
-- Kept on the filter table so JustLevel.lua and the tests share one shape.
JustLevelFilter.TRACE_SAMPLE_KEEP = 96
JustLevelFilter.TRACE_OVERRUN_KEEP = 48

-- Frame-timing fitness for Trace sessions / agent hillclimbing. Lower score is
-- better (less hitching). Built from existing Trace counters so dumps stay
-- comparable across versions without external ML.
--   score = W_RATE * (overruns/samples)*1000
--         + W_PEAK * max(0, worstMs - budget)
--         + W_EXCESS * (sumOverrunExcessMs / samples)
--         + W_HOT * topHotspotOverruns
JustLevelFilter.Fitness = JustLevelFilter.Fitness or {}
do
    local Fitness = JustLevelFilter.Fitness
    Fitness.WEIGHTS = {
        overrunRate = 1,
        peakExcess = 1,
        meanExcess = 1,
        topHotspot = 2,
    }

    local function budgetMs()
        return tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    end

    function Fitness.EmptyComponents()
        return {
            samples = 0,
            overruns = 0,
            overrunRate = 0,
            worstMs = 0,
            peakExcessMs = 0,
            overrunExcessMs = 0,
            meanExcessMs = 0,
            topHotspotNote = nil,
            topHotspotOverruns = 0,
            budgetMs = budgetMs(),
        }
    end

    -- Components from a live Trace session (or a flushed dest with counters +
    -- optional hotspots/overruns tables). Missing rings still score from
    -- sampleCount / overrunCount alone.
    function Fitness.Components(session)
        local out = Fitness.EmptyComponents()
        if type(session) ~= "table" then
            return out
        end
        local samples = tonumber(session.sampleCount) or 0
        local overruns = tonumber(session.overrunCount) or 0
        if samples < 0 then
            samples = 0
        end
        if overruns < 0 then
            overruns = 0
        end
        out.samples = samples
        out.overruns = overruns
        out.budgetMs = budgetMs()
        if samples > 0 then
            out.overrunRate = overruns / samples
        end

        local worst = 0
        local excess = 0
        local overrunRows = session.overruns
        if type(overrunRows) == "table" then
            for i = 1, #overrunRows do
                local row = overrunRows[i]
                local ms = type(row) == "table" and tonumber(row.ms) or nil
                if ms then
                    if ms > worst then
                        worst = ms
                    end
                    if ms > out.budgetMs then
                        excess = excess + (ms - out.budgetMs)
                    end
                end
            end
        end
        local sampleRows = session.samples
        if type(sampleRows) == "table" then
            for i = 1, #sampleRows do
                local row = sampleRows[i]
                local ms = type(row) == "table" and tonumber(row.ms) or nil
                if ms and ms > worst then
                    worst = ms
                end
            end
        end
        local hotspots = JustLevelFilter.TraceHotspotList
            and JustLevelFilter.TraceHotspotList(session)
            or {}
        if #hotspots == 0 and type(session.hotspots) == "table" then
            -- Flushed tables sometimes keep a list already.
            for i = 1, #session.hotspots do
                local hot = session.hotspots[i]
                if type(hot) == "table" then
                    hotspots[#hotspots + 1] = hot
                end
            end
        end
        local hotspotExcess = 0
        if #hotspots > 0 then
            local top = hotspots[1]
            out.topHotspotNote = top.note
            out.topHotspotOverruns = tonumber(top.overruns) or 0
            -- Prefer hotspot max when the overrun ring was trimmed.
            for i = 1, #hotspots do
                local hot = hotspots[i]
                local hotMax = tonumber(hot.maxMs) or 0
                if hotMax > worst then
                    worst = hotMax
                end
                local hotOver = tonumber(hot.overruns) or 0
                local hotCount = tonumber(hot.count) or 0
                local hotSum = tonumber(hot.sumMs)
                local avg = hotMax
                if hotSum and hotCount > 0 then
                    avg = hotSum / hotCount
                elseif hotMax > out.budgetMs then
                    -- Dump notes often omit sumMs; mid-estimate between budget and max.
                    avg = (out.budgetMs + hotMax) * 0.5
                end
                if avg > out.budgetMs and hotOver > 0 then
                    hotspotExcess = hotspotExcess + hotOver * (avg - out.budgetMs)
                end
            end
        end
        -- Overrun rings are capped (TRACE_OVERRUN_KEEP); prefer hotspot volume
        -- when the ring under-represents the session (store dump scoring).
        local ringCount = type(overrunRows) == "table" and #overrunRows or 0
        if hotspotExcess > excess and (ringCount == 0 or ringCount < overruns) then
            excess = hotspotExcess
        end
        out.worstMs = worst
        out.peakExcessMs = worst > out.budgetMs and (worst - out.budgetMs) or 0
        out.overrunExcessMs = excess
        if samples > 0 then
            out.meanExcessMs = excess / samples
        end
        return out
    end

    function Fitness.ScoreComponents(parts)
        parts = type(parts) == "table" and parts or Fitness.EmptyComponents()
        local w = Fitness.WEIGHTS
        local score = (w.overrunRate or 1) * (tonumber(parts.overrunRate) or 0) * 1000
            + (w.peakExcess or 1) * (tonumber(parts.peakExcessMs) or 0)
            + (w.meanExcess or 1) * (tonumber(parts.meanExcessMs) or 0) * 10
            + (w.topHotspot or 2) * (tonumber(parts.topHotspotOverruns) or 0)
        return score
    end

    -- Rebuild a scorable session from Trace dump counters / hotspot rows
    -- (Project store notes, flushed Trace text summaries, agent handoffs).
    function Fitness.SessionFromSummary(summary)
        summary = type(summary) == "table" and summary or {}
        local session = {
            sampleCount = tonumber(summary.samples) or tonumber(summary.sampleCount) or 0,
            overrunCount = tonumber(summary.overruns) or tonumber(summary.overrunCount) or 0,
            samples = {},
            overruns = {},
            hotspots = {},
        }
        local rows = summary.hotspots
        if type(rows) == "table" then
            for i = 1, #rows do
                local hot = rows[i]
                if type(hot) == "table" then
                    local note = hot.note
                    if type(note) ~= "string" or note == "" then
                        note = "none"
                    end
                    session.hotspots[note] = {
                        note = note,
                        count = tonumber(hot.count) or 0,
                        maxMs = tonumber(hot.maxMs) or 0,
                        sumMs = tonumber(hot.sumMs),
                        overruns = tonumber(hot.overruns) or 0,
                        lastWork = hot.lastWork,
                    }
                end
            end
        end
        return session
    end

    -- One comparable number for a Trace session. Lower = smoother frames.
    function Fitness.Score(session)
        local parts = Fitness.Components(session)
        local score = Fitness.ScoreComponents(parts)
        return score, parts
    end

    -- Click to first complete destination list, including waits between frames.
    -- Keep this separate from frame CPU time. The score is nearest-rank p95 in ms.
    function Fitness.TabSwitch(session)
        local samples = session and session.tabSwitches
        if not samples or #samples == 0 then
            return nil
        end
        local times = {}
        for i = 1, #samples do
            times[i] = samples[i]
        end
        table.sort(times)
        local middle = (#times + 1) / 2
        return times[math.ceil(#times * 0.95)], {
            samples = #times,
            medianMs = (times[math.floor(middle)] + times[math.ceil(middle)]) / 2,
            worstMs = times[#times],
        }
    end

    -- Negative delta means `after` is better (fewer hitches).
    function Fitness.Delta(before, after)
        local a = type(before) == "number" and before or select(1, Fitness.Score(before))
        local b = type(after) == "number" and after or select(1, Fitness.Score(after))
        return b - a
    end

    function Fitness.Format(score, parts)
        score = tonumber(score) or 0
        parts = type(parts) == "table" and parts or {}
        local note = parts.topHotspotNote
        if type(note) ~= "string" or note == "" then
            note = "none"
        end
        return string.format(
            "score %.1f | samples %d | overruns %d (%.0f%%) | worst %.1f ms | peak +%.1f ms | mean excess %.2f ms | hot %s×%d",
            score,
            tonumber(parts.samples) or 0,
            tonumber(parts.overruns) or 0,
            (tonumber(parts.overrunRate) or 0) * 100,
            tonumber(parts.worstMs) or 0,
            tonumber(parts.peakExcessMs) or 0,
            tonumber(parts.meanExcessMs) or 0,
            note,
            tonumber(parts.topHotspotOverruns) or 0
        )
    end

    function Fitness.DumpLines(session)
        local score, parts = Fitness.Score(session)
        local lines = {
            "Frame fitness: " .. Fitness.Format(score, parts),
            string.format(
                "Fitness weights: rate=%.2f peak=%.2f mean=%.2f hot=%.2f",
                Fitness.WEIGHTS.overrunRate or 1,
                Fitness.WEIGHTS.peakExcess or 1,
                Fitness.WEIGHTS.meanExcess or 1,
                Fitness.WEIGHTS.topHotspot or 2
            ),
            string.format("Frame budget: %.1f ms", tonumber(parts.budgetMs) or budgetMs()),
        }
        local p95, tabs = Fitness.TabSwitch(session)
        if p95 then
            lines[#lines + 1] = string.format(
                "Tab switch fitness: p95 %.3f ms | median %.3f ms | worst %.3f ms | samples %d",
                p95, tabs.medianMs, tabs.worstMs, tabs.samples
            )
        end
        return lines, score, parts
    end

    -- True when every Trace phase peak is strictly under the frame budget
    -- (overBudget uses ms >= budget) and the session recorded no overruns.
    function Fitness.PhasesUnderBudget(session)
        local parts = Fitness.Components(session)
        local budget = tonumber(parts.budgetMs) or budgetMs()
        if (tonumber(parts.overruns) or 0) > 0 then
            return false, parts
        end
        if (tonumber(parts.worstMs) or 0) >= budget then
            return false, parts
        end
        return true, parts
    end

    -- Project a Dustwallow-class dump after deferring cold Questie decodes off
    -- clocked scan ticks. Scan phases keep their sample volume but lose the
    -- rawSpawns/giverStep overruns; peaks sit just under the budget.
    function Fitness.ProjectAfterDeferCold(summary)
        summary = type(summary) == "table" and summary or {}
        local budget = budgetMs()
        local peak = budget - 0.1
        if peak < 0 then
            peak = 0
        end
        local hotspots = {}
        local rows = summary.hotspots
        if type(rows) == "table" then
            for i = 1, #rows do
                local hot = rows[i]
                if type(hot) == "table" then
                    local count = tonumber(hot.count) or 0
                    local maxMs = tonumber(hot.maxMs) or 0
                    if maxMs >= budget then
                        maxMs = peak
                    end
                    hotspots[#hotspots + 1] = {
                        note = hot.note,
                        count = count,
                        maxMs = maxMs,
                        sumMs = count > 0 and (count * maxMs) or nil,
                        overruns = 0,
                        lastWork = hot.lastWork,
                    }
                end
            end
        end
        return Fitness.SessionFromSummary({
            samples = tonumber(summary.samples) or tonumber(summary.sampleCount) or 0,
            overruns = 0,
            hotspots = hotspots,
        })
    end
end

function JustLevelFilter.TraceSessionNew(meta)
    meta = type(meta) == "table" and meta or {}
    return {
        version = meta.version,
        startedAt = meta.startedAt,
        sampleCount = 0,
        overrunCount = 0,
        samples = {},
        overruns = {},
        hotspots = {},
        tabSwitches = {},
    }
end

-- One compact row for the Trace ring. Keeps the fields AI review needs.
function JustLevelFilter.TraceSampleOf(info)
    info = type(info) == "table" and info or {}
    local ms = tonumber(info.ms) or 0
    local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    local work = info.work
    if type(work) ~= "string" or work == "" then
        work = JustLevelFilter.TickWorkLine(info.tickWork)
    end
    local sample = {
        name = info.name,
        ms = ms,
        note = info.note,
        work = work,
        overBudget = ms >= budget,
        route = info.route,
        quest = info.quest,
        search = info.search,
        map = info.map,
        front = info.front,
        filled = info.filled,
        fillCount = info.fillCount,
        nodes = info.nodes,
        beamCount = info.beamCount,
        beamWidth = info.beamWidth,
        bestCost = info.bestCost,
        playerLevel = info.playerLevel,
        speed = JustLevelFilter.DebugSpeedLine(info.speed),
        steps = info.steps,
        holds = info.holds,
        routeStrategy = info.routeStrategyLabel or info.routeStrategy,
    }
    return sample
end

local function tracePushRing(list, item, keep)
    keep = tonumber(keep) or 1
    if keep < 1 then
        keep = 1
    end
    list[#list + 1] = item
    while #list > keep do
        table.remove(list, 1)
    end
end

function JustLevelFilter.TraceTabPaint(session, steps, meta, now)
    local tab = session.pendingTab
    if not tab or meta.guide ~= tab.guide or meta.waiting or (meta.routing and not steps[1]) then
        return
    end
    session.pendingTab = nil
    if now >= tab.started then
        tracePushRing(session.tabSwitches, now - tab.started, JustLevelFilter.TRACE_SAMPLE_KEEP)
    end
end

-- Record one timed slice into the Trace session. Every overrun is kept in the
-- overrun ring; under-budget slices only refresh the recent sample ring.
function JustLevelFilter.TraceRecord(session, info)
    if type(session) ~= "table" then
        return nil
    end
    local sample = JustLevelFilter.TraceSampleOf(info)
    session.sampleCount = (tonumber(session.sampleCount) or 0) + 1
    if type(session.samples) ~= "table" then
        session.samples = {}
    end
    if type(session.overruns) ~= "table" then
        session.overruns = {}
    end
    if type(session.hotspots) ~= "table" then
        session.hotspots = {}
    end
    local note = sample.note
    if type(note) ~= "string" or note == "" then
        note = "none"
    end
    local hot = session.hotspots[note]
    if type(hot) ~= "table" then
        hot = { note = note, count = 0, maxMs = 0, sumMs = 0, overruns = 0 }
        session.hotspots[note] = hot
    end
    hot.count = (tonumber(hot.count) or 0) + 1
    hot.sumMs = (tonumber(hot.sumMs) or 0) + (tonumber(sample.ms) or 0)
    if (tonumber(sample.ms) or 0) > (tonumber(hot.maxMs) or 0) then
        hot.maxMs = sample.ms
        hot.lastName = sample.name
        hot.lastWork = sample.work
    end
    if sample.overBudget then
        hot.overruns = (tonumber(hot.overruns) or 0) + 1
        session.overrunCount = (tonumber(session.overrunCount) or 0) + 1
        tracePushRing(session.overruns, sample, JustLevelFilter.TRACE_OVERRUN_KEEP)
    end
    tracePushRing(session.samples, sample, JustLevelFilter.TRACE_SAMPLE_KEEP)
    return sample
end

local function traceSampleLines(sample, index)
    if type(sample) ~= "table" then
        return nil
    end
    local function plain(value)
        if value == nil or value == "" then
            return "none"
        end
        return tostring(value)
    end
    local ms = tonumber(sample.ms) or 0
    local lines = {}
    if index then
        lines[#lines + 1] = string.format("--- sample %d ---", index)
    else
        lines[#lines + 1] = "---"
    end
    lines[#lines + 1] = "Name: " .. plain(sample.name)
    lines[#lines + 1] = string.format("Time: %.1f ms", ms)
    lines[#lines + 1] = "Over budget: " .. (sample.overBudget and "yes" or "no")
    lines[#lines + 1] = "Note: " .. plain(sample.note)
    if type(sample.work) == "string" and sample.work ~= "" then
        lines[#lines + 1] = sample.work
    end
    if type(sample.speed) == "string" and sample.speed ~= "" then
        lines[#lines + 1] = sample.speed
    end
    lines[#lines + 1] = "Route: " .. plain(sample.route)
    if sample.routeStrategy ~= nil and sample.routeStrategy ~= "" then
        lines[#lines + 1] = "Route strategy: " .. plain(sample.routeStrategy)
    end
    lines[#lines + 1] = "Quest: " .. plain(sample.quest)
    lines[#lines + 1] = "Search: " .. plain(sample.search)
    lines[#lines + 1] = "Player map: " .. plain(sample.map)
    lines[#lines + 1] = "Front step: " .. plain(sample.front)
    if type(sample.filled) == "number" and type(sample.fillCount) == "number" then
        lines[#lines + 1] = string.format("Matrix: %d / %d", sample.filled, sample.fillCount)
    end
    if type(sample.holds) == "string" and sample.holds ~= "" then
        lines[#lines + 1] = "Holds: " .. sample.holds
    end
    return lines
end

-- Sorted hotspot rows: most overruns first, then highest max ms.
function JustLevelFilter.TraceHotspotList(session)
    local list = {}
    if type(session) ~= "table" or type(session.hotspots) ~= "table" then
        return list
    end
    for _, hot in pairs(session.hotspots) do
        if type(hot) == "table" then
            list[#list + 1] = hot
        end
    end
    table.sort(list, function(a, b)
        local ao = tonumber(a.overruns) or 0
        local bo = tonumber(b.overruns) or 0
        if ao ~= bo then
            return ao > bo
        end
        local am = tonumber(a.maxMs) or 0
        local bm = tonumber(b.maxMs) or 0
        if am ~= bm then
            return am > bm
        end
        return tostring(a.note or "") < tostring(b.note or "")
    end)
    return list
end

function JustLevelFilter.TraceHotspotLine(hot)
    if type(hot) ~= "table" then
        return nil
    end
    local note = hot.note
    if type(note) ~= "string" or note == "" then
        note = "none"
    end
    local parts = {
        note,
        "count " .. tostring(tonumber(hot.count) or 0),
        string.format("max %.1f ms", tonumber(hot.maxMs) or 0),
        string.format("sum %.1f ms", tonumber(hot.sumMs) or 0),
        "overruns " .. tostring(tonumber(hot.overruns) or 0),
    }
    if type(hot.lastWork) == "string" and hot.lastWork ~= "" then
        parts[#parts + 1] = hot.lastWork
    end
    return table.concat(parts, " | ")
end

-- Full Trace export for the SavedVariables file and the copy window.
function JustLevelFilter.TraceReport(session, meta)
    session = type(session) == "table" and session or {}
    meta = type(meta) == "table" and meta or {}
    local version = meta.version or session.version
    if version == nil and JustLevelUI and type(JustLevelUI.AddonVersion) == "function" then
        version = JustLevelUI.AddonVersion()
    end
    local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    local lines = {
        "JustLevel trace",
        JustLevelFilter.DebugVersionLine(version),
    }
    local speedLine = JustLevelFilter.DebugSpeedLine(meta.speed)
    if speedLine then
        lines[#lines + 1] = speedLine
    end
    lines[#lines + 1] = "File: WTF/Account/<Account>/SavedVariables/JustLevelTrace.lua (JustLevelTrace companion; not JustLevel.lua settings)"
    lines[#lines + 1] = string.format("Frame budget: %.1f ms", budget)
    lines[#lines + 1] = "Samples: " .. tostring(tonumber(session.sampleCount) or 0)
    lines[#lines + 1] = "Over budget: " .. tostring(tonumber(session.overrunCount) or 0)
    if JustLevelFilter.Fitness and JustLevelFilter.Fitness.DumpLines then
        local fitnessLines = JustLevelFilter.Fitness.DumpLines(session)
        for i = 1, #fitnessLines do
            lines[#lines + 1] = fitnessLines[i]
        end
    end
    if session.startedAt ~= nil then
        lines[#lines + 1] = "Started: " .. tostring(session.startedAt)
    end
    if meta.exportedAt ~= nil then
        lines[#lines + 1] = "Exported: " .. tostring(meta.exportedAt)
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "Hotspots:"
    local hotspots = JustLevelFilter.TraceHotspotList(session)
    if #hotspots == 0 then
        lines[#lines + 1] = "  none"
    else
        for i = 1, #hotspots do
            local line = JustLevelFilter.TraceHotspotLine(hotspots[i])
            if line then
                lines[#lines + 1] = "  " .. line
            end
        end
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "Overruns:"
    local overruns = type(session.overruns) == "table" and session.overruns or {}
    if #overruns == 0 then
        lines[#lines + 1] = "  none"
    else
        for i = 1, #overruns do
            local block = traceSampleLines(overruns[i], i)
            if block then
                for j = 1, #block do
                    lines[#lines + 1] = block[j]
                end
            end
        end
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "Recent samples:"
    local samples = type(session.samples) == "table" and session.samples or {}
    if #samples == 0 then
        lines[#lines + 1] = "  none"
    else
        for i = 1, #samples do
            local block = traceSampleLines(samples[i], i)
            if block then
                for j = 1, #block do
                    lines[#lines + 1] = block[j]
                end
            end
        end
    end
    return table.concat(lines, "\n")
end

-- Write only the export text + counters into JustLevelTraceDB (its own file).
-- No sample tables — keeps the file small and deletable without touching settings.
function JustLevelFilter.TraceFlush(session, dest, meta)
    dest = type(dest) == "table" and dest or {}
    meta = type(meta) == "table" and meta or {}
    local text = JustLevelFilter.TraceReport(session, meta)
    for key in pairs(dest) do
        dest[key] = nil
    end
    dest.version = meta.version or (session and session.version) or "dev"
    dest.exportedAt = meta.exportedAt
    dest.startedAt = session and session.startedAt or nil
    dest.sampleCount = session and (tonumber(session.sampleCount) or 0) or 0
    dest.overrunCount = session and (tonumber(session.overrunCount) or 0) or 0
    if JustLevelFilter.Fitness and JustLevelFilter.Fitness.Score then
        local score, parts = JustLevelFilter.Fitness.Score(session)
        dest.fitnessScore = score
        dest.fitness = parts
    end
    dest.text = text
    return text
end

-- "below window" / "above window" when a quest level sits outside the filter.
-- Logged quests stay on the route either way; the tag explains an old accept
-- (e.g. Centaur Bracers at 14 was in ±2 at level 16, then grey at 17).
function JustLevelFilter.RouteDebugWindowTag(questLevel, playerLevel, below, above)
    questLevel = tonumber(questLevel)
    playerLevel = tonumber(playerLevel)
    if not questLevel or not playerLevel then
        return nil
    end
    below = JustLevelFilter.ClampLevelOffset(below)
    above = JustLevelFilter.ClampLevelOffset(above)
    local low = playerLevel - below
    local high = playerLevel + above
    if questLevel < low then
        return "below window"
    end
    if questLevel > high then
        return "above window"
    end
    return nil
end

-- One route-list card for a right-click Debug dump.
-- Optional filter = { playerLevel, levelsBelow, levelsAbove } tags out-of-window pickups.
function JustLevelFilter.RouteDebugStepLine(step, index, filter)
    if type(step) ~= "table" then
        return nil
    end
    local parts = {}
    local n = tonumber(index)
    if n and n > 0 then
        parts[#parts + 1] = tostring(n) .. "."
    end
    local title = step.title
    if type(title) ~= "string" or title == "" then
        title = step.name
    end
    if type(title) == "string" and title ~= "" then
        parts[#parts + 1] = title
    end
    if type(step.kind) == "string" and step.kind ~= "" then
        parts[#parts + 1] = step.kind
    end
    local questId = tonumber(step.questId)
    if questId and questId > 0 then
        parts[#parts + 1] = "quest " .. questId
    end
    local dbLevel = tonumber(step.questieLevel or step.dbLevel)
    if dbLevel then
        parts[#parts + 1] = "qdb " .. tostring(dbLevel)
    end
    if step.map ~= nil and step.map ~= "" then
        local where = "map " .. tostring(step.map)
        if type(step.x) == "number" and type(step.y) == "number" then
            where = string.format("%s at %.1f%%, %.1f%%", where, step.x * 100, step.y * 100)
        end
        parts[#parts + 1] = where
    end
    if type(step.continent) == "number" then
        parts[#parts + 1] = "continent " .. tostring(step.continent)
    end
    if type(step.yards) == "number" then
        parts[#parts + 1] = string.format("yards %.0f", step.yards)
    end
    if type(step.hopSeconds) == "number" then
        parts[#parts + 1] = string.format("hop %.1fs", step.hopSeconds)
    end
    if step.inLog then
        parts[#parts + 1] = "inLog"
    end
    if step.skipped then
        parts[#parts + 1] = "skipped"
    end
    if type(filter) == "table" then
        -- Tag when either the step/client level or QuestieDB sits outside the
        -- window so a DB/client mismatch still shows on the dump.
        local tag = JustLevelFilter.RouteDebugWindowTag(
            step.questLevel,
            filter.playerLevel,
            filter.levelsBelow,
            filter.levelsAbove
        ) or JustLevelFilter.RouteDebugWindowTag(
            dbLevel,
            filter.playerLevel,
            filter.levelsBelow,
            filter.levelsAbove
        )
        if tag then
            parts[#parts + 1] = tag
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, " | ")
end

-- One quest-log row for a right-click Debug dump.
-- Optional filter = { playerLevel, levelsBelow, levelsAbove }.
function JustLevelFilter.RouteDebugLogLine(entry, filter)
    if type(entry) ~= "table" then
        return nil
    end
    local parts = {}
    local questId = tonumber(entry.questId or entry.questID or entry.id)
    if questId and questId > 0 then
        parts[#parts + 1] = tostring(questId)
    end
    local title = entry.title or entry.name
    if type(title) == "string" and title ~= "" then
        parts[#parts + 1] = title
    end
    local level = tonumber(entry.level)
    if level then
        parts[#parts + 1] = "level " .. tostring(level)
    end
    local dbLevel = tonumber(entry.questieLevel or entry.dbLevel)
    if dbLevel then
        parts[#parts + 1] = "qdb " .. tostring(dbLevel)
    end
    if entry.ready or entry.isComplete == true or entry.isComplete == 1 then
        parts[#parts + 1] = "ready"
    elseif entry.failed then
        parts[#parts + 1] = "failed"
    end
    if type(filter) == "table" then
        local tag = JustLevelFilter.RouteDebugWindowTag(
            level,
            filter.playerLevel,
            filter.levelsBelow,
            filter.levelsAbove
        ) or JustLevelFilter.RouteDebugWindowTag(
            dbLevel,
            filter.playerLevel,
            filter.levelsBelow,
            filter.levelsAbove
        )
        if tag then
            parts[#parts + 1] = tag
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, " | ")
end

-- Plain text for the right-click Debug copy window on a route suggestion.
-- Level window / avoid / automation lines for a route Debug dump so an
-- unexpected auto-grab (e.g. Centaur Bracers at 14) can be matched to the
-- saved filter without guessing defaults.
function JustLevelFilter.RouteDebugFilterLines(info)
    info = type(info) == "table" and info or {}
    local function yesNo(value)
        return value and "yes" or "no"
    end
    local function idList(value)
        if value == true then
            return "all"
        end
        if type(value) ~= "table" then
            return "none"
        end
        local ids = {}
        for id, on in pairs(value) do
            if on and type(id) == "string" and id ~= "" then
                ids[#ids + 1] = id
            end
        end
        table.sort(ids)
        if #ids == 0 then
            return "none"
        end
        return table.concat(ids, ", ")
    end
    local below = JustLevelFilter.ClampLevelOffset(info.levelsBelow)
    local above = JustLevelFilter.ClampLevelOffset(info.levelsAbove)
    local playerLevel = tonumber(info.playerLevel)
    local window = "unknown"
    if type(playerLevel) == "number" then
        window = string.format("%d–%d", playerLevel - below, playerLevel + above)
    end
    local avoid = {}
    if info.hideEscorts then
        avoid[#avoid + 1] = "escort"
    end
    if info.hideRepeatable then
        avoid[#avoid + 1] = "repeatable"
    end
    if info.hidePvp then
        avoid[#avoid + 1] = "pvp"
    end
    if info.hideElite then
        avoid[#avoid + 1] = "elite"
    end
    return {
        string.format("Level filter: -%d / +%d (window %s)", below, above, window),
        "Avoid: " .. (#avoid > 0 and table.concat(avoid, ", ") or "none"),
        "Auto-grab: " .. yesNo(info.autoGrab),
        "Auto-complete: " .. yesNo(info.autoComplete),
        "Accept delay: " .. tostring(info.questAcceptDelayMs or 0) .. " ms",
        "Turn-in delay: " .. tostring(info.questTurnInDelayMs or 100) .. " ms",
        "Instances: " .. idList(info.instancePickups),
        "Attunes: " .. idList(info.attunePickups),
    }
end

-- One enabled/loaded addon for the route Debug dump so a competing
-- auto-accept addon shows up beside the JustLevel filter lines.
-- entry = { name=, version=, loaded=, enabled= }
function JustLevelFilter.RouteDebugAddonLine(entry)
    if type(entry) ~= "table" then
        return nil
    end
    local name = entry.name
    if type(name) ~= "string" or name == "" then
        return nil
    end
    if not entry.loaded and not entry.enabled then
        return nil
    end
    local parts = { name }
    local version = entry.version
    if type(version) == "string" then
        version = version:match("^%s*(.-)%s*$")
    end
    if type(version) == "string" and version ~= "" and version ~= "@project-version@" then
        parts[#parts + 1] = version
    end
    if entry.loaded then
        parts[#parts + 1] = "loaded"
    else
        parts[#parts + 1] = "enabled"
    end
    return table.concat(parts, " | ")
end

-- "Addons:" block for the route Debug copy window. list may be entry tables
-- or preformatted lines from CollectRouteDebugAddons.
function JustLevelFilter.RouteDebugAddonLines(list)
    local lines = { "Addons:" }
    if type(list) ~= "table" then
        lines[#lines + 1] = "  none"
        return lines
    end
    local wrote = false
    for i = 1, #list do
        local item = list[i]
        local line
        if type(item) == "string" and item ~= "" then
            line = item
        else
            line = JustLevelFilter.RouteDebugAddonLine(item)
        end
        if line then
            lines[#lines + 1] = "  " .. line
            wrote = true
        end
    end
    if not wrote then
        lines[#lines + 1] = "  none"
    end
    return lines
end

-- Enabled or loaded addons (non-Blizzard), sorted by folder name. Versions
-- come from TOC metadata when present. Optional api stubs Forever's
-- GetNumAddOns / GetAddOnInfo / IsAddOnLoaded / GetAddOnMetadata (or
-- C_AddOns.*) so the specs can drive the list without a client.
function JustLevelFilter.CollectRouteDebugAddons(api)
    api = type(api) == "table" and api or nil
    local getNum = (api and api.GetNumAddOns)
        or (C_AddOns and C_AddOns.GetNumAddOns)
        or GetNumAddOns
    local getInfo = (api and api.GetAddOnInfo)
        or (C_AddOns and C_AddOns.GetAddOnInfo)
        or GetAddOnInfo
    local isLoaded = (api and api.IsAddOnLoaded)
        or (C_AddOns and C_AddOns.IsAddOnLoaded)
        or IsAddOnLoaded
    local getMetadata = (api and api.GetAddOnMetadata)
        or (C_AddOns and C_AddOns.GetAddOnMetadata)
        or GetAddOnMetadata
    local out = {}
    if type(getNum) ~= "function" or type(getInfo) ~= "function" then
        return out
    end
    local okCount, count = pcall(getNum)
    count = okCount and tonumber(count) or 0
    if count < 1 then
        return out
    end
    for i = 1, count do
        local ok, name, _, _, loadable, reason = pcall(getInfo, i)
        if ok and type(name) == "string" and name ~= "" then
            local folder = name
            -- Blizzard_* frames are noise for spotting auto-accept addons.
            if folder:sub(1, 9) ~= "Blizzard_" then
                local disabled = reason == "DISABLED" or reason == "MISSING"
                local enabled = (not disabled) and (loadable ~= false)
                local loaded = false
                if type(isLoaded) == "function" then
                    local loadOk, value = pcall(isLoaded, folder)
                    loaded = loadOk and value and true or false
                end
                if enabled or loaded then
                    local version
                    if type(getMetadata) == "function" then
                        local metaOk, meta = pcall(getMetadata, folder, "Version")
                        if metaOk and type(meta) == "string" then
                            version = meta:match("^%s*(.-)%s*$")
                            if version == "" or version == "@project-version@" then
                                version = nil
                            end
                        end
                    end
                    out[#out + 1] = {
                        name = folder,
                        version = version,
                        enabled = enabled or loaded,
                        loaded = loaded,
                    }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        return (a.name or ""):lower() < (b.name or ""):lower()
    end)
    return out
end

function JustLevelFilter.RouteDebugReport(info)
    info = type(info) == "table" and info or {}
    local function plain(value)
        if value == nil or value == "" then
            return "none"
        end
        return tostring(value)
    end
    local version = info.version
    if version == nil and JustLevelUI and type(JustLevelUI.AddonVersion) == "function" then
        version = JustLevelUI.AddonVersion()
    end
    local lines = {
        "JustLevel route debug",
        JustLevelFilter.DebugVersionLine(version),
        "Level: " .. plain(info.playerLevel),
        "Faction: " .. plain(info.faction),
        "Class: " .. plain(info.class),
        "Race: " .. plain(info.race),
    }
    local speedLine = JustLevelFilter.DebugSpeedLine(info.speed)
    if speedLine then
        lines[#lines + 1] = speedLine
    end
    lines[#lines + 1] = "Player map: " .. plain(info.map)
    lines[#lines + 1] = "Continent: " .. plain(info.continent)
    lines[#lines + 1] = "World: " .. plain(info.world)
    lines[#lines + 1] = "Route: " .. plain(info.route)
    lines[#lines + 1] = "Route strategy: " .. plain(
        info.routeStrategyLabel
            or (JustLevelFilter.RouteStrategyLabel and JustLevelFilter.RouteStrategyLabel(info.routeStrategy))
            or info.routeStrategy
    )
    lines[#lines + 1] = "Score far: " .. plain(info.scoreFar)
    lines[#lines + 1] = "Context tax yards: " .. plain(info.contextSwitchYards)
    lines[#lines + 1] = "Pathing: " .. plain(info.pathing)
    local filters = JustLevelFilter.RouteDebugFilterLines(info)
    for i = 1, #filters do
        lines[#lines + 1] = filters[i]
    end
    local addons = JustLevelFilter.RouteDebugAddonLines(info.addons)
    for i = 1, #addons do
        lines[#lines + 1] = addons[i]
    end
    lines[#lines + 1] = "Clicked: " .. plain(info.clicked)
    lines[#lines + 1] = "Flight: " .. plain(info.flight)
    lines[#lines + 1] = "Front step: " .. plain(info.front)
    lines[#lines + 1] = "Search: " .. plain(info.search)
    lines[#lines + 1] = "Best cost: " .. plain(info.bestCost)
    if type(info.filled) == "number" and type(info.fillCount) == "number" then
        lines[#lines + 1] = string.format("Matrix: %d / %d", info.filled, info.fillCount)
    end
    if type(info.nodes) == "number" then
        lines[#lines + 1] = "Stops: " .. tostring(info.nodes)
    end
    lines[#lines + 1] = "Quest log:"
    local log = info.log
    if type(log) == "table" and #log > 0 then
        for i = 1, #log do
            lines[#lines + 1] = "  " .. tostring(log[i])
        end
    else
        lines[#lines + 1] = "  none"
    end
    lines[#lines + 1] = "Route steps:"
    local steps = info.steps
    if type(steps) == "table" and #steps > 0 then
        for i = 1, #steps do
            lines[#lines + 1] = "  " .. tostring(steps[i])
        end
    else
        lines[#lines + 1] = "  none"
    end
    return table.concat(lines, "\n")
end

-- Only the next few stops are scored. Farther ones wait until they are close.
JustLevelFilter.SCORE_STEPS = 8
-- Accepting or turning in waits this long before the route is scored again.
JustLevelFilter.HUB_PAUSE_SECONDS = 5
-- After a finished recalculation, wait at least this long before another.
JustLevelFilter.RECALC_COOLDOWN_SECONDS = 5

function JustLevelFilter.BeamWidth(width)
    width = math.floor(tonumber(width) or JustLevelFilter.BEAM_WIDTH)
    local low = JustLevelFilter.BEAM_WIDTH_MIN
    local high = JustLevelFilter.BEAM_WIDTH_MAX
    if width < low then
        width = low
    elseif width > high then
        width = high
    end
    return width
end

local function trimmedStrategy(text)
    if type(text) ~= "string" then
        return ""
    end
    return text:lower():match("^%s*(.-)%s*$") or ""
end

function JustLevelFilter.RouteStrategyChoices()
    local copy = {}
    local src = JustLevelFilter.ROUTE_STRATEGY_CHOICES
    for i = 1, #src do
        copy[i] = src[i]
    end
    return copy
end

function JustLevelFilter.RouteStrategyByName(text)
    local key = trimmedStrategy(text)
    if key == "" then
        return nil
    end
    local choices = JustLevelFilter.ROUTE_STRATEGY_CHOICES
    for i = 1, #choices do
        local choice = choices[i]
        if choice.id == key or choice.label:lower() == key then
            return choice
        end
        local aliases = choice.aliases
        for a = 1, #aliases do
            if aliases[a] == key then
                return choice
            end
        end
    end
    return nil
end

function JustLevelFilter.NormalizeRouteStrategy(id)
    local choice = JustLevelFilter.RouteStrategyByName(id)
    return choice and choice.id or JustLevelFilter.ROUTE_STRATEGY_TRAVEL
end

function JustLevelFilter.RouteStrategyLabel(id)
    local choice = JustLevelFilter.RouteStrategyByName(id)
    if choice then
        return choice.label
    end
    return JustLevelFilter.ROUTE_STRATEGY_CHOICES[1].label
end

-- Walk nextQuest links from seed IDs. `nextOf(id)` returns the next quest id
-- (or nil). `allow(id, depth)` filters level, continent, and dungeon tags.
-- `depth` is 1..maxTurnins for each unlocked follow-up turn-in.
function JustLevelFilter.ChainLookahead(seeds, nextOf, allow, maxTurnins)
    local out = {}
    if type(seeds) ~= "table" or type(nextOf) ~= "function" then
        return out
    end
    maxTurnins = math.floor(tonumber(maxTurnins) or JustLevelFilter.LOOKAHEAD_TURNINS)
    if maxTurnins < 1 then
        return out
    end
    if type(allow) ~= "function" then
        allow = function()
            return true
        end
    end
    local seen = {}
    for i = 1, #seeds do
        local seed = tonumber(seeds[i]) or 0
        if seed > 0 then
            seen[seed] = true
        end
    end
    local queue = {}
    for i = 1, #seeds do
        local seed = tonumber(seeds[i]) or 0
        if seed > 0 then
            queue[#queue + 1] = { id = seed, depth = 0 }
        end
    end
    local head = 1
    while head <= #queue do
        local node = queue[head]
        head = head + 1
        if node.depth < maxTurnins then
            local nxt = tonumber(nextOf(node.id)) or 0
            local depth = node.depth + 1
            if nxt > 0 and not seen[nxt] and allow(nxt, depth) then
                seen[nxt] = true
                out[#out + 1] = { id = nxt, depth = depth, from = node.id }
                queue[#queue + 1] = { id = nxt, depth = depth }
            end
        end
    end
    return out
end

-- Mark plans that unlock another quest so equidistant stops prefer them.
function JustLevelFilter.MarkFollowUps(plans)
    if type(plans) ~= "table" then
        return plans
    end
    for i = 1, #plans do
        local plan = plans[i]
        if type(plan) == "table" then
            local nextId = tonumber(plan.nextChain) or 0
            plan.unlocksFollowUp = nextId > 0 and true or nil
            if plan.unlocksFollowUp and type(plan.turnin) == "table" then
                plan.turnin.unlocksFollowUp = true
                if type(plan.turnin.detail) == "string"
                    and not plan.turnin.detail:find("unlocks follow%-up", 1, false) then
                    plan.turnin.detail = plan.turnin.detail .. " (unlocks follow-up)"
                end
            end
        end
    end
    return plans
end

-- Pairwise travel seconds for a small frontier. Reused inside beam search.
function JustLevelFilter.TravelMatrix(nodes, travel)
    local matrix = {}
    if type(nodes) ~= "table" or type(travel) ~= "function" then
        return matrix
    end
    for i = 1, #nodes do
        matrix[i] = {}
        for j = 1, #nodes do
            if i == j then
                matrix[i][j] = 0
            else
                matrix[i][j] = hopSeconds(travel, nodes[i], nodes[j])
            end
        end
    end
    return matrix
end

-- Same-quest kills folded into one stop still have to name every creature.
-- The later card leaves the route; Targets reads the kept stop.
local function absorbClusterKill(anchor, step)
    local function remember(name)
        if type(name) ~= "string" or name == "" then
            return
        end
        anchor.clusterNames = anchor.clusterNames or {}
        for i = 1, #anchor.clusterNames do
            if anchor.clusterNames[i] == name then
                return
            end
        end
        anchor.clusterNames[#anchor.clusterNames + 1] = name
    end
    remember(JustLevelFilter.KillTargetName(anchor.detail) or JustLevelFilter.ObjectiveLabel(anchor.detail))
    remember(JustLevelFilter.KillTargetName(step.detail) or JustLevelFilter.ObjectiveLabel(step.detail))
    anchor.targets = anchor.targets or {}
    local seen = {}
    for i = 1, #anchor.targets do
        local target = anchor.targets[i]
        local key = target and (target.npcId or target.name)
        if key then
            seen[key] = true
        end
    end
    for i = 1, #(step.targets or {}) do
        local target = step.targets[i]
        local key = target and (target.npcId or target.name)
        if key and not seen[key] then
            seen[key] = true
            anchor.targets[#anchor.targets + 1] = target
        end
    end
    if type(step.places) == "table" and #step.places > 0 then
        anchor.places = anchor.places or {}
        local placed = {}
        for i = 1, #anchor.places do
            local place = anchor.places[i]
            if type(place) == "table" then
                placed[tostring(place.map) .. ":" .. tostring(place.x) .. ":" .. tostring(place.y)] = true
            end
        end
        for i = 1, #step.places do
            local place = step.places[i]
            if type(place) == "table" then
                local key = tostring(place.map) .. ":" .. tostring(place.x) .. ":" .. tostring(place.y)
                if not placed[key] then
                    placed[key] = true
                    anchor.places[#anchor.places + 1] = place
                end
            end
        end
    end
end

-- Collapse objective stops that sit inside CLUSTER_SECONDS of each other.
-- The first stop in each cluster keeps the pin; later ones are dropped and
-- listed on `clustered` so the step label can still name them.
-- A later kill of the same quest stays on the kept stop's target list.
function JustLevelFilter.ClusterObjectives(steps, travel, limitSeconds)
    if type(steps) ~= "table" then
        return {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    limitSeconds = tonumber(limitSeconds) or JustLevelFilter.CLUSTER_SECONDS
    local kept = {}
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" then
            local merged = false
            if step.kind ~= "turnin" and step.kind ~= "pickup" then
                for k = 1, #kept do
                    local anchor = kept[k]
                    if anchor.kind ~= "turnin" and anchor.kind ~= "pickup"
                        and hopSeconds(travel, anchor, step) <= limitSeconds then
                        anchor.clustered = anchor.clustered or {}
                        anchor.clustered[#anchor.clustered + 1] = step.questId or step.key
                        if type(step.workSeconds) == "number" then
                            anchor.workSeconds = (tonumber(anchor.workSeconds) or 60)
                                + step.workSeconds
                        end
                        if anchor.kind == "kill" and step.kind == "kill"
                            and anchor.questId and anchor.questId == step.questId then
                            absorbClusterKill(anchor, step)
                        end
                        merged = true
                        break
                    end
                end
            end
            if not merged then
                kept[#kept + 1] = step
            end
        end
    end
    return kept
end

-- Pins for a kill stop. Outside a dungeon the guide clears map/x/y and leaves
-- the spawn list on `places`, so the room check still has somewhere to measure.
local function killPlaces(step)
    local list = {}
    if type(step) ~= "table" then
        return list
    end
    if type(step.places) == "table" then
        for i = 1, #step.places do
            local place = step.places[i]
            if type(place) == "table" and place.map and type(place.x) == "number" then
                list[#list + 1] = place
            end
        end
    end
    if #list == 0 and step.map and type(step.x) == "number" then
        list[1] = step
    end
    return list
end

-- World yards when the client can place both pins. A dungeon floor with no
-- world position uses the same-map travel scale, so two bosses in one room
-- still read as close. Other maps keep the zone-sized fallback.
local function placeYards(a, b, dungeonFloor)
    if JustLevelTravel and JustLevelTravel.Yards then
        local yards = JustLevelTravel.Yards(a, b)
        if type(yards) == "number" then
            return yards
        end
    end
    if type(a) ~= "table" or type(b) ~= "table" then
        return nil
    end
    if not a.map or a.map ~= b.map or type(a.x) ~= "number" or type(b.x) ~= "number" then
        return nil
    end
    local dx = a.x - b.x
    local dy = (a.y or 0) - (b.y or 0)
    local dist = math.sqrt(dx * dx + dy * dy)
    local kind = JustLevelFilter.MapKind and JustLevelFilter.MapKind(a.map)
    if dungeonFloor or kind == "dungeon" then
        local scale = (JustLevelTravel and JustLevelTravel.SAME_MAP_SCALE) or 600
        return dist * scale
    end
    return dist * 10000
end

local function killsShareStop(a, b)
    local left, right = killPlaces(a), killPlaces(b)
    if #left == 0 or #right == 0 then
        return false
    end
    local limit = JustLevelFilter.CLUSTER_YARDS
    local dungeonFloor = (a and a.insideDungeon) or (b and b.insideDungeon)
    for i = 1, #left do
        for j = 1, #right do
            local yards = placeYards(left[i], right[j], dungeonFloor)
            if type(yards) == "number" and yards <= limit then
                return true
            end
        end
    end
    return false
end

-- Questie marks instance creatures with spawn -1,-1, which JustLevel drops.
-- Cathedral bosses still share a room even when neither kill has a pin.
local SHARED_KILL_ROOM = {
    [3976] = "sm-cathedral",
    [3977] = "sm-cathedral",
    ["Scarlet Commander Mograine"] = "sm-cathedral",
    ["High Inquisitor Whitemane"] = "sm-cathedral",
}

local function killRoom(step)
    if type(step) ~= "table" then
        return nil
    end
    local room
    for i = 1, #(step.targets or {}) do
        local target = step.targets[i]
        local found = target and (SHARED_KILL_ROOM[target.npcId] or SHARED_KILL_ROOM[target.name])
        if found then
            if room and room ~= found then
                return nil
            end
            room = found
        end
    end
    if room then
        return room
    end
    local name = JustLevelFilter.KillTargetName(step.detail)
        or JustLevelFilter.ObjectiveLabel(step.detail)
    return name and SHARED_KILL_ROOM[name] or nil
end

local function killsShareRoom(a, b)
    local left, right = killRoom(a), killRoom(b)
    return left ~= nil and left == right
end

local function killName(step)
    return JustLevelFilter.KillTargetName(step and step.detail)
        or JustLevelFilter.ObjectiveLabel(step and step.detail)
end

local function rememberClusterName(step, name)
    if type(name) ~= "string" or name == "" then
        return
    end
    step.clusterNames = step.clusterNames or {}
    for i = 1, #step.clusterNames do
        if step.clusterNames[i] == name then
            return
        end
    end
    step.clusterNames[#step.clusterNames + 1] = name
end

local function absorbKill(anchor, step)
    rememberClusterName(anchor, killName(anchor))
    rememberClusterName(anchor, killName(step))
    anchor.targets = anchor.targets or {}
    local seen = {}
    for i = 1, #anchor.targets do
        local target = anchor.targets[i]
        local key = target and (target.npcId or target.name)
        if key then
            seen[key] = true
        end
    end
    for i = 1, #(step.targets or {}) do
        local target = step.targets[i]
        local key = target and (target.npcId or target.name)
        if key and not seen[key] then
            seen[key] = true
            anchor.targets[#anchor.targets + 1] = target
        end
    end
    if type(step.workSeconds) == "number" then
        anchor.workSeconds = (tonumber(anchor.workSeconds) or 60) + step.workSeconds
    end
end

-- Dungeon guides list one kill per unfinished boss. Bosses that stand in the
-- same room, such as Mograine beside Whitemane, share the first stop. The
-- later card is dropped; the kept stop still names both targets.
-- Live Questie rows for those bosses are -1,-1, so the room list covers the
-- pair when the distance check has no pins.
-- `skip` leaves a skipped stop alone so it can be restored.
function JustLevelFilter.MergeNearbyKills(steps, skip)
    if type(steps) ~= "table" then
        return steps
    end
    local drop = {}
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not drop[step] and step.kind == "kill"
            and type(step.questId) == "number"
            and not JustLevelFilter.IsSkipped(step, skip) then
            for j = i + 1, #steps do
                local other = steps[j]
                if type(other) == "table" and not drop[other] and other.kind == "kill"
                    and other.questId == step.questId
                    and not JustLevelFilter.IsSkipped(other, skip)
                    and (killsShareStop(step, other) or killsShareRoom(step, other)) then
                    absorbKill(step, other)
                    drop[other] = true
                end
            end
        end
    end
    local kept = {}
    for i = 1, #steps do
        if not drop[steps[i]] then
            kept[#kept + 1] = steps[i]
        end
    end
    return kept
end

local function rememberSharedQuest(anchor, questId)
    questId = tonumber(questId) or 0
    if questId <= 0 then
        return
    end
    anchor.sharedMobQuests = anchor.sharedMobQuests or {}
    for i = 1, #anchor.sharedMobQuests do
        if anchor.sharedMobQuests[i] == questId then
            return
        end
    end
    anchor.sharedMobQuests[#anchor.sharedMobQuests + 1] = questId
end

local function absorbSharedMobKill(anchor, step)
    absorbKill(anchor, step)
    rememberSharedQuest(anchor, step.questId)
end

local function sharedMobCampsOverlap(a, b, skip)
    if not a or not b then
        return false
    end
    if not JustLevelFilter.IsMobCamp(a.kind) or not JustLevelFilter.IsMobCamp(b.kind) then
        return false
    end
    if a.inLog ~= true or b.inLog ~= true then
        return false
    end
    if JustLevelFilter.IsSkipped(a, skip) or JustLevelFilter.IsSkipped(b, skip) then
        return false
    end
    local left, right = tonumber(a.questId) or 0, tonumber(b.questId) or 0
    if left <= 0 or right <= 0 or left == right then
        return false
    end
    return JustLevelFilter.NpcSetsOverlap(JustLevelFilter.MobNpcSet(a), JustLevelFilter.MobNpcSet(b))
end

-- While two in-log quests share a kill mob, one route stop covers both needs.
function JustLevelFilter.MergeSharedMobKills(steps, skip)
    if type(steps) ~= "table" then
        return steps
    end
    local drop = {}
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and not drop[step] and JustLevelFilter.IsMobCamp(step.kind)
            and step.inLog and not JustLevelFilter.IsSkipped(step, skip) then
            for j = i + 1, #steps do
                local other = steps[j]
                if type(other) == "table" and not drop[other] and JustLevelFilter.IsMobCamp(other.kind)
                    and not JustLevelFilter.IsSkipped(other, skip)
                    and sharedMobCampsOverlap(step, other, skip) then
                    absorbSharedMobKill(step, other)
                    drop[other] = true
                end
            end
        end
    end
    local kept = {}
    for i = 1, #steps do
        if not drop[steps[i]] then
            kept[#kept + 1] = steps[i]
        end
    end
    return kept
end

local function firstMobCampStep(chain)
    local stops = chain and chain.stops
    if type(stops) ~= "table" then
        return nil, nil
    end
    for s = chain.at or 1, #stops do
        local step = stops[s]
        if step and not step.skipped and JustLevelFilter.IsMobCamp(step.kind) and step.inLog then
            return step, s
        end
    end
    return nil, nil
end

-- Greedy and beam scoring fold duplicate shared-mob kills across quests before
-- they become two hops.
function JustLevelFilter.FoldSharedMobChains(chains, skip)
    if type(chains) ~= "table" then
        return chains
    end
    local camps = {}
    for c = 1, #chains do
        local chain = chains[c]
        local quest = chain and chain.quest
        if type(quest) == "table" and (quest.skipped or JustLevelFilter.IsSkipped(quest, skip)) then
            -- Filtered quests do not fold into another quest's farm.
        else
            local step, at = firstMobCampStep(chain)
            if step and not JustLevelFilter.IsSkipped(step, skip) then
                camps[#camps + 1] = { chain = chain, step = step, at = at }
            end
        end
    end
    local dropStep = {}
    for i = 1, #camps do
        local left = camps[i]
        if not dropStep[left.step] then
            for j = i + 1, #camps do
                local right = camps[j]
                if not dropStep[right.step] and sharedMobCampsOverlap(left.step, right.step, skip) then
                    local keeper, folded
                    local li = tonumber(left.step.questId) or 0
                    local ri = tonumber(right.step.questId) or 0
                    if li <= ri then
                        keeper, folded = left, right
                    else
                        keeper, folded = right, left
                    end
                    absorbSharedMobKill(keeper.step, folded.step)
                    dropStep[folded.step] = true
                    local stops = folded.chain.stops
                    table.remove(stops, folded.at)
                    if folded.chain.at > folded.at then
                        folded.chain.at = folded.chain.at - 1
                    elseif folded.chain.at == folded.at and folded.chain.at > #stops then
                        folded.chain.at = math.max(1, #stops)
                    end
                end
            end
        end
    end
    local npcGetter = JustLevelData and JustLevelData.QuestKillNpcIds
    if type(npcGetter) == "function" then
        for i = 1, #camps do
            local entry = camps[i]
            if not dropStep[entry.step] then
                local npcs = JustLevelFilter.MobNpcSet(entry.step)
                if next(npcs) then
                    for c = 1, #chains do
                        local quest = chains[c] and chains[c].quest
                        if type(quest) == "table" and quest.inLog and quest.ready
                            and not quest.skipped and not JustLevelFilter.IsSkipped(quest, skip) then
                            local id = tonumber(quest.questId) or 0
                            if id > 0 and id ~= tonumber(entry.step.questId)
                                and JustLevelFilter.NpcSetsOverlap(npcs, npcGetter(id)) then
                                rememberSharedQuest(entry.step, id)
                            end
                        end
                    end
                end
            end
        end
    end
    return chains
end

local function objectiveNamesSharedNpc(step, obj, npcs)
    if type(obj) ~= "table" or type(npcs) ~= "table" then
        return false
    end
    local killName = JustLevelFilter.KillTargetName(obj.text)
    if not killName then
        return false
    end
    for i = 1, #(step.targets or {}) do
        local target = step.targets[i]
        local tid = tonumber(target and target.npcId)
        local tname = target and target.name
        if tid and npcs[tid] and (not tname or tname == killName or killName:find(tname, 1, true) or tname:find(killName, 1, true)) then
            return true
        end
        if tname and tname == killName then
            return true
        end
    end
    return false
end

-- Cross-quest shared kills stay open until every folded quest is done on that mob.
function JustLevelFilter.SharedMobKillStillOpen(step, objectiveLists)
    if type(step) ~= "table" or type(objectiveLists) ~= "table" then
        return false
    end
    if type(step.sharedMobQuests) ~= "table" or #step.sharedMobQuests == 0 then
        return false
    end
    local npcs = JustLevelFilter.MobNpcSet(step)
    if not next(npcs) then
        return false
    end
    for li = 1, #objectiveLists do
        local objectives = objectiveLists[li]
        if type(objectives) == "table" then
            for i = 1, #objectives do
                local obj = objectives[i]
                if type(obj) == "table" and not JustLevelFilter.ObjectiveLineDone(obj)
                    and objectiveNamesSharedNpc(step, obj, npcs) then
                    return true
                end
            end
        end
    end
    return false
end

local function mobCampStepShort(step)
    if type(step) ~= "table" or step.skipped then
        return false
    end
    if step.objectiveDone then
        return false
    end
    local progress = step.progress
    local cur = progress and tonumber(progress.cur)
    local max = progress and tonumber(progress.max)
    if max and max > 0 and cur and cur >= max then
        return false
    end
    return true
end

-- Unfinished kill/collect camps still ahead on this chain (beam cursor), not
-- stale counts on the quest plan from before the farm stop was taken.
local function chainMobFarmShort(chain, npcs, skip)
    if type(chain) ~= "table" or type(npcs) ~= "table" then
        return false
    end
    local quest = chain.quest
    if type(quest) == "table" and (quest.skipped or JustLevelFilter.IsSkipped(quest, skip)) then
        return false
    end
    local stops = chain.stops
    if type(stops) ~= "table" then
        return false
    end
    for s = chain.at or 1, #stops do
        local step = stops[s]
        if step and not step.skipped and JustLevelFilter.IsMobCamp(step.kind)
            and not JustLevelFilter.IsSkipped(step, skip)
            and JustLevelFilter.NpcSetsOverlap(npcs, JustLevelFilter.MobNpcSet(step))
            and mobCampStepShort(step) then
            return true
        end
    end
    return false
end

local function sharedKillSatisfied(chains, anchor, skip)
    if type(anchor) ~= "table" then
        return true
    end
    if mobCampStepShort(anchor) then
        return false
    end
    local npcs = JustLevelFilter.MobNpcSet(anchor)
    if not next(npcs) then
        return true
    end
    for i = 1, #chains do
        if chainMobFarmShort(chains[i], npcs, skip) then
            return false
        end
    end
    return true
end

local function findSharedMobAnchor(chains, questId)
    questId = tonumber(questId)
    if not questId then
        return nil
    end
    for c = 1, #chains do
        local stops = chains[c].stops
        if type(stops) == "table" then
            for s = 1, #stops do
                local step = stops[s]
                if step and JustLevelFilter.IsMobCamp(step.kind)
                    and type(step.sharedMobQuests) == "table" and #step.sharedMobQuests > 0 then
                    if tonumber(step.questId) == questId then
                        return step
                    end
                    for i = 1, #step.sharedMobQuests do
                        if step.sharedMobQuests[i] == questId then
                            return step
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function hopToStep(job, state, step)
    if type(job) ~= "table" or type(step) ~= "table" then
        return math.huge
    end
    if type(job.indexOf) == "table" and type(state) == "table" and type(state.cursorAt) == "number" then
        local at = job.indexOf[step]
        if type(at) == "number" and type(job.matrix) == "table" then
            local row = job.matrix[state.cursorAt]
            local hop = row and row[at]
            if type(hop) == "number" and hop >= 0 then
                return hop
            end
            return 2400
        end
    end
    local from = state and (state.cursor or state.origin) or job.origin
    return hopSeconds(job.travel, from, step)
end

local function nearestFarmHop(chains, npcs, job, state, skip)
    local nearest = math.huge
    for c = 1, #chains do
        local chain = chains[c]
        local quest = chain and chain.quest
        if type(quest) == "table" and quest.inLog and not quest.skipped
            and not JustLevelFilter.IsSkipped(quest, skip) then
            local stops = chain.stops
            if type(stops) == "table" then
                for s = chain.at or 1, #stops do
                    local step = stops[s]
                    if step and mobCampStepShort(step) and JustLevelFilter.IsMobCamp(step.kind)
                        and not JustLevelFilter.IsSkipped(step, skip)
                        and JustLevelFilter.NpcSetsOverlap(npcs, JustLevelFilter.MobNpcSet(step)) then
                        local hop = hopToStep(job, state, step)
                        if hop < nearest then
                            nearest = hop
                        end
                    end
                end
            end
        end
    end
    return nearest
end

local function sharedKillBlocksTurnin(chains, questId, job, state, turninStep)
    questId = tonumber(questId)
    if not questId or type(chains) ~= "table" then
        return false
    end
    local skip = job and job.skip
    local anchor = findSharedMobAnchor(chains, questId)
    local npcs
    if anchor then
        if sharedKillSatisfied(chains, anchor, skip) then
            return false
        end
        npcs = JustLevelFilter.MobNpcSet(anchor)
    else
        local npcGetter = JustLevelData and JustLevelData.QuestKillNpcIds
        if type(npcGetter) ~= "function" then
            return false
        end
        npcs = npcGetter(questId)
        if not next(npcs) then
            return false
        end
        local anyShort = false
        for c = 1, #chains do
            local chain = chains[c]
            local id = tonumber(chain and chain.quest and chain.quest.questId)
            if id and id ~= questId and chainMobFarmShort(chain, npcs, skip) then
                anyShort = true
                break
            end
        end
        if not anyShort then
            return false
        end
    end
    if not next(npcs) then
        return false
    end
    if type(job) ~= "table" or type(state) ~= "table" or type(turninStep) ~= "table" then
        return true
    end
    local farmHop = nearestFarmHop(chains, npcs, job, state, skip)
    if farmHop >= math.huge then
        return false
    end
    local turninHop = hopToStep(job, state, turninStep)
    if turninHop <= farmHop + 1e-6 then
        local turninQuest = nil
        for c = 1, #chains do
            local chain = chains[c]
            local step = chain and chain.stops and chain.stops[chain.at or 1]
            if step == turninStep then
                turninQuest = chain.quest
                break
            end
        end
        if type(turninQuest) == "table" and turninQuest.ready then
            return false
        end
    end
    return true
end

-- Npc ids on mob camps on the beam path or far route steps (`OrderByYards`).
-- Far list entries are usually steps; quest plans with objectives still work.
function JustLevelFilter.RouteSharedMobNpcSet(orderedSteps, farEntries)
    local routeNpcs = {}
    local function addCamp(step)
        if step and JustLevelFilter.IsMobCamp(step.kind) then
            local npcs = JustLevelFilter.MobNpcSet(step)
            for npcId in pairs(npcs) do
                routeNpcs[npcId] = true
            end
        end
    end
    local function addFar(entry)
        if not entry then
            return
        end
        if JustLevelFilter.IsMobCamp(entry.kind) then
            addCamp(entry)
            return
        end
        local objs = entry.objectives
        if type(objs) == "table" then
            for oi = 1, #objs do
                addCamp(objs[oi])
            end
        end
    end
    for ri = 1, #(orderedSteps or {}) do
        addCamp(orderedSteps[ri])
    end
    for pi = 1, #(farEntries or {}) do
        addFar(farEntries[pi])
    end
    return routeNpcs
end

-- A pickup for an off-route quest that shares this camp's npc ids gathers before
-- the kill so both quests are in the log first. `candidatePlans` are acceptable
-- quest plans (optional, far, or stubs fleshed by the caller). Skipped rows stay
-- alone; filters only gate auto-grab.
function JustLevelFilter.InjectSharedMobPickups(steps, candidatePlans, planOnRoute, skip)
    if type(steps) ~= "table" then
        return steps or {}
    end
    planOnRoute = planOnRoute or function()
        return false
    end
    local injectedQuest = {}
    local function pickupListed(questId)
        questId = tonumber(questId)
        if not questId or injectedQuest[questId] then
            return injectedQuest[questId] and true or false
        end
        for si = 1, #steps do
            local step = steps[si]
            if step and not step.skipped and step.kind == "pickup" and not step.activateItem
                and tonumber(step.questId) == questId then
                return true
            end
        end
        return false
    end
    local i = 1
    while i <= #steps do
        local camp = steps[i]
        if camp and not camp.skipped and JustLevelFilter.IsMobCamp(camp.kind) then
            local campNpcs = JustLevelFilter.MobNpcSet(camp)
            if next(campNpcs) then
                local pullAt = {}
                for p = 1, #(candidatePlans or {}) do
                    local plan = candidatePlans[p]
                    local pid = tonumber(plan and plan.questId) or 0
                    local start = plan and plan.start
                    if pid > 0 and start and not start.skipped and not plan.inLog
                        and not planOnRoute(pid) and not JustLevelFilter.IsSkipped({ questId = pid }, skip)
                        and not pickupListed(pid)
                        and start.kind == "pickup" and not start.activateItem
                        and JustLevelFilter.NpcSetsOverlap(campNpcs, JustLevelFilter.QuestKillNpcSet(plan)) then
                        local planNpcs = JustLevelFilter.QuestKillNpcSet(plan)
                        if next(planNpcs) then
                            local stamp = {}
                            for npcId in pairs(planNpcs) do
                                stamp[npcId] = true
                            end
                            start.sharedMobNpcIds = stamp
                        end
                        injectedQuest[pid] = true
                        pullAt[#pullAt + 1] = start
                    end
                end
                if #pullAt > 0 then
                    table.sort(pullAt, function(a, b)
                        return (tonumber(a.questId) or 0) < (tonumber(b.questId) or 0)
                    end)
                    for p = #pullAt, 1, -1 do
                        table.insert(steps, i, pullAt[p])
                    end
                    i = i + #pullAt
                end
            end
        end
        i = i + 1
    end
    return steps
end

-- A merged kill stays open while any boss folded into it is still short.
-- Missing log lines count as open so the stop is not dropped early.
function JustLevelFilter.ClusterStillOpen(step, objectives)
    local names = step and step.clusterNames
    if type(names) ~= "table" or #names < 2 or type(objectives) ~= "table" then
        return false
    end
    for n = 1, #names do
        local want = names[n]
        local found = false
        for i = 1, #objectives do
            local obj = objectives[i]
            if type(obj) == "table" then
                local have = JustLevelFilter.KillTargetName(obj.text)
                    or JustLevelFilter.ObjectiveLabel(obj.text)
                if have and have == want then
                    found = true
                    if not obj.finished then
                        local cur = tonumber(obj.numFulfilled)
                        local max = tonumber(obj.numRequired)
                        if not cur or not max or max <= 0 or cur < max then
                            return true
                        end
                    end
                    break
                end
            end
        end
        if not found then
            return true
        end
    end
    return false
end

-- The dynamic list is always the best path. World yards supply travel time,
-- then a beam search orders the stops. A quest is its start, then its
-- objectives, then its turn-in. `afterQuest` keeps a follow-up locked until
-- that turn-in is taken. The beam moves a chain forward. It does not reverse
-- a run of steps, which would turn a one-way boat or a flight around.
-- Route Strategy can swap travel-time beam scoring for XP/travel or nearest.
function JustLevelFilter.RouteNote(strategy)
    strategy = JustLevelFilter.NormalizeRouteStrategy(strategy)
    if strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
        return "Each next stop is the best experience per travel time among legal objectives."
    end
    if strategy == JustLevelFilter.ROUTE_STRATEGY_NEAREST then
        return "Each next stop is the nearest legal objective. Clustering and beam search stay off."
    end
    return "World yards score these stops with a beam search, including follow-ups up to three turn-ins ahead."
end

-- Dungeons report "party", raids "raid", and battlegrounds "pvp".
function JustLevelFilter.PausesRouting(kind)
    return kind == "party" or kind == "raid" or kind == "pvp"
end

-- A finished objective leaves the list already on screen. The turn-in and any
-- objective still open stay, in the same order. A skipped row stays so it can
-- be restored. Returns the kept steps and whether anything left.
function JustLevelFilter.DropFinishedObjectives(steps)
    if type(steps) ~= "table" then
        return steps, false
    end
    local kept = {}
    local dropped = false
    for i = 1, #steps do
        local step = steps[i]
        if type(step) == "table" and step.objectiveDone and not step.skipped then
            dropped = true
        else
            kept[#kept + 1] = step
        end
    end
    if not dropped then
        return steps, false
    end
    return kept, true
end

local function isTurnin(step)
    return type(step) == "table" and step.kind == "turnin"
end

-- Remaining stops in the only order that can finish the quest.
-- inLog means the start is already done. ready means only the turn-in is left.
-- Skipped steps stay out of the pathing score.
local function stopsOf(quest)
    local stops = {}
    local function add(step)
        if type(step) == "table" and not step.skipped then
            stops[#stops + 1] = step
        end
    end
    if type(quest) ~= "table" or quest.skipped then
        return stops
    end
    if not quest.inLog and not quest.ready then
        add(quest.start)
    end
    if not quest.ready then
        local objectives = quest.objectives
        if type(objectives) == "table" then
            for i = 1, #objectives do
                add(objectives[i])
            end
        end
    end
    add(quest.turnin)
    return stops
end

-- Keep the nearest quests until their remaining stops fill the score budget.
-- Whole quests stay together so a turn-in is never scored without its work.
-- `onStep` runs after each pathing hop so a far score can yield between them.
function JustLevelFilter.CapScoreQuests(quests, origin, travel, maxStops, onStep)
    maxStops = math.floor(tonumber(maxStops) or JustLevelFilter.SCORE_STEPS or 8)
    if type(quests) ~= "table" or maxStops < 1 then
        return {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    local rows = {}
    local total = 0
    for i = 1, #quests do
        local quest = quests[i]
        local stops = stopsOf(quest)
        local count = #stops
        if count > 0 then
            total = total + count
            rows[#rows + 1] = {
                quest = quest,
                index = i,
                stops = count,
                first = stops[1],
            }
        end
    end
    if #rows == 0 then
        return {}
    end
    if total <= maxStops then
        local kept = {}
        for i = 1, #rows do
            kept[i] = rows[i].quest
        end
        return kept
    end
    for i = 1, #rows do
        rows[i].hop = hopSeconds(travel, origin, rows[i].first)
        if type(onStep) == "function" then
            onStep()
        end
    end
    table.sort(rows, function(a, b)
        if math.abs(a.hop - b.hop) > 1e-9 then
            return a.hop < b.hop
        end
        return a.index < b.index
    end)
    local chosen = {}
    local used = 0
    for i = 1, #rows do
        if used >= maxStops then
            break
        end
        chosen[#chosen + 1] = rows[i]
        used = used + rows[i].stops
    end
    table.sort(chosen, function(a, b)
        return a.index < b.index
    end)
    local kept = {}
    for i = 1, #chosen do
        kept[i] = chosen[i].quest
    end
    return kept
end

-- A stop with no yard measurement is not nearby. The near prefix stops at the
-- first stop outside the range so a turn-in is never scored ahead of its work.
local function questFromStops(quest, stops)
    local copy = {}
    for key, value in pairs(quest) do
        copy[key] = value
    end
    copy.start = nil
    copy.objectives = nil
    copy.turnin = nil
    copy.ready = false
    local objectives = {}
    local sawWork = false
    for i = 1, #stops do
        local step = stops[i]
        if step.kind == "pickup" then
            copy.start = step
            sawWork = true
        elseif step.kind == "turnin" then
            copy.turnin = step
        else
            objectives[#objectives + 1] = step
            sawWork = true
        end
    end
    if #objectives > 0 then
        copy.objectives = objectives
    end
    if copy.turnin and not sawWork then
        copy.ready = true
    end
    return copy
end

function JustLevelFilter.SplitQuest(quest, limit)
    limit = tonumber(limit) or JustLevelFilter.NEAR_YARDS or 200
    local stops = stopsOf(quest)
    if #stops == 0 then
        return nil, nil
    end
    local count = 0
    for i = 1, #stops do
        local yards = tonumber(stops[i].yards)
        if not yards or yards > limit then
            break
        end
        count = count + 1
    end
    if count == 0 then
        return nil, quest
    end
    if count == #stops then
        return quest, nil
    end
    local nearStops, farStops = {}, {}
    for i = 1, count do
        nearStops[i] = stops[i]
    end
    for i = count + 1, #stops do
        farStops[#farStops + 1] = stops[i]
    end
    return questFromStops(quest, nearStops), questFromStops(quest, farStops)
end

-- A walk scores stops inside NEAR_YARDS. When none of them are that close,
-- the nearest farther stops are scored instead. An empty frontier finishes
-- the search at cost 0, and the yard list is what gets shown.
function JustLevelFilter.ScoreFrontier(frontier, farPlans)
    if type(frontier) ~= "table" then
        frontier = {}
    end
    if type(farPlans) ~= "table" then
        farPlans = {}
    end
    if frontier[1] or not farPlans[1] then
        return frontier, farPlans
    end
    return farPlans, {}
end

-- The list paint measures the pin and every spawn. Visit them here so the
-- scan can yield between map reads. A finished list then finds those pins
-- already placed.
function JustLevelFilter.VisitPins(step, visit)
    if type(step) ~= "table" or type(visit) ~= "function" then
        return 0
    end
    local seen = 0
    local function one(pin)
        if type(pin) ~= "table" then
            return
        end
        seen = seen + 1
        visit(pin)
    end
    one(step)
    local places = step.places
    if type(places) == "table" then
        for i = 1, #places do
            if places[i] ~= step then
                one(places[i])
            end
        end
    end
    return seen
end

-- Cheap order for stops the pathing addon is not scoring. Chain order stays,
-- and a follow-up stays behind the turn-in that unlocks it. A stop outside
-- the zone `origin` is in pays `taxYards` on top of its distance.
function JustLevelFilter.OrderByYards(quests, origin, taxYards, parentOf, typeOf)
    local chains = {}
    for i = 1, #(quests or {}) do
        local quest = quests[i]
        local stops = stopsOf(quest)
        if #stops > 0 then
            chains[#chains + 1] = {
                quest = quest,
                stops = stops,
                at = 1,
                id = tonumber(quest.questId) or 0,
            }
        end
    end
    local function blocked(chain)
        local need = tonumber(chain.quest and chain.quest.afterQuest) or 0
        if need <= 0 then
            return false
        end
        for i = 1, #chains do
            local other = chains[i]
            if other.id == need then
                for s = other.at, #other.stops do
                    if isTurnin(other.stops[s]) then
                        return true
                    end
                end
                return false
            end
        end
        return false
    end
    local path = {}
    local guard = 0
    for i = 1, #chains do
        guard = guard + #chains[i].stops
    end
    while guard > 0 do
        guard = guard - 1
        local best, bestYards, bestId
        for i = 1, #chains do
            local chain = chains[i]
            local step = chain.stops[chain.at]
            if step and not blocked(chain) then
                local yards = tonumber(step.yards) or 1e9
                if origin then
                    yards = yards + JustLevelFilter.ContextSwitchYards(origin, step, taxYards, parentOf, typeOf)
                end
                local better = not best
                    or yards < bestYards - 1e-9
                    or (math.abs(yards - bestYards) <= 1e-9 and chain.id < bestId)
                if better then
                    best, bestYards, bestId = chain, yards, chain.id
                end
            end
        end
        if not best then
            break
        end
        path[#path + 1] = best.stops[best.at]
        best.at = best.at + 1
    end
    return path
end

local function clusterQuestObjectives(quest, travel)
    if type(quest) ~= "table" or type(quest.objectives) ~= "table" then
        return quest
    end
    local clustered = JustLevelFilter.ClusterObjectives(quest.objectives, travel)
    if #clustered == #quest.objectives then
        return quest
    end
    local copy = {}
    for key, value in pairs(quest) do
        copy[key] = value
    end
    copy.objectives = clustered
    return copy
end

local function chainsOf(quests, travel, onStep, cluster)
    local list = {}
    if cluster == nil then
        cluster = true
    end
    for i = 1, #(quests or {}) do
        local quest = quests[i]
        if cluster then
            quest = clusterQuestObjectives(quest, travel)
        end
        local stops = stopsOf(quest)
        if #stops > 0 then
            list[#list + 1] = {
                quest = quest,
                stops = stops,
                at = 1,
            }
        end
        if type(onStep) == "function" then
            onStep()
        end
    end
    return list
end

local function questIdOf(chain)
    local quest = chain and chain.quest
    return tonumber(quest and quest.questId) or 0
end

-- Prefer a quest that unlocks a follow-up when travel time ties.
local function followRank(chain)
    local quest = chain and chain.quest
    if quest and (quest.unlocksFollowUp or (tonumber(quest.nextChain) or 0) > 0) then
        return 0
    end
    local step = chain and chain.stops and chain.stops[chain.at]
    if step and step.unlocksFollowUp then
        return 0
    end
    return 1
end

-- The preview advances cursors in place, so it needs its own copies.
local function cloneChains(chains)
    local copy = {}
    for i = 1, #chains do
        local chain = chains[i]
        copy[i] = {
            quest = chain.quest,
            stops = chain.stops,
            at = chain.at,
        }
    end
    return copy
end

-- Search states never move a cursor in place. Only the chain we advance
-- needs a new record; the others can be shared by the surviving paths.
local function advancePath(state, index)
    local chains, path = {}, {}
    for i = 1, #state.chains do
        chains[i] = state.chains[i]
    end
    local chain = chains[index]
    chains[index] = { quest = chain.quest, stops = chain.stops, at = chain.at + 1 }
    for i = 1, #state.path do
        path[i] = state.path[i]
    end
    path[#path + 1] = chain.stops[chain.at]
    return chains, path
end

local function remainingStops(chains)
    local n = 0
    for i = 1, #chains do
        local chain = chains[i]
        n = n + math.max(0, #chain.stops - chain.at + 1)
    end
    return n
end

-- A follow-up stays locked until `afterQuest` has been turned in.
local function chainBlocked(chains, chain)
    local need = tonumber(chain.quest and chain.quest.afterQuest) or 0
    if need <= 0 then
        return false
    end
    for i = 1, #chains do
        local other = chains[i]
        if questIdOf(other) == need then
            local stops = other.stops
            for s = other.at, #stops do
                if isTurnin(stops[s]) then
                    return true
                end
            end
            return false
        end
    end
    return false
end

local function matrixHop(job, fromAt, toAt)
    local row = job.matrix[fromAt]
    local hop = row and row[toAt]
    if type(hop) ~= "number" or hop < 0 then
        return 2400
    end
    return hop
end

local function sameByMatrix(job, a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    if type(a.wx) == "number" and type(b.wx) == "number"
        and JustLevelTravel and JustLevelTravel.Yards then
        local yards = JustLevelTravel.Yards(a, b)
        if type(yards) == "number" then
            return yards <= (JustLevelFilter.HUB_YARDS or 80)
        end
    end
    if not a.map or a.map ~= b.map then
        return false
    end
    local ia, ib = job.indexOf[a], job.indexOf[b]
    if not ia or not ib then
        return false
    end
    return matrixHop(job, ia, ib) <= JustLevelFilter.SAME_PLACE_SECONDS
end

local function matrixBatch(job, chains, chain, step)
    if not isTurnin(step) then
        return 0
    end
    local bonus = 0
    for i = 1, #chains do
        local other = chains[i]
        if other ~= chain then
            local nextStop = other.stops[other.at]
            if isTurnin(nextStop) and sameByMatrix(job, step, nextStop) then
                bonus = bonus + matrixHop(job, job.indexOf[step], job.indexOf[nextStop])
            end
        end
    end
    return bonus
end

local function rankStates(a, b)
    if math.abs(a.cost - b.cost) > 1e-9 then
        return a.cost < b.cost
    end
    local at, bt = a.travel or 0, b.travel or 0
    if math.abs(at - bt) > 1e-9 then
        return at < bt
    end
    local af, bf = a.follow or 1, b.follow or 1
    if af ~= bf then
        return af < bf
    end
    return (a.id or 0) < (b.id or 0)
end

local function stepXpOf(step)
    local xp = tonumber(step and step.xp) or 0
    if xp < 0 then
        return 0
    end
    return xp
end

local function scoredCost(strategy, travel, xp)
    if strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
        if travel <= 1e-9 then
            return xp > 0 and -1e12 or 0
        end
        return -(xp / travel)
    end
    return travel
end

-- Nil pauses a layer between parents; false ends the search. Keep the
-- previous beam intact for previews until every parent has competed.
local function expandBeam(job, stop)
    local expanded = job.expanding
    if not expanded then
        if job.guard <= 0 then
            return false
        end
        job.guard = job.guard - 1
        expanded = {}
    end
    local width = job.width
    local strategy = job.strategy or JustLevelFilter.ROUTE_STRATEGY_TRAVEL
    for b = job.expandAt or 1, #job.beam do
        local state = job.beam[b]
        local options = 0
        for i = 1, #state.chains do
            local chain = state.chains[i]
            local step = chain.stops[chain.at]
            if step and not chainBlocked(state.chains, chain)
                and not (isTurnin(step) and sharedKillBlocksTurnin(state.chains, step.questId, job, state, step)) then
                options = options + 1
                local at = job.indexOf[step]
                local hop = matrixHop(job, state.cursorAt, at)
                local batch = 0
                if strategy == JustLevelFilter.ROUTE_STRATEGY_TRAVEL then
                    batch = matrixBatch(job, state.chains, chain, step)
                end
                local travel = (state.travel or 0) + hop - batch
                if travel < 0 then
                    travel = 0
                end
                local xp = (state.xp or 0) + stepXpOf(step)
                local cost = scoredCost(strategy, travel, xp)
                expanded[#expanded + 1] = {
                    parent = state,
                    choice = i,
                    cursorAt = at,
                    cost = cost,
                    travel = travel,
                    xp = xp,
                    id = questIdOf(chain),
                    follow = followRank(chain),
                }
            end
        end
        if options == 0 then
            local pending = false
            for i = 1, #state.chains do
                if state.chains[i].stops[state.chains[i].at] then
                    pending = true
                    break
                end
            end
            if not pending and (not job.best or state.cost < job.best.cost - 1e-9
                or (math.abs(state.cost - job.best.cost) <= 1e-9
                    and (state.travel or 0) < (job.best.travel or 0) - 1e-9)) then
                -- A finished route stays out of the beam so a cheap prefix cannot evict it.
                job.best = state
            end
        end
        if stop and stop() then
            job.expanding, job.expandAt = expanded, b + 1
            return nil
        end
    end
    job.expanding, job.expandAt = nil, nil
    if #expanded == 0 then
        return false
    end
    table.sort(expanded, rankStates)
    -- Rank first: most candidates never become a path.
    local beam = {}
    for i = 1, math.min(width, #expanded) do
        local child = expanded[i]
        child.chains, child.path = advancePath(child.parent, child.choice)
        child.parent, child.choice = nil, nil
        beam[i] = child
    end
    job.beam = beam
    return true
end

local function remainingChainXp(chain)
    local xp = 0
    if type(chain) ~= "table" or type(chain.stops) ~= "table" then
        return 0
    end
    for s = chain.at or 1, #chain.stops do
        xp = xp + stepXpOf(chain.stops[s])
    end
    return xp
end

-- Greedy next legal stop. `nearest` minimizes hop seconds. `xpTravel`
-- maximizes remaining quest XP per hop (xp / travel). No travel matrix or beam.
local function expandGreedy(job)
    if job.guard <= 0 then
        return false
    end
    job.guard = job.guard - 1
    local state = job.beam and job.beam[1]
    if type(state) ~= "table" then
        return false
    end
    local strategy = job.strategy or JustLevelFilter.ROUTE_STRATEGY_NEAREST
    local bestI, bestHop, bestId, bestCost
    for i = 1, #state.chains do
        local chain = state.chains[i]
        local step = chain.stops[chain.at]
        if step and not chainBlocked(state.chains, chain)
            and not (isTurnin(step) and sharedKillBlocksTurnin(state.chains, step.questId, job, state, step)) then
            local from = state.cursor or job.origin
            local hop = hopSeconds(job.travel, from, step)
            local id = questIdOf(chain)
            local cost = hop
            if strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
                cost = scoredCost(strategy, hop, remainingChainXp(chain))
            end
            local better = not bestI
                or cost < bestCost - 1e-9
                or (math.abs(cost - bestCost) <= 1e-9 and (
                    hop < bestHop - 1e-9
                    or (math.abs(hop - bestHop) <= 1e-9 and id < bestId)
                ))
            if better then
                bestI, bestHop, bestId, bestCost = i, hop, id, cost
            end
        end
    end
    if not bestI then
        local pending = false
        for i = 1, #state.chains do
            if state.chains[i].stops[state.chains[i].at] then
                pending = true
                break
            end
        end
        if not pending then
            job.best = state
        end
        return false
    end
    local chain = state.chains[bestI]
    local step = chain.stops[chain.at]
    step.hopSeconds = bestHop
    local nextChains, nextPath = advancePath(state, bestI)
    local travel = (state.travel or 0) + bestHop
    local xp = (state.xp or 0) + stepXpOf(step)
    job.beam = {
        {
            chains = nextChains,
            path = nextPath,
            cursor = step,
            cost = scoredCost(strategy, travel, xp),
            travel = travel,
            xp = xp,
        },
    }
    return true
end

local function stampMatrix(job, path)
    local total, cursor = 0, 0
    for i = 1, #path do
        local at = job.indexOf[path[i]] or cursor
        local hop = matrixHop(job, cursor, at)
        path[i].hopSeconds = hop
        total = total + hop
        cursor = at
    end
    return total
end

-- The best partial route, with whatever is left appended so the list stays whole.
local function previewPath(job)
    local state = job.best or (job.beam and job.beam[1])
    if not state then
        return {}
    end
    local path = {}
    for i = 1, #state.path do
        path[i] = state.path[i]
    end
    local chains = cloneChains(state.chains)
    local guard = 0
    for i = 1, #chains do
        guard = guard + #chains[i].stops
    end
    while guard > 0 do
        guard = guard - 1
        local picked, pickedId
        for i = 1, #chains do
            local chain = chains[i]
            local step = chain.stops[chain.at]
            if step and not chainBlocked(chains, chain) then
                local id = questIdOf(chain)
                if not picked or id < pickedId then
                    picked, pickedId = chain, id
                end
            end
        end
        if not picked then
            for i = 1, #chains do
                local chain = chains[i]
                while chain.stops[chain.at] do
                    path[#path + 1] = chain.stops[chain.at]
                    chain.at = chain.at + 1
                end
            end
            break
        end
        path[#path + 1] = picked.stops[picked.at]
        picked.at = picked.at + 1
    end
    return path
end

-- Price only possible transitions for the beam. `cachedHop` may supply an
-- already known cost without starting any cold travel work.
-- `strategy` is the Leveling Route Strategy (travel / xpTravel / nearest).
function JustLevelFilter.StartBestPath(quests, origin, travel, skipCap, onStep, strategy, cachedHop, skip)
    if type(quests) ~= "table" then
        quests = {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    if type(origin) ~= "table" then
        origin = {}
    end
    strategy = JustLevelFilter.NormalizeRouteStrategy(strategy)
    quests = JustLevelFilter.MarkFollowUps(quests)
    if not skipCap then
        quests = JustLevelFilter.CapScoreQuests(quests, origin, travel, JustLevelFilter.SCORE_STEPS)
    end
    local cluster = strategy ~= JustLevelFilter.ROUTE_STRATEGY_NEAREST
    local root = chainsOf(quests, travel, onStep, cluster)
    JustLevelFilter.FoldSharedMobChains(root, skip)
    local job = {
        travel = travel,
        origin = origin,
        skip = skip,
        strategy = strategy,
        width = JustLevelFilter.BeamWidth(JustLevelFilter.BEAM_WIDTH),
        phase = "done",
        path = {},
        seconds = 0,
        beam = { { path = {}, chains = {}, cursorAt = 0, cost = 0, travel = 0, xp = 0 } },
        matrix = {},
        indexOf = {},
        nodes = {},
        fills = {},
        prefilled = 0,
        fillAt = 1,
        guard = 0,
    }
    if #root == 0 then
        return job
    end
    if strategy == JustLevelFilter.ROUTE_STRATEGY_NEAREST
        or strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
        job.phase = "greedy"
        job.beam = {
            {
                chains = cloneChains(root),
                path = {},
                cursor = origin,
                cost = 0,
                travel = 0,
                xp = 0,
            },
        }
        job.guard = remainingStops(root) + 2
        return job
    end
    local indexOf, nodes, owner, position = {}, {}, {}, {}
    local n = 0
    for c = 1, #root do
        local stops = root[c].stops
        for s = 1, #stops do
            local step = stops[s]
            if not indexOf[step] then
                n = n + 1
                nodes[n] = step
                indexOf[step] = n
                owner[n], position[n] = c, s
            else
                -- A shared step may be reached at more than one position.
                local at = indexOf[step]
                owner[at], position[at] = nil, nil
            end
        end
    end
    local function possible(i, j)
        if i == 0 then
            return not position[j] or position[j] == 1
        end
        -- A chain can advance by one stop, never backwards or over a stop.
        -- Keep both directions between chains for turn-in bonuses and rides.
        return i ~= j and (not owner[i] or owner[i] ~= owner[j] or position[j] == position[i] + 1)
    end
    local matrix = {}
    for i = 0, n do
        matrix[i] = {}
        matrix[i][i] = 0
    end
    local fills = {}
    for i = 0, n do
        local from = i == 0 and origin or nodes[i]
        -- The player starts the route but is never a destination.
        for j = 1, n do
            if possible(i, j) then
                local hop = cachedHop and cachedHop(from, nodes[j])
                if type(hop) == "number" and hop >= 0 then
                    matrix[i][j] = hop
                    job.prefilled = job.prefilled + 1
                else
                    fills[#fills + 1] = { i, j }
                end
                if cachedHop and type(onStep) == "function" then
                    onStep()
                end
            end
        end
    end
    job.phase = "matrix"
    job.matrix = matrix
    job.indexOf = indexOf
    job.nodes = nodes
    job.fills = fills
    job.beam = {
        {
            chains = cloneChains(root),
            path = {},
            cursorAt = 0,
            cost = 0,
            travel = 0,
            xp = 0,
        },
    }
    job.guard = remainingStops(root) + 2
    return job
end

-- `startedAt` reuses this resume's scan clock so matrix fills do not take a
-- fresh 4 ms after reading the quest log already spent the frame.
function JustLevelFilter.StepBestPath(job, budgetMs, clock, startedAt)
    if type(job) ~= "table" then
        return {}, 0, true
    end
    if job.phase == "done" then
        return job.path or {}, job.seconds or 0, true
    end
    local shared = type(startedAt) == "number"
    local started
    if type(clock) == "function" and type(budgetMs) == "number" then
        if shared then
            started = startedAt
        else
            started = clock()
        end
    end
    local function over()
        if type(started) ~= "number" or type(clock) ~= "function" then
            return false
        end
        local now = clock()
        return type(now) == "number" and (now - started) >= budgetMs
    end
    local filled = 0
    -- Cell caps only apply while a frame clock is slicing the search.
    -- PlanRoute fills the whole matrix in one call with no clock.
    local slicing = type(started) == "number" and type(clock) == "function" and type(budgetMs) == "number"
    local matrixCap = tonumber(JustLevelFilter.SLICE_MATRIX_CAP) or 1
    if matrixCap < 1 then
        matrixCap = 1
    end
    local function matrixStop()
        if not slicing then
            return false
        end
        if over() then
            return true
        end
        return filled >= matrixCap
    end
    while job.phase == "matrix" do
        if job.fillAt > #job.fills then
            job.phase = "search"
            break
        end
        -- Yield before another hop when this slice is already on budget, or
        -- when the matrix cell cap is hit. Checking only after hopSeconds let
        -- one cross-zone boat/flight pair push a resume past the frame budget.
        if filled > 0 and matrixStop() then
            return previewPath(job), 0, false
        end
        -- A shared scan clock that already spent the frame starts no cells.
        -- A fresh slice still fills at least one so progress cannot stall.
        if filled == 0 and shared and over() then
            return previewPath(job), 0, false
        end
        local pair = job.fills[job.fillAt]
        local from = pair[1] == 0 and job.origin or job.nodes[pair[1]]
        local to = job.nodes[pair[2]]
        -- Mid-hop yield: Travel checks the same clock between nearest/flight
        -- and boat dock yards. An unfinished cell leaves fillsAt alone so the
        -- next resume retries with warmer dock/flight caches.
        if slicing and JustLevelTravel and JustLevelTravel.BeginHopSlice then
            JustLevelTravel.BeginHopSlice(over)
        end
        local hop = hopSeconds(job.travel, from, to)
        local hopYielded = false
        if slicing and JustLevelTravel and JustLevelTravel.EndHopSlice then
            hopYielded = JustLevelTravel.EndHopSlice()
        end
        if hopYielded then
            return previewPath(job), 0, false
        end
        job.fillAt = job.fillAt + 1
        job.matrix[pair[1]][pair[2]] = hop
        filled = filled + 1
        JustLevelFilter.NoteTickWork("matrix", 1)
        if matrixStop() then
            return previewPath(job), 0, false
        end
    end
    -- Matrix just used this slice's budget. The beam waits for the next frame.
    if slicing and job.phase == "search" and filled > 0 and over() then
        return previewPath(job), 0, false
    end
    local expanded = 0
    while job.phase == "greedy" do
        if slicing and expanded > 0 and over() then
            return previewPath(job), 0, false
        end
        if slicing and expanded == 0 and shared and over() then
            return previewPath(job), 0, false
        end
        if not expandGreedy(job) then
            job.phase = "done"
            break
        end
        expanded = expanded + 1
        if slicing and over() then
            return previewPath(job), 0, false
        end
    end
    while job.phase == "search" do
        if slicing and expanded > 0 and over() then
            return previewPath(job), 0, false
        end
        if slicing and expanded == 0 and shared and over() then
            return previewPath(job), 0, false
        end
        local advanced = expandBeam(job, slicing and over)
        if advanced == nil then
            return previewPath(job), 0, false
        end
        if not advanced then
            job.phase = "done"
            break
        end
        expanded = expanded + 1
        if slicing and over() then
            return previewPath(job), 0, false
        end
    end
    local best = job.best or (job.beam and job.beam[1])
    local path = best and best.path or {}
    job.path = path
    if job.strategy == JustLevelFilter.ROUTE_STRATEGY_NEAREST
        or job.strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
        local total = 0
        for i = 1, #path do
            total = total + (tonumber(path[i].hopSeconds) or 0)
        end
        job.seconds = total
    else
        job.seconds = stampMatrix(job, path)
    end
    job.phase = "done"
    return path, job.seconds, true
end

local function stampHops(path, origin, travel, onStep)
    local total, cursor = 0, origin
    for i = 1, #path do
        local hop = hopSeconds(travel, cursor, path[i])
        path[i].hopSeconds = hop
        total = total + hop
        cursor = path[i]
        if type(onStep) == "function" then
            onStep()
        end
    end
    return total
end

-- Asks `travel` — the pathing addon's times — and scores the order.
-- Returns the ordered stops, the travel seconds, and the strategy id used
-- ("least" for Travel Time Saver so older callers keep matching).
function JustLevelFilter.PlanRoute(quests, origin, travel, strategy)
    if type(quests) ~= "table" then
        quests = {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    strategy = JustLevelFilter.NormalizeRouteStrategy(strategy)
    quests = JustLevelFilter.MarkFollowUps(quests)
    local job = JustLevelFilter.StartBestPath(quests, origin, travel, nil, nil, strategy)
    local path, seconds = JustLevelFilter.StepBestPath(job)
    path = JustLevelFilter.MergeSharedMobKills(path or {})
    path = JustLevelFilter.PreferSharedMobPickups(path or {})
    local tag = "least"
    if strategy == JustLevelFilter.ROUTE_STRATEGY_XP then
        tag = "xpTravel"
    elseif strategy == JustLevelFilter.ROUTE_STRATEGY_NEAREST then
        tag = "nearest"
    end
    return path, seconds or 0, tag
end

local SEARCH_STOPS = 3
local SEARCH_STEPS = 12
local PICKUP_POOL = 16

-- Extra seconds to step off the path at `index`, visit `stop`, and rejoin.
-- The first index is the player's spot. Later stops of this quest cannot
-- land before it.
local function insertExtra(path, origin, index, stop, travel)
    local prev = index <= 1 and origin or path[index - 1]
    local nxt = path[index]
    local extra
    if nxt then
        extra = hopSeconds(travel, prev, stop) + hopSeconds(travel, stop, nxt) - hopSeconds(travel, prev, nxt)
    else
        extra = hopSeconds(travel, prev, stop)
    end
    if type(extra) ~= "number" or extra < 0 then
        extra = 0
    end
    return extra
end

-- Place the quest in order: start, then objectives, then turn-in.
-- The first few stops try the gaps in the front of the path. The rest sit
-- with the last of those, so a town of givers is a short walk of hops
-- instead of every arrangement of the whole route.
local function bestMerge(path, origin, stops, travel, onStep)
    local working = {}
    for i = 1, #(path or {}) do
        working[i] = path[i]
    end
    local extraTotal = 0
    local floorAt = 1
    for i = 1, #stops do
        local last = floorAt
        if i <= SEARCH_STOPS then
            last = math.min(#working + 1, SEARCH_STEPS + 1)
            if last < floorAt then
                last = floorAt
            end
        end
        local bestExtra, bestPos = math.huge, floorAt
        for insertAt = floorAt, last do
            local extra = insertExtra(working, origin, insertAt, stops[i], travel)
            if extra < bestExtra then
                bestExtra, bestPos = extra, insertAt
            end
            if type(onStep) == "function" then
                onStep()
            end
        end
        table.insert(working, bestPos, stops[i])
        extraTotal = extraTotal + bestExtra
        floorAt = bestPos + 1
    end
    return extraTotal, working
end

-- Weave pickup quests into a route where the extra walk is smallest.
-- Each pickup keeps start, then objectives, then turn-in.
-- `limit` is how many quests to add. `capSeconds` drops a detour that is longer.
-- `onStep` runs after each pathing hop so the weave can yield between them.
function JustLevelFilter.SpliceQuestChains(path, quests, origin, travel, limit, capSeconds, onStep)
    local result = {}
    for i = 1, #(path or {}) do
        result[i] = path[i]
    end
    if type(quests) ~= "table" or type(travel) ~= "function" then
        return result
    end
    limit = tonumber(limit) or 4
    if limit < 1 then
        return result
    end
    capSeconds = tonumber(capSeconds) or math.huge
    local used = {}
    for i = 1, #result do
        local id = result[i].questId
        if id then
            used[id] = true
        end
    end
    local ranked = {}
    for i = 1, #quests do
        local quest = quests[i]
        local stops = stopsOf(quest)
        local id = tonumber(quest and quest.questId) or 0
        if #stops > 0 and not used[id] then
            ranked[#ranked + 1] = {
                quest = quest,
                hop = hopSeconds(travel, origin, stops[1]),
                id = id,
            }
            if type(onStep) == "function" then
                onStep()
            end
        end
    end
    table.sort(ranked, function(a, b)
        if a.hop == b.hop then
            return a.id < b.id
        end
        return a.hop < b.hop
    end)
    local pending = {}
    for i = 1, math.min(PICKUP_POOL, #ranked) do
        pending[i] = ranked[i].quest
    end
    local added = 0
    while added < limit and #pending > 0 do
        local bestAt, bestExtra, bestPath, bestId
        for i = 1, #pending do
            local quest = pending[i]
            local stops = stopsOf(quest)
            local cap = tonumber(quest.capSeconds) or capSeconds
            local extra, merged = bestMerge(result, origin, stops, travel, onStep)
            local id = tonumber(quest.questId) or 0
            if extra and extra <= cap and (not bestExtra or extra < bestExtra - 1e-9
                or (math.abs(extra - bestExtra) <= 1e-9 and id < bestId)) then
                bestAt, bestExtra, bestPath, bestId = i, extra, merged, id
            end
        end
        if not bestAt then
            break
        end
        result = bestPath
        table.remove(pending, bestAt)
        added = added + 1
    end
    result = JustLevelFilter.PreferSharedMobPickups(result)
    stampHops(result, origin, travel, onStep)
    return result
end

-- Party chat line after a quest turn-in. Off until Options turns it on.
JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT = "completed -questlink- (JustLevel)"
JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT = "-objective- of -questlink- is complete (JustLevel)"
JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT_PREVIOUS = "-objective- of -questlink- is complete"
JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PARTY = "party"
JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PRINT = "print"

function JustLevelFilter.QuestCompleteAnnounceChannel(value)
    if value == JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PRINT then
        return JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PRINT
    end
    return JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_PARTY
end

-- A blank format from before the starting line was seeded becomes the default.
-- After that seed, a blank the player typed stays blank.
function JustLevelFilter.QuestCompleteAnnounceFormat(saved, edited, seeded)
    if seeded == false then
        if type(saved) ~= "string" or not saved:find("%S") then
            return JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT
        end
        return saved
    end
    if type(saved) == "string" and (saved ~= "" or edited) then
        return saved
    end
    return JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT
end

local function trimmedAnnounceText(value)
    if type(value) ~= "string" then
        return nil
    end
    return (value:match("^%s*(.-)%s*$"))
end

-- Party chat only. Solo play and raids do not announce.
function JustLevelFilter.QuestCompleteAnnounceInParty(inParty, inRaid)
    return inParty and not inRaid and true or false
end

-- Pick one quest id from a log list. roll is 1 through the list length.
function JustLevelFilter.QuestCompleteAnnouncePick(ids, roll)
    if type(ids) ~= "table" or #ids < 1 then
        return nil
    end
    local index = tonumber(roll)
    if not index then
        index = 1
    end
    index = math.floor(index)
    if index < 1 then
        index = 1
    elseif index > #ids then
        index = #ids
    end
    local questId = tonumber(ids[index])
    if not questId or questId <= 0 then
        return nil
    end
    return questId
end

-- Returns the Party line, or nil when the option is off, the format is blank,
-- or -questlink- is present and no quest link was given.
function JustLevelFilter.QuestCompleteAnnounceMessage(enabled, format, questLink)
    if not enabled then
        return nil
    end
    if format == nil then
        format = JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT
    end
    format = trimmedAnnounceText(format)
    if not format or format == "" then
        return nil
    end
    local needsLink = format:find("-questlink-", 1, true) ~= nil
    if needsLink then
        if type(questLink) ~= "string" or questLink == "" then
            return nil
        end
        format = format:gsub("%-questlink%-", function()
            return questLink
        end)
    end
    if format == "" then
        return nil
    end
    return format
end

-- One objective is done when the log marks it finished, or the count is full.
function JustLevelFilter.QuestObjectiveIsComplete(obj)
    if type(obj) ~= "table" then
        return false
    end
    if obj.finished then
        return true
    end
    local progress = JustLevelFilter.ObjectiveProgress(obj.numFulfilled, obj.numRequired, obj.text)
    return progress ~= nil and progress.cur >= progress.max
end

-- Quest log line used in the objective-complete announce. Color codes come off.
function JustLevelFilter.QuestObjectiveAnnounceText(obj)
    local text
    if type(obj) == "string" then
        text = obj
    elseif type(obj) == "table" then
        text = obj.text or obj.detail
    end
    if type(text) ~= "string" then
        return nil
    end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")
    return JustLevelFilter.TrimObjectiveText(text)
end

-- A blank objective format from before the starting line was seeded becomes the default.
function JustLevelFilter.QuestObjectiveAnnounceFormat(saved, edited, seeded)
    if seeded == false then
        if type(saved) ~= "string" or not saved:find("%S") then
            return JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT
        end
        return saved
    end
    if type(saved) == "string" and (saved ~= "" or edited) then
        return saved
    end
    return JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT
end

-- Returns the objective line, or nil when the option is off, the format is blank,
-- or a placeholder is present and that piece was not given.
-- Default: objective text, then " of ", then the quest link, then " is complete (JustLevel)".
function JustLevelFilter.QuestObjectiveAnnounceMessage(enabled, format, objectiveText, questLink)
    if not enabled then
        return nil
    end
    if format == nil then
        format = JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT
    end
    format = trimmedAnnounceText(format)
    if not format or format == "" then
        return nil
    end
    objectiveText = JustLevelFilter.QuestObjectiveAnnounceText(objectiveText)
    if format:find("-objective-", 1, true) then
        if not objectiveText then
            return nil
        end
        format = format:gsub("%-objective%-", function()
            return objectiveText
        end)
    end
    if format:find("-questlink-", 1, true) then
        if type(questLink) ~= "string" or questLink == "" then
            return nil
        end
        format = format:gsub("%-questlink%-", function()
            return questLink
        end)
    end
    format = trimmedAnnounceText(format)
    if not format or format == "" then
        return nil
    end
    return format
end

-- First sight of a quest records finished flags and announces nothing.
-- Later, an objective that flips from open to done is listed once.
function JustLevelFilter.QuestObjectiveAnnounceScan(previous, objectives)
    local now = {}
    local newly = {}
    if type(objectives) ~= "table" then
        return previous, newly
    end
    for i = 1, #objectives do
        local done = JustLevelFilter.QuestObjectiveIsComplete(objectives[i])
        now[i] = done and true or false
        if previous and done and not previous[i] then
            newly[#newly + 1] = objectives[i]
        end
    end
    return now, newly
end
