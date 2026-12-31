-- Run from the repo root: lua5.1 tests/tab_switch.lua [long]
-- Exercise the real tab buttons, saved views and pane. Only the game widgets,
-- player data and background route results are fixtures.
dofile("tests/helper.lua")
for line in io.lines("JustLevel.toc") do
    local dungeon = line:match("^(Dungeons/.+%.lua)")
    if dungeon then dofile(dungeon) end
end
dofile("JustLevelPath.lua")
dofile("JustLevelFlights.lua")

local frames, events, queue = {}, {}, {}
local anchors, reads, layouts = 0, 0, 0
local function noop() end
local widget = {}
widget.__index = widget
function CreateFrame(_, name, parent)
    local frame = setmetatable({ name = name, parent = parent, shown = true, scripts = {} }, widget)
    frames[#frames + 1] = frame
    return frame
end
function widget:CreateTexture() return CreateFrame(nil, nil, self) end
widget.CreateFontString = widget.CreateTexture
function widget:RegisterEvent(event) events[event] = self end
function widget:SetScript(key, f) self.scripts[key] = f end
function widget:GetScript(key) return self.scripts[key] end
function widget:GetParent() return self.parent end
function widget:GetName() return self.name end
function widget:SetSize(w, h) self.width, self.height = w, h end
function widget:SetHeight(h) self.height = h end
function widget:SetWidth(w) self.width = w end
function widget:GetHeight() return self.height or 320 end
function widget:GetWidth() return self.width or 600 end
function widget:GetFrameLevel() return 1 end
function widget:GetVerticalScroll() return 0 end
function widget:GetText() return self.value end
function widget:SetText(text) self.value = text end
function widget:GetStringWidth() return #(self.value or "") * 6 end
function widget:Show() self.shown = true end
function widget:Hide() self.shown = false end
function widget:IsShown() return self.shown end
function widget:SetPoint(_, _, _, x)
    if self.guideId then
        self.left = x
        anchors = anchors + 1
    end
end
setmetatable(widget, { __index = function(t, key)
    if key:match("^Set") or key:match("^Enable") or key:match("^Register") or key == "ClearAllPoints" then
        t[key] = noop
        return noop
    end
end })

UIParent = CreateFrame("Frame")
UIParent:SetSize(1920, 1080)
SlashCmdList = {}
UnitGUID = function() return "Runner" end
UnitLevel = function() return 30 end
local log = {}
for i = 1, 20 do
    log[i] = { questID = 90000 + i, title = "Quest " .. i, level = 30 }
end
C_QuestLog = {
    GetNumQuestLogEntries = function() return #log end,
    GetInfo = function(i) reads = reads + 1; return log[i] end,
    IsOnQuest = function(id) return log[id - 90000] ~= nil end,
    IsQuestFlaggedCompleted = function() return false end,
}
C_Map = {
    GetBestMapForUnit = function() return 1429 end,
    GetPlayerMapPosition = function() return { x = 0.5, y = 0.5 } end,
    GetWorldPosFromMapPos = function(_, p) return 0, { x = p.x * 1000, y = p.y * 1000 } end,
}
CreateVector2D = function(x, y) return { x = x, y = y } end
LibQuestieDB = { Quest = { questLevel = UnitLevel } }
local elapsed = 0
debugprofilestop = function() return elapsed + os.clock() * 1000 end
C_Timer = { After = function(delay, f)
    queue[#queue + 1] = { due = debugprofilestop() + delay * 1000, run = f }
end }
assert(loadfile("JustLevelData.lua"))("JustLevel", {})
dofile("JustLevel.lua")

local levelingRows = arg[1] == "long" and 24 or 8
local tabs = { "dynamic", "turnin", "deadmines", "prof-alchemy", "sleepingbag", "knapsack", "discs", "redbag" }
local views, warm = {}, {}
for n, id in ipairs(tabs) do
    local steps = {}
    local meta = { guide = id, playerLevel = 30 }
    views[id] = { steps = steps, meta = meta }
    if n <= 4 then warm[id] = views[id] end
    for i = 1, (n == 1 and levelingRows or 8) do
        local step = {
            title = id .. " " .. i, detail = "Return to guide " .. i, kind = "turnin",
            inLog = true, questId = 90000 + i, questLevel = 30, map = 1429, x = 0.8, y = 0.5,
        }
        if n == 1 and i <= 12 then
            step.kind, step.detail = "kill", "Boars slain: " .. i .. "/16"
            step.targets = { { name = "Boar" } }
            step.places = {}
            for j = 1, 24 do
                step.places[j] = { map = 1429, x = 0.8, y = 0.5 + j / 1000 }
            end
        elseif i > #log then
            step.kind, step.inLog = "pickup", nil
        elseif id == "deadmines" then
            step.detail = "Meet guide " .. i .. " at the Deadmines."
        elseif id == "prof-alchemy" then
            step.kind, step.inLog, step.questId = "train", nil, nil
            meta.skillBanner, meta.skillRank, meta.skillMax = "100 / 150", 100, 150
        end
        steps[i] = step
    end
end
JustLevelDB = { tabs = tabs, guide = tabs[1], enabled = true, trace = true }
JustLevelGuides.UseCharacterGuides(JustLevelDB)
assert(JustLevelGuides.StoreSessionViews(JustLevelDB, warm, "dev"))
JustLevelData.Build = function(settings)
    local view = views[settings.guide]
    return view.steps, view.meta
end
local rowTops = JustLevelUI.RowTops
JustLevelUI.RowTops = function(...)
    layouts = layouts + 1
    return rowTops(...)
end
local main = events.ADDON_LOADED
main.scripts.OnEvent(main, "ADDON_LOADED", "JustLevel")
local buttons = {}
for _, frame in ipairs(frames) do
    if frame.guideId and frame.close then buttons[frame.guideId] = frame end
end

local function click(id)
    local button = assert(buttons[id], id)
    button.scripts.OnClick(button, "LeftButton")
    assert(JustLevelDB.guide == id and JustLevelDB.characters.Runner.guide == id, "wrong active tab")
    for other, tab in pairs(buttons) do
        assert((tab.justLevelBorder ~= nil) == (other == id), "wrong tab highlighted: " .. other)
    end
end

local function switch(id)
    local frameStart = debugprofilestop()
    click(id)
    for i = 1, 64 do
        if not queue[1] then break end
        local tick = queue
        queue = {}
        elapsed = elapsed + math.max(0, frameStart + 1000 / 60 - debugprofilestop())
        frameStart = debugprofilestop()
        for _, timer in ipairs(tick) do
            if timer.due <= frameStart then timer.run() else queue[#queue + 1] = timer end
        end
    end
    assert(not queue[1], id .. " did not settle within 64 frames")
    assert(JustLevelUI.CurrentGuideId() == id and not JustLevelFilter.traceLive.pendingTab,
        id .. " never painted")
    local count = 0
    for _, frame in ipairs(frames) do
        if frame.guideNumber and frame:IsShown() then
            assert(frame.title:GetText():find(id .. " ", 1, true), "stale row after switching to " .. id)
            count = count + 1
        end
    end
    assert(count == #views[id].steps, "incomplete list: " .. id)
end

local function cycle()
    for i = 2, 4 do switch(tabs[i]) end
    switch(tabs[1])
end
cycle()
JustLevel.ClearTrace()
anchors, reads, layouts = 0, 0, 0
collectgarbage("collect")
for _ = 1, 24 do cycle() end
local score, parts = JustLevelFilter.Fitness.TabSwitch(JustLevelFilter.traceLive)
assert(parts.samples == 96, "expected one sample per switch")
print(string.format("Tab switch fitness: p95 %.3f ms | median %.3f ms | worst %.3f ms | %d switches",
    score, parts.medianMs, parts.worstMs, parts.samples))
print(string.format("Including fresh publishes: %d tab anchors, %d log reads, %d pane layouts", anchors, reads, layouts))
assert(anchors == 0, "visible switches repositioned the tab strip")
assert(layouts <= 2 * parts.samples, "more than one layout per saved and fresh list")

-- Deterministically overlap saved and fresh paints even on a fast runner.
JustLevel.ClearTrace()
click("dynamic")
local trace = JustLevelFilter.traceLive
assert(not queue[1] and not trace.pendingTab, "reselecting a tab started work")
local show = JustLevelUI.Show
JustLevelUI.Show = function(steps, meta, from, stop)
    assert(meta.guide == JustLevelDB.guide, "a superseded guide resumed painting")
    local checks = 0
    return show(steps, meta, from, stop and function()
        checks = checks + 1
        return checks > 2
    end)
end
switch("turnin")
assert(#trace.tabSwitches == 1 and JustLevel.steps == views.turnin.steps, "fresh rows lost to saved rows")
local before = buttons.redbag.left
click("prof-alchemy")
switch("redbag")
assert(buttons.redbag.left < before, "the clipped tab was not revealed")
assert(#trace.tabSwitches == 2, "an abandoned switch was counted")

JustLevelUI.Show = show
JustLevelDB.trace = false
UnitLevel = function() return 31 end
local relevelled
local cache = JustLevelDB.characters.Runner.sessionCache
JustLevelData.SwapDungeonStages = function(_, settings, meta)
    relevelled = settings.guide == "deadmines" and meta.playerLevel == 31
    return nil, true
end
switch("deadmines")
assert(relevelled and JustLevelDB.characters.Runner.sessionCache == cache, "relevel should only update the in-memory view")
assert(#trace.tabSwitches == 2, "a switch with Trace off was counted")
