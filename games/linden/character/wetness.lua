local Cells = require("games.linden.environment.cells")
local Wind = require("games.linden.environment.wind")
local Winter = require("games.linden.environment.winter")
local Wetness = {soaking = 45, drying = 180}

-- Heavy rain soaks a figure in the open, a lighter one and snow less. A dive soaks everything.
local function goal(actor, motion, world, time)
    if actor.state.depth then return 1 end
    local climate = world and world.environment
    local rain = climate and climate.weather and Cells.at(climate, actor.x, actor.z)[2] or 0
    if rain <= 0 or not Wind.reaches(motion, world, actor, time) then return 0 end
    return rain * (1 - 0.65 * Winter.cold(climate))
end

-- Follow the weather slowly, so a doorway neither dries a figure nor soaks it. Somebody who comes into view
-- has already been there for a while.
function Wetness.advance(actor, motion, world, time)
    local now, target = actor.wetness, goal(actor, motion, world, time)
    if not now or actor.state.depth then
        actor.wetness = {amount = target, time = time}
        return
    end
    local step = math.max(0, time - now.time)
    now.time = time
    if now.amount < target then
        now.amount = math.min(target, now.amount + step * target / Wetness.soaking)
    else
        now.amount = math.max(target, now.amount - step / Wetness.drying)
    end
end

return Wetness
