local mask = require("games.linden.diving.gear.mask")
local tank = require("games.linden.diving.gear.tank")
local fins = require("games.linden.diving.gear.fins")
local Gear = {}

-- Refit only when the rental is put on or stowed. Gauge updates must not rebuild any clothing.
function Gear.worn(state)
    return state.tank ~= nil and not (state.car or state.sitting or state.climb or state.bed or state.ragdoll)
end

function Gear.fit(look)
    look.eyewear, look.glasses, look.hat, look.headwear, look.mask = 1, 1, 1, 1, 1
end

function Gear.draw(renderer, pose, look, distance, swimming)
    local far = (distance or 0) >= 12
    local key = look.body + (far and 2 or 0)
    local male = look.body == 1
    renderer:attach(mask(look, key, far), pose, "head", 0, male and 1.7 or 1.588, 0, 0, 0, 0)
    renderer:attach(tank(look, key, far), pose, "spine_03", 0, male and 1.30 or 1.22, 0, 0, 0, 0)
    if not swimming then return end
    local pair = fins(look, key, far)
    for _, name in ipairs({"foot_l","foot_r"}) do
        local x,y,z = pose:pivot(name)
        renderer:attach(pair, pose, name, x,y,z, 0,0,0)
    end
end

return Gear
