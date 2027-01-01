local loads = {}
local function loadRig(path)
    loads[#loads + 1] = path
    return {path = path}
end

-- Replace the garment files only in this module so the test also runs inside the client.
local read = assert(loadfile("games/linden/character/nightlife.lua"))
setfenv(read, setmetatable({require = require("tests.rig_double")(loadRig)}, {__index = _G}))
local Nightlife = read()
for _, body in ipairs({"", "other", 1, 2}) do
    assert(Nightlife.rig(body, 25) == nil)
end
for cut = 0, 48 do
    if cut ~= 25 and (cut < 38 or cut > 47) then
        assert(not Nightlife.names[cut] and not Nightlife.openings[cut])
        assert(Nightlife.rig("male", cut) == nil)
    end
end
assert(#loads == 0)

local names, count = {}, 0
for cut, title in pairs(Nightlife.names) do
    assert(cut == 25 or (cut >= 38 and cut <= 47))
    assert(title:find("%S") and not names[title])
    names[title], count = true, count + 1
    local depth = Nightlife.openings[cut]
    assert(depth >= 0 and depth < 0.3)
end
assert(count == 11)
for cut in pairs(Nightlife.openings) do assert(Nightlife.names[cut]) end
for index, body in ipairs({"male", "female"}) do
    local rig = Nightlife.rig(body, 25)
    assert(rig.path == "assets/characters/nightlife-" .. body .. ".glb")
    for cut = 38, 47 do assert(Nightlife.rig(body, cut) == rig) end
    assert(#loads == index)
end
assert(not Nightlife.rig("female", 26))
print("PASS nightlife | stable dress IDs, reserved gaps, one lazy library per body")
