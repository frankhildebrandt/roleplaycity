if not ... then package.path = "./?/init.lua;" .. package.path end

local Materials = require("games.linden.scenery.materials")
local Bloom = require("games.linden.scenery.planter.bloom")
local planter = require("games.linden.scenery.planter")
local max, sqrt = math.max, math.sqrt
local shopScale, halfWidth, tallest = 1.06, 0.425, 1.4
local stem, stemsPerPlant = 0x55803f, 7
local facing = {}
for _, colors in ipairs(Bloom.varieties) do
    facing[colors[1]], facing[colors[2]], facing[colors[3]] = 1, 1, -1
end

-- Measure the rigid pot and the plant around the given place, including the full sway at every height.
local function probe(ox, oy, oz, outdoors)
    local g = {stems = {}, earth = {radius = 0, edge = math.huge, middle = 0}, count = 0, sum = 0, foot = 0, rim = 0, reach = 0, top = 0, bottom = math.huge, front = 0, back = 0}
    local function point(x, y, z)
        x, y, z = x - ox, y - oy, z - oz
        local radius = sqrt(x*x + z*z)
        g.sum = g.sum + 3*x + 5*y + 7*z
        g.top, g.bottom = max(g.top, y), math.min(g.bottom, y)
        if g.root then
            local h = max(0, (y - g.root.y) / g.root.h)
            g.reach = max(g.reach, radius + 0.028 * g.root.h * g.root.flex * h*h)
        else
            g.rim = max(g.rim, radius)
            if y < 0.0001 then g.foot = max(g.foot, radius) end
        end
    end
    function g:plant(x, y, z, h, flex)
        assert(not self.root and x == ox and z == oz)
        self.root, self.collar = {y = y - oy, h = h, flex = flex}, y - oy
    end
    function g:still()
        assert(self.root)
        self.root = nil
    end
    function g:triangle(x, y, z, u, v, w, a, b, c, color)
        self.count = self.count + 1
        local material = color - color % 0x1000000
        local rigid = material == Materials.concrete or material == Materials.soil
        assert(not outdoors or rigid == not self.root, "Only the plant moves in the wind")
        local nx = (v-y)*(c-z) - (w-z)*(b-y)
        local ny = (w-z)*(a-x) - (u-x)*(c-z)
        local nz = (u-x)*(b-y) - (v-y)*(a-x)
        assert(nx*nx + ny*ny + nz*nz > 1e-14, "Collapsed triangle")
        if facing[color] == 1 then self.front = self.front + ny elseif facing[color] then self.back = self.back + ny end
        if material == Materials.soil then
            local earth = self.earth
            earth.radius = max(earth.radius, sqrt((u-ox)^2 + (w-oz)^2))
            earth.edge, earth.middle = math.min(earth.edge, v - oy), max(earth.middle, y - oy)
        elseif color == stem then
            -- A branch starts at its first and third corner. The second one is the tip.
            table.insert(self.stems, {x - ox, y - oy, z - oz})
            table.insert(self.stems, {a - ox, b - oy, c - oz})
        end
        point(x, y, z)
        point(u, v, w)
        point(a, b, c)
    end
    return g
end

-- The open lower end of every stem lies in the earth, even where a flat facet cuts below the round mound.
local function checkRooted(g, seed)
    local earth = g.earth
    for _, p in ipairs(g.stems) do
        local out = sqrt(p[1]^2 + p[3]^2) / (earth.radius * math.cos(math.pi / 18))
        local above = p[2] - (earth.middle - (earth.middle - earth.edge) * out)
        assert(out < 1 and above < 0, ("seed %s: a stem starts %.1f mm above the earth"):format(seed, above * 1000))
    end
end

local function build(seed, detail, scale, x, y, z)
    local g = probe(x, y, z, seed)
    planter(g, x, y, z, scale, seed, detail)
    assert(not g.root)
    assert(#g.stems == (seed and (detail or 0) == 0 and 6 * stemsPerPlant or 0))
    checkRooted(g, seed)
    return g
end

local function close(a, b, tolerance)
    return math.abs(a - b) < tolerance
end

-- Every variety keeps the collision footprint, the earth line and the budget in both levels of detail.
for seed = 0, 131 do
    for detail = 0, 1 do
        local g = build(seed, detail, shopScale, 0, 0, 0)
        assert(g.count <= (detail == 0 and 620 or 70), g.count)
        assert(close(g.bottom, 0, 1e-9) and close(g.foot, 0.263, 0.001) and close(g.rim, 0.408, 0.001))
        assert(close(g.collar, 0.576, 0.001))
        assert(g.reach <= halfWidth and g.top <= tallest, ("seed %d reaches %.3f m"):format(seed, g.reach))
        assert(g.front > 0 and g.back <= 0, "Blooms turn their back to the sky")
        assert(detail > 0 or g.back < 0)
        -- The bookshop, the town and the raised quarters share one shape at any place.
        local away = build(seed, detail, shopScale, 7.05, 0, 0.55)
        local raised = build(seed, detail, 1.28, -1625.5, 6.25, 2114.75)
        assert(away.count == g.count and close(away.sum, g.sum, 1e-6))
        assert(raised.count == g.count and close(raised.sum * shopScale / 1.28, g.sum, 1e-5))
    end
end

local indoor = build(nil, 0, 0.56, 4, 1.13, -7.6)
assert(not indoor.collar and indoor.front == 0 and indoor.count < 400)

-- The engine averages the normals. LuaJIT alone runs the checks above without it.
if Geometry then
    local g = Geometry.new()
    planter(g, 7.05, 0, 0.55, shopScale, 5, 0)
    assert(g:triangles() == build(5, 0, shopScale, 7.05, 0, 0.55).count)
end
print("PASS planter • 132 plants, both levels, footprint, gusts, budget, facing blooms and rooted stems")
