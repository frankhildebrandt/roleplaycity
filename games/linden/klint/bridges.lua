local Plan = require("games.linden.klint.plan")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Bridges = {}
local iron, rust, curb = M.iron+0x303736, M.iron+0x643e32, M.concrete+0x655f57
local paint, road = M.chalk+0xbd8b44, M.asphalt+0x33363a
local horizon = {x=0, z=0}

-- Split at tile boundaries so the deck and cables stream in step with the shore.
function Bridges.populate(cell)
    for _, b in ipairs(Plan.bridges) do
        local x, z = cell.x-b.x, cell.z-b.z
        if math.abs(x) < 96 and math.abs(z) == 24 then
            local side = z/24
            if side == 1 then cell.bridge = b end
            cell.solids[#cell.solids+1] = {
                x=cell.x-(math.abs(x)==72 and x/9 or 0), z=b.z+side*7.64,
                w=math.abs(x)==72 and 32 or 48, d=0.56, h=1.36,
            }
            if b.kind == "cable" then
                cell.solids[#cell.solids+1] = {x=b.x+(x<0 and -48 or 48), z=b.z+side*8.6, w=4, d=2.8, h=37}
            end
        end
    end
end

local function pylon(k, x, color)
    for s = -1, 1, 2 do
        local z = s*8.6
        k:box(x,-3.9,z, 6,9,4.6, curb)
        k:box(x,9,z, 4,18,2.8, color)
        k:box(x,26,z, 3.2,20,2.2, color)
        k:box(x,36,z, 3.7,1.3,2.7, iron)
        k:box(x,36.9,z, 0.4,0.5,0.4, 0x01ff4923)
        if k.detail < 3 then
            for u = -1, 1, 2 do
                k:box(x+1.6*u,18,z, 0.24,36,2.6, iron)
                k:rod(x,8,z,x,12,z-3*s,0.37,iron)
            end
        end
    end
    for _, y in ipairs({12,29,34}) do k:box(x,y,0, 2.8,1.6,17.2, color) end
    for s = -1, 1, 2 do k:rod(x,29,7*s,x,34,-7*s,0.36,iron) end
end

local function height(x, kind)
    if kind == "arch" then return 1.2+20*(1-(x/80)^2) end
    if kind == "truss" then return 8+7*math.max(0,1-math.abs(math.abs(x)-40)/30) end
    if math.abs(x) <= 48 then return 7+28*(x/48)^2 end
    return 35-1.04*(math.abs(x)-48)
end

local function span(k, b, x, z, color)
    local truss = b.kind == "truss"
    local a, c = height(x,b.kind), height(x+4,b.kind)
    local r = b.kind == "cable" and 0.24 or 0.51
    k:rod(x,a,z, x+4,c,z, r,color,6)
    if truss then
        local even = x%8 == 0
        k:rod(x,even and 1 or a,z,x+4,even and c or 1,z,0.23,color)
        if even and z > 0 then k:box(x,a,0,0.45,0.68,15.2,iron) end
    else
        k:rod(x,0,z,x,a,z,0.086,iron)
    end
end

function Bridges.draw(g, cell, detail)
    local b = cell.bridge
    if not b then return end
    local k = Frame.new(g,detail == 3 and horizon or cell,{x=b.x,y=0,z=b.z,yaw=0},detail)
    local offset = cell.x-b.x
    local left, right = math.max(-80,offset-24), math.min(80,offset+24)
    local mid, width = (left+right)/2, right-left
    local color = b.x == 24 and rust or M.iron+0x405253
    if math.abs(offset) == 72 then
        local sign = offset/72
        k:box(85*sign,-0.06,0,10,0.18,12,road)
        for s = -1, 1, 2 do k:box(85*sign,0.02,s*7,10,0.18,2,curb) end
    end
    k:box(mid,-0.62,0,width,1.28,16,iron)
    k:box(mid,0,0,width,0.068,12,road)
    if b.kind == "cable" and math.abs(offset)==24 then pylon(k,2*offset,color) end
    if b.kind == "truss" and math.abs(offset)==24 then k:box(offset*5/3,-5,0,4,8,15,curb) end
    for s = -1, 1, 2 do
        local z = s*7.64
        k:box(mid,0.02,s*7,width,0.18,2,curb)
        k:box(mid,-0.22,z,width,1.36,0.6,color)
        k:box(mid,1.25,z,width,0.13,0.17,iron)
        for x = left, right-4, 4 do
            span(k,b,x,z,color)
            if detail < 3 then
                k:box(x,0.85,z,0.15,0.85,0.14,iron)
                k:box(x+2,0.81,z,4,0.08,0.09,iron)
                k:box(x+2,-1.02,0,0.24,1.72,16.3,iron)
            end
        end
        if detail < 3 then
            k:box(mid,0.04,0.16*s,width,0.01,0.1,paint)
            k:box(mid,0.04,5.48*s,width,0.01,0.1,M.chalk+0xbdb9ad)
        end
    end
end

return Bridges
