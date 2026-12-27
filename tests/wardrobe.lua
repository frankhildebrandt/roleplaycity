local Studio = require("tests.studio")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Templates = require("games.linden.editor.templates")
local Catalog = require("games.linden.editor.catalog")
local Identity = require("games.linden.character.identity")

local samples = {
    "1113121165566212", "1231262346855331", "1351413154654243",
    "2152651244565114", "2224843557473311", "2351322243656212",
}

local function sheet(renderer, name, columns, rows, setup)
    Studio.sheet(renderer, name, columns, rows, function(p, i)
        local look = Look.decode(Look.upgrade(samples[(i - 1) % #samples + 1]))
        local distance, target, time = setup(p, look, i)
        p.state.look = Look.encode(look)
        return distance, target, time
    end)
end

return function(renderer)
    sheet(renderer, "frisuren", 4, 3, function(p, look, i)
        look.hair, look.color = (i - 1) % Look.limits.hair + 1, i == 12 and 7 or 3
        look.age, look.beard, look.glasses = 1, 1, 1
        look.body, look.profile, look.skin = i < 5 and 1 or 2, 1, 2
        p.yaw = (i % 3 - 1) * 0.65
        return Studio.portrait(p, look, 3)
    end)
    -- Check the back of each outfit at rest and in motion on both rigs.
    Studio.sheet(renderer, "haarfall", 7, 4, function(p, i)
        local look = Look.neutral()
        look.body, look.outfit = i <= 14 and 1 or 2, (i - 1) % 7 + 1
        local moving = (i - 1) % 14 >= 7
        look.hair, look.color, look.build, look.dye = 8, 2, moving and 9 or 5, 3
        p.yaw, p.speed, p.state.look = math.pi, moving and 3.25 or 0, Look.encode(look)
        return 7.6, look.body == 1 and 1.405 or 1.305, 1.5
    end)
    Studio.sheet(renderer, "profile", 4, 3, function(p, i)
        p.state.look = Templates.codes[i + 1]
        p.yaw = (i % 3 - 1) * 0.4
        return Studio.portrait(p, Look.decode(p.state.look), 3)
    end)
    -- Match lighting, pose, skin, clothing and hair. Vary only the face tab within each row.
    Studio.sheet(renderer, "gesichter", 4, 3, function(p, i)
        local look = Look.decode(Templates.codes[({2, 3, 7})[math.ceil(i / 4)]])
        local features = Look.decode(Identity.initial("Spieler" .. i))
        Catalog.each(3, function(field) look[field] = features[field] end)
        look.glasses, look.beard = 1, 1
        p.id, p.yaw = 1, 0
        p.state.look = Look.encode(look)
        return Studio.portrait(p, look, 3)
    end)
    sheet(renderer, "brillen", 4, 3, function(p, look, i)
        look.hair, look.glasses = ({5, 7, 10, 11})[(i - 1) % 4 + 1], 2 + math.floor((i - 1) / 4)
        look.color, look.beard = 4, 1
        p.yaw = (i % 3 - 1) * 0.46
        return Studio.portrait(p, look, 3)
    end)
    sheet(renderer, "baerte", 4, 2, function(p, look, i)
        look.body, look.hair, look.color = 1, 1, i == 8 and 7 or 2
        look.beard, look.glasses = math.min(i, Look.limits.beard), 1
        p.yaw = i == 8 and 0.85 or 0.18
        return Studio.portrait(p, look, 2)
    end)
    sheet(renderer, "konturen", 3, 2, function(p, look, i)
        look.shape, look.cheeks, look.lips = i % 2 == 0 and 1 or 9, 9, i <= 3 and 9 or 1
        look.nose, look.chin, look.age = look.shape, look.shape, 3
        p.yaw = (i % 3 - 1) * 0.55
        return Studio.portrait(p, look, 2)
    end)
    sheet(renderer, "outfits", 7, 2, function(p, look, i)
        look.outfit = (i - 1) % Look.limits.outfit + 1
        look.body = i > 7 and 2 or 1
        look.pants = i > 7 and 4 or 1
        look.build = i % 2 == 0 and 1 or 9
        p.yaw = (i % 3 - 1) * 0.65
        return 10.1, 0.92
    end)
    sheet(renderer, "bewegung", 3, 2, function(p, look, i)
        look.outfit = (i - 1) % 3 + 1
        p.yaw, p.speed, p.distance = math.pi * 0.5, 3.25, 0.82
        if i > 3 then p.state.sitting, p.speed = true, 0 end
        return 10, 0.9
    end)
    sheet(renderer, "schritte", 4, 2, function(p, look, i)
        local sprint = i > 4
        look.body, look.outfit = sprint and 2 or 1, sprint and 2 or 1
        p.yaw, p.speed = math.pi / 2, sprint and 5.8 or 3.25
        p.distance = ((i - 1) % 4) * (sprint and 0.36 or 0.25)
        return 10.1, 0.9
    end)
    sheet(renderer, "gesten", 3, 2, function(p, look, i)
        p.state.wave = 1.3
        p.yaw = (i % 3 - 1) * 0.41
        return 5.3, Motion.eyeHeight(look.body, false) - 0.19
    end)
    sheet(renderer, "mimik", 3, 2, function(p, look, i)
        p.level = i > 3 and 0.15 or 0
        local blink = 0.11 - i * 1.73
        return 2.0, Motion.eyeHeight(look.body, false) - 0.055, i <= 3 and blink or (1 - 1.73 * i)
    end)
end
