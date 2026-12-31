local M = require("games.linden.scenery.materials")
local Patina = require("games.linden.klint.quarters.patina")
local Paint = require("games.linden.scenery.traces.paint")

local function quad(k,a,b,c,d,colour)
    k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],colour)
    k:tri(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3],colour)
end

-- Taper the clay body from the foot to the lip, clipping all four corners.
local function course(x,y,w,d)
    local l,r,a,b = x-w,x+w,0.29-d,0.29+d
    local c = 0.045
    return {{l+c,y,b},{r-c,y,b},{r,y,b-c},{r,y,a+c},
        {r-c,y,a},{l+c,y,a},{l,y,a+c},{l,y,b-c}}
end

-- The back of the glazed rim catches even the shallow sill at 6 Chain Street.
local function trough(k,x,clay,maize)
    local foot = course(x,0.53,0.974,0.142)
    local body = course(x,0.55,0.998,0.165)
    local rim = course(x,0.797,1.06,0.205)
    for i=1,8 do
        local j = i%8+1
        quad(k,foot[i],foot[j],body[j],body[i],clay)
        quad(k,body[i],body[j],rim[j],rim[i],clay)
    end
    for i=2,7 do
        local a,b,c = foot[1],foot[i+1],foot[i]
        k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],clay)
    end
    k:bevel(x,0.84,0.2675,2.23,0.086,0.515,maize,0.024,0.016)
    Paint.sheet(k,x,0.888,0.2675,2.05,0.36,M.soil+0x493024)
end

-- The crack, water stains and bent wire all follow the inclined front face.
local function depth(y)
    return 0.455+(y-0.55)*0.04/0.247
end

local function surface(k)
    return {tri=function(_,x,y,z,u,v,w,a,b,c,colour)
        k:tri(x,y,depth(y)+z, u,v,depth(v)+w, a,b,depth(b)+c,colour)
    end}
end

-- Sweep one piece of wire from the buried left leg, over the split and back into the clay.
local bends = {
    {-0.074,-0.012,-1,0}, {-0.072,0.014,-0.89,0.46}, {-0.052,0.026,0,1},
    {0.052,0.026,0,1}, {0.072,0.014,0.89,0.46}, {0.074,-0.012,1,0},
}
local function staple(k,x,y,iron)
    local start = k.g.smooth and k.g:triangles()
    local last
    for _,p in ipairs(bends) do
        local u,z = x+p[1],depth(y)+p[2]
        local a,b = 0.011*p[3],0.011*p[4]
        local ring = {{u,y+0.011,z},{u+a,y,z+b},{u,y-0.011,z},{u-a,y,z-b}}
        if last then
            for i=1,4 do
                local j = i%4+1
                quad(k,last[i],last[j],ring[j],ring[i],iron)
            end
        end
        last = ring
    end
    if start then k.g:smooth(58,start) end
end

local function repair(k,x,clay,iron)
    local split = M.wear+0x663124
    local wall = surface(k)
    Paint.face(wall,x,0.734,0.006,0.023,0.125,split,22)
    Paint.face(wall,x+0.008,0.62,0.012,0.018,0.129,split,-13)
    for i=0,1 do staple(k,x,0.735-i*0.127,iron) end
    Patina.chip(k,x,0.852,0.531,0.22,0.032,clay)
end

-- Reserve the formed body for street level and the repaired pot on each frontage.
return function(k,x,index,street,clay,maize,iron)
    local formed = k.detail==0 and (street or index==1)
    if formed then
        trough(k,x,clay,maize)
    else
        k:box(x,0.69,0.29, 2.12,0.32,0.41,clay)
        k:box(x,0.84,0.29, 2.23,0.086,0.47,maize)
    end
    if k.detail==0 then
        if index%3~=0 then
            local wall,z = formed and surface(k) or k,formed and 0.006 or 0.501
            Patina.runs(wall,x+(index%4-2)*0.33,0.797,z,0.158+index%5*0.021,M.wear+0x873727)
        end
        if index==1 then repair(k,x+0.41,clay,iron) end
    end
end
