local Leaf = require("games.linden.doors.leaf")
local Objects = require("engine.world.objects")
local Beds = require("games.linden.rest.beds")
local Buckets = require("engine.world.buckets")

local function index(bucket,b,rx,rz)
    local x,z = b.x+bucket.size/2,b.z+bucket.size/2
    bucket:add(b,x-rx,z-rz,x+rx,z+rz)
end

local function reachable(d,p)
    local x,z = p.x-d.x,p.z-d.z
    return (p.state.floor or 0)==d.floor and math.abs(x*d.cos-z*d.sin)<d.w/2+0.18
        and math.abs(x*d.sin+z*d.cos)<1.24
end

local function door(objects,s,spec,n,id)
    local yaw = spec.side and math.pi/2 or 0
    local d = {x=s.x+spec.x,z=s.z+spec.z,y=s.heights[n]+0.016,floor=n,
        w=spec.w,h=2.34,d=0.124,swing=0,depth=0,yaw=yaw,cos=math.cos(yaw),sin=math.sin(yaw),
        automatic=spec.style=="entry" or spec.style=="lift",style=spec.style,reachable=reachable,
        hotel=n>0 and s or nil,framed=true,id=16170000+s.index*1000+n*100+id,leaves={}}
    for side=-1,1,2 do
        local box = Leaf.add(d,side)
        Leaf.pose(d.leaves[#d.leaves],0,box)
        index(objects.solids,box,d.w+1,d.w+1)
    end
    objects.kcpdDoors[#objects.kcpdDoors+1]=d
    index(objects.doors,d,0,0)
end

local function structure(objects,b,n)
    local s = b.site
    for _,p in ipairs(b.solids) do
        local box = {x=s.x+p.x,y=s.heights[n]+p.y,z=s.z+p.z,w=p.w,h=p.h,d=p.d,volume=true}
        index(objects.solids,box,p.w/2,p.d/2)
    end
    for i,d in ipairs(b.doors) do door(objects,s,d,n,i) end
end

-- Keep only one furniture list for rendering. Each deck needs its own physical contact heights.
local function furniture(objects,s,items,n)
    local layer = objects.polizeiFloors[n]
    if not layer then
        layer = setmetatable({floor=n,seats=Buckets.new(objects.size)},{__index=objects})
        objects.polizeiFloors[n]=layer
    end
    local placements = {}
    for i,p in ipairs(items) do
        local item = setmetatable({y=s.heights[n]+p.y},{__index=p})
        placements[i]=item
        for _,collider in ipairs(p.shape.colliders) do
            local box = Objects.volume(item,collider)
            index(objects.solids,box,box.rx,box.rz)
        end
        for _,seat in ipairs(p.shape.seats or {}) do
            local x,z = seat.x or 0,seat.z or 0
            index(layer.seats,{x=p.x+p.c*x+p.s*z,z=p.z-p.s*x+p.c*z,object=item,
                yaw=p.yaw+math.rad(seat.yaw or 180)},0,0)
        end
    end
    local list = Beds.collect(placements,1000+(s.index-1)*240+(n-1)*40)
    assert(#list<=40 and list[#list].id<=1984)
    for _,bed in ipairs(list) do objects.hotelBeds[bed.id]=bed end
    objects.hotels[s][n]=list
end

return function(objects,s)
    structure(objects,s.lobby,0)
    local lobby = objects:group(s)
    for _,p in ipairs(s.lobby.props) do lobby:place(p.id,p).fixed=true end
    local items = {}
    for i,p in ipairs(s.guest.props) do
        local item = lobby:preview(p.id,p)
        item.fixed=true
        items[i]=item
    end
    objects.hotels[s]={items=items}
    for n=1,6 do
        structure(objects,s.guest,n)
        furniture(objects,s,items,n)
    end
end
