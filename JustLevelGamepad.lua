-- WoW Forever gamepad focus for JustLevel windows.
-- Registers the quest log, Targets window, guide picker, and quest menu with
-- FrameControlsManager so LT/RT can focus them. Smart Navigation walks the
-- buttons; A selects, B backs out. Missing gamepad APIs leave the mouse UI alone.
--
-- Always-visible panes (quest log, Targets) register as passive: they join the
-- LT/RT stack without claiming UI focus. Auto-focusing those HUD windows stole
-- face buttons from StaticPopups such as EQUIP_BIND.

JustLevelGamepad = JustLevelGamepad or {}

local GROUP = "JustLevel"

local function manager()
    return GamepadMode and GamepadMode.FrameControlsManager
end

function JustLevelGamepad.Available()
    return InputUtil
        and InputUtil.IsGamepadUIEnabled
        and InputUtil.IsGamepadUIEnabled()
        and manager()
        and GamepadSharedUtility
        and GamepadSharedUtility.CreatePromptedBindingFooter
        and SmartNavigation
        and true
        or false
end

function JustLevelGamepad.Ignore(frame)
    if frame and SmartNavigation_MarkFrameIgnored then
        SmartNavigation_MarkFrameIgnored(frame)
    end
end

local function hideFooter(frame)
    local footer = frame and frame.justLevelGamepadFooter
    if footer and footer.HideAndDeactivateBindings then
        footer:HideAndDeactivateBindings()
    end
end

local function showFooter(frame)
    local footer = frame and frame.justLevelGamepadFooter
    if footer and footer.ShowAndActivateBindings then
        footer:ShowAndActivateBindings()
    end
end

local function focusScroll(frame, scrollFrame)
    if not (SmartNavigation and frame) then
        return
    end
    if scrollFrame and SmartNavigation.SetScrollFrameForFrame then
        SmartNavigation:SetScrollFrameForFrame(frame, scrollFrame)
    end
    if SmartNavigation.SelectFirstButton then
        SmartNavigation:SelectFirstButton()
    end
    if scrollFrame and GamepadScrollBarHint and GamepadScrollBarHint.SetOwner then
        local bar = scrollFrame.ScrollBar
        local thumb = bar and bar.Track and bar.Track.Thumb
        if not thumb and frame.justLevelScrollBar then
            bar = frame.justLevelScrollBar
            thumb = bar
        end
        if thumb then
            GamepadScrollBarHint:SetOwner(thumb, "CENTER")
            GamepadScrollBarHint:Show()
        end
    end
end

local function skipAutoFocus(frame)
    local mgr = manager()
    if mgr and mgr.SkipGamepadAutoFocus then
        mgr:SkipGamepadAutoFocus(frame)
    else
        frame.skipGamepadAutoFocus = true
    end
end

-- opts.scrollFrame: ScrollFrame Smart Navigation should scroll
-- opts.scrollBar: optional slider used for the scroll hint
-- opts.onClose: B / SmartNavigationCloseHandler; return true when handled
-- opts.isPopup: temporary overlay that should take focus when shown
-- opts.passive: always-visible HUD; join LT/RT without claiming UI focus
-- opts.keepVisibleOnBack: B only drops gamepad focus; the window stays open
-- opts.setupFooter(footer, frame): add extra prompted bindings before Finalize
-- opts.onFocus(frame) / opts.onUnfocus(frame): optional hooks
function JustLevelGamepad.Wire(frame, opts)
    if not frame or frame.justLevelGamepadWired then
        return
    end
    opts = opts or {}
    frame.justLevelGamepadWired = true
    frame.FrameControlManagerGroup = GROUP
    if opts.keepVisibleOnBack then
        frame.returnToPlayerControl = true
    end

    if GamepadSharedUtility and GamepadSharedUtility.CreatePromptedBindingFooter then
        local footer = GamepadSharedUtility.CreatePromptedBindingFooter(
            frame,
            opts.footerName or "JustLevelFooter"
        )
        if footer.AddStandardSelectPrompt then
            footer:AddStandardSelectPrompt()
        end
        if opts.setupFooter then
            opts.setupFooter(footer, frame)
        end
        if footer.AddStandardBackPrompt then
            footer:AddStandardBackPrompt()
        end
        footer:Finalize()
        frame.justLevelGamepadFooter = footer
    end

    frame.FocusGamepad = function(self)
        if not JustLevelGamepad.Available() then
            return
        end
        self.justLevelScrollBar = opts.scrollBar
        focusScroll(self, opts.scrollFrame)
        showFooter(self)
        if opts.onFocus then
            opts.onFocus(self)
        end
    end

    frame.UnfocusGamepad = function(self)
        hideFooter(self)
        if GamepadScrollBarHint and GamepadScrollBarHint.Hide then
            GamepadScrollBarHint:Hide()
        end
        if opts.onUnfocus then
            opts.onUnfocus(self)
        end
    end

    frame.SmartNavigationCloseHandler = function(self)
        if opts.onClose then
            local handled = opts.onClose(self)
            if handled then
                return true
            end
        end
        if opts.keepVisibleOnBack then
            JustLevelGamepad.Hide(self)
            -- Stay on the LT/RT stack without reclaiming face buttons from a
            -- StaticPopup or the world.
            if opts.passive and self:IsShown() then
                JustLevelGamepad.Show(self, true, true)
            end
            return true
        end
        if self.Hide then
            self:Hide()
        end
        return true
    end

    if opts.isPopup and not opts.passive and manager() and manager().DismissOnUnfocus then
        manager():DismissOnUnfocus(frame)
    end

    if not frame.justLevelGamepadShowHooked then
        frame.justLevelGamepadShowHooked = true
        frame:HookScript("OnShow", function(self)
            if opts.passive then
                JustLevelGamepad.Show(self, true, true)
            else
                JustLevelGamepad.Show(self, opts.isPopup and true or false, false)
            end
        end)
        frame:HookScript("OnHide", function(self)
            JustLevelGamepad.Hide(self)
        end)
    end
end

function JustLevelGamepad.Show(frame, isPopup, passive)
    if not frame or not JustLevelGamepad.Available() then
        return
    end
    if passive then
        skipAutoFocus(frame)
    end
    manager():FrameShown(frame, isPopup and true or false)
end

function JustLevelGamepad.Hide(frame)
    if not frame or not manager() then
        return
    end
    if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()) then
        return
    end
    manager():FrameHidden(frame)
end

function JustLevelGamepad.Refresh(frame)
    if not frame or not JustLevelGamepad.Available() or not SmartNavigation then
        return
    end
    if manager().focusedFrame ~= frame then
        return
    end
    if SmartNavigation.RefreshButtonGroups then
        SmartNavigation:RefreshButtonGroups()
    elseif SmartNavigation.HandlePanelOpen then
        SmartNavigation:HandlePanelOpen(frame)
    end
    if SmartNavigation.GetCurrentButton and not SmartNavigation:GetCurrentButton() then
        if SmartNavigation.SelectFirstButton then
            SmartNavigation:SelectFirstButton()
        end
    end
end

-- Prompted-binding Lua is insecure. Button:Click on a SecureHandler-wrapped
-- SecureActionButton fails with Invalid 'header' frame handle. Drive the
-- action the same way Forever's gamepad action bars do, then advance the
-- cycle list in Lua when combat allows.
local function fireSecureAction(button)
    if not button then
        return false
    end
    if type(SecureActionButton_OnClick) ~= "function" then
        return false
    end
    local pre = button.GetScript and button:GetScript("PreClick")
    if type(pre) == "function" then
        pre(button, "LeftButton", true)
    end
    SecureActionButton_OnClick(button, "LeftButton", false, true, true)
    return true
end

function JustLevelGamepad.CycleTargets()
    local button = _G.JustLevelCycleTarget
    if not fireSecureAction(button) then
        return false
    end
    if JustLevelFilter and JustLevelFilter.AdvanceCycleButton then
        JustLevelFilter.AdvanceCycleButton(button, false)
    end
    return true
end

function JustLevelGamepad.UseQuestItem()
    local button = _G.JustLevelItemButton
    if not (button and button.IsShown and button:IsShown()) then
        return false
    end
    return fireSecureAction(button)
end
