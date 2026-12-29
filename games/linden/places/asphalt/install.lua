local Plan = require("games.linden.places.asphalt.plan")
local Lamps = require("games.linden.placements.lamps")

-- A small sign or a pair of opposed ramps should stay visible as long as their structure.
local ranges = {
    asphalt_gleishaken = 480, asphalt_remise = 480, asphalt_ring = 320,
    asphalt_tribuene = 420, asphalt_rampe = 420, asphalt_rollfeld = 420, asphalt_funbox = 420,
    asphalt_sitzreihe = 275, asphalt_fluter = 350,
    asphalt_treff = 420, asphalt_fotowand = 420, asphalt_schrauberdach = 420, asphalt_grube = 420,
    asphalt_spruehhof = 420, asphalt_krake = 420, asphalt_werfttor = 420, asphalt_geruest = 420,
    asphalt_trafohaus = 520, asphalt_trafoturm = 520, asphalt_reststrom = 520,
}

-- Lift a fixture from the common slab, even if its pivot lies on a ramp or down in the pit.
local function build(objects, site)
    local group, lights = objects:group(site), {}
    local base = objects.height(site.x, site.z)
    local function put(id, x, d, yaw, height)
        local lift = base + .012 + (height or 0) - objects.height(Plan.point(site, x, d))
        group:place(id, {x = x, z = -d, yaw = yaw, lift = lift})
    end
    local function light(x, d, h, radius, color, power, open)
        local u, v = Plan.point(site, x, d)
        lights[#lights+1] = {
            x = u, y = base+h, z = v,
            radius = radius, color = color, power = power, open = open,
        }
    end
    local function floodlight(x, d, yaw, power)
        put("asphalt_fluter", x, d, yaw)
        local angle = math.rad(yaw)
        light(x+.37*math.sin(angle), d-.37*math.cos(angle), 6.69, 13.2, 0xffe6bd, power, true)
    end
    local first = #objects.all+1
    require("games.linden.places.asphalt." .. site.target.id)(put, light, group, floodlight)
    for i = first, #objects.all do objects.all[i].fixed = true end
    local approach = site.setback + 4
    local x, z = Plan.point(site, 0, (site.d-approach)/2+1)
    return {
        target = site.target, x = x, z = z,
        rx = site.rx + math.abs(site.s)*approach/2 + 1,
        rz = site.rz + math.abs(site.c)*approach/2 + 1,
        lights = Lamps.all(lights),
    }
end

return function(objects)
    objects.places = objects.places or {}
    for id, range in pairs(ranges) do
        local model = objects.library[id] or objects:define(id, {})
        model.range = range
    end
    for _, site in ipairs(Plan) do
        objects.places[#objects.places+1] = build(objects, site)
    end
end
