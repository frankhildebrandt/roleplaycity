local Stairs = require("games.linden.klint.waterfront.stairs")
local M = require("games.linden.scenery.materials")
local concrete, cheek, nosing = M.concrete + 0x777368, M.concrete + 0x5f5c54, M.concrete + 0x98937f
local weed, steel = M.salt + 0x3c413b, M.iron + 0x8b9391
local half, tread, rise, sea = Stairs.half, Stairs.tread, Stairs.rise, -3
local low = Stairs.step(Stairs.length)

-- A cheek wall on either side closes the flight down to the bed.
local function wall(k, side)
    local x, front, last = side * half, Stairs.front, Stairs.length
    local function face(a, y1, b, y2, color)
        k:tri(x, y1, a, x, y2, b, x, Stairs.bed, b, color)
        k:tri(x, y1, a, x, Stairs.bed, b, x, Stairs.bed, a, color)
    end
    face(0.7, Stairs.top, front, Stairs.top, cheek)
    face(front, Stairs.top, last, low + rise, cheek)
end

local function rails(k, side)
    local x, sides = side * Stairs.rail, k.detail == 0 and 8 or 5
    local bay = Stairs.bay * tread
    local z, y = Stairs.handle, Stairs.top
    for i = 0, Stairs.bays + 1 do
        k:tube(x, y - 0.02, z, x, y + Stairs.guard, z, 0.024, 0.024, sides, steel)
        local nz = i == 0 and Stairs.front or z + bay
        local ny = i == 0 and y or y - Stairs.bay * rise
        if i <= Stairs.bays then
            for _, h in ipairs({0.48, Stairs.guard}) do
                k:tube(x, y + h, z, x, ny + h, nz, 0.021, 0.021, sides, steel)
            end
        end
        z, y = nz, ny
    end
end

-- Weed grows on the treads that the waves reach. Landing and treads end just inside the cheek walls.
return function(k)
    local depth = Stairs.front - Stairs.back
    k:box(0, Stairs.top - 0.15, Stairs.front - depth / 2, 2 * half - 0.02, 0.3, depth, concrete)
    local stride = k.detail < 2 and 1 or 4
    for i = stride, Stairs.count, stride do
        local y, z = Stairs.top - i * rise, Stairs.front + (i - stride / 2) * tread
        local wet = y < sea + 0.35
        k:box(0, y - rise * stride / 2, z, 2 * half - 0.02, rise * stride, tread * stride + 0.01, wet and weed or concrete)
        if k.detail == 0 and not wet then k:box(0, y + 0.002, z + tread / 2 - 0.03, 2 * half - 0.3, 0.008, 0.045, nosing) end
    end
    for side = -1, 1, 2 do
        wall(k, side)
        if k.detail < 3 then rails(k, side) end
    end
end
