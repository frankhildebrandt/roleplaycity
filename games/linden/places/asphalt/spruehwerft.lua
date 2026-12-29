-- Leave the full sight line down the middle for painting, posing and taking pictures.
return function(put, light, _, floodlight)
    put("asphalt_spruehhof", 0, 0)
    put("asphalt_krake", 0, 18.71)
    put("asphalt_werfttor", -6.48, 1.99)
    put("asphalt_geruest", 10, 4.4)
    put("asphalt_spraydosen", 10.74, 9.83, 90, 1.8)
    put("asphalt_spraydosen", 10.74, 15.58, 90, 1.8)
    put("asphalt_farbtisch", -10.71, 11.74, 90)
    for _, d in ipairs({10.87, 11.74, 12.61}) do
        put("asphalt_spraydosen", -10.93, d, 90, 1.201)
    end
    put("asphalt_spraydosen", -10.62, 12.81, 45, .874)
    put("autohaus_lackfaecher", -10.47, 11.88, 123, .874)
    put("krankenhaus_hocker", -9.54, 12.13, -90)
    put("shop_abfalleimer", -10.76, 10.03)
    put("asphalt_spraydosen", -6.07, 17.76, 18)
    put("asphalt_spraydosen", 4.88, 17.92, -25)
    put("bank", -9.64, 6.7, 81)
    put("bank", -5.46, 4.9, 154)
    put("bank", 4.1, 4.88, -159)
    floodlight(-10.42, 15.43, 39, 1.64)
    floodlight(6.71, 1.31, -146, 1.74)
    for _, side in ipairs({-1, 1}) do
        light(-6.48+side*1.84, 1.13, 4.66, 5.84, 0xffdcaf, 1, true)
        for i = 0, 3 do
            light(side*(1.34+i*2.802), 17.41, 5.85, 7.5, 0xffe7be, .99, true)
        end
    end
end
