-- Everything that stands on the landing at Mist Wharf. The paving below belongs to the lanes.
local Site = require("games.linden.klint.wharf.site")
local Railing = require("games.linden.klint.wharf.railing")
local Quayside = require("games.linden.klint.wharf.quayside")
local Pavilion = require("games.linden.klint.wharf.pavilion")
local Freight = require("games.linden.klint.wharf.freight")
local Wear = require("games.linden.klint.wharf.wear")
local Lanterns = require("games.linden.scenery.city.lanterns")
local planter = require("games.linden.klint.furniture.rails").planter
local Stairs = require("games.linden.klint.waterfront.stairs")
local Wharf = {}
local shelter = {x = 394.5, z = 11532}
local steps = {x = 418.6, half = 0.98}
-- The fifth lights the gate. The last stands in the water beside the gangway and brings the height of its pile.
local lamps = {{401.9, 11526.2}, {414.1, 11526.2}, {401.9, 11539}, {414.1, 11539}, {411.2, 11522.2}, {405.2, 11511, -0.3}}
local bollards = {389.6, 396, 402.4, 413.6, 423.4, 427.4}

-- The benches are objects, so passengers can sit down on them.
function Wharf.furnish(objects)
    local group = objects:group({x = 0, z = 0})
    local function bench(x, z, yaw) group:place("bank", {x = x, z = z, yaw = yaw}) end
    for s = -1, 1, 2 do
        bench(shelter.x + 1.72 * s, shelter.z - 0.43, 180)
        bench(shelter.x + 1.72 * s, shelter.z + 0.43, 0)
    end
    for _, x in ipairs({391.6, 398, 423.4}) do bench(x, 11523.1, 180) end
end

-- Leave the gangway and the steps into the water open.
local function railings(site)
    local z, y = Site.rail, Site.cap
    Railing.install(site, 387.2, z, 405.86, z, y)
    for s = -1, 1, 2 do
        local x = steps.x + s * steps.half
        Railing.install(site, x, z, x, Site.sea - Stairs.handle, y)
    end
    Railing.install(site, 410.14, z, steps.x - steps.half, z, y)
    Railing.install(site, steps.x + steps.half, z, 429.4, z, y)
end

local function lantern(k, seed)
    Lanterns.draw(k, {bulb = Lanterns.market, seed = seed})
end

-- Small things vanish on the horizon. They stand on the paving unless they get a height of their own.
local function stand(site, draw, x, z, degrees, item, y)
    local function near(k)
        if k.detail < 3 then draw(k, item) end
    end
    site.part(near, x, z, degrees).y = y or Site.level(z)
end

function Wharf.install(site)
    stand(site, function(k) Wear.draw(k:at(0, -Site.high, 0)) end, Site.x, Site.road, 0)
    railings(site)
    for i, x in ipairs(bollards) do
        stand(site, Quayside.bollard, x, 11519.75, 0, i, Site.cap)
        if i % 2 == 0 then stand(site, Quayside.hawser, x, 11519.75, 0, nil, Site.cap) end
        site.solid(x, 11519.75, 0.4, 0.4, 0.55)
    end
    for i, p in ipairs(lamps) do
        local x, z, pile = unpack(p)
        stand(site, lantern, x, z, 0, 5 * i, pile)
        site.solid(x, z, 0.32, 0.32, 4.6, pile)
        site.light(x, 4.02 + (pile or 0), z, 9, 0xffbf79, 1.5)
        if pile then
            stand(site, Quayside.pile, x, z, 0, nil, pile)
            site.solid(x, z, 0.5, 0.5, Quayside.depth, pile - Quayside.depth)
        end
    end
    site.part(Pavilion.draw, shelter.x, shelter.z, 0).y = Site.level(shelter.z)
    for s = -1, 1, 2 do
        site.light(shelter.x + 1.75 * s, Site.high + 2.3, shelter.z, 5.5, 0xffdca6, 1)
        for i = -1, 1 do site.solid(shelter.x + i * Pavilion.post.x, shelter.z + s * Pavilion.post.z, 0.24, 0.24, 2.8) end
    end
    stand(site, Quayside.viewer, 401.4, 11521.5, 0)
    site.solid(401.4, 11521.5, 0.4, 0.4, 1.6)
    stand(site, Quayside.ring, 420.6, 11521.1, 0)
    site.solid(420.6, 11521.1, 0.2, 0.2, 1.8)
    stand(site, Freight.wagon, 420.2, 11531, 24)
    site.solid(420.2, 11531, 2.5, 1.2, 1.6, 0, 24)
    stand(site, Freight.catch, 428.5, 11525.5, -87.8)
    site.solid(428.5, 11526.2, 3.6, 0.8, 1, 0, -87.8)
    stand(site, Freight.barrow, 427.6, 11531.6, 70)
    site.solid(427.6, 11531.6, 0.8, 1, 1.15)
    for i, p in ipairs({{388, 11538.6, 90.8}, {388.1, 11544.4, 90.8}, {428.2, 11538.6, 87.8}, {428, 11544.4, 87.8}}) do
        stand(site, planter.draw, p[1], p[2], p[3], {seed = 3 * i + 1})
        site.solid(p[1], p[2], 3.61, 0.94, 1.1, 0, p[3])
    end
end

return Wharf
