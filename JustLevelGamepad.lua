-- WoW Forever gamepad focus for JustLevel windows.
-- Registers the quest log, Targets window, guide picker, and quest menu with
-- FrameControlsManager so LT/RT can focus them. Smart Navigation walks the
-- buttons; A selects, B backs out. Missing gamepad APIs leave the mouse UI alone.
--
-- Always-visible panes (quest log, Targets) register as passive: they join the
-- LT/RT stack without claiming UI focus. Auto-focusing those HUD windows stole
-- face buttons from StaticPopups such as EQUIP_BIND.
--
-- Forever keeps the caller's taint on FrameControlsManager / InputBindingManager
-- state. Calling FrameShown from addon OnShow poisoned that state, so later
-- Edit Mode → CompactUnitFrame_UpdateHealthColor compared secret bar colors
-- "while execution tainted by JustLevel". Announce and withdraw through
-- securecallfunction (same pattern as quest-open SecureCall). In combat the
-- manager refuses insecure callers; sync again when combat ends or the
-- interface style switches.
--
-- PromptedBindingFooter function bindings are worse: CreatePromptedBinding with
-- a Lua handler sets requiresBindingGroup, and ShowAndActivateBindings →
-- ActivateBindingGroup (plus later SmartNavigation Refresh callbacks) rewrite
-- InputBindingManager under JustLevel taint. That blocks the protected
-- SetPreferredGamepadInteractTarget in MainActionBarFrame UpdateInteractIcons
-- (WoWUIBugs #896). Keep Select/Back as legend-only prompts; cycle targets /
-- use item stay on keybinds and SecureActionButton clicks, not footer binds.

JustLevelGamepad = JustLevelGamepad or {}

local GROUP = "JustLevel"

-- Frames Wire() has prepared. Sync re-announces after combat / style changes.
local tracked = {}
-- True while FrameControlsManager holds the frame (so Sync can withdraw).
local registered = {}

local function manager()
    return GamepadMode and GamepadMode.FrameControlsManager
end

-- Blizzard manager APIs must run through securecallfunction — a JustLevel
-- closure around them still writes addon taint into shownFrames / bindings.
local function callSecure(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    if JustLevelUI and type(JustLevelUI.SecureCall) == "function" then
        return JustLevelUI.SecureCall(fn, ...)
    end
    if type(securecallfunction) == "function" then
        local ok = pcall(securecallfunction, fn, ...)
        return ok and true or false
    end
    local ok = pcall(fn, ...)
    return ok and true or false
end

local function combatBlocked()
    if InCombatLockdown and InCombatLockdown() then
        return true
    end
    if C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive
        and Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.Combat then
        return C_RestrictedActions.IsAddOnRestrictionActive(Enum.AddOnRestrictionType.Combat)
    end
    return false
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
        callSecure(SmartNavigation_MarkFrameIgnored, frame)
    end
end

local function hideFooter(frame)
    local footer = frame and frame.justLevelGamepadFooter
    if footer and footer.HideAndDeactivateBindings then
        callSecure(footer.HideAndDeactivateBindings, footer)
    end
end

local function showFooter(frame)
    local footer = frame and frame.justLevelGamepadFooter
    if footer and footer.ShowAndActivateBindings then
        callSecure(footer.ShowAndActivateBindings, footer)
    end
end

local function focusScroll(frame, scrollFrame)
    if not (SmartNavigation and frame) then
        return
    end
    if scrollFrame and SmartNavigation.SetScrollFrameForFrame then
        callSecure(SmartNavigation.SetScrollFrameForFrame, SmartNavigation, frame, scrollFrame)
    end
    if SmartNavigation.SelectFirstButton then
        callSecure(SmartNavigation.SelectFirstButton, SmartNavigation)
    end
    if scrollFrame and GamepadScrollBarHint and GamepadScrollBarHint.SetOwner then
        local bar = scrollFrame.ScrollBar
        local thumb = bar and bar.Track and bar.Track.Thumb
        if not thumb and frame.justLevelScrollBar then
            bar = frame.justLevelScrollBar
            thumb = bar
        end
        if thumb then
            callSecure(GamepadScrollBarHint.SetOwner, GamepadScrollBarHint, thumb, "CENTER")
            if GamepadScrollBarHint.Show then
                callSecure(GamepadScrollBarHint.Show, GamepadScrollBarHint)
            end
        end
    end
end

local function skipAutoFocus(frame)
    local mgr = manager()
    if mgr and mgr.SkipGamepadAutoFocus then
        callSecure(mgr.SkipGamepadAutoFocus, mgr, frame)
    else
        frame.skipGamepadAutoFocus = true
    end
end

local function announce(frame, isPopup, passive)
    if registered[frame] or combatBlocked() then
        return
    end
    local mgr = manager()
    if not mgr or not JustLevelGamepad.Available() then
        return
    end
    if passive then
        skipAutoFocus(frame)
    end
    if callSecure(mgr.FrameShown, mgr, frame, isPopup and true or false) then
        registered[frame] = true
    end
end

local function withdraw(frame)
    if not registered[frame] or combatBlocked() then
        return
    end
    local mgr = manager()
    if not mgr then
        registered[frame] = nil
        return
    end
    if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()) then
        registered[frame] = nil
        return
    end
    callSecure(mgr.FrameHidden, mgr, frame)
    registered[frame] = nil
end

-- Catch up after combat or a keyboard ↔ gamepad style switch. The manager
-- drops its list on INPUT_DEVICE_INTERFACE_TRANSITION; re-announce shown panes.
function JustLevelGamepad.Sync()
    if combatBlocked() then
        return
    end
    for frame, opts in pairs(tracked) do
        if JustLevelGamepad.Available() and frame.IsShown and frame:IsShown() then
            announce(frame, opts.isPopup and true or false, opts.passive and true or false)
        else
            withdraw(frame)
        end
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
    -- Passiveive HUD panes still pass isPopup to FrameShown so they join the
    -- LT/RT stack; SkipGamepadAutoFocus keeps them from stealing face buttons.
    local passive = opts.passive and true or false
    tracked[frame] = {
        isPopup = (opts.isPopup or passive) and true or false,
        passive = passive,
        scrollFrame = opts.scrollFrame,
        scrollBar = opts.scrollBar,
        onClose = opts.onClose,
        onFocus = opts.onFocus,
        onUnfocus = opts.onUnfocus,
        keepVisibleOnBack = opts.keepVisibleOnBack and true or false,
    }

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
        local info = tracked[self]
        self.justLevelScrollBar = info and info.scrollBar
        focusScroll(self, info and info.scrollFrame)
        showFooter(self)
        if info and info.onFocus then
            info.onFocus(self)
        end
    end

    frame.UnfocusGamepad = function(self)
        hideFooter(self)
        if GamepadScrollBarHint and GamepadScrollBarHint.Hide then
            callSecure(GamepadScrollBarHint.Hide, GamepadScrollBarHint)
        end
        local info = tracked[self]
        if info and info.onUnfocus then
            info.onUnfocus(self)
        end
    end

    frame.SmartNavigationCloseHandler = function(self)
        local info = tracked[self]
        if info and info.onClose then
            local handled = info.onClose(self)
            if handled then
                return true
            end
        end
        if info and info.keepVisibleOnBack then
            JustLevelGamepad.Hide(self)
            -- Stay on the LT/RT stack without reclaiming face buttons from a
            -- StaticPopup or the world.
            if info.passive and self.IsShown and self:IsShown() then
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
        callSecure(manager().DismissOnUnfocus, manager(), frame)
    end

    if not frame.justLevelGamepadShowHooked then
        frame.justLevelGamepadShowHooked = true
        frame:HookScript("OnShow", function(self)
            local info = tracked[self]
            if info and info.passive then
                JustLevelGamepad.Show(self, true, true)
            else
                JustLevelGamepad.Show(self, info and info.isPopup and true or false, false)
            end
        end)
        frame:HookScript("OnHide", function(self)
            JustLevelGamepad.Hide(self)
        end)
    end

    if frame.IsShown and frame:IsShown() and JustLevelGamepad.Available() then
        local info = tracked[frame]
        announce(frame, info.isPopup, info.passive)
    end
end

function JustLevelGamepad.Show(frame, isPopup, passive)
    if not frame or not JustLevelGamepad.Available() then
        return
    end
    local info = tracked[frame]
    if info then
        if isPopup ~= nil then
            info.isPopup = isPopup and true or false
        end
        if passive ~= nil then
            info.passive = passive and true or false
        end
    end
    announce(frame, isPopup and true or false, passive and true or false)
end

function JustLevelGamepad.Hide(frame)
    if not frame then
        return
    end
    withdraw(frame)
end

function JustLevelGamepad.Refresh(frame)
    if not frame or not JustLevelGamepad.Available() or not SmartNavigation then
        return
    end
    if manager().focusedFrame ~= frame then
        return
    end
    if SmartNavigation.RefreshButtonGroups then
        callSecure(SmartNavigation.RefreshButtonGroups, SmartNavigation)
    elseif SmartNavigation.HandlePanelOpen then
        callSecure(SmartNavigation.HandlePanelOpen, SmartNavigation, frame)
    end
    if SmartNavigation.GetCurrentButton and not SmartNavigation:GetCurrentButton() then
        if SmartNavigation.SelectFirstButton then
            callSecure(SmartNavigation.SelectFirstButton, SmartNavigation)
        end
    end
end

-- Prompted-binding Lua is insecure. Button:Click on a SecureHandler-wrapped
-- SecureActionButton fails with incomplete 'header' frame handle. Drive the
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

do
    local function clearRegistered()
        for key in pairs(registered) do
            registered[key] = nil
        end
    end

    if type(CreateFrame) == "function" then
        local syncFrame = CreateFrame("Frame")
        if syncFrame and syncFrame.RegisterEvent and syncFrame.SetScript then
            syncFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
            pcall(syncFrame.RegisterEvent, syncFrame, "INPUT_DEVICE_INTERFACE_TRANSITION")
            syncFrame:SetScript("OnEvent", function(_, event)
                if event == "INPUT_DEVICE_INTERFACE_TRANSITION" then
                    clearRegistered()
                    if C_Timer and C_Timer.After then
                        C_Timer.After(0, JustLevelGamepad.Sync)
                    else
                        JustLevelGamepad.Sync()
                    end
                else
                    JustLevelGamepad.Sync()
                end
            end)
        end
    end
end
