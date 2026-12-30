local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- One column per cut and one row per view: check3d klint_cloth <slot> <first> [last] [body] [arms].
local slot, first = assert(arg[3], "Expected a slot such as top, coat or dress"), assert(tonumber(arg[4]))
local last, body = tonumber(arg[5] or first), tonumber(arg[6] or 1)
assert(first >= 2 and last >= first and last <= assert(Look.limits[slot], slot))

-- Yaw, tilt, target height and distance. A positive tilt looks up into the openings.
local upper = {
    {0.25, 0, 1.18, 12.5}, {2.9, 0, 1.18, 12.5}, {0.45, 50, 1.12, 11},
    {1.15, 0, 1.14, 15, speed = 5.8, lead = 80}, {0.55, 0, 0.74, 14.5, seated = true},
}
local lower = {
    {0.25, 0, 0.64, 17}, {2.9, 0, 0.64, 17}, {0.45, 50, 0.52, 14},
    {1.15, 0, 0.66, 17, speed = 5.8, lead = 80}, {0.55, 0, 0.52, 14.5, seated = true},
}
local arms = {
    {0.35, 35, 1.16, 9}, {2.8, 0, 1.18, 9}, {0.9, 10, 1.16, 9.5, speed = 1.5, lead = 80},
    {1.15, 0, 1.12, 10.5, speed = 7.2, lead = 80}, {-0.34, 0, 1.3, 10, wave = 1.1}, {-0.6, 40, 1.2, 9, wave = 1.1},
}
local below = {bottom = true, skirt = true, dress = true, briefs = true, swimBottom = true, shoeCut = true, shorts = true, swim = true}
local closeup = arg[7] == "arms"
local views = closeup and arms or below[slot] and lower or upper

local columns, rows = last - first + 1, #views
window.open(math.max(620, columns * 250), rows * 300, "Klint", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
local renderer = Renderer.new(1024, require("engine.client.shader"))

Studio.sheet(renderer, ("klint-%s-%d-%d%s"):format(slot, first, body, closeup and "-arms" or ""), columns, rows, function(p, i)
    local look, view = Look.neutral(), views[math.ceil(i / columns)]
    look.body, look.hair, look.outfit, look.trousers, look.shoes = body, 59, 8, 8, 4
    look.top, look.bottom = 20, 26
    if slot == "bra" then look.top = 1 end
    if slot == "briefs" then look.bottom = 1 end
    if slot:find("swim") then
        look.top, look.bottom, look.shoes = 1, 1, 1
        look.swimTop, look.swimBottom = slot == "swim" and 1 or 18, slot == "swim" and 1 or 34
    end
    look[slot] = first + (i - 1) % columns
    p.yaw, p.tilt, p.id = view[1], math.rad(view[2]), 1
    p.speed, p.lead = view.speed or 0, view.lead
    p.state.look, p.state.walk, p.state.sitting = Look.encode(look), 1, view.seated
    p.state.wave = view.wave or 0
    local scale = body == 1 and 1.06 or 1
    return view[4] * scale, view[3] * scale, 3
end)
print(("PASS klint_cloth | %s %d-%d, body %d"):format(slot, first, last, body))
