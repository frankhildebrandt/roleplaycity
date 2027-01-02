local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.island.streets.plan")
local Sections = require("games.linden.island.streets.sections")
local Gutters = require("games.linden.island.streets.gutters")
local abs = math.abs
local surfaces = Buckets.new(6)
local Surface = {tiles = Buckets.new(48), gutter = 0.24, channel = 0.007, setts = 0.014, facets = 10}

-- Project onto the same chords used by the corner mesh, including the bevel.
local normals = {}
local angle = math.pi * 0.5 / Surface.facets
for i = 1, Surface.facets do
    local mid = (i - 0.5) * angle
    normals[i] = {math.cos(mid) / math.cos(angle/2), math.sin(mid) / math.cos(angle/2)}
end

-- An edge may cross a tile boundary. Draw it once, query it from either side.
function Surface.own(item, x, z)
    Surface.tiles:add(item, x + 24, z + 24, x + 24, z + 24)
end

local curbs = {}
local function add(p)
    local x1, z1, x2, z2
    if p.kind == "corner" then
        local reach = p.side == 1 and p.radius + Sections.width or p.radius + Surface.gutter
        x1, z1, x2, z2 = p.x, p.z, p.x + reach * p.sx, p.z + reach * p.sz
    elseif p.kind == "walk" then
        local inner = math.min(p.edge, p.endEdge) - Surface.gutter
        local outer = math.max(p.edge, p.endEdge) + p.width
        x1, z1 = Plan.point(p.run, p.a, inner * p.side)
        x2, z2 = Plan.point(p.run, p.b, outer * p.side)
    else
        x1, z1 = Plan.point(p.run, p.a, -p.radius)
        x2, z2 = Plan.point(p.run, p.b, p.radius)
    end
    if p.kind ~= "setts" then curbs[#curbs + 1] = p end
    surfaces:add(p, math.min(x1, x2), math.min(z1, z2), math.max(x1, x2), math.max(z1, z2))
    Surface.own(p, (x1 + x2) / 2, (z1 + z2) / 2)
end

for _, r in ipairs(Plan.roads) do
    Sections.build(r, add)
    if r.setts then
        local start = r.setts[1]
        local function course(t)
            add({kind = "setts", run = r, a = start, b = t, radius = r.radius - Surface.gutter})
            start = t
        end
        Sections.seams(start, r.setts[2], course)
        course(r.setts[2])
    end
end

Gutters.build(curbs, Surface.facets)

-- Leave a level bed for the cast-iron tree grilles, including their outer rim.
function Surface.apron(width)
    return math.min(0.46, width * 0.45)
end

-- Keep the doorstep side flush with the existing forecourt. The road side has a chamfer.
function Surface.top(h, depth, width)
    if depth < 0.032 then return h * (0.82 + depth * 0.18 / 0.032) end
    local back = Surface.apron(width)
    if depth > width - back then return 0.009 + (h - 0.009) * ((width - depth) / back) end
    return h
end

local function height(p, x, z)
    if p.kind == "corner" then
        local dx, dz = x - p.x, z - p.z
        if dx * p.sx < 0 or dz * p.sz < 0 then return end
        local normal = normals[math.min(#normals, math.floor(math.atan2(abs(dz), abs(dx)) / angle) + 1)]
        local depth = p.side * (abs(dx)*normal[1] + abs(dz)*normal[2] - p.radius)
        if depth < 0 and depth >= -Surface.gutter then return Surface.channel end
        if depth >= 0 and depth <= Sections.width then return Surface.top(Sections.full, depth, Sections.width) end
        return
    end
    local r = p.run
    local t, v = x, z
    if not r.horizontal then t, v = z, x end
    if t < p.a or t > p.b then return end
    v = v - r.axis
    if p.kind == "setts" then
        if abs(v) <= p.radius then return Surface.setts end
        return
    end
    local f = (t - p.a) / (p.b - p.a)
    local depth = v * p.side - p.edge - (p.endEdge - p.edge) * f
    if depth < 0 and depth >= -Surface.gutter then return Surface.channel end
    if depth >= 0 and depth <= p.width then
        if p.h == p.endH then return Surface.top(p.h, depth, p.width) end
        local a, b = p.h, p.endH
        if r.horizontal == (p.side < 0) then a, b, f = b, a, 1 - f end
        local h = a + (b - a) * f
        local back = Surface.apron(p.width)
        -- The rear ramp is two triangles meeting along the mesh diagonal.
        if depth > p.width - back then
            local u = 1 - (p.width - depth) / back
            return h - u * (b - 0.009) + math.max(0, u - f) * (b - a)
        end
        return Surface.top(h, depth, p.width)
    end
end

function Surface.lift(x, z)
    local list = surfaces:at(x, z)
    if list then
        for i = 1, #list do
            local y = height(list[i], x, z)
            if y then return y end
        end
    end
    return 0
end

return Surface
