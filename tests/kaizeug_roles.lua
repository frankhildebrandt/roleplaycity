local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

local looks = {
    {headwear = 38, hatColor = 3, mask = 22, armwear = 36, armColor = 2,
     top = 66, topColor = 2, bottom = 58, bottomColor = 3, belt = 31, beltColor = 48, buckleColor = 62},
    {headwear = 40, hatColor = 36, eyewear = 38, top = 66, topColor = 24,
     bottom = 30, bottomColor = 4, belt = 32, beltColor = 39, buckleColor = 62},
    {headwear = 42, hatColor = 23, mask = 23, armwear = 37, armEnd = 2, armColor = 23,
     top = 57, topColor = 48, bottom = 62, bottomColor = 23, eyewear = 32},
    {headwear = 43, hatColor = 89, armwear = 38, armEnd = 2, armColor = 89,
     top = 60, topColor = 2, bottom = 13, bottomColor = 30, eyewear = 39},
    {headwear = 46, hatColor = 60, armwear = 39, armColor = 53, top = 56, topColor = 4,
     bottom = 18, bottomColor = 4, eyewear = 41},
    {mask = 27, armwear = 40, armColor = 30, top = 18, topColor = 80, bottom = 7, bottomColor = 30},
    {mask = 24, armwear = 35, armColor = 39, top = 36, topColor = 3, bottom = 10, bottomColor = 4},
    {mask = 25, armwear = 39, armColor = 55, top = 65, topColor = 27, bottom = 42, bottomColor = 30},
}

-- Animate complete role outfits so cuffs, hair, tools and belts meet real sleeves and collars.
return function(renderer)
    for body = 1, 2 do
        for _, moving in ipairs({false, true}) do
            local name = "kaizeug-roles-" .. body .. (moving and "-run" or "")
            Studio.sheet(renderer, name, 4, 2, function(p, i)
                local look = Look.neutral()
                look.body, look.outfit, look.trousers, look.hair = body, 8, 8, 8
                look.skin, look.color, look.armEnd = (body+i)%6+1, 3, 3
                for field, value in pairs(looks[i]) do look[field] = value end
                p.id, p.yaw, p.state.look = 1, 0.21, Look.encode(look)
                if moving then p.speed, p.lead, p.yaw = 4.9, 28+5*(i%3), 0.82 end
                local scale = Stature.scale(body, look.height)
                return 6.6*scale, (body == 1 and 1.27 or 1.17)*scale, 0
            end)
        end
    end
end
