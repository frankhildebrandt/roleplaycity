local Layout = require("games.linden.layout")
local Traces = require("games.linden.scenery.traces")
local Probe = require("tests.traces_probe")
local Surfaces = require("tests.traces_surfaces")
local clearance = require("tests.traces_clearance")
local world = require("engine.world").new(Layout.withObjects(require("games.linden.placements")({})))
local abs = math.abs
local eps = 0.0001

local errors, seen, cells, bounds = {}, {}, {}, {}
local function check(site, valid, reason)
    if not valid and errors[site] ~= reason then
        errors[site] = reason
        errors[#errors+1] = ("%s (%.3f / %.3f) %s: %s"):format(site.name,site.x,site.z,site.id,reason)
    end
end

local function include(cell)
    if not seen[cell] then
        cells[#cells+1] = cell
        seen[cell] = true
    end
end

local function across(a, b)
    return a.left < b.right-eps and b.left < a.right-eps and a.back < b.front-eps and b.back < a.front-eps
end

local function overlaps(a, b)
    return across(a,b) and a.bottom < b.top-eps and b.bottom < a.top-eps
end

for _, site in ipairs(Traces.sites) do
    local p = Probe.model(site.draw, site)
    bounds[site] = p
    -- A depot can extend thirteen metres from the centre of an adjacent tile's building.
    world.grid:visit(p.left-14,p.back-14,p.right+14,p.front+14,include)
    if site.host then include(world.grid:at(site.host.x,site.host.z)) end
end

local parts = Surfaces.read(cells)

local function onWall(site, p, b)
    if p.bottom < b.bottom-eps or p.top > b.top+eps then return false end
    if abs(math.sin(site.yaw)) < eps then
        local face = math.cos(site.yaw) < 0 and b.back or b.front
        return abs(face-site.z) < eps and p.left >= b.left-eps and p.right <= b.right+eps
    end
    local face = math.sin(site.yaw) < 0 and b.left or b.right
    return abs(face-site.x) < eps and p.back >= b.back-eps and p.front <= b.front+eps
end

-- Check stand and wall contacts against the real rendered surfaces, including balcony slabs.
local function supports(site, p)
    local wall = Traces.catalog[site.id].wall
    local supported = not wall and abs(site.y-world:height(site.x,site.z)) < eps
    for _, b in ipairs(parts:at(site.x,site.z) or {}) do
        if overlaps(p,b) then
            check(site,false,("Inside scenery at %.3f,%.3f / %.3f,%.3f / %.3f,%.3f"):format(
                  b.left,b.right,b.bottom,b.top,b.back,b.front))
        end
        if wall and onWall(site,p,b) or not wall and across(p,b) and abs(site.y-b.top) < eps then supported = true end
    end
    for other, q in pairs(bounds) do
        if other ~= site and across(p,q) then
            for _, part in ipairs(q.parts) do
                local b = part.bounds
                if not wall and across(p,b) and abs(site.y-b.top) < eps then supported = true end
                if overlaps(p,b) then
                    for _, shape in ipairs(p.parts) do
                        check(site, not overlaps(shape.bounds,b), "Overlaps " .. other.id)
                    end
                end
            end
        end
    end
    check(site, supported, "Missing support")
end

for _, site in ipairs(Traces.sites) do
    local p = bounds[site]
    clearance(check,world,site,p)
    supports(site,p)
end

assert(#errors == 0, table.concat(errors,"\n"))
return cells
