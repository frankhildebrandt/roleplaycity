-- A weapon in a bag on the ground keeps its number through the eighth step of the database, restarts and the end of the
-- figure that laid it down. `connect`
-- opens another connection to the same empty schema for every run of the server.
local Firearms = require("games.linden.police.firearms")
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local Schema = require("games.linden.social.schema")

-- What the server before the eighth step reads and writes.
local function previous(database, serial, state)
    database:write([[INSERT INTO firearms (serial, good, owner, state, at) VALUES ($1, $2, $3, $4, to_timestamp($5))
        ON CONFLICT (serial) DO UPDATE SET owner = excluded.owner, state = excluded.state]], serial, "pistol", 100001, state, 1000)
    assert(database:flush(5))
end

local function migrate(database)
    database:migrate({unpack(Schema, 1, 7)})
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Jule:0')")
    previous(database, "TV-00001", Firearms.held)
    previous(database, "TV-00002", Firearms.gone)
    database:migrate(Schema)
    local arms = Firearms.new(database)
    assert(arms.bySerial["TV-00001"].state == Firearms.held and arms.bySerial["TV-00002"].state == Firearms.gone)
    assert(arms.bySerial["TV-00001"].bag == "" and arms.bySerial["TV-00002"].bag == "")
    previous(database, "TV-00003", Firearms.held)
    assert(Firearms.new(database).bySerial["TV-00003"].bag == "", "An older server still works with the new column")
    database:read("DELETE FROM phones WHERE number = 100001")
    assert(#Firearms.new(database).list == 0)
end

local function run(connect, store)
    local database = connect()
    local s = Scene.new(store, database)
    s:put(s.ben, Scene.field.x + 3, Scene.field.z)
    s:put(s.ida, s.ben.x, s.ben.z)
    return s, database, s.police.firearms
end

local function stop(s, database)
    s:close()
    assert(database:flush(5) and database:waiting() == 0)
end

return function(connect)
    migrate(connect())
    local s, database, arms = run(connect)
    local store = s.f.store
    s:change(s.ben, function(e) Kit.wear(e, "left", Kit.fill("sports", {pistol = 1})) end)
    local key = Kit.worn(s.ben.economy, "left").key
    s.f:action(s.ben, "lay " .. Kit.at(s.ben.economy.worn, "sports"), "laid")
    local serial = arms.list[1].serial
    stop(s, database)
    assert(connect():read("SELECT state FROM firearms")[1][1] == tostring(Firearms.gone), "An older server knows no fifth state")

    -- The bag still lies there, and somebody else picks it up.
    s, database, arms = run(connect, store)
    assert(#arms.list == 1 and arms.list[1].state == Firearms.laid and arms.list[1].bag == key)
    assert(arms.list[1].owner == s.ben.number and #arms:of(s.ben.number) == 0)
    s.f:send(s.ida, "econ lift " .. key)
    assert(#arms.list == 1 and arms:of(s.ida.number)[1].serial == serial)
    stop(s, database)

    s, database, arms = run(connect, store)
    assert(#arms.list == 1 and arms:of(s.ida.number)[1].serial == serial and arms.list[1].bag == "")

    -- Ida lays it down again and starts over with another number.
    s.f:action(s.ida, "lay " .. Kit.at(s.ida.economy.worn, "sports"), "laid")
    local retired = s.ida.number
    s.sim.service:leave(s.ida)
    s.ida.resetUsed = true
    s.sim.service:join(s.ida)
    assert(s.ida.number ~= retired and #arms.list == 1 and not arms.list[1].owner)
    stop(s, database)
    connect():read("INSERT INTO firearms (serial, good, state, at, bag) VALUES ('TV-00000', 'pistol', 2, now(), 'gone')")

    s, database, arms = run(connect, store)
    local entry, stray = arms.bySerial[serial], arms.bySerial["TV-00000"]
    assert(entry and not entry.owner and entry.state == Firearms.laid and entry.bag == key)
    arms:set(stray, Firearms.gone)
    s.f:send(s.ben, "econ lift " .. key)
    assert(arms:of(s.ben.number)[1] == entry)
    stop(s, database)

    s, database, arms = run(connect, store)
    assert(arms:of(s.ben.number)[1].serial == serial and arms.bySerial["TV-00000"].bag == "")
    stop(s, database)
end
