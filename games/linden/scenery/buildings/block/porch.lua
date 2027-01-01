local Materials = require("games.linden.scenery.materials")
local Openings = require("games.linden.scenery.buildings.block.openings")
local Porch = {}
local concrete, step = Materials.concrete + 0xb9b0a0, Materials.concrete + 0x989083
local steel, tin = Materials.iron + 0x5a6668, 0xb9beb8
local lamp = 0x18ffdca4
local top = Openings.step

-- The slab ends inside the footprint of the house. It keeps its outline at every distance.
local function canopy(k, p, x, y, width, reach)
    local z = p.d / 2
    k:box(x, y, z + 0.04 + reach / 2, width, 0.13, reach - 0.08, concrete)
    k:box(x, y - 0.1, z + 0.5, 0.36, 0.07, 0.36, lamp)
    if k.detail > 1 then return end
    k:box(x, y + 0.085, z + reach / 2 + 0.03, width + 0.08, 0.04, reach, steel)
end

local function doorstep(k, p, x, width, reach)
    if k.detail > 1 then return end
    k:box(x, 0, p.d / 2 + reach / 2, width, 2 * top, reach, step)
end

-- Steel boxes in three columns, one for each flat. A few letters stick out.
local function letterboxes(k, x, z)
    k:box(x, 1.28, z, 0.84, 0.92, 0.07, tin)
    if k.detail > 0 then return end
    for row = 0, 4 do
        for column = -1, 1 do
            local u, y = x + column * 0.27, 0.92 + row * 0.175
            k:panel(u, y, z + 0.04, 0.25, 0.157, 0x8d9692)
            k:panel(u, y + 0.045, z + 0.044, 0.17, 0.02, 0x23292a)
            if (k.b.seed + row * 3 + column) % 7 == 0 then k:box(u, y + 0.05, z + 0.06, 0.13, 0.012, 0.07, 0xf1ead8) end
        end
    end
end

-- The brass plate with a button for every flat and the small light of the intercom.
local function bells(k, x, z)
    if k.detail > 0 then return end
    k:box(x, 1.47, z, 0.17, 0.4, 0.03, 0xa98a52)
    k:panel(x, 1.61, z + 0.018, 0.11, 0.06, 0x2c3130)
    for row = 0, 4 do
        for s = -1, 1, 2 do k:box(x + s * 0.035, 1.31 + row * 0.048, z + 0.018, 0.045, 0.026, 0.014, 0xf0e6ce) end
    end
end

-- Two panes one above the other stay below the height of a furnished window.
local function leaf(k, p, x, z, width, height)
    k:box(x, top + height / 2, z, width, height, 0.06, p.door)
    local w = width - 0.26
    for i = 0, 1 do k:panel(x, 0.98 + i * 0.8, z + 0.034, w, 0.7, p.glow) end
    if k.detail > 0 then return end
    k:box(x - width / 2 + 0.085, 1.28, z + 0.09, 0.035, 0.62, 0.035, tin)
    for s = -1, 1, 2 do k:box(x - width / 2 + 0.085, 1.28 + s * 0.26, z + 0.05, 0.03, 0.03, 0.06, tin) end
    k:panel(x, 0.29, z + 0.034, width - 0.1, 0.24, 0x8d9692)
end

-- Tiles around a wide opening: letterboxes on the left, the door on the right, a light above both.
function Porch.front(k, p)
    local z, door = p.d / 2 + 0.03, Openings.door
    canopy(k, p, 0, 3.02, 3.3, 1.04)
    if k.detail > 1 then return end
    doorstep(k, p, 0, 2.94, 1.07)
    k:box(0, (top + 2.95) / 2, z, 2.46, 2.95 - top, 0.1, p.tile)
    k:box(0, top + door.h / 2, z + 0.02, door.w, door.h, 0.1, 0x2b3331)
    leaf(k, p, 0.5, z + 0.075, 1.04, 2.12)
    k:box(-0.53, top + 1.06, z + 0.07, 0.98, 2.12, 0.05, p.door)
    k:panel(0, 2.46, z + 0.075, door.w - 0.1, 0.34, p.glow)
    letterboxes(k, -0.53, z + 0.12)
    bells(k, 1.14, z + 0.06)
    if p.posts then
        for s = -1, 1, 2 do k:tube(s * 1.5, 0, z + 0.9, s * 1.5, 2.97, z + 0.9, 0.035, 0.035, k.detail == 0 and 8 or 4, steel) end
    elseif k.detail == 0 then
        for s = -1, 1, 2 do k:tube(s * 1.4, 3.5, z, s * 1.4, 3.06, z + 0.88, 0.014, 0.014, 5, steel) end
    end
end

-- A plain door with a small roof leads to the courtyard.
function Porch.rear(k, p)
    local x, z, door = -p.column, p.d / 2 + 0.03, Openings.back
    canopy(k, p, x, 2.72, 1.9, 0.86)
    if k.detail > 1 then return end
    doorstep(k, p, x, 1.5, 0.94)
    k:box(x, top + door.h / 2 + 0.05, z, door.w + 0.24, door.h + 0.1, 0.12, k.trim)
    leaf(k, p, x, z + 0.045, door.w, door.h - 0.08)
end

return Porch
