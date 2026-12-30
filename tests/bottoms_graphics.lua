local Bottoms = require("games.linden.character.bottoms")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tailoring = require("games.linden.character.tailoring")
local Wardrobe = require("games.linden.character.wardrobe")
local Denim = require("tests.street_denim")

assert(os.ensureDirectory("build"))
window.open(1800, 1210, "Hosen", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {
    4, 8, 14, 11, 3, 9, 12, 1, 14, 3, 4, 1, 12, 16, 5, 1, 3, 1, 2, 6, 9, 11, 7, 14,
    13, 1, 3, 12, 1, 4, 5, 9, 15, 14, 16, 5, 4, 2, 12, 11, 15, 1, 7, 1, 6, 12, 8, 13, 3, 1,
}
-- The original sheets end at cut 50. Nightwear and workwear have separate catalogues.
assert(#dyes == 50 and Bottoms.names[#dyes] == "Puddle-Jeans")

-- A matching legacy suit must split when the trousers are replaced.
local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.bottom, look.bottomColor, look.bottomPrint = body, cut, dyes[cut] or Denim[cut].dye, 1
    look.outfit, look.trousers, look.shoes, look.socks = 4, 4, 2, 2
    return look
end

local function fitted(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.bottom == look.bottom and restored.bottomColor == look.bottomColor)
    assert(restored.bottomPrint == look.bottomPrint)
    if look.bottom == 176 then assert(restored.boxerPattern == look.boxerPattern) end
    local _, parts = Wardrobe.fit(restored)
    local street = Denim[look.bottom]
    local variant = street and Fabrics.style(look.bottomPrint, street.finish or 43) or Tailoring.cloth(look, "bottom")
    local mesh, stockings, count, layers = nil, false, 0, {}
    for i, part in ipairs(parts) do
        assert(part.kind ~= 14 or part.variant > 5)
        if part.kind == 15 and part.color == Fabrics.palette[look.bottomColor] and part.variant == variant then
            assert(mesh ~= part.mesh and part.mesh and part.texture and not part.transparent)
            count = count + 1
            mesh = part.mesh
            local nextPart = street and Denim.check(restored, parts, i) or i + 1
            for j = i + 1, nextPart - 1 do layers[#layers + 1] = parts[j].mesh end
            stockings = parts[nextPart].kind == 16
            if street and street.legs then
                local legs = parts[nextPart]
                assert(legs.kind == 1 or stockings)
                assert(legs.color == parts[1].color and legs.texture and not legs.transparent)
                if stockings then assert(legs.accent == Fabrics.palette[look.stockingsColor]) end
            end
        end
    end
    assert(count == ((look.bottom == 4 or look.bottom == 17) and 2 or 1))
    return assert(mesh), stockings, layers
end

-- Dyes and independent underwear prints retain the same meshes. Only the fitted waist changes them.
local function check(body, cut)
    local look = outfit(body, cut)
    local tucked, _, original = fitted(look)
    look.bottomColor, look.bottomPrint, look.trousers = 8, 11, 8
    for pattern = 1, cut == 176 and Look.limits.boxerPattern or 1 do
        look.boxerPattern = pattern
        local printed, _, layers = fitted(look)
        assert(printed == tucked)
        for i, mesh in ipairs(original) do assert(layers[i] == mesh) end
    end
    look.top, look.topColor, look.topPrint = 5, 2, 1
    look.socks, look.stockings, look.stockingsColor = 4, 6, 3
    if cut == 175 then look.stockings, look.stockingsWeave = 22, 5 end
    local curved, legs, layers = fitted(look)
    assert(curved ~= tucked)
    for i, mesh in ipairs(original) do assert(layers[i] ~= mesh) end
    if cut == 173 then
        look.top = 223
        local biker = fitted(look)
        assert(biker ~= tucked and biker ~= curved)
    end
    look.outfit, look.top, look.bra, look.braColor, look.braPrint = 8, 1, 3, 2, 1
    assert(fitted(look) == curved)
    return legs
end

-- Keep the original sheets unchanged. Fill spare tiles with the old baggy and flared cuts.
local references = {[27] = 12, [28] = 22}
local function catalogue(body, name, setup, extra)
    local rows = (name == "seat" or name == "run") and 4 or 3
    local columns = extra and (rows == 4 and 7 or 9) or 24 / rows
    local prefix = extra and "bottoms-extra-" or "bottoms-"
    Studio.sheet(renderer, prefix .. name .. "-" .. body, columns, rows, function(p, i)
        local cut = extra and (references[i] or i + 24) or i
        local look = outfit(body, cut)
        p.yaw, p.id = 0.12, 1
        setup(p, look, cut)
        if extra and name == "front" then look.top, look.topColor = 5, 2 end
        if extra and name == "seat" then look.hipWidth, look.thighSize, look.belly = 9, 9, 9 end
        local scale = Stature.scale(body, look.height)
        local focus, distance = body == 1 and 0.580 or 0.535, body == 1 and 7.72 or 7.08
        if p.state.sitting then
            focus, distance, p.center = 0.446, 9.16, -0.024
        elseif p.speed > 0 then
            distance = 11.8
        elseif extra then
            distance = distance * 1.09
        end
        p.state.look = Look.encode(look)
        return distance * scale, focus * scale, 0
    end)
end

local function sheet(body, name, setup)
    catalogue(body, name, setup, false)
    catalogue(body, name, setup, true)
end

local cuts = {173, 174, 175, 176, 177, 198, 199}

-- Show the pocket bags, fishnet through the tears, both belts and all four boxer prints.
local function street(body)
    Studio.sheet(renderer, "bottoms-street-" .. body, #cuts, 4, function(p, i)
        local cut, row = cuts[(i - 1) % #cuts + 1], math.ceil(i / #cuts)
        local look = outfit(body, cut)
        look.top, look.topColor, look.boxerPattern = 7, 17, row
        if cut == 175 then look.stockings, look.stockingsWeave, look.stockingsColor = 22, 5, 23 end
        p.yaw, p.id = 0.15, 1
        if row == 2 then p.yaw, look.build, look.fitness = 3.28, 9, 1 end
        if row == 3 then p.yaw, p.speed, p.lead = -0.75, 5.8, 90 end
        if row == 4 then
            p.state.sitting, p.yaw = true, 0.53
            look.hipWidth, look.thighSize, look.belly = 9, 9, 9
        end
        p.state.look = Look.encode(look)
        local scale = Stature.scale(body, look.height) * (body == 1 and 1.075 or 1)
        local focus = row == 4 and 0.43 or row == 3 and 0.55 or 0.52
        return (row == 3 and 10.4 or 9.6) * scale, focus * scale, 0
    end)
end

for body = 1, 2 do
    local cropped = 0
    for cut = 2, #dyes do
        if check(body, cut) then cropped = cropped + 1 end
    end
    assert(cropped == 16)
    for _, cut in ipairs(cuts) do assert(check(body, cut) == (Denim[cut].legs == true)) end
    street(body)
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
local details = {
    detail = {12, 13, 18, 19, 20}, folds = {16, 21, 22, 23, 24},
    waist = {25, 30, 33, 40, 44}, pockets = {35, 36, 37, 42, 48}, hems = {27, 29, 45, 49, 50},
}
for name, cuts in pairs(details) do
    Studio.sheet(renderer, "bottoms-" .. name, 5, 2, function(p, i)
        local body, cut = i <= 5 and 1 or 2, cuts[(i - 1) % 5 + 1]
        local look = outfit(body, cut)
        look.top, look.topColor, look.topPrint = 5, 2, 1
        p.yaw = (cut == 13 or cut == 18 or cut == 42) and -0.52 or 0.56
        if name == "waist" then p.yaw = 0.30 end
        p.id, p.state.look = 1, Look.encode(look)
        if cut == 22 then return 3.70, 0.37, 0 end
        if name == "hems" then return 3.80, 0.294, 0 end
        if name == "waist" then return 3.10, body == 1 and 0.915 or 0.837, 0 end
        return body == 1 and 3.83 or 3.57, body == 1 and 0.704 or 0.645, 0
    end)
end

-- Check the lowest cuffs from the side and through a walking stride with different shoes.
Studio.sheet(renderer, "bottoms-puddle", 4, 2, function(p, i)
    local body, column = i <= 4 and 1 or 2, (i - 1) % 4 + 1
    local look = outfit(body, column == 1 and 12 or 50)
    look.shoeCut = ({5, 5, 4, 6})[column]
    look.shoeColor, look.shoeAccent = 2, 4
    p.id, p.state.look = 1, Look.encode(look)
    p.yaw = column == 3 and 1.44 or 0.44
    if column == 4 then
        p.yaw, p.speed, p.lead = 1.18, 1.55, body == 1 and 119 or 107
        return 6.90, 0.385, 0
    end
    return 4.23, 0.305, 0
end)
assert(not window.visible())
print("PASS bottoms | 49 original and 6 street cuts, both rigs, waist and leg caches, layered prints, run and seat")
