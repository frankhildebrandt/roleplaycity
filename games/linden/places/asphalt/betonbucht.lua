-- The central aisle reaches all three levels and leaves both landings free.
return function(put, light, group, floodlight)
    local objects = group.world
    local row = objects.library.asphalt_sitzreihe or objects:define("asphalt_sitzreihe", {})
    row.seats = {{x = -1.32, z = .06}, {x = -.44, z = .06}, {x = .44, z = .06}, {x = 1.32, z = .06}}
    put("asphalt_rollfeld", 0, 0)
    put("asphalt_tribuene", 0, 16)
    put("asphalt_funbox", 0, 9.5)
    put("asphalt_rail", 5.2, 4)
    for _, side in ipairs({-1, 1}) do
        put("asphalt_rampe", side*10, 9.5, side == 1 and 0 or 180)
        floodlight(side*15.3, 2.4, -side*135, 2.2)
        for i = 1, 3 do
            put("asphalt_sitzreihe", side*3.52, 15.44+2*i, 0, .32*i)
        end
        for _, x in ipairs({1.958, 5.901}) do light(side*x, 17.16, 4.61, 7.7, 0xc3ffed, 1.32, true) end
    end
end
