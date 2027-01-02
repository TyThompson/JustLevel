-- EasyFind discovery for JustLevel: settings, guides, and slash commands.
-- RegisterSettingsIndex replaces EasyFind's bare canvas scrape (subtitle only
-- "JustLevel") with rows that carry a section path and, where useful, an
-- inline control. Optional: works with no EasyFind installed.

JustLevelEasyFind = JustLevelEasyFind or {}

local ADDON_TITLE = "JustLevel"

local function easyApi()
    local api = EasyFind and EasyFind.API
    if type(api) ~= "table" or api.VERSION ~= 1 then
        return nil
    end
    if type(api.RegisterSettingsIndex) ~= "function" then
        return nil
    end
    return api
end

local function saved()
    return JustLevelDB
end

local function afterOptionChange()
    if JustLevel and JustLevel.Refresh then
        JustLevel.Refresh(true)
    end
    if JustLevelUI and JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    end
end

local function openOptions()
    if JustLevelUI and JustLevelUI.OpenOptions then
        JustLevelUI.OpenOptions()
    end
end

local function runSlash(msg)
    if JustLevel and JustLevel.Slash then
        JustLevel.Slash(msg)
    end
end

local function push(out, row)
    out[#out + 1] = row
end

-- EasyFind shows path as the row subtitle ("JustLevel: …"). Use the action
-- text there — a bare "Command" / "Guide" label is not enough context.
local function pathLabel(tip)
    if type(tip) ~= "string" or tip == "" then
        return "JustLevel"
    end
    return (tip:gsub("%.%s*$", ""))
end

local function boolToggle(key, _section, name, tip, keywords)
    return {
        name = name,
        path = pathLabel(tip),
        keywords = keywords,
        open = openOptions,
        control = {
            kind = "check",
            tooltip = tip,
            get = function()
                local db = saved()
                -- TomTom waypoint starts on when the saved flag is missing.
                if key == "tomtomWaypoint" then
                    return not db or db.tomtomWaypoint ~= false
                end
                return db and db[key] and true or false
            end,
            set = function(on)
                local db = saved()
                if not db then
                    return
                end
                db[key] = on and true or false
                afterOptionChange()
            end,
        },
    }
end

local function instanceBag(selectedKey, id, name, _section, tip, keywords)
    return {
        name = name,
        path = pathLabel(tip),
        keywords = keywords,
        open = openOptions,
        control = {
            kind = "check",
            tooltip = tip,
            get = function()
                local db = saved()
                if not db then
                    return false
                end
                return JustLevelFilter.InstanceSelected(db[selectedKey], id)
            end,
            set = function(on)
                local db = saved()
                if not db then
                    return
                end
                local selected = db[selectedKey]
                if type(selected) ~= "table" then
                    selected = JustLevelFilter.SelectNoInstances()
                    db[selectedKey] = selected
                end
                if on then
                    selected[id] = true
                else
                    selected[id] = nil
                end
                afterOptionChange()
            end,
        },
    }
end

-- Slash / command rows: selecting runs the same handler as chat.
local COMMANDS = {
    {
        name = "/jl",
        rest = "",
        tip = "Toggle the JustLevel quest pane.",
        keywords = { "slash", "pane", "toggle", "justlevel" },
    },
    {
        name = "/jl options",
        rest = "options",
        tip = "Open JustLevel filters and options.",
        keywords = { "settings", "config", "filters" },
    },
    {
        name = "/jl dynamic",
        rest = "dynamic",
        tip = "Switch to the dynamic leveling guide.",
        keywords = { "leveling", "guide", "route" },
    },
    {
        name = "/jl class",
        rest = "class",
        tip = "Open the next unfinished class quest chain.",
        keywords = { "class", "guide" },
    },
    {
        name = "/jl dungeon",
        rest = "dungeon",
        tip = "Select every dungeon on the dynamic route, or clear them.",
        keywords = { "instance", "filter", "dungeons" },
    },
    {
        name = "/jl attune",
        rest = "attune",
        tip = "Select every attunement chain on the dynamic route, or clear them.",
        keywords = { "attunement", "onyxia", "molten", "naxxramas" },
    },
    {
        name = "/jl path",
        rest = "path",
        tip = "Cycle Built-in, EasyFind, Shortest Path Forever, PathLab, and ZugZugGo.",
        keywords = { "pathing", "route", "arrow", "easyfind" },
    },
    {
        name = "/jl arrow",
        rest = "arrow",
        tip = "Toggle the Built-in pathing arrow.",
        keywords = { "arrow", "builtin", "route" },
    },
    {
        name = "/jl grab",
        rest = "grab",
        tip = "Toggle accepting recommended pickups when their window opens.",
        keywords = { "auto", "accept", "automation" },
    },
    {
        name = "/jl complete",
        rest = "complete",
        tip = "Toggle completing recommended turn-ins when their window opens.",
        keywords = { "auto", "turnin", "automation" },
    },
    {
        name = "/jl escort",
        rest = "escort",
        tip = "Toggle escort quests on the dynamic route.",
        keywords = { "avoid", "escort" },
    },
    {
        name = "/jl pvp",
        rest = "pvp",
        tip = "Toggle PvP quests on the dynamic route.",
        keywords = { "avoid", "pvp" },
    },
    {
        name = "/jl repeat",
        rest = "repeat",
        tip = "Toggle repeatable quests on the dynamic route.",
        keywords = { "avoid", "repeatable", "daily" },
    },
    {
        name = "/jl elite",
        rest = "elite",
        tip = "Toggle elite and group quests out in the world.",
        keywords = { "avoid", "elite", "group" },
    },
    {
        name = "/jl theme",
        rest = "theme",
        tip = "Show or set the quest log and Targets theme.",
        keywords = { "ui", "colors", "theme" },
    },
    {
        name = "/jl debug",
        rest = "debug",
        tip = "Toggle recalculation timing in chat.",
        keywords = { "timing", "copy", "dump" },
    },
    {
        name = "/jl trace",
        rest = "trace",
        tip = "Toggle Trace session dumps for AI review.",
        keywords = { "timing", "copy", "dump", "performance", "overrun" },
    },
    {
        name = "/jl recalc",
        rest = "recalc",
        tip = "Score the route from where you are now.",
        keywords = { "rebuild", "refresh", "route" },
    },
    {
        name = "/jl prof",
        rest = "prof",
        tip = "Open the profession guide list.",
        keywords = { "profession", "guides" },
    },
}

local function commandRows(out, pause)
    for i = 1, #COMMANDS do
        if pause then
            pause()
        end
        local cmd = COMMANDS[i]
        local rest = cmd.rest
        local tip = cmd.tip
        push(out, {
            name = cmd.name,
            path = pathLabel(tip),
            keywords = cmd.keywords,
            open = function()
                runSlash(rest)
            end,
            control = {
                kind = "button",
                tooltip = tip,
                press = function()
                    runSlash(rest)
                end,
            },
        })
    end
end

local function toggleRows(out, pause)
    local rows = {
        boolToggle("hideEscorts", "Avoid", "Escort Quests",
            "Checked: leave escort quests off the route.",
            { "escort", "avoid", "toggle" }),
        boolToggle("hideRepeatable", "Avoid", "Repeatable Quests",
            "Checked: leave repeatable, daily, and weekly quests off the route.",
            { "repeatable", "daily", "avoid", "toggle" }),
        boolToggle("hidePvp", "Avoid", "PvP Quests",
            "Checked: leave PvP quests off the route.",
            { "pvp", "avoid", "toggle" }),
        boolToggle("hideElite", "Avoid", "Elite and Group Quests",
            "Checked: leave elite and group quests out in the world off the route.",
            { "elite", "group", "avoid", "toggle" }),
        boolToggle("autoGrab", "Automation", "Grab recommended quests",
            "Accept a recommended pickup when its window opens.",
            { "auto", "accept", "grab", "toggle" }),
        boolToggle("autoComplete", "Automation", "Complete recommended quests",
            "Turn in a recommended quest when its window opens.",
            { "auto", "complete", "turnin", "toggle" }),
        boolToggle("autoShare", "Automation", "Share party quests automatically",
            "Share a pushable quest with a nearby grouped member who lacks it. Starts off. Quest menu Share and dungeon Share stay a click.",
            { "auto", "share", "party", "toggle" }),
        boolToggle("announceQuestComplete", "Automation", "Quest Complete announcements",
            "Send the quest complete format after a turn-in, and the objective complete line when an objective finishes, in Party Chat or as a Print Message.",
            { "party", "print", "announce", "complete", "objective", "chat", "toggle" }),
        boolToggle("showQuestLevel", "UI", "Show quest level on tasks",
            "Append the quest level after each task name.",
            { "level", "ui", "toggle" }),
        boolToggle("debug", "Debug", "Recalculation timing",
            "Print each score's name and timing in chat.",
            { "debug", "timing", "toggle" }),
        boolToggle("showPaneVersion", "Debug", "Show version on Quest Pane",
            "Draw the TOC version in the bottom left of the Quest Pane.",
            { "debug", "version", "screenshot", "toggle" }),
    }
    for i = 1, #rows do
        if pause then
            pause()
        end
        push(out, rows[i])
    end
end

local function dungeonFilterRows(out, pause)
    if not (JustLevelGuides and JustLevelGuides.DungeonChoices) then
        return
    end
    local choices = JustLevelGuides.DungeonChoices()
    for i = 1, #choices do
        if pause then
            pause()
        end
        local choice = choices[i]
        local label = choice.name
        if choice.faction == "Alliance" or choice.faction == "Horde" then
            label = label .. " (" .. choice.faction .. ")"
        end
        local keywords = { "dungeon", "instance", "filter", string.lower(choice.name or "") }
        if choice.band then
            keywords[#keywords + 1] = string.lower(choice.band)
        end
        push(out, instanceBag(
            "instancePickups",
            choice.id,
            label,
            "Dungeon filter",
            "Checked: pick up this dungeon's quests on the dynamic route.",
            keywords
        ))
    end
end

local function attuneFilterRows(out, pause)
    if not (JustLevelGuides and JustLevelGuides.AttuneChoices) then
        return
    end
    local choices = JustLevelGuides.AttuneChoices()
    for i = 1, #choices do
        if pause then
            pause()
        end
        local choice = choices[i]
        push(out, instanceBag(
            "attunePickups",
            choice.id,
            choice.name,
            "Attunement filter",
            "Checked: pick up this attunement chain on the dynamic route.",
            { "attune", "attunement", "attunements", "filter", string.lower(choice.name or "") }
        ))
    end
end

local function guideRows(out, pause)
    if not (JustLevelGuides and JustLevelGuides.LIST) then
        return
    end
    for i = 1, #JustLevelGuides.LIST do
        if pause then
            pause()
        end
        local guide = JustLevelGuides.LIST[i]
        if type(guide) == "table" and type(guide.name) == "string" and guide.name ~= ""
            and type(guide.id) == "string" then
            local keywords = { "guide", string.lower(guide.name), string.lower(guide.id) }
            if guide.group then
                keywords[#keywords + 1] = string.lower(guide.group)
            end
            if guide.profession then
                keywords[#keywords + 1] = "profession"
            end
            if type(guide.search) == "string" and guide.search ~= "" then
                keywords[#keywords + 1] = string.lower(guide.search)
            end
            local aliases = guide.aliases
            if type(aliases) == "table" then
                for j = 1, #aliases do
                    if type(aliases[j]) == "string" and aliases[j] ~= "" then
                        keywords[#keywords + 1] = string.lower(aliases[j])
                    end
                end
            end
            local tip = guide.blurb or ("Open the " .. guide.name .. " guide.")
            local id = guide.id
            push(out, {
                name = guide.name,
                path = pathLabel(tip),
                keywords = keywords,
                open = function()
                    runSlash(id)
                end,
                control = {
                    kind = "button",
                    tooltip = tip,
                    press = function()
                        runSlash(id)
                    end,
                },
            })
        end
    end
end

local function pathingRows(out, pause)
    if pause then
        pause()
    end
    if not (JustLevelPath and JustLevelPath.Choices) then
        return
    end
    local choices = JustLevelPath.Choices()
    local entries = {}
    for i = 1, #choices do
        local opt = choices[i]
        entries[i] = {
            value = opt.id,
            label = JustLevelPath.Label(opt.id),
        }
    end
    local routeTip = "Built-in arrow, EasyFind, Shortest Path Forever, PathLab, or ZugZugGo."
    push(out, {
        name = "Route",
        path = pathLabel(routeTip),
        keywords = { "pathing", "route", "easyfind", "arrow", "builtin" },
        open = openOptions,
        control = {
            kind = "choice",
            tooltip = routeTip,
            choices = entries,
            get = function()
                local db = saved()
                return JustLevelPath.Normalize(db and db.pathing)
            end,
            set = function(value)
                if JustLevel and JustLevel.SetPathing then
                    JustLevel.SetPathing(value)
                else
                    local db = saved()
                    if db then
                        db.pathing = JustLevelPath.Normalize(value)
                    end
                end
                afterOptionChange()
            end,
        },
    })
    -- Only when EasyFind is loaded/available — same gate as the Options checkbox.
    if JustLevelPath.Loaded and JustLevelPath.Loaded("easyfind") then
        if pause then
            pause()
        end
        push(out, boolToggle(
            "clearEasyFindWaypoint",
            "Pathing",
            "Clear Blizzard waypoint after EasyFind",
            "After EasyFind places its navigation pin, clear Blizzard's map waypoint so the objective under that pin stays visible. EasyFind's route and GPS beacon stay.",
            { "pathing", "easyfind", "waypoint", "pin", "map", "clear" }
        ))
    end
    -- Only when TomTom is loaded — same gate as the Options checkbox.
    if JustLevelPath.TomTomLoaded and JustLevelPath.TomTomLoaded() then
        if pause then
            pause()
        end
        push(out, boolToggle(
            "tomtomWaypoint",
            "Pathing",
            "TomTom waypoint on the current step",
            "When TomTom is loaded, place a TomTom waypoint on the current route step and move it when that step changes.",
            { "pathing", "tomtom", "waypoint", "pin", "map" }
        ))
    end
end

local function routeStrategyRows(out, pause)
    if pause then
        pause()
    end
    if not (JustLevelFilter and JustLevelFilter.RouteStrategyChoices) then
        return
    end
    local choices = JustLevelFilter.RouteStrategyChoices()
    local entries = {}
    for i = 1, #choices do
        local opt = choices[i]
        entries[i] = {
            value = opt.id,
            label = opt.label,
        }
    end
    local tip = "Leveling route only: Travel Time Saver, Exp / Travel Time, or Nearest objective."
    push(out, {
        name = "Route Strategy",
        path = pathLabel(tip),
        keywords = { "strategy", "route", "travel", "xp", "nearest", "leveling" },
        open = openOptions,
        control = {
            kind = "choice",
            tooltip = tip,
            choices = entries,
            get = function()
                local db = saved()
                return JustLevelFilter.NormalizeRouteStrategy(db and db.routeStrategy)
            end,
            set = function(value)
                local db = saved()
                if not db then
                    return
                end
                db.routeStrategy = JustLevelFilter.NormalizeRouteStrategy(value)
                afterOptionChange()
            end,
        },
    })
end

-- Rows EasyFind reads for AddOn Settings search. Section path is the subtitle
-- context (Guide, Command, Dungeon filter, Avoid, …).
function JustLevelEasyFind.SettingsRows()
    local out = {}
    local pause = easyApi() and EasyFind.API.SliceCheckpoint or nil
    commandRows(out, pause)
    toggleRows(out, pause)
    dungeonFilterRows(out, pause)
    attuneFilterRows(out, pause)
    pathingRows(out, pause)
    routeStrategyRows(out, pause)
    guideRows(out, pause)
    return out
end

function JustLevelEasyFind.Register()
    local api = easyApi()
    if not api then
        return false
    end
    if JustLevelEasyFind.registered then
        if type(api.RefreshSettingsIndex) == "function" then
            api.RefreshSettingsIndex(ADDON_TITLE)
        end
        return true
    end
    api.RegisterSettingsIndex(ADDON_TITLE, JustLevelEasyFind.SettingsRows)
    JustLevelEasyFind.registered = true
    return true
end
