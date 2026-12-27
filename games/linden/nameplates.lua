local function priority(a, b)
    if a.speaking ~= b.speaking then return a.speaking end
    if a.waving ~= b.waving then return a.waving end
    if a.depth ~= b.depth then return a.depth < b.depth end
    return a.id < b.id
end

local function clear(placed, x, y, width)
    for _, other in ipairs(placed) do
        if math.abs(other.y - y) < 34 and x < other.x + other.width + 4 and other.x < x + width + 4 then
            return false
        end
    end
    return true
end

-- Keep names directly above their owners. In a crowd, show the speaker first.
return function(labels, font, w, h)
    table.sort(labels, priority)
    local placed = {}
    for _, label in ipairs(labels) do
        local text = label.name .. (label.waving and " winkt" or "")
        local width = font:width(text, 16, 0) + (label.speaking and 52 or 26)
        local x, y = math.floor(label.x - width / 2), math.floor(label.y - 33)
        if x >= 0 and x + width <= w and y >= 0 and y + 30 <= h and clear(placed, x, y, width) then
            placed[#placed + 1] = {x = x, y = y, width = width, text = text, speaking = label.speaking}
        end
    end
    return placed
end
