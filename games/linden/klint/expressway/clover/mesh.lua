local M = require("games.linden.scenery.materials")
local iron, oxide = M.iron+0x353d40,M.iron+0x763e31
local stone, base = M.concrete+0x79776d,M.concrete+0x555753
local road, stripe, yellow = M.asphalt+0x333536, M.chalk+0xc9c4b4,M.chalk+0xc08d41

-- Use the radial offsets at each station to keep both sides of the sloping deck continuous.
return function(k,p)
    local a,b = p.a,p.b
    local function face(o,y,u,h,color)
        local ax,az = a.x+a.dx*o,a.z+a.dz*o
        local bx,bz = b.x+b.dx*o,b.z+b.dz*o
        local cx,cz = b.x+b.dx*u,b.z+b.dz*u
        local dx,dz = a.x+a.dx*u,a.z+a.dz*u
        k:tri(ax,a.y+y,az,bx,b.y+y,bz,cx,b.y+h,cz,color)
        k:tri(ax,a.y+y,az,cx,b.y+h,cz,dx,a.y+h,dz,color)
    end
    local x,y,z = (a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2
    local yaw = math.deg(math.atan2(a.z-b.z,b.x-a.x))
    local function rail(s)
        local outer,inside = 2.2*s,1.8*s
        local l,r = math.min(outer,inside),math.max(outer,inside)
        face(l,0,l+0.081,1.08,stone)
        face(l+0.081,1.08,r-0.081,1.08,stone)
        face(r-0.081,1.08,r,0,stone)
        if k.detail == 3 then return end
        face(1.55*s-0.056,0.069,1.55*s+0.056,0.069,s==1 and yellow or stripe)
        if k.detail < 2 and p.reflect then
            local u,v = x+(a.dx+b.dx)*s,z+(a.dz+b.dz)*s
            local lamp = k:at(u,y,v,yaw)
            lamp:box(0,0.86,0,0.22,0.13,0.36,0x18e8ab48)
            lamp:box(0,-0.61,0,0.15,0.84,0.52,oxide)
        end
    end
    face(-2.2,0.055,2.2,0.055,road)
    face(-2.2,-1.06,-2.2,0.055,iron)
    face(2.2,0.055,2.2,-1.06,iron)
    face(2.2,-1.06,-2.2,-1.06,base)
    if k.detail < 2 then
        face(-2.21,-0.35,-2.21,-0.01,stone)
        face(2.21,-0.01,2.21,-0.35,stone)
    end
    rail(-1)
    if p.clear then rail(1) end
    if p.pier then
        local column = k:at(x,0,z,yaw)
        column:bevel(0,(y-17)/2,0,2.52,y+15,2.74,base,0.112)
        column:bevel(0,y-1.27,0,2.82,0.76,4.27,stone,0.092)
        if k.detail < 2 then
            column:bevel(0,-2.78,0,2.63,1.6,2.86,iron,0.104)
            column:bevel(0,y-1.68,0,2.66,0.18,3.54,oxide,0.04)
        end
    end
end
