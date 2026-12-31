local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Terrain = require("games.linden.island.terrain")
local Sections = require("games.linden.island.streets.sections")
local Market = require("games.linden.scenery.city.market")
local parking = require("games.linden.vehicles.parking")
local radius = require("games.linden").radius
local abs = math.abs
local stalls = {}
local paving = {spur_kinderkreide=true, spur_ziegelersatz=true, spur_falschesformat=true, spur_fussspur=true}
require("games.linden.scenery.city.plan")(function(kind, x, z)
    if Market.colors[kind] then stalls[#stalls+1] = {x=x, z=z} end
end)

local function clear(p, x, z, w, d)
    return p.right <= x-w or p.left >= x+w or p.front <= z-d or p.back >= z+d
end

-- Keep bulky items inside the host solid, even when the visible wall is recessed.
local function building(check, site, p)
    local b = site.host
    if not b then return end
    if p.top > b.y+0.12 then
        check(site, p.left >= b.x-b.w/2 and p.right <= b.x+b.w/2 and
              p.back >= b.z-b.d/2 and p.front <= b.z+b.d/2, "Outside host solid")
    end
    if (site.z-b.z)*b.facing < 0 or p.bottom > b.y+3 then return end
    if b.kind == "depot" then
        for i = -1, 1 do
            check(site, clear(p,b.x+i*b.w*0.32,b.z,3.15,b.d), "Loading gate")
        end
    else
        local gap = b.kind == "barn" and 3.4 or 1.55
        check(site, clear(p,b.x,b.z,gap,b.d), "Front door")
    end
end

-- Sample a 5 by 5 grid over the footprint on the same triangles that drive foot contact.
local function terrain(check, world, site, p)
    local onGround = abs(site.y-world:height(site.x,site.z)) < 0.0001
    for i = 0, 4 do
        for j = 0, 4 do
            local x = p.left + i*(p.right-p.left)/4
            local z = p.back + j*(p.front-p.back)/4
            local lift = Surface.lift(x,z)
            local base = site.y + (x-site.x)*math.tan(site.roll or 0)
            local height = world:height(x,z)
            if onGround and paving[site.id] then
                check(site, select(2,Terrain.sample(x,z)) == "town", "Missing pavement")
            end
            check(site, Lanes.nearest(x,z) > 0.1 and not world.terrain.blocked(x,z), "Road or water")
            check(site, lift == 0 or abs(lift-Sections.full) < 0.0001, "Ramp or driveway")
            check(site, height <= base+0.002, "Below terrain")
            if onGround then check(site, abs(base-height) < 0.002, "Unlevel terrain") end
        end
    end
end

return function(check, world, site, p)
    building(check,site,p)
    terrain(check,world,site,p)
    if p.top > world:height(site.x,site.z)+0.22 then
        check(site, world:blocked(site.x,site.z,radius), "Tall prop on walkable ground")
    end
    for _, spot in ipairs(parking) do
        local w, d = 2.1, 3.2
        if abs(spot.yaw) == 90 then w, d = d, w end
        check(site, clear(p,spot.x,spot.z,w,d), "Parking or vehicle entry")
    end
    for _, stall in ipairs(stalls) do check(site, clear(p,stall.x,stall.z,2.7,1.65), "Market stall") end
    for id, target in pairs(Atlas.targets) do
        check(site, clear(p,target.x,target.z,(target.w or 4)/2,(target.d or 4)/2), "Reserved area " .. id)
    end
    for _, b in ipairs(world.objects.footprints:at(site.x,site.z) or {}) do
        check(site, clear(p,b.x,b.z,b.rx,b.rz) or p.bottom >= b.y+b.h or p.top <= b.y, b.object.shape.id)
    end
    world.grid:visit(p.left-1.6,p.back-1.6,p.right+1.6,p.front+1.6,function(cell)
        for _, door in ipairs(cell.doors) do check(site, clear(p,door.x,door.z,1.45,1.45), "Door") end
        for _, seat in ipairs(cell.seats) do check(site, clear(p,seat.x,seat.z,0.36,0.36), "Seat") end
        for _, b in ipairs(cell.solids) do
            if b.kind == "avenue" then
                check(site, clear(p,b.x,b.z,0.53,0.53), "Tree grille")
            elseif b.kind and b ~= site.host then
                check(site, clear(p,b.x,b.z,b.w/2,b.d/2), "Foreign solid " .. b.kind)
            end
        end
    end)
end
