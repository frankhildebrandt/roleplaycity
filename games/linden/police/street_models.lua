-- What the police and the burglars leave on the street, as one part of the scenery.
local parts = {require("games.linden.police.barrier_models"), require("games.linden.doors.damage")}

return function(renderer, world, eye)
    for _, part in ipairs(parts) do part.draw(renderer, world, eye) end
end
