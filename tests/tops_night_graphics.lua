local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tailoring = require("games.linden.character.tailoring")
local Wardrobe = require("games.linden.character.wardrobe")

local dyes = {14, 11, 3, 8, 9, 4, 16, 2, 1, 12, 3, 10}
local evening = {76, 101, 30, 118, 49, 22, 39, 17, 97, 102, 3, 127}
local prints = Fabrics.prints[128] and {101, 118, 106, 115, 96, 73, 99, 111, 85, 124, 1, 67}
    or {60, 16, 2, 61, 11, 3, 28, 8, 62, 58, 1, 23}

-- Check the actual GPU parts after the same selection and save round-trip as the editor.
local function fitted(look)
    local code = Look.encode(look)
    local saved = Look.decode(code)
    assert(saved.top == look.top and saved.topColor == look.topColor and Look.encode(saved) == code)
    local _, parts = Wardrobe.fit(saved)
    local colors, top = {}, false
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(part.mesh and part.texture and not part.transparent)
            colors[part.color] = true
            local trim = parts[i + 1]
            if part.color == Fabrics.palette[look.topColor] and trim and trim.kind == 1 then
                assert(trim.mesh and trim.texture ~= part.texture and not trim.transparent)
                assert(part.variant == Tailoring.print(look, "top") and not top)
                top = true
            end
        end
    end
    for _, slot in ipairs({"bra", "swimTop", "jacket"}) do
        if look[slot] > 1 then assert(colors[Fabrics.palette[look[slot .. "Color"]]], slot) end
    end
    assert(top, look.top)
    return code
end

local function sheet(renderer, body, label, setup)
    Studio.sheet(renderer, "tops-night-" .. label .. "-" .. body, 4, 3, function(p, i)
        local look = Look.neutral()
        look.body, look.skin, look.hair = body, (i - 1) % 6 + 1, 1
        Dressing.set(look, "top", 42 + i)
        look.topColor = Fabrics.colors[evening[i]] and evening[i] or dyes[i]
        look.trousers, p.id, p.yaw = (i - 1) % 8 + 1, 1, 0.045
        setup(p, look, i)
        p.state.look = fitted(look)
        local scale = Stature.scale(body, look.height)
        local focus = body == 1 and 1.26 or 1.16
        if p.state.sitting then focus = focus - Stature.seatDrop(body, scale) end
        return 4.94 * scale, focus * scale, 0
    end)
end

-- The blouse is short in front but has a long back over the briefs, including at a full stride.
local function blouse(renderer, body)
    local cuts = {5, 7, 18}
    Studio.sheet(renderer, "tops-night-bluse-" .. body, 4, 3, function(p, i)
        local look = Look.neutral()
        local pose = (i - 1) % 4 + 1
        look.body, look.hair, look.outfit, look.trousers, look.bra = body, 9, 8, 8, 3
        look.top, look.topColor, look.briefs, look.briefsColor = 50, 3, cuts[math.ceil(i/4)], 46
        local size = pose == 1 and 1 or 9
        look.build, look.fitness = size, size == 1 and 7 or 1
        for _, key in ipairs(Figure.fields) do look[key] = size end
        if pose < 3 then
            p.state.sitting, p.yaw, p.tilt = true, pose == 1 and math.pi or 2.77, math.rad(-14)
        else
            p.speed, p.lead, p.yaw = 5.8, 45, pose == 3 and 2.45 or 0
        end
        p.state.look = fitted(look)
        local hip = body == 1 and 1.01 or 0.92
        return 5.2, p.state.sitting and hip - 0.47 or hip, 2
    end)
end

return function(renderer)
    for body = 1, 2 do
        blouse(renderer, body)
        sheet(renderer, body, "front", function() end)
        sheet(renderer, body, "back", function(p, look)
            p.yaw, look.build, look.fitness = math.pi + 0.07, 9, 1
        end)
        sheet(renderer, body, "druck", function(p, look, i)
            p.yaw, look.topPrint = -0.32, prints[i]
            if look.top == 53 then look.topMotif = Fabrics.motifs[32] and 32 or 11 end
        end)
        sheet(renderer, body, "winken", function(p, look, i)
            p.state.wave, p.yaw = 1.1, 0.57
            look.build, look.fitness, look.height = 1, 7, 1
            look.armSize, look.neckline, look.cleavage = 9, 5, 5
            if i % 2 == 0 then look.bra, look.braColor = 4, 8
            else look.swimTop, look.swimTopColor = 2, 12 end
            look.topColor = 7
        end)
        sheet(renderer, body, "jacke", function(p, look, i)
            p.lead, p.speed, p.yaw = 33, 2.75, -0.38
            look.topColor, look.jacket, look.jacketColor = 7, 3, 1
            look.build, look.fitness, look.chest, look.bust = 1, 7, 5, 7
            look.bustL, look.liftL, look.bustR, look.liftR = 5, 1, 1, 5
            if i % 2 == 1 then look.bra, look.braColor = 4, 8
            else look.swimTop, look.swimTopColor = 2, 12 end
        end)
        sheet(renderer, body, "sitzen", function(p, look)
            p.state.sitting, p.yaw = true, -0.75
            look.height, look.build, look.fitness = 9, 9, 7
            look.fullness, look.hipWidth, look.belly, look.armSize = 9, 9, 9, 9
        end)
    end
    assert(not window.visible())
    print("PASS tops-night | 12 cuts, both rigs, prints, raised arms, jackets, asymmetric fits and seat")
end
