local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local choose = require("tests.jewellery_trial")
local label = require("games.linden.ui.panel").label

-- Capture the shop's real fittings without relying on any role preset or profile.
local lineup = {
    {"headwear", 33, 1, 53, -0.56}, {"headwear", 34, 2, 87, 0.88},
    {"headwear", 35, 2, 60, -0.72}, {"headwear", 36, 1, 30, 0.39},
    {"headwear", 37, 2, 79, -0.43}, {"mask", 19, 1, 2, 0.32},
    {"mask", 20, 2, 18, -0.25}, {"mask", 21, 1, 2, 0.41},
    {"armwear", 33, 1, 53, 1.21}, {"armwear", 34, 2, 46, 1.15},
    {"belt", 29, 2, 30, 0.46}, {"belt", 30, 1, 45, -0.47},
}

local stripes = {headwear = 0xff8138, mask = 0xf6b850, armwear = 0xfc535c, belt = 0x7ce1d2}

return function(renderer)
    window.resize(1600, 1200)
    local fonts, captions = require("engine.client.fonts").new(), {}
    Studio.sheet(renderer, "reviermode-details", 4, 3, function(p, i)
        local field, cut, body, dye, turn = unpack(lineup[i])
        local look = Look.neutral()
        look.body, look.skin, look.hair, look.color = body, (i+2)%5+1, i == 7 and 51 or 8, i%6+1
        look.outfit, look.shirtColor = 4, ({30, 6, 14, 3})[(i-1)%4+1]
        look.hatColor, look.armColor, look.beltColor, look.buckleColor = dye, dye, dye, 19
        if field == "belt" then
            look.top, look.trousers, look.bottom, look.bottomColor = 5, 8, 14, 1
        elseif field == "armwear" then
            look.outfit, look.vest = 8, 2
        elseif i == 4 or i == 5 then
            look.eyewear, look.frameColor = i == 4 and 6 or 32, 3
        end
        local picker = assert(choose(look, field, cut))
        captions[i] = {picker.catalogue.labels[cut], picker.groups[picker.group].brand}
        p.state.look, p.id, p.yaw = Look.encode(picker.draft), 1, turn
        if field == "belt" then return 2.76, body == 1 and 0.972 or 0.887, 0 end
        if field == "armwear" then
            local avatar = Avatar.new()
            avatar:animate(p, 0)
            local pose = avatar.pose
            local x, y, z = pose:point("hand_r", pose:pivot("hand_r"))
            local distance = body == 1 and 3.18 or 2.44
            p.center = (x*math.cos(turn)+z*math.sin(turn))/(2*distance*math.tan(math.rad(13)))
            return distance, y-(body == 1 and 0.031 or 0.024), 0
        end
        local distance, target = Studio.portrait(p, look, 3)
        return distance*(i == 6 and 1.11 or 0.96), target+0.033, 0
    end, function(i, x, y, w, h)
        local field = lineup[i][1]
        local left, top = x-w/2, y+h/2-47
        local name, brand = unpack(captions[i])
        overlay.rect(left, top, w, 47, 0, 0x122431)
        overlay.rect(left, top, 5, 47, 0, stripes[field])
        label(fonts.bold, name, left+17, top+24, 18, 0xfff9ee, w-132)
        label(fonts.body, brand, left+w-14, top+24, 15, stripes[field], 105, "right")
    end)
end
