local abs, epsilon = math.abs, 1e-8
local Stations = {
    prices = {petrol = 175, diesel = 161, electric = 49},
    list = {}, halfWidth = 2.3, halfLength = 6, spacing = 6,
    lanes = {"fuel", "electric", "service"},
}

-- Local X runs away from the road. Both ends of each lane are open.
function Stations.point(site, x, z)
    return site.x + x*site.c + z*site.s, site.z + z*site.c - x*site.s
end

function Stations.localPoint(site, x, z)
    local dx, dz = x - site.x, z - site.z
    return dx*site.c - dz*site.s, dz*site.c + dx*site.s
end

local function station(id, name, x, z, horizontal, lanes, spacing)
    local site = {
        id = "fjord_" .. id, name = "Fjordfunke " .. name, x = x, z = z,
        yaw = horizontal and math.pi/2 or 0, c = horizontal and 0 or 1, s = horizontal and 1 or 0,
        bays = {}, lanes = lanes or Stations.lanes,
    }
    for i, kind in ipairs(site.lanes) do
        local offset = (i - 1) * (spacing or Stations.spacing)
        local u, v = Stations.point(site, offset, 0)
        site.bays[kind] = {x = u, z = v, yaw = site.yaw, offset = offset}
    end
    return site
end

local function add(...)
    table.insert(Stations.list, station(...))
end

add("nordwall", "Nordwall", -90, -264)
add("westbogen", "Westbogen", -346, -6, true)
add("suedhafen", "Südhafen", 438, 3284)
add("kamm", "Kammstraße", -1482, -5190)
add("forst", "Tannengrund", -2882, -2512)
add("silbersee", "Silbersee", 510, -2868, true)
add("oststrand", "Oststrand", 2960, -2108, true)

-- Klint's stations supply fuel and electricity, without a workshop.
local energy = {"fuel", "electric"}
local function avenue(id, name, x, z)
    local site = station(id, name, x, z, true, energy)
    site.office = {x = x+10, z = z-19, yaw = 180}
    return site
end

Stations.ironhook = station("ironhook", "Ironhook", 177, 13046, true, energy)
Stations.eastbank = station("eastbank", "Eastbank", 1006, 12151.5, true, energy, 4.8)
Stations.klint = {
    Stations.ironhook, Stations.eastbank,
    avenue("cinder", "Cinder Works", -235, 11954),
    avenue("press", "Press Lane", 149, 12050),
    avenue("gilt", "Gilt Terrace", 571, 11762),
    avenue("crown", "Crown Point", 283, 12338),
    avenue("ashbank", "Ashbank", 1051, 11954),
}

-- Return a drivable destination and the straight-line distance in metres.
function Stations.closest(x, z)
    local nearest, best = nil, math.huge
    local list = z > 10000 and Stations.klint or Stations.list
    for _, site in ipairs(list) do
        local distance = (x - site.x)^2 + (z - site.z)^2
        if distance < best then nearest, best = site, distance end
    end
    return nearest, math.sqrt(best)
end

-- Include vehicles exactly on the line despite rounding at distant world coordinates.
function Stations.nearest(car)
    if (car.speed or 0) ~= 0 then return end
    local site = Stations.closest(car.x, car.z)
    local x, z = Stations.localPoint(site, car.x, car.z)
    local w, d = Stations.halfWidth, Stations.halfLength
    if car.spec then
        local yaw = (car.yaw or site.yaw) - site.yaw
        local c, s = abs(math.cos(yaw)), abs(math.sin(yaw))
        local width, depth = car.spec.halfWidth, car.spec.halfLength
        w, d = w - width*c - depth*s, d - depth*c - width*s
    end
    if abs(z) > d+epsilon then return end
    for _, kind in ipairs(site.lanes) do
        if abs(x - site.bays[kind].offset) <= w+epsilon then return site, kind end
    end
end

return Stations
