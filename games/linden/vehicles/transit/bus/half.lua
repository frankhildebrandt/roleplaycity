local Body = require("games.linden.vehicles.coachwork.body")
local Sheet = require("games.linden.vehicles.coachwork.sheet")
-- One side of a body. Everything is given for the right side, the left one shows its reflection.
local Half = setmetatable({}, {__index = Body})
Half.__index = Half

local Mirror = {}
Mirror.__index = Mirror

function Mirror:triangle(ax,ay,az, bx,by,bz, cx,cy,cz, color)
    if type(color) == "table" then color = {color[1], color[3], color[2]} end
    self.g:triangle(-ax,ay,az, -cx,cy,cz, -bx,by,bz, color)
end

function Mirror:box(x, y, z, w, h, d, color, yaw, pitch, roll)
    self.g:box(-x,y,z, w,h,d, color, yaw and -yaw, pitch, roll and -roll)
end

function Mirror:tube(x, y, z, u, v, w, ...)
    self.g:tube(-x,y,z, -u,v,w, ...)
end

function Half.new(body, side)
    local half = {side = side}
    for key, value in pairs(body) do half[key] = value end
    half.g = side < 0 and setmetatable({g = body.g}, Mirror) or body.g
    return setmetatable(half, Half)
end

function Half:triangle(a, b, c, color)
    Sheet.triangle(self, a, b, c, color, true)
end

return Half
