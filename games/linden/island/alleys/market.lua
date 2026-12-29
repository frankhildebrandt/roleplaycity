return function(plan)
    local function lane(...) plan:lane(1.86, ...) end

    -- Westend and the yards flanking the market. The arches already open onto the square.
    lane(-213,-121, -213,-83)
    lane(-213,-102, -198,-102)
    lane(-172,-54, -172,-75, -114,-75)
    lane(-130,-104, -130,-65)
    lane(-126,-65, -143,-65, -143,-48)
    lane(-101.7,-72.6, -89,-72.6, -89,-75.5, -65,-75.5)
    lane(-89,-103.7, -89,-75.5)
    plan:lane(1.54, -65,-103.7, -65,-48)
    plan:lane(1.54, 51,-103.7, 51,-66.8)
    lane(51,-75, 88,-75, 88,-48)
    lane(45,-63, 55,-63, 55,-75)

    -- Walk past the film screen and down the open centre aisle.
    lane(126,-74, 126,-48)
    lane(126,-73.25, 133.6,-73.25, 133.6,-77.7, 153,-77.7, 153,-48)
    plan:lane(1.38, 158,-78.2, 158,-74.85, 177,-74.85)
    lane(177,-74.85, 177,-91.5)
    lane(174,-91.5, 186,-91.5)
    lane(188.5,-103.7, 188.5,-91.5, 186,-91.5, 186,-71.2, 187,-71.2, 187,-48)
    lane(158,-74.85, 158,-67.5, 153,-67.5)

    -- Small rear passages, including two tight slots opposite old shopfronts.
    lane(-185.9,-24.68, -114.1,-24.68)
    plan:lane(1.34, -161.5,-3.75, -115,-3.75, -115,-24)
    plan:lane(1.34, -147.5,-24, -147.5,-3.75)
    lane(-93,-20, -78,-20, -78,5.9)
    lane(72.93,-21, 101.8,-21)
    plan:add("path", 66.59,-26, 67.91,-24)
    lane(88,-21, 88,-14.9)
    lane(114.1,-19.5, 131,-19.5, 131,-24, 158.5,-24)
    plan:lane(1.34, 134,-3.75, 183,-3.75)
    lane(134,-3.5, 134,5.9)
    plan:lane(1.34, 158.5,-24, 158.5,-3.75)
    lane(183,-3.5, 183,5.9)

    -- Behind the garages, allow several short cuts out to Osterallee.
    lane(230,-109, 230,-15)
    for _, z in ipairs({-100,-59,-32}) do lane(214,z, 230,z) end
end
