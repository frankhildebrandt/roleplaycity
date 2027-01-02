local Kit = require("games.linden.scenery.buildings.kit")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Wall = require("games.linden.scenery.buildings.wall")
local Slab = require("games.linden.klint.homes.facade.slab")
local Drain = require("games.linden.klint.houses.drain")
local windows = require("games.linden.klint.houses.windows")
local roof = require("games.linden.klint.houses.roofs")
local Sides = require("games.linden.klint.community.sides")
local M = require("games.linden.scenery.materials")
local Shell = {}
local plaster,stone,brass = M.plaster+0xefe3cc,M.concrete+0xbba88d,0xc3a36a
-- The 2.06 m frame leaves 22 cm at either end of the narrowest 2.5 m wing.
local reveal = 0.21

-- The street wall is split at the two sliding leaves. All other bays are fixed.
function Shell.fit(b)
    local half,h,d = b.half,b.height,b.depth
    local trim = b.design.trim
    b:door(1,0,0,2.4,0,"entry")
    b:solid(0,(h+2.45)/2,0,2.4,h-2.45,0.2)
    for s=-1,1,2 do
        b:solid(s*(half+1.2)/2,h/2,0,half-1.2,h,0.2)
        b:box(s*1.27,1.25,0,0.14,2.5,0.35,trim)
        b:box(s*(half-0.045),h/2,-d/2,0.09,h,d,plaster)
        b:box(s*(half-0.11),0.14,-d/2,0.055,0.28,d,trim)
        b:box(s*(half-0.11),h-0.24,-d/2,0.1,0.24,d,brass)
    end
    b:box(0,2.52,0,2.6,0.14,0.39,trim)
    b:box(0,h/2,-d+0.045,2*half,h,0.09,plaster)
    b:box(0,-0.06,-d/2,2*half,0.12,d,b.design.floor)
    b:box(0,h+0.08,-d/2,2*half,0.16,d,plaster)
    b:light(0,2.85,1.18,5,0xffdb9c,0.88)
    b:light(0,3,-2.4,5.9,0xffe6bf,0.87)
end

-- Retain the original upper flats and side wings, with a hollow volume only inside the venue.
function Shell.envelope(cell,b,site)
    local half,d,h = site.half,site.depth,site.height+site.y
    local function fill(x,z,w,depth,bottom)
        table.insert(cell.solids,{x=b.x+x,y=bottom,z=site.z+z,w=w,d=depth,h=b.h-bottom,volume=true})
    end
    fill(0,-(b.d+d)/2,b.w,b.d-d,0)
    fill(0,-d/2,2*half,d,h)
    local wing = b.w/2-half
    fill(half+wing/2,-d/2,wing,d,0)
    -- The left wing may hold the hall of the flats upstairs. Only the rest beside the shop stays solid.
    if b.homes then wing = wing-b.homes.hall-0.12 end
    fill(-half-wing/2,-d/2,wing,d,0)
end

-- Shift the city's normal window courses up by one storey over the double-height halls.
local function flats(k,b,rise,color)
    local delta = rise-4.12
    local block = setmetatable({x=k.x,z=k.z-b.d/2,y=k.y+delta,h=b.h-k.y-delta},{__index=b})
    local kit = Kit.new(k.g,block,k.detail)
    -- Keep the outlet at street level. The stair hall on the left retains its recessed wall.
    if k.detail==0 then
        kit.drainFloor = -delta
        if not b.homes or Drain.position(b)>0 then kit.drainInset=reveal/2 end
    end
    local w,d,top = b.w-0.24,b.d-0.24,block.h-0.39
    for s=-1,1,2 do
        local front = Wall.new(kit,w,s*d/2,color)
        local side = Wall.new(Frame.turn(kit),d,s*w/2,color)
        front.bottom,side.bottom = 4.12,4.12
        windows(front,block,4.12,top)
        windows(side,block,4.12,top,true)
    end
    if b.homes then Slab.draw(kit,b.homes,b.homes.top,0,top+0.18,0,b.w,0.39,b.d,M.roof+0x434844)
    else
        kit:box(0,top+0.195,0,b.w,0.39,b.d,M.roof+0x434844)
        roof(kit,block,color)
    end
end

-- Projecting stone ends before the pipe. This is how much a piece of this width loses there.
local function cut(wing,edge,width)
    return edge>0 and math.max(0,(width-wing)/2+edge) or 0
end

function Shell.draw(k,cell,b,site)
    local h,half = site.height,site.half
    local skin,trim = site.design.skin,site.design.trim
    local stone = site.design.stone or stone
    flats(k,b,h+0.2,skin)
    if b.homes and k.detail<3 then Slab.draw(k,b.homes,1,0,h+0.05,-b.d/2,b.w+0.35,0.26,b.d+0.35,stone,-b.d/2)
    else k:box(0,h+0.1,-b.d/2,b.w+0.35,0.26,b.d+0.35,stone) end
    if k.detail>2 then
        k:box(0,h/2-0.2,-b.d/2,b.w,h+0.4,b.d,skin)
        k:box(0,h*0.43,0.08,half*1.88,h*0.8,0.21,trim)
        return Sides.draw(k,cell,b,site)
    end
    local wing = b.w/2-half
    local left = b.homes and -b.homes.above or -b.w/2
    k:box((left+b.w/2)/2,h/2-0.2,-(site.depth+b.d)/2,b.w/2-left,h+0.4,b.d-site.depth,skin)
    if b.homes then k:box(-half,h/2,0.1,0.36,h,0.45,stone) end
    for s=b.homes and 1 or -1,1,2 do
        local x = s*(half+wing/2)
        local edge = s*Drain.position(b)>0 and reveal or 0
        local sill,hood = cut(wing,edge,2.3),cut(wing,edge,2.72)
        k:box(x,h/2-0.2,-site.depth/2,wing,h+0.4,site.depth,skin)
        k:box(x-s*edge/2,0.28,0.06,wing-edge,0.56,0.18,stone)
        k:box(x,1.79,0.13,2.06,2.3,0.22,trim)
        k:box(x,1.85,0.25,1.78,1.96,0.06,M.glass+0x354543)
        k:box(x,1.85,0.3,0.075,1.94,0.07,brass)
        k:box(x,2.42,0.3,1.76,0.06,0.07,brass)
        k:box(x-s*sill/2,0.76,0.2,2.3-sill,0.13,0.42,stone)
        k:box(x-s*hood/2,3.04,0.51,2.72-hood,0.21,1.35,stone)
        -- On narrow wings the case fits on the pilaster. Elsewhere extend its back to the wall.
        if wing<2.8 then k:box(s*half,1.35,0.38,0.25,0.46,0.12,trim)
        else k:box(x+1.24,1.35,0.082,0.25,0.46,0.176,trim) end
        k:box(s*half,h/2,0.1,0.36,h,0.45,stone)
    end
    Sides.draw(k,cell,b,site)
end

return Shell
