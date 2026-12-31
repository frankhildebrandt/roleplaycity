local Leaf = require("games.linden.doors.leaf")
local Glass = require("games.linden.klint.breakers.glazing")
local tiles = require("games.linden.klint.breakers.tiles")
local Site = require("games.linden.klint.breakers.flint.site")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Flint = {ground=Site.ground,height=Site.height,advance=Site.advance,inside=Site.inside}
local parts,doors = {},{}

local function box(...)
    local part = {...}
    parts[#parts+1] = part
    return part
end

-- Each structural part supplies its own collision bounds in the same frame.
local function wall(...)
    local part = box(...)
    part.solid = true
    return part
end

local function door(n,x,z,w,h,style,travel,yaw)
    doors[#doors+1] = {floor=n,x=x,z=z,w=w,h=h-0.026,style=style,manual=true,single=true,
        swing=0,travel=travel,yaw=yaw}
end

function Flint.doors(place)
    for i,spec in ipairs(doors) do
        local origin = {x=Site.x,z=Site.z,y=Site.floor(spec.floor),yaw=Site.yaw,
            c=math.cos(Site.yaw),s=math.sin(Site.yaw)}
        local d = place(origin,spec,i)
        d.floor,d.travel = spec.floor,spec.travel
        d.interior = spec.style~="crown"
        if spec.style=="steel" then d.tint = spec.floor==0 and Glass.screen(245) or Glass.solar(245) end
        d.leaves[1].travel = spec.travel
        Leaf.pose(d.leaves[1],0,d.leaves[1].box)
    end
end

local stairs = require("games.linden.klint.breakers.flint.stairs")
require("games.linden.klint.breakers.flint.shell")(box,wall,door)
stairs.build(box,wall)

function Flint.draw(k)
    local frame = k:at(0,0.105,0)
    for _,p in ipairs(parts) do
        if p.channel then Glass.framed(frame,p)
        elseif p.tiled then tiles(frame,unpack(p))
        else frame:box(unpack(p)) end
    end
    stairs.rails(frame)
    Kit.gable(k,-3.06,-0.12,10.05,13.54,6.7,8.43,M.planks+0xb37a4e,M.roof+0x31363a)
end

local function index(objects,p)
    local x,z = Site.point(p[1],p[3])
    local w,h,d = p[4],p[5],p[6]
    local c,s = math.cos(Site.yaw),math.sin(Site.yaw)
    local rx,rz = (w*math.abs(c)+d*math.abs(s))/2,(d*math.abs(c)+w*math.abs(s))/2
    local b = {x=x,y=Site.floor(0)+p[2]-h/2,z=z,w=w,h=h,d=d,cos=c,sin=s,volume=true,step=p.step}
    x,z = x+objects.size/2,z+objects.size/2
    objects.solids:add(b,x-rx,z-rz,x+rx,z+rz)
end

function Flint.install(objects)
    for _,p in ipairs(parts) do if p.solid then index(objects,p) end end
    local first = #objects.all+1
    local rooms = require("games.linden.klint.breakers.flint.rooms")
    for n=0,2 do
        local layer = n==0 and objects or objects.polizeiFloors[n]
        local base = setmetatable({height=function() return Site.floor(n) end},{__index=layer})
        local group = base:group({x=Site.x,z=Site.z,yaw=math.deg(Site.yaw)})
        rooms[n](function(id,x,z,yaw,lift,scale)
            group:place(id,{x=x,z=z,yaw=yaw,lift=lift,scale=scale})
        end)
    end
    Flint.lights = require("games.linden.placements.eigenheim.lighting")(objects.all,first)
end

return Flint
