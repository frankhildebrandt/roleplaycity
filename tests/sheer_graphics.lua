local Look = require("games.linden.character.look")
local Sheer = require("games.linden.character.sheer")
local Studio = require("tests.studio")
window.open(1800, 1300, "Schimmern", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local strength, body, bra = tonumber(arg[3]), tonumber(arg[4]), tonumber(arg[5] or 5)
local views = {
    farben = {{17, 23, 0}, {17, 23}, {17, 17}, {17, 3, nil, 2.85}, {17, 23, nil, 0.85}, {23, 17}},
    regler = {{17, 23, 0}, {17, 23, 0.15}, {17, 23, 0.3}, {17, 23, 0.45}, {17, 23, 0.6}, {17, 23, 0.8}},
    drehen = {{17, 23, nil, 0.5}, {17, 23, nil, 1.1}, {17, 23, nil, 1.57}, {17, 23, nil, 2.1}, {17, 23, nil, 2.6}, {17, 23, nil, 3.14}},
}
local cases = views[arg[7] or "farben"]
Studio.sheet(renderer, "sheer-" .. (arg[7] or "farben") .. "-" .. body .. "-" .. bra .. "-" .. (arg[6] or 20), 3, 2, function(p, i)
    local shirt, dye, off, yaw = unpack(cases[i], 1, 4)
    Sheer.strength = off or strength
    local look = Look.neutral()
    look.body, look.outfit, look.top, look.topColor = body, 8, tonumber(arg[6] or 20), shirt
    look.bra, look.braColor, look.briefs, look.bottom = bra, dye, 5, 2
    p.yaw, p.id = yaw or 0.15, 1
    p.state.look = Look.encode(look)
    return 2.9, body == 1 and 1.33 or 1.23, 3
end)
print("PASS")
