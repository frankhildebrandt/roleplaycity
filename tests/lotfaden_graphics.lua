-- Four columns follow the saved cut order. Alternate the near hand to expose both mount rotations.
local function head(look, i, body)
    look.frameColor = ({29, 42, 53, 23})[i]
    look.ears, look.shape, look.profile = body == 1 and 1 or 7, body == 1 and 9 or 1, body
end

local function cuff(look, i, body)
    if body == 1 then return "wristR", i+8, 1.28, .137, "hand_r", -.016 end
    return "wristL", i+8, -1.27, .137, "hand_l", -.016
end

local function finger(look, i, body)
    if body == 1 then return "ringR3", i+8, 1.32, .073, "middle_01_r", .019 end
    return "ringL4", i+8, -1.32, .067, "ring_01_l", .016
end

return function(sheet)
    sheet("revierbrillen", function(look, i, body)
        head(look, i, body)
        return "eyewear", i+41, body == 1 and .04 or -.85, .225, nil, 0, .119
    end)

    sheet("reviermasken", function(look, i, body)
        head(look, i, body)
        look.headwear, look.hatColor = ({27, 25, 18, 28})[i], 30
        look.mask, look.profile = ({3, 10, 4, 17})[i], body == 1 and 2 or 3
        look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
        return "eyewear", i+41, body == 1 and 1.03 or -.26, .312, nil, 0, .106
    end)

    sheet("revierhals", function(look, i, body)
        look.shirtColor = ({30, 18, 72, 9})[i]
        return "neck", i+8, body == 1 and .04 or -.38, .254, nil, .207, .115
    end)

    sheet("revierkragen", function(look, i, body)
        look.fullness, look.build = body == 1 and 9 or 1, body == 1 and 9 or 1
        look.fitness, look.chest, look.bust = body == 1 and 1 or 7, 9, 9
        look.outfit, look.coat = ({8, 4, 1, 3})[i], ({1, 4, 17, 1})[i]
        return "neck", i+8, body == 1 and .72 or -.62, .32, nil, .207, .125
    end)

    sheet("revierausschnitt", function(look, i, body)
        look.swim, look.top = i == 1 and 2 or 1, i == 2 and 45 or 1
        look.dress = ({1, 1, 21, 31})[i]
        look.fullness, look.build = body == 2 and 9 or 1, body == 2 and 9 or 1
        look.chest, look.bust, look.fitness = 9, 9, 7
        return "neck", i+8, body == 1 and 1.24 or -1.23, .334, nil, .207, .107
    end)

    sheet("revierprofil", function(look, i, body)
        look.hair, look.outfit = 3, 8
        look.fullness, look.build = body == 1 and 9 or 1, body == 1 and 9 or 1
        look.fitness, look.chest, look.bust = body == 1 and 1 or 7, 9, 9
        return "neck", i+8, body == 1 and 1.62 or -1.62, .35, nil, .192, .06
    end)

    sheet("revierfern", function(look, i, body)
        return "neck", i+8, body == 1 and -.22 or .42, .55, nil, .144, .10
    end, 4)

    sheet("revierarme", cuff)
    sheet("revieraermel", function(look, i, body)
        look.outfit, look.gloves = ({4, 1, 4, 5})[i], 3
        look.armwear, look.armEnd, look.armColor = ({32, 4, 25, 1})[i], 3, 30
        look.build, look.armSize, look.fullness = 9, 9, 9
        return cuff(look, i, 3-body)
    end)

    sheet("revierringe", finger)
    sheet("revierfinger", function(look, i, body)
        local right = (i+body)%2 == 0
        local thumb = i%2 == 1
        local bone = thumb and "thumb_02" or "pinky_01"
        local key = (right and "ringR" or "ringL") .. (thumb and 1 or 5)
        look.armSide, look.armEnd = right and 3 or 2, 3
        look.armwear, look.armColor = i > 2 and 25 or 1, 23
        local angle = thumb and .57 or 1.94
        return key, i+8, right and angle or -angle, .083, bone .. (right and "_r" or "_l"), .016
    end)

    sheet("revierhandschuhe", function(look, i, body)
        look.gloves = 2
        look.armwear, look.armEnd, look.armColor = ({32, 4, 25, 1})[i], i == 2 and 2 or 3, 30
        return finger(look, i, 3-body)
    end)
end
