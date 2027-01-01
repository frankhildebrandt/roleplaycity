-- What E does with a stretcher right now.
local Numbers = require("games.linden.aid.litter.numbers")
local Rest = require("games.linden.rest")
local texts = {
    unload = "Trage ausladen", push = "Trage schieben", load = "Trage einladen", park = "Trage abstellen", open = "Tür öffnen",
}

return function(view)
    local me, world = view.me, view.world
    if not me or not me.state or not world or not world.litters then return end
    local lying = world.litters.list[Numbers.lying(me.state)]
    if lying then
        local car = world.litters:inside(me)
        return not me.state.ragdoll and (not car or math.abs(car.speed) < 1) and "Aufstehen" or nil
    end
    local verb = require("games.linden").litter(world, me)
    if texts[verb] then return texts[verb] end
    if next(world.litters.list) then
        local bed = Rest.nearest(world, me, view.players or {})
        if bed and bed.litter then return "Auf die Trage legen" end
    end
end
