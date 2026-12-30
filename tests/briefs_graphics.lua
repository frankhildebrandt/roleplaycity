local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Underwear = require("games.linden.character.underwear")

assert(os.ensureDirectory("build"))
window.open(1560, 1170, "Slips", true)
assert(not window.visible())
if window.renderSize() > 1700 then window.resize(780, 585) end
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()
if arg[3] == "layers" then return require("tests.briefs_layers")(renderer) end
if arg[3] == "shop" then return require("tests.briefs_gallery")(renderer, fonts) end
local cuts = {22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 117, 118, 119, 120, 121, 122, 15}
local dyes = {14, 47, 3, 12, 9, 85, 49, 3, 11, 76, 8, 9, 14, 47, 85, 12, 76, 9}

local function caption(i, x, y, w, h)
    local label = cuts[i] .. "  " .. Underwear.briefs[cuts[i]]
    Panel.label(fonts.bold, label, x, y + h/2 - 15, 15, 0xfff9ee, w - 16, "center")
end

-- Use the same outfit on both sides. The last tile shows the previously released cut 15.
local function sheet(body, name, setup)
    Studio.sheet(renderer, "briefs-" .. name .. "-" .. body, 6, 3, function(p, i)
        local look = Look.neutral()
        look.body, look.skin, look.outfit, look.trousers, look.socks, look.shoes = body, 2, 8, 8, 4, 4
        look.bra, look.braColor, look.briefs, look.briefsColor = 3, dyes[i], cuts[i], dyes[i]
        p.yaw, p.id, p.state.walk = 0, 1, 1
        setup(p, look, i)
        p.state.look = Look.encode(look)
        assert(Look.decode(p.state.look).briefs == cuts[i])
        local scale = Stature.scale(body, look.height)
        local hip = body == 1 and 0.984 or 0.892
        if p.state.sitting then return 6.7 * scale, (hip - Stature.seatDrop(body, scale)) * scale, 2 end
        return (p.speed > 0 and 6.6 or 4.2) * scale, hip * scale, 2
    end, caption)
end

for body = 1, 2 do
    sheet(body, "front", function() end)
    sheet(body, "back", function(p) p.yaw = math.pi end)
    sheet(body, "walk", function(p, look, i)
        look.briefsPrint = i + 37
        p.yaw, p.speed, p.lead = -0.92, 1.55, 60 + 4*i
    end)
    sheet(body, "sprint", function(p, look, i)
        look.height, look.build, look.fitness, look.briefsPrint = 1, 1, 7, i + 6
        for _, key in ipairs(Figure.fields) do look[key] = 1 end
        p.yaw, p.speed, p.lead = 2.67, 5.8, 31 + 3*i
    end)
    sheet(body, "seat", function(p, look, i)
        look.height, look.build, look.fitness, look.briefsPrint = 9, 9, 1, 129 - i
        for _, key in ipairs(Figure.fields) do look[key] = 9 end
        p.yaw, p.state.sitting, p.tilt = 2.65, true, math.rad(-14)
    end)
end
print("PASS briefs | both rigs, front and back, walk, sprint, seat and extreme figures")
