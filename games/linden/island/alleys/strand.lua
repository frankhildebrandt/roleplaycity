return function(plan)
    local function lane(...) plan:lane(1.86, ...) end

    -- A shared walk behind the captains' houses, between the Seestraße and the bathing loop.
    plan:lane(2.12, 3174, -2065.5, 3222.5, -2065.5, 3222.5, -2041.15)
    lane(3187,-2084, 3187,-2065.5)
    lane(3222.5,-2065.5, 3222.5,-2084)
    lane(3263,-2062, 3263,-1990.5)
    for _, z in ipairs({-2053,-2034.5,-1999.5}) do lane(3246,z, 3263,z) end
    lane(3175,-2028.4, 3175,-2015.5, 3225,-2015.5, 3225,-2032.5)

    -- The hotel, the beach kiosk and the two small rows on the bathing loop.
    lane(3009,-2066.5, 3084,-2066.5, 3084,-2085.7)
    lane(3028,-2085.7, 3028,-2066.5)
    lane(3108,-2042, 3108,-2017, 3092,-2017, 3092,-2029.75)
    lane(3128,-2041.5, 3128,-2020)
    lane(3145,-2042, 3145,-2023.5)
    lane(3145,-2041.5, 3145,-2050.7, 3128,-2050.7, 3128,-2041.5)

    -- The upper walk serves both sides of the brick row. The side gaps lead down to the road.
    lane(3012,-2114, 3089,-2114, 3089,-2144, 3104,-2144, 3104,-2109)
    lane(3021.75,-2094.25, 3021.75,-2114)
    lane(3060,-2094.25, 3060,-2114)
    lane(3104,-2109, 3114,-2109, 3114,-2096)
    lane(3114,-2109, 3140,-2109)
    lane(3155,-2096, 3155,-2114, 3238,-2114, 3238,-2094.25)
    lane(3214,-2114, 3214,-2096)
    lane(3204,-2114, 3204,-2135)
    lane(3163,-2114, 3163,-2153, 3242,-2153, 3242,-2135, 3163,-2135)
end
