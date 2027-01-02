local Sliding = require("games.linden.klint.sliding")
local Build = {}
Build.__index = Build

-- Local origin is the centre of the south threshold. Negative Z leads indoors.
function Build.new(id,address,x,z,half,depth,design)
    return setmetatable({
        id=id,address=address,x=x,y=0.02,z=z,yaw=0,half=half,depth=depth,
        design=design, height=design.shop and 4 or 7.6,
        boxes={},panes={},solids={},seats={},doors={},props={},lights={},labels={},
    },Build)
end

function Build:box(...)
    self.boxes[#self.boxes+1] = {...}
end

-- A clear pane whose coated side faces the street.
function Build:pane(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self.panes[#self.panes+1] = {x,y,z,w,h,d}
end

function Build:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=self.x+x,y=self.y+y-h/2,z=self.z+z,w=w,h=h,d=d,volume=true}
end

function Build:wall(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
    self:box(x,y,z,w,h,d,color)
end

-- The street front alone, before a dark wall that stands for the room behind it.
function Build:facade(k)
    for _,box in ipairs(self.boxes) do
        local z,d = box[3],box[6]
        if z>-0.6 and z+d/2>-0.3 then k:box(unpack(box)) end
    end
    k:box(0,self.height/2,-0.7,2*self.half,self.height,0.1,0x37342f)
end

function Build:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=self.x+x,z=self.z+z,yaw=yaw or 0,y=self.y+(lift or 0)}
end

function Build:seat(x,z,yaw)
    self.seats[#self.seats+1] = {x=self.x+x,z=self.z+z,yaw=yaw}
end

-- A design can dim all of its lamps at once. Only a lamp before the threshold counts as a street lamp.
function Build:light(x,y,z,r,color,power)
    self.lights[#self.lights+1] = {self.x+x,self.y+y,self.z+z,r,color,power*(self.design.dim or 1),z>0,1.5}
end

function Build:sign(name,x,y,z,size,yaw,ink,serif)
    self.labels[#self.labels+1] = {name,self.x+x,self.y+y,self.z+z,size,math.rad(yaw),ink,0.036,serif=serif}
end

-- Door numbers are stable across content changes elsewhere on the island.
function Build:door(index,x,z,width,degrees,style)
    self.doors[#self.doors+1] = Sliding.new({id=16130000+self.id*100+index,x=self.x+x,y=self.y,z=self.z+z,
        w=width,h=2.45,floor=0,yaw=math.rad(degrees),style=style,automatic=style=="entry"})
end

function Build:install(objects)
    for _,p in ipairs(self.props) do
        local lift = p.y-objects.height(p.x,p.z)
        objects:place(p.id,{x=p.x,z=p.z,yaw=p.yaw,lift=lift}).fixed = true
    end
    for _,d in ipairs(self.doors) do Sliding.install(objects,d) end
end

return Build
