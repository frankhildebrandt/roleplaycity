local Mesh = {}
Mesh.__index = Mesh

-- Work in millimetres while building a piece. Only the uploaded mesh survives.
function Mesh.cached(build)
    local models = {}
    return function(key, ...)
        if not models[key] then
            local mesh = setmetatable({geometry = Geometry.new()}, Mesh)
            build(mesh, ...)
            mesh.geometry:upload()
            models[key] = mesh.geometry
        end
        return models[key]
    end
end

function Mesh:triangle(a, b, c, color)
    self.geometry:triangle(a[1]/1000, a[2]/1000, a[3]/1000, b[1]/1000, b[2]/1000, b[3]/1000,
                           c[1]/1000, c[2]/1000, c[3]/1000, color)
end

function Mesh:tube(a, b, radius, color, tip, sides)
    self.geometry:tube(a[1]/1000, a[2]/1000, a[3]/1000, b[1]/1000, b[2]/1000, b[3]/1000,
                       radius/1000, (tip or radius)/1000, sides or 6, color)
end

function Mesh:oval(x, y, z, w, h, d, color, sides)
    self.geometry:oval(x/1000, y/1000, z/1000, w/1000, h/1000, d/1000, sides or 10, color)
end

function Mesh:box(x, y, z, w, h, d, color, roll)
    self.geometry:box(x/1000, y/1000, z/1000, w/1000, h/1000, d/1000, color, 0, 0, roll or 0)
end

-- Rows run from left to right across the front of the garment.
function Mesh:strip(lower, upper, color)
    for i = 1, #lower - 1 do
        if upper[i] ~= upper[i+1] then self:triangle(lower[i], upper[i], upper[i+1], color) end
        if lower[i] ~= lower[i+1] then self:triangle(lower[i], upper[i+1], lower[i+1], color) end
    end
end

-- Sweep an elliptical profile around Y. Each row gives height, radii and the incoming face color.
function Mesh:loft(profile, sides, shape)
    local last
    for _, row in ipairs(profile) do
        local y, w, d, color = unpack(row)
        local points = {}
        for i = 1, sides do
            local angle = 2 * math.pi * (i - 1) / sides
            local x, z = w * math.sin(angle), -d * math.cos(angle)
            if w == 0 then
                points[i] = points[1] or (shape and shape(0, y, 0, angle)) or {0, y, 0}
            elseif shape then
                points[i] = shape(x, y, z, angle)
            else
                points[i] = {x, y, z}
            end
        end
        points[sides+1] = points[1]
        if last then self:strip(last, points, color) end
        last = points
    end
end

return Mesh
