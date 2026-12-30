local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tailoring = require("games.linden.character.tailoring")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1800, 1200, "Abendhosen", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {12, 3, 3, 9, 11, 14, 4, 1, 8, 2}
local prints = {4, 13, 16, 51, 58, 45, 28, 2, 64, 37}
local shoes = {18, 19, 16, 28, 5, 29, 15, 10, 31, 27}
if Look.limits.bottomColor >= 128 and Look.limits.bottomPrint >= 128 then
    dyes = {94, 23, 3, 47, 102, 84, 29, 98, 8, 2}
    prints = {78, 88, 124, 95, 128, 119, 127, 106, 113, 90}
end

local function outfit(body, i)
    local look = Look.neutral()
    look.body, look.bottom, look.bottomColor = body, 50 + i, dyes[i]
    look.outfit, look.trousers, look.top, look.topColor = 8, 8, 5, 10
    look.socks, look.shoeCut, look.shoeColor, look.shoeAccent = 4, shoes[i], 3, 2
    return look
end

-- Inspect the real fitted mesh before handing the saved code to the animated avatar.
local function cloth(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.bottom == look.bottom and restored.bottomPrint == look.bottomPrint)
    assert(restored.bottomColor == look.bottomColor)
    local _, parts = Wardrobe.fit(restored)
    local mesh
    for _, piece in ipairs(parts) do
        if piece.kind == 15 and piece.color == Fabrics.palette[look.bottomColor] and piece.variant == Tailoring.cloth(look, "bottom") then
            assert(piece.mesh and piece.texture and not piece.transparent and not mesh)
            mesh = piece.mesh
        end
    end
    return assert(mesh)
end

local function check(body)
    for i = 1, 10 do
        local look = outfit(body, i)
        for top = 2, Look.limits.top do
            look.top = top
            look.bottomColor, look.bottomPrint = dyes[i], 1
            local fitted = cloth(look)
            look.bottomColor, look.bottomPrint = 12, 8
            assert(cloth(look) == fitted)
        end
        look.top = 5
        local curved = cloth(look)
        look.top, look.outfit = 1, 4
        assert(cloth(look) ~= curved)
        look.top, look.outfit = 5, 8
        look.hipWidth, look.thighSize, look.fullness = 9, 9, 9
        assert(cloth(look) ~= curved)
    end
end

local function raiseArms(p)
    p.state.emote, p.state.wave, p.lead = 10, 1.3, 38
end

local function sprint(p, look, i)
    p.yaw, p.speed, p.distance = -0.59, 5.8, i * 0.44
    look.height, look.build, look.fitness, look.thighSize = 1, 1, 7, 1
    return 7.70, 0.69
end

local function sheet(body, name, setup)
    Studio.sheet(renderer, "bottoms-night-" .. name .. "-" .. body, 5, 2, function(p, i)
        local look = outfit(body, i)
        p.id, p.yaw = 1, 0.18
        local distance, focus = setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        p.state.look = Look.encode(look)
        return distance * scale, focus * scale, 0
    end)
end

for body = 1, 2 do
    check(body)
    local distance, focus = body == 1 and 5.59 or 5.19, body == 1 and 0.59 or 0.546
    sheet(body, "front", function() return distance, focus end)
    sheet(body, "back", function(p, look)
        p.yaw, look.build, look.fitness = 3.42, 9, 1
        look.glutes, look.hipWidth, look.armSize = 9, 9, 9
        return distance, focus
    end)
    sheet(body, "print", function(p, look, i)
        p.yaw, look.bottomPrint, look.stockings = -0.69, prints[i], 6
        if Look.limits.top >= 54 then look.top = 43 + (i + 2 * body - 3) % 12 end
        look.height, look.build, look.fitness = 1, 1, 7
        return distance, focus
    end)
    sheet(body, "walk", function(p, look)
        p.yaw, p.speed, p.lead = 0.87, 1.55, body == 1 and 119 or 107
        look.height, look.fullness, look.armSize = 9, 9, 9
        return 7.30, 0.726
    end)
    sheet(body, "run", sprint)
    sheet(body, "stride", function(p, look, i)
        sprint(p, look, i)
        return 2.70, body == 1 and 0.988 or 0.892
    end)
    sheet(body, "arms", function(p, look)
        raiseArms(p)
        p.yaw, look.armSize, look.fullness, look.hipWidth = 1.16, 9, 9, 9
        return 9.79, 1.032
    end)
    sheet(body, "seat", function(p, look)
        p.state.sitting, p.yaw, p.center = true, 0.39, -0.022
        look.height, look.build, look.fitness = 9, 9, 7
        look.hipWidth, look.thighSize, look.belly, look.armSize = 9, 9, 9, 9
        return 6.30, 0.535
    end)
end

-- Each column keeps the same angle and detail on both rigs.
local details = {
    waist = {{1, 0.29}, {2, -0.36}, {3, 0.86}, {4, 0.93}, {9, 0.86}},
    stage = {{5, 0.85}, {6, 0.93}, {7, 0.57}, {8, 0.78}, {10, 0.21}},
}
for name, cuts in pairs(details) do
    Studio.sheet(renderer, "bottoms-night-" .. name, 5, 2, function(p, i)
        local body = i <= 5 and 1 or 2
        local cut, yaw = unpack(cuts[(i - 1) % 5 + 1])
        raiseArms(p)
        p.yaw, p.id, p.state.look = yaw, 1, Look.encode(outfit(body, cut))
        if cut == 3 then return 3.27, body == 1 and 0.805 or 0.74, 0 end
        if name == "waist" or cut == 8 then return 3.08, body == 1 and 0.88 or 0.800, 0 end
        if cut == 5 then return 3.95, body == 1 and 0.733 or 0.660, 0 end
        if cut == 10 then return 3.62, 0.302, 0 end
        return 4.12, body == 1 and 0.505 or 0.458, 0
    end)
end
assert(not window.visible())
print("PASS bottoms night | ten cuts, both rigs, waist and shape cache, arms, walk, run, seat")
