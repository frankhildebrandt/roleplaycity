local Collision = require("games.linden.vehicles.collision")
local Tuning = require("games.linden.vehicles.tuning")

-- A preview never changes a shared car. Publish its new parts only after the profile is durable.
return function(sim, player, action, draft, commit)
    local id, code, payment = action:match("^tune (%d+) ([%w_%-]+) (%a+)$")
    if payment ~= "cash" and payment ~= "bank" then return "invalid" end
    local fleet, state = sim.world.vehicles, player.state
    local car = fleet and fleet.list[state.car]
    if not car or car.driver ~= player.id or tostring(car.id) ~= id or car.speed ~= 0
        or not state.sitting or state.ragdoll or draft.rest > 0 then return "busy" end
    local fit = Tuning.decode(car.spec, code)
    if not fit or car.code == code then return "invalid" end
    local price = Tuning.price(car.fit, fit)
    if draft[payment] < price then return "funds" end
    if Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw, fit) then return "space" end
    draft.garage = draft.garage or {}
    draft.garage[car.kind] = code ~= Tuning.stock and code or nil
    draft[payment] = draft[payment] - price
    if not commit(sim, player, draft) then return "error" end
    Tuning.apply(car, code)
    return "tuned"
end
