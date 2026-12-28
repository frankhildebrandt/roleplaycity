local Bottoms = require("games.linden.character.bottoms")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1800, 1210, "Hosen", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {4, 8, 14, 11, 3, 9, 12, 1, 14, 3, 4, 1, 12, 16, 5, 1, 3, 1, 2, 6, 9, 11, 7, 14}
assert(#Bottoms.names == #dyes)

-- A matching legacy suit must split when the trousers are replaced.
local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.bottom, look.bottomColor, look.bottomPrint = body, cut, dyes[cut], 1
    look.outfit, look.trousers, look.shoes, look.socks = 4, 4, 2, 2
    return look
end

local function fitted(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.bottom == look.bottom and restored.bottomColor == look.bottomColor)
    assert(restored.bottomPrint == look.bottomPrint)
    local _, parts = Wardrobe.fit(restored)
    local mesh, stockings, count = nil, false, 0
    for i, part in ipairs(parts) do
        assert(part.kind ~= 14 or part.variant > 5)
        if part.kind == 15 and part.color == Fabrics.palette[look.bottomColor] and part.variant == look.bottomPrint then
            assert(mesh ~= part.mesh and part.mesh and part.texture and not part.transparent)
            count = count + 1
            mesh = part.mesh
            stockings = parts[i + 1].kind == 16
        end
    end
    assert(count == ((look.bottom == 4 or look.bottom == 17) and 2 or 1))
    return assert(mesh), stockings
end

-- Check cache reuse across dye changes, both waist fits and two different sources of upper skin.
local function check(body)
    local cropped = 0
    for cut = 2, #Bottoms.names do
        local look = outfit(body, cut)
        local tucked = fitted(look)
        look.bottomColor, look.bottomPrint, look.trousers = 8, 11, 8
        assert(fitted(look) == tucked)
        look.top, look.topColor, look.topPrint = 5, 2, 1
        look.socks, look.stockings, look.stockingsColor = 4, 6, 3
        local curved, legs = fitted(look)
        assert(curved ~= tucked)
        if legs then cropped = cropped + 1 end
        look.outfit, look.top, look.bra, look.braColor, look.braPrint = 8, 1, 3, 2, 1
        assert(fitted(look) == curved)
    end
    assert(cropped == 10)
end

-- The first tile is the original pair for comparison. All other tiles follow the saved indices.
local function sheet(body, name, setup)
    local rows = (name == "seat" or name == "run") and 4 or 3
    Studio.sheet(renderer, "bottoms-" .. name .. "-" .. body, 24 / rows, rows, function(p, i)
        local look = outfit(body, i)
        p.yaw, p.id = 0.12, 1
        setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        local focus, distance = body == 1 and 0.580 or 0.535, body == 1 and 7.72 or 7.08
        if p.state.sitting then
            focus, distance, p.center = 0.446, 9.16, -0.024
        elseif p.speed > 0 then
            distance = 11.8
        end
        p.state.look = Look.encode(look)
        return distance * scale, focus * scale, 0
    end)
end

for body = 1, 2 do
    check(body)
    sheet(body, "front", function() end)
    sheet(body, "print", function(p, look, i)
        p.yaw, look.skin, look.bottomPrint = 0.67, (i - 1) % 6 + 1, (i - 2) % #Fabrics.prints + 1
        look.top, look.topColor, look.topPrint = 5, 2, 1
        look.stockings, look.stockingsColor = 6, 3
    end)
    sheet(body, "back", function(p, look)
        p.yaw, look.build, look.fitness = 3.17, 9, 1
        look.outfit, look.bra, look.braColor, look.braPrint = 8, 3, 2, 1
    end)
    sheet(body, "run", function(p, look, i)
        p.speed, p.distance, p.yaw = 5.8, i * 0.47, -0.75
        look.height, look.build, look.fitness = 1, 1, 7
    end)
    sheet(body, "seat", function(p, look)
        p.state.sitting, p.yaw = true, 0.41
        look.height, look.build, look.fitness = 9, 9, 7
    end)
end

-- Include the small tools, wallet chain, layered hems and individual folded panels at leg height.
for name, cuts in pairs({detail = {12, 13, 18, 19, 20}, folds = {16, 21, 22, 23, 24}}) do
    Studio.sheet(renderer, "bottoms-" .. name, 5, 2, function(p, i)
        local body, cut = i <= 5 and 1 or 2, cuts[(i - 1) % 5 + 1]
        local look = outfit(body, cut)
        look.top, look.topColor, look.topPrint = 5, 2, 1
        p.yaw = (cut == 13 or cut == 18) and -0.52 or 0.56
        p.id, p.state.look = 1, Look.encode(look)
        if cut == 22 then return 3.70, 0.37, 0 end
        return body == 1 and 3.83 or 3.57, body == 1 and 0.704 or 0.645, 0
    end)
end
assert(not window.visible())
print("PASS bottoms | 23 cuts, both rigs, waist and leg caches, prints, details, run and seat")
