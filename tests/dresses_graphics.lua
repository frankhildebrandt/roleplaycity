local Dresses = require("games.linden.character.dresses")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")
local Torso = require("games.linden.character.torso")

local dyes = {1, 8, 14, 9, 13, 5, 1, 16, 11, 15, 12, 10, 7, 4, 9, 1, 3, 3, 16, 8, 2, 12, 10, 14}
local prints = {1, 1, 2, 1, 10, 8, 1, 11, 1, 3, 1, 7, 1, 12, 1, 1, 15, 9, 8, 2, 1, 10, 11, 4}

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.hair, look.skin = body, body == 1 and 2 or 7, (cut - 1) % 6 + 1
    look.dress, look.dressColor, look.dressPrint = cut, dyes[cut], prints[cut]
    look.socks, look.shoes = 4, cut == 7 and 2 or 1
    return look
end

-- A saved dress must replace the entire outfit, leaving only its own exposed skin for hosiery.
local function fitted(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.dress == look.dress and restored.dressColor == look.dressColor)
    assert(restored.dressPrint == look.dressPrint and restored.dressGraphic == look.dressGraphic)
    assert(restored.stockings == look.stockings and restored.stockingsCuff == look.stockingsCuff)
    assert(restored.chest == look.chest and restored.bust == look.bust and restored.neckline == look.neckline)
    for _, key in ipairs(Torso.sides) do assert(restored[key] == look[key]) end
    local _, parts = Wardrobe.fit(restored)
    local cloth, hosiery = nil, 0
    for i, part in ipairs(parts) do
        if part.kind == 15 and not cloth then
            local style = look.dress == 119 and 41 or look.dress == 120 and look.dressGraphic == 2 and 42
            local code = style and Fabrics.style(look.dressPrint, style) + (look.body - 1) * 32768
            assert(part.variant == (code or look.dressPrint))
            assert(part.mesh and part.texture and part.color == Fabrics.palette[look.dressColor])
            assert(not part.transparent)
            local shorts, trim, legs = parts[i + 1], parts[i + 2], parts[i + 3]
            assert(shorts.kind == 15 and shorts.color == part.color and shorts.variant == 1 and not shorts.transparent)
            assert(trim.kind == 1 and legs.kind == (look.stockings > 1 and 16 or 1))
            assert(trim.mesh and legs.mesh and trim.mesh ~= legs.mesh)
            assert(trim.texture == legs.texture and trim.texture ~= part.texture)
            assert(trim.color == parts[1].color and legs.color == trim.color)
            cloth = part
        elseif part.kind == 16 then
            hosiery = hosiery + 1
        end
    end
    assert(hosiery == (look.stockings > 1 and 2 or 0))
    return assert(cloth)
end

-- Switch the bandeau print without changing the cut, the dye or the separate stockings.
local function street(renderer)
    Studio.sheet(renderer, "dresses-street", 3, 2, function(p, i)
        local column = (i - 1) % 3 + 1
        local look = outfit(i <= 3 and 1 or 2, column == 1 and 119 or 120)
        look.dressColor, look.dressPrint = column == 1 and 53 or 17, 1
        look.dressGraphic, look.skin = column == 3 and 2 or 1, 3
        look.stockings, look.stockingsColor = column == 1 and 36 or 37, 3
        look.stockingsWeave = column == 1 and 6 or 1
        fitted(look)
        p.yaw, p.id, p.state.look = 0.06, 1, Look.encode(look)
        return look.body == 1 and 5.55 or 5.0, look.body == 1 and 1.01 or 0.92, 0
    end)
end

local function catalogue(renderer, first)
    local columns = first < 17 and 5 or 4
    Studio.sheet(renderer, "dresses-" .. first, columns, 2, function(p, i)
        local body, cut = math.ceil(i / columns), first + (i - 1) % columns
        local look = outfit(body, cut)
        local cloth = fitted(look)
        p.yaw, p.state.look = -0.19, Look.encode(look)
        look.dressColor, look.dressPrint, look.stockings = 2, 4, 11
        local changed = fitted(look)
        assert(cloth.mesh == changed.mesh and cloth.texture == changed.texture)
        return body == 1 and 9 or 8.5, body == 1 and 0.91 or 0.86, 0
    end)
end

-- Compare the same neckline at a fixed distance, including opposing left and right corrections.
local function necklines(renderer, name, build, fitness, chest, bust, neckline)
    Studio.sheet(renderer, "dresses-" .. name, 4, 2, function(p, i)
        local look = outfit(i <= 4 and 1 or 2, 21 + (i - 1) % 4)
        look.build, look.fitness, look.dressPrint = build, fitness, 1
        local original, neutral = fitted(look), Look.encode(look)
        look.chest, look.bust, look.neckline = chest, bust, neckline
        if name == "offsets" then
            look.bustL, look.bustR, look.liftL, look.liftR = 5, 1, 1, 5
        end
        local adjusted = fitted(look)
        assert((original.mesh == adjusted.mesh) == (Look.encode(look) == neutral))
        p.yaw, p.state.look = 0.14, Look.encode(look)
        return 4.65, look.body == 1 and 1.34 or 1.23, 0
    end)
end

-- Seat height stays fixed while thigh length and the distance between hands and lap change.
local function seated(renderer)
    local cuts = {3, 7, 11, 15, 19, 23}
    Studio.sheet(renderer, "dresses-seat-heights", #cuts, 4, function(p, i)
        local row = math.ceil(i / #cuts)
        local look = outfit(row <= 2 and 1 or 2, cuts[(i - 1) % #cuts + 1])
        look.build, look.fitness, look.height = 9, 1, row % 2 == 0 and 9 or 1
        look.dressColor, look.dressPrint, look.skin = 1, 1, 2
        p.yaw, p.center, p.state.sitting, p.state.look = 1.06, -0.045, true, Look.encode(look)
        return 10.1, 0.60, 0
    end)
end

-- Cell one is the unchanged base outfit for comparison with the dress silhouettes.
local function movement(renderer, body, name, setup)
    Studio.sheet(renderer, "dresses-" .. name .. "-" .. body, 6, 4, function(p, cut)
        local look = outfit(body, cut)
        look.dressPrint, look.fitness = 1, 7
        setup(p, look)
        local scale = Stature.scale(body, look.height)
        p.state.look = Look.encode(look)
        local target = p.state.sitting and 0.70 or (body == 1 and 0.91 or 0.86)
        if p.state.sitting then p.center = -math.sin(p.yaw) * 0.025 end
        return (p.state.sitting and 16.3 or 18.3) * scale, target * scale, 0
    end)
end

return function(renderer)
    assert(#dyes == 24 and #prints == #dyes and #Dresses.names >= #dyes)
    street(renderer)
    for _, first in ipairs({2, 7, 12, 17, 21}) do catalogue(renderer, first) end
    necklines(renderer, "necklines", 9, 7, 4, 4, 1)
    necklines(renderer, "contours", 9, 7, 7, 7, 5)
    necklines(renderer, "slim", 1, 1, 1, 1, 1)
    necklines(renderer, "offsets", 9, 7, 4, 4, 1)
    for body = 1, 2 do
        movement(renderer, body, "back", function(p, look)
            look.build, look.fitness, p.yaw = 9, 1, 3.08
        end)
        movement(renderer, body, "walk", function(p, look)
            look.height, look.build = 1, 1
            p.speed, p.distance, p.yaw = 1.55, 0.47, 0.52
        end)
        movement(renderer, body, "run", function(p, look)
            look.height, look.build = 9, 9
            p.speed, p.distance, p.yaw = 5.8, 0.47, -0.76
        end)
        movement(renderer, body, "seat", function(p, look)
            look.build, p.state.sitting, p.yaw = 9, true, 1.03
        end)
    end
    Studio.sheet(renderer, "dresses-hems", 4, 2, function(p, i)
        local look = outfit(i <= 4 and 2 or 1, ({7, 12, 16, 18})[(i - 1) % 4 + 1])
        look.height, look.build, look.fitness, look.skin = 5, 5, 5, 3
        look.dressColor, look.dressPrint, look.shoes = 9, 1, 1
        look.stockings, look.stockingsColor, look.stockingsWeave, look.stockingsPrint = 11, 3, 3, 13
        look.stockingsCuff = 7
        p.yaw, p.state.look = 0.24, Look.encode(look)
        return 4.18, 0.451, 0
    end)
    seated(renderer)
    require("tests.dresses_stride")(renderer, outfit)
    print("PASS dresses | both rigs, wardrobe, prints, stockings and motion")
end
