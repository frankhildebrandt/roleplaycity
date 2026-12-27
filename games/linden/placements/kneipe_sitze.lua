-- Call before placing loose furniture, including when a workshop catalogue is reused.
local function register(objects, id, seats)
    local shape = objects.library[id]
    if shape then
        shape.seats = shape.seats or seats
    else
        objects:define(id, {seats = seats})
    end
end

return function(objects)
    register(objects, "kneipe_barhocker", {{z = 0.052}})
    register(objects, "kneipe_polsterbank", {{x = -0.47, z = 0.073}, {x = 0.47, z = 0.073}})
end
