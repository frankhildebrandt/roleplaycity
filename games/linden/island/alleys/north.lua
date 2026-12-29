return function(plan)
    local function lane(...) plan:lane(1.86, ...) end

    -- Customs row. Cut through the gaps between party walls into Kontorbogen.
    lane(-194.05,-158, -210.5,-158, -210.5,-198)
    lane(-179,-207, -133,-207)
    lane(-141,-192, -141,-207)
    lane(-97,-205, -84,-205, -84,-209.65)
    lane(-37,-208, 46,-208)
    lane(-20,-208, -20,-221)
    lane(6.5,-208, 6.5,-192)
    lane(53.5,-192, 53.5,-205, 97,-205, 97,-210.5)
    lane(120.5,-207, 191,-207, 191,-209.6)
    lane(163.5,-192, 163.5,-207)
    lane(228,-201, 228,-168.7, 214,-168.7)

    -- Between Nordwall and the hospital, with a service walk to the east wing.
    lane(-185.5,-164.6, -114.1,-164.6)
    lane(-185.5,-164.6, -185.5,-137, -124.5,-137, -124.5,-116)
    plan:lane(1.3, -120.5,-164.6, -120.5,-143.75, -124.5,-143.75, -124.5,-137)
    lane(-159,-137, -159,-116)

    -- The narrow passage at the former workshops opens out towards the book market.
    lane(-101.8,-164.5, -65,-164.5)
    plan:lane(1.5, -65,-164.5, -65,-131)
    lane(-95,-164.5, -95,-131, -55,-131)
    lane(-43,-166.1, -30,-166.1, -30,-137, 25.9,-137)
    lane(-30,-164.5, 25.9,-164.5)
    lane(-42,-131, -30,-131, -30,-137)

    -- The two back streets at Osttor share a short cut past the brick towers.
    lane(47,-166.1, 49.8,-166.1, 49.8,-164, 90.5,-164, 90.5,-175.5)
    lane(49.8,-164, 49.8,-137, 98,-137, 98,-116)
    lane(46,-131, 49.8,-131, 49.8,-137)
    lane(74.5,-164, 74.5,-137)
    lane(114.1,-164.5, 190,-164.5, 190,-137)
    lane(123.5,-131, 126,-131, 126,-137, 190,-137)
    lane(130.5,-164.5, 130.5,-137)
    lane(164,-137, 164,-164.5)
    lane(190,-137, 190,-131, 199,-131)
    lane(199,-131, 199,-116)
end
