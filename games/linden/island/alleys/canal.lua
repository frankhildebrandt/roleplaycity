return function(plan)
    local function lane(...) plan:lane(1.86, ...) end

    -- The quay and both banks of the canal, between the short rows of shops.
    lane(-185.9,32.5, -125.5,32.5)
    lane(-128,32.5, -128,55.25)
    lane(-101.8,31, -51,31, -51,25.2)
    plan:lane(1.54, -43,25.2, -43,55)
    plan:lane(1.54, -32,25.2, -32,55)
    lane(-8,32, 2,32, 2,25.2)
    lane(44.5,25.2, 44.5,36)
    lane(44.5,31, 74,31, 74,32.5, 101.8,32.5)
    plan:lane(1.7, 114.1,31.9, 126,31.9, 126,32.5, 189,32.5, 189,24)
    lane(126,32.5, 126,55)
    lane(184,32.5, 184,41.12, 194,41.12)

    -- Flanking paths keep the shared gardens and the reading court in the middle open.
    lane(-185.9,81, -166,81)
    plan:lane(1.38, -124.5,97, -124.5,122.4)
    lane(-101.8,81, -83,81, -83,92.5, -65,92.5)
    plan:lane(1.54, -91,81, -91,122.4)
    plan:lane(1.54, -65,66.4, -65,122.4)
    lane(-30,90, -30,122.4)
    lane(-30,96, -16,96)
    lane(-7,90, 21,90, 21,96, 26,96, 26,122.4)
    lane(11,90, 11,96)

    lane(54,66.4, 54,122.4)
    lane(54,92.5, 87.5,92.5, 87.5,122.4)
    lane(126,66.4, 126,101.5, 162,101.5, 162,92.5)
    lane(122.5,101.5, 126,101.5)
    lane(114.1,92.5, 189.5,92.5)
    lane(189.5,66.4, 189.5,122.4)

    -- The lime trees face the street. Private entrances share the path on the other side.
    lane(231,36.5, 231,127)
    for _, z in ipairs({45.5,119}) do lane(214,z, 231,z) end
end
