local Alleys = require("games.linden.island.alleys")
local Stations = require("games.linden.island.stations")
local Lanes = require("games.linden.island.lanes")
local Corners = require("games.linden.island.corners")
local Atlas = require("games.linden.island.atlas")
local Gardens = require("games.linden.island.gardens")
local pitch = require("games.linden.island.gardens.garages").pitch
local Surface = require("games.linden.island.streets.surface")
local Sections = require("games.linden.island.streets.sections")
local Parking = require("games.linden.vehicles.parking")
local Traces = require("games.linden.scenery.traces")
local abs, max, min = math.abs, math.max, math.min
local Terrain = require("games.linden.island.terrain")
local height = Terrain.sampler()

local function gap(a, b)
    return max(abs(a.x-b.x) - a.w/2 - (b.rx or (b.w or 0)/2),
               abs(a.z-b.z) - a.d/2 - (b.rz or (b.d or 0)/2))
end

-- Inspect the entire reserved plot, including clean walking space in gates and unroofed parking.
local function neighbours(world, site)
    local p = site.plot
    for _, fuel in ipairs(Stations.list) do assert(gap(p,fuel) >= 25, fuel.id) end
    for _, target in pairs(Atlas.targets) do assert(gap(p,target) >= (target.w and 1 or 3.2), target.id) end
    for _, v in ipairs(world.objects.venues) do assert(gap(p,v) >= 0.2, v.target.id) end
    for _, spot in ipairs(Parking) do assert(gap(p,spot) >= 3.3, "Fleet parking") end
    for _, prop in ipairs(Traces.sites) do assert(gap(p,prop) >= 0.25, prop.id) end
    local w, d = p.w/2+2, p.d/2+2
    local footprints = world.objects.footprints
    local size = footprints.size
    for i = math.floor((p.x-w)/size), math.floor((p.x+w)/size) do
        for j = math.floor((p.z-d)/size), math.floor((p.z+d)/size) do
            for _, item in ipairs(footprints:at(i*size,j*size) or {}) do
                assert(gap(p,item) >= 0.1, item.object.shape.id)
            end
        end
    end
    world.grid:visit(p.x-w,p.z-d,p.x+w,p.z+d, function(cell)
        for _, b in ipairs(cell.solids) do
            if b.garden ~= site then
                local margin = b.garden and -0.00001 or (b.object and 0.06 or 0.15)
                assert(gap(p,b) >= margin, ("Obstacle at %g, %g"):format(b.x,b.z))
            end
        end
        for _, seat in ipairs(cell.seats) do assert(gap(p,seat) >= 1.18, "Seat") end
        for _, door in ipairs(cell.doors) do assert(gap(p,door) >= 1.65, "Door") end
    end)
end

-- Circles of radius 0.16 cover the entire 0.22 m grid, including diagonal gaps between samples.
local function surface(site, p)
    local nx, nz = math.ceil(p.w/0.22), math.ceil(p.d/0.22)
    local low, high = math.huge, -math.huge
    for i = 0, nx do
        for j = 0, nz do
            local x, z = p.x + p.w*(i/nx-0.5), p.z + p.d*(j/nz-0.5)
            assert(not Alleys.near(x,z,0.16), "Alley, step or door branch")
            assert(Corners.clear(x,z,0.2), "Public courtyard")
            local y = height(x,z)
            assert(y >= Terrain.sea+0.18 and not Gardens.clear(x,z,0.05), "Unreserved ground")
            if not site.row or (x-site.x)*site.s + (z-site.z)*site.c <= 0 then
                assert(Lanes.nearest(x,z) >= 1.65 and Surface.lift(x,z) == 0, "Street or pavement")
                low, high = min(low,y), max(high,y)
            end
        end
    end
    assert(high-low < (site.row and 0.48 or 0.35), "Steep grade")
    if site.row then assert(low > site.y-0.54 and high < site.y+0.05, "Exposed garage footing") end
end

-- A continuous low kerb spans all the bays. No paving should spill into the carriageway.
local function drive(site)
    local row = site.row
    for i = 0, #row.bays*16 do
        local x = row.half + (#row.bays*pitch/2-0.06)*(i/(#row.bays*8)-1)
        local d = site:edge(x)
        assert(d > 3 and d < 10, "Apron length")
        local gap = Lanes.nearest(site:point(x,d))
        if row.kerb then
            assert(abs(gap-Sections.width) < 0.001)
            local a, b = site:point(x,row.kerb-0.045)
            assert(abs(Surface.lift(a,b)-Sections.low) < 0.001, "Kerb across driveway")
        else
            assert(gap >= 0 and gap < 0.07, "Disconnected driveway")
        end
    end
end

return function(world, site)
    neighbours(world,site)
    if site.kind == "gate" then
        for _, box in ipairs(site.solids) do surface(site,box) end
    else
        surface(site,site.plot)
    end
    if site.row then drive(site) end
    for _, b in ipairs(site.solids) do
        world.grid:visit(b.x-b.w/2,b.z-b.d/2,b.x+b.w/2,b.z+b.d/2, function(cell)
            local found = 0
            for _, box in ipairs(cell.solids) do if b == box then found = found+1 end end
            assert(found == 1, "Missing or duplicate collision at a tile seam")
        end)
        -- The open door of a garage for rent is out of the way.
        if b.y <= site.y + 0.5 then assert(world:blocked(b.x,b.z,0.05) == not world.open[b.id], "Missing collision") end
    end
end
