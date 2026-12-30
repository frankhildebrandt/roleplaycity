local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Skirts = require("games.linden.character.skirts")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1280, 1024, "Röcke", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()
local font = fonts.bold

if arg[3] == "fitting" then return require("tests.skirt_fitting")(renderer, fonts) end
if arg[3] == "crowd" then return require("tests.skirt_crowd")(renderer) end
-- Repeat the work, punk and street skirts in a second fit and pose.
local cuts = {columns = 6}
for cut = 2, #Skirts.names do cuts[#cuts + 1] = cut end
cuts.originals = #cuts
for _, cut in ipairs({22, 23, 24, 49, 50}) do cuts[#cuts + 1] = cut end
cuts.rows = math.ceil(#cuts / cuts.columns)
window.resize(256 * cuts.columns, 256 * cuts.rows)
if arg[3] == "pixels" then return require("tests.skirt_pixels")(renderer, cuts) end
require("tests.skirt_lap")
require("tests.crossing_pose")

local dyes = {9, 8, 3, 14, 12, 8, 11, 16, 1, 2, 10, 5, 14, 7, 13, 9, 3, 8, 16, 11, 47, 85, 47, 43, 23}
local prints = {1, 9, 1, 60, 1, 7, 13, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 37, 45, 7, 82, 9, 1, 1}
assert(#prints == #dyes)

-- Later catalogues repeat the dyes and prints of the first 25 cuts.
local function outfit(body, cut)
    local swatch = (cut - 2) % #dyes + 1
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers = body, 3, 4, 4
    look.skirt, look.skirtColor, look.skirtPrint = cut, dyes[swatch], prints[swatch]
    return look
end

-- Check the actual cache key across dye changes, classic shirts and a separate top.
local function fit(look)
    local restored = Look.decode(Look.encode(look))
    for _, key in ipairs({"skirt", "skirtColor", "skirtPrint"}) do assert(look[key] == restored[key]) end
    local _, parts = Wardrobe.fit(restored)
    for i, part in ipairs(parts) do
        local shorts, legs = parts[i + 1], parts[i + 2]
        if part.kind == 15 and shorts and shorts.kind == 15 and legs and legs.kind == 16 then
            assert(part.mesh ~= shorts.mesh and part.texture == shorts.texture and not part.transparent)
            assert(part.color == Fabrics.palette[look.skirtColor] and part.color == shorts.color)
            local finish = look.skirt == 49 and 40 or look.skirt == 50 and 39 or 0
            assert(part.variant == Fabrics.style(look.skirtPrint, finish) and shorts.variant == 1 and not shorts.transparent)
            return part.mesh
        end
    end
    error("No skirt, shorts and stockings in the fitted wardrobe")
end

local function check(body)
    for cut = 2, #Skirts.names do
        local look = outfit(body, cut)
        look.stockings, look.stockingsPrint = 22, 38
        local tucked = fit(look)
        look.skirtColor, look.skirtPrint = 2, 64
        assert(tucked == fit(look))
        look.top = 5
        local curved = fit(look)
        assert(tucked ~= curved)
        look.top, look.outfit, look.bra = 1, 8, 3
        assert(curved == fit(look))
        look.fullness = 9
        assert(curved ~= fit(look))
    end
end

local function caption(i, x, y, w, h)
    Panel.label(font, cuts[i] .. "  " .. Skirts.names[cuts[i]], x, y + h/2 - 14, 14, 0xfff9ee, w - 20, "center")
end

-- Keep the camera level with each hem and advance a full step before the exposure.
local function sheet(body, name, setup)
    Studio.sheet(renderer, "skirts-" .. name .. "-" .. body, cuts.columns, cuts.rows, function(p, i)
        local look = outfit(body, cuts[i])
        p.yaw, p.id, p.state.walk = 0.18, 1, 1
        setup(p, look, i)
        if i > cuts.originals then
            p.yaw, look.build, look.fitness = p.yaw + 1.05, 9, 7
            look.shoeCut = look.skirt == 22 and 157 or 156
        end
        local scale = Stature.scale(body, look.height) * (body == 1 and 1.075 or 1)
        p.state.look = Look.encode(look)
        local zoom = 0.25 * cuts.rows * scale
        if p.state.sitting then return 9.5 * zoom, 0.52, 3 end
        if p.speed > 0 then return 11.6 * zoom, 0.52 * scale, 3 end
        local distance = i <= 5 and 5.7 or i <= 10 and 6.9 or i <= 15 and 8.3 or i <= 20 and 10.2 or 7.8
        return distance * zoom, (1.10 - distance * 0.055) * scale, 3
    end, caption)
end

for body = 1, 2 do
    check(body)
    sheet(body, "front", function(p, look, i)
        look.top, look.topColor = 5, 2
        if i % 3 == 1 then look.stockings, look.stockingsColor, look.stockingsWeave = 11, 3, 2 end
    end)
    sheet(body, "back", function(p, look)
        p.yaw, look.build, look.fitness, look.skirtPrint = 3.34, 9, 1, 1
        look.outfit, look.bra, look.braColor = 8, 3, 2
    end)
    sheet(body, "walk", function(p, look)
        p.yaw, p.speed, p.lead, p.tilt = 2.64, 1.55, 76, math.rad(22)
        look.height, look.build, look.stockings, look.stockingsColor = 9, 9, 22, 3
    end)
    sheet(body, "sprint", function(p, look)
        p.yaw, p.speed, p.lead = 1.25, 7.6, 90
        look.height, look.build, look.fitness, look.skirtPrint = 9, 9, 7, 1
    end)
    sheet(body, "stride", function(p, look)
        p.yaw, p.speed, p.lead = 0.64, 7.6, 76
        look.height, look.build, look.fitness, look.top = 9, 9, 1, 5
        look.fullness, look.hipWidth, look.glutes, look.thighSize, look.belly = 9, 9, 9, 9, 9
        look.stockings, look.stockingsColor = 22, 3
    end)
    sheet(body, "seat", function(p, look)
        p.yaw, p.state.sitting, p.tilt = 0.56, true, math.rad(-16)
        look.height, look.fullness, look.hipWidth, look.glutes, look.thighSize = 9, 9, 9, 9, 9
        look.top, look.topColor, look.stockings, look.stockingsColor = 6, 2, 10, 3
    end)
end
print("PASS skirts | all cuts, two rigs, both waist fits, legwear, walking, sprint and seat")
