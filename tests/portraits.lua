local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Reproduce the same name sequence as the identity test, in batches of 100.
return function(renderer)
    window.limit(0)
    window.resize(1600, 1300)
    local index = {"Name\tBild\tZeile\tSpalte\tCode\t" .. table.concat(Look.fields, "\t")}
    for start = 1, 1000, 100 do
        local name = ("Spieler-%04d-%04d"):format(start, start + 99)
        Studio.sheet(renderer, name, 10, 10, function(p, i)
            local number = start + i - 1
            local player = Game.spawn((number - 1) % Game.capacity + 1, "Spieler" .. number)
            p.state.look, p.yaw = player.state.look, (i % 5 - 2) * 0.15
            local look = Look.decode(p.state.look)
            local row = {player.name, name .. ".png", math.ceil(i / 10), (i - 1) % 10 + 1, p.state.look}
            for _, field in ipairs(Look.fields) do row[#row + 1] = look[field] end
            index[#index + 1] = table.concat(row, "\t")
            return Studio.portrait(p, look, 10)
        end)
        collectgarbage("collect")
        print(name)
        io.flush()
    end
    local file = assert(io.open("build/Auswahl.tsv", "wb"))
    assert(file:write(table.concat(index, "\n"), "\n"))
    assert(file:close())
end
