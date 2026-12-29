local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tops = require("games.linden.character.tops")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1980, 1260, "Oberteile", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
if arg[3] == "profile" then return require("tests.tops_profile")(renderer) end
local dyes = {9, 16, 3, 1, 14, 11, 8, 12, 4, 7, 1, 14, 10, 9, 3, 8, 13, 16, 1, 14, 9, 16, 13, 11}
local prints = {1, 11, 13, 6, 7, 14, 12, 16, 3, 5, 2, 9, 10, 8, 15, 4, 3, 5, 6, 7, 12, 11, 2, 3}
dyes[25], prints[25] = 7, 17
assert(#dyes == 25 and #prints == #dyes)

local function outfit(body, index)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, (index - 1) % 6 + 1, 1
    look.top, look.topColor, look.topPrint = index + 1, dyes[index], prints[index]
    look.trousers, look.lower = (index - 1) % 8 + 1, 3
    return look
end

-- Check the actual GPU parts and catch the legacy matching-suit shortcut hiding a top.
local function fitted(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.top == look.top and restored.topColor == look.topColor and restored.topPrint == look.topPrint)
    local _, parts = Wardrobe.fit(restored)
    local cloth, pants, skin
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(not cloth and part.variant == look.topPrint and not part.transparent)
            assert(part.mesh and part.texture and part.color == Fabrics.palette[look.topColor])
            local trim = parts[i + 1]
            assert(trim.kind == 1 and trim.color == parts[1].color and not trim.transparent)
            assert(trim.mesh and trim.texture and trim.texture ~= part.texture)
            cloth, skin = part, trim.mesh
        elseif (part.kind == 4 and part.accent) or (part.kind == 14 and part.variant <= 5) then
            assert(not pants and not part.transparent)
            pants = part.mesh
        end
    end
    return assert(cloth), assert(pants), assert(skin)
end

-- Recreate the narrow editor build, then alternate the trousers with opposing left/right adjustments.
local function waistbands(body)
    local look = outfit(body, 7)
    look.height, look.build, look.fitness = 9, 1, 7
    look.outfit, look.trousers, look.jacket = 8, 2, 1
    look.chest, look.bust, look.neckline = 5, 7, 1
    look.topColor, look.topPrint, look.skin = 5, 1, 2
    local angles = {-0.42, 0, 0.90, 2.85, 0.50, -1.11, 0.63, -2.54}
    Studio.sheet(renderer, "tops-bund-" .. body, 4, 2, function(p, i)
        p.yaw, p.id, p.state.look = angles[i], 1, Look.encode(look)
        local scale = Stature.scale(body, look.height)
        local focus = (body == 1 and 1.055 or 0.964) * scale
        if i == 3 then p.state.wave = 1.1 end
        if i == 5 or i == 6 then p.speed, p.distance = 5.8, i * 0.47 end
        if i >= 7 then
            p.state.sitting = true
            focus = focus - Stature.seatDrop(body, scale) * scale
        end
        return 2.8 * scale, focus, 0
    end)
    local _, _, neutral = fitted(look)
    look.bustL, look.bustR, look.liftL, look.liftR = 1, 5, 5, 1
    local top, _, denim = fitted(look)
    assert(denim ~= neutral)
    for _, trousers in ipairs({1, 4, 3, 5, 7, 6, 8, 2}) do
        look.trousers = trousers
        local other, _, skin = fitted(look)
        local same = trousers == 2 or (trousers >= 4 and trousers <= 6)
        assert(top.mesh == other.mesh and (denim == skin) == same)
    end
end

-- Show the six necklines at the same scale, close enough to inspect the folded collars.
local function necklines(body)
    Studio.sheet(renderer, "tops-ausschnitte-" .. body, 3, 2, function(p, i)
        local look = outfit(body, 18 + i)
        look.topPrint, look.trousers = 1, i % 2 + 1
        look.skin = ({3, 1, 4, 2, 5, 3})[i]
        p.yaw, p.id, p.state.look = 0.18 * (-1)^i, 1, Look.encode(look)
        return 3.40, body == 1 and 1.275 or 1.175, 0
    end)
end

local function sheet(body, name, setup)
    Studio.sheet(renderer, "tops-" .. name .. "-" .. body, 6, 4, function(p, i)
        local look = outfit(body, i)
        p.yaw, p.id = 0.10, 1
        setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        local focus = (body == 1 and 1.26 or 1.16) * scale
        if p.state.sitting then focus = focus - Stature.seatDrop(body, scale) * scale end
        p.state.look = Look.encode(look)
        return 6.65 * scale, focus, 0
    end)
end

require("tests.tops_mode_graphics")(renderer)
if arg[3] == "mode" then return end

for body = 1, 2 do
    for i = 1, #dyes do
        local look = outfit(body, i)
        look.outfit = look.trousers
        local cloth, pants = fitted(look)
        look.topColor, look.topPrint = 2, 4
        local other, same = fitted(look)
        assert(cloth.mesh == other.mesh and cloth.texture == other.texture and pants == same)
        look.trousers = look.trousers % 8 + 1
        local changed, different = fitted(look)
        assert(cloth.mesh == changed.mesh and pants ~= different)
    end
    waistbands(body)
    necklines(body)
    sheet(body, "front", function(_, look) look.topPrint = 1 end)
    sheet(body, "prints", function(p) p.yaw = -0.31 end)
    sheet(body, "back", function(p, look)
        p.yaw, look.build, look.fitness = 3.02, 9, 1
    end)
    sheet(body, "wave", function(p, look)
        p.state.wave, p.yaw = 1.1, 0.53
        look.height, look.build, look.fitness = 1, 1, 7
    end)
    sheet(body, "run", function(p, look, index)
        p.speed, p.distance, p.yaw = 5.8, 0.47 * index, -1.02
        look.height, look.build, look.fitness = 9, 1, 1
    end)
    sheet(body, "seat", function(p, look)
        p.state.sitting, p.yaw = true, -0.66
        look.height, look.build, look.fitness = 9, 9, 7
    end)
end
assert(not window.visible())
print("PASS tops | both rigs, " .. (#Tops.names - 1) .. " cuts, necklines, dyes, prints, waistbands, wave, run and seat")
