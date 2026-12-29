local Changes = {}
Changes.__index = Changes

function Changes.new(width, height)
    return setmetatable({width = width, size = 4*width*height, peak = 0, jumps = {}}, Changes)
end

-- A small change can prove a dark scene moved. Only large RGB jumps count towards flicker.
function Changes:sample(pixels)
    assert(#pixels == self.size)
    local previous, jumps, peak = self.previous, self.jumps, self.peak
    self.previous = pixels
    if not previous or previous == pixels then return end
    for i = 1, #pixels, 4 do
        local r, g, b = pixels:byte(i, i + 2)
        local x, y, z = previous:byte(i, i + 2)
        local delta = math.max(math.abs(r-x), math.abs(g-y), math.abs(b-z))
        if delta > peak then peak = delta end
        if delta > 40 then jumps[i] = (jumps[i] or 0) + 1 end
    end
    self.peak = peak
end

-- Count each unstable pixel once, optionally within a foreground rectangle.
function Changes:count(row, left, right)
    local start, total = 4*self.width*(row or 0), 0
    for i, n in pairs(self.jumps) do
        if i > start and n >= 3 then
            local x = ((i-1)/4) % self.width
            if not left or x >= left and x < right then total = total + 1 end
        end
    end
    return total
end

return Changes
