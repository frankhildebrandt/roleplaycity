local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Reproduce the same name sequence as the identity test, in batches of 100.
return function(renderer)
    window.limit(0)
    window.resize(1600, 1300)
    for start = 1, 1000, 100 do
        local name = ("Spieler-%04d-%04d"):format(start, start + 99)
        Studio.sheet(renderer, name, 10, 10, function(p, i)
            local number = start + i - 1
            local player = Game.spawn((number - 1) % Game.capacity + 1, "Spieler" .. number)
            p.state.look, p.yaw = player.state.look, (i % 5 - 2) * 0.15
            return Studio.portrait(p, Look.decode(p.state.look), 10)
        end)
        collectgarbage("collect")
        print(name)
        io.flush()
    end
end
