local shapes = require("games.linden.vehicles.doors.shapes")
local Mesh = {}
local lining, edge, handle = 0x2a3338, 0x3c474c, 0xaab2b0

-- A card closes the panel towards the cabin, with an armrest and a handle on it.
local function card(g, door)
    local cut, side = door.cuts[1], door.side
    local x, corners = side * (cut.low + 0.002), {}
    for i, corner in ipairs(cut) do
        corners[side < 0 and i or #cut + 1 - i] = {x, math.min(corner[2], cut.top or 0.98 * cut[2][2]), corner[1]}
    end
    for i = 3, #corners do
        local a, b, c = corners[1], corners[i-1], corners[i]
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], lining)
    end
    if door.way == "leaf" then return end
    local length, middle = door.rear - door.front, (door.rear + door.front) / 2
    local belt, bottom = cut.top or cut[2][2], cut[1][2]
    local y = bottom + 0.62 * (belt - bottom)
    g:box(x, y, middle + 0.06 * length, 0.05, 0.05, 0.55 * length, edge)
    g:box(x, y + 0.11, door.front + 0.3 * length, 0.026, 0.024, 0.11, handle)
end

-- Take all doors out of a finished body. "parts" receives one geometry per door.
function Mesh.split(g, spec, parts, bare)
    for i, door in ipairs(shapes[spec]) do
        local part = Geometry.new()
        for _, cut in ipairs(door.cuts) do
            local corners = {}
            for _, corner in ipairs(cut) do
                for _, value in ipairs(corner) do corners[#corners+1] = value end
            end
            g:cut(part, door.side, cut.low, cut.high, corners)
        end
        if not bare then card(part, door) end
        parts[i] = part
    end
end

return Mesh
