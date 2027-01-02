-- Settings header: release tag plus the last-updated date (TyGear shape).

local function formatDate()
    return { year = 2026, month = 11, day = 30 }
end

check("source checkout still shows a packager time", JustLevelUI.VersionHeader("@project-version@", "1764521231", formatDate) == "Version dev  |  11-30-2026")
check("unpacked source shows the stamped date", JustLevelUI.VersionHeader("@project-version@", "@project-timestamp@", formatDate, "2026-11-30") == "Version dev  |  11-30-2026")
check("blank version without a date stays dev", JustLevelUI.VersionHeader("  ", "@project-timestamp@", formatDate) == "Version dev")
check("missing version without a date stays dev", JustLevelUI.VersionHeader(nil, nil, formatDate) == "Version dev")
check("unreplaced date token is omitted", JustLevelUI.VersionHeader("  1-2-3-release  ", "@project-timestamp@", formatDate) == "Version 1-2-3-release")
check("missing date leaves the version", JustLevelUI.VersionHeader("1-2-3-release", nil, formatDate) == "Version 1-2-3-release")
check("bad timestamp leaves the version", JustLevelUI.VersionHeader("1-2-3-release", "not-a-time", formatDate) == "Version 1-2-3-release")
check("zero timestamp leaves the version", JustLevelUI.VersionHeader("1-2-3-release", "0", formatDate) == "Version 1-2-3-release")
check("no date formatter leaves the version", JustLevelUI.VersionHeader("1-2-3-release", "1764521231", nil) == "Version 1-2-3-release")
check("incomplete date parts leave the version", JustLevelUI.VersionHeader("1-2-3-release", "1764521231", function() return {} end) == "Version 1-2-3-release")
check("version and local date", JustLevelUI.VersionHeader("1-2-3-release", "1764521231", formatDate) == "Version 1-2-3-release  |  11-30-2026")
check("month-day-year is zero-padded", JustLevelUI.VersionHeader("1-2-3-release", "1764521231", function()
    return { year = 2026, month = 1, day = 5 }
end) == "Version 1-2-3-release  |  01-05-2026")
check("packager time wins over the stamped date", JustLevelUI.VersionHeader("1-2-3-release", "1764521231", formatDate, "2020-01-01") == "Version 1-2-3-release  |  11-30-2026")
check("release with no packager time uses the stamped date", JustLevelUI.VersionHeader("1-2-3-release", "@project-timestamp@", formatDate, "2026-11-30") == "Version 1-2-3-release  |  11-30-2026")
check("stored date stays year-month-day", JustLevelUI.UpdatedDate("1764521231", function()
    return { year = 2026, month = 1, day = 5 }
end) == "2026-01-05")
check("a calendar date is used as written", JustLevelUI.UpdatedDate("2026-11-30") == "2026-11-30")
check("header date is month-day-year", JustLevelUI.MonthDayYear("2026-11-30") == "11-30-2026")
check("an impossible month is ignored", JustLevelUI.UpdatedDate("2026-13-01") == nil)
check("the packager token is not a date", JustLevelUI.UpdatedDate("@project-timestamp@") == nil)
check("missing metadata reads as dev", JustLevelUI.AddonVersion() == "dev")
check("the pane version stays hidden when the option is off", JustLevelUI.PaneVersionText(false, "1.1.83") == nil)
check("the pane version shows the TOC version when the option is on", JustLevelUI.PaneVersionText(true, "1.1.83") == "1.1.83")
check("a blank pane version stays dev", JustLevelUI.PaneVersionText(true, "  ") == "dev")
check("a packager pane version stays dev", JustLevelUI.PaneVersionText(true, "@project-version@") == "dev")
check("debug dump version uses a colon", JustLevelFilter.DebugVersionLine("1.0.7") == "Version: 1.0.7")
check("blank dump version stays dev", JustLevelFilter.DebugVersionLine("  ") == "Version: dev")
check("packager dump version stays dev", JustLevelFilter.DebugVersionLine("@project-version@") == "Version: dev")
check("debug report pulls the addon version helper", (function()
    local previous = JustLevelUI.AddonVersion
    JustLevelUI.AddonVersion = function()
        return "1.0.7"
    end
    local text = JustLevelFilter.DebugReport({ ms = 1 })
    JustLevelUI.AddonVersion = previous
    return string.find(text, "Version: 1.0.7\n", 1, true) ~= nil
end)())

do
    local uiFile = io.open("JustLevelUI.lua", "r")
    local ui = uiFile:read("*a")
    uiFile:close()
    local stamped = ui:match('JustLevelUI%.VersionHeader%(JustLevelUI%.AddonVersion%(%), updated, date, "(%d%d%d%d%-%d%d%-%d%d)"%) %-%- justlevel%-source%-updated')
    check("stamped source date is present", stamped ~= nil)
    if stamped then
        local pipe = io.popen('TZ=America/New_York git log -1 --date=format-local:%Y-%m-%d --format=%cd')
        local headDate = pipe and pipe:read("*l") or nil
        if pipe then
            pipe:close()
        end
        check("stamped source date matches the latest commit in Eastern time", stamped == headDate)
    end
    check("options header creates the version line", ui:find('versionText:SetText(JustLevelUI.AddonVersionLabel())', 1, true) ~= nil)
    check("the quest pane draws the version in the bottom left",
        ui:find('pane.versionText:SetPoint("BOTTOMLEFT", pane, "BOTTOMLEFT", 8, 4)', 1, true) ~= nil
        and ui:find('placeCheck(tracing, "Show version on Quest Pane", "showPaneVersion"', 1, true) ~= nil)
    check("the pane version option starts off", (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find("showPaneVersion = false", 1, true) ~= nil
    end)())
    check("automatic party share starts off", (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find("autoShare = false", 1, true) ~= nil
    end)())
    check("TomTom waypoint starts on", (function()
        local mainFile = io.open("JustLevel.lua", "r")
        local main = mainFile:read("*a")
        mainFile:close()
        return main:find("tomtomWaypoint = true", 1, true) ~= nil
    end)())
    check("options title leaves room for the version line", ui:find('title:SetPoint("RIGHT", versionText, "LEFT", -12, 0)', 1, true) ~= nil)
    local tocFile = io.open("JustLevel.toc", "r")
    local toc = tocFile:read("*a")
    tocFile:close()
    local tocVersion = toc:match("## Version: ([^\r\n]+)")
    check("dump helper matches the toc version field",
        tocVersion ~= nil and JustLevelFilter.DebugVersionLine(tocVersion) == "Version: " .. tocVersion)
end
