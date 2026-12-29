local Visibility = {}
local floor, max, min = math.floor, math.max, math.min
local sight = require("engine.client.sight")
local scale = {0.75, 1, 1.3, 1.6}
local padding = 24

-- Keep the standard door and furniture range even at the lowest setting.
local function reach(item, range)
    if range == 1 then
        if item.range >= 90 then return max(90, item.range * 0.8) end
        return item.range * 0.8
    end
    local level = sight[range]
    if level.extension then return item.range + min(level.extension, item.range * level.scale) end
    return item.range
end

-- Include eight metres of movement, camera zoom, sliding doors and LOD hysteresis.
function Visibility.near(item, x, z, range)
    local dx, dz = item.cx - x, item.cz - z
    local limit = reach(item, range) + item.radius + padding
    return dx*dx + dz*dz <= limit*limit
end

-- Merge adjacent buckets once, keeping the first occurrence of overlapping props.
local function region(index, left, right, top, bottom)
    local seen, items = {}, {}
    for i = left, right do
        for j = top, bottom do
            local bucket = index:at(i * index.size, j * index.size)
            for _, item in ipairs(bucket or {}) do
                if not seen[item] then
                    seen[item] = true
                    items[#items + 1] = item
                end
            end
        end
    end
    return {index = index, left = left, right = right, top = top, bottom = bottom, items = items}
end

-- Preserve the order of the spatial index. Refilter distances even within the same buckets.
function Visibility.collect(index, point, range, previous)
    local x, z, size = point.x, point.z, index.size
    if not size then return index:at(x, z) or {} end
    local offset = padding + (sight[range].extension or 0)
    local left, right = floor((x - offset) / size), floor((x + offset) / size)
    local top, bottom = floor((z - offset) / size), floor((z + offset) / size)
    if not previous or previous.index ~= index or previous.left ~= left or previous.right ~= right
        or previous.top ~= top or previous.bottom ~= bottom then
        previous = region(index, left, right, top, bottom)
    end
    local result = {}
    for _, item in ipairs(previous.items) do
        if Visibility.near(item, x, z, range) then result[#result + 1] = item end
    end
    return result, previous
end

function Visibility.limits(self, item)
    local radius, factor = item.radius, scale[self.detail] * (self.lod or 1)
    return reach(item, self.range), max(16, radius * 3.2) * factor, max(56, radius * 10) * factor
end

-- Only the main camera updates the hysteresis shared with the shadow pass, which gives its reach.
function Visibility.level(self, item, camera, sx, sz, shadow)
    local dx, dz = item.cx - camera.eye.x, item.cz - camera.eye.z
    local radius, distance = item.radius, dx*dx + dz*dz
    local previous = self.levels[item]
    local track = not shadow and not camera.reflected and not camera.overview and not camera.prediction
    local limit, close, middle = Visibility.limits(self, item)
    if previous then limit = limit + 4 end
    if shadow then
        limit = min(shadow, limit)
    elseif camera.overview then
        limit = max(240, item.range, limit)
    end
    if distance > (limit + radius)^2 then
        if track then self.levels[item] = nil end
        return
    end
    if not shadow and not camera.overview and dx*sx + dz*sz < -radius then return end
    if camera.reflected then
        if distance > (max(8, min(60, radius * 28)) + radius)^2 then return end
        if distance < 8^2 then return 0 end
        return distance < 36^2 and 1 or 2
    end
    if not camera.overview then
        if previous == 0 then close = close * 1.12 end
        if previous and previous <= 1 then middle = middle * 1.1 end
    end
    local level = distance < close*close and 0 or distance < middle*middle and 1 or 2
    if track then self.levels[item] = level end
    return level
end

return Visibility
