-- The log and the scenes outlast a restart, and a server without them still works with the same tables.
local Profiles = require("engine.profiles")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Scene = require("tests.gamemaster.scene")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.gamemaster.schema")

-- All steps before the one of the game masters.
local function older()
    for i, sql in ipairs(Schema) do
        if sql == own then return {unpack(Schema, 1, i - 1)} end
    end
end

return function(connect)
    local database = connect()
    database:migrate(older())
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Jule:0')")
    database:migrate(Schema)
    database:migrate(older())
    assert(database:read("SELECT count(*) FROM phones")[1][1] == "1")

    local store = Profiles.temporary(Game.capacity)
    local s = Scene.new(store, database)
    s:direct("scene Sturmnacht", "created")
    s:direct("keep 1 weather storm 60 30", "kept")
    s:direct("keep 1 notice near 50 5 Küster's Uhr\tSie \\ steht; DROP TABLE gamemaster_log; --", "kept")
    s:direct("scene Leer", "created")
    s:direct("scene Weg", "created")
    s:direct("remove 3", "removed")
    s:direct("run role 30 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers", "started")
    local number, own = s:player(1).number, store:read("Test")
    s:direct("play 1 2", "started")
    assert(database:flush(5) and database:waiting() == 0)
    local before = #s.tools.journal.list

    -- The server stops in the middle of the role without a word.
    database = connect()
    database:migrate(Schema)
    s = Scene.new(store, database)
    assert(not s:player(1).guest and store:read("Test") == own)
    assert(#s.tools.scenes.list == 2 and s.tools.scenes.list[1].steps[2]:find("DROP TABLE", 1, true))
    assert(#s.tools.scenes.list[2].steps == 0 and #s.tools.announcements.list == 0)
    local log = s.tools.journal.list
    assert(#log == before and log[#log].name == "Test West" and log[#log].deed:find("DROP TABLE", 1, true))
    assert(math.abs(log[#log].at - clock.unix()) < 60)
    s:direct("scene Danach", "created")
    assert(s.tools.scenes.list[3].id == 3)
    s:direct("run role 30 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers", "started")
    assert(s:player(1).number == number, "The same role keeps its number")
    assert(database:flush(5) and database:waiting() == 0)
    local rows = connect():read("SELECT account, name FROM gamemaster_log WHERE deed LIKE 'Gastrolle%' ORDER BY id")
    assert(#rows == 2 and rows[1][1] == "Test" and rows[1][2] == "Test West")
end
