local Materials = require("games.linden.scenery.materials")
local Wall = require("games.linden.scenery.buildings.wall")
local Port = {}
local blue, white, ochre = 0x315367, Materials.exterior(Materials.plaster + 0xede4cc), 0xd19235

function Port.depot(k, b)
    local w, d, eave = b.w * 0.96, b.d * 0.91, b.h * 0.69
    local steel = Materials.iron + (b.seed % 2 == 0 and 0x728283 or 0x887a6f)
    k:body(w, d, eave, steel)
    local span = (w + 0.32) / 3
    for i = -1, 1 do
        k:gable(i * span, 0, span, d + 0.32, eave, b.h, steel, k.slate)
    end
    if k.detail == 3 then return end
    local z = d / 2
    k:box(0, eave * 0.81, z, w + 0.16, 0.53, 0.42, blue)
    for i = -1, 1 do
        local x = i * w / 3
        local gate = w * 0.217
        k:panel(x, eave * 0.338, z + 0.1, gate, eave * 0.675, k.iron)
        if k.detail <= 1 then
            k:window(x, eave + 0.91, z + 0.16, gate * 0.62, 1.21, k.glass)
            k:window(x, eave * 0.67, -z, gate, 1.51, k.glass)
            k:panel(x, eave * 0.33, z + 0.12, gate - 0.43, eave * 0.646, Materials.iron + 0x677577)
            k:box(x, eave * 0.694, z + 0.27, gate + 0.47, 0.21, 0.81, blue)
            for s = -1, 1, 2 do
                k:framed(s * (w / 2 + 0.05), eave * 0.67, i * d * 0.31, d * 0.24, 1.51, k.glass, true)
            end
        end
        if k.detail == 0 then
            for j = 1, 7 do k:panel(x, eave * 0.081 * j, z + 0.15, gate - 0.43, 0.056, k.iron) end
            for j = -1, 1 do k:panel(x + gate * j * 0.26, eave * 0.448, z + 0.17, gate * 0.2, 0.43, blue) end
            for s = -1, 1, 2 do
                k:box(x + s * (gate / 2 + 0.29), 0.55, z + 0.46, 0.19, 1.43, 0.19, ochre)
            end
        end
    end
end

local function distantTerminal(k, w, d, h)
    local function face(span, offset, glass, side)
        local wall = Wall.new(k, span, offset, white, side)
        wall:fill(0.085)
        wall:fill(0.995, blue)
        wall:row(h * 0.273, h * 0.314, 1, 0, glass, k.glass)
        wall:fill(h * 0.63)
    end
    for s = -1, 1, 2 do
        face(w * 0.94, s * d * 0.355, w * 0.91)
        face(d * 0.71, s * w * 0.47, d * 0.65, true)
    end
end

function Port.terminal(k, b)
    local w, d, h = b.w, b.d, b.h
    local z = d * 0.355
    if k.detail ~= 2 then k:body(w * 0.94, d * 0.71, h * 0.63, white) end
    k:box(0, h * 0.62, 0, w, h * 0.071, d * 0.99, blue)
    k:box(-w * 0.254, h * 0.709, 0, w * 0.29, h * 0.151, d * 0.61, k.glass)
    k:box(-w * 0.254, h * 0.802, 0, w * 0.33, h * 0.05, d * 0.66, white)
    if k.detail == 3 then return end
    k:box(-w * 0.254, h * 0.9, 0, 0.16, h * 0.2, 0.16, k.iron)
    k:box(-w * 0.254 + 0.76, h * 0.947, 0, 1.51, h * 0.084, 0.06, 0xb54b3e)
    if k.detail == 2 then return distantTerminal(k, w, d, h) end
    k:box(0, 0.54, 0, w * 0.941, 0.91, d * 0.73, blue)
    for s = -1, 1, 2 do
        k:panel(0, h * 0.273, s * (z + 0.03), w * 0.91, h * 0.314, k.glass)
        k:panel(s * (w * 0.47 + 0.03), h * 0.273, 0, d * 0.65, h * 0.314, k.glass, true)
    end
    k:door(0, z + 0.1, 3.13, h * 0.4, blue)
    for i = -3, 3 do
        if i ~= 0 then
            k:box(i * w * 0.145, h * 0.297, d * 0.455, 0.32, h * 0.594, 0.32, white)
            k:box(i * w * 0.145, 0.44, d * 0.455, 0.46, 1.21, 0.46, blue)
        end
    end
    if k.detail ~= 0 then return end
    for s = -1, 1, 2 do
        for i = 1, 6 do
            k:box(i * w * 0.072 * s, h * 0.274, z + 0.066, 0.11, h * 0.333, 0.12, blue)
            k:panel(i * w * 0.072 * s, h * 0.274, -z - 0.066, 0.11, h * 0.333, blue)
        end
        k:box(w * s * 0.27, h * 0.51, z + 0.05, w * 0.336, 0.16, 0.17, blue)
        k:box(-w * 0.254 + s * 1.43, h * 0.71, d * 0.304, 0.14, h * 0.15, 0.16, white)
    end
end

return Port
