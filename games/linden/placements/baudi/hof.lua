local garden = require("games.linden.placements.baudi.hof.garten")
local parking = require("games.linden.placements.baudi.hof.parkplatz")
local Lamps = require("games.linden.placements.lamps")
local paving = 0.009

local function flowers(site, x, z, yaw)
    site:place("shop_blumenkasten", {x = x, z = z, lift = paving, yaw = yaw})
    site:place("shop_strandblumen", {x = x, z = z, lift = paving + 0.47, yaw = yaw})
end

local function citrus(site, x, z, yaw)
    site:place("pflanzkuebel", {x = x, z = z, lift = paving})
    site:place("zitrusbaum", {x = x, z = z, lift = paving + 0.565, yaw = yaw})
end

-- Only the outer edges carry posts. Leave the entire swept approach to gate 01 clear.
local function freight(site)
    site:place("baudi_hof_lieferweg", {x = -36.5, z = -9.5})
    site:place("baudi_hof_anlieferung", {x = -29.28, z = 28.5, lift = paving})
    site:row("baudi_hof_leitplanke", {x = -28.42, z = 2.24, dz = 3.66, count = 7, yaw = 90, lift = paving})
    site:row("baudi_hof_leitplanke", {x = -44.62, z = 20.54, dz = 3.66, count = 2, yaw = 90, lift = paving})
    site:row("baudi_hof_poller", {x = -28.56, z = -46.2, dz = 10.4, count = 2, lift = paving})
    site:row("baudi_hof_leuchte", {x = -44.68, z = -25, dz = 20, count = 3, yaw = 90, lift = paving})
end

-- Each post carries a head at both ends of its arm.
local function lighting(fixtures)
    local lamps = {}
    for _, item in ipairs(fixtures) do
        for _, reach in ipairs({-0.94, 0.94}) do
            lamps[#lamps + 1] = {
                x = item.x + reach * item.c, y = item.y + 4.63, z = item.z - reach * item.s,
                radius = 11.6, power = 0.28, open = true,
            }
        end
    end
    return Lamps.all(lamps, 0xffe6bb)
end

-- The origin is the centre of the main threshold. Roadside adverts are placed separately.
return function(objects, origin)
    local bank = objects.library.bank or objects:define("bank", {})
    bank.seats = bank.seats or {{x = -0.56, z = 0.0725}, {x = 0.56, z = 0.0725}}
    local first = #objects.all + 1
    local site = objects:group(origin)
    parking(site, paving, flowers, citrus)
    freight(site)
    garden(site, paving, flowers, citrus)
    return site, lighting(Lamps.fixtures(objects, first, "baudi_hof_leuchte"))
end
