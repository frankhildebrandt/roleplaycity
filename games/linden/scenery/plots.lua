local Plots = {}
local amber, pine = 0xffb637, 0x1d4645

local function contains(cell, x, z)
    local u, v = x - cell.x, z - cell.z
    return u >= -24 and u < 24 and v >= -24 and v < 24
end

local function marker(g, cell, x, y, z, corner, detail)
    if not contains(cell, x, z) then return end
    x, z = x - cell.x, z - cell.z
    local h = corner and 2.4 or 1.24
    g:box(x, y + h / 2, z, 0.18, h, 0.18, pine)
    g:box(x, y + h - 0.22, z, 0.21, 0.44, 0.21, amber)
    if detail < 2 then g:box(x, y + h - 0.59, z, 0.19, 0.12, 0.19, 0xfff0cc) end
end

function Plots.draw(g, cell, plot, detail)
    local x, y, z = plot.x, plot.y, plot.z
    local nx, nz = math.ceil(plot.w / 12), math.ceil(plot.d / 12)
    for _, sign in ipairs({-1, 1}) do
        for i = 0, nx do
            marker(g, cell, x + plot.w * (i / nx - 0.5), y, z + plot.d / 2 * sign,
                   i == 0 or i == nx, detail)
        end
        for i = 1, nz - 1 do
            marker(g, cell, x + plot.w / 2 * sign, y, z + plot.d * (i / nz - 0.5), false, detail)
        end
        local edge = z + sign * plot.d / 2
        if contains(cell, x, edge) then
            local u, v = x - cell.x, edge - cell.z
            for _, dx in ipairs({-2, 2}) do g:box(u + dx, y + 1.45, v, 0.16, 2.9, 0.14, pine) end
            g:box(u, y + 2.16, v, 5.5, 1.88, 0.18, pine)
            g:box(u, y + 3.08, v, 5.5, 0.1, 0.22, amber)
        end
    end
end

function Plots.label(fonts, cell, plot)
    for _, side in ipairs({-1, 1}) do
        local x, y, z = plot.x, plot.y, plot.z + side * plot.d / 2
        if contains(cell, x, z) then
            for _, face in ipairs({-1, 1}) do
                local yaw, at = face == 1 and 0 or math.pi, z + 0.102 * face
                fonts.bold:sign(plot.id .. "  ·  BAUFLÄCHE", x, y + 2.68, at, 0.355, yaw, amber, 0.04)
                fonts.serif:sign(plot.name, x, y + 2.15, at, 0.52, yaw, 0xfff7e0, 0)
                fonts.body:sign(plot.w .. " m  ×  " .. plot.d .. " m", x, y + 1.62, at, 0.32, yaw, 0xfff7e0, 0)
            end
        end
    end
end

return Plots
