local function flowers(place, x, z, yaw)
    place("shop_blumenkasten", x, z, yaw, -.012)
    place("shop_strandblumen", x, z, yaw, .458)
end

-- Two breaks in the boundary line up with the brick walk across the garden.
local function boundary(place, side)
    for i = 0, 3 do
        place("moewenhof_zaun", side*(3.52+2.4*i), 1.566, 0, -.012)
        place("moewenhof_zaun", side*12.01, .326-2.4*i, side*90, -.012)
    end
    place("polizei_topf", side*2.959, .806, 0, -.012)
    place("polizei_hortensie", side*2.959, .806, 0, .520)
    flowers(place, side*4.43, .724, 0)
    for i = 0, 2 do
        place("moewenhof_rosen", side*(6.36+i*2.22), .797, i%2*180, -.012)
        place("moewenhof_rosen", side*11.37, -1.33-i*2.27, side*90, -.012)
    end
    for i = 0, 3 do
        place("moewenhof_rosen", side*13.673, -15.68-i*2.29, side*90+i%2*180, -.012)
    end
end

return function(place)
    for _, side in ipairs({-1, 1}) do
        boundary(place, side)
        place("bank", side*6.63, -9.245, 180)
        place("pflanzkuebel", side*9.154, -9.263, 0, -.012)
        place("zitrusbaum", side*9.154, -9.263, side*36, .538)
        flowers(place, side*3.819, -8.919, 180)
        place("krankenhaus_blumenkasten", side*7.846, -13.614, 0, -.012)
        place("baudi_hof_blumenampel", side*1.927, -9.635, 0, 1.902)
        place("baudi_hof_blumenampel", side*1.927, -12.971, 0, 1.902)
    end
    place("moewenhof_spalier", -9.751, -5.872, -90, -.012)
    place("moewenhof_spalier", 12.851, -20.951, 90, -.012)
    for _, x in ipairs({-9.991, 11.351}) do
        place("moewenhof_spalier", x, -23.801, 180, -.012)
    end
    for _, x in ipairs({-7.21, 0, 8.15}) do flowers(place, x, -24.246, 180) end
    place("moewenhof_fahrrad", 10.321, -13.617, -7, -.012)
    place("moewenhof_fahrrad", -5.314, -13.521, 171, -.012)
    place("baudi_hof_giesskanne", -8.994, -13.583, 34, -.012)
end
