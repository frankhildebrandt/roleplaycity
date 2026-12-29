local Costumes = require("games.linden.character.costumes")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1920, 1140, "Kostüme", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {1, 1, 9, 8, 7, 6, 16, 3, 16, 14, 1, 1, 9, 11, 11, 3, 6, 7, 2}
local prints = {1, 6, 2, 7, 3, 4, 9, 15, 11, 8, 16, 5, 10, 12, 13, 14, 7, 8, 9}
-- The original sheets end with the unicorn. Coveralls have their own workwear catalogue.
assert(#dyes == 19 and #prints == #dyes and Costumes.names[#dyes] == "Pailletten-Einhorn")

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, (cut + body) % 6 + 1, body == 1 and 2 or 7
    look.costume, look.costumeColor, look.costumePrint = cut, dyes[cut], 1
    look.socks, look.shoes, look.stockings = 4, cut % 3 + 1, 1
    return look
end

-- Check the actual fabric and skin parts, including the two ends of a stocking.
local function fitted(look)
    local code = Look.encode(look)
    assert(Look.valid(code))
    local saved = Look.decode(code)
    assert(saved.costume == look.costume and saved.costumeColor == look.costumeColor)
    assert(saved.costumePrint == look.costumePrint)
    local _, parts = Wardrobe.fit(saved)
    if Costumes.mascot(look) then
        assert(Outfit.mascot(saved) and not Wardrobe.collar(saved))
        assert(#parts == (look.costume == 19 and 9 or 7))
        for i, part in ipairs(parts) do
            assert(part.kind == 15 and not part.transparent and part.mesh and part.texture == parts[1].texture)
            assert(part.variant == (i == 1 and look.costumePrint or 1))
        end
        assert(parts[1].color == Fabrics.palette[look.costumeColor] and parts[3].color == parts[1].color)
        return parts
    end
    local cloth, hosiery, glasses = {}, 0, false
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(part.mesh and part.texture and not part.transparent)
            cloth[#cloth + 1] = part
            if #cloth == 2 then
                local arms, legs = parts[i + 1], parts[i + 2]
                assert(arms.kind == 1 and legs.kind == (look.stockings > 1 and 16 or 1))
                assert(arms.texture == legs.texture and legs.texture ~= part.texture)
                assert(arms.color == parts[1].color and legs.color == arms.color and arms.mesh ~= legs.mesh)
            end
        elseif part.kind == 16 then
            hosiery = hosiery + 1
        elseif part.kind == 9 then
            glasses = true
        end
    end
    assert(#cloth == 2 and cloth[1].texture == cloth[2].texture and cloth[1].mesh ~= cloth[2].mesh)
    assert(cloth[1].color == Fabrics.palette[look.costumeColor] and cloth[1].variant == look.costumePrint)
    assert(cloth[2].color ~= cloth[1].color and cloth[2].variant == 1)
    assert(hosiery == (look.stockings > 1 and 2 or 0))
    assert(glasses == (look.glasses > 1 and not Costumes.masked(look)))
    return cloth
end

for first = 2, 16, 5 do
    for _, name in ipairs({"front", "prints"}) do
        Studio.sheet(renderer, "costumes-" .. name .. "-" .. first, 5, 2, function(p, i)
            local body, cut = math.ceil(i / 5), first + (i - 1) % 5
            local look = outfit(body, cut)
            if name == "prints" then look.costumePrint = prints[cut] end
            p.yaw, p.id, p.state.look = -0.15, 1, Look.encode(look)
            local firstFit = fitted(look)
            look.costumeColor, look.costumePrint, look.stockings, look.glasses = 2, 12, 11, 2
            local secondFit = fitted(look)
            for j, part in ipairs(firstFit) do
                assert(part.mesh == secondFit[j].mesh and part.texture == secondFit[j].texture)
            end
            return body == 1 and 9.1 or 8.6, body == 1 and 0.91 or 0.86, 0
        end)
    end
end

local function movement(body, name, setup)
    Studio.sheet(renderer, "costumes-" .. name .. "-" .. body, 5, 3, function(p, i)
        local look = outfit(body, i + 1)
        p.id = 1
        setup(p, look, i)
        fitted(look)
        local scale = Stature.scale(body, look.height)
        local centre = body == 1 and 0.91 or 0.86
        p.state.look = Look.encode(look)
        if p.state.sitting then return 12.6 * scale, 0.70, 0 end
        return 14.3 * scale, centre * scale, 0
    end)
end

for body = 1, 2 do
    movement(body, "back", function(p, look)
        p.yaw, look.build, look.fitness = 3.10, 1, 1
    end)
    movement(body, "run", function(p, look, i)
        p.speed, p.distance, p.yaw = 5.8, i * 0.47, 0.76
        look.build, look.fitness, look.height = 9, 7, 9
    end)
    movement(body, "wave", function(p, look)
        p.state.wave, p.yaw = 1.1, -0.63
        look.build, look.fitness, look.height, look.gloves = 1, 7, 1, 2
    end)
    movement(body, "seat", function(p, look)
        p.state.sitting, p.yaw = true, -0.76
        look.build, look.fitness, look.shoes = 9, 1, 4
        look.stockings, look.stockingsColor, look.stockingsPrint, look.stockingsWeave = 11, 3, 13, 2
    end)
end

-- Show the scarf, clockwork, lace jabot and flower at stitching distance.
Studio.sheet(renderer, "costumes-details", 4, 2, function(p, i)
    local body, cut = math.ceil(i / 4), ({2, 6, 8, 13})[(i - 1) % 4 + 1]
    local look = outfit(body, cut)
    if body == 2 then look.costumePrint = prints[cut] end
    p.id, p.yaw, p.state.look = 1, body == 1 and -0.17 or 0.21, Look.encode(look)
    return 3.1, body == 1 and 1.272 or 1.185, 0
end)

-- Vary the profile, bridge and eye spacing under the actual head-bound mask.
Studio.sheet(renderer, "costumes-owl", 4, 2, function(p, i)
    local body, column = math.ceil(i / 4), (i - 1) % 4
    local look = outfit(body, 12)
    look.profile, look.spacing, look.eyeSize = column % 3 + 1, column % 2 == 0 and 1 or 7, 5
    look.nose, look.bridge, look.depth = 9, 7, 7
    look.glasses, look.mask = 2, 2
    fitted(look)
    p.id, p.yaw, p.state.look = 1, (column - 1) * 0.34, Look.encode(look)
    return 2.15, body == 1 and 1.664 or 1.564, 0
end)
-- Hide a fully accessorised avatar, then restore its saved clothing and eyewear in order.
local function switches(body)
    local look = outfit(body, 16)
    look.glasses, look.mask, look.hat, look.beard, look.neck = 3, 2, 4, 5, 3
    look.gloves, look.ringL1, look.wristR, look.earL, look.stockings = 4, 2, 3, 2, 11
    local original = fitted(look)
    for _, cut in ipairs({17, 18, 19, 12, 16}) do
        look.costume = cut
        local first = fitted(look)
        look.chest, look.bust, look.neckline = 7, 1, 5
        local second = fitted(look)
        look.chest, look.bust, look.neckline = 4, 4, 1
        for i, layer in ipairs(first) do
            assert(layer.mesh ~= second[i].mesh)
            if cut == 16 then assert(layer.mesh == original[i].mesh) end
        end
    end
    look.costume = 1
    local saved = Look.decode(Look.encode(look))
    assert(saved.mask == 2 and saved.hat == 4 and saved.ringL1 == 2 and not Outfit.masked(saved))
    local _, parts = Wardrobe.fit(saved)
    for _, part in ipairs(parts) do
        if part.kind == 9 then return end
    end
    error("Missing glasses after mascot")
end
switches(1)
switches(2)

-- Keep both full-size bodies in view, including the horn and the tips of the tail.
local function animals(name, setup)
    Studio.sheet(renderer, "costumes-" .. name, 3, 2, function(p, i)
        local body, cut = math.ceil(i / 3), 17 + (i - 1) % 3
        local look = outfit(body, cut)
        look.hat, look.glasses, look.mask, look.neck, look.gloves = 3, 2, 2, 4, 2
        look.earR, look.ringL1, look.wristL, look.beard, look.stockings = 3, 3, 2, 7, 11
        p.id, p.yaw = 1, -0.14
        local distance, centre = setup(p, look, i)
        fitted(look)
        p.state.look = Look.encode(look)
        return distance or (body == 1 and 10.1 or 9.65), centre or (body == 1 and 1.03 or 0.98), 0
    end)
end

animals("animals", function() end)
animals("animals-heads", function(p, look)
    p.yaw = look.body == 1 and -0.08 or 0.52
    return 4.2, look.body == 1 and 1.755 or 1.65
end)
animals("animals-back", function(p, look)
    p.yaw, look.build, look.fitness, look.chest = 3.0, 1, 1, 1
end)
animals("animals-profile", function(p, look)
    p.yaw, look.build, look.fitness = 1.48, 9, 7
    look.chest, look.bust, look.neckline = 7, 7, 5
end)
animals("animals-run", function(p, look)
    p.speed, p.distance, p.yaw, look.build, look.fitness = 5.8, 0.465, 0.75, 9, 7
end)
animals("animals-wave", function(p, look)
    p.state.wave, p.yaw, look.build, look.fitness = 1.1, -0.55, 1, 7
end)
animals("animals-seat", function(p, look)
    p.state.sitting, p.yaw, look.build, look.fitness = true, -0.75, 9, 1
    return 8.3, 0.8
end)
animals("animals-prints", function(_, look, i)
    look.costumeColor, look.costumePrint = ({1, 13, 10, 9, 16, 11})[i], (i + 5) % 16 + 1
end)

-- Show the sequin rows close up as well as over both fitted silhouettes.
Studio.sheet(renderer, "costumes-unicorn", 3, 1, function(p, i)
    local look = outfit(i == 1 and 1 or 2, 19)
    look.costumeColor = ({11, 10, 2})[i]
    p.id, p.yaw, p.state.look = 1, ({-0.18, 0.26, 2.67})[i], Look.encode(look)
    if i == 2 then return 2.32, 1.56, 0 end
    return i == 1 and 5.12 or 4.93, i == 1 and 1.03 or 0.98, 0
end)
require("tests.mascots_graphics")(renderer)
assert(not window.visible())
print("PASS costumes | both rigs, prints, stockings, owl mask, mascots, running, waving, sitting and swaps")
