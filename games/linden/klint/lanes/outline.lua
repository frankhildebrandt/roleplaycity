local Roads = require("games.linden.klint.lanes.roads")
local Divider = require("games.linden.klint.lanes.divider")
local Driveways = require("games.linden.klint.lanes.driveways")
local corners = require("games.linden.klint.lanes.corners")
local hotel = require("games.linden.klint.homes.sites.gateway")[1]
local abs,ceil,min = math.abs,math.ceil,math.min

-- The pavement beside the airport hotel ends at its wall.
local function room(x,z)
    local gap = abs(x-hotel.x)-hotel.w/2
    return gap>0 and z<hotel.front and z>hotel.front-hotel.d and gap or math.huge
end

-- Miter the inside of a bend. On tight reversals let the overlapping road cut off the excess.
local function endpoint(a,b,side)
    local x,z = -side*a.dz,side*a.dx
    if not b then return x,z end
    local dot = a.dx*b.dx+a.dz*b.dz
    local cross = side*(a.dx*b.dz-a.dz*b.dx)
    if a.index>b.index then cross=-cross end
    if cross < -0.15 then return x,z,b end
    if 5*abs(cross)>0.49*min(a.length,b.length)*(1+dot) then return x,z end
    return -side*(a.dz+b.dz)/(1+dot),side*(a.dx+b.dx)/(1+dot),b
end

-- Keep intermediate cuts only where the kerb height changes or a mesh leaves its cell.
local function span(edges,r,side,nearby)
    local ax,az,previous = endpoint(r,r.path[r.index-1],side)
    local bx,bz,following = endpoint(r,r.path[r.index+1],side)
    local function point(x,z,nx,nz,t)
        if r.flare then
            -- The spur ends on a transverse joint, wider than the harbour street.
            x,z = x-side*r.flare*(1-t)+nx*3.5*t,z+nz*3.5*t
            nx,nz = -side*(1-t)+nx*t,nz*t
        else
            x,z = x+nx*3.5,z+nz*3.5
        end
        local h,w,depth = Roads.clearance(nearby,x,z,previous,following)
        local urban = not r.path.quay and r.path[2] and z<13014 and (x<408 or z<12500)
        return {x=x,z=z,nx=nx*w,nz=nz*w,h=h,quay=r.path.quay,
                depth=urban and math.max(1.5,min(depth or 0,room(x,z))) or 1.5}
    end
    local function emit(a,b)
        if a.h+b.h==0 then return end
        if side<0 then a,b=b,a end
        edges[#edges+1] = {a=a,b=b}
    end
    local a = point(r.x,r.z,ax,az,0)
    local n = ceil(r.length/0.32)
    local last = a
    for i=1,n do
        local t = i/n
        local b = point(r.x+(r.u-r.x)*t,r.z+(r.v-r.z)*t,ax+(bx-ax)*t,az+(bz-az)*t,t)
        if i>1 and (b.depth~=last.depth or last.depth~=a.depth or b.h~=last.h or last.h~=a.h or abs(last.x-a.x)+abs(last.z-a.z)>21) then
            emit(a,last)
            a=last
        end
        last=b
    end
    emit(a,last)
    if not following then return end
    local cross = side*(r.dx*following.dz-r.dz*following.dx)
    if cross>=-0.15 then return end
    local angle = math.atan2(cross*side,r.dx*following.dx+r.dz*following.dz)
    local steps = ceil(abs(angle)/0.18)
    for i=1,steps do
        local c,s = math.cos(angle*i/steps),math.sin(angle*i/steps)
        local b = point(r.u,r.v,bx*c-bz*s,bx*s+bz*c,1)
        emit(last,b)
        last=b
    end
end

return function(own,roads)
    local edges = {}
    for _,r in ipairs(roads) do
        if r.path then
            local nearby = Roads.near(roads,r)
            Divider.install(r,nearby,own)
            span(edges,r,1,nearby)
            span(edges,r,-1,nearby)
        end
    end
    local function emit(a,b,corner)
        local x,z = (a.x+b.x)/2,(a.z+b.z)/2
        own({x=x,y=0,z=z,yaw=0,edge=1,a=a,b=b,corner=corner})
    end
    corners(edges,function(a,b,corner)
        Driveways.trim(emit,a,b,corner)
    end)
end
