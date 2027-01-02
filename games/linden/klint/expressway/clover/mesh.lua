local Cushion = require("games.linden.klint.expressway.cushion")
local M = require("games.linden.scenery.materials")
local Width = require("games.linden.klint.expressway.width")
local Mesh = require("games.linden.klint.expressway.mesh")
local Steel = require("games.linden.klint.expressway.steel")
local Aged = require("games.linden.klint.expressway.retaining.paint")
local oxide = M.iron+0x763e31
local stone, base = M.concrete+0x79776d,M.concrete+0x555753
local Asphalt = require("games.linden.klint.expressway.asphalt")
local Line = require("games.linden.klint.lanes.line")
local stripe,rim = Line.white.plain,Line.rim
local point = Width.point

-- The arrow follows the direction and pitch of the ramp panel.
local function arrow(k,a,b)
    local x,y,z = (a.x+b.x)/2,(a.y+b.y)/2+0.071,(a.z+b.z)/2
    local u,v = (a.dx+b.dx)/2,(a.dz+b.dz)/2
    k:tri(x-u*0.55,y,z-v*0.55,b.x,b.y+0.071,b.z,x+u*0.55,y,z+v*0.55,stripe)
    local l,r = a.x-a.dx*0.12,a.z-a.dz*0.12
    k:tri(l,a.y+0.071,r,x-u*0.12,y,z-v*0.12,x+u*0.12,y,z+v*0.12,stripe)
    k:tri(l,a.y+0.071,r,x+u*0.12,y,z+v*0.12,a.x+a.dx*0.12,a.y+0.071,a.z+a.dz*0.12,stripe)
end

-- Use the radial offsets at each station to keep both sides of the sloping deck continuous.
return function(k,p)
    local a,b = p.a,p.b
    local function face(o,y,u,h,color,by,bh,second)
        local ax,az = point(a,o)
        local bx,bz = point(b,o)
        local cx,cz = point(b,u)
        local dx,dz = point(a,u)
        k:tri(bx,b.y+(by or y),bz,cx,b.y+(bh or h),cz,ax,a.y+y,az,color)
        k:tri(ax,a.y+y,az,cx,b.y+(bh or h),cz,dx,a.y+h,dz,second or color)
    end
    local function road(l,r)
        local second,first = Asphalt.tints(k,"ramp",l,r)
        face(l,0.049,r,0.049,first,nil,nil,second)
    end
    local function line(o,paint)
        local second,first = Line.tints(k,paint,"highway",-rim,rim)
        face(o-rim,0.069,o+rim,0.069,first,nil,nil,second)
    end
    local x,y,z = (a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2
    local yaw = math.deg(math.atan2(a.z-b.z,b.x-a.x))
    local function rail(s)
        if k.detail<3 then
            line(Width.stripe*s,s==1 and Line.yellow or Line.white)
        end
        if not a.extra or a.extra==0 and b.extra==0 then
            local u,v = point(a,s*Width.rail)
            local l,r = point(b,s*Width.rail)
            Mesh.rail(k,u,a.y,v,l,b.y,r,-s,p.reflect)
            return
        end
        local outer,inside = Width.half*s,Width.clear*s
        local l,r = math.min(outer,inside),math.max(outer,inside)
        face(l,0,l+0.081,1.08,stone)
        face(l+0.081,1.08,r-0.081,1.08,stone)
        face(r-0.081,1.08,r,0,stone)
        if k.detail < 2 and p.reflect then
            local u,v = point(a,s*Width.rail)
            local l,r = point(b,s*Width.rail)
            local lamp = k:at((u+l)/2,y,(v+r)/2,yaw)
            lamp:box(0,0.86,0,0.22,0.13,0.36,0x18e8ab48)
            lamp:box(0,-0.61,0,0.15,0.84,0.52,oxide)
        end
    end
    local w = Width.half
    -- Break the steep, twisted panels along their painted lines to keep the paint above asphalt.
    if a.extra and a.extra>0 and a.y~=b.y then
        local d = Width.stripe
        road(-w,-d)
        road(-d,0)
        road(0,d)
        road(d,w)
    elseif p.arrow then
        road(-w,0)
        road(0,w)
    else
        road(-w,w)
    end
    local l,r = -Width.web(a),-Width.web(b)
    local web = Steel.coat.plate
    local tone = Aged.pick(Aged.soffits,Aged.chance(math.floor(x/6),math.floor(z/6),20))
    face(-w,l,-w,-0.55,web,r,-0.55)
    face(w,-0.55,w,l,web,-0.55,r)
    face(w,l,-w,l,tone,r,r)
    face(-w,-0.55,-w,0.049,stone)
    face(w,0.049,w,-0.55,stone)
    if p.cushion then Cushion.draw(k,p.cushion) end
    rail(-1)
    if p.clear then rail(1) end
    if p.arrow and k.detail<3 then arrow(k,a,b) end
    if p.pier then
        local column = k:at(x,0,z,yaw)
        column:bevel(0,(y-17)/2,0,2.52,y+15,2.74,base,0.112)
        column:bevel(0,y-1.27,0,2.82,0.76,4.27,stone,0.092)
        if k.detail < 2 then
            column:bevel(0,-2.78,0,2.63,1.6,2.86,web,0.104)
            column:bevel(0,y-1.68,0,2.66,0.18,3.54,oxide,0.04)
        end
    end
end
