-- Gamepad helpers.

function checkGamepad()
    check("gamepad helpers load", JustLevelGamepad ~= nil)
    check("gamepad stays quiet without Forever APIs", JustLevelGamepad.Available() == false)
    check("gamepad show is a no-op without APIs", JustLevelGamepad.Show({}) == nil)
    check("gamepad hide is a no-op without APIs", JustLevelGamepad.Hide({}) == nil)
    check("gamepad refresh is a no-op without APIs", JustLevelGamepad.Refresh({}) == nil)
    check("cycle targets needs the secure button", JustLevelGamepad.CycleTargets() == false)
    check("use quest item needs the item button", JustLevelGamepad.UseQuestItem() == false)
    local gamepadFile = io.open("JustLevelGamepad.lua", "r")
    local gamepadSource = gamepadFile:read("*a")
    gamepadFile:close()
    check("FrameShown runs through securecall so Edit Mode stays untainted",
        gamepadSource:find("callSecure(mgr.FrameShown, mgr, frame", 1, true) ~= nil)
    check("FrameHidden runs through securecall",
        gamepadSource:find("callSecure(mgr.FrameHidden, mgr, frame)", 1, true) ~= nil)
    check("binding footers activate through securecall",
        gamepadSource:find("callSecure(footer.ShowAndActivateBindings, footer)", 1, true) ~= nil
            and gamepadSource:find("callSecure(footer.HideAndDeactivateBindings, footer)", 1, true) ~= nil)
    check("Ignore marks frames through securecall",
        gamepadSource:find("callSecure(SmartNavigation_MarkFrameIgnored, frame)", 1, true) ~= nil)
    check("gamepad syncs after combat and style switches",
        gamepadSource:find('RegisterEvent("PLAYER_REGEN_ENABLED")', 1, true) ~= nil
            and gamepadSource:find("INPUT_DEVICE_INTERFACE_TRANSITION", 1, true) ~= nil
            and gamepadSource:find("function JustLevelGamepad.Sync()", 1, true) ~= nil)
    check("footer docs warn against function PromptedBindings",
        gamepadSource:find("SetPreferredGamepadInteractTarget", 1, true) ~= nil
            and gamepadSource:find("requiresBindingGroup", 1, true) ~= nil)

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
        _G.JustLevelItemButton = {
            IsShown = function()
                return true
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
        check("use quest item drives SecureActionButton_OnClick", JustLevelGamepad.UseQuestItem() == true and itemClicks == 1)
        check("use quest item does not Button:Click", usedClick == false)
        _G.JustLevelItemButton = nil
        SecureActionButton_OnClick = nil
    end

    local shown, hidden, focused, skipped = {}, {}, nil, {}
    InputUtil = {
        IsGamepadUIEnabled = function()
            return true
        end,
    }
    GamepadMode = {
        FrameControlsManager = {
            focusedFrame = nil,
            SkipGamepadAutoFocus = function(_, frame)
                skipped[#skipped + 1] = frame
                frame.skipGamepadAutoFocus = true
            end,
            FrameShown = function(_, frame, isPopup)
                shown[#shown + 1] = {
                    frame = frame,
                    isPopup = isPopup and true or false,
                    skipped = frame.skipGamepadAutoFocus and true or false,
                }
                focused = frame
                GamepadMode.FrameControlsManager.focusedFrame = frame
            end,
            FrameHidden = function(_, frame)
                hidden[#hidden + 1] = frame
                if focused == frame then
                    focused = nil
                    GamepadMode.FrameControlsManager.focusedFrame = nil
                end
            end,
            DismissOnUnfocus = function(_, frame)
                frame.dismissOnUnfocus = true
            end,
        },
    }
    local footer = {
        prompts = {},
        AddStandardSelectPrompt = function(self)
            self.prompts[#self.prompts + 1] = "select"
        end,
        AddStandardBackPrompt = function(self)
            self.prompts[#self.prompts + 1] = "back"
        end,
        AddPromptedBinding = function(self, binding)
            self.prompts[#self.prompts + 1] = binding
        end,
        Finalize = function() end,
        ShowAndActivateBindings = function(self)
            self.active = true
        end,
        HideAndDeactivateBindings = function(self)
            self.active = false
        end,
    }
    GamepadSharedUtility = {
        CreatePromptedBindingFooter = function()
            return footer
        end,
        CreatePromptedBinding = function(key, fn, label)
            return { key = key, fn = fn, label = label, AddCondition = function() end, SetVisibilityType = function() end }
        end,
    }
    local selected = false
    SmartNavigation = {
        SetScrollFrameForFrame = function() end,
        SelectFirstButton = function()
            selected = true
        end,
        RefreshButtonGroups = function()
            selected = "refresh"
        end,
        GetCurrentButton = function()
            return true
        end,
    }
    GAMEPAD_FACE_LEFT = "PADLSHOULDER"
    GAMEPAD_FACE_TOP = "PADY"

    local frame = {
        hooks = {},
        visible = true,
        HookScript = function(self, script, fn)
            self.hooks[script] = fn
        end,
        IsShown = function(self)
            return self.visible
        end,
    }
    JustLevelGamepad.Wire(frame, {
        footerName = "TestFooter",
        keepVisibleOnBack = true,
        isPopup = true,
        setupFooter = function(built)
            built:AddPromptedBinding("extra")
        end,
    })
    check("gamepad wires once", frame.justLevelGamepadWired == true)
    check("gamepad shares a focus group", frame.FrameControlManagerGroup == "JustLevel")
    check("gamepad keeps the window when B backs out", frame.returnToPlayerControl == true)
    check("gamepad marks popups for dismiss", frame.dismissOnUnfocus == true)
    check("gamepad footer has select and back", footer.prompts[1] == "select" and footer.prompts[#footer.prompts] == "back")
    check("gamepad footer keeps custom prompts", footer.prompts[2] == "extra")
    check("gamepad is available with Forever stubs", JustLevelGamepad.Available() == true)

    frame.hooks.OnShow(frame)
    check("gamepad registers a shown popup", #shown == 1 and shown[1].frame == frame and shown[1].isPopup == true)
    check("a focusing popup does not skip autofocus", shown[1].skipped == false and #skipped == 0)
    frame:FocusGamepad()
    check("gamepad focus shows the footer", footer.active == true and selected == true)
    JustLevelGamepad.Refresh(frame)
    check("gamepad refresh rebuilds navigation", selected == "refresh")
    frame:UnfocusGamepad()
    check("gamepad unfocus hides the footer", footer.active == false)
    check("gamepad close drops focus without hiding", frame:SmartNavigationCloseHandler() == true and #hidden == 1 and hidden[1] == frame)

    local hud = {
        hooks = {},
        visible = true,
        HookScript = function(self, script, fn)
            self.hooks[script] = fn
        end,
        IsShown = function(self)
            return self.visible
        end,
    }
    JustLevelGamepad.Wire(hud, {
        footerName = "HudFooter",
        passive = true,
        keepVisibleOnBack = true,
    })
    hud.hooks.OnShow(hud)
    check("a hud pane skips autofocus", #skipped == 1 and skipped[1] == hud)
    check("a hud pane still joins the focus stack", shown[#shown].frame == hud and shown[#shown].isPopup == true and shown[#shown].skipped == true)
    check("a hud pane is not dismissed on unfocus", hud.dismissOnUnfocus ~= true)
    local shownBeforeBack = #shown
    local hiddenBeforeBack = #hidden
    check("hud back stays on the stack without stealing focus",
        hud:SmartNavigationCloseHandler() == true
            and #hidden == hiddenBeforeBack + 1
            and #shown == shownBeforeBack + 1
            and shown[#shown].skipped == true)

    JustLevelGamepad.Wire(frame, {})
    check("gamepad wire is idempotent", frame.FocusGamepad ~= nil)

    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the quest log wires for gamepad", ui:find('JustLevelGamepad.Wire(pane', 1, true) ~= nil)
    check("the targets window wires for gamepad", ui:find('JustLevelGamepad.Wire(targetPane', 1, true) ~= nil)
    check("the guide window wires for gamepad", ui:find('JustLevelGamepad.Wire(picker', 1, true) ~= nil)
    check("the quest menu wires for gamepad", ui:find('JustLevelGamepad.Wire(questMenu', 1, true) ~= nil)
    check("the quest log stays passive for gamepad", ui:find("passive = true", 1, true) ~= nil)
    check("quest rows answer gamepad select", ui:find("function row:OnSmartNavClick()", 1, true) ~= nil)
    check("quest and target panes do not add footer function binds",
        ui:find("CreatePromptedBinding(\n                        GAMEPAD_FACE_LEFT", 1, true) == nil
            and ui:find("JustLevelGamepad.CycleTargets,", 1, true) == nil
            and ui:find("JustLevelGamepad.UseQuestItem,", 1, true) == nil)
    check("settings dropdowns step under gamepad instead of SetupMenu open",
        ui:find("function gamepadUiOn()", 1, true) ~= nil
            and ui:find("if gamepadUiOn() then", 1, true) ~= nil
            and ui:find("stepChoice()", 1, true) ~= nil)

    InputUtil = nil
    GamepadMode = nil
    GamepadSharedUtility = nil
    SmartNavigation = nil
    GAMEPAD_FACE_LEFT = nil
    GAMEPAD_FACE_TOP = nil
end
checkGamepad()
