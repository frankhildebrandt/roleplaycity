local Kit = require("games.linden.scenery.buildings.kit")
local Frame = setmetatable({inset = 0.31}, {__index = Kit})
Frame.__index = Frame

-- Rotate one quarter turn about Y. The Kit still handles the half turn and tile origin.
function Frame.turn(k)
    return setmetatable({parent = k, detail = k.detail, b = k.b}, Frame)
end

-- A point of the turned frame as its parent sees it.
function Frame.place(x, z)
    return z, -x
end

function Frame:tri(x, y, z, u, v, w, a, h, c, color)
    self.parent:tri(z, y, -x, w, v, -u, c, h, -a, color)
end

function Frame:box(x, y, z, w, h, d, color, roll, pitch)
    self.parent:box(z, y, -x, d, h, w, color, -(pitch or 0), roll)
end

function Frame:tube(x, y, z, tx, ty, tz, r, tip, sides, color)
    self.parent:tube(z, y, -x, tz, ty, -tx, r, tip, sides, color)
end

function Frame:hem(top, draw)
    self.parent:hem(top, draw, math.pi/2)
end

-- Keep the site's world-aligned collision box intact. Leave room for sills, steps and flowers.
function Frame.size(b)
    local w, d = b.w, b.d
    if b.yaw == 90 then w, d = d, w end
    return w - 2*Frame.inset, d - 0.96
end

-- Left and right as seen from the street, before either rotation.
function Frame.joined(b, s)
    if s < 0 then return b.joinLeft end
    return b.joinRight
end

return Frame
