-- Bags a player has not heard of yet, grouped by whole metres of distance. Taking the closest one needs no sorting,
-- even if somebody enters a place with thousands of them.
local Backlog = {}
Backlog.__index = Backlog
-- After this many metres the order no longer fits and the squares are searched again.
Backlog.reach = 10

function Backlog.new(x, z)
    return setmetatable({x = x, z = z, rings = {}, first = math.huge, count = 0, squares = {}}, Backlog)
end

function Backlog:outdated(x, z)
    return (x - self.x)^2 + (z - self.z)^2 > Backlog.reach^2
end

function Backlog:add(spot, item)
    local ring = math.floor(math.sqrt((spot.x - self.x)^2 + (spot.z - self.z)^2))
    local list = self.rings[ring]
    if not list then
        list = {}
        self.rings[ring] = list
    end
    list[#list+1] = item
    self.first, self.count = math.min(self.first, ring), self.count + 1
end

-- The metre with the closest bags that are left.
function Backlog:ring()
    if self.count == 0 then return end
    while not self.rings[self.first] do self.first = self.first + 1 end
    return self.first
end

function Backlog:take()
    local ring = self:ring()
    local list = self.rings[ring]
    local item = table.remove(list)
    if #list == 0 then self.rings[ring] = nil end
    self.count = self.count - 1
    return item
end

return Backlog
