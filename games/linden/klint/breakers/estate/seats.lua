local one = {{z=0.04}}
local points = {
    fanlounge_rattansessel=one, fanlounge_rattansessel_braun=one, fanlounge_klappsessel=one, fanlounge_polsterstuhl=one,
    fanlounge_gartensessel={{z=0}},
    -- Four people face each other in the water, three sit side by side in the sauna.
    suedkap_whirlpool={{x=0.5,z=0.5,yaw=45},{x=-0.5,z=0.5,yaw=-45},{x=0.5,z=-0.5,yaw=135},{x=-0.5,z=-0.5,yaw=-135}},
    suedkap_sauna={{x=-0.45,z=-0.24},{x=0.12,z=-0.24},{x=0.69,z=-0.24}},
    fanlounge_bierbank={{x=-0.72,z=0},{x=0,z=0},{x=0.72,z=0}},
}

-- Register the seats before the first chair of each kind is placed.
return function(objects)
    for id,seats in pairs(points) do
        local shape = objects.library[id] or objects:define(id,{})
        shape.seats = shape.seats or seats
    end
end
