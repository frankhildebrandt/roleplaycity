local Grounds = require("games.linden.places.marsh.grounds")
local Lamps = require("games.linden.placements.lamps")
local targets = require("games.linden.places.marsh")
local Site = {}
Site.__index = Site

function Site:put(id, x, z, yaw, lift, scale)
    local item = self.group:place(id, {x = x, z = z, yaw = yaw, lift = lift, scale = scale})
    item.fixed = true
    return item
end

function Site:light(item, up, forward, radius, colour, power, open)
    self.lamps[#self.lamps + 1] = {
        x = item.x + item.s*forward, y = item.y + up, z = item.z + item.c*forward,
        radius = radius, color = colour, power = power, open = open,
    }
end

function Site:lantern(x, z, yaw, height)
    local item = self:put("kneipe_wandlaterne", x, z, yaw, height or 2.58)
    self:light(item, .02, .59, 5.7, 0xffc079, 1.04, true)
end

function Site:pendant(x, z, height, colour)
    local item = self:put("motel_pendelleuchte", x, z, 0, height)
    self:light(item, -.81, 0, 5.25, colour or 0xffdb9c, .88)
end

-- Local -Z leads away from the approach. Travel headings are radians, object groups use degrees.
return function(objects)
    -- Keep the fields, stalls and supports visible with their landmarks through the far LOD.
    for _, part in ipairs({"mohn", "malven", "sonnen", "hofkasse", "koppel", "bude", "festmast",
                            "windhuf", "farbenrain", "renette", "luettentanz", "klinkensiel"}) do
        local id = "marsch_" .. part
        if not objects.library[id] then objects:define(id, {range = part == "festmast" and 300 or 220}) end
    end
    objects.places = objects.places or {}
    for _, target in ipairs(targets) do
        local pad = Grounds[target.id]
        local group = objects:group({x = target.x, z = target.z, yaw = -math.deg(target.yaw)})
        local site = setmetatable({group = group, lamps = {}}, Site)
        require("games.linden.places.marsh." .. target.id)(site)
        objects.places[#objects.places + 1] = {
            x = pad.x, z = pad.z, rx = pad.rx, rz = pad.rz,
            target = target, lights = Lamps.all(site.lamps),
        }
    end
end
