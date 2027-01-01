-- A white bandage around the left forearm. It lies on whatever the arm wears, from bare skin to a thick coat.
local Bandage = {}
local joints = {"lowerarm_l", "hand_l"}
local start, stop, rows, sides = 0.24, 0.80, 22, 24
local turns, gap, fold = 7, 0.003, 0.0016 -- turns of the gauze, metres above the cloth and height of one overlap
local solid = {[1] = true, [4] = true, [14] = true, [15] = true, [16] = true, [17] = true, [18] = true} -- skin and cloth
local white, crease = 0xf4f0e6, 0xd3cdbf
local tau = 2 * math.pi

local function worn(parts)
    local meshes = {}
    for _, part in ipairs(parts) do
        if solid[part.kind] then meshes[#meshes + 1] = part.mesh end
    end
    return meshes
end

local function cell(row, side)
    return math.max(0, math.min(rows - 1, row)) * sides + side % sides + 1
end

-- Gauze spans hollows instead of following them, so take the widest place nearby and then even it out.
local function tighten(raw)
    local wide, even = {}, {}
    for row = 0, rows - 1 do
        for side = 0, sides - 1 do
            local most = 0
            for i = -1, 1 do
                for j = -1, 1 do most = math.max(most, raw[cell(row + i, side + j)]) end
            end
            wide[cell(row, side)] = most
        end
    end
    for row = 0, rows - 1 do
        for side = 0, sides - 1 do
            local sum = 0
            for i = -1, 1 do
                for j = -1, 1 do sum = sum + wide[cell(row + i, side + j)] end
            end
            even[cell(row, side)] = sum / 9
        end
    end
    return even
end

local function frame(pose)
    local x, y, z = pose:pivot(joints[1])
    local a, b, c = pose:pivot(joints[2])
    a, b, c = a - x, b - y, c - z
    local flat = math.sqrt(a*a + b*b)
    local length = math.sqrt(flat*flat + c*c)
    local u, v = b / flat, -a / flat
    -- The same turn as in the native measure: the line crossed with Z, then the line crossed with that.
    local p, q, r = a / length, b / length, c / length
    local up = {-r*v, r*u, p*v - q*u}
    return function(along, angle, radius)
        local cosine, sine = math.cos(angle) * radius, math.sin(angle) * radius
        return x + a*along + u*cosine + up[1]*sine, y + b*along + v*cosine + up[2]*sine, z + c*along + up[3]*sine
    end
end

-- Return nothing if the arm is missing, as on a mascot.
function Bandage.wrap(pose, parts)
    local raw = girth(pose, worn(parts), joints[1], joints[2], start, stop, rows, sides)
    local even = tighten(raw)
    for _, radius in ipairs(even) do
        if radius < 0.015 then return end
    end
    local place, geometry, last = frame(pose), Geometry.new(), nil
    local steps = 4 * turns
    for i = -2, steps + 2 do
        local points = {}
        for side = 0, sides do
            local angle = tau * side / sides
            -- Each turn climbs by its own width and ends on top of the one before.
            local way = (i + 4 * (side / sides) - 2) / steps
            local t = math.max(0, math.min(1, way))
            local row = t * (rows - 1)
            local low = math.floor(row)
            local radius = even[cell(low, side)] + (even[cell(low + 1, side)] - even[cell(low, side)]) * (row - low)
            radius = radius + (way == t and gap + fold * (1 - (i % 4) / 3) or 0)
            points[side] = {place(start + t * (stop - start), angle, radius)}
        end
        if last then
            local color = i % 4 == 0 and crease or white
            for side = 0, sides - 1 do
                local a, b, c, d = last[side], last[side + 1], points[side + 1], points[side]
                geometry:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
                geometry:triangle(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], color)
            end
        end
        last = points
    end
    geometry:smooth(50)
    geometry:upload()
    return geometry
end

function Bandage.draw(renderer, pose, bandage)
    renderer:attach(bandage, pose, joints[1], 0, 0, 0, 0, 0, 0)
end

return Bandage
