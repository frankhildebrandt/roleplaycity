local Sliding = require("games.linden.klint.sliding")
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

-- Furniture drawn by a room design needs only its obstacle. Y is the bottom.
function Plan:solid(x,y,z,w,h,d,step)
    local o = self.site.origin
    self.solids[#self.solids+1] = {x=o.x+x,y=y,z=o.z+z,w=w,h=h,d=d,volume=true,step=step}
end

function Plan:wall(x,y,z,w,h,d,color,step)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y-h/2,z,w,h,d,step)
end

function Plan:light(x,y,z,r,color,power)
    local o = self.site.origin
    self.lights[#self.lights+1] = {o.x+x,y,o.z+z,r,color,power,false}
end

function Plan:door(x,y,z,w,h,style)
    local o = self.site.origin
    local entry = style=="entry"
    self.doors[#self.doors+1] = Sliding.new({x=o.x+x,y=y,z=o.z+z,w=w,h=h,d=0.12,yaw=0,
        floor=entry and 0 or self.site.floor,style=style,automatic=entry,id=self.id+#self.doors+1})
end

function Plan:install(objects)
    local half = objects.size/2
    for _,b in ipairs(self.solids) do
        local x,z = b.x+half,b.z+half
        objects.solids:add(b,x-b.w/2,z-b.d/2,x+b.w/2,z+b.d/2)
    end
    for _,d in ipairs(self.doors) do Sliding.install(objects,d) end
end

return Plan
