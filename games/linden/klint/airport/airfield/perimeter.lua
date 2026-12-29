local M = require("games.linden.scenery.materials")
local concrete,iron = M.concrete+0x666560,M.iron+0x343b3c
local wire,rust = M.iron+0x505752,M.iron+0x6a4835

-- Clip each pair of diagonal wires to the same footing and top rail.
local function mesh(k,w)
    local step = k.detail == 0 and 0.213 or 0.51
    local r = k.detail == 0 and 0.009 or 0.018
    local n = math.floor((w/2+1.31)/step)
    for i = -n,n do
        local u = i*step
        local a,b = math.max(-w/2,u-1.31),math.min(w/2,u+1.31)
        for s = -1,1,2 do
            local y,v = 1.86+s*(a-u),1.86+s*(b-u)
            k:tri(a,y-r,0,b,v-r,0,b,v+r,0,wire)
            k:tri(a,y-r,0,b,v+r,0,a,y+r,0,wire)
            k:tri(a,y-r,0,b,v+r,0,b,v-r,0,wire)
            k:tri(a,y-r,0,a,y+r,0,b,v+r,0,wire)
        end
    end
end

local function fence(k,w)
    k:box(0,0.22,0,w,0.69,0.46,concrete)
    k:box(0,3.17,0,w,0.087,0.089,iron)
    local n = math.ceil(w/3.6)
    for i = 0,n-1 do
        local x = w*(i/n-0.5)
        k:box(x,1.81,0,0.107,2.94,0.12,iron)
        if k.detail < 2 then
            k:rod(x,3.16,0,x,3.72,-0.39,0.046,iron)
            k:box(x,0.65,0,0.178,0.26,0.182,rust)
        end
    end
    if k.detail == 3 then return end
    k:box(0,0.56,0,w,0.12,0.16,iron)
    k:box(0,1.88,0,w,0.045,0.055,wire)
    if k.detail > 1 then return end
    mesh(k,w)
    for i = 1,3 do k:box(0,3.17+i*0.18,-i*0.126,w,0.026,0.026,iron) end
    if k.detail == 0 then
        for i = 1,n do
            local x = w*(i/n-0.5)
            k:box(x,0.26,0,0.028,0.56,0.483,0x353837)
            if i%4 == 1 then k:rod(x-w/n,0.59,0.03,x,3.16,0.03,0.043,iron) end
        end
    end
end

-- The two northern runs terminate inside the terminal's corner columns.
return function(site)
    local function run(x,z,w,degrees)
        local a = math.rad(degrees)
        local n = math.ceil(w/24)
        for i = 1,n do
            local t = w*((i-0.5)/n-0.5)
            local u,v = x+t*math.cos(a),z-t*math.sin(a)
            site.part(fence,u,v,degrees,w/n)
            local horizontal = degrees%180 == 0
            site.solid(u,v,horizontal and w/n or 0.46,horizontal and 0.46 or w/n,3.73)
        end
    end
    run(-161,13056,418,0)
    run(176,13056,112,0)
    run(-69,13320,602,180)
    run(-370,13188,264,90)
    run(232,13188,264,-90)
end
