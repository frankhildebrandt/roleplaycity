-- Let the three jobs a new server starts with run as businesses with money, a shop and every right, so that random
-- requests reach the bookings and do not only end at a missing right.
local Flows = require("games.linden.treasury.flows")
local Holdings = require("games.linden.accounts.holdings")
local Rights = require("games.linden.jobs.rights")
local shops = {"shop", "cafe", "pizzeria"}

return function(sim)
    for id, shop in ipairs(shops) do
        local job = sim.world.jobs.list[id]
        for _, rank in ipairs(job.ranks) do
            for _, right in ipairs(Rights) do if right.business then rank.rights[right.key] = true end end
        end
        Flows.during({grant = 1000000}, function()
            assert(not sim.world.exchange.companies:book(job, function(account)
                account.company, account.balance, account.shops = true, 1000000, {[shop] = true}
                return Holdings.move(account, "water", 50)
            end))
        end)
    end
end
