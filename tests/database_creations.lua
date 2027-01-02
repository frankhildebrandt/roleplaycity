-- The articles of the project leadership in a real database: the step itself, restarts and a crash before the first write.
-- `connect` opens another connection to the same empty schema for every run of the server.
local Creations = require("games.linden.creations.service")
local Fields = require("games.linden.creations.fields")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.creations.schema")
local reset = require("tests.creations.reset")
local restart = require("tests.creations.restart")

-- The server before this step keeps running on a newer database.
local function previous(connect)
    local database, older = connect(), {}
    for _, sql in ipairs(Schema) do if sql ~= own then older[#older + 1] = sql else break end end
    database:migrate(older)
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Jule:0')")
    database:migrate(Schema)
    database:migrate(older)
    assert(database:read("SELECT count(*) FROM phones")[1][1] == "1" and #database:read("SELECT id FROM created_goods") == 0)
    database:read("DELETE FROM phones")
end

-- Nothing of an article is left behind if the server dies before the database has it. So no piece may leave before that,
-- and its number is free for the next one.
local function crash(connect)
    reset()
    local database = connect()
    local player = {id = 1, name = "Mira", account = "Mira"}
    local creations = Creations.new({players = {[1] = player}}, function() end, database)
    local fields = Fields.write({name = "Becher", text = "", grams = 1, w = 1, h = 1, stack = false, sign = "can", color = "red",
                                 state = "open", note = ""})
    local index = #creations.register.list > 0 and creations.register.list[#creations.register.list].index + 1 or 2048
    assert(creations:receive(player, "new " .. fields) == "created" and creations.register.list[#creations.register.list].index == index)
    local id = require("games.linden.creations.numbers").id(index)
    assert(creations:refuse(id) == "unsaved")
    reset()
    local second = connect()
    local again = Creations.new({players = {}}, function() end, second)
    assert(not again.register.byIndex[index] and again:refuse(id) == "invalid")
    -- The first server was only slow. After its write the piece may leave.
    assert(database:flush(5) and not creations:refuse(id))
    reset()
    assert(Creations.new({players = {}}, function() end, connect()).register.byIndex[index].name == "Becher")
    reset()
end

return function(connect)
    previous(connect)
    restart(connect, function(_, first)
        local reader = connect()
        reader:read("CREATE TABLE lost AS SELECT * FROM created_goods WHERE id >= " .. first)
        reader:read("DELETE FROM created_goods WHERE id >= " .. first)
        return function()
            connect():read("INSERT INTO created_goods SELECT * FROM lost; DROP TABLE lost")
        end
    end)
    crash(connect)
    -- Values that would hide other things in a bag or that no client could be told are refused.
    local reader = connect()
    for _, change in ipairs({"id = 2047", "w = 0", "w = 9", "h = 0", "h = 7", "grams = 0", "grams = 30001", "name = ''",
        "name = repeat('ä', 25)", "text = repeat('ä', 81)", "note = repeat('ä', 201)", "sign = repeat('x', 25)"}) do
        assert(not pcall(reader.read, reader, "UPDATE created_goods SET " .. change .. " WHERE id = 2048"), change)
    end
    reader:read("UPDATE created_goods SET w = 8, h = 6, grams = 30000, name = repeat('ä', 24), text = repeat('ä', 80) WHERE id = 2048")
end
