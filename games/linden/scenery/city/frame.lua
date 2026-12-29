local Kit = require("games.linden.scenery.traces.kit")
local Frame = setmetatable({}, {__index = Kit})
Frame.__index = Frame
Frame.bevel = require("games.linden.scenery.city.bevel")

function Frame.new(g, cell, site, detail)
    local k = Kit.new(g, cell, site)
    k.detail = detail
    return setmetatable(k, Frame)
end

-- Keep reusable cups, posters and shades in the same frame as the furniture below them.
function Frame:at(x, y, z, degrees)
    local yaw = self.yaw + math.rad(degrees or 0)
    return setmetatable({
        g = self.g, detail = self.detail, c = math.cos(yaw), s = math.sin(yaw), yaw = yaw,
        x = self.x + x*self.c + z*self.s, y = self.y+y, z = self.z + z*self.c - x*self.s,
    }, Frame)
end

function Frame:oval(x,y,z, rx,ry,rz, sides,color)
    if math.abs(self.s) > 0.5 then rx, rz = rz, rx end
    self.g:oval(self.x + x*self.c + z*self.s,self.y+y,self.z + z*self.c - x*self.s,
        rx,ry,rz,sides,color)
end

return Frame
