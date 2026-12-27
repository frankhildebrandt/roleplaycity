-- Register before placing individual chairs. Reuse an existing workshop library on rebuild.
return function(objects, withBenches)
    local function register(id, seats)
        local shape = objects.library[id]
        if shape then
            shape.seats = shape.seats or seats
        else
            objects:define(id, {seats = seats})
        end
    end
    register("krankenhaus_wartestuhl", {{z = 0.043}})
    register("krankenhaus_hocker", {{z = 0}})
    if withBenches then
        register("bank", {{x = -0.56, z = 0.0725}, {x = 0.56, z = 0.0725}})
    end
end
