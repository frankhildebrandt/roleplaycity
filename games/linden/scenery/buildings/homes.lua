local Materials = require("games.linden.scenery.materials")
local patina = require("games.linden.scenery.buildings.patina")
local Wall = require("games.linden.scenery.buildings.wall")
local balcony = require("games.linden.scenery.buildings.balcony")
local Homes = {}
local walls = require("games.linden.scenery.buildings.render")
local timber = Materials.palette(Materials.planks, {0x92563d, 0xad7047, 0x7d4d39})
local shutters = Materials.palette(Materials.planks, {0x38695b, 0x975040, 0x466278})
local clay = Materials.roof + 0x9f5441

-- Each elevation keeps its windows, so none of them vanishes while the player walks away.
local function distantCottage(k, width, depth, eave, color)
    for s = -1, 1, 2 do
        local z = s * depth / 2
        local front = Wall.new(k, width, z, color)
        local function windows(y, w, h)
            front:framed(y, h, 2, width * 0.56, w, function(x) return k:windowColor(x, y, z, k.glass) end)
        end
        windows(1.68, 1.65, 1.55)
        windows(eave - 1.35, 1.5, 1.51)
        front:fill(eave)
        local side = Wall.new(k, depth, s * width / 2, color, true)
        side:framed(1.74, 1.62, 3, depth * 0.32, 1.51, k.glass)
        side:fill(eave)
    end
end

local function cottageWalls(k, width, depth, eave, color)
    if k.detail >= 2 then return distantCottage(k, width, depth, eave, color) end
    k:body(width, depth, eave, color)
    local z = depth / 2
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:window(s * width * 0.28, 1.68, t * z, 1.65, 1.55, k.glass)
            k:window(s * width * 0.28, eave - 1.35, t * z, 1.5, 1.51, k.glass)
        end
    end
end

-- The chimney leaves one side of the roof behind the ridge.
function Homes.flue(b)
    return (b.seed % 2 == 0 and 1 or -1) * b.w * 0.88 * 0.28, -b.d * 0.8 * 0.27
end

function Homes.cottage(k, b)
    local cabin = b.kind == "chalet"
    local skins = cabin and timber or walls
    local wall = skins[b.seed % #skins + 1]
    local wood = cabin and Materials.planks + 0x603e33 or shutters[b.seed % #shutters + 1]
    local tiles = b.seed % 4 == 1 and clay or k.slate
    wall, tiles = patina(b, wall, tiles)
    local width, depth, eave = b.w * 0.88, b.d * 0.8, b.h * 0.63
    local z = depth / 2
    local alongX = not cabin and b.seed % 3 == 1
    cottageWalls(k, width, depth, eave, wall)
    k:gable(0, 0, b.w, b.d * 0.95, eave, b.h, wall, tiles, alongX)
    if k.detail == 3 then return end
    local flue, back = Homes.flue(b)
    k:box(flue, (eave + b.h) / 2, back, 0.85, b.h - eave, 0.92, Materials.brick + 0x955142)
    if k.detail == 2 then return end
    for s = -1, 1, 2 do
        for i = -1, 1 do
            k:framed((width / 2 + 0.04) * s, 1.74, i * depth * 0.32, 1.51, 1.62, k.glass, true)
        end
    end
    k:box(flue, b.h - 0.11, back, 1.05, 0.21, 1.14, k.trim)
    k:door(0, z, 1.56, 2.45, wood)
    if not alongX then k:window(0, eave + 0.96, b.d * 0.475, 1.05, 1.23, k.glass) end
    if cabin then
        balcony(k, 0, eave - 2.35, z, width * 0.84, b.d * 0.085, wood)
    else
        k:box(0, 2.79, z + 0.43, 3.17, 0.18, 1.08, tiles, 0, 0.22)
    end
    if k.detail == 1 then return end
    k:box(0, eave - 2.57, 0, width + 0.2, 0.13, depth + 0.17, cabin and wood or k.trim)
    for s = -1, 1, 2 do
        local post = cabin and eave - 2.35 or 2.72
        k:box(s * (cabin and width * 0.38 or 1.38), post / 2, z + 0.73, 0.18, post, 0.18, wood)
        for i = -1, 1, 2 do
            k:box(s * width * 0.28 + i * 1.17, 1.68, z + 0.07, 0.42, 1.79, 0.1, wood)
        end
    end
end

return Homes
