local Materials = require("games.linden.scenery.materials")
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

-- Fill the gaps between evenly spaced openings as part of the same strip. A pane without a colour stays open.
function Wall:row(y, height, count, spacing, width, glass)
    local low, high = y - height / 2, y + height / 2
    self:fill(low)
    local left = -self.half
    local edge = (count - 1) / 2
    for i = -edge, edge do
        local x = i * spacing
        local color = glass
        if type(glass) == "function" then color = glass(x, i) end
        panel(self, left, x - width / 2, low, high, self.color)
        if color then panel(self, x - width / 2, x + width / 2, low, high, color) end
        left = x + width / 2
    end
    panel(self, left, self.half, low, high, self.color)
    self.bottom = high
end

-- Openings for panes like those of Kit:framed, given by the size of the glass.
function Wall:framed(y, height, count, spacing, width, glass)
    local frame = 2 * Materials.casing
    self:row(y, height + frame, count, spacing, width + frame, function(x, i)
        return Materials.framed(type(glass) == "function" and glass(x, i) or glass)
    end)
end

return Wall
