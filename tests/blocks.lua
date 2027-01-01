local Buildings = require("games.linden.scenery.buildings")
local plans = require("games.linden.island.buildings")
local abs, max = math.abs, math.max
-- The ceiling for one house at each level of detail.
local budget = {[0] = 14000, 2700, 1100, 1000}

-- Nobody can walk into the footprint. Below the cornice nothing but leaves may reach past it.
local function outline(b, detail)
    local g, leaves = {}, 0.07
    local function inside(x, y, z, margin)
        if y - b.y > 3.4 then return end
        assert(abs(x - b.x) <= b.w / 2 + margin and abs(z - b.z) <= b.d / 2 + margin,
            ("%.2f, %.2f, %.2f outside the block at %g, %g"):format(x - b.x, y - b.y, z - b.z, b.x, b.z))
    end
    function g:box(x, y, z, w, _, d, _, yaw)
        if abs(math.sin(yaw or 0)) > 0.5 then w, d = d, w end
        for s = -1, 1, 2 do inside(x + s * w / 2, y, z + s * d / 2, 0.01) end
    end
    function g:triangle(x, y, z, u, v, w, a, h, c)
        inside(x, y, z, leaves)
        inside(u, v, w, leaves)
        inside(a, h, c, leaves)
    end
    function g:tube(x, y, z, u, v, w)
        inside(x, y, z, 0)
        inside(u, v, w, 0)
    end
    local function ignore() end
    return setmetatable(g, {__index = function(_, name)
        return name == "vertexCount" and function() return 0 end or name == "triangles" and function() return 0 end
            or (name ~= "vertexColors" and name ~= "smooth") and ignore or nil
    end})
end

local function count(b, detail)
    local g = Geometry.new()
    Buildings.draw(g, b, detail)
    return g:triangles()
end

local sum, peak, houses = {}, {}, 0
for _, b in ipairs(plans) do
    if b.kind == "block" then
        houses = houses + 1
        for detail = 0, 3 do
            Buildings.draw(outline(b, detail), b, detail)
            local n = count(b, detail)
            assert(n <= budget[detail], ("%d triangles at level %d, block %g, %g"):format(n, detail, b.x, b.z))
            sum[detail], peak[detail] = (sum[detail] or 0) + n, max(peak[detail] or 0, n)
        end
    end
end
for detail = 0, 3 do
    print(("LOD %d: %d triangles for %d blocks, %d on average, %d at most"):format(
        detail, sum[detail], houses, sum[detail] / houses, peak[detail]))
end
