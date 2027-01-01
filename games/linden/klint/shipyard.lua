local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Crane = require("games.linden.klint.freight.crane")
local Refinery = require("games.linden.klint.freight.refinery")
local Shipyard = {lots = {}}
local bins = Buckets.new(48)
local horizon = {x=0,z=0}

-- The long slip sits on the sea side of Hawser Quay, opposite the plate works.
local function lot(kind,x,z,w,d,h)
    local p = {kind=kind,x=x,y=0,z=z,w=w,d=d,h=h,yaw=0}
    Shipyard.lots[#Shipyard.lots+1] = p
    bins:add(p,x+24-w/2,z+24-d/2,x+24+w/2,z+24+d/2)
end

lot("slip",-426,12755,24,80,30)
lot("cranes",-368,12643,24,80,54)
lot("works",-307,12641,38,48,23)
lot("works",-311,12726,36,64,28)
lot("works",-345,12748,30,46,16)
lot("tanks",-247,12703,34,32,21)
lot("stores",-409,12809,26,24,8)
lot("works",-361,12829,66,16,12)
lot("tanks",-262,12781,38,28,17)

local Slip = require("games.linden.klint.shipyard.slip")
local works = require("games.linden.klint.shipyard.works")
local Work = require("games.linden.klint.shipyard.work")
local Quay = require("games.linden.scenery.coast.quay")
local crates = M.palette(M.iron,{0x783c30,0x995839,0x3f5154,0x636b5e})

local function stores(p,cell,k)
    for i = -1,1 do
        for j = -2,2 do
            local x,z,n = i*7.66,j*4.29,(i*7+j*3)%4
            if n > 0 then
                if cell then
                    cell.solids[#cell.solids+1] = {x=p.x+x,z=p.z+z,w=6.1,d=2.46,h=n*2.6}
                elseif k.detail > 1 then
                    k:box(x,n*1.3,z,6.1,n*2.6,2.46,crates[n])
                else
                    for level = 1,n do
                        local box = k:at(x,(level-1)*2.6,z)
                        box.iron,box.cream = M.iron+0x393e3d,0xaaa79a
                        Quay.container(box,{color=crates[(level+j+n)%4+1]})
                    end
                end
            end
        end
    end
end

-- Multi-cell lots provide collisions to every overlapping tile but draw just once.
function Shipyard.populate(cell)
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    cell.shipyard = {}
    for _,p in ipairs(list) do
        local x,z = p.x,p.z
        Work.populate(cell,p)
        if p.kind == "cranes" then
            Crane.populate(cell,x,z-19.5)
            Crane.populate(cell,x,z+19.5)
        elseif p.kind == "slip" then
            Slip.populate(cell,x,z)
        elseif p.kind == "tanks" then
            Refinery.populate(cell,x,z,p.h)
        elseif p.kind == "stores" then
            stores(p,cell)
        else
            cell.solids[#cell.solids+1] = {x=x,z=z,w=p.w-5,d=p.d-5,h=p.h}
        end
        if x-cell.x >= -24 and x-cell.x < 24 and z-cell.z >= -24 and z-cell.z < 24 then
            cell.shipyard[#cell.shipyard+1] = p
        end
    end
end

function Shipyard.lights(renderer,cell,power)
    for _,p in ipairs(cell.shipyard or {}) do
        if p.kind == "cranes" then
            Crane.lights(renderer,p.x,p.z-19.5,32,power)
            Crane.lights(renderer,p.x,p.z+19.5,27,power)
        end
        if p.kind == "slip" then Slip.lights(renderer,p.x,p.z,power) end
        Work.lights(renderer,p,power)
    end
end

function Shipyard.draw(g,cell,detail)
    if not cell.shipyard then return end
    for _,p in ipairs(cell.shipyard) do
        local k = Frame.new(g,detail == 3 and horizon or cell,p,detail)
        Paint.sheet(k,0,0.022,0,p.w,p.d,M.concrete+0x625e56)
        Work.draw(k,p)
        if p.kind == "slip" then Slip.draw(k)
        elseif p.kind == "works" then works(k,p)
        elseif p.kind == "cranes" then
            Crane.draw(k:at(0,0,-19.5),32)
            Crane.draw(k:at(0,0,19.5),27)
        elseif p.kind == "tanks" then Refinery.draw(k,p.h)
        else stores(p,nil,k) end
    end
end

return Shipyard
