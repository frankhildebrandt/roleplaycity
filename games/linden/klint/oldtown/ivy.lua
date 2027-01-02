local M = require("games.linden.scenery.materials")
local Storeys = require("games.linden.klint.oldtown.storeys")
local leaves = M.palette(M.leaves,{0x3d5630,0x4c6538,0x5b7340,0x35492c})
-- The corner pier stands out from the wall, and the creeper grows over its edge.
local pier,relief,overhang = 0.42,0.25,-0.18
local crown = 3.8

local function roll(key)
    return (key*key*47+key*101)%65521%1000/1000
end

-- How far from the corner the gardener lets it grow: beside the windows only up to their frames, between the storeys further.
local function room(b,p)
    local count = math.max(2,math.floor(b.w/p.pitch))
    local beside = b.w/count*(1-p.width)/2
    return function(y)
        local ragged = (roll(b.seed+math.floor(y*6))-0.5)*0.24
        if y<crown then return pier+ragged end
        local i = math.max(2,math.min(b.floors,math.floor((y-crown)/3.1)+2))
        local middle,h = Storeys.window(b,p,i)
        local open = y>middle-h/2-0.24 and y<middle+h/2+0.1
        return open and beside+ragged or 1.9
    end
end

-- Gives points measured from the overgrown corner, on either side of the house. They follow the pier and then the wall.
local function surface(k,b,side,free)
    local edge,z = b.w/2,b.d/2
    return function(u,y,out)
        u = math.max(overhang,math.min(u,free(y)))
        return side*(edge-u),y,z+(u<pier and relief or 0.03)+out
    end
end

-- A cushion of leaves. Its uneven rim lies on the wall and its middle stands out.
local function cushion(k,at,side,key,c,corners)
    local x,y,z = at(c.u,c.y,c.depth)
    local turn = roll(key)*6.28
    local function rim(i)
        local a,r = turn+i*6.2832/corners,0.72+roll(key+7*(i%corners))*0.55
        return at(c.u-side*math.cos(a)*c.w*r,c.y+math.sin(a)*c.h*r,0.02)
    end
    local u,v,w = rim(0)
    for i=1,corners do
        local p,q,r = rim(i)
        k:tri(x,y,z,u,v,w,p,q,r,leaves[(key+i)%#leaves+1])
        u,v,w = p,q,r
    end
end

-- A single shoot climbs on from the crown. Its tufts get smaller towards the tip and point to either side.
local function shoot(k,at,side,key,u,y,top)
    local n = 5
    local step = (top-y)/n
    for i=1,n do
        local size = 0.3*(1-i/(n+1.5))
        local lean = (roll(key+i*3)-0.5)*0.34
        local a,b,c = at(u+side*size,y,0.05)
        local d,e,f = at(u-side*size,y+(roll(key+i)-0.5)*0.24,0.05)
        local g,h,l = at(u+lean,y+step*1.35,0.05+size*0.3)
        k:tri(a,b,c,d,e,f,g,h,l,leaves[(key+i)%#leaves+1])
        u,y = u+lean*0.7,y+step
    end
end

-- Place, half width, half height and depth of every cushion, from the ground to the second row of windows.
local heap = {
    {0.1,0.6,0.46,0.86,0.36},{0.2,1.45,0.38,0.88,0.28},{0.06,2.3,0.4,0.88,0.3},{0.18,3.15,0.38,0.88,0.28},
    {0.2,4,0.5,0.6,0.36},{0.8,4.05,0.6,0.46,0.24},{1.35,4.12,0.5,0.3,0.14},
    {0.3,4.85,0.52,0.62,0.3},{0.18,5.75,0.5,0.7,0.24},{0.3,6.8,0.52,0.6,0.2},{0.85,7.05,0.46,0.34,0.12},
}
local distant = {{0.12,1.9,0.4,2,0.12},{0.35,5,0.9,1.9,0.12}}

-- Creeper climbs the corner away from a side door. It is thickest on the pier and above the ground floor and ends in single
-- shoots. The third stage of detail keeps two cushions of the same outline.
return function(k,b,p)
    local seed = b.seed
    local side = seed%2==0 and -1 or 1
    local at = surface(k,b,side,room(b,p))
    local near = k.detail<2
    for i,c in ipairs(near and heap or distant) do
        local shift = near and roll(seed+i*31)*0.2-0.1 or 0
        cushion(k,at,side,seed+i*17,{u=c[1]+shift,y=c[2]+shift,w=c[3],h=c[4],depth=c[5]},near and 5 or 4)
    end
    if not near then return end
    local low,top = 6.9,math.min(b.h-0.5,9.4+seed%5*0.8)
    for i=0,3 do shoot(k,at,side,seed+i*41,0.04+i*0.2,low,low+(top-low)*(1-i*0.22)) end
end
