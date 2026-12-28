-- Leave the gaps between landings clear. All offsets are measured above the common granite paving.
local function street(put)
    put("ganghof_rosen", -20.848, .422, 0, .012)
    put("ganghof_briefkasten", -17.061, .437, -12, .012)
    put("ganghof_fahrrad", -15.541, .395, -8, .012)
    put("ganghof_fahrrad", -8.693, .659, 5, .012)
    put("ganghof_rosen", -3.759, .586, 0, .012)
    put("ganghof_aushang", -1.488, -3.561, 90, .721)
    put("ganghof_rosen", 3.369, .616, 0, .012)
    put("ganghof_briefkasten", 4.971, .516, 8, .012)
    put("ganghof_aushang", 7.518, .169, 0, 1.065, .7)
    put("ganghof_rosen", 14.571, .367, 0, .012)
    put("ganghof_haspel", 20.498, .319, 11, .012)
    put("ganghof_ruder", -11.263, -9.241, 0, .012)
    put("ganghof_aushang", -10.49, -9.608, 0, .872)
    put("ganghof_fahrrad", 2.99, -9.726, -6, .012)
    put("ganghof_rosen", -1.967, -9.789, 0, .012)
end

local function grass(put, x, z)
    put("kneipe_pflanzfass", x, z, 0, .012)
    put("kneipe_strandhafer", x, z, 0, .522)
end

local function ropeyard(put)
    put("ganghof_haspel", -18.34, -20.17, 7, .012)
    put("ganghof_haspel", -11.71, -15.123, 123, .012)
    put("bank", -9.121, -15.094, 180, .012)
    grass(put, -7.206, -15.087)
    put("ganghof_waesche", -9.864, -17.625, 90, 4.28, 1.078)
    put("ganghof_rosen", -10.986, -20.241, 0, .012)
    put("ganghof_fahrrad", -8.796, -20.106, -9, .012)
    put("ganghof_briefkasten", -5.329, -25.096, 90, .012)
    put("ganghof_aushang", -2.568, -24.884, -90, .964)
    put("baudi_haus_kartons", -8.038, -32.394, 180, .012)
    put("ganghof_waesche", -4.203, -26.262, 0, 3.11, .567)
    grass(put, -14.904, -32.053)
end

local function zincyard(put)
    put("ganghof_hofbaum", 8.412, -26.521, 31, .012)
    put("ganghof_ruder", 7.212, -17.624, 180, .012)
    put("bank", 3.562, -25.74, 90, .012)
    grass(put, 3.683, -27.544)
    put("baudi_haus_kartons", 12.472, -20.788, -87, .012)
    put("baudi_haus_saecke", 12.527, -22.116, -92, .012)
    put("ganghof_fahrrad", 12.618, -27.458, -94, .012)
    put("ganghof_rosen", 12.72, -29.513, -90, .012)
    put("restaurant_kasten", .006, -32.779, -90, .012)
    for i = 0, 3 do
        put("restaurant_strandflieder", .006, -32.059-i*.48, 73*i, .501)
    end
    put("ganghof_aushang", 13.188, -26.795, -90, .888)
    put("ganghof_briefkasten", 3.928, -29.567, -7, .012)
    for _, x in ipairs({2.555, 9.164}) do
        put("ganghof_zaun", x, -29.043, 0, .012)
        put("ganghof_rosen", x, -29.702, 0, .012)
    end
    put("baudi_hof_giesskanne", 4.461, -29.807, -51, .012)
    grass(put, 7.298, -29.831)
    put("ganghof_rosen", 16.03, -32.921, 0, .012)
end

return function(put, light)
    street(put)
    ropeyard(put)
    zincyard(put)
    local function cable(x, z, yaw, height, scale)
        local span = put("ganghof_lichterkette", x, z, yaw, height, scale)
        light(span, -.502*scale, 0, 4.53, 0xffb565, .83, true)
    end
    cable(-12.137, -17.63, 90, 3.487, 1.085)
    cable(8.123, -21.731, 0, 3.967, 1.714)
    cable(.289, -18.704, 90, 3.564, .574)
    cable(-12.566, -4.378, 0, 3.45, .474)
    cable(11.489, -2.641, 0, 3.316, .451)
end
