local Leaf = require("games.linden.doors.leaf")
local Site = require("games.linden.klint.kcpd.site")
local Build = {}
Build.__index = Build
Build.mirror = require("games.linden.klint.kcpd.glass").add

-- Record one floor at a time. Detail meshes are divided at the same boundaries as the street tiles.
function Build.new(level)
    return setmetatable({floor=level,y=Site.heights[level],parts={},solids={},props={},doors={},labels={},lights={}},Build)
end

function Build:box(x,y,z,w,h,d,color,yaw)
    self.parts[#self.parts+1] = {x,y+self.y,z,w,h,d,color,yaw}
end

function Build:post(x,y,z,d,h,color,top,sides)
    self.parts[#self.parts+1] = {x,y+self.y,z,d/2,h,color,(top or d)/2,sides,kind="post"}
end

function Build:joint(x,y,z,w,d,darkness)
    self.parts[#self.parts+1] = {x,y+self.y,z,w,d,darkness,kind="joint"}
end

function Build:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=Site.x+x,y=y+self.y-h/2,z=Site.z+z,w=w,h=h,d=d,volume=true}
end

function Build:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Build:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=Site.x+x,z=Site.z+z,yaw=yaw,y=self.y+(lift or 0)}
end

function Build:sign(text,x,y,z,height,yaw,color)
    self.labels[#self.labels+1] = {text,Site.x+x,self.y+y,Site.z+z,height,math.rad(yaw),color or 0xffebc3,0.036}
end

function Build:light(x,y,z,range,tint,power)
    self.lights[#self.lights+1] = {Site.x+x,self.y+y,Site.z+z,range,tint,power,true}
end

local function reachable(door,player)
    local x,z = player.x-door.x,player.z-door.z
    return (player.state.floor or 0)==door.floor and math.abs(x*door.cos-z*door.sin)<door.w/2+0.18
        and math.abs(x*door.sin+z*door.cos)<1.3
end

function Build:door(x,z,width,degrees,style)
    local yaw = math.rad(degrees)
    local d = {x=Site.x+x,y=self.y+0.012,z=Site.z+z,w=width,h=style=="gate" and 3.15 or 2.45,d=0.14,
        floor=self.floor,yaw=yaw,cos=math.cos(yaw),sin=math.sin(yaw),style=style,leaves={},depth=0,
        swing=0,reachable=reachable,automatic=style=="lift" or style=="entry" or style=="gate",id=16000000+self.floor*100+#self.doors+1}
    self.doors[#self.doors+1] = d
    for side=-1,1,2 do
        local box = Leaf.add(d,side)
        Leaf.pose(d.leaves[#d.leaves],0,box)
    end
    return d
end

local function index(bucket,b,rx,rz)
    local x,z = b.x+24,b.z+24
    bucket:add(b,x-rx,z-rz,x+rx,z+rz)
end

function Build:install(objects)
    local target = objects.polizeiFloors and objects.polizeiFloors[self.floor] or objects
    for _,p in ipairs(self.props) do
        local lift = p.y-target.height(p.x,p.z)
        target:place(p.id,{x=p.x,z=p.z,yaw=p.yaw,lift=lift}).fixed = true
    end
    for _,box in ipairs(self.solids) do index(objects.solids,box,box.w/2,box.d/2) end
    for _,d in ipairs(self.doors) do
        objects.kcpdDoors[#objects.kcpdDoors+1] = d
        index(objects.doors,d,0,0)
        for _,leaf in ipairs(d.leaves) do
            objects.solids:add(leaf.box,d.x+23-d.w,d.z+23-d.w,d.x+25+d.w,d.z+25+d.w)
        end
    end
end

return Build
