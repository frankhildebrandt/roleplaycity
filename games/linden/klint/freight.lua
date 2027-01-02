local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Quay = require("games.linden.scenery.coast.quay")
local Crane = require("games.linden.klint.freight.crane")
local Refinery = require("games.linden.klint.freight.refinery")
local Mast = require("games.linden.klint.freight.mast")
local Salvage = require("games.linden.klint.freight.salvage")
local yard = require("games.linden.klint.wear.yard")
local Loads = require("games.linden.klint.wear.loads")
local Freight = {}
local horizon = {x=0, z=0}
local colors = M.palette(M.iron, {0x943d2b,0x703d32,0x444f4e,0x884434,0x4e5e62,0x994c2e})

local function stack(site, cell, x, z, height)
    local box = {x=site.x+x, z=site.z+z, w=6.1, d=2.46, h=height*2.6}
    cell.solids[#cell.solids+1] = box
    site.stacks[#site.stacks+1] = {x=x, z=z, count=height}
end

-- Visit the containers of the two stacking lots, the northern one is row zero. Nothing moves them between two updates,
-- because people rent some of them by their place.
function Freight.stacks(row, visit)
    for _, x in ipairs({-14,-6,9}) do
        for j = -4, 4 do
            local height = (j*7+x*3+row*2)%5
            if height > 0 then visit(x,j*3.86,height,j) end
        end
    end
end

-- The middle of a lot lies towards the lane that both of them share.
function Freight.middle(row) return 11904+48*row+(row%2 == 0 and 4.5 or -4.5) end

-- Keep the central truck lane and all four street approaches clear.
function Freight.populate(cell)
    local row = (cell.z-11904)/48
    local site = {x=cell.x,y=0,z=Freight.middle(row),yaw=0,stacks={}}
    cell.freight = site
    if row < 2 then
        if cell.x == -336 then
            Crane.populate(cell,site.x,site.z)
            site.crane = row == 0 and 32 or 27
            for i = 0, 2 do stack(site,cell,0,(12+i*2.68)*(1-2*row),1+i%2) end
        else
            Freight.stacks(row,function(x,z,height) stack(site,cell,x,z,height) end)
        end
    else
        site.plant = cell.x == -336 and Salvage or Refinery
        site.height = row == 2 and 17 or 13
        site.plant.populate(cell,site.x,site.z,site.height)
    end
    if not site.crane then
        site.mast = cell.x == -336 and {x=-14.1,z=0,side=1} or {x=13.7,z=17.4,side=-1}
        Mast.populate(cell,site.x+site.mast.x,site.z+site.mast.z)
    end
end

local function concrete(k,x)
    Paint.sheet(k,x,0.024,0,39,39,M.concrete+0x66635e)
    if k.detail > 1 then return end
    for i = -3, 3 do
        Paint.sheet(k,x+i*4.875,0.027,0,0.046,39,0x3f3c38)
        Paint.sheet(k,x,0.028,i*4.875,39,0.046,0x3f3c38)
        Paint.sheet(k,x*4,0.033,i*5,0.14,3.2,M.chalk+0xb68843)
        if k.detail == 1 then
            Paint.spot(k,x+math.sin(i*3.7)*11,0.032,i*5, 1.84,1.44,M.asphalt+0x3c3934,
                       {0.4,1,1.3,0.7,1.4,1,0.65,0.6,1.04,0.52})
        end
    end
end

local function cargo(k, stacks)
    for i, stack in ipairs(stacks) do
        local crate = k:at(stack.x,0,stack.z)
        local opening = k.detail == 0 and Loads.opening(stack)
        if k.detail > 1 then
            crate:box(0,stack.count*1.3,0,6.1,stack.count*2.6,2.46,colors[i%#colors+1])
        elseif opening then
            Loads.draw(crate:at(0,0,0,opening),colors[i%#colors+1],i+math.floor(stack.z/6))
        else
            crate.iron, crate.cream = M.iron+0x383c39, 0xada79a
            if k.detail == 0 then Loads.latch(crate,stack,i) end
            for j = 0, stack.count-1 do
                crate.y = j*2.6
                Quay.container(crate,{color=colors[(i+j*5)%#colors+1]})
            end
        end
    end
end

function Freight.lights(renderer,cell,power)
    local site = cell.freight
    if not site then return end
    if site.crane then return Crane.lights(renderer,site.x,site.z,site.crane,power) end
    Mast.light(renderer,site.x+site.mast.x,site.z+site.mast.z,site.mast.side,power)
end

function Freight.draw(g,cell,detail)
    local site = cell.freight
    local k = Frame.new(g,detail == 3 and horizon or cell,site,detail)
    concrete(k,cell.x == -336 and 4.5 or -4.5)
    if detail==0 then yard(k,site) end
    if site.crane then Crane.draw(k,site.crane,site.crane == 32 and colors[4]) end
    if site.mast then Mast.draw(k,site.mast.x,site.mast.z,site.mast.side) end
    if site.plant then site.plant.draw(k,site.height) end
    cargo(k,site.stacks)
end

return Freight
