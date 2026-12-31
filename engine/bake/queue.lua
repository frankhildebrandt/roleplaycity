-- The squares that are still to be baked. Those that look largest from the place of the player come first.
local Queue = {}
Queue.__index = Queue
local stride = 192

function Queue.new(plan)
    local left, squares = {}, {}
    for block = 0, plan.count - 1 do
        local x, z, size = plan.square(block)
        left[block + 1], squares[block] = block, {x = x + size / 2, z = z + size / 2, size = size}
    end
    return setmetatable({left = left, squares = squares, rank = {}}, Queue)
end

local function sort(self, x, z)
    local rank = self.rank
    for _, block in ipairs(self.left) do
        local square = self.squares[block]
        rank[block] = ((square.x - x)^2 + (square.z - z)^2) / square.size^2
    end
    table.sort(self.left, function(a, b)
        if rank[a] ~= rank[b] then return rank[a] > rank[b] end
        return a < b
    end)
    self.x, self.z = x, z
end

-- Take the next square for this place. Nothing comes back once all are done.
function Queue:take(x, z)
    if not self.x or (x - self.x)^2 + (z - self.z)^2 > stride^2 then sort(self, x, z) end
    return table.remove(self.left)
end

return Queue
