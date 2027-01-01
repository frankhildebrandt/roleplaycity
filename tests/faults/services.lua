local Aid = require("games.linden.aid")
local Assistance = require("games.linden.vehicles.assistance")
local Catalog = require("games.linden.closet.catalog")
local Chassis = require("games.linden.vehicles.chassis")
local Kit = require("tests.luggage")
local Locksmith = require("games.linden.police.locksmith")
local Stations = require("games.linden.island.stations")
local Tariff = require("games.linden.klint.rental.tariff")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
-- Deals about clothes, a car at a service station, a rented car, first aid and the locksmith.
return function(deals, s, trade)
    local sim, fleet = s.sim, s.sim.world.vehicles

    function deals.clothes()
        local article = Catalog.shops.zweitfaden[1]
        for _, site in ipairs(require("games.linden.island.venues")) do
            if site.id == "zweitfaden" then
                local yaw = math.rad(site.origin.yaw)
                s:put(s.ben, site.origin.x - math.sin(yaw) * 5, site.origin.z - math.cos(yaw) * 5)
            end
        end
        return trade(s.ben, ("buy bank %d %s"):format(article.price, article.id))
    end

    -- Ben at the wheel of the first car, in a bay or broken down on the long street.
    local function serviced(lane, energy, damage)
        local car = fleet.list[1]
        local spot = lane and Stations.list[1].bays[lane] or {x = s.field.x, z = s.field.z, yaw = 0}
        car.x, car.z, car.yaw, car.y, car.speed = spot.x, spot.z, spot.yaw, sim.world:height(spot.x, spot.z), 0
        s:put(s.ben, Chassis.point(car, -car.spec.halfWidth - 0.47, car.spec.seatZ))
        assert(fleet:use(s.ben) and car.driver == s.ben.id)
        car.energy, car.damage, car.dents, s.car = energy, damage, damage > 0 and 345 or 0, car
        local offer = Assistance.offer(car)
        return trade(s.ben, ("service %d %s %d bank"):format(car.id, offer.action, offer.price))
    end

    function deals.fuel() return serviced("fuel", 0.6, 0) end
    function deals.repair() return serviced("service", 1, 0.4) end
    function deals.breakdown() return serviced(nil, 0, 1) end

    function deals.rent()
        s:put(s.ben, 131.235, 13036.683)
        local rate = Tariff.rate(2)
        return trade(s.ben, "rent 2 " .. rate.deposit + rate.daily)
    end

    -- Hand the rented car back in the bay where it was handed over.
    function deals.back()
        s.f:send(deals.rent())
        assert(s.ben.rental)
        return trade(s.ben, "rent return " .. Tariff.bill(s.ben.economy.lease, math.floor(clock.unix())).credit)
    end

    -- The bandage is used up in the step in which its time is over.
    function deals.bandage()
        s:change(s.ida, function(e) e.pocket = Kit.fill("pocket", {bandage = 2}) end)
        Wounds.inflict(sim.service, s.ben, Weapons.knife.damage, Weapons.knife.wound)
        s:face(s.ida, s.ben)
        s.f:send(s.ida, "aid do bandage " .. s.ben.id)
        assert(s.ida.care).left = 0
        return s.ida, nil, function() Aid.step(sim.service, s.ida, nil, 1) end
    end

    -- The cuffs come off in the step in which the work of the locksmith is over.
    function deals.locksmith()
        local post, police = Locksmith.list[2], sim.service.police
        s:put(s.ben, post.x, post.z + 1.2)
        police.bonds:cuff(s.ben, 1)
        assert(police:try(s.ben, "pick"))
        police.tasks[s.ben].left = 0
        return s.ben, nil, function() police:update() end
    end
end
