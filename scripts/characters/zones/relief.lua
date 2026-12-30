-- Look at a garment from the front or from behind as a grid of depths.
local Relief = {}
Relief.__index = Relief
-- The figure looks along -Z. Cloth on the far side never belongs to the view.
local middle = -0.02

-- Columns grow with x and rows with y. Both count from zero in steps of one cell.
function Relief.new(left, bottom, right, top, cell)
    return setmetatable({left = left, bottom = bottom, cell = cell, depth = {},
                         columns = math.floor((right - left) / cell + 0.5), rows = math.floor((top - bottom) / cell + 0.5)}, Relief)
end

function Relief:at(column, row)
    return self.depth[row * (self.columns + 1) + column]
end

local function fill(self, ax, ay, az, bx, by, bz, cx, cy, cz)
    local area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
    if math.abs(area) < 1e-9 then return end
    local cell, depth, stride = self.cell, self.depth, self.columns + 1
    local first = math.max(0, math.ceil((math.min(ax, bx, cx) - self.left) / cell))
    local last = math.min(self.columns, math.floor((math.max(ax, bx, cx) - self.left) / cell))
    for row = math.max(0, math.ceil((math.min(ay, by, cy) - self.bottom) / cell)),
              math.min(self.rows, math.floor((math.max(ay, by, cy) - self.bottom) / cell)) do
        local y = self.bottom + row * cell
        for column = first, last do
            local x = self.left + column * cell
            local v = ((x - ax) * (cy - ay) - (y - ay) * (cx - ax)) / area
            local w = ((y - ay) * (bx - ax) - (x - ax) * (by - ay)) / area
            if v > -1e-4 and w > -1e-4 and v + w < 1.0001 then
                local z, slot = (1 - v - w) * az + v * bz + w * cz, row * stride + column
                if not depth[slot] or z > depth[slot] then depth[slot] = z end
            end
        end
    end
end

-- Draw the triangles of one side and keep the cloth nearest to somebody looking at it.
function Relief:draw(points, corners, back, wanted)
    local side = back and 1 or -1
    for i = 1, #corners, 3 do
        local a, b, c = 3 * corners[i], 3 * corners[i + 1], 3 * corners[i + 2]
        if (points[a] > middle) == back and wanted(corners[i]) then
            fill(self, points[a - 2], points[a - 1], side * points[a], points[b - 2], points[b - 1], side * points[b],
                 points[c - 2], points[c - 1], side * points[c])
        end
    end
end

-- Report whether cloth covers this cell and its surroundings run on without a step.
function Relief:smooth(column, row, step)
    local z = self:at(column, row)
    if not z then return false end
    local west, east = self:at(column - 1, row), self:at(column + 1, row)
    local south, north = self:at(column, row - 1), self:at(column, row + 1)
    return not (west and east and math.abs(west + east - 2 * z) > step
        or south and north and math.abs(south + north - 2 * z) > step)
end

return Relief
