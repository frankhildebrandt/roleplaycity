local Plan = require("games.linden.klint.plan")
local access = require("games.linden.klint.transit.access")
-- The ferry approach continues the avenue beyond the last regular block.
local Landing = require("games.linden.klint.lanes.landing")
local half = require("games.linden.klint.lanes.profile").road
local Roads = {entries={Landing.entry(Plan.links[1]),Landing.entry(Plan.links[2])}}
Roads.lanes,Roads.arms = require("games.linden.klint.lanes.points").split(Plan.lanes)
Roads.lanes[#Roads.lanes+1] = {
    name="Ferry Approach",style="quay",points={{x=408,z=11530},{x=408,z=11592}},
}
local joints = {}
for _,link in ipairs(Plan.links) do joints[#joints+1],joints[#joints+2] = link.a,link.b end
for _,span in ipairs(access) do joints[#joints+1],joints[#joints+2] = {x=span[1],z=span[2]},{x=span[3],z=span[4]} end
require("games.linden.klint.lanes.curve").install(Roads.lanes,joints)
local min,max,sqrt = math.min,math.max,math.sqrt

local function add(list,x,z,u,v,width,path,index)
    local dx,dz = u-x,v-z
    local length = sqrt(dx*dx+dz*dz)
    if length < 0.001 then return end
    local r = {x=x,z=z,u=u,v=v,dx=dx/length,dz=dz/length,length=length,
               path=path,index=index,width=width,
               left=min(x,u)-width,right=max(x,u)+width,top=min(z,v)-width,bottom=max(z,v)+width}
    list[#list+1] = r
    if path then
        r.start = path[index-1] and path[index-1].start+path[index-1].length or 0
        path[index] = r
    end
end

-- Keep a low stone lip at driveways and the airport's pedestrian crossing.
local function forecourt(roads)
    local function dropped(x,z,u,v,width)
        add(roads,x,z,u,v,width,false)
    end
    dropped(84,13035,84,13050,2.38)
    dropped(56,13028,64,13028,3.69)
    dropped(104,13028,114,13028,3.69)
    dropped(-124.5,13021,-124.5,13039,3.65)
    dropped(41,13027.5,41,13039,3.65)
    dropped(124.1,13031,124.1,13039,5.2)
    dropped(156,13031,156,13023,3)
    for _,x in ipairs({167,187}) do dropped(x,13031,x,13039,3.8) end
end

-- Keep the quay roads in their original order so their shared vertices form a single bend.
function Roads.build()
    local roads = {}
    for _,lane in ipairs(Roads.lanes) do
        local path = {lane=true}
        for i = 2,#lane.path do
            local a,b = lane.path[i-1],lane.path[i]
            add(roads,a.x,a.z,b.x,b.z,3.5,path,i-1)
            path[i-1].flare = a.flare
            if a.flare then
                local r = path[i-1]
                r.left,r.right = min(r.left,a.x-a.flare),max(r.right,a.x+a.flare)
            end
        end
    end
    for i,link in ipairs(Plan.links) do
        local a = Roads.entries[i] or link.a
        add(roads,a.x,a.z,link.b.x,link.b.z,3.5,{},1)
    end
    local path = {quay=true}
    for _,span in ipairs(access) do
        local x,z,u,v = unpack(span)
        if #path>0 and (path[#path].u~=x or path[#path].v~=z) then path={quay=true} end
        add(roads,x,z,u,v,3.5,path,#path+1)
    end
    for _,b in ipairs(Plan.blocks) do
        for x=b.left,b.right,96 do add(roads,x,b.top-half,x,b.bottom+half,half) end
        for z=b.top,b.bottom,96 do add(roads,b.left-half,z,b.right+half,z,half) end
    end
    for _,bridge in ipairs(Plan.bridges) do add(roads,bridge.x-96,bridge.z,bridge.x+96,bridge.z,half) end
    for _,p in ipairs(require("games.linden.klint.breakers.entries")) do
        local u,v = p.sin*p.d/2,p.cos*p.d/2
        add(roads,p.x-u,p.z-v,p.x+u,p.z+v,p.w/2,false)
    end
    forecourt(roads)
    return roads
end

-- Evaluate each crossing separately on each side, including roads ending at a T junction. A gentle bend is no crossing
-- of a road with itself.
function Roads.near(roads,road)
    local nearby = {}
    for _,r in ipairs(roads) do
        local bend = r.path and r.path==road.path and math.abs(r.index-road.index)>1
            and max(r.start-road.start-road.length,road.start-r.start-r.length)<30 and r.dx*road.dx+r.dz*road.dz>0.32
        if r~=road and not bend and r.left<road.right+4 and r.right>road.left-4
            and r.top<road.bottom+4 and r.bottom>road.top-4 then
            nearby[#nearby+1] = r
        end
    end
    return nearby
end

-- The two sides of the spur taper independently from a transverse joint.
local function flareGap(r,dx,dz,t)
    local gap = max(-dz,t-r.length)
    for side=-1,1,2 do
        local x = r.u-r.x+side*(r.flare-r.width*r.dz)
        local z = r.v-r.z+side*r.width*r.dx
        local cross = x*dz-z*(dx+side*r.flare)
        gap = max(gap,side*cross/sqrt(x*x+z*z))
    end
    return gap
end

function Roads.clearance(nearby,x,z,previous,following)
    local gap,ramp = 3.8,1.58
    for _,r in ipairs(nearby) do
        if r~=previous and r~=following then
            local dx,dz = x-r.x,z-r.z
            local t = dx*r.dx+dz*r.dz
            local d = max(-t,t-r.length,math.abs(dx*r.dz-dz*r.dx)-r.width)
            if r.flare then d = flareGap(r,dx,dz,t) end
            if r.path and (t<0 and r.path[r.index-1] or t>r.length and r.path[r.index+1]) then
                t = max(0,min(r.length,t))
                d = sqrt((dx-t*r.dx)^2+(dz-t*r.dz)^2)-r.width
            end
            if r.path==false then
                ramp = min(ramp,max(0.24,d))
            elseif d<=0 then
                return 0,0
            else
                gap = min(gap,d)
            end
        end
    end
    return min(gap,ramp)/1.58,min(1,gap/1.58),min(3.66,gap*0.96)
end

return Roads
