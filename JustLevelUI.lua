-- Leveling pane, guide menu, target buttons, quest item, and options.

JustLevelUI = JustLevelUI or {}

local db
local onGuide, onSkip, onChanged
local pane, menu, itemButton
local rows = {}
local targetButtons = {}
local shown = {}
local shownMeta = {}
local secureDirty = false
local paneVisibilityDirty = false

local BACKDROP = {
    bgFile = "Interface/ChatFrame/ChatFrameBackground",
    edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

local function paint(frame, r, g, b, a)
    frame:SetBackdrop(BACKDROP)
    frame:SetBackdropColor(r, g, b, a)
    frame:SetBackdropBorderColor(0.45, 0.38, 0.22, 0.95)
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

local function hideMenu()
    if menu then
        menu:Hide()
    end
end

local function combatLocked()
    return InCombatLockdown and InCombatLockdown()
end

-- Target buttons use SecureActionButtonTemplate and are parented to the pane,
-- so pane:Show and pane:Hide are protected while in combat.
local function applyPaneVisibility()
    if not pane or not db then
        return
    end
    local wantShown = db.enabled and true or false
    if not wantShown then
        hideMenu()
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
    end
end

local function layout()
    if not pane then
        return
    end
    local y = -46
    local width = 320
    for i = 1, #rows do
        local row = rows[i]
        if row:IsShown() then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, y)
            row:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -8, y)
            y = y - row:GetHeight() - 4
        end
    end
    local targetsShown = 0
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        if button:IsShown() then
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, y)
            button:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -8, y)
            y = y - 40
            targetsShown = targetsShown + 1
        end
    end
    pane:SetSize(width, math.max(72, -y + 10))
    if itemButton then
        itemButton:ClearAllPoints()
        itemButton:SetPoint("TOPLEFT", pane, "TOPRIGHT", 8, -46)
    end
end

local function applySecure()
    if combatLocked() then
        secureDirty = true
        return
    end
    secureDirty = false
    if not db or not db.enabled then
        for i = 1, #targetButtons do
            targetButtons[i]:Hide()
        end
        if itemButton then
            itemButton:Hide()
        end
        return
    end
    local step = shown[1]
    local wants = step and step.targets and (
        step.kind == "kill" or step.kind == "talk" or step.kind == "pickup" or step.kind == "turnin"
    )
    for i = 1, #targetButtons do
        local button = targetButtons[i]
        local target = wants and step.targets[i] or nil
        if target and target.name then
            local macro = "/targetexact " .. target.name:gsub('"', "")
            button:SetAttribute("type", "macro")
            button:SetAttribute("macrotext", macro)
            button.nameText:SetText(target.name)
            button.actionText:SetText(step.kind == "kill" and "Kill" or "Talk")
            if target.icon then
                button.icon:SetTexture(target.icon)
                button.icon:Show()
            else
                button.icon:Hide()
            end
            local targeted = UnitName and UnitName("target") == target.name
            if targeted then
                paint(button, 0.22, 0.16, 0.05, 0.95)
            else
                paint(button, 0.1, 0.1, 0.11, 0.94)
            end
            button:Show()
        else
            button:Hide()
        end
    end
    if itemButton then
        if step and step.item and step.item.name then
            itemButton:SetAttribute("type", "item")
            itemButton:SetAttribute("item", step.item.name)
            local icon
            if GetItemIcon then
                icon = GetItemIcon(step.item.id)
            elseif C_Item and C_Item.GetItemIconByID then
                icon = C_Item.GetItemIconByID(step.item.id)
            end
            itemButton.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            itemButton:Show()
        else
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
    if not step or not step.targets or not texture then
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
    if not (InCombatLockdown and InCombatLockdown()) then
        applySecure()
    end
end

local function ensureRows(count)
    while #rows < count do
        local index = #rows + 1
        local row = CreateFrame("Frame", nil, pane, "BackdropTemplate")
        row:SetHeight(36)
        paint(row, 0.11, 0.11, 0.12, 0.9)
        row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.title:SetPoint("TOPLEFT", 8, -4)
        row.title:SetPoint("RIGHT", row, "RIGHT", -64, 0)
        row.title:SetJustifyH("LEFT")
        row.title:SetWordWrap(false)
        row.detail = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.detail:SetPoint("BOTTOMLEFT", 8, 4)
        row.detail:SetPoint("RIGHT", row, "RIGHT", -64, 0)
        row.detail:SetJustifyH("LEFT")
        row.detail:SetWordWrap(false)
        row.kind = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.kind:SetPoint("RIGHT", -36, 6)
        row.xp = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.xp:SetPoint("RIGHT", -36, -8)
        row.skip = CreateFrame("Button", nil, row)
        row.skip:SetSize(28, 14)
        row.skip:SetPoint("TOPRIGHT", -4, -2)
        row.skip.text = row.skip:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.skip.text:SetPoint("CENTER")
        row.skip.text:SetText("skip")
        row.skip:SetScript("OnClick", function()
            if onSkip and shown[index] then
                onSkip(shown[index])
            end
        end)
        row:EnableMouse(true)
        row:SetScript("OnEnter", function(self)
            if self.tip and self.tip ~= "" then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.tipTitle or "", 1, 0.82, 0)
                GameTooltip:AddLine(self.tip, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        rows[index] = row
    end
end

local function showMenu()
    if not menu then
        return
    end
    if menu:IsShown() then
        menu:Hide()
        return
    end
    menu:Show()
end

local function buildMenu()
    menu = CreateFrame("Frame", "JustLevelGuideMenu", pane, "BackdropTemplate")
    paint(menu, 0.08, 0.08, 0.09, 0.98)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPRIGHT", pane.plus, "BOTTOMRIGHT", 0, -4)
    menu:Hide()
    local y = -8
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        local button = CreateFrame("Button", nil, menu)
        button:SetSize(210, 32)
        button:SetPoint("TOPLEFT", 6, y)
        button.name = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.name:SetPoint("TOPLEFT", 8, -2)
        button.name:SetText(guide.name)
        button.blurb = button:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        button.blurb:SetPoint("BOTTOMLEFT", 8, 2)
        button.blurb:SetText(guide.blurb)
        button:SetScript("OnClick", function()
            menu:Hide()
            if onGuide then
                onGuide(guide.id)
            end
        end)
        button:SetScript("OnEnter", function()
            button.name:SetTextColor(1, 0.82, 0)
        end)
        button:SetScript("OnLeave", function(self)
            local selected = db and db.guide == guide.id
            if selected then
                self.name:SetTextColor(1, 0.82, 0)
            else
                self.name:SetTextColor(1, 1, 1)
            end
        end)
        guide.button = button
        y = y - 34
    end
    menu:SetSize(222, -y + 6)
end

local function refreshMenuChecks()
    if not db then
        return
    end
    for i = 1, #JustLevelGuides.LIST do
        local guide = JustLevelGuides.LIST[i]
        if guide.button then
            if db.guide == guide.id then
                guide.button.name:SetTextColor(1, 0.82, 0)
            else
                guide.button.name:SetTextColor(1, 1, 1)
            end
        end
    end
end

local function buildItemButton()
    itemButton = CreateFrame("Button", "JustLevelItemButton", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
    itemButton:SetSize(52, 52)
    paint(itemButton, 0.08, 0.08, 0.09, 0.95)
    itemButton.icon = itemButton:CreateTexture(nil, "ARTWORK")
    itemButton.icon:SetPoint("TOPLEFT", 6, -6)
    itemButton.icon:SetPoint("BOTTOMRIGHT", -6, 6)
    itemButton:RegisterForClicks("AnyUp")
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
    for i = 1, 4 do
        local button = CreateFrame("Button", "JustLevelTarget" .. i, pane, "SecureActionButtonTemplate,BackdropTemplate")
        button:SetHeight(36)
        paint(button, 0.1, 0.1, 0.11, 0.94)
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetSize(24, 24)
        button.icon:SetPoint("LEFT", 6, 0)
        button.icon:Hide()
        button.nameText = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.nameText:SetPoint("LEFT", 36, 6)
        button.nameText:SetJustifyH("LEFT")
        button.actionText = button:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        button.actionText:SetPoint("LEFT", 36, -8)
        button:RegisterForClicks("AnyUp")
        button:Hide()
        targetButtons[i] = button
    end
end

function JustLevelUI.Init(saved, callbacks)
    db = saved
    onGuide = callbacks.onGuide
    onSkip = callbacks.onSkip
    onChanged = callbacks.onChanged
    if pane then
        return
    end

    pane = CreateFrame("Frame", "JustLevelPane", UIParent, "BackdropTemplate")
    pane:SetSize(320, 120)
    paint(pane, 0.07, 0.07, 0.08, 0.94)
    pane:SetClampedToScreen(true)
    pane:SetMovable(true)
    pane:EnableMouse(true)
    pane:RegisterForDrag("LeftButton")
    pane:SetScript("OnDragStart", function(self)
        hideMenu()
        self:StartMoving()
    end)
    pane:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        savePoint(self)
    end)
    pane:SetFrameStrata("MEDIUM")
    restorePoint(pane)

    pane.header = pane:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pane.header:SetPoint("TOPLEFT", 10, -8)
    pane.header:SetText("JustLevel")

    pane.sub = pane:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    pane.sub:SetPoint("TOPLEFT", 10, -26)
    pane.sub:SetPoint("RIGHT", pane, "RIGHT", -36, 0)
    pane.sub:SetJustifyH("LEFT")
    pane.sub:SetWordWrap(false)

    pane.plus = CreateFrame("Button", nil, pane, "BackdropTemplate")
    pane.plus:SetSize(22, 22)
    pane.plus:SetPoint("TOPRIGHT", -8, -8)
    paint(pane.plus, 0.14, 0.12, 0.08, 0.95)
    pane.plus.text = pane.plus:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    pane.plus.text:SetPoint("CENTER", 0, 1)
    pane.plus.text:SetText("+")
    pane.plus:SetScript("OnClick", showMenu)
    pane.plus:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Guides", 1, 0.82, 0)
        GameTooltip:AddLine("Dynamic is the experience-per-hour path. The other guides replace it until you switch back.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    pane.plus:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    pane.header:SetPoint("RIGHT", pane.plus, "LEFT", -8, 0)
    pane.header:SetJustifyH("LEFT")
    pane.header:SetWordWrap(false)

    buildMenu()
    buildTargets()
    buildItemButton()
    JustLevelUI.BuildOptions()
end

function JustLevelUI.Show(steps, meta)
    if not pane or not db or not db.enabled then
        applyPaneVisibility()
        return
    end
    shown = steps or {}
    shownMeta = meta or {}
    applyPaneVisibility()
    refreshMenuChecks()

    local guideName = shownMeta.title or "Dynamic"
    pane.header:SetText(guideName)
    local sub = shownMeta.blurb or ""
    if shownMeta.rate and shownMeta.guide == JustLevelGuides.DYNAMIC then
        sub = JustLevelFilter.FormatRate(shownMeta.rate)
        if shownMeta.blurb then
            sub = sub .. "  ·  " .. shownMeta.blurb
        end
    end
    if shownMeta.note and shownMeta.note ~= "" then
        sub = shownMeta.note
    end
    if shownMeta.missingPath then
        sub = sub .. "  ·  no Shortest Path"
    end
    pane.sub:SetText(sub)

    local count = math.max(#shown, 1)
    ensureRows(count)
    if #shown == 0 then
        rows[1]:Show()
        rows[1].title:SetText("Nothing to do")
        rows[1].title:SetTextColor(0.7, 0.7, 0.7)
        rows[1].detail:SetText(shownMeta.note or shownMeta.blurb or "Change the level range, or pick another guide.")
        rows[1].kind:SetText("")
        rows[1].xp:SetText("")
        rows[1].skip:Hide()
        rows[1].tip = nil
        paint(rows[1], 0.1, 0.1, 0.11, 0.9)
        for i = 2, #rows do
            rows[i]:Hide()
        end
    else
        for i = 1, #rows do
            local step = shown[i]
            local row = rows[i]
            if not step then
                row:Hide()
            else
                row:Show()
                local r, g, b = levelColor(step.questLevel, shownMeta.playerLevel)
                row.title:SetText(i .. "  " .. (step.title or "Quest"))
                row.title:SetTextColor(r, g, b)
                row.detail:SetText(step.detail or "")
                row.kind:SetText(JustLevelFilter.KindLabel(step.kind, step.dungeonPickup))
                if step.dungeonPickup then
                    row.kind:SetTextColor(0.55, 0.75, 1)
                else
                    row.kind:SetTextColor(1, 0.82, 0)
                end
                if step.xp and step.xp > 0 then
                    row.xp:SetText(tostring(step.xp) .. " XP")
                else
                    row.xp:SetText("")
                end
                row.tipTitle = step.title
                row.tip = step.detail
                if i == 1 then
                    row.skip:Show()
                    paint(row, 0.18, 0.14, 0.07, 0.96)
                else
                    row.skip:Hide()
                    paint(row, 0.1, 0.1, 0.11, 0.9)
                end
            end
        end
    end
    applySecure()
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

local function addCheck(parent, label, key, y)
    local check = CreateFrame("CheckButton", "JustLevelOption" .. key, parent, "InterfaceOptionsCheckButtonTemplate")
    check:SetPoint("TOPLEFT", 16, y)
    local text = _G[check:GetName() .. "Text"]
    if text then
        text:SetText(label)
    end
    check:SetChecked(db[key] and true or false)
    check:SetScript("OnClick", function(self)
        db[key] = self:GetChecked() and true or false
        playCheck(db[key])
        if onChanged then
            onChanged()
        end
    end)
    return check
end

local function addSlider(parent, label, key, y)
    local slider = CreateFrame("Slider", "JustLevelSlider" .. key, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 24, y)
    slider:SetWidth(280)
    slider:SetMinMaxValues(0, 20)
    slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end
    slider:SetValue(tonumber(db[key]) or 0)
    _G[slider:GetName() .. "Low"]:SetText("0")
    _G[slider:GetName() .. "High"]:SetText("20")
    _G[slider:GetName() .. "Text"]:SetText(label .. ": " .. tostring(math.floor(db[key] or 0)))
    slider:SetScript("OnValueChanged", function(self, value)
        value = math.floor((tonumber(value) or 0) + 0.5)
        db[key] = value
        _G[self:GetName() .. "Text"]:SetText(label .. ": " .. tostring(value))
        if onChanged then
            onChanged()
        end
    end)
    return slider
end

function JustLevelUI.BuildOptions()
    if JustLevelUI.optionsReady or not db then
        return
    end
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory)
        and not InterfaceOptions_AddCategory then
        return
    end
    JustLevelUI.optionsReady = true

    local panel = CreateFrame("Frame", "JustLevelOptions")
    panel.name = "JustLevel"
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("JustLevel")
    local intro = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    intro:SetWidth(420)
    intro:SetJustifyH("LEFT")
    intro:SetText("The dynamic path picks the next quests by experience per hour. Quests outside this level window are left out.")

    addSlider(panel, "Levels below you", "levelsBelow", -84)
    addSlider(panel, "Levels above you", "levelsAbove", -130)
    addCheck(panel, "Filter out escort quests", "hideEscorts", -176)
    local dungeon = addCheck(panel, "Add dungeon quest pickups to the dynamic route", "dungeonPickups", -208)
    local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", dungeon, "BOTTOMLEFT", 28, -2)
    hint:SetWidth(400)
    hint:SetJustifyH("LEFT")
    hint:SetText("Givers in your level range are added when the detour is under 8 minutes. The Dungeon quests guide lists all of them.")

    local register = InterfaceOptions_AddCategory
    if not register and Settings then
        register = function(frame)
            local category = Settings.RegisterCanvasLayoutCategory(frame, frame.name, frame.name)
            Settings.RegisterAddOnCategory(category)
            return category
        end
    end
    if register then
        JustLevelUI.optionsCategory = register(panel)
    end
    JustLevelUI.optionsPanel = panel
end

function JustLevelUI.OpenOptions()
    JustLevelUI.BuildOptions()
    local panel = JustLevelUI.optionsPanel
    if Settings and Settings.OpenToCategory and JustLevelUI.optionsCategory then
        local id = JustLevelUI.optionsCategory.GetID and JustLevelUI.optionsCategory:GetID()
        if id and pcall(Settings.OpenToCategory, id) then
            return
        end
    end
    if Settings and Settings.OpenToCategory and panel and pcall(Settings.OpenToCategory, panel.name) then
        return
    end
    if InterfaceOptionsFrame_OpenToCategory and panel then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
