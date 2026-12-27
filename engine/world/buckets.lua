-- Sparse spatial index for static world features. All coordinates are in metres.
local Buckets = {}
Buckets.__index = Buckets
local floor = math.floor

function Buckets.new(size)
    return setmetatable({size = size}, Buckets)
end

function Buckets:add(object, x1, z1, x2, z2)
    for i = floor(x1 / self.size), floor(x2 / self.size) do
        for j = floor(z1 / self.size), floor(z2 / self.size) do
            local key = i + 65536 * j
            local list = self[key] or {}
            list[#list + 1] = object
            self[key] = list
        end
    end
end

function Buckets:at(x, z)
    return self[floor(x / self.size) + 65536 * floor(z / self.size)]
end

return Buckets
