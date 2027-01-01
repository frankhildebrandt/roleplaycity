package.path = "./?.lua;./?/init.lua;" .. package.path
local Makers = require("games.linden.vehicles.makers")
local models = require("games.linden.vehicles.catalog")
local plaque = require("games.linden.vehicles.makers.plaque")
local signs = require("games.linden.vehicles.makers.signs")
local budget, cells = 300, 24

-- Whether a point lies inside one of the outlines of a sign.
local function covered(sign, x, y)
    for _, piece in ipairs(sign) do
        local inside, points = false, piece[1]
        local a = points[#points]
        for _, b in ipairs(points) do
            if (a[2] > y) ~= (b[2] > y) and x < a[1] + (y-a[2])*(b[1]-a[1])/(b[2]-a[2]) then inside = not inside end
            a = b
        end
        if inside then return true end
    end
    return false
end

-- The silhouette in as many cells as a small icon has pixels.
local function silhouette(sign)
    local map = {}
    for i = 1, cells*cells do
        map[i] = covered(sign, 2.2*((i-1)%cells+0.5)/cells - 1.1, 2.2*(math.floor((i-1)/cells)+0.5)/cells - 1.1)
    end
    return map
end

-- The share of the cells in either silhouette that belong to both.
local function alike(a, b)
    local both, either = 0, 0
    for i = 1, #a do
        both, either = both + (a[i] and b[i] and 1 or 0), either + ((a[i] or b[i]) and 1 or 0)
    end
    return both / either
end

-- Every face looks outwards, so the middle of each piece sees its whole edge.
local function relief(name)
    local count, top = 0, 0
    plaque(name, 1, function(a, b, c)
        count = count + 1
        local area = (b[1]-a[1])*(c[2]-a[2]) - (b[2]-a[2])*(c[1]-a[1])
        assert(area > -1e-9, name .. " shows the back of a face")
        for _, p in ipairs({a, b, c}) do
            assert(math.abs(p[1]) <= 1.15 and math.abs(p[2]) <= 1.15, name .. " is too wide")
            top = math.max(top, p[3])
        end
    end)
    assert(count <= budget and top > 0.12, name .. " " .. count)
    return count
end

local names, maps, costs, closest = {}, {}, {}, 0
for name in pairs(signs) do names[#names+1] = name end
table.sort(names)
for i, name in ipairs(names) do
    maps[i], costs[i] = silhouette(signs[name]), name .. " " .. relief(name)
    for j = 1, i-1 do
        local share = alike(maps[i], maps[j])
        closest = math.max(closest, share)
        assert(share < 0.6, ("%s looks like %s: %.2f"):format(name, names[j], share))
    end
end
for kind, spec in ipairs(models) do
    assert((Makers[kind] == nil) == (spec.cycle ~= nil), spec.name .. " has no maker")
    for _, place in ipairs(spec.signs or {}) do
        assert(math.abs(place[3]) + 0.25*place[4] <= spec.halfLength, spec.name .. " wears its sign outside of its length")
    end
end
print(("PASS makers | silhouettes share at most %.0f %%, triangles: %s"):format(100*closest, table.concat(costs, ", ")))
