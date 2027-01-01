-- Continue the modelled porches, timber decks and garden paving up to the public walks.
-- Coordinates are the outer edges of the existing aprons. Do not pave over the GLB floors.
return function(plan)
    local function walk(x, z, u, v)
        plan:add("path", x, z, u, v)
    end

    -- From the quay bridge, turn into the rear lane and walk past Zweitfaden to Kanalweg.
    walk(-70.48, 24, -68.72, 31)
    plan:lane(1.86, -66.5,31, -66.5,53.35, -63,53.35)
    walk(-63.25, 51.5, -44.75, 55.2)
    walk(-55.45, 55.2, -52.55, 55.6)

    -- The corner of Nordwall and Marktgasse in front of the pharmacy, and its yard door onto the rear lane.
    walk(4, -180.95, 24, -176.7)
    walk(20.8, -180.95, 27.6, -174.8)
    walk(22.7, -177, 27.6, -173.4)
    walk(24, -173.5, 27.6, -166.3)
    walk(5.94, -166.4, 7.54, -165.4)

    -- Clinic wing, service door and lake house.
    walk(-126, -126.05, -124.5, -124.19)
    walk(-3564, -722.2, -3556.95, -720.88)
    walk(1302.04, -2409.65, 1303.96, -2400)
    plan:add("step", 1301.35, -2409.65, 1304.65, -2407.9)

    -- Continue from the Seestraße around the west gable, keeping the parking bay clear.
    plan:add("lane", 3115.625,-2119.755, 3116.94,-2104)
    plan:add("path", 3116.94,-2116.78, 3118.53,-2115.47)
    plan:lane(1.52, 3116.25,-2111.83, 3133.4375,-2111.83)
    for _, x in ipairs({3120.3125,3133.4375}) do
        plan:add("path", x-0.85,-2113.375, x+0.85,-2111.83)
    end
    plan:add("path", 3125.67,-2119.755, 3127.33,-2104)
    plan:lane(1.66, 3116.25,-2104, 3126.5,-2104)

    -- From the bend of Färbergasse to the brass threshold of Glutmöwe.
    walk(32.81, 186.9, 40.8, 189.1)

    -- Three entrances to the paved lanes inside Seilerhof and Zinkhof.
    for _, z in ipairs({-157, -145, -134.6}) do walk(213.4, z-1.08, 217.68, z+1.08) end

    -- Meet the lowered kerb at Osttor and continue along both laundry windows.
    walk(242.55, 17.1, 245.45, 23)
    plan:add("step", 236.2, 20.25, 251.8, 22.87)

    -- The villa's sun deck has stepping stones along the northern wall.
    walk(-970.3, -6564.9, -967, -6563.1)
    walk(-970.3, -6576.95, -967, -6575.47)
    walk(350.53, 3384.1, 354.95, 3385.9)
    walk(350.62, 3376.4, 354.95, 3377.93)

    -- The front stoops face the quay. At the back go between the washing line and rose beds.
    for _, x in ipairs({382.72, 389, 395.75}) do walk(x-0.78, 3460.76, x+0.78, 3464.94) end
    walk(374.5, 3444.5, 377.4, 3445.78)
    walk(389.28, 3437.5, 390.55, 3443.4)
    walk(397.45, 3437.5, 398.95, 3441.8)
    plan:lane(1.7, 374.5,3444.95, 374.5,3437.5, 407,3437.5, 407,3426)

    -- Paired homes. Both gardens have a gate in the outer fence.
    for _, z in ipairs({157, 161.8}) do walk(213.4, z-0.84, 217.24, z+0.84) end
    walk(237.6, 154.1, 244, 155.7)
    walk(238.6, 166.65, 244, 167.95)
    plan:lane(1.7, 213.95,139.5, 244,139.5, 244,175.65, 213.95,175.65)
end
