local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local waists = {{30}, {33}, {54}, {56}, {58}, {59}, {7, shorts = 9}, {58, coat = 114}}

-- Keep the camera at the waistband as the hips turn or drop onto the seat.
return function(renderer)
    for body = 1, 2 do
        Studio.sheet(renderer, "kaizeug-belts-" .. body, 3, 2, function(p, i)
            local look, view = Look.neutral(), (i-1)%3+1
            look.body, look.outfit, look.top = body, 8, 5
            look.trousers, look.bottom, look.bottomColor = 8, 14, 4
            look.belt, look.beltColor, look.buckleColor = i <= 3 and 31 or 32, i <= 3 and 48 or 39, 62
            local height = body == 1 and 1 or 0.909
            p.id, p.yaw = 1, i < 4 and 0.03 or 0.42
            if view == 2 then
                look.bottom, look.trousers, look.build, look.fitness = 1, 3, 8, 7
                p.yaw, p.speed, p.lead = i < 4 and -0.85 or 0.9, 1.55, i < 4 and 30 or 60
            elseif view == 3 then
                p.state.sitting, p.tilt, p.yaw = true, math.rad(-34), 0.29
                height = height-Stature.seatDrop(body, 1)-0.04
            end
            p.state.look = Look.encode(look)
            return 1.65, height, 0
        end)

        Studio.sheet(renderer, "kaizeug-waists-" .. body, 4, 4, function(p, i)
            local look, waist = Look.neutral(), waists[math.ceil(i/2)]
            local pleats = i%2 == 1
            look.body, look.outfit, look.top, look.topColor = body, 8, 66, 27
            look.trousers, look.bottom, look.bottomColor = 8, waist[1], 3
            look.coat, look.shorts = waist.coat or 1, waist.shorts or 1
            look.belt, look.beltColor, look.buckleColor = pleats and 31 or 32, pleats and 48 or 39, 62
            p.id, p.yaw, p.state.look = 1, pleats and 0.1 or 0.6, Look.encode(look)
            return 2.48, body == 1 and 1.024 or 0.934, 0
        end)
    end
end
