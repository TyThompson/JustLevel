-- Toc load order, dependencies, and key bindings.

checkRouteStops()

check("questie and pathing addons are optional", toc:find("## OptionalDeps: Questie, EasyFind, EasyFind_GPS, ShortestPathForever, PathLab, ZugZugGo, WaypointUI, TomTom", 1, true) ~= nil)
check("questiedb is required; trace companion is not", (toc:match("## Dependencies: ([^\r\n]+)") or "") == "QuestieDB")
check("main toc does not list JustLevelTrace as a dependency", not toc:find("JustLevelTrace", 1, true))
check("the toc carries a dotted development version", toc:find("## Version: 2.0.114", 1, true) ~= nil)
check("the addon list groups JustLevel under Quests", toc:find("## Category: Quests\n", 1, true) ~= nil)
check("Quests category headers translate with Questie's locale lines", (function()
    local locales = {
        { "deDE", "Quests" },
        { "esES", "Misiones" },
        { "esMX", "Misiones" },
        { "frFR", "Quêtes" },
        { "itIT", "Missioni" },
        { "koKR", "퀘스트" },
        { "ptBR", "Missões" },
        { "ruRU", "Задания" },
        { "zhCN", "任务" },
        { "zhTW", "任務" },
    }
    for i = 1, #locales do
        local line = "## Category-" .. locales[i][1] .. ": " .. locales[i][2] .. "\n"
        if not toc:find(line, 1, true) then
            return false
        end
    end
    return toc:find("## Category: Quests\n", 1, true) < toc:find("## Category-deDE: Quests\n", 1, true)
end)())
check("main toc only saves JustLevelDB", toc:find("## SavedVariables: JustLevelDB\n", 1, true) ~= nil)
check("trace companion depends on JustLevel and owns JustLevelTraceDB", (function()
    local companion = io.open("JustLevelTrace/JustLevelTrace.toc", "r")
    if not companion then
        return false
    end
    local text = companion:read("*a")
    companion:close()
    return text:find("## Dependencies: JustLevel\n", 1, true) ~= nil
        and text:find("## SavedVariables: JustLevelTraceDB", 1, true) ~= nil
        and text:find("## Version: 2.0.114", 1, true) ~= nil
        and text:find("## Category:", 1, true) == nil
        and text:find("## Category-", 1, true) == nil
end)())
check("Gazette provider loads once before gameplay modules", (function()
    local gazetteAt = toc:find("\nGazetteProvider.lua\n", 1, true)
    local filterAt = toc:find("\nJustLevelFilter.lua\n", 1, true)
    return gazetteAt ~= nil
        and filterAt ~= nil
        and gazetteAt < filterAt
        and select(2, toc:gsub("\nGazetteProvider%.lua\n", "\n")) == 1
end)())
check("Gazette stays optional via X-AddonGazette marker", toc:find("## X-AddonGazette: 1\n", 1, true) ~= nil)
check("easyfind discovery loads with the addon", toc:find("\nJustLevelEasyFind.lua\n", 1, true) ~= nil)
check("easyfind discovery loads after the UI", (function()
    local uiAt = toc:find("\nJustLevelUI.lua\n", 1, true)
    local easyAt = toc:find("\nJustLevelEasyFind.lua\n", 1, true)
    local mainAt = toc:find("\nJustLevel.lua\n", 1, true)
    return uiAt and easyAt and mainAt and uiAt < easyAt and easyAt < mainAt
end)())
check("party quest share loads after the main file", (function()
    local mainAt = toc:find("\nJustLevel.lua\n", 1, true)
    local shareAt = toc:find("\nJustLevelPartyShare.lua\n", 1, true)
    return mainAt and shareAt and mainAt < shareAt
end)())
check("the toc carries the packager update timestamp", toc:find("## X-JustLevel-Updated: @project-timestamp@", 1, true) ~= nil)
check("display ids load with the addon", toc:find("\nJustLevelDisplays.lua\n", 1, true) ~= nil)
check("gamepad support loads with the addon", toc:find("\nJustLevelGamepad.lua\n", 1, true) ~= nil)
check("gamepad support loads before the UI", (function()
    local gamepadAt = toc:find("\nJustLevelGamepad.lua\n", 1, true)
    local uiAt = toc:find("\nJustLevelUI.lua\n", 1, true)
    return gamepadAt and uiAt and gamepadAt < uiAt
end)())
check("pathing loads with the addon", toc:find("\nJustLevelPath.lua\n", 1, true) ~= nil)
check("the pathing arrow loads with the addon", toc:find("\nJustLevelArrow.lua\n", 1, true) ~= nil)
check("flight paths load with the addon", toc:find("\nJustLevelFlights.lua\n", 1, true) ~= nil)
check("travel loads after flights and before the quest data", (function()
    local flightsAt = toc:find("\nJustLevelFlights.lua\n", 1, true)
    local travelAt = toc:find("\nJustLevelTravel.lua\n", 1, true)
    local hearthAt = toc:find("\nJustLevelHearth.lua\n", 1, true)
    local dataAt = toc:find("\nJustLevelData.lua\n", 1, true)
    return flightsAt and travelAt and hearthAt and dataAt
        and flightsAt < travelAt and travelAt < hearthAt and hearthAt < dataAt
end)())
check("lockbox minimap dots load after the quest data", (function()
    local dataAt = toc:find("\nJustLevelData.lua\n", 1, true)
    local lockAt = toc:find("\nJustLevelLockboxes.lua\n", 1, true)
    local tipAt = toc:find("\nJustLevelTooltips.lua\n", 1, true)
    return dataAt and lockAt and tipAt and dataAt < lockAt and lockAt < tipAt
end)())
check("drop-chance tooltips load after the quest data", (function()
    local dataAt = toc:find("\nJustLevelData.lua\n", 1, true)
    local tipAt = toc:find("\nJustLevelTooltips.lua\n", 1, true)
    local mainAt = toc:find("\nJustLevel.lua\n", 1, true)
    return dataAt and tipAt and mainAt and dataAt < tipAt and tipAt < mainAt
end)())
check("the binding file stays out of the toc", not toc:find("Bindings.xml", 1, true))

function checkRecalcBinding()
    local bindingsFile = io.open("Bindings.xml", "r")
    local bindings = bindingsFile:read("*a")
    bindingsFile:close()
    local bindingsCode = bindings:gsub("<!%-%-[^>]*%-%->", "")
    local _, bindingCategories = bindingsCode:gsub('category="BINDING_HEADER_JUSTLEVEL"', "")
    check("the recalc binding is in the JustLevel category", bindingsCode:find('<Binding name="JUSTLEVEL_RECALCULATE" category="BINDING_HEADER_JUSTLEVEL">', 1, true) ~= nil)
    check("both keys use the JustLevel category global", bindingCategories == 2)
    check("the category is not a raw HEADER_ token", not bindingsCode:find("header=", 1, true) and not bindingsCode:find('category="HEADER_JUSTLEVEL"', 1, true) and not bindingsCode:find("BINDING_HEADER_HEADER_", 1, true))
    check("the recalc binding presses JustLevelBindingRecalculate", bindings:find("JustLevelBindingRecalculate();", 1, true) ~= nil)

    local mainFile = io.open("JustLevel.lua", "r")
    local main = mainFile:read("*a")
    mainFile:close()
    check("the key bindings menu names JustLevel", main:find('_G["BINDING_HEADER_JUSTLEVEL"] = "JustLevel"', 1, true) ~= nil)
    check("the key bindings menu names the recalc key", main:find('_G["BINDING_NAME_JUSTLEVEL_RECALCULATE"] = "Recalculate route"', 1, true) ~= nil)
    check("the binding handler is global", main:find("function JustLevelBindingRecalculate()", 1, true) ~= nil)
    check("slash recalc uses the binding action", main:find("JustLevel.Recalculate()", 1, true) ~= nil)
    check("cycle targets clicks the secure target button", bindings:find('<Binding name="CLICK JustLevelCycleTarget:LeftButton" category="BINDING_HEADER_JUSTLEVEL">', 1, true) ~= nil)
    check("the key bindings menu names cycle targets", main:find('_G["BINDING_NAME_CLICK JustLevelCycleTarget:LeftButton"] = "Cycle targets"', 1, true) ~= nil)

    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    check("the cycle button is the secure click target", ui:find('CreateFrame("Button", "JustLevelCycleTarget"', 1, true) ~= nil)
    check("the cycle button uses the shared click handler", ui:find("JustLevelFilter.CYCLE_TARGET_AFTER", 1, true) ~= nil)
    check("the cycle wrap pre-body returns a message", ui:find('SecureHandlerWrapScript(cycleButton, "OnClick", cycleButton, "return nil, true"', 1, true) ~= nil)
end
checkRecalcBinding()

check("shipped files leave Blizzard chat links, quest details, popups, and panels alone", (function()
    local scanned = 0
    for line in toc:gmatch("[^\r\n]+") do
        if not line:find("^#") and line:find("%.lua$") then
            local file = io.open((line:gsub("\\", "/")), "r")
            local text = file:read("*a")
            file:close()
            scanned = scanned + 1
            if text:find("function SetItemRef", 1, true) or text:find("[^%w_.:]SetItemRef%s*=[^=]") then
                return false
            end
            for _, name in ipairs({ "QuestLogPopupDetailFrame", "QuestMapFrame_OpenToQuestDetails",
                "QuestMapFrame_ShowQuestDetails", "QuestInfo_Display", "ToggleWorldMap(", "OpenMapToUserWaypoint(",
                "StaticPopup_Show", "StaticPopup_Hide", "StaticPopupDialogs", "UpdateBarsShown,", ".UpdateBarsShown",
                "ShowUIPanel", "HideUIPanel", "UIDropDownMenu_", "CloseDropDownMenus", "InterfaceOptionsFrame",
                "InterfaceOptions_AddCategory", "ChatFrameUtil.InsertLink", "ChatEdit_InsertLink" }) do
                if text:find(name, 1, true) then
                    return false
                end
            end
        end
    end
    return scanned > 10
end)())
