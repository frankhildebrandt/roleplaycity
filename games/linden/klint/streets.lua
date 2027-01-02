local Plan = require("games.linden.klint.plan")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local repairs = require("games.linden.scenery.traces.models.repairs")
local Grime = require("games.linden.klint.grime")
local bulk = require("games.linden.scenery.traces.models.bulk")
local yard = require("games.linden.scenery.traces.models.yard")
local Walk = require("games.linden.klint.sidewalk")
local Signals = require("games.linden.klint.signals")
local signalBase = require("games.linden.klint.signal_base")
local Stop = require("games.linden.klint.lanes.stop")
local Profile = require("games.linden.klint.lanes.profile")
local Street = {}
local iron, asphalt, fresh = M.iron+0x343936, Walk.asphalt, M.road+0x3f3e3c
local Markings = require("games.linden.klint.markings")
local doorstep = require("games.linden.klint.homes.doorstep")
local midblock = require("games.linden.klint.streets.midblock")
local horizon = {x=0,z=0}
local disc = {1,1,1,1,1,1,1,1,1,1,1,1}
local junk = {bulk.matratze,bulk.waschmaschine,bulk.schublade,bulk.roehrenfernseher,bulk.stuhlbruch}

-- A waste barrel and whatever somebody has left beside it.
local refuse = {1.8,0.85,1.4,draw=function(k,item)
    yard.hoftonne(k:at(-0.5*item.side,0,0,item.seed%32))
    junk[item.seed%#junk+1](k:at(0.55*item.side,0,0,item.turn))
end}
local signpost = {0.12,0.12,2.9,draw=function(k) Stop.draw(k,true) end}

-- Only the inbound lane ending at a park gate has to stop. Local +X faces its driver.
local function parkStop(cell,post)
    local s,t = cell.sx,cell.sz
    local across = s~=t
    local far = Walk.at(cell.x+(across and 48*s or 0),cell.z+(across and 0 or 48*t))
    if not far or not far.gate then return end
    local u,v = Profile.stop,Profile.furniture
    if not across then u,v=v,u end
    local p = post(u,v,0.12,0.12,2.9)
    p.c,p.s = across and -s or 0,across and 0 or t
    p.yaw,p.model,p.brittle = math.atan2(p.s,p.c),signpost,45
    return p
end

-- Each tile owns one quadrant of a junction, including the waterfront halves without buildings.
function Street.populate(cell)
    local x, z = cell.x, cell.z
    local sx, sz = Plan.quadrant(x,z)
    cell.sx, cell.sz = sx, sz
    local a, b = x+24*sx, z+24*sz
    local lanes = Walk.lanes(x,z)
    if not lanes then return end
    cell.junction,cell.eastWest,cell.northSouth = true,lanes.row,lanes.column
    if lanes.row then cell.rowPaint = Markings.arm(a,b,-sx,0) end
    if lanes.column then cell.columnPaint = Markings.arm(a,b,0,-sz) end
    local function post(u,v,w,d,h)
        local box = {x=a-u*sx, z=b-v*sz, w=w, d=d, h=h}
        cell.solids[#cell.solids+1] = box
        return box
    end
    cell.signal = Signals.at(x,z)
    local block = Plan.block(x,z)
    if cell.signal or block and cell.style~="park" then cell.lamp = post(Profile.lamp,Profile.lamp,0.38,0.38,6.6) end
    if not block then return end
    cell.variant = math.floor(math.abs(math.sin(x*0.73 + z*0.41))*99991)
    if cell.style=="park" then return end
    cell.sideLamp = midblock(cell)
    cell.solids[#cell.solids+1] = cell.sideLamp
    cell.stopSign = parkStop(cell,post)
    cell.fuel = Walk.at(x,z).fuel
    cell.grit = not cell.fuel and (cell.style == "estate" or cell.style == "tenement" or cell.style == "mill")
        and not doorstep(a-38*sx,b-Profile.lamp*sz,1.8,0.85)
    if cell.grit then
        cell.grit = post(38,Profile.lamp,1.8,0.85,1.4)
        cell.grit.y,cell.grit.yaw,cell.grit.model,cell.grit.brittle = 0.15,0,refuse,55
        cell.grit.side,cell.grit.turn,cell.grit.seed = sx,sz==1 and 0 or 180,cell.variant
    end
    cell.plumes = {}
    local function steam(px, pz)
        cell.plumes[#cell.plumes+1] = {x=px, y=0.05, z=pz, color=0xf1f3f4, power=0.42, width=0.7}
    end
    if cell.variant%4 == 0 then steam(a-(16+cell.variant%26)*sx, b-3.4*sz) end
    if cell.variant%5 == 0 then steam(a-3.4*sx, b-(16+(cell.variant+7)%26)*sz) end
end

-- The light and the signal arm project over perpendicular streets.
local function lamp(k, signal)
    local close = signal and k.detail == 0
    if close then signalBase(k,signal) else k:post(0,0,0,0.18,0.6,iron,nil,k.detail==2 and 4 or nil) end
    k:post(0,0.6,0,0.105,5.9,iron,0.07,close and 12 or k.detail==2 and 4 or 8)
    if k.detail < 2 then k:rod(0,5.7,0, 0,6.55,2.4,0.06,iron) end
    k:box(0,6.55,1.6,0.13,0.12,3.2,iron)
    k:box(0,6.53,3.4,0.41,0.21,0.98,iron)
    k:box(0,6.41,3.4,0.36,0.05,0.84,0x18ffd7a3)
    if signal then Signals.draw(k,signal) end
end

-- Local u runs from the crossing to the middle of the block, v from the centreline to the curb.
local function lane(k, s, t, seed, arcade, cuts, apron, cell, spans)
    local style = cell.freight and "freight" or cell.style
    local road = Profile.road
    k:box((48+road)/2*s,Walk.road-0.09,road/2*t,48-road,0.18,road,asphalt)
    if cuts then Walk.draw(k,s,t,seed,cuts,apron,style) end
    if k.detail == 3 then return end
    Markings.draw(k,s,t,cuts,arcade,spans,cell.signal or cell.stopSign)
    if k.detail > 1 or arcade or not cuts or #cuts>1 then return end
    local u = 16+seed%26
    Paint.sheet(k,u*s,0.041,3.4*t,1.24,1.18,fresh)
    k:post(u*s,0.03,3.4*t,0.42,0.012,iron,nil,12)
    if k.detail > 0 then return end
    Paint.spot(k,u*s,0.046,3.4*t,0.34,0.34,0x50504a,disc)
    for i = -2, 2 do Paint.sheet(k,u*s,0.0495,3.4*t+i*0.09,0.49,0.023,iron) end
    if seed%5==1 then repairs.teerflicken(k:at((20+seed%16)*s,0.032,1.7*t,seed%20)) end
    Grime.street(k,s,t,seed,style,cuts[1][2])
    local drain = (road-0.23)*t
    k:box(16*s,0.0385,drain,1.04,0.015,0.38,iron)
    for i = -4, 4 do Paint.sheet(k,16*s+i*0.11,0.048,drain,0.05,0.34,0x181b1c) end
end

function Street.draw(g, cell, detail)
    if not cell.junction then return end
    local s, t = cell.sx, cell.sz
    local origin = {x=cell.x+24*s,y=0,z=cell.z+24*t,yaw=0}
    local k = Frame.new(g,detail == 3 and horizon or cell,origin,detail)
    local seed = cell.variant or 0
    local road,kerb = Profile.road,Profile.lamp
    k:box(-road/2*s,Walk.road-0.09,-road/2*t,road,0.18,road,asphalt)
    local walk = Walk.at(cell.x,cell.z)
    local arcade = origin.z == 12168 and (math.abs(cell.x-216)<96 or math.abs(cell.x-600)<96)
    local apron = walk and walk.apron and (cell.grit and M.pavers+0x615951 or M.flags+0x66645e)
    if walk and walk.gate then
        if walk.row then Walk.gate(k,-s,-t,walk.gate)
        else Walk.gate(k:at(0,0,0,90),t,-s,walk.gate) end
    elseif walk then
        Walk.corner(k,-s,-t)
    end
    if cell.eastWest then lane(k,-s,-t,seed,arcade,walk and walk.row,apron,cell,cell.rowPaint) end
    if cell.northSouth then lane(k:at(0,0,0,90),t,-s,seed+7,false,walk and walk.column,apron,cell,cell.columnPaint) end
    if apron and detail<3 then Walk.flanks(k,-s,-t,walk.flanks,apron) end
    if not cell.lamp or detail >= 3 then return end
    local turn = cell.signal and math.deg(cell.signal.yaw) or t==1 and 0 or 180
    lamp(k:at(-kerb*s,0,-kerb*t,turn),cell.signal)
    local side = cell.sideLamp
    if side then lamp(k:at(side.x-origin.x,0,side.z-origin.z,90*s)) end
    local stop = cell.stopSign
    if stop and not stop.fallen then Stop.draw(k:at(stop.x-origin.x,0,stop.z-origin.z,math.deg(stop.yaw)),true) end
    if not cell.grit or detail > 1 then return end
    if not cell.grit.fallen then refuse.draw(k:at(-38*s,0.15,-kerb*t),cell.grit) end
    if detail == 0 then Grime.bin(k,-s,-t,seed) end
end

function Street.label(fonts,cell)
    Signals.label(fonts,cell.signal)
    if cell.stopSign and not cell.stopSign.fallen then Stop.label(fonts,cell.stopSign) end
end

function Street.lights(renderer, cell, power)
    if power <= 0 or not cell.lamp then return end
    local function shine(post,dx,dz,radius,strength)
        renderer:light(post.x+3.4*dx,6.28,post.z+3.4*dz,radius,0xffbb78,power*strength,true)
    end
    local signal = cell.signal
    shine(cell.lamp,signal and signal.s or 0,signal and signal.c or cell.sz,12,1.38)
    if cell.sideLamp then shine(cell.sideLamp,cell.sx,0,9,2.14) end
end

return Street
