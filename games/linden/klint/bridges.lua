local Plan = require("games.linden.klint.plan")
local Frame = require("games.linden.scenery.city.frame")
local Markings = require("games.linden.klint.markings")
local Line = require("games.linden.klint.lanes.line")
local M = require("games.linden.scenery.materials")
local Truss = require("games.linden.klint.truss")
local Aged = require("games.linden.klint.expressway.retaining.paint")
local half = require("games.linden.klint.lanes.profile").road
local Bridges = {asphalt=M.road+0x5f5d59}
local iron, rust, curb = M.iron+0x303736, M.iron+0x643e32, M.concrete+0x655f57
local road = require("games.linden.klint.sidewalk").asphalt
local horizon = {x=0, z=0}
local footing = {w=6,d=4.2}
local path,rail,tower = half+1,half+1.64,half+2.6
local bearing = 0.9

-- Continue the parapet across the approach slab wherever the span ends over water.
local function parapet(b,offset)
    local left,right = math.max(-80,offset-24),math.min(80,offset+24)
    if math.abs(offset)==72 then
        local sign = offset/72
        local x = b.x+80*sign
        if math.min(Plan.shore(x,b.z-half-2),Plan.shore(x,b.z+half+2))<0 then
            if sign<0 then left=-84 else right=84 end
        end
    end
    return (left+right)/2,right-left
end

-- Split at tile boundaries so the deck and cables stream in step with the shore.
function Bridges.populate(cell)
    for _, b in ipairs(Plan.bridges) do
        local x, z = cell.x-b.x, cell.z-b.z
        if math.abs(x) < 96 and math.abs(z) == 24 then
            local side = z/24
            if side == 1 then cell.bridge = b end
            local mid,width = parapet(b,x)
            cell.solids[#cell.solids+1] = {
                x=b.x+mid, z=b.z+side*rail, w=width, d=0.6, h=1.36,
            }
            if b.kind == "truss" and math.abs(x) == 72 then
                cell.solids[#cell.solids+1] = {x=b.x+x*10/9, z=b.z+side*rail, w=bearing, d=0.64, h=bearing}
            end
            if b.kind == "cable" then
                local px,pz = b.x+(x<0 and -48 or 48),b.z+side*tower
                cell.solids[#cell.solids+1] = {x=px, z=pz, w=4, d=2.8, h=37}
                cell.solids[#cell.solids+1] = {x=px,y=-8.4,z=pz,w=footing.w,d=footing.d,h=9,volume=true}
            end
        end
    end
end

local function pylon(k, x, color)
    for s = -1, 1, 2 do
        local z = s*tower
        k:box(x,-3.9,z, footing.w,9,footing.d, curb)
        k:box(x,9,z, 4,18,2.8, color)
        k:box(x,26,z, 3.2,20,2.2, color)
        k:box(x,36,z, 3.7,1.3,2.7, iron)
        k:box(x,36.9,z, 0.4,0.5,0.4, 0x01ff4923)
        if k.detail < 3 then
            for u = -1, 1, 2 do
                k:box(x+1.6*u,17.92,z, 0.24,35.8,2.6, iron)
            end
            k:rod(x,8,z,x,12,z-3*s,0.37,iron)
        end
    end
    for _, y in ipairs({12,29,34}) do k:box(x,y,0, 2.8,1.6,2*tower, color) end
    for s = -1, 1, 2 do k:rod(x,29,path*s,x,34,-path*s,0.36,iron) end
end

local function height(x, kind)
    if kind == "arch" then return 1.2+20*(1-(x/80)^2) end
    if math.abs(x) <= 48 then return 7+28*(x/48)^2 end
    return 35-1.04*(math.abs(x)-48)
end

-- Painters never finish a bridge. Each panel keeps the shade of the year it was last reached.
local function span(k, b, x, z, color)
    local shade = math.floor(Aged.chance(b.x+math.floor(x/8),b.z+z,50)*4)
    color = color+shade*0x080907
    if b.kind == "truss" then return Truss.panel(k,x,z,color) end
    local a, c = height(x,b.kind), height(x+4,b.kind)
    k:rod(x,a,z, x+4,c,z, b.kind == "cable" and 0.24 or 0.51,color,6)
    k:rod(x,0,z,x,a,z,0.086,iron)
end

function Bridges.draw(g, cell, detail)
    local b = cell.bridge
    if not b then return end
    local k = Frame.new(g,detail == 3 and horizon or cell,{x=b.x,y=0,z=b.z,yaw=0},detail)
    local offset = cell.x-b.x
    local left, right = math.max(-80,offset-24), math.min(80,offset+24)
    local mid, width = (left+right)/2, right-left
    local center,length = parapet(b,offset)
    local color = b.x == 24 and rust or M.iron+0x405253
    if math.abs(offset) == 72 then
        local sign = offset/72
        local length = 16-half
        local x = (80+length/2)*sign
        k:box(x,-0.06,0,length,0.18,2*half,road)
        for s = -1, 1, 2 do
            k:box(x,0.02,s*path,length,0.18,2,curb)
            if b.kind == "truss" then k:box(80*sign,bearing/2,s*rail,bearing,bearing,0.64,curb) end
        end
        if detail<3 then
            local approach = k:at(96*sign,0,0)
            for s=-1,1,2 do Markings.crossing(approach,-sign,s,cell.signal) end
        end
    end
    -- Asphalt and sidewalks share the steel seat at -0.07. Their top faces match lanes/decks.lua.
    k:box(mid,-0.665,0,width,1.19,2*half+3.92,iron)
    k:box(mid,-0.018,0,width,0.104,2*half,Bridges.asphalt)
    if b.kind == "cable" and math.abs(offset)==24 then pylon(k,2*offset,color) end
    if b.kind == "truss" and math.abs(offset)==24 then k:box(offset*5/3,-5,0,4,8,2*half+3,curb) end
    for s = -1, 1, 2 do
        local z = s*rail
        k:box(mid,0.02,s*path,width,0.18,2,curb)
        k:box(center,0.285,z,length,0.35,0.6,color)
        k:box(center,1.25,z,length,0.13,0.17,iron)
        if length>width then
            k:box(82*offset/72,0.81,z,4,0.08,0.09,iron)
            k:box(84*offset/72,0.85,z,0.15,0.85,0.14,iron)
        end
        for x = left, right-4, 4 do
            span(k,b,x,z,color)
            if s==1 and b.kind=="truss" then Truss.strut(k,x,2*rail-0.08,iron) end
            if detail < 3 then
                k:box(x,0.85,z,0.15,0.85,0.14,iron)
                k:box(x+2,0.81,z,4,0.08,0.09,iron)
                if s==1 then k:box(x+2,-1.02,0,0.24,1.72,2*half+4.3,iron) end
            end
        end
        if detail < 3 then
            local a,b = math.max(-82,offset-24),math.min(82,offset+24)
            Line.draw(k,a,b,0.045,0.16*s,Line.yellow,"bridge",s==1 and -0.16 or -Line.rim,s==1 and Line.rim or 0.16)
            Line.draw(k,a,b,0.045,(half-0.52)*s,Line.white,"bridge",-Line.rim,Line.rim)
        end
    end
end

return Bridges
