-- A harbour tug between two jobs. Local X runs from the stern to the bow, +Z faces the quay.
local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local Coast = require("games.linden.scenery.coast.frame")
local tyre = require("games.linden.klint.waterfront.tyre")
local Tug = {length=21}
local water = -3
local black, boot, bulwark = M.iron+0x1f2426, M.iron+0x6d3a2d, M.iron+0x2c3436
local house, trim, funnel = M.iron+0xd3cfbf, M.iron+0x7d3529, M.iron+0x2f4e57
local deck, pane, brass = M.iron+0x6a4a3b, M.glass+0x2f4148, M.iron+0xb98a2c
-- Length, half beam on deck, half beam at the water line and the height of the rail above the water.
local ribs = {
    {-10.2,1.9,1.5,1.5}, {-9.4,2.7,2.3,1.42}, {-6,3.15,2.9,1.35}, {0,3.25,3.05,1.45},
    {5,3,2.55,1.85}, {8.4,1.9,1.2,2.4}, {10.3,0.35,0.1,2.95},
}

local function quad(k,x,y,z,u,v,w,a,b,c,d,e,f,color)
    k:tri(x,y,z,u,v,w,a,b,c,color)
    k:tri(x,y,z,a,b,c,d,e,f,color)
end

-- Plates run from rib to rib. The inside of the bulwark shows above the deck.
local function hull(k)
    for i = 2,#ribs do
        local x,a,b,h = unpack(ribs[i-1])
        local u,c,d,j = unpack(ribs[i])
        local y,v = water+h,water+j
        local floor = water+0.95
        for s = -1,1,2 do
            local l,r = {x,a,b,y},{u,c,d,v}
            if s < 0 then l,r = r,l end
            local function band(lo,hi,p,q,color)
                quad(k,l[1],lo,s*l[p],r[1],lo,s*r[p],r[1],hi or r[4],s*r[q],l[1],hi or l[4],s*l[q],color)
            end
            band(water-1.3,water+0.16,3,3,boot)
            band(water+0.16,nil,3,2,black)
            quad(k,r[1],floor,s*r[2]*0.94,l[1],floor,s*l[2]*0.94,l[1],l[4],s*l[2],r[1],r[4],s*r[2],bulwark)
            k:rod(x,y,s*a,u,v,s*c,0.11,trim,k.detail == 0 and 7 or 4)
        end
        quad(k,x,floor,a*0.94,u,floor,c*0.94,u,floor,-c*0.94,x,floor,-a*0.94,deck)
    end
    local x,a,b,h = unpack(ribs[1])
    quad(k,x,water-1.3,-b,x,water-1.3,b,x,water+h,a,x,water+h,-a,black)
end

local function windows(k,x,y,z,w,d,h,nx,nz)
    k:box(x,y,z,w+0.05,h,d+0.05,pane)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        for i = 0,nx do k:box(x-w/2+i*w/nx,y,z+s*d/2,0.13,h+0.02,0.12,house) end
        for i = 1,nz-1 do k:box(x+s*w/2,y,z-d/2+i*d/nz,0.12,h+0.02,0.13,house) end
    end
end

local function cabin(k)
    local base = water+0.95
    k:box(0.6,base+1.1,0,8.4,2.2,3.9,house)
    k:box(0.6,base+2.25,0,8.9,0.14,4.4,trim)
    k:box(2.5,base+2.85,0,3.4,1.1,3.2,house)
    windows(k,2.5,base+3.95,0,3.4,3.2,1.1,3,3)
    k:box(2.5,base+4.57,0,4,0.16,3.8,trim)
    k:post(-1.7,base+2.3,0,0.62,2.9,funnel,0.55,k.detail == 0 and 16 or 7)
    k:post(-1.7,base+4.5,0,0.6,0.34,brass,0.58,k.detail == 0 and 16 or 7)
    k:post(1.4,base+4.6,0,0.08,3.1,house,0.05)
    if k.detail > 1 then return end
    k:box(1.4,base+6.6,0,0.08,0.08,1.7,house)
    k:box(1.4,base+7.75,0,0.16,0.18,0.16,0x01ffe3b5)
    for s = -1,1,2 do
        k:box(3.2,base+4.75,s*1.75,0.24,0.24,0.22,s == 1 and 0x015ce692 or 0x01fe443a)
        for i = -1,1 do k:rod(0.2+i*2.3,base+1.35,s*1.94,0.2+i*2.3,base+1.35,s*1.98,0.22,pane,10) end
        k:box(-2.9,base+1,s*1.96,0.72,1.8,0.06,trim)
    end
    if k.detail > 0 then return end
    for turn = 0,180,180 do
        local wall = k:at(0,0,0,turn)
        wall.cream,wall.red = C.cream,C.red
        Coast.lifeRing(wall,-0.5,base+1.55,2)
    end
end

-- The towing gear aft: an H bitt with the hawser faked down beside it.
local function gear(k)
    local base = water+0.95
    for s = -1,1,2 do k:post(-6.3,base,s*0.45,0.14,1.15,bulwark,0.14,k.detail == 0 and 10 or 5) end
    k:rod(-6.3,base+0.8,-0.85,-6.3,base+0.8,0.85,0.12,bulwark,6)
    if k.detail == 0 then
        for i = 0,3 do k:loop(-7.9,base+0.05+i*0.07,0.2,0.62-i*0.04,0.5-i*0.03,0.04,C.rope,false,12) end
        k:cord(0.04,C.rope,{-7.3,base+0.1,0.2, -6.8,base+0.3,0.3, -6.3,base+0.72,0.45})
    end
end

function Tug.draw(k,site)
    hull(k)
    cabin(k)
    if k.detail > 2 then return end
    for s = -1,1,2 do
        for i = -2,1 do tyre(k,i*2.6,water+0.75,s*3.42,water+1.3) end
    end
    k:rod(9.7,water+1.5,-0.7,9.7,water+1.5,0.7,0.5,M.wear+0x25282a,k.detail == 0 and 12 or 6)
    if k.detail > 1 then return end
    gear(k)
    for _,line in ipairs(site.lines) do
        k:cord(0.035,C.rope,{line.x*0.9,water+1.6,2.3, (line.x*0.9+line.u)/2,-0.75,(2.3+line.v)/2, line.u,0.32,line.v})
    end
end

function Tug.solids()
    return {{0,0,20.4,6.6,-4.4,3.1},{0.6,0,8.6,4,-2.1,2.4},{2.5,0,3.6,3.4,0.2,2.5},{-1.7,0,1.2,1.2,0.2,3}}
end

return Tug
