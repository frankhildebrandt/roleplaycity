local Coats = require("games.linden.character.coats")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1200, 820, "Jacken", true)
assert(not window.visible())
window.limit(0)
window.resize(1900, 1640)
local renderer = Renderer.new(1024, require("engine.client.shader"))
-- Let the hidden window settle on its final display scale before the first clipped sheet.
for _ = 1, 3 do
    window.begin()
    overlay.clear(0x243b42)
    window.finish()
end
local dyes = {9, 3, 14, 16, 1, 8, 6, 12, 15, 4, 7, 7, 6, 5, 3, 11, 13, 9, 14, 10}
local prints = {1, 13, 3, 5, 4, 2, 9, 6, 8, 7, 1, 1, 3, 11, 4, 15, 10, 12, 16, 14}
dyes[21], prints[21] = 2, 17
assert(#Coats.names == #dyes + 1 and #prints == #dyes)

local function outfit(body, i)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, (i - 1) % 6 + 1, 1
    look.coat, look.coatColor, look.coatPrint = i + 1, dyes[i], prints[i]
    look.trousers, look.lower, look.shoes = (i - 1) % 8 + 1, 3, (i - 1) % 3 + 1
    return look
end

-- The matching legacy outfit must still split at the waist when a jacket is worn.
local function fitted(look)
    local _, parts = Wardrobe.fit(look)
    local cloth, trousers, shirts
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(not cloth and not part.transparent and part.variant == look.coatPrint)
            assert(part.mesh and part.texture and part.color == Fabrics.palette[look.coatColor])
            if Coats.closed[look.coat] then
                local trim = parts[i + 1]
                assert(trim.kind == 1 and trim.mesh and trim.texture and trim.texture ~= part.texture)
                assert(not trim.transparent and trim.color == parts[1].color)
            end
            cloth = part
        elseif part.kind == 4 and part.accent == Wardrobe.dye[look.dye] and not shirts
            and not Coats.closed[look.coat] then
            shirts = part
        elseif (part.kind == 4 and part.accent) or (part.kind == 14 and part.variant == 3) then
            assert(not trousers and not part.transparent)
            trousers = part.mesh
        end
    end
    assert((shirts == nil) == (Coats.closed[look.coat] == true))
    return assert(cloth), assert(trousers)
end

local function sheet(body, name, setup)
    Studio.sheet(renderer, "coats-" .. name .. "-" .. body, 5, 4, function(p, i)
        local look = outfit(body, i)
        p.yaw, p.id = 0.08, 1
        setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        local target = body == 1 and 1.232 or 1.132
        if p.state.sitting then target = target - Stature.seatDrop(body, scale) end
        p.state.look = Look.encode(look)
        local saved = Look.decode(p.state.look)
        assert(saved.coat == look.coat and saved.coatColor == look.coatColor and saved.coatPrint == look.coatPrint)
        if name == "wave" then
            p.center = -0.035
            return 11.10 * scale, (target + 0.095) * scale, 0
        end
        local distance = (name == "front" or name == "back") and 10.44 or 8.58
        return distance * scale, target * scale, 0
    end)
end

for body = 1, 2 do
    for i = 1, #dyes do
        local look = outfit(body, i)
        look.outfit = ({1, 4, 5, 6})[(i - 1) % 4 + 1]
        look.trousers = look.outfit
        local a, pants = fitted(look)
        look.coatColor, look.coatPrint = 2, 16
        local b, same = fitted(look)
        assert(a.mesh == b.mesh and a.texture == b.texture and pants == same)
        look.trousers = look.trousers % 8 + 1
        local c, other = fitted(look)
        assert(c.mesh == b.mesh and other ~= same)
    end
    sheet(body, "front", function(_, look) look.coatPrint = 1 end)
    sheet(body, "back", function(p, look) p.yaw, look.coatPrint = math.pi, 1 end)
    sheet(body, "prints", function(p, look)
        p.yaw, look.build, look.fitness = -0.5, 9, 1
    end)
    sheet(body, "wave", function(p, look)
        p.state.wave, p.yaw = 1.1, 0.51
        look.height, look.build, look.fitness = 1, 1, 7
    end)
    sheet(body, "seat", function(p, look)
        p.state.sitting, p.yaw = true, -0.68
        look.height, look.build, look.fitness = 9, 9, 7
    end)
    sheet(body, "run", function(p, look, i)
        p.speed, p.distance, p.yaw = 5.8, i * 0.42, 2.35
        look.height, look.build, look.fitness, look.hair = 1, 1, 1, 8
    end)
end
assert(not window.visible())
print("PASS coats | 21 cuts on both rigs, trousers, dyes, prints, front, back, wave, seat and run")
