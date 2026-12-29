local Plan = require("games.linden.klint.plan")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local repairs = require("games.linden.scenery.traces.models.repairs")
local spills = require("games.linden.scenery.traces.models.spills")
local bulk = require("games.linden.scenery.traces.models.bulk")
local yard = require("games.linden.scenery.traces.models.yard")
local wrappers = require("games.linden.scenery.traces.models.wrappers")
local Walk = require("games.linden.klint.sidewalk")
local Street = {}
local iron, asphalt = M.iron+0x343936, M.road+0x38393a
local chalk = M.chalk+0xbfb9a6
local horizon = {x=0,z=0}
local junk = {bulk.matratze,bulk.waschmaschine,bulk.schublade,bulk.roehrenfernseher,bulk.stuhlbruch}
local litter = {wrappers.faltkarton,wrappers.schmutzbeutel,wrappers.folienrest,wrappers.pizzaschachtel}

-- Each tile owns one quadrant of a junction, including the waterfront halves without buildings.
function Street.populate(cell)
    local x, z = cell.x, cell.z
    local sx, sz = Plan.quadrant(x,z)
    cell.sx, cell.sz = sx, sz
    local a, b = x+24*sx, z+24*sz
    local lanes = Walk.lanes(x,z)
    if not lanes then return end
    cell.junction,cell.eastWest,cell.northSouth = true,lanes.row,lanes.column
    if not Plan.block(x,z) or cell.style=="park" then return end
    cell.grit = cell.style == "estate" or cell.style == "tenement" or cell.style == "mill"
    cell.variant = math.floor(math.abs(math.sin(x*0.73 + z*0.41))*99991)
    local function post(u,v,w,d,h)
        local box = {x=a-u*sx, z=b-v*sz, w=w, d=d, h=h}
        cell.solids[#cell.solids+1] = box
        return box
    end
    cell.lamp = post(7,7,0.38,0.38,6.6)
    if cell.grit then post(38,7.3,1.8,0.85,1.4) end
    cell.plumes = {}
    local function steam(px, pz)
        cell.plumes[#cell.plumes+1] = {x=px, y=0.05, z=pz, color=0xf1f3f4, power=0.42, width=0.7}
    end
    if cell.variant%4 == 0 then steam(a-(16+cell.variant%26)*sx, b-3.4*sz) end
    if cell.variant%5 == 0 then steam(a-3.4*sx, b-(16+(cell.variant+7)%26)*sz) end
end

local function lamp(k, s, t)
    k:post(0,0,0,0.18,0.6,iron)
    k:post(0,0.6,0,0.105,5.9,iron,0.07)
    k:rod(0,5.7,0, 0,6.55,2.4*t,0.06,iron)
    k:box(0,6.55,1.6*t,0.13,0.12,3.2,iron)
    k:box(0,6.53,3.4*t,0.41,0.21,0.98,iron)
    k:box(0,6.41,3.4*t,0.36,0.05,0.84,0x18ffd7a3)
    if s ~= t then return end
    k:box(3.55*s,5.9,0,7.1,0.12,0.12,iron)
    k:rod(0,4.76,0,2.3*s,5.9,0,0.07,iron)
    k:box(4.5*s,5.27,0,0.47,1.25,0.38,M.iron+0x98621d)
    k:box(4.5*s,5.27,-0.2*t,0.4,1.16,0.06,iron)
    for i = -1, 1 do
        local y = 5.27+i*0.37
        k:rod(4.5*s,y,-0.21*t,4.5*s,y,-0.26*t,0.13,i==1 and 0x01df3819 or 0x242822,8)
        k:box(4.5*s,y+0.15,-0.32*t,0.32,0.032,0.23,iron)
    end
end

-- Local u runs from the crossing to the middle of the block, v from the centreline to the curb.
local function lane(k, s, t, seed, arcade, cuts, apron)
    k:box(27*s,Walk.road-0.09,3*t,42,0.18,6,asphalt)
    if cuts then Walk.draw(k,s,t,seed,cuts,apron) end
    if k.detail == 3 or arcade then return end
    k:box(30*s,0.034,0.156*t,36,0.007,0.105,M.chalk+0xbf913b)
    k:box(30*s,0.035,5.59*t,36,0.008,0.094,chalk)
    for i = 0, 4 do k:box(8.7*s,0.036,(0.63+i*1.14)*t,3.25,0.01,0.54,chalk) end
    if k.detail > 1 then return end
    for i = 1, 4 do
        k:box((i*8+9)*s,0.034,4.34*t,3.9,0.008,0.09,chalk)
    end
    if not cuts or #cuts>1 then return end
    local u = 16+seed%26
    k:post(u*s,0.03,3.4*t,0.42,0.012,iron,nil,12)
    if k.detail > 0 then return end
    k:post(u*s,0.04,3.4*t,0.34,0.006,0x50504a,nil,12)
    for i = -2, 2 do k:box(u*s,0.048,3.4*t+i*0.09,0.49,0.003,0.023,iron) end
    if seed%5==1 then repairs.teerflicken(k:at((20+seed%16)*s,0.032,1.7*t,seed%20)) end
    spills.oelhaut(k:at((26+seed%18)*s,0.031,5.05*t,seed))
    k:box(16*s,0.036,5.77*t,1.04,0.01,0.38,iron)
    for i = -4, 4 do k:box(16*s+i*0.11,0.043,5.77*t,0.05,0.01,0.34,0x181b1c) end
end

function Street.draw(g, cell, detail)
    if not cell.junction then return end
    local s, t = cell.sx, cell.sz
    local origin = {x=cell.x+24*s,y=0,z=cell.z+24*t,yaw=0}
    local k = Frame.new(g,detail == 3 and horizon or cell,origin,detail)
    local seed = cell.variant or 0
    k:box(-3*s,Walk.road-0.09,-3*t,6,0.18,6,asphalt)
    local walk = Walk.at(cell.x,cell.z)
    local arcade = origin.z == 12168 and (math.abs(cell.x-216)<96 or math.abs(cell.x-600)<96)
    local apron = walk and walk.apron and (cell.grit and M.pavers+0x615951 or M.flags+0x66645e)
    if walk and walk.gate then
        if walk.row then Walk.gate(k,-s,-t,walk.gate)
        else Walk.gate(k:at(0,0,0,90),t,-s,walk.gate) end
    elseif walk then
        Walk.corner(k,-s,-t)
    end
    if cell.eastWest then lane(k,-s,-t,seed,arcade,walk and walk.row,apron) end
    if cell.northSouth then lane(k:at(0,0,0,90),t,-s,seed+7,false,walk and walk.column,apron) end
    if not cell.lamp or detail >= 3 then return end
    lamp(k:at(-7*s,0,-7*t),s,t)
    if not cell.grit or detail > 1 then return end
    yard.hoftonne(k:at(-38.5*s,0.15,-7.3*t,seed%32))
    junk[seed%#junk+1](k:at(-37.45*s,0.15,-7.3*t,t==1 and 0 or 180))
    if detail == 0 then
        for i = 1, 5 do
            litter[(seed+i)%#litter+1](k:at(-(13+(seed*i)%23)*s,0.153,-(6.7+i%3*0.55)*t,seed*i))
        end
    end
end

function Street.lights(renderer, cell, power)
    if power <= 0 or not cell.lamp then return end
    renderer:light(cell.lamp.x,6.28,cell.lamp.z+3.4*cell.sz,12,0xffbb78,power*1.38,true)
end

return Street
