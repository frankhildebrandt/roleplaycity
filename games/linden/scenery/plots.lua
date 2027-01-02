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
    g:box(x, y + h / 2 - 0.01, z, 0.18, h - 0.02, 0.18, pine)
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
        if sign > 0 and contains(cell, x, edge) then
            local u, v = x - cell.x, edge - cell.z
            for _, dx in ipairs({-1.06, 1.06}) do g:box(u + dx, y + 0.946, v, 0.088, 1.891, 0.092, pine) end
            g:box(u, y + 1.68, v, 2.58, 0.62, 0.132, pine)
            g:box(u, y + 1.97, v, 2.58, 0.048, 0.161, amber)
        end
    end
end

function Plots.label(fonts, cell, plot)
    local x, y, z = plot.x, plot.y, plot.z + plot.d / 2
    if not contains(cell, x, z) then return end
    for _, face in ipairs({-1, 1}) do
        local yaw = face == 1 and 0 or math.pi
        fonts.bold:sign(plot.id, x, y + 1.66, z + 0.101 * face, 0.452, yaw, 0xfff7e0, 0.073)
    end
end

return Plots
