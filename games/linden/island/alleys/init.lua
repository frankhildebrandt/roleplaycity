local Plan = require("games.linden.island.alleys.plan")
local doors = require("games.linden.island.alleys.doors")
local plan = Plan.new()

require("games.linden.island.alleys.strand")(plan)
doors(function(door)
    plan:step(door)
    plan:join(door, 7)
end)

local Alleys = {tiles = plan.tiles}

function Alleys.near(x, z, margin)
    return plan:near(x, z, margin)
end

return Alleys
