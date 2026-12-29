local Footwear = require("games.linden.character.footwear")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local coverage = require("tests.overknees_pixels")

assert(os.ensureDirectory("build"))
window.open(2160, 1200, "Kimmnaht", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local cuts = {58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 67, 148}
local dyes = {{85, 55}, {42, 39}, {40, 37}, {49, 47}, {29, 53}, {26, 1},
              {106, 110}, {6, 5}, {14, 79}, {3, 47}, {3, 47}, {3, 3}}

local function caption(i, x, y, w, h)
    local name = Footwear.names[cuts[i]]
    if i == 11 then name = name .. " · Detail" end
    Panel.label(font, name, x, y + h/2 - 25, 21, 0xfff9ee, w - 24, "center")
end

local function sheet(body, mode, yaw)
    local scale = body == 1 and 1 or 0.905
    local sitting = mode == "seat" or mode == "seat-back" or mode == "seat-hem"
    local trousers = mode == "hem" or mode == "seat-hem"
    local function setup(p, i)
        local look = Look.neutral()
        look.body, look.bottom, look.bottomColor, look.socks, look.shoes = body, 2, 30, 4, 4
        look.shoeCut = cuts[i]
        look.shoeColor, look.shoeAccent = unpack(dyes[i])
        if mode == "walk" or sitting or trousers then
            look.build, look.fitness, look.thighSize, look.calfSize = 9, 7, 9, 9
            look.fullness, look.hipWidth, look.thighGap = 9, 9, 1
        end
        if trousers then
            look.bottom, look.bottomColor, look.socks, look.socksPrint = 5, 14, 2, 10
            look.shoeColor, look.shoeAccent = 46, 60
        end
        p.yaw, p.id = yaw, 1
        if i == 11 then p.yaw = yaw + math.pi end
        p.center = -math.sin(p.yaw) * 0.045
        if mode == "walk" then
            p.lead, p.speed = 77, 1.55
            return look, 6.3 * scale, 0.422 * scale
        end
        if sitting then
            p.state.sitting, p.center = true, -math.sin(p.yaw) * 0.18
            return look, 5.15 * scale, 0.4 * scale
        end
        return look, 4.65 * scale, 0.418 * scale
    end
    Studio.sheet(renderer, "kimmnaht-" .. mode .. "-" .. body, 6, 2, function(p, i)
        local look, distance, height = setup(p, i)
        p.state.look = Look.encode(look)
        return distance, height, 1.5
    end, caption)
    coverage(renderer, cuts, setup, body, mode, trousers)
end

Studio.sheet(renderer, "kimmnaht-stillwasser", 3, 1, function(p, i)
    local look = Look.neutral()
    look.body, look.bottom, look.bottomColor, look.socks, look.shoes = 2, 2, 30, 4, 4
    look.shoeCut, look.shoeColor, look.shoeAccent = 148, 3, 3
    p.yaw, p.id, p.state.look = ({0.45, -1.32, 2.64})[i], 1, Look.encode(look)
    p.center = -math.sin(p.yaw) * 0.083
    return 2.11, 0.38, 1.5
end)

for body = 1, 2 do
    sheet(body, "look", -1.02)
    sheet(body, "back", 2.8)
    sheet(body, "walk", 0.78)
    sheet(body, "seat", 1.3)
    sheet(body, "seat-back", -1.84)
    sheet(body, "seat-hem", -1.84)
    sheet(body, "hem", -1.0)
end
assert(not window.visible())
print("PASS Kimmnaht | 11 pairs on both adult rigs, walking, sitting and fitted leggings")
