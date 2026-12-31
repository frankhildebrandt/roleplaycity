local Seating = require("games.linden.scenery.city.seating")
local Seats = require("games.linden.seats")
local M = require("games.linden.scenery.materials")
local tailored = require("games.linden.klint.furniture.coat")
local folded = require("games.linden.klint.furniture.folded")
local iron, zinc = M.iron+0x303636, M.iron+0x7d817c
local oak, cream = M.planks+0x76513a, 0xd7c5a5
local fabrics = {0x673230,0x354651,0x877254,0x413b36,0x3e564e,0xb19a76,0x87523b}
local rail = {y=1.865,reach=1.83,radius=0.032}

-- Both slopes face the sky. The sewn edge hangs below the frame at either side.
local function canvas(k,width,tint)
    local step = width/9
    for i = -4,4 do
        local x = i*step
        local color = i%2==0 and tint or cream
        for s = -1,1,2 do
            local a,b,z = x-step/2*s,x+step/2*s,0.54*s
            k:tri(a,2.38,0,a,2.16,z,b,2.16,z,color)
            k:tri(a,2.38,0,b,2.16,z,b,2.38,0,color)
            k:tri(a,2.38,0,b,2.16,z,a,2.16,z,color)
            k:tri(a,2.38,0,b,2.38,0,b,2.16,z,color)
            k:hem(2.16, function() k:box(x,2.074,z,step,0.18,0.029,color) end)
        end
    end
    for s = -1,1,2 do
        local x = s*(width/2-0.18)
        k:box(x,1.19,0,0.055,2.38,0.055,iron)
        k:bevel(x,0.07,0,0.24,0.14,0.93,iron,0.023)
        if k.detail < 2 then
            for t = -1,1,2 do k:rod(x,1.89,0,x,2.13,t*0.52,0.021,zinc) end
        end
    end
end

-- Every other coat turns its lapels to the road.
local function facing(seed)
    return seed%2==0 and 1 or -1
end

-- From afar three boxes keep the outline of a coat on its hanger. The collar opens on the side it has up close.
local function coat(k,seed)
    local cloth = M.wool+fabrics[seed%#fabrics+1]
    local hem = 0.46+seed%5*0.073
    k:box(0,(hem+1.66)/2,0,0.397,1.66-hem,0.118,cloth)
    for s = -1,1,2 do
        k:box(s*0.224,1.283,0,0.116,0.601,0.111,cloth)
    end
    k:rod(0,1.64,0,0,1.863,0,0.011,zinc)
    if k.detail > 1 then return end
    for s = -1,1,2 do k:rod(s*0.255,1.565,0,0,1.741,0,0.019,oak) end
    local s = facing(seed)
    k:tri(0,1.416,s*0.064,0.103*s,1.661,s*0.064,-0.103*s,1.661,s*0.064,cream)
end

-- The colour in which the layers of a pile merge from across the street.
local function blend(colors)
    local mixed = 0
    for shift = 0,2 do
        local unit,sum = 256^shift,0
        for _,color in ipairs(colors) do sum = sum+math.floor(color/unit)%256 end
        mixed = mixed+math.floor(sum/#colors+0.5)*unit
    end
    return mixed
end

-- Four walls and a lid. The underside stays open because the block always stands on something.
local function block(k,y,w,h,d,lid,side)
    local top = y+h
    for s = -1,1,2 do
        local x,z = s*w/2,s*d/2
        k:tri(-x,y,z, x,y,z, x,top,z,side)
        k:tri(-x,y,z, x,top,z, -x,top,z,side)
        k:tri(x,y,z, x,y,-z, x,top,-z,side)
        k:tri(x,y,z, x,top,-z, x,top,z,side)
        k:tri(x,top,z, x,top,-z, -x,top,-z,lid)
    end
end

-- Each garment rests on the one below. Small differences keep the piles from looking cast.
-- One detail level farther out a single block keeps their height, so the stock stays on the shelf.
local function pile(k,seed,count)
    local base,colors = 0.195,{}
    local y = base
    for j = 1,count do
        local n = seed+j*3
        local h = 0.059+n%4*0.004
        colors[j] = fabrics[(seed+j)%#fabrics+1]
        if k.detail == 0 then
            folded(k:at((n%5-2)*0.004,y,(n%3-1)*0.006,(n%7-3)*1.1),colors[j],0.462+n%4*0.009,h,0.391+n%3*0.012)
        end
        y = y+h-0.001
    end
    if k.detail > 0 then
        block(k,base,0.475,y+0.001-base,0.403,M.wool+colors[count],M.wool+blend(colors))
    end
end

-- The piles turn against the coats above them, so both sides of the stand show folded fronts.
local function clothing(k,item)
    canvas(k,3.98,fabrics[item.seed%4+1])
    k:rod(-rail.reach,rail.y,0,rail.reach,rail.y,0,rail.radius,zinc,k.detail==0 and 8 or nil)
    for i = -2,2 do
        local seed,yaw = item.seed+i,7*(i%3)-6
        if k.detail > 0 then
            coat(k:at(i*0.612,0,0,yaw),seed)
        else
            tailored(k:at(i*0.612,0,0,yaw+90-90*facing(seed)),fabrics[seed%#fabrics+1],seed,rail)
        end
        if k.detail < 2 then pile(k:at(i*0.61,0,0,90+90*facing(seed)),seed,2+i%2) end
    end
    if k.detail < 2 then k:bevel(0,0.144,0,3.46,0.104,0.653,oak,0.013) end
end

local function cafe(k,item)
    local color = item.trim or fabrics[item.seed%5+1]
    canvas(k,3.21,color)
    k:post(0,0,0,0.26,0.067,iron)
    k:post(0,0.058,0,0.057,0.61,zinc)
    k:post(0,0.666,0,0.425,0.082,oak,nil,12)
    for s = -1,1,2 do
        Seating.folding(k:at(s*Seats.chairOffset,0,0,90*s),color)
        if k.detail == 0 then
            k:post(s*0.24,0.75,0,0.098,0.012,cream)
            k:post(s*0.24,0.762,0,0.044,0.081,cream,0.063)
            k:post(s*0.24,0.844,0,0.053,0.004,0x352418)
            k:loop(s*0.307,0.811,0,0.027,0.027,0.008,cream,true,7)
        end
    end
end

return {
    clothing = {3.98,1.11,2.38,brittle=45,draw=clothing},
    cafe = {3.21,1.11,2.38,brittle=45,draw=cafe,seat=Seats.chairOffset},
}
