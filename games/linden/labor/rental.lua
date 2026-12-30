-- Rebuild the stationary rental against the new collision grid before swapping scenes.
-- The old simulation remains usable if the street or the car's spot has changed. The driver boards first, because
-- somebody on foot at the same place would block the spot.
return function(ui,sim,me)
    local old = ui.me.rental
    if not old then return end
    assert(ui.sim.soloLab and not ui.sim.profiles and old.keeper==ui.me)
    local world = sim.world
    local Fleet = require("games.linden.admin.fleet")
    local Collision = require("games.linden.vehicles.collision")
    local Record = require("games.linden.economy.record")
    local id = assert(Fleet.available(world.vehicles,nil,old.kind))
    me.economy = assert(Record.decode(Record.encode(ui.me.economy)))
    local driving = ui.me.state.car==old.id
    if driving then
        local spot = ui.me.standing
        me.standing = {x=spot.x,z=spot.z,yaw=spot.yaw,floor=spot.floor}
    end
    local car = Fleet.add(world.vehicles,id,{x=old.x,z=old.z,yaw=old.yaw,model=old.model})
    if driving then require("games.linden.vehicles.riders").board(car,me,1) end
    assert(math.abs(car.y-old.y)<0.35 and not Collision.blocked(world.vehicles,car,car.x,car.y,car.z,car.yaw),
        "Der Mietwagen braucht auf der neuen Karte einen freien Stellplatz")
    require("games.linden.vehicles.tuning").apply(car,old.code)
    car.energy,car.damage,car.dents,car.dirt,car.wheel = old.energy,old.damage,old.dents,old.dirt,old.wheel
    car.doors = old.doors
    car.keeper,me.rental = me,car
end
