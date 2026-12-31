local Sites = require("games.linden.klint.hotels.sites")
local Frame = require("games.linden.scenery.city.frame")
local Interior = {}
Interior.__index = Interior

function Interior.new()
    return setmetatable({},Interior)
end

local function build(s,data)
    local mesh = Geometry.new()
    s.guest:draw(Frame.new(mesh,s,s,0))
    mesh:upload()
    local batches = {}
    for _,p in ipairs(data.items) do
        local batch = batches[p.shape]
        if not batch then
            batch = {model=StaticModel.new(p.shape.file),stream={},items={}}
            batches[p.shape]=batch
        end
        batch.items[#batch.items+1]=p
    end
    return mesh,batches
end

-- Keep the mesh and model instances across lift trips. Only the vertical offsets change.
function Interior:update(world,player)
    local s,n = Sites.guest(player)
    local hotels = world.objects and world.objects.hotels
    local data = s and hotels and hotels[s]
    if self.data==data and self.floor==n then return end
    if self.data~=data then
        if self.mesh then
            self.mesh:release()
            for _,batch in pairs(self.batches) do batch.model:release() end
            self.mesh,self.batches=nil,nil
        end
        self.data=data
        if data then self.mesh,self.batches=build(s,data) end
    end
    self.site,self.floor=data and s,n
    if not data then return end
    self.y=s.heights[n]
    for _,batch in pairs(self.batches) do
        local t=batch.stream
        for i,p in ipairs(batch.items) do
            local j=(i-1)*5
            t[j+1],t[j+2],t[j+3],t[j+4],t[j+5]=p.x,p.y+self.y,p.z,p.yaw,p.scale
        end
    end
end

function Interior:visible(actor)
    local s,n = Sites.guest(actor)
    return not s or self.site==s and self.floor==n
end

function Interior:shows(door)
    return door.hotel~=nil and self.site==door.hotel and self.floor==door.floor
end

function Interior:draw(renderer)
    if not self.site then return end
    renderer:draw(self.mesh,self.site.x,self.y,self.site.z,0,0,0)
    for _,batch in pairs(self.batches) do renderer:objects(batch.model,0,batch.stream) end
end

function Interior:lights(renderer)
    if self.site then self.site.guest:illuminate(renderer,self.y) end
end

function Interior:labels(fonts)
    local s = self.site
    if not s then return end
    local number = s.first+self.floor-1
    fonts.bold:sign(tostring(number),s.x+s.lift+1.79,self.y+2.68,s.z,0.28,math.pi/2,s.trim,0.03)
    for i,p in ipairs(s.guest.numbers) do
        fonts.bold:sign(tostring(100*number+i),s.x+p.x,self.y+1.56,s.z+p.z,0.15,p.yaw,s.trim,0.02)
    end
end

return Interior
