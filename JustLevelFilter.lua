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

-- "Kurzen Commando slain: 2/10" and "Kill 8 Riverpaw Gnolls" name the mob.
-- Item lines such as "Lean Wolf Flank: 0/8" do not.
function JustLevelFilter.KillTargetName(text)
    if type(text) ~= "string" then
        return nil
    end
    local name = text:match("^(.-)%s+slain%s*:")
    if not name then
        name = text:match("^[Kk]ill%s+%d+%s+(.-)%s*$")
    end
    if name then
        name = name:gsub("%.$", ""):gsub("^%s+", ""):gsub("%s+$", "")
    end
    if not name or name == "" then
        return nil
    end
    return name
end

-- The kill you are already among becomes the current step, so its target row shows.
-- A skipped quest stays where it was put, at the bottom of the list.
function JustLevelFilter.PreferKillArea(steps, inArea)
    if type(steps) ~= "table" or type(inArea) ~= "function" then
        return steps or {}
    end
    local first = steps[1]
    if first and not first.skipped and first.kind == "kill" and inArea(first) then
        return steps
    end
    for i = 1, #steps do
        local step = steps[i]
        if step and not step.skipped and step.kind == "kill" and inArea(step) then
            if i ~= 1 then
                table.remove(steps, i)
                table.insert(steps, 1, step)
            end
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

-- Skipped steps stay on the list, after the ones still to do, with skipped set.
function JustLevelFilter.WithSkipped(steps, skip)
    local active, held = {}, {}
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and skip and step.key and skip[step.key] then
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

-- Share only when the quest can be pushed. Abandon is every quest in the log.
-- Skip is any step that can be set aside. A step already set aside says Unskip.
function JustLevelFilter.QuestMenu(inLog, pushable, canSkip, skipped)
    local options = {}
    if inLog then
        if pushable then
            options[#options + 1] = "Share"
        end
        options[#options + 1] = "Abandon"
    end
    if canSkip then
        options[#options + 1] = skipped and "Unskip" or "Skip"
    end
    return options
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
    return true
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
