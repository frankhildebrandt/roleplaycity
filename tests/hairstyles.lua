local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")

-- Check the rigid roots, deformable ends and tinted edge pass for every newly added style.
return function(renderer)
    window.limit(0)
    window.resize(1190, 980)
    for body = 1, 2 do
        for section = 1, 3 do
            for view, angle in ipairs({0.36, -2.05}) do
                local name = ("Salon-%d-%d-%d"):format(body, section, view)
                Studio.sheet(renderer, name, 5, 4, function(p, i)
                    local look = Look.neutral()
                    look.body, look.hair = body, 11 + i + 20 * (section - 1)
                    look.profile, look.age = (i - 1) % 3 + 1, i % 3 + 1
                    look.color, look.skin = i % 6 + 2, (i + 1) % 6 + 1
                    look.glasses = i % 4 == 0 and 4 or 1
                    look.shape = (i - 1) % 9 + 1
                    local _, parts = Wardrobe.fit(look)
                    local top, edge = parts[#parts-1], parts[#parts]
                    assert(top.kind == 2 and edge.kind == 8 and edge.transparent)
                    assert(top.mesh == edge.mesh and top.texture == edge.texture)
                    p.state.look, p.yaw = Look.encode(look), angle
                    local distance, target = Studio.portrait(p, look, 4)
                    return distance * (section == 1 and 1 or 1.21), target
                end)
                print(name)
                collectgarbage("collect")
            end
        end
    end
end
