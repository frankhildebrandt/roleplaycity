-- A heap of sorted scrap: a dark core with plates, tubes, rings and crushed cars lying on its slope.
local M = require("games.linden.scenery.materials")
local core, distant = M.iron+0x40362f, M.iron+0x5c463a
local rusty = M.palette(M.iron,{0x6b3f2e,0x7a4a34,0x5a3a2e,0x4c4643,0x63503f,0x35393a})
local bright = M.palette(M.lacquer,{0x86918f,0x2f4e5e,0x8b3126,0xa8a294})
local golden = 2.39996

local function surface(t,rx,rz,h,a)
    return t*rx*math.cos(a),h*(1-t^1.7)+0.16*math.sin(3*a+t*9),t*rz*math.sin(a)
end

-- The crushed body keeps its roof line and two dark window slots.
local function wreck(k,color)
    k:box(0,0.28,0,3.9,0.5,1.55,color)
    k:box(-0.2,0.68,0.05,2,0.34,1.4,color,2)
    k:box(-0.2,0.68,0.05,1.7,0.2,1.43,M.iron+0x1c1f20,2)
    for s = -1,1,2 do k:box(s*1.3,0.16,0,0.56,0.3,1.6,M.iron+0x1f2223) end
end

local function piece(k,i,seed,x,y,z,a,t)
    local color = rusty[(i*7+seed)%#rusty+1]
    local kind = (i*5+seed)%7
    local tilt = 0.25+0.5*t
    if kind < 3 then
        k.g:box(k.x+x*k.c+z*k.s,k.y+y,k.z+z*k.c-x*k.s,0.7+i%5*0.28,0.05+i%3*0.03,0.5+i%4*0.22,
            color,a+i,tilt*math.sin(i),tilt*math.cos(i))
    elseif kind < 5 then
        local l = 0.7+i%4*0.35
        k:rod(x-l*math.cos(i),y-0.15,z-l*math.sin(i),x+l*math.cos(i),y+0.3,z+l*math.sin(i),0.05+i%3*0.045,color,5)
    elseif kind == 5 then
        k:rod(x-0.3,y+0.1,z,x+0.3,y+0.34,z+0.2,0.3+i%3*0.07,color,7)
    else
        k.g:box(k.x+x*k.c+z*k.s,k.y+y+0.12,k.z+z*k.c-x*k.s,1.1,0.42,0.7,bright[i%#bright+1],a,0.3*math.sin(i),0.24)
    end
end

return function(k,seed,rx,rz,h)
    local sides = k.detail < 2 and 11 or 7
    local color = k.detail < 2 and core or distant
    local x,z = rx,0
    for i = 1,sides do
        local a = i*2*math.pi/sides
        local u,v = rx*math.cos(a),rz*math.sin(a)
        local p,q,r,s = x*0.56,z*0.56,u*0.56,v*0.56
        k:tri(x,0,z,p,h*0.64,q,u,0,v,color)
        k:tri(u,0,v,p,h*0.64,q,r,h*0.64,s,color)
        k:tri(p,h*0.64,q,0,h*0.97,0,r,h*0.64,s,color)
        x,z = u,v
    end
    local n = k.detail == 0 and 60 or k.detail == 1 and 26 or 0
    for i = 1,n do
        local a,t = i*golden+seed,math.sqrt((i-0.5)/n)*0.93
        local px,py,pz = surface(t,rx,rz,h,a)
        piece(k,i,seed,px,py,pz,a,t)
    end
    if k.detail > 1 then return end
    for i = 1,2 do
        local a = seed*1.3+i*2.7
        local px,py,pz = surface(0.5,rx,rz,h,a)
        wreck(k:at(px,py-0.1,pz,seed*40+i*70),bright[(seed+i)%#bright+1])
    end
end
