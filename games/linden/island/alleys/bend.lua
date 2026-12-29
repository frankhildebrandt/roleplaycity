return function(plan)
    local function lane(...) plan:lane(1.86, ...) end

    -- From Schaubude to the pump yard in Westend.
    lane(-213,126.75, -213,205.5)
    lane(-213,168, -198,168)
    lane(-185.9,148.1, -114.1,148.1)
    plan:lane(1.36, -176.25,148.1, -176.25,166)
    lane(-161,148.1, -161,161.8, -169,161.8)
    lane(-168,161.8, -168,186)
    lane(-175.8,183, -168,183)
    lane(-168,186, -157,186)
    plan:lane(1.12, -178,188.625, -168,188.625, -168,186)
    plan:lane(1.36, -157.5,186, -157.5,192.25, -114.1,192.25)
    lane(-130,161.8, -130,166.5, -124.5,166.5)
    lane(-124.5,165.25, -124.5,172)
    plan:lane(1.4, -124.5,172, -124.5,192)
    lane(-146,166.5, -130,166.5)
    lane(-146,166.5, -146,178.5)

    -- The old houses face the orchard, the shop row shares its back lane with the residents.
    lane(-101.8,148.1, -65,148.1)
    plan:lane(1.54, -65,133.7, -65,179)
    lane(-87,148.1, -87,185.9)
    plan:lane(1.38, -87,185.9, -101.8,185.9)
    lane(-87,169, -65,169)
    plan:lane(1.36, -97.5,192.25, -54.7,192.25)
    lane(-87,185, -87,192)
    lane(-39,148.1, 25.75,148.1)
    lane(-32,148.1, -32,168.25)
    plan:lane(1.36, -43.2,192.25, -5.5,192.25, -5.5,184, 17.5,184, 17.5,173.3)

    -- The narrowest passage sits between the gable and kitchen door.
    lane(39.3,148.1, 89.5,148.1, 89.5,167.3)
    lane(89.5,143.25, 89.5,148.1)
    lane(114.1,148.1, 189,148.1, 189,168.3)
    plan:lane(1.36, 124.3,148.1, 124.3,161.125)
    lane(122.5,183, 145,183, 145,192)
    plan:lane(1.36, 145,192.25, 202.15,192.25)

    -- Three café terraces. Walk behind the tables and come out beside the limes.
    lane(-161,203.5, -148,203.5)
    lane(-161,203.5, -161,211.36)
    plan:lane(1.34, -85,203.48, -73.75,203.48)
    lane(-85,203.6, -85,206.3)
    lane(149.75,204.5, 166.5,204.5)
    lane(156.7,204.25, 156.7,216.4)

    -- Outside the bend, each group has a garden-side footpath with a return to the promenade.
    lane(-51,212.55, -51,236.5, -28.75,236.5)
    lane(20.5,231.5, 53.8,231.5, 53.8,211.25)
    lane(53.8,228.5, 92.75,228.5)
    lane(183.5,216.25, 183.5,227, 218.5,227)
    lane(218.5,212.6, 208,212.6)
end
