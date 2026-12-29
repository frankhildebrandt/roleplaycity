return function(put, light, vent)
    local yard = put("fishery_raeucherhof")
    put("fishery_kielrauch", -5.15, .59, 0, 3.13)
    put("fishery_verkauf", -5.26, -2.29, 0, .022)
    put("ganghof_lichterkette", 2.8, -.14, 0, 3.201, 1.65)
    put("restaurant_brett", -3.84, -2.16, -12, 1.074)
    put("fishery_buecklinge", -5.15, -6.07, 0, .022)
    put("fishery_buecklinge", 4.93, -7.33, -31, .022)
    put("fishery_buchenholz", 7.79, -8.64, -90, .022)
    put("fishery_buchenholz", -5.93, -8.71, 16, .022)
    put("fishery_fangkiste", -2.96, -8.61, 8, .022)
    put("bank", 7.53, -3.23, -90, .022)
    for _, z in ipairs({-2.27, -4.19}) do
        put("kneipe_fasstisch", 4.6, z, 0, .022)
        put("kneipe_barhocker", 3.57, z, 90, .022)
        put("restaurant_teller", 4.79, z, 0, .798)
        light(put("kneipe_windlicht", 4.36, z, 0, .798), .17, 0, 2.66, 0xffb166, .54)
    end
    light(put("kneipe_haengelampe", -5.17, -3.21, 0, 3.46), -.94, 0, 5.9, 0xffce84, .93)
    for side = -1, 1, 2 do
        light(yard, .47, -9.41, 3.86, 0xff732c, .94, false, 2.196*side)
        vent(yard, 12.1+1.824*side, -12.32, 2.196*side, 0xaea99f, .55, .92)
    end
    return 17.1, 14.5
end
