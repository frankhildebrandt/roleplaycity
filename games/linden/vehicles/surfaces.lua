local Surfaces = {}

function Surfaces.quad(g, a, b, c, d, color)
    g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    g:triangle(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], color)
end

-- Matching tangent arcs keep adjacent shell rings watertight at each level of detail.
local function outline(row, steps)
    local y, w, front, rear, radius = unpack(row)
    local points = {}
    for corner = 0, 3 do
        local x = (corner == 0 or corner == 3) and radius-w or w-radius
        local z = corner < 2 and front+radius or rear-radius
        for i = 0, steps do
            local angle = (corner - 2 + i/steps) * math.pi/2
            points[#points+1] = {x + radius*math.cos(angle), y, z + radius*math.sin(angle)}
        end
    end
    return points
end

local function cap(g, row, color, top)
    for i = 2, #row-1 do
        local a, b, c = row[1], row[i], row[i+1]
        if top then b, c = c, b end
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    end
end

function Surfaces.shell(g, rows, color, steps)
    local last
    for _, row in ipairs(rows) do
        local nextRow = outline(row, steps or 1)
        if last then
            for i = 1, #last do
                local j = i % #last + 1
                Surfaces.quad(g, last[i], nextRow[i], nextRow[j], last[j], row[6] or color)
            end
        elseif color then
            cap(g, nextRow, color, false)
        end
        last = nextRow
    end
    if color then cap(g, last, rows[#rows][6] or color, true) end
end

return Surfaces
