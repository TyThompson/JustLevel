-- Pure leveling rules: level window, escort checks, XP-per-hour paths, and route order.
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

-- "Kurzen Commando slain: 2/10", "Kill 8 Riverpaw Gnolls", and
-- "Slay 8 Riverpaw Gnolls" name the mob. Item lines such as
-- "Lean Wolf Flank: 0/8" do not.
function JustLevelFilter.KillTargetName(text)
    if type(text) ~= "string" then
        return nil
    end
    local name = text:match("^(.-)%s+slain%s*:")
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
local function pendingPickup(steps, questId)
    if not questId then
        return false
    end
    for i = 1, #steps do
        local step = steps[i]
        if step and not step.skipped and step.questId == questId and step.kind == "pickup" then
            return true
        end
    end
    return false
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
    if first and not first.skipped and JustLevelFilter.IsMobCamp(first.kind) and inArea(first)
        and not pendingPickup(steps, first.questId) then
        return steps
    end
    for i = 1, #steps do
        local step = steps[i]
        if step and not step.skipped and JustLevelFilter.IsMobCamp(step.kind) and inArea(step)
            and not pendingPickup(steps, step.questId) then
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
-- (overlapping quests that share a mob).
-- entries: { { names = { "Boar", ... }, progress = { cur, max } }, ... }
-- -> names, progressByName (name -> "2/10"), doneByName (name -> bool)
function JustLevelFilter.MergeCampNames(entries)
    local set, names, progressByName, doneByName = {}, {}, {}, {}
    for i = 1, #(entries or {}) do
        local entry = entries[i]
        local list = entry and entry.names
        if type(list) == "table" then
            local text = JustLevelFilter.KillProgressText(entry.progress)
            local cur = entry.progress and tonumber(entry.progress.cur)
            local max = entry.progress and tonumber(entry.progress.max)
            local done = cur and max and max > 0 and cur >= max or false
            for j = 1, #list do
                local name = list[j]
                if type(name) == "string" and name ~= "" and not set[name] then
                    set[name] = true
                    names[#names + 1] = name
                    if text then
                        progressByName[name] = text
                    end
                    doneByName[name] = done
                end
            end
        end
    end
    return names, progressByName, doneByName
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

-- Strip the "2/10" and trailing "slain" so the pane can show "2/10 Lean Wolf Flank".
function JustLevelFilter.ObjectiveLabel(text)
    if type(text) ~= "string" then
        return nil
    end
    local label = text
    label = label:gsub("%d+%s*/%s*%d+", " ")
    label = label:gsub("%s*:%s*", " ")
    label = label:gsub("%s+[Ss]lain%s*$", "")
    label = label:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if label == "" then
        return nil
    end
    return label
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
    if type(text) == "string" and text ~= "" then
        return text
    end
    return nil
end

-- How far the player must move before the route is scored from the new spot.
JustLevelFilter.RELOCATE_YARDS = 100

-- Secure macros are capped at 255 characters. Drop the retry line when a long
-- name would overflow, and refuse anything that still does not fit.
local MACRO_LIMIT = 255

-- Skull is raid icon 8; star is 1. /tm is the client's marker command, and
-- !n puts the icon on without toggling it off. harm marks a kill; noharm
-- marks a friendly turn-in, pickup, or talk NPC.
local SKULL_MARK = "/tm [@target,harm,nodead] !8"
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


function JustLevelFilter.KillTargetMacro(name, keep)
    name = macroName(name)
    if not name then
        return nil
    end
    local function build(retry)
        local lines = {}
        if not keep then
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
    local text = "/cleartarget [nocombat][dead]\n/target " .. unit .. "\n/cleartarget [dead]\n" .. SKULL_MARK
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

function JustLevelFilter.RouteStop(step)
    if type(step) ~= "table" or step.skipped then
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
    local title = step.routeTitle or step.title
    if type(title) == "string" and title ~= "" then
        stop.title = title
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

function JustLevelFilter.RouteStops(steps, limit)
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
    for i = 1, #steps do
        local stop = JustLevelFilter.RouteStop(steps[i])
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

-- A short jog. Turn-ins this close share one return, and a stop this close to
-- the line you are already walking is taken on the way.
JustLevelFilter.SAME_PLACE_SECONDS = 45
JustLevelFilter.ON_THE_WAY_SECONDS = 45
-- ~150 world yards at run speed, expressed as travel seconds for clustering.
JustLevelFilter.CLUSTER_SECONDS = 25
-- Rolling chain horizon: up to three turn-ins ahead of the active quest.
JustLevelFilter.LOOKAHEAD_TURNINS = 3
-- Precedence-constrained beam. Width stays in 6–10; 8 is the default.
JustLevelFilter.BEAM_WIDTH = 8
JustLevelFilter.BEAM_WIDTH_MIN = 6
JustLevelFilter.BEAM_WIDTH_MAX = 10
-- One slice of matrix fill or search. WoW's Lua budget is about 3–5 ms a frame.
JustLevelFilter.FRAME_BUDGET_MS = 4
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

-- Collapse objective stops that sit inside CLUSTER_SECONDS of each other.
-- The first stop in each cluster keeps the pin; later ones are dropped and
-- listed on `clustered` so the step label can still name them.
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

-- Compact preview of the next few stops for the first-card tooltip.
-- Newlines only: GameTooltip fonts do not carry Unicode arrows.
function JustLevelFilter.RoutePreview(steps, limit)
    limit = math.floor(tonumber(limit) or 3)
    if limit < 1 or type(steps) ~= "table" then
        return nil
    end
    local parts = {}
    for i = 1, math.min(limit, #steps) do
        local step = steps[i]
        if type(step) == "table" and not step.skipped then
            local label = step.routeTitle or step.title or step.name
            if type(label) ~= "string" or label == "" then
                label = KIND_LABELS[step.kind] or step.kind or ("Stop " .. i)
            end
            if step.unlocksFollowUp then
                label = label .. " (unlocks follow-up)"
            end
            parts[#parts + 1] = string.format("%d. %s", #parts + 1, label)
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, "\n")
end

-- Best path asks the pathing addon for travel time, then beam-searches the
-- order. A quest is its start, then its objectives, then its turn-in.
-- `afterQuest` keeps a follow-up locked until that turn-in is taken.
local ROUTE_OPTIONS = {
    {
        id = "least",
        label = "Best path",
        note = "The pathing addon scores these stops with a beam search, including follow-ups up to three turn-ins ahead.",
    },
    {
        id = "stay",
        label = "Finish the area",
        note = "Finish the objectives in this area, then turn them in.",
    },
    {
        id = "hub",
        label = "One return",
        note = "Do the objectives for each turn-in, then hand them all in together.",
    },
    {
        id = "way",
        label = "On the way",
        note = "The closest stop you can do, once the quest is ready for it.",
    },
    {
        id = "handin",
        label = "Turn in first",
        note = "Turn in what's ready, then the other goals.",
    },
}

-- Older saves and /jl route beam still open the best path.
local ROUTE_ALIASES = {
    beam = "least",
    best = "least",
    ["best path"] = "least",
    ["chain lookahead"] = "least",
    ["least running"] = "least",
}

function JustLevelFilter.RouteOptions()
    local copy = {}
    for i = 1, #ROUTE_OPTIONS do
        copy[i] = ROUTE_OPTIONS[i]
    end
    return copy
end

function JustLevelFilter.RouteById(id)
    if type(id) ~= "string" then
        return nil
    end
    local key = id:lower()
    key = ROUTE_ALIASES[key] or key
    for i = 1, #ROUTE_OPTIONS do
        local opt = ROUTE_OPTIONS[i]
        if opt.id == key or opt.label:lower() == key then
            return opt
        end
    end
    return nil
end

function JustLevelFilter.NormalizeRoute(id)
    local opt = JustLevelFilter.RouteById(id)
    return opt and opt.id or "least"
end

-- Dungeons report "party", raids "raid", and battlegrounds "pvp".
function JustLevelFilter.PausesRouting(kind)
    return kind == "party" or kind == "raid" or kind == "pvp"
end

function JustLevelFilter.RouteLabel(id)
    local opt = JustLevelFilter.RouteById(id) or ROUTE_OPTIONS[1]
    return opt.label
end

function JustLevelFilter.RouteNote(id)
    local opt = JustLevelFilter.RouteById(id) or ROUTE_OPTIONS[1]
    return opt.note
end

function JustLevelFilter.SamePlace(a, b, travel)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    if not a.map or a.map ~= b.map or type(a.x) ~= "number" or type(b.x) ~= "number" then
        return false
    end
    return hopSeconds(travel, a, b) <= JustLevelFilter.SAME_PLACE_SECONDS
end

local function isTurnin(step)
    return type(step) == "table" and step.kind == "turnin"
end

-- Remaining stops in the only order that can finish the quest.
-- inLog means the start is already done. ready means only the turn-in is left.
local function stopsOf(quest)
    local stops = {}
    local function add(step)
        if type(step) == "table" then
            stops[#stops + 1] = step
        end
    end
    if type(quest) ~= "table" then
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
function JustLevelFilter.CapScoreQuests(quests, origin, travel, maxStops)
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

local function chainsOf(quests, travel)
    local list = {}
    for i = 1, #(quests or {}) do
        local quest = clusterQuestObjectives(quests[i], travel)
        local stops = stopsOf(quest)
        if #stops > 0 then
            list[#list + 1] = {
                quest = quest,
                stops = stops,
                at = 1,
            }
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

local function takeNearest(chains, cursor, travel, allow)
    local best, bestHop, bestId, bestFollow
    for i = 1, #chains do
        local chain = chains[i]
        local step = chain.stops[chain.at]
        if step and (not allow or allow(step)) then
            local hop = hopSeconds(travel, cursor, step)
            local id = questIdOf(chain)
            local follow = followRank(chain)
            local better = not best
                or hop < bestHop - 1e-9
                or (math.abs(hop - bestHop) <= 1e-9 and (follow < bestFollow
                    or (follow == bestFollow and id < bestId)))
            if better then
                best, bestHop, bestId, bestFollow = chain, hop, id, follow
            end
        end
    end
    return best, bestHop
end

local function appendTake(path, chain)
    local step = chain.stops[chain.at]
    path[#path + 1] = step
    chain.at = chain.at + 1
    return step
end

local function drain(path, chains, cursor, travel, wantTurnin)
    local guard = 0
    for i = 1, #chains do
        guard = guard + #chains[i].stops
    end
    while guard > 0 do
        guard = guard - 1
        local chain = takeNearest(chains, cursor, travel, function(step)
            return isTurnin(step) == wantTurnin
        end)
        if not chain then
            return cursor
        end
        cursor = appendTake(path, chain)
    end
    return cursor
end

-- A turn-in that barely lengthens the walk to the next objective.
local function onTheWay(chains, cursor, travel, work, workHop)
    local best, bestExtra, bestHop, bestId
    for i = 1, #chains do
        local chain = chains[i]
        local step = chain.stops[chain.at]
        if isTurnin(step) then
            local toHand = hopSeconds(travel, cursor, step)
            local extra = toHand + hopSeconds(travel, step, work) - workHop
            if extra < 0 then
                extra = 0
            end
            if extra <= JustLevelFilter.ON_THE_WAY_SECONDS then
                local id = questIdOf(chain)
                local better = not best
                    or extra < bestExtra - 1e-9
                    or (math.abs(extra - bestExtra) <= 1e-9 and (toHand < bestHop - 1e-9
                        or (math.abs(toHand - bestHop) <= 1e-9 and id < bestId)))
                if better then
                    best, bestExtra, bestHop, bestId = chain, extra, toHand, id
                end
            end
        end
    end
    return best
end

-- Objectives in this area come before a turn-in that would send you back.
local function planStay(quests, origin, travel)
    local chains = chainsOf(quests, travel)
    local path = {}
    local cursor = origin
    local guard = 0
    for i = 1, #chains do
        guard = guard + #chains[i].stops
    end
    while guard > 0 do
        guard = guard - 1
        local workChain, workHop = takeNearest(chains, cursor, travel, function(step)
            return not isTurnin(step)
        end)
        if workChain then
            local work = workChain.stops[workChain.at]
            local hand = onTheWay(chains, cursor, travel, work, workHop)
            if hand then
                cursor = appendTake(path, hand)
            else
                cursor = appendTake(path, workChain)
            end
        else
            local hand = takeNearest(chains, cursor, travel, isTurnin)
            if not hand then
                break
            end
            cursor = appendTake(path, hand)
        end
    end
    return path
end

local function turninAnchor(chain)
    for i = 1, #chain.stops do
        if isTurnin(chain.stops[i]) then
            return chain.stops[i]
        end
    end
    return nil
end

local function groupChains(chains, travel)
    local groups = {}
    for i = 1, #chains do
        local chain = chains[i]
        local anchor = turninAnchor(chain)
        local placed = false
        if anchor then
            for g = 1, #groups do
                if JustLevelFilter.SamePlace(groups[g].anchor, anchor, travel) then
                    local list = groups[g].chains
                    list[#list + 1] = chain
                    placed = true
                    break
                end
            end
        end
        if not placed then
            groups[#groups + 1] = { anchor = anchor, chains = { chain } }
        end
    end
    return groups
end

local function groupDistance(group, cursor, travel)
    local best
    for i = 1, #group.chains do
        local chain = group.chains[i]
        for s = chain.at, #chain.stops do
            local step = chain.stops[s]
            if not isTurnin(step) then
                local hop = hopSeconds(travel, cursor, step)
                if not best or hop < best then
                    best = hop
                end
            end
        end
    end
    if best then
        return best
    end
    if group.anchor then
        return hopSeconds(travel, cursor, group.anchor)
    end
    return 2400
end

-- Finish every objective that hands in at one camp, then walk there once.
local function planHub(quests, origin, travel)
    local groups = groupChains(chainsOf(quests, travel), travel)
    local path = {}
    local cursor = origin
    while #groups > 0 do
        local bestAt, bestHop, bestId, bestFollow
        for i = 1, #groups do
            local hop = groupDistance(groups[i], cursor, travel)
            local id = questIdOf(groups[i].chains[1])
            local follow = followRank(groups[i].chains[1])
            local better = not bestAt
                or hop < bestHop - 1e-9
                or (math.abs(hop - bestHop) <= 1e-9 and (follow < bestFollow
                    or (follow == bestFollow and id < bestId)))
            if better then
                bestAt, bestHop, bestId, bestFollow = i, hop, id, follow
            end
        end
        local group = table.remove(groups, bestAt)
        cursor = drain(path, group.chains, cursor, travel, false)
        cursor = drain(path, group.chains, cursor, travel, true)
    end
    return path
end

-- The closest stop whose start and objectives are already behind you.
local function planWay(quests, origin, travel)
    local chains = chainsOf(quests, travel)
    local path = {}
    local cursor = origin
    local guard = 0
    for i = 1, #chains do
        guard = guard + #chains[i].stops
    end
    while guard > 0 do
        guard = guard - 1
        local chain = takeNearest(chains, cursor, travel)
        if not chain then
            break
        end
        cursor = appendTake(path, chain)
    end
    return path
end

-- Ready turn-ins, then every objective, then the turn-ins those objectives open.
local function planHandin(quests, origin, travel)
    local chains = chainsOf(quests, travel)
    local path = {}
    local cursor = origin
    cursor = drain(path, chains, cursor, travel, true)
    cursor = drain(path, chains, cursor, travel, false)
    cursor = drain(path, chains, cursor, travel, true)
    return path
end

-- Clone chain progress for beam branches without sharing `at` pointers.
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
    local af, bf = a.follow or 1, b.follow or 1
    if af ~= bf then
        return af < bf
    end
    return (a.id or 0) < (b.id or 0)
end

-- One layer of the beam. False when every kept route is finished.
local function expandBeam(job)
    if job.guard <= 0 then
        return false
    end
    job.guard = job.guard - 1
    local expanded = {}
    local unfinished = false
    local width = job.width
    for b = 1, #job.beam do
        local state = job.beam[b]
        local options = 0
        for i = 1, #state.chains do
            local chain = state.chains[i]
            local step = chain.stops[chain.at]
            if step and not chainBlocked(state.chains, chain) then
                options = options + 1
                unfinished = true
                local at = job.indexOf[step]
                local hop = matrixHop(job, state.cursorAt, at)
                local cost = state.cost + hop - matrixBatch(job, state.chains, chain, step)
                local nextChains = cloneChains(state.chains)
                nextChains[i] = {
                    quest = chain.quest,
                    stops = chain.stops,
                    at = chain.at + 1,
                }
                local nextPath = {}
                for p = 1, #state.path do
                    nextPath[p] = state.path[p]
                end
                nextPath[#nextPath + 1] = step
                expanded[#expanded + 1] = {
                    chains = nextChains,
                    path = nextPath,
                    cursorAt = at,
                    cost = cost,
                    id = questIdOf(chain),
                    follow = followRank(chain),
                }
            elseif step then
                unfinished = true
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
            if not pending and (not job.best or state.cost < job.best.cost - 1e-9) then
                -- A finished route stays out of the beam so a cheap prefix cannot evict it.
                job.best = state
            end
        end
    end
    if not unfinished or #expanded == 0 then
        return false
    end
    table.sort(expanded, rankStates)
    local beam = {}
    for i = 1, math.min(width, #expanded) do
        beam[i] = expanded[i]
    end
    job.beam = beam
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

-- Pairwise travel from the pathing addon, then a beam over the next legal stop
-- of each chain. `afterQuest` is the precedence edge for a follow-up.
function JustLevelFilter.StartBestPath(quests, origin, travel)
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
    quests = JustLevelFilter.MarkFollowUps(quests)
    quests = JustLevelFilter.CapScoreQuests(quests, origin, travel, JustLevelFilter.SCORE_STEPS)
    local root = chainsOf(quests, travel)
    local job = {
        travel = travel,
        origin = origin,
        width = JustLevelFilter.BeamWidth(JustLevelFilter.BEAM_WIDTH),
        phase = "done",
        path = {},
        seconds = 0,
        beam = { { path = {}, chains = {}, cursorAt = 0, cost = 0 } },
        matrix = {},
        indexOf = {},
        nodes = {},
        fills = {},
        fillAt = 1,
        guard = 0,
    }
    if #root == 0 then
        return job
    end
    local indexOf, nodes = {}, {}
    local n = 0
    for c = 1, #root do
        local stops = root[c].stops
        for s = 1, #stops do
            local step = stops[s]
            if not indexOf[step] then
                n = n + 1
                nodes[n] = step
                indexOf[step] = n
            end
        end
    end
    local matrix = {}
    for i = 0, n do
        matrix[i] = {}
        matrix[i][i] = 0
    end
    local fills = {}
    for i = 0, n do
        for j = 0, n do
            if i ~= j then
                fills[#fills + 1] = { i, j }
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
        },
    }
    job.guard = remainingStops(root) + 2
    return job
end

function JustLevelFilter.StepBestPath(job, budgetMs, clock)
    if type(job) ~= "table" then
        return {}, 0, true
    end
    if job.phase == "done" then
        return job.path or {}, job.seconds or 0, true
    end
    local started
    if type(clock) == "function" and type(budgetMs) == "number" then
        started = clock()
    end
    local function over()
        if type(started) ~= "number" or type(clock) ~= "function" then
            return false
        end
        local now = clock()
        return type(now) == "number" and (now - started) >= budgetMs
    end
    while job.phase == "matrix" do
        if job.fillAt > #job.fills then
            job.phase = "search"
            break
        end
        local pair = job.fills[job.fillAt]
        job.fillAt = job.fillAt + 1
        local from = pair[1] == 0 and job.origin or job.nodes[pair[1]]
        local to = pair[2] == 0 and job.origin or job.nodes[pair[2]]
        job.matrix[pair[1]][pair[2]] = hopSeconds(job.travel, from, to)
        if over() then
            return previewPath(job), 0, false
        end
    end
    while job.phase == "search" do
        if not expandBeam(job) then
            job.phase = "done"
            break
        end
        if over() then
            return previewPath(job), 0, false
        end
    end
    local best = job.best or (job.beam and job.beam[1])
    local path = best and best.path or {}
    job.path = path
    job.seconds = stampMatrix(job, path)
    job.phase = "done"
    return path, job.seconds, true
end

local PLANNERS = {
    stay = planStay,
    hub = planHub,
    way = planWay,
    handin = planHandin,
}

local function stampHops(path, origin, travel)
    local total, cursor = 0, origin
    for i = 1, #path do
        local hop = hopSeconds(travel, cursor, path[i])
        path[i].hopSeconds = hop
        total = total + hop
        cursor = path[i]
    end
    return total
end

-- strategy is least (best path), stay, hub, way, or handin.
-- least asks `travel` — the pathing addon's times — and beam-searches the order.
-- Returns the ordered stops, the travel seconds, and which route was used.
function JustLevelFilter.PlanRoute(quests, origin, travel, strategy)
    if type(quests) ~= "table" then
        quests = {}
    end
    if type(travel) ~= "function" then
        travel = function()
            return 2400
        end
    end
    quests = JustLevelFilter.MarkFollowUps(quests)
    local asked = JustLevelFilter.NormalizeRoute(strategy)
    if asked == "least" then
        local job = JustLevelFilter.StartBestPath(quests, origin, travel)
        local path, seconds = JustLevelFilter.StepBestPath(job)
        return path or {}, seconds or 0, "least"
    end
    quests = JustLevelFilter.CapScoreQuests(quests, origin, travel, JustLevelFilter.SCORE_STEPS)
    local path = PLANNERS[asked](quests, origin, travel)
    return path, stampHops(path, origin, travel), asked
end

local SEARCH_STOPS = 3
local SEARCH_STEPS = 12
local PICKUP_POOL = 16

local function travelOf(nodes, origin, travel)
    local total, cursor = 0, origin
    for i = 1, #nodes do
        total = total + hopSeconds(travel, cursor, nodes[i])
        cursor = nodes[i]
    end
    return total
end

local function mergeChain(path, head, slots, tail)
    local headLen = math.min(#path, SEARCH_STEPS)
    local bySlot = {}
    for i = 1, #head do
        local slot = slots[i]
        local list = bySlot[slot]
        if not list then
            list = {}
            bySlot[slot] = list
        end
        list[#list + 1] = head[i]
    end
    local merged = {}
    local function put(slot)
        local list = bySlot[slot]
        if not list then
            return
        end
        for i = 1, #list do
            merged[#merged + 1] = list[i]
        end
    end
    for slot = 1, headLen do
        put(slot)
        merged[#merged + 1] = path[slot]
    end
    put(headLen + 1)
    for i = headLen + 1, #path do
        merged[#merged + 1] = path[i]
    end
    if #tail == 0 then
        return merged
    end
    local last = head[#head]
    local withTail = {}
    for i = 1, #merged do
        withTail[#withTail + 1] = merged[i]
        if merged[i] == last then
            for t = 1, #tail do
                withTail[#withTail + 1] = tail[t]
            end
        end
    end
    return withTail
end

local function bestMerge(path, origin, stops, travel)
    local headLen = math.min(#path, SEARCH_STEPS)
    local slotMax = headLen + 1
    local limit = math.min(#stops, SEARCH_STOPS)
    local head, tail = {}, {}
    for i = 1, limit do
        head[i] = stops[i]
    end
    for i = limit + 1, #stops do
        tail[#tail + 1] = stops[i]
    end
    local base = travelOf(path, origin, travel)
    local bestExtra, bestPath = math.huge, nil
    local slots = {}
    local function walk(idx, minSlot)
        if idx > #head then
            local merged = mergeChain(path, head, slots, tail)
            local extra = travelOf(merged, origin, travel) - base
            if extra < 0 then
                extra = 0
            end
            if extra < bestExtra then
                bestExtra, bestPath = extra, merged
            end
            return
        end
        for slot = minSlot, slotMax do
            slots[idx] = slot
            walk(idx + 1, slot)
        end
    end
    walk(1, 1)
    return bestExtra, bestPath
end

-- Weave pickup quests into a route where the extra walk is smallest.
-- Each pickup keeps start, then objectives, then turn-in.
-- `limit` is how many quests to add. `capSeconds` drops a detour that is longer.
function JustLevelFilter.SpliceQuestChains(path, quests, origin, travel, limit, capSeconds)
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
            local extra, merged = bestMerge(result, origin, stops, travel)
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
    stampHops(result, origin, travel)
    return result
end
