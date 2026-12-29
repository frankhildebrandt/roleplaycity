local Plan = require("games.linden.island.alleys.plan")
local doors = require("games.linden.island.alleys.doors")
local street = require("games.linden.island.alleys.street")
local plan = Plan.new()

require("games.linden.island.alleys.north")(plan)
require("games.linden.island.alleys.market")(plan)
require("games.linden.island.alleys.canal")(plan)
require("games.linden.island.alleys.bend")(plan)
require("games.linden.island.alleys.upland")(plan)
require("games.linden.island.alleys.marsh")(plan)
require("games.linden.island.alleys.mill")(plan)
require("games.linden.island.alleys.fischerweg")(plan)
require("games.linden.island.alleys.port")(plan)
require("games.linden.island.alleys.strand")(plan)
doors(function(door)
    plan:step(door)
    local road = street(door)
    if not plan:join(door, math.min(15, road or 15)) and road and road > 1 then
        plan:branch(door, road)
    end
end)

require("games.linden.island.alleys.venues")(plan)

local Alleys = {tiles = plan.tiles}

function Alleys.near(x, z, margin)
    return plan:near(x, z, margin)
end

return Alleys
