local Plan = {
    bounds = {left = -510, right = 1326, top = 11390, bottom = 12610},
    blocks = {}, bridges = {}, stops = {},
}

-- A street centreline bounds each 96 m block. The extra apron carries the quay wall.
local function strip(left, top, right, bottom, north)
    Plan.blocks[#Plan.blocks + 1] = {
        left = left, top = top, right = right, bottom = bottom,
        x1 = left - 16, z1 = north or top - 16, x2 = right + 16, z2 = bottom + 16,
    }
end

strip(216, 11592, 600, 11688, 11520)
strip(120, 11688, 696, 12264)
strip(216, 12264, 600, 12360)
strip(312, 12360, 504, 12456)
strip(-264, 11688, -72, 11880)
strip(-360, 11880, -72, 12168)
strip(-264, 12168, -72, 12264)
strip(888, 11784, 1080, 11976)
strip(888, 11976, 1176, 12360)

local function bridge(name, x, z, kind)
    Plan.bridges[#Plan.bridges + 1] = {name = name, x = x, z = z, kind = kind}
end
bridge("Chain Street Bridge", 24, 11784, "cable")
bridge("Blackwater Arch", 24, 12168, "arch")
bridge("East Cut Bridge", 792, 11880, "truss")
bridge("Pilot Bridge", 792, 12264, "cable")

local function stop(id, name, description, x, z, yaw)
    Plan.stops[#Plan.stops + 1] = {
        id = id, name = name, description = description, x = x, z = z, yaw = yaw or 0,
    }
end
stop("klint", "Mist Wharf", "Fähre zum Südhafen", 408, 11530, math.pi)
stop("klintschiefer", "Slate Row", "Mietskasernen am Westarm", -192, 11793, math.pi / 2)
stop("klintwalze", "Cinder Works", "Stahlwerk und Verladekräne", -168, 12072, -math.pi / 2)
stop("klintrabe", "Ravenmere Park", "Reservoir, Allee und Ballplatz", 408, 12004)
stop("klintseide", "Gilt Terrace", "Stadthäuser am Park", 512, 11948)
stop("klintdruck", "Press Lane", "Ateliers und alte Setzereien", 240, 11889, math.pi)
stop("klintzinne", "Crown Point", "Börse und Bankentürme", 408, 12360, 0)
stop("klintschlacke", "Ashbank", "Wohnblöcke am Ostbecken", 984, 11880, math.pi)
stop("klintband", "Spindle Yard", "Werkstätten und Künstlerhöfe", 984, 12168, math.pi / 2)

function Plan.district(x, z)
    if x < 24 then
        if z < 11880 then return "Slate Row", "tenement" end
        return "Cinder Works", "mill"
    elseif x > 792 then
        if z < 11976 then return "Ashbank", "estate" end
        return "Spindle Yard", "loft"
    elseif z < 11688 then return "Mist Wharf", "quay"
    elseif z > 12168 then return "Crown Point", "finance"
    elseif x < 312 then return "Press Lane", "loft"
    elseif x > 504 or z < 11784 then return "Gilt Terrace", "luxury" end
    return "Ravenmere Park", "park"
end

function Plan.block(x, z)
    for _, b in ipairs(Plan.blocks) do
        if x > b.left and x < b.right and z > b.top and z < b.bottom then return b end
    end
end

function Plan.shore(x, z)
    local d = -220
    for _, b in ipairs(Plan.blocks) do
        d = math.max(d, math.min(x-b.x1, b.x2-x, z-b.z1, b.z2-z))
    end
    return d
end

function Plan.deck(x, z)
    for _, bridge in ipairs(Plan.bridges) do
        if math.abs(x-bridge.x) <= 82 and math.abs(z-bridge.z) <= 8 then return bridge end
    end
end

function Plan.sample(x, z)
    local d = Plan.shore(x, z)
    if d < 0 then return math.max(-12, -3.4 + d * 0.32), "sea", d end
    local green = x >= 320 and x <= 496 and z >= 11792 and z <= 12160
    return 0, green and "grass" or "town", d
end

return Plan
