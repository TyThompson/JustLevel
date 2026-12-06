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

-- `distance` and `limit` share a unit: yards, or a map fraction when yards are unavailable.
-- A matching nameplate means you are already among the mobs.
function JustLevelFilter.InKillArea(kind, sameMap, distance, limit, nameplateSeen)
    if kind ~= "kill" then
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

-- Have/need for a kill row ("2/10"). Explicit counts win. The objective line
-- fills whatever the client left out ("Kurzen Commando slain: 2/10").
function JustLevelFilter.ObjectiveProgress(cur, max, text)
    cur, max = tonumber(cur), tonumber(max)
    if type(text) == "string" and (not cur or not max) then
        local have, need = text:match("(%d+)%s*/%s*(%d+)")
        if not cur then cur = tonumber(have) end
        if not max then max = tonumber(need) end
    end
    if not max or max <= 0 then
        return nil
    end
    cur = cur or 0
    if cur < 0 then cur = 0 end
    if cur > max then cur = max end
    return { cur = math.floor(cur), max = math.floor(max) }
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

-- Skull is raid icon 8. /tm is the client's marker command, and !8 puts the
-- skull on without toggling it off. The harm,nodead conditions leave a corpse
-- or a friendly unmarked. `keep` is a second press on a living one of this
-- name: /targetexact then walks to the next, which is how a tagged mob gets
-- skipped.
local SKULL_MARK = "/tm [@target,harm,nodead] !8"

function JustLevelFilter.KillTargetMacro(name, keep)
    name = macroName(name)
    if not name then
        return nil
    end
    local lines = {}
    if not keep then
        lines[#lines + 1] = "/cleartarget [nocombat][dead]"
    end
    lines[#lines + 1] = "/targetexact " .. name
    lines[#lines + 1] = "/cleartarget [dead]"
    lines[#lines + 1] = "/targetexact [noexists] " .. name
    lines[#lines + 1] = "/cleartarget [dead]"
    lines[#lines + 1] = SKULL_MARK
    return table.concat(lines, "\n")
end

-- A nameplate token is only valid for the click that read it. The stored
-- macro stays on the name.
function JustLevelFilter.KillPlateMacro(unit)
    if type(unit) ~= "string" or not unit:match("^nameplate%d+$") then
        return nil
    end
    return "/cleartarget [nocombat][dead]\n/target " .. unit .. "\n/cleartarget [dead]\n" .. SKULL_MARK
end

function JustLevelFilter.KillClick(name, unit, keep)
    if keep then
        return JustLevelFilter.KillTargetMacro(name, true)
    end
    return JustLevelFilter.KillPlateMacro(unit) or JustLevelFilter.KillTargetMacro(name, false)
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
