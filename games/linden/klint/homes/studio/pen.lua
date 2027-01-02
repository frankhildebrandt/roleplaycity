local Frame = require("games.linden.scenery.city.frame")
local Furnish = require("games.linden.klint.homes.furnish")
local Walls = require("games.linden.klint.homes.walls")
-- One arrangement serves two readers. The storey takes furniture, colliders and lamps from it, the picture on a client
-- takes the custom joinery. Measures count from the middle of the room, X along the street and Z towards it.
local Pen = {}
Pen.__index = Pen

-- Swallows every stroke while only furniture is wanted.
local mute = setmetatable({},{__index=function(self) return function() return self end end})

local function new(level,space)
    return setmetatable({level=level,space=space,x=(space.x1+space.x2)/2,z=(space.z1+space.z2)/2,
        hw=(space.x2-space.x1)/2,hd=(space.z2-space.z1)/2,clear=space.tall or level.clear,seed=level.building.seed},Pen)
end

function Pen.furnishing(level,objects,space)
    local self = new(level,space)
    self.objects = objects
    return self
end

function Pen.drawing(mesh,level,space)
    local self = new(level,space)
    self.mesh = mesh
    return self
end

-- A model of the library. It brings its own colliders and seats.
function Pen:put(id,x,z,yaw,lift,scale)
    if not self.objects then return end
    Furnish.put(self.level,self.objects,id,self.x+x,self.z+z,math.rad(yaw or 0),lift,scale,self.space)
end

function Pen:light(x,y,z,range)
    if not self.objects then return end
    local lamps = self.level.lamps
    lamps[#lamps+1] = {x=self.x+x,y=self.level.y+y,z=self.z+z,space=self.space,range=range or 6,bracket=true}
end

-- A collider that turns with its yaw in degrees.
function Pen:block(x,z,w,d,h,yaw,y)
    if not self.objects then return end
    local solids = self.level.solids
    local before = #solids
    self.level:solid(self.x+x,self.level.y+(y or 0),self.z+z,w,h,d)
    local box = solids[before+1]
    if not yaw or yaw%180==0 or not box then return end
    local turn = self.level.building.yaw+math.rad(yaw)
    box.cos,box.sin = math.cos(turn),math.sin(turn)
    local c,s = math.abs(box.cos),math.abs(box.sin)
    box.rx,box.rz = (c*w+s*d)/2,(s*w+c*d)/2
end

-- A frame to draw in, turned by degrees.
function Pen:at(x,y,z,yaw)
    if not self.mesh then return mute end
    return Frame.new(self.mesh,{x=0,z=0},{x=self.x+x,y=self.level.y+y,z=self.z+z,yaw=math.rad(yaw or 0)},0)
end

local sides = {
    x1={upright=true,sign=1,yaw=90},x2={upright=true,sign=-1,yaw=-90},
    z1={sign=1,yaw=0},z2={sign=-1,yaw=180},
}

-- The place on a wall that faces into the room, as x, z and yaw. Half is the reach along the wall, out the distance to it.
function Pen:spot(name,along,half,out)
    local side,space = sides[name],self.space
    local middle = (side.upright and self.z or self.x)+along
    local depth = Walls.depth(self.level.plan,space,side.upright or false,space[name],middle-(half or 0.1),middle+(half or 0.1))
    local on = -side.sign*(side.upright and self.hw or self.hd)+side.sign*(depth+(out or 0))
    return side.upright and on or along,side.upright and along or on,side.yaw
end

function Pen:wall(name,along,y,half,out)
    local x,z,yaw = self:spot(name,along,half,out)
    return self:at(x,y or 0,z,yaw)
end

-- Lean a model against a wall, or hang it there at a height.
function Pen:lean(id,name,along,lift,out,scale)
    if not self.objects then return end
    local size = (self.objects.library[id] or self.objects:define(id,{})).bounds
    local k = scale or 1
    local x,z,yaw = self:spot(name,along,size.w*k/2,(out or 0.01)+(size.d/2-size.z)*k)
    self:put(id,x,z,yaw,lift,scale)
end

return Pen
