-- Public telephones in a real database: the step itself, and that the log and a turned off line survive a restart.
-- `connect` opens another connection to the same empty schema for every run of the server.
local Booths = require("games.linden.payphone.booths")
local Fixture = require("tests.economy.fixture")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.payphone.schema")

-- The server before this step keeps running on a newer database, also with somebody who turned off the booths.
local function previous(connect)
    local database, older = connect(), {}
    for _, sql in ipairs(Schema) do if sql ~= own then older[#older + 1] = sql else break end end
    database:migrate(older)
    database:migrate(Schema)
    database:migrate(older)
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Jule:0')")
    database:read("INSERT INTO contacts (owner, number, name, blocked) VALUES (100001, 0, 'Telefonzelle', true)")
    assert(database:read("SELECT count(*) FROM payphone_calls")[1][1] == "0")
    database:read("DELETE FROM phones")
end

local function call(f, caller, number)
    caller.x, caller.z = Booths[1].x, Booths[1].z + 1.1
    f:send(caller, "booth dial " .. number)
end

return function(connect)
    previous(connect)
    local f = Fixture.new(nil, connect())
    local nora, emil = f:join(1, "Nora"), f:join(2, "Emil")
    call(f, nora, emil.number)
    f:send(emil, "pick " .. f.inbox[2].call.key)
    f:send(nora, "hang " .. f.inbox[1].call.key)
    f:send(emil, "booth allow 0")
    local first = f.sim.service.payphones.log.list[1]
    assert(f.sim.service.directory.database:flush(5))

    local store = f.store
    f = Fixture.new(store, connect())
    nora, emil = f:join(1, "Nora"), f:join(2, "Emil")
    local entry = assert(f.sim.service.payphones.log.list[1])
    for _, key in ipairs({"place", "name", "account", "number", "dialled", "reached", "seconds"}) do
        assert(entry[key] == first[key], key)
    end
    assert(entry.name == nora.characterName and f.inbox[2].boothless and not next(f.inbox[2].contacts))
    assert(f.inbox[2].calls[1].number == "0" and #f.inbox[1].calls == 0)
    call(f, nora, emil.number)
    assert(not nora.call and f.inbox[1].payphone)
    f:send(emil, "booth allow 1")
    call(f, nora, emil.number)
    assert(nora.call)
end
