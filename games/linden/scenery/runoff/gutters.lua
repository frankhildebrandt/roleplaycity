local Gutters = require("games.linden.island.streets.gutters")
local Plan = require("games.linden.island.streets.plan")
local Surface = require("games.linden.island.streets.surface")
local Terrain = require("games.linden.island.terrain")
-- Water in the gutters of one tile. It runs downhill, on level streets to the nearest drain, and gathers on the way.
local lift, grate, steep, full, step = 0.010, 0.29, 0.12, 8, 2
local min, abs, ceil = math.min, math.abs, math.ceil

-- Points of the curb between two stations, close enough to follow the ground.
local function trace(reach, a, b, visit)
    for i = 2, #reach.points do
        local p, q = reach.points[i-1], reach.points[i]
        local from, to = math.max(a, p[1]), min(b, q[1])
        local count = to > from and ceil((to - from) / step) or 0
        for k = 1, count do
            local function at(n)
                local t = from + (to - from) * n / count
                return t, p[2] + (q[2] - p[2]) * (t - p[1]) / (q[1] - p[1])
            end
            local t, edge = at(k - 1)
            visit(t, edge, at(k))
        end
    end
end

-- Water that comes from the other end of this way and leaves the gutter at the target.
local function flow(g, ground, reach, a, b, target)
    local r, side = reach.run, reach.side
    local source = target == a and b or a
    local u, v = Plan.point(r, 0, -side * Surface.gutter)
    local x0, z0 = Plan.point(r, 0, 0)
    local function point(t, edge)
        local x, z = Plan.point(r, t, side * edge)
        return x, ground(x, z) + lift, z, abs(target - t), min(1, abs(t - source) / full)
    end
    trace(reach, a, b, function(t, edge, t2, edge2)
        local x, y, z, way, share = point(t, edge)
        local x2, y2, z2, way2, share2 = point(t2, edge2)
        g:stream(x, y, z, x2, y2, z2, u - x0, v - z0, way, way2, share, share2)
    end)
end

return function(g, cell)
    local ground = Terrain.sampler(true)
    local function height(reach, point)
        local x, z = Plan.point(reach.run, point[1], reach.side * point[2])
        return ground(x, z)
    end
    for _, reach in ipairs(Gutters.tiles:at(cell.x + 24, cell.z + 24) or {}) do
        local points, drains = reach.points, reach.drains
        local a, b = points[1][1] + (drains[1] and grate or 0), points[#points][1] - (drains[2] and grate or 0)
        local rise = height(reach, points[#points]) - height(reach, points[1])
        if abs(rise) > steep then
            flow(g, ground, reach, a, b, rise > 0 and a or b)
        elseif drains[1] and drains[2] then
            flow(g, ground, reach, a, (a + b) / 2, a)
            flow(g, ground, reach, (a + b) / 2, b, b)
        else
            flow(g, ground, reach, a, b, drains[1] and a or b)
        end
    end
end
