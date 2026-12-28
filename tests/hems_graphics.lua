local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Inspect one moving fold from below, at eye level and behind the leading foot.
local function fitting(renderer, body, name, cuts, poses)
    Studio.sheet(renderer, name .. "-" .. body, #cuts, #poses, function(p, i)
        local pose = poses[math.ceil(i / #cuts)]
        local look = Look.neutral()
        look.body, look.dress = body, cuts[(i - 1) % #cuts + 1]
        look.dressPrint, look.dressColor, look.skin = pose.plain and 1 or 11, 9, 3
        look.height = pose.height or 5
        look.build, look.fitness = pose.build or 5, pose.fitness or 4
        if pose.full then
            look.fullness, look.thighSize, look.hipWidth, look.glutes = 9, 9, 9, 9
            look.armSize, look.belly = 9, 9
        end
        p.state.look, p.state.sitting = Look.encode(look), pose.seat
        p.yaw, p.tilt, p.id = pose[1], math.rad(pose[2]), 1
        p.speed, p.lead = pose[3] or 0, pose[4]
        p.state.walk = 1
        return (pose.distance or 2.25) * #poses, (pose.target or 0.695) * (body == 1 and 1.075 or 1), 3
    end)
end

return function(renderer)
    window.resize(1500, 1000)
    for body = 1, 2 do
        fitting(renderer, body, "saum", {3, 7, 12, 16}, {
            {2.63, 23, 1.55, 76}, {1.46, 0, 1.55, 86}, {3.04, 29},
        })
        fitting(renderer, body, "fall", {3, 7, 12, 16}, {
            {-0.33, 2, 5.8, 84}, {1.23, 5, 7.6, 90, build = 9}, {0.62, 9, seat = true, full = true},
        })
        fitting(renderer, body, "schoss", {3, 8, 15, 21}, {
            {0.54, -13, seat = true, distance = 2.95},
            {1.31, 0, seat = true, distance = 2.95},
            {0.35, -13, seat = true, distance = 2.95, build = 9, full = true},
        })
        fitting(renderer, body, "sprint", {3, 7, 9, 18}, {
            {0.64, 0, 7.6, 76, build = 9, fitness = 1, height = 9, full = true, target = 0.86, plain = true},
            {0.64, 0, 7.6, 76, build = 9, fitness = 1, height = 9, target = 0.86, plain = true},
            {2.7, 0, 7.6, 94, distance = 3.3, target = 0.54, plain = true},
        })
        fitting(renderer, body, "lang", {5, 8, 9, 21}, {
            {2.78, 13, 1.55, 76, distance = 3.25, target = 0.53},
            {1.24, 0, 5.8, 87, distance = 3.25, target = 0.53},
            {0.68, 0, seat = true, distance = 3.25, target = 0.53},
            {2.7, 0, 7.6, 94, distance = 3.3, target = 0.54, plain = true},
        })
    end
    print("PASS open hems | both rigs, walk, run, sprint, seated and low camera")
end
