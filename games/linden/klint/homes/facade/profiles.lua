local M = require("games.linden.scenery.materials")
local Profiles = {}

local function face(k,a,b,c,d,color)
    k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],color)
    if d then k:tri(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3],color) end
end

-- Each long edge ends in a short diagonal. On the flat end those diagonals close to one point each.
local function ring(point,w,h,r,at)
    local a,b = w/2,h/2
    if not r then return {point(-a,-b,at),point(a,-b,at),point(a,b,at),point(-a,b,at)} end
    return {
        point(-a+r,-b,at),point(a-r,-b,at),point(a,-b+r,at),point(a,b-r,at),
        point(a-r,b,at),point(-a+r,b,at),point(-a,b-r,at),point(-a,-b+r,at),
    }
end

-- The sill or jamb closes the bottom. One bevel turns all four sides into the lip.
local function shell(k,point,w,h,depth,taper,r,color)
    local foot = ring(point,w-taper,h-taper,r,0)
    local edge = ring(point,w,h,r,depth-r)
    local lip = ring(point,w-2*r,h-2*r,nil,depth)
    for i=1,4 do
        local j = i%4+1
        local a,b,c = 2*i-1,2*i,2*j-1
        face(k,foot[a],foot[b],edge[b],edge[a],color)
        face(k,foot[b],foot[c],edge[c],edge[b],color)
        face(k,edge[a],edge[b],lip[j],lip[i],color)
        face(k,edge[b],edge[c],lip[j],nil,color)
    end
    return lip
end

-- The shallow switch has a narrower chamfer than the keypad.
function Profiles.bell(k,x,y,z,w,h,color)
    local function point(u,v,d) return {x+u,y+v,z+d} end
    local front = shell(k,point,w,h,0.032,0,w<0.1 and 0.006 or 0.009,color)
    face(k,front[1],front[2],front[3],front[4],color)
end

-- Turn the profile upwards and return its rim down to the soil. The foot is narrower than the mouth.
function Profiles.trough(k,x,y,z,w,color)
    local function point(u,v,d) return {x+u,y+d,z-v} end
    local lip = shell(k,point,w,0.124,0.114,0.034,0.009,color)
    local soil = ring(point,w-0.032,0.092,nil,0.1)
    for i=1,4 do
        local j = i%4+1
        face(k,lip[i],lip[j],soil[j],soil[i],color-0x191510)
    end
    face(k,soil[1],soil[2],soil[3],soil[4],M.soil+0x594734)
    return y+0.1
end

return Profiles
