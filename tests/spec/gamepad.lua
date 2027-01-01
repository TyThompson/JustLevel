-- Gamepad helpers.

function checkGamepad()
    check("gamepad helpers load", JustLevelGamepad ~= nil)
    check("gamepad stays quiet without Forever APIs", JustLevelGamepad.Available() == false)
    check("gamepad show is a no-op without APIs", JustLevelGamepad.Show({}) == nil)
    check("gamepad hide is a no-op without APIs", JustLevelGamepad.Hide({}) == nil)
    check("gamepad refresh is a no-op without APIs", JustLevelGamepad.Refresh({}) == nil)
    check("cycle targets needs the secure button", JustLevelGamepad.CycleTargets() == false)
    check("use quest item needs a visible Items row", JustLevelGamepad.UseQuestItem() == false)
    local gamepadFile = io.open("JustLevelGamepad.lua", "r")
    local gamepadSource = gamepadFile:read("*a")
    gamepadFile:close()
    check("does not call FrameShown (avoids SetPreferredGamepadInteractTarget taint)",
        gamepadSource:find("FrameShown", 1, true) == nil
            or (gamepadSource:find("FrameShown", 1, true) ~= nil
                and gamepadSource:find("mgr.FrameShown", 1, true) == nil
                and gamepadSource:find(":FrameShown", 1, true) == nil))
    check("does not call FrameHidden",
        gamepadSource:find("mgr.FrameHidden", 1, true) == nil
            and gamepadSource:find(":FrameHidden", 1, true) == nil)
    check("does not create PromptedBindingFooter",
        gamepadSource:find("CreatePromptedBindingFooter", 1, true) == nil)
    check("does not ActivateBindingGroup or ShowAndActivateBindings",
        gamepadSource:find("ShowAndActivateBindings", 1, true) == nil
            and gamepadSource:find("ActivateBindingGroup", 1, true) == nil)
    check("Ignore marks frames through securecall",
        gamepadSource:find("callSecure(SmartNavigation_MarkFrameIgnored, frame)", 1, true) ~= nil)
    check("Ignore waits for combat to end", (function()
        local savedMark, savedLock, savedCreate = SmartNavigation_MarkFrameIgnored, InCombatLockdown, CreateFrame
        local marked, locked, wait = 0, true, {}
        SmartNavigation_MarkFrameIgnored = function() marked = marked + 1 end
        InCombatLockdown = function() return locked end
        CreateFrame = function()
            wait.SetScript = function(self, _, fn) self.fn = fn end
            wait.RegisterEvent = function(self, event) self.event = event end
            wait.UnregisterEvent = function() end
            return wait
        end
        JustLevelGamepad.Ignore({})
        local held = marked == 0 and wait.event == "PLAYER_REGEN_ENABLED"
        locked = false
        if wait.fn then wait.fn(wait) end
        SmartNavigation_MarkFrameIgnored, InCombatLockdown, CreateFrame = savedMark, savedLock, savedCreate
        return held and marked == 1
    end)())
    check("file docs the Hide/DeactivateBinding stack",
        gamepadSource:find("SetPreferredGamepadInteractTarget", 1, true) ~= nil
            and gamepadSource:find("DeactivateBinding", 1, true) ~= nil
            and gamepadSource:find("SetUIFocusState", 1, true) ~= nil)

    do
        local clicked, usedClick = {}, false
        local attrs = {
            count = 2,
            index = 1,
            useOnKeyDown = false,
            name1 = "Boar",
            name2 = "Wolf",
            fresh2 = "/targetexact Wolf",
            keep2 = "/targetexact Wolf",
            macrotext = "/targetexact Boar",
        }
        _G.JustLevelCycleTarget = {
            GetAttribute = function(_, key)
                return attrs[key]
            end,
            SetAttribute = function(_, key, value)
                attrs[key] = value
            end,
            GetScript = function()
                return nil
            end,
            Click = function()
                usedClick = true
            end,
        }
        function SecureActionButton_OnClick(button, inputButton, down, isKeyPress, isSecureAction)
            clicked[#clicked + 1] = {
                button = button,
                inputButton = inputButton,
                down = down and true or false,
                isKeyPress = isKeyPress and true or false,
                isSecureAction = isSecureAction and true or false,
            }
        end
        local ok = JustLevelGamepad.CycleTargets()
        check("cycle targets drives SecureActionButton_OnClick", ok and #clicked == 1 and clicked[1].button == _G.JustLevelCycleTarget)
        check("cycle targets fires the release edge", clicked[1] and clicked[1].down == false and clicked[1].isKeyPress == true)
        check("cycle targets does not Button:Click the secure header", usedClick == false)
        check("cycle targets advances the secure row", attrs.index == 2 and attrs.macrotext == "/targetexact Wolf")
        _G.JustLevelCycleTarget = nil
        SecureActionButton_OnClick = nil

        local itemClicks = 0
        usedClick = false
        _G.JustLevelTargetItem1 = {
            IsShown = function()
                return false
            end,
            IsVisible = function()
                return false
            end,
            GetScript = function()
                return nil
            end,
            Click = function()
                usedClick = true
            end,
        }
        _G.JustLevelTargetItem2 = {
            IsShown = function()
                return true
            end,
            IsVisible = function()
                return false
            end,
            GetScript = function()
                return nil
            end,
            Click = function()
                usedClick = true
            end,
        }
        function SecureActionButton_OnClick()
            itemClicks = itemClicks + 1
        end
        check("a shown Items row under a hidden Targets pane does not use", JustLevelGamepad.UseQuestItem() == false and itemClicks == 0)
        _G.JustLevelTargetItem2.IsVisible = function()
            return true
        end
        function SecureActionButton_OnClick(button)
            if button == _G.JustLevelTargetItem2 then
                itemClicks = itemClicks + 1
            end
        end
        check("use quest item drives SecureActionButton_OnClick", JustLevelGamepad.UseQuestItem() == true and itemClicks == 1)
        check("use quest item does not Button:Click", usedClick == false)
        _G.JustLevelTargetItem1 = nil
        _G.JustLevelTargetItem2 = nil
        SecureActionButton_OnClick = nil
    end

    InputUtil = {
        IsGamepadUIEnabled = function()
            return true
        end,
    }
    GamepadMode = {
        FrameControlsManager = {},
    }
    SmartNavigation = {}

    local frame = {
        hooks = {},
        visible = true,
        HookScript = function(self, script, fn)
            self.hooks[script] = fn
        end,
        IsShown = function(self)
            return self.visible
        end,
        Hide = function(self)
            self.visible = false
        end,
    }
    JustLevelGamepad.Wire(frame, {
        footerName = "TestFooter",
        keepVisibleOnBack = true,
        isPopup = true,
    })
    check("gamepad wires once", frame.justLevelGamepadWired == true)
    check("gamepad is available with Forever stubs", JustLevelGamepad.Available() == true)
    check("wire does not set returnToPlayerControl", frame.returnToPlayerControl == nil)
    check("wire does not set FrameControlManagerGroup", frame.FrameControlManagerGroup == nil)
    check("focus and unfocus are safe no-ops", frame:FocusGamepad() == nil and frame:UnfocusGamepad() == nil)
    check("keepVisibleOnBack close does not hide", frame:SmartNavigationCloseHandler() == true and frame.visible == true)

    local closing = {
        visible = true,
        Hide = function(self)
            self.visible = false
        end,
    }
    JustLevelGamepad.Wire(closing, {})
    check("default close hides the frame", closing:SmartNavigationCloseHandler() == true and closing.visible == false)

    JustLevelGamepad.Wire(frame, {})
    check("gamepad wire is idempotent", frame.FocusGamepad ~= nil)

    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the quest log wires for gamepad", ui:find('JustLevelGamepad.Wire(pane', 1, true) ~= nil)
    check("the targets window wires for gamepad", ui:find('JustLevelGamepad.Wire(targetPane', 1, true) ~= nil)
    check("the guide window wires for gamepad", ui:find('JustLevelGamepad.Wire(picker', 1, true) ~= nil)
    check("the quest menu wires for gamepad", ui:find('JustLevelGamepad.Wire(questMenu', 1, true) ~= nil)
    check("quest and target panes do not add footer function binds",
        ui:find("JustLevelGamepad.CycleTargets,", 1, true) == nil
            and ui:find("JustLevelGamepad.UseQuestItem,", 1, true) == nil)
    check("settings dropdowns step under gamepad instead of SetupMenu open",
        ui:find("function gamepadUiOn()", 1, true) ~= nil
            and ui:find("if gamepadUiOn() then", 1, true) ~= nil
            and ui:find("stepChoice()", 1, true) ~= nil)
    check("settings dropdowns do not fall back to shared legacy lists",
        ui:find("UIDropDownMenu", 1, true) == nil
            and ui:find('dropdown:HookScript("OnClick"', 1, true) == nil)
    check("UnfocusGamepad does not call scroll-bar hint Hide",
        gamepadSource:find("GamepadScrollBarHint.Hide", 1, true) == nil
            and gamepadSource:find("callSecure(GamepadScrollBarHint", 1, true) == nil)

    InputUtil = nil
    GamepadMode = nil
    SmartNavigation = nil
end
checkGamepad()
