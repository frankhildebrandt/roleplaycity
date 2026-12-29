local Footwear = require("games.linden.character.footwear")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")
local sole = require("games.linden.character.animation.soles")

assert(os.ensureDirectory("build"))
window.open(1280, 900, "Docklauf", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local density = window.renderSize() / window.size()
local dyes = {
    {49, 39}, {6, 39}, {43, 32}, {3, 49}, {32, 6}, {42, 38},
    {3, 47}, {49, 2}, {3, 46}, {3, 116},
    {1, 66}, {47, 2}, {28, 52}, {85, 32}, {27, 66},
    {85, 60}, {29, 53}, {6, 38}, {39, 43}, {28, 53},
    {57, 32}, {5, 6}, {16, 33}, {96, 86},
    {29, 87}, {85, 44}, {14, 53}, {27, 79},
}

local function label(i, x, y, w, h)
    local cut = 164 + i
    Panel.label(font, cut .. "   " .. Footwear.names[cut], x, y + h/2 - 20/density,
        17/density, 0xfff9ee, w - 24/density, "center")
end

-- Inspect both closures and unshod skin, then bend the same pairs with socks and under hems.
local function sheet(body, mode, skin)
    local scale = body == 1 and 1 or 0.905
    local name = skin and "docklauf-coverage.raw" or "docklauf-" .. mode .. "-" .. body
    Studio.sheet(renderer, name, 4, 7, function(p, i)
        local look, cut = Look.neutral(), 164 + i
        look.body, look.bottom, look.socks, look.shoes = body, 2, 4, 4
        look.shoeCut, look.shoeColor, look.shoeAccent = cut, unpack(dyes[i])
        local tall = cut == 173 or cut == 180
        local boot = cut == 174 or cut == 182 or cut == 190
        local height, centre = tall and 0.68 or 0.45, tall and 0.177 or 0.10
        if boot then height, centre = 0.54, 0.135 end
        p.yaw, p.tilt = -0.99, -0.25
        if skin then
            look.skin, look.build, look.fitness, look.calfSize = skin, 9, 7, 9
            p.yaw, p.tilt, height, centre = -0.83, -0.22, 0.46, 0.10
        elseif mode == "heel" then
            p.yaw, p.tilt = 2.19, -0.17
            look.build, look.fitness, look.calfSize = 9, 1, 9
        elseif mode == "step" then
            p.yaw, p.tilt, p.speed, p.lead = 1.19, -0.07, 1.55, body == 1 and 74 or 76
            look.socks, look.socksPrint, look.socksColor = 2, 12, 33
            height, centre = tall and 0.83 or 0.72, 0.23
        elseif mode == "hem" then
            p.yaw, p.tilt, p.speed, p.lead = 0.51, -0.1, 3.25, 78
            look.bottom, look.bottomColor, look.build, look.fitness = 5, 30, 1, 7
            look.socks, look.socksColor, look.socksPrint = 2, 61, 8
            height, centre = 0.93, 0.29
        end
        p.id, p.state.look = 1, Look.encode(look)
        local saved = Look.decode(p.state.look)
        assert(saved.shoeCut == cut and saved.body == body)
        local _, parts = Wardrobe.fit(saved)
        assert(parts.sole == sole(body, cut))
        if not p.lead then p.center = -math.sin(p.yaw) * 0.083 / (height * 7) end
        return 7 * height * scale / 0.462 + 0.09, centre * scale, p.lead and 1.5 or 0
    end, not skin and label)
end

if arg[4] == "pixels" then
    local size = math.floor(224 / density)
    Studio.resize(4 * size, 7 * size)
    local coverage = require("tests.docklauf_pixels")
    for body = 1, 2 do coverage(sheet, body) end
    return
end

Studio.resize(math.floor(1792 / density), math.floor(2128 / density))
for body = 1, 2 do
    for _, mode in ipairs({"front", "heel", "step", "hem"}) do sheet(body, mode) end
end
assert(not window.visible())
print("PASS Docklauf | 28 pairs on two rigs, bare ankles, heavy calves, walk and tucked run")
