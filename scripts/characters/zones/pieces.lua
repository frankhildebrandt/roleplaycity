-- Tell the ornaments sewn on a garment from its cloth, by the same rule the renderer uses to take them off.
local Pieces = {}
Pieces.__index = Pieces
local middle, largest = -0.02, 0.30

local function root(parent, i)
    while parent[i] ~= i do
        parent[i] = parent[parent[i]]
        i = parent[i]
    end
    return i
end

local function round(value) return math.floor(value * 1e5 + 0.5) end

-- Corners at one place belong together even where the texture has a seam.
local function weld(points)
    local parent, known = {}, {}
    for i = 1, #points / 3 do
        local key = (round(points[3 * i - 2]) * 2^18 + round(points[3 * i - 1])) * 2^18 + round(points[3 * i])
        known[key] = known[key] or i
        parent[i] = known[key]
    end
    return parent
end

local function measure(points, parent)
    local boxes = {}
    for i = 1, #points / 3 do
        local key = root(parent, i)
        local box = boxes[key] or {9, 9, 9, -9, -9, -9}
        parent[i], boxes[key] = key, box
        for axis = 1, 3 do
            local value = points[3 * i - 3 + axis]
            box[axis], box[axis + 3] = math.min(box[axis], value), math.max(box[axis + 3], value)
        end
    end
    return boxes
end

function Pieces.new(points, corners)
    local parent = weld(points)
    for i = 1, #corners, 3 do
        local a = root(parent, corners[i])
        parent[root(parent, corners[i + 1])] = a
        parent[root(parent, corners[i + 2])] = a
    end
    return setmetatable({parent = parent, boxes = measure(points, parent)}, Pieces)
end

function Pieces:ornament(corner)
    local box = self.boxes[self.parent[corner]]
    return box[4] - box[1] < largest and box[5] - box[2] < largest
end

-- The area is {left, bottom, width, height} on the figure.
function Pieces:within(corner, area, back)
    local box = self.boxes[self.parent[corner]]
    local x, y = (box[1] + box[4]) / 2 - area[1], (box[2] + box[5]) / 2 - area[2]
    return ((box[3] + box[6]) / 2 > middle) == back and x >= 0 and x < area[3] and y >= 0 and y < area[4]
end

return Pieces
