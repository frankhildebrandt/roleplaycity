local Leaf = require("games.linden.doors.leaf")
local Plan = {}
Plan.__index = Plan

function Plan.new(site, index)
    return setmetatable({site=site, parts={}, solids={}, lights={}, doors={}, id=16150000+index*10},Plan)
end

function Plan:box(...)
    self.parts[#self.parts+1] = {...}
end

function Plan:tri(...)
    self.parts[#self.parts+1] = {kind="tri",...}
end

function Plan:joint(x,y,z,w,d,darkness)
    self.parts[#self.parts+1] = {x,y,z,w,d,darkness,kind="joint"}
end

function Plan:wall(x,y,z,w,h,d,color,step)
    self:box(x,y,z,w,h,d,color)
    local o = self.site.origin
    self.solids[#self.solids+1] = {x=o.x+x,y=y-h/2,z=o.z+z,w=w,h=h,d=d,volume=true,step=step}
end

function Plan:light(x,y,z,r,color,power)
    local o = self.site.origin
    self.lights[#self.lights+1] = {o.x+x,y,o.z+z,r,color,power,true}
end

local function reachable(door,player)
    return (player.state.floor or 0)==door.floor and math.abs(player.x-door.x)<door.w/2+0.18
        and math.abs(player.z-door.z)<1.3
end

-- Sliding leaves are indexed over their entire travel, including the pockets behind each jamb.
function Plan:door(x,y,z,w,h,style)
    local o = self.site.origin
    local entry = style=="entry"
    local door = {x=o.x+x,y=y,z=o.z+z,w=w,h=h,d=0.12,floor=entry and 0 or self.site.floor,
        style=style,automatic=entry,reachable=reachable,yaw=0,cos=1,sin=0,swing=0,depth=0,
        id=self.id+#self.doors+1,leaves={}}
    for side=-1,1,2 do
        local box = Leaf.add(door,side)
        Leaf.pose(door.leaves[#door.leaves],0,box)
    end
    self.doors[#self.doors+1] = door
end

function Plan:install(objects)
    local half = objects.size/2
    for _,b in ipairs(self.solids) do
        local x,z = b.x+half,b.z+half
        objects.solids:add(b,x-b.w/2,z-b.d/2,x+b.w/2,z+b.d/2)
    end
    for _,d in ipairs(self.doors) do
        local x,z = d.x+half,d.z+half
        objects.klintDoors[#objects.klintDoors+1] = d
        objects.doors:add(d,x,z,x,z)
        for _,leaf in ipairs(d.leaves) do
            objects.solids:add(leaf.box,x-d.w-0.1,z-0.1,x+d.w+0.1,z+0.1)
        end
    end
end

return Plan
