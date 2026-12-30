-- Show the two Corvane series together, in catalogue order and with their saved finishes.
local Corvane = require("games.linden.character.corvane")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1980, 1440, "Underboob", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function dress(look, slot, cut)
    local row = Corvane.cuts[slot][cut]
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, row.color, row.print
end

local function model(top, bra)
    local look = Look.neutral()
    look.body, look.skin, look.hair, look.bust = 2, 2, 9, 5
    look.outfit, look.trousers, look.socks, look.shoes = 8, 1, 4, 4
    look.bra, look.briefs = 17, 5
    if top then dress(look, "top", top) end
    if bra then dress(look, "bra", bra) end
    return look
end

Studio.sheet(renderer, "underboob-tops-front", 5, 4, function(p, i)
    p.id, p.yaw = 1, i % 2 == 0 and 0.24 or -0.18
    p.state.look = Look.encode(model(249 + i))
    return 3.9, 1.16, 0
end)

local heroes = {255, 256, 258, 259, 263, 264}
local views = {0.42, -1.18, math.pi}
Studio.sheet(renderer, "underboob-tops-angles", #heroes, #views, function(p, i)
    p.id, p.yaw = 1, views[math.ceil(i / #heroes)]
    p.state.look = Look.encode(model(heroes[(i - 1) % #heroes + 1]))
    return 3.55, 1.16, 0
end)

-- The last tile of each half shows the two window cuts layered together.
Studio.sheet(renderer, "underboob-bras-front", 7, 4, function(p, i)
    local id = (i - 1) % 14
    local look = id == 13 and model(258, 391) or model(nil, 388 + id)
    look.trousers, look.briefsColor = 8, look.braColor
    p.id, p.yaw = 1, i > 14 and math.pi or 0.16 * (-1) ^ id
    p.state.look = Look.encode(look)
    return 4.65, 1.17, 0
end)

-- Compare layers, extreme builds, seated poses and the second rig.
local samples = {
    {250}, {255}, {255, 389}, {258, 392}, {263}, {263, 388},
    {264}, {256}, {255}, {259}, {260}, {259},
}
local angles = {0.25, 0.25, 0.25, -0.22, 0.55, 0.35, -0.30, 0.35, -0.45, 0.38, 0.28, -0.28}
Studio.sheet(renderer, "underboob-compare", 4, 3, function(p, i)
    local look = model(unpack(samples[i]))
    if i == 7 then look.build, look.fitness, look.bust = 1, 7, 7 end
    if i == 8 then look.build, look.fitness, look.bust = 9, 1, 7 end
    if i > 10 then look.body, look.hair = 1, 1 end
    p.id, p.yaw = 1, angles[i]
    p.state.look, p.state.sitting = Look.encode(look), i == 9 or i == 10
    if p.state.sitting then
        local scale = Stature.scale(2, look.height)
        return 4.3, 1.12 - Stature.seatDrop(2, scale) * scale, 1.75
    end
    return 3.55, look.body == 1 and 1.26 or 1.15, 0
end)

assert(not window.visible())
print("PASS underboob graphics | 20 tops, 13 bras, angles, layers, morphs, sitting and both rigs")
