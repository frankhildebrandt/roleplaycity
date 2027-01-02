local liner, lip = 0x12181b, 0x3d1b2327
-- The wheel arches: the panel above the rim, a raised lip and the well behind it.
local Arch = {}

-- Places on a circle around the hub, this far outside the rim. Both ends drop to the lower edge of the body.
local function rim(body, axle, out, depth, drop)
    local s, hub, list = body.shape, body.hull.hub, {}
    local r, count = s.arch.radius + out, body:steps(24, 8)
    if drop then list[1] = {axle - r, drop, sink = depth} end
    for i = 0, count do
        local a = math.pi*i/count
        list[#list+1] = {axle - r*math.cos(a), hub + r*math.sin(a), sink = depth}
    end
    if drop then list[#list+1] = {axle + r, drop, sink = depth} end
    return list
end

-- The rows above the rim end at the same heights as those of the panels beside it.
local function panel(body, axle)
    local s, rows = body.shape, {}
    for i, p in ipairs(rim(body, axle, 0, 0)) do
        rows[i] = {p, {p[1],s.line[1]}, {p[1],s.line[2]}, {p[1],s.band[1]}}
        if body.near then table.insert(rows[i], 2, {p[1], (p[2]+s.line[1])/2}) end
    end
    local line = body:steps(3, 2)
    body:skin("wall", rows, function(_, k) return k == line and body.accent or body.paint end)
end

local function edge(body, axle)
    local steps = body.near and {{0,0.03}, {0,-0.01}, {0.012,-0.015}, {0.03,-0.014}, {0.041,0}} or {{0,0}, {0.041,-0.008}}
    local loops, rows = {}, {}
    for k, step in ipairs(steps) do loops[k] = rim(body, axle, step[1], step[2], body.shape.low + 0.006) end
    for i = 1, #loops[1] do
        rows[i] = {}
        for k, loop in ipairs(loops) do rows[i][k] = loop[i] end
    end
    body:skin("wall", rows, lip)
end

local function well(body, axle)
    local rows, inner = {}, {}
    for i, p in ipairs(rim(body, axle, 0, body:steps(0.03, 0), body.shape.low)) do
        local from = body.hull:at("wall", p[1], p[2], p.sink)
        inner[i] = {body.shape.arch.inner, from[2], from[3]}
        rows[i] = {from, inner[i]}
    end
    body:grid(rows, liner, true)
    inner[#inner+1] = inner[1]
    body:fill(inner, liner, true)
end

function Arch.build(body, axle)
    panel(body, axle)
    edge(body, axle)
    well(body, axle)
end

return Arch
