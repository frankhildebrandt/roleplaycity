local floor, edge, housing, wall, ceiling, duct, light = 0x596467, 0xf2b01e, 0x3a474c, 0xa9b1ae, 0xc9cecb, 0x9da7a5, 0x01c9c5b2
-- The cabin of the bus: a low floor up to the rear axle, steps to the raised part behind it, and a ceiling with two rows of lamps.
local Saloon = {}

local function ground(body)
    local g, axle = body.g, body.spec.axle
    g:box(0,0.335,-0.9, 0.95,0.13,6.1,floor)
    g:box(0,0.335,-3.31, 2.06,0.129,1.26,floor)
    g:box(0,0.335,-4.03, 1.7,0.129,0.18,floor)
    g:box(0,0.335,0, 2.06,0.129,3.33,floor)
    g:box(0,0.645,3.34, 2.16,0.6,1.27,floor)
    for side = -1, 1, 2 do
        for sign = -1, 1, 2 do
            local z = sign*axle
            g:box(side*0.785,0.93,z, 0.63,0.036,1.02,housing)
            g:box(side*0.487,0.64,z, 0.03,0.6,1.02,housing)
            for a = -1, 1, 2 do g:box(side*0.785,0.64,z+a*0.498, 0.63,0.6,0.024,housing) end
        end
    end
    for i = 1, 2 do
        local z, y = 2.027+i*0.264, 0.397+i*0.18
        g:box(0,y-0.09,z, 0.94,0.18,0.271,floor)
        if body.near then g:box(0,y+0.002,z-0.121, 0.93,0.01,0.03,edge) end
    end
    for _, p in ipairs(body.shape.portals) do g:box(1.085,0.368,(p[1]+p[2])/2, 0.13,0.06,p[2]-p[1],housing) end
    if not body.near then return end
    g:box(0,0.948,2.705, 0.93,0.012,0.03,edge)
    for _, p in ipairs(body.shape.portals) do g:box(1.0,0.403,(p[1]+p[2])/2, 0.05,0.008,p[2]-p[1],edge) end
end

-- Ceiling, lamps and the ducts above the windows, drawn for one half.
local function overhead(body)
    local first, last = -3.72, 3.82
    local line = {{1.07,2.415}, {1.0,2.43}, {0.94,2.53}, {0.72,2.6}, {0.56,2.615}, {0,2.63}}
    local colors, rows = {duct, duct, ceiling, light, ceiling}, {}
    for i, z in ipairs({first, -2.76, last}) do
        rows[i] = {}
        for k, p in ipairs(line) do rows[i][k] = {p[1], p[2], z} end
    end
    body:grid(rows, function(_, k) return colors[k] end, true)
    for i, z in ipairs({first, last}) do
        local loop = {{1.07,2.3,z}}
        for k, p in ipairs(line) do loop[k+1] = {p[1],p[2],z} end
        loop[#loop+1] = {0,2.3,z}
        for k = 2, #loop-1 do
            if i == 1 then body:triangle(loop[1], loop[k+1], loop[k], ceiling) else body:triangle(loop[1], loop[k], loop[k+1], ceiling) end
        end
    end
    if not body.near then return end
    for z = -3.2, 3.4, 1.1 do
        body:quad({0.735,2.592,z-0.01}, {0.735,2.592,z+0.01}, {0.545,2.612,z+0.01}, {0.545,2.612,z-0.01}, duct)
    end
end

-- The lining behind the lamps and below the windscreen, and behind the last row.
local function ends(body)
    local hull = body.hull
    local function field(sign, from, to, low, high, color, depth)
        local rows, count = {}, body:steps(6, 2)
        for i = 0, count do
            local u = hull:across(sign, from + (to-from)*i/count)
            rows[i+1] = {hull:at("wall", u, low, depth), hull:at("wall", u, high, depth)}
        end
        body:grid(rows, color, sign < 0)
    end
    local reach = hull.flat + hull.bend
    field(-1, 0, reach, 0.38, body.shape.windscreen.from, housing, 0.06)
    field(1, 0, reach, 0.9, body.shape.rearlight.from, wall, 0.06)
    field(-1, 0, body.shape.windscreen.x, 2.1, 2.44, 0x14191c, 0.06)
    field(1, 0.44, 0.94, 2.06, 2.36, 0x14191c, 0.06)
end

function Saloon.build(body)
    ground(body)
    overhead(body)
    ends(body)
end

return Saloon
