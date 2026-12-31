local Leaf = require("games.linden.doors.leaf")
local Glass = require("games.linden.klint.breakers.glazing")
local tiles = require("games.linden.klint.breakers.tiles")
local Site = require("games.linden.klint.breakers.crown.site")
local Buckets = require("engine.world.buckets")
local Crown = {}
local parts,doors = {},{}

-- Keep trim out of collision, and share the dimensions of every wall with its visible mesh.
local function box(x,y,z,w,h,d,color,solid)
    local part = {x,y+0.105,z,w,h,d,color,solid=solid}
    parts[#parts+1] = part
    return part
end

local function wall(x,y,z,w,h,d,color)
    return box(x,y,z,w,h,d,color,true)
end

local function door(n,x,z,w,h,style,travel)
    doors[#doors+1] = {floor=n,x=x,z=z,w=w,h=h-0.026,style=style,manual=true,single=true,
        swing=0,travel=travel}
end

function Crown.doors(place)
    for i,spec in ipairs(doors) do
        local origin = {x=Site.x,z=Site.z,y=Site.floor(spec.floor),yaw=Site.yaw,
            c=math.cos(Site.yaw),s=math.sin(Site.yaw)}
        local d = place(origin,spec,i)
        d.floor = spec.floor
        if spec.style=="steel" then d.tint = Glass.solar(245) end
        Leaf.pose(d.leaves[1],0,d.leaves[1].box)
        d.travel,d.leaves[1].travel = spec.travel,spec.travel
    end
end

require("games.linden.klint.breakers.crown.shell")(box,wall,door)
local stairs = require("games.linden.klint.breakers.crown.stairs")
stairs.build(box,wall)

-- The stone finish replaces the top of the slab without changing its collision bounds.
function Crown.draw(k)
    for _,p in ipairs(parts) do
        if p.channel then
            Glass.framed(k,p)
        elseif p.finish then
            local x,y,z,w,h,d,color = unpack(p)
            k:box(x,y-0.007,z,w,h-0.014,d,color)
            tiles(k,x,y+(h-0.014)/2,z,w,0.014,d,p.finish)
        else
            k:box(unpack(p))
        end
    end
    stairs.rails(k:at(0,0.105,0))
end

local function index(objects,p)
    local x,z = Site.point(p[1],p[3])
    local w,h,d = p[4],p[5],p[6]
    local c,s = math.cos(Site.yaw),math.sin(Site.yaw)
    local rx,rz = (w*math.abs(c)+d*math.abs(s))/2,(d*math.abs(c)+w*math.abs(s))/2
    local b = {x=x,y=Site.base+p[2]-h/2,z=z,w=w,h=h,d=d,cos=c,sin=s,volume=true,step=p.step}
    x,z = x+objects.size/2,z+objects.size/2
    objects.solids:add(b,x-rx,z-rz,x+rx,z+rz)
end

function Crown.install(objects)
    for _,p in ipairs(parts) do if p.solid then index(objects,p) end end
    local first = #objects.all+1
    local groups = {}
    for n=0,3 do
        local layer = n==0 and objects or objects.polizeiFloors[n]
        if not layer then
            layer = setmetatable({floor=n,seats=Buckets.new(objects.size)},{__index=objects})
            objects.polizeiFloors[n] = layer
        end
        local base = setmetatable({height=function() return Site.floor(n) end},{__index=layer})
        groups[n] = base:group({x=Site.x,z=Site.z,yaw=math.deg(Site.yaw)})
    end
    require("games.linden.klint.breakers.crown.rooms")(groups)
    Crown.lights = require("games.linden.placements.eigenheim.lighting")(objects.all,first)
end

return Crown
