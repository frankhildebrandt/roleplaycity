local Materials = require("games.linden.scenery.materials")
local Gear = {}
local iron, zinc = 0x263e42, 0x7e8d90

-- The net hangs in one bay only. Clip both sets of twine to the same head and foot ropes.
function Gear.net(k, p, x, y, z, w, h, d)
    if k.detail > 1 then return end
    for side = -1, 1, 2 do
        local v, level = z + side*d/2, y + side*h/2
        k:tube(x, y - h/2, v, x, y + h/2, v, 0.02, 0.02, 5, p.frame)
        k:tube(x, level, z - d/2, x, level, z + d/2, 0.026, 0.026, 6, 0xbf9960)
        for i = 0, 8 do
            local u = z + (i/8 - 0.5)*(d-0.28)
            local size = side == 1 and 0.079 or 0.047
            local color = side == 1 and (i%2 == 0 and p.mark or p.trim) or iron
            k:tube(x, level, u-0.072, x, level, u+0.072, size, size, 6, color)
        end
        local count = k.detail == 0 and 15 or 8
        for line = 1, count - 1 do
            local a = line*(d+h)/count
            local low, high = math.max(0, a-d), math.min(h, a)
            k:tube(x, y-h/2 + low, z + side*(a-low-d/2), x, y-h/2 + high, z + side*(a-high-d/2),
                0.013, 0.013, 4, p.paint)
        end
    end
end

-- Supply and return share the hangers below the steel walk.
function Gear.pipes(k, p, x, y, z, w, h, d)
    for side = -1, 1, 2 do
        local level = y + side*0.16
        k:tube(x, level, z-d/2, x, level, z+d/2, 0.11, 0.11, 8, side == 1 and p.paint or zinc)
        if k.detail == 0 then
            for i = -2, 2 do
                local v = z + d*i/5
                k:tube(x, level, v-0.06, x, level, v+0.06, 0.138, 0.138, 8, p.trim)
                if side == 1 then k:box(x, y+0.21, v, 0.08, 0.78, 0.07, p.frame) end
            end
        end
    end
end

local function valve(k, p, x, y, z)
    k:tube(x, y, z, x+0.44, y, z, 0.046, 0.046, 8, iron)
    for i = 1, 12 do
        local a, b = (i-1)*math.pi/6, i*math.pi/6
        local u, v = y + 0.18*math.cos(a), z + 0.18*math.sin(a)
        k:tube(x, u, v, x, y + 0.18*math.cos(b), z + 0.18*math.sin(b), 0.022, 0.022, 6, p.mark)
        if i%3 == 1 then k:tube(x, u, v, x, y, z, 0.016, 0.016, 5, p.mark) end
    end
end

-- A pair of elbows turns down into each plinth. The wheel faces the service road.
function Gear.riser(k, p, x, y, z, w, h, d, _, side)
    k:box(x, 0.10, z, w, 0.20, d, Materials.concrete + 0x837f75)
    for i = 0, 1 do
        local u, v = x + 0.13, z + side*(0.32 - i*0.51)
        local top, color = h - 0.11 - i*0.32, i == 0 and p.paint or zinc
        k:tube(u, 0.20, v, u, top-0.14, v, 0.11, 0.11, 8, color)
        k:tube(u, top-0.19, v, u, top, v-side*0.19, 0.119, 0.119, 8, color)
        k:tube(u, top, v-side*0.14, u, top, z-side*d/2, 0.11, 0.11, 8, color)
        if k.detail == 0 then
            for _, level in ipairs({0.26, 1.24, 2.45}) do
                k:tube(u, level-0.06, v, u, level+0.06, v, 0.15, 0.15, 8, p.frame)
            end
            if i == 0 then valve(k, p, x - 0.28, 1.24, v) end
        end
    end
end

return Gear
