local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")

local samples = {
    "1113121165566212", "1231262346855331", "1351413154654243",
    "2152651244565114", "2224843557473311", "2351322243656212",
}

local function sheet(renderer, name, columns, rows, setup)
    local w, h = window.size()
    window.begin()
    overlay.clear(0x243b42)
    overlay.glow(w / 2, h / 2, w * 0.9, h, 0x86a8a0)
    for i = 1, rows * columns do
        local x = ((i - 1) % columns + 0.5) * w / columns
        local y = (math.floor((i - 1) / columns) + 0.5) * h / rows
        local look = Look.decode(samples[(i - 1) % #samples + 1])
        local p = {id = i, speed = 0, yaw = 0.16, x = 0, z = 0, state = {wave = 0}}
        local distance, target, time = setup(p, look, i)
        time = time or (1 - 1.73 * i)
        p.state.look = Look.encode(look)
        local avatar = Avatar.new()
        avatar:studioShadow(renderer, p, time, target, distance > 4 and 2.6 or 0.95)
        overlay.clip(math.floor(x - w / columns / 2 + 0.5), math.floor(y - h / rows / 2 + 0.5),
                     math.ceil(w / columns), math.ceil(h / rows))
        renderer:studio(distance, target, 26, x, y, true)
        avatar:draw(renderer, p, time)
        renderer:finish()
        overlay.unclip()
    end
    assert(window.screenshot("build/" .. name .. ".png"))
    window.finish()
end

return function(renderer)
    sheet(renderer, "frisuren", 3, 3, function(p, look, i)
        look.hair, look.color = i, 3
        look.age, look.beard, look.glasses = 1, 1, 1
        look.body, look.profile, look.skin = i < 5 and 1 or 2, 1, 2
        p.yaw = (i % 3 - 1) * 0.65
        return 2.98, Motion.eyeHeight(look.body, false) - 0.045
    end)
    sheet(renderer, "profile", 3, 2, function(p, look, i)
        p.yaw = (i % 3 - 1) * 0.4
        return 2.0, Motion.eyeHeight(look.body, false) - 0.055
    end)
    sheet(renderer, "konturen", 3, 2, function(p, look, i)
        look.shape, look.cheeks, look.lips = i % 2 == 0 and 1 or 9, 9, i <= 3 and 9 or 1
        look.nose, look.chin, look.age = look.shape, look.shape, 3
        p.yaw = (i % 3 - 1) * 0.55
        return 2.1, Motion.eyeHeight(look.body, false) - 0.055
    end)
    sheet(renderer, "outfits", 6, 1, function(p, look, i)
        look.outfit = (i - 1) % 3 + 1
        p.yaw = (i % 3 - 1) * 0.65
        return 5.2, 0.92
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
