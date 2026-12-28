local Fabrics = require("games.linden.character.fabrics")
local Footwear = require("games.linden.character.footwear")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1840, 1440, "Prielklee", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local colors = {
    {39, 32}, {85, 44}, {44, 32}, {14, 37}, {30, 52}, {40, 37}, {28, 81}, {91, 60},
    {47, 44}, {81, 98}, {40, 32}, {85, 80}, {39, 32}, {1, 45}, {44, 50}, {85, 81},
}

local function label(i, x, y, w, h)
    local cut = 131 + i
    Panel.label(font, cut .. "  " .. Footwear.names[cut], x, y + h/2 - 22, 20, 0xfff9ee, w - 24, "center")
end

-- Check the encoded selection and the actual skinned part before drawing each tile.
local function check(look, code)
    local _, parts = Wardrobe.fit(Look.decode(code))
    local count = 0
    for _, part in ipairs(parts) do
        if part.kind == 18 then
            assert(part.variant == look.shoeCut and not part.transparent)
            assert(part.color == Fabrics.palette[look.shoeColor] and part.accent == Fabrics.palette[look.shoeAccent])
            count = count + 1
        end
    end
    assert(count == 1 and parts.sole)
end

local function dress(p, body, i, step)
    local look = Look.neutral()
    look.body, look.bottom, look.socks, look.shoes = body, 2, 4, 4
    look.shoeCut, look.shoeColor, look.shoeAccent = 131 + i, unpack(colors[i])
    local scale = body == 1 and 1 or 0.9
    local height = (step and 0.64 or 0.45) * scale
    if step then
        look.socks, look.socksColor = 2, 33
        if look.shoeCut == 143 or look.shoeCut == 147 then look.bottom = 5 end
        p.speed, p.lead, p.yaw, p.tilt = 1.55, body == 1 and 74 or 76, 1.2, -0.14
        p.center = body == 1 and 0.025 or -0.025
    else
        p.yaw, p.tilt = body == 1 and 0.74 or -1.03, -0.45
        p.center = -math.sin(p.yaw) * 0.084 * scale / (4 * height)
    end
    p.id, p.state.look = 1, Look.encode(look)
    check(look, p.state.look)
    return 4 * height / 0.462 + 0.07, (step and 0.18 or 0.022) * scale, step and 1.5 or 0
end

for body = 1, 2 do
    Studio.sheet(renderer, "breeze-shoes-" .. body, 4, 4, function(p, i)
        return dress(p, body, i, false)
    end, label)
    Studio.sheet(renderer, "breeze-step-" .. body, 4, 4, function(p, i)
        return dress(p, body, i, true)
    end, label)
end
assert(not window.visible())
print("PASS Prielklee | 16 pairs on both rigs, bare feet, socks, ankle cuffs and walking")
