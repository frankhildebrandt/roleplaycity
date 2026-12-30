local Bridal = require("games.linden.character.bridal")
local Dresses = require("games.linden.character.dresses")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

local cuts = {26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 48, 49, 50, 51, 52, 53, 54, 55}

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.hair, look.skin = body, body == 1 and 2 or 66, 3
    look.dress, look.dressColor, look.dressPrint = cut, 2, 1
    look.socks, look.shoeCut, look.shoeColor, look.shoeAccent = 4, 27, 2, 5
    return look
end

-- Load the actual saved look and keep the patterned cloth distinct from the opaque underlayer.
local function fitted(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.dress == look.dress and restored.dressPrint == look.dressPrint)
    assert(restored.dressColor == look.dressColor and restored.stockings == look.stockings)
    local _, parts = Wardrobe.fit(restored)
    for i, cloth in ipairs(parts) do
        if cloth.kind == 15 then
            local shorts, trim, legs = parts[i + 1], parts[i + 2], parts[i + 3]
            assert(cloth.variant == look.dressPrint and cloth.color == Fabrics.palette[look.dressColor])
            assert(cloth.mesh and cloth.texture and not cloth.transparent)
            assert(shorts.kind == 15 and shorts.color == cloth.color and shorts.variant == 1)
            assert(not shorts.transparent and shorts.mesh ~= cloth.mesh)
            assert(trim.kind == 1 and legs.kind == (look.stockings > 1 and 16 or 1))
            assert(trim.texture == legs.texture and trim.texture ~= cloth.texture)
            return cloth.mesh, shorts.mesh, legs.mesh, parts
        end
    end
    error("Missing dress " .. look.dress)
end

local function fabrics(body)
    local sharedShorts, sharedLegs = {}, {}
    for _, cut in ipairs(cuts) do
        assert(Dresses.names[cut] == Bridal.names[cut] and Dresses.openings[cut] == Bridal.openings[cut])
        local look = outfit(body, cut)
        assert(Bridal.clearance(look) > 0)
        local gown, shorts, legs, original = fitted(look)
        local opening = Dresses.openings[cut] or 0
        if sharedShorts[opening] then assert(sharedShorts[opening] == shorts and sharedLegs[opening] == legs) end
        sharedShorts[opening], sharedLegs[opening] = shorts, legs
        for color = 1, #Fabrics.palette do
            for variant = 1, #Fabrics.prints do
                look.dressColor, look.dressPrint = color, variant
                local mesh, lining, skin, parts = fitted(look)
                assert(mesh == gown and lining == shorts and skin == legs)
                assert(#parts == #original and parts[1].mesh == original[1].mesh)
            end
        end
        look.stockings = 11
        assert(fitted(look) == gown)
        look.build, look.fitness = 9, 7
        assert(fitted(look) ~= gown)
    end
end

-- Look down on the nearest point of contact between the front panel and the thighs.
local function lap(renderer)
    Studio.sheet(renderer, "bridal-lap-heights", 4, 3, function(p, i)
        local look = outfit(i % 2 + 1, ({26, 27, 35, 54})[(i - 1) % 4 + 1])
        look.build, look.fitness, look.dressColor = 9, 1, 1
        look.height = ({1, 5, 9})[math.ceil(i / 4)]
        look.fullness, look.thighSize, look.hipWidth, look.glutes = 9, 9, 9, 9
        p.yaw, p.tilt, p.id, p.center = 0.36, math.rad(-22), 1, -0.031
        p.state.look, p.state.sitting = Look.encode(look), true
        local scale = Stature.scale(look.body, look.height)
        return 7.6 * scale, 0.79 * scale, 3
    end)
end

-- Compare front and back edges at close range. The last row uses the other adult rig.
local function closeup(renderer, name, ids)
    Studio.sheet(renderer, "bridal-" .. name, 4, 3, function(p, i)
        local row = math.ceil(i / 4)
        local body = row == 3 and 1 or 2
        local look = outfit(body, ids[(i - 1) % 4 + 1])
        p.yaw, p.id, p.state.look = ({-0.18, 2.98, 0.45})[row], 1, Look.encode(look)
        return 7.42, body == 1 and 1.41 or 1.31, 3
    end)
end

-- Use one neutral dye to compare silhouettes, then check contrasting prints in motion.
local function sheet(renderer, font, body, view, setup)
    local function caption(i, x, y, w, h)
        local cut = cuts[i]
        local name = Bridal.names[cut]:gsub("^Braut · ", "")
        Panel.label(font, cut .. "   " .. name, x, y + h/2 - 25, 18, 0xfff9ee, w - 24, "center")
    end
    Studio.sheet(renderer, "bridal-" .. view .. "-" .. body, 4, 5, function(p, i)
        local look = outfit(body, cuts[i])
        p.id, p.yaw = 1, -0.15
        setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        p.state.look = Look.encode(look)
        local distance = body == 1 and 25.9 or 24.9
        local target = p.state.sitting and 0.64 or body == 1 and 0.91 or 0.86
        return distance * scale, target * scale, 3
    end, caption)
end

return function(renderer)
    assert(not window.visible())
    for _, cut in ipairs({1, 21, 25, 38, 47}) do
        assert(not Bridal.rig("female", cut) and Bridal.clearance(outfit(2, cut)) == 0)
    end
    window.resize(1760, 2380)
    local font = require("engine.client.fonts").new().bold
    for body = 2, 1, -1 do
        fabrics(body)
        sheet(renderer, font, body, "front", function() end)
        sheet(renderer, font, body, "back", function(p) p.yaw = 2.92 end)
        sheet(renderer, font, body, "color", function(p, look, i)
            look.dressColor = (i * 7) % #Fabrics.palette + 1
            look.dressPrint = (i * 27 - 1) % #Fabrics.prints + 1
            p.yaw = 0.23
        end)
        sheet(renderer, font, body, "seat", function(p, look)
            p.yaw, p.state.sitting, p.center = 0.94, true, -0.024
            look.build, look.fitness, look.height = 9, 1, 1
            look.fullness, look.thighSize, look.hipWidth, look.glutes = 9, 9, 9, 9
        end)
        sheet(renderer, font, body, "walk", function(p, look)
            p.speed, p.lead, p.yaw, p.state.walk = 1.55, 76, -0.49, 1
            look.height, look.build = 1, 1
        end)
        sheet(renderer, font, body, "sprint", function(p, look)
            p.speed, p.lead, p.yaw, p.state.walk, p.center = 7.6, 90, 1.25, 1, 0.03
            look.height, look.build, look.fitness = 9, 9, 7
        end)
    end
    window.resize(1600, 1300)
    lap(renderer)
    closeup(renderer, "corset", {30, 31, 32, 34})
    closeup(renderer, "creative", {48, 49, 50, 51})
    closeup(renderer, "shoulder", {52, 53, 54, 55})
    closeup(renderer, "sleeves", {27, 37, 49, 53})
    print("PASS bridal | 20 gowns, both rigs, all dyes and prints, shared lining, seated and running")
end
