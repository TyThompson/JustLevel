-- Tab strip, tab arrows, and pane sizing.

do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the selected guide tab uses the bright tab wash and full theme border",
        ui:find("JustLevelUI.ThemeTabWash(themeKey())", 1, true) ~= nil
        and ui:find("JustLevelUI.ThemeTabBorder(themeKey())", 1, true) ~= nil
        and ui:find("paintChrome(tab, true)", 1, true) == nil)
    check("an idle guide tab keeps the dark fill and hover stays on unselected tabs",
        ui:find("paint(tab, 0.11, 0.11, 0.12, 0.92)", 1, true) ~= nil
        and ui:find("if db and self.guideId ~= db.guide then", 1, true) ~= nil)
end
check("a short tab stays at the floor", JustLevelUI.TabWidth("Leveling") == 84)
check("the leveling guide keeps its tab name", JustLevelGuides.ById("dynamic").name == "Leveling")
check("the quest turn-in guide keeps its tab name", JustLevelGuides.ById("turnin").name == "Quest Turn In")
check("a profession tab keeps room beside its icon", JustLevelUI.TabWidth("Leatherworking", "Interface\\Icons\\Trade_LeatherWorking") == JustLevelUI.TabWidth("Leatherworking") + 18)
check("an empty icon does not widen the tab", JustLevelUI.TabWidth("Alchemy", "") == JustLevelUI.TabWidth("Alchemy"))
check("an empty reward icon does not widen the tab", JustLevelUI.TabWidth("Alchemy", "icon", "") == JustLevelUI.TabWidth("Alchemy", "icon"))
check("a long tab grows by the icon and still caps", JustLevelUI.TabWidth(string.rep("W", 30), "icon") == JustLevelUI.TabWidth(string.rep("W", 30)) + 18)

local fit = JustLevelUI.TabOverflow({ 80, 80 }, 4, 0, 300, 20)
check("tabs that fit show no arrows", not fit.showLeft and not fit.showRight and fit.scroll == 0)

local none = JustLevelUI.TabOverflow({}, 3, 10, 200, 20)
check("no tabs means no arrows", not none.showLeft and not none.showRight and none.scroll == 0)

local right = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 0, 250, 20)
check("the right arrow lists the clipped tab", sameList(right.right, { 3 }) and right.showRight and not right.showLeft)
check("the first tab is not listed when it is fully visible", not hasIndex(right.left, 1))

local grown = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 0, 250, 60)
check("arrow space can clip the next tab", sameList(grown.right, { 2, 3 }) and grown.showRight)

local both = JustLevelUI.TabOverflow({ 100, 100, 100, 100 }, 0, 50, 250, 20)
check("each arrow lists only its clipped side", sameList(both.left, { 1 }) and sameList(both.right, { 3, 4 }))
check("a fully visible tab is on neither list", not hasIndex(both.left, 2) and not hasIndex(both.right, 2))
check("both arrows show when both sides are clipped", both.showLeft and both.showRight)

local ended = JustLevelUI.TabOverflow({ 100, 100, 100 }, 0, 1000, 250, 20)
check("the end of the row keeps the tail visible", ended.showLeft and not ended.showRight and ended.scroll == 70)
check("the end of the row lists the clipped left tab", sameList(ended.left, { 1 }))

local header = JustLevelUI.TabOverflow({ 120, 144, 78 }, 3, 1000, 282, 20)
check("a full header pins the current guide and lists the left", header.showLeft and not header.showRight and #header.left >= 1)
check("the guide at the right edge is not on the right list", not hasIndex(header.right, 3))

check("reveal pulls a right-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 0, 180, 3) == 120)
check("reveal pulls a left-hand tab into view", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 150, 150, 1) == 0)
check("reveal leaves a visible tab in place", JustLevelUI.ScrollToReveal({ 100, 100, 100 }, 0, 20, 250, 2) == 20)

do
    local original = { "a", "b", "c" }
    local moved = JustLevelUI.MoveTab(original, 1, 3)
    check("moving a tab returns the new order", sameList(moved, { "b", "c", "a" }))
    check("moving a tab leaves the old list alone", sameList(original, { "a", "b", "c" }))
end
check("moving a tab to the front shifts the rest", sameList(JustLevelUI.MoveTab({ "a", "b", "c", "d" }, 4, 1), { "d", "a", "b", "c" }))
check("moving a tab to the end shifts the rest", sameList(JustLevelUI.MoveTab({ "a", "b", "c", "d" }, 2, 4), { "a", "c", "d", "b" }))
check("the same slot keeps the tab list", sameList(JustLevelUI.MoveTab({ "a", "b" }, 1, 1), { "a", "b" }))
check("a bad slot keeps the tab list", sameList(JustLevelUI.MoveTab({ "a", "b" }, 1, 5), { "a", "b" }))
check("a missing tab list is empty", sameList(JustLevelUI.MoveTab(nil, 1, 2), {}))
check("one tab has nothing to reorder", sameList(JustLevelUI.MoveTab({ "a" }, 1, 1), { "a" }))

check("the pointer stays on the grabbed tab before the next center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 149, 1) == 1)
check("the pointer takes the next tab at its center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 1) == 2)
check("the pointer takes the last tab at its center", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 250, 1) == 3)
check("a tab dropped on itself stays", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 2) == 2)
check("passing the previous center moves the tab left", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 50, 3) == 1)
check("just short of the next center stays put", JustLevelUI.TabDropIndex({ 100, 100 }, 4, 153, 1) == 1)
check("the next center includes the gap", JustLevelUI.TabDropIndex({ 100, 100 }, 4, 154, 1) == 2)
check("a landed tab does not jump back", JustLevelUI.TabDropIndex({ 100, 100, 100 }, 0, 150, 2) == 2)
check("no tabs has one drop slot", JustLevelUI.TabDropIndex({}, 3, 10, 1) == 1)
check("a missing width list has one drop slot", JustLevelUI.TabDropIndex(nil, 0, 0, 1) == 1)
check("a missing drag index uses the first tab", JustLevelUI.TabDropIndex({ 40, 40 }, 0, 0, nil) == 1)
check("a drag index past the end uses the last tab", JustLevelUI.TabDropIndex({ 100, 100 }, 0, 1000, 50) == 2)

do
    local widthOf = { a = 80, b = 140, c = 60 }
    local function place(cursor)
        local order = { "a", "b", "c" }
        local steps = 0
        while steps < 6 do
            local widths = {}
            local from
            for i = 1, #order do
                widths[i] = widthOf[order[i]]
                if order[i] == "b" then
                    from = i
                end
            end
            local to = JustLevelUI.TabDropIndex(widths, 4, cursor, from)
            if to == from then
                return order, steps
            end
            order = JustLevelUI.MoveTab(order, from, to)
            steps = steps + 1
        end
        return order, steps
    end
    local right, rightSteps = place(258)
    check("dragging past the next center lands and stays", sameList(right, { "a", "c", "b" }) and rightSteps == 1)
    local left, leftSteps = place(10)
    check("dragging past the previous center moves that tab first", sameList(left, { "b", "a", "c" }) and leftSteps == 1)
    local mid, midSteps = place(100)
    check("between centers the dragged tab does not move", sameList(mid, { "a", "b", "c" }) and midSteps == 0)
end

check("a drag in the middle of the tabs does not scroll", JustLevelUI.TabDragScroll(40, 200, 100, 220, 24, 200, 0.5) == 40)
check("a drag on the left edge scrolls backward", JustLevelUI.TabDragScroll(80, 200, 10, 220, 24, 200, 0.25) == 30)
check("a drag on the right edge scrolls forward", JustLevelUI.TabDragScroll(40, 200, 210, 220, 24, 200, 0.25) == 90)
check("a left drag stops at the first tab", JustLevelUI.TabDragScroll(10, 200, 0, 220, 24, 200, 1) == 0)
check("a right drag stops at the last tab", JustLevelUI.TabDragScroll(180, 200, 210, 220, 24, 100, 1) == 200)
check("no overflow means the drag does not scroll", JustLevelUI.TabDragScroll(0, 0, 0, 220, 24, 200, 1) == 0)
check("a missing drag scroll stays put", JustLevelUI.TabDragScroll(nil, nil, nil, nil, nil, nil, nil) == 0)

check("options open through the secure client call", JustLevelUI.OptionsOpenPlan({
    securecall = true,
    clientOpen = true,
    legacyOpen = true,
}) == "secure")
check("options wait until combat ends", JustLevelUI.OptionsOpenPlan({
    inCombat = true,
    securecall = true,
    clientOpen = true,
}) == "defer")
check("options stay closed when only the old window opener exists", JustLevelUI.OptionsOpenPlan({
    legacyOpen = true,
}) == nil)
check("options have no opener when the client offers none", JustLevelUI.OptionsOpenPlan({}) == nil)
check("a missing options plan stays closed", JustLevelUI.OptionsOpenPlan(nil) == nil)

do
    local previous = securecallfunction
    local seen
    securecallfunction = function(fn, a, b)
        seen = { fn = fn, a = a, b = b }
        return fn(a, b)
    end
    local ran
    local ok = JustLevelUI.SecureCall(function(x, y)
        ran = x + y
        return ran
    end, 2, 3)
    check("SecureCall prefers securecallfunction", ok == true and ran == 5 and seen and seen.a == 2 and seen.b == 3)
    securecallfunction = nil
    ran = nil
    ok = JustLevelUI.SecureCall(function(x)
        ran = x
        return true
    end, 9)
    check("SecureCall falls back to pcall when securecall is missing", ok == true and ran == 9)
    check("SecureCall refuses a missing function", JustLevelUI.SecureCall(nil) == false)
    securecallfunction = previous
end

do
    local left, bottom, width, height = JustLevelUI.TargetDragRect(100, 80, 10, 20, 240, 60, 1920, 1080)
    check("a drag keeps the grab point under the cursor", left == 90 and bottom == 60 and width == 240 and height == 60)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(0, 0, 30, 40, 240, 60, 1920, 1080)
    check("a drag stays on the left and bottom edges", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(5000, 5000, 0, 0, 240, 60, 800, 600)
    check("a drag stays on the right and top edges", left == 560 and bottom == 540)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(100, 100, 0, 0, 2000, 2000, 800, 600)
    check("a drag bigger than the screen pins to the origin", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(nil, nil, nil, nil, 10, 10, 100, 100)
    check("a missing cursor starts the drag at the origin", left == 0 and bottom == 0)
end
do
    local left, bottom = JustLevelUI.TargetDragRect(40, 25, 10, 5, 20, 10)
    check("a drag with no screen stays on the grab", left == 30 and bottom == 20)
end
check("combat drag draws the outline", JustLevelUI.TargetDragAction("start", true) == "outline")
check("combat drag keeps the outline moving", JustLevelUI.TargetDragAction("move", true) == "outline")
check("a combat drop waits for the window", JustLevelUI.TargetDragAction("stop", true) == "defer")
check("the window stays put until combat ends", JustLevelUI.TargetDragAction("apply", true) == "wait")
check("a quiet drag moves the window", JustLevelUI.TargetDragAction("start", false) == "frame")
check("a quiet drag keeps moving the window", JustLevelUI.TargetDragAction("move", false) == "frame")
check("a quiet drop places the window", JustLevelUI.TargetDragAction("stop", false) == "place")
check("combat ending places the window", JustLevelUI.TargetDragAction("apply", false) == "place")
check("an unknown drag phase waits", JustLevelUI.TargetDragAction("nope", false) == "wait")
check("a missing drag phase waits", JustLevelUI.TargetDragAction(nil, true) == "wait")
check("a grip mouse-down starts sizing", JustLevelUI.ResizeGripAction("down", false, false, false, true) == "start")
check("a grip click that never started sizing cancels", JustLevelUI.ResizeGripAction("up", true, false, false, true) == "cancel")
check("a grip drag starts sizing when mouse-down did not", JustLevelUI.ResizeGripAction("drag", true, false, false, true) == "start")
check("a grip drag after sizing started is ignored", JustLevelUI.ResizeGripAction("drag", true, true, false, true) == "ignore")
check("an unclaimed grip drag is ignored", JustLevelUI.ResizeGripAction("drag", false, false, false, true) == "ignore")
check("a grip drag release finishes", JustLevelUI.ResizeGripAction("up", true, true, false, true) == "finish")
check("a combat grip drag release holds", JustLevelUI.ResizeGripAction("up", true, true, true, true) == "hold")
check("a combat grip click cancels", JustLevelUI.ResizeGripAction("up", true, false, true, true) == "cancel")
check("an unknown grip phase is ignored", JustLevelUI.ResizeGripAction("nope", true, true, false, true) == "ignore")
check("the shared grip starts sizing on mouse-down", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local attachAt = ui:find("local function attachResizeGrip(frame, onDown, onUp, holdInCombat)", 1, true)
    local downAt = ui:find('grip:SetScript("OnMouseDown"', attachAt or 1, true)
    local beginAt = ui:find("beginSize()", downAt or 1, true)
    local dragAt = ui:find('grip:SetScript("OnDragStart"', attachAt or 1, true)
    return attachAt and downAt and beginAt and dragAt
        and downAt < beginAt
        and beginAt < dragAt
        and ui:find("attachResizeGrip(pane, function()", 1, true) ~= nil
        and ui:find("attachResizeGrip(picker, function()", 1, true) ~= nil
        and ui:find("attachResizeGrip(targetPane, function()", 1, true) ~= nil
end)())

check("a matching scale keeps the resize pin", JustLevelUI.ResizeScreenOffset(120, 1, 1) == 120)
check("a pane scale converts the resize pin onto UIParent", JustLevelUI.ResizeScreenOffset(100, 0.8, 1) == 80)
check("a missing resize pin coord stays empty", JustLevelUI.ResizeScreenOffset(nil, 1, 1) == nil)
check("a zero parent scale does not divide the resize pin", JustLevelUI.ResizeScreenOffset(50, 1, 0) == 50)
check("a missing frame cannot pin the resize corner", JustLevelUI.PinResizeTopLeft(nil) == false)
do
    local pinned
    local frame = {
        GetLeft = function()
            return 40
        end,
        GetTop = function()
            return 300
        end,
        GetEffectiveScale = function()
            return 1
        end,
        ClearAllPoints = function()
            pinned = {}
        end,
        SetPoint = function(_, point, _, relativePoint, x, y)
            pinned = { point = point, relativePoint = relativePoint, x = x, y = y }
        end,
    }
    check("a resize pins the top-left where the pane already sits",
        JustLevelUI.PinResizeTopLeft(frame) == true
        and pinned and pinned.point == "TOPLEFT" and pinned.relativePoint == "BOTTOMLEFT"
        and pinned.x == 40 and pinned.y == 300)
end
check("the quest pane pins its top-left before and after a corner resize", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local gripAt = ui:find("attachResizeGrip(pane, function()", 1, true)
    local startAt = ui:find('pane:StartSizing("BOTTOMRIGHT")', gripAt or 1, true)
    local pinBefore = ui:find("JustLevelUI.PinResizeTopLeft(pane)", gripAt or 1, true)
    local finishAt = ui:find("JustLevelUI.PinResizeTopLeft(pane)", (startAt or 1) + 1, true)
    local applyAt = ui:find("function JustLevelUI.ApplyPaneDrag()", 1, true)
    local applyPin = ui:find("JustLevelUI.PinResizeTopLeft(pane)", applyAt or 1, true)
    return gripAt and startAt and pinBefore and finishAt and applyAt and applyPin
        and pinBefore < startAt
        and finishAt > startAt
        and applyPin > applyAt
        and ui:find('picker:StartSizing("BOTTOMRIGHT")', 1, true) ~= nil
        and ui:find("JustLevelUI.PinResizeTopLeft(picker)", 1, true) == nil
        and ui:find('targetPane:StartSizing("BOTTOMRIGHT")', 1, true) ~= nil
        and ui:find("JustLevelUI.PinResizeTopLeft(targetPane)", 1, true) == nil
end)())
check("the default quest pane stays top-anchored until a resize pins it", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find('frame:SetPoint("TOP", UIParent, "TOP", 0, -80)', 1, true) ~= nil
end)())

check("a grip resize stays on the cheap path", JustLevelUI.PaneSizeChangedAction(true, false) == "cheap")
check("a grip resize stays cheap even when a flush is pending", JustLevelUI.PaneSizeChangedAction(true, true) == "cheap")
check("a pending pane size flush is skipped", JustLevelUI.PaneSizeChangedAction(false, true) == "skip")
check("a settled pane size change schedules a full flush", JustLevelUI.PaneSizeChangedAction(false, false) == "schedule")
check("a plain unit name matches", JustLevelUI.UnitNameMatches("Thatog", "Thatog") == true)
check("a different unit name does not match", JustLevelUI.UnitNameMatches("Thatog", "Young Wolf") == false)
check("a missing unit name does not match", JustLevelUI.UnitNameMatches(nil, "Thatog") == false)
check("an empty want does not match", JustLevelUI.UnitNameMatches("Thatog", "") == false)
check("a plain readable name is kept", JustLevelUI.ReadableUnitName("Thatog") == "Thatog")
check("a missing readable name is nil", JustLevelUI.ReadableUnitName(nil) == nil)
do
    local previous = canaccessvalue
    canaccessvalue = function()
        return false
    end
    check("a secret unit name does not match", JustLevelUI.UnitNameMatches("Thatog", "Thatog") == false)
    check("a secret readable name is nil", JustLevelUI.ReadableUnitName("Thatog") == nil)
    canaccessvalue = function()
        error("unreadable")
    end
    check("a failing access check does not match", JustLevelUI.UnitNameMatches("Thatog", "Thatog") == false)
    canaccessvalue = function()
        return true
    end
    check("a readable unit name still matches", JustLevelUI.UnitNameMatches("Thatog", "Thatog") == true)
    check("a readable unit name is kept", JustLevelUI.ReadableUnitName("Thatog") == "Thatog")
    canaccessvalue = previous
    check("a plain name matches when the client has no secret check", JustLevelUI.UnitNameMatches("Thatog", "Thatog") == true)
end
check("a kill row already at height stays put in combat", JustLevelUI.TargetHeightAction(32, 32, true) == "keep")
check("a talk row already at height stays put in combat", JustLevelUI.TargetHeightAction(36, 36, true) == "keep")
check("a fractional matching height stays put in combat", JustLevelUI.TargetHeightAction(32.2, 32, true) == "keep")
check("a combat height change waits", JustLevelUI.TargetHeightAction(36, 32, true) == "defer")
check("a missing height waits in combat", JustLevelUI.TargetHeightAction(nil, 32, true) == "defer")
check("a quiet height change resizes", JustLevelUI.TargetHeightAction(36, 32, false) == "resize")
check("a quiet matching height stays put", JustLevelUI.TargetHeightAction(32, 32, false) == "keep")
check("a missing height resizes out of combat", JustLevelUI.TargetHeightAction(nil, 36, false) == "resize")
check("a missing wanted height stays put", JustLevelUI.TargetHeightAction(32, nil, true) == "keep")
check("a quest item already on the log stays put in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "keep")
check("a fractional quest item anchor stays put in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8.2, y = -49.8,
}, true) == "keep")
check("a quest item already on the log stays put out of combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, false) == "keep")
check("an unanchored quest item waits in combat", JustLevelUI.ItemButtonAnchorAction(nil, true) == "defer")
check("a quest item on the wrong parent waits in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = false, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "defer")
check("a quest item with an extra point waits in combat", JustLevelUI.ItemButtonAnchorAction({
    count = 2, sameParent = true, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, true) == "defer")
check("an unanchored quest item is placed out of combat", JustLevelUI.ItemButtonAnchorAction(nil, false) == "place")
check("a quest item on the wrong parent is placed out of combat", JustLevelUI.ItemButtonAnchorAction({
    count = 1, sameParent = false, point = "TOPLEFT", relativePoint = "TOPRIGHT", x = 8, y = -50,
}, false) == "place")
check("the quest log drag is idle at load", JustLevelUI.PaneDragPending() == false)
check("the target drag is idle at load", JustLevelUI.TargetDragPending() == false)

do
    local anchor = -(22 + 4 + 36 + 4 + 36 + 4 + 36 + 4)
    local content = JustLevelUI.TargetContentHeight(anchor)
    local rowsBottom = 22 + 4 + 36 + 4 + 36 + 4 + 36
    check("three targets leave the corner grip clear of the last row", content - rowsBottom >= 18 and content == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(nil, nil, 164, 1920, 1080)
    check("a target window starts at the list size", w == 240 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(0, 0, 164, 1920, 1080)
    check("a cleared target size uses the list size", w == 240 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(180, nil, 164, 1920, 1080)
    check("a saved target width is kept and the list sets the height", w == 180 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(100, 40, 164, 1920, 1080)
    check("a target window stays wide enough and tall enough for the list", w == 160 and h == 164)
end
do
    local w, h = JustLevelUI.TargetPaneSize(420, 260, 164, 1920, 1080)
    check("a taller target window keeps the extra room", w == 420 and h == 260)
end
do
    local w, h = JustLevelUI.TargetPaneSize(4000, 4000, 164, 800, 600)
    check("a target window stays on the screen", w == 800 and h == 600)
end
check("a target window hugging the list forgets the height", JustLevelUI.TargetSavedHeight(164, 164) == nil)
check("a slightly off hug still follows the list", JustLevelUI.TargetSavedHeight(165, 164) == nil)
check("extra target height is remembered", JustLevelUI.TargetSavedHeight(260, 164) == 260)
check("a missing target height follows the list", JustLevelUI.TargetSavedHeight(nil, 164) == nil)

check("a wired enabled target row can target", JustLevelUI.TargetRowCanTarget({
    shown = true, enabled = true, type = "macro",
}) == true)
check("a disabled target row cannot target", JustLevelUI.TargetRowCanTarget({
    shown = true, enabled = false, type = "macro",
}) == false)
do
    local satyr = JustLevelUI.TargetPaneLabels({
        "Xavian Rogue", "Xavian Betrayer", "Felmusk Satyr", "Felmusk Rogue",
    })
    check("Satyr Horns shortens shared satyr prefixes",
        sameList(satyr, { "X. Rogue", "X. Betrayer", "F. Satyr", "F. Rogue" }))
    local mixed = JustLevelUI.TargetPaneLabels({
        "Xavian Rogue", "Xavian Betrayer", "Bleakheart Satyr", "Prince Raze",
    })
    check("a unique prefix stays full beside a shared prefix",
        sameList(mixed, { "X. Rogue", "X. Betrayer", "Bleakheart Satyr", "Prince Raze" }))
    check("one two-word name is not shortened",
        sameList(JustLevelUI.TargetPaneLabels({ "Young Boar" }), { "Young Boar" }))
    check("a unique prefix stays full",
        sameList(JustLevelUI.TargetPaneLabels({ "Xavian Rogue", "Deputy Rainer" }), { "Xavian Rogue", "Deputy Rainer" }))
    check("Vile Fin names shorten both shared leading words",
        sameList(JustLevelUI.TargetPaneLabels({
            "Vile Fin Shredder", "Vile Fin Tidehunter", "Vile Fin Oracle",
            "Vile Fin Lakestalker", "Vile Fin Shorecreeper", "Vile Fin Tidecaller",
        }), {
            "V. F. Shredder", "V. F. Tidehunter", "V. F. Oracle",
            "V. F. Lakestalker", "V. F. Shorecreeper", "V. F. Tidecaller",
        }))
    check("a shortened row still names the real creature",
        JustLevelUI.TargetPaneRowName({
            rowName = "Xavian Rogue",
            nameText = { GetText = function() return "X. Rogue" end },
        }) == "Xavian Rogue")
    check("a shortened NPC row still types the real name",
        JustLevelUI.TargetChatName({
            rowName = "Felmusk Satyr",
            nameText = { GetText = function() return "F. Satyr" end },
        }) == "Felmusk Satyr")
end
check("an unwired target row cannot target", JustLevelUI.TargetRowCanTarget({
    shown = true, enabled = true, type = nil,
}) == false)
check("a hidden target row cannot target", JustLevelUI.TargetRowCanTarget({
    shown = false, enabled = true, type = "macro",
}) == false)
check("target near yards is 132", JustLevelUI.TARGET_NEAR_YARDS == 132)
check("132 yards is near enough for targets", JustLevelUI.TargetNearEnough({
    yards = 132, limit = 132,
}) == true)
check("133 yards is too far for targets", JustLevelUI.TargetNearEnough({
    yards = 133, limit = 132,
}) == false)
check("a nameplate among the mobs counts as near", JustLevelUI.TargetNearEnough({
    nameplateSeen = true, yards = 400,
}) == true)
check("missing yards are not near", JustLevelUI.TargetNearEnough({}) == false)
check("a usable nearby targets window shows", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = true, questPaneShown = true, nearTarget = true,
}) == true)
check("a usable far targets window hides", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = true, questPaneShown = true, nearTarget = false,
}) == false)
check("yards alone can show a targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = true, questPaneShown = true, yards = 40,
}) == true)
check("far yards alone hide a targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = true, questPaneShown = true, yards = 400,
}) == false)
check("no usable row hides the targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = false, dbEnabled = true, questPaneShown = true, nearTarget = true,
}) == false)
check("Items alone can show a targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = false, hasItemRows = true, dbEnabled = true, questPaneShown = true, nearTarget = true,
}) == true)
check("Items alone still hide when far", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = false, hasItemRows = true, dbEnabled = true, questPaneShown = true, nearTarget = false,
}) == false)
check("empty Items with no usable row still hides", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = false, hasItemRows = false, dbEnabled = true, questPaneShown = true, nearTarget = true,
}) == false)
check("a closed quest log hides the targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = true, questPaneShown = false, nearTarget = true,
}) == false)
check("disabled addon hides the targets window", JustLevelUI.TargetPaneShouldShow({
    hasUsableRow = true, dbEnabled = false, questPaneShown = true, nearTarget = true,
}) == false)
do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("layout hides a targets window with no usable row",
        ui:find("JustLevelUI.TargetPaneShouldShow({", 1, true) ~= nil
        and ui:find("targetButtonCanTarget(button)", 1, true) ~= nil
        and ui:find("nearTarget = targetsNearPlayer()", 1, true) ~= nil
        and ui:find("hasItemRows = anyItem", 1, true) ~= nil
        and ui:find("TARGET_NEAR_YARDS = 132", 1, true) ~= nil
        and ui:find("limitedMouseUpAllowed()", 1, true) == nil
        and ui:find("TargetClickAllowed", 1, true) == nil
        and ui:find("mouseUpAllowed", 1, true) == nil)
    check("kill refresh re-layouts when the board is unchanged",
        ui:find("layoutTargets()", 1, true) ~= nil
        and ui:find("TARGET_NEAR_YARDS; re-layout so the pane can show or hide.", 1, true) ~= nil)
    check("the targets pane rebuilds from the Quest Pane progress",
        ui:find("JustLevel.RefreshCampProgress(shown)", 1, true) ~= nil
        and ui:find("Same live progress the Quest Pane just painted", 1, true) ~= nil)
    check("targets pane builds an Items section under creature rows",
        ui:find('itemsTitle:SetText("Items")', 1, true) ~= nil
        and ui:find("JustLevelData.TargetPaneItems", 1, true) ~= nil
        and ui:find("JustLevelData.TargetPaneItemSteps", 1, true) ~= nil
        and ui:find("syncTargetItems", 1, true) ~= nil
        and ui:find("hideTargetItemRows", 1, true) ~= nil
        and ui:find("ITEM_ROWS = 6", 1, true) ~= nil)
    check("Items rows use the quest item the same way as the item button",
        ui:find('CreateFrame("Button", "JustLevelTargetItem" .. i, targetPane, "SecureActionButtonTemplate,BackdropTemplate")', 1, true) ~= nil
        and ui:find("card.armTargetItem(row, useName)", 1, true) ~= nil
        and ui:find('row:SetAttribute("type", "item")', 1, true) ~= nil
        and ui:find('row:SetAttribute("item", name)', 1, true) ~= nil
        and ui:find('itemButton:SetAttribute("type", "item")', 1, true) ~= nil
        and ui:find('itemButton:SetAttribute("item", step.item.name)', 1, true) ~= nil
        and ui:find("JustLevelItemButton", 1, true) ~= nil)
    check("empty Items list hides the Items header",
        ui:find("hideTargetItemRows()", 1, true) ~= nil
        and ui:find("itemsTitle:Hide()", 1, true) ~= nil)
    check("a kill row without a macro stays hidden",
        ui:find("local macro = name and JustLevelFilter.HostileTargetMacro(name) or nil", 1, true) ~= nil
        and ui:find("if name and macro then", 1, true) ~= nil)
    check("the targets pane shortens shared prefixes on the label only",
        ui:find("JustLevelUI.TargetPaneLabels(visible)", 1, true) ~= nil
        and ui:find("button.nameText:SetText(labels[labelIndex] or name)", 1, true) ~= nil
        and ui:find("button.nameText:SetText(labels[labelIndex] or target.name)", 1, true) ~= nil
        and ui:find("JustLevelFilter.HostileTargetMacro(name)", 1, true) ~= nil
        and ui:find("button.rowName = name", 1, true) ~= nil
        and ui:find("button.rowName = target.name", 1, true) ~= nil
        and ui:find("JustLevelUI.TargetPaneRowName(button)", 1, true) ~= nil)
    check("kill presses mark a hostile with a skull",
        ui:find("JustLevelFilter.HostileTargetMacro(name, livingName(name) or nil)", 1, true) ~= nil
        and ui:find("JustLevelFilter.HostileTargetMacro(self.killName)", 1, true) ~= nil)
    check("friendly npc rows keep the star mark",
        ui:find("JustLevelFilter.NpcTargetMacro(target.name)", 1, true) ~= nil)
    check("mob-camp rows outside the area use the skull mark",
        ui:find("JustLevelFilter.HostileTargetMacro(target.name)", 1, true) ~= nil
        and ui:find("JustLevelFilter.IsMobCamp(step.kind)", 1, true) ~= nil)
    check("camp kill rows keep their Questie npc id",
        ui:find("button.npcId = board.npcIdByName and board.npcIdByName[name]", 1, true) ~= nil)
    check("kill rows prefer SetCreature over flat SetPortraitTexture",
        ui:find("if card.showCreature(button, npc, unit, display) then", 1, true) ~= nil
        and ui:find("Prefer the animated PlayerModel for every row:", 1, true) ~= nil
        and ui:find("SetUnit for a live nameplate/target", 1, true) ~= nil
        and ui:find('button.mode ~= "kill" and card.showCreature', 1, true) == nil)
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    check("camp boards fill missing npc ids from Questie names",
        main:find("JustLevelData.NpcIdByName", 1, true) ~= nil
        and main:find("mergedBoard.npcIdByName[name] = npcId", 1, true) ~= nil)
end

check("an item cooldown is shown", JustLevelUI.ItemCooldownAction(10, 30, true) == "show")
check("an item cooldown enable of 1 is shown", JustLevelUI.ItemCooldownAction(10, 30, 1) == "show")
check("spell cooldown info on cooldown is shown", JustLevelUI.ItemCooldownAction({
    startTime = 50, duration = 30, isEnabled = true, isActive = true,
}) == "show")
check("a quiet item does not start a cooldown", JustLevelUI.ItemCooldownAction(0, 0, true) == "clear")
check("a missing item cooldown does not start", JustLevelUI.ItemCooldownAction(nil, nil, nil) == "clear")
check("a zero duration does not start a cooldown", JustLevelUI.ItemCooldownAction(10, 0, 1) == "clear")
check("a zero start does not start a cooldown", JustLevelUI.ItemCooldownAction(0, 30, 1) == "clear")
check("a held item cooldown does not start", JustLevelUI.ItemCooldownAction(5, 30, false) == "clear")
check("a held item cooldown number does not start", JustLevelUI.ItemCooldownAction(5, 30, 0) == "clear")
check("an inactive spell cooldown does not start", JustLevelUI.ItemCooldownAction({
    startTime = 50, duration = 30, isEnabled = true, isActive = false,
}) == "clear")

do
    local started, cleared = 0, 0
    local cooldown = {
        SetCooldown = function()
            started = started + 1
        end,
        Clear = function()
            cleared = cleared + 1
        end,
    }
    check("a live item cooldown starts the sweep", JustLevelUI.ApplyItemCooldown(cooldown, 20, 8, 1) == "show" and started == 1 and cleared == 0)
    check("no item cooldown clears and does not start one", JustLevelUI.ApplyItemCooldown(cooldown, 0, 0, 1) == "clear" and started == 1 and cleared == 1)
    check("a missing cooldown clears and does not start one", JustLevelUI.ApplyItemCooldown(cooldown, nil, nil, nil) == "clear" and started == 1 and cleared == 2)
end

do
    local setCalls, clearCalls = 0, 0
    function CooldownFrame_Set()
        setCalls = setCalls + 1
    end
    function CooldownFrame_Clear()
        clearCalls = clearCalls + 1
    end
    check("CooldownFrame shows a real item cooldown", JustLevelUI.ApplyItemCooldown({}, 10, 30, true) == "show" and setCalls == 1 and clearCalls == 0)
    check("CooldownFrame stays clear when the item has no cooldown", JustLevelUI.ApplyItemCooldown({}, 0, 0, true) == "clear" and setCalls == 1 and clearCalls == 1)
    CooldownFrame_Set = nil
    CooldownFrame_Clear = nil
end

do
    local savedItem, savedGet = C_Item, GetItemCooldown
    C_Item = {
        GetItemCooldown = function(id)
            if id == 286176 then
                return 100, 30, true
            end
            return 0, 0, true
        end,
    }
    GetItemCooldown = nil
    local start, duration, enable = JustLevelUI.ReadItemCooldown(286176)
    check("the button reads the item cooldown API", start == 100 and duration == 30 and enable == true)
    start, duration, enable = JustLevelUI.ReadItemCooldown(1)
    check("a quiet item reads as no cooldown", start == 0 and duration == 0 and enable == true)
    check("a missing item id reads as no cooldown", JustLevelUI.ReadItemCooldown(nil) == nil)
    C_Item = nil
    GetItemCooldown = function(id)
        if id == "Executor's Motivator" then
            return 40, 15, 1
        end
        return 0, 0, 1
    end
    start, duration, enable = JustLevelUI.ReadItemCooldown("Executor's Motivator")
    check("the legacy item cooldown API still feeds the button", start == 40 and duration == 15 and enable == 1)
    C_Item = savedItem
    GetItemCooldown = savedGet
end

do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the quest item button has a cooldown frame", ui:find('CreateFrame("Cooldown", "JustLevelItemButtonCooldown"', 1, true) ~= nil)
    check("the quest item cooldown watches item cooldown events", ui:find('"BAG_UPDATE_COOLDOWN"', 1, true) ~= nil)
    check("the quest menu paints a mark on the pane", ui:find('CreateFrame("Frame", name, pane, "BackdropTemplate")', 1, true) ~= nil
        and ui:find('"JustLevelQuestMenuMark"', 1, true) ~= nil)
    check("the quest menu paints a right mark on the pane", ui:find('"JustLevelQuestMenuMarkRight"', 1, true) ~= nil)
    check("the quest menu mark points at the clicked card", ui:find('left:SetPoint("RIGHT", anchor, "LEFT", -1, 0)', 1, true) ~= nil)
    check("the quest menu right mark points at the clicked card", ui:find('right:SetPoint("LEFT", anchor, "RIGHT", 1, 0)', 1, true) ~= nil)
    check("closing the quest menu hides its mark", ui:find("card.hideMenuMark()", 1, true) ~= nil)
    check("opening the quest menu shows its mark", ui:find("card.showMenuMark(anchor)", 1, true) ~= nil)
    check("closing the quest menu clears the right mark", ui:find("card.menuMarkRight", 1, true) ~= nil
        and ui:find("mark = card.menuMarkRight", 1, true) ~= nil)
    check("the quest menu catcher hears right-click as well as left-click",
        ui:find('questCatcher:RegisterForClicks("LeftButtonUp", "RightButtonUp")', 1, true) ~= nil)
    check("a right-click on the quest menu catcher retargets the card under the cursor",
        ui:find("function card.catchQuestMenuClick(button)", 1, true) ~= nil
        and ui:find("function card.questUnderMouse()", 1, true) ~= nil
        and ui:find("card.catchQuestMenuClick(button)", 1, true) ~= nil
        and ui:find("local step, row = card.questUnderMouse()", 1, true) ~= nil
        and ui:find("openQuestMenu(step, row)", 1, true) ~= nil)
    check("left-click opens the quest log on a held quest", ui:find("card.openQuestInLog(step.questId)", 1, true) ~= nil)
    check("shift-click links a quest only while chat is open",
        ui:find("JustLevelUI.ShiftChatInsert(JustLevelUI.QuestChatLink(step.questId, step.title, step.questLevel))", 1, true) ~= nil
        and ui:find("function JustLevelUI.ChatEditBox()", 1, true) ~= nil
        and ui:find("box:Insert(text)", 1, true) ~= nil)
    check("shift-click links a Targets item",
        ui:find("JustLevelUI.ShiftChatInsert(JustLevelUI.ItemChatLink(self.itemId, self.itemName", 1, true) ~= nil)
    check("shift-click types a Targets mob or NPC name",
        ui:find("JustLevelUI.TargetChatName(self)", 1, true) ~= nil
        and ui:find("self.justLevelChatHold = true", 1, true) ~= nil)
end

do
    local inserted = {}
    local savedShift, savedGet, savedInsert, savedUtil = IsShiftKeyDown, ChatEdit_GetActiveWindow, ChatEdit_InsertLink, ChatFrameUtil
    local savedQuest, savedItem, savedCItem = GetQuestLink, GetItemInfo, C_Item
    IsShiftKeyDown = function()
        return true
    end
    ChatEdit_GetActiveWindow = function()
        return { Insert = function(_, text) inserted[#inserted + 1] = text end }
    end
    local helperCalls = 0
    ChatEdit_InsertLink = function()
        helperCalls = helperCalls + 1
        return true
    end
    ChatFrameUtil = nil
    GetQuestLink = function(questId)
        if questId == 42 then
            return "|Hquest:42|h[Boars]|h"
        end
    end
    C_Item = {
        GetItemInfo = function(id)
            if id == 769 then
                return "Chunk of Boar Meat", "|Hitem:769|h[Chunk of Boar Meat]|h"
            end
        end,
    }
    GetItemInfo = nil
    check("an open chat box takes a shift-click quest link",
        JustLevelUI.ShiftChatInsert(JustLevelUI.QuestChatLink(42, "Boars", 5))
        and inserted[1] == "|Hquest:42|h[Boars]|h")
    GetQuestLink = function()
        return nil
    end
    check("an unheld quest builds a link from the quest id",
        JustLevelUI.QuestChatLink(91858, "Diplomatic Incident", 22)
        == "|cff40c040|Hquest:91858:22|h[Diplomatic Incident]|h|r")
    check("an unheld elite quest uses the absolute card level",
        JustLevelUI.QuestChatLink(91858, "Diplomatic Incident", -22)
        == "|cff40c040|Hquest:91858:22|h[Diplomatic Incident]|h|r")
    check("an unheld quest without a card level links at 0",
        JustLevelUI.QuestChatLink(91858, "Diplomatic Incident")
        == "|cff40c040|Hquest:91858:0|h[Diplomatic Incident]|h|r")
    check("an open chat box takes a shift-click link for an unheld quest",
        JustLevelUI.ShiftChatInsert(JustLevelUI.QuestChatLink(91858, "Diplomatic Incident", 22))
        and inserted[2] == "|cff40c040|Hquest:91858:22|h[Diplomatic Incident]|h|r")
    GetQuestLink = function(questId)
        if questId == 42 then
            return "|Hquest:42|h[Boars]|h"
        end
    end
    check("a held quest keeps the GetQuestLink result",
        JustLevelUI.QuestChatLink(42, "Wrong Name", 99) == "|Hquest:42|h[Boars]|h")
    check("an open chat box takes a shift-click item link",
        JustLevelUI.ShiftChatInsert(JustLevelUI.ItemChatLink(769, "Chunk of Boar Meat"))
        and inserted[3] == "|Hitem:769|h[Chunk of Boar Meat]|h")
    check("an open chat box takes a shift-click mob name",
        JustLevelUI.ShiftChatInsert(JustLevelUI.TargetChatName({
            mode = "kill",
            killName = "Young Boar",
        }))
        and inserted[4] == "Young Boar")
    check("an NPC row types the painted name",
        JustLevelUI.TargetChatName({
            nameText = { GetText = function() return "Deputy Rainer" end },
        }) == "Deputy Rainer")
    ChatEdit_GetActiveWindow = function()
        return nil
    end
    check("a closed chat box does not insert a shift-click link",
        JustLevelUI.ShiftChatInsert("|Hquest:42|h[Boars]|h") == false
        and JustLevelUI.ShiftChatInsert(JustLevelUI.QuestChatLink(91858, "Diplomatic Incident", 22)) == false
        and #inserted == 4)
    ChatEdit_GetActiveWindow = function()
        return { Insert = function(_, text) inserted[#inserted + 1] = text end }
    end
    IsShiftKeyDown = function()
        return false
    end
    check("a click without shift does not insert a chat link",
        JustLevelUI.ShiftChatInsert("|Hquest:42|h[Boars]|h") == false
        and #inserted == 4)
    ChatEdit_InsertLink = nil
    ChatFrameUtil = {
        GetActiveWindow = function()
            return { Insert = function(_, text) inserted[#inserted + 1] = text end }
        end,
        InsertLink = function()
            helperCalls = helperCalls + 1
            return true
        end,
    }
    ChatEdit_GetActiveWindow = nil
    IsShiftKeyDown = function()
        return true
    end
    check("Forever ChatFrameUtil inserts when ChatEdit_InsertLink is missing",
        JustLevelUI.ShiftChatInsert("Plain name")
        and inserted[5] == "Plain name")
    check("chat insert never calls Blizzard's InsertLink helper", helperCalls == 0)
    IsShiftKeyDown = savedShift
    ChatEdit_GetActiveWindow = savedGet
    ChatEdit_InsertLink = savedInsert
    ChatFrameUtil = savedUtil
    GetQuestLink = savedQuest
    GetItemInfo = savedItem
    C_Item = savedCItem
end

do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("quest rows are buttons so pane drag does not eat left-click",
        ui:find('CreateFrame("Button", nil, questContent or pane, "BackdropTemplate")', 1, true) ~= nil
        and ui:find('row:RegisterForClicks("LeftButtonUp", "RightButtonUp")', 1, true) ~= nil)
    check("left-click never opens Forever map quest details from addon code",
        ui:find("QuestMapFrame_OpenToQuestDetails", 1, true) == nil
        and ui:find("QuestMapFrame_ShowQuestDetails", 1, true) == nil
        and ui:find("QuestUtil.OpenQuestDetails", 1, true) == nil)
    check("left-click never force-loads Blizzard quest or map UI",
        ui:find('"Blizzard_WorldMap"', 1, true) == nil
        and ui:find('"Blizzard_UIPanels_Game"', 1, true) == nil)
    check("Forever opens the map through the client C opener",
        ui:find('return "securemap"', 1, true) ~= nil
        and ui:find("JustLevelUI.SecureCall(clientOpenMap)", 1, true) ~= nil
        and ui:find("JustLevelUI.SecureCall(clientOpenMap, mapId)", 1, true) ~= nil
        and ui:find("local mapId = JustLevelUI.QuestMapID(questId)", 1, true) ~= nil)
    check("left-click never opens the Forever quest popup from addon code",
        ui:find("QuestLogPopupDetailFrame", 1, true) == nil
        and ui:find("QuestInfo_Display", 1, true) == nil
        and ui:find("api.popupDetail", 1, true) == nil)
    check("left-click never drives the classic quest log",
        ui:find("ShowUIPanel", 1, true) == nil
        and ui:find("QuestLog_SetSelection", 1, true) == nil)
    check("SetSelectedQuest uses SecureCall",
        ui:find("JustLevelUI.SecureCall(C_QuestLog.SetSelectedQuest, questId)", 1, true) ~= nil)
    check("the quest log open plan skips Forever map details",
        ui:find("function JustLevelUI.OpenQuestLogPlan(api)", 1, true) ~= nil
        and ui:find("api.openToQuestDetails", 1, true) == nil)
    check("held-quest check uses IsOnQuest before log indexes",
        ui:find("function card.questIsHeld(questId)", 1, true) ~= nil
        and ui:find("C_QuestLog.IsOnQuest", 1, true) ~= nil)
    check("quest cards paint item icons beside reagent objectives",
        ui:find("function JustLevelUI.SyncObjectiveItemIcons(row, step)", 1, true) ~= nil
        and ui:find("JustLevelUI.SyncObjectiveItemIcons(row, step)", 1, true) ~= nil
        and ui:find("OBJECTIVE_ITEM_ICON", 1, true) ~= nil)
    check("objective item icons use the shared item tooltip hit",
        ui:find("row.objIcons[#row.objIcons + 1] = makeGuideIcon(row)", 1, true) ~= nil
        and ui:find('hit.tipKind = "item"', 1, true) ~= nil)
    check("reagent objective text is per-line and centered on its icon",
        ui:find("row.objTexts", 1, true) ~= nil
        and ui:find('fs:SetPoint("LEFT", hit, "RIGHT", gap, 0)', 1, true) ~= nil
        and ui:find("a single multi-line detail drifts on later rows", 1, true) ~= nil)
    check("quest card text paints instance names as guide links",
        ui:find("JustLevelUI.PaintGuideDetail(row.detail, detail)", 1, true) ~= nil
        and ui:find("JustLevelUI.LinkedGuideText(detail)", 1, true) ~= nil)
    check("clicking an instance link opens that guide instead of the quest log",
        ui:find('row:SetScript("OnHyperlinkClick"', 1, true) ~= nil
        and ui:find("JustLevelUI.ClickInstanceLink(link)", 1, true) ~= nil
        and ui:find("JustLevelUI.OpenInstanceGuide(token)", 1, true) ~= nil
        and ui:find("onGuide(id)", 1, true) ~= nil)
    check("clicking a fishing location navigates to that fish",
        ui:find("JustLevelUI.ClickAnglerSpot(link)", 1, true) ~= nil
        and ui:find("JustLevelProfessions.AnglerNavigateStep(index)", 1, true) ~= nil
        and ui:find("JustLevelUI.RowAnglerSpot(self)", 1, true) ~= nil)
    check("a Savage Coast link names that fish only", (function()
        local painted = JustLevelUI.LinkedGuideText("Savage Coast Blue Sailfin - Savage Coast in Stranglethorn Vale")
        local labelAt = painted:find("Savage Coast in Stranglethorn Vale", 1, true)
        return labelAt ~= nil and JustLevelUI.AnglerIndexAt(painted, labelAt) == 4
            and JustLevelUI.AnglerIndexAt(painted, 1) == nil
    end)())
end

check("Forever map details stay off even when the helper exists",
    JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        openToQuestDetails = true,
        showQuestDetails = true,
        openQuestDetails = true,
        classicIndex = 3,
        questLogFrame = true,
        questLogSetSelection = true,
        securecall = true,
        clientOpenMap = true,
    }) == "securemap")
check("classic quest log chrome alone only selects the quest",
    JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        classicIndex = 3,
        questLogFrame = true,
        questLogSetSelection = true,
    }) == "select")
check("combat only selects the quest",
    JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        combat = true,
        openToQuestDetails = true,
        classicIndex = 3,
        questLogFrame = true,
        questLogSetSelection = true,
        securecall = true,
        clientOpenMap = true,
    }) == "select")
check("Forever opens the map through the client when classic chrome is missing",
    JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        securecall = true,
        clientOpenMap = true,
    }) == "securemap")
check("the Forever quest popup yields to the client map opener",
    JustLevelUI.OpenQuestLogPlan({
        inLog = true,
        popupDetail = true,
        securecall = true,
        clientOpenMap = true,
    }) == "securemap"
    and JustLevelUI.OpenQuestLogPlan({ inLog = true, popupDetail = true }) == "select")
check("the client map opener gets the quest's zone", (function()
    local previous = GetQuestUiMapID
    local asked
    GetQuestUiMapID = function(id) asked = id; return 1436 end
    local zone = JustLevelUI.QuestMapID(77)
    GetQuestUiMapID = function() return 0 end
    local none = JustLevelUI.QuestMapID(77)
    GetQuestUiMapID = function() error("no map") end
    local failed = JustLevelUI.QuestMapID(77)
    GetQuestUiMapID = nil
    local missing = JustLevelUI.QuestMapID(77)
    GetQuestUiMapID = previous
    return asked == 77 and zone == 1436 and none == nil and failed == nil and missing == nil
end)())
check("abandon confirm text names the quest and destroyed items", (function()
    local plain, withItems = ABANDON_QUEST_CONFIRM, ABANDON_QUEST_CONFIRM_WITH_ITEMS
    ABANDON_QUEST_CONFIRM, ABANDON_QUEST_CONFIRM_WITH_ITEMS = "Abandon %s?", "Abandon %s and destroy %s?"
    local a = JustLevelUI.AbandonPromptText("The Hunt")
    local b = JustLevelUI.AbandonPromptText("The Relics", "Crate")
    ABANDON_QUEST_CONFIRM = "Abandon %d?"
    local c = JustLevelUI.AbandonPromptText("Fallback")
    ABANDON_QUEST_CONFIRM, ABANDON_QUEST_CONFIRM_WITH_ITEMS = plain, withItems
    return a == "Abandon The Hunt?" and b == "Abandon The Relics and destroy Crate?" and c == "Abandon Fallback?"
end)())
do
    local savedLog, savedFind = C_QuestLog, StaticPopup_FindVisible
    local selected, marked, dropped = 5, 99, nil
    local stuck = false
    C_QuestLog = {
        IsOnQuest = function(id) return id == 5 or id == 7 end,
        GetSelectedQuest = function() return selected end,
        SetSelectedQuest = function(id) selected = id end,
        SetAbandonQuest = function() if not stuck then marked = selected end end,
        GetAbandonQuest = function() return marked end,
        AbandonQuest = function() dropped = marked end,
    }
    StaticPopup_FindVisible = function() return nil end
    check("abandon confirm re-marks its own quest and keeps the selection",
        JustLevelUI.ConfirmAbandonQuest(7) and dropped == 7 and selected == 5)
    dropped, marked, stuck = nil, 99, true
    check("abandon confirm refuses when another quest stays marked",
        JustLevelUI.ConfirmAbandonQuest(7) == false and dropped == nil and selected == 5)
    stuck = false
    check("abandon confirm skips a quest no longer held", JustLevelUI.ConfirmAbandonQuest(8) == false and dropped == nil)
    StaticPopup_FindVisible = function(which) return which == "ABANDON_QUEST_WITH_ITEMS" and {} or nil end
    check("abandon confirm leaves Blizzard's open abandon dialog alone",
        JustLevelUI.ConfirmAbandonQuest(7) == false and marked == 99 and dropped == nil)
    C_QuestLog, StaticPopup_FindVisible = savedLog, savedFind
end
check("a quest not in the log stays closed",
    JustLevelUI.OpenQuestLogPlan({ inLog = false, questLogFrame = true }) == "none")

check("a boat card paints teal apart from the gold fly hop", (function()
    local titleColor, kindColor, detailColor, fill, border, iconColor
    local row = {
        title = { SetTextColor = function(_, r, g, b) titleColor = { r, g, b } end },
        kind = { SetTextColor = function(_, r, g, b) kindColor = { r, g, b } end },
        detail = { SetTextColor = function(_, r, g, b) detailColor = { r, g, b } end },
        icon = { task = {
            SetVertexColor = function(_, r, g, b) iconColor = { r, g, b } end,
            Show = function() end,
            Hide = function() end,
        } },
        SetBackdrop = function() end,
        SetBackdropColor = function(_, r, g, b, a) fill = { r, g, b, a } end,
        SetBackdropBorderColor = function(_, r, g, b) border = { r, g, b } end,
        GetParent = function() return nil end,
    }
    JustLevelUI.PaintBoatCard(row)
    local fly = io.open("JustLevelFlights.lua", "r")
    local flyText = fly:read("*a")
    fly:close()
    return titleColor and titleColor[1] == 0.45 and titleColor[2] == 0.88 and titleColor[3] == 0.92
        and kindColor and kindColor[1] == 0.45
        and detailColor and detailColor[2] == 0.88
        and iconColor and iconColor[3] == 0.92
        and fill and fill[1] == 0.05 and fill[2] == 0.16 and fill[3] == 0.20
        and border and border[1] == 0.22 and border[2] == 0.68 and border[3] == 0.74
        and flyText:find("JustLevelUI.Paint(row, 0.07, 0.10, 0.18, 0.96)", 1, true) ~= nil
        and flyText:find("row.title:SetTextColor(1, 0.82, 0)", 1, true) ~= nil
end)())
check("guide rows paint boat cards with PaintBoatCard", (function()
    local ui = io.open("JustLevelUI.lua", "r")
    local text = ui:read("*a")
    ui:close()
    return text:find("if step.kind == \"boat\" then", 1, true) ~= nil
        and text:find("JustLevelUI.PaintBoatCard(row)", 1, true) ~= nil
end)())

check("a zone card paints the zone name in large letters", (function()
    local titleText, titleFont, titleColor, fill, border, height
    local row = {
        title = {
            SetFontObject = function(_, font) titleFont = font end,
            ClearAllPoints = function() end,
            SetPoint = function() end,
            SetJustifyH = function() end,
            SetText = function(_, text) titleText = text end,
            SetTextColor = function(_, r, g, b) titleColor = { r, g, b } end,
            Show = function() end,
        },
        kind = { SetText = function() end, Hide = function() end },
        detail = { SetText = function() end, Hide = function() end },
        xp = { SetText = function() end, Hide = function() end },
        range = { SetText = function() end, Hide = function() end },
        icon = { Hide = function() end },
        SetHeight = function(_, value) height = value end,
        SetBackdrop = function() end,
        SetBackdropColor = function(_, r, g, b, a) fill = { r, g, b, a } end,
        SetBackdropBorderColor = function(_, r, g, b) border = { r, g, b } end,
        GetParent = function() return nil end,
    }
    JustLevelUI.PaintZoneCard(row, "Stonetalon Mountains")
    return titleText == "Stonetalon Mountains"
        and titleFont == "GameFontNormalLarge"
        and titleColor and titleColor[1] == 0.98 and titleColor[2] == 0.94 and titleColor[3] == 0.78
        and fill and fill[1] == 0.16 and fill[2] == 0.12 and fill[3] == 0.08
        and border and border[1] == 0.72 and border[2] == 0.62 and border[3] == 0.38
        and height == 40
end)())
check("guide rows paint zone cards with PaintZoneCard", (function()
    local ui = io.open("JustLevelUI.lua", "r")
    local text = ui:read("*a")
    ui:close()
    return text:find("JustLevelUI.ListedGuideRows(shown, skip.playerMap(), skip.hide)", 1, true) ~= nil
        and text:find("JustLevelUI.PaintZoneCard(row, entry.title)", 1, true) ~= nil
end)())

do
    local previousMap = C_Map
    local previousMemo = JustLevelFilter.mapInfoMemo
    local names = {
        [1421] = "Silverpine Forest",
        [1424] = "Hillsbrad Foothills",
        [1434] = "Stranglethorn Vale",
        [1436] = "Westfall",
        [1442] = "Stonetalon Mountains",
        [1454] = "Orgrimmar",
        [1458] = "Undercity",
    }
    C_Map = {
        GetMapInfo = function(id)
            local name = names[id]
            if not name then
                return { mapType = 3 }
            end
            return { name = name, mapType = 3 }
        end,
    }
    JustLevelFilter.mapInfoMemo = nil
    local sameZone = {
        { map = 1424, kind = "kill", title = "Hillsbrad wolves" },
        { map = 1424, kind = "turnin", title = "Hillsbrad turn-in" },
    }
    local sameListed = JustLevelUI.ListedGuideRows(sameZone, 1424)
    check("a same-zone list shows no zone card",
        #sameListed == 2 and not sameListed[1].zone and sameListed[1].step == sameZone[1]
        and not sameListed[2].zone and sameListed[2].step == sameZone[2])
    local leaving = {
        {
            ride = true, kind = "flight", map = 1424, arriveMap = 1434,
            title = "Fly to Grom'gol",
        },
        { map = 1436, kind = "turnin", title = "... and that note you found", questId = 79007 },
    }
    local hillsbradListed = JustLevelUI.ListedGuideRows(leaving, 1424)
    check("Hillsbrad to Westfall names Stranglethorn, then Westfall",
        hillsbradListed[1] and hillsbradListed[1].zone and hillsbradListed[1].title == "Stranglethorn Vale"
        and hillsbradListed[2] and hillsbradListed[2].step and hillsbradListed[2].step.title == "Fly to Grom'gol"
        and hillsbradListed[3] and hillsbradListed[3].zone and hillsbradListed[3].title == "Westfall"
        and hillsbradListed[4] and hillsbradListed[4].step and hillsbradListed[4].step.questId == 79007)
    local undercityTrip = {
        {
            ride = true, kind = "boat", map = 1458, arriveMap = 1454,
            title = "Zeppelin to Orgrimmar",
        },
        {
            ride = true, kind = "flight", map = 1454, arriveMap = 1442,
            title = "Fly to Sun Rock Retreat",
        },
        { map = 1442, kind = "turnin", title = "Stepping Stones", questId = 79192 },
        { map = 1442, kind = "turnin", title = "Scramble", questId = 79980 },
    }
    local undercityListed = JustLevelUI.ListedGuideRows(undercityTrip, 1458)
    check("Undercity to Stonetalon names Orgrimmar, then Stonetalon once",
        undercityListed[1] and undercityListed[1].zone and undercityListed[1].title == "Orgrimmar"
        and undercityListed[2] and undercityListed[2].step and undercityListed[2].step.title == "Zeppelin to Orgrimmar"
        and undercityListed[3] and undercityListed[3].zone and undercityListed[3].title == "Stonetalon Mountains"
        and undercityListed[4] and undercityListed[4].step and undercityListed[4].step.title == "Fly to Sun Rock Retreat"
        and undercityListed[5] and undercityListed[5].step and undercityListed[5].step.questId == 79192
        and undercityListed[6] and undercityListed[6].step and undercityListed[6].step.questId == 79980
        and not undercityListed[7])
    local sepulcherTrip = {
        {
            ride = true, kind = "flight", map = 1421, arriveMap = 1458,
            title = "Fly to Undercity",
        },
        undercityTrip[1],
        undercityTrip[2],
        undercityTrip[3],
    }
    local sepulcherListed = JustLevelUI.ListedGuideRows(sepulcherTrip, 1421)
    check("Silverpine to Stonetalon names Undercity, Orgrimmar, then Stonetalon",
        sepulcherListed[1] and sepulcherListed[1].title == "Undercity"
        and sepulcherListed[2] and sepulcherListed[2].step and sepulcherListed[2].step.title == "Fly to Undercity"
        and sepulcherListed[3] and sepulcherListed[3].title == "Orgrimmar"
        and sepulcherListed[5] and sepulcherListed[5].title == "Stonetalon Mountains"
        and sepulcherListed[6] and sepulcherListed[6].step and sepulcherListed[6].step.title == "Fly to Sun Rock Retreat")
    check("landing in Undercity counts as entering the announced zone",
        JustLevelUI.PlayerEnteredZone(1458, 1458))
    check("standing in Silverpine has not entered Undercity",
        not JustLevelUI.PlayerEnteredZone(1458, 1421))
    local landedListed = JustLevelUI.ListedGuideRows(undercityTrip, 1458)
    check("after arrival the Undercity list starts with the Orgrimmar card",
        landedListed[1] and landedListed[1].zone and landedListed[1].title == "Orgrimmar")
    C_Map = previousMap
    JustLevelFilter.mapInfoMemo = previousMemo
end
check("an arrived zone card uses the quest complete flash and fade", (function()
    local ui = io.open("JustLevelUI.lua", "r")
    local text = ui:read("*a")
    ui:close()
    return text:find("card.holdArrivedZone(skip.playerMap())", 1, true) ~= nil
        and text:find("card.paintDone(row)", 1, true) ~= nil
        and text:find("card.begin(row)", 1, true) ~= nil
        and text:find("if entry.arrive then", 1, true) ~= nil
end)())
check("completed Rekindle objectives do not remain on the following zone card", (function()
    local function line(text)
        local fs = { text = text, shown = true }
        function fs:SetText(value)
            self.text = value or ""
        end
        function fs:GetText()
            return self.text
        end
        function fs:Hide()
            self.shown = false
        end
        function fs:Show()
            self.shown = true
        end
        function fs:IsShown()
            return self.shown
        end
        function fs:SetAlpha()
        end
        return fs
    end
    local function icon()
        local hit = { shown = true, mouse = true }
        function hit:Hide()
            self.shown = false
        end
        function hit:Show()
            self.shown = true
        end
        function hit:IsShown()
            return self.shown
        end
        function hit:EnableMouse(on)
            self.mouse = on and true or false
        end
        return hit
    end
    local wood = line("1/1 Simple Wood")
    local flint = line("1/1 Flint and Tinder")
    local woodIcon = icon()
    local flintIcon = icon()
    local titleText, height
    local row = {
        title = {
            SetFontObject = function() end,
            ClearAllPoints = function() end,
            SetPoint = function() end,
            SetJustifyH = function() end,
            SetText = function(_, text) titleText = text end,
            SetTextColor = function() end,
            Show = function() end,
        },
        kind = { SetText = function() end, Hide = function() end },
        detail = { SetText = function() end, Hide = function() end },
        xp = { SetText = function() end, Hide = function() end },
        range = { SetText = function() end, Hide = function() end },
        icon = { Hide = function() end },
        objTexts = { wood, flint },
        objIcons = { woodIcon, flintIcon },
        objIconInset = 14,
        SetHeight = function(_, value) height = value end,
        SetBackdrop = function() end,
        SetBackdropColor = function() end,
        SetBackdropBorderColor = function() end,
        GetParent = function() return nil end,
    }
    JustLevelUI.PaintZoneCard(row, "Loch Modan")
    return titleText == "Loch Modan"
        and height == 40
        and not wood:IsShown() and wood:GetText() == ""
        and not flint:IsShown() and flint:GetText() == ""
        and not woodIcon:IsShown() and not flintIcon:IsShown()
        and row.objIconInset == 0
end)())
check("a following turn-in card drops leftover completed objective lines", (function()
    local function line(text)
        local fs = { text = text, shown = true }
        function fs:SetText(value)
            self.text = value or ""
        end
        function fs:GetText()
            return self.text
        end
        function fs:Hide()
            self.shown = false
        end
        function fs:Show()
            self.shown = true
        end
        function fs:IsShown()
            return self.shown
        end
        function fs:SetAlpha()
        end
        return fs
    end
    local wood = line("1/1 Simple Wood")
    local flint = line("1/1 Flint and Tinder")
    local row = {
        showAllObjectives = false,
        detail = { Hide = function() end, Show = function() end },
        objTexts = { wood, flint },
        objIcons = {},
        objIconInset = 14,
    }
    JustLevelUI.SyncObjectiveItemIcons(row, {
        kind = "turnin",
        questId = 79974,
        title = "Wet Job",
        questObjectives = {
            { detail = "1/1 Simple Wood", itemId = 4470 },
            { detail = "1/1 Flint and Tinder", itemId = 4471 },
        },
    })
    return not wood:IsShown() and wood:GetText() == ""
        and not flint:IsShown() and flint:GetText() == ""
        and row.objIconInset == 0
end)())

local cookbookLine = "Buy Expert Cookbook from Shandrina here in Silverwind Refuge for 1 gold to go from 150 - 225 Cooking"
check("short money paints the Expert Cookbook price red",
    JustLevelUI.ColorVendorPrices(cookbookLine, 9999)
        == "Buy Expert Cookbook from Shandrina here in Silverwind Refuge for |cffff20201 gold|r to go from 150 - 225 Cooking")
check("enough money paints the Expert Cookbook price gold",
    JustLevelUI.ColorVendorPrices(cookbookLine, 10000)
        == "Buy Expert Cookbook from Shandrina here in Silverwind Refuge for |cffffd1001 gold|r to go from 150 - 225 Cooking")
local quickenerLine = "Bring 5 Somatic Intensifiers, 4 Runecloth, and an Arcane Quickener (50 silver). Buy the Quickener last."
check("short money paints the Arcane Quickener price red",
    JustLevelUI.ColorVendorPrices(quickenerLine, 4999)
        == "Bring 5 Somatic Intensifiers, 4 Runecloth, and an Arcane Quickener (|cffff202050 silver|r). Buy the Quickener last.")
check("enough money paints the Arcane Quickener price silver",
    JustLevelUI.ColorVendorPrices(quickenerLine, 5000)
        == "Bring 5 Somatic Intensifiers, 4 Runecloth, and an Arcane Quickener (|cffc7d1e650 silver|r). Buy the Quickener last.")
check("a quest gold cost stays uncolored",
    JustLevelUI.ColorVendorPrices("Bring the Imbued Skeletal Fragments and 15 gold to Krinkle Goodsteel in Gadgetzan.", 0)
        == "Bring the Imbued Skeletal Fragments and 15 gold to Krinkle Goodsteel in Gadgetzan.")
check("the money event recolors vendor prices", (function()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    return main:find('RegisterEvent("PLAYER_MONEY")', 1, true) ~= nil
        and main:find("JustLevelUI.RefreshVendorPrices()", 1, true) ~= nil
end)())

check("dungeon Share stays hidden outside a party",
    JustLevelFilter.DungeonShareShown(true, false) == false
    and JustLevelFilter.DungeonShareShown(true, nil) == false)
check("dungeon Share stays hidden on a guide that is not a dungeon",
    JustLevelFilter.DungeonShareShown(false, true) == false)
check("dungeon Share shows on a dungeon guide while in a party",
    JustLevelFilter.DungeonShareShown(true, true) == true)
check("the quest pane keeps Share on the bottom of dungeon guides", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    return ui:find('skip.share:SetPoint("BOTTOM", pane, "BOTTOM", 0, skip.restBottom or 16)', 1, true) ~= nil
        and ui:find('skip.share.text:SetText("Share")', 1, true) ~= nil
        and ui:find("JustLevel.ShareDungeonQuests(JustLevelUI.CurrentGuideId())", 1, true) ~= nil
        and ui:find("function JustLevelUI.DungeonShareVisible()", 1, true) ~= nil
        and ui:find("Share this dungeon's quests with your party.", 1, true) ~= nil
        and ui:find("Send this dungeon's quests to party chat.", 1, true) == nil
end)())
check("joining or leaving a party refreshes the dungeon Share button", (function()
    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    return main:find('RegisterEvent("GROUP_ROSTER_UPDATE")', 1, true) ~= nil
        and main:find("JustLevelUI.SyncDungeonShare()", 1, true) ~= nil
end)())
check("Accept delay sits next to Grab and Turn-in delay sits next to Complete", (function()
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local grabAt = ui:find('placeCheck(autoLabel, "Grab recommended quests", "autoGrab"', 1, true)
    local completeAt = ui:find('placeCheck(grab, "Complete recommended quests", "autoComplete"', 1, true)
    local acceptAt = ui:find('placeDelayMs(grab, "Accept delay", "JustLevelAcceptDelay"', 1, true)
    local turnAt = ui:find('placeDelayMs(complete, "Turn-in delay", "JustLevelTurnInDelay"', 1, true)
    local hintAt = ui:find("local autoHint = hintUnder(complete,", 1, true)
    return grabAt and completeAt and acceptAt and turnAt and hintAt
        and grabAt < completeAt
        and completeAt < acceptAt
        and acceptAt < turnAt
        and turnAt < hintAt
        and ui:find("JustLevelUI.syncQuestAcceptDelay", 1, true) ~= nil
        and ui:find("JustLevelUI.syncQuestTurnInDelay", 1, true) ~= nil
        and ui:find("db.questAcceptDelayMs = value", 1, true) ~= nil
        and ui:find("db.questTurnInDelayMs = value", 1, true) ~= nil
end)())
