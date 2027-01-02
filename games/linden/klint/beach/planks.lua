local M = require("games.linden.scenery.materials")
local Planks = {pitch=0.16,gap=0.011,thick=0.045,lift=0.003,overhang=0.07,bearer=0.2,shade=0.62,joist=M.wear+0x6b5439}
Planks.teak = {M.wear+0xa98a64,M.wear+0xa08159,M.wear+0xb0926c,M.wear+0x9a7c57}
local thick,lift,shade = Planks.thick,Planks.lift,Planks.shade

local function normal(x,z)
    local size = math.sqrt(x*x+z*z)
    return -z/size,x/size
end

-- Resample a centre line at even steps. The boards turn evenly between two bends, so they never lie on each other.
function Planks.stations(points)
    local list,next = {},0
    local function across(i)
        local a,b = points[math.max(1,i-1)],points[math.min(#points,i+1)]
        return normal(b.x-a.x,b.z-a.z)
    end
    for i=2,#points do
        local a,b = points[i-1],points[i]
        local u,v = across(i-1)
        local p,q = across(i)
        local function add(t)
            local s,c = u+(p-u)*t,v+(q-v)*t
            local size = math.sqrt(s*s+c*c)
            list[#list+1] = {x=a.x+(b.x-a.x)*t,z=a.z+(b.z-a.z)*t,y=a.y+(b.y-a.y)*t,u=s/size,v=c/size}
        end
        local size = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
        while next<=size do
            add(next/size)
            next = next+Planks.pitch
        end
        next = next-size
    end
    return list
end

-- One tapered board between two stations. Its ends show their thickness from the sand.
local function plank(k,a,b,half,color)
    local x,z,u,v = a.x,a.z,b.x,b.z
    local ax,az,bx,bz = x-half*a.u,z-half*a.v,x+half*a.u,z+half*a.v
    local cx,cz,dx,dz = u+half*b.u,v+half*b.v,u-half*b.u,v-half*b.v
    k:tri(ax,a.y,az,cx,b.y,cz,dx,b.y,dz,color)
    k:tri(ax,a.y,az,bx,a.y,bz,cx,b.y,cz,color)
    k:tri(ax,a.y-thick,az,dx,b.y,dz,dx,b.y-thick,dz,color)
    k:tri(ax,a.y-thick,az,ax,a.y,az,dx,b.y,dz,color)
    k:tri(cx,b.y-thick,cz,bx,a.y,bz,bx,a.y-thick,bz,color)
    k:tri(cx,b.y-thick,cz,cx,b.y,cz,bx,a.y,bz,color)
end

-- Two bearers carry the boards. They stand a hand's width behind the ends and reach down into the sand.
local function bearers(k,a,b,half)
    for side=-1,1,2 do
        local p,q = a,b
        if side<0 then p,q = b,a end
        local w = side*(half-Planks.overhang)
        local x,z,u,v = p.x+w*p.u,p.z+w*p.v,q.x+w*q.u,q.z+w*q.v
        local top,low = p.y-thick,q.y-thick
        k:tri(x,top,z,u,low,v,u,low-Planks.bearer,v,Planks.joist)
        k:tri(x,top,z,u,low-Planks.bearer,v,x,top-Planks.bearer,z,Planks.joist)
    end
end

-- Distant boards merge into longer panels of the same height. "k" is a frame at the origin of the world and "inside"
-- tells which boards belong to the tile. Up close no two boards end at the same length.
function Planks.line(k,list,half,inside)
    local step = ({[0]=1,2,8,16})[k.detail]
    if k.detail<2 then
        for i=1,#list-1,8 do
            if inside(list[i].x,list[i].z) then bearers(k,list[i],list[math.min(#list,i+8)],half) end
        end
    end
    for i=1,#list-1,step do
        local a,b = list[i],list[math.min(#list,i+step)]
        if inside(a.x,a.z) then
            plank(k,a,b,half-(k.detail==0 and i*5%4*0.008 or 0),Planks.teak[i*7%#Planks.teak+1])
            if k.detail<2 then
                k:at(a.x,a.y+lift,a.z,math.deg(math.atan2(-a.v,a.u))):joint(0,0,0,2*half,Planks.gap,shade)
            end
        end
    end
end

return Planks
