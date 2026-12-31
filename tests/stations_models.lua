local Stations = require("games.linden.island.stations")
local Scenery = require("games.linden.scenery.stations")
local Paving = require("games.linden.scenery.stations.paving")
local Frame = require("games.linden.scenery.city.frame")
local Probe = require("tests.traces_probe")
local Surfaces = require("tests.coastline_probe")
local budgets, peak = {11000, 6800, 1500, 300}, {0, 0, 0, 0}
local origin = {x = 0, y = 0, z = 0, yaw = 0}
local apron = {x = 5.5, y = 0, z = 0, w = 19, h = 0.16, d = 16}
local shapes = {}

-- Compare in one local frame so elevation, heading and colour cannot disguise duplicate layouts.
local function paving(site, level)
    local g = Probe.new()
    Paving.draw(Frame.new(g, origin, origin, level), site)
    return g
end

local markings = paving(Stations.list[1], 1)
local function checkPaving(site)
    local near = paving(site, 0)
    assert(markings:same(paving(site, 1)), site.id)
    assert(near:same(paving(site, 0)), "Changing wear at " .. site.id)
    assert(near.bottom < markings.bottom, "Drain not seated in the asphalt at " .. site.id)
    assert(near.top > 0.1, "Missing island scrape at " .. site.id)
    local shape = near:signature()
    assert(not shapes[shape], site.id .. " duplicates " .. tostring(shapes[shape]))
    shapes[shape] = site.id

    local surfaces = Surfaces.new(apron, 0, true)
    Paving.draw(Frame.new(surfaces, origin, origin, 0), site)
end

-- Keep the mast visible on the horizon, with successively lighter meshes.
local function geometry(site)
    local last = math.huge
    for level, limit in ipairs(budgets) do
        local g = Probe.new()
        Scenery.draw(g, site, site, level-1)
        assert(math.abs(g.top-site.y-8.6) < 0.001 and g.bottom > site.y-0.2)
        assert(g.triangles < last and g.triangles <= limit, site.name)
        last, peak[level] = g.triangles, math.max(peak[level], g.triangles)
    end
end

local bookings = {}
local function signs(site)
    local labels, poster = {}, {}
    local function sign(_, text, x, y, z, size, angle)
        assert(size > 0 and y > site.y)
        local u, v = Stations.localPoint(site,x,z)
        assert(u > -11 and u < 20 and math.abs(v) < 7)
        if math.cos(angle-site.yaw)*v > 0.1 then
            labels[text] = labels[text] or {}
            labels[text][v > 0 and 1 or -1] = true
        end
    end
    function poster:sign(index, x, y, z, width, height, yaw)
        assert(not self.seen and not bookings[index] and index >= 1 and index <= 8)
        local u, v = Stations.localPoint(site,x,z)
        assert(math.abs(u-17.4) < 0.001 and math.abs(math.abs(v)-6.267) < 0.001)
        assert(math.cos(yaw-site.yaw)*v > 0 and math.abs(y-site.y-1.87) < 0.001)
        assert(width == 3.9 and math.abs(height-2.6) < 0.001)
        self.seen, bookings[index] = true, true
    end
    Scenery.label({bold = {sign = sign}, sheets = {posters = poster}}, site)
    assert(poster.seen)
    for _, text in ipairs({site.name, "TANKEN", "LADEN", "SERVICE", "BENZIN", "DIESEL", "STROM"}) do
        assert(labels[text] and labels[text][-1] and labels[text][1], site.name .. " " .. text)
    end
end

for _, site in ipairs(Stations.list) do
    geometry(site)
    checkPaving(site)
    signs(site)
end
print("Station triangles per LOD " .. table.concat(peak," / "))
