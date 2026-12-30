local Face = require("games.linden.character.face")
local Mesh = {sx = 0.001, sy = 0.001, sz = 0.001}
Mesh.__index = Mesh

-- Share fitted geometry across avatars. A decoded look keeps its pieces alive until it is replaced.
local worn = setmetatable({}, {__mode = "k"})
local faces = setmetatable({}, {__mode = "k"})

-- A piece on the head names its seat, which returns the place and the pitch in the bind pose of the rig. It then
-- bends along with the finer shape of the face below it.
function Mesh.cached(build, seat)
    local models = setmetatable({}, {__mode = "v"})
    return function(look, key, ...)
        local face = ""
        if seat then
            face = faces[look] or Face.key(look)
            faces[look] = face
            if face ~= "" then key = table.concat({key, look.body, face}, ":") end
        end
        local model = models[key]
        if not model then
            model = Geometry.new()
            local mesh = setmetatable({geometry = model}, Mesh)
            build(mesh, look, ...)
            if face ~= "" then model:follow(Face.field(look), seat(look)) end
            model:upload()
            models[key] = model
        end
        if not worn[look] then worn[look] = {} end
        worn[look][model] = true
        return model
    end
end

-- Masks are drawn around the point between the eyes.
function Mesh.eyes(look)
    return 0, look.body == 2 and 1.588 or 1.700, 0, 0
end

-- Convert millimetres to metres with optional axis scales. Keep stitches at their original gauge.
function Mesh:scale(x, y, z)
    self.sx, self.sy, self.sz = x/1000, y/1000, z/1000
end

function Mesh:triangle(a, b, c, color)
    local x, y, z = self.sx, self.sy, self.sz
    self.geometry:triangle(a[1]*x, a[2]*y, a[3]*z, b[1]*x, b[2]*y, b[3]*z, c[1]*x, c[2]*y, c[3]*z, color)
end

function Mesh:tube(a, b, radius, color, tip, sides)
    local x, y, z = self.sx, self.sy, self.sz
    self.geometry:tube(a[1]*x, a[2]*y, a[3]*z, b[1]*x, b[2]*y, b[3]*z,
                       radius/1000, (tip or radius)/1000, sides or 6, color)
end

function Mesh:oval(x, y, z, w, h, d, color, sides)
    self.geometry:oval(x*self.sx, y*self.sy, z*self.sz, w*self.sx, h*self.sy, d*self.sz, sides or 10, color)
end

function Mesh:box(x, y, z, w, h, d, color, roll)
    self.geometry:box(x*self.sx, y*self.sy, z*self.sz, w*self.sx, h*self.sy, d*self.sz, color, 0, 0, roll or 0)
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
