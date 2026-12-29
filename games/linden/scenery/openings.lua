-- Finds the windows of a house in its colliders: gaps in an outer wall with a sill, a lintel and a jamb on each side.
local abs, min, max = math.abs, math.min, math.max
local smallest = 0.25

-- Walls run along one axis, a. Depth, along c, runs across them. Boxes at an odd angle stand for no wall.
local function project(colliders, turned)
    local boxes = {}
    for _, box in ipairs(colliders) do
        local quarter = (box.yaw or 0) / (math.pi / 2)
        local side = math.floor(quarter + 0.5)
        if abs(quarter - side) < 0.01 then
            local w, d = box.w / 2, box.d / 2
            if side % 2 == 1 then w, d = d, w end
            local a, c = box.x, box.z
            if turned then a, c, w, d = c, a, d, w end
            boxes[#boxes + 1] = {a0 = a - w, a1 = a + w, c0 = c - d, c1 = c + d, c = c,
                                 y0 = box.y - box.h / 2, y1 = box.y + box.h / 2}
        end
    end
    return boxes
end

local function slice(boxes, depth)
    local found = {}
    for _, box in ipairs(boxes) do
        if box.c0 < depth + 0.03 and box.c1 > depth - 0.03 then found[#found + 1] = box end
    end
    return found
end

local function edges(boxes, low, high)
    local all, lines = {}, {}
    for _, box in ipairs(boxes) do all[#all + 1], all[#all + 2] = box[low], box[high] end
    table.sort(all)
    for _, value in ipairs(all) do
        if not lines[1] or value - lines[#lines] > 0.002 then lines[#lines + 1] = value end
    end
    return lines
end

-- Mark the free cells between the edges of all boxes in this plane.
local function gaps(boxes, across, up)
    local free, rows = {}, #up - 1
    for i = 1, #across - 1 do
        local a = (across[i] + across[i + 1]) / 2
        for j = 1, rows do
            local y, taken = (up[j] + up[j + 1]) / 2, false
            for _, box in ipairs(boxes) do
                taken = taken or a > box.a0 and a < box.a1 and y > box.y0 and y < box.y1
            end
            free[(i - 1) * rows + j] = not taken
        end
    end
    return free
end

-- Follow one gap through its cells. It is no window when it reaches the end of the wall.
local function follow(free, first, columns, rows)
    local open, left, right, low, high = {first}, columns, 1, rows, 1
    local closed = true
    free[first] = false
    while #open > 0 do
        local cell = table.remove(open)
        local i, j = math.floor((cell - 1) / rows) + 1, (cell - 1) % rows + 1
        left, right, low, high = min(left, i), max(right, i), min(low, j), max(high, j)
        if i == 1 or i == columns or j == 1 or j == rows then closed = false end
        local before, after = i > 1 and -rows or 0, i < columns and rows or 0
        for _, step in ipairs({before, after, j > 1 and -1 or 0, j < rows and 1 or 0}) do
            if step ~= 0 and free[cell + step] then
                free[cell + step] = false
                open[#open + 1] = cell + step
            end
        end
    end
    return closed, left, right, low, high
end

-- The outside has a free view, a partition has walls on both sides.
local function outer(boxes, hole)
    local a, y = (hole.a0 + hole.a1) / 2, (hole.y0 + hole.y1) / 2
    local before, behind = true, true
    for _, box in ipairs(boxes) do
        if a > box.a0 and a < box.a1 and y > box.y0 and y < box.y1 then
            if box.c0 > hole.c then before = false end
            if box.c1 < hole.c then behind = false end
        end
    end
    return before or behind
end

local function search(boxes, depth, result)
    local wall = slice(boxes, depth)
    local across, up = edges(wall, "a0", "a1"), edges(wall, "y0", "y1")
    local columns, rows = #across - 1, #up - 1
    local free = gaps(wall, across, up)
    for cell = 1, columns * rows do
        if free[cell] then
            local closed, left, right, low, high = follow(free, cell, columns, rows)
            local hole = {a0 = across[left], a1 = across[right + 1], y0 = up[low], y1 = up[high + 1], c = depth}
            if closed and hole.a1 - hole.a0 > smallest and hole.y1 - hole.y0 > smallest and outer(boxes, hole) then
                result[#result + 1] = hole
            end
        end
    end
end

-- Neighbouring planes through the same wall find the same gap again.
local function known(holes, hole)
    for _, other in ipairs(holes) do
        if abs(other.c - hole.c) < 0.5 and other.a0 < hole.a1 and hole.a0 < other.a1
            and other.y0 < hole.y1 and hole.y0 < other.y1 then return true end
    end
end

-- Every sill marks a plane that may hold windows.
local function planes(boxes)
    local depths = {}
    for _, box in ipairs(boxes) do
        local seen = box.c1 - box.c0 > 0.7 or box.y1 < 0.15 or box.a1 - box.a0 < smallest
        for _, depth in ipairs(depths) do seen = seen or abs(depth - box.c) < 0.02 end
        if not seen then depths[#depths + 1] = box.c end
    end
    return depths
end

-- Returns the windows as x, y, z with their width and height. A turned one lies along z.
return function(colliders)
    local windows = {}
    for _, turned in ipairs({false, true}) do
        local boxes, holes = project(colliders, turned), {}
        for _, depth in ipairs(planes(boxes)) do
            local found = {}
            search(boxes, depth, found)
            for _, hole in ipairs(found) do
                if not known(holes, hole) then holes[#holes + 1] = hole end
            end
        end
        for _, hole in ipairs(holes) do
            local a = (hole.a0 + hole.a1) / 2
            windows[#windows + 1] = {
                x = turned and hole.c or a, z = turned and a or hole.c, y = (hole.y0 + hole.y1) / 2,
                w = hole.a1 - hole.a0, h = hole.y1 - hole.y0, turned = turned,
            }
        end
    end
    return windows
end
