local Wall = {}
Wall.__index = Wall

-- A distant facade is a single layer. Even a large offset between glass and
-- plaster can round to the same depth when seen from across town.
function Wall.new(kit, width, offset, color, side)
    return setmetatable({
        kit = kit, half = width / 2, offset = offset, color = color, side = side, bottom = -1.5,
    }, Wall)
end

local function panel(self, left, right, low, high, color)
    local x, z = (left + right) / 2, self.offset
    if self.side then x, z = z, x end
    self.kit:panel(x, (low + high) / 2, z, right - left, high - low, color, self.side)
end

function Wall:fill(top, color)
    panel(self, -self.half, self.half, self.bottom, top, color or self.color)
    self.bottom = top
end

-- Close the three blank walls of a building with openings only on the street.
function Wall.front(kit, w, d, top, color)
    Wall.new(kit, w, -d / 2, color):fill(top)
    for s = -1, 1, 2 do Wall.new(kit, d, s * w / 2, color, true):fill(top) end
    return Wall.new(kit, w, d / 2, color)
end

-- Fill the gaps between evenly spaced openings as part of the same strip.
function Wall:row(y, height, count, spacing, width, glass)
    local low, high = y - height / 2, y + height / 2
    self:fill(low)
    local left = -self.half
    local edge = (count - 1) / 2
    for i = -edge, edge do
        local x = i * spacing
        local color = type(glass) == "function" and glass(x, i) or glass
        panel(self, left, x - width / 2, low, high, self.color)
        panel(self, x - width / 2, x + width / 2, low, high, color)
        left = x + width / 2
    end
    panel(self, left, self.half, low, high, self.color)
    self.bottom = high
end

return Wall
