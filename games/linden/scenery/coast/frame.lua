local Frame = {cream = 0xffefd0, timber = 0x976543, iron = 0x28414c, red = 0xd95139}
Frame.__index = Frame

-- A common local frame keeps the two harbours aligned to their different shorelines.
function Frame.new(g, cell, site, detail)
    return setmetatable({
        g = g, detail = detail, x = site.x - cell.x, y = site.y, z = site.z - cell.z,
        c = math.cos(site.yaw), s = math.sin(site.yaw), yaw = site.yaw,
    }, Frame)
end

function Frame:box(x, y, z, w, h, d, color)
    self.g:box(self.x + x * self.c + z * self.s, self.y + y, self.z + z * self.c - x * self.s,
        w, h, d, color, self.yaw)
end

-- A dark line on a level floor that swallows this share of its light, see Geometry::joint.
function Frame:joint(x, y, z, w, d, darkness)
    self.g:joint(self.x + x * self.c + z * self.s, self.y + y, self.z + z * self.c - x * self.s,
        w, d, darkness, math.deg(self.yaw))
end

function Frame:tube(x, y, z, u, v, w, r, tip, sides, color)
    local c, s = self.c, self.s
    self.g:tube(self.x + x*c + z*s, self.y + y, self.z + z*c - x*s,
        self.x + u*c + w*s, self.y + v, self.z + w*c - u*s, r, tip, sides, color)
end

function Frame:tri(x, y, z, u, v, w, a, b, d, color)
    local c, s = self.c, self.s
    self.g:triangle(self.x + x*c + z*s, self.y + y, self.z + z*c - x*s,
        self.x + u*c + w*s, self.y + v, self.z + w*c - u*s,
        self.x + a*c + d*s, self.y + b, self.z + d*c - a*s, color)
end

-- What the callback draws hangs below this height and swings across the frame.
function Frame:hem(top, draw)
    local first = self.g:vertexCount()
    draw()
    self.g:hem(first, self.y + top, -self.yaw)
end

-- What the callback draws flies from the pole at this place.
function Frame:flag(x, z, draw)
    local first = self.g:vertexCount()
    draw()
    self.g:flag(first, self.x + x*self.c + z*self.s, self.z + z*self.c - x*self.s)
end

function Frame:lifeRing(x, y, z)
    local u, v = 0.39, 0
    for i = 1, 12 do
        local a = i * math.pi / 6
        local dx, dy = math.cos(a) * 0.39, math.sin(a) * 0.39
        self:tube(x + u, y + v, z, x + dx, y + dy, z, 0.093, 0.093, 5,
            i % 3 == 2 and self.cream or self.red)
        u, v = dx, dy
    end
end

return Frame
