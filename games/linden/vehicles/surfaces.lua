local Surfaces = {}

function Surfaces.quad(g, a, b, c, d, color)
    g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    g:triangle(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], color)
end

-- Join horizontal octagons. Each row gives height, half-width, front, rear and bevel.
local function outline(y, w, front, rear, bevel)
    return {
        {-w+bevel, y, front}, {w-bevel, y, front}, {w, y, front+bevel}, {w, y, rear-bevel},
        {w-bevel, y, rear}, {-w+bevel, y, rear}, {-w, y, rear-bevel}, {-w, y, front+bevel},
    }
end

local function cap(g, row, color, top)
    for i = 2, 7 do
        local a, b, c = row[1], row[i], row[i+1]
        if top then b, c = c, b end
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    end
end

function Surfaces.shell(g, rows, color)
    local last
    for _, row in ipairs(rows) do
        local nextRow = outline(unpack(row))
        if last then
            for i = 1, 8 do
                local j = i % 8 + 1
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
