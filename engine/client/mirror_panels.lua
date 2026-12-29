-- Mirrors that hang beside each other on one wall share a panel, so a single picture serves the whole row.
-- Its key stays the same when the list of nearby objects is built again.
local Panels = {}
local abs, max, min = math.abs, math.max, math.min
local gap = 1.2

-- A level frame on the wall: n points into the room, u runs to the right of somebody behind the glass.
local function hang(item, glass)
    local size, s, c = item.scale, math.sin(item.yaw), math.cos(item.yaw)
    local ux, uz = -c, s
    local middle = -(glass.left + glass.right) / 2 * size
    local half = (glass.right - glass.left) / 2 * size
    local x, z = item.x + item.s * glass.z, item.z + item.c * glass.z
    local along = x * ux + z * uz + middle
    return {nx = s, nz = c, ux = ux, uz = uz, plane = x * s + z * c, left = along - half, right = along + half,
            bottom = item.y + glass.bottom * size, top = item.y + glass.top * size}
end

local function adjoining(a, b)
    return abs(a.nx - b.nx) + abs(a.nz - b.nz) < 0.001 and abs(a.plane - b.plane) < 0.002
        and abs(a.bottom - b.bottom) + abs(a.top - b.top) < 0.2
        and b.left - a.right < gap and a.left - b.right < gap
end

local function join(a, b)
    a.left, a.right = min(a.left, b.left), max(a.right, b.right)
    a.bottom, a.top = min(a.bottom, b.bottom), max(a.top, b.top)
end

function Panels.collect(items, glasses)
    local single, result = {}, {}
    for _, item in ipairs(items) do
        local glass = glasses[item.shape.id]
        if glass and not item.qw then single[#single + 1] = hang(item, glass) end
    end
    table.sort(single, function(a, b) return a.left < b.left end)
    for _, panel in ipairs(single) do
        local row
        for _, other in ipairs(result) do row = row or adjoining(other, panel) and other end
        if row then join(row, panel) else result[#result + 1] = panel end
    end
    for _, panel in ipairs(result) do
        panel.key = ("%.2f %.2f %.2f %.2f"):format(panel.nx, panel.plane, panel.left, panel.bottom)
    end
    return result
end

return Panels
