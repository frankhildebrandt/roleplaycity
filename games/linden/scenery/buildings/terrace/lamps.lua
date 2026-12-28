local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local Lamps = {}
local iron, brass = 0x263839, 0x9b6a36

local function position(b, w, d)
    return Store.entrance(b, w), d/2 + 0.96
end

-- Enamel pendant on a crook, above the clear gap between the two awnings.
function Lamps.draw(k, p)
    local x, z = position(k.b, p.w, p.d)
    k:box(x, 3.116, z-0.757, 0.143, 0.204, 0.268, iron)
    k:box(x, 3.14, z-0.323, 0.062, 0.067, 0.704, iron)
    k:box(x, 3.005, z, 0.073, 0.242, 0.073, brass)
    k:tube(x, 2.814, z, x, 2.945, z, 0.279, 0.084, 10, iron)
    k:tube(x, 2.706, z, x, 2.813, z, 0.106, 0.193, 10, 0x18ffdd9b)
end

-- Each frontage has exactly one owning tile, even when its light falls across the next.
function Lamps.light(renderer, cell, power)
    if not cell.buildings then return end
    for _, b in ipairs(cell.buildings) do
        if b.kind == "terrace" and b.name then
            local x, z = position(b, Frame.size(b))
            if b.yaw == 90 then x, z = z, -x end
            renderer:light(cell.x+b.x+b.facing*x, b.y+2.63, cell.z+b.z+b.facing*z,
                           5.85, 0xffc882, 0.94*power, true)
        end
    end
end

return Lamps
