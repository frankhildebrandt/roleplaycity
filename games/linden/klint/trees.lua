local Collision = require("engine.world.collision")
local Plan = require("games.linden.klint.plan")
local Routes = require("games.linden.klint.transit.routes")
local Walk = require("games.linden.klint.sidewalk")
local Furniture = require("games.linden.klint.furniture")
local Waterfront = require("games.linden.klint.waterfront")
local Height = require("games.linden.klint.lanes.height")
local Species = require("games.linden.scenery.nature.species")
local Model = require("games.linden.scenery.nature.trees")
local grow = require("games.linden.scenery.nature.growth")
local M = require("games.linden.scenery.materials")
local pit = 24-require("games.linden.klint.lanes.profile").road-0.9
local Trees = {}
local abs = math.abs

-- Each block owns the first half of a row, measured from the nearest crossing.
local rows = {
    luxury   = {Species.zelkova, 16,29,42},
    finance  = {Species.plane, 17,29,41},
    estate   = {Species.locust, 18,31,42},
    tenement = {Species.ginkgo, 16,33},
    loft     = {Species.locust, 20,41},
    mill     = {Species.locust, 23},
    quay     = {Species.alder, 18,40},
}

-- Check the crown against buildings and elevated roads, the pit against low furniture.
local function plant(cell,form,x,y,z,seed)
    for _,p in ipairs(Routes.points) do
        if abs(x-p.x)<6 and abs(z-p.z)<6 then return end
    end
    for _,p in ipairs(Plan.stops) do
        if abs(x-p.x)<3 and abs(z-p.z)<3 then return end
    end
    local h = form.height+seed%11*0.23
    for _,b in ipairs(cell.solids) do
        local tall = (b.y or 0)+b.h>2
        local gap = b.vegetation and 6 or tall and h*0.32 or 1.15
        if Collision.overlaps(b,x,z,gap) then return end
    end
    local diameter = form.width*h
    local tree = {
        x=x,y=y,z=z,w=diameter,d=diameter,h=h,kind=form.kind,species=form.name,
        variant=form.first+seed%form.count,yaw=seed%37,vegetation=true,
    }
    grow(tree,0.80)
    cell.streetTrees = cell.streetTrees or {}
    cell.streetTrees[#cell.streetTrees+1] = tree
    cell.solids[#cell.solids+1] = tree
end

local function frontage(cell,x)
    for _,b in ipairs(cell.houses) do
        local gap = (b.store or b.shop) and 8 or 4.5
        if abs(x-b.x)<gap or Furniture.acrossShutter(b,x-b.x,1.3) then return false end
    end
    return true
end

-- In the narrow lanes, plant beyond the paving in unused gaps between parcels.
local function verge(cell,p,side)
    local x,z = p.x+side*7.8*p.s,p.z+side*7.8*p.c
    if abs(x-cell.x)>20 or abs(z-cell.z)>20 then return end
    if not cell.nature.clear(x,z,1.8) or Height.lift(x,z)>0 then return end
    local _,_,shore = cell.nature.terrain.sample(x,z)
    if shore<6 then return end
    local y = require("games.linden.island.terrain").height(x,z)
    local form = x>408 and Species.beech or Species.alder
    plant(cell,form,x,y,z,math.floor(x*13+z*17))
end

function Trees.populate(cell)
    if not cell.style and cell.lanes and cell.nature and cell.z>12500 then
        for _,p in ipairs(cell.lanes) do
            if p.length and p.clear and not p.bridge then
                verge(cell,p,-1)
                verge(cell,p,1)
            end
        end
    end
    local row = rows[cell.style]
    if not row or not cell.furniture then return end
    local x,z = cell.x+pit*cell.sx,cell.z+pit*cell.sz
    for i=2,#row do
        local u = cell.x+(24-row[i])*cell.sx
        local v = cell.z+(24-row[i])*cell.sz
        if Walk.lift(u,z)==0.15 and frontage(cell,u) then
            plant(cell,row[1],u,0.15,z,cell.variant+17*i)
        end
        if Walk.lift(x,v)==0.15 then
            plant(cell,row[1],x,0.15,v,cell.variant+31*i)
        end
    end
end

function Trees.draw(g,cell,detail)
    if not cell.streetTrees then return end
    if detail==3 then return Waterfront.canopy(g,cell.streetTrees) end
    for _,tree in ipairs(cell.streetTrees) do
        local x,z = tree.x-cell.x,tree.z-cell.z
        Model.broadleaf(g,x,tree.y,z,tree,detail)
        if cell.style and detail<2 then
            g:box(x,0.149,z,1.08,0.028,1.08,M.iron+0x353933)
            g:box(x,0.162,z,0.81,0.012,0.81,M.soil+0x564633)
        end
    end
end

return Trees
