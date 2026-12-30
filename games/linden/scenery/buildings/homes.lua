local Materials = require("games.linden.scenery.materials")
local patina = require("games.linden.scenery.buildings.patina")
local Wall = require("games.linden.scenery.buildings.wall")
local Homes = {}
local walls = Materials.palette(Materials.plaster, {0xdba77e, 0xdec89e, 0xe9d9c0, 0xd0985c, 0xa2b4a1})
table.insert(walls, 3, Materials.brick + 0xbc7360)
local timber = Materials.palette(Materials.planks, {0x92563d, 0xad7047, 0x7d4d39})
local shutters = Materials.palette(Materials.planks, {0x38695b, 0x975040, 0x466278})
local clay = Materials.roof + 0x9f5441
local panes = Materials.palette(Materials.glass, {0x587787, 0x446174, 0x668894, 0x496471})

local function balcony(k, x, y, z, width, depth, color)
    k:box(x, y, z + depth / 2, width, 0.19, depth, color)
    if k.detail > 0 then
        k:panel(x, y + 0.48, z + depth, width, 0.9, color)
        return
    end
    k:box(x, y + 0.89, z + depth, width, 0.15, 0.13, color)
    for s = -1, 1, 2 do
        k:box(x + s * (width / 2 - 0.06), y + 0.89, z + depth / 2, 0.12, 0.13, depth, color)
    end
    local count = math.ceil(width / 0.48)
    for i = 0, count do
        k:box(x + (i / count - 0.5) * (width - 0.14), y + 0.47, z + depth, 0.1, 0.87, 0.1, color)
    end
end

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

local function distantBlock(k, w, d, eave, color, floors)
    local step = (eave - 3.8) / floors
    for s = -1, 1, 2 do
        local z = s * d / 2
        local front = Wall.new(k, w, z, color)
        local side = Wall.new(k, d, s * w / 2, color, true)
        front:row(1.85, 3.7, 1, 0, w - 0.5, k.iron)
        for i = 1, floors do
            local y = 3.8 + (i - 0.5) * step
            front:framed(y, 1.68, 5, w * 0.189, 1.92, function(x, column)
                local pane = panes[(i + k.b.seed + column) % #panes + 1]
                return k:windowColor(x, y, z, pane)
            end)
            side:framed(y, 1.68, 3, d * 0.28, 1.78, k.glass)
        end
        front:fill(eave)
        side:fill(eave)
    end
end

function Homes.block(k, b)
    local w, d = b.w * 0.92, b.d * 0.87
    local flat = b.seed % 3 == 0
    local eave = b.h - (flat and 1.6 or 3.2)
    local wall, tiles = patina(b, walls[b.seed % #walls + 1], b.seed % 4 == 1 and clay or k.slate)
    if flat then
        k:box(0, eave, 0, w + 0.5, 0.55, d + 0.5, Materials.asphalt + 0x425665)
        k:box(-w * 0.15, eave + 0.8, 0, w * 0.51, 1.6, d * 0.74, Materials.concrete + 0x877b72)
    else
        local alongX = b.seed % 3 == 2
        k:gable(0, 0, w + 0.5, d + 0.5, eave, b.h, wall, tiles, alongX)
        if not alongX and k.detail <= 1 then
            k:window(0, eave + 1.2, d / 2 + 0.25, 1.57, 1.48, k.glass)
        end
    end
    local floors = math.floor((eave - 3.8) / 3 + 0.5)
    if k.detail >= 2 then return distantBlock(k, w, d, eave, wall, floors) end
    k:body(w, d, eave, wall)
    local step = (eave - 3.8) / floors
    for s = -1, 1, 2 do
        local z = s * d / 2
        k:panel(0, 1.85, z + s * 0.03, w - 0.5, 3.7, k.iron)
        for i = 1, floors do
            local y = 3.8 + (i - 0.5) * step
            for j = -2, 2 do
                local pane = panes[(i + b.seed + j) % #panes + 1]
                local x = j * w * 0.189
                k:window(x, y, z, 1.92, 1.68, pane)
                if s == 1 and math.abs(j) == b.seed % 2 + 1 then
                    balcony(k, x, y - 1.05, z, 2.86, d * 0.064, k.iron)
                end
            end
            for j = -1, 1 do
                k:framed(s * (w / 2 + 0.06), y, j * d * 0.28, 1.78, 1.68, k.glass, true)
            end
        end
    end
    k:box(0, 3.7, 0, w + 0.42, 0.33, d + 0.54, k.trim)
    k:door(0, d / 2, 2.15, 2.9, Materials.planks + 0x71463d)
    for s = -1, 1, 2 do
        k:box(w * 0.48 * s, eave / 2, d / 2, 0.48, eave, 0.28, k.trim)
        k:panel(w * 0.275 * s, 1.99, d / 2 + 0.064, w * 0.344, 2.47, k.glass)
        k:panel(w * 0.275 * s, 1.99, -d / 2 - 0.064, w * 0.344, 2.47, k.glass)
        k:panel(w * 0.5 * s + s * 0.052, 1.99, 0, d * 0.82, 2.47, k.glass, true)
        if k.detail == 0 then
            for j = 1, 2 do k:box((0.125 + 0.1 * j) * w * s, 1.97, d / 2 + 0.1, 0.11, 2.63, 0.11, k.iron) end
        end
    end
end

return Homes
