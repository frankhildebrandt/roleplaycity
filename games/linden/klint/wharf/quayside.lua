local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Coast = require("games.linden.scenery.coast.frame")
local C = require("games.linden.scenery.traces.palette")
local Quayside = {depth = 9}
local iron, worn, rust = M.iron + 0x2c3638, M.iron + 0x6a6f6b, M.iron + 0x6d4a35
local enamel = M.lacquer + 0x2d4a52
local paint, lime = M.lacquer + 0xb8823f, M.plaster + 0xdcd8ca
local drop = {1, 0.84, 0.95, 0.7, 0.8, 1.06, 0.9, 1.1, 0.76, 0.88}

-- Gulls rest on the crown. Their droppings run down the side that faces the quay.
local function droppings(k, y, radius, seed)
    Paint.spot(k, 0.02, y + 0.004, 0.03, radius * 0.5, radius * 0.38, lime, drop)
    for i = -1, 1 do
        local x, fall = i * 0.05 + seed % 3 * 0.01, 0.05 + (seed + i * 3) % 4 * 0.022
        Paint.face(k, x, y - 0.06 - fall / 2, radius + 0.004, 0.017 + (seed + i) % 2 * 0.012, fall, lime)
    end
end

-- A mooring post with a flared crown. Years of hawsers have polished its waist.
function Quayside.bollard(k, seed)
    local sides = k.detail == 0 and 12 or 6
    k:post(0, 0, 0, 0.25, 0.05, iron, 0.24, sides)
    k:post(0, 0.05, 0, 0.17, 0.3, worn, 0.14, sides)
    k:post(0, 0.35, 0, 0.14, 0.09, iron, 0.22, sides)
    k:post(0, 0.44, 0, 0.22, 0.07, iron, 0.19, sides)
    if k.detail > 0 then return end
    k:post(0, 0.05, 0, 0.2, 0.05, rust, 0.166, sides)
    for i = 0, 3 do
        local a = math.pi / 4 + i * math.pi / 2
        k:post(0.205 * math.cos(a), 0.048, 0.205 * math.sin(a), 0.02, 0.02, rust, 0.02, 6)
    end
    droppings(k, 0.51, 0.2, seed)
end

-- A timber pile reaches from the bed to an iron cap that carries a lantern. The waves keep its lower part dark.
function Quayside.pile(k)
    local sides = k.detail == 0 and 12 or 6
    k:post(0, -Quayside.depth, 0, 0.25, Quayside.depth - 2.2, M.planks + 0x2c3026, 0.25, sides)
    k:post(0, -2.2, 0, 0.25, 2.16, M.planks + 0x6b6357, 0.24, sides)
    k:post(0, -0.12, 0, 0.27, 0.12, iron, 0.27, sides)
end

-- Three turns around the waist. The loose end drops over the edge of the quay.
function Quayside.hawser(k)
    if k.detail > 1 then return k:post(0, 0.1, 0, 0.21, 0.17, C.rope, 0.21, 6) end
    for i = 0, 2 do k:loop(0, 0.13 + i * 0.056, 0, 0.19, 0.19, 0.03, C.rope, false, 10) end
    k:cord(0.03, C.rope, {0.19, 0.13, 0, 0.31, 0.04, -0.2, 0.4, 0.03, -0.44, 0.43, -0.06, -0.62, 0.44, -1.2, -0.63})
end

-- A coin-operated viewer on a cast column. The eyepieces face the town, the lenses face the sea.
function Quayside.viewer(k)
    local sides = k.detail == 0 and 10 or 5
    k:post(0, 0, 0, 0.2, 0.06, iron, 0.18, sides)
    k:post(0, 0.06, 0, 0.085, 1.06, iron, 0.06, sides)
    k:post(0, 1.12, 0, 0.1, 0.07, paint, 0.1, sides)
    k:rod(0, 1.37, -0.2, 0, 1.37, 0.2, 0.2, enamel, sides)
    for s = -1, 1, 2 do k:rod(0, 1.37, s * 0.2, 0, 1.37, s * 0.214, 0.205, paint, sides) end
    for s = -1, 1, 2 do
        k:rod(s * 0.085, 1.4, -0.2, s * 0.085, 1.4, -0.34, 0.066, iron, sides)
        if k.detail == 0 then
            k:rod(s * 0.065, 1.42, 0.2, s * 0.065, 1.42, 0.28, 0.036, iron, 8)
            k:rod(s * 0.19, 1.37, 0, s * 0.235, 1.37, 0, 0.04, iron, 8)
        end
    end
    if k.detail == 0 then k:box(0, 1.29, 0.217, 0.1, 0.07, 0.012, worn) end
end

-- The ring hangs on a board beside the steps into the water.
function Quayside.ring(k)
    k:post(0, 0, 0, 0.045, 1.72, iron, 0.045, k.detail == 0 and 8 or 4)
    k:bevel(0, 1.3, 0.05, 0.96, 0.96, 0.05, M.planks + 0xd8d0bc, 0.02)
    if k.detail > 1 then return end
    k.cream, k.red = C.cream, C.red
    Coast.lifeRing(k, 0, 1.3, 0.15)
end

return Quayside
