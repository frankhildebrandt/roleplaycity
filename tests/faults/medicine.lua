local Aid = require("games.linden.aid")
local Cart = require("games.linden.economy.cart")
local Consume = require("games.linden.consume")
local Doors = require("games.linden.doors")
local Kit = require("tests.luggage")
local Wounds = require("games.linden.combat.wounds")
-- Deals about prescriptions and what the pharmacies sell for them.
return function(deals, s, trade)
    local sim, world = s.sim, s.sim.world
    local scripts = {painscript = 2, germscript = 1, tiefblauscript = 1}

    local function order(counter)
        s:change(s.ben, function(e) e.pocket = Kit.fill("pocket", scripts) end)
        s.f:visit(s.ben, counter)
        return trade(s.ben, Cart.order(counter, {tablets = 2, antibiotic = 1, tiefblau = 1}, "bank"))
    end

    function deals.pharmacy() return order("lindwurm") end

    function deals.hatch()
        world.environment = {stamp = 23 * 3600}
        Doors.hours(world, sim.players, sim.game.radius)
        return order("tansynight")
    end

    -- The paper reaches the patient in the step in which the time of the clinic is over.
    function deals.prescription()
        local doctor = sim.players[5]
        s.shift(doctor, 7)
        s.ben.wounds, s.ben.injury = Wounds.severe, {}
        s:face(doctor, s.ben)
        s.f:send(doctor, "aid do tiefblau " .. s.ben.id)
        assert(doctor.care).left = 0
        return doctor, nil, function() Aid.step(sim.service, doctor, nil, 1) end
    end

    -- A badly hurt person looks into a bag on the ground and finishes something from the pocket.
    for _, id in ipairs({"salve", "tablets", "antibiotic", "tiefblau"}) do
        deals[id] = function()
            local pack
            s:change(s.ben, function(e)
                e.pocket = Kit.fill("pocket", {[id] = 2})
                pack = Kit.pack(e, {apple = 1})
            end)
            s.f:action(s.ben, "lay worn 1", "laid")
            s.f:send(s.ben, "econ view " .. pack.key)
            assert(s.ben.opened == pack.key)
            s.ben.wounds, s.ben.injury = Wounds.severe + 20, {lasting = 600}
            s.f:action(s.ben, "use " .. Kit.at(s.ben.economy.pocket, id), "started")
            return s.ben, nil, function() Consume.step(sim.service, s.ben, 60) end
        end
    end
end
