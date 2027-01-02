-- The figures of an account outlast a restart together with the choice of the main one, and a server without them still
-- works with the same tables.
local Game = require("games.linden")
local Profiles = require("engine.profiles")
local Scene = require("tests.cast.scene")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.cast.schema")

-- All steps before the one of the figures.
local function older()
    for i, sql in ipairs(Schema) do
        if sql == own then return {unpack(Schema, 1, i - 1)} end
    end
end

return function(connect)
    local database = connect()
    database:migrate(older())
    database:migrate(Schema)
    database:migrate(older())
    database:migrate(Schema)

    local store = Profiles.temporary(Game.capacity)
    local s = Scene.new(store, database)
    assert(#database:read("SELECT key FROM characters") == 0, "One figure needs no list")
    local second = s:create("Mila O'Sand", 41)
    second.economy.cash = 55
    local third = s:create("Ove Brandt", 63)
    assert(s:figure("main 3") == "main" and s:figures() == "Test West Mila O'Sand [Ove Brandt*]")
    assert(s:figure("new") == nil)
    local number, first = second.number, s.sim.service.cast:lead("Ben")
    assert(first == "Ben" and database:flush(5) and database:waiting() == 0)

    -- The server stops without a word, during the registration of a fourth figure.
    database = connect()
    database:migrate(Schema)
    s = Scene.new(store, database)
    assert(s:player(1).name == third.name and s:figures() == "Test West Mila O'Sand [Ove Brandt*]")
    assert(s:figure("play 2") == nil and s:player(1).name == second.name and s:player(1).number == number)
    assert(s:player(1).economy.cash == 55 and s.sim.service.cast:owner(second.name) == "Test")
    assert(s:figure("main 1") == "main" and database:flush(5) and database:waiting() == 0)
    local rows = connect():read("SELECT number, name, main FROM characters WHERE account = 'Test' ORDER BY number")
    assert(#rows == 3 and rows[1][2] == "Test West" and rows[1][3] == "t" and rows[2][3] == "f" and rows[3][3] == "f")
end
