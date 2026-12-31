local Paths = require("games.linden.island.paths")
local outline = require("games.linden.island.outline")
local Plan = {x = -11520, z = -700, name = "Havelbrück"}

function Plan.world(x, z)
    return x + Plan.x, z + Plan.z
end

function Plan.relative(x, z)
    return x - Plan.x, z - Plan.z
end

-- Keep the surveyed corners, including the narrow cut beside the ferry basin.
local function coast(flat)
    for i = 1, #flat, 2 do flat[i], flat[i+1] = Plan.world(flat[i], flat[i+1]) end
    return Paths.curve(flat, true, 0)
end

Plan.coasts = {
    coast({ -- North
        -1056,-72, -1008,-192, -1104,-336, -1056,-528, -864,-720, -672,-768,
        -528,-912, -240,-912, -96,-864, 96,-960, 384,-912, 528,-768, 768,-816,
        912,-672, 960,-480, 864,-384, 1104,-288, 1104,-192, 912,-192, 912,-144,
        1104,-144, 1104,96, 864,96, 864,144, 576,144, 480,96, 240,96, 144,0,
        -144,0, -240,48, -480,48, -576,-48, -768,-48, -864,-96,
    }),
    coast({ -- South
        -1056,24, -912,0, -768,48, -624,48, -528,144, -240,144, -144,192,
        144,192, 480,192, 576,240, 912,240, 1008,288, 1074,480, 960,624,
        912,816, 720,912, 480,864, 384,1008, 48,1008, -192,912, -480,1008,
        -672,912, -864,816, -960,624, -912,384, -1056,240,
    }),
    coast({ -- Museumswerder
        -168,96, -120,48, 120,48, 168,96, 120,144, -120,144,
    }),
}

Plan.shore = outline(Plan.coasts)
Plan.bounds = {left = -12624, right = -10416, top = -1660, bottom = 308}

-- Broad phase for world tiles and offshore samples, including the channels.
function Plan.near(x, z, margin)
    local b, m = Plan.bounds, margin or 0
    return x >= b.left-m and x <= b.right+m and z >= b.top-m and z <= b.bottom+m
end

function Plan.contains(x, z)
    return Plan.near(x, z) and Plan.shore(x, z) >= 0
end

return Plan
