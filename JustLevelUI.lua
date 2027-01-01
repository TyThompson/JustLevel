-- Leveling pane, guide tabs, guide window, movable resizable kill/collect
-- target window, quest item, and options.

JustLevelUI = JustLevelUI or {}

local db
local onGuide, onSkip, onChanged
local pane, picker, itemButton, targetPane
local rows = {}
local targetButtons = {}
-- One table. This file is at Lua's limit of 200 locals in the main chunk.
local card = {
    green = { 0.36, 0.62, 0.40, 0.96 },
    fill = { 0.07, 0.22, 0.17, 0.96 },
    border = { 0.31, 0.78, 0.58 },
    detail = { 0.55, 0.55, 0.55 },
    amber = { 1, 0.75, 0.28 },
    emerald = { 0.45, 0.93, 0.72 },
    -- Boat and zeppelin list cards. Fly hop cards keep their gold-on-navy paint.
    boatFill = { 0.05, 0.16, 0.20, 0.96 },
    boatBorder = { 0.22, 0.68, 0.74 },
    boatText = { 0.45, 0.88, 0.92 },
    -- Zone headers. Warm bronze so they read apart from fly gold and boat teal.
    zoneFill = { 0.16, 0.12, 0.08, 0.96 },
    zoneBorder = { 0.72, 0.62, 0.38 },
    zoneText = { 0.98, 0.94, 0.78 },
    listed = {},
    rowForStep = {},
    path = "Interface\\AddOns\\JustLevel\\JustLevelIcons",
    size = 20,
    center = 16,
    textLeft = 32,
    plates = {},
    sample = {},
    shownRows = {},
    heights = {},
    slots = {},
    blinkKeys = {
        { 0, 0 },
        { 0.18, 0.72 },
        { 0.38, 0.08 },
        { 0.62, 0.58 },
        { 1, 0 },
    },
    killSnap = { names = {}, progress = {}, done = {}, away = true, count = 0 },
    -- Festive theme overlays hang here so the chunk stays under Lua's local limit.
    festive = {
        mode = nil,
        clock = 0,
        lights = {},
        flakes = {},
        presents = {},
        lightCount = 12,
        flakeCount = 14,
        host = nil,
        snow = nil,
        lightBar = nil,
        giftBar = nil,
        cord = nil,
        garland = {},
        garlandCount = 24,
        tree = nil,
        santa = nil,
        santaLoopX = nil,
        -- Slow cruise across the festive strip under the tabs (px/sec).
        santaLoopSpeed = 22,
        shakeX = 0,
        shakeY = 0,
        lastLeft = nil,
        lastBottom = nil,
        -- Xmas decor stacks under the tabs: Santa on top, lights below him.
        -- The guide blurb subtitle is gone for every theme.
        santaTop = -30,
        lightTop = -54,
        holidayHeight = 26,
        questTop = -84,
        questTopPlain = -32,
    },
}
for plateIndex = 1, 40 do
    card.plates[plateIndex] = "nameplate" .. plateIndex
end
local cycleButton
local cycleSig
local syncCycleTarget
-- Layout consts hang on one table so the chunk stays under Lua's 200-local limit.
local LAYOUT = {
    TARGET_PANE_WIDTH = 240,
    TARGET_PANE_PAD = 8,
    TARGET_TITLE_H = 22,
    TARGET_ROWS = 8,
    -- Quest-use tool rows under the Targets list (Empty Sampling Tube, Digging Claw).
    ITEM_ROWS = 6,
    TAB_LEFT = 6,
    HEADER_BTN = 22,
    HEADER_GAP = 2,
    HEADER_EDGE = 6,
    -- +, gear, and close. Extra 4 is the gap between those buttons and the tabs.
    ARROW_W = 18,
    ARROW_GAP = 2,
    GUIDE_ICON_ROW = 16,
    GUIDE_ICON_TAB = 14,
    GUIDE_ICON_GAP = 4,
    TARGET_ICON = "Interface\\Icons\\Ability_Hunter_SniperShot",
}
LAYOUT.TAB_RIGHT = LAYOUT.HEADER_EDGE + 3 * LAYOUT.HEADER_BTN + 2 * LAYOUT.HEADER_GAP + 4
LAYOUT.ARROW_SPACE = LAYOUT.ARROW_W + LAYOUT.ARROW_GAP
local campBoard
local tabButtons = {}
-- Drag state hangs off the button list. The chunk is already at Lua's local
-- limit, so this is not its own local. gap is the space between guide tabs,
-- and the drop math uses that same number.
tabButtons.drag = { gap = 3 }
local tabClip
local tabScroll = 0
local revealedGuide
local leftArrow, rightArrow
local overflowMenu
local overflowButtons = {}
local overflowSide
local overflowToken
local pickerRows = {}
local pickerScroll, pickerSlider, pickerContent, pickerSearch, pickerEmpty
local sliderGuard = false
local shown = {}
local shownMeta = {}
local secureDirty = false
local paneVisibilityDirty = false
local killSigCache
local questScroll, questContent, questSlider
local questSliderGuard = false
-- Skipped quests in this zone sit in their own list at the bottom of the pane.
-- One table keeps the chunk under Lua's local limit.
local skip = {
    rows = {},
    list = {},
    hide = {},
    stamp = "",
    header = 20,
    rowH = 18,
    gap = 2,
    pad = 4,
    maxRows = 4,
    bottom = 16,
    restBottom = 16,
    shareHeight = 22,
    shareGap = 4,
}
local questMenu, questCatcher
local questMenuButtons = {}
local openQuestMenu
-- A guide icon sits on the left of a guide card and of its tab.
-- Professions use the spellbook icon. Class chains use the class icon, and a
-- spell or item that chain hands out sits to the right of it. Extra and
-- Onyxia use the reward item's icon. Hovering a reward shows its tooltip.
-- The tab grows by each icon plus the gap so the name keeps its room.
-- Theme consts share one table for the same local-limit reason as LAYOUT.
local THEME = {
    BACKDROP = {
        bgFile = "Interface/ChatFrame/ChatFrameBackground",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    },
    GOLD_BORDER_R = 0.45,
    GOLD_BORDER_G = 0.38,
    GOLD_BORDER_B = 0.22,
    GRABBER_UP = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up",
    GRABBER_HIGHLIGHT = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight",
    GRABBER_DOWN = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down",
}

-- Painted quest-log frames, remembered so the slider can fade them without a rebuild.
-- The guide window and the right-click menu are left out and stay solid.
local logPaint = {}
-- Target window frames use their own transparency slider.
local targetPaint = {}

local function partOfQuestLog(frame)
    local current = frame
    while current do
        if current == pane or current == itemButton or current == overflowMenu then
            return true
        end
        if not current.GetParent then
            return false
        end
        current = current:GetParent()
    end
    return false
end

local function partOfTargetWindow(frame)
    local current = frame
    while current do
        if current == targetPane then
            return true
        end
        if not current.GetParent then
            return false
        end
        current = current:GetParent()
    end
    return false
end

local function borderParts(frame)
    local custom = frame and frame.justLevelBorder
    if type(custom) == "table" then
        return custom[1] or THEME.GOLD_BORDER_R, custom[2] or THEME.GOLD_BORDER_G, custom[3] or THEME.GOLD_BORDER_B
    end
    return THEME.GOLD_BORDER_R, THEME.GOLD_BORDER_G, THEME.GOLD_BORDER_B
end

local function paint(frame, r, g, b, a)
    if not frame.justLevelBackdrop then
        frame:SetBackdrop(THEME.BACKDROP)
        frame.justLevelBackdrop = true
    end
    local border = 0.95
    if partOfQuestLog(frame) then
        local stored = logPaint[frame]
        if not stored then
            stored = {}
            logPaint[frame] = stored
        end
        stored[1], stored[2], stored[3], stored[4] = r, g, b, a
        local transparency = db and db.transparency
        a = JustLevelUI.BackdropAlpha(a, transparency)
        border = JustLevelUI.BackdropAlpha(border, transparency)
    elseif partOfTargetWindow(frame) then
        local stored = targetPaint[frame]
        if not stored then
            stored = {}
            targetPaint[frame] = stored
        end
        stored[1], stored[2], stored[3], stored[4] = r, g, b, a
        local transparency = db and db.targetTransparency
        a = JustLevelUI.BackdropAlpha(a, transparency)
        border = JustLevelUI.BackdropAlpha(border, transparency)
    end
    local br, bg, bb = borderParts(frame)
    frame:SetBackdropColor(r, g, b, a)
    frame:SetBackdropBorderColor(br, bg, bb, border)
end

local function applyTransparency()
    local transparency = db and db.transparency
    for frame, color in pairs(logPaint) do
        local br, bg, bb = borderParts(frame)
        frame:SetBackdropColor(color[1], color[2], color[3], JustLevelUI.BackdropAlpha(color[4], transparency))
        frame:SetBackdropBorderColor(br, bg, bb, JustLevelUI.BackdropAlpha(0.95, transparency))
    end
    if questSlider and questSlider.SetAlpha then
        questSlider:SetAlpha(JustLevelUI.BackdropAlpha(1, transparency))
    end
    local targetTransparency = db and db.targetTransparency
    for frame, color in pairs(targetPaint) do
        local br, bg, bb = borderParts(frame)
        frame:SetBackdropColor(color[1], color[2], color[3], JustLevelUI.BackdropAlpha(color[4], targetTransparency))
        frame:SetBackdropBorderColor(br, bg, bb, JustLevelUI.BackdropAlpha(0.95, targetTransparency))
    end
end

function JustLevelUI.ApplyTransparency()
    applyTransparency()
end

local function themeKey()
    return db and db.theme
end

local function chromeColor()
    return JustLevelUI.ThemeColor(themeKey())
end

local function paintChrome(frame, active)
    local r, g, b = JustLevelUI.ThemeBorder(themeKey())
    frame.justLevelBorder = { r, g, b }
    if active then
        local wr, wg, wb = JustLevelUI.ThemeWash(themeKey())
        paint(frame, wr, wg, wb, 0.98)
    else
        local wr, wg, wb = JustLevelUI.ThemeButtonWash(themeKey())
        paint(frame, wr, wg, wb, 0.95)
    end
end

local function levelColor(level, player)
    if type(level) ~= "number" or type(player) ~= "number" then
        return 1, 0.82, 0
    end
    local diff = level - player
    if diff > 2 then return 1, 0.15, 0.15 end
    if diff > 0 then return 1, 0.55, 0.1 end
    if diff == 0 then return 1, 0.82, 0 end
    if diff >= -5 then return 0.25, 0.82, 0.28 end
    return 0.55, 0.55, 0.55
end

local function savePoint(frame)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    db.point = { point = point, relativePoint = relativePoint, x = x, y = y }
end

local function restorePoint(frame)
    frame:ClearAllPoints()
    local point = db.point
    if type(point) == "table" and point.point and point.x and point.y then
        frame:SetPoint(point.point, UIParent, point.relativePoint or point.point, point.x, point.y)
    else
        frame:SetPoint("TOP", UIParent, "TOP", 0, -80)
    end
end

local function saveTargetPoint()
    if not targetPane or not db then
        return
    end
    local point, _, relativePoint, x, y = targetPane:GetPoint(1)
    db.targetPoint = { point = point, relativePoint = relativePoint, x = x, y = y }
end

function JustLevelUI.SaveTargetSize()
    if not targetPane or not db then
        return
    end
    db.targetWidth = math.floor((targetPane:GetWidth() or 0) + 0.5)
    db.targetHeight = JustLevelUI.TargetSavedHeight(targetPane:GetHeight(), targetPane.justLevelContentH)
end

local function restoreTargetPoint()
    if not targetPane then
        return
    end
    targetPane:ClearAllPoints()
    local point = db and db.targetPoint
    if type(point) == "table" and point.point and point.x and point.y then
        targetPane:SetPoint(point.point, UIParent, point.relativePoint or point.point, point.x, point.y)
        return
    end
    -- Default sits beside the leveling pane, same band Polestar uses for its
    -- target button, so it is not stacked on the quest list.
    targetPane:SetPoint("CENTER", UIParent, "CENTER", 260, -80)
end

local function hidePicker()
    if picker then
        picker:Hide()
    end
end

-- Which open tabs are cut off, and which side arrows that needs.
-- widths are tab widths. gap is the space between tabs. scroll is the offset.
-- fullWidth is the header before arrows. arrowSpace is what one arrow takes,
-- including the gap beside the tabs. A tab is cut off when any of it sits
-- outside the visible span, even if part of the name still shows.
-- Scroll that is already at the end stays pinned to the end once an arrow
-- takes space, so the last tab does not slide under the new arrow.
function JustLevelUI.TabOverflow(widths, gap, scroll, fullWidth, arrowSpace)
    local result = {
        scroll = 0,
        available = 0,
        maxScroll = 0,
        left = {},
        right = {},
        showLeft = false,
        showRight = false,
    }
    if type(widths) ~= "table" then
        return result
    end
    gap = tonumber(gap) or 0
    scroll = tonumber(scroll) or 0
    fullWidth = tonumber(fullWidth) or 0
    arrowSpace = tonumber(arrowSpace) or 0
    if arrowSpace < 0 then
        arrowSpace = 0
    end
    local n = #widths
    local total = 0
    for i = 1, n do
        total = total + (tonumber(widths[i]) or 0)
    end
    if n > 1 then
        total = total + (n - 1) * gap
    end
    local showLeft = false
    local showRight = false
    local pinEnd = false
    for _ = 1, 4 do
        local reserve = 0
        if showLeft then
            reserve = reserve + arrowSpace
        end
        if showRight then
            reserve = reserve + arrowSpace
        end
        local available = fullWidth - reserve
        if available < 1 then
            available = 1
        end
        local maxScroll = total - available
        if maxScroll < 0 then
            maxScroll = 0
        end
        local clamped = scroll
        if pinEnd or clamped > maxScroll then
            clamped = maxScroll
        end
        if clamped < 0 then
            clamped = 0
        end
        pinEnd = clamped >= maxScroll
        local viewRight = clamped + available
        local nextLeft = {}
        local nextRight = {}
        local cursor = 0
        for i = 1, n do
            local width = tonumber(widths[i]) or 0
            local edgeRight = cursor + width
            if cursor < clamped then
                nextLeft[#nextLeft + 1] = i
            end
            if edgeRight > viewRight then
                nextRight[#nextRight + 1] = i
            end
            cursor = edgeRight + gap
        end
        result.scroll = clamped
        result.available = available
        result.maxScroll = maxScroll
        result.left = nextLeft
        result.right = nextRight
        result.showLeft = #nextLeft > 0
        result.showRight = #nextRight > 0
        if result.showLeft == showLeft and result.showRight == showRight then
            return result
        end
        showLeft = result.showLeft
        showRight = result.showRight
        scroll = clamped
    end
    return result
end

-- Move scroll so tab `index` sits fully inside the visible span.
function JustLevelUI.ScrollToReveal(widths, gap, scroll, available, index)
    scroll = tonumber(scroll) or 0
    if type(widths) ~= "table" or type(index) ~= "number" or index < 1 or index > #widths then
        return scroll
    end
    gap = tonumber(gap) or 0
    available = tonumber(available) or 0
    local cursor = 0
    for i = 1, index - 1 do
        cursor = cursor + (tonumber(widths[i]) or 0) + gap
    end
    local edgeRight = cursor + (tonumber(widths[index]) or 0)
    if cursor < scroll then
        return cursor
    end
    if edgeRight > scroll + available then
        return edgeRight - available
    end
    return scroll
end

-- Move the tab at `from` so it occupies `to`. Both are 1-based positions in
-- the list the way the row shows them. The caller's list is left as it was.
-- A bad index, or the same slot, returns a copy.
function JustLevelUI.MoveTab(tabs, from, to)
    local out = {}
    if type(tabs) ~= "table" then
        return out
    end
    local n = #tabs
    for i = 1, n do
        out[i] = tabs[i]
    end
    from = tonumber(from)
    to = tonumber(to)
    if not from or not to or from ~= from or to ~= to then
        return out
    end
    from = math.floor(from)
    to = math.floor(to)
    if from < 1 or to < 1 or from > n or to > n or from == to then
        return out
    end
    local item = table.remove(out, from)
    table.insert(out, to, item)
    return out
end

-- Which slot the dragged tab should occupy. `widths` is the row as it is
-- drawn now, `gap` is the space between tabs, and `cursorX` is the pointer
-- in that row: 0 is the left edge of the first tab, and scroll is already
-- included. The tab stays put until the pointer crosses the center of the
-- next one. That center is then on the other side of the pointer, so the
-- row does not swap back and forth while the pointer rests on the boundary.
function JustLevelUI.TabDropIndex(widths, gap, cursorX, fromIndex)
    if type(widths) ~= "table" or #widths == 0 then
        return 1
    end
    local n = #widths
    gap = tonumber(gap) or 0
    if gap < 0 or gap ~= gap then
        gap = 0
    end
    cursorX = tonumber(cursorX) or 0
    if cursorX ~= cursorX then
        cursorX = 0
    end
    fromIndex = tonumber(fromIndex)
    if not fromIndex or fromIndex ~= fromIndex then
        fromIndex = 1
    else
        fromIndex = math.floor(fromIndex)
    end
    if fromIndex < 1 then
        fromIndex = 1
    elseif fromIndex > n then
        fromIndex = n
    end
    local centers = {}
    local cursor = 0
    for i = 1, n do
        local width = tonumber(widths[i]) or 0
        if width < 0 or width ~= width then
            width = 0
        end
        centers[i] = cursor + width / 2
        cursor = cursor + width + gap
    end
    local target = fromIndex
    if cursorX > centers[fromIndex] then
        for i = fromIndex + 1, n do
            if cursorX >= centers[i] then
                target = i
            else
                break
            end
        end
    elseif cursorX < centers[fromIndex] then
        for i = fromIndex - 1, 1, -1 do
            if cursorX <= centers[i] then
                target = i
            else
                break
            end
        end
    end
    return target
end

-- Scroll the tab row while a drag is held against one end. `offset` is the
-- pointer's x inside the visible strip. Within `edge` of either end, scroll
-- moves by `speed` units per second for `dt` seconds, and it stops at the ends.
function JustLevelUI.TabDragScroll(scroll, maxScroll, offset, clipWidth, edge, speed, dt)
    scroll = tonumber(scroll) or 0
    maxScroll = tonumber(maxScroll) or 0
    if maxScroll < 0 or maxScroll ~= maxScroll then
        maxScroll = 0
    end
    if scroll ~= scroll or scroll < 0 then
        scroll = 0
    elseif scroll > maxScroll then
        scroll = maxScroll
    end
    offset = tonumber(offset) or 0
    if offset ~= offset then
        offset = 0
    end
    clipWidth = tonumber(clipWidth) or 0
    if clipWidth < 0 or clipWidth ~= clipWidth then
        clipWidth = 0
    end
    edge = tonumber(edge) or 0
    if edge < 0 or edge ~= edge then
        edge = 0
    end
    speed = tonumber(speed) or 0
    if speed < 0 or speed ~= speed then
        speed = 0
    end
    dt = tonumber(dt) or 0
    if dt < 0 or dt ~= dt then
        dt = 0
    end
    local delta = 0
    if edge > 0 and offset < edge then
        delta = -speed * dt
    elseif edge > 0 and clipWidth > 0 and offset > clipWidth - edge then
        delta = speed * dt
    end
    local nextScroll = scroll + delta
    if nextScroll < 0 then
        nextScroll = 0
    elseif nextScroll > maxScroll then
        nextScroll = maxScroll
    end
    return nextScroll
end

-- Quest log background alpha. transparency is 0 (Solid: the painted alpha)
-- through 100 (Clear: no background). Fades linearly so the slider matches
-- the Solid/Clear labels. Text is not part of this, so the list stays readable.
function JustLevelUI.BackdropAlpha(base, transparency)
    base = tonumber(base) or 0
    if base < 0 then
        base = 0
    elseif base > 1 then
        base = 1
    end
    transparency = tonumber(transparency) or 0
    if transparency < 0 then
        transparency = 0
    elseif transparency > 100 then
        transparency = 100
    end
    return base * (1 - transparency / 100)
end

function JustLevelUI.ClampTransparency(value)
    value = tonumber(value)
    if not value then
        return nil
    end
    value = math.floor(value + 0.5)
    if value < 0 then
        value = 0
    elseif value > 100 then
        value = 100
    end
    return value
end

-- Colors for the open tab, its close mark, the buttons at the top of the
-- quest log, and the Targets window title and names. Gold is the color the
-- chrome used before themes. Class colors match the Classic raid roster; any
-- character can pick any of them.
JustLevelUI.THEMES = {
    { id = "gold", label = "Gold", r = 1, g = 0.82, b = 0 },
    { id = "silver", label = "Silver", r = 0.78, g = 0.82, b = 0.9 },
    { id = "alliance", label = "Alliance", r = 0.25, g = 0.55, b = 1 },
    { id = "horde", label = "Horde", r = 0.9, g = 0.22, b = 0.16 },
    { id = "fel", label = "Fel", r = 0.3, g = 0.86, b = 0.28 },
    { id = "arcane", label = "Arcane", r = 0.68, g = 0.42, b = 1 },
    { id = "frost", label = "Frost", r = 0.45, g = 0.84, b = 1 },
    { id = "warrior", label = "Warrior", r = 0.78, g = 0.61, b = 0.43 },
    { id = "paladin", label = "Paladin", r = 0.96, g = 0.55, b = 0.73 },
    { id = "hunter", label = "Hunter", r = 0.67, g = 0.83, b = 0.45 },
    { id = "rogue", label = "Rogue", r = 1, g = 0.96, b = 0.41 },
    { id = "priest", label = "Priest", r = 1, g = 1, b = 1 },
    { id = "shaman", label = "Shaman", r = 0, g = 0.44, b = 0.87 },
    { id = "mage", label = "Mage", r = 0.41, g = 0.8, b = 0.94 },
    { id = "warlock", label = "Warlock", r = 0.58, g = 0.51, b = 0.79 },
    { id = "druid", label = "Druid", r = 1, g = 0.49, b = 0.04 },
    -- Festive seasonal picks. Chrome uses the swatch color; Xmas overlays add
    -- Santa above a garland of lights, plus a tree and presents. Snowy Xmas
    -- keeps those and adds snowfall; plain Snowy is snowfall only.
    { id = "xmas", label = "Xmas", r = 0.78, g = 0.16, b = 0.22 },
    { id = "snowyxmas", label = "Snowy Xmas", r = 0.55, g = 0.78, b = 0.72 },
    { id = "snowy", label = "Snowy", r = 0.82, g = 0.9, b = 0.96 },
}

function JustLevelUI.ThemeById(id)
    local key = type(id) == "string" and id:lower():match("^%s*(.-)%s*$") or ""
    if key == "" then
        return nil
    end
    local themes = JustLevelUI.THEMES
    for i = 1, #themes do
        local theme = themes[i]
        if theme.id == key or theme.label:lower() == key then
            return theme
        end
    end
    return nil
end

function JustLevelUI.NormalizeTheme(id)
    local theme = JustLevelUI.ThemeById(id)
    return theme and theme.id or JustLevelUI.THEMES[1].id
end

function JustLevelUI.ThemeLabel(id)
    local theme = JustLevelUI.ThemeById(id) or JustLevelUI.THEMES[1]
    return theme.label
end

function JustLevelUI.ThemeList()
    local names = {}
    local themes = JustLevelUI.THEMES
    for i = 1, #themes do
        names[i] = themes[i].label
    end
    return table.concat(names, ", ")
end

-- One row per theme, in menu order, with the color the row should show.
function JustLevelUI.ThemeEntries()
    local themes = JustLevelUI.THEMES
    local entries = {}
    for i = 1, #themes do
        local theme = themes[i]
        entries[i] = {
            value = theme.id,
            label = theme.label,
            r = theme.r,
            g = theme.g,
            b = theme.b,
        }
    end
    return entries
end

function JustLevelUI.FillSwatch(tex, r, g, b, a)
    if not tex then
        return
    end
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a or 1)
        return
    end
    if tex.SetTexture then
        tex:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    end
    if tex.SetVertexColor then
        tex:SetVertexColor(r, g, b, a or 1)
    end
end

-- A block of the theme color just after the radio mark. The dark edge keeps
-- white and yellow from disappearing into the menu. Returns the row size when
-- the name has a width, so the menu can grow to fit the block.
function JustLevelUI.AttachThemeSwatch(button, r, g, b)
    if not button or r == nil or not button.AttachTexture then
        return nil
    end
    local anchor = button.leftTexture1
    local edge = button:AttachTexture()
    edge:SetSize(14, 14)
    if anchor then
        edge:SetPoint("LEFT", anchor, "RIGHT", 4, 0)
    else
        edge:SetPoint("LEFT", button, "LEFT", 18, 0)
    end
    JustLevelUI.FillSwatch(edge, 0.05, 0.04, 0.03, 1)
    local swatch = button:AttachTexture()
    swatch:SetSize(10, 10)
    swatch:SetPoint("CENTER", edge, "CENTER", 0, 0)
    if swatch.SetDrawLayer then
        swatch:SetDrawLayer("OVERLAY")
    end
    JustLevelUI.FillSwatch(swatch, r, g, b, 1)
    local fontString = button.fontString or button.Text
    if fontString and fontString.SetPoint then
        fontString:SetPoint("LEFT", edge, "RIGHT", 6, 0)
    end
    local textWidth = 0
    if fontString then
        if fontString.GetUnboundedStringWidth then
            textWidth = fontString:GetUnboundedStringWidth() or 0
        elseif fontString.GetStringWidth then
            textWidth = fontString:GetStringWidth() or 0
        elseif fontString.GetWidth then
            textWidth = fontString:GetWidth() or 0
        end
    end
    if textWidth <= 0 then
        return true
    end
    local iconWidth = 16
    if anchor and anchor.GetWidth then
        local icon = anchor:GetWidth()
        if icon and icon > 0 then
            iconWidth = icon
        end
    end
    local iconHeight = 20
    if anchor and anchor.GetHeight then
        local height = anchor:GetHeight()
        if height and height > iconHeight then
            iconHeight = height
        end
    end
    -- The radio mark sits 3px left of the row. Then a gap, the block, a gap, and the name.
    return (iconWidth - 3) + 4 + 14 + 6 + textWidth + 2, iconHeight
end

function JustLevelUI.ThemeColor(id)
    local theme = JustLevelUI.ThemeById(id) or JustLevelUI.THEMES[1]
    return theme.r, theme.g, theme.b
end

-- Dark fill behind an open tab. Gold lands on the brown the tabs already used.
function JustLevelUI.ThemeWash(id)
    local r, g, b = JustLevelUI.ThemeColor(id)
    return 0.08 + r * 0.12, 0.07 + g * 0.11, 0.06 + b * 0.08
end

-- Selected guide tab. Brighter theme fill than the open-tab wash so the
-- current guide stands apart from the idle tabs in the row.
function JustLevelUI.ThemeTabWash(id)
    local r, g, b = JustLevelUI.ThemeColor(id)
    return 0.16 + r * 0.22, 0.13 + g * 0.18, 0.08 + b * 0.12
end

-- Full theme color on the selected tab border. Idle tabs keep the gold edge.
function JustLevelUI.ThemeTabBorder(id)
    return JustLevelUI.ThemeColor(id)
end

function JustLevelUI.ThemeButtonWash(id)
    local r, g, b = JustLevelUI.ThemeColor(id)
    return 0.06 + r * 0.08, 0.055 + g * 0.08, 0.045 + b * 0.05
end

-- Quest log / Targets panel fill. Lifted off near-black so transparency 0
-- (Solid) stays opaque and readable instead of a crushed void.
function JustLevelUI.ThemePaneWash(id)
    local r, g, b = JustLevelUI.ThemeColor(id)
    return 0.14 + r * 0.10, 0.13 + g * 0.09, 0.12 + b * 0.06
end

-- List rows sit a step above the pane fill. Emphasized rows pick up more theme.
function JustLevelUI.ThemeRowWash(id, emphasize)
    local r, g, b = JustLevelUI.ThemeColor(id)
    if emphasize then
        return 0.18 + r * 0.14, 0.15 + g * 0.12, 0.11 + b * 0.08
    end
    return 0.17 + r * 0.08, 0.16 + g * 0.07, 0.15 + b * 0.05
end

function JustLevelUI.ThemeBorder(id)
    local r, g, b = JustLevelUI.ThemeColor(id)
    return r * 0.5, g * 0.48, b * 0.35
end

-- Festive theme mode from a theme id. nil means plain chrome only.
function JustLevelUI.FestiveMode(id)
    local key = JustLevelUI.NormalizeTheme(id)
    if key == "xmas" or key == "snowyxmas" or key == "snowy" then
        return key
    end
    return nil
end

-- Santa, lights, tree, and presents (not plain Snowy).
function JustLevelUI.FestiveHasDecor(mode)
    mode = mode or (card.festive and card.festive.mode)
    return mode == "xmas" or mode == "snowyxmas"
end

-- Soft snowfall behind the quest log (Snowy and Snowy Xmas).
function JustLevelUI.FestiveHasSnow(mode)
    mode = mode or (card.festive and card.festive.mode)
    return mode == "snowy" or mode == "snowyxmas"
end

-- Solid pane fills are opaque. Festive layers must sit above that backdrop
-- or Santa, lights, snow, and gifts disappear at transparency 0. Snow stays
-- under the quest scroll; Santa, lights, and gifts stay above it.
function JustLevelUI.FestiveLayerLevels(paneLevel)
    paneLevel = tonumber(paneLevel) or 0
    return {
        host = paneLevel + 1,
        snow = paneLevel + 1,
        scroll = paneLevel + 2,
        lights = paneLevel + 4,
        gifts = paneLevel + 4,
        santa = paneLevel + 5,
    }
end

-- Tiny gift box: dark wrap, bright ribbon cross. Static ARTWORK, no tick cost.
function JustLevelUI.FestiveMakePresent(parent, anchor, x, y, wrapR, wrapG, wrapB, width, height)
    if not parent or not parent.CreateTexture then
        return nil
    end
    width = width or 10
    height = height or 8
    local box = parent:CreateTexture(nil, "ARTWORK")
    box:SetSize(width, height)
    box:SetPoint(anchor, parent, anchor, x, y)
    JustLevelUI.FillSwatch(box, wrapR, wrapG, wrapB, 0.92)
    local vRibbon = parent:CreateTexture(nil, "OVERLAY")
    vRibbon:SetSize(2, height)
    vRibbon:SetPoint("CENTER", box, "CENTER", 0, 0)
    JustLevelUI.FillSwatch(vRibbon, 0.92, 0.78, 0.28, 0.95)
    local hRibbon = parent:CreateTexture(nil, "OVERLAY")
    hRibbon:SetSize(width, 2)
    hRibbon:SetPoint("CENTER", box, "CENTER", 0, 1)
    JustLevelUI.FillSwatch(hRibbon, 0.92, 0.78, 0.28, 0.95)
    return box
end

-- Layered evergreen with a gold star. Built from rectangles so it stays cheap
-- and short enough for the quest log's bottom margin.
function JustLevelUI.FestiveMakeTree(parent, x, y)
    if not parent or not parent.CreateTexture then
        return nil
    end
    local trunk = parent:CreateTexture(nil, "ARTWORK")
    trunk:SetSize(3, 4)
    trunk:SetPoint("BOTTOM", parent, "BOTTOM", x, y)
    JustLevelUI.FillSwatch(trunk, 0.42, 0.26, 0.12, 0.95)

    local bottom = parent:CreateTexture(nil, "ARTWORK")
    bottom:SetSize(14, 4)
    bottom:SetPoint("BOTTOM", trunk, "TOP", 0, -1)
    JustLevelUI.FillSwatch(bottom, 0.16, 0.48, 0.24, 0.95)

    local mid = parent:CreateTexture(nil, "ARTWORK")
    mid:SetSize(10, 4)
    mid:SetPoint("BOTTOM", bottom, "TOP", 0, -1)
    JustLevelUI.FillSwatch(mid, 0.18, 0.54, 0.28, 0.95)

    local top = parent:CreateTexture(nil, "ARTWORK")
    top:SetSize(6, 3)
    top:SetPoint("BOTTOM", mid, "TOP", 0, -1)
    JustLevelUI.FillSwatch(top, 0.2, 0.58, 0.3, 0.95)

    local tip = parent:CreateTexture(nil, "ARTWORK")
    tip:SetSize(3, 3)
    tip:SetPoint("BOTTOM", top, "TOP", 0, -1)
    JustLevelUI.FillSwatch(tip, 0.22, 0.62, 0.32, 0.95)

    local star = parent:CreateTexture(nil, "OVERLAY")
    star:SetSize(3, 3)
    star:SetPoint("BOTTOM", tip, "TOP", 0, -1)
    JustLevelUI.FillSwatch(star, 0.98, 0.84, 0.28, 0.98)

    -- A couple of quiet ornaments so the tree reads as decorated, not bare.
    local ornL = parent:CreateTexture(nil, "OVERLAY")
    ornL:SetSize(2, 2)
    ornL:SetPoint("CENTER", mid, "CENTER", -3, 0)
    JustLevelUI.FillSwatch(ornL, 0.85, 0.18, 0.22, 0.9)
    local ornR = parent:CreateTexture(nil, "OVERLAY")
    ornR:SetSize(2, 2)
    ornR:SetPoint("CENTER", bottom, "CENTER", 4, 0)
    JustLevelUI.FillSwatch(ornR, 0.95, 0.78, 0.28, 0.9)

    return trunk
end

-- One reindeer body. Rudolph is lighter with a green collar and glowing nose.
function JustLevelUI.FestiveMakeDeer(parent, x, y, rudolph)
    local deer = CreateFrame("Frame", nil, parent)
    deer:SetSize(10, 10)
    deer:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", x, y)
    deer:EnableMouse(false)

    local coatR, coatG, coatB = 0.57, 0.25, 0.05
    local collarR, collarG, collarB = 0.78, 0.14, 0.16
    if rudolph then
        coatR, coatG, coatB = 0.71, 0.32, 0.04
        collarR, collarG, collarB = 0.1, 0.55, 0.35
    end

    local body = deer:CreateTexture(nil, "ARTWORK")
    body:SetSize(7, 4)
    body:SetPoint("BOTTOMLEFT", deer, "BOTTOMLEFT", 1, 1)
    JustLevelUI.FillSwatch(body, coatR, coatG, coatB, 0.96)
    local head = deer:CreateTexture(nil, "ARTWORK")
    head:SetSize(4, 3)
    head:SetPoint("BOTTOMLEFT", body, "BOTTOMRIGHT", -1, 1)
    JustLevelUI.FillSwatch(head, coatR + 0.04, coatG + 0.02, coatB + 0.02, 0.96)
    local collar = deer:CreateTexture(nil, "OVERLAY")
    collar:SetSize(7, 1)
    collar:SetPoint("TOP", body, "TOP", 0, 0)
    JustLevelUI.FillSwatch(collar, collarR, collarG, collarB, 0.95)
    local antlerL = deer:CreateTexture(nil, "OVERLAY")
    antlerL:SetSize(2, 3)
    antlerL:SetPoint("BOTTOM", head, "TOP", -1, -1)
    JustLevelUI.FillSwatch(antlerL, 0.45, 0.28, 0.12, 0.92)
    local antlerR = deer:CreateTexture(nil, "OVERLAY")
    antlerR:SetSize(2, 3)
    antlerR:SetPoint("BOTTOM", head, "TOP", 1, -1)
    JustLevelUI.FillSwatch(antlerR, 0.45, 0.28, 0.12, 0.92)
    local legF = deer:CreateTexture(nil, "BORDER")
    legF:SetSize(1, 3)
    legF:SetPoint("TOP", body, "BOTTOMLEFT", 2, 1)
    JustLevelUI.FillSwatch(legF, 0.32, 0.18, 0.08, 0.95)
    local legB = deer:CreateTexture(nil, "BORDER")
    legB:SetSize(1, 3)
    legB:SetPoint("TOP", body, "BOTTOMRIGHT", -2, 1)
    JustLevelUI.FillSwatch(legB, 0.32, 0.18, 0.08, 0.95)

    if rudolph then
        local nose = deer:CreateTexture(nil, "OVERLAY")
        nose:SetSize(3, 3)
        nose:SetPoint("LEFT", head, "RIGHT", -1, 0)
        JustLevelUI.FillSwatch(nose, 1, 0.18, 0.18, 1)
        local noseGlow = deer:CreateTexture(nil, "BACKGROUND")
        noseGlow:SetSize(7, 7)
        noseGlow:SetPoint("CENTER", nose, "CENTER", 0, 0)
        JustLevelUI.FillSwatch(noseGlow, 1, 0.25, 0.15, 0.4)
        deer.nose = nose
        deer.noseGlow = noseGlow
    else
        local nose = deer:CreateTexture(nil, "OVERLAY")
        nose:SetSize(2, 2)
        nose:SetPoint("LEFT", head, "RIGHT", -1, 0)
        JustLevelUI.FillSwatch(nose, 0.2, 0.12, 0.08, 0.95)
    end
    deer.baseX = x
    deer.baseY = y
    return deer
end

-- Mockup-style team: magic dust, red sleigh + Santa, golden reins, two deer
-- with Rudolph leading on the right (facing the fly direction), plus a short
-- rope from the team deer to lead Rudolph.
function JustLevelUI.FestiveMakeSanta(parent)
    if not parent or not parent.CreateTexture or type(CreateFrame) ~= "function" then
        return nil
    end
    local santa = CreateFrame("Frame", "JustLevelFestiveSanta", parent)
    santa:SetSize(78, 18)
    santa:EnableMouse(false)

    local dust = {}
    for i = 1, 4 do
        local spark = santa:CreateTexture(nil, "BACKGROUND")
        spark:SetSize(2 + (i % 2), 2 + (i % 2))
        spark:SetPoint("BOTTOMLEFT", santa, "BOTTOMLEFT", 2 + (i - 1) * 3, 4 + (i % 3))
        JustLevelUI.FillSwatch(spark, 1, 0.85, 0.35, 0.35 + i * 0.1)
        dust[i] = spark
    end
    local dustTrail = santa:CreateTexture(nil, "BACKGROUND")
    dustTrail:SetSize(12, 2)
    dustTrail:SetPoint("BOTTOMLEFT", santa, "BOTTOMLEFT", 2, 6)
    JustLevelUI.FillSwatch(dustTrail, 0.95, 0.78, 0.28, 0.35)
    santa.dust = dust
    santa.dustTrail = dustTrail

    local sleigh = santa:CreateTexture(nil, "ARTWORK")
    sleigh:SetSize(18, 7)
    sleigh:SetPoint("BOTTOMLEFT", santa, "BOTTOMLEFT", 16, 3)
    JustLevelUI.FillSwatch(sleigh, 0.78, 0.14, 0.16, 0.98)
    local rail = santa:CreateTexture(nil, "ARTWORK")
    rail:SetSize(16, 2)
    rail:SetPoint("BOTTOM", sleigh, "TOP", 0, -1)
    JustLevelUI.FillSwatch(rail, 0.85, 0.18, 0.2, 0.95)
    local runner = santa:CreateTexture(nil, "BORDER")
    runner:SetSize(20, 2)
    runner:SetPoint("TOP", sleigh, "BOTTOM", 0, 1)
    JustLevelUI.FillSwatch(runner, 0.92, 0.78, 0.28, 0.98)
    local runnerTip = santa:CreateTexture(nil, "BORDER")
    runnerTip:SetSize(3, 2)
    runnerTip:SetPoint("LEFT", runner, "RIGHT", -1, 1)
    JustLevelUI.FillSwatch(runnerTip, 0.95, 0.82, 0.32, 0.95)

    local giftA = santa:CreateTexture(nil, "ARTWORK")
    giftA:SetSize(5, 4)
    giftA:SetPoint("BOTTOMRIGHT", sleigh, "TOPRIGHT", -2, -1)
    JustLevelUI.FillSwatch(giftA, 0.18, 0.5, 0.28, 0.95)
    local giftB = santa:CreateTexture(nil, "ARTWORK")
    giftB:SetSize(4, 3)
    giftB:SetPoint("RIGHT", giftA, "LEFT", 0, 0)
    JustLevelUI.FillSwatch(giftB, 0.2, 0.35, 0.75, 0.95)
    local ribbon = santa:CreateTexture(nil, "OVERLAY")
    ribbon:SetSize(5, 1)
    ribbon:SetPoint("CENTER", giftA, "CENTER", 0, 0)
    JustLevelUI.FillSwatch(ribbon, 0.95, 0.78, 0.28, 0.95)

    local body = santa:CreateTexture(nil, "OVERLAY")
    body:SetSize(7, 6)
    body:SetPoint("BOTTOMLEFT", sleigh, "BOTTOMLEFT", 3, 4)
    JustLevelUI.FillSwatch(body, 0.82, 0.14, 0.16, 0.98)
    local belt = santa:CreateTexture(nil, "OVERLAY")
    belt:SetSize(7, 1)
    belt:SetPoint("CENTER", body, "CENTER", 0, -1)
    JustLevelUI.FillSwatch(belt, 0.12, 0.1, 0.08, 0.95)
    local face = santa:CreateTexture(nil, "OVERLAY")
    face:SetSize(4, 3)
    face:SetPoint("BOTTOM", body, "TOP", 0, -1)
    JustLevelUI.FillSwatch(face, 0.96, 0.82, 0.7, 0.98)
    local beard = santa:CreateTexture(nil, "OVERLAY")
    beard:SetSize(4, 2)
    beard:SetPoint("TOP", face, "BOTTOM", 0, 1)
    JustLevelUI.FillSwatch(beard, 0.95, 0.95, 0.95, 0.95)
    local hat = santa:CreateTexture(nil, "OVERLAY")
    hat:SetSize(5, 3)
    hat:SetPoint("BOTTOM", face, "TOP", 0, -1)
    JustLevelUI.FillSwatch(hat, 0.82, 0.14, 0.16, 0.98)
    local brim = santa:CreateTexture(nil, "OVERLAY")
    brim:SetSize(6, 1)
    brim:SetPoint("TOP", hat, "BOTTOM", 0, 1)
    JustLevelUI.FillSwatch(brim, 0.95, 0.95, 0.95, 0.98)
    local pom = santa:CreateTexture(nil, "OVERLAY")
    pom:SetSize(2, 2)
    pom:SetPoint("BOTTOMLEFT", hat, "TOPRIGHT", -1, -1)
    JustLevelUI.FillSwatch(pom, 0.95, 0.95, 0.95, 0.98)

    local reinBack = santa:CreateTexture(nil, "ARTWORK")
    reinBack:SetSize(10, 1)
    reinBack:SetPoint("LEFT", sleigh, "RIGHT", 0, 2)
    JustLevelUI.FillSwatch(reinBack, 0.92, 0.78, 0.28, 0.95)
    local reinFront = santa:CreateTexture(nil, "ARTWORK")
    reinFront:SetHeight(1)
    reinFront:SetPoint("LEFT", reinBack, "RIGHT", 0, 0)
    JustLevelUI.FillSwatch(reinFront, 0.95, 0.82, 0.32, 0.95)

    -- Facing right: second deer mid-team, Rudolph leading at the front.
    santa.deer = JustLevelUI.FestiveMakeDeer(santa, 46, 2, false)
    santa.rudolph = JustLevelUI.FestiveMakeDeer(santa, 60, 2, true)
    -- Stretch the forward rein into the team deer, then a short rope to Rudolph.
    reinFront:SetPoint("RIGHT", santa.deer, "LEFT", 1, 3)
    local leadRope = santa:CreateTexture(nil, "ARTWORK")
    leadRope:SetHeight(1)
    leadRope:SetPoint("LEFT", santa.deer, "RIGHT", -1, 3)
    leadRope:SetPoint("RIGHT", santa.rudolph, "LEFT", 1, 3)
    JustLevelUI.FillSwatch(leadRope, 0.58, 0.38, 0.18, 0.96)
    santa.leadRope = leadRope
    santa.baseY = 0
    return santa
end

function JustLevelUI.FestiveEnsureHost()
    local festive = card.festive
    if festive.host or type(CreateFrame) ~= "function" or not pane then
        return festive.host
    end
    local base = pane:GetFrameLevel() or 0
    local layers = JustLevelUI.FestiveLayerLevels(base)
    -- Host sits above the opaque pane fill so Solid transparency cannot bury
    -- the decorations. Snow stays under the quest scroll; lights and Santa
    -- sit above it in the header strip and bottom margin.
    local host = CreateFrame("Frame", "JustLevelFestiveHost", pane)
    host:SetAllPoints(pane)
    host:SetFrameLevel(layers.host)
    host:EnableMouse(false)
    -- Keep Santa's loop (and snow/lights) inside the quest pane on every theme.
    if host.SetClipsChildren then
        host:SetClipsChildren(true)
    end
    festive.host = host

    local snow = CreateFrame("Frame", "JustLevelFestiveSnow", host)
    snow:SetAllPoints(host)
    snow:SetFrameLevel(layers.snow)
    snow:EnableMouse(false)
    snow:Hide()
    festive.snow = snow

    -- Santa rides under the tabs; the light garland sits on its own row below.
    festive.santa = JustLevelUI.FestiveMakeSanta(host)
    if festive.santa then
        festive.santa:SetFrameLevel(layers.santa)
        festive.santa:Hide()
    end

    local lightBar = CreateFrame("Frame", "JustLevelFestiveLights", host)
    lightBar:SetHeight(festive.holidayHeight)
    lightBar:SetPoint("TOPLEFT", host, "TOPLEFT", 0, festive.lightTop)
    lightBar:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, festive.lightTop)
    lightBar:SetFrameLevel(layers.lights)
    lightBar:EnableMouse(false)
    festive.lightBar = lightBar

    local giftBar = CreateFrame("Frame", "JustLevelFestiveGifts", host)
    giftBar:SetHeight(22)
    giftBar:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 2)
    giftBar:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 2)
    giftBar:SetFrameLevel(layers.gifts)
    giftBar:EnableMouse(false)
    festive.giftBar = giftBar

    -- Scalloped green garland rope (mockup Q-curve path approximated with
    -- short segments). A lighter dashed twin sits slightly above.
    for i = 1, festive.garlandCount do
        local segment = lightBar:CreateTexture(nil, "ARTWORK")
        segment:SetSize(8, 3)
        JustLevelUI.FillSwatch(segment, 0.08, 0.33, 0.18, 0.95)
        festive.garland[i] = segment
        local dash = lightBar:CreateTexture(nil, "BORDER")
        dash:SetSize(4, 1)
        JustLevelUI.FillSwatch(dash, 0.16, 0.45, 0.26, 0.55)
        festive.garland[i + festive.garlandCount] = dash
    end
    festive.cord = festive.garland[1]

    -- Hanging glass bulbs: dark emerald socket + teardrop body + soft halo.
    -- Cycle red / gold / green / blue like the mockup.
    local palette = {
        { 1, 0.3, 0.43 },
        { 1, 0.82, 0.4 },
        { 0.02, 0.84, 0.63 },
        { 0.22, 0.74, 0.97 },
    }
    local count = festive.lightCount
    for i = 1, count do
        local frac = (i - 0.5) / count
        local color = palette[((i - 1) % #palette) + 1]
        local glow = lightBar:CreateTexture(nil, "BACKGROUND")
        glow:SetSize(10, 11)
        JustLevelUI.FillSwatch(glow, color[1], color[2], color[3], 0.22)
        local socket = lightBar:CreateTexture(nil, "ARTWORK")
        socket:SetSize(4, 3)
        JustLevelUI.FillSwatch(socket, 0.05, 0.28, 0.16, 0.98)
        local stem = lightBar:CreateTexture(nil, "ARTWORK")
        stem:SetSize(2, 2)
        JustLevelUI.FillSwatch(stem, 0.08, 0.22, 0.14, 0.95)
        local bulb = lightBar:CreateTexture(nil, "OVERLAY")
        bulb:SetSize(6, 7)
        JustLevelUI.FillSwatch(bulb, color[1], color[2], color[3], 0.88)
        local shine = lightBar:CreateTexture(nil, "OVERLAY")
        shine:SetSize(2, 2)
        JustLevelUI.FillSwatch(shine, 1, 1, 1, 0.45)
        festive.lights[i] = {
            tex = bulb,
            socket = socket,
            stem = stem,
            shine = shine,
            glow = glow,
            r = color[1],
            g = color[2],
            b = color[3],
            phase = i * 0.73,
            speed = 1.1 + (i % 3) * 0.35,
            frac = frac,
        }
    end
    JustLevelUI.FestiveLayoutLights()

    -- Tree in the middle of the bottom margin; presents clustered at its base.
    festive.tree = JustLevelUI.FestiveMakeTree(giftBar, 0, 2)
    festive.presents[1] = JustLevelUI.FestiveMakePresent(giftBar, "BOTTOM", -22, 2, 0.72, 0.16, 0.2, 10, 8)
    festive.presents[2] = JustLevelUI.FestiveMakePresent(giftBar, "BOTTOM", 18, 2, 0.18, 0.48, 0.28, 10, 8)
    festive.presents[3] = JustLevelUI.FestiveMakePresent(giftBar, "BOTTOM", -10, 2, 0.55, 0.14, 0.18, 8, 7)

    -- Snowflakes are tiny soft squares. Positions live on the flake table so the
    -- tick never allocates. Snowy Xmas alone shows this layer.
    for i = 1, festive.flakeCount do
        local flake = snow:CreateTexture(nil, "BACKGROUND")
        local size = 2 + (i % 3)
        flake:SetSize(size, size)
        JustLevelUI.FillSwatch(flake, 0.92, 0.95, 1, 0.28 + (i % 4) * 0.07)
        festive.flakes[i] = {
            tex = flake,
            x = (i * 37) % 220,
            y = (i * 53) % 180,
            speed = 16 + (i % 5) * 5,
            drift = 5 + (i % 4) * 2.5,
            phase = i * 1.17,
            size = size,
        }
        flake:SetPoint("TOPLEFT", snow, "TOPLEFT", festive.flakes[i].x, -festive.flakes[i].y)
    end

    host:Hide()
    return host
end

-- The guide description subtitle is retired for every theme.
function JustLevelUI.ClearGuideSubtitle()
    if pane and pane.sub then
        pane.sub:SetText("")
        pane.sub:Hide()
    end
end

-- Santa cruises the festive strip under the tabs (loop X is advanced in tick).
function JustLevelUI.FestiveLayoutSanta()
    local festive = card.festive
    if not festive.santa then
        return
    end
    if not JustLevelUI.FestiveHasDecor(festive.mode) or not festive.host then
        festive.santa:Hide()
        return
    end
    if type(festive.santaLoopX) ~= "number" then
        festive.santaLoopX = 8
    end
    festive.santa:ClearAllPoints()
    festive.santa:SetPoint("TOPLEFT", festive.host, "TOPLEFT", festive.santaLoopX, festive.santaTop)
    festive.santa:Show()
end

-- Stack Santa above the light garland while Xmas decor is on. Plain Snowy
-- keeps the tighter quest-list top with no festive strip.
function JustLevelUI.FestiveLayoutHeader()
    local festive = card.festive
    JustLevelUI.ClearGuideSubtitle()
    local decor = JustLevelUI.FestiveHasDecor(festive.mode)
    if decor then
        JustLevelUI.FestiveLayoutSanta()
        if festive.lightBar and festive.host then
            festive.lightBar:ClearAllPoints()
            festive.lightBar:SetHeight(festive.holidayHeight)
            festive.lightBar:SetPoint("TOPLEFT", festive.host, "TOPLEFT", 0, festive.lightTop)
            festive.lightBar:SetPoint("TOPRIGHT", festive.host, "TOPRIGHT", 0, festive.lightTop)
            festive.lightBar:Show()
        end
        if festive.giftBar then
            festive.giftBar:Show()
        end
        JustLevelUI.FestiveLayoutLights()
    else
        if festive.lightBar then
            festive.lightBar:Hide()
        end
        if festive.giftBar then
            festive.giftBar:Hide()
        end
        if festive.santa then
            festive.santa:Hide()
        end
    end
end

function JustLevelUI.FestiveQuestTop()
    if JustLevelUI.FestiveHasDecor(card.festive.mode) then
        return card.festive.questTop
    end
    return card.festive.questTopPlain or -32
end

-- Skill banner on an open profession or Lockpicking guide. Other guides have none.
function JustLevelUI.SkillBannerText(meta)
    if type(meta) == "table" and type(meta.skillBanner) == "string" and meta.skillBanner ~= "" then
        return meta.skillBanner
    end
    return nil
end

-- Dungeon guide warning when a listed quest needs a higher level.
function JustLevelUI.LevelWarningText(meta)
    if type(meta) == "table" and type(meta.levelWarning) == "string" and meta.levelWarning ~= "" then
        return meta.levelWarning
    end
    return nil
end

function JustLevelUI.LevelWarningHeight(meta)
    local text = JustLevelUI.LevelWarningText(meta)
    if not text then
        return 0
    end
    local lines = 1
    for _ in string.gmatch(text, "\n") do
        lines = lines + 1
    end
    return lines * (card.levelWarningLine or 14)
end

-- Crafting page rank bar. The frame art is taller than the 18px bar.
card.skillBannerHeight = 29
card.skillBannerGap = 4
card.levelWarningLine = 14
card.levelWarningGap = 4
card.skillBarHeight = 18
card.skillBarBackground = "Professions-skillbar-bg"
card.skillBarBorder = "Professions-skillbar-frame"
card.skillBarMask = "Professions-skillbar-mask"
card.skillBarFill = "Skillbar_Fill_Flipbook_DefaultBlue"
card.skillBarMaskWrap = "CLAMPTOBLACKADDITIVE"
card.skillBarFillLeft = 5
card.skillBarFillRight = 7
card.skillBarFillTop = -3
card.skillBarBorderHeight = 29
card.skillBarBorderInset = 2
card.skillBarFlipHeight = 34
-- Fallback when PowerBarColor is missing. Forever energy is PowerBarColor ENERGY.
card.skillBarRogueFill = { 1, 1, 0 }

-- How full the professions bar is. A missing skill stays empty.
function JustLevelUI.SkillBarRatio(rank, maxRank)
    rank = tonumber(rank) or 0
    maxRank = tonumber(maxRank) or 0
    if maxRank <= 0 then
        return 0
    end
    if rank < 0 then
        rank = 0
    end
    if rank > maxRank then
        rank = maxRank
    end
    return rank / maxRank
end

function card.skillAtlasInfo(name)
    if not (C_Texture and C_Texture.GetAtlasInfo and type(name) == "string" and name ~= "") then
        return nil
    end
    local ok, info = pcall(C_Texture.GetAtlasInfo, name)
    if ok and type(info) == "table" then
        return info
    end
    return nil
end

-- Profession kit names match the crafting bar, including FirstAid.
function JustLevelUI.SkillBarKit(name)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    return (name:gsub("%s+", ""))
end

-- Crafting bar fill for this profession. Missing kits use the default blue fill.
function JustLevelUI.SkillBarFillAtlas(kit)
    local key = JustLevelUI.SkillBarKit(kit)
    if key then
        local atlas = "Skillbar_Fill_Flipbook_" .. key
        if card.skillAtlasInfo(atlas) then
            return atlas
        end
    end
    return card.skillBarFill
end

function JustLevelUI.SkillBarFlareAtlas(kit)
    local key = JustLevelUI.SkillBarKit(kit)
    if not key then
        return nil
    end
    local atlas = "Skillbar_Flare_" .. key
    if card.skillAtlasInfo(atlas) then
        return atlas
    end
    return nil
end

-- The crafting bar reveals the fill by widening its mask to this width.
function JustLevelUI.SkillBarMaskWidth(width, rank, maxRank)
    width = tonumber(width) or 0
    if width < 0 then
        width = 0
    end
    return width * JustLevelUI.SkillBarRatio(rank, maxRank)
end

-- Lockpicking has no profession fill atlas. That guide uses the energy bar yellow.
-- The fill is a Fade Bottom bar: solid at the top, transparent at the bottom.
card.skillBarFadeFill = "Interface\\AddOns\\JustLevel\\JustLevelFadeBottom"

function JustLevelUI.SkillBarUsesFlatFill(meta)
    return type(meta) == "table" and meta.guide == "lockpicking"
end

function JustLevelUI.SkillBarFadeTexture()
    return card.skillBarFadeFill
end

-- Tint the Fade Bottom texture with the Lockpicking fill color.
function JustLevelUI.SkillBarApplyFadeFill(tex, r, g, b)
    if not tex then
        return
    end
    if tex.SetTexture then
        tex:SetTexture(card.skillBarFadeFill)
        if tex.SetTexCoord then
            tex:SetTexCoord(0, 1, 0, 1)
        end
        if tex.SetVertexColor then
            tex:SetVertexColor(r, g, b, 1)
        end
        return
    end
    JustLevelUI.FillSwatch(tex, r, g, b, 1)
end

function JustLevelUI.SkillBarFlatFillColor()
    local color = PowerBarColor and PowerBarColor.ENERGY
    if type(color) ~= "table" and GetPowerBarColor then
        local ok, fetched = pcall(GetPowerBarColor, "ENERGY")
        if ok then
            color = fetched
        end
    end
    if type(color) == "table" and type(color.r) == "number" and type(color.g) == "number" and type(color.b) == "number" then
        return color.r, color.g, color.b
    end
    local fallback = card.skillBarRogueFill
    return fallback[1], fallback[2], fallback[3]
end

-- Same wrap as ProfessionsRankBar.xml. Clamp would stretch the mask edge and
-- keep the fill visible after the current-skill marker.
function card.setSkillBarMask(mask)
    if not (mask and mask.SetAtlas) then
        return
    end
    mask:SetAtlas(card.skillBarMask, true, nil, true, card.skillBarMaskWrap, card.skillBarMaskWrap)
    if mask.SetHorizTile then
        mask:SetHorizTile(false)
    end
    if mask.SetVertTile then
        mask:SetVertTile(false)
    end
end

-- The fill atlas is a flipbook. Show the first frame until the bar animation runs.
function card.showSkillFill(tex, atlas)
    if not tex then
        return 1
    end
    atlas = atlas or card.skillBarFill
    if tex.SetAtlas then
        tex:SetAtlas(atlas, false)
    end
    local info = card.skillAtlasInfo(atlas)
    if not info or type(info.leftTexCoord) ~= "number" or not tex.SetTexCoord then
        return 1
    end
    local cols, rows = 2, 1
    if type(info.height) == "number" and info.height >= card.skillBarFlipHeight then
        rows = math.floor((info.height / card.skillBarFlipHeight) + 0.5)
        if rows < 1 then
            rows = 1
        end
    end
    local left, right = info.leftTexCoord, info.rightTexCoord
    local top, bottom = info.topTexCoord, info.bottomTexCoord
    tex:SetTexCoord(left, left + (right - left) / cols, top, top + (bottom - top) / rows)
    return rows
end

function card.playSkillFill(banner, rows)
    if not banner or not banner.fill or not banner.CreateAnimationGroup then
        return
    end
    if not banner.barAnimation then
        local group = banner:CreateAnimationGroup()
        if not group or not group.CreateAnimation then
            return
        end
        local flip = group:CreateAnimation("FlipBook")
        if not flip then
            return
        end
        if flip.SetTarget then
            flip:SetTarget(banner.fill)
        end
        if flip.SetDuration then
            flip:SetDuration(2)
        end
        if flip.SetOrder then
            flip:SetOrder(1)
        end
        if flip.SetFlipBookColumns then
            flip:SetFlipBookColumns(2)
        end
        if flip.SetFlipBookFrameWidth then
            flip:SetFlipBookFrameWidth(0)
        end
        if flip.SetFlipBookFrameHeight then
            flip:SetFlipBookFrameHeight(0)
        end
        if group.SetLooping then
            group:SetLooping("NONE")
        end
        banner.barAnimation = group
        banner.barFlip = flip
    end
    rows = tonumber(rows) or 1
    if rows < 1 then
        rows = 1
    end
    if banner.barFlip and banner.barFlip.SetFlipBookRows then
        banner.barFlip:SetFlipBookRows(rows)
    end
    if banner.barFlip and banner.barFlip.SetFlipBookFrames then
        banner.barFlip:SetFlipBookFrames(rows * 2)
    end
    if banner.barAnimation.Restart then
        banner.barAnimation:Restart()
    elseif banner.barAnimation.Play then
        banner.barAnimation:Play()
    end
end

-- Quest list top. A level warning, a skill banner, then a step bar sit where the list used to start.
function JustLevelUI.GuideListTop(meta)
    local top = (JustLevelUI.FestiveQuestTop and JustLevelUI.FestiveQuestTop()) or -32
    local warningHeight = JustLevelUI.LevelWarningHeight(meta)
    if warningHeight > 0 then
        top = top - (warningHeight + (card.levelWarningGap or 4))
    end
    if JustLevelUI.SkillBannerText(meta) then
        top = top - (card.skillBannerHeight + card.skillBannerGap)
    end
    if JustLevelUI.GuideShowsStepBar(meta) then
        top = top - (card.stepBarHeight + card.stepBarGap)
    end
    return top
end

function JustLevelUI.GuideShowsStepBar(meta)
    local id = meta
    if type(meta) == "table" then
        id = meta.guide
    end
    return JustLevelGuides and JustLevelGuides.ShowsStepBar and JustLevelGuides.ShowsStepBar(id) and true or false
end

-- Same fill as the experience bar: purple normally, blue while rested.
card.stepBarHeight = 16
card.stepBarGap = 4
card.stepBarLabelGap = 8
card.stepBarPurple = { 0.58, 0.0, 0.55 }
card.stepBarRested = { 0.0, 0.39, 0.88 }
card.stepBarTexture = "Interface\\TargetingFrame\\UI-StatusBar"

function JustLevelUI.StepBarColor()
    local state = GetRestState and GetRestState()
    if state == 1 then
        local rested = card.stepBarRested
        return rested[1], rested[2], rested[3]
    end
    local purple = card.stepBarPurple
    return purple[1], purple[2], purple[3]
end

function JustLevelUI.StepBarRatio(done, total)
    done = tonumber(done) or 0
    total = tonumber(total) or 0
    if total <= 0 then
        return 0
    end
    if done < 0 then
        done = 0
    end
    if done > total then
        done = total
    end
    return done / total
end

function JustLevelUI.StepBarPercent(done, total)
    local ratio = JustLevelUI.StepBarRatio(done, total)
    local pct = math.floor(ratio * 100 + 0.5)
    if pct > 100 then
        pct = 100
    end
    return pct
end

function JustLevelUI.StepProgressText(done, total)
    done = math.floor(tonumber(done) or 0)
    total = math.floor(tonumber(total) or 0)
    if done < 0 then
        done = 0
    end
    if total < 0 then
        total = 0
    end
    if done > total then
        done = total
    end
    return "Step Progress: " .. tostring(done) .. "/" .. tostring(total)
end

-- Forever XP needed to leave this level. Current level still uses UnitXPMax.
card.xpToNext = {
    [1] = 400, [2] = 900, [3] = 1400, [4] = 2100, [5] = 2800,
    [6] = 3600, [7] = 4500, [8] = 5400, [9] = 6500, [10] = 7600,
    [11] = 8800, [12] = 10100, [13] = 11400, [14] = 12900, [15] = 14400,
    [16] = 16000, [17] = 17700, [18] = 19400, [19] = 21300, [20] = 23200,
    [21] = 25200, [22] = 27300, [23] = 29400, [24] = 31700, [25] = 34000,
    [26] = 36400, [27] = 38900, [28] = 41400, [29] = 44300, [30] = 47400,
    [31] = 50800, [32] = 54500, [33] = 58600, [34] = 62800, [35] = 67100,
    [36] = 71600, [37] = 76100, [38] = 80800, [39] = 85700, [40] = 90700,
    [41] = 95800, [42] = 101000, [43] = 106300, [44] = 111800, [45] = 117500,
    [46] = 123200, [47] = 129100, [48] = 135100, [49] = 141200, [50] = 147500,
    [51] = 153900, [52] = 160400, [53] = 167100, [54] = 173900, [55] = 180800,
    [56] = 187900, [57] = 195000, [58] = 202300, [59] = 209800,
}
card.turnInShade = { 0.95, 0.78, 0.28, 0.42 }
card.turnInOverflow = { 0.98, 0.90, 0.55, 0.55 }

function JustLevelUI.XpToNext(level)
    level = math.floor(tonumber(level) or 0)
    return card.xpToNext[level]
end

-- Projected turn-in XP on the current bar, plus overflow onto later levels.
-- levelsGained is how many level-ups those turn-ins would cover.
function JustLevelUI.TurnInShadeLayout(currXP, maxXP, projected, level)
    currXP = tonumber(currXP) or 0
    maxXP = tonumber(maxXP) or 0
    projected = tonumber(projected) or 0
    level = math.floor(tonumber(level) or 0)
    if currXP < 0 then
        currXP = 0
    end
    if projected < 0 then
        projected = 0
    end
    if maxXP <= 0 or projected <= 0 or level < 1 then
        return nil
    end
    if currXP > maxXP then
        currXP = maxXP
    end
    local room = maxXP - currXP
    local layout = {
        fillFrom = currXP / maxXP,
        fillTo = currXP / maxXP,
        overflow = false,
        overflowFrom = 0,
        overflowTo = 0,
        overflowLevel = level + 1,
        levelsGained = 0,
        projected = projected,
        leftover = 0,
    }
    if projected <= room then
        layout.fillTo = (currXP + projected) / maxXP
        return layout
    end
    layout.fillTo = 1
    layout.overflow = true
    local remain = projected - room
    local at = level
    while remain > 0 and at < 60 do
        at = at + 1
        local need = JustLevelUI.XpToNext(at)
        if at == level + 1 and type(need) ~= "number" then
            need = maxXP
        end
        if type(need) ~= "number" or need <= 0 then
            layout.overflowTo = 1
            layout.leftover = remain
            layout.levelsGained = at - level
            layout.overflowLevel = at
            return layout
        end
        if remain < need then
            layout.overflowTo = remain / need
            layout.leftover = remain
            layout.levelsGained = at - level
            layout.overflowLevel = at
            return layout
        end
        remain = remain - need
        layout.levelsGained = at - level
        layout.overflowLevel = at
        layout.overflowTo = 1
        layout.leftover = 0
    end
    if remain > 0 then
        layout.overflowTo = 1
        layout.leftover = remain
    end
    return layout
end

function JustLevelUI.TurnInShadeLabel(layout)
    if type(layout) ~= "table" or not layout.overflow then
        return nil
    end
    local level = math.floor(tonumber(layout.overflowLevel) or 0)
    local frac = tonumber(layout.overflowTo) or 0
    local leftover = tonumber(layout.leftover) or 0
    -- A finished level with nothing left means the character is at the
    -- start of the following level.
    if frac >= 1 and leftover <= 0 then
        level = level + 1
        frac = 0
    end
    if level < 1 then
        return nil
    end
    if frac < 0 then
        frac = 0
    end
    if frac > 1 then
        frac = 1
    end
    local pct = math.floor(frac * 100 + 0.5)
    return "+" .. tostring(pct) .. "% of level " .. tostring(level)
end

function card.hideTurnInShade()
    local shade = card.xpShade
    if not shade then
        return
    end
    if shade.fill then
        shade.fill:Hide()
    end
    if shade.overflow then
        shade.overflow:Hide()
    end
    if shade.label then
        shade.label:Hide()
    end
end

function card.ensureTurnInShade(bar)
    if not bar or not bar.StatusBar or not CreateFrame then
        return nil
    end
    local shade = card.xpShade
    if shade and shade.bar == bar and shade.fill then
        return shade
    end
    shade = shade or {}
    card.xpShade = shade
    shade.bar = bar
    local parent = bar.StatusBar
    if not shade.fill then
        shade.fill = parent:CreateTexture(nil, "ARTWORK", nil, 2)
        shade.fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    else
        shade.fill:SetParent(parent)
    end
    if not shade.overflow then
        shade.overflow = parent:CreateTexture(nil, "ARTWORK", nil, 3)
        shade.overflow:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    else
        shade.overflow:SetParent(parent)
    end
    if not shade.label then
        shade.label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        shade.label:SetPoint("LEFT", parent, "RIGHT", 4, 0)
    else
        shade.label:SetParent(parent)
        shade.label:ClearAllPoints()
        shade.label:SetPoint("LEFT", parent, "RIGHT", 4, 0)
    end
    local fill = card.turnInShade
    local over = card.turnInOverflow
    shade.fill:SetVertexColor(fill[1], fill[2], fill[3], fill[4])
    shade.overflow:SetVertexColor(over[1], over[2], over[3], over[4])
    if shade.label.SetTextColor then
        shade.label:SetTextColor(over[1], over[2], over[3])
    end
    if not shade.sized and parent.HookScript then
        parent:HookScript("OnSizeChanged", function()
            if JustLevelUI.RefreshTurnInShade then
                JustLevelUI.RefreshTurnInShade()
            end
        end)
        shade.sized = true
    end
    return shade
end

function JustLevelUI.BlizzardExpBar()
    local manager = StatusTrackingBarManager
    if type(manager) ~= "table" or type(manager.barContainers) ~= "table" then
        return nil
    end
    for i = 1, #manager.barContainers do
        local container = manager.barContainers[i]
        local shownBar = container and container.GetShownBar and container:GetShownBar()
        if shownBar and shownBar.isExpBar and shownBar.StatusBar then
            if not shownBar.IsShown or shownBar:IsShown() then
                return shownBar
            end
        end
    end
    return nil
end

function JustLevelUI.RefreshTurnInShade()
    card.InstallTurnInShade()
    local guideId = JustLevelUI.CurrentGuideId and JustLevelUI.CurrentGuideId()
    if not (JustLevelGuides and JustLevelGuides.ShowsTurnInShade and JustLevelGuides.ShowsTurnInShade(guideId)) then
        card.hideTurnInShade()
        return false
    end
    local bar = JustLevelUI.BlizzardExpBar()
    if not bar then
        card.hideTurnInShade()
        return false
    end
    local currXP = UnitXP and UnitXP("player") or 0
    local maxXP = UnitXPMax and UnitXPMax("player") or 0
    local level = UnitLevel and UnitLevel("player") or 0
    local maxLevel = GetMaxPlayerLevel and GetMaxPlayerLevel() or 60
    if type(level) ~= "number" or level >= maxLevel or type(maxXP) ~= "number" or maxXP <= 0 then
        card.hideTurnInShade()
        return false
    end
    local steps = JustLevel and JustLevel.steps
    local skip = JustLevel and JustLevel.skip
    local projected = 0
    if JustLevelData and JustLevelData.GuideTurnInXP then
        projected = JustLevelData.GuideTurnInXP(guideId, steps, skip) or 0
    end
    local layout = JustLevelUI.TurnInShadeLayout(currXP, maxXP, projected, level)
    if not layout then
        card.hideTurnInShade()
        return false
    end
    local shade = card.ensureTurnInShade(bar)
    if not shade then
        return false
    end
    local parent = bar.StatusBar
    local width = parent.GetWidth and parent:GetWidth() or 0
    local height = parent.GetHeight and parent:GetHeight() or 0
    if width < 1 then
        width = 1
    end
    if height < 1 then
        height = 1
    end
    local fillWidth = (layout.fillTo - layout.fillFrom) * width
    if fillWidth < 1 and layout.fillTo > layout.fillFrom then
        fillWidth = 1
    end
    shade.fill:ClearAllPoints()
    shade.fill:SetPoint("TOPLEFT", parent, "TOPLEFT", layout.fillFrom * width, 0)
    shade.fill:SetSize(fillWidth, height)
    shade.fill:Show()
    -- Added XP sits after the current fill. A level-up shades through the
    -- end of this bar. The label sits to the right of the bar, clear of
    -- the action bars above it.
    shade.overflow:Hide()
    local label = JustLevelUI.TurnInShadeLabel(layout)
    if label then
        shade.label:ClearAllPoints()
        shade.label:SetPoint("LEFT", parent, "RIGHT", 4, 0)
        shade.label:SetText(label)
        shade.label:Show()
    else
        shade.label:Hide()
    end
    return true
end

function card.InstallTurnInShade()
    if card.xpShadeWatch or not CreateFrame then
        return
    end
    local watch = CreateFrame("Frame")
    card.xpShadeWatch = watch
    watch:RegisterEvent("PLAYER_XP_UPDATE")
    watch:RegisterEvent("PLAYER_LEVEL_UP")
    watch:RegisterEvent("PLAYER_ENTERING_WORLD")
    watch:RegisterEvent("QUEST_ACCEPTED")
    watch:RegisterEvent("QUEST_TURNED_IN")
    watch:RegisterEvent("QUEST_REMOVED")
    watch:RegisterEvent("QUEST_LOG_UPDATE")
    watch:SetScript("OnEvent", function()
        if JustLevelUI.RefreshTurnInShade then
            JustLevelUI.RefreshTurnInShade()
        end
    end)
end

function JustLevelUI.SyncGuideStepProgress(steps, meta)
    if type(meta) ~= "table" or not JustLevelUI.GuideShowsStepBar(meta) then
        return meta
    end
    if not JustLevelData then
        return meta
    end
    if JustLevelData.StampGuideProgress then
        meta = JustLevelData.StampGuideProgress(steps, meta)
    end
    if JustLevel.ScheduleDungeonProgressFill then
        JustLevel.ScheduleDungeonProgressFill()
    end
    return meta
end

function card.paintSkillBanner()
    local banner = card.skillBanner
    if not banner then
        return
    end
    local text = JustLevelUI.SkillBannerText(shownMeta)
    if not text or not pane then
        banner:Hide()
        return
    end
    local top = (JustLevelUI.FestiveQuestTop and JustLevelUI.FestiveQuestTop()) or -32
    banner:ClearAllPoints()
    banner:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, top)
    banner:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -26, top)
    banner:SetHeight(card.skillBannerHeight)
    local width = banner:GetWidth() or 0
    if width < 8 then
        width = 8
    end
    if banner.background then
        banner.background:SetWidth(width)
        banner.background:SetHeight(card.skillBarHeight)
        if banner.background.SetAtlas then
            banner.background:SetAtlas(card.skillBarBackground, false)
        end
    end
    if banner.border then
        local borderWidth = width - card.skillBarBorderInset
        if borderWidth < 1 then
            borderWidth = 1
        end
        banner.border:SetWidth(borderWidth)
        banner.border:SetHeight(card.skillBarBorderHeight)
        if banner.border.SetAtlas then
            banner.border:SetAtlas(card.skillBarBorder, false)
        end
    end
    local flatFill = JustLevelUI.SkillBarUsesFlatFill(shownMeta)
    local fillAtlas = JustLevelUI.SkillBarFillAtlas(shownMeta.skillKit)
    local rows = 1
    if flatFill then
        fillAtlas = nil
    elseif card.showSkillFill then
        rows = card.showSkillFill(banner.fill, fillAtlas) or 1
    end
    local fillWidth = width - card.skillBarFillLeft - card.skillBarFillRight
    if fillWidth < 1 then
        fillWidth = 1
    end
    local ratio = JustLevelUI.SkillBarRatio(shownMeta.skillRank, shownMeta.skillMax)
    local maskWidth = JustLevelUI.SkillBarMaskWidth(width, shownMeta.skillRank, shownMeta.skillMax)
    if banner.fill then
        banner.fill:ClearAllPoints()
        banner.fill:SetPoint("TOPLEFT", banner, "TOPLEFT", card.skillBarFillLeft, card.skillBarFillTop)
        banner.fill:SetSize(fillWidth, card.skillBarHeight)
        if flatFill then
            local r, g, b = JustLevelUI.SkillBarFlatFillColor()
            JustLevelUI.SkillBarApplyFadeFill(banner.fill, r, g, b)
        elseif banner.fill.SetVertexColor then
            banner.fill:SetVertexColor(1, 1, 1, 1)
        end
        if ratio <= 0 then
            banner.fill:Hide()
        else
            banner.fill:Show()
        end
    end
    if banner.mask then
        card.setSkillBarMask(banner.mask)
        -- A zero-width mask can drop the texture. Keep a sliver and hide the fill instead.
        if maskWidth < 1 then
            banner.mask:SetWidth(1)
        else
            banner.mask:SetWidth(maskWidth)
        end
        banner.mask:Show()
    elseif banner.fill and ratio > 0 then
        -- No mask on this client. Crop the fill the same way a plain bar would.
        banner.fill:SetWidth(fillWidth * ratio)
    end
    local flareAtlas = (not flatFill) and JustLevelUI.SkillBarFlareAtlas(shownMeta.skillKit) or nil
    if banner.flare then
        if flareAtlas and banner.mask and ratio > 0 and ratio < 1 then
            if banner.flare.SetAtlas then
                banner.flare:SetAtlas(flareAtlas, false)
            end
            banner.flare:SetSize(53, 16)
            banner.flare:ClearAllPoints()
            banner.flare:SetPoint("RIGHT", banner.mask, "RIGHT", 0, 0)
            banner.flare:SetAlpha(1)
            banner.flare:Show()
        else
            banner.flare:Hide()
        end
    end
    if banner.skillFillAtlas ~= fillAtlas or banner.skillRatio ~= ratio then
        banner.skillFillAtlas = fillAtlas
        banner.skillRatio = ratio
        if not flatFill and ratio > 0 and card.playSkillFill then
            card.playSkillFill(banner, rows)
        end
    end
    if banner.text then
        banner.text:SetText(text)
    end
    if questScroll and banner.SetFrameLevel and questScroll.GetFrameLevel then
        banner:SetFrameLevel((questScroll:GetFrameLevel() or 0) + 1)
    end
    banner:Show()
end

function card.paintLevelWarning()
    local banner = card.levelWarning
    if not banner then
        return
    end
    local text = JustLevelUI.LevelWarningText(shownMeta)
    if not text or not pane then
        banner:Hide()
        return
    end
    local top = (JustLevelUI.FestiveQuestTop and JustLevelUI.FestiveQuestTop()) or -32
    local height = JustLevelUI.LevelWarningHeight(shownMeta)
    banner:ClearAllPoints()
    banner:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, top)
    banner:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -26, top)
    banner:SetHeight(height)
    if banner.text then
        banner.text:SetText(text)
    end
    banner:Show()
end

function card.paintStepBar()
    local bar = card.stepBar
    if not bar then
        return
    end
    if not JustLevelUI.GuideShowsStepBar(shownMeta) or not pane then
        bar:Hide()
        return
    end
    local top = (JustLevelUI.FestiveQuestTop and JustLevelUI.FestiveQuestTop()) or -32
    local warningHeight = JustLevelUI.LevelWarningHeight(shownMeta)
    if warningHeight > 0 then
        top = top - (warningHeight + card.levelWarningGap)
    end
    if JustLevelUI.SkillBannerText(shownMeta) then
        top = top - (card.skillBannerHeight + card.skillBannerGap)
    end
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, top)
    bar:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -26, top)
    bar:SetHeight(card.stepBarHeight)
    local done = tonumber(shownMeta.stepDone) or 0
    local total = tonumber(shownMeta.stepTotal) or 0
    if bar.label then
        bar.label:SetText(JustLevelUI.StepProgressText(done, total))
    end
    local labelWidth = 0
    if bar.label and bar.label.GetStringWidth then
        labelWidth = bar.label:GetStringWidth() or 0
    end
    if labelWidth < 1 then
        labelWidth = 118
    end
    local width = (bar:GetWidth() or 0) - labelWidth - card.stepBarLabelGap
    if width < 8 then
        width = 8
    end
    if bar.track then
        bar.track:ClearAllPoints()
        bar.track:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
        bar.track:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
        bar.track:SetWidth(width)
    end
    local ratio = JustLevelUI.StepBarRatio(done, total)
    if bar.fill then
        local fillWidth = width * ratio
        if fillWidth < 1 then
            bar.fill:Hide()
        else
            bar.fill:Show()
            bar.fill:SetWidth(fillWidth)
            local r, g, b = JustLevelUI.StepBarColor()
            if bar.fill.SetVertexColor then
                bar.fill:SetVertexColor(r, g, b, 1)
            end
        end
    end
    if bar.percent then
        bar.percent:SetText(tostring(JustLevelUI.StepBarPercent(done, total)) .. "%")
        if bar.hover then
            bar.percent:Show()
        else
            bar.percent:Hide()
        end
    end
    if questScroll and bar.SetFrameLevel and questScroll.GetFrameLevel then
        bar:SetFrameLevel((questScroll:GetFrameLevel() or 0) + 1)
    end
    bar:Show()
end

-- Scalloped wire Y offset matching the mockup Q-curve (high at posts, low mid-bay).
function JustLevelUI.FestiveGarlandHang(frac)
    return 1 + 6 * (0.5 - 0.5 * math.cos(frac * math.pi * 8))
end

function JustLevelUI.FestiveLayoutLights()
    local festive = card.festive
    local lightBar = festive.lightBar
    if not lightBar then
        return
    end
    local width = lightBar:GetWidth() or 240
    if width < 40 then
        width = 240
    end
    local shakeX = festive.shakeX or 0
    local shakeY = festive.shakeY or 0
    if shakeX > 7 then
        shakeX = 7
    elseif shakeX < -7 then
        shakeX = -7
    end
    if shakeY > 5 then
        shakeY = 5
    elseif shakeY < -5 then
        shakeY = -5
    end
    local pad = 8
    local span = width - pad * 2
    local garlandCount = festive.garlandCount
    for i = 1, garlandCount do
        local segment = festive.garland[i]
        local dash = festive.garland[i + garlandCount]
        if segment then
            local frac = (i - 0.5) / garlandCount
            local x = pad + frac * span + shakeX * 0.25
            local hang = JustLevelUI.FestiveGarlandHang(frac) + shakeY * 0.2
            segment:ClearAllPoints()
            segment:SetPoint("TOPLEFT", lightBar, "TOPLEFT", x - 4, -hang)
            if dash then
                dash:ClearAllPoints()
                dash:SetPoint("CENTER", segment, "CENTER", 0, 1)
            end
        end
    end
    local count = festive.lightCount
    for i = 1, count do
        local light = festive.lights[i]
        if light and light.tex then
            local sway = math.sin(light.phase) * 0.55 + 0.45
            local x = pad + light.frac * span + shakeX * sway
            local hang = JustLevelUI.FestiveGarlandHang(light.frac) + shakeY * sway
            if light.socket then
                light.socket:ClearAllPoints()
                light.socket:SetPoint("TOP", lightBar, "TOPLEFT", x, -hang)
            end
            if light.stem then
                light.stem:ClearAllPoints()
                light.stem:SetPoint("TOP", light.socket or lightBar, "BOTTOM", 0, 1)
            end
            light.tex:ClearAllPoints()
            light.tex:SetPoint("TOP", light.stem or light.socket or lightBar, "BOTTOM", 0, 1)
            if light.shine then
                light.shine:ClearAllPoints()
                light.shine:SetPoint("TOPLEFT", light.tex, "TOPLEFT", 1, -1)
            end
            if light.glow then
                light.glow:ClearAllPoints()
                light.glow:SetPoint("CENTER", light.tex, "CENTER", 0, -0.5)
            end
        end
    end
end

function JustLevelUI.FestiveResetFlake(flake, width, height, fromTop)
    if width < 40 then
        width = 240
    end
    if height < 40 then
        height = 180
    end
    flake.x = (flake.x * 1.7 + flake.phase * 13) % (width - 4)
    if fromTop then
        flake.y = -flake.size
    else
        flake.y = (flake.y * 1.3 + flake.phase * 29) % height
    end
end

function JustLevelUI.FestiveSampleShake(delta)
    local festive = card.festive
    if not pane or not pane.GetLeft or not pane.GetBottom then
        return false
    end
    local left = pane:GetLeft()
    local bottom = pane:GetBottom()
    if type(left) ~= "number" or type(bottom) ~= "number" then
        return false
    end
    local moved = false
    if type(festive.lastLeft) == "number" and type(festive.lastBottom) == "number" then
        local dx = left - festive.lastLeft
        local dy = bottom - festive.lastBottom
        if dx ~= 0 or dy ~= 0 then
            festive.shakeX = (festive.shakeX or 0) * 0.45 + dx * 0.9
            festive.shakeY = (festive.shakeY or 0) * 0.45 + dy * 0.9
            moved = true
        end
    end
    festive.lastLeft = left
    festive.lastBottom = bottom
    local decay = 1 - math.min(1, (delta or 0) * 7)
    festive.shakeX = (festive.shakeX or 0) * decay
    festive.shakeY = (festive.shakeY or 0) * decay
    if math.abs(festive.shakeX) < 0.04 then
        festive.shakeX = 0
    end
    if math.abs(festive.shakeY) < 0.04 then
        festive.shakeY = 0
    end
    return moved or festive.shakeX ~= 0 or festive.shakeY ~= 0
end

function JustLevelUI.TickFestive(_, delta)
    local festive = card.festive
    if not festive.mode or not festive.host or not festive.host:IsShown() then
        return
    end
    if not pane or (pane.IsShown and not pane:IsShown()) then
        return
    end
    delta = delta or 0
    if delta < 0 then
        delta = 0
    elseif delta > 0.1 then
        -- A hitch should not teleport flakes across the pane.
        delta = 0.1
    end
    festive.clock = festive.clock + delta
    local clock = festive.clock
    if type(GetTime) == "function" then
        clock = GetTime()
    end

    local decor = JustLevelUI.FestiveHasDecor(festive.mode)
    if decor then
        if JustLevelUI.FestiveSampleShake(delta) then
            JustLevelUI.FestiveLayoutLights()
        end

        local santa = festive.santa
        if santa and santa:IsShown() and festive.host then
            -- Slow rightward loop across the strip under the tabs, with a gentle bob.
            local bob = math.sin(clock * 2.4) * 2
            local santaW = santa:GetWidth() or 78
            local trackW = festive.host:GetWidth() or 240
            local speed = festive.santaLoopSpeed or 22
            if type(festive.santaLoopX) ~= "number" then
                festive.santaLoopX = -santaW
            end
            festive.santaLoopX = festive.santaLoopX + speed * delta
            if festive.santaLoopX > trackW then
                festive.santaLoopX = -santaW
            end
            santa:ClearAllPoints()
            santa:SetPoint("TOPLEFT", festive.host, "TOPLEFT", festive.santaLoopX, festive.santaTop + bob)
            if santa.deer then
                local hop = math.sin(clock * 8.4) * 1.5
                santa.deer:ClearAllPoints()
                santa.deer:SetPoint("BOTTOMLEFT", santa, "BOTTOMLEFT", santa.deer.baseX, santa.deer.baseY + hop)
            end
            if santa.rudolph then
                local hop = math.sin(clock * 8.4 + 0.35 * math.pi) * 1.5
                santa.rudolph:ClearAllPoints()
                santa.rudolph:SetPoint("BOTTOMLEFT", santa, "BOTTOMLEFT", santa.rudolph.baseX, santa.rudolph.baseY + hop)
                if santa.rudolph.noseGlow then
                    local noseWave = 0.55 + 0.45 * math.sin(clock * 3.2)
                    JustLevelUI.FillSwatch(santa.rudolph.noseGlow, 1, 0.25, 0.15, 0.25 + 0.35 * noseWave)
                end
            end
            if santa.dust then
                for i = 1, #santa.dust do
                    local spark = santa.dust[i]
                    if spark then
                        local dustWave = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(clock * 4.5 + i))
                        JustLevelUI.FillSwatch(spark, 1, 0.85, 0.35, dustWave)
                    end
                end
            end
            if santa.dustTrail then
                local trail = 0.25 + 0.35 * (0.5 + 0.5 * math.sin(clock * 3.1))
                JustLevelUI.FillSwatch(santa.dustTrail, 0.95, 0.78, 0.28, trail)
            end
        end

        for i = 1, festive.lightCount do
            local light = festive.lights[i]
            if light and light.tex then
                local wave = 0.5 + 0.5 * math.sin(clock * light.speed + light.phase)
                local alpha = 0.38 + 0.55 * wave
                JustLevelUI.FillSwatch(light.tex, light.r, light.g, light.b, alpha)
                if light.glow then
                    JustLevelUI.FillSwatch(light.glow, light.r, light.g, light.b, 0.12 + 0.32 * wave)
                end
                if light.shine then
                    JustLevelUI.FillSwatch(light.shine, 1, 1, 1, 0.2 + 0.4 * wave)
                end
            end
        end
    end

    if not JustLevelUI.FestiveHasSnow(festive.mode) or not festive.snow or not festive.snow:IsShown() then
        return
    end
    local width = festive.snow:GetWidth() or 240
    local height = festive.snow:GetHeight() or 180
    for i = 1, festive.flakeCount do
        local flake = festive.flakes[i]
        if flake and flake.tex then
            flake.y = flake.y + flake.speed * delta
            flake.x = flake.x + math.sin(clock * 0.9 + flake.phase) * flake.drift * delta
            if flake.y > height + flake.size then
                JustLevelUI.FestiveResetFlake(flake, width, height, true)
            elseif flake.x < -4 then
                flake.x = width - 4
            elseif flake.x > width then
                flake.x = -2
            end
            flake.tex:ClearAllPoints()
            flake.tex:SetPoint("TOPLEFT", festive.snow, "TOPLEFT", flake.x, -flake.y)
        end
    end
end

function JustLevelUI.SyncFestiveTheme()
    local mode = JustLevelUI.FestiveMode(themeKey())
    local festive = card.festive
    local previous = festive.mode
    if not mode then
        festive.mode = nil
        festive.shakeX = 0
        festive.shakeY = 0
        festive.lastLeft = nil
        festive.lastBottom = nil
        if festive.host then
            festive.host:Hide()
            festive.host:SetScript("OnUpdate", nil)
        end
        if festive.snow then
            festive.snow:Hide()
        end
        JustLevelUI.FestiveLayoutHeader()
        if JustLevelUI.Relayout then
            JustLevelUI.Relayout()
        end
        return
    end
    if type(CreateFrame) ~= "function" or not pane then
        festive.mode = mode
        return
    end
    local host = JustLevelUI.FestiveEnsureHost()
    if not host then
        festive.mode = mode
        return
    end
    festive.mode = mode
    local layers = JustLevelUI.FestiveLayerLevels(pane:GetFrameLevel() or 0)
    host:SetFrameLevel(layers.host)
    if festive.snow then
        festive.snow:SetFrameLevel(layers.snow)
    end
    if festive.lightBar then
        festive.lightBar:SetFrameLevel(layers.lights)
    end
    if festive.santa then
        festive.santa:SetFrameLevel(layers.santa)
    end
    if festive.giftBar then
        festive.giftBar:SetFrameLevel(layers.gifts)
    end
    if questScroll and questScroll.SetFrameLevel then
        questScroll:SetFrameLevel(layers.scroll)
    end
    host:Show()
    JustLevelUI.FestiveLayoutHeader()
    if JustLevelUI.FestiveHasSnow(mode) and festive.snow then
        if not JustLevelUI.FestiveHasSnow(previous) then
            local width = festive.snow:GetWidth() or 240
            local height = festive.snow:GetHeight() or 180
            for i = 1, festive.flakeCount do
                local flake = festive.flakes[i]
                if flake then
                    JustLevelUI.FestiveResetFlake(flake, width, height, false)
                    if flake.tex then
                        flake.tex:ClearAllPoints()
                        flake.tex:SetPoint("TOPLEFT", festive.snow, "TOPLEFT", flake.x, -flake.y)
                        flake.tex:Show()
                    end
                end
            end
        end
        festive.snow:Show()
    elseif festive.snow then
        festive.snow:Hide()
    end
    host:SetScript("OnUpdate", JustLevelUI.TickFestive)
    if previous ~= mode and JustLevelUI.Relayout then
        JustLevelUI.Relayout()
    end
end

-- Quest-log task name. When showLevel is on and the step has a level, append
-- " (N)". An elite keeps the same level and adds a plus: " (19)+".
function JustLevelUI.QuestTitle(title, questLevel, showLevel, elite)
    title = title or "Quest"
    if not showLevel then
        return title
    end
    local level = tonumber(questLevel)
    if not level then
        return title
    end
    if level < 0 then
        elite = true
        level = -level
    end
    local mark = " (" .. tostring(math.floor(level)) .. ")"
    if elite then
        mark = mark .. "+"
    end
    return title .. mark
end

-- The word "to" is the hinge between the two offsets. The options bar anchors
-- that word on the yellow 0 line, and the numbers hang off either side.
function JustLevelUI.LevelRangeParts(below, above)
    below = JustLevelFilter.ClampLevelOffset(below)
    above = JustLevelFilter.ClampLevelOffset(above)
    return "-" .. below, "to", "+" .. above, "levels"
end

function JustLevelUI.LevelRangePlain(below, above)
    local low, mid, high, word = JustLevelUI.LevelRangeParts(below, above)
    return string.format("%s %s %s %s", low, mid, high, word)
end

function JustLevelUI.LevelRangeColored(below, above)
    local low, mid, high, word = JustLevelUI.LevelRangeParts(below, above)
    return string.format("|cff3dcc6c%s|r |cffb4b4b4%s|r |cffff8a26%s|r |cffb4b4b4%s|r", low, mid, high, word)
end

-- Quest levels the window covers. The low end stays at 1.
function JustLevelUI.AbsoluteLevelText(playerLevel, below, above)
    playerLevel = math.floor(tonumber(playerLevel) or 1)
    if playerLevel < 1 then
        playerLevel = 1
    end
    below = JustLevelFilter.ClampLevelOffset(below)
    above = JustLevelFilter.ClampLevelOffset(above)
    local low = playerLevel - below
    if low < 1 then
        low = 1
    end
    local high = playerLevel + above
    return string.format("(Levels %d - %d)", low, high)
end

function JustLevelUI.LevelLegend(playerLevel)
    playerLevel = math.floor(tonumber(playerLevel) or 1)
    if playerLevel < 1 then
        playerLevel = 1
    end
    return "Your level (" .. playerLevel .. ")"
end

function JustLevelUI.LevelTicks(span)
    span = tonumber(span) or JustLevelFilter.LEVEL_SPAN
    local half = math.floor(span / 2)
    return { -span, -half, 0, half, span }
end

function JustLevelUI.LevelTickLabel(offset)
    offset = math.floor(tonumber(offset) or 0)
    if offset == 0 then
        return "0"
    end
    if offset > 0 then
        return "+" .. offset
    end
    return tostring(offset)
end

function JustLevelUI.LevelTrackFraction(offset, span)
    span = tonumber(span) or JustLevelFilter.LEVEL_SPAN
    if span < 1 then
        span = 1
    end
    offset = tonumber(offset) or 0
    if offset < -span then
        offset = -span
    elseif offset > span then
        offset = span
    end
    return (offset + span) / (span * 2)
end

function JustLevelUI.OffsetFromFraction(fraction, span)
    span = tonumber(span) or JustLevelFilter.LEVEL_SPAN
    if span < 1 then
        span = 1
    end
    fraction = tonumber(fraction) or 0
    if fraction < 0 then
        fraction = 0
    elseif fraction > 1 then
        fraction = 1
    end
    local offset = math.floor(fraction * (span * 2) + 0.5) - span
    if offset < -span then
        offset = -span
    elseif offset > span then
        offset = span
    end
    return offset
end

-- A drag on the low side cannot cross the player's level, and the high side
-- cannot cross it the other way. The result is levels below, or levels above.
function JustLevelUI.HandleOffset(which, fraction, span)
    local offset = JustLevelUI.OffsetFromFraction(fraction, span)
    if which == "below" then
        if offset > 0 then
            offset = 0
        end
        return -offset
    end
    if offset < 0 then
        offset = 0
    end
    return offset
end

function JustLevelUI.TrackFraction(cursor, left, width)
    width = tonumber(width) or 0
    if width <= 0 then
        return 0.5
    end
    local fraction = ((tonumber(cursor) or 0) - (tonumber(left) or 0)) / width
    if fraction < 0 then
        fraction = 0
    elseif fraction > 1 then
        fraction = 1
    end
    return fraction
end

-- How tall the AddOns options page is. The Settings canvas is shorter than this
-- page, so BuildOptions puts the controls in a scroll child of this height.
function JustLevelUI.OptionsContentHeight()
    return 1780
end

-- Same Speed line the debug dumps use. Settings shows it even when
-- Recalculation timing is off.
function JustLevelUI.OptionsSpeedLine()
    local line
    if JustLevelFilter and type(JustLevelFilter.DebugSpeedLine) == "function" then
        line = JustLevelFilter.DebugSpeedLine()
    elseif JustLevelTravel and type(JustLevelTravel.SpeedLine) == "function" then
        local ok, text = pcall(JustLevelTravel.SpeedLine)
        if ok then
            line = text
        end
    end
    if type(line) == "string" and line ~= "" then
        return line
    end
    return "Max run speed: 100%"
end

-- Calendar date from a packager timestamp, or from an already-written YYYY-MM-DD.
-- formatDate is WoW's date(); it turns a POSIX time into the player's local calendar.
-- Same shape as TyGearUpdatedDate.
function JustLevelUI.UpdatedDate(timestamp, formatDate)
    if type(timestamp) == "string" then
        timestamp = timestamp:match("^%s*(.-)%s*$")
        if timestamp == "" or timestamp == "@project-timestamp@" or timestamp == "@project-date-iso@" then
            return nil
        end
        local year, month, day = timestamp:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
        if year then
            year, month, day = tonumber(year), tonumber(month), tonumber(day)
            if month < 1 or month > 12 or day < 1 or day > 31 then
                return nil
            end
            return string.format("%04d-%02d-%02d", year, month, day)
        end
    end
    local seconds = tonumber(timestamp)
    if not seconds or seconds <= 0 then
        return nil
    end
    if type(formatDate) ~= "function" then
        return nil
    end
    local parts = formatDate("*t", seconds)
    if type(parts) ~= "table" or type(parts.year) ~= "number" or type(parts.month) ~= "number" or type(parts.day) ~= "number" then
        return nil
    end
    if parts.month < 1 or parts.month > 12 or parts.day < 1 or parts.day > 31 then
        return nil
    end
    return string.format("%04d-%02d-%02d", parts.year, parts.month, parts.day)
end

-- Month-day-year for the settings header, from a YYYY-MM-DD calendar date.
function JustLevelUI.MonthDayYear(iso)
    if type(iso) ~= "string" then
        return nil
    end
    local year, month, day = iso:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if not year then
        return nil
    end
    return month .. "-" .. day .. "-" .. year
end

-- Settings header, same shape as TyGear: "Version <tag>  |  <date>".
-- A source checkout has no packager timestamp, so sourceUpdated is that date.
function JustLevelUI.VersionHeader(version, timestamp, formatDate, sourceUpdated)
    local label
    if type(version) == "string" then
        version = version:match("^%s*(.-)%s*$")
    end
    if type(version) ~= "string" or version == "" or version == "@project-version@" then
        label = "dev"
    else
        label = version
    end
    if type(timestamp) == "string" then
        timestamp = timestamp:match("^%s*(.-)%s*$")
    end
    local updated = JustLevelUI.UpdatedDate(timestamp, formatDate) or JustLevelUI.UpdatedDate(sourceUpdated, formatDate)
    local shown = JustLevelUI.MonthDayYear(updated)
    if not shown then
        return "Version " .. label
    end
    return "Version " .. label .. "  |  " .. shown
end

-- Raw TOC Version for dumps and the options header. Unreplaced packager
-- tokens and missing metadata read as "dev".
function JustLevelUI.AddonVersion()
    local getMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version
    if type(getMetadata) == "function" then
        version = getMetadata("JustLevel", "Version")
    end
    if type(version) == "string" then
        version = version:match("^%s*(.-)%s*$")
    end
    if type(version) ~= "string" or version == "" or version == "@project-version@" then
        return "dev"
    end
    return version
end

-- Quest Pane corner text. Off draws nothing. On draws the TOC Version, such as 1.1.83.
function JustLevelUI.PaneVersionText(enabled, version)
    if not enabled then
        return nil
    end
    if type(version) == "string" then
        version = version:match("^%s*(.-)%s*$")
    end
    if type(version) ~= "string" or version == "" or version == "@project-version@" then
        return "dev"
    end
    return version
end

-- Show or hide that corner label from the saved Debug checkbox.
function JustLevelUI.SyncPaneVersion()
    local label = pane and pane.versionText
    if not label then
        return
    end
    local text = JustLevelUI.PaneVersionText(db and db.showPaneVersion, JustLevelUI.AddonVersion())
    if text then
        label:SetText(text)
        label:Show()
    else
        label:SetText("")
        label:Hide()
    end
end

-- TOC Version and X-JustLevel-Updated. Updated is still a packager token;
-- source checkouts use the stamped commit date below.
function JustLevelUI.AddonVersionLabel()
    local getMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local updated
    if type(getMetadata) == "function" then
        updated = getMetadata("JustLevel", "X-JustLevel-Updated")
    end
    return JustLevelUI.VersionHeader(JustLevelUI.AddonVersion(), updated, date, "2026-12-31") -- justlevel-source-updated
end

-- The checkbox frame sits a few pixels left of its section header so the
-- drawn box lines up with the heading. A note anchored to that checkbox
-- adds the opposite offset and lands on the heading.
function JustLevelUI.NoteOffset(checkNudge)
    checkNudge = tonumber(checkNudge) or 0
    return -checkNudge
end

-- anchorIndent is how far that anchor already sits to the right of the header.
-- The checkbox should still land on the same nudge as the other sections.
function JustLevelUI.CheckBackset(anchorIndent, checkNudge)
    anchorIndent = tonumber(anchorIndent) or 0
    checkNudge = tonumber(checkNudge) or 0
    return checkNudge - anchorIndent
end

-- How far the options page can scroll. content is the page height; view is the
-- visible Settings canvas. A page that fits returns 0.
function JustLevelUI.OptionsScrollRange(content, view)
    content = tonumber(content) or 0
    view = tonumber(view) or 0
    if content < 0 then
        content = 0
    end
    if view < 0 then
        view = 0
    end
    if content <= view then
        return 0
    end
    return content - view
end

-- Right-hand label on a guide card: the section that guide belongs to.
-- A finished chain is listed under Completed, and this stays the section it came from.
function JustLevelUI.GuideSection(guide)
    if type(guide) ~= "table" then
        return ""
    end
    local group = guide.group
    if type(group) ~= "string" or group == "" then
        return "Guides"
    end
    return group
end

-- Width of one guide tab. An icon on the left adds its own width and the gap
-- after it, and the floor and the cap move with it so the name is unchanged.
function JustLevelUI.TabWidth(name, icon, rewardIcon)
    local pad = 0
    if type(icon) == "string" and icon ~= "" then
        pad = pad + LAYOUT.GUIDE_ICON_TAB + LAYOUT.GUIDE_ICON_GAP
    end
    if type(rewardIcon) == "string" and rewardIcon ~= "" then
        pad = pad + LAYOUT.GUIDE_ICON_TAB + LAYOUT.GUIDE_ICON_GAP
    end
    name = tostring(name or "")
    local w = 36 + pad + math.min(#name, 22) * 6
    if w < 78 + pad then
        w = 78 + pad
    end
    if w > 148 + pad then
        w = 148 + pad
    end
    return w
end

local function makeGuideIcon(parent)
    -- A button so reward icons can take the mouse and show an item tooltip.
    -- Without an item id the mouse stays off and clicks pass through to the row or tab.
    local hit = CreateFrame("Button", nil, parent)
    hit:Hide()
    hit:EnableMouse(false)
    hit:RegisterForClicks("LeftButtonUp", "MiddleButtonUp")
    hit.texture = hit:CreateTexture(nil, "ARTWORK")
    hit.texture:SetAllPoints()
    hit.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    hit:SetScript("OnEnter", function(self)
        local id = self.tipId
        if type(id) ~= "number" or id <= 0 or not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local shown = false
        if self.tipKind == "spell" then
            if GameTooltip.SetSpellByID then
                shown = pcall(GameTooltip.SetSpellByID, GameTooltip, id)
            end
            if not shown then
                shown = pcall(GameTooltip.SetHyperlink, GameTooltip, "spell:" .. id)
            end
        else
            shown = pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. id)
        end
        if shown then
            GameTooltip:Show()
        else
            GameTooltip:Hide()
        end
    end)
    hit:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    hit:SetScript("OnClick", function(self, button)
        local row = self:GetParent()
        local click = row and row:GetScript("OnClick")
        if click then
            click(row, button)
        end
    end)
    return hit
end

-- Draws one guide icon. Returns the left inset for whatever sits beside it.
-- tip is an item id, or { kind = "spell"|"item", id = n }. Hovering then
-- shows that spell or item. The class crest passes no tip.
local function placeGuideIcon(hit, path, left, size, tip)
    if not hit then
        return left
    end
    hit.itemId = nil
    hit.tipKind = nil
    hit.tipId = nil
    if type(path) ~= "string" or path == "" then
        hit:EnableMouse(false)
        hit:Hide()
        return left
    end
    hit.texture:SetTexture(path)
    hit:ClearAllPoints()
    hit:SetSize(size, size)
    hit:SetPoint("LEFT", left, 0)
    local kind, id
    if type(tip) == "number" and tip > 0 then
        kind, id = "item", tip
    elseif type(tip) == "table" and type(tip.id) == "number" and tip.id > 0 then
        kind = tip.kind == "spell" and "spell" or "item"
        id = tip.id
    end
    if id then
        hit.tipKind = kind
        hit.tipId = id
        hit.itemId = kind == "item" and id or nil
        hit:EnableMouse(true)
    else
        hit:EnableMouse(false)
    end
    hit:Show()
    return left + size + LAYOUT.GUIDE_ICON_GAP
end

-- Class crest, then the spell or item the chain hands out. Extra guides keep
-- the reward on the single icon via guide.item.
local function placeGuidePair(iconHit, rewardHit, guide, left, size)
    local textLeft = placeGuideIcon(iconHit, guide and guide.icon, left, size, guide and guide.item)
    local reward = guide and guide.reward
    local rewardPath = type(reward) == "table" and JustLevelGuides.RewardTexture(reward) or nil
    if type(rewardPath) == "string" and rewardPath ~= "" then
        textLeft = placeGuideIcon(rewardHit, rewardPath, textLeft, size, reward)
    else
        placeGuideIcon(rewardHit, nil, textLeft, size, nil)
    end
    return textLeft, rewardPath
end

local function rewardIcon(guide)
    local reward = guide and guide.reward
    if type(reward) ~= "table" then
        return nil
    end
    return JustLevelGuides.RewardTexture(reward)
end

local refreshTabs
local refreshPicker
local paintTabButton
local paintPickerGuide
local paintPickerSelection
local pickerSource = ""
local pickerSourceNow

local function tabIsOpen(id)
    local tabs = db and db.tabs or {}
    for i = 1, #tabs do
        if tabs[i] == id then
            return true
        end
    end
    return false
end

local function closeTab(id)
    if not db or type(db.tabs) ~= "table" then
        return
    end
    local kept = {}
    local removedAt
    for i = 1, #db.tabs do
        if db.tabs[i] == id then
            removedAt = i
        else
            kept[#kept + 1] = db.tabs[i]
        end
    end
    if not removedAt then
        return
    end
    -- Same pool as guide select (#233). Quiet the follow-up setGuide so
    -- closing the active tab does not double-play.
    if JustLevel and JustLevel.PlayGuideSelect then
        JustLevel.PlayGuideSelect()
    end
    local wasActive = db.guide == id
    db.tabs = kept
    if wasActive then
        db.guide = kept[removedAt] or kept[removedAt - 1]
    end
    JustLevelGuides.StoreCharacter(db)
    refreshTabs()
    if paintPickerSelection then
        paintPickerSelection()
    end
    if not wasActive then
        return
    end
    if db.guide and onGuide then
        onGuide(db.guide, nil, true)
    elseif onChanged then
        onChanged()
    end
end

local function paintArrowIdle(arrow)
    if arrow and arrow:IsShown() then
        paintChrome(arrow, false)
    end
end

local function showSideArrow(arrow, side, visible)
    if not arrow then
        return
    end
    if not visible then
        arrow:Hide()
        return
    end
    arrow:Show()
    paintChrome(arrow, overflowSide == side)
end

function card.hideMenuMark()
    local mark = card.menuMark
    if mark then
        mark:Hide()
        mark.anchor = nil
    end
    mark = card.menuMarkRight
    if mark then
        mark:Hide()
        mark.anchor = nil
    end
end

local function hideQuestMenu()
    card.hideMenuMark()
    if questMenu then
        questMenu:Hide()
    end
    if questCatcher then
        questCatcher:Hide()
    end
end

local function hideOverflow()
    overflowToken = nil
    overflowSide = nil
    if overflowMenu then
        overflowMenu:Hide()
    end
    hideQuestMenu()
    paintArrowIdle(leftArrow)
    paintArrowIdle(rightArrow)
end

local function armOverflowHide()
    local token = {}
    overflowToken = token
    if not (C_Timer and C_Timer.After) then
        hideOverflow()
        return
    end
    C_Timer.After(0.25, function()
        if overflowToken ~= token then
            return
        end
        hideOverflow()
    end)
end

local function wheelTabs(_, delta)
    if not tabClip or not tabClip.maxScroll or tabClip.maxScroll <= 0 then
        return
    end
    hideOverflow()
    tabScroll = tabScroll - delta * 64
    refreshTabs()
end

local function paintOverflowRow(button, active, hover)
    if active then
        local br, bg, bb = JustLevelUI.ThemeTabBorder(themeKey())
        button.justLevelBorder = { br, bg, bb }
        local wr, wg, wb = JustLevelUI.ThemeTabWash(themeKey())
        paint(button, wr, wg, wb, 0.98)
        local r, g, b = chromeColor()
        button.label:SetTextColor(r, g, b)
    elseif hover then
        paintChrome(button, true)
        local r, g, b = chromeColor()
        button.label:SetTextColor(r, g, b)
    else
        button.justLevelBorder = nil
        paint(button, 0.11, 0.11, 0.12, 0.94)
        button.label:SetTextColor(1, 1, 1)
    end
end

local function ensureOverflowMenu()
    if overflowMenu then
        return
    end
    overflowMenu = CreateFrame("Frame", "JustLevelTabOverflow", UIParent, "BackdropTemplate")
    paint(overflowMenu, 0.08, 0.08, 0.09, 0.98)
    overflowMenu:SetFrameStrata("DIALOG")
    overflowMenu:SetClampedToScreen(true)
    overflowMenu:EnableMouse(true)
    overflowMenu:SetScript("OnEnter", function()
        overflowToken = nil
    end)
    overflowMenu:SetScript("OnLeave", function()
        armOverflowHide()
    end)
    overflowMenu:Hide()
end

local function ensureOverflowButton(index)
    local button = overflowButtons[index]
    if button then
        return button
    end
    button = CreateFrame("Button", nil, overflowMenu, "BackdropTemplate")
    button:SetHeight(22)
    button.icon = makeGuideIcon(button)
    button.reward = makeGuideIcon(button)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.label:SetJustifyH("LEFT")
    button.label:SetWordWrap(false)
    button:SetScript("OnClick", function(self)
        local id = self.guideId
        hideOverflow()
        revealedGuide = nil
        if id and onGuide then
            onGuide(id)
        end
    end)
    button:SetScript("OnEnter", function(self)
        overflowToken = nil
        paintOverflowRow(self, db and self.guideId == db.guide, true)
    end)
    button:SetScript("OnLeave", function(self)
        paintOverflowRow(self, db and self.guideId == db.guide, false)
        armOverflowHide()
    end)
    overflowButtons[index] = button
    return button
end

local function fillOverflow(side)
    local ids
    if tabClip then
        if side == "left" then
            ids = tabClip.cutLeft
        else
            ids = tabClip.cutRight
        end
    end
    if not ids or #ids == 0 then
        hideOverflow()
        return
    end
    local anchor = (side == "left") and leftArrow or rightArrow
    if not anchor or not anchor:IsShown() then
        hideOverflow()
        return
    end
    local key = side .. "\0" .. (db and db.guide or "") .. "\0" .. table.concat(ids, "\0")
    if overflowMenu and overflowMenu:IsShown() and overflowSide == side and overflowMenu.openKey == key then
        overflowToken = nil
        return
    end
    ensureOverflowMenu()
    overflowToken = nil
    overflowSide = side
    overflowMenu.openKey = key
    showSideArrow(leftArrow, "left", leftArrow and leftArrow:IsShown())
    showSideArrow(rightArrow, "right", rightArrow and rightArrow:IsShown())

    local widest = 128
    for i = 1, #ids do
        local guide = JustLevelGuides.ById(ids[i])
        local name = guide.name or ids[i]
        local w = 24 + #tostring(name) * 7
        if type(guide.icon) == "string" and guide.icon ~= "" then
            w = w + LAYOUT.GUIDE_ICON_TAB + LAYOUT.GUIDE_ICON_GAP
        end
        if type(rewardIcon(guide)) == "string" then
            w = w + LAYOUT.GUIDE_ICON_TAB + LAYOUT.GUIDE_ICON_GAP
        end
        if w > widest then
            widest = w
        end
    end
    if widest > 230 then
        widest = 230
    end
    local y = -6
    for i = 1, #ids do
        local button = ensureOverflowButton(i)
        local guide = JustLevelGuides.ById(ids[i])
        button.guideId = ids[i]
        local textLeft = placeGuidePair(button.icon, button.reward, guide, 8, LAYOUT.GUIDE_ICON_TAB)
        button.label:ClearAllPoints()
        button.label:SetPoint("LEFT", textLeft, 0)
        button.label:SetPoint("RIGHT", -8, 0)
        button.label:SetText(guide.name or ids[i])
        paintOverflowRow(button, db and ids[i] == db.guide, false)
        button:Show()
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", overflowMenu, "TOPLEFT", 6, y)
        button:SetPoint("TOPRIGHT", overflowMenu, "TOPRIGHT", -6, y)
        y = y - 24
    end
    for i = #ids + 1, #overflowButtons do
        overflowButtons[i]:Hide()
    end
    overflowMenu:SetSize(widest, -y + 4)
    overflowMenu:ClearAllPoints()
    if side == "left" then
        overflowMenu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, 2)
    else
        overflowMenu:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, 2)
    end
    overflowMenu:Show()
end

local function bindArrow(arrow, side, glyph)
    arrow:SetSize(LAYOUT.ARROW_W, 22)
    paint(arrow, 0.14, 0.12, 0.08, 0.95)
    arrow.text = arrow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    arrow.text:SetPoint("CENTER", 0, 1)
    arrow.text:SetText(glyph)
    local r, g, b = chromeColor()
    arrow.text:SetTextColor(r, g, b)
    arrow:RegisterForClicks("LeftButtonUp")
    arrow:SetScript("OnEnter", function()
        overflowToken = nil
        fillOverflow(side)
    end)
    arrow:SetScript("OnLeave", function()
        armOverflowHide()
    end)
    arrow:SetScript("OnClick", function()
        overflowToken = nil
        fillOverflow(side)
    end)
    arrow:EnableMouseWheel(true)
    arrow:SetScript("OnMouseWheel", wheelTabs)
    local level = (pane and pane:GetFrameLevel() or 0) + 5
    arrow:SetFrameLevel(level)
    arrow:Hide()
end

paintTabButton = function(tab)
    if not tab or not tab.guideId then
        return
    end
    if db and tab.guideId == db.guide then
        local br, bg, bb = JustLevelUI.ThemeTabBorder(themeKey())
        tab.justLevelBorder = { br, bg, bb }
        local wr, wg, wb = JustLevelUI.ThemeTabWash(themeKey())
        paint(tab, wr, wg, wb, 0.98)
        local r, g, b = chromeColor()
        tab.label:SetTextColor(r, g, b)
        tab.close.text:SetTextColor(r, g, b)
    else
        tab.justLevelBorder = nil
        paint(tab, 0.11, 0.11, 0.12, 0.92)
        tab.label:SetTextColor(0.85, 0.85, 0.85)
        tab.close.text:SetTextColor(0.6, 0.6, 0.6)
    end
end

local function createTab()
    local tab = CreateFrame("Button", nil, tabClip, "BackdropTemplate")
    tab:SetHeight(22)
    tab:RegisterForClicks("LeftButtonUp", "MiddleButtonUp")
    paint(tab, 0.11, 0.11, 0.12, 0.92)
    tab.icon = makeGuideIcon(tab)
    tab.reward = makeGuideIcon(tab)
    tab.label = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tab.label:SetJustifyH("LEFT")
    tab.label:SetWordWrap(false)
    tab.close = CreateFrame("Button", nil, tab)
    tab.close:SetSize(16, 16)
    tab.close:SetPoint("RIGHT", -2, 0)
    tab.close.text = tab.close:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tab.close.text:SetPoint("CENTER", 0, 1)
    tab.close.text:SetText("x")
    tab.close:SetScript("OnClick", function()
        if tab.guideId then
            closeTab(tab.guideId)
        end
    end)
    tab.close:SetScript("OnEnter", function(self)
        self.text:SetTextColor(1, 0.4, 0.4)
    end)
    tab.close:SetScript("OnLeave", function(self)
        if tab.guideId and db and tab.guideId == db.guide then
            local r, g, b = chromeColor()
            self.text:SetTextColor(r, g, b)
        else
            self.text:SetTextColor(0.6, 0.6, 0.6)
        end
    end)
    tab:SetScript("OnClick", function(self, button)
        if not self.guideId then
            return
        end
        if button == "MiddleButton" then
            closeTab(self.guideId)
        elseif onGuide then
            onGuide(self.guideId)
        end
    end)
    tab:RegisterForDrag("LeftButton")
    tab:SetScript("OnDragStart", function(self)
        tabButtons.drag.begin(self)
    end)
    tab:SetScript("OnDragStop", function()
        tabButtons.drag.stop()
    end)
    local function relayDrag(icon)
        icon:RegisterForDrag("LeftButton")
        icon:SetScript("OnDragStart", function()
            tabButtons.drag.begin(tab)
        end)
        icon:SetScript("OnDragStop", function()
            tabButtons.drag.stop()
        end)
    end
    relayDrag(tab.icon)
    relayDrag(tab.reward)
    relayDrag(tab.close)
    tab:SetScript("OnEnter", function(self)
        if tabButtons.drag.active then
            return
        end
        if db and self.guideId ~= db.guide then
            paint(self, 0.16, 0.14, 0.1, 0.96)
        end
    end)
    tab:SetScript("OnLeave", function(self)
        paintTabButton(self)
    end)
    tab:EnableMouseWheel(true)
    tab:SetScript("OnMouseWheel", wheelTabs)
    return tab
end

local tabsRefreshing = false

-- Only repaint the old and new selections when the strip still fits.
-- Reward textures can arrive after the initial layout.
function tabButtons.selectVisible(tabs, paneWidth)
    if not revealedGuide or overflowSide or tabButtons.drag.active
        or tabClip.paneWidth ~= paneWidth or tabClip.tabCount ~= #tabs then
        return false
    end
    local previous, selected
    for i = 1, #tabs do
        local tab = tabButtons[i]
        if tab.guideId ~= tabs[i] or tab.rewardPath ~= rewardIcon(tab.guide) then
            return false
        end
        if tabs[i] == revealedGuide then previous = tab end
        if tabs[i] == db.guide then selected = tab end
    end
    if not selected or (selected ~= previous and selected.clipped) then
        return false
    end
    if selected ~= previous then
        revealedGuide = db.guide
        paintTabButton(previous)
        paintTabButton(selected)
    end
    return true
end

refreshTabs = function(selectionOnly)
    if tabsRefreshing or not tabClip or not db then
        return
    end
    tabsRefreshing = true
    local paneWidth = pane and pane:GetWidth() or 0
    if selectionOnly and db.tabs and tabButtons.selectVisible(db.tabs, paneWidth) then
        tabsRefreshing = false
        return
    end
    -- A saved tab for a class card that was folded into a longer chain opens that chain.
    if JustLevelGuides.Canonical and type(db.tabs) == "table" then
        local seen, kept = {}, {}
        local changed = false
        for i = 1, #db.tabs do
            local id = JustLevelGuides.Canonical(db.tabs[i])
            if id ~= db.tabs[i] then
                changed = true
            end
            if type(id) == "string" and not seen[id] then
                seen[id] = true
                kept[#kept + 1] = id
            end
        end
        if changed then
            db.tabs = kept
        end
        if type(db.guide) == "string" then
            local guideId = JustLevelGuides.Canonical(db.guide)
            if guideId ~= db.guide then
                db.guide = guideId
            end
        end
    end
    local tabs = db.tabs or {}
    if paneWidth < 40 then
        paneWidth = 320
    end
    local fullWidth = paneWidth - LAYOUT.TAB_LEFT - LAYOUT.TAB_RIGHT
    local gap = tabButtons.drag.gap
    local widths = tabButtons.drag.widths
    if not widths then
        widths = {}
        tabButtons.drag.widths = widths
    else
        for i = #widths, 1, -1 do
            widths[i] = nil
        end
    end
    for i = 1, #tabs do
        local guide = JustLevelGuides.ById(tabs[i])
        widths[i] = JustLevelUI.TabWidth(guide.name or tabs[i], guide.icon, rewardIcon(guide))
    end
    local activeIndex
    for i = 1, #tabs do
        if tabs[i] == db.guide then
            activeIndex = i
            break
        end
    end
    local scroll = tabScroll
    local revealing = revealedGuide ~= db.guide
    local layout
    for _ = 1, 4 do
        layout = JustLevelUI.TabOverflow(widths, gap, scroll, fullWidth, LAYOUT.ARROW_SPACE)
        if not revealing or not activeIndex then
            break
        end
        local nextScroll = JustLevelUI.ScrollToReveal(widths, gap, layout.scroll, layout.available, activeIndex)
        if nextScroll == layout.scroll then
            break
        end
        scroll = nextScroll
    end
    if revealing then
        revealedGuide = db.guide
    end
    tabScroll = layout.scroll
    tabClip.maxScroll = layout.maxScroll
    tabClip.paneWidth = paneWidth
    tabClip.tabCount = #tabs

    local clipLeft = LAYOUT.TAB_LEFT
    local clipRight = LAYOUT.TAB_RIGHT
    if layout.showLeft then
        clipLeft = LAYOUT.TAB_LEFT + LAYOUT.ARROW_SPACE
    end
    if layout.showRight then
        clipRight = LAYOUT.TAB_RIGHT + LAYOUT.ARROW_SPACE
    end
    if tabClip.insetLeft ~= clipLeft or tabClip.insetRight ~= clipRight then
        tabClip.insetLeft = clipLeft
        tabClip.insetRight = clipRight
        tabClip:ClearAllPoints()
        tabClip:SetPoint("TOPLEFT", pane, "TOPLEFT", clipLeft, -4)
        tabClip:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -clipRight, -4)
        tabClip:SetHeight(26)
    end
    showSideArrow(leftArrow, "left", layout.showLeft)
    showSideArrow(rightArrow, "right", layout.showRight)

    local cutLeft, cutRight = {}, {}
    for i = 1, #layout.left do
        cutLeft[i] = tabs[layout.left[i]]
    end
    for i = 1, #layout.right do
        cutRight[i] = tabs[layout.right[i]]
    end
    tabClip.cutLeft = cutLeft
    tabClip.cutRight = cutRight

    local x = -tabScroll
    for i = 1, #tabs do
        local tab = tabButtons[i]
        if not tab then
            tab = createTab()
            tabButtons[i] = tab
        end
        local id = tabs[i]
        local guide = JustLevelGuides.ById(id)
        tab.guideId = id
        tab.guide = guide
        tab.clipped = x < 0 or x + widths[i] > layout.available
        local textLeft, path = placeGuidePair(tab.icon, tab.reward, guide, 8, LAYOUT.GUIDE_ICON_TAB)
        tab.rewardPath = path
        tab.label:ClearAllPoints()
        tab.label:SetPoint("LEFT", textLeft, 0)
        tab.label:SetPoint("RIGHT", tab.close, "LEFT", -2, 0)
        tab.label:SetText(guide.name)
        paintTabButton(tab)
        tab:Show()
        tab:ClearAllPoints()
        tab:SetPoint("TOPLEFT", tabClip, "TOPLEFT", x, -1)
        tab:SetSize(widths[i], 22)
        x = x + widths[i] + gap
    end
    for i = #tabs + 1, #tabButtons do
        tabButtons[i]:Hide()
    end
    if overflowSide == "left" and #cutLeft == 0 then
        hideOverflow()
    elseif overflowSide == "right" and #cutRight == 0 then
        hideOverflow()
    elseif overflowMenu and overflowMenu:IsShown() and overflowSide then
        fillOverflow(overflowSide)
    end
    tabButtons.drag.fade()
    if JustLevelUI.FestiveLayoutSanta then
        JustLevelUI.FestiveLayoutSanta()
    end
    tabsRefreshing = false
end

function tabButtons.drag.cursor()
    if type(GetCursorPosition) ~= "function" then
        return 0, 0
    end
    local x, y = GetCursorPosition()
    local scale = 1
    if UIParent and UIParent.GetEffectiveScale then
        scale = UIParent:GetEffectiveScale() or 1
    end
    if type(scale) ~= "number" or scale <= 0 then
        scale = 1
    end
    return (x or 0) / scale, (y or 0) / scale
end

function tabButtons.drag.ensure()
    if tabButtons.drag.ghost then
        return tabButtons.drag.ghost
    end
    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end
    local ghost = CreateFrame("Button", "JustLevelTabGhost", UIParent, "BackdropTemplate")
    ghost:SetFrameStrata("HIGH")
    ghost:SetFrameLevel(80)
    ghost:EnableMouse(false)
    ghost:SetHeight(22)
    ghost:Hide()
    ghost.icon = makeGuideIcon(ghost)
    ghost.reward = makeGuideIcon(ghost)
    ghost.label = ghost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ghost.label:SetJustifyH("LEFT")
    ghost.label:SetWordWrap(false)
    ghost.close = {}
    ghost.close.text = ghost:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ghost.close.text:SetPoint("RIGHT", -6, 1)
    ghost.close.text:SetText("x")
    tabButtons.drag.ghost = ghost
    return ghost
end

function tabButtons.drag.syncGhost()
    local ghost = tabButtons.drag.ghost
    local id = tabButtons.drag.id
    if not ghost or not id then
        return
    end
    local guide = JustLevelGuides.ById(id)
    ghost.guideId = id
    local textLeft = placeGuidePair(ghost.icon, ghost.reward, guide, 8, LAYOUT.GUIDE_ICON_TAB)
    ghost.icon:EnableMouse(false)
    ghost.reward:EnableMouse(false)
    ghost.label:ClearAllPoints()
    ghost.label:SetPoint("LEFT", textLeft, 0)
    ghost.label:SetPoint("RIGHT", ghost.close.text, "LEFT", -2, 0)
    ghost.label:SetText(guide.name or id)
    paintTabButton(ghost)
    ghost:SetAlpha(1)
    ghost:EnableMouse(false)
end

function tabButtons.drag.placeGhost(cursorX, cursorY)
    local ghost = tabButtons.drag.ghost
    if not ghost or not UIParent then
        return
    end
    ghost:ClearAllPoints()
    ghost:SetPoint(
        "BOTTOMLEFT", UIParent, "BOTTOMLEFT",
        (cursorX or 0) - (tabButtons.drag.grabX or 0),
        (cursorY or 0) - (tabButtons.drag.grabY or 0)
    )
end

-- The tab under the pointer is drawn faded, in the slot it will land in.
-- Every other tab stays solid, including one that was faded on an earlier swap.
function tabButtons.drag.fade()
    local draggedId = tabButtons.drag.active and tabButtons.drag.id or nil
    for i = 1, #tabButtons do
        local button = tabButtons[i]
        if draggedId and button.guideId == draggedId and button:IsShown() then
            button:SetAlpha(0.35)
        else
            button:SetAlpha(1)
        end
    end
end

function tabButtons.drag.nudgeScroll(cursorX, dt)
    if not tabClip or not tabClip.maxScroll or tabClip.maxScroll <= 0 then
        return false
    end
    dt = tonumber(dt) or 0
    if dt > 0.05 then
        dt = 0.05
    end
    local clipLeft = tabClip.GetLeft and tabClip:GetLeft() or 0
    local clipWidth = tabClip.GetWidth and tabClip:GetWidth() or 0
    local nextScroll = JustLevelUI.TabDragScroll(
        tabScroll, tabClip.maxScroll, cursorX - clipLeft, clipWidth, 22, 640, dt
    )
    if nextScroll == tabScroll then
        return false
    end
    tabScroll = nextScroll
    return true
end

function tabButtons.drag.applyDrop(cursorX)
    if not tabClip or not db or type(db.tabs) ~= "table" or not tabButtons.drag.id then
        return nil
    end
    local tabs = db.tabs
    local fromIndex
    for i = 1, #tabs do
        if tabs[i] == tabButtons.drag.id then
            fromIndex = i
            break
        end
    end
    if not fromIndex then
        return "missing"
    end
    local widths = tabButtons.drag.widths
    if not widths then
        widths = {}
        tabButtons.drag.widths = widths
    else
        for i = #widths, 1, -1 do
            widths[i] = nil
        end
    end
    for i = 1, #tabs do
        local guide = JustLevelGuides.ById(tabs[i])
        widths[i] = JustLevelUI.TabWidth(guide.name or tabs[i], guide.icon, rewardIcon(guide))
    end
    local clipLeft = tabClip.GetLeft and tabClip:GetLeft() or 0
    local contentX = (cursorX - clipLeft) + (tabScroll or 0)
    local toIndex = JustLevelUI.TabDropIndex(widths, tabButtons.drag.gap, contentX, fromIndex)
    if toIndex == fromIndex then
        return nil
    end
    db.tabs = JustLevelUI.MoveTab(tabs, fromIndex, toIndex)
    JustLevelGuides.StoreCharacter(db)
    return "moved"
end

function tabButtons.drag.follow(dt)
    if not tabButtons.drag.active then
        return
    end
    local cursorX, cursorY = tabButtons.drag.cursor()
    tabButtons.drag.placeGhost(cursorX, cursorY)
    local scrolled = tabButtons.drag.nudgeScroll(cursorX, dt)
    local result = tabButtons.drag.applyDrop(cursorX)
    if result == "missing" then
        tabButtons.drag.stop()
        return
    end
    if scrolled or result == "moved" then
        refreshTabs()
    end
end

-- A lone tab cannot change places. The drag still counts as choosing it,
-- because the drag eats the click.
function tabButtons.drag.begin(tab)
    if tabButtons.drag.active or type(tab) ~= "table" or type(tab.guideId) ~= "string" then
        return
    end
    if not db or type(db.tabs) ~= "table" then
        return
    end
    local found = false
    for i = 1, #db.tabs do
        if db.tabs[i] == tab.guideId then
            found = true
            break
        end
    end
    if not found then
        return
    end
    if #db.tabs < 2 or not tabButtons.drag.ensure() then
        tabButtons.drag.reclick = tab.guideId
        return
    end
    hideOverflow()
    tabButtons.drag.reclick = nil
    tabButtons.drag.active = true
    tabButtons.drag.id = tab.guideId
    local cursorX, cursorY = tabButtons.drag.cursor()
    tabButtons.drag.grabX = cursorX - (tab.GetLeft and tab:GetLeft() or cursorX)
    tabButtons.drag.grabY = cursorY - (tab.GetBottom and tab:GetBottom() or cursorY)
    local width = tab.GetWidth and tab:GetWidth() or 0
    if width < 1 then
        local guide = JustLevelGuides.ById(tab.guideId)
        width = JustLevelUI.TabWidth(guide.name or tab.guideId, guide.icon, rewardIcon(guide))
    end
    tabButtons.drag.ghost:SetSize(width, 22)
    tabButtons.drag.syncGhost()
    tabButtons.drag.placeGhost(cursorX, cursorY)
    tabButtons.drag.ghost:Show()
    tab:SetAlpha(0.35)
end

function tabButtons.drag.stop()
    local reclick = tabButtons.drag.reclick
    tabButtons.drag.reclick = nil
    if not tabButtons.drag.active then
        if reclick and onGuide then
            onGuide(reclick)
        end
        return
    end
    tabButtons.drag.active = false
    tabButtons.drag.id = nil
    if tabButtons.drag.ghost then
        tabButtons.drag.ghost:Hide()
    end
    if db then
        JustLevelGuides.StoreCharacter(db)
    end
    refreshTabs()
end

local function combatLocked()
    return InCombatLockdown and InCombatLockdown()
end

local function sayReopen()
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  Type |cffd4b44a/jl|r to open the window again.")
    end
end

-- Target buttons are SecureActionButtonTemplate on their own window, so the
-- leveling pane can show and hide in combat. The target window still waits.
local function applyPaneVisibility()
    if not pane or not db then
        return
    end
    local wantShown = db.enabled and true or false
    if not wantShown then
        hidePicker()
        hideOverflow()
    end
    if combatLocked() then
        paneVisibilityDirty = pane:IsShown() ~= wantShown
        return
    end
    paneVisibilityDirty = false
    if wantShown then
        pane:Show()
    else
        pane:Hide()
        if itemButton then
            itemButton:Hide()
        end
        if targetPane then
            targetPane:Hide()
        end
    end
end

local function screenSize()
    local w, h = 0, 0
    if UIParent and UIParent.GetWidth then
        w = UIParent:GetWidth() or 0
        h = UIParent:GetHeight() or 0
    end
    if w < 1 and GetScreenWidth then
        w = GetScreenWidth() or 0
    end
    if h < 1 and GetScreenHeight then
        h = GetScreenHeight() or 0
    end
    if w < 1 then
        w = 1920
    end
    if h < 1 then
        h = 1080
    end
    return w, h
end


local function setFrameResizeBounds(frame, minW, minH)
    if not frame then
        return
    end
    local sw, sh = screenSize()
    if frame.SetResizeBounds then
        frame:SetResizeBounds(minW, minH, sw, sh)
    else
        if frame.SetMinResize then
            frame:SetMinResize(minW, minH)
        end
        if frame.SetMaxResize then
            frame:SetMaxResize(sw, sh)
        end
    end
end

local function setResizeBounds()
    setFrameResizeBounds(pane, 240, 160)
end

local function attachPanelScrollBar(parent, scroll, name, onWheel, onValue)
    local bar = CreateFrame("Slider", name, parent, "UIPanelScrollBarTemplate")
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 2, -16)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 2, 16)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", onWheel)
    bar:SetScript("OnValueChanged", onValue)
    bar:Hide()
    return bar
end

-- Quest pane OnSizeChanged: while the corner grip is dragging, only stretch
-- the scroll region. Full wrap/tab/row rebuild waits until the drag ends
-- (or the next frame when size changes outside a drag).
function JustLevelUI.PaneSizeChangedAction(sizing, pending)
    if sizing then
        return "cheap"
    end
    if pending then
        return "skip"
    end
    return "schedule"
end

-- GetLeft/GetTop are in the frame's scale. Pinning uses UIParent pixels.
function JustLevelUI.ResizeScreenOffset(coord, frameScale, parentScale)
    coord = tonumber(coord)
    if not coord then
        return nil
    end
    frameScale = tonumber(frameScale) or 1
    parentScale = tonumber(parentScale) or 1
    if frameScale == 0 then
        frameScale = 1
    end
    if parentScale == 0 then
        parentScale = 1
    end
    return coord * frameScale / parentScale
end

-- StartSizing("BOTTOMRIGHT") keeps the current anchor. A TOP or CENTER
-- anchor then moves both side edges, so the pane jumps while the corner
-- is still dragging. Pin TOPLEFT first so the opposite corner stays put.
function JustLevelUI.PinResizeTopLeft(frame)
    if not frame or not frame.GetLeft or not frame.GetTop or not frame.ClearAllPoints or not frame.SetPoint then
        return false
    end
    local frameScale = 1
    if frame.GetEffectiveScale then
        frameScale = frame:GetEffectiveScale() or 1
    end
    local parentScale = 1
    if UIParent and UIParent.GetEffectiveScale then
        parentScale = UIParent:GetEffectiveScale() or 1
    end
    local x = JustLevelUI.ResizeScreenOffset(frame:GetLeft(), frameScale, parentScale)
    local y = JustLevelUI.ResizeScreenOffset(frame:GetTop(), frameScale, parentScale)
    if not x or not y then
        return false
    end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    return true
end

-- Corner grip phases. Mouse-down claims the corner and starts sizing so
-- the pane follows the first mouse movement. A later drag start is only a
-- fallback when mouse-down did not begin the resize.
function JustLevelUI.ResizeGripAction(phase, claimed, dragged, inCombat, holdInCombat)
    if phase == "down" then
        return "start"
    end
    if phase == "drag" then
        if not claimed or dragged then
            return "ignore"
        end
        return "start"
    end
    if phase == "up" then
        if holdInCombat and inCombat then
            if dragged then
                return "hold"
            end
            return "cancel"
        end
        if dragged then
            return "finish"
        end
        return "cancel"
    end
    return "ignore"
end

local function attachResizeGrip(frame, onDown, onUp, holdInCombat)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel((frame:GetFrameLevel() or 1) + 20)
    grip:SetNormalTexture(THEME.GRABBER_UP)
    grip:SetHighlightTexture(THEME.GRABBER_HIGHLIGHT)
    grip:SetPushedTexture(THEME.GRABBER_DOWN)
    grip:RegisterForDrag("LeftButton")
    local dragged = false
    grip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Drag to resize", 1, 0.82, 0)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    local function beginSize()
        if dragged then
            return
        end
        if JustLevelUI.ResizeGripAction("drag", frame.justLevelSizing, dragged, false, holdInCombat) ~= "start" then
            return
        end
        if onDown then
            onDown()
        end
        -- Combat can refuse StartSizing and clear the claim.
        dragged = frame.justLevelSizing and true or false
    end
    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then
            return
        end
        if JustLevelUI.ResizeGripAction("down", false, false, false, holdInCombat) ~= "start" then
            return
        end
        dragged = false
        -- Claim before any drag so the parent window does not StartMoving.
        -- Start sizing now. Waiting for OnDragStart leaves a mouse-move
        -- dead zone before the pane follows.
        frame.justLevelSizing = true
        beginSize()
    end)
    grip:SetScript("OnDragStart", function()
        beginSize()
    end)
    local function finish()
        local action = JustLevelUI.ResizeGripAction(
            "up",
            frame.justLevelSizing,
            dragged,
            combatLocked(),
            holdInCombat
        )
        if action == "hold" then
            -- The quest log cannot StopMovingOrSizing in combat. A resize
            -- that started beforehand finishes once combat ends. Keep
            -- dragged so a paired OnMouseUp stays on hold instead of
            -- canceling the claim.
            frame.justLevelStopSizing = true
            return
        end
        if action == "cancel" then
            frame.justLevelSizing = nil
            dragged = false
            return
        end
        if action ~= "finish" then
            return
        end
        dragged = false
        frame.justLevelSizing = nil
        frame:StopMovingOrSizing()
        if onUp then
            onUp()
        end
    end
    grip:SetScript("OnDragStop", finish)
    grip:SetScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" then
            return
        end
        finish()
    end)
    if JustLevelGamepad and JustLevelGamepad.Ignore then
        JustLevelGamepad.Ignore(grip)
    end
    return grip
end

local function saveSize()
    if not pane or not db then
        return
    end
    db.width = math.floor((pane:GetWidth() or 0) + 0.5)
    db.height = math.floor((pane:GetHeight() or 0) + 0.5)
end

local function nudgeOnScreen(frame)
    if not frame or not frame.GetPoint then
        return
    end
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    if not point then
        return
    end
    frame:ClearAllPoints()
    frame:SetPoint(point, relativeTo or UIParent, relativePoint or point, x or 0, y or 0)
end

local function applyPaneSize()
    if not pane or not db then
        return
    end
    local sw, sh = screenSize()
    local w, h = JustLevelFilter.ClampPaneSize(db.width, db.height, sw, sh)
    setResizeBounds()
    pane:SetSize(w, h)
    nudgeOnScreen(pane)
end

local function updateQuestScroll()
    if not questScroll then
        return
    end
    local range = 0
    if questScroll.GetVerticalScrollRange then
        range = questScroll:GetVerticalScrollRange() or 0
    end
    local cur = questScroll:GetVerticalScroll() or 0
    if cur > range then
        cur = range
        questScroll:SetVerticalScroll(cur)
    end
    if not questSlider then
        return
    end
    if range <= 1 then
        questSlider:Hide()
        return
    end
    questSlider.range = range
    questSlider:Show()
    questSliderGuard = true
    questSlider:SetMinMaxValues(0, range)
    questSlider:SetValue(cur)
    questSliderGuard = false
end

function JustLevelUI.Paint(frame, r, g, b, a)
    paint(frame, r, g, b, a)
end

local function scrollQuestList(delta)
    if not questScroll then
        return
    end
    hideQuestMenu()
    local range = 0
    if questScroll.GetVerticalScrollRange then
        range = questScroll:GetVerticalScrollRange() or 0
    end
    local nextScroll = JustLevelFilter.ScrollBy(questScroll:GetVerticalScroll(), delta, range, 48)
    questScroll:SetVerticalScroll(nextScroll)
    updateQuestScroll()
end

function JustLevelUI.ScrollQuest(delta)
    scrollQuestList(delta)
end

local function canMove(frame)
    if frame and frame.IsProtected and frame:IsProtected() and combatLocked() then
        secureDirty = true
        return false
    end
    return true
end

-- anchorY is the next row's top, already past the last shown row and the
-- gap under it. The extra pad is the corner grip, clear of that row.
function JustLevelUI.TargetContentHeight(anchorY)
    local gripPad = 18
    local y = tonumber(anchorY) or -(LAYOUT.TARGET_TITLE_H + 4)
    local height = -y + gripPad
    local floorH = LAYOUT.TARGET_TITLE_H + LAYOUT.TARGET_PANE_PAD + gripPad
    if height < floorH then
        height = floorH
    end
    return math.floor(height + 0.5)
end

-- Wide enough for the icon and a short name. The corner grip will not
-- shrink the window past this.
function JustLevelUI.TargetMinWidth()
    return 160
end

-- Width can shrink or grow. Height stays at least as tall as the rows, so
-- the list is never covered, and a taller window keeps its extra room.
function JustLevelUI.TargetPaneSize(width, height, contentH, screenW, screenH)
    local minW = JustLevelUI.TargetMinWidth()
    local minH = tonumber(contentH)
    if not minH or minH < 1 then
        minH = JustLevelUI.TargetContentHeight(-(LAYOUT.TARGET_TITLE_H + 4))
    end
    local w = tonumber(width)
    local h = tonumber(height)
    if not w or w <= 0 then
        w = LAYOUT.TARGET_PANE_WIDTH
    end
    if not h or h <= 0 then
        h = minH
    end
    local maxW = tonumber(screenW) or 0
    local maxH = tonumber(screenH) or 0
    if maxW < minW then
        maxW = minW
    end
    if maxH < minH then
        maxH = minH
    end
    if w < minW then
        w = minW
    end
    if h < minH then
        h = minH
    end
    if w > maxW then
        w = maxW
    end
    if h > maxH then
        h = maxH
    end
    return math.floor(w + 0.5), math.floor(h + 0.5)
end

-- A resize that only changes width leaves height unset, so the next list
-- can still grow and shrink the window. Extra height is remembered.
function JustLevelUI.TargetSavedHeight(height, contentH)
    height = tonumber(height)
    if not height then
        return nil
    end
    height = math.floor(height + 0.5)
    if height < 1 then
        return nil
    end
    contentH = tonumber(contentH)
    if contentH and math.abs(height - math.floor(contentH + 0.5)) < 2 then
        return nil
    end
    return height
end

-- A Targets row can click-target only when it is shown, enabled, and wired
-- with a secure action type. A disabled or unwired row is a dead shell.
function JustLevelUI.TargetRowCanTarget(info)
    info = type(info) == "table" and info or {}
    if info.shown == false then
        return false
    end
    if info.enabled == false then
        return false
    end
    local typ = info.type
    if typ == nil or typ == "" then
        return false
    end
    return true
end

-- Display labels for the Targets pane. When two or more names share a
-- leading word, that word becomes its first letter and a period. Further
-- shared leading words shorten the same way. The last distinct word stays
-- spelled out. A name whose leading word is unique stays full.
function JustLevelUI.TargetPaneLabels(names)
    local labels = {}
    if type(names) ~= "table" then
        return labels
    end
    local words = {}
    for i = 1, #names do
        local name = names[i]
        labels[i] = name
        if type(name) == "string" and name ~= "" then
            local parts = {}
            for word in name:gmatch("%S+") do
                parts[#parts + 1] = word
            end
            words[i] = parts
        end
    end
    for i = 1, #names do
        local parts = words[i]
        if parts and #parts >= 2 then
            local shorten = 0
            for k = 1, #parts - 1 do
                local n = 0
                for j = 1, #names do
                    local other = words[j]
                    if other and #other > k then
                        local same = true
                        for w = 1, k do
                            if other[w] ~= parts[w] then
                                same = false
                                break
                            end
                        end
                        if same then
                            n = n + 1
                        end
                    end
                end
                if n >= 2 then
                    shorten = k
                else
                    break
                end
            end
            if shorten > 0 then
                local bits = {}
                for k = 1, shorten do
                    bits[k] = string.sub(parts[k], 1, 1) .. "."
                end
                for k = shorten + 1, #parts do
                    bits[#bits + 1] = parts[k]
                end
                labels[i] = table.concat(bits, " ")
            end
        end
    end
    return labels
end

-- Real creature name for a Targets row. The painted label may be shortened.
function JustLevelUI.TargetPaneRowName(button)
    if type(button) ~= "table" then
        return nil
    end
    if type(button.rowName) == "string" and button.rowName ~= "" then
        return button.rowName
    end
    if type(button.killName) == "string" and button.killName ~= "" then
        return button.killName
    end
    local text = button.nameText and button.nameText.GetText and button.nameText:GetText()
    if type(text) == "string" and text ~= "" then
        return text
    end
    return nil
end

-- How close a quest target must be before the Targets window appears.
-- Kill camps still use the wider in-area radius for the board; this only
-- gates the pane so a turn-in or talk row does not stay up across the zone.
JustLevelUI.TARGET_NEAR_YARDS = 132

-- True when the character is among the mobs (nameplate) or within `limit`
-- yards of a route pin / spawn measured the same way as step ranges.
function JustLevelUI.TargetNearEnough(info)
    info = type(info) == "table" and info or {}
    if info.nameplateSeen then
        return true
    end
    local yards = tonumber(info.yards)
    if not yards or yards < 0 then
        return false
    end
    local limit = tonumber(info.limit) or JustLevelUI.TARGET_NEAR_YARDS
    return yards <= limit
end

-- Hide the Targets window when every row is a dead shell (disabled or
-- unwired), there are no Items rows either, or no quest target on the
-- current route is nearby. Collect-object tools (Digging Claw / Egg Hunt)
-- list under Items with no creature rows — those still need the pane.
-- Forever's limited-input API is for gamepad simulated mouse edges, not
-- normal click-targeting, so it must not gate this pane.
function JustLevelUI.TargetPaneShouldShow(info)
    info = type(info) == "table" and info or {}
    if not info.hasUsableRow and not info.hasItemRows then
        return false
    end
    if not info.dbEnabled then
        return false
    end
    if not info.questPaneShown then
        return false
    end
    if info.nearTarget == true then
        return true
    end
    if info.nearTarget == false then
        return false
    end
    return JustLevelUI.TargetNearEnough(info)
end

-- In-area camp board within TARGET_NEAR_YARDS, nameplates among those mobs,
-- or the current TargetStep pin / any stored spawn or patrol point that
-- close. Uses StepWithin / StepYards (nearest of GPS pin, step.places, and
-- step.pathPlaces).
local function targetsNearPlayer()
    local limit = JustLevelUI.TARGET_NEAR_YARDS
    local within = JustLevel and JustLevel.StepWithin
    if campBoard and campBoard.inArea then
        if campBoard.seenByName then
            for _ in pairs(campBoard.seenByName) do
                return true
            end
        end
        local areaSteps = campBoard.areaSteps
        if type(areaSteps) == "table" and within then
            if JustLevel.BeginRangePass then
                JustLevel.BeginRangePass()
            end
            for i = 1, #areaSteps do
                if within(areaSteps[i], limit) then
                    if JustLevel.EndRangePass then
                        JustLevel.EndRangePass()
                    end
                    return true
                end
            end
            if JustLevel.EndRangePass then
                JustLevel.EndRangePass()
            end
        end
        return false
    end
    local step
    if JustLevelFilter and JustLevelFilter.TargetStep then
        step = JustLevelFilter.TargetStep(shown)
    elseif JustLevelFilter and JustLevelFilter.StepNeedsTarget and JustLevelFilter.StepNeedsTarget(shown and shown[1]) then
        step = shown[1]
    end
    if not step or not within then
        return false
    end
    if JustLevel.BeginRangePass then
        JustLevel.BeginRangePass()
    end
    local near = within(step, limit) and true or false
    if JustLevel.EndRangePass then
        JustLevel.EndRangePass()
    end
    return near
end

local function targetButtonCanTarget(button)
    if not button then
        return false
    end
    local shown = button.IsShown and button:IsShown()
    local enabled = true
    if button.IsEnabled then
        enabled = button:IsEnabled() and true or false
    end
    local typ = button.GetAttribute and button:GetAttribute("type") or nil
    return JustLevelUI.TargetRowCanTarget({
        shown = shown and true or false,
        enabled = enabled,
        type = typ,
    })
end

function card.clearTargetItem(row)
    if not row then
        return
    end
    row.itemId = nil
    row.itemName = nil
    if canMove(row) then
        if row.SetAttribute then
            row:SetAttribute("type", nil)
            row:SetAttribute("item", nil)
        end
        row:Hide()
    else
        secureDirty = true
    end
end

function card.armTargetItem(row, name)
    if not row then
        return false
    end
    if not canMove(row) then
        secureDirty = true
        return false
    end
    row:SetAttribute("type", "item")
    row:SetAttribute("item", name)
    return true
end

local function hideTargetItemRows()
    local itemsTitle = targetButtons.itemsTitle
    if itemsTitle then
        itemsTitle:Hide()
    end
    local itemRows = targetButtons.items
    if type(itemRows) ~= "table" then
        return
    end
    for i = 1, #itemRows do
        card.clearTargetItem(itemRows[i])
    end
end

-- Paint quest-item rows under Targets. Empty list hides the Items header the
-- same way a pane with no usable target rows stays down.
-- Item rows are SecureActionButtonTemplate. Show, hide, and item attributes
-- wait for combat to end the same way Targets macros do.
local function syncTargetItems(board)
    if not targetPane then
        return
    end
    local itemRows = targetButtons.items
    local itemsTitle = targetButtons.itemsTitle
    if type(itemRows) ~= "table" or not itemsTitle then
        return
    end
    local list
    if JustLevelData and JustLevelData.TargetPaneItems and JustLevelData.TargetPaneQuestIds then
        local paneBoard = board or campBoard
        local questIds = JustLevelData.TargetPaneQuestIds(shown, paneBoard)
        local itemSteps = JustLevelData.TargetPaneItemSteps and JustLevelData.TargetPaneItemSteps(shown, paneBoard)
        list = JustLevelData.TargetPaneItems(questIds, itemSteps)
    end
    if type(list) ~= "table" or #list == 0 then
        hideTargetItemRows()
        return
    end
    local limit = #itemRows
    if #list < limit then
        limit = #list
    end
    for i = 1, limit do
        local info = list[i]
        local row = itemRows[i]
        local id = info and tonumber(info.id)
        if row and id and id > 0 then
            local path = JustLevelFilter.ItemIcon and JustLevelFilter.ItemIcon(id)
            if not (JustLevelFilter.UsableItemIcon and JustLevelFilter.UsableItemIcon(path)) then
                path = "Interface\\Icons\\INV_Misc_QuestionMark"
            end
            row.icon:SetTexture(path)
            row.nameText:SetText(info.name or "Quest item")
            row.nameText:SetTextColor(chromeColor())
            local progress = JustLevelFilter.KillProgressText({
                cur = info.have,
                max = info.need,
            })
            if progress and progress ~= "" then
                row.countText:SetText(progress)
                row.countText:SetTextColor(1, 1, 1)
                row.countText:Show()
                row.nameText:ClearAllPoints()
                row.nameText:SetPoint("LEFT", 36, 0)
                row.nameText:SetPoint("RIGHT", row.countText, "LEFT", -8, 0)
            else
                row.countText:Hide()
                row.nameText:ClearAllPoints()
                row.nameText:SetPoint("LEFT", 36, 0)
                row.nameText:SetPoint("RIGHT", -8, 0)
            end
            row.itemId = id
            row.itemName = info.name
            -- Same secure item click as the floating Quest Pane use button.
            local useName = info.name
            if type(useName) ~= "string" or useName == "" then
                useName = "item:" .. tostring(id)
            end
            card.armTargetItem(row, useName)
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(row, rr, rg, rb, 1)
            if canMove(row) then
                row:Show()
            end
        elseif row then
            card.clearTargetItem(row)
        end
    end
    for i = limit + 1, #itemRows do
        card.clearTargetItem(itemRows[i])
    end
    itemsTitle:SetTextColor(chromeColor())
    itemsTitle:Show()
end

local function layoutTargets()
    if not targetPane then
        return
    end
    local anchorY = -LAYOUT.TARGET_TITLE_H - 4
    local usable = false
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button:IsShown() and not targetButtonCanTarget(button) then
            -- A protected Targets row Blizzard has disabled (or left unwired)
            -- is a dead shell. Hide it when combat allows instead of greying.
            if canMove(button) then
                button:SetAttribute("type", nil)
                button:SetAttribute("macrotext", nil)
                button:Hide()
            else
                secureDirty = true
            end
        end
        if targetButtonCanTarget(button) then
            usable = true
            if canMove(button) then
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", targetPane, "TOPLEFT", LAYOUT.TARGET_PANE_PAD, anchorY)
                button:SetPoint("TOPRIGHT", targetPane, "TOPRIGHT", -LAYOUT.TARGET_PANE_PAD, anchorY)
            end
            anchorY = anchorY - (button:GetHeight() or 36) - 4
        end
    end
    local itemsTitle = targetButtons.itemsTitle
    local itemRows = targetButtons.items
    local anyItem = false
    if type(itemRows) == "table" then
        for i = 1, #itemRows do
            if itemRows[i] and itemRows[i]:IsShown() then
                anyItem = true
                break
            end
        end
    end
    if anyItem and itemsTitle then
        itemsTitle:ClearAllPoints()
        itemsTitle:SetPoint("TOPLEFT", targetPane, "TOPLEFT", LAYOUT.TARGET_PANE_PAD, anchorY)
        itemsTitle:SetPoint("TOPRIGHT", targetPane, "TOPRIGHT", -LAYOUT.TARGET_PANE_PAD, anchorY)
        itemsTitle:Show()
        anchorY = anchorY - LAYOUT.TARGET_TITLE_H - 2
        for i = 1, #itemRows do
            local row = itemRows[i]
            if row and row:IsShown() then
                if canMove(row) then
                    row:ClearAllPoints()
                    row:SetPoint("TOPLEFT", targetPane, "TOPLEFT", LAYOUT.TARGET_PANE_PAD, anchorY)
                    row:SetPoint("TOPRIGHT", targetPane, "TOPRIGHT", -LAYOUT.TARGET_PANE_PAD, anchorY)
                end
                anchorY = anchorY - (row:GetHeight() or 32) - 4
            end
        end
    elseif itemsTitle then
        itemsTitle:Hide()
    end
    local contentH = JustLevelUI.TargetContentHeight(anchorY)
    targetPane.justLevelContentH = contentH
    local wantShown = JustLevelUI.TargetPaneShouldShow({
        hasUsableRow = usable,
        hasItemRows = anyItem,
        dbEnabled = db and db.enabled and true or false,
        questPaneShown = pane and pane:IsShown() and true or false,
        nearTarget = targetsNearPlayer(),
    })
    if canMove(targetPane) then
        -- A drag on the corner grip is already changing the size. Writing
        -- it here would snap the window back to the saved size.
        if not targetPane.justLevelSizing then
            local sw, sh = screenSize()
            local width = db and db.targetWidth
            local height = db and db.targetHeight
            local w, h = JustLevelUI.TargetPaneSize(width, height, contentH, sw, sh)
            local curW = targetPane:GetWidth() or 0
            local curH = targetPane:GetHeight() or 0
            if math.abs(curW - w) >= 1 or math.abs(curH - h) >= 1 then
                targetPane:SetSize(w, h)
            end
            local boundH = contentH
            if boundH > sh then
                boundH = sh
            end
            setFrameResizeBounds(targetPane, JustLevelUI.TargetMinWidth(), boundH)
        end
        if wantShown then
            targetPane:Show()
        else
            targetPane:Hide()
        end
    else
        local shown = targetPane:IsShown() and true or false
        if shown ~= wantShown then
            secureDirty = true
        end
    end
    if JustLevelGamepad and JustLevelGamepad.Refresh then
        JustLevelGamepad.Refresh(targetPane)
    end
end

function JustLevelUI.RefreshTargetItems()
    if combatLocked() then
        return
    end
    syncTargetItems(campBoard)
    layoutTargets()
end

function skip.rowsFit()
    local height = pane and pane:GetHeight() or 160
    -- Tabs, the subtitle, the resize grip, and a short quest list stay put.
    local room = height - 170
    if skip.share and skip.share.IsShown and skip.share:IsShown() then
        room = room - (skip.shareHeight or 22) - (skip.shareGap or 4)
    end
    local pitch = skip.rowH + skip.gap
    local fit = math.floor(room / pitch)
    if fit < 1 then
        fit = 1
    end
    if fit > skip.maxRows then
        fit = skip.maxRows
    end
    return fit
end

function skip.scrollBy(delta)
    if not skip.scroll then
        return
    end
    hideQuestMenu()
    local range = 0
    if skip.scroll.GetVerticalScrollRange then
        range = skip.scroll:GetVerticalScrollRange() or 0
    end
    local nextScroll = JustLevelFilter.ScrollBy(skip.scroll:GetVerticalScroll(), delta, range, skip.rowH + skip.gap)
    skip.scroll:SetVerticalScroll(nextScroll)
end

function skip.layout()
    if not skip.pane then
        return 0
    end
    if #skip.list == 0 then
        skip.pane:Hide()
        return 0
    end
    local fit = skip.rowsFit()
    if #skip.list < fit then
        fit = #skip.list
    end
    local view = fit * skip.rowH + (fit - 1) * skip.gap
    local height = skip.header + skip.pad + view + skip.pad
    skip.pane:SetHeight(height)
    skip.pane:ClearAllPoints()
    skip.pane:SetPoint("BOTTOMLEFT", pane, "BOTTOMLEFT", 8, skip.bottom)
    skip.pane:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -8, skip.bottom)
    if skip.pane.count then
        if #skip.list > fit then
            skip.pane.count:SetText(tostring(#skip.list))
            skip.pane.count:Show()
        else
            skip.pane.count:Hide()
        end
    end
    skip.pane:Show()
    if skip.content then
        local rowY = 0
        local pitch = skip.rowH + skip.gap
        for i = 1, #skip.rows do
            local row = skip.rows[i]
            if row:IsShown() then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", skip.content, "TOPLEFT", 0, -rowY)
                row:SetPoint("TOPRIGHT", skip.content, "TOPRIGHT", 0, -rowY)
                rowY = rowY + pitch
            end
        end
        local width = skip.scroll and skip.scroll:GetWidth() or 0
        if width < 1 and pane then
            width = (pane:GetWidth() or 0) - 28
        end
        if width < 1 then
            width = 1
        end
        skip.content:SetWidth(width)
        skip.content:SetHeight(math.max(1, rowY - skip.gap))
    end
    if skip.scroll then
        local parts = {}
        for i = 1, #skip.list do
            local step = skip.list[i]
            parts[i] = tostring((step and (step.questId or step.key)) or i)
        end
        local stamp = table.concat(parts, ",")
        if stamp ~= skip.stamp then
            skip.stamp = stamp
            skip.scroll:SetVerticalScroll(0)
        end
        if skip.scroll.GetVerticalScrollRange then
            local range = skip.scroll:GetVerticalScrollRange() or 0
            local cur = skip.scroll:GetVerticalScroll() or 0
            if cur > range then
                skip.scroll:SetVerticalScroll(range)
            elseif cur < 0 then
                skip.scroll:SetVerticalScroll(0)
            end
        end
    end
    return height
end

-- The quest item is a secure button stuck to the right of the quest log.
-- ClearAllPoints and SetPoint on it are protected in combat and raise
-- ADDON_ACTION_BLOCKED. A finished quest slides the log every frame, including
-- in combat. The anchor never changes, so a button already sitting there
-- needs no call. One that still needs that spot waits until combat ends.
-- IsProtected is not consulted: that button is secure because it was created
-- that way, and the return can be a secret the addon is not allowed to test.
function JustLevelUI.ItemButtonAnchorAction(anchor, inCombat)
    anchor = type(anchor) == "table" and anchor or {}
    local count = tonumber(anchor.count) or 0
    local x = tonumber(anchor.x) or 0
    local y = tonumber(anchor.y) or 0
    if count == 1 and anchor.sameParent and anchor.point == "TOPLEFT"
        and anchor.relativePoint == "TOPRIGHT"
        and math.abs(x - 8) < 0.5 and math.abs(y + 50) < 0.5 then
        return "keep"
    end
    if inCombat then
        return "defer"
    end
    return "place"
end

-- The quest item button shows that item's cooldown the way an action button
-- does: a radial sweep, and a countdown once the cooldown is long enough.
-- CooldownFrame_Set starts the sweep only when the item cooldown API reports
-- a start and a duration. Zero is not a cooldown. SetCooldown(0, 0) would
-- play the finished-cooldown flash, so that case only clears the sweep.
function JustLevelUI.ItemCooldownAction(start, duration, enable)
    if type(start) == "table" then
        local info = start
        if info.isActive == false or info.isEnabled == false or info.isEnabled == 0 then
            return "clear"
        end
        return JustLevelUI.ItemCooldownAction(info.startTime, info.duration, info.isEnabled)
    end
    if not enable or enable == 0 then
        return "clear"
    end
    start = tonumber(start)
    duration = tonumber(duration)
    if not start or not duration or start <= 0 or duration <= 0 then
        return "clear"
    end
    return "show"
end

function JustLevelUI.ReadItemCooldown(item)
    if item == nil or item == "" then
        return nil
    end
    if C_Item and type(C_Item.GetItemCooldown) == "function" then
        local ok, start, duration, enable = pcall(C_Item.GetItemCooldown, item)
        if ok and start ~= nil then
            return start, duration, enable
        end
    end
    if type(GetItemCooldown) == "function" then
        local ok, start, duration, enable = pcall(GetItemCooldown, item)
        if ok and start ~= nil then
            return start, duration, enable
        end
    end
    if C_Container and type(C_Container.GetItemCooldown) == "function" then
        local ok, start, duration, enable = pcall(C_Container.GetItemCooldown, item)
        if ok and start ~= nil then
            return start, duration, enable
        end
    end
    if C_Spell and type(C_Spell.GetItemCooldown) == "function" then
        local ok, info = pcall(C_Spell.GetItemCooldown, item)
        if ok and type(info) == "table" then
            if info.isActive == false then
                return 0, 0, false
            end
            return info.startTime, info.duration, info.isEnabled, info.modRate
        end
    end
    return nil
end

function JustLevelUI.ApplyItemCooldown(cooldown, start, duration, enable, modRate)
    local action = "clear"
    local ok, decided = pcall(JustLevelUI.ItemCooldownAction, start, duration, enable)
    if ok and decided == "show" then
        action = "show"
    end
    if not cooldown then
        return action
    end
    if action == "show" then
        if type(CooldownFrame_Set) == "function" then
            if type(modRate) == "number" then
                CooldownFrame_Set(cooldown, start, duration, enable, false, modRate)
            else
                CooldownFrame_Set(cooldown, start, duration, enable, false)
            end
        elseif type(cooldown.SetCooldown) == "function" then
            if type(modRate) == "number" then
                cooldown:SetCooldown(start, duration, modRate)
            else
                cooldown:SetCooldown(start, duration)
            end
        end
    elseif type(CooldownFrame_Clear) == "function" then
        CooldownFrame_Clear(cooldown)
    elseif type(cooldown.Clear) == "function" then
        cooldown:Clear()
    elseif type(cooldown.Hide) == "function" then
        cooldown:Hide()
    end
    return action
end

function JustLevelUI.RefreshItemCooldown()
    if not itemButton or not itemButton.cooldown then
        return
    end
    local item = itemButton.itemId
    if item == nil or item == "" then
        JustLevelUI.ApplyItemCooldown(itemButton.cooldown, 0, 0, false)
        return
    end
    local start, duration, enable, modRate = JustLevelUI.ReadItemCooldown(item)
    JustLevelUI.ApplyItemCooldown(itemButton.cooldown, start, duration, enable, modRate)
end

local function layout()
    if not pane then
        return
    end
    if card.paintLevelWarning then
        card.paintLevelWarning()
    end
    if card.paintSkillBanner then
        card.paintSkillBanner()
    end
    if card.paintStepBar then
        card.paintStepBar()
    end
    local anchorY = JustLevelUI.GuideListTop and JustLevelUI.GuideListTop(shownMeta) or -32
    if JustLevelUI.SyncDungeonShare then
        JustLevelUI.SyncDungeonShare(true)
    end
    local skipH = skip.layout()
    local bottom = 20
    if skip.share and skip.share.IsShown and skip.share:IsShown() then
        bottom = skip.bottom
    end
    if skipH > 0 then
        bottom = skip.bottom + skipH + 6
    end
    if JustLevelUI.ClearGuideSubtitle then
        JustLevelUI.ClearGuideSubtitle()
    end
    if JustLevelUI.FestiveLayoutHeader then
        JustLevelUI.FestiveLayoutHeader()
    end
    if questScroll then
        questScroll:ClearAllPoints()
        questScroll:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, anchorY)
        questScroll:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -26, bottom)
    end
    if questContent then
        local shownRows, heights, slots = card.shownRows, card.heights, card.slots
        local scratchCount = #shownRows
        if #heights > scratchCount then
            scratchCount = #heights
        end
        if #slots > scratchCount then
            scratchCount = #slots
        end
        for i = scratchCount, 1, -1 do
            shownRows[i] = nil
            heights[i] = nil
            slots[i] = nil
        end
        for i = 1, #rows do
            local row = rows[i]
            if row:IsShown() then
                shownRows[#shownRows + 1] = row
                heights[#heights + 1] = row:GetHeight() or 0
                slots[#slots + 1] = row.slot
            end
        end
        local hopRow = JustLevelFlights and JustLevelFlights.HopRow and JustLevelFlights.HopRow()
        if hopRow and hopRow.IsShown and hopRow:IsShown() then
            local count = #shownRows
            for n = count, 1, -1 do
                shownRows[n + 1] = shownRows[n]
                heights[n + 1] = heights[n]
                slots[n + 1] = slots[n]
            end
            shownRows[1] = hopRow
            heights[1] = hopRow:GetHeight() or 36
            slots[1] = hopRow.slot
        end
        local tops, endY = JustLevelUI.RowTops(heights, 4, slots)
        for i = 1, #shownRows do
            local row = shownRows[i]
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", questContent, "TOPLEFT", 0, tops[i])
            row:SetPoint("TOPRIGHT", questContent, "TOPRIGHT", 0, tops[i])
        end
        local width = questScroll and questScroll:GetWidth() or 0
        if width < 1 then
            width = 1
        end
        questContent:SetWidth(width)
        questContent:SetHeight(math.max(1, -(endY or -2)))
        updateQuestScroll()
    end
    if itemButton then
        local point, relativeTo, relativePoint, x, y
        local count = 0
        if itemButton.GetPoint then
            point, relativeTo, relativePoint, x, y = itemButton:GetPoint(1)
        end
        if itemButton.GetNumPoints then
            count = itemButton:GetNumPoints() or 0
        elseif point then
            count = 1
        end
        local sameParent = relativeTo == pane
        if not sameParent and type(relativeTo) == "string" and pane and pane.GetName then
            sameParent = relativeTo == pane:GetName()
        end
        local action = JustLevelUI.ItemButtonAnchorAction({
            count = count,
            sameParent = sameParent,
            point = point,
            relativePoint = relativePoint,
            x = x,
            y = y,
        }, combatLocked())
        if action == "place" then
            itemButton:ClearAllPoints()
            itemButton:SetPoint("TOPLEFT", pane, "TOPRIGHT", 8, -50)
        elseif action == "defer" then
            secureDirty = true
        end
    end
    layoutTargets()
end

function JustLevelUI.Relayout()
    layout()
end

-- Stretch the quest list to the new pane size without re-wrapping rows,
-- rebuilding tabs, or laying out Targets / festive chrome. Hung on
-- JustLevelUI / card so this file stays under Lua 5.1's 200 locals.
card.paneSizePending = false

function JustLevelUI.CheapPaneReflow()
    if not pane or not questScroll then
        return
    end
    if card.paintLevelWarning then
        card.paintLevelWarning()
    end
    if card.paintSkillBanner then
        card.paintSkillBanner()
    end
    if card.paintStepBar then
        card.paintStepBar()
    end
    local anchorY = JustLevelUI.GuideListTop and JustLevelUI.GuideListTop(shownMeta) or -32
    local bottom = 20
    if skip.share and skip.share.IsShown and skip.share:IsShown() then
        bottom = skip.bottom or 20
    end
    if skip.pane and skip.pane.IsShown and skip.pane:IsShown() then
        local skipH = skip.pane:GetHeight() or 0
        if skipH > 0 then
            bottom = (skip.bottom or 20) + skipH + 6
        end
    end
    questScroll:ClearAllPoints()
    questScroll:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, anchorY)
    questScroll:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -26, bottom)
    if questContent then
        local width = questScroll:GetWidth() or 0
        if width < 1 then
            width = 1
        end
        questContent:SetWidth(width)
    end
end

function JustLevelUI.FlushPaneSizeLayout()
    card.paneSizePending = false
    if JustLevelUI.RefreshDetailWraps then
        JustLevelUI.RefreshDetailWraps()
    end
    layout()
    if refreshTabs then
        refreshTabs()
    end
end

function JustLevelUI.RequestPaneSizeLayout(sizing)
    local action = JustLevelUI.PaneSizeChangedAction(sizing, card.paneSizePending)
    if action == "cheap" then
        JustLevelUI.CheapPaneReflow()
        card.paneSizePending = true
        return
    end
    if action == "skip" then
        return
    end
    card.paneSizePending = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if pane and pane.justLevelSizing then
                return
            end
            JustLevelUI.FlushPaneSizeLayout()
        end)
    else
        JustLevelUI.FlushPaneSizeLayout()
    end
end

local function livingName(name)
    if not name or not UnitExists or not UnitExists("target") or not UnitName then
        return false
    end
    if UnitIsDead and UnitIsDead("target") then
        return false
    end
    return JustLevelUI.UnitNameMatches(UnitName("target"), name)
end

local function killPressMacro(name)
    -- Already on that living name: keep so /targetexact can take the next.
    -- Otherwise clear first so a miss cannot skull the previous hostile.
    return JustLevelFilter.HostileTargetMacro(name, livingName(name) or nil)
end

local function portraitInset(button)
    local face = button.portrait and button.portrait:IsShown()
    if not face and button.model and button.model:IsShown() then
        face = true
    end
    if face then
        return (button:GetHeight() or 36) + 6
    end
    return nil
end

-- UnitName can return a secret string in instances while this addon is on
-- the stack. Comparing a secret throws, and tostring() of a secret stays
-- secret, so that still cannot be compared. canaccessvalue says whether
-- this addon may operate on it; an unreadable name is not a match. The
-- compare itself stays in pcall so a client without that check still
-- fails closed instead of crashing RefreshKillWindow.
function JustLevelUI.UnitNameMatches(seen, want)
    if type(want) ~= "string" or want == "" or not seen then
        return false
    end
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, seen)
        if not allowed or not readable then
            return false
        end
    end
    local compared, matched = pcall(function()
        return seen == want
    end)
    return compared and matched == true
end

-- Plain UnitName text when Forever lets this addon read it. nil when the
-- value is missing or secret. Use before table keys or any == compare.
function JustLevelUI.ReadableUnitName(seen)
    if not seen then
        return nil
    end
    if type(canaccessvalue) == "function" then
        local allowed, readable = pcall(canaccessvalue, seen)
        if not allowed or not readable then
            return nil
        end
    end
    local ok, plain = pcall(function()
        if type(seen) ~= "string" or seen == "" then
            return nil
        end
        return seen
    end)
    if not ok then
        return nil
    end
    return plain
end

-- Target rows are secure buttons, so SetHeight is blocked in combat. A
-- portrait refresh still runs then. The same height needs no call. A
-- different height waits until combat ends. The name can still move.
function JustLevelUI.TargetHeightAction(current, want, inCombat)
    want = tonumber(want)
    if not want then
        return "keep"
    end
    current = tonumber(current)
    if current and math.abs(current - want) < 1 then
        return "keep"
    end
    if inCombat then
        return "defer"
    end
    return "resize"
end

local function placeTargetHeight(button, height)
    local action = JustLevelUI.TargetHeightAction(button:GetHeight(), height, combatLocked())
    if action == "resize" then
        button:SetHeight(height)
    elseif action == "defer" then
        secureDirty = true
    end
end

local function layoutTargetText(button, kill, progress, done)
    button.nameText:ClearAllPoints()
    button.actionText:ClearAllPoints()
    button.countText:ClearAllPoints()
    button.countText:SetPoint("RIGHT", -8, 0)
    button.nameText:SetJustifyH("LEFT")
    button.nameText:SetWordWrap(false)
    if kill then
        placeTargetHeight(button, 32)
        button.icon:SetSize(22, 22)
        button.icon:SetTexture(LAYOUT.TARGET_ICON)
        local inset = portraitInset(button)
        if inset then
            button.icon:Hide()
            local width = button:GetHeight() or 32
            button.portrait:SetWidth(width)
            if button.model and button.model:IsShown() then
                button.model:SetWidth(width - 6)
            end
        else
            button.icon:Show()
        end
        button.nameText:SetTextColor(chromeColor())
        button.nameText:SetPoint("LEFT", inset or 34, 0)
        if progress and progress ~= "" then
            button.countText:SetText(progress)
            button.countText:Show()
            if done then
                button.countText:SetTextColor(0.55, 0.55, 0.55)
            else
                button.countText:SetTextColor(1, 1, 1)
            end
            button.nameText:SetPoint("RIGHT", button.countText, "LEFT", -8, 0)
        else
            button.countText:Hide()
            button.nameText:SetPoint("RIGHT", -8, 0)
        end
        button.actionText:Hide()
        return
    end
    placeTargetHeight(button, 36)
    button.icon:SetSize(24, 24)
    button.nameText:SetTextColor(chromeColor())
    local inset = portraitInset(button)
    if inset then
        button.icon:Hide()
        local width = button:GetHeight() or 36
        button.portrait:SetWidth(width)
        if button.model and button.model:IsShown() then
            button.model:SetWidth(width - 6)
        end
    elseif button.npcIcon then
        button.icon:SetTexture(button.npcIcon)
        button.icon:Show()
    end
    button.nameText:SetPoint("LEFT", inset or 36, 6)
    button.nameText:SetPoint("RIGHT", -8, 6)
    button.actionText:SetPoint("LEFT", inset or 36, -8)
    button.actionText:SetPoint("RIGHT", -8, -8)
    button.actionText:SetTextColor(0.55, 0.55, 0.55)
    button.actionText:Show()
    button.countText:Hide()
end

local function clearKillRow(button)
    button.mode = nil
    button.killName = nil
    button.rowName = nil
    button.killProgress = nil
    button.killDone = nil
    button.npcIcon = nil
    button.npcId = nil
end

local function unitForPortrait(name, prefer)
    if type(name) ~= "string" or name == "" or not UnitExists or not UnitName then
        return nil
    end
    if type(prefer) == "string" and prefer:match("^nameplate%d+$") and UnitExists(prefer)
        and JustLevelUI.UnitNameMatches(UnitName(prefer), name) then
        return prefer
    end
    if UnitExists("target") and JustLevelUI.UnitNameMatches(UnitName("target"), name) then
        return "target"
    end
    if UnitExists("mouseover") and JustLevelUI.UnitNameMatches(UnitName("mouseover"), name) then
        return "mouseover"
    end
    for i = 1, 40 do
        local unit = card.plates[i]
        if UnitExists(unit) and JustLevelUI.UnitNameMatches(UnitName(unit), name) then
            return unit
        end
    end
    return nil
end

-- A live unit draws the face directly. The Wago table supplies the display
-- id when the unit is gone. A display seen on this account fills a gap in
-- that table. Questie npc ids (and the client model for that id) paint a
-- kill or talk row before a click; click is only for ids with no model data.
local function portraitDisplay(name, npcId)
    if JustLevelFilter and JustLevelFilter.WagoDisplay then
        local listed = JustLevelFilter.WagoDisplay(npcId)
        if listed then
            return listed
        end
    end
    if JustLevel and JustLevel.LookupPortrait then
        local known = JustLevel.LookupPortrait(name, npcId)
        if known and known.display then
            return known.display
        end
        if known and known.npc and JustLevelFilter and JustLevelFilter.WagoDisplay then
            return JustLevelFilter.WagoDisplay(known.npc)
        end
    end
    return nil
end

function card.portraitNpc(creatureName, id)
    id = tonumber(id)
    if id and id > 0 then
        return id
    end
    if JustLevel and JustLevel.LookupPortrait then
        local known = JustLevel.LookupPortrait(creatureName, id)
        if known and known.npc then
            return known.npc
        end
    end
    return nil
end

local function zoomPortraitModel(model)
    if model and model.SetPortraitZoom then
        pcall(model.SetPortraitZoom, model, 0.8)
    end
end

-- Animated Targets face. Live units use SetUnit (SetCreature alone is often a
-- blank mesh on Forever until the creature is cached). Questie npc ids use
-- SetCreature, optionally with a Wago/account display id. Display-only rows
-- use SetDisplayInfo.
function card.showCreature(button, npc, unit, display)
    local model = button.model
    if not model then
        return false
    end
    npc = tonumber(npc)
    if npc and npc <= 0 then
        npc = nil
    end
    display = tonumber(display)
    if display and display <= 0 then
        display = nil
    end
    if type(unit) ~= "string" or unit == "" or not UnitExists or not UnitExists(unit) then
        unit = nil
    end
    if not npc and not unit and not display then
        return false
    end

    local same = model:IsShown()
        and button.modelNpc == npc
        and button.modelUnit == unit
        and button.modelDisplay == display
    if same then
        return true
    end

    local painted = false
    model:Show()
    if unit and type(model.SetUnit) == "function" then
        local ok, success = pcall(model.SetUnit, model, unit)
        painted = ok and success ~= false
    end
    if not painted and npc and type(model.SetCreature) == "function" then
        local ok
        if display then
            ok = pcall(model.SetCreature, model, npc, display)
        else
            ok = pcall(model.SetCreature, model, npc)
        end
        painted = ok and true or false
    end
    if not painted and display and type(model.SetDisplayInfo) == "function" then
        local ok = pcall(model.SetDisplayInfo, model, display)
        painted = ok and true or false
    end
    if not painted then
        model:Hide()
        button.modelNpc = nil
        button.modelUnit = nil
        button.modelDisplay = nil
        return false
    end
    button.modelNpc = npc
    button.modelUnit = unit
    button.modelDisplay = display
    zoomPortraitModel(model)
    model:Show()
    return true
end

function card.hideCreature(button)
    if button.model then
        button.model:Hide()
    end
    button.modelNpc = nil
    button.modelUnit = nil
    button.modelDisplay = nil
end

function card.faceShown(button)
    local portrait = button.portrait
    if portrait and portrait:IsShown() then
        return true
    end
    return button.model and button.model:IsShown() and true or false
end

local function applyPortrait(button, name, unit, npcId)
    local portrait = button.portrait
    if not portrait then
        return
    end
    local was = card.faceShown(button)
    local show = false
    -- Live units still fill the account portrait cache (display id for later).
    if unit and UnitExists and UnitExists(unit) and JustLevel and JustLevel.NotePortrait then
        JustLevel.NotePortrait(name, unit, npcId)
    end
    local npc = card.portraitNpc(name, npcId)
    -- Resolve display from the npc id that will drive SetCreature, not only
    -- the row's raw id, so a name→npc cache fill still finds Wago / face data.
    local display = portraitDisplay(name, npc or npcId)
    -- Forever paints SetPortraitTexture as a flat 2D face when the row's
    -- unit is "target". Prefer the animated PlayerModel for every row:
    -- SetUnit for a live nameplate/target, else SetCreature / SetDisplayInfo.
    if card.showCreature(button, npc, unit, display) then
        portrait:Hide()
        button.portraitName = name
        button.portraitUnit = unit
        button.portraitDisplay = nil
        show = true
    else
        if unit and button.portraitUnit == unit and button.portraitName == name and portrait:IsShown() then
            show = true
        elseif unit and UnitExists and UnitExists(unit) and SetPortraitTexture then
            portrait:SetVertexColor(1, 1, 1, 1)
            local ok = pcall(SetPortraitTexture, portrait, unit)
            show = ok and true or false
            if show then
                button.portraitDisplay = nil
                button.portraitUnit = unit
            end
        end
        if not show and SetPortraitTextureFromCreatureDisplayID and display then
            if button.portraitDisplay == display and portrait:IsShown() then
                show = true
            else
                portrait:SetVertexColor(1, 1, 1, 1)
                local ok = pcall(SetPortraitTextureFromCreatureDisplayID, portrait, display)
                show = ok and true or false
                if show then
                    button.portraitDisplay = display
                end
            end
        end
        if show then
            portrait:Show()
            card.hideCreature(button)
            button.portraitName = name
            if not unit then
                button.portraitUnit = nil
            end
        elseif button.portraitName == name and was then
            show = true
        else
            portrait:Hide()
            card.hideCreature(button)
            button.portraitName = nil
            button.portraitDisplay = nil
            button.portraitUnit = nil
        end
    end
    if was == card.faceShown(button) then
        if show then
            portrait:SetWidth(button:GetHeight() or 36)
            if button.model and button.model:IsShown() then
                button.model:SetWidth((button:GetHeight() or 36) - 6)
            end
        end
        return
    end
    if button.mode == "kill" then
        layoutTargetText(button, true, button.killProgress, button.killDone)
    elseif button:IsShown() then
        layoutTargetText(button, false)
    end
end

local function refreshTargetPortraits(board)
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if not button:IsShown() then
            if button.portrait then
                button.portrait:Hide()
            end
            if button.model then
                button.model:Hide()
            end
            button.modelNpc = nil
            button.modelUnit = nil
            button.modelDisplay = nil
            button.portraitName = nil
            button.portraitDisplay = nil
            button.portraitUnit = nil
        else
            local name = JustLevelUI.TargetPaneRowName(button)
            local row = board and name and board.byName and board.byName[name]
            applyPortrait(button, name, unitForPortrait(name, row and row.unit), button.npcId)
        end
    end
end

function card.boardMatches(board)
    if killSigCache == nil then
        return false
    end
    local snap = card.killSnap
    if not board or not board.inArea then
        return snap.away == true
    end
    local names = board.names or {}
    if snap.away or snap.count ~= #names then
        return false
    end
    local progressByName = board.progressByName or {}
    local doneByName = board.doneByName or {}
    for i = 1, #names do
        local name = names[i]
        if snap.names[i] ~= name then
            return false
        end
        if snap.progress[name] ~= (progressByName[name] or "") then
            return false
        end
        if snap.done[name] ~= (doneByName[name] and true or false) then
            return false
        end
    end
    return true
end

function card.rememberBoard(board)
    local snap = card.killSnap
    for key in pairs(snap.progress) do
        snap.progress[key] = nil
    end
    for key in pairs(snap.done) do
        snap.done[key] = nil
    end
    for i = #snap.names, 1, -1 do
        snap.names[i] = nil
    end
    if not board or not board.inArea then
        snap.away = true
        snap.count = 0
    else
        snap.away = false
        local names = board.names or {}
        local progressByName = board.progressByName or {}
        local doneByName = board.doneByName or {}
        snap.count = #names
        for i = 1, #names do
            local name = names[i]
            snap.names[i] = name
            snap.progress[name] = progressByName[name] or ""
            snap.done[name] = doneByName[name] and true or false
        end
    end
    killSigCache = true
end

function card.portraitsStale(board)
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button:IsShown() then
            local name = JustLevelUI.TargetPaneRowName(button)
            local row = board and name and board.byName and board.byName[name]
            local unit = unitForPortrait(name, row and row.unit)
            if button.portraitUnit ~= unit or button.portraitName ~= name then
                return true
            end
            local npc = card.portraitNpc(name, button.npcId)
            local display = portraitDisplay(name, npc or button.npcId)
            -- Model path when a live unit, Questie npc, or display id can drive
            -- PlayerModel. Flat textures are only the fallback after that fails.
            if npc or display or unit then
                if button.model and button.model:IsShown() then
                    if button.modelUnit ~= unit then
                        return true
                    end
                    if not unit and npc and button.modelNpc ~= npc then
                        return true
                    end
                    if not unit and not npc and display and button.modelDisplay ~= display then
                        return true
                    end
                elseif button.portrait and button.portrait:IsShown() then
                    if unit then
                        if button.portraitUnit ~= unit then
                            return true
                        end
                    elseif display then
                        if button.portraitDisplay ~= display then
                            return true
                        end
                    else
                        return true
                    end
                else
                    return true
                end
            elseif card.faceShown(button) then
                return true
            end
        end
    end
    return false
end

local function paintKillCounts(board)
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button.mode == "kill" and button.killName then
            local text = board and board.progressByName and board.progressByName[button.killName]
            text = text or button.killProgress or ""
            local done = board and board.doneByName and board.doneByName[button.killName]
            if done == nil then
                done = button.killDone
            end
            if button.countText and text ~= "" then
                button.countText:SetText(text)
                button.countText:SetTextColor(done and 0.55 or 1, done and 0.55 or 1, done and 0.55 or 1)
            end
        end
    end
end

function JustLevelUI.PaintTargetSelection()
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button:IsShown() then
            local selected = false
            if button.mode == "kill" and button.killName then
                selected = livingName(button.killName)
            else
                local name = JustLevelUI.TargetPaneRowName(button)
                selected = UnitName and JustLevelUI.UnitNameMatches(UnitName("target"), name)
            end
            if selected then
                local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), true)
                paint(button, rr, rg, rb, 1)
            else
                local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
                paint(button, rr, rg, rb, 1)
            end
        end
    end
end

local function applySecure()
    if combatLocked() then
        secureDirty = true
        -- Secure buttons wait. The quest list and the skipped panel do not.
        layout()
        return
    end
    secureDirty = false
    if not db or not db.enabled then
        for i = 1, #targetButtons do
            clearKillRow(targetButtons[i])
            targetButtons[i]:Hide()
        end
        hideTargetItemRows()
        if itemButton then
            itemButton.itemId = nil
            JustLevelUI.RefreshItemCooldown()
            itemButton:Hide()
        end
        if targetPane then
            targetPane:Hide()
        end
        campBoard = nil
        killSigCache = nil
        syncCycleTarget({})
        return
    end
    local step
    if JustLevelFilter.TargetStep then
        step = JustLevelFilter.TargetStep(shown)
    elseif JustLevelFilter.StepNeedsTarget and JustLevelFilter.StepNeedsTarget(shown and shown[1]) then
        step = shown[1]
    end
    local board
    -- Quest Pane counts come from the live step. Rebuild Targets from those
    -- same counts so a finished 6/6 does not keep 5/6 click rows.
    if JustLevel and JustLevel.RefreshCampProgress then
        board = JustLevel.RefreshCampProgress(shown)
    elseif JustLevel and JustLevel.campSteps == shown then
        board = JustLevel.campBoard
    elseif JustLevel and JustLevel.CampTargetBoard then
        board = JustLevel.CampTargetBoard(shown)
        if JustLevel.PublishCamp then
            JustLevel.PublishCamp(board, shown)
        end
    end
    campBoard = board
    if board and board.inArea then
        local names = board.names or {}
        local cycleRows = {}
        for i = 1, #names do
            cycleRows[i] = { name = names[i], kill = true }
        end
        syncCycleTarget(cycleRows)
        local visible = {}
        for i = 1, #targetButtons do
            local name = names[i]
            if name and JustLevelFilter.HostileTargetMacro(name) then
                visible[#visible + 1] = name
            end
        end
        local labels = JustLevelUI.TargetPaneLabels(visible)
        local labelIndex = 0
        for i = 1, #targetButtons do
            local button = targetButtons[i]
            local name = names[i]
            local macro = name and JustLevelFilter.HostileTargetMacro(name) or nil
            if name and macro then
                labelIndex = labelIndex + 1
                button:SetAttribute("type", "macro")
                button:SetAttribute("macrotext", macro)
                local progress = board.progressByName and board.progressByName[name]
                local done = board.doneByName and board.doneByName[name]
                button.mode = "kill"
                button.npcIcon = nil
                button.npcId = board.npcIdByName and board.npcIdByName[name]
                button.killName = name
                button.rowName = name
                button.killProgress = progress
                button.killDone = done
                button.nameText:SetText(labels[labelIndex] or name)
                layoutTargetText(button, true, progress, done)
                button:Show()
            else
                clearKillRow(button)
                button:SetAttribute("type", nil)
                button:SetAttribute("macrotext", nil)
                button:Hide()
            end
        end
    else
        local wants = step and step.targets and (
            step.kind == "kill" or step.kind == "item" or step.kind == "talk" or step.kind == "pickup" or step.kind == "turnin"
            or step.kind == "train" or step.kind == "buy" or step.kind == "use" or step.kind == "escort"
            or step.kind == "flight" or step.kind == "boat" or step.kind == "hearth"
        )
        local cycleRows = {}
        local visible = {}
        for i = 1, #targetButtons do
            local target = wants and step.targets[i] or nil
            local macro
            if target and target.name then
                if JustLevelFilter.IsMobCamp(step.kind) then
                    macro = JustLevelFilter.HostileTargetMacro(target.name)
                else
                    macro = JustLevelFilter.NpcTargetMacro(target.name)
                end
            end
            if macro then
                visible[#visible + 1] = target.name
            end
        end
        local labels = JustLevelUI.TargetPaneLabels(visible)
        local labelIndex = 0
        for i = 1, #targetButtons do
            local button = targetButtons[i]
            local target = wants and step.targets[i] or nil
            clearKillRow(button)
            local macro
            if target and target.name then
                if JustLevelFilter.IsMobCamp(step.kind) then
                    macro = JustLevelFilter.HostileTargetMacro(target.name)
                else
                    macro = JustLevelFilter.NpcTargetMacro(target.name)
                end
            end
            if macro then
                labelIndex = labelIndex + 1
                button:SetAttribute("type", "macro")
                button:SetAttribute("macrotext", macro)
                button.npcIcon = target.icon
                button.npcId = target.npcId
                button.rowName = target.name
                button.nameText:SetText(labels[labelIndex] or target.name)
                local action = "Talk"
                if step.kind == "kill" then
                    action = "Kill"
                elseif step.kind == "item" then
                    action = "Collect"
                elseif step.kind == "turnin" then
                    action = "Turn in"
                elseif step.kind == "pickup" then
                    action = "Pick up"
                elseif step.kind == "buy" then
                    action = "Buy"
                elseif step.kind == "train" then
                    action = "Train"
                elseif step.kind == "use" then
                    action = "Use"
                elseif step.kind == "escort" then
                    action = "Escort"
                elseif step.kind == "flight" then
                    action = "Flight"
                elseif step.kind == "boat" then
                    action = "Boat"
                elseif step.kind == "hearth" then
                    action = "Hearth"
                end
                button.actionText:SetText(action)
                layoutTargetText(button, false)
                cycleRows[#cycleRows + 1] = {
                    name = target.name,
                    kill = JustLevelFilter.IsMobCamp(step.kind) and true or false,
                }
                if target.icon then
                    button.icon:SetTexture(target.icon)
                    button.icon:Show()
                else
                    button.icon:Hide()
                end
                button:Show()
            else
                button:SetAttribute("type", nil)
                button:SetAttribute("macrotext", nil)
                button:Hide()
            end
        end
        syncCycleTarget(cycleRows)
    end
    JustLevelUI.PaintTargetSelection()
    refreshTargetPortraits(board)
    card.rememberBoard(board)
    syncTargetItems(board)
    if itemButton then
        if step and step.item and step.item.name then
            itemButton:SetAttribute("type", "item")
            itemButton:SetAttribute("item", step.item.name)
            itemButton.itemId = step.item.id or step.item.name
            local icon = JustLevelFilter.ItemIcon and JustLevelFilter.ItemIcon(step.item.id)
            itemButton.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            itemButton:Show()
            JustLevelUI.RefreshItemCooldown()
        else
            itemButton.itemId = nil
            JustLevelUI.RefreshItemCooldown()
            itemButton:Hide()
        end
    end
    layout()
end

function JustLevelUI.ApplySecure()
    applySecure()
end

function JustLevelUI.SecurePending()
    return secureDirty
end

function JustLevelUI.ApplyPaneVisibility()
    applyPaneVisibility()
end

function JustLevelUI.PaneVisibilityPending()
    return paneVisibilityDirty
end

function JustLevelUI.SetTargetIcon(name, texture)
    local step = shown[1]
    if not step or step.skipped or not step.targets or not texture then
        return
    end
    for i = 1, #step.targets do
        if step.targets[i].name == name then
            step.targets[i].icon = texture
        end
    end
    if not (InCombatLockdown and InCombatLockdown()) then
        applySecure()
    end
end

function JustLevelUI.RefreshTargetState()
    if combatLocked() then
        return
    end
    JustLevelUI.PaintTargetSelection()
end

local function rangeLabel(step)
    if not step or step.skipped or not JustLevel or not JustLevel.StepYards then
        return nil
    end
    return JustLevelFilter.FormatRange(JustLevel.StepYards(step))
end

-- Distance sits in the right-hand corner. Kind sits to its left, and XP sits under the kind.
-- A card with several objectives pins that column to the top so the lines can stack.
local function placeRange(row, yards)
    row.range:ClearAllPoints()
    row.kind:ClearAllPoints()
    row.xp:ClearAllPoints()
    local multi = (row.objectiveLines or 1) > 1
    if yards and yards ~= "" then
        row.range:SetText(yards)
        row.range:Show()
        if multi then
            row.range:SetPoint("TOPRIGHT", -6, -6)
        else
            row.range:SetPoint("RIGHT", -6, 6)
        end
        row.kind:SetPoint("RIGHT", row.range, "LEFT", -8, 0)
    else
        row.range:SetText("")
        row.range:Hide()
        if multi then
            row.kind:SetPoint("TOPRIGHT", -6, -6)
        else
            row.kind:SetPoint("RIGHT", -6, 6)
        end
    end
    row.xp:SetPoint("TOPRIGHT", row.kind, "BOTTOMRIGHT", 0, multi and -1 or -2)
    if multi and row.detail and row.textLeft and JustLevelUI.ObjectiveInset then
        row.detail:ClearAllPoints()
        row.detail:SetPoint("TOPLEFT", row, "TOPLEFT", row.textLeft, -20)
        row.detail:SetPoint("TOPRIGHT", row, "TOPRIGHT", JustLevelUI.ObjectiveInset(row), -20)
        row.detail:SetJustifyV("TOP")
        row.detail:SetWordWrap(true)
    end
end

-- Ride steps announce the landing zone. Other steps use the pin map.
function JustLevelUI.StepDestMap(step)
    if type(step) ~= "table" then
        return nil
    end
    if step.ride and tonumber(step.arriveMap) then
        return tonumber(step.arriveMap)
    end
    return tonumber(step.map)
end

function JustLevelUI.ZoneName(mapId)
    local zoneMap = JustLevelFilter.ZoneMap and JustLevelFilter.ZoneMap(mapId) or tonumber(mapId)
    if not zoneMap then
        return nil
    end
    local info = JustLevelFilter.MapInfo and JustLevelFilter.MapInfo(zoneMap)
    if type(info) == "table" and type(info.name) == "string" then
        local ok, plain = pcall(function()
            if info.name ~= "" then
                return info.name
            end
        end)
        if ok and plain then
            return plain, zoneMap
        end
    end
    return nil, zoneMap
end

-- Display rows for the quest list. Zone headers sit in front of the first
-- step that leaves the zone the player is in, and again when a later step
-- crosses into another zone. Headers are not quest steps.
function JustLevelUI.ListedGuideRows(steps, playerMap, hide)
    local listed = {}
    hide = type(hide) == "table" and hide or nil
    local lastMap = playerMap and (JustLevelFilter.ZoneMap(playerMap) or tonumber(playerMap)) or nil
    local lastKnown = lastMap ~= nil
    for i = 1, #(steps or {}) do
        local step = steps[i]
        if type(step) == "table" and not (hide and hide[step]) then
            local destRaw = JustLevelUI.StepDestMap(step)
            local dest = destRaw and (JustLevelFilter.ZoneMap(destRaw) or destRaw) or nil
            if dest and lastKnown and not JustLevelFilter.SameZone(dest, lastMap) then
                local name, zoneMap = JustLevelUI.ZoneName(dest)
                if name then
                    listed[#listed + 1] = {
                        zone = true,
                        kind = "zone",
                        map = zoneMap or dest,
                        title = name,
                    }
                end
                lastMap = dest
            elseif dest then
                lastMap = dest
                lastKnown = true
            end
            listed[#listed + 1] = { stepIndex = i, step = step }
        end
    end
    return listed
end

function card.stepOnRow(index)
    local entry = card.listed and card.listed[index]
    if not entry or entry.zone then
        return nil
    end
    return entry.step
end

-- True when the player is standing in the zone a header announced.
function JustLevelUI.PlayerEnteredZone(announcedMap, playerMap)
    announcedMap = tonumber(announcedMap)
    playerMap = tonumber(playerMap)
    if not announcedMap or not playerMap then
        return false
    end
    local announced = JustLevelFilter.ZoneMap(announcedMap) or announcedMap
    local here = JustLevelFilter.ZoneMap(playerMap) or playerMap
    return JustLevelFilter.SameZone(announced, here)
end

function card.noteAnnouncedZone()
    card.announcedZone = nil
    local listed = card.listed
    if type(listed) ~= "table" then
        return
    end
    for i = 1, #listed do
        local entry = listed[i]
        if entry and entry.zone and not entry.arrive then
            card.announcedZone = { map = entry.map, title = entry.title }
            return
        end
    end
end

-- Keep the announced zone card on the list long enough to flash and fade
-- after the player walks or lands in that zone.
function card.holdArrivedZone(playerMap)
    local announced = card.announcedZone
    if announced and JustLevelUI.PlayerEnteredZone(announced.map, playerMap) and not card.zoneArrive then
        card.zoneArrive = { map = announced.map, title = announced.title }
        card.zoneArriveFresh = true
        local serial = (card.zoneArriveSerial or 0) + 1
        card.zoneArriveSerial = serial
        local hold = JustLevelUI.CompleteSequenceDuration and JustLevelUI.CompleteSequenceDuration()
        if C_Timer and C_Timer.After and type(hold) == "number" and hold > 0 then
            C_Timer.After(hold, function()
                if card.zoneArriveSerial ~= serial then
                    return
                end
                card.zoneArrive = nil
                card.zoneArriveFresh = nil
                if JustLevelUI.Show and shown then
                    JustLevelUI.Show(shown, shownMeta)
                end
            end)
        end
    elseif card.zoneArrive and playerMap and not JustLevelUI.PlayerEnteredZone(card.zoneArrive.map, playerMap) then
        card.zoneArrive = nil
        card.zoneArriveFresh = nil
        card.zoneArriveSerial = (card.zoneArriveSerial or 0) + 1
    end
    if not card.zoneArrive then
        return
    end
    local first = card.listed[1]
    if first and first.zone and first.arrive and first.map == card.zoneArrive.map then
        return
    end
    local held = {
        {
            zone = true,
            arrive = true,
            kind = "zone",
            map = card.zoneArrive.map,
            title = card.zoneArrive.title,
        },
    }
    for i = 1, #card.listed do
        held[#held + 1] = card.listed[i]
    end
    card.listed = held
end

function JustLevelUI.RefreshRanges()
    if not pane or not db or not db.enabled or not pane:IsShown() then
        return
    end
    if JustLevel and JustLevel.BeginRangePass then
        JustLevel.BeginRangePass()
    end
    for i = 1, #shown do
        local step = shown[i]
        local row = card.rowForStep[i] or rows[i]
        if step and row and row:IsShown() and not step.skipped then
            local yards = rangeLabel(step)
            local want = yards or ""
            if row.range:GetText() ~= want or row.range:IsShown() ~= (want ~= "") then
                placeRange(row, yards)
            end
        end
    end
    if JustLevel and JustLevel.EndRangePass then
        JustLevel.EndRangePass()
    end
end

local function rowBasePaint(index)
    if index == 1 then
        local r, g, b = JustLevelUI.ThemeRowWash(themeKey(), true)
        return r, g, b, 1
    end
    local r, g, b = JustLevelUI.ThemeRowWash(themeKey(), false)
    return r, g, b, 1
end

-- Guide buy prices we added. Hung on card so this file stays under Lua 5.1's 200 locals.
-- Gold and silver use the same colors as those coins. A price the character cannot pay turns red.
card.vendorShort = "|cffff2020"
card.vendorGold = "|cffffd100"
card.vendorSilver = "|cffc7d1e6"
card.vendorCopper = "|cffeda55f"
card.vendorPriceMarks = {
    { wrap = "for %s", price = "1 gold", copper = 10000 },
    { wrap = "(%s)", price = "50 silver", copper = 5000 },
}

function card.playerCopper()
    if type(GetMoney) ~= "function" then
        return nil
    end
    local ok, money = pcall(GetMoney)
    if ok and type(money) == "number" then
        return money
    end
    return nil
end

function card.vendorPriceColor(copper, money)
    if money and money < copper then
        return card.vendorShort
    end
    if copper >= 10000 and (copper % 10000) == 0 then
        return card.vendorGold
    end
    if copper >= 100 and (copper % 100) == 0 then
        return card.vendorSilver
    end
    return card.vendorCopper
end

function card.replaceOnce(text, plain, repl)
    local at = string.find(text, plain, 1, true)
    if not at then
        return text
    end
    return string.sub(text, 1, at - 1) .. repl .. string.sub(text, at + #plain)
end

function JustLevelUI.ColorVendorPrices(text, money)
    if type(text) ~= "string" or text == "" then
        return text or ""
    end
    if money == nil then
        money = card.playerCopper()
    end
    for i = 1, #card.vendorPriceMarks do
        local mark = card.vendorPriceMarks[i]
        local plain = string.format(mark.wrap, mark.price)
        if string.find(text, plain, 1, true) then
            local painted = string.format(mark.wrap, card.vendorPriceColor(mark.copper, money) .. mark.price .. "|r")
            text = card.replaceOnce(text, plain, painted)
        end
    end
    return text
end

local function stepDetailText(step)
    if not step then
        return ""
    end
    local text
    if step.progress and not step.instruction then
        text = JustLevelFilter.ObjectiveDetail(step.detail, step.progress) or step.detail or ""
    else
        text = step.detail or ""
    end
    return JustLevelUI.ColorVendorPrices(text)
end

-- Plain guide text with known instance names turned into clickable links.
function JustLevelUI.LinkedGuideText(text)
    if JustLevelGuides and JustLevelGuides.LinkInstanceNames then
        text = JustLevelGuides.LinkInstanceNames(text)
    else
        text = text or ""
    end
    if JustLevelProfessions and JustLevelProfessions.LinkAnglerLocations then
        text = JustLevelProfessions.LinkAnglerLocations(text)
    end
    return text or ""
end

function JustLevelUI.VisibleGuideText(text)
    if type(text) ~= "string" or text == "" then
        return text or ""
    end
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = string.gsub(text, "|r", "")
    text = string.gsub(text, "|H.-|h(.-)|h", "%1")
    return text
end

function JustLevelUI.PaintGuideDetail(fontString, text)
    if not fontString or not fontString.SetText then
        return
    end
    fontString:SetText(JustLevelUI.LinkedGuideText(text))
end

-- Open the instance guide in a new tab, the same way the + picker does.
function JustLevelUI.OpenInstanceGuide(token)
    local faction
    if UnitFactionGroup then
        faction = UnitFactionGroup("player")
    end
    local id = JustLevelGuides and JustLevelGuides.InstanceGuideToOpen and JustLevelGuides.InstanceGuideToOpen(token, faction)
    if not id or not onGuide then
        return false
    end
    onGuide(id)
    return true
end

function JustLevelUI.ClickInstanceLink(link)
    local token = JustLevelGuides and JustLevelGuides.InstanceLinkToken and JustLevelGuides.InstanceLinkToken(link)
    if not token then
        return false
    end
    return JustLevelUI.OpenInstanceGuide(token)
end

-- Clicking a Nat Pagle fish location walks to that fish. The waypoint names
-- the fish and its location, not the rest of the list.
function JustLevelUI.ClickAnglerSpot(link)
    local index = JustLevelProfessions and JustLevelProfessions.AnglerLinkIndex and JustLevelProfessions.AnglerLinkIndex(link)
    if not index then
        return false
    end
    local step = JustLevelProfessions.AnglerNavigateStep(index)
    if not step then
        return false
    end
    if not (JustLevelArrow and JustLevelArrow.ToggleWaypoint) then
        return false
    end
    if JustLevelArrow.ToggleWaypoint(step) == nil then
        return false
    end
    if JustLevel and JustLevel.Retarget then
        JustLevel.Retarget()
    end
    return true
end

function JustLevelUI.AnglerSpotAtCursor(fontString)
    if type(fontString) ~= "table" or not fontString.FindCharacterIndexAtCoordinate or not GetCursorPosition then
        return nil
    end
    local raw = fontString.GetText and fontString:GetText() or nil
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    local x, y = GetCursorPosition()
    local scale = 1
    if fontString.GetEffectiveScale then
        scale = tonumber(fontString:GetEffectiveScale()) or 1
    end
    if scale == 0 then
        scale = 1
    end
    local index, inside = fontString:FindCharacterIndexAtCoordinate(x / scale, y / scale)
    if not inside or type(index) ~= "number" then
        return nil
    end
    return JustLevelUI.AnglerIndexAt(raw, index)
end

function JustLevelUI.AnglerIndexAt(raw, index)
    if type(raw) ~= "string" or type(index) ~= "number" then
        return nil
    end
    local visible = 0
    local i = 1
    local len = #raw
    while i <= len do
        local linkAt = string.find(raw, "|Hjlspot:", i, true)
        local colorAt = string.find(raw, "|cff", i, true)
        local closeAt = string.find(raw, "|r", i, true)
        local nextMark = len + 1
        if linkAt and linkAt < nextMark then
            nextMark = linkAt
        end
        if colorAt and colorAt < nextMark then
            nextMark = colorAt
        end
        if closeAt and closeAt < nextMark then
            nextMark = closeAt
        end
        if nextMark > i then
            local chunk = nextMark - i
            if index > visible and index <= visible + chunk then
                return nil
            end
            visible = visible + chunk
            i = nextMark
        end
        if i > len then
            break
        end
        if string.sub(raw, i, i + 3) == "|cff" then
            i = i + 10
        elseif string.sub(raw, i, i + 1) == "|r" then
            i = i + 2
        elseif string.sub(raw, i, i + 8) == "|Hjlspot:" then
            local hrefEnd = string.find(raw, "|h", i + 9, true)
            if not hrefEnd then
                return nil
            end
            local labelEnd = string.find(raw, "|h", hrefEnd + 2, true)
            if not labelEnd then
                return nil
            end
            local labelLen = labelEnd - (hrefEnd + 2)
            if index > visible and index <= visible + labelLen then
                return JustLevelProfessions.AnglerLinkIndex(string.sub(raw, i, hrefEnd - 1))
            end
            visible = visible + labelLen
            i = labelEnd + 2
        else
            visible = visible + 1
            if index == visible then
                return nil
            end
            i = i + 1
        end
    end
    return nil
end

function JustLevelUI.RowAnglerSpot(row)
    if type(row) ~= "table" then
        return nil
    end
    if row.detail and (not row.detail.IsShown or row.detail:IsShown()) then
        local index = JustLevelUI.AnglerSpotAtCursor(row.detail)
        if index then
            return index
        end
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs and (not fs.IsShown or fs:IsShown()) then
                local index = JustLevelUI.AnglerSpotAtCursor(fs)
                if index then
                    return index
                end
            end
        end
    end
    return nil
end

-- Cursor hit on a linked instance name. Used when the row click lands before
-- the hyperlink handler, so the quest log does not open instead.
function JustLevelUI.InstanceGuideAtCursor(fontString)
    if type(fontString) ~= "table" or not fontString.FindCharacterIndexAtCoordinate or not GetCursorPosition then
        return nil
    end
    local raw = fontString.GetText and fontString:GetText() or nil
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    local x, y = GetCursorPosition()
    local scale = 1
    if fontString.GetEffectiveScale then
        scale = tonumber(fontString:GetEffectiveScale()) or 1
    end
    if scale == 0 then
        scale = 1
    end
    local index, inside = fontString:FindCharacterIndexAtCoordinate(x / scale, y / scale)
    if not inside or type(index) ~= "number" then
        return nil
    end
    return JustLevelUI.InstanceTokenAt(raw, index)
end

function JustLevelUI.InstanceTokenAt(raw, index)
    if type(raw) ~= "string" or type(index) ~= "number" then
        return nil
    end
    local visible = 0
    local i = 1
    local len = #raw
    while i <= len do
        local linkAt = string.find(raw, "|Hjlguide:", i, true)
        local colorAt = string.find(raw, "|cff", i, true)
        local closeAt = string.find(raw, "|r", i, true)
        local nextMark = len + 1
        if linkAt and linkAt < nextMark then
            nextMark = linkAt
        end
        if colorAt and colorAt < nextMark then
            nextMark = colorAt
        end
        if closeAt and closeAt < nextMark then
            nextMark = closeAt
        end
        if nextMark > i then
            local chunk = nextMark - i
            if index > visible and index <= visible + chunk then
                return nil
            end
            visible = visible + chunk
            i = nextMark
        end
        if i > len then
            break
        end
        if string.sub(raw, i, i + 3) == "|cff" then
            i = i + 10
        elseif string.sub(raw, i, i + 1) == "|r" then
            i = i + 2
        elseif string.sub(raw, i, i + 9) == "|Hjlguide:" then
            local hrefEnd = string.find(raw, "|h", i + 10, true)
            if not hrefEnd then
                return nil
            end
            local labelEnd = string.find(raw, "|h", hrefEnd + 2, true)
            if not labelEnd then
                return nil
            end
            local labelLen = labelEnd - (hrefEnd + 2)
            if index > visible and index <= visible + labelLen then
                return JustLevelGuides.InstanceLinkToken(string.sub(raw, i, hrefEnd - 1))
            end
            visible = visible + labelLen
            i = labelEnd + 2
        else
            visible = visible + 1
            if index == visible then
                return nil
            end
            i = i + 1
        end
    end
    return nil
end

function JustLevelUI.RowInstanceGuide(row)
    if type(row) ~= "table" then
        return nil
    end
    if row.detail and (not row.detail.IsShown or row.detail:IsShown()) then
        local token = JustLevelUI.InstanceGuideAtCursor(row.detail)
        if token then
            return token
        end
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs and (not fs.IsShown or fs:IsShown()) then
                local token = JustLevelUI.InstanceGuideAtCursor(fs)
                if token then
                    return token
                end
            end
        end
    end
    return nil
end

-- Small-font pitch. The card adds the title and 4px under the last line.
-- A taller pitch leaves a blank row, which reads as an extra return.
JustLevelUI.OBJECTIVE_LINE = 12
-- Item icons beside multi-line reagent objectives (Clamlette Surprise).
JustLevelUI.OBJECTIVE_ITEM_ICON = 12
JustLevelUI.OBJECTIVE_ITEM_ICON_GAP = 2

-- Pixel width left for the step detail after the icon column and kind/range/XP.
-- `inset` is ObjectiveInset's negative right margin.
function JustLevelUI.DetailTextWidth(rowWidth, textLeft, inset)
    rowWidth = tonumber(rowWidth) or 0
    textLeft = tonumber(textLeft) or 8
    inset = tonumber(inset) or -88
    local width = rowWidth - textLeft + inset
    if width < 40 then
        width = 40
    end
    return width
end

-- How many wrapped rows `text` needs at `width`. `measure(piece)` returns the
-- unwrapped pixel width of one line (no returns inside the piece).
function JustLevelUI.DetailWrapLines(text, width, measure)
    width = tonumber(width) or 0
    if width < 1 then
        width = 1
    end
    if type(text) ~= "string" or text == "" then
        return 1
    end
    local lines = 0
    local startAt = 1
    local len = #text
    while startAt <= len do
        local stop = string.find(text, "\n", startAt, true)
        local piece
        if stop then
            piece = string.sub(text, startAt, stop - 1)
            startAt = stop + 1
        else
            piece = string.sub(text, startAt)
            startAt = len + 1
        end
        local pieceWidth = 0
        if piece ~= "" and type(measure) == "function" then
            pieceWidth = tonumber(measure(piece)) or 0
        end
        local need = 1
        if pieceWidth > width then
            need = math.ceil(pieceWidth / width)
        end
        lines = lines + need
        if lines >= 20 then
            return 20
        end
    end
    if lines < 1 then
        return 1
    end
    return lines
end

-- Measure one detail line with the live FontString so wrap math matches paint.
function JustLevelUI.MeasureFontWidth(fontString)
    return function(piece)
        if type(fontString) ~= "table" or type(piece) ~= "string" then
            return 0
        end
        local previous
        if fontString.GetText then
            previous = fontString:GetText()
        end
        if previous ~= piece and fontString.SetText then
            fontString:SetText(piece)
        end
        local width = 0
        if fontString.GetUnboundedStringWidth then
            width = tonumber(fontString:GetUnboundedStringWidth()) or 0
        elseif fontString.GetStringWidth then
            width = tonumber(fontString:GetStringWidth()) or 0
        end
        if previous ~= piece and fontString.SetText then
            fontString:SetText(previous or "")
        end
        return width
    end
end

-- Placeholder title when a guide has no rows. Profession skill gates use
-- emptyTitle ("Reach 225 Cooking"); everything else stays "Nothing to do".
function JustLevelUI.EmptyGuideTitle(meta)
    if type(meta) == "table" and type(meta.emptyTitle) == "string" and meta.emptyTitle ~= "" then
        return meta.emptyTitle
    end
    return "Nothing to do"
end

-- One objective keeps the 36px card.
function JustLevelUI.ObjectiveRowHeight(count)
    count = math.floor(tonumber(count) or 1)
    if count < 1 then
        count = 1
    end
    if count > 20 then
        count = 20
    end
    if count == 1 then
        return 36
    end
    return 20 + count * JustLevelUI.OBJECTIVE_LINE + 4
end

-- How far the objective text stays clear of the kind, distance, and XP.
function JustLevelUI.ObjectiveInset(row)
    if type(row) ~= "table" then
        return -88
    end
    local function span(widget)
        if type(widget) ~= "table" or type(widget.GetStringWidth) ~= "function" then
            return 0
        end
        return tonumber(widget:GetStringWidth()) or 0
    end
    local width = span(row.kind)
    -- A hidden distance has been cleared. Kind and XP can still be hidden
    -- while their text is already set, and that text still needs the room.
    if row.range and (not row.range.IsShown or row.range:IsShown()) then
        local range = span(row.range)
        if range > 0 then
            width = width + 8 + range
        end
    end
    local xp = span(row.xp)
    if xp > width then
        width = xp
    end
    width = width + 20
    if width < 88 then
        width = 88
    end
    return -width
end

-- Pickups, turn-ins, and travel stops name the action. Objective stops list
-- the whole quest log entry.
function JustLevelUI.ShowsQuestObjectives(step)
    if type(step) ~= "table" or step.skipped then
        return false
    end
    local kind = step.kind
    if step.keepDetail then
        return false
    end
    if kind == "pickup" or kind == "turnin" or kind == "enter"
        or kind == "flight" or kind == "boat" or kind == "hearth" or kind == "train" or kind == "buy" then
        return false
    end
    return true
end

-- The first objective card of a quest lists every log line. A later stop of
-- the same quest names only the work at that stop. `seen` records quest ids.
function JustLevelUI.ShowsAllObjectives(step, seen)
    if not JustLevelUI.ShowsQuestObjectives(step) then
        return false
    end
    local questId = step.questId
    if questId and type(seen) == "table" then
        if seen[questId] then
            return false
        end
        seen[questId] = true
    end
    return true
end

function JustLevelUI.StepObjectiveLines(step, full)
    local lines = {}
    -- One log string can still carry a return. Each piece is its own row,
    -- and a piece that is only the return is not a row.
    local function push(text)
        text = JustLevelFilter.TrimObjectiveText(text)
        if not text then
            return
        end
        local startAt = 1
        while startAt <= #text and #lines < 12 do
            local stop = string.find(text, "\n", startAt, true)
            local piece
            if stop then
                piece = string.sub(text, startAt, stop - 1)
                startAt = stop + 1
            else
                piece = string.sub(text, startAt)
                startAt = #text + 1
            end
            if piece ~= "" then
                lines[#lines + 1] = piece
            end
        end
    end
    local function single()
        lines = {}
        push(stepDetailText(step))
        return lines
    end
    if not step or not full then
        return single()
    end
    local source = step.questObjectives
    if type(source) ~= "table" or #source < 2 then
        if JustLevelData and JustLevelData.QuestObjectiveLines and type(step.questId) == "number" then
            local live = JustLevelData.QuestObjectiveLines(step.questId)
            if type(live) == "table" and #live >= 2 then
                step.questObjectives = live
                source = live
            end
        end
    end
    if type(source) ~= "table" or #source < 2 then
        return single()
    end
    for i = 1, #source do
        if #lines >= 12 then
            break
        end
        push(JustLevelFilter.ObjectiveLineText(source[i]))
    end
    if #lines < 2 then
        return single()
    end
    return lines
end

-- Hide every objective-item icon and its paired line text on a quest card.
local function clearObjectiveItemIcons(row)
    if type(row) ~= "table" then
        return
    end
    if type(row.objIcons) == "table" then
        for i = 1, #row.objIcons do
            local hit = row.objIcons[i]
            if hit then
                hit.tipId = nil
                hit.tipKind = nil
                hit.itemId = nil
                hit:EnableMouse(false)
                hit:Hide()
            end
        end
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs then
                fs:SetText("")
                if fs.SetAlpha then
                    fs:SetAlpha(1)
                end
                fs:Hide()
            end
        end
    end
    row.objIconInset = 0
end

-- Small item icons beside each reagent line on a multi-objective card.
-- Each line is its own FontString, LEFT-anchored to its icon so text and icon
-- share a vertical center (a single multi-line detail drifts on later rows).
-- Hover shows the item tooltip (same hit pattern as guide reward icons).
-- Returns the extra left inset reserved for the icon column.
function JustLevelUI.SyncObjectiveItemIcons(row, step)
    if type(row) ~= "table" then
        return 0
    end
    if not step or step.skipped or not row.showAllObjectives then
        clearObjectiveItemIcons(row)
        return 0
    end
    local source = step.questObjectives
    if type(source) ~= "table" or #source < 2 then
        clearObjectiveItemIcons(row)
        return 0
    end
    local ids = {}
    local any = false
    for i = 1, #source do
        local id = type(source[i]) == "table" and tonumber(source[i].itemId) or nil
        if id and id > 0 then
            ids[i] = id
            any = true
        end
    end
    if not any then
        clearObjectiveItemIcons(row)
        return 0
    end
    if type(row.objIcons) ~= "table" then
        row.objIcons = {}
    end
    if type(row.objTexts) ~= "table" then
        row.objTexts = {}
    end
    while #row.objIcons < #source do
        row.objIcons[#row.objIcons + 1] = makeGuideIcon(row)
    end
    while #row.objTexts < #source do
        local fs = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        fs:SetJustifyH("LEFT")
        fs:SetJustifyV("MIDDLE")
        fs:SetWordWrap(false)
        fs:Hide()
        row.objTexts[#row.objTexts + 1] = fs
    end
    local size = JustLevelUI.OBJECTIVE_ITEM_ICON
    local gap = JustLevelUI.OBJECTIVE_ITEM_ICON_GAP
    local baseLeft = (row.icon and row.icon:IsShown()) and card.textLeft or 8
    local lineH = JustLevelUI.OBJECTIVE_LINE
    local rightInset = -88
    if JustLevelUI.ObjectiveInset then
        rightInset = JustLevelUI.ObjectiveInset(row)
    end
    for i = 1, #source do
        local hit = row.objIcons[i]
        local fs = row.objTexts[i]
        local id = ids[i]
        local lineText = JustLevelFilter.ObjectiveLineText(source[i])
        local y = -20 - (i - 1) * lineH
        if hit and id and lineText then
            local path = JustLevelFilter.ItemIcon and JustLevelFilter.ItemIcon(id)
            if not (JustLevelFilter.UsableItemIcon and JustLevelFilter.UsableItemIcon(path)) then
                path = "Interface\\Icons\\INV_Misc_QuestionMark"
            end
            hit.texture:SetTexture(path)
            hit:ClearAllPoints()
            hit:SetSize(size, size)
            hit:SetPoint("TOPLEFT", row, "TOPLEFT", baseLeft, y)
            hit.tipKind = "item"
            hit.tipId = id
            hit.itemId = id
            hit:EnableMouse(true)
            hit:Show()
            if fs then
                fs:ClearAllPoints()
                fs:SetPoint("LEFT", hit, "RIGHT", gap, 0)
                fs:SetPoint("RIGHT", row, "RIGHT", rightInset, 0)
                fs:SetText(JustLevelUI.LinkedGuideText(lineText))
                fs:SetTextColor(card.detail[1], card.detail[2], card.detail[3])
                if fs.SetAlpha then
                    fs:SetAlpha(1)
                end
                fs:Show()
            end
        else
            if hit then
                hit.tipId = nil
                hit.tipKind = nil
                hit.itemId = nil
                hit:EnableMouse(false)
                hit:Hide()
            end
            if fs and lineText then
                -- Keep the icon column so lines without an id still share the
                -- same text left edge as reagent rows above/below.
                fs:ClearAllPoints()
                fs:SetPoint("TOPLEFT", row, "TOPLEFT", baseLeft + size + gap, y)
                fs:SetPoint("TOPRIGHT", row, "TOPRIGHT", rightInset, y)
                fs:SetText(JustLevelUI.LinkedGuideText(lineText))
                fs:SetTextColor(card.detail[1], card.detail[2], card.detail[3])
                if fs.SetAlpha then
                    fs:SetAlpha(1)
                end
                fs:Show()
            elseif fs then
                fs:SetText("")
                fs:Hide()
            end
        end
    end
    for i = #source + 1, #row.objIcons do
        local hit = row.objIcons[i]
        if hit then
            hit.tipId = nil
            hit.tipKind = nil
            hit.itemId = nil
            hit:EnableMouse(false)
            hit:Hide()
        end
    end
    for i = #source + 1, #row.objTexts do
        local fs = row.objTexts[i]
        if fs then
            fs:SetText("")
            fs:Hide()
        end
    end
    -- Per-line texts own the paint; the combined detail would sit on top and
    -- still use multi-line pitch that drifts vs the icons.
    if row.detail then
        row.detail:Hide()
    end
    row.objIconInset = size + gap
    return row.objIconInset
end

function JustLevelUI.StepObjectiveText(step, full)
    local lines = JustLevelUI.StepObjectiveLines(step, full)
    if #lines == 0 then
        return ""
    end
    return table.concat(lines, "\n")
end

-- Tooltip body for a quest card: the objectives on the card, then XP.
-- Newlines become separate GameTooltip lines.
local function stepTipText(step, body)
    if not step then
        return nil
    end
    local tip = body
    if type(tip) ~= "string" then
        tip = stepDetailText(step)
    end
    if step.xp and step.xp > 0 then
        if tip ~= "" then
            tip = tip .. "\n" .. tostring(step.xp) .. " XP"
        else
            tip = tostring(step.xp) .. " XP"
        end
    end
    if tip == "" then
        return nil
    end
    return tip
end

local function showRowTip(self)
    if not self.tip or self.tip == "" then
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.tipTitle or "", 1, 0.82, 0)
    for line in string.gmatch(self.tip, "[^\n]+") do
        GameTooltip:AddLine(line, 1, 1, 1, true)
    end
    GameTooltip:Show()
end

-- How long a mid-objective tick stays light green before the card fades back.
JustLevelUI.PROGRESS_HOLD = 0.7

-- Finished-quest sequence, in seconds (whole quest ready for turn-in).
-- The icon pop overlaps the blink. After the fade, the cards below slide up.
-- The route waits for that slide. Partial objective progress only green-blinks
-- (PROGRESS_HOLD); the card stays put with no fade, slide, or neighbor reflow.
JustLevelUI.COMPLETE_POP = 0.26
JustLevelUI.COMPLETE_BLINK = 0.46
JustLevelUI.COMPLETE_BEAT = 0.34
JustLevelUI.COMPLETE_FADE = 0.55
JustLevelUI.COMPLETE_SLIDE = 0.36

function JustLevelUI.CompleteSequenceDuration()
    return JustLevelUI.COMPLETE_BLINK + JustLevelUI.COMPLETE_BEAT + JustLevelUI.COMPLETE_FADE + JustLevelUI.COMPLETE_SLIDE
end

-- Ease-out so the cards start moving quickly and settle into the gap.
function JustLevelUI.SlideEase(progress)
    progress = tonumber(progress) or 0
    if progress < 0 then
        progress = 0
    end
    if progress > 1 then
        progress = 1
    end
    local remain = 1 - progress
    return 1 - remain * remain * remain
end

-- Tops of the visible cards. A slot of 0 is a finished card whose gap has
-- closed; the next card then shares its top. Returns the tops and the cursor
-- under the last card.
function JustLevelUI.RowTops(heights, gap, slots)
    local y = -2
    local tops = {}
    gap = tonumber(gap) or 4
    for i = 1, #(heights or {}) do
        tops[i] = y
        local slot = 1
        if type(slots) == "table" and slots[i] ~= nil then
            slot = tonumber(slots[i]) or 0
        end
        if slot < 0 then
            slot = 0
        end
        if slot > 1 then
            slot = 1
        end
        local height = tonumber(heights[i]) or 0
        y = y - (height + gap) * slot
    end
    return tops, y
end

-- One horizontal strip, 16 cells. White line art, tinted on the card.
-- 0 check, 1 swords, 2 chat, 3 scroll, 4 turn-in, 5 sack, 6 pointer,
-- 7 spark, 8 pin, 9 footprints, 10 door, 11 book, 12 coin, 13 wing,
-- 14 gate, 15 chevron.
JustLevelUI.ICON_COUNT = 16
JustLevelUI.ICON_CHECK = 0
JustLevelUI.ICON_KILL = 1
JustLevelUI.ICON_TALK = 2
JustLevelUI.ICON_PICKUP = 3
JustLevelUI.ICON_TURNIN = 4
JustLevelUI.ICON_ITEM = 5
JustLevelUI.ICON_OBJECT = 6
JustLevelUI.ICON_USE = 7
JustLevelUI.ICON_EXPLORE = 8
JustLevelUI.ICON_ESCORT = 9
JustLevelUI.ICON_ENTER = 10
JustLevelUI.ICON_TRAIN = 11
JustLevelUI.ICON_BUY = 12
JustLevelUI.ICON_FLIGHT = 13
JustLevelUI.ICON_DUNGEON = 14
JustLevelUI.ICON_GO = 15

function JustLevelUI.TaskIcon(kind, dungeonPickup)
    if dungeonPickup then
        return JustLevelUI.ICON_DUNGEON
    end
    local icons = {
        kill = JustLevelUI.ICON_KILL,
        talk = JustLevelUI.ICON_TALK,
        pickup = JustLevelUI.ICON_PICKUP,
        turnin = JustLevelUI.ICON_TURNIN,
        item = JustLevelUI.ICON_ITEM,
        object = JustLevelUI.ICON_OBJECT,
        use = JustLevelUI.ICON_USE,
        explore = JustLevelUI.ICON_EXPLORE,
        escort = JustLevelUI.ICON_ESCORT,
        enter = JustLevelUI.ICON_ENTER,
        train = JustLevelUI.ICON_TRAIN,
        buy = JustLevelUI.ICON_BUY,
        flight = JustLevelUI.ICON_FLIGHT,
        boat = JustLevelUI.ICON_FLIGHT,
        hearth = JustLevelUI.ICON_USE,
    }
    return icons[kind] or JustLevelUI.ICON_GO
end

function JustLevelUI.TaskIconCoords(index)
    local count = JustLevelUI.ICON_COUNT
    index = math.floor(tonumber(index) or 0)
    if index < 0 then
        index = 0
    end
    if index > count - 1 then
        index = count - 1
    end
    local span = 1 / count
    return index * span, (index + 1) * span, 0, 1
end

-- Checkmark scale through the pop: small, past full size, then settled.
function JustLevelUI.IconPopScale(progress)
    progress = tonumber(progress) or 0
    if progress < 0 then
        progress = 0
    end
    if progress > 1 then
        progress = 1
    end
    if progress <= 0.55 then
        return 0.75 + (1.24 - 0.75) * (progress / 0.55)
    end
    return 1.24 + (1 - 1.24) * ((progress - 0.55) / 0.45)
end

-- Double flash on the card. Progress is 0 to 1 across the blink.
function JustLevelUI.BlinkAlpha(progress)
    local keys = card.blinkKeys
    progress = tonumber(progress) or 0
    if progress <= 0 or progress >= 1 then
        return 0
    end
    for i = 2, #keys do
        local earlier = keys[i - 1]
        local later = keys[i]
        if progress <= later[1] then
            local span = later[1] - earlier[1]
            local t = (progress - earlier[1]) / span
            return earlier[2] + (later[2] - earlier[2]) * t
        end
    end
    return 0
end

function JustLevelUI.CompletePhase(elapsed)
    elapsed = tonumber(elapsed) or 0
    if elapsed < 0 then
        elapsed = 0
    end
    local blinkEnd = JustLevelUI.COMPLETE_BLINK
    local holdEnd = blinkEnd + JustLevelUI.COMPLETE_BEAT
    local fadeEnd = holdEnd + JustLevelUI.COMPLETE_FADE
    if elapsed < blinkEnd then
        if blinkEnd <= 0 then
            return "blink", 1
        end
        return "blink", elapsed / blinkEnd
    end
    if elapsed < holdEnd then
        return "hold", (elapsed - blinkEnd) / JustLevelUI.COMPLETE_BEAT
    end
    if elapsed < fadeEnd then
        return "fade", (elapsed - holdEnd) / JustLevelUI.COMPLETE_FADE
    end
    return "done", 1
end

-- phase, how far the task icon has become the check, check scale, flash, card alpha.
function JustLevelUI.CompleteSample(elapsed)
    elapsed = tonumber(elapsed) or 0
    if elapsed < 0 then
        elapsed = 0
    end
    local phase, phaseP = JustLevelUI.CompletePhase(elapsed)
    local pop = JustLevelUI.COMPLETE_POP
    if not pop or pop <= 0 then
        pop = 0.26
    end
    local check = elapsed / pop
    if check < 0 then
        check = 0
    end
    if check > 1 then
        check = 1
    end
    local blink = 0
    if phase == "blink" then
        blink = JustLevelUI.BlinkAlpha(phaseP)
    end
    local alpha = 1
    if phase == "fade" then
        alpha = 1 - phaseP
    elseif phase == "done" then
        alpha = 0
    end
    local sample = card.sample
    sample.phase = phase
    sample.check = check
    sample.scale = JustLevelUI.IconPopScale(check)
    sample.blink = blink
    sample.alpha = alpha
    return sample
end

function card.glyph(tex, scale)
    if not tex then
        return
    end
    scale = tonumber(scale) or 1
    if tex.justLevelScale == scale then
        return
    end
    tex.justLevelScale = scale
    local inset = (1 - scale) * (card.size * 0.5)
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", inset, -inset)
    tex:SetPoint("BOTTOMRIGHT", -inset, inset)
end

-- WoW draws a texture's vertex-color alpha. SetAlpha(0) and then
-- SetVertexColor(..., 1) puts the check back on a card that is not done.
function card.tint(tex, color, alpha)
    if not tex then
        return
    end
    alpha = tonumber(alpha) or 0
    if alpha <= 0.001 then
        tex:Hide()
        return
    end
    if alpha > 1 then
        alpha = 1
    end
    tex:Show()
    tex:SetVertexColor(color[1], color[2], color[3], alpha)
end

function card.release(row)
    if not row then
        return
    end
    if row.EnableMouse then
        row:EnableMouse(false)
    end
    if row.EnableMouseWheel then
        row:EnableMouseWheel(false)
    end
    row.tip = nil
    if GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner() == row and GameTooltip.Hide then
        GameTooltip:Hide()
    end
end

function card.stop(row)
    if not row then
        return
    end
    row.completeToken = (row.completeToken or 0) + 1
    row.completing = nil
    row.sliding = nil
    row.slot = nil
    if row.SetScript then
        row:SetScript("OnUpdate", nil)
    end
    if row.EnableMouse then
        row:EnableMouse(true)
    end
    if row.EnableMouseWheel then
        row:EnableMouseWheel(true)
    end
    if row.SetAlpha then
        row:SetAlpha(1)
    end
    if row.flash then
        row.flash:SetAlpha(0)
    end
    if row.detail then
        row.detail:SetTextColor(card.detail[1], card.detail[2], card.detail[3])
        if row.detail.SetAlpha then
            row.detail:SetAlpha(1)
        end
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs then
                fs:SetTextColor(card.detail[1], card.detail[2], card.detail[3])
                if fs.SetAlpha then
                    fs:SetAlpha(1)
                end
            end
        end
    end
    if row.icon and row.icon.task then
        card.tint(row.icon.task, card.amber, 1)
        card.glyph(row.icon.task, 1)
    end
    if row.icon and row.icon.check then
        card.tint(row.icon.check, card.emerald, 0)
        card.glyph(row.icon.check, 1)
    end
end

function card.apply(row, elapsed)
    local sample = JustLevelUI.CompleteSample(elapsed)
    if row.SetAlpha then
        row:SetAlpha(sample.alpha)
    end
    if row.flash then
        row.flash:SetAlpha(sample.blink)
    end
    local detailAlpha = 0.4 + 0.6 * sample.check
    if row.detail and row.detail.SetAlpha then
        row.detail:SetAlpha(detailAlpha)
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs and fs.SetAlpha then
                fs:SetAlpha(detailAlpha)
            end
        end
    end
    if row.icon and row.icon.task then
        card.tint(row.icon.task, card.amber, 1 - sample.check)
        card.glyph(row.icon.task, 1 - 0.28 * sample.check)
    end
    if row.icon and row.icon.check then
        card.tint(row.icon.check, card.emerald, sample.check)
        card.glyph(row.icon.check, sample.scale)
    end
    if sample.phase == "fade" or sample.phase == "done" then
        card.release(row)
    end
    return sample.phase ~= "done"
end

function card.trackSlide(self, delta)
    if self.completeToken ~= self.completeWatch or not self.sliding then
        return
    end
    self.slideElapsed = (self.slideElapsed or 0) + (tonumber(delta) or 0)
    local duration = JustLevelUI.COMPLETE_SLIDE
    if not duration or duration <= 0 then
        duration = 0.36
    end
    local moved = JustLevelUI.SlideEase(self.slideElapsed / duration)
    self.slot = 1 - moved
    if layout then
        layout()
    end
    if self.slideElapsed >= duration then
        self.slot = 0
        self.sliding = nil
        self:SetScript("OnUpdate", nil)
        card.release(self)
        -- Hide the row's leftover objective lines with the finished card so a
        -- later Show cannot paint them onto the next pooled frame.
        clearObjectiveItemIcons(self)
        self:Hide()
        if layout then
            layout()
        end
    end
end

function card.trackComplete(self, delta)
    if self.completeToken ~= self.completeWatch then
        return
    end
    self.completeElapsed = (self.completeElapsed or 0) + (tonumber(delta) or 0)
    if not card.apply(self, self.completeElapsed) then
        self.completing = nil
        card.closeSlot(self)
    end
end

function card.closeSlot(row)
    if not row or not row.SetScript or row.sliding then
        return
    end
    card.release(row)
    row.completing = nil
    row.sliding = true
    row.slot = 1
    row.slideElapsed = 0
    row.completeWatch = row.completeToken
    row:SetScript("OnUpdate", card.trackSlide)
end

function card.begin(row)
    if not row or not row.SetScript then
        return
    end
    row.completeToken = (row.completeToken or 0) + 1
    row.completeWatch = row.completeToken
    row.completing = true
    row.sliding = nil
    row.slot = nil
    row.completeElapsed = 0
    card.apply(row, 0)
    row:SetScript("OnUpdate", card.trackComplete)
end

function card.paintDone(row)
    row.justLevelBorder = { card.border[1], card.border[2], card.border[3] }
    paint(row, card.fill[1], card.fill[2], card.fill[3], card.fill[4])
    if row.zoneCard and row.title and row.title.SetTextColor then
        row.title:SetTextColor(0.55, 0.93, 0.75)
    end
    if row.detail then
        row.detail:SetTextColor(0.55, 0.93, 0.75)
    end
    if type(row.objTexts) == "table" then
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            if fs then
                fs:SetTextColor(0.55, 0.93, 0.75)
            end
        end
    end
    if row.kind then
        row.kind:SetTextColor(card.emerald[1], card.emerald[2], card.emerald[3])
    end
end

-- Zone headers show the destination name in large letters so a zone change
-- is visible on the list without opening the map.
function JustLevelUI.PaintZoneCard(row, name)
    if not row then
        return
    end
    row.zoneCard = true
    row.justLevelBorder = { card.zoneBorder[1], card.zoneBorder[2], card.zoneBorder[3] }
    paint(row, card.zoneFill[1], card.zoneFill[2], card.zoneFill[3], card.zoneFill[4])
    row:SetHeight(40)
    if row.icon then
        row.icon:Hide()
    end
    if row.title then
        if row.title.SetFontObject then
            row.title:SetFontObject("GameFontNormalLarge")
        end
        row.title:ClearAllPoints()
        row.title:SetPoint("LEFT", 10, 0)
        row.title:SetPoint("RIGHT", -10, 0)
        row.title:SetJustifyH("CENTER")
        row.title:SetText(name or "")
        row.title:SetTextColor(card.zoneText[1], card.zoneText[2], card.zoneText[3])
        row.title:Show()
    end
    if row.detail then
        row.detail:SetText("")
        row.detail:Hide()
    end
    if row.kind then
        row.kind:SetText("")
        row.kind:Hide()
    end
    if row.xp then
        row.xp:SetText("")
        row.xp:Hide()
    end
    if row.range then
        row.range:SetText("")
        row.range:Hide()
    end
    -- Pooled rows keep per-line objective FontStrings and item icons from the
    -- previous quest card. Those children sit above the zone name unless they
    -- are cleared with the rest of the finished card.
    clearObjectiveItemIcons(row)
end

-- Boat and zeppelin rows share kind "boat". Paint the whole card teal so it
-- reads apart from the gold fly hop card and from ordinary quest rows.
function JustLevelUI.PaintBoatCard(row)
    if not row then
        return
    end
    row.justLevelBorder = { card.boatBorder[1], card.boatBorder[2], card.boatBorder[3] }
    paint(row, card.boatFill[1], card.boatFill[2], card.boatFill[3], card.boatFill[4])
    local r, g, b = card.boatText[1], card.boatText[2], card.boatText[3]
    if row.title and row.title.SetTextColor then
        row.title:SetTextColor(r, g, b)
    end
    if row.kind and row.kind.SetTextColor then
        row.kind:SetTextColor(r, g, b)
    end
    if row.detail and row.detail.SetTextColor then
        row.detail:SetTextColor(r, g, b)
    end
    if row.icon and row.icon.task then
        card.tint(row.icon.task, card.boatText, 1)
    end
end

function card.showIcon(row, kind, dungeonPickup)
    if not row.icon or not row.icon.task then
        return
    end
    local left, right, top, bottom = JustLevelUI.TaskIconCoords(JustLevelUI.TaskIcon(kind, dungeonPickup))
    row.icon.task:SetTexCoord(left, right, top, bottom)
    card.tint(row.icon.task, card.amber, 1)
    card.glyph(row.icon.task, 1)
    if row.icon.check then
        card.tint(row.icon.check, card.emerald, 0)
        card.glyph(row.icon.check, 1)
    end
    row.icon:Show()
end

-- placeRowText is defined below ensureRows; RefreshProgress needs it when a
-- multi-objective card grows mid-tick. Forward-declare so the local is in scope
-- (Lua would otherwise look up a nil global and crash).
local placeRowText

-- Quest-log progress only. A tick flashes light green. A whole quest that just
-- finished turns emerald, swaps its task icon for a check, blinks, fades, and
-- slides away. Partial objective finishes stay on the green blink only; the
-- card does not leave the list until the quest is ready for turn-in.
-- The route rebuild is separate.
function JustLevelUI.RefreshProgress(changedIndexes, completedIndexes)
    if not pane or not db or not db.enabled or not pane:IsShown() then
        return false
    end
    local flash = type(changedIndexes) == "table" and changedIndexes or nil
    local done = type(completedIndexes) == "table" and completedIndexes or nil
    -- A quest-log tick passes the changed rows. Paint only those cards, plus
    -- any card whose wording changed without a count flash. A call with no
    -- indexes (dungeon fill) still walks every shown row.
    local selective = flash ~= nil or done ~= nil
    for i = 1, #shown do
        local step = shown[i]
        local row = card.rowForStep[i] or rows[i]
        if step and row and row:IsShown() and not step.skipped then
            local marked = (flash and flash[i]) or (done and done[i])
            local lines = JustLevelUI.StepObjectiveLines(step, row.showAllObjectives)
            local detail = table.concat(lines, "\n")
            if detail == "" then
                detail = stepDetailText(step)
            end
            local painted = JustLevelUI.LinkedGuideText(detail)
            local textChanged = row.detail:GetText() ~= painted
            if not selective or marked or textChanged then
                local count = #lines
                if count < 1 then
                    count = 1
                end
                local previousLines = row.objectiveLines or 1
                row.objectiveLines = count
                if textChanged then
                    row.detail:SetText(painted)
                end
                JustLevelUI.SyncObjectiveItemIcons(row, step)
                placeRowText(row, false, rangeLabel(step), true)
                row.tip = stepTipText(step, detail)
                if (row.objectiveLines or 1) ~= previousLines then
                    layout()
                end
                if done and done[i] then
                    row.progressFlash = (row.progressFlash or 0) + 1
                    card.paintDone(row)
                    card.begin(row)
                elseif flash and flash[i] then
                    paint(row, 0.22, 0.42, 0.24, 0.96)
                    local serial = (row.progressFlash or 0) + 1
                    row.progressFlash = serial
                    if C_Timer and C_Timer.After then
                        C_Timer.After(JustLevelUI.PROGRESS_HOLD, function()
                            if row.progressFlash ~= serial then
                                return
                            end
                            local stepNow = shown[i]
                            if stepNow and stepNow.kind == "boat" then
                                JustLevelUI.PaintBoatCard(row)
                            else
                                local r, g, b, a = rowBasePaint(row.guideNumber or i)
                                paint(row, r, g, b, a)
                            end
                        end)
                    end
                end
            end
        end
    end
    killSigCache = nil
    JustLevelUI.RefreshKillWindow()
    if JustLevelUI.SyncGuideStepProgress then
        JustLevelUI.SyncGuideStepProgress(shown, shownMeta)
    end
    if card.paintStepBar then
        card.paintStepBar()
    end
    return true
end

-- Money can change while a buy step is on the pane. Recolor the price in place.
function JustLevelUI.RefreshVendorPrices()
    if not pane or not db or not db.enabled or not pane:IsShown() then
        return false
    end
    local paintedAny = false
    for i = 1, #shown do
        local step = shown[i]
        local row = card.rowForStep[i] or rows[i]
        if step and row and row.detail and row:IsShown() and not step.skipped then
            local lines = JustLevelUI.StepObjectiveLines(step, row.showAllObjectives)
            local detail = table.concat(lines, "\n")
            if detail == "" then
                detail = stepDetailText(step)
            end
            local painted = JustLevelUI.LinkedGuideText(detail)
            if row.detail:GetText() ~= painted then
                row.detail:SetText(painted)
                paintedAny = true
            end
        end
    end
    return paintedAny
end

function JustLevelUI.RefreshKillWindow()
    if not pane or not db or not db.enabled or not pane:IsShown() then
        return
    end
    if not JustLevel or not JustLevel.CampTargetBoard then
        return
    end
    local board
    -- Same live progress the Quest Pane just painted. The cached camp board
    -- still holds the previous kill or item count until this merge.
    if JustLevel.RefreshCampProgress then
        board = JustLevel.RefreshCampProgress(shown)
    elseif JustLevel.campSteps == shown then
        board = JustLevel.campBoard
    else
        board = JustLevel.CampTargetBoard(shown)
        if JustLevel.PublishCamp then
            JustLevel.PublishCamp(board, shown)
        end
    end
    if card.boardMatches(board) then
        if card.portraitsStale(board) then
            refreshTargetPortraits(board)
        end
        -- Board rows can stay the same while the character walks into or out
        -- of TARGET_NEAR_YARDS; re-layout so the pane can show or hide.
        -- Bag counts on Items still move when the mob list does not.
        syncTargetItems(board)
        layoutTargets()
        return
    end
    if combatLocked() then
        campBoard = board
        paintKillCounts(board)
        secureDirty = true
        refreshTargetPortraits(board)
        return
    end
    campBoard = board
    applySecure()
end

local function ensureRows(count)
    while #rows < count do
        local index = #rows + 1
        -- Button so LeftButton is not eaten by pane:RegisterForDrag.
        local row = CreateFrame("Button", nil, questContent or pane, "BackdropTemplate")
        row:SetHeight(36)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        do
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(row, rr, rg, rb, 1)
        end
        row.flash = row:CreateTexture(nil, "ARTWORK")
        row.flash:SetAllPoints()
        row.flash:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
        row.flash:SetBlendMode("ADD")
        row.flash:SetVertexColor(0.65, 0.95, 0.82, 1)
        row.flash:SetAlpha(0)
        row.icon = CreateFrame("Frame", nil, row)
        row.icon:SetSize(card.size, card.size)
        row.icon:SetPoint("CENTER", row, "LEFT", card.center, 0)
        row.icon.task = row.icon:CreateTexture(nil, "OVERLAY")
        row.icon.task:SetTexture(card.path)
        card.glyph(row.icon.task, 1)
        row.icon.check = row.icon:CreateTexture(nil, "OVERLAY")
        row.icon.check:SetTexture(card.path)
        local checkL, checkR, checkT, checkB = JustLevelUI.TaskIconCoords(JustLevelUI.ICON_CHECK)
        row.icon.check:SetTexCoord(checkL, checkR, checkT, checkB)
        card.tint(row.icon.check, card.emerald, 0)
        card.glyph(row.icon.check, 1)
        row.icon:Hide()
        row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.title:SetPoint("TOPLEFT", 8, -4)
        row.title:SetPoint("RIGHT", row, "RIGHT", -64, 0)
        row.title:SetJustifyH("LEFT")
        row.title:SetWordWrap(false)
        row.detail = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.detail:SetPoint("TOPLEFT", 8, -20)
        row.detail:SetPoint("TOPRIGHT", row, "TOPRIGHT", -64, -20)
        row.detail:SetJustifyH("LEFT")
        row.detail:SetJustifyV("TOP")
        row.detail:SetWordWrap(true)
        row.kind = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.kind:SetPoint("RIGHT", -6, 6)
        row.xp = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.xp:SetPoint("RIGHT", -6, -8)
        row.range = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.range:SetJustifyH("RIGHT")
        row.range:SetWordWrap(false)
        row.range:SetTextColor(0.9, 0.9, 0.85)
        row.range:Hide()
        row:EnableMouse(true)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            scrollQuestList(delta)
        end)
        if row.SetHyperlinksEnabled then
            pcall(row.SetHyperlinksEnabled, row, true)
        end
        row:SetScript("OnHyperlinkClick", function(self, link)
            if JustLevelUI.ClickInstanceLink(link) or JustLevelUI.ClickAnglerSpot(link) then
                self.justLevelInstanceClick = true
            end
        end)
        row:SetScript("OnClick", function(self, button)
            local step = card.stepOnRow(index)
            if self.justLevelInstanceClick then
                self.justLevelInstanceClick = nil
                return
            end
            if button == "LeftButton" or not button then
                local token = JustLevelUI.RowInstanceGuide(self)
                if token and JustLevelUI.OpenInstanceGuide(token) then
                    return
                end
                local spot = JustLevelUI.RowAnglerSpot(self)
                if spot and JustLevelUI.ClickAnglerSpot("jlspot:" .. spot) then
                    return
                end
            end
            if not step or skip.hide[step] then
                return
            end
            if button == "RightButton" then
                openQuestMenu(step, self)
                return
            end
            if button == "LeftButton" or not button then
                if JustLevelUI.ShiftChatInsert(JustLevelUI.QuestChatLink(step.questId, step.title, step.questLevel)) then
                    return
                end
                card.openQuestInLog(step.questId)
            end
        end)
        -- Gamepad Select. Mouse left-click uses OnClick to open the quest log.
        function row:OnSmartNavClick()
            local step = card.stepOnRow(index)
            if step and not skip.hide[step] then
                openQuestMenu(step, self)
            end
            return true
        end
        row:SetScript("OnEnter", showRowTip)
        row:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        rows[index] = row
    end
end

placeRowText = function(row, skipped, yards, withIcon)
    row.title:ClearAllPoints()
    row.detail:ClearAllPoints()
    if row.icon and not withIcon then
        row.icon:Hide()
    end
    if skipped then
        clearObjectiveItemIcons(row)
        row:SetHeight(18)
        row.title:SetPoint("LEFT", 8, 0)
        row.title:SetPoint("RIGHT", -8, 0)
        row.detail:Hide()
        row.kind:Hide()
        row.xp:Hide()
        row.range:Hide()
        return
    end
    local logical = math.floor(tonumber(row.objectiveLines) or 1)
    if logical < 1 then
        logical = 1
    end
    local left = withIcon and card.textLeft or 8
    local iconInset = tonumber(row.objIconInset) or 0
    local detailLeft = left + iconInset
    row.textLeft = detailLeft
    -- Range text must be set before ObjectiveInset so wrap width is honest.
    if yards and yards ~= "" then
        row.range:SetText(yards)
        row.range:Show()
    else
        row.range:SetText("")
        row.range:Hide()
    end
    local inset = JustLevelUI.ObjectiveInset(row)
    local rowWidth = 0
    if row.GetWidth then
        rowWidth = tonumber(row:GetWidth()) or 0
    end
    if rowWidth < 1 and questContent and questContent.GetWidth then
        rowWidth = tonumber(questContent:GetWidth()) or 0
    end
    if rowWidth < 1 and pane and pane.GetWidth then
        rowWidth = (tonumber(pane:GetWidth()) or 0) - 34
    end
    local detailText = ""
    if row.detail and row.detail.GetText then
        detailText = JustLevelUI.VisibleGuideText(row.detail:GetText() or "")
    end
    local avail = JustLevelUI.DetailTextWidth(rowWidth, detailLeft, inset)
    local wrapped = JustLevelUI.DetailWrapLines(detailText, avail, JustLevelUI.MeasureFontWidth(row.detail))
    local lines = logical
    if wrapped > lines then
        lines = wrapped
    end
    row.objectiveLines = lines
    row:SetHeight(JustLevelUI.ObjectiveRowHeight(lines))
    placeRange(row, yards)
    row.title:SetPoint("TOPLEFT", left, -4)
    row.title:SetPoint("TOPRIGHT", row.kind, "TOPLEFT", -8, 0)
    local usingObjLines = iconInset > 0 and type(row.objTexts) == "table"
    if usingObjLines then
        -- Per-line texts stay LEFT of each icon (set in SyncObjectiveItemIcons).
        -- Refresh the right edge after range/XP inset changes.
        local gap = JustLevelUI.OBJECTIVE_ITEM_ICON_GAP
        local lineH = JustLevelUI.OBJECTIVE_LINE
        for i = 1, #row.objTexts do
            local fs = row.objTexts[i]
            local hit = row.objIcons and row.objIcons[i]
            if fs and fs.IsShown and fs:IsShown() then
                fs:ClearAllPoints()
                if hit and hit.IsShown and hit:IsShown() then
                    fs:SetPoint("LEFT", hit, "RIGHT", gap, 0)
                    fs:SetPoint("RIGHT", row, "RIGHT", inset, 0)
                else
                    local y = -20 - (i - 1) * lineH
                    fs:SetPoint("TOPLEFT", row, "TOPLEFT", detailLeft, y)
                    fs:SetPoint("TOPRIGHT", row, "TOPRIGHT", inset, y)
                end
            end
        end
        if row.detail then
            row.detail:Hide()
        end
    else
        row.detail:ClearAllPoints()
        row.detail:SetPoint("TOPLEFT", row, "TOPLEFT", detailLeft, -20)
        row.detail:SetPoint("TOPRIGHT", row, "TOPRIGHT", inset, -20)
        row.detail:SetJustifyV("TOP")
        row.detail:SetWordWrap(true)
        row.detail:Show()
    end
    if row.icon and withIcon then
        row.icon:ClearAllPoints()
        if lines > 1 then
            row.icon:SetPoint("TOP", row, "TOPLEFT", card.center, -8)
        else
            row.icon:SetPoint("CENTER", row, "LEFT", card.center, 0)
        end
    end
    row.kind:Show()
    row.xp:Show()
end

-- Re-measure wrapped detail lines after the quest pane changes width.
function JustLevelUI.RefreshDetailWraps()
    for i = 1, #rows do
        local row = rows[i]
        local step = card.stepOnRow(i)
        if row and row.IsShown and row:IsShown() and step and not step.skipped and not skip.hide[step] then
            placeRowText(row, false, rangeLabel(step), true)
        end
    end
end

local function toggleFolder(path)
    if not db or not path then
        return
    end
    if type(db.guideFolders) ~= "table" then
        db.guideFolders = {}
    end
    local open = JustLevelGuides.FolderOpen(path, db.guideFolders, false)
    db.guideFolders[path] = not open
    refreshPicker()
end

local function ensurePickerRow(index)
    local row = pickerRows[index]
    if row then
        return row
    end
    row = CreateFrame("Button", nil, pickerContent, "BackdropTemplate")
    row.folderHit = row:CreateTexture(nil, "BACKGROUND")
    row.folderHit:SetAllPoints()
    row.folderHit:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    row.folderHit:Hide()
    row.icon = makeGuideIcon(row)
    row.reward = makeGuideIcon(row)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.blurb = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.blurb:SetPoint("BOTTOMLEFT", 8, 4)
    row.blurb:SetPoint("RIGHT", -8, 0)
    row.blurb:SetJustifyH("LEFT")
    row.blurb:SetWordWrap(false)
    row.section = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.section:SetJustifyH("RIGHT")
    row.section:SetWordWrap(false)
    row.section:SetTextColor(1, 0.82, 0)
    row.section:Hide()
    row:SetScript("OnClick", function(self)
        if self.folderPath then
            toggleFolder(self.folderPath)
            return
        end
        if self.guideId and onGuide then
            onGuide(self.guideId)
        end
    end)
    row:SetScript("OnEnter", function(self)
        if self.guideId and db and self.guideId ~= db.guide then
            paint(self, 0.16, 0.14, 0.1, 0.98)
        end
    end)
    row:SetScript("OnLeave", function(self)
        if paintPickerGuide then
            paintPickerGuide(self)
        end
    end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta)
        if not pickerSlider or not pickerSlider:IsShown() then
            return
        end
        local value = (pickerSlider:GetValue() or 0) - delta * 36
        local _, maxScroll = pickerSlider:GetMinMaxValues()
        if value < 0 then
            value = 0
        end
        if maxScroll and value > maxScroll then
            value = maxScroll
        end
        pickerSlider:SetValue(value)
    end)
    pickerRows[index] = row
    return row
end

local pickerQuery = ""
local pickerRefreshing = false

paintPickerGuide = function(row)
    if not row or not row.guideId then
        return
    end
    local open = tabIsOpen(row.guideId)
    local active = db and db.guide == row.guideId
    if active then
        paint(row, 0.20, 0.16, 0.08, 0.98)
        row.label:SetTextColor(1, 0.82, 0)
    elseif open then
        paint(row, 0.13, 0.12, 0.1, 0.96)
        row.label:SetTextColor(1, 0.95, 0.8)
    else
        paint(row, 0.1, 0.1, 0.11, 0.94)
        row.label:SetTextColor(1, 1, 1)
    end
    local blurb = row.baseBlurb or ""
    if open and not active then
        blurb = blurb .. "  ·  open"
    elseif active then
        blurb = blurb .. "  ·  current"
    end
    row.blurb:SetText(blurb)
end

paintPickerSelection = function()
    if not picker or not picker:IsShown() then
        return
    end
    for i = 1, #pickerRows do
        local row = pickerRows[i]
        if row:IsShown() and row.guideId then
            paintPickerGuide(row)
        end
    end
end

pickerSourceNow = function()
    local quests = JustLevelGuides.QuestCacheStamp and JustLevelGuides.QuestCacheStamp() or 0
    local skills = 0
    if JustLevelProfessions and JustLevelProfessions.CacheStamp then
        skills = JustLevelProfessions.CacheStamp()
    end
    local query = pickerSearch and pickerSearch:GetText() or ""
    return tostring(quests) .. ":" .. tostring(skills) .. ":" .. query
end

refreshPicker = function()
    if pickerRefreshing or not picker or not pickerContent then
        return
    end
    pickerRefreshing = true
    local query = pickerSearch and pickerSearch:GetText() or ""
    if pickerSearch and pickerSearch.hint then
        if query == "" then
            pickerSearch.hint:Show()
        else
            pickerSearch.hint:Hide()
        end
    end
    if query ~= pickerQuery and pickerSlider then
        pickerQuery = query
        sliderGuard = true
        pickerSlider:SetValue(0)
        sliderGuard = false
        pickerScroll:SetVerticalScroll(0)
    else
        pickerQuery = query
    end

    local specs = JustLevelGuides.Query(query, JustLevelGuides.Player(), nil, db and db.guideFolders)
    local width = pickerScroll:GetWidth() or 0
    if width < 20 then
        width = 300
    end
    pickerContent:SetWidth(width)
    local y = -2
    local guides = 0
    for i = 1, #specs do
        local spec = specs[i]
        local row = ensurePickerRow(i)
        row:Show()
        local depth = spec.depth or 0
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", pickerContent, "TOPLEFT", depth * 16, y)
        row:SetPoint("TOPRIGHT", pickerContent, "TOPRIGHT", 0, y)
        row.label:ClearAllPoints()
        row.blurb:ClearAllPoints()
        row.section:ClearAllPoints()
        if spec.kind == "header" then
            row.guideId = nil
            row.folderPath = spec.path
            row:EnableMouse(true)
            row:SetHeight(20)
            if row.SetBackdrop then
                row:SetBackdrop(nil)
            end
            row.justLevelBackdrop = nil
            if row.folderHit then
                row.folderHit:SetVertexColor(0.45, 0.36, 0.16, 0.28)
                row.folderHit:Show()
            end
            placeGuideIcon(row.icon, nil, 8, LAYOUT.GUIDE_ICON_ROW, nil)
            placeGuideIcon(row.reward, nil, 8, LAYOUT.GUIDE_ICON_ROW, nil)
            row.label:SetPoint("LEFT", 6, 0)
            row.label:SetPoint("RIGHT", -6, 0)
            row.label:SetText((spec.open and "-  " or "+  ") .. spec.text)
            row.label:SetTextColor(1, 0.82, 0)
            row.blurb:SetText("")
            row.blurb:Hide()
            row.section:SetText("")
            row.section:Hide()
        else
            local guide = spec.guide
            guides = guides + 1
            row.guideId = guide.id
            row.folderPath = nil
            row:EnableMouse(true)
            row:SetHeight(38)
            if row.folderHit then
                row.folderHit:Hide()
            end
            row.blurb:Show()
            local section = JustLevelUI.GuideSection(guide)
            row.section:SetText(section)
            row.section:Show()
            row.section:SetPoint("RIGHT", -8, 0)
            local sectionWidth = row.section.GetStringWidth and row.section:GetStringWidth() or 0
            local minWidth = 8 * #section
            if sectionWidth < minWidth then
                sectionWidth = minWidth
            end
            local inset = -(8 + sectionWidth + 10)
            local textLeft = placeGuidePair(row.icon, row.reward, guide, 8, LAYOUT.GUIDE_ICON_ROW)
            row.label:SetPoint("TOPLEFT", textLeft, -3)
            row.label:SetPoint("TOPRIGHT", inset, -3)
            row.blurb:SetPoint("BOTTOMLEFT", textLeft, 4)
            row.blurb:SetPoint("BOTTOMRIGHT", inset, 4)
            row.label:SetText(guide.name)
            row.baseBlurb = spec.blurb or guide.blurb or ""
            paintPickerGuide(row)
        end
        y = y - row:GetHeight() - 3
    end
    for i = #specs + 1, #pickerRows do
        pickerRows[i]:Hide()
    end
    local height = math.max(1, -y)
    pickerContent:SetHeight(height)
    if pickerEmpty then
        if guides == 0 then
            pickerEmpty:Show()
        else
            pickerEmpty:Hide()
        end
    end
    local view = pickerScroll:GetHeight() or 0
    local maxScroll = height - view
    if maxScroll < 0 then
        maxScroll = 0
    end
    local value = pickerSlider:GetValue() or 0
    if value < 0 then
        value = 0
    end
    if value > maxScroll then
        value = maxScroll
    end
    sliderGuard = true
    pickerSlider:SetMinMaxValues(0, maxScroll)
    pickerSlider:SetValue(value)
    sliderGuard = false
    pickerScroll:SetVerticalScroll(value)
    if maxScroll <= 1 then
        pickerSlider:Hide()
    else
        pickerSlider:Show()
    end
    if pickerSourceNow then
        pickerSource = pickerSourceNow()
    end
    pickerRefreshing = false
    if JustLevelGamepad and JustLevelGamepad.Refresh then
        JustLevelGamepad.Refresh(picker)
    end
end

function JustLevelUI.RefreshChrome()
    refreshTabs(true)
    if paintPickerSelection then
        paintPickerSelection()
    end
end

function JustLevelUI.RefreshGuides()
    if picker and picker.IsShown and picker:IsShown() then
        refreshPicker()
    end
end

local function savePickerPoint(frame)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    if point and x and y then
        db.guidesPoint = { point = point, relativePoint = relativePoint, x = x, y = y }
    end
end

local function savePickerSize()
    if not picker or not db then
        return
    end
    db.guidesWidth = math.floor((picker:GetWidth() or 0) + 0.5)
    db.guidesHeight = math.floor((picker:GetHeight() or 0) + 0.5)
end

local function applyPickerSize()
    if not picker or not db then
        return
    end
    local sw, sh = screenSize()
    local w = tonumber(db.guidesWidth) or 360
    local h = tonumber(db.guidesHeight) or 460
    w, h = JustLevelFilter.ClampPaneSize(w, h, sw, sh)
    setFrameResizeBounds(picker, 240, 160)
    picker:SetSize(w, h)
end

local function showPicker()
    if not picker then
        return
    end
    if pickerSearch then
        pickerSearch:SetText("")
    end
    refreshPicker()
    picker:Show()
end

local function togglePicker()
    if not picker then
        return
    end
    if picker:IsShown() then
        picker:Hide()
        return
    end
    showPicker()
end

function JustLevelUI.OpenGuides()
    showPicker()
end

local function buildPicker()
    picker = CreateFrame("Frame", "JustLevelGuideWindow", UIParent, "BackdropTemplate")
    picker:SetSize(360, 460)
    paint(picker, 0.07, 0.07, 0.08, 0.97)
    picker:SetFrameStrata("DIALOG")
    picker:SetClampedToScreen(true)
    picker:SetMovable(true)
    picker:SetResizable(true)
    picker:EnableMouse(true)
    picker:RegisterForDrag("LeftButton")
    picker:SetScript("OnDragStart", function(self)
        if self.justLevelSizing then
            return
        end
        self:StartMoving()
    end)
    picker:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        savePickerPoint(self)
    end)
    picker:Hide()
    local saved = db and db.guidesPoint
    if type(saved) == "table" and saved.point and saved.x and saved.y then
        picker:SetPoint(saved.point, UIParent, saved.relativePoint or saved.point, saved.x, saved.y)
    else
        picker:SetPoint("TOPLEFT", pane, "TOPRIGHT", 12, 0)
    end

    if UISpecialFrames then
        local listed = false
        for i = 1, #UISpecialFrames do
            if UISpecialFrames[i] == "JustLevelGuideWindow" then
                listed = true
                break
            end
        end
        if not listed then
            UISpecialFrames[#UISpecialFrames + 1] = "JustLevelGuideWindow"
        end
    end

    local title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Guides")
    local note = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    note:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    note:SetText("Choose a guide. It opens in a tab.")

    local close = CreateFrame("Button", nil, picker, "BackdropTemplate")
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", -8, -8)
    paint(close, 0.14, 0.12, 0.08, 0.95)
    close.text = close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    close.text:SetPoint("CENTER", 0, 1)
    close.text:SetText("x")
    close:SetScript("OnClick", function()
        picker:Hide()
    end)

    pickerSearch = CreateFrame("EditBox", nil, picker, "BackdropTemplate")
    pickerSearch:SetHeight(24)
    pickerSearch:SetPoint("TOPLEFT", 12, -52)
    pickerSearch:SetPoint("TOPRIGHT", -12, -52)
    pickerSearch:SetAutoFocus(false)
    pickerSearch:SetFontObject("GameFontHighlightSmall")
    pickerSearch:SetTextInsets(8, 8, 0, 0)
    paint(pickerSearch, 0.04, 0.04, 0.05, 0.95)
    pickerSearch.hint = pickerSearch:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    pickerSearch.hint:SetPoint("LEFT", 8, 0)
    pickerSearch.hint:SetText("Search guides")
    pickerSearch:SetScript("OnTextChanged", function()
        refreshPicker()
    end)
    pickerSearch:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        picker:Hide()
    end)
    pickerSearch:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    picker:SetScript("OnHide", function()
        if pickerSearch then
            pickerSearch:ClearFocus()
        end
    end)

    local function wheelPicker(_, delta)
        if not pickerSlider or not pickerSlider:IsShown() then
            return
        end
        local value = (pickerSlider:GetValue() or 0) - delta * 36
        local _, maxScroll = pickerSlider:GetMinMaxValues()
        if value < 0 then
            value = 0
        end
        if maxScroll and value > maxScroll then
            value = maxScroll
        end
        pickerSlider:SetValue(value)
    end

    pickerScroll = CreateFrame("ScrollFrame", nil, picker)
    pickerScroll:SetPoint("TOPLEFT", 12, -84)
    pickerScroll:SetPoint("BOTTOMRIGHT", -26, 20)
    pickerContent = CreateFrame("Frame", nil, pickerScroll)
    pickerContent:SetSize(300, 1)
    pickerScroll:SetScrollChild(pickerContent)
    pickerScroll:EnableMouseWheel(true)
    pickerScroll:SetScript("OnMouseWheel", wheelPicker)

    pickerSlider = attachPanelScrollBar(picker, pickerScroll, "JustLevelGuideScrollBar", wheelPicker, function(_, value)
        if sliderGuard or not pickerScroll then
            return
        end
        pickerScroll:SetVerticalScroll(tonumber(value) or 0)
    end)

    pickerEmpty = picker:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    pickerEmpty:SetPoint("TOP", pickerScroll, "TOP", 0, -24)
    pickerEmpty:SetText("No guides match.")
    pickerEmpty:Hide()

    attachResizeGrip(picker, function()
        setFrameResizeBounds(picker, 240, 160)
        picker:StartSizing("BOTTOMRIGHT")
    end, function()
        savePickerSize()
        savePickerPoint(picker)
        nudgeOnScreen(picker)
        refreshPicker()
    end)

    pickerScroll:SetScript("OnSizeChanged", function()
        refreshPicker()
    end)
    applyPickerSize()
    if JustLevelGamepad and JustLevelGamepad.Wire then
        JustLevelGamepad.Wire(picker, {
            footerName = "JustLevelGuideFooter",
            scrollFrame = pickerScroll,
            scrollBar = pickerSlider,
            onClose = function(self)
                self:Hide()
                return true
            end,
        })
    end
end

local function headerSlot(fromRight)
    return -(LAYOUT.HEADER_EDGE + (fromRight - 1) * (LAYOUT.HEADER_BTN + LAYOUT.HEADER_GAP))
end

local function finishHeaderButton(button, fromRight)
    button:SetSize(LAYOUT.HEADER_BTN, LAYOUT.HEADER_BTN)
    button:SetPoint("TOPRIGHT", headerSlot(fromRight), -6)
    paintChrome(button, false)
    button:SetFrameLevel((pane:GetFrameLevel() or 0) + 6)
end

local function closePane()
    if not db or not db.enabled then
        return
    end
    db.enabled = false
    if GameTooltip then
        GameTooltip:Hide()
    end
    applyPaneVisibility()
    if onChanged then
        onChanged()
    end
    sayReopen()
end

local function buildTabBar()
    tabClip = CreateFrame("Frame", nil, pane)
    tabClip:SetPoint("TOPLEFT", 6, -4)
    tabClip:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -LAYOUT.TAB_RIGHT, -4)
    tabClip:SetHeight(26)
    if tabClip.SetClipsChildren then
        tabClip:SetClipsChildren(true)
    end
    tabClip:EnableMouseWheel(true)
    tabClip:SetScript("OnMouseWheel", wheelTabs)

    leftArrow = CreateFrame("Button", nil, pane, "BackdropTemplate")
    leftArrow:SetPoint("TOPLEFT", pane, "TOPLEFT", LAYOUT.TAB_LEFT, -6)
    bindArrow(leftArrow, "left", "<")

    rightArrow = CreateFrame("Button", nil, pane, "BackdropTemplate")
    rightArrow:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -LAYOUT.TAB_RIGHT, -6)
    bindArrow(rightArrow, "right", ">")

    pane.plus = CreateFrame("Button", nil, pane, "BackdropTemplate")
    finishHeaderButton(pane.plus, 3)
    pane.plus.text = pane.plus:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    pane.plus.text:SetPoint("CENTER", 0, 1)
    pane.plus.text:SetText("+")
    pane.plus:SetScript("OnClick", togglePicker)
    pane.plus:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = chromeColor()
        GameTooltip:SetText("Open a guide", r, g, b)
        GameTooltip:AddLine("Pick a guide from the list. Folders open and close. Dungeon brackets sit under Dungeons. Professions lists the ones you have, and Inactive holds the rest. Each guide you open stays as a tab on this character. Drag a tab to change its order.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    pane.plus:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    pane.gear = CreateFrame("Button", nil, pane, "BackdropTemplate")
    finishHeaderButton(pane.gear, 2)
    pane.gear.icon = pane.gear:CreateTexture(nil, "ARTWORK")
    pane.gear.icon:SetTexture("Interface\\AddOns\\JustLevel\\JustLevelGear")
    pane.gear.icon:SetSize(16, 16)
    pane.gear.icon:SetPoint("CENTER")
    pane.gear.icon:SetVertexColor(chromeColor())
    pane.gear:SetScript("OnClick", function()
        JustLevelUI.OpenOptions()
    end)
    pane.gear:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = chromeColor()
        GameTooltip:SetText("Options", r, g, b)
        GameTooltip:AddLine("Level range, instances, quests to avoid, automation, pathing, theme, and window transparency.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    pane.gear:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    pane.dismiss = CreateFrame("Button", nil, pane, "BackdropTemplate")
    finishHeaderButton(pane.dismiss, 1)
    pane.dismiss.text = pane.dismiss:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    pane.dismiss.text:SetPoint("CENTER", 0, 1)
    pane.dismiss.text:SetText("X")
    pane.dismiss:SetScript("OnClick", closePane)
    pane.dismiss:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = chromeColor()
        GameTooltip:SetText("Close", r, g, b)
        GameTooltip:AddLine("/jl opens the window again.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    pane.dismiss:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    JustLevelUI.ApplyTheme()
end

function JustLevelUI.ApplyTheme()
    if db then
        db.theme = JustLevelUI.NormalizeTheme(db.theme)
    end
    local r, g, b = chromeColor()
    if pane then
        local pr, pg, pb = JustLevelUI.ThemePaneWash(themeKey())
        paint(pane, pr, pg, pb, 1)
    end
    if targetPane then
        local pr, pg, pb = JustLevelUI.ThemePaneWash(themeKey())
        paint(targetPane, pr, pg, pb, 1)
    end
    if skip and skip.pane then
        local pr, pg, pb = JustLevelUI.ThemeRowWash(themeKey(), false)
        paint(skip.pane, pr, pg, pb, 1)
    end
    if pane and pane.plus and pane.plus.text then
        pane.plus.text:SetTextColor(r, g, b)
        paintChrome(pane.plus, false)
    end
    if pane and pane.dismiss and pane.dismiss.text then
        pane.dismiss.text:SetTextColor(r, g, b)
        paintChrome(pane.dismiss, false)
    end
    if pane and pane.gear then
        paintChrome(pane.gear, false)
        if pane.gear.icon then
            pane.gear.icon:SetVertexColor(r, g, b)
        end
    end
    if leftArrow and leftArrow.text then
        leftArrow.text:SetTextColor(r, g, b)
        if leftArrow:IsShown() then
            paintChrome(leftArrow, overflowSide == "left")
        end
    end
    if rightArrow and rightArrow.text then
        rightArrow.text:SetTextColor(r, g, b)
        if rightArrow:IsShown() then
            paintChrome(rightArrow, overflowSide == "right")
        end
    end
    local menuMark = card.menuMark
    if menuMark and menuMark.text then
        menuMark.text:SetTextColor(r, g, b)
        if menuMark:IsShown() then
            paint(menuMark, 0.14, 0.12, 0.08, 0.95)
        end
    end
    local menuMarkRight = card.menuMarkRight
    if menuMarkRight and menuMarkRight.text then
        menuMarkRight.text:SetTextColor(r, g, b)
        if menuMarkRight:IsShown() then
            paint(menuMarkRight, 0.14, 0.12, 0.08, 0.95)
        end
    end
    if refreshTabs then
        refreshTabs()
    end
    if JustLevelUI.PaintTargetFonts then
        JustLevelUI.PaintTargetFonts()
    end
    if JustLevelUI.SyncFestiveTheme then
        JustLevelUI.SyncFestiveTheme()
    end
end

local function wireSecureClick(button)
    -- Forever follows ActionButtonUseKeyDown. Register both edges and force
    -- mouse clicks onto the release, or the secure action never runs.
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("useOnKeyDown", false)
end

-- The key binding clicks this button. The row list is written while out of
-- combat. The click handler then walks that list, including during a fight.
local function ensureCycleButton()
    if cycleButton or type(CreateFrame) ~= "function" then
        return cycleButton
    end
    cycleButton = CreateFrame("Button", "JustLevelCycleTarget", UIParent, "SecureActionButtonTemplate")
    cycleButton:SetSize(1, 1)
    cycleButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -2, 2)
    cycleButton:SetAlpha(0)
    cycleButton:EnableMouse(false)
    cycleButton:Show()
    wireSecureClick(cycleButton)
    cycleButton:SetAttribute("type", nil)
    cycleButton:SetAttribute("count", 0)
    cycleButton:SetAttribute("index", 1)
    if type(SecureHandlerWrapScript) == "function" then
        -- Pre-body must return a message or the post snippet never runs.
        SecureHandlerWrapScript(cycleButton, "OnClick", cycleButton, "return nil, true", JustLevelFilter.CYCLE_TARGET_AFTER)
    end
    cycleButton:SetScript("PreClick", function(self)
        if combatLocked() then
            return
        end
        local index = self:GetAttribute("index") or 1
        if self:GetAttribute("kill" .. index) ~= "1" then
            return
        end
        local name = self:GetAttribute("name" .. index)
        local macro = killPressMacro(name)
        if not macro then
            return
        end
        self:SetAttribute("type", "macro")
        self:SetAttribute("macrotext", macro)
    end)
    return cycleButton
end

syncCycleTarget = function(rows)
    local button = ensureCycleButton()
    if not button or (InCombatLockdown and InCombatLockdown()) then
        return
    end
    local entries, parts = {}, {}
    for i = 1, #(rows or {}) do
        local row = rows[i]
        local name = row and row.name
        local fresh, keep = JustLevelFilter.CycleTargetMacros(name, row and row.kill)
        if fresh then
            entries[#entries + 1] = {
                name = name,
                fresh = fresh,
                keep = keep or fresh,
                kill = row.kill and true or false,
            }
            parts[#parts + 1] = (row.kill and "k:" or "n:") .. name
        end
    end
    local sig = table.concat(parts, "|")
    if sig == cycleSig then
        return
    end
    cycleSig = sig
    local count = #entries
    button:SetAttribute("count", count)
    button:SetAttribute("index", 1)
    if count > 0 then
        button:SetAttribute("type", "macro")
        button:SetAttribute("macrotext", entries[1].fresh)
    else
        button:SetAttribute("type", nil)
        button:SetAttribute("macrotext", nil)
    end
    local limit = LAYOUT.TARGET_ROWS
    if count > limit then
        limit = count
    end
    for i = 1, limit do
        local entry = entries[i]
        if entry then
            button:SetAttribute("name" .. i, entry.name)
            button:SetAttribute("fresh" .. i, entry.fresh)
            button:SetAttribute("keep" .. i, entry.keep)
            button:SetAttribute("kill" .. i, entry.kill and "1" or nil)
        else
            button:SetAttribute("name" .. i, nil)
            button:SetAttribute("fresh" .. i, nil)
            button:SetAttribute("keep" .. i, nil)
            button:SetAttribute("kill" .. i, nil)
        end
    end
end

-- The target rows are secure buttons, and the quest item is a secure
-- button anchored to the quest log. StartMoving and StopMovingOrSizing
-- on either window are protected in combat and raise ADDON_ACTION_BLOCKED,
-- so a drag leaves those calls alone. Out of combat the window follows
-- the cursor. In combat an outline follows instead, and the window moves
-- to that outline once combat ends.
-- Positions are UI units from the bottom-left of the screen. grab is the
-- cursor's offset inside the window when the drag began, so that spot
-- stays under the pointer. The rect is clamped to the screen.
function JustLevelUI.TargetDragRect(cursorX, cursorY, grabX, grabY, width, height, screenW, screenH)
    local w = width or 0
    local h = height or 0
    if w < 0 then
        w = 0
    end
    if h < 0 then
        h = 0
    end
    local left = (cursorX or 0) - (grabX or 0)
    local bottom = (cursorY or 0) - (grabY or 0)
    local sw = screenW or 0
    local sh = screenH or 0
    if sw > 0 and w > 0 then
        if w >= sw then
            left = 0
        elseif left < 0 then
            left = 0
        elseif left + w > sw then
            left = sw - w
        end
    end
    if sh > 0 and h > 0 then
        if h >= sh then
            bottom = 0
        elseif bottom < 0 then
            bottom = 0
        elseif bottom + h > sh then
            bottom = sh - h
        end
    end
    return left, bottom, w, h
end

-- "frame" moves the real window. "outline" draws the stand-in.
-- "place" writes the drop onto the window. "defer" keeps the outline
-- until combat ends. "wait" does nothing yet.
function JustLevelUI.TargetDragAction(phase, inCombat)
    if phase == "start" or phase == "move" then
        if inCombat then
            return "outline"
        end
        return "frame"
    end
    if phase == "stop" then
        if inCombat then
            return "defer"
        end
        return "place"
    end
    if phase == "apply" then
        if inCombat then
            return "wait"
        end
        return "place"
    end
    return "wait"
end

local function makeWindowDrag(spec)
    local drag = {
        active = false,
        pending = false,
        grabX = 0,
        grabY = 0,
        left = 0,
        bottom = 0,
        width = spec.width,
        height = spec.height,
    }

    function drag.frame()
        return spec.frame()
    end

    function drag.cursor()
        if type(GetCursorPosition) ~= "function" then
            return nil
        end
        local x, y = GetCursorPosition()
        if type(x) ~= "number" or type(y) ~= "number" then
            return nil
        end
        local scale = 1
        local frame = drag.frame()
        if frame and frame.GetEffectiveScale then
            scale = frame:GetEffectiveScale() or 1
        elseif UIParent and UIParent.GetEffectiveScale then
            scale = UIParent:GetEffectiveScale() or 1
        end
        if not scale or scale == 0 then
            scale = 1
        end
        return x / scale, y / scale
    end

    function drag.box(frame)
        local left, bottom = 0, 0
        local width = spec.width
        local height = spec.height
        if not frame then
            return left, bottom, width, height
        end
        if frame.GetLeft then
            left = frame:GetLeft() or 0
        end
        if frame.GetBottom then
            bottom = frame:GetBottom() or 0
        end
        if frame.GetWidth then
            local w = frame:GetWidth()
            if type(w) == "number" and w >= 1 then
                width = w
            end
        end
        if frame.GetHeight then
            local h = frame:GetHeight()
            if type(h) == "number" and h >= 1 then
                height = h
            end
        end
        return left, bottom, width, height
    end

    function drag.ensureGhost()
        if drag.ghost or type(CreateFrame) ~= "function" then
            return drag.ghost
        end
        local ghost = CreateFrame("Frame", spec.outline, UIParent, "BackdropTemplate")
        ghost:SetFrameStrata("HIGH")
        ghost:SetClampedToScreen(true)
        ghost:EnableMouse(false)
        local r, g, b = 1, 0.82, 0
        if spec.themed then
            r, g, b = chromeColor()
        end
        ghost.justLevelBorder = { r, g, b }
        paint(ghost, r, g, b, 0.15)
        ghost.label = ghost:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        ghost.label:SetPoint("CENTER")
        ghost.label:SetJustifyH("CENTER")
        ghost.label:SetJustifyV("MIDDLE")
        ghost.label:SetWordWrap(true)
        ghost.label:SetTextColor(r, g, b)
        ghost.label:SetText("Moves after combat")
        ghost:Hide()
        drag.ghost = ghost
        return ghost
    end

    function drag.paintTheme()
        local ghost = drag.ghost
        if not spec.themed or not ghost then
            return
        end
        local r, g, b = chromeColor()
        ghost.justLevelBorder = { r, g, b }
        paint(ghost, r, g, b, 0.15)
        if ghost.label then
            ghost.label:SetTextColor(r, g, b)
        end
    end

    function drag.hideOutline()
        if drag.ghost then
            drag.ghost:Hide()
        end
    end

    function drag.showOutline(left, bottom, width, height)
        local ghost = drag.ensureGhost()
        if not ghost then
            return
        end
        local w = width or 0
        local h = height or 0
        if w < 1 then
            w = 1
        end
        if h < 1 then
            h = 1
        end
        ghost:SetSize(w, h)
        ghost:ClearAllPoints()
        ghost:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left or 0, bottom or 0)
        if ghost.label then
            ghost.label:SetWidth(math.max(1, w - 24))
            ghost.label:Show()
        end
        ghost:Show()
    end

    function drag.move(left, bottom, save)
        local frame = drag.frame()
        if not frame or combatLocked() then
            return false
        end
        frame:ClearAllPoints()
        frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left or 0, bottom or 0)
        if save then
            spec.save()
        end
        return true
    end

    function drag.follow()
        if not drag.active then
            return
        end
        local cx, cy = drag.cursor()
        if not cx then
            return
        end
        local frame = drag.frame()
        if frame and not combatLocked() then
            local _, _, width, height = drag.box(frame)
            drag.width = width
            drag.height = height
        end
        local sw, sh = screenSize()
        local left, bottom, width, height = JustLevelUI.TargetDragRect(
            cx, cy,
            drag.grabX, drag.grabY,
            drag.width, drag.height,
            sw, sh
        )
        drag.left = left
        drag.bottom = bottom
        drag.width = width
        drag.height = height
        local action = JustLevelUI.TargetDragAction("move", combatLocked())
        if action == "frame" and drag.move(left, bottom, false) then
            drag.hideOutline()
            return
        end
        drag.showOutline(left, bottom, width, height)
    end

    function drag.begin(frame)
        if spec.onBegin then
            spec.onBegin()
        end
        local cx, cy = drag.cursor()
        if not cx then
            return
        end
        local left, bottom, width, height = drag.box(frame)
        drag.active = true
        drag.pending = false
        drag.grabX = cx - left
        drag.grabY = cy - bottom
        drag.left = left
        drag.bottom = bottom
        drag.width = width
        drag.height = height
        if spec.ownsUpdate and frame and frame.SetScript then
            frame:SetScript("OnUpdate", drag.follow)
        end
        drag.follow()
    end

    function drag.stop()
        if not drag.active then
            return
        end
        drag.follow()
        drag.active = false
        if spec.ownsUpdate then
            local frame = drag.frame()
            if frame and frame.SetScript then
                frame:SetScript("OnUpdate", nil)
            end
        end
        local action = JustLevelUI.TargetDragAction("stop", combatLocked())
        if action == "place" and drag.move(drag.left, drag.bottom, true) then
            drag.pending = false
            drag.hideOutline()
            return
        end
        drag.pending = true
        spec.remember(drag.left, drag.bottom)
        drag.showOutline(drag.left, drag.bottom, drag.width, drag.height)
    end

    function drag.dismiss()
        drag.active = false
        drag.pending = false
        if spec.ownsUpdate then
            local frame = drag.frame()
            if frame and frame.SetScript then
                frame:SetScript("OnUpdate", nil)
            end
        end
        drag.hideOutline()
        if drag.frame() then
            spec.save()
        end
    end

    return drag
end

local function rememberScreenPoint(key, left, bottom)
    if not db then
        return
    end
    db[key] = {
        point = "BOTTOMLEFT",
        relativePoint = "BOTTOMLEFT",
        x = left,
        y = bottom,
    }
end

local targetDrag = makeWindowDrag({
    width = LAYOUT.TARGET_PANE_WIDTH,
    height = LAYOUT.TARGET_TITLE_H + LAYOUT.TARGET_PANE_PAD * 2,
    outline = "JustLevelTargetOutline",
    themed = true,
    ownsUpdate = true,
    frame = function()
        return targetPane
    end,
    remember = function(left, bottom)
        rememberScreenPoint("targetPoint", left, bottom)
    end,
    save = function()
        saveTargetPoint()
    end,
})

-- Title and row names follow the theme. Action lines and counts stay gray
-- and white so a finished count and a "Talk" line still read as secondary.
function JustLevelUI.PaintTargetFonts()
    local r, g, b = chromeColor()
    if targetPane and targetPane.title then
        targetPane.title:SetTextColor(r, g, b)
    end
    local itemsTitle = targetButtons.itemsTitle
    if itemsTitle and itemsTitle:IsShown() then
        itemsTitle:SetTextColor(r, g, b)
    end
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button.nameText and (button.mode == "kill" or button:IsShown()) then
            button.nameText:SetTextColor(r, g, b)
        end
    end
    local itemRows = targetButtons.items
    if type(itemRows) == "table" then
        for i = 1, #itemRows do
            local row = itemRows[i]
            if row and row:IsShown() and row.nameText then
                row.nameText:SetTextColor(r, g, b)
            end
        end
    end
    targetDrag.paintTheme()
end

local paneDrag = makeWindowDrag({
    width = 240,
    height = 160,
    outline = "JustLevelPaneOutline",
    frame = function()
        return pane
    end,
    onBegin = function()
        hideOverflow()
    end,
    remember = function(left, bottom)
        rememberScreenPoint("point", left, bottom)
    end,
    save = function()
        if pane and db then
            savePoint(pane)
        end
    end,
})

function JustLevelUI.TargetDragPending()
    return targetDrag.pending or targetDrag.active or (targetPane and targetPane.justLevelStopSizing) or false
end

function JustLevelUI.ApplyTargetDrag()
    if targetDrag.active then
        targetDrag.follow()
    elseif targetDrag.pending and JustLevelUI.TargetDragAction("apply", combatLocked()) == "place" then
        if targetDrag.move(targetDrag.left, targetDrag.bottom, true) then
            targetDrag.pending = false
            targetDrag.hideOutline()
        end
    end
    if not targetPane or not targetPane.justLevelStopSizing or combatLocked() then
        return
    end
    targetPane:StopMovingOrSizing()
    targetPane.justLevelStopSizing = nil
    targetPane.justLevelSizing = nil
    JustLevelUI.SaveTargetSize()
    saveTargetPoint()
    nudgeOnScreen(targetPane)
    layoutTargets()
end

function JustLevelUI.PaneDragPending()
    return paneDrag.pending or paneDrag.active or (pane and pane.justLevelStopSizing) or false
end

function JustLevelUI.ApplyPaneDrag()
    if paneDrag.active then
        paneDrag.follow()
    elseif paneDrag.pending and JustLevelUI.TargetDragAction("apply", combatLocked()) == "place" then
        if paneDrag.move(paneDrag.left, paneDrag.bottom, true) then
            paneDrag.pending = false
            paneDrag.hideOutline()
        end
    end
    if not pane or not pane.justLevelStopSizing or combatLocked() then
        return
    end
    pane:StopMovingOrSizing()
    pane.justLevelStopSizing = nil
    pane.justLevelSizing = nil
    JustLevelUI.PinResizeTopLeft(pane)
    saveSize()
    savePoint(pane)
    nudgeOnScreen(pane)
    layout()
    if refreshTabs then
        refreshTabs()
    end
end

local function buildItemButton()
    itemButton = CreateFrame("Button", "JustLevelItemButton", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
    itemButton:SetSize(52, 52)
    do
        local pr, pg, pb = JustLevelUI.ThemePaneWash(themeKey())
        paint(itemButton, pr, pg, pb, 1)
    end
    itemButton.icon = itemButton:CreateTexture(nil, "ARTWORK")
    itemButton.icon:SetPoint("TOPLEFT", 6, -6)
    itemButton.icon:SetPoint("BOTTOMRIGHT", -6, 6)
    -- The sweep covers the icon, same as an action button. Events stay on a
    -- plain frame so the secure item button is not registered for them.
    itemButton.cooldown = CreateFrame("Cooldown", "JustLevelItemButtonCooldown", itemButton, "CooldownFrameTemplate")
    itemButton.cooldown:SetAllPoints(itemButton.icon)
    if itemButton.cooldown.EnableMouse then
        itemButton.cooldown:EnableMouse(false)
    end
    if itemButton.cooldown.SetMouseClickEnabled then
        itemButton.cooldown:SetMouseClickEnabled(false)
    end
    if itemButton.cooldown.SetMouseMotionEnabled then
        itemButton.cooldown:SetMouseMotionEnabled(false)
    end
    if itemButton.cooldown.SetDrawSwipe then
        itemButton.cooldown:SetDrawSwipe(true)
    end
    itemButton.cooldownWatch = CreateFrame("Frame")
    itemButton.cooldownWatch:SetScript("OnEvent", function(_, event)
        if event == "BAG_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_COOLDOWN" or event == "ACTIONBAR_UPDATE_COOLDOWN" then
            JustLevelUI.RefreshItemCooldown()
        end
    end)
    pcall(itemButton.cooldownWatch.RegisterEvent, itemButton.cooldownWatch, "BAG_UPDATE_COOLDOWN")
    pcall(itemButton.cooldownWatch.RegisterEvent, itemButton.cooldownWatch, "SPELL_UPDATE_COOLDOWN")
    pcall(itemButton.cooldownWatch.RegisterEvent, itemButton.cooldownWatch, "ACTIONBAR_UPDATE_COOLDOWN")
    wireSecureClick(itemButton)
    itemButton:SetScript("OnEnter", function(self)
        local step = shown[1]
        if not step or not step.item then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if step.item.link then
            GameTooltip:SetHyperlink(step.item.link)
        else
            GameTooltip:SetText(step.item.name or "Quest item", 1, 1, 1)
        end
        GameTooltip:AddLine("Use this quest item", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    itemButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    itemButton:Hide()
end

local function buildTargets()
    targetPane = CreateFrame("Frame", "JustLevelTargetPane", UIParent, "BackdropTemplate")
    do
        local pr, pg, pb = JustLevelUI.ThemePaneWash(themeKey())
        paint(targetPane, pr, pg, pb, 1)
    end
    targetPane:SetSize(LAYOUT.TARGET_PANE_WIDTH, LAYOUT.TARGET_TITLE_H + LAYOUT.TARGET_PANE_PAD * 2)
    targetPane:SetClampedToScreen(true)
    targetPane:SetMovable(true)
    targetPane:SetResizable(true)
    targetPane:EnableMouse(true)
    targetPane:SetFrameStrata("MEDIUM")
    targetPane:SetFrameLevel((pane and pane:GetFrameLevel() or 10) + 5)
    targetPane:RegisterForDrag("LeftButton")
    targetPane:SetScript("OnDragStart", function(self)
        -- The corner grip claims this flag on mouse-down. A drag that begins
        -- there must not also move the window.
        if self.justLevelSizing then
            return
        end
        targetDrag.begin(self)
    end)
    targetPane:SetScript("OnDragStop", function()
        targetDrag.stop()
    end)
    targetPane:SetScript("OnMouseUp", function(_, button)
        if button ~= "RightButton" then
            return
        end
        if combatLocked() then
            if targetDrag.pending or targetDrag.active then
                targetDrag.dismiss()
            end
            return
        end
        targetDrag.active = false
        targetDrag.pending = false
        targetPane:SetScript("OnUpdate", nil)
        targetDrag.hideOutline()
        if db then
            db.targetPoint = nil
        end
        restoreTargetPoint()
        nudgeOnScreen(targetPane)
        saveTargetPoint()
    end)
    targetPane.title = targetPane:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetPane.title:SetPoint("TOPLEFT", LAYOUT.TARGET_PANE_PAD, -6)
    targetPane.title:SetPoint("TOPRIGHT", -LAYOUT.TARGET_PANE_PAD, -6)
    targetPane.title:SetJustifyH("LEFT")
    targetPane.title:SetText("Targets")
    targetPane.title:SetTextColor(chromeColor())
    targetPane:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Targets", chromeColor())
        GameTooltip:AddLine("Drag to move. Drag the corner to resize. Right-click to reset.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("In combat, an outline follows. The window moves when combat ends. Right-click cancels the outline.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("Key Bindings, Cycle targets, steps through these rows.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    targetPane:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    restoreTargetPoint()
    targetPane:Hide()

    for i = 1, LAYOUT.TARGET_ROWS do
        local button = CreateFrame("Button", "JustLevelTarget" .. i, targetPane, "SecureActionButtonTemplate,BackdropTemplate")
        button:SetHeight(36)
        do
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(button, rr, rg, rb, 1)
        end
        button.portrait = button:CreateTexture(nil, "BACKGROUND")
        button.portrait:SetPoint("TOPLEFT", 0, 0)
        button.portrait:SetPoint("BOTTOMLEFT", 0, 0)
        button.portrait:SetWidth(36)
        button.portrait:Hide()
        button.model = CreateFrame("PlayerModel", nil, button)
        button.model:SetPoint("TOPLEFT", 3, -3)
        button.model:SetPoint("BOTTOMLEFT", 3, 3)
        button.model:SetWidth(30)
        button.model:EnableMouse(false)
        button.model:SetFrameLevel(button:GetFrameLevel() + 1)
        button.model:Hide()
        button.model:SetScript("OnModelLoaded", function(self)
            zoomPortraitModel(self)
        end)
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetSize(24, 24)
        button.icon:SetPoint("LEFT", 6, 0)
        button.icon:Hide()
        button.nameText = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.nameText:SetPoint("LEFT", 36, 6)
        button.nameText:SetJustifyH("LEFT")
        button.nameText:SetWordWrap(false)
        button.actionText = button:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        button.actionText:SetPoint("LEFT", 36, -8)
        button.actionText:SetJustifyH("LEFT")
        button.countText = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.countText:SetPoint("RIGHT", -8, 0)
        button.countText:Hide()
        wireSecureClick(button)
        button:SetScript("PreClick", function(self, mouseButton)
            -- Shift-click with chat open types the mob or NPC name. Out of
            -- combat the secure macro is cleared for this press so targeting
            -- does not also run. In combat attributes stay locked.
            if (not mouseButton or mouseButton == "LeftButton") and JustLevelUI.ShiftChatWanted() then
                local chatName = JustLevelUI.TargetChatName(self)
                if chatName and JustLevelUI.InsertChatText(chatName) then
                    if not combatLocked() then
                        self.justLevelChatType = self:GetAttribute("type")
                        self.justLevelChatMacro = self:GetAttribute("macrotext")
                        self:SetAttribute("type", nil)
                        self.justLevelChatHold = true
                    end
                    return
                end
            end
            if self.mode ~= "kill" or combatLocked() then
                return
            end
            local name = self.killName
            local board = campBoard
            if not name or not board or not board.inArea then
                return
            end
            local macro = killPressMacro(name)
            if not macro then
                return
            end
            self:SetAttribute("type", "macro")
            self:SetAttribute("macrotext", macro)
        end)
        button:SetScript("PostClick", function(self)
            if self.justLevelChatHold then
                self.justLevelChatHold = nil
                if combatLocked() then
                    secureDirty = true
                else
                    self:SetAttribute("type", self.justLevelChatType)
                    self:SetAttribute("macrotext", self.justLevelChatMacro)
                end
                self.justLevelChatType = nil
                self.justLevelChatMacro = nil
            end
            if self.mode ~= "kill" then
                return
            end
            if combatLocked() then
                secureDirty = true
                return
            end
            local macro = JustLevelFilter.HostileTargetMacro(self.killName)
            if macro then
                self:SetAttribute("type", "macro")
                self:SetAttribute("macrotext", macro)
            end
        end)
        button:SetScript("OnEnter", function(self)
            if self.mode == "kill" and self.killName then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.killName, chromeColor())
                local progress = self.killProgress
                if progress then
                    GameTooltip:AddLine(progress, 1, 1, 1)
                end
                GameTooltip:AddLine("Target the nearest untapped one and mark it with a skull.", 0.8, 0.8, 0.8, true)
                GameTooltip:AddLine("A dead one loses its skull. A tagged one is dropped.", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
                return
            end
            local name = JustLevelUI.TargetPaneRowName(self)
            if not name or name == "" then
                return
            end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(name, chromeColor())
            local action = self.actionText and self.actionText:GetText()
            if action and action ~= "" then
                GameTooltip:AddLine("Target " .. name .. " to " .. action:lower() .. ".", 0.8, 0.8, 0.8, true)
                if action == "Turn in" or action == "Pick up" or action == "Talk" then
                    GameTooltip:AddLine("Marks a friendly with a star.", 0.8, 0.8, 0.8, true)
                elseif action == "Kill" or action == "Collect" then
                    GameTooltip:AddLine("Marks a hostile with a skull.", 0.8, 0.8, 0.8, true)
                end
            end
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        button:Hide()
        targetButtons[i] = button
    end

    -- Items section under Targets: same row chrome, item icon + bag count.
    -- Hung on targetButtons so this chunk stays under Lua's local limit.
    local itemsTitle = targetPane:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    itemsTitle:SetJustifyH("LEFT")
    itemsTitle:SetText("Items")
    itemsTitle:SetTextColor(chromeColor())
    itemsTitle:Hide()
    targetButtons.itemsTitle = itemsTitle

    local itemRows = {}
    targetButtons.items = itemRows
    for i = 1, LAYOUT.ITEM_ROWS do
        local row = CreateFrame("Button", "JustLevelTargetItem" .. i, targetPane, "SecureActionButtonTemplate,BackdropTemplate")
        row:SetHeight(32)
        do
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(row, rr, rg, rb, 1)
        end
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(22, 22)
        row.icon:SetPoint("LEFT", 6, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.nameText:SetPoint("LEFT", 36, 0)
        row.nameText:SetPoint("RIGHT", -8, 0)
        row.nameText:SetJustifyH("LEFT")
        row.nameText:SetWordWrap(false)
        row.countText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.countText:SetPoint("RIGHT", -8, 0)
        row.countText:Hide()
        wireSecureClick(row)
        row:SetScript("PreClick", function(self, mouseButton, down)
            -- Shift-click with chat open inserts the item link. Out of combat
            -- the secure item action is cleared for this press so the item is
            -- not also used. In combat attributes stay locked.
            if down then
                return
            end
            if (not mouseButton or mouseButton == "LeftButton") and JustLevelUI.ShiftChatWanted() then
                if JustLevelUI.ShiftChatInsert(JustLevelUI.ItemChatLink(self.itemId, self.itemName or (self.nameText and self.nameText:GetText()))) then
                    if not combatLocked() then
                        self.justLevelChatType = self:GetAttribute("type")
                        self.justLevelChatItem = self:GetAttribute("item")
                        self:SetAttribute("type", nil)
                        self.justLevelChatHold = true
                    end
                end
            end
        end)
        row:SetScript("PostClick", function(self)
            if not self.justLevelChatHold then
                return
            end
            self.justLevelChatHold = nil
            if combatLocked() then
                secureDirty = true
            else
                self:SetAttribute("type", self.justLevelChatType)
                self:SetAttribute("item", self.justLevelChatItem)
            end
            self.justLevelChatType = nil
            self.justLevelChatItem = nil
        end)
        row:SetScript("OnEnter", function(self)
            local id = tonumber(self.itemId)
            if not id or id <= 0 or not GameTooltip then
                return
            end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local shownTip = pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. id)
            if shownTip then
                GameTooltip:AddLine("Use this quest item", 0.8, 0.8, 0.8)
                GameTooltip:Show()
            else
                GameTooltip:SetText(self.nameText and self.nameText:GetText() or "Quest item", chromeColor())
                GameTooltip:AddLine("Use this quest item", 0.8, 0.8, 0.8)
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function()
            if GameTooltip then
                GameTooltip:Hide()
            end
        end)
        row:EnableMouse(true)
        row:Hide()
        itemRows[i] = row
    end

    attachResizeGrip(targetPane, function()
        if combatLocked() then
            targetPane.justLevelSizing = nil
            return
        end
        targetPane.justLevelSizing = true
        local contentH = targetPane.justLevelContentH or JustLevelUI.TargetContentHeight(-(LAYOUT.TARGET_TITLE_H + 4))
        setFrameResizeBounds(targetPane, JustLevelUI.TargetMinWidth(), contentH)
        targetPane:StartSizing("BOTTOMRIGHT")
    end, function()
        targetPane.justLevelSizing = nil
        JustLevelUI.SaveTargetSize()
        saveTargetPoint()
        nudgeOnScreen(targetPane)
        layoutTargets()
    end, true)
    if JustLevelGamepad and JustLevelGamepad.Wire then
        -- Wire only; JustLevelGamepad no longer FrameShown/FrameHidden (Hide/DeactivateBinding taint).
        JustLevelGamepad.Wire(targetPane, {
            footerName = "JustLevelTargetFooter",
            passive = true,
            keepVisibleOnBack = true,
        })
    end
end

local function questLogIndex(questId)
    if type(questId) ~= "number" or questId <= 0 then
        return nil
    end
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questId)
        if ok and type(index) == "number" and index > 0 then
            return index
        end
    end
    if GetQuestLogIndexByID then
        local index = GetQuestLogIndexByID(questId)
        if type(index) == "number" and index > 0 then
            return index
        end
    end
    if not GetNumQuestLogEntries or not GetQuestLogTitle then
        return nil
    end
    local count = GetNumQuestLogEntries() or 0
    for i = 1, count do
        local _, _, _, _, isHeader, _, _, _, id = GetQuestLogTitle(i)
        if not isHeader and id == questId then
            return i
        end
    end
    return nil
end

-- Quest id on a classic quest-log row. C_QuestLog indexes are a different list,
-- so they are not used to decide whether this row is the quest.
local function classicQuestId(index)
    if not GetQuestLogTitle or type(index) ~= "number" or index <= 0 then
        return nil
    end
    local _, _, _, _, isHeader, _, _, _, id = GetQuestLogTitle(index)
    if not isHeader and type(id) == "number" and id > 0 then
        return id
    end
    local _, _, _, header, _, _, _, id8 = GetQuestLogTitle(index)
    if not header and type(id8) == "number" and id8 > 0 then
        return id8
    end
    return nil
end

-- Index for SelectQuestLogEntry. verified is true when the row's quest id matched.
local function classicIndexFor(questId)
    if type(questId) ~= "number" or questId <= 0 then
        return nil, false
    end
    if GetNumQuestLogEntries and GetQuestLogTitle then
        local count = GetNumQuestLogEntries() or 0
        for i = 1, count do
            if classicQuestId(i) == questId then
                return i, true
            end
        end
    end
    if GetQuestLogIndexByID then
        local index = GetQuestLogIndexByID(questId)
        if type(index) == "number" and index > 0 then
            local id = classicQuestId(index)
            if id == questId then
                return index, true
            end
            if id == nil then
                return index, false
            end
        end
    end
    return nil, false
end

local function playerInGroup()
    if IsInGroup then
        local ok, grouped = pcall(IsInGroup)
        if ok then
            return grouped and true or false
        end
    end
    if GetNumGroupMembers then
        local count = GetNumGroupMembers()
        if type(count) == "number" then
            return count > 0
        end
    end
    if GetNumSubgroupMembers then
        local count = GetNumSubgroupMembers()
        if type(count) == "number" then
            return count > 0
        end
    end
    if GetNumPartyMembers or GetNumRaidMembers then
        local party = GetNumPartyMembers and GetNumPartyMembers() or 0
        local raid = GetNumRaidMembers and GetNumRaidMembers() or 0
        return (party + raid) > 0
    end
    return nil
end

-- The quest log's own check, after that quest's log row is selected.
-- IsPushableQuest and the database sharable flag both say yes for quests
-- the log will not share, so neither one can turn Share on.
local function livePushable(questId)
    if not (SelectQuestLogEntry and GetQuestLogPushable) then
        return false
    end
    local index, verified = classicIndexFor(questId)
    if not index then
        return false
    end
    local previous = GetQuestLogSelection and GetQuestLogSelection()
    SelectQuestLogEntry(index)
    local selected = GetQuestLogSelection and GetQuestLogSelection()
    local selectedId = classicQuestId(selected)
    local push = false
    if selectedId == questId or (selectedId == nil and not verified) then
        push = GetQuestLogPushable() and true or false
    end
    if type(previous) == "number" and previous > 0 and previous ~= index then
        SelectQuestLogEntry(previous)
    end
    return push
end

local function questIsPushable(questId)
    return JustLevelFilter.CanShareQuest(livePushable(questId), playerInGroup())
end

-- Calls a Blizzard helper through securecallfunction. That restores this
-- addon's taint state after the call. It does not make Blizzard Lua
-- untainted, so prefer C APIs here over Lua helpers that write map or quest
-- frame state.
function JustLevelUI.SecureCall(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    if type(securecallfunction) == "function" then
        local ok = pcall(securecallfunction, fn, ...)
        return ok and true or false
    end
    local ok = pcall(fn, ...)
    return ok and true or false
end

local function selectQuest(questId)
    local classic = classicIndexFor(questId)
    local inLog = questLogIndex(questId)
    if not classic and not inLog then
        return nil
    end
    if C_QuestLog and C_QuestLog.SetSelectedQuest then
        JustLevelUI.SecureCall(C_QuestLog.SetSelectedQuest, questId)
    end
    if classic and SelectQuestLogEntry then
        JustLevelUI.SecureCall(SelectQuestLogEntry, classic)
    elseif not (C_QuestLog and C_QuestLog.SetSelectedQuest) and inLog and SelectQuestLogEntry then
        JustLevelUI.SecureCall(SelectQuestLogEntry, inLog)
    end
    return classic or inLog
end

-- Shift-click chat insert writes straight into the open chat edit box.
-- Blizzard's InsertLink helper can also write a macro, professions search,
-- or auction house search, which would run that Blizzard Lua under JustLevel
-- taint.
function JustLevelUI.ChatEditBox()
    local get = ChatEdit_GetActiveWindow
    if type(get) ~= "function" and type(ChatFrameUtil) == "table" then
        get = ChatFrameUtil.GetActiveWindow
    end
    if type(get) == "function" then
        local ok, box = pcall(get)
        if ok and box then
            return box
        end
    end
    if ACTIVE_CHAT_EDIT_BOX then
        return ACTIVE_CHAT_EDIT_BOX
    end
    return nil
end

function JustLevelUI.ShiftChatWanted()
    if type(IsShiftKeyDown) ~= "function" or not IsShiftKeyDown() then
        return false
    end
    return JustLevelUI.ChatEditBox() ~= nil
end

function JustLevelUI.InsertChatText(text)
    if type(text) ~= "string" or text == "" then
        return false
    end
    local box = JustLevelUI.ChatEditBox()
    if not box then
        return false
    end
    if type(box.Insert) ~= "function" then
        return false
    end
    box:Insert(text)
    if type(box.SetFocus) == "function" then
        box:SetFocus()
    end
    return true
end

function JustLevelUI.ShiftChatInsert(text)
    if not JustLevelUI.ShiftChatWanted() then
        return false
    end
    return JustLevelUI.InsertChatText(text)
end

-- Held quests use GetQuestLink. Talk to, turn-in, and other cards the player
-- does not hold have no log link, so the fallback builds Forever's native
-- |cff40c040|Hquest:id:level|h[name]|h|r from the known quest id. The card
-- name and level fill that link when they are already on the step.
function JustLevelUI.QuestChatLink(questId, title, questLevel)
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
    if type(title) ~= "string" or title == "" then
        if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
            local ok, value = pcall(C_QuestLog.GetTitleForQuestID, questId)
            if ok and type(value) == "string" and value ~= "" then
                title = value
            end
        end
    end
    if type(title) ~= "string" or title == "" then
        title = "Quest"
    else
        title = string.gsub(title, "|", "")
    end
    local level = tonumber(questLevel)
    if level then
        if level < 0 then
            level = -level
        end
        level = math.floor(level)
    else
        level = 0
    end
    return "|cff40c040|Hquest:" .. tostring(questId) .. ":" .. tostring(level) .. "|h[" .. title .. "]|h|r"
end

function JustLevelUI.ItemChatLink(itemId, name)
    itemId = tonumber(itemId)
    if not itemId or itemId <= 0 then
        return nil
    end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local ok, itemName, link = pcall(C_Item.GetItemInfo, itemId)
        if ok and type(link) == "string" and link ~= "" then
            return link
        end
        if ok and (type(name) ~= "string" or name == "") and type(itemName) == "string" then
            name = itemName
        end
    end
    if type(GetItemInfo) == "function" then
        local ok, itemName, link = pcall(GetItemInfo, itemId)
        if ok and type(link) == "string" and link ~= "" then
            return link
        end
        if ok and (type(name) ~= "string" or name == "") and type(itemName) == "string" then
            name = itemName
        end
    end
    if type(name) == "string" and name ~= "" then
        return "|Hitem:" .. itemId .. "|h[" .. name .. "]|h"
    end
    return nil
end

function JustLevelUI.TargetChatName(button)
    if type(button) ~= "table" then
        return nil
    end
    if button.mode == "kill" and type(button.killName) == "string" and button.killName ~= "" then
        return button.killName
    end
    return JustLevelUI.TargetPaneRowName(button)
end

-- Left-click opens Blizzard quest chrome for a held quest.
-- Never open Forever's map-side quest details or its quest popup from addon
-- code. Both run Blizzard Lua under JustLevel taint, and securecallfunction
-- does not clear that taint. The popup's ShowQuest stores questID and fills
-- the shared QuestInfo state. The map's details pane reads that state and
-- then writes WorldMapFrame.mapID tainted. Blizzard pin setup later blocks
-- SetPassThroughButtons or SetPropagateMouseClicks in combat with JustLevel
-- blamed. On Forever, select the quest and ask the client to open the map
-- on the quest's zone through C_Map.OpenWorldMap.
function JustLevelUI.OpenQuestLogPlan(api)
    api = type(api) == "table" and api or {}
    if not api.inLog then
        return "none"
    end
    if api.combat then
        return "select"
    end
    if api.securecall and api.clientOpenMap then
        return "securemap"
    end
    return "select"
end

-- The zone Blizzard's own quest details would show. Nil lets the client
-- open the map where the player is.
function JustLevelUI.QuestMapID(questId)
    if type(GetQuestUiMapID) ~= "function" then
        return nil
    end
    local ok, mapId = pcall(GetQuestUiMapID, questId)
    if not ok or type(mapId) ~= "number" or mapId <= 0 then
        return nil
    end
    return mapId
end

function card.questIsHeld(questId)
    if type(questId) ~= "number" or questId <= 0 then
        return false
    end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, onQuest = pcall(C_QuestLog.IsOnQuest, questId)
        if ok and onQuest then
            return true
        end
    end
    if classicIndexFor(questId) or questLogIndex(questId) then
        return true
    end
    return false
end

function card.openQuestInLog(questId)
    if type(questId) ~= "number" or questId <= 0 then
        return false
    end
    if not card.questIsHeld(questId) then
        return false
    end
    hideQuestMenu()
    if combatLocked() then
        selectQuest(questId)
        return true
    end
    local clientOpenMap = C_Map and C_Map.OpenWorldMap
    local plan = JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        combat = false,
        securecall = type(securecallfunction) == "function",
        clientOpenMap = type(clientOpenMap) == "function",
    })
    if plan == "none" then
        return false
    end
    if not selectQuest(questId) then
        return false
    end
    if plan == "securemap" and type(clientOpenMap) == "function" then
        -- Same pattern as OpenOptions: the client C opener raises
        -- WORLD_MAP_OPEN, so Blizzard opens the map and acquires pins itself.
        local mapId = JustLevelUI.QuestMapID(questId)
        if mapId then
            JustLevelUI.SecureCall(clientOpenMap, mapId)
        else
            JustLevelUI.SecureCall(clientOpenMap)
        end
        return true
    end
    return true
end

local function shareQuest(questId)
    if not selectQuest(questId) then
        return
    end
    if QuestLogPushQuest then
        JustLevelUI.SecureCall(QuestLogPushQuest)
    end
end

-- JustLevel's own confirm and copy dialog. Blizzard's StaticPopup writes its
-- shared dialog frames and layout state under the caller's taint. With the
-- gamepad UI that later blocks SetPreferredGamepadInteractTarget with
-- JustLevel blamed.
function JustLevelUI.EnsurePromptDialog()
    if JustLevelUI.promptDialog then
        return JustLevelUI.promptDialog
    end
    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end
    local frame = CreateFrame("Frame", "JustLevelPrompt", UIParent, "BackdropTemplate")
    frame:SetSize(380, 110)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -135)
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    paint(frame, 0.07, 0.07, 0.08, 0.97)
    frame:Hide()
    if UISpecialFrames then
        UISpecialFrames[#UISpecialFrames + 1] = "JustLevelPrompt"
    end
    if JustLevelGamepad and JustLevelGamepad.Ignore then
        JustLevelGamepad.Ignore(frame)
    end

    frame.text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.text:SetPoint("TOP", frame, "TOP", 0, -16)
    frame.text:SetWidth(340)
    frame.text:SetJustifyH("CENTER")

    local field = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    field:SetSize(348, 26)
    field:SetPoint("TOP", frame.text, "BOTTOM", 0, -10)
    paint(field, 0.03, 0.03, 0.04, 1)
    frame.field = field
    local box = CreateFrame("EditBox", nil, field)
    box:SetPoint("TOPLEFT", field, "TOPLEFT", 6, -4)
    box:SetPoint("BOTTOMRIGHT", field, "BOTTOMRIGHT", -6, 4)
    box:SetMultiLine(false)
    box:SetAutoFocus(false)
    box:SetFontObject("GameFontHighlight")
    if box.SetMaxLetters then
        box:SetMaxLetters(256)
    end
    local function dismiss(self)
        self:ClearFocus()
        frame:Hide()
    end
    box:SetScript("OnEscapePressed", dismiss)
    box:SetScript("OnEnterPressed", dismiss)
    frame.box = box

    local function makeButton()
        local button = CreateFrame("Button", nil, frame, "BackdropTemplate")
        button:SetSize(110, 24)
        paint(button, 0.14, 0.12, 0.08, 0.95)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        button.label:SetPoint("CENTER", 0, 1)
        button:SetScript("OnEnter", function(self)
            paint(self, 0.22, 0.18, 0.09, 0.98)
        end)
        button:SetScript("OnLeave", function(self)
            paint(self, 0.14, 0.12, 0.08, 0.95)
        end)
        return button
    end
    frame.accept = makeButton()
    frame.accept:SetScript("OnClick", function()
        local run = frame.onAccept
        frame.onAccept = nil
        frame:Hide()
        if run then
            run()
        end
    end)
    frame.cancel = makeButton()
    frame.cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 5, 14)
    frame.cancel:SetScript("OnClick", function()
        frame:Hide()
    end)
    frame:SetScript("OnHide", function(self)
        self.onAccept = nil
        self.box:ClearFocus()
    end)
    JustLevelUI.promptDialog = frame
    return frame
end

-- opts: text, copy (edit box value), accept, cancel, onAccept.
function JustLevelUI.ShowPromptDialog(opts)
    local frame = JustLevelUI.EnsurePromptDialog()
    if not frame then
        return false
    end
    frame.text:SetText(opts.text or "")
    local textHeight = frame.text:GetStringHeight() or 14
    local copy = type(opts.copy) == "string" and opts.copy or nil
    if copy then
        frame.field:Show()
        frame.box:SetText(copy)
    else
        frame.box:ClearFocus()
        frame.box:SetText("")
        frame.field:Hide()
    end
    frame.onAccept = opts.onAccept
    frame.accept.label:SetText(opts.accept or OKAY or "Okay")
    frame.accept:ClearAllPoints()
    if opts.cancel then
        frame.accept:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -5, 14)
        frame.cancel.label:SetText(opts.cancel)
        frame.cancel:Show()
    else
        frame.accept:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
        frame.cancel:Hide()
    end
    frame:SetHeight(16 + textHeight + (copy and 36 or 0) + 14 + 24 + 14)
    frame:Show()
    if frame.Raise then
        frame:Raise()
    end
    if copy then
        frame.box:SetFocus()
        frame.box:HighlightText()
    end
    return true
end

-- Blizzard's own abandon dialog would drop whatever quest is marked, so leave
-- that mark alone while one is open.
function JustLevelUI.BlizzardAbandonOpen()
    local find = StaticPopup_FindVisible or StaticPopup_Visible
    if type(find) ~= "function" then
        return false
    end
    local ok, plain = pcall(find, "ABANDON_QUEST")
    if ok and plain then
        return true
    end
    local okItems, items = pcall(find, "ABANDON_QUEST_WITH_ITEMS")
    return okItems and items and true or false
end

function JustLevelUI.AbandonPromptText(title, items)
    local pattern
    if items then
        pattern = type(ABANDON_QUEST_CONFIRM_WITH_ITEMS) == "string" and ABANDON_QUEST_CONFIRM_WITH_ITEMS
            or "Abandon %s and destroy %s?"
    else
        pattern = type(ABANDON_QUEST_CONFIRM) == "string" and ABANDON_QUEST_CONFIRM or "Abandon %s?"
    end
    local ok, text = pcall(string.format, pattern, title, items)
    if ok and type(text) == "string" then
        return text
    end
    if items then
        return "Abandon " .. tostring(title) .. " and destroy " .. tostring(items) .. "?"
    end
    return "Abandon " .. tostring(title) .. "?"
end

-- Yes on the abandon dialog marks this quest again right before dropping it,
-- so a mark changed while the dialog was open cannot drop another quest.
function JustLevelUI.ConfirmAbandonQuest(questId)
    if type(questId) ~= "number" or questId <= 0 or JustLevelUI.BlizzardAbandonOpen() then
        return false
    end
    local log = C_QuestLog
    local dropped = false
    if log and log.SetSelectedQuest and log.SetAbandonQuest and log.AbandonQuest then
        if log.IsOnQuest then
            local okOn, onQuest = pcall(log.IsOnQuest, questId)
            if okOn and not onQuest then
                return false
            end
        end
        local previous
        if log.GetSelectedQuest then
            local okSel, selected = pcall(log.GetSelectedQuest)
            if okSel and type(selected) == "number" then
                previous = selected
            end
        end
        if JustLevelUI.SecureCall(log.SetSelectedQuest, questId) and JustLevelUI.SecureCall(log.SetAbandonQuest) then
            local marked = questId
            if log.GetAbandonQuest then
                local okMark, id = pcall(log.GetAbandonQuest)
                marked = okMark and id or nil
            end
            if marked == questId then
                dropped = JustLevelUI.SecureCall(log.AbandonQuest)
            end
        end
        if previous and previous > 0 and previous ~= questId then
            JustLevelUI.SecureCall(log.SetSelectedQuest, previous)
        end
    elseif SetAbandonQuest and AbandonQuest and selectQuest(questId) then
        dropped = JustLevelUI.SecureCall(SetAbandonQuest) and JustLevelUI.SecureCall(AbandonQuest)
    end
    if dropped and PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_ABANDON_QUEST then
        PlaySound(SOUNDKIT.IG_QUEST_LOG_ABANDON_QUEST)
    end
    return dropped
end

-- Abandon selects the quest, marks it so the client lists the items it would
-- destroy, then asks in JustLevel's own dialog. SelectQuestLogEntry uses a
-- different index list and is left out of this path.
local function abandonQuest(questId, fallbackTitle)
    if type(questId) ~= "number" or questId <= 0 or JustLevelUI.BlizzardAbandonOpen() then
        return
    end
    local previous
    local modern = C_QuestLog and C_QuestLog.SetSelectedQuest and C_QuestLog.SetAbandonQuest
    if modern then
        if C_QuestLog.GetSelectedQuest then
            local ok, selected = pcall(C_QuestLog.GetSelectedQuest)
            if ok and type(selected) == "number" then
                previous = selected
            end
        end
        JustLevelUI.SecureCall(C_QuestLog.SetSelectedQuest, questId)
        JustLevelUI.SecureCall(C_QuestLog.SetAbandonQuest)
    elseif selectQuest(questId) then
        if SetAbandonQuest then
            JustLevelUI.SecureCall(SetAbandonQuest)
        end
    else
        return
    end

    local marked = questId
    if C_QuestLog and C_QuestLog.GetAbandonQuest then
        local ok, id = pcall(C_QuestLog.GetAbandonQuest)
        if ok and type(id) == "number" and id > 0 then
            marked = id
        end
    end
    -- A different quest was marked. Do not open a dialog that would drop that one.
    if marked ~= questId then
        if type(previous) == "number" and previous > 0 and C_QuestLog and C_QuestLog.SetSelectedQuest then
            JustLevelUI.SecureCall(C_QuestLog.SetSelectedQuest, previous)
        end
        return
    end

    local function firstText(...)
        for i = 1, select("#", ...) do
            local value = select(i, ...)
            if type(value) == "string" and value ~= "" then
                return value
            end
        end
        return nil
    end

    local title
    if QuestUtils_GetQuestName then
        local ok, value = pcall(QuestUtils_GetQuestName, marked)
        if ok then
            title = firstText(value)
        end
    end
    if not title and C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local ok, value = pcall(C_QuestLog.GetTitleForQuestID, marked)
        if ok then
            title = firstText(value)
        end
    end
    if not title and GetAbandonQuestName then
        title = firstText(GetAbandonQuestName())
    end
    title = title or firstText(fallbackTitle)

    local itemNames
    local hadItems = false
    if C_QuestLog and C_QuestLog.GetAbandonQuestItems then
        local ok, ids = pcall(C_QuestLog.GetAbandonQuestItems)
        if ok and type(ids) == "table" and #ids > 0 then
            hadItems = true
            local names = {}
            for i = 1, #ids do
                local name
                if C_Item and C_Item.GetItemNameByID then
                    local named, value = pcall(C_Item.GetItemNameByID, ids[i])
                    if named then
                        name = firstText(value)
                    end
                end
                if not name and GetItemInfo then
                    name = firstText(GetItemInfo(ids[i]))
                end
                if name then
                    names[#names + 1] = name
                end
            end
            itemNames = names
        end
    end
    if not hadItems and GetAbandonQuestItems then
        local listed = GetAbandonQuestItems()
        if type(listed) == "string" and listed ~= "" then
            hadItems = true
            itemNames = listed
        end
    end

    local _, promptTitle, extra = JustLevelFilter.AbandonPrompt(
        title,
        JustLevelFilter.AbandonItemList(itemNames),
        hadItems
    )
    JustLevelUI.ShowPromptDialog({
        text = JustLevelUI.AbandonPromptText(promptTitle, extra),
        accept = YES or "Yes",
        cancel = NO or "No",
        onAccept = function()
            JustLevelUI.ConfirmAbandonQuest(questId)
        end,
    })
    if modern and type(previous) == "number" and previous > 0 and previous ~= questId then
        JustLevelUI.SecureCall(C_QuestLog.SetSelectedQuest, previous)
    end
end

-- CopyToClipboard is protected on WoW Forever. It is AllowedWhenUntainted, and
-- this menu click is addon code, so the call raises ADDON_ACTION_FORBIDDEN.
-- pcall still shows that error. The address goes in an edit box for Ctrl+C.
function JustLevelUI.WowheadCopyPlan(api)
    api = type(api) == "table" and api or {}
    if api.popup then
        return "popup"
    end
    return "chat"
end

local function copyWowheadUrl(step)
    if type(step) ~= "table" then
        return
    end
    local name = step.title
    if C_QuestLog and C_QuestLog.GetTitleForQuestID and type(step.questId) == "number" then
        local ok, title = pcall(C_QuestLog.GetTitleForQuestID, step.questId)
        if ok and type(title) == "string" and title ~= "" then
            name = title
        end
    end
    local url = JustLevelFilter.WowheadUrl("quest", step.questId, name)
    if not url then
        return
    end
    local plan = JustLevelUI.WowheadCopyPlan({
        popup = type(CreateFrame) == "function" and UIParent ~= nil,
    })
    local shown = plan == "popup" and JustLevelUI.ShowPromptDialog({
        text = "Press Ctrl+C to copy this Wowhead URL.",
        copy = url,
        accept = CLOSE or OKAY or "Close",
    })
    if not shown and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  " .. url)
    end
end

-- A selectable copy of one debug or Trace report. CopyToClipboard is protected
-- here, same as the Wowhead address, so the text sits in an edit box.
-- The window stays up until the close button or Escape. A later chat line
-- does not hide it; only another explicit open replaces the text.
-- Optional title and hint cover Trace dumps (longer than one debug slice).
function JustLevelUI.ShowDebugCopy(text, titleText, hintText)
    if type(text) ~= "string" then
        text = ""
    end
    if type(titleText) ~= "string" or titleText == "" then
        titleText = "JustLevel debug"
    end
    if type(hintText) ~= "string" or hintText == "" then
        hintText = "Select the text and press Ctrl+C. Paste it in chat."
    end
    local frame = JustLevelUI.debugCopyFrame
    if not frame and CreateFrame then
        frame = CreateFrame("Frame", "JustLevelDebugCopy", UIParent, "BackdropTemplate")
        JustLevelUI.debugCopyFrame = frame
        frame:SetSize(440, 320)
        frame:SetPoint("CENTER")
        frame:SetFrameStrata("DIALOG")
        frame:SetClampedToScreen(true)
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function(self)
            self:StartMoving()
        end)
        frame:SetScript("OnDragStop", function(self)
            self:StopMovingOrSizing()
        end)
        paint(frame, 0.07, 0.07, 0.08, 0.97)
        frame:Hide()
        if UISpecialFrames then
            local listed = false
            for i = 1, #UISpecialFrames do
                if UISpecialFrames[i] == "JustLevelDebugCopy" then
                    listed = true
                    break
                end
            end
            if not listed then
                UISpecialFrames[#UISpecialFrames + 1] = "JustLevelDebugCopy"
            end
        end
        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText(titleText)
        frame.title = title
        local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
        hint:SetWidth(390)
        hint:SetJustifyH("LEFT")
        hint:SetText(hintText)
        frame.hint = hint
        local close = CreateFrame("Button", nil, frame, "BackdropTemplate")
        close:SetSize(22, 22)
        close:SetPoint("TOPRIGHT", -8, -8)
        paint(close, 0.14, 0.12, 0.08, 0.95)
        close.label = close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        close.label:SetPoint("CENTER", 0, 1)
        close.label:SetText("x")
        close:SetScript("OnClick", function()
            frame:Hide()
        end)
        -- Leave room on the right for the panel scrollbar (Trace dumps are long).
        local scroll = CreateFrame("ScrollFrame", nil, frame)
        scroll:SetPoint("TOPLEFT", 12, -52)
        scroll:SetPoint("BOTTOMRIGHT", -28, 12)
        scroll:EnableMouseWheel(true)
        local box = CreateFrame("EditBox", nil, scroll)
        box:SetMultiLine(true)
        box:SetAutoFocus(false)
        box:SetFontObject("GameFontHighlightSmall")
        box:SetTextInsets(6, 6, 6, 6)
        -- Trace dumps are long; 8k cut sessions mid-hotspot.
        if box.SetMaxLetters then
            box:SetMaxLetters(100000)
        end
        box:SetScript("OnEscapePressed", function(self)
            self:ClearFocus()
            frame:Hide()
        end)
        scroll:SetScrollChild(box)
        local function wheelCopy(_, delta)
            local bar = frame.slider
            if not bar then
                return
            end
            local range = tonumber(bar.range) or 0
            local value = (bar:GetValue() or 0) - (24 * (delta or 0))
            if value < 0 then
                value = 0
            elseif value > range then
                value = range
            end
            bar:SetValue(value)
        end
        scroll:SetScript("OnMouseWheel", wheelCopy)
        box:EnableMouseWheel(true)
        box:SetScript("OnMouseWheel", wheelCopy)
        local slider = attachPanelScrollBar(
            frame,
            scroll,
            "JustLevelDebugCopyScrollBar",
            wheelCopy,
            function(_, value)
                if frame.copySliderGuard or not frame.scroll then
                    return
                end
                frame.scroll:SetVerticalScroll(tonumber(value) or 0)
            end
        )
        frame.box = box
        frame.scroll = scroll
        frame.slider = slider
        frame.fit = function(self)
            local edit = self.box
            local scroller = self.scroll
            local width = scroller:GetWidth()
            if type(width) ~= "number" or width < 40 then
                width = 400
            end
            edit:SetWidth(width)
            local body = edit:GetText() or ""
            local breaks = 1
            local startAt = 1
            while true do
                local found = string.find(body, "\n", startAt, true)
                if not found then
                    break
                end
                breaks = breaks + 1
                startAt = found + 1
            end
            local height = breaks * 16 + 20
            local view = scroller:GetHeight()
            if type(view) ~= "number" or view < 1 then
                view = 240
            end
            if height < view then
                height = view
            end
            edit:SetHeight(height)
            local range = height - view
            if range < 0 then
                range = 0
            end
            local bar = self.slider
            if bar then
                if range <= 1 then
                    bar.range = 0
                    bar:Hide()
                else
                    bar.range = range
                    bar:Show()
                    self.copySliderGuard = true
                    bar:SetMinMaxValues(0, range)
                    bar:SetValue(0)
                    self.copySliderGuard = false
                end
            end
            scroller:SetVerticalScroll(0)
            pcall(function()
                edit:SetFocus()
                if edit.HighlightText then
                    edit:HighlightText()
                end
            end)
        end
        frame:SetScript("OnShow", frame.fit)
    end
    if not frame or not frame.box then
        if DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage(text)
        end
        return
    end
    if frame.title then
        frame.title:SetText(titleText)
    end
    if frame.hint then
        frame.hint:SetText(hintText)
    end
    frame.box:SetText(text)
    if frame:IsShown() then
        frame:fit()
    else
        frame:Show()
    end
end

-- Small chrome arrows on the pane that bracket the right-clicked card.
-- Methods hang off `card` so this file stays under Lua's local limit.
function card.ensureMenuMark(side)
    local isRight = side == "right"
    local key = isRight and "menuMarkRight" or "menuMark"
    local mark = card[key]
    if mark then
        return mark
    end
    if not pane then
        return nil
    end
    local name = isRight and "JustLevelQuestMenuMarkRight" or "JustLevelQuestMenuMark"
    mark = CreateFrame("Frame", name, pane, "BackdropTemplate")
    mark:SetSize(14, 18)
    paint(mark, 0.14, 0.12, 0.08, 0.95)
    mark.text = mark:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mark.text:SetPoint("CENTER", 0, 1)
    -- Left `>` and right `<` both point into the card, same wash as tab arrows.
    mark.text:SetText(isRight and "<" or ">")
    local r, g, b = chromeColor()
    mark.text:SetTextColor(r, g, b)
    mark:EnableMouse(false)
    mark:SetFrameLevel((pane:GetFrameLevel() or 0) + 40)
    mark:Hide()
    if JustLevelGamepad and JustLevelGamepad.Ignore then
        JustLevelGamepad.Ignore(mark)
    end
    card[key] = mark
    return mark
end

function card.showMenuMark(anchor)
    card.hideMenuMark()
    if not (anchor and pane and pane:IsShown()) then
        return
    end
    local left = card.ensureMenuMark("left")
    local right = card.ensureMenuMark("right")
    if not (left and right) then
        return
    end
    local r, g, b = chromeColor()
    left.text:SetTextColor(r, g, b)
    paint(left, 0.14, 0.12, 0.08, 0.95)
    left:ClearAllPoints()
    left:SetPoint("RIGHT", anchor, "LEFT", -1, 0)
    left.anchor = anchor
    left:Show()
    right.text:SetTextColor(r, g, b)
    paint(right, 0.14, 0.12, 0.08, 0.95)
    right:ClearAllPoints()
    -- Sit just right of the card and point into it; menu offset clears this mark.
    right:SetPoint("LEFT", anchor, "RIGHT", 1, 0)
    right.anchor = anchor
    right:Show()
end

-- The catcher covers the pane while the quest menu is open, so a right-click
-- on another card never reaches that card. Find the card under the cursor
-- and reopen the menu there.
function card.questUnderMouse()
    if questScroll and questScroll.IsMouseOver and questScroll:IsMouseOver() then
        for i = 1, #rows do
            local row = rows[i]
            if row and row.IsShown and row:IsShown() and row.IsMouseOver and row:IsMouseOver() then
                local step = card.stepOnRow(i)
                if step and not skip.hide[step] then
                    return step, row
                end
                return nil
            end
        end
    end
    if skip.pane and skip.pane.IsShown and skip.pane:IsShown()
        and skip.scroll and skip.scroll.IsMouseOver and skip.scroll:IsMouseOver() then
        for i = 1, #skip.rows do
            local row = skip.rows[i]
            if row and row.IsShown and row:IsShown() and row.IsMouseOver and row:IsMouseOver() and row.step then
                return row.step, row
            end
        end
    end
    return nil
end

function card.catchQuestMenuClick(button)
    if button == "RightButton" then
        local step, row = card.questUnderMouse()
        if step then
            openQuestMenu(step, row)
            return
        end
    end
    hideQuestMenu()
end

local function ensureQuestMenu()
    if questMenu then
        return
    end
    questCatcher = CreateFrame("Button", nil, UIParent)
    questCatcher:SetAllPoints(UIParent)
    questCatcher:SetFrameStrata("DIALOG")
    questCatcher:EnableMouse(true)
    questCatcher:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    questCatcher:SetScript("OnClick", function(_, button)
        card.catchQuestMenuClick(button)
    end)
    questCatcher:Hide()
    if JustLevelGamepad and JustLevelGamepad.Ignore then
        JustLevelGamepad.Ignore(questCatcher)
    end

    questMenu = CreateFrame("Frame", "JustLevelQuestMenu", UIParent, "BackdropTemplate")
    questMenu:SetFrameStrata("TOOLTIP")
    questMenu:SetClampedToScreen(true)
    paint(questMenu, 0.07, 0.07, 0.08, 0.96)
    questMenu:Hide()
    questMenu:SetScript("OnHide", function()
        card.hideMenuMark()
        if questCatcher then
            questCatcher:Hide()
        end
    end)
    if JustLevelGamepad and JustLevelGamepad.Wire then
        JustLevelGamepad.Wire(questMenu, {
            footerName = "JustLevelQuestMenuFooter",
            isPopup = true,
            onClose = function()
                hideQuestMenu()
                return true
            end,
        })
    end
end

local function newQuestMenuButton()
    local button = CreateFrame("Button", nil, questMenu, "BackdropTemplate")
    button:SetHeight(22)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    button.label:SetPoint("LEFT", 10, 0)
    button.label:SetPoint("RIGHT", -8, 0)
    button.label:SetJustifyH("LEFT")
    button:SetScript("OnEnter", function(self)
        paint(self, 0.18, 0.14, 0.07, 0.98)
    end)
    button:SetScript("OnLeave", function(self)
        paint(self, 0.1, 0.1, 0.11, 0.9)
    end)
    button:SetScript("OnClick", function(self)
        local run = self.run
        hideQuestMenu()
        if run then
            run()
        end
    end)
    questMenuButtons[#questMenuButtons + 1] = button
    return button
end

openQuestMenu = function(step, anchor)
    if type(step) ~= "table" then
        return
    end
    local questId = step.questId
    local inLog = type(questId) == "number" and questLogIndex(questId) ~= nil
    local navigating = JustLevelArrow and JustLevelArrow.IsWaypoint and JustLevelArrow.IsWaypoint(step)
    local options = JustLevelFilter.QuestMenu(
        inLog,
        inLog and questIsPushable(questId),
        step.key and true or false,
        step.skipped and true or false,
        JustLevelFilter.WowheadUrl("quest", questId, step.title) ~= nil,
        (JustLevelArrow and JustLevelArrow.NavigateStop and JustLevelArrow.NavigateStop(step) ~= nil)
            or JustLevelFilter.RouteStop(step, false, true) ~= nil,
        navigating and true or false,
        JustLevelDB and JustLevelDB.debug and true or false
    )
    if #options == 0 then
        hideQuestMenu()
        return
    end
    ensureQuestMenu()
    while #questMenuButtons < #options do
        newQuestMenuButton()
    end
    local menuWidth = 148
    for i = 1, #questMenuButtons do
        local button = questMenuButtons[i]
        local label = options[i]
        if not label then
            button:Hide()
        else
            button:Show()
            button.label:SetText(label)
            if (label == "Copy Wowhead URL" or label == "Stop Navigating") and menuWidth < 188 then
                menuWidth = 188
            end
            if label == "Abandon" then
                button.label:SetTextColor(1, 0.45, 0.4)
                button.run = function()
                    abandonQuest(questId, step.title)
                end
            elseif label == "Skip" or label == "Unskip" then
                if label == "Unskip" then
                    button.label:SetTextColor(1, 0.82, 0)
                else
                    button.label:SetTextColor(1, 0.95, 0.8)
                end
                button.run = function()
                    if onSkip then
                        onSkip(step)
                    end
                end
            elseif label == "Copy Wowhead URL" then
                button.label:SetTextColor(1, 0.95, 0.8)
                button.run = function()
                    copyWowheadUrl(step)
                end
            elseif label == "Share" then
                button.label:SetTextColor(1, 0.95, 0.8)
                button.run = function()
                    shareQuest(questId)
                end
            elseif label == "Navigate" or label == "Stop Navigating" then
                if label == "Stop Navigating" then
                    button.label:SetTextColor(1, 0.82, 0)
                else
                    button.label:SetTextColor(1, 0.95, 0.8)
                end
                button.run = function()
                    if not (JustLevelArrow and JustLevelArrow.ToggleWaypoint) then
                        return
                    end
                    if JustLevelArrow.ToggleWaypoint(step) == nil then
                        return
                    end
                    if JustLevel and JustLevel.Retarget then
                        JustLevel.Retarget()
                    end
                end
            elseif label == "Debug" then
                button.label:SetTextColor(1, 0.95, 0.8)
                button.run = function()
                    if JustLevel and JustLevel.OpenRouteDebugDump then
                        JustLevel.OpenRouteDebugDump(step)
                    end
                end
            else
                button.run = nil
            end
            paint(button, 0.1, 0.1, 0.11, 0.9)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", questMenu, "TOPLEFT", 6, -6 - (i - 1) * 24)
            button:SetPoint("TOPRIGHT", questMenu, "TOPRIGHT", -6, -6 - (i - 1) * 24)
        end
    end
    questMenu:SetSize(menuWidth, 12 + #options * 24)
    questCatcher:Show()
    questMenu:ClearAllPoints()
    if anchor and anchor.GetLeft and anchor:GetLeft() then
        -- Leave room for the right menu mark (14px) between the card and menu.
        questMenu:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 20, 0)
    else
        local x, y = 0, 0
        if GetCursorPosition then
            x, y = GetCursorPosition()
        end
        local scale = 1
        if UIParent and UIParent.GetEffectiveScale then
            scale = UIParent:GetEffectiveScale() or 1
        end
        if scale == 0 then
            scale = 1
        end
        questMenu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end
    card.showMenuMark(anchor)
    questMenu:Show()
end

local function buildQuestScroll()
    questScroll = CreateFrame("ScrollFrame", "JustLevelQuestScroll", pane)
    do
        local layers = JustLevelUI.FestiveLayerLevels(pane:GetFrameLevel() or 0)
        questScroll:SetFrameLevel(layers.scroll)
    end
    questScroll:EnableMouseWheel(true)
    questScroll:SetScript("OnMouseWheel", function(_, delta)
        scrollQuestList(delta)
    end)
    questContent = CreateFrame("Frame", nil, questScroll)
    questContent:SetSize(1, 1)
    questScroll:SetScrollChild(questContent)
    questContent:EnableMouseWheel(true)
    questContent:SetScript("OnMouseWheel", function(_, delta)
        scrollQuestList(delta)
    end)

    questSlider = attachPanelScrollBar(pane, questScroll, "JustLevelQuestScrollBar", function(_, delta)
        scrollQuestList(delta)
    end, function(_, value)
        if questSliderGuard or not questScroll then
            return
        end
        questScroll:SetVerticalScroll(tonumber(value) or 0)
    end)

    attachResizeGrip(pane, function()
        if combatLocked() then
            pane.justLevelSizing = nil
            return
        end
        pane.justLevelSizing = true
        hideOverflow()
        setResizeBounds()
        JustLevelUI.PinResizeTopLeft(pane)
        pane:StartSizing("BOTTOMRIGHT")
    end, function()
        pane.justLevelSizing = nil
        JustLevelUI.PinResizeTopLeft(pane)
        saveSize()
        savePoint(pane)
        nudgeOnScreen(pane)
        JustLevelUI.FlushPaneSizeLayout()
    end, true)
end

-- Open guide id on the quest pane. Share reads this so a tab switch updates
-- the button before the next score finishes.
function JustLevelUI.CurrentGuideId()
    if type(shownMeta) == "table" and type(shownMeta.guide) == "string" and shownMeta.guide ~= "" then
        return shownMeta.guide
    end
    if type(db) == "table" and type(db.guide) == "string" and db.guide ~= "" then
        return db.guide
    end
    return nil
end

function JustLevelUI.DungeonShareVisible()
    local guideId = JustLevelUI.CurrentGuideId()
    local dungeon = guideId and JustLevelGuides and JustLevelGuides.DungeonById and JustLevelGuides.DungeonById(guideId)
    local inParty = JustLevel and JustLevel.PlayerInPartyChat and JustLevel.PlayerInPartyChat()
    return JustLevelFilter.DungeonShareShown(dungeon ~= nil, inParty and true or false)
end

-- Show or hide the dungeon Share button. layoutOnly skips the relayout so
-- layout() can ask without calling itself.
function JustLevelUI.SyncDungeonShare(layoutOnly)
    local button = skip.share
    if not button then
        return false
    end
    local show = JustLevelUI.DungeonShareVisible()
    if show then
        button:Show()
        skip.bottom = (skip.restBottom or 16) + (skip.shareHeight or 22) + (skip.shareGap or 4)
    else
        button:Hide()
        skip.bottom = skip.restBottom or 16
    end
    if not layoutOnly and JustLevelUI.Relayout then
        JustLevelUI.Relayout()
    end
    return show and true or false
end

function skip.buildShare()
    skip.share = CreateFrame("Button", "JustLevelDungeonShare", pane, "BackdropTemplate")
    skip.share:SetSize(72, skip.shareHeight or 22)
    skip.share:SetPoint("BOTTOM", pane, "BOTTOM", 0, skip.restBottom or 16)
    skip.share:Hide()
    do
        local pr, pg, pb = JustLevelUI.ThemeRowWash(themeKey(), false)
        paint(skip.share, pr, pg, pb, 1)
    end
    skip.share.text = skip.share:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    skip.share.text:SetPoint("CENTER", 0, 0)
    skip.share.text:SetText("Share")
    skip.share:SetScript("OnClick", function()
        if JustLevel and JustLevel.ShareDungeonQuests then
            JustLevel.ShareDungeonQuests(JustLevelUI.CurrentGuideId())
        end
    end)
    skip.share:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Share", 1, 0.82, 0)
        GameTooltip:AddLine("Share this dungeon's quests with your party. Only quests for the open dungeon are included.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    skip.share:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

function skip.build()
    skip.buildShare()
    skip.pane = CreateFrame("Frame", "JustLevelSkipped", pane, "BackdropTemplate")
    do
        local pr, pg, pb = JustLevelUI.ThemeRowWash(themeKey(), false)
        paint(skip.pane, pr, pg, pb, 1)
    end
    skip.pane:Hide()
    skip.pane:EnableMouse(true)
    skip.pane:EnableMouseWheel(true)
    skip.pane:SetScript("OnMouseWheel", function(_, delta)
        skip.scrollBy(delta)
    end)
    skip.pane.title = skip.pane:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    skip.pane.title:SetPoint("TOPLEFT", 8, -5)
    skip.pane.title:SetText("Skipped quests")
    skip.pane.title:SetTextColor(1, 0.82, 0)
    skip.pane.count = skip.pane:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    skip.pane.count:SetPoint("TOPRIGHT", -8, -6)
    skip.pane.count:SetTextColor(0.7, 0.7, 0.7)
    skip.pane.count:Hide()

    skip.scroll = CreateFrame("ScrollFrame", "JustLevelSkipScroll", skip.pane)
    skip.scroll:SetPoint("TOPLEFT", 6, -skip.header)
    skip.scroll:SetPoint("BOTTOMRIGHT", -6, skip.pad)
    skip.scroll:EnableMouseWheel(true)
    skip.scroll:SetScript("OnMouseWheel", function(_, delta)
        skip.scrollBy(delta)
    end)
    skip.content = CreateFrame("Frame", nil, skip.scroll)
    skip.content:SetSize(1, 1)
    skip.scroll:SetScrollChild(skip.content)
    skip.content:EnableMouseWheel(true)
    skip.content:SetScript("OnMouseWheel", function(_, delta)
        skip.scrollBy(delta)
    end)
end

function JustLevelUI.Init(saved, callbacks)
    db = saved
    onGuide = callbacks.onGuide
    onSkip = callbacks.onSkip
    onChanged = callbacks.onChanged
    JustLevelUI.onSkippedRow = callbacks.onSkippedRow
    if card.InstallTurnInShade then
        card.InstallTurnInShade()
    end
    if pane then
        if JustLevelUI.RefreshTurnInShade then
            JustLevelUI.RefreshTurnInShade()
        end
        return
    end

    pane = CreateFrame("Frame", "JustLevelPane", UIParent, "BackdropTemplate")
    do
        local pr, pg, pb = JustLevelUI.ThemePaneWash(themeKey())
        paint(pane, pr, pg, pb, 1)
    end
    pane:SetClampedToScreen(true)
    pane:SetMovable(true)
    pane:SetResizable(true)
    pane:EnableMouse(true)
    pane:EnableMouseWheel(true)
    pane:SetScript("OnMouseWheel", function(_, delta)
        scrollQuestList(delta)
    end)
    pane:RegisterForDrag("LeftButton")
    pane:SetScript("OnDragStart", function(self)
        if self.justLevelSizing then
            return
        end
        paneDrag.begin(self)
    end)
    pane:SetScript("OnDragStop", function()
        paneDrag.stop()
    end)
    pane:SetScript("OnMouseUp", function(_, button)
        if button ~= "RightButton" or not combatLocked() then
            return
        end
        if paneDrag.pending or paneDrag.active then
            paneDrag.dismiss()
        end
    end)
    pane:SetScript("OnHide", function()
        hideOverflow()
        paneDrag.hideOutline()
        if tabButtons.drag.active or tabButtons.drag.reclick then
            tabButtons.drag.stop()
        end
        local festive = card.festive
        if festive.host then
            festive.host:SetScript("OnUpdate", nil)
        end
    end)
    pane:SetScript("OnShow", function()
        if paneDrag.pending and combatLocked() then
            paneDrag.showOutline(paneDrag.left, paneDrag.bottom, paneDrag.width, paneDrag.height)
        end
        if JustLevelUI.SyncFestiveTheme then
            JustLevelUI.SyncFestiveTheme()
        end
        if JustLevelUI.SyncPaneVersion then
            JustLevelUI.SyncPaneVersion()
        end
    end)
    pane:SetFrameStrata("MEDIUM")
    restorePoint(pane)

    buildTabBar()

    pane.sub = pane:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    pane.sub:SetPoint("TOPLEFT", 10, -32)
    pane.sub:SetPoint("RIGHT", pane, "RIGHT", -10, 0)
    pane.sub:SetJustifyH("LEFT")
    pane.sub:SetWordWrap(false)
    JustLevelUI.ClearGuideSubtitle()

    -- Current / Max on profession and Lockpicking guides. Hidden on every other guide.
    -- Art matches ProfessionsFrame.CraftingPage.RankBar: Professions-skillbar-bg,
    -- Skillbar_Fill_Flipbook, Professions-skillbar-mask, and Professions-skillbar-frame.
    card.skillBanner = CreateFrame("Frame", nil, pane)
    card.skillBanner:SetHeight(card.skillBannerHeight)
    card.skillBanner.background = card.skillBanner:CreateTexture(nil, "ARTWORK", nil, 1)
    card.skillBanner.background:SetPoint("TOPLEFT", card.skillBanner, "TOPLEFT", 0, 0)
    card.skillBanner.background:SetHeight(card.skillBarHeight)
    card.skillBanner.fill = card.skillBanner:CreateTexture(nil, "ARTWORK", nil, 2)
    card.skillBanner.fill:SetPoint("TOPLEFT", card.skillBanner, "TOPLEFT", card.skillBarFillLeft, card.skillBarFillTop)
    card.skillBanner.fill:SetHeight(card.skillBarHeight)
    card.skillBanner.flare = card.skillBanner:CreateTexture(nil, "ARTWORK", nil, 2)
    if card.skillBanner.flare.SetBlendMode then
        card.skillBanner.flare:SetBlendMode("ADD")
    end
    card.skillBanner.flare:SetSize(53, 16)
    card.skillBanner.flare:Hide()
    if card.skillBanner.CreateMaskTexture then
        card.skillBanner.mask = card.skillBanner:CreateMaskTexture(nil, "ARTWORK", nil, 2)
        card.setSkillBarMask(card.skillBanner.mask)
        card.skillBanner.mask:SetPoint("LEFT", card.skillBanner.fill, "LEFT", 1, 0)
        if card.skillBanner.fill.AddMaskTexture then
            card.skillBanner.fill:AddMaskTexture(card.skillBanner.mask)
        end
        if card.skillBanner.flare.AddMaskTexture then
            card.skillBanner.flare:AddMaskTexture(card.skillBanner.mask)
        end
    end
    card.skillBanner.border = card.skillBanner:CreateTexture(nil, "ARTWORK", nil, 3)
    card.skillBanner.border:SetPoint("TOPLEFT", card.skillBanner, "TOPLEFT", 0, 0)
    card.skillBanner.border:SetHeight(card.skillBarBorderHeight)
    local rankFont = "GameFontHighlightSmall"
    if Number12FontOutline then
        rankFont = "Number12FontOutline"
    end
    card.skillBanner.text = card.skillBanner:CreateFontString(nil, "OVERLAY", rankFont)
    card.skillBanner.text:SetPoint("CENTER", card.skillBanner.background, "CENTER", 0, card.skillBarFillTop)
    card.skillBanner.text:SetJustifyH("CENTER")
    card.skillBanner:Hide()

    -- Level warning at the top of a dungeon guide. Hidden on every other guide.
    card.levelWarning = CreateFrame("Frame", nil, pane)
    card.levelWarning:SetHeight(card.levelWarningLine)
    card.levelWarning.text = card.levelWarning:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.levelWarning.text:SetPoint("TOPLEFT", card.levelWarning, "TOPLEFT", 0, 0)
    card.levelWarning.text:SetPoint("TOPRIGHT", card.levelWarning, "TOPRIGHT", 0, 0)
    card.levelWarning.text:SetJustifyH("LEFT")
    card.levelWarning.text:SetJustifyV("TOP")
    if card.levelWarning.text.SetWordWrap then
        card.levelWarning.text:SetWordWrap(true)
    end
    card.levelWarning.text:SetTextColor(1, 0.82, 0)
    card.levelWarning:Hide()

    -- Step bar under the tabs, same slot as the profession skill bar.
    -- Hover shows the percent on the bar. The count stays on the right.
    card.stepBar = CreateFrame("Frame", nil, pane)
    card.stepBar:SetHeight(card.stepBarHeight)
    card.stepBar.track = card.stepBar:CreateTexture(nil, "ARTWORK")
    card.stepBar.track:SetPoint("TOPLEFT", card.stepBar, "TOPLEFT", 0, 0)
    card.stepBar.track:SetPoint("BOTTOMLEFT", card.stepBar, "BOTTOMLEFT", 0, 0)
    card.stepBar.track:SetColorTexture(0.05, 0.05, 0.05, 0.85)
    card.stepBar.fill = card.stepBar:CreateTexture(nil, "ARTWORK", nil, 1)
    card.stepBar.fill:SetPoint("TOPLEFT", card.stepBar.track, "TOPLEFT", 0, 0)
    card.stepBar.fill:SetPoint("BOTTOMLEFT", card.stepBar.track, "BOTTOMLEFT", 0, 0)
    if card.stepBar.fill.SetTexture then
        card.stepBar.fill:SetTexture(card.stepBarTexture)
    end
    card.stepBar.percent = card.stepBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.stepBar.percent:SetPoint("CENTER", card.stepBar.track, "CENTER", 0, 0)
    card.stepBar.percent:Hide()
    card.stepBar.label = card.stepBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.stepBar.label:SetPoint("RIGHT", card.stepBar, "RIGHT", 0, 0)
    card.stepBar.label:SetJustifyH("RIGHT")
    card.stepBar:EnableMouse(true)
    card.stepBar:SetScript("OnEnter", function()
        card.stepBar.hover = true
        if card.paintStepBar then
            card.paintStepBar()
        end
    end)
    card.stepBar:SetScript("OnLeave", function()
        card.stepBar.hover = nil
        if card.stepBar.percent then
            card.stepBar.percent:Hide()
        end
    end)
    card.stepBar:Hide()

    -- Bottom-left TOC version for screenshots. Hidden until Options Debug turns it on.
    pane.versionText = pane:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    pane.versionText:SetPoint("BOTTOMLEFT", pane, "BOTTOMLEFT", 8, 4)
    pane.versionText:SetJustifyH("LEFT")
    pane.versionText:SetWordWrap(false)
    pane.versionText:Hide()
    JustLevelUI.SyncPaneVersion()

    buildQuestScroll()
    skip.build()
    buildPicker()
    buildTargets()
    buildItemButton()
    if JustLevelGamepad and JustLevelGamepad.Wire then
        -- Wire only; no FrameControlsManager announce (see JustLevelGamepad header).
        JustLevelGamepad.Wire(pane, {
            footerName = "JustLevelPaneFooter",
            scrollFrame = questScroll,
            scrollBar = questSlider,
            passive = true,
            keepVisibleOnBack = true,
        })
    end
    pane:SetScript("OnSizeChanged", function()
        JustLevelUI.RequestPaneSizeLayout(pane.justLevelSizing)
    end)
    applyPaneSize()
    local elapsed = 0
    pane:SetScript("OnUpdate", function(_, delta)
        if paneDrag.active then
            paneDrag.follow()
        end
        if tabButtons.drag.active then
            tabButtons.drag.follow(delta)
        end
        if JustLevelFlights and JustLevelFlights.TickHop then
            JustLevelFlights.TickHop()
        end
        elapsed = elapsed + delta
        if elapsed < 0.25 then
            return
        end
        elapsed = 0
        if JustLevel and JustLevel.CheckRelocation and JustLevel.CheckRelocation() then
            return
        end
        if not (JustLevel and JustLevel.SyncFront and JustLevel.SyncFront()) then
            JustLevelUI.RefreshKillWindow()
            JustLevelUI.RefreshRanges()
        end
    end)
    JustLevelUI.BuildOptions()
    applyTransparency()
end

function skip.mapInfo(mapId)
    return JustLevelFilter.MapInfo(mapId)
end

function skip.mapParent(mapId)
    return JustLevelFilter.MapParent(mapId)
end

function skip.mapKind(mapId)
    return JustLevelFilter.MapKind(mapId)
end

function skip.playerMap()
    if type(shownMeta.zoneMap) == "number" and shownMeta.zoneMap > 0 then
        return shownMeta.zoneMap
    end
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, map = pcall(C_Map.GetBestMapForUnit, "player")
        if ok and type(map) == "number" and map > 0 then
            return map
        end
    end
    return nil
end

function skip.ensureRows(count)
    while #skip.rows < count do
        local row = CreateFrame("Frame", nil, skip.content or skip.pane, "BackdropTemplate")
        row:SetHeight(skip.rowH)
        do
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(row, rr, rg, rb, 1)
        end
        row.action = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.action:SetPoint("RIGHT", -6, 0)
        row.action:SetText("Unskip")
        row.action:SetTextColor(1, 0.82, 0)
        row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.title:SetPoint("LEFT", 8, 0)
        row.title:SetPoint("RIGHT", row.action, "LEFT", -8, 0)
        row.title:SetJustifyH("LEFT")
        row.title:SetWordWrap(false)
        row.title:SetTextColor(0.85, 0.85, 0.82)
        row:EnableMouse(true)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            skip.scrollBy(delta)
        end)
        row:SetScript("OnMouseUp", function(self, button)
            if button == "RightButton" then
                openQuestMenu(self.step, self)
                return
            end
            if button == "LeftButton" and self.step and onSkip then
                hideQuestMenu()
                onSkip(self.step)
            end
        end)
        function row:OnSmartNavClick()
            if self.step and onSkip then
                hideQuestMenu()
                onSkip(self.step)
            end
            return true
        end
        row:SetScript("OnEnter", function(self)
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), true)
            paint(self, rr, rg, rb, 1)
            showRowTip(self)
        end)
        row:SetScript("OnLeave", function(self)
            local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
            paint(self, rr, rg, rb, 1)
            GameTooltip:Hide()
        end)
        skip.rows[#skip.rows + 1] = row
    end
end

function skip.fill()
    if not skip.pane then
        return
    end
    skip.ensureRows(#skip.list)
    for i = 1, #skip.rows do
        local row = skip.rows[i]
        local step = skip.list[i]
        row.step = step
        if not step then
            row:Hide()
        else
            row:Show()
            local elite = step.elite
            if elite == nil and JustLevelData and JustLevelData.IsQuestElite then
                elite = JustLevelData.IsQuestElite(step.questId)
            end
            local label = JustLevelUI.QuestTitle(step.title, step.questLevel, db and db.showQuestLevel, elite)
            row.title:SetText(label)
            row.tipTitle = label
            local tipBody = JustLevelUI.StepObjectiveText(step, true)
            local tip = stepTipText(step, tipBody)
            if tip and tip ~= "" then
                row.tip = tip .. "\nClick to unskip"
            else
                row.tip = "Click to unskip"
            end
            do
                local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
                paint(row, rr, rg, rb, 1)
            end
        end
    end
end

-- paintFrom resumes a list that already painted the rows before it.
-- stop() is true once this frame has spent its budget. The return is the
-- next row still waiting, or nil when every row has been shown. Rows that
-- have not been reached stay as they were, so a slice does not drop them.
function JustLevelUI.Show(steps, meta, paintFrom, stop)
    if not pane or not db or not db.enabled then
        applyPaneVisibility()
        if JustLevelUI.RefreshTurnInShade then
            JustLevelUI.RefreshTurnInShade()
        end
        return
    end
    if type(steps) ~= "table" then
        steps = {}
    end
    local resume = type(paintFrom) == "number" and paintFrom >= 1 and shown == steps
    if stop and stop() then
        if resume then
            return paintFrom
        end
        return 1
    end
    if JustLevel and JustLevel.BeginRangePass then
        JustLevel.BeginRangePass()
    end
    local function endPass()
        if JustLevel and JustLevel.EndRangePass then
            JustLevel.EndRangePass()
        end
    end
    local startAt = 1
    local seenObjectives = {}
    local number = 0
    local paintRows = resume
    if resume then
        startAt = math.floor(paintFrom)
        if startAt < 1 then
            startAt = 1
        end
        for i = 1, startAt - 1 do
            local step = card.stepOnRow(i)
            if step and not skip.hide[step] then
                number = number + 1
                JustLevelUI.ShowsAllObjectives(step, seenObjectives)
            end
        end
    else
        shown = steps
        shownMeta = meta or {}
        if JustLevelUI.SyncGuideStepProgress then
            JustLevelUI.SyncGuideStepProgress(shown, shownMeta)
        end
        local playerMap = skip.playerMap()
        local panel, hidden = JustLevelFilter.SplitSkipped(
            shown,
            playerMap,
            skip.mapParent,
            skip.mapKind,
            JustLevelFilter.SkipPanelAnyZone(shownMeta.guide)
        )
        skip.list = panel or {}
        skip.hide = hidden or {}
        card.listed = JustLevelUI.ListedGuideRows(shown, playerMap, skip.hide)
        card.holdArrivedZone(playerMap)
        card.noteAnnouncedZone()
        for stepIndex = 1, #card.rowForStep do
            card.rowForStep[stepIndex] = nil
        end
        applyPaneVisibility()
        refreshTabs(true)
        if picker and picker:IsShown() then
            if pickerSourceNow and pickerSource == pickerSourceNow() then
                paintPickerSelection()
            else
                refreshPicker()
            end
        end

        -- Guide description subtitle retired; rate / route notes stay out of the header.
        JustLevelUI.ClearGuideSubtitle()

        local visible = #card.listed
        local placeholder = visible == 0 and #skip.list == 0
        local hadRows = #rows
        ensureRows(math.max(#card.listed, 1))
        for i = hadRows + 1, #rows do
            rows[i]:Hide()
        end
        paintRows = not placeholder and visible > 0
        if placeholder then
            rows[1]:Show()
            card.stop(rows[1])
            rows[1].objectiveLines = 1
            rows[1].showAllObjectives = nil
            rows[1].justLevelBorder = nil
            if not shownMeta.guide then
                rows[1].title:SetText("No guide open")
                rows[1].detail:SetText("Use + to open one.")
                rows[1].title:SetTextColor(0.7, 0.7, 0.7)
                rows[1].kind:SetText("")
                do
                    local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
                    paint(rows[1], rr, rg, rb, 1)
                end
            elseif shownMeta.finished then
                rows[1].title:SetText("|TInterface\\RAIDFRAME\\ReadyCheck-Ready:16:16:0:0|t  Completed")
                JustLevelUI.PaintGuideDetail(rows[1].detail, shownMeta.note or ((shownMeta.title or "Guide") .. " is finished."))
                rows[1].title:SetTextColor(0.45, 0.85, 0.45)
                rows[1].kind:SetText("")
                paint(rows[1], card.green[1], card.green[2], card.green[3], card.green[4])
            else
                rows[1].title:SetText(JustLevelUI.EmptyGuideTitle(shownMeta))
                JustLevelUI.PaintGuideDetail(rows[1].detail, shownMeta.note or shownMeta.blurb or "Change the level range, or pick another guide.")
                rows[1].title:SetTextColor(0.7, 0.7, 0.7)
                rows[1].kind:SetText("")
                do
                    local rr, rg, rb = JustLevelUI.ThemeRowWash(themeKey(), false)
                    paint(rows[1], rr, rg, rb, 1)
                end
            end
            placeRowText(rows[1], false)
            rows[1].xp:SetText("")
            rows[1].tip = nil
            for i = 2, #rows do
                card.stop(rows[i])
                rows[i]:Hide()
            end
        elseif visible == 0 then
            for i = 1, #rows do
                rows[i]:Hide()
            end
        end
    end
    if paintRows then
        for i = startAt, #rows do
            if stop and stop() then
                endPass()
                return i
            end
            local entry = card.listed[i]
            local row = rows[i]
            local step = entry and entry.step
            if entry and entry.zone then
                row:Show()
                row.guideNumber = nil
                row.showAllObjectives = nil
                row.objectiveLines = 1
                if entry.arrive then
                    if not row.completing and not row.sliding then
                        card.stop(row)
                        JustLevelUI.PaintZoneCard(row, entry.title)
                        card.paintDone(row)
                        card.begin(row)
                    end
                    card.zoneArriveFresh = nil
                else
                    card.stop(row)
                    JustLevelUI.PaintZoneCard(row, entry.title)
                end
                row.tipTitle = entry.title
                row.tip = nil
            elseif not step or skip.hide[step] then
                if row:IsShown() then
                    card.stop(row)
                    row:Hide()
                end
            else
                number = number + 1
                row:Show()
                card.stop(row)
                row.justLevelBorder = nil
                row.zoneCard = nil
                row.guideNumber = number
                card.rowForStep[entry.stepIndex] = row
                if row.title and row.title.SetFontObject then
                    row.title:SetFontObject("GameFontHighlight")
                end
                if row.title and row.title.SetJustifyH then
                    row.title:SetJustifyH("LEFT")
                end
                local full = JustLevelUI.ShowsAllObjectives(step, seenObjectives)
                local objectiveLines = JustLevelUI.StepObjectiveLines(step, full)
                local detail = table.concat(objectiveLines, "\n")
                if detail == "" then
                    detail = stepDetailText(step)
                end
                local count = #objectiveLines
                if count < 1 then
                    count = 1
                end
                row.showAllObjectives = full
                row.objectiveLines = count
                local elite = step.elite
                if elite == nil and JustLevelData and JustLevelData.IsQuestElite then
                    elite = JustLevelData.IsQuestElite(step.questId)
                end
                local label = JustLevelUI.QuestTitle(step.title, step.questLevel, db.showQuestLevel, elite)
                if not step.skipped then
                    row.kind:SetText(JustLevelFilter.KindLabel(step.kind, step.dungeonPickup))
                    if step.xp and step.xp > 0 then
                        row.xp:SetText(tostring(step.xp) .. " XP")
                    else
                        row.xp:SetText("")
                    end
                end
                row.title:SetText(number .. "  " .. label)
                if step.skipped then
                    row.title:SetTextColor(0.45, 0.45, 0.45)
                    do
                        local rr, rg, rb = JustLevelUI.ThemePaneWash(themeKey())
                        paint(row, rr, rg, rb, 0.75)
                    end
                    placeRowText(row, true, rangeLabel(step), false)
                else
                    card.showIcon(row, step.kind, step.dungeonPickup)
                    local r, g, b = levelColor(step.questLevel, shownMeta.playerLevel)
                    row.title:SetTextColor(r, g, b)
                    JustLevelUI.PaintGuideDetail(row.detail, detail)
                    if step.dungeonPickup or step.kind == "enter" then
                        row.kind:SetTextColor(0.55, 0.75, 1)
                    else
                        row.kind:SetTextColor(1, 0.82, 0)
                    end
                    do
                        local rr, rg, rb, ra = rowBasePaint(number)
                        paint(row, rr, rg, rb, ra)
                    end
                    if step.kind == "boat" then
                        JustLevelUI.PaintBoatCard(row)
                    end
                    JustLevelUI.SyncObjectiveItemIcons(row, step)
                    placeRowText(row, false, rangeLabel(step), true)
                end
                row.tipTitle = label
                row.tip = stepTipText(step, detail)
            end
        end
        if stop and stop() then
            endPass()
            return #rows + 1
        end
    end
    skip.fill()
    if JustLevelFlights and JustLevelFlights.ShowHop and questContent then
        local origin = JustLevel and JustLevel.PlayerSpot and JustLevel.PlayerSpot()
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        local class
        if UnitClass then
            local _, token = UnitClass("player")
            class = token
        end
        local cache = JustLevelFlights.Saved and JustLevelFlights.Saved()
        JustLevelFlights.ShowHop(questContent, shown, origin, faction, class, cache)
    end
    -- applySecure lays out the pane, including dungeon Share, even in combat.
    applySecure()
    if JustLevelGamepad and JustLevelGamepad.Refresh then
        JustLevelGamepad.Refresh(pane)
    end
    if JustLevelUI.RefreshTurnInShade then
        JustLevelUI.RefreshTurnInShade()
    end
    endPass()
    local trace = JustLevelFilter.traceLive
    if trace and trace.pendingTab then
        if db.trace and type(debugprofilestop) == "function" then
            JustLevelFilter.TraceTabPaint(trace, shown, shownMeta, debugprofilestop())
        else
            trace.pendingTab = nil
        end
    end
end

function JustLevelUI.Toggle()
    if not db then
        return
    end
    db.enabled = not db.enabled
    applyPaneVisibility()
    if onChanged then
        onChanged()
    end
end

local function playCheck(on)
    local kit = SOUNDKIT
    if not kit or not PlaySound then
        return
    end
    if on and kit.IG_MAINMENU_OPTION_CHECKBOX_ON then
        PlaySound(kit.IG_MAINMENU_OPTION_CHECKBOX_ON)
    elseif kit.IG_MAINMENU_OPTION_CHECKBOX_OFF then
        PlaySound(kit.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    end
end

local optionChecks = {}
local checkGuard = false
local levelRangeRefresh
local fadeRefresh
local taxRefresh
local themeChoiceRefresh
local instanceRefresh

local function addCheck(parent, label, key, y, quiet)
    local check = CreateFrame("CheckButton", "JustLevelOption" .. key, parent, "InterfaceOptionsCheckButtonTemplate")
    check:SetPoint("TOPLEFT", 16, y)
    local text = _G[check:GetName() .. "Text"]
    if text then
        text:SetText(label)
    end
    check:SetChecked(db[key] and true or false)
    check:SetScript("OnClick", function(self)
        if checkGuard then
            return
        end
        db[key] = self:GetChecked() and true or false
        playCheck(db[key])
        if key == "showPaneVersion" and JustLevelUI.SyncPaneVersion then
            JustLevelUI.SyncPaneVersion()
        end
        if quiet or not onChanged then
            return
        end
        onChanged()
    end)
    optionChecks[key] = check
    return check
end

local function addSlider(parent, label, key, y, opts)
    opts = opts or {}
    local minValue = opts.min or 0
    local maxValue = opts.max or 20
    local suffix = opts.suffix or ""
    local step = tonumber(opts.step) or 1
    if step < 1 then
        step = 1
    end
    local function snap(value)
        value = tonumber(value) or minValue
        value = math.floor((value / step) + 0.5) * step
        if value < minValue then
            value = minValue
        elseif value > maxValue then
            value = maxValue
        end
        return value
    end
    local function caption(value)
        return label .. ": " .. tostring(value) .. suffix
    end
    local slider = CreateFrame("Slider", "JustLevelSlider" .. key, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 24, y)
    slider:SetWidth(280)
    slider:SetMinMaxValues(minValue, maxValue)
    slider:SetValueStep(step)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end
    local initial = snap(db[key])
    slider:SetValue(initial)
    _G[slider:GetName() .. "Low"]:SetText(opts.low or tostring(minValue))
    _G[slider:GetName() .. "High"]:SetText(opts.high or tostring(maxValue))
    _G[slider:GetName() .. "Text"]:SetText(caption(initial))
    slider:SetScript("OnValueChanged", function(self, value)
        value = snap(value)
        _G[self:GetName() .. "Text"]:SetText(caption(value))
        if db[key] == value then
            return
        end
        db[key] = value
        if opts.onValue then
            opts.onValue(value)
        elseif onChanged then
            onChanged()
        end
    end)
    return slider
end

-- The options page is built one section at a time. The builders sit in a
-- do block, in one table, because this file is at the 200 local limit.
do
    local Section = {}

    -- Layout helpers every section shares.
    function Section.kit(page)
        local function hintUnder(anchor, text, x, y)
            local hint = page:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            hint:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x or 0, y or -4)
            hint:SetWidth(480)
            hint:SetJustifyH("LEFT")
            hint:SetText(text)
            return hint
        end

        local function sectionUnder(anchor, text, x)
            local label = page:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x or 0, -18)
            label:SetText(text)
            return label
        end

        -- First box under a heading. Later boxes in the same list pass 0, or each
        -- row steps another 4 pixels left.
        local CHECK_NUDGE = -4

        local function placeCheck(anchor, label, key, y, x, quiet)
            local check = addCheck(page, label, key, 0, quiet)
            check:ClearAllPoints()
            check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x or 0, y or -2)
            return check
        end
        local TRACK_W = 480

        local function colorTexture(tex, r, g, b, a)
            if tex.SetColorTexture then
                tex:SetColorTexture(r, g, b, a or 1)
            else
                tex:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
                tex:SetVertexColor(r, g, b, a or 1)
            end
        end

        local function paintGradient(tex, r1, g1, b1, r2, g2, b2)
            colorTexture(tex, 1, 1, 1, 1)
            if tex.SetGradient and CreateColor then
                local ok = pcall(function()
                    tex:SetGradient("HORIZONTAL", CreateColor(r1, g1, b1, 1), CreateColor(r2, g2, b2, 1))
                end)
                if ok then
                    return
                end
            end
            if tex.SetGradientAlpha then
                local ok = pcall(tex.SetGradientAlpha, tex, "HORIZONTAL", r1, g1, b1, 1, r2, g2, b2, 1)
                if ok then
                    return
                end
            end
            colorTexture(tex, (r1 + r2) / 2, (g1 + g2) / 2, (b1 + b2) / 2, 1)
        end

        return {
            page = page,
            hintUnder = hintUnder,
            sectionUnder = sectionUnder,
            CHECK_NUDGE = CHECK_NUDGE,
            placeCheck = placeCheck,
            TRACK_W = TRACK_W,
            colorTexture = colorTexture,
            paintGradient = paintGradient,
            addChoice = Section.choiceAdder(page, TRACK_W),
        }
    end

    -- Dropdown rows for the pathing and theme choices.
    function Section.choiceAdder(page, TRACK_W)
        local MUTED_R, MUTED_G, MUTED_B = 0.55, 0.55, 0.55
        local LIVE_R, LIVE_G, LIVE_B = 1, 1, 1

        local function setDropdownText(dropdown, text)
            text = text or ""
            if dropdown.OverrideText then
                dropdown:OverrideText(text)
                return
            end
            if dropdown.SetText then
                dropdown:SetText(text)
            end
        end

        local function dropdownFontString(dropdown)
            if not dropdown then
                return nil
            end
            if dropdown.Text then
                return dropdown.Text
            end
            if dropdown.SelectionText then
                return dropdown.SelectionText
            end
            if dropdown.GetFontString then
                return dropdown:GetFontString()
            end
            return nil
        end

        local function setDropdownMuted(dropdown, muted)
            local fontString = dropdownFontString(dropdown)
            if not fontString or not fontString.SetTextColor then
                return
            end
            if muted then
                fontString:SetTextColor(MUTED_R, MUTED_G, MUTED_B)
            else
                fontString:SetTextColor(LIVE_R, LIVE_G, LIVE_B)
            end
        end

        local function paintMutedLabel(menuButton)
            local fontString = menuButton and (menuButton.fontString or menuButton.Text)
            if fontString and fontString.SetTextColor then
                fontString:SetTextColor(MUTED_R, MUTED_G, MUTED_B)
            end
        end

        local function addChoice(anchor, frameName, labelText, width, entriesFn, getValue, setValue)
            local row = CreateFrame("Frame", nil, page)
            row:SetSize(TRACK_W, 36)
            row:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
            local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
            label:SetPoint("LEFT", 0, 0)
            label:SetJustifyH("LEFT")
            label:SetText(labelText)
            local useModern = (MenuUtil ~= nil) and (WowStyle1DropdownMixin ~= nil)
            local dropdown
            if useModern then
                dropdown = CreateFrame("DropdownButton", frameName, row, "WowStyle1DropdownTemplate")
                dropdown:SetPoint("RIGHT", row, "RIGHT", -2, 0)
                dropdown:SetWidth(width)
            else
                dropdown = CreateFrame("Button", frameName, row, "UIPanelButtonTemplate")
                dropdown:SetPoint("RIGHT", row, "RIGHT", -2, 0)
                dropdown:SetSize(width, 22)
                dropdown.fallback = true
            end
            label:SetPoint("RIGHT", dropdown, "LEFT", -8, 0)
            local function currentEntry()
                local value = getValue()
                local entries = entriesFn()
                for i = 1, #entries do
                    if entries[i].value == value then
                        return entries[i]
                    end
                end
                return entries[1]
            end
            local function currentLabel()
                local entry = currentEntry()
                return entry and entry.label or ""
            end
            local function currentMuted()
                local entry = currentEntry()
                return entry and entry.muted and true or false
            end
            local function paintSelection()
                setDropdownText(dropdown, currentLabel())
                setDropdownMuted(dropdown, currentMuted())
            end
            local function choose(value)
                setValue(value)
                paintSelection()
                if dropdown.CloseMenu then
                    dropdown:CloseMenu()
                end
            end
            -- Under the native gamepad UI, Blizzard MenuProxy.OnShow runs FrameShown
            -- with the addon's taint. That poisons InputBindingManager and later blocks
            -- SetPreferredGamepadInteractTarget (SkillUpForever #398 / WoWUIBugs #896).
            -- Step the choice instead of opening a menu — same as the fallback button.
            -- Check IsGamepadUIEnabled at click time: the interface style can switch
            -- after this settings page was built.
            local function stepChoice()
                local entries = entriesFn()
                if #entries == 0 then
                    return
                end
                local value = getValue()
                local index = 1
                for i = 1, #entries do
                    if entries[i].value == value then
                        index = i
                        break
                    end
                end
                local nextEntry = entries[(index % #entries) + 1]
                choose(nextEntry.value)
            end
            local function gamepadUiOn()
                return InputUtil and InputUtil.IsGamepadUIEnabled
                    and InputUtil.IsGamepadUIEnabled()
            end
            if dropdown.fallback then
                dropdown:SetScript("OnClick", stepChoice)
            elseif useModern then
                dropdown:SetupMenu(function(_, root)
                    local entries = entriesFn()
                    for i = 1, #entries do
                        local entry = entries[i]
                        local radio = root:CreateRadio(entry.label, function()
                            return getValue() == entry.value
                        end, function()
                            choose(entry.value)
                        end)
                        if radio and radio.AddInitializer then
                            local swatchR, swatchG, swatchB = entry.r, entry.g, entry.b
                            local muted = entry.muted
                            radio:AddInitializer(function(menuButton)
                                if swatchR ~= nil then
                                    JustLevelUI.AttachThemeSwatch(menuButton, swatchR, swatchG, swatchB)
                                end
                                if muted then
                                    paintMutedLabel(menuButton)
                                end
                            end)
                        end
                    end
                end)
                dropdown:SetScript("OnClick", function(self)
                    if gamepadUiOn() then
                        stepChoice()
                        return
                    end
                    if self.OpenMenu then
                        self:OpenMenu()
                    elseif self.ToggleMenu then
                        self:ToggleMenu()
                    end
                end)
            end
            row.Refresh = function()
                paintSelection()
            end
            row:Refresh()
            return row
        end

        return addChoice
    end

    -- The level window: its track, labels, fills, and handles.
    function Section.rangeArt(kit, intro)
        local page, TRACK_W, colorTexture, paintGradient = kit.page, kit.TRACK_W, kit.colorTexture, kit.paintGradient
        local RANGE_GREEN = { 0.24, 0.80, 0.42 }
        local RANGE_YELLOW = { 1, 0.82, 0 }
        local RANGE_ORANGE = { 1, 0.54, 0.15 }
        local RANGE_TRACK = { 0.28, 0.34, 0.46 }

        local function makeHandle(parent, color)
            local handle = CreateFrame("Button", nil, parent)
            handle:SetSize(18, 18)
            local glow = handle:CreateTexture(nil, "BACKGROUND")
            glow:SetSize(26, 26)
            glow:SetPoint("CENTER")
            colorTexture(glow, color[1], color[2], color[3], 0.35)
            local knob = handle:CreateTexture(nil, "ARTWORK")
            knob:SetAllPoints()
            knob:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
            knob:SetVertexColor(color[1], color[2], color[3], 1)
            local mark = handle:CreateTexture(nil, "OVERLAY")
            mark:SetSize(10, 10)
            mark:SetPoint("CENTER")
            colorTexture(mark, color[1], color[2], color[3], 1)
            return handle
        end

        local widget = CreateFrame("Frame", "JustLevelRange", page)
        widget:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", 0, -14)
        widget:SetSize(TRACK_W, 86)

        local PILL_H = 20
        local PILL_TOP = 2
        local TRACK_TOP = -34
        local WORD_GAP = 4
        local pill = CreateFrame("Frame", nil, widget, "BackdropTemplate")
        pill:SetSize(118, PILL_H)
        pill:SetPoint("TOPRIGHT", 0, PILL_TOP)
        pill:SetBackdrop({
            bgFile = "Interface/ChatFrame/ChatFrameBackground",
            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        pill:SetBackdropColor(0.1, 0.09, 0.05, 0.95)
        pill:SetBackdropBorderColor(0.83, 0.66, 0.22, 1)
        local pillText = pill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        pillText:SetPoint("CENTER")
        pillText:SetTextColor(1, 0.82, 0)

        local track = widget:CreateTexture(nil, "BACKGROUND")
        track:SetPoint("TOPLEFT", 0, TRACK_TOP)
        track:SetSize(TRACK_W, 8)
        colorTexture(track, RANGE_TRACK[1], RANGE_TRACK[2], RANGE_TRACK[3], 1)

        -- "to" stays on the 0 line while the offsets change width. The numbers
        -- and the word "levels" hang off that hinge, on the pill's row.
        local RANGE_MUTED = 180 / 255
        local belowText = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        local toText = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        local aboveText = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        local levelsText = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        local textLift = (PILL_TOP - PILL_H / 2) - TRACK_TOP
        toText:SetPoint("CENTER", track, "TOP", 0, textLift)
        toText:SetJustifyH("CENTER")
        toText:SetTextColor(RANGE_MUTED, RANGE_MUTED, RANGE_MUTED)
        belowText:SetPoint("RIGHT", toText, "LEFT", -WORD_GAP, 0)
        belowText:SetJustifyH("RIGHT")
        belowText:SetTextColor(RANGE_GREEN[1], RANGE_GREEN[2], RANGE_GREEN[3])
        aboveText:SetPoint("LEFT", toText, "RIGHT", WORD_GAP, 0)
        aboveText:SetJustifyH("LEFT")
        aboveText:SetTextColor(RANGE_ORANGE[1], RANGE_ORANGE[2], RANGE_ORANGE[3])
        levelsText:SetPoint("LEFT", aboveText, "RIGHT", WORD_GAP, 0)
        levelsText:SetJustifyH("LEFT")
        levelsText:SetTextColor(RANGE_MUTED, RANGE_MUTED, RANGE_MUTED)

        local lowFill = widget:CreateTexture(nil, "BORDER")
        local highFill = widget:CreateTexture(nil, "BORDER")
        paintGradient(lowFill, RANGE_GREEN[1], RANGE_GREEN[2], RANGE_GREEN[3], RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3])
        paintGradient(highFill, RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3], RANGE_ORANGE[1], RANGE_ORANGE[2], RANGE_ORANGE[3])
        local center = widget:CreateTexture(nil, "ARTWORK")
        center:SetSize(2, 16)
        colorTexture(center, RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3], 1)

        local lowHandle = makeHandle(widget, RANGE_GREEN)
        local highHandle = makeHandle(widget, RANGE_ORANGE)
        lowHandle:SetFrameLevel(widget:GetFrameLevel() + 3)
        highHandle:SetFrameLevel(widget:GetFrameLevel() + 3)

        local function xFor(offset)
            return JustLevelUI.LevelTrackFraction(offset) * TRACK_W
        end

        local ticks = JustLevelUI.LevelTicks(JustLevelFilter.LEVEL_SPAN)
        for i = 1, #ticks do
            local offset = ticks[i]
            local label = widget:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            label:SetText(JustLevelUI.LevelTickLabel(offset))
            if offset == 0 then
                label:SetTextColor(RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3])
            else
                label:SetTextColor(0.62, 0.66, 0.72)
            end
            label:SetPoint("TOP", track, "BOTTOMLEFT", xFor(offset), -4)
        end

        local function legendDot(x, color, text)
            local dot = widget:CreateTexture(nil, "ARTWORK")
            dot:SetSize(8, 8)
            dot:SetPoint("TOPLEFT", track, "BOTTOMLEFT", x, -20)
            colorTexture(dot, color[1], color[2], color[3], 1)
            local label = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            label:SetPoint("LEFT", dot, "RIGHT", 4, 0)
            label:SetText(text)
            label:SetTextColor(0.78, 0.78, 0.78)
            return label
        end
        legendDot(0, RANGE_GREEN, "Lower-level quests")
        local legendLevel = legendDot(176, RANGE_YELLOW, JustLevelUI.LevelLegend(1))
        legendDot(330, RANGE_ORANGE, "Higher-level quests")
        return {
            RANGE_GREEN = RANGE_GREEN,
            RANGE_YELLOW = RANGE_YELLOW,
            RANGE_ORANGE = RANGE_ORANGE,
            widget = widget,
            track = track,
            pillText = pillText,
            belowText = belowText,
            toText = toText,
            aboveText = aboveText,
            levelsText = levelsText,
            lowFill = lowFill,
            highFill = highFill,
            center = center,
            lowHandle = lowHandle,
            highHandle = highHandle,
            xFor = xFor,
            legendLevel = legendLevel,
        }
    end

    -- Fills the level window from the saved range and drags its handles.
    function Section.rangeDrag(kit, range)
        local RANGE_GREEN, RANGE_YELLOW, RANGE_ORANGE, widget, track, pillText, belowText, toText, aboveText
            = range.RANGE_GREEN, range.RANGE_YELLOW, range.RANGE_ORANGE, range.widget, range.track, range.pillText, range.belowText, range.toText, range.aboveText
        local levelsText, lowFill, highFill, center, lowHandle, highHandle, xFor, legendLevel
            = range.levelsText, range.lowFill, range.highFill, range.center, range.lowHandle, range.highHandle, range.xFor, range.legendLevel
        local TRACK_W, paintGradient = kit.TRACK_W, kit.paintGradient
        local function placeSpan(tex, fromOff, toOff)
            local left = xFor(fromOff)
            local right = xFor(toOff)
            local width = right - left
            if width < 1 then
                tex:Hide()
                return
            end
            tex:Show()
            tex:ClearAllPoints()
            tex:SetPoint("LEFT", track, "LEFT", left, 0)
            tex:SetSize(width, 8)
        end

        local function playerLevelNow()
            if type(UnitLevel) == "function" then
                local level = UnitLevel("player")
                if type(level) == "number" and level > 0 then
                    return level
                end
            end
            return 1
        end

        local function refreshRange()
            local below = JustLevelFilter.ClampLevelOffset(db.levelsBelow)
            local above = JustLevelFilter.ClampLevelOffset(db.levelsAbove)
            db.levelsBelow = below
            db.levelsAbove = above
            local low, mid, high, word = JustLevelUI.LevelRangeParts(below, above)
            belowText:SetText(low)
            toText:SetText(mid)
            aboveText:SetText(high)
            levelsText:SetText(word)
            local level = playerLevelNow()
            pillText:SetText(JustLevelUI.AbsoluteLevelText(level, below, above))
            legendLevel:SetText(JustLevelUI.LevelLegend(level))
            placeSpan(lowFill, -below, 0)
            placeSpan(highFill, 0, above)
            paintGradient(lowFill, RANGE_GREEN[1], RANGE_GREEN[2], RANGE_GREEN[3], RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3])
            paintGradient(highFill, RANGE_YELLOW[1], RANGE_YELLOW[2], RANGE_YELLOW[3], RANGE_ORANGE[1], RANGE_ORANGE[2], RANGE_ORANGE[3])
            center:ClearAllPoints()
            center:SetPoint("CENTER", track, "LEFT", xFor(0), 0)
            lowHandle:ClearAllPoints()
            lowHandle:SetPoint("CENTER", track, "LEFT", xFor(-below), 0)
            highHandle:ClearAllPoints()
            highHandle:SetPoint("CENTER", track, "LEFT", xFor(above), 0)
        end
        levelRangeRefresh = refreshRange

        local dragging
        local function cursorFraction()
            if type(GetCursorPosition) ~= "function" or not track:GetLeft() then
                return nil
            end
            local x = GetCursorPosition()
            local scale = widget.GetEffectiveScale and widget:GetEffectiveScale() or 1
            if not scale or scale == 0 then
                scale = 1
            end
            return JustLevelUI.TrackFraction(x / scale, track:GetLeft(), TRACK_W)
        end
        local function moveHandle(which, fraction, silent)
            if not fraction then
                return
            end
            local value = JustLevelUI.HandleOffset(which, fraction, JustLevelFilter.LEVEL_SPAN)
            local key = which == "below" and "levelsBelow" or "levelsAbove"
            local changed = db[key] ~= value
            db[key] = value
            refreshRange()
            if changed and not silent and onChanged then
                onChanged()
            end
        end
        local function nearestHandle(fraction)
            local belowAt = JustLevelUI.LevelTrackFraction(-JustLevelFilter.ClampLevelOffset(db.levelsBelow))
            local aboveAt = JustLevelUI.LevelTrackFraction(JustLevelFilter.ClampLevelOffset(db.levelsAbove))
            if math.abs(fraction - belowAt) <= math.abs(fraction - aboveAt) then
                return "below"
            end
            return "above"
        end
        local function beginDrag(which, fraction)
            dragging = which
            moveHandle(which, fraction, false)
        end
        lowHandle:SetScript("OnMouseDown", function()
            beginDrag("below", cursorFraction())
        end)
        highHandle:SetScript("OnMouseDown", function()
            beginDrag("above", cursorFraction())
        end)
        lowHandle:SetScript("OnMouseUp", function()
            dragging = nil
        end)
        highHandle:SetScript("OnMouseUp", function()
            dragging = nil
        end)
        local trackHit = CreateFrame("Button", nil, widget)
        trackHit:SetPoint("LEFT", track, "LEFT", 0, 0)
        trackHit:SetSize(TRACK_W, 22)
        trackHit:SetFrameLevel(widget:GetFrameLevel() + 2)
        trackHit:SetScript("OnMouseDown", function()
            local fraction = cursorFraction()
            if fraction then
                beginDrag(nearestHandle(fraction), fraction)
            end
        end)
        widget:SetScript("OnUpdate", function()
            if not dragging then
                return
            end
            if type(IsMouseButtonDown) == "function" and not IsMouseButtonDown("LeftButton") then
                dragging = nil
                return
            end
            moveHandle(dragging, cursorFraction(), false)
        end)
        widget:SetScript("OnMouseUp", function()
            dragging = nil
        end)
        refreshRange()
    end

    -- Instance and attunement pickups, in folders that open and close.
    function Section.instances(kit, widget)
        local page, hintUnder, sectionUnder, TRACK_W = kit.page, kit.hintUnder, kit.sectionUnder, kit.TRACK_W
        local COL_W = 240
        local ROW_H = 28
        local instanceLabel = sectionUnder(widget, "Instances")
        local buttonRow = CreateFrame("Frame", nil, page)
        buttonRow:SetSize(TRACK_W, 24)
        buttonRow:SetPoint("TOPLEFT", instanceLabel, "BOTTOMLEFT", 0, -6)
        local function makeSelectButton(text, x, onClick)
            local button = CreateFrame("Button", nil, buttonRow, "UIPanelButtonTemplate")
            button:SetSize(100, 22)
            button:SetPoint("LEFT", x, 0)
            button:SetText(text)
            button:SetScript("OnClick", onClick)
            return button
        end
        local instanceChecks = {}
        local attuneChecks = {}
        local folderBlocks = {}
        local folderOpen = {}
        local instanceEnd = CreateFrame("Frame", nil, page)
        instanceEnd:SetSize(1, 1)
        local instanceHint

        local function selectedInstances()
            if type(db.instancePickups) ~= "table" then
                db.instancePickups = {}
            end
            return db.instancePickups
        end
        local function selectedAttunes()
            if type(db.attunePickups) ~= "table" then
                db.attunePickups = {}
            end
            return db.attunePickups
        end
        local function paintInstanceChecks()
            local selected = selectedInstances()
            for id, check in pairs(instanceChecks) do
                check:SetChecked(selected[id] and true or false)
            end
            local attunes = selectedAttunes()
            for id, check in pairs(attuneChecks) do
                check:SetChecked(attunes[id] and true or false)
            end
        end

        local function layoutInstanceFolders()
            local anchor = instanceHint
            local extra = 0
            for i = 1, #folderBlocks do
                local block = folderBlocks[i]
                local open = folderOpen[block.key] and true or false
                block.header:ClearAllPoints()
                block.header:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -10)
                block.mark:SetText(open and "-  " or "+  ")
                block.content:ClearAllPoints()
                block.content:SetPoint("TOPLEFT", block.header, "BOTTOMLEFT", 16, -2)
                if open then
                    block.content:Show()
                    block.content:SetHeight(block.contentHeight)
                    extra = extra + block.contentHeight + 4
                else
                    block.content:Hide()
                    block.content:SetHeight(1)
                end
                -- The rows are indented. The next header stays on this header's
                -- left edge, or Avoid and everything under an open bracket shift right.
                block.footer:ClearAllPoints()
                if open then
                    block.footer:SetPoint("TOPLEFT", block.content, "BOTTOMLEFT", -16, 0)
                else
                    block.footer:SetPoint("TOPLEFT", block.header, "BOTTOMLEFT", 0, 0)
                end
                anchor = block.footer
            end
            instanceEnd:ClearAllPoints()
            instanceEnd:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
            page:SetHeight(JustLevelUI.OptionsContentHeight() + extra)
            local avoidLabel = kit.avoidLabel
            if avoidLabel then
                avoidLabel:ClearAllPoints()
                avoidLabel:SetPoint("TOPLEFT", instanceEnd, "BOTTOMLEFT", 0, -18)
            end
        end

        makeSelectButton("Select All", 0, function()
            db.instancePickups = JustLevelFilter.SelectAllInstances(JustLevelGuides.DungeonIdList())
            db.attunePickups = JustLevelFilter.SelectAllInstances(JustLevelGuides.AttuneIdList())
            paintInstanceChecks()
            playCheck(true)
            if onChanged then
                onChanged()
            end
        end)
        makeSelectButton("Select None", 108, function()
            db.instancePickups = JustLevelFilter.SelectNoInstances()
            db.attunePickups = JustLevelFilter.SelectNoInstances()
            paintInstanceChecks()
            playCheck(false)
            if onChanged then
                onChanged()
            end
        end)
        instanceHint = hintUnder(buttonRow, "Expand a bracket to unselect specific instances. A dungeon quest is picked up when you are already next to its giver, and the level window does not hide it. Checked attunements add their pickup. A dungeon guide gathers that instance's chain and quests, then walks you to the entrance.", 0, -4)

        local function makeFolder(key, title)
            local header = CreateFrame("Button", nil, page)
            header:SetSize(TRACK_W, 20)
            local mark = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            mark:SetPoint("LEFT", 0, 0)
            mark:SetText("+  ")
            mark:SetTextColor(0.82, 0.75, 0.5)
            local label = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            label:SetPoint("LEFT", mark, "RIGHT", 0, 0)
            label:SetText(title)
            label:SetTextColor(0.82, 0.75, 0.5)
            header:SetScript("OnClick", function()
                folderOpen[key] = not folderOpen[key]
                layoutInstanceFolders()
            end)
            local content = CreateFrame("Frame", nil, page)
            content:SetSize(TRACK_W - 16, 1)
            content:Hide()
            local footer = CreateFrame("Frame", nil, page)
            footer:SetSize(1, 1)
            local block = {
                key = key,
                header = header,
                mark = mark,
                content = content,
                footer = footer,
                contentHeight = 1,
            }
            folderBlocks[#folderBlocks + 1] = block
            folderOpen[key] = false
            return block
        end

        local folders = {
            COL_W = COL_W,
            ROW_H = ROW_H,
            makeFolder = makeFolder,
            instanceChecks = instanceChecks,
            attuneChecks = attuneChecks,
            selectedInstances = selectedInstances,
            selectedAttunes = selectedAttunes,
        }
        Section.dungeonFolders(kit, folders)
        Section.attuneFolder(kit, folders)

        instanceRefresh = function()
            paintInstanceChecks()
        end
        layoutInstanceFolders()
        return instanceEnd
    end

    -- One folder of dungeon checks per level bracket.
    function Section.dungeonFolders(kit, folders)
        local COL_W, ROW_H, makeFolder, instanceChecks, selectedInstances = folders.COL_W, folders.ROW_H, folders.makeFolder, folders.instanceChecks, folders.selectedInstances
        local choices = JustLevelGuides.DungeonChoices()
        local bandLists = {}
        local bandOrder = {}
        for i = 1, #choices do
            local choice = choices[i]
            local list = bandLists[choice.band]
            if not list then
                list = {}
                bandLists[choice.band] = list
                bandOrder[#bandOrder + 1] = choice.band
            end
            list[#list + 1] = choice
        end
        for b = 1, #bandOrder do
            local band = bandOrder[b]
            local block = makeFolder("band:" .. band, band)
            local list = bandLists[band]
            local lastRow = 0
            for i = 1, #list do
                local choice = list[i]
                local check = CreateFrame("CheckButton", "JustLevelInstance" .. choice.id, block.content, "InterfaceOptionsCheckButtonTemplate")
                local col = (i - 1) % 2
                local row = math.floor((i - 1) / 2)
                lastRow = row
                check:SetPoint("TOPLEFT", block.content, "TOPLEFT", col * COL_W, -row * ROW_H)
                local text = _G[check:GetName() .. "Text"]
                local labelText = choice.name
                if choice.faction == "Alliance" or choice.faction == "Horde" then
                    labelText = labelText .. " (" .. choice.faction .. ")"
                end
                if text then
                    text:SetText(labelText)
                end
                check.instanceId = choice.id
                check:SetChecked(JustLevelFilter.InstanceSelected(db.instancePickups, choice.id))
                check:SetScript("OnClick", function(self)
                    if checkGuard then
                        return
                    end
                    local selected = selectedInstances()
                    if self:GetChecked() then
                        selected[self.instanceId] = true
                    else
                        selected[self.instanceId] = nil
                    end
                    playCheck(selected[self.instanceId] and true or false)
                    if onChanged then
                        onChanged()
                    end
                end)
                instanceChecks[choice.id] = check
            end
            block.contentHeight = (lastRow + 1) * ROW_H
            block.content:SetHeight(block.contentHeight)
        end
    end

    function Section.attuneFolder(kit, folders)
        local COL_W, ROW_H, makeFolder, attuneChecks, selectedAttunes = folders.COL_W, folders.ROW_H, folders.makeFolder, folders.attuneChecks, folders.selectedAttunes
        local attuneBlock = makeFolder("attune", "Attunements")
        local attuneChoices = JustLevelGuides.AttuneChoices()
        local attuneLastRow = 0
        for i = 1, #attuneChoices do
            local choice = attuneChoices[i]
            local check = CreateFrame("CheckButton", "JustLevelAttune" .. choice.id, attuneBlock.content, "InterfaceOptionsCheckButtonTemplate")
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            attuneLastRow = row
            check:SetPoint("TOPLEFT", attuneBlock.content, "TOPLEFT", col * COL_W, -row * ROW_H)
            local text = _G[check:GetName() .. "Text"]
            if text then
                text:SetText(choice.name)
            end
            check.attuneId = choice.id
            check:SetChecked(JustLevelFilter.InstanceSelected(db.attunePickups, choice.id))
            check:SetScript("OnClick", function(self)
                if checkGuard then
                    return
                end
                local selected = selectedAttunes()
                if self:GetChecked() then
                    selected[self.attuneId] = true
                else
                    selected[self.attuneId] = nil
                end
                playCheck(selected[self.attuneId] and true or false)
                if onChanged then
                    onChanged()
                end
            end)
            attuneChecks[choice.id] = check
        end
        attuneBlock.contentHeight = (attuneLastRow + 1) * ROW_H
        attuneBlock.content:SetHeight(attuneBlock.contentHeight)
    end

    function Section.avoid(kit, instanceEnd)
        local page, hintUnder, CHECK_NUDGE, placeCheck = kit.page, kit.hintUnder, kit.CHECK_NUDGE, kit.placeCheck
        local avoidLabel = page:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        kit.avoidLabel = avoidLabel
        avoidLabel:SetPoint("TOPLEFT", instanceEnd, "BOTTOMLEFT", 0, -18)
        avoidLabel:SetText("Avoid")
        local escort = placeCheck(avoidLabel, "Escort Quests", "hideEscorts", -4, CHECK_NUDGE)
        local repeatable = placeCheck(escort, "Repeatable Quests", "hideRepeatable", -2)
        local pvp = placeCheck(repeatable, "PvP Quests", "hidePvp", -2)
        local elite = placeCheck(pvp, "Elite and Group Quests", "hideElite", -2)
        local avoidHint = hintUnder(elite, "Checked quests stay off the route, including ones already in your log. Elite and group quests are the ones out in the world. Dungeon and raid quests stay with the instance list. Repeatable quests include dailies and weeklies.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        return avoidHint
    end

    function Section.automation(kit, avoidHint)
        local page, hintUnder, sectionUnder, CHECK_NUDGE, placeCheck, addChoice = kit.page, kit.hintUnder, kit.sectionUnder, kit.CHECK_NUDGE, kit.placeCheck, kit.addChoice
        local autoLabel = sectionUnder(avoidHint, "Automation")
        local grab = placeCheck(autoLabel, "Grab recommended quests", "autoGrab", -4, CHECK_NUDGE)
        local complete = placeCheck(grab, "Complete recommended quests", "autoComplete", -2)
        -- Delay boxes sit on the same row as the matching auto option.
        local function shownAcceptDelay()
            if JustLevel and JustLevel.QuestAcceptDelayMs then
                return JustLevel.QuestAcceptDelayMs()
            end
            if db.questAcceptDelayMs ~= nil then
                return JustLevelFilter.ClampQuestDelayMs(db.questAcceptDelayMs, 0)
            end
            return 0
        end
        local function shownTurnInDelay()
            if JustLevel and JustLevel.QuestTurnInDelayMs then
                return JustLevel.QuestTurnInDelayMs()
            end
            return JustLevelFilter.ClampQuestDelayMs(db.questTurnInDelayMs, 100)
        end
        local function placeDelayMs(check, caption, frameName, shown, save)
            local text = check.GetName and _G[check:GetName() .. "Text"]
            local label = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
            label:SetPoint("LEFT", text or check, "RIGHT", 16, 0)
            label:SetText(caption)
            local box = CreateFrame("EditBox", frameName, page, "InputBoxTemplate")
            box:SetSize(48, 20)
            box:SetPoint("LEFT", label, "RIGHT", 8, 0)
            box:SetAutoFocus(false)
            box:SetMaxLetters(4)
            if box.SetNumeric then
                box:SetNumeric(true)
            end
            local unit = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
            unit:SetPoint("LEFT", box, "RIGHT", 4, 0)
            unit:SetText("ms")
            local typed = false
            local ready = false
            local function sync()
                local value = shown()
                local textValue = tostring(value)
                if box:GetText() ~= textValue then
                    box:SetText(textValue)
                end
                typed = false
            end
            local function saveBox()
                if not ready or not typed then
                    sync()
                    return
                end
                local value = JustLevelFilter.ClampQuestDelayMs(box:GetText(), shown())
                save(value)
                typed = false
                sync()
            end
            box:SetScript("OnTextChanged", function(_, userInput)
                if ready and userInput then
                    typed = true
                end
            end)
            box:SetScript("OnEnterPressed", function(self)
                saveBox()
                self:ClearFocus()
            end)
            box:SetScript("OnEditFocusLost", function()
                saveBox()
            end)
            box:SetScript("OnEscapePressed", function(self)
                typed = false
                sync()
                self:ClearFocus()
            end)
            sync()
            ready = true
            return sync
        end
        JustLevelUI.syncQuestAcceptDelay = placeDelayMs(grab, "Accept delay", "JustLevelAcceptDelay", shownAcceptDelay, function(value)
            db.questAcceptDelayMs = value
        end)
        JustLevelUI.syncQuestTurnInDelay = placeDelayMs(complete, "Turn-in delay", "JustLevelTurnInDelay", shownTurnInDelay, function(value)
            db.questTurnInDelayMs = value
        end)
        local autoHint = hintUnder(complete, "Grab accepts a recommended pickup when its window opens. Complete turns a recommended quest in once it is ready. Accept delay is how long Grab waits; it starts at the current accept timing. Turn-in delay is how long Complete waits, and it starts at 100 ms. A reward with several choices waits for you. Ctrl, Shift, or Alt leaves that accept or complete for you.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        local announce = placeCheck(autoHint, "Quest Complete announcements", "announceQuestComplete", -8, CHECK_NUDGE, true)
        local channelRow = addChoice(announce, "JustLevelQuestCompleteChannel", "Quest Complete announcements in", 160, function()
            return {
                { value = "party", label = "Party Chat" },
                { value = "print", label = "Print Message" },
            }
        end, function()
            return JustLevelFilter.QuestCompleteAnnounceChannel(db.announceQuestCompleteChannel)
        end, function(value)
            db.announceQuestCompleteChannel = JustLevelFilter.QuestCompleteAnnounceChannel(value)
        end)
        JustLevelUI.syncQuestCompleteChannel = channelRow.Refresh
        local formatLabel = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        formatLabel:SetPoint("TOPLEFT", channelRow, "BOTTOMLEFT", 4, -8)
        formatLabel:SetText("Format")
        local formatBox = CreateFrame("EditBox", "JustLevelQuestCompleteFormat", page, "InputBoxTemplate")
        formatBox:SetSize(360, 20)
        formatBox:SetPoint("LEFT", formatLabel, "RIGHT", 12, 0)
        formatBox:SetAutoFocus(false)
        formatBox:SetMaxLetters(255)
        if formatBox.SetFontObject then
            formatBox:SetFontObject("ChatFontNormal")
        end
        if formatBox.SetTextInsets then
            formatBox:SetTextInsets(6, 6, 0, 0)
        end
        local formatReady = false
        local formatTyped = false
        local function defaultFormat()
            return (JustLevelFilter and JustLevelFilter.QUEST_COMPLETE_ANNOUNCE_FORMAT)
                or "completed -questlink- (JustLevel)"
        end
        local function currentFormat()
            if JustLevelFilter and JustLevelFilter.QuestCompleteAnnounceFormat then
                return JustLevelFilter.QuestCompleteAnnounceFormat(
                    db.announceQuestCompleteFormat,
                    db.announceQuestCompleteFormatEdited,
                    db.announceQuestCompleteFormatSeed == 2
                )
            end
            local text = db.announceQuestCompleteFormat
            if type(text) ~= "string" or (text == "" and not db.announceQuestCompleteFormatEdited) then
                return defaultFormat()
            end
            return text
        end
        -- SetText leaves the caret at the end, so the box scrolls past the start
        -- and looks empty until Home is pressed. Keep the start in view when the
        -- box is not being edited.
        local function showFormatStart()
            if formatBox.HasFocus and formatBox:HasFocus() then
                return
            end
            if formatBox.SetCursorPosition then
                formatBox:SetCursorPosition(0)
            end
        end
        local function showFormatStartSoon()
            showFormatStart()
            if C_Timer and C_Timer.After then
                C_Timer.After(0, showFormatStart)
            end
        end
        local function syncFormatBox()
            local text = currentFormat()
            db.announceQuestCompleteFormat = text
            if formatBox:GetText() ~= text then
                formatBox:SetText(text)
            end
            showFormatStartSoon()
        end
        local function saveFormatBox()
            if not formatReady or not formatTyped then
                syncFormatBox()
                return
            end
            local text = formatBox:GetText()
            if type(text) ~= "string" then
                text = ""
            end
            db.announceQuestCompleteFormat = text
            db.announceQuestCompleteFormatEdited = true
            db.announceQuestCompleteFormatSeed = 2
            formatTyped = false
        end
        formatBox:SetScript("OnTextChanged", function(_, userInput)
            if formatReady and userInput then
                formatTyped = true
            end
        end)
        formatBox:SetScript("OnEnterPressed", function(self)
            saveFormatBox()
            self:ClearFocus()
        end)
        formatBox:SetScript("OnEditFocusLost", function()
            saveFormatBox()
        end)
        formatBox:SetScript("OnEscapePressed", function(self)
            syncFormatBox()
            self:ClearFocus()
        end)
        formatBox:HookScript("OnShow", showFormatStartSoon)
        JustLevelUI.syncQuestCompleteFormat = syncFormatBox
        syncFormatBox()
        formatReady = true
        local objectiveLabel = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        objectiveLabel:SetPoint("TOPLEFT", formatLabel, "BOTTOMLEFT", 0, -12)
        objectiveLabel:SetText("Objective format")
        local objectiveBox = CreateFrame("EditBox", "JustLevelQuestObjectiveFormat", page, "InputBoxTemplate")
        objectiveBox:SetSize(360, 20)
        objectiveBox:SetPoint("LEFT", objectiveLabel, "RIGHT", 12, 0)
        objectiveBox:SetAutoFocus(false)
        objectiveBox:SetMaxLetters(255)
        if objectiveBox.SetFontObject then
            objectiveBox:SetFontObject("ChatFontNormal")
        end
        if objectiveBox.SetTextInsets then
            objectiveBox:SetTextInsets(6, 6, 0, 0)
        end
        local objectiveReady = false
        local objectiveTyped = false
        local function defaultObjectiveFormat()
            return (JustLevelFilter and JustLevelFilter.QUEST_OBJECTIVE_ANNOUNCE_FORMAT)
                or "-objective- of -questlink- is complete (JustLevel)"
        end
        local function currentObjectiveFormat()
            if JustLevelFilter and JustLevelFilter.QuestObjectiveAnnounceFormat then
                return JustLevelFilter.QuestObjectiveAnnounceFormat(
                    db.announceQuestObjectiveFormat,
                    db.announceQuestObjectiveFormatEdited,
                    db.announceQuestObjectiveFormatSeed == 2
                )
            end
            local text = db.announceQuestObjectiveFormat
            if type(text) ~= "string" or (text == "" and not db.announceQuestObjectiveFormatEdited) then
                return defaultObjectiveFormat()
            end
            return text
        end
        local function showObjectiveStart()
            if objectiveBox.HasFocus and objectiveBox:HasFocus() then
                return
            end
            if objectiveBox.SetCursorPosition then
                objectiveBox:SetCursorPosition(0)
            end
        end
        local function showObjectiveStartSoon()
            showObjectiveStart()
            if C_Timer and C_Timer.After then
                C_Timer.After(0, showObjectiveStart)
            end
        end
        local function syncObjectiveBox()
            local text = currentObjectiveFormat()
            db.announceQuestObjectiveFormat = text
            if objectiveBox:GetText() ~= text then
                objectiveBox:SetText(text)
            end
            showObjectiveStartSoon()
        end
        local function saveObjectiveBox()
            if not objectiveReady or not objectiveTyped then
                syncObjectiveBox()
                return
            end
            local text = objectiveBox:GetText()
            if type(text) ~= "string" then
                text = ""
            end
            db.announceQuestObjectiveFormat = text
            db.announceQuestObjectiveFormatEdited = true
            db.announceQuestObjectiveFormatSeed = 2
            objectiveTyped = false
        end
        objectiveBox:SetScript("OnTextChanged", function(_, userInput)
            if objectiveReady and userInput then
                objectiveTyped = true
            end
        end)
        objectiveBox:SetScript("OnEnterPressed", function(self)
            saveObjectiveBox()
            self:ClearFocus()
        end)
        objectiveBox:SetScript("OnEditFocusLost", function()
            saveObjectiveBox()
        end)
        objectiveBox:SetScript("OnEscapePressed", function(self)
            syncObjectiveBox()
            self:ClearFocus()
        end)
        objectiveBox:HookScript("OnShow", showObjectiveStartSoon)
        JustLevelUI.syncQuestObjectiveFormat = syncObjectiveBox
        syncObjectiveBox()
        objectiveReady = true
        local testButton = CreateFrame("Button", "JustLevelQuestCompleteTest", page, "UIPanelButtonTemplate")
        testButton:SetSize(80, 22)
        testButton:SetPoint("TOPLEFT", objectiveLabel, "BOTTOMLEFT", 0, -10)
        testButton:SetText("Test")
        testButton:SetScript("OnClick", function()
            saveFormatBox()
            saveObjectiveBox()
            if JustLevel and JustLevel.TestQuestCompleteAnnounce then
                JustLevel.TestQuestCompleteAnnounce()
            end
        end)
        local announceHint = hintUnder(testButton, "When this is on, turning a quest in uses the format. When an objective completes, Objective format is used. The default is the objective text, then of, then the quest link, then is complete (JustLevel). Party Chat sends it only while you are in a party. Print Message writes it in your chat frame, including solo. Test prints both lines with a random quest from your quest log. -questlink- becomes the quest link, and -objective- becomes the objective text. A blank format sends nothing. Off until you turn it on.", JustLevelUI.NoteOffset(CHECK_NUDGE), -8)
        return announceHint
    end

    function Section.pathing(kit, autoHint)
        local page, hintUnder, sectionUnder, addChoice = kit.page, kit.hintUnder, kit.sectionUnder, kit.addChoice
        local placeCheck, CHECK_NUDGE = kit.placeCheck, kit.CHECK_NUDGE
        local pathLabel = sectionUnder(autoHint, "Pathing")
        local pathRow = addChoice(pathLabel, "JustLevelPathDropdown", "Route", 250, function()
            local options = JustLevelPath.Choices()
            local entries = {}
            for i = 1, #options do
                local opt = options[i]
                local loaded = JustLevelPath.Loaded(opt.id)
                entries[i] = {
                    value = opt.id,
                    label = JustLevelPath.MenuLabel(opt.id, loaded),
                    muted = not loaded,
                }
            end
            return entries
        end, function()
            return JustLevelPath.Normalize(db.pathing)
        end, function(value)
            local nextId = JustLevelPath.Normalize(value)
            local changed = true
            if JustLevel and JustLevel.SetPathing then
                changed = JustLevel.SetPathing(nextId) and true or false
            else
                changed = JustLevelPath.Normalize(db.pathing) ~= nextId
                db.pathing = nextId
                JustLevelPath.SyncArrow(db)
            end
            playCheck(true)
            if JustLevelArrow and JustLevelArrow.Refresh then
                JustLevelArrow.Refresh()
            end
            if not changed or not onChanged then
                return
            end
            onChanged()
        end)
        local pathHint = hintUnder(pathRow, "Built-in is JustLevel's arrow under your character. EasyFind walks the closest step. Shortest Path Forever, PathLab, and ZugZugGo draw the route when you pick them. Picking EasyFind, Shortest Path Forever, PathLab, or ZugZugGo turns the Built-in arrow off. WaypointUI, when loaded, styles the map pin for whichever Route is active. A disabled or missing pathing addon stays in the list greyed as (not loaded).", 0, -2)

        -- Only when EasyFind is loaded: auto-clear Blizzard's map pin after EasyFind places it.
        local clearCheck = placeCheck(pathHint, "Clear Blizzard waypoint after EasyFind", "clearEasyFindWaypoint", -6, CHECK_NUDGE, true)
        local clearHint = hintUnder(clearCheck, "After EasyFind places its navigation pin, clear Blizzard's map waypoint so the objective under that pin stays visible. EasyFind's route and GPS beacon stay. Off until you turn it on here.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        if clearCheck.HookScript then
            clearCheck:HookScript("OnClick", function(self)
                if not self:GetChecked() then
                    return
                end
                if JustLevelPath and JustLevelPath.ScheduleClearEasyFindWaypoint then
                    JustLevelPath.ScheduleClearEasyFindWaypoint()
                end
            end)
        end

        local pathConflict = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        pathConflict:SetPoint("TOPLEFT", clearHint, "BOTTOMLEFT", 0, -6)
        pathConflict:SetWidth(480)
        pathConflict:SetJustifyH("LEFT")
        pathConflict:SetTextColor(1, 0.45, 0.4)
        local function refreshClearWaypoint()
            local show = JustLevelPath.Loaded and JustLevelPath.Loaded("easyfind")
            if show then
                clearCheck:Show()
                clearHint:Show()
                pathConflict:ClearAllPoints()
                pathConflict:SetPoint("TOPLEFT", clearHint, "BOTTOMLEFT", 0, -6)
            else
                clearCheck:Hide()
                clearHint:Hide()
                pathConflict:ClearAllPoints()
                pathConflict:SetPoint("TOPLEFT", pathHint, "BOTTOMLEFT", 0, -6)
            end
        end
        local function refreshPathConflict()
            local text = JustLevelPath.ConflictText and JustLevelPath.ConflictText()
            if text then
                pathConflict:SetText(text)
                pathConflict:Show()
            else
                pathConflict:SetText("")
                pathConflict:Hide()
            end
        end
        local refreshPath = pathRow.Refresh
        JustLevelUI.syncPath = function()
            refreshPath()
            refreshClearWaypoint()
            refreshPathConflict()
        end
        refreshClearWaypoint()
        refreshPathConflict()

        local strategyRow = addChoice(pathConflict, "JustLevelRouteStrategyDropdown", "Route Strategy", 220, function()
            local options = JustLevelFilter.RouteStrategyChoices()
            local entries = {}
            for i = 1, #options do
                local opt = options[i]
                entries[i] = {
                    value = opt.id,
                    label = opt.label,
                }
            end
            return entries
        end, function()
            return JustLevelFilter.NormalizeRouteStrategy(db.routeStrategy)
        end, function(value)
            local nextId = JustLevelFilter.NormalizeRouteStrategy(value)
            local changed = JustLevelFilter.NormalizeRouteStrategy(db.routeStrategy) ~= nextId
            db.routeStrategy = nextId
            playCheck(true)
            if not changed or not onChanged then
                return
            end
            onChanged()
        end)
        strategyRow:ClearAllPoints()
        strategyRow:SetPoint("TOPLEFT", pathConflict, "BOTTOMLEFT", 0, -10)
        local strategyHint = hintUnder(strategyRow, "Only the Leveling route uses this. Travel Time Saver keeps the beam that scores by travel time. Exp / Travel Time prefers more experience per second of travel. Nearest objective always takes the closest legal stop and skips clustering and the beam.", 0, -2)
        JustLevelUI.syncRouteStrategy = strategyRow.Refresh

        local taxMax = JustLevelFilter.CONTEXT_SWITCH_MAX
        local tax = addSlider(page, "Context switch", "contextSwitchYards", 0, {
            min = 0,
            max = taxMax,
            step = JustLevelFilter.CONTEXT_SWITCH_STEP,
            low = "None",
            high = tostring(taxMax),
            suffix = " yd",
        })
        tax:ClearAllPoints()
        -- The slider frame sits 4px right of the section so its low label, drawn
        -- left of the frame, meets that edge.
        tax:SetPoint("TOPLEFT", strategyHint, "BOTTOMLEFT", 4, -18)
        local taxHint = hintUnder(tax, "Each time the route leaves one zone for another, that step costs this many extra yards. A cave counts as the zone around it. 0 adds nothing. /jl tax N sets the same number. With Built-in selected, the arrow follows the quest log's current step.", -4, -20)
        taxRefresh = function()
            tax:SetValue(JustLevelFilter.ClampContextSwitch(db.contextSwitchYards))
        end
        return taxHint
    end

    function Section.theme(kit, pathHint)
        local hintUnder, sectionUnder, CHECK_NUDGE, placeCheck, addChoice = kit.hintUnder, kit.sectionUnder, kit.CHECK_NUDGE, kit.placeCheck, kit.addChoice
        local uiLabel = sectionUnder(pathHint, "UI")
        local themeRow = addChoice(uiLabel, "JustLevelThemeDropdown", "Theme", 160, function()
            return JustLevelUI.ThemeEntries()
        end, function()
            return JustLevelUI.NormalizeTheme(db.theme)
        end, function(value)
            local theme = JustLevelUI.ThemeById(value)
            if not theme or theme.id == JustLevelUI.NormalizeTheme(db.theme) then
                db.theme = JustLevelUI.NormalizeTheme(db.theme)
                return
            end
            db.theme = theme.id
            playCheck(true)
            JustLevelUI.ApplyTheme()
        end)
        themeChoiceRefresh = themeRow.Refresh
        local themeHint = hintUnder(themeRow, "Colors the open tab, its close mark, and the + , gear, and close buttons at the top of the quest log. The Targets window uses it for the title and the names. Class colors are free picks; you are not locked to your own class. Xmas sends Santa looping slowly under the tabs with hanging lights below, plus a small tree and presents; Snowy Xmas keeps those and adds snowfall; Snowy is snowfall only.", 0, -2)

        local levelCheck = placeCheck(themeHint, "Show quest level on tasks", "showQuestLevel", -8, CHECK_NUDGE)
        local levelHint = hintUnder(levelCheck, "Appends the quest level in parentheses after each task name, like Gather Boar Meat (5). An elite quest adds a plus, like The Legend of Stalvan (19)+.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        return levelHint
    end

    function Section.transparency(kit, levelHint)
        local page, hintUnder = kit.page, kit.hintUnder
        local fadeBox
        local function syncFadeBox()
            if not fadeBox or (fadeBox.HasFocus and fadeBox:HasFocus()) then
                return
            end
            if db.transparency == db.targetTransparency then
                fadeBox:SetText(tostring(db.transparency))
            else
                fadeBox:SetText("")
            end
            if fadeBox.hint then
                if fadeBox:GetText() == "" then
                    fadeBox.hint:Show()
                else
                    fadeBox.hint:Hide()
                end
            end
        end
        fadeRefresh = syncFadeBox

        local fade = addSlider(page, "Quest log transparency", "transparency", 0, {
            min = 0,
            max = 100,
            low = "Solid",
            high = "Clear",
            suffix = "%",
            onValue = function()
                applyTransparency()
                syncFadeBox()
            end,
        })
        fade:ClearAllPoints()
        fade:SetPoint("TOPLEFT", levelHint, "BOTTOMLEFT", 4, -16)
        local targetFade = addSlider(page, "Target window transparency", "targetTransparency", 0, {
            min = 0,
            max = 100,
            low = "Solid",
            high = "Clear",
            suffix = "%",
            onValue = function()
                applyTransparency()
                syncFadeBox()
            end,
        })
        targetFade:ClearAllPoints()
        targetFade:SetPoint("TOPLEFT", fade, "BOTTOMLEFT", 0, -36)

        local matchLabel = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        -- The slider frame sits 4px right of the section so its low label, drawn
        -- 4px left of the frame, meets that edge. This label uses the same inset.
        matchLabel:SetPoint("TOPLEFT", targetFade, "BOTTOMLEFT", -4, -16)
        matchLabel:SetText("Both windows")
        fadeBox = CreateFrame("EditBox", "JustLevelFadeBoth", page, "InputBoxTemplate")
        fadeBox:SetSize(48, 20)
        fadeBox:SetPoint("LEFT", matchLabel, "RIGHT", 12, 0)
        fadeBox:SetAutoFocus(false)
        fadeBox:SetMaxLetters(3)
        fadeBox:SetNumeric(false)
        fadeBox.hint = page:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        fadeBox.hint:SetPoint("LEFT", fadeBox, "LEFT", 6, 0)
        fadeBox.hint:SetText("0-100")
        local function applyBoth(text)
            local value = JustLevelUI.ClampTransparency(text)
            if not value then
                syncFadeBox()
                return
            end
            db.transparency = value
            db.targetTransparency = value
            fade:SetValue(value)
            targetFade:SetValue(value)
            applyTransparency()
            syncFadeBox()
        end
        fadeBox:SetScript("OnTextChanged", function(self)
            if self:GetText() == "" then
                self.hint:Show()
            else
                self.hint:Hide()
            end
        end)
        local skipFadeApply = false
        fadeBox:SetScript("OnEnterPressed", function(self)
            self:ClearFocus()
        end)
        fadeBox:SetScript("OnEditFocusLost", function(self)
            if skipFadeApply then
                return
            end
            applyBoth(self:GetText())
        end)
        fadeBox:SetScript("OnEscapePressed", function(self)
            skipFadeApply = true
            self:ClearFocus()
            skipFadeApply = false
            syncFadeBox()
        end)
        local fadeHint = hintUnder(matchLabel, "Type a number from 0 to 100 and press Enter. The quest log and the target window both use it.", 0, -8)
        syncFadeBox()
        return fadeHint
    end

    function Section.debug(kit, fadeHint)
        local page, hintUnder, sectionUnder, CHECK_NUDGE, placeCheck = kit.page, kit.hintUnder, kit.sectionUnder, kit.CHECK_NUDGE, kit.placeCheck
        local debugLabel = sectionUnder(fadeHint, "Debug")
        -- Visible with Recalculation timing off. Opening Options refreshes it.
        local speedText = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        speedText:SetPoint("TOPLEFT", debugLabel, "BOTTOMLEFT", 0, -6)
        speedText:SetWidth(480)
        speedText:SetJustifyH("LEFT")
        JustLevelUI.syncSpeed = function()
            speedText:SetText(JustLevelUI.OptionsSpeedLine())
        end
        JustLevelUI.syncSpeed()
        local timing = placeCheck(speedText, "Recalculation timing", "debug", -8, CHECK_NUDGE, true)
        local timingHint = hintUnder(timing, "Each score prints its name and the worst time for each section (checking pickups, routing, and so on). Click [copy] for the route and the timing. /jl debug copy opens the latest report after that line scrolls away. With this on, right-click a route suggestion and choose Debug for a quest-log and route dump. Off until you turn it on here. /jl debug toggles the same switch.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        local tracing = placeCheck(timingHint, "Trace session", "trace", -8, CHECK_NUDGE, true)
        local tracingHint = hintUnder(tracing, "Quiet performance Trace while you play: guide tab switch times, frame overruns, phases, and hot helper counters. No chat spam. /jl trace copy opens the dump; with the optional JustLevel Trace companion, /reload writes JustLevelTrace.lua for the local watcher (not your settings file) — safe to delete anytime. /jl trace clear empties it. /jl trace toggles the same switch.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
        local paneVersion = placeCheck(tracingHint, "Show version on Quest Pane", "showPaneVersion", -8, CHECK_NUDGE, true)
        hintUnder(paneVersion, "Draws the TOC version, such as 1.1.83, in the bottom left of the Quest Pane so a screenshot can include it. Off until you turn it on here.", JustLevelUI.NoteOffset(CHECK_NUDGE), -2)
    end

    function JustLevelUI.BuildOptions()
        if JustLevelUI.optionsReady or not db then
            return
        end
        if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then
            return
        end
        JustLevelUI.optionsReady = true

        local panel = CreateFrame("Frame", "JustLevelOptions")
        panel.name = "JustLevel"
        -- The AddOns canvas is shorter than this page. Put the controls in a
        -- scroll child so the later sections stay inside the window.
        local scroll = CreateFrame("ScrollFrame", "JustLevelOptionsScroll", panel, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", 0, -34)
        scroll:SetPoint("BOTTOMRIGHT", -28, 4)
        local page = CreateFrame("Frame", "JustLevelOptionsPage", scroll)
        page:SetSize(620, JustLevelUI.OptionsContentHeight())
        scroll:SetScrollChild(page)

        -- Title left, version/date right: same layout as TyGear's options header.
        local versionText = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        versionText:SetPoint("TOPRIGHT", -16, -16)
        versionText:SetJustifyH("RIGHT")
        versionText:SetWordWrap(false)
        versionText:SetTextColor(0.62, 0.62, 0.62)
        versionText:SetText(JustLevelUI.AddonVersionLabel())
        local title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", 16, -16)
        title:SetPoint("RIGHT", versionText, "LEFT", -12, 0)
        title:SetJustifyH("LEFT")
        title:SetWordWrap(false)
        title:SetText("JustLevel")
        local intro = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
        intro:SetWidth(480)
        intro:SetJustifyH("LEFT")
        intro:SetText("Pickups outside this level window are left out. Quests already in your log stay.")

        local kit = Section.kit(page)
        local range = Section.rangeArt(kit, intro)
        Section.rangeDrag(kit, range)
        local instanceEnd = Section.instances(kit, range.widget)
        local avoidHint = Section.avoid(kit, instanceEnd)
        local autoHint = Section.automation(kit, avoidHint)
        local taxHint = Section.pathing(kit, autoHint)
        local levelHint = Section.theme(kit, taxHint)
        local fadeHint = Section.transparency(kit, levelHint)
        Section.debug(kit, fadeHint)

        JustLevelUI.BuildOptionsTabs(panel, scroll)

        panel:SetScript("OnShow", function()
            JustLevelUI.SyncOptions()
            JustLevelUI.RefreshSkippedQuests()
        end)

        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        JustLevelUI.optionsCategory = category
        JustLevelUI.optionsPanel = panel
    end
end

function JustLevelUI.SyncOptions()
    if not db then
        return
    end
    checkGuard = true
    for key, check in pairs(optionChecks) do
        check:SetChecked(db[key] and true or false)
    end
    checkGuard = false
    if levelRangeRefresh then
        levelRangeRefresh()
    end
    if JustLevelUI.syncPath then
        JustLevelUI.syncPath()
    end
    if JustLevelUI.syncRouteStrategy then
        JustLevelUI.syncRouteStrategy()
    end
    if themeChoiceRefresh then
        themeChoiceRefresh()
    end
    if instanceRefresh then
        instanceRefresh()
    end
    if fadeRefresh then
        fadeRefresh()
    end
    if taxRefresh then
        taxRefresh()
    end
    if JustLevelUI.syncSpeed then
        JustLevelUI.syncSpeed()
    end
    if JustLevelUI.SyncPaneVersion then
        JustLevelUI.SyncPaneVersion()
    end
    if JustLevelUI.syncQuestCompleteFormat then
        JustLevelUI.syncQuestCompleteFormat()
    end
    if JustLevelUI.syncQuestObjectiveFormat then
        JustLevelUI.syncQuestObjectiveFormat()
    end
    if JustLevelUI.syncQuestCompleteChannel then
        JustLevelUI.syncQuestCompleteChannel()
    end
    if JustLevelUI.syncQuestAcceptDelay then
        JustLevelUI.syncQuestAcceptDelay()
    end
    if JustLevelUI.syncQuestTurnInDelay then
        JustLevelUI.syncQuestTurnInDelay()
    end
end

local optionsAfterCombat = false
local optionsCombatTold = false

local function optionsCategoryID()
    local category = JustLevelUI.optionsCategory
    if type(category) ~= "table" or type(category.GetID) ~= "function" then
        return nil
    end
    local id = category:GetID()
    if type(id) == "number" then
        return id
    end
    return nil
end

-- How to open the filters. The gear button and /jl options run as addon code,
-- so they call C_SettingsUtil.OpenSettingsPanel through securecallfunction.
-- Settings.OpenToCategory is that same C function called directly, which the
-- client blocks with ADDON_ACTION_BLOCKED. pcall still shows the message.
-- The call is refused in combat, so that request waits until combat ends.
function JustLevelUI.OptionsOpenPlan(api)
    api = type(api) == "table" and api or {}
    if api.inCombat then
        return "defer"
    end
    if api.securecall and api.clientOpen then
        return "secure"
    end
    return nil
end

function JustLevelUI.OptionsPending()
    return optionsAfterCombat
end

local function tellOptionsAfterCombat()
    if optionsCombatTold or not DEFAULT_CHAT_FRAME then
        return
    end
    optionsCombatTold = true
    DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  Options will open when combat ends.")
end

function JustLevelUI.OpenOptions()
    JustLevelUI.BuildOptions()
    if JustLevelUI.SyncOptions then
        JustLevelUI.SyncOptions()
    elseif JustLevelUI.syncPath then
        JustLevelUI.syncPath()
    end
    local clientOpen = C_SettingsUtil and C_SettingsUtil.OpenSettingsPanel
    local plan = JustLevelUI.OptionsOpenPlan({
        inCombat = combatLocked(),
        securecall = type(securecallfunction) == "function",
        clientOpen = type(clientOpen) == "function",
    })
    if plan == "defer" then
        optionsAfterCombat = true
        tellOptionsAfterCombat()
        return
    end
    optionsAfterCombat = false
    optionsCombatTold = false
    if plan == "secure" then
        securecallfunction(clientOpen, optionsCategoryID())
        return
    end
end

-- General and Skipped quests tabs on the options page.
function JustLevelUI.BuildOptionsTabs(panel, general)
    local tabs = { rows = {}, active = "general" }
    JustLevelUI.optionsTabs = tabs

    local scroll = CreateFrame("ScrollFrame", "JustLevelSkippedScroll", panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -34)
    scroll:SetPoint("BOTTOMRIGHT", -28, 4)
    local page = CreateFrame("Frame", "JustLevelSkippedPage", scroll)
    page:SetSize(620, 200)
    scroll:SetScrollChild(page)
    scroll:Hide()
    tabs.general, tabs.skipped, tabs.page = general, scroll, page

    local title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Skipped quests")
    local intro = page:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    intro:SetWidth(480)
    intro:SetJustifyH("LEFT")
    intro:SetText("Quests you skipped and quests hidden because they start in the other faction's capital. Unskip one to bring it back.")
    local status = page:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    status:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -96)
    status:SetJustifyH("LEFT")
    tabs.status = status

    local function tabButton(key, text, x)
        local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        button:SetSize(130, 22)
        button:SetPoint("TOPLEFT", 16 + x, -6)
        button:SetText(text)
        button:SetScript("OnClick", function()
            JustLevelUI.ShowOptionsTab(key)
        end)
        tabs[key .. "Button"] = button
    end
    tabButton("general", "General", 0)
    tabButton("skipped", "Skipped quests", 136)
    JustLevelUI.ShowOptionsTab("general")
end

function JustLevelUI.ShowOptionsTab(key)
    local tabs = JustLevelUI.optionsTabs
    if not tabs then
        return
    end
    tabs.active = key == "skipped" and "skipped" or "general"
    for _, name in ipairs({ "general", "skipped" }) do
        local on = tabs.active == name
        if on then
            tabs[name]:Show()
            tabs[name .. "Button"]:Disable()
        else
            tabs[name]:Hide()
            tabs[name .. "Button"]:Enable()
        end
    end
    if tabs.active == "skipped" then
        JustLevelUI.RefreshSkippedQuests()
    else
        tabs.page:SetScript("OnUpdate", nil)
    end
end

function JustLevelUI.SkippedRowText(row)
    if row.kind == "skip" then
        return row.capital and "Other faction's capital" or nil, "Unskip"
    end
    if row.shown then
        return "Shown again (other faction's capital)", "Skip"
    end
    return "Other faction's capital", "Unskip"
end

function JustLevelUI.SkippedMoneyText(copper)
    copper = math.floor(tonumber(copper) or 0)
    if copper <= 0 then
        return "No money"
    end
    local gold, silver, coins = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if gold > 0 then parts[#parts + 1] = gold .. "g" end
    if silver > 0 then parts[#parts + 1] = silver .. "s" end
    if coins > 0 then parts[#parts + 1] = coins .. "c" end
    return table.concat(parts, " ")
end

-- The start line and the level and rewards line for one quest.
function JustLevelUI.SkippedFactsText(info)
    if type(info) ~= "table" then
        return "Loading quest details...", ""
    end
    local start = "Start unknown"
    if info.giver or info.zone then
        start = "Starts: " .. (info.giver or "Unknown giver") .. ", " .. (info.zone or "Unknown zone")
    end
    local level = info.level and ("Level " .. info.level) or "Level unknown"
    local xp = info.xp and (info.xp .. " XP") or (info.loading and "XP loading..." or "XP unknown")
    local money = info.money and JustLevelUI.SkippedMoneyText(info.money)
        or (info.loading and "Money loading..." or "Money unknown")
    return start, level .. "   ·   " .. xp .. "   ·   " .. money
end

function JustLevelUI.SkippedRowFrame(tabs, index)
    local frame = tabs.rows[index]
    if frame then
        return frame
    end
    frame = CreateFrame("Frame", nil, tabs.page)
    frame:SetSize(524, 38)
    frame.button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.button:SetSize(90, 22)
    frame.button:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    local function line(font, above)
        local text = frame:CreateFontString(nil, "ARTWORK", font)
        if above then
            text:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -3)
        else
            text:SetPoint("TOPLEFT", 0, -4)
        end
        text:SetPoint("RIGHT", frame.button, "LEFT", -12, 0)
        text:SetJustifyH("LEFT")
        text:SetWordWrap(false)
        return text
    end
    frame.title = line("GameFontHighlight")
    frame.start = line("GameFontNormalSmall", frame.title)
    frame.rewards = line("GameFontHighlightSmall", frame.start)
    frame.detail = line("GameFontDisableSmall", frame.rewards)
    frame.button:SetScript("OnClick", function()
        if frame.row and JustLevelUI.onSkippedRow then
            JustLevelUI.onSkippedRow(frame.row)
        end
        JustLevelUI.RefreshSkippedQuests()
    end)
    tabs.rows[index] = frame
    return frame
end

function JustLevelUI.PaintSkippedFacts(frame, info)
    local start, rewards = JustLevelUI.SkippedFactsText(info)
    frame.start:SetText(start)
    frame.rewards:SetText(rewards)
end

-- Fill a few rows per frame, then wait for rewards the client is loading.
function JustLevelUI.StepSkippedFacts(page, elapsed)
    local tabs = JustLevelUI.optionsTabs
    local facts = JustLevelData.questFacts
    local queue, waiting = tabs.queue, tabs.waiting
    if tabs.queueAt <= #queue then
        local clock = type(debugprofilestop) == "function" and debugprofilestop or nil
        local started = clock and clock()
        local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
        local done, asked = 0, 0
        facts.decoded = nil
        while tabs.queueAt <= #queue and done < 4 and asked < 2 do
            local frame = queue[tabs.queueAt]
            tabs.queueAt = tabs.queueAt + 1
            local id = frame.row.questId
            local before = facts.asked[id]
            local info = JustLevelData.QuestFacts(id)
            JustLevelUI.PaintSkippedFacts(frame, info)
            if info and info.loading then
                waiting[#waiting + 1] = frame
                if not before then
                    asked = asked + 1
                end
            end
            done = done + 1
            if facts.decoded or (started and clock() - started >= budget) then
                break
            end
        end
        return
    end
    tabs.waited = (tabs.waited or 0) + (tonumber(elapsed) or 0)
    if #waiting > 0 and tabs.waited < 0.25 then
        return
    end
    tabs.waited = 0
    local kept = 0
    for i = 1, #waiting do
        local frame = waiting[i]
        local info = JustLevelData.QuestFacts(frame.row.questId)
        if info and info.loading then
            kept = kept + 1
            waiting[kept] = frame
        else
            JustLevelUI.PaintSkippedFacts(frame, info)
        end
    end
    for i = kept + 1, #waiting do
        waiting[i] = nil
    end
    if kept == 0 then
        page:SetScript("OnUpdate", nil)
    end
end

function JustLevelUI.SkippedZoneHeader(tabs, index)
    tabs.headers = tabs.headers or {}
    tabs.openZones = tabs.openZones or {}
    local header = tabs.headers[index]
    if not header then
        header = CreateFrame("Button", nil, tabs.page)
        header:SetSize(540, 20)
        header.mark = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        header.mark:SetPoint("LEFT", 0, 0)
        header.mark:SetTextColor(0.82, 0.75, 0.5)
        header.label = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        header.label:SetPoint("LEFT", header.mark, "RIGHT", 0, 0)
        header.label:SetPoint("RIGHT", header, "RIGHT", 0, 0)
        header.label:SetJustifyH("LEFT")
        header.label:SetWordWrap(false)
        header.label:SetTextColor(0.82, 0.75, 0.5)
        header:SetScript("OnClick", function()
            tabs.openZones[header.zone] = not tabs.openZones[header.zone] or nil
            if tabs.shownRows then
                JustLevelUI.PaintSkippedQuests(tabs, tabs.shownRows)
            end
        end)
        tabs.headers[index] = header
    end
    return header
end

function JustLevelUI.HideSkippedRows(tabs)
    for i = 1, #tabs.rows do
        tabs.rows[i]:Hide()
    end
    for i = 1, #(tabs.headers or {}) do
        tabs.headers[i]:Hide()
    end
end

-- Read the starting zone and level of each row, a slice at a time.
-- True once every row has been read.
function JustLevelUI.ReadSkippedZones(tabs)
    local rows = tabs.pending
    local facts = JustLevelData.questFacts
    local clock = type(debugprofilestop) == "function" and debugprofilestop or nil
    local started = clock and clock()
    local budget = tonumber(JustLevelFilter.FRAME_BUDGET_MS) or 4
    local done = 0
    facts.decoded = nil
    while tabs.pendingAt <= #rows do
        local id = rows[tabs.pendingAt].questId
        tabs.pendingAt = tabs.pendingAt + 1
        if id and not JustLevelData.CachedQuestFacts(id) then
            JustLevelData.QuestStartFacts(id)
            done = done + 1
            if facts.decoded or done >= 25 or (started and clock() - started >= budget) then
                break
            end
        end
    end
    return tabs.pendingAt > #rows
end

function JustLevelUI.StepSkippedZones(page)
    local tabs = JustLevelUI.optionsTabs
    if JustLevelUI.ReadSkippedZones(tabs) then
        page:SetScript("OnUpdate", nil)
        JustLevelUI.PaintSkippedQuests(tabs, tabs.pending)
    end
end

function JustLevelUI.RefreshSkippedQuests()
    local tabs = JustLevelUI.optionsTabs
    if not tabs or tabs.active ~= "skipped" or not (JustLevel and JustLevel.SkippedRows) then
        return
    end
    local rows, finished = JustLevel.SkippedRows(200)
    if not finished then
        tabs.status:SetText("Looking for hidden quests...")
        tabs.status:Show()
        JustLevelUI.HideSkippedRows(tabs)
        tabs.page:SetScript("OnUpdate", function(self)
            local _, done = JustLevelData.CapitalQuestScan(200)
            if done then
                self:SetScript("OnUpdate", nil)
                JustLevelUI.RefreshSkippedQuests()
            end
        end)
        return
    end
    tabs.page:SetScript("OnUpdate", nil)
    tabs.pending, tabs.pendingAt = rows, 1
    if JustLevelData and JustLevelData.QuestStartFacts and not JustLevelUI.ReadSkippedZones(tabs) then
        tabs.status:SetText("Sorting quests by zone...")
        tabs.status:Show()
        JustLevelUI.HideSkippedRows(tabs)
        tabs.page:SetScript("OnUpdate", JustLevelUI.StepSkippedZones)
        return
    end
    JustLevelUI.PaintSkippedQuests(tabs, rows)
end

function JustLevelUI.PaintSkippedQuests(tabs, rows)
    tabs.pending = nil
    tabs.shownRows = rows
    tabs.page:SetScript("OnUpdate", nil)
    if #rows == 0 then
        tabs.status:SetText("No skipped quests.")
        tabs.status:Show()
    else
        tabs.status:Hide()
    end
    local hasFacts = JustLevelData and JustLevelData.QuestFacts and true or false
    local groups = JustLevelGuides.Skipped.Groups(rows, hasFacts and JustLevelData.CachedQuestFacts or nil)
    local queue = {}
    tabs.queue, tabs.queueAt, tabs.waiting, tabs.waited = queue, 1, {}, 0
    local top, count = 96, 0
    for g = 1, #groups do
        local group = groups[g]
        local header = JustLevelUI.SkippedZoneHeader(tabs, g)
        local open = tabs.openZones[group.name] and true or false
        header.zone = group.name
        header:ClearAllPoints()
        header:SetPoint("TOPLEFT", tabs.page, "TOPLEFT", 16, -top)
        header.mark:SetText(open and "-  " or "+  ")
        header.label:SetText(group.name .. " (" .. #group.rows .. ")")
        header:Show()
        top = top + 24
        for i = 1, open and #group.rows or 0 do
            local row = group.rows[i]
            count = count + 1
            local frame = JustLevelUI.SkippedRowFrame(tabs, count)
            local detail, action = JustLevelUI.SkippedRowText(row)
            frame.row = row
            frame.title:SetText(row.title)
            frame.detail:SetText(detail or "")
            frame.button:SetText(action)
            local height = 30
            if row.questId and hasFacts then
                frame.start:Show()
                frame.rewards:Show()
                local cached = JustLevelData.CachedQuestFacts(row.questId)
                if cached and cached.loading == nil then
                    local start = JustLevelUI.SkippedFactsText(cached)
                    frame.start:SetText(start)
                    frame.rewards:SetText((cached.level and ("Level " .. cached.level) or "Level unknown")
                        .. "   ·   Loading rewards...")
                else
                    JustLevelUI.PaintSkippedFacts(frame, cached)
                end
                queue[#queue + 1] = frame
                height = detail and 66 or 52
            else
                frame.start:SetText("")
                frame.rewards:SetText("")
                frame.start:Hide()
                frame.rewards:Hide()
            end
            frame:SetHeight(height)
            frame:ClearAllPoints()
            frame:SetPoint("TOPLEFT", tabs.page, "TOPLEFT", 32, -top)
            top = top + height + 6
            frame:Show()
        end
        if open then
            top = top + 6
        end
    end
    for i = count + 1, #tabs.rows do
        tabs.rows[i].row = nil
        tabs.rows[i]:Hide()
    end
    for i = #groups + 1, #(tabs.headers or {}) do
        tabs.headers[i]:Hide()
    end
    tabs.page:SetHeight(math.max(200, top + 16))
    if #queue > 0 then
        tabs.page:SetScript("OnUpdate", JustLevelUI.StepSkippedFacts)
    end
end
