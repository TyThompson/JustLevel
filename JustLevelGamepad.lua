-- WoW Forever gamepad helpers for JustLevel windows.
--
-- Forever's FrameControlsManager / InputBindingManager keep addon taint on
-- shownFrames and binding-set state. Registering JustLevel panes with
-- FrameShown/FrameHidden (even through securecallfunction) still put our
-- frames on that stack. Withdrawing them then ran:
--   SetUIFocusState → SmartNavigation:Hide → DeactivateBinding →
--   DeactivateBindingGroup → RemoveSet → UpdateInteractIcons →
--   SetPreferredGamepadInteractTarget (ADDON_ACTION_FORBIDDEN, blamed on
--   JustLevel). Same Forever class as WoWUIBugs #896.
--
-- #351 secured FrameShown/FrameHidden call sites; #353 dropped footer
-- function PromptedBindings. The Hide/DeactivateBinding stack remained while
-- we still announced. Do not register with FrameControlsManager or create
-- prompted binding footers. Mouse UI is unchanged. Cycle targets / use item
-- stay on keybinds and SecureActionButton clicks. SmartNavigation_MarkFrameIgnored
-- still runs through securecallfunction so chrome stays out of D-pad walks.

JustLevelGamepad = JustLevelGamepad or {}

local function manager()
    return GamepadMode and GamepadMode.FrameControlsManager
end

-- Blizzard manager APIs must run through securecallfunction when we touch them.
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

function JustLevelGamepad.Available()
    return InputUtil
        and InputUtil.IsGamepadUIEnabled
        and InputUtil.IsGamepadUIEnabled()
        and manager()
        and SmartNavigation
        and true
        or false
end

local pendingIgnore = {}
local ignoreWait

local function ignoreBlocked()
    local actions = C_RestrictedActions
    local kind = Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.Combat
    if actions and actions.IsAddOnRestrictionActive and kind then
        local ok, active = pcall(actions.IsAddOnRestrictionActive, kind)
        if ok and active then
            return true
        end
    end
    return InCombatLockdown and InCombatLockdown() and true or false
end

-- Smart Navigation's secure helper refuses this mark during combat and prints
-- an interface action blocked line. Hold the mark until combat ends.
function JustLevelGamepad.Ignore(frame)
    if frame and SmartNavigation_MarkFrameIgnored then
        if ignoreBlocked() then
            pendingIgnore[frame] = true
            if not ignoreWait and type(CreateFrame) == "function" then
                ignoreWait = CreateFrame("Frame")
                ignoreWait:SetScript("OnEvent", function(self)
                    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                    local waiting = pendingIgnore
                    pendingIgnore = {}
                    for each in pairs(waiting) do
                        JustLevelGamepad.Ignore(each)
                    end
                end)
            end
            if ignoreWait then
                ignoreWait:RegisterEvent("PLAYER_REGEN_ENABLED")
            end
            return
        end
        callSecure(SmartNavigation_MarkFrameIgnored, frame)
    end
end

-- No-op: we no longer announce to FrameControlsManager (see file header).
function JustLevelGamepad.Sync()
end

-- Wire marks chrome for Smart Navigation ignore lists and stores close hooks
-- for API compatibility. It does not FrameShown/FrameHidden or build a
-- PromptedBindingFooter — those paths poisoned InputBindingManager.
--
-- opts are accepted and ignored except onClose (kept on the frame for callers
-- that expect SmartNavigationCloseHandler).
function JustLevelGamepad.Wire(frame, opts)
    if not frame or frame.justLevelGamepadWired then
        return
    end
    opts = opts or {}
    frame.justLevelGamepadWired = true

    frame.FocusGamepad = function()
    end

    -- No-op: without FrameControlsManager registration Forever should not call these.
    frame.UnfocusGamepad = function()
    end

    frame.SmartNavigationCloseHandler = function(self)
        if opts.onClose then
            local handled = opts.onClose(self)
            if handled then
                return true
            end
        end
        if opts.keepVisibleOnBack then
            return true
        end
        if self.Hide then
            self:Hide()
        end
        return true
    end
end

-- No-op: registration removed (see file header).
function JustLevelGamepad.Show(frame, isPopup, passive)
end

-- No-op: registration removed (see file header).
function JustLevelGamepad.Hide(frame)
end

-- No-op without FrameControlsManager focus.
function JustLevelGamepad.Refresh(frame)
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
    for i = 1, 8 do
        local button = _G["JustLevelTargetItem" .. i]
        if not button then
            return false
        end
        if button.IsVisible and button:IsVisible() then
            return fireSecureAction(button)
        end
    end
    return false
end
