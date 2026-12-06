-- Pure leveling rules: level window, escort checks, and XP-per-hour paths.
-- No WoW calls. The game files pass in travel times and quest facts.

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
    if type(texts) == "table" then
        for i = 1, #texts do
            local text = texts[i]
            if type(text) == "string" and (text:find("^[Ee]scort ") or text:find("Escort ", 1, true)) then
                return true
            end
        end
    end
    return false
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

-- Nearest-neighbor order. Used for the dungeon pickup guide.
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

local function placeAt(path, origin, index)
    if index <= 0 then
        return origin
    end
    return path[index]
end

local function cheapestInsert(path, origin, detour, travel)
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
    end
    return bestExtra, bestPos
end

-- Insert dungeon pickups where the extra travel stays under capSeconds.
-- The XP-per-hour order of the world steps is kept; pickups are detours.
function JustLevelFilter.SpliceDetours(path, detours, origin, travel, capSeconds)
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
            local extra, pos = cheapestInsert(result, origin, pending[i], travel)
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
