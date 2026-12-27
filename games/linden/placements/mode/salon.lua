local layouts = require("games.linden.placements.mode.salon.grundrisse")

-- Keep the display level with the finished floor across cell and terrain boundaries.
local function floorPlan(objects, origin)
    local site = objects:group(origin)
    local floor = (origin.y or objects.height(origin.x, origin.z)) + (origin.lift or 0) + 0.012
    return function(id, x, z, yaw, lift, scale)
        local u = site.x + site.c * x + site.s * z
        local v = site.z - site.s * x + site.c * z
        return site:place(id, {
            x = x, z = z, yaw = yaw, scale = scale,
            lift = floor - objects.height(u, v) + (lift or 0),
        })
    end
end

-- Keep loose items on the same local axes as the supporting piece of furniture.
local function display(place, layout)
    local x, z, yaw = unpack(layout)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return function(id, u, v, lift, turn, scale)
        place(id, x + c*u + s*v, z - s*u + c*v, yaw + (turn or 0), lift, scale)
    end
end

local function windows(place, prefix)
    for _, side in ipairs({-1, 1}) do
        local x = side * 5.5
        local figure = side == -1 and "puppe_links" or "puppe_rechts"
        place(prefix .. "podest", x, -1.05)
        place(prefix .. figure, x, -1.05, -side * 10, 0.28)
        place(prefix .. "tuete", x - 1.056, -1.015, side * 9, 0.537, 1.24)
    end
end

local function checkout(place, prefix, layout)
    local counter = display(place, layout.till)
    local top = 1.032
    counter(prefix .. "kasse", 0, 0)
    counter("autohaus_terminal", -0.57, 0.028, top)
    counter("mode_salon_kartenleser", -0.102, 0.23, top, -8)
    counter(prefix .. "tuete", 0.938, -0.05, top, -12)
    if layout.name == "seide" or layout.name == "havn" then
        counter("restaurant_vase", -1.075, 0.06, top)
        counter("restaurant_strandflieder", -1.075, 0.06, top + 0.142, 0, 0.43)
    end
end

-- The shell provides all spotlights, including one over each window stage.
return function(objects, origin, style)
    local layout = assert(layouts[style], "Unknown clothing store design")
    local prefix = "mode_salon_" .. layout.name .. "_"
    local place = floorPlan(objects, origin)
    windows(place, prefix)
    checkout(place, prefix, layout)
    local island = display(place, layout.table)
    island(prefix .. "teppich", 0, 0)
    island(prefix .. "tisch", 0, 0, 0.008)
    if layout.name == "havn" then island(prefix .. "bueste", -0.621, 0, 0.821) end
    for _, fixture in ipairs(layout.fixtures) do
        place(prefix .. fixture[1], fixture[2], fixture[3], fixture[4])
    end
    for _, p in ipairs(layout.plants) do
        place("krankenhaus_gruenpflanze", p[1], p[2], 0, 0, 0.91)
    end
end
