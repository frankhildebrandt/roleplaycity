local path = require("games.linden.klint.breakers.grade").path
local Paving = require("games.linden.klint.breakers.paving")
local M = require("games.linden.scenery.materials")
local Walk = {}
local iron,stone,lamp = M.iron+0x353d40,M.concrete+0xb7ad9e,0x18ffd9a0

-- The collision surface and paving share each section, including the mitres on the climb.
local function strip(k,p,l,r,color)
    local a,b = p.a,p.b
    local x,z,u,v = a.x-p.x,a.z-p.z,b.x-p.x,b.z-p.z
    local y,h = a.y+0.125,b.y+0.125
    k:tri(x+l*a.nx,y,z+l*a.nz, x+r*a.nx,y,z+r*a.nz, u+r*b.nx,h,v+r*b.nz,color)
    k:tri(x+l*a.nx,y,z+l*a.nz, u+r*b.nx,h,v+r*b.nz, u+l*b.nx,h,v+l*b.nz,color)
end

function Walk.install(height,own,solid,edges)
    for i,b in ipairs(path) do
        local a,c = path[i-1] or b,path[i+1] or b
        local dx,dz = c.x-a.x,c.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        b.nx,b.nz = -dz/length,dx/length
        if i==1 or i==#path then Paving.landing(edges,b,i==1 and 1 or -1) end
        if i>1 then
            local p = {x=0,y=0,z=0,yaw=0,a=a,b=b,walk=true,rail=b.y>2 and a.y>2}
            strip(height,p,-1.7,1.7,M.flags)
            p.x,p.z = (a.x+b.x)/2,(a.z+b.z)/2
            if p.rail then
                local x,z = a.x-1.6*a.nx,a.z-1.6*a.nz
                local u,v = b.x-1.6*b.nx,b.z-1.6*b.nz
                length = math.sqrt((u-x)^2+(v-z)^2)
                solid({x=(x+u)/2,z=(z+v)/2,c=(u-x)/length,s=(z-v)/length,y=math.min(a.y,b.y)},
                    0,0,length,0.11,1.18+math.abs(a.y-b.y))
            end
            own(p)
        end
    end
end

function Walk.draw(k,p)
    strip(k,p,-1.47,1.47,M.flags+0x998e7c)
    local a,b = p.a,p.b
    for side=-1,1,2 do
        local t = 1.7*side
        strip(k,p,math.min(t,1.47*side),math.max(t,1.47*side),stone)
        local x,z,u,v = a.x-p.x+t*a.nx,a.z-p.z+t*a.nz,b.x-p.x+t*b.nx,b.z-p.z+t*b.nz
        local y,h = a.y+0.125,b.y+0.125
        if side==1 then x,z,u,v,y,h = u,v,x,z,h,y end
        k:tri(x,y,z, u,h,v, u,h-1.1,v,stone)
        k:tri(x,y,z, u,h-1.1,v, x,y-1.1,z,stone)
    end
    if not p.rail or k.detail>2 then return end
    local x,z = a.x-p.x-1.6*a.nx,a.z-p.z-1.6*a.nz
    local u,v = b.x-p.x-1.6*b.nx,b.z-p.z-1.6*b.nz
    local n = math.ceil(math.sqrt((u-x)^2+(v-z)^2)/2.3)
    for i=0,n do
        local f = i/n
        k:box(x+(u-x)*f,0.63+a.y+(b.y-a.y)*f,z+(v-z)*f,0.067,1.04,0.067,iron)
    end
    k:box(x+0.075*a.nx,a.y+0.86,z+0.075*a.nz,0.1,0.2,0.1,lamp)
    k:rod(x,a.y+1.16,z,u,b.y+1.16,v,0.052,M.iron+0x846d4b,8)
    if k.detail<2 then
        for i=1,3 do k:rod(x,a.y+0.15+i*0.24,z,u,b.y+0.15+i*0.24,v,0.015,iron) end
    end
end

return Walk
