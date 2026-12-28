local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.island.streets.plan")
local Refuges = require("games.linden.island.streets.refuges")
local Surface = require("games.linden.island.streets.surface")
local Sections = require("games.linden.island.streets.sections")
local Iron = require("games.linden.scenery.streets.iron")
local Materials = require("games.linden.scenery.materials")
local markings = Buckets.new(48)
local chalk, tactile, paint = Materials.chalk + 0xe7e2ce, Materials.flags + 0xeee2be, 0.009

local function mark(draw, r, t, sign)
    local x, z = Plan.point(r, t, 0)
    markings:add({draw = draw, run = r, t = t, sign = sign}, x + 24, z + 24, x + 24, z + 24)
end

-- Keep thin paint on the same triangles as the wheels, including the downhill Seestraße.
local function band(m, r, a, b, lo, hi, h, color)
    if r.slope then
        for t = math.floor(a/2)*2 + 2, b - 0.0001, 2 do
            m:strip(r, a, t, lo, hi, h, color)
            a = t
        end
    end
    m:strip(r, a, b, lo, hi, h, color)
end

local function zebra(m, r, t, left, right, h)
    local count = math.floor((right - left) / 0.93)
    local spacing = (right - left - 0.46) / count
    for i = 1, count do
        local v = left + 0.23 + (i - 0.5) * spacing
        band(m, r, t - 1.6, t + 1.6, v - 0.24, v + 0.24, h, chalk)
    end
end

local function ribs(m, r, t, edge, side)
    local endDepth = r.quay and math.abs(t) < 72 and side < 0 and 0.44 or 0.91
    local lo, hi = edge + side * 0.24, edge + side * endDepth
    if lo > hi then lo, hi = hi, lo end
    band(m, r, t - 1.5, t + 1.5, lo, hi, Sections.low + 0.006, tactile)
    if m.detail == 0 then
        for i = -10, 10 do
            local u = t + i * 0.14
            m:strip(r, u - 0.015, u + 0.015, lo, hi, Sections.low + 0.009, 0xb9ae95)
        end
    end
end

local function crossing(m, r, t)
    local left, right = -r.radius, r.radius
    if r.quay and math.abs(t) < 72 then left = -3.1 end
    if r.refuge == t then
        right = right + Refuges.flare(0)
        local a, b = Refuges.offset - Refuges.half, Refuges.offset + Refuges.half
        zebra(m, r, t, left, a, paint)
        zebra(m, r, t, b, right, paint)
        m:strip(r, t - Refuges.gap, t + Refuges.gap, a, b, paint, Materials.pavers + 0xbb896f)
    else
        local h = r.setts and t > r.setts[1] and t < r.setts[2] and Surface.setts or 0
        zebra(m, r, t, left, right, h + paint)
    end
    if m.detail < 2 then
        ribs(m, r, t, left, -1)
        ribs(m, r, t, right, 1)
    end
end

-- Fan the centre marking into a hatched wedge before each raised head.
local function taper(m, r, t, sign)
    local function line(a, b, x, u)
        m:strip(r, t + sign*a, t + sign*b, x - 0.065, x + 0.065, paint, chalk, u-x)
    end
    local mid, w = Refuges.offset, Refuges.half + 0.19
    for side = -1, 1, 2 do
        local edge = mid + w * side
        line(Refuges.gap, 6.35, edge, edge)
        line(6.35, 18, edge, 0.065 * side)
    end
    local function inside(side, distance)
        local x = (mid + (w - 0.065) * side) * (18 - distance) / (18 - 6.35)
        return m:at(r, t + sign*distance, x, paint)
    end
    for i = 0, 5 do
        local a = 6.78 + i * 1.65
        local b = a + (18 - a) * 0.106
        if sign < 0 then a, b = b, a end
        local p, q = inside(-1, a), inside(-1, a + 0.38)
        local u, v = inside(1, b), inside(1, b + 0.38)
        if sign == 1 then m:face(p, q, v, u, chalk) else m:face(u, v, q, p, chalk) end
    end
end

local function dash(m, r, t)
    band(m, r, t - 1.42, t + 1.42, -0.065, 0.065, paint, chalk)
end

local function yieldLine(m, r, t, sign)
    for i = 0, 3 do
        local v = -sign * (0.54 + 0.74*i)
        m:strip(r, t - 0.14, t + 0.14, v - 0.24, v + 0.24, paint, chalk)
    end
end

local function clear(r, t)
    if r.refuge and math.abs(r.refuge - t) < 21 then return false end
    for _, crossing in ipairs(r.cross) do
        if math.abs(crossing - t) < 4.5 then return false end
    end
    for _, q in ipairs(Plan.roads) do
        if q.horizontal ~= r.horizontal and r.axis >= q.a and r.axis <= q.b
            and math.abs(q.axis - t) < q.radius + 2.7 then return false end
    end
    return true
end

for _, r in ipairs(Plan.roads) do
    if r.cover then mark(Iron.cover, r, r.cover[1], r.cover[2]) end
    for _, t in ipairs(r.cross) do mark(crossing, r, t) end
    if r.refuge then
        mark(crossing, r, r.refuge)
        for sign = -1, 1, 2 do mark(taper, r, r.refuge, sign) end
    end
    if r.marked then
        for t = r.a + 4, r.b - 2, 8 do
            if clear(r, t) then mark(dash, r, t) end
        end
    elseif r.horizontal then
        for _, q in ipairs(Plan.roads) do
            if q.marked and q.axis > r.a and q.axis < r.b and r.axis >= q.a and r.axis <= q.b then
                for sign = -1, 1, 2 do mark(yieldLine, r, q.axis + sign * (q.radius + 1.3), sign) end
            end
        end
    end
end

return function(m)
    local rows = markings:at(m.x, m.z)
    if rows then
        for _, item in ipairs(rows) do item.draw(m, item.run, item.t, item.sign) end
    end
end
