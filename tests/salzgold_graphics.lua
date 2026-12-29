local dyes = {29, 42, 28, 62, 23, 3}

-- Advance the production gait before aiming the camera at the moving joint.
local function stride(preview, i)
    local player = preview.player
    player.speed = i%2 == 0 and 5.8 or 1.65
    for frame = 1, 12 do
        player.distance = frame * player.speed / 24
        preview.avatar:animate(player, frame/24)
    end
end

local function eyewear(first, hats)
    return function(look, i, body)
        local cut = first + math.min(i, 3) - 1
        look.frameColor = dyes[cut-45]
        look.ears, look.shape, look.profile = body == 1 and 1 or 7, body == 1 and 9 or 1, body
        local yaw = i == 4 and 1.15 or body == 1 and .04 or -.57
        if not hats then return "eyewear", cut, yaw, .224, nil, 0, .117 end
        look.headwear, look.hatColor = hats[i], ({30, 43, 53, 60})[i]
        look.mask, look.profile = ({3, 10, 4, 17})[i], body == 1 and 2 or 3
        look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
        return "eyewear", cut, body == 1 and -.61 or .27, .33, nil, 0, .106
    end
end

local function wrist(look, i, body)
    if body == 1 then return "wristR", i+12, 1.28, .137, "hand_r", -.016 end
    return "wristL", i+12, -1.27, .137, "hand_l", -.016
end

local function finger(look, i, body)
    if body == 1 then return "ringR3", i+12, 1.32, .073, "middle_01_r", .019 end
    return "ringL4", i+12, -1.32, .067, "ring_01_l", .016
end

local function gesture(preview, i)
    local player = preview.player
    if i == 1 then
        player.state.activity, player.state.remaining = 5, .95
    elseif i == 2 then
        player.state.wave = 1
    else
        return stride(preview, i)
    end
    preview.avatar:animate(player, .9)
end

local function reach(preview, i, body)
    if body == 2 then return stride(preview, i) end
    preview.player.state.wave = 1
    preview.avatar:animate(preview.player, 1)
end

return function(sheet)
    sheet("salzgoldklar", eyewear(46))
    sheet("salzgoldsonne", eyewear(49))
    sheet("salzgoldhelme", eyewear(46, {36, 34, 33, 35}), nil, stride)
    sheet("salzgoldcaps", eyewear(49, {37, 20, 34, 18}), nil, stride)
    sheet("salzgoldbuegel", function(look, i, body)
        look.hair, look.shape, look.profile = 9, 1, 2
        look.ears, look.headwear = i%2 == 1 and 1 or 7, ({1, 1, 33, 34})[i]
        look.frameColor, look.hatColor = 28, 54
        return "eyewear", 48, body == 1 and 1.44 or -1.44, .228, nil, 0, .094
    end, nil, stride)

    sheet("salzgoldhals", function(look, i, body)
        look.shirtColor = ({31, 23, 31, 18})[i]
        return "neck", i+12, body == 1 and .04 or -.38, .254, nil, .207, .115
    end)
    sheet("salzgoldkragen", function(look, i, body)
        look.fullness, look.build = body == 1 and 9 or 1, body == 1 and 9 or 1
        look.fitness, look.chest, look.bust = body == 1 and 1 or 7, 9, 9
        look.outfit, look.coat = ({1, 4, 1, 3})[i], ({1, 4, 17, 1})[i]
        return "neck", i+12, body == 1 and .72 or -.62, .32, nil, .207, .125
    end, nil, stride)
    sheet("salzgoldausschnitt", function(look, i, body)
        look.swim, look.top = i == 1 and 2 or 1, i == 2 and 45 or 1
        look.dress = ({1, 1, 21, 31})[i]
        look.fullness, look.build = body == 2 and 9 or 1, body == 2 and 9 or 1
        look.chest, look.bust, look.fitness = 9, 9, 7
        return "neck", i+12, body == 1 and 1.24 or -1.23, .334, nil, .207, .107
    end)
    sheet("salzgoldprofil", function(look, i, body)
        look.hair, look.outfit = 3, 8
        look.fullness, look.build = body == 1 and 9 or 1, body == 1 and 9 or 1
        look.fitness, look.chest, look.bust = body == 1 and 1 or 7, 9, 9
        return "neck", i+12, body == 1 and 1.62 or -1.62, .35, nil, .192, .06
    end)
    sheet("salzgoldfern", function(look, i, body)
        return "neck", i+12, body == 1 and -.22 or .42, .55, nil, .144, .10
    end, 4)
    sheet("salzgoldrollen", function(look, i, body)
        look.eyewear = ({46, 51, 50, 49})[i]
        look.frameColor = dyes[look.eyewear-45]
        look.hair, look.color = ({4, 8, 3, 5})[i], ({7, 1, 3, 2})[i]
        look.coat, look.coatColor = ({25, 45, 1, 30})[i], ({30, 23, 58, 14})[i]
        look.shirtColor = ({3, 4, 55, 33})[i]
        return "neck", i+12, body == 1 and -.26 or .32, .485, nil, .095, .105
    end, nil, stride)
    sheet("salzgoldbrust", function(look, i, body)
        look.outfit = 8
        look.build, look.fullness, look.fitness, look.chest, look.bust = 9, 9, 7, 9, 9
        return "neck", i+12, body == 1 and .18 or -.18, .227, nil, .23, .137
    end, nil, stride)

    sheet("salzgoldarme", wrist)
    sheet("salzgoldanzug", function(look, i, body)
        look.outfit = i%2 == 0 and 2 or 3
        return wrist(look, i, body)
    end)
    sheet("salzgoldarbeit", function(look, i, body)
        look.outfit = 4
        look.armwear, look.armEnd, look.armColor = ({18, 19, 34, 33})[i], i > 2 and 3 or 1, 30
        if i == 3 then
            look.armSide = body == 1 and 3 or 2
            look[body == 1 and "wristL" or "wristR"] = 15
        end
        return wrist(look, i, body)
    end)
    sheet("salzgoldsturm", function(look, i, body)
        look.outfit, look.top = 8, 65
        look.coat, look.coatColor = i > 2 and 13 or 1, 60
        look.armwear, look.armEnd, look.armColor = 33, i%2 == 1 and 1 or 3, 14
        return wrist(look, i, body)
    end, nil, stride)
    sheet("salzgoldaermel", function(look, i, body)
        look.outfit, look.gloves = ({4, 1, 4, 5})[i], 3
        look.armwear, look.armEnd, look.armColor = ({32, 4, 25, 1})[i], 3, 30
        look.build, look.armSize, look.fullness = 9, 9, 9
        return wrist(look, i, 3-body)
    end)
    sheet("salzgoldgesten", function(look, i, body)
        local right = body == 1 and i ~= 2
        local key, joint = right and "wristR" or "wristL", right and "hand_r" or "hand_l"
        local angle = ({.1, 2.9, 1.32, 1.22})[i]
        return key, i+12, right and angle or -angle, .202, joint, 0
    end, nil, gesture)

    sheet("salzgoldringe", finger)
    sheet("salzgoldgriffe", function(look, i, body)
        if body == 1 then return "ringL2", i+12, -2.72, .085, "index_01_l", -.019 end
        return "ringR2", i+12, 1.24, .093, "index_01_r", .016
    end, nil, reach)
    sheet("salzgoldfinger", function(look, i, body)
        local right, thumb = (i+body)%2 == 0, i%2 == 1
        local bone = thumb and "thumb_02" or "pinky_01"
        local key = (right and "ringR" or "ringL") .. (thumb and 1 or 5)
        look.armSide, look.armEnd = right and 3 or 2, 3
        look.armwear, look.armColor = i > 2 and 25 or 1, 23
        local angle = thumb and .57 or 1.94
        return key, i+12, right and angle or -angle, .083, bone .. (right and "_r" or "_l"), .016
    end)
    sheet("salzgoldhandschuhe", function(look, i, body)
        look.gloves = 2
        look.armwear, look.armEnd, look.armColor = ({32, 4, 25, 33})[i], i == 2 and 2 or 3, 30
        return finger(look, i, 3-body)
    end)
    sheet("salzgoldhaende", function(look, i, body)
        look.armEnd, look.armColor = math.min(i, 3), 30
        look.wristL, look.wristR = i+12, i+12
        for j = 1, 5 do
            local ring = 13+(i+j-2)%4
            look["ringL" .. j], look["ringR" .. j] = ring, ring
        end
        local glove = ({18, 4, 25, 33})[i]
        local running = i%2 == 0
        if body == 1 then return "armwear", glove, 1.32, running and .292 or .256, "hand_r", .052 end
        return "armwear", glove, -1.32, running and .27 or .224, "hand_l", running and .012 or .046
    end, nil, stride)
end
