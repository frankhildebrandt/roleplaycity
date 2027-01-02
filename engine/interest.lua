local Interest = {}
Interest.__index = Interest

function Interest.new(size)
    return setmetatable({size = size, bins = {}}, Interest)
end

function Interest:index(x, z)
    return math.floor(x / self.size) .. ":" .. math.floor(z / self.size)
end

-- Somebody hidden is nowhere near anybody.
function Interest:update(player)
    if player.hidden then return self:remove(player) end
    local key = self:index(player.x, player.z)
    if player.bin == key then return end
    self:remove(player)
    self.bins[key] = self.bins[key] or {}
    self.bins[key][player.id] = player
    player.bin = key
end

function Interest:remove(player)
    local bin = self.bins[player.bin]
    if not bin then return end
    bin[player.id] = nil
    if not next(bin) then self.bins[player.bin] = nil end
    player.bin = nil
end

function Interest:near(point, radius, visit)
    local size = self.size
    for i = math.floor((point.x - radius) / size), math.floor((point.x + radius) / size) do
        for j = math.floor((point.z - radius) / size), math.floor((point.z + radius) / size) do
            local bin = self.bins[i .. ":" .. j]
            if bin then
                for _, other in pairs(bin) do
                    if (other.x - point.x)^2 + (other.z - point.z)^2 <= radius^2 then
                        visit(other)
                    end
                end
            end
        end
    end
end

return Interest
