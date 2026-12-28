local Costumes = require("games.linden.character.costumes")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

-- Check the real rig, including hidden face layers and the hands which remain in everyday clothes.
local function fitted(look)
    local code = Look.encode(look)
    local saved = Look.decode(code)
    assert(Look.valid(code) and saved.mascotHead == look.mascotHead and saved.mascotColor == look.mascotColor)
    assert(saved.glasses == look.glasses and saved.hat == look.hat and saved.gloves == look.gloves)
    local _, parts = Wardrobe.fit(saved)
    local kinds = {}
    for _, part in ipairs(parts) do
        assert(part.mesh and part.texture)
        kinds[part.kind] = (kinds[part.kind] or 0) + 1
    end
    local hood, suit = Costumes.head(saved), Costumes.mascot(saved)
    if hood and suit then
        assert(kinds[15] == #parts)
    elseif hood then
        assert(parts[1].kind == 1 and kinds[15] and not Wardrobe.collar(saved))
        for _, kind in ipairs({2, 3, 5, 6, 7, 8, 9}) do assert(not kinds[kind]) end
    else
        assert(suit and parts[1].kind == 1 and kinds[1] == 1 and kinds[15] and not kinds[14])
        assert(kinds[3] and kinds[5] and kinds[6] and kinds[7] and kinds[9])
    end
    return code
end

local function sheet(renderer, name, setup)
    Studio.sheet(renderer, "mascots-" .. name, 3, 2, function(p, i)
        local body, cut = math.ceil(i / 3), 17 + (i - 1) % 3
        local look = Look.neutral()
        look.body, look.skin, look.hair = body, body == 1 and 2 or 5, body == 1 and 2 or 5
        look.costume, look.costumeColor, look.mascotHead = cut, ({6, 7, 2})[cut - 16], 2
        look.glasses, look.gloves, look.wristL, look.earR = 2, 2, 3, 2
        p.id, p.yaw = 1, -0.22
        local distance, centre = setup(p, look, cut)
        local scale = Stature.scale(body, look.height)
        p.state.look = fitted(look)
        return (distance or 2.45) * scale, (centre or (body == 1 and 1.57 or 1.45)) * scale, 0
    end)
end

local function shirt(look, cut)
    look.costume, look.mascotHead, look.hat, look.mask = 1, cut - 14, 3, 2
    look.outfit, look.trousers, look.shirtPrint = 4, 4, 2
end

return function(renderer)
    sheet(renderer, "open", function() end)
    sheet(renderer, "profile", function(p, look)
        p.yaw, look.build, look.fitness, look.fullness = 1.44, 9, 1, 9
    end)
    sheet(renderer, "shirt", function(p, look, cut)
        shirt(look, cut)
        return 4.25, look.body == 1 and 1.75 or 1.64
    end)
    sheet(renderer, "nape", function(p, look, cut)
        shirt(look, cut)
        p.yaw, look.build, look.fitness, look.fullness = 2.81, 1, 7, 1
    end)
    sheet(renderer, "run", function(p, look, cut)
        shirt(look, cut)
        p.speed, p.lead, p.yaw = 5.8, 25, 0.75
        look.build, look.fitness, look.height, look.chest, look.bust = 9, 7, 9, 7, 7
        look.fullness, look.belly, look.hipWidth, look.glutes, look.armSize, look.thighSize = 9, 9, 9, 9, 9, 9
        return 10.1, look.body == 1 and 1.03 or 0.98
    end)
    for offset = 1, 2 do
        sheet(renderer, "mix-" .. offset, function(p, look, cut)
            look.mascotHead, look.mascotColor = 3 + (cut - 17 + offset) % 3, ({8, 3, 7})[cut - 16]
            p.yaw = offset == 1 and -0.48 or 0.59
            return 4.55, look.body == 1 and 1.71 or 1.62
        end)
    end
    sheet(renderer, "owl", function(p, look, cut)
        look.costume, look.mascotHead, look.mascotColor = 12, cut - 14, #Costumes.headColors
        p.state.wave, p.yaw = 1.1, -0.35
        return 5.1, look.body == 1 and 1.63 or 1.52
    end)
    print("PASS mascot graphics | human faces, hoods on shirts, mixed pairs, owl, movement and neck seams")
end
