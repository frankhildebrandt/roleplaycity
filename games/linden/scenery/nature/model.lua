local Model = {}
Model.__index = Model

-- Small shifts stay within each paint's RGB range and leave the material byte intact.
local tints = {0, 0x030401, -0x030501, 0x060300, -0x040202, 0x010503}

local function grow(g, x, y, z, height, yaw, build, form, seed, detail)
    local model = setmetatable({
        g = g, x = x, y = y, z = z, h = height, tint = tints[seed % #tints + 1],
        c = height * math.cos(yaw), s = height * math.sin(yaw),
    }, Model)
    build(model, form, seed, detail)
end

-- Build each shared model once, upright and one metre tall around the origin. All of its plants are then alike to the
-- last bit, whichever of them comes first.
local function share(flex, key, build, form, seed, detail)
    local g = Geometry.new()
    g:plant(0, 0, 0, 1, flex, key, 0)
    grow(g, 0, 0, 0, 1, 0, build, form, seed, detail)
    g:still()
end

-- Key zero keeps a plant to itself. Tools that only record triangles share no models.
function Model.draw(g, x, y, z, height, flex, key, yaw, build, form, seed, detail)
    if key > 0 and Geometry.planted and not Geometry.planted(key) then share(flex, key, build, form, seed, detail) end
    if not g:plant(x, y, z, height, flex, key, yaw) then
        grow(g, x, y, z, height, yaw, build, form, seed, detail)
    end
    g:still()
end

-- Match the renderer's positive Y rotation, including the root below ground.
function Model:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
    local x, y, z, c, s, h = self.x, self.y, self.z, self.c, self.s, self.h
    self.g:triangle(x + c*ax + s*az, y + h*ay, z + c*az - s*ax,
                    x + c*bx + s*bz, y + h*by, z + c*bz - s*bx,
                    x + c*cx + s*cz, y + h*cy, z + c*cz - s*cx, color + self.tint)
end

return Model
