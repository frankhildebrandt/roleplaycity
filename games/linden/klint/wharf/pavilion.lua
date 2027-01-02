local M = require("games.linden.scenery.materials")
local Pavilion = {post = {x = 3.55, z = 1.62}, height = 2.72}
local iron, paint, roof = M.iron + 0x36454a, M.iron + 0xc28539, M.iron + 0x42635a
local seam, boards = M.iron + 0x38564e, M.planks + 0xc9bda3
local glass = 0x18ffdca6
local top, eaveX, eaveZ, ridge, crest = Pavilion.height, 4.15, 2.28, 2.0, 3.72

-- Two long slopes meet on the ridge, a hip closes each end.
local function slopes(k)
    local y = top + 0.12
    for turn = 0, 180, 180 do
        local f = k:at(0, 0, 0, turn)
        f:tri(-eaveX, y, eaveZ, eaveX, y, eaveZ, ridge, crest, 0, roof)
        f:tri(-eaveX, y, eaveZ, ridge, crest, 0, -ridge, crest, 0, roof)
        f:tri(eaveX, y, eaveZ, eaveX, y, -eaveZ, ridge, crest, 0, roof)
        if k.detail == 0 then
            for i = -4, 4 do
                f:rod(i * 0.44, crest + 0.012, 0.02, i * 0.44, y + 0.012, eaveZ, 0.016, seam, 3)
            end
        end
    end
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:rod(s * eaveX, y + 0.02, t * eaveZ, s * ridge, crest + 0.02, 0, 0.04, seam, 5) end
        k:ball(s * ridge, crest + 0.12, 0, 0.1, paint)
    end
    k:rod(-ridge, crest + 0.02, 0, ridge, crest + 0.02, 0, 0.055, seam, 6)
end

-- Curved brackets spread from the head of a post along both beams.
local function column(k, x, z)
    local sides = k.detail == 0 and 10 or 4
    k:post(x, 0, z, 0.13, 0.36, iron, 0.1, sides)
    k:post(x, 0.36, z, 0.062, top - 0.36, iron, 0.052, sides)
    if k.detail > 1 then return end
    k:post(x, 2.02, z, 0.085, 0.06, paint, 0.085, sides)
    local into = z > 0 and -1 or 1
    k:cord(0.024, iron, {x, 2.1, z, x, 2.34, z + into * 0.1, x, 2.56, z + into * 0.32, x, top - 0.02, z + into * 0.62})
    for s = -1, 1, 2 do
        if math.abs(x + s * 0.5) < Pavilion.post.x then
            k:cord(0.024, iron, {x, 2.1, z, x + s * 0.1, 2.34, z, x + s * 0.32, 2.56, z, x + s * 0.62, top - 0.02, z})
        end
    end
end

local function lamp(k, x)
    k:rod(x, top, 0, x, top - 0.16, 0, 0.018, iron, 5)
    k:post(x, top - 0.22, 0, 0.2, 0.08, iron, 0.07, 8)
    k:ball(x, top - 0.27, 0, 0.11, glass)
end

-- An open shelter for the ferry passengers. Light boards line the ceiling.
function Pavilion.draw(k)
    local px, pz = Pavilion.post.x, Pavilion.post.z
    slopes(k)
    k:box(0, top + 0.06, 0, 2 * eaveX, 0.12, 2 * eaveZ, boards)
    for s = -1, 1, 2 do
        k:box(0, top + 0.05, s * (eaveZ + 0.03), 2 * eaveX + 0.12, 0.16, 0.07, iron)
        k:box(s * (eaveX + 0.03), top + 0.05, 0, 0.07, 0.16, 2 * eaveZ, iron)
    end
    if k.detail == 3 then return end
    for s = -1, 1, 2 do
        k:box(0, top - 0.05, s * pz, 2 * px + 0.1, 0.12, 0.09, iron)
        for i = -1, 1 do column(k, i * px, s * pz) end
    end
    if k.detail > 1 then return end
    for s = -1, 1, 2 do lamp(k, s * 1.75) end
    if k.detail > 0 then return end
    for i = -10, 10 do k:box(i * 0.39, top - 0.004, 0, 0.012, 0.01, 2 * eaveZ - 0.1, M.planks + 0x8d8470) end
end

return Pavilion
