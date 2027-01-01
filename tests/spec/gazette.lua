-- Gazette ships one combined story per CurseForge release.

local tocFile = io.open("JustLevel.toc", "r")
local toc = tocFile:read("*a")
tocFile:close()
local tocVersion = toc:match("## Version: ([^\r\n]+)")

local gazetteFile = io.open("GazetteProvider.lua", "r")
local gazette = gazetteFile:read("*a")
gazetteFile:close()

local versions = {}
for version in gazette:gmatch('%["version"%]%s*=%s*"([^"]+)"') do
    versions[#versions + 1] = version
end

check("Gazette newest version matches the toc", versions[1] == tocVersion)
check("Gazette still lists the shipped 2.0.110 story", (function()
    for i = 1, #versions do
        if versions[i] == "2.0.110" then
            return true
        end
    end
    return false
end)())
check("Gazette lists at least the first published story", versions[#versions] == "1.1.51")

local changelogFile = io.open("CHANGELOG.md", "r")
local changelog = changelogFile:read("*a")
changelogFile:close()
check("the changelog combined release section matches the toc",
    tocVersion ~= nil and changelog:find("## [" .. tocVersion .. "] - ", 1, true) ~= nil)
check("the changelog documents one Gazette story per CurseForge release",
    changelog:find("Addon Gazette shows one combined note per CurseForge release.", 1, true) ~= nil)

local function versionKey(version)
    local major, regular, minor = version:match("^(%d+)%.(%d+)%.(%d+)$")
    if not major then
        return nil
    end
    return tonumber(major) * 1000000 + tonumber(regular) * 1000 + tonumber(minor)
end

local lastRelease
local pipe = io.popen("git tag -l '*-release' --sort=-v:refname")
if pipe then
    for tag in pipe:lines() do
        local major, regular, minor = tag:match("^(%d+)%-(%d+)%-(%d+)%-release$")
        if major then
            lastRelease = major .. "." .. regular .. "." .. minor
            break
        end
    end
    pipe:close()
end

if lastRelease then
    local lastKey = versionKey(lastRelease)
    local tocKey = versionKey(tocVersion)
    local newer = 0
    for i = 1, #versions do
        local key = versionKey(versions[i])
        if key and lastKey and key > lastKey then
            newer = newer + 1
        end
    end
    if tocKey and lastKey and tocKey > lastKey then
        check("Gazette has one combined story since the last CurseForge release", newer == 1)
        check("that combined story is the current toc version", versions[1] == tocVersion)
    elseif tocKey and lastKey and tocKey == lastKey then
        check("a tagged toc keeps the shipped Gazette story", newer == 0 and versions[1] == tocVersion)
    end
    check("published Gazette history still includes the last release", (function()
        for i = 1, #versions do
            if versions[i] == lastRelease then
                return true
            end
        end
        return false
    end)())
end
