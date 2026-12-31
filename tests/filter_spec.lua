-- Run from the repo root: lua5.1 tests/filter_spec.lua
-- Each spec file shares one Lua state and builds on the ones before it (stubs and
-- shared helpers such as toc, human, hasId, and alongX), so keep this order.

dofile("tests/helper.lua")

local specs = {
    "filter",
    "extra",
    "professions",
    "guides",
    "class",
    "ui",
    "dungeons",
    "attune",
    "keys",
    "reps",
    "transmogs",
    "legendary",
    "objectives",
    "sections",
    "routing",
    "questie_auto",
    "quest_announce",
    "toc",
    "gazette",
    "version",
    "gamepad",
    "path",
    "easyfind",
    "data",
    "tooltips",
    "flights",
    "quest_pane",
    "party_share",
    "travel",
}

for i = 1, #specs do
    dofile("tests/spec/" .. specs[i] .. ".lua")
end

local fails = failures()
if fails > 0 then
    io.write(string.format("%d failed\n", fails))
    os.exit(1)
end
io.write("all passed\n")
