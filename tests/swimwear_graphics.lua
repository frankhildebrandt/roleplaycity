local Fabrics = require("games.linden.character.fabrics")
local Hair = require("games.linden.character.hair_catalog")
local Ink = require("games.linden.tattoos.codec")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Swimwear = require("games.linden.character.swimwear")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1440, 960, "Bademode", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {1, 8, 1, 14, 12, 11, 16, 8, 1, 14, 9, 1, 8, 12, 14, 3, 1, 1, 8, 14}
local ink = assert(Ink.encode({[26] = Ink.default(), [29] = Ink.default(), [42] = Ink.default()}))
local cuts = {}
for cut = 1, 43 do
    if Swimwear.names[cut] then
        cuts[#cuts + 1] = cut
        dyes[cut] = dyes[cut] or (cut % 16 + 1)
    end
end
assert(#cuts == 40)

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, 3, body == 1 and 2 or 66
    look.swim, look.swimColor, look.swimPrint = cut, dyes[cut], 1
    look.shoes, look.socks = 4, 4
    return look
end

-- Check the saved look, the two fabric passes and the transition from leg to foot.
local function fitted(look, tattoos)
    local code = Look.encode(look)
    assert(Look.valid(code))
    local saved = Look.decode(code)
    assert(saved.swim == look.swim and saved.swimColor == look.swimColor and saved.swimPrint == look.swimPrint)
    assert(saved.hair == look.hair and saved.body == look.body)
    local _, parts = Wardrobe.fit(saved, tattoos)
    local cloth, stockings = {}, 0
    for i, part in ipairs(parts) do
        assert(part.kind ~= 4)
        if part.kind == 15 then
            assert(part.mesh and part.texture and not part.transparent)
            cloth[#cloth + 1] = part
            if #cloth == 2 then
                local trim, legs = parts[i + 1], parts[i + 2]
                assert(trim.kind == 1 and legs.kind == (look.stockings > 1 and 16 or 1))
                assert(trim.color == parts[1].color and legs.color == trim.color)
                assert(trim.mesh ~= legs.mesh and trim.texture == legs.texture and legs.texture ~= part.texture)
            end
        elseif part.kind == 16 then
            stockings = stockings + 1
        end
    end
    assert(#cloth == 2 and cloth[1].texture == cloth[2].texture and cloth[1].mesh ~= cloth[2].mesh)
    assert(cloth[1].color == Fabrics.palette[look.swimColor] and cloth[1].variant == look.swimPrint)
    assert(cloth[2].color ~= cloth[1].color and cloth[2].variant == 1)
    assert(stockings == (look.stockings > 1 and (look.socks == 4 and 2 or 1) or 0))
    return code, cloth
end

-- Retain one look per hairstyle so the weak texture cache can reuse the skin and hair surfaces.
-- Only long hair needs another mesh, because it lies on the neckline.
local function hairstyles(body)
    local references = {}
    for index = 2, #cuts do
        local cut = cuts[index]
        local look, outfitMesh = outfit(body, cut)
        for style = 1, #Hair.cuts do
            look.hair = style
            local _, parts = Wardrobe.fit(look)
            local cloth, hair
            for _, part in ipairs(parts) do
                if part.kind == 15 and not cloth then cloth = part.mesh end
                if part.kind == 2 then hair = part.mesh end
            end
            local key = style .. ":" .. (Hair.cuts[style][2] == 3 and Swimwear.openings[cut] or "")
            references[key] = references[key] or {parts = parts, hair = hair}
            if style == 1 then outfitMesh = assert(cloth) end
            assert((hair == nil) == (style == 9))
            assert(cloth == outfitMesh and hair == references[key].hair)
        end
    end
end

-- Keep the camera and pose constant across the two rigs. Recolour without reloading geometry.
for first = 2, #cuts, 4 do
    local columns = math.min(4, #cuts - first + 1)
    Studio.sheet(renderer, "swimwear-" .. first, columns, 2, function(p, i)
        local body, cut = math.ceil(i / columns), cuts[first + (i - 1) % columns]
        local look = outfit(body, cut)
        local code, cloth = fitted(look)
        p.id, p.yaw, p.state.look = 1, -0.18, code
        look.swimColor, look.swimPrint, look.stockings, look.shoes = 2, 12, 11, 2
        look.jacket, look.socks, look.top, look.bottom = 4, 1, 2, 2
        look.coat, look.dress, look.costume = 2, 2, 12
        local _, changed = fitted(look)
        for j, part in ipairs(cloth) do
            assert(part.mesh == changed[j].mesh and part.texture == changed[j].texture)
        end
        return body == 1 and 8.95 or 8.5, body == 1 and 0.914 or 0.855, 0
    end)
end

-- Rotate through the full hair catalogue on each rig and give the lined skirt an extra side view.
local function movement(body, phase, name, pose)
    Studio.sheet(renderer, "swimwear-" .. name .. "-" .. body, 5, 4, function(p, i)
        local look = outfit(body, i == 20 and 11 or i + 1)
        local index = phase * 20 + i - 1
        look.hair, look.skin, look.age = index % #Hair.cuts + 1, index % 6 + 1, index % 3 + 1
        look.swimPrint, look.swimColor = index % 16 + 1, (index * 7) % 16 + 1
        pose(p, look, i)
        if i == 20 then p.yaw = 1.52 end
        p.state.look = fitted(look, p.ink)
        local scale = Stature.scale(body, look.height)
        if p.state.sitting then
            p.center = -math.sin(p.yaw) * 0.025
            return 16.3, 0.70, 0
        end
        return 18.8 * scale, (body == 1 and 0.91 or 0.86) * scale, 0
    end)
end

for body = 1, 2 do
    hairstyles(body)
    movement(body, 0, "back", function(p, look)
        look.build, look.fitness, p.yaw = 1, 1, 3.08
    end)
    movement(body, 1, "run", function(p, look, i)
        look.build, look.fitness, look.height = 9, 7, 9
        p.speed, p.distance, p.yaw = 5.8, i * 0.47, -0.76
    end)
    movement(body, 2, "wave", function(p, look)
        look.height, look.build, look.fitness, look.gloves = 1, 1, 7, 2
        look.skin, look.age = 3, 2
        p.state.wave, p.yaw, p.ink = 1.1, 0.48, ink
    end)
    movement(body, 3, "seat", function(p, look)
        look.build, look.fitness, look.stockings, look.shoes = 9, 1, 11, 1
        p.state.sitting, p.yaw = true, 0.97
    end)
end
assert(not window.visible())
print("PASS swimwear | both rigs, all cuts, hair, prints, tattoos, stockings, running, waving and sitting")
