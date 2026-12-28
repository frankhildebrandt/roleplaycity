local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tailoring = require("games.linden.character.tailoring")
local Tops = require("games.linden.character.tops")
local Wardrobe = require("games.linden.character.wardrobe")

local dyes = {14, 9, 11, 12, 15, 8, 16, 3, 1, 2, 7, 9, 14, 4, 2, 10}
local prints = {60, 16, 37, 23, 7, 38, 45, 59, 1, 1, 48, 11, 24, 27, 35, 1}
local motifs = {[35] = 2, [36] = 16, [42] = 20}
assert(#Tops.names >= 26 + #dyes and #dyes == 16 and #prints == #dyes)

-- A layered outfit must keep its own exposed skin, fabric and print through a save round-trip.
local function fitted(look)
    local code = Look.encode(look)
    local restored = Look.decode(code)
    assert(Look.encode(restored) == code and restored.top == look.top)
    local _, parts = Wardrobe.fit(restored)
    local top, colors = nil, {}
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(part.mesh and part.texture and not part.transparent)
            colors[part.color] = true
            if part.color == Fabrics.palette[look.topColor] then
                assert(not top)
                top = part
                local trim = parts[i + 1]
                assert(trim.kind == 1 and trim.texture ~= part.texture and trim.color == parts[1].color)
            end
        end
    end
    assert(top and top.variant == Tailoring.print(look, "top"))
    for _, slot in ipairs({"bra", "swimTop", "jacket"}) do
        if look[slot] > 1 then assert(colors[Fabrics.palette[look[slot .. "Color"]]], slot) end
    end
    return code
end

local function sheet(renderer, body, name, setup, raw)
    local file = "tops-mode-" .. name .. "-" .. body .. (raw and ".raw" or "")
    Studio.sheet(renderer, file, 4, 4, function(p, i)
        local look = Look.neutral()
        look.body, look.skin, look.hair = body, (i - 1) % 6 + 1, 1
        look.top, look.topColor, look.trousers = 26 + i, dyes[i], (i - 1) % 8 + 1
        p.yaw, p.id = 0.06, 1
        setup(p, look, i)
        p.state.look = fitted(look)
        local scale = Stature.scale(body, look.height)
        local focus = body == 1 and 1.26 or 1.16
        if p.state.sitting then focus = focus - Stature.seatDrop(body, scale) end
        return 6.40 * scale, focus * scale, 0
    end)
    return "build/" .. file
end

local function foundation(look, i)
    look.topColor = 7
    if i % 2 == 1 then look.bra, look.braColor = 4, 8
    else look.swimTop, look.swimTopColor = 2, 12 end
end

return function(renderer)
    for body = 1, 2 do
        require("tests.tops_mode_pixels")(renderer, body, sheet)
        sheet(renderer, body, "front", function() end)
        sheet(renderer, body, "back", function(p, look)
            p.yaw, look.build, look.fitness = 3.04, 9, 1
        end)
        sheet(renderer, body, "druck", function(p, look, i)
            p.yaw, look.topPrint, look.topMotif = -0.29, prints[i], motifs[look.top] or 1
        end)
        sheet(renderer, body, "winken", function(p, look, i)
            foundation(look, i + 1)
            p.state.wave, p.yaw = 1.1, 0.53
            look.height, look.build, look.fitness = 1, 1, 7
        end)
        sheet(renderer, body, "jacke", function(p, look, i)
            foundation(look, i)
            look.jacket, look.jacketColor = 3, 1
            look.build, look.fitness, look.chest, look.bust = 1, 7, 5, 7
            look.bustL, look.liftL, look.bustR, look.liftR = 5, 1, 1, 5
            p.lead, p.speed, p.yaw = 33, 2.75, -0.38
        end)
        sheet(renderer, body, "sitzen", function(p, look)
            p.state.sitting, p.yaw = true, 0.84
            look.height, look.build, look.fitness = 9, 9, 7
        end)
    end
    assert(not window.visible())
    print("PASS tops-mode | 16 new cuts on both rigs, front, back, prints, underwear, bikini, jacket and seat")
end
