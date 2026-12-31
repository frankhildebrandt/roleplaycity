local Materials = require("games.linden.scenery.materials")
local Edges = {}
local height, depth, bevel = 0.034, 0.052, 0.006
local section = {{-height, 0}, {-bevel, 0}, {0, bevel}, {0, depth}, {-height, depth}}
local faded = Materials.planks + 0xc8ac88
local bare = Materials.iron + 0x879392

-- The grain pales in short runs along the exposed edges of the boards.
function Edges.grain(k, x, y, z, w, i)
    for side = -1, 1, 2 do
        local length = (i*5 + side*math.floor(i/3))%11 * 0.074
        if length > 0.2 then
            local u = x + side*(w - length)/2
            local reach = 0.017 + (i*3 + side)%5 * 0.005
            k:tri(u - length/2, y, z, u + side*length*0.37, y, z + reach, u + length/2, y, z, faded)
        end
    end
end

-- Boots wear through the yellow paint across the bevel, well clear of the rails.
local function scuffs(k, x, y, z, i)
    local lip, fold = y - bevel, z + bevel
    for side = -1, 1, 2 do
        local n = (i*3 + side*math.floor(i/4))%7
        if n > 1 then
            local u = x + side*(0.13 + n*0.06)
            local half = 0.05 + (i + side*2)%5 * 0.018
            local a, b = u - half, u + half
            k:tri(a, y, fold, u - 0.021, y, fold + n*0.005, b, y, fold, bare)
            k:tri(a, lip, z, a, y, fold, b, y, fold, bare)
            k:tri(a, lip, z, b, y, fold, b, lip, z, bare)
            k:tri(a, lip, z, b, lip, z, u + side*0.019, lip - 0.017, z, bare)
        end
    end
end

-- Cut only the leading corner. The three exposed faces fan out to the bottom rear corner on each end.
local function profile(k, x, top, front, w, color)
    local left, right = x - w/2, x + w/2
    local low, back = top - height, front + depth
    local y1, z1 = low, back
    for i, point in ipairs(section) do
        local y2, z2 = top + point[1], front + point[2]
        k:tri(left, y1, z1, left, y2, z2, right, y2, z2, color)
        k:tri(left, y1, z1, right, y2, z2, right, y1, z1, color)
        if i > 1 and i < #section then
            k:tri(left, low, back, left, y2, z2, left, y1, z1, color)
            k:tri(right, low, back, right, y1, z1, right, y2, z2, color)
        end
        y1, z1 = y2, z2
    end
end

function Edges.nosing(k, p, x, y, z, w, i)
    local color = p.timber and p.cap or p.mark
    if k.detail > 0 then return k:box(x, y, z, w, height, depth, color) end
    local top, front = y + height/2, z - depth/2
    profile(k, x, top, front, w, p.timber and color or Materials.iron + color)
    if p.timber then Edges.grain(k, x, top + 0.002, front + bevel + 0.002, w, i)
    else scuffs(k, x, top + 0.002, front - 0.002, i) end
end

return Edges
