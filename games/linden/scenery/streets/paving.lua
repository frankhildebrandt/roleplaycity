local Materials = require("games.linden.scenery.materials")
local Surface = require("games.linden.island.streets.surface")
local Sections = require("games.linden.island.streets.sections")
local Plan = require("games.linden.island.streets.plan")
local Paving = {}
local stone, brick = Materials.concrete, Materials.brick
local granite, bevel, face = stone + 0xd5c9b4, stone + 0xe7ddc9, stone + 0xa69e90
local channel, joint, sleeper = brick + 0x75614f, 0x665e58, brick + 0x8e5c4a
local clay, flags, grey = brick + 0x996c58, stone + 0xc3b7a3, brick + 0x897460

local function paving(p)
    local r = p.run
    if p.h == Sections.low and p.endH == Sections.low then
        local station = (p.a + p.b) / 2
        for _, entry in ipairs(r.drives or {}) do
            if entry[1] == p.side and math.abs(station - entry[2]) <= entry[3] then return stone + 0xaaa18f end
        end
    end
    if r.quay or r.road.name == "Fischerweg" or r.road.name == "Marktgasse" then return clay end
    if r.road.name == "Kaiweg" or r.road.name == "Seestraße" then return flags end
    if r.road.name == "Altstadt" and (r.axis == -42 or r.axis == -110) then return clay end
    return r.marked and flags or grey
end

-- Cross section from the gutter across the nose and the bevel to the sloping property edge.
local function row(m, x, z, nx, nz, h, width)
    local function point(d, lift)
        return m:point(x + d*nx, z + d*nz, lift)
    end
    local back = width - math.min(0.7, width * 0.45)
    return {
        point(-Surface.gutter, Surface.channel), point(0, Surface.channel), point(0, Surface.top(h, 0, width)),
        point(0.032, h), point(0.20, h), point(math.min(0.34, back - 0.02), h), point(back, h), point(width, 0.009),
    }
end

local function connect(m, a, b, fill)
    local dx, dz = a[2][1] - a[1][1], a[2][3] - a[1][3]
    if dz * (b[1][1] - a[1][1]) < dx * (b[1][3] - a[1][3]) then a, b = b, a end
    m:face(a[1], a[2], b[2], b[1], channel)
    m:face(a[2], a[3], b[3], b[2], face)
    if m.detail == 2 then
        m:face(a[3], a[4], b[4], b[3], granite)
        m:face(a[4], a[5], b[5], b[4], granite)
        m:face(a[5], a[7], b[7], b[5], fill)
    else
        m:face(a[3], a[4], b[4], b[3], bevel)
        m:face(a[4], a[5], b[5], b[4], granite)
        m:face(a[5], a[6], b[6], b[5], sleeper)
        m:face(a[6], a[7], b[7], b[6], fill)
    end
    m:face(a[7], a[8], b[8], b[7], fill)
end

local function joints(m, p)
    local side, r = p.side, p.run
    local function mark(a, b, lo, hi, lift, color)
        if side < 0 then lo, hi = -hi, -lo end
        m:strip(r, a, b, side * p.edge + lo, side * p.edge + hi, lift, color)
    end
    for t = math.ceil(p.a / 1.2) * 1.2, p.b - 0.025, 1.2 do
        mark(t, t + 0.015, 0.027, 0.20, p.h + 0.003, joint)
    end
    if p.h < Sections.full then return end
    for t = math.ceil((p.a + 0.32) / 18) * 18, p.b - 0.32, 18 do
        mark(t - 0.29, t + 0.29, -0.216, -0.01, 0.012, 0x3e4444)
        for i = -3, 3 do
            local u = t + i * 0.073
            mark(u - 0.016, u + 0.016, -0.188, -0.038, 0.016, 0x1c2525)
        end
    end
end

function Paving.walk(m, p)
    local r, side = p.run, p.side
    local nx, nz = r.horizontal and 0 or side, r.horizontal and side or 0
    local x, z = Plan.point(r, p.a, side * p.edge)
    local u, v = Plan.point(r, p.b, side * p.endEdge)
    connect(m, row(m, x, z, nx, nz, p.h, p.width), row(m, u, v, nx, nz, p.endH, p.width), paving(p))
    if m.detail == 0 and p.h == p.endH and p.edge == p.endEdge then joints(m, p) end
end

function Paving.corner(m, p)
    local previous
    local count = Surface.facets
    local center = p.side == -1 and m:point(p.x, p.z, 0.009)
    for i = 0, count do
        local angle = math.pi * 0.5 * i / count
        local c, s = p.sx * math.cos(angle), p.sz * math.sin(angle)
        local edge = row(m, p.x + c*p.radius, p.z + s*p.radius, c*p.side, s*p.side, Sections.full, Sections.width)
        if center then edge[8] = center end
        if previous then connect(m, previous, edge, grey) end
        previous = edge
    end
end

function Paving.setts(m, p)
    local r, radius = p.run, p.radius
    local a, b = p.a, p.b
    if a == r.setts[1] then
        m:strip(r, a, a + 0.32, -radius, radius, Surface.setts, grey)
        a = a + 0.32
    end
    if b == r.setts[2] then
        m:strip(r, b - 0.32, b, -radius, radius, Surface.setts, grey)
        b = b - 0.32
    end
    m:strip(r, a, b, -radius, radius, Surface.setts, brick + 0x685346)
end

return Paving
