local Model = {}
Model.__index = Model

-- Small shifts stay within each paint's RGB range and leave the material byte intact.
local tints = {0, 0x030401, -0x030501, 0x060300, -0x040202, 0x010503}

-- A cache miss emits a unit-height prototype in the tile's coordinate system.
function Model.draw(g, x, y, z, height, flex, key, yaw, build, form, seed, detail)
    if not g:plant(x, y, z, height, flex, key, yaw) then
        local model = setmetatable({
            g = g, x = x, y = y, z = z, h = height, tint = tints[seed % #tints + 1],
            c = height * math.cos(yaw), s = height * math.sin(yaw),
        }, Model)
        build(model, form, seed, detail)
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
