local Footwear = require("games.linden.character.footwear")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1800, 1280, "Fleetleder", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local dyes = {
    {39, 6}, {6, 32}, {40, 42}, {41, 38}, {9, 32}, {16, 39}, {40, 49}, {39, 32},
    {9, 49}, {9, 38}, {32, 9}, {14, 32}, {2, 30}, {27, 85}, {56, 32}, {30, 9},
}

local function label(i, x, y, w, h)
    local cut = 115 + i
    local text = ("%d   %s"):format(cut, Footwear.names[cut])
    Panel.label(font, text, x, y + h/2 - 22, 18, 0xfff9ee, w - 24, "center")
end

-- Keep the camera and outfit fixed across cuts. Walk the same pairs with patterned socks.
local function sheet(body, moving)
    local name = (moving and "salon-schritte-" or "salon-") .. body
    Studio.sheet(renderer, name, 4, 4, function(p, i)
        local look = Look.neutral()
        look.body, look.bottom, look.socks, look.shoes = body, 2, 4, 4
        look.shoeCut, look.shoeColor, look.shoeAccent = 115 + i, unpack(dyes[i])
        p.yaw, p.tilt = body == 1 and -0.92 or 1.24, math.rad(body == 1 and -19 or -9)
        if moving then
            p.speed, p.lead, p.yaw, p.tilt = 1.55, body == 1 and 70 or 80, 1.18, 0
            look.socks, look.socksPrint, look.socksColor = 2, 12, 33
        end
        p.id, p.state.look = 1, Look.encode(look)
        assert(Look.decode(p.state.look).shoeCut == look.shoeCut)
        if moving then return body == 1 and 6.5 or 5.95, 0.235, 1.5 end
        local height = body == 1 and 0.4 or 0.35
        p.center = -math.sin(p.yaw) * 0.088 / (height * 4)
        return 4 * height / 0.462 + 0.09, height * 0.195, 0
    end, label)
end

for body = 1, 2 do
    sheet(body, false)
    sheet(body, true)
end
assert(not window.visible())
print("PASS Fleetleder | 16 flats on both rigs, bare instep and socks in motion")
