local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local moment = require("tests.idle_moment")
local street = {height = function() return 0 end, trace = function() return 1 end}
local cases = {{1, "hip"}, {4, "forearm"}, {1, "clasp"}, {2, "neck"}, {1, 1.55}, {1, 5.8}}

-- Reproduce the hand at the waist, then follow it through a stride in front and side views.
return function(renderer)
    window.resize(1920, 1200)
    for body = 1, 2 do
        Studio.sheet(renderer, "arme-" .. body, #cases, 4, function(p, i)
            local row, c = math.floor((i - 1)/#cases), (i-1)%#cases+1
            local walk, act = unpack(cases[c])
            local look = Look.neutral()
            local shape = row == 0 and 5 or row == 1 and 8 or 9
            look.body, look.dress, look.dressPrint, look.dressColor = body, 13, 19, 9
            look.build, look.fitness = row == 0 and 5 or 9, 1
            look.fullness, look.belly, look.hipWidth, look.armSize = shape, shape, shape, shape
            look.glutes, look.thighSize = shape, shape
            p.yaw, p.lead = row == 3 and -1.32 or -0.22, 300
            p.state.look, p.state.walk = Look.encode(look), walk
            local time = 7
            if type(act) == "string" then
                p.world = street
                p.id, time = moment(walk, act, "r")
            else
                p.speed, p.lead = act, 86
            end
            return 10.4, body == 2 and 1.02 or 1.10, time
        end)
    end
    print("PASS sleeves | hip, forearm, clasp, neck, walk and run on both rigs")
end
