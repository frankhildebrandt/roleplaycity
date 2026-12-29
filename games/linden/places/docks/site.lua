local Terrain = require("games.linden.island.terrain")
local Site = {}
Site.__index = Site

-- Local +Z points towards the road. Only the arrival is guaranteed to be at apron height.
function Site.new(target, model)
    local yaw = -target.yaw
    local c, s = math.cos(yaw), math.sin(yaw)
    return setmetatable({
        id = target.id, yaw = yaw, c = c, s = s, draw = model.draw, distance = model.distance,
        x = target.x - s*model.distance, z = target.z - c*model.distance,
        y = Terrain.height(target.x, target.z),
        boxes = {}, seats = {}, signs = {}, lamps = {}, benches = {},
    }, Site)
end

function Site:point(x, z)
    return self.x + x*self.c + z*self.s, self.z + z*self.c - x*self.s
end

-- Coloured structural volumes double as the rendered shell. Shaped props supply their own mesh.
function Site:box(x, y, z, w, h, d, color, detail)
    x, z = self:point(x,z)
    if math.abs(self.s) > 0.5 then w, d = d, w end
    self.boxes[#self.boxes+1] = {
        x = x, y = self.y + y - h/2, z = z, w = w, h = h, d = d, volume = true,
        color = color, detail = detail or 3,
    }
end

function Site:seat(x, z, degrees)
    x, z = self:point(x,z)
    self.seats[#self.seats+1] = {x = x, z = z, yaw = self.yaw + math.rad(degrees or 180)}
end

function Site:bench(x, y, z, degrees)
    local yaw = math.rad(degrees or 0)
    local c, s = math.cos(yaw), math.sin(yaw)
    local along = math.abs(s) > 0.5
    self:box(x,y+0.245,z, along and 0.64 or 2.44,0.49,along and 2.44 or 0.64)
    for side = -1, 1, 2 do
        self:seat(x + side*0.56*c, z - side*0.56*s, (degrees or 0)+180)
    end
    self.benches[#self.benches+1] = {x,y,z,degrees}
end

function Site:label(text, x, y, z, size, color, degrees)
    x, z = self:point(x,z)
    self.signs[#self.signs+1] = {text, x, self.y+y, z, size, self.yaw+math.rad(degrees or 0), color, 0.025}
end

function Site:light(x, y, z, radius, color, power, open)
    x, z = self:point(x,z)
    self.lamps[#self.lamps+1] = {x = x, y = self.y+y, z = z, radius = radius, color = color, power = power, open = open}
end

return Site
