local Plan = require("games.linden.places.cape.plan")
local Site = require("games.linden.places.cape.site")
local Buckets = require("engine.world.buckets")
local Cape = {sites = {}}
local plots = Buckets.new(48)
local abs = math.abs
local builders = {
    stern = require("games.linden.places.cape.observatory"),
    seefunk = require("games.linden.places.cape.radio"),
    bergwacht = require("games.linden.places.cape.rescue"),
    kapelle = require("games.linden.places.cape.chapel"),
    schiefer = require("games.linden.places.cape.quarry"),
}

for _, plan in ipairs(Plan.sites) do
    local site = Site.new(plan, builders[plan.target.id])
    Cape.sites[#Cape.sites+1] = site
    plots:add(plan, plan.cx-36, plan.z-36, plan.cx+36, plan.z+36)
end

function Cape.clear(x, z, radius)
    local nearby = plots:at(x, z)
    if not nearby then return true end
    for _, plan in ipairs(nearby) do
        local v = (z-plan.z)*plan.facing
        if abs(x-plan.cx) < plan.width/2+radius and v > -plan.depth/2-radius and v < 20+radius then return false end
    end
    return true
end

-- All five sets, including the helipad, fit inside their own 48 m tile.
function Cape.populate(cell)
    for _, site in ipairs(Cape.sites) do
        if cell.x == site.x and cell.z == site.z then
            cell.cape, cell.name = site, site.target.name
            for _, box in ipairs(site.solids) do cell.solids[#cell.solids+1] = box end
            for _, seat in ipairs(site.seats) do cell.seats[#cell.seats+1] = seat end
            return
        end
    end
end

function Cape.horizon(g, patch)
    for _, site in ipairs(Cape.sites) do
        if site.x >= patch.x and site.x < patch.x+patch.size and site.z >= patch.z and site.z < patch.z+patch.size then
            site:draw(g, 3, 0, 0)
            Cape.lights(patch.lamps, site, 1)
        end
    end
end

function Cape.lights(renderer, site, power)
    for _, lamp in ipairs(site.lamps) do
        renderer:light(lamp.x, lamp.y, lamp.z, lamp.radius, lamp.color, lamp.power*power, lamp.open)
    end
end

function Cape.labels(fonts, site)
    for _, sign in ipairs(site.signs) do
        fonts[sign.font]:sign(sign.text, sign.x, sign.y, sign.z, sign.height, site.target.yaw, sign.ink, 0.04)
    end
end

return Cape
