local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.klint.plan")
local abs, sqrt, min = math.abs, math.sqrt, math.min
local Parcels = {}

function Parcels.box(x, z, w, d, c, s)
    local rx = (abs(c)*w+abs(s)*d)/2
    local rz = (abs(s)*w+abs(c)*d)/2
    return {x=x, y=0, z=z, w=w, d=d, cos=c, sin=s, yaw=math.atan2(s,c), rx=rx, rz=rz}
end

-- Project both rectangles onto each lot's frontage and depth axes.
local function separate(a,b,dx,dz,cos,sin)
    return abs(dx*a.cos-dz*a.sin)*2 > a.w+b.w*cos+b.d*sin+0.86
        or abs(dx*a.sin+dz*a.cos)*2 > a.d+b.d*cos+b.w*sin+0.86
end

local function overlap(a,b)
    local dx, dz = a.x-b.x, a.z-b.z
    if abs(dx)>a.rx+b.rx+0.8 or abs(dz)>a.rz+b.rz+0.8 then return false end
    local cos = abs(a.cos*b.cos+a.sin*b.sin)
    local sin = abs(a.cos*b.sin-a.sin*b.cos)
    return not separate(a,b,dx,dz,cos,sin) and not separate(b,a,dx,dz,cos,sin)
end

local function road(index,a,b,width)
    local dx, dz = b.x-a.x, b.z-a.z
    local length = sqrt(dx*dx+dz*dz)
    if length == 0 then return end
    local segment = Parcels.box((a.x+b.x)/2,(a.z+b.z)/2,length+1.2,width,dx/length,-dz/length)
    Parcels.reserve(index,segment)
end

function Parcels.reserve(index,box)
    local u,v = box.rx+21,box.rz+21
    index:add(box,box.x-u,box.z-v,box.x+u,box.z+v)
end

-- Lorries from the slip road swing wide into Old Furnace Road.
local turn = {x=-76,z=12186,w=16,d=14}

-- Mobile homes and cottages stand on lots of their own, with a path around them and room to walk up to the door.
local function homes(index)
    for _, name in ipairs({"ashbank","edges"}) do
        for _, p in ipairs(require("games.linden.klint.homes.sites."..name)) do
            if p.layout == "trailer" or p.layout == "cottage" then
                Parcels.reserve(index,Parcels.box(p.x,p.front-p.facing*(p.d-3)/2,p.w,p.d+6,1,0))
            end
        end
    end
end

function Parcels.index()
    local index = Buckets.new(48)
    for _, p in pairs(require("games.linden.klint.gateway.plots")) do
        Parcels.reserve(index,Parcels.box(p.x,p.z,p.w,p.d,1,0))
    end
    local star = require("games.linden.klint.lanes.points")
    Parcels.reserve(index,Parcels.box(star.x,star.z,25,25,1,0))
    Parcels.reserve(index,Parcels.box(-70,13189,654,350,1,0))
    for _, p in ipairs(require("games.linden.klint.shipyard").lots) do
        Parcels.reserve(index,Parcels.box(p.x,p.z,p.w,p.d,1,0))
    end
    homes(index)
    Parcels.reserve(index,Parcels.box(turn.x,turn.z,turn.w,turn.d,1,0))
    for _, b in ipairs(Plan.blocks) do
        Parcels.reserve(index,Parcels.box((b.left+b.right)/2,(b.top+b.bottom)/2,
            b.right-b.left+24,b.bottom-b.top+24,1,0))
    end
    for _, b in ipairs(Plan.bridges) do
        Parcels.reserve(index,Parcels.box(b.x,b.z,192,24,1,0))
    end
    Parcels.reserve(index,Parcels.box(408,12168,1440,20,1,0))
    Parcels.reserve(index,Parcels.box(408,11688,1152,20,1,0))
    Parcels.reserve(index,Parcels.box(24,12576,19,51,1,0))
    for _, p in ipairs(require("games.linden.klint.expressway.belt").spans) do
        Parcels.reserve(index,Parcels.box(p.x,p.z,p.length+1,19,p.c,p.s))
    end
    for _, link in ipairs(Plan.links) do road(index,link.a,link.b,18) end
    for _, lane in ipairs(Plan.lanes) do
        for i = 2, #lane.points do road(index,lane.points[i-1],lane.points[i],10) end
        for _, endPoint in ipairs({lane.points[1],lane.points[#lane.points]}) do
            Parcels.reserve(index,Parcels.box(endPoint.x,endPoint.z,10,10,1,0))
        end
    end
    Parcels.reserve(index,Parcels.box(408,11558,21,80,1,0))
    for _, stop in ipairs(Plan.stops) do
        if stop.id~="klintcrownwalk" then Parcels.reserve(index,Parcels.box(stop.x,stop.z,5,5,1,0)) end
    end
    return index
end

-- Advance by at most the distance to the water, including along concave stretches.
local function dryEdge(x,z,c,s,length)
    local gap, along = math.huge, 0
    while along < length do
        local d = Plan.shore(x+along*c,z+along*s)
        if d < 0.9 then return -1 end
        gap = min(gap,d)
        along = along + d*0.8
    end
    return gap
end

function Parcels.clear(index,b)
    for _, other in ipairs(index:at(b.x,b.z) or {}) do
        if overlap(b,other) then return false end
    end
    local gap = Plan.shore(b.x,b.z)
    if gap < 0.9 then return false end
    if gap < sqrt(b.w*b.w+b.d*b.d)/2+4 then
        for sign = -1, 1, 2 do
            local c, s = sign*b.cos, sign*b.sin
            local x,z = b.x-(b.w*c+b.d*s)/2, b.z+(b.w*s-b.d*c)/2
            gap = min(gap,dryEdge(x,z,c,-s,b.w),dryEdge(x,z,s,c,b.d))
            if gap < 0.9 then return false end
        end
    end
    b.wharf = gap < 3.8
    return true
end

return Parcels
