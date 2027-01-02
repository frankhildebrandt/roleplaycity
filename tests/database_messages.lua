-- Conversations in PostgreSQL. `connect` opens another connection to the same empty schema, as every server run does.
local Messages = require("games.linden.social.messages")
local Schema = require("games.linden.social.schema")
local Sync = require("games.linden.social.messages.inbox")
local run = require("tests.phone_server")

local function open(s, client, number)
    local contact = client.inbox.contacts[number]
    Sync.sync({send = function(_, data) client:action("app " .. data) end}, contact)
    s.await(function() return not contact.partial end, "history")
    return contact.history
end

local function texts(history)
    local list = {}
    for _, entry in ipairs(history) do list[#list + 1] = (entry.me and ">" or "<") .. (entry.text or "?") end
    return table.concat(list, "|")
end

-- The server before this step keeps working with the new table, and so does its deletion of a phone.
local function migrate(connect)
    local database = connect()
    local steps = {}
    for i, step in ipairs(Schema) do
        if step == require("games.linden.social.messages.schema") then break end
        steps[i] = step
    end
    database:migrate(steps)
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Ada:0'), (100002, 'Bea:0')")
    database:migrate(Schema)
    database:migrate(steps)
    database:read("INSERT INTO messages VALUES (100001, 1, 100002, true, false, 'text Hi', now()), (100002, 1, 100001, false, true, 'text Hi', now())")
    database:write("DELETE FROM phones WHERE number = $1", 100001)
    assert(database:flush(5))
    local rows = database:read("SELECT owner, peer FROM messages")
    assert(#rows == 1 and rows[1][1] == "100002" and rows[1][2] == "100001")
    database:read("DELETE FROM phones")
end

return function(connect)
    migrate(connect)
    local s = run(connect)
    local frank, mira = s.join("Frank"), s.join("Mira")
    local number, peer = frank.inbox.number, mira.inbox.number
    local function history(client, other)
        local contact = client.inbox.contacts[other]
        return contact and contact.history or {}
    end
    frank:action("app text " .. peer .. " Kommst du?")
    s.await(function() return #history(mira, number) == 1 and #history(frank, peer) == 1 end, "first message")
    mira:action("app text " .. number .. " Ja; DROP TABLE messages; -- 'ä'")
    s.await(function() return #history(frank, peer) == 2 end, "answer")
    open(s, mira, number)
    open(s, frank, peer)

    -- Mira loses the connection. The promise waits for her through a restart.
    s.cut("Mira")
    frank:action("app text " .. peer .. " Morgen um acht am Kai")
    frank:action("app pin " .. peer)
    s.await(function() return #history(frank, peer) == 4 end, "message to somebody who is away")
    s.stop()

    for _ = 1, 2 do
        s = run(connect)
        mira = s.join("Mira")
        assert(mira.inbox.number == peer)
        s.await(function() return mira.inbox.contacts[number] end, "conversation after the restart")
        assert(mira.inbox.contacts[number].unread == 2 and mira.inbox:unread() == 2)
        s.stop()
    end
    s = run(connect)
    mira, frank = s.join("Mira"), s.join("Frank")
    s.await(function() return frank.inbox.contacts[peer] and mira.inbox.contacts[number] end, "both conversations")
    assert(texts(open(s, mira, number)) == "<Kommst du?|>Ja; DROP TABLE messages; -- 'ä'|<Morgen um acht am Kai|<?")
    assert(texts(open(s, frank, peer)) == ">Kommst du?|<Ja; DROP TABLE messages; -- 'ä'|>Morgen um acht am Kai|>?")

    -- The database closes the connection while messages are on their way. None is lost and none is doubled.
    local admin = connect()
    local backend
    local function kill()
        admin:read("SELECT pg_terminate_backend(" .. backend .. ")")
    end
    local stderr = io.stderr
    io.stderr = {write = function() end}
    for i = 1, 5 do
        assert(s.database:flush(5))
        backend = s.database:read("SELECT pg_backend_pid()")[1][1]
        frank:action("app text " .. peer .. " Nr. " .. i)
        if i % 2 == 0 then kill() end
        s.await(function() return #history(mira, number) == 4 + i end, "message " .. i)
    end
    io.stderr = stderr
    assert(s.database:flush(5))
    assert(tonumber(admin:read("SELECT count(*) FROM messages WHERE body LIKE 'text Nr. %'")[1][1]) == 10, "The ids go on after a restart")
    mira:action("app read " .. number)
    mira:action("app wipe " .. number)
    s.await(function() return #history(mira, number) == 0 end, "deletion")
    for i = 1, Messages.most do assert(not s.server.sim.service.messages:send(s.server.sim.players[frank.id], peer, "text " .. i)) end
    s.await(function() return #history(frank, peer) == Messages.most and frank.inbox.contacts[peer].history[64].text == "64" end, "limit")
    s.stop()

    local function count(where) return tonumber(admin:read("SELECT count(*) FROM messages WHERE " .. where)[1][1]) end
    assert(count("owner = " .. number) == Messages.most and count("owner = " .. peer) == Messages.most)
    assert(count("body LIKE '%acht am Kai%'") == 0, "The own copy is gone and the other one made room")

    -- A crash between two statements leaves too many rows. The next start removes the oldest.
    admin:read(("INSERT INTO messages SELECT %s, n, %s, true, false, 'text alt', now() FROM generate_series(-3, 0) n"):format(number, peer))
    s = run(connect)
    assert(count("owner = " .. number) == Messages.most and count("body = 'text alt'") == 0)
    frank = s.join("Frank")
    s.await(function() return frank.inbox.contacts[peer] end, "conversation")
    assert(open(s, frank, peer)[1].text == "1")

    -- Somebody who is blocked keeps the own copy, and there is no other.
    mira = s.join("Mira")
    mira:action("app block " .. number .. " 1")
    s.await(function() return mira.inbox.contacts[number].blocked end, "block")
    frank:action("app text " .. peer .. " Stumm")
    s.await(function() return history(frank, peer)[Messages.most].text == "Stumm" end, "message to somebody who blocked its author")
    assert(count("body = 'text Stumm'") == 1 and count("body = 'text Stumm' AND owner = " .. number) == 1)

    -- A new figure has another number and nothing of the old conversations. The other side keeps its copy.
    s.cut("Frank")
    local service = s.server.sim.service
    local fresh = {id = 9, name = "Frank", resetUsed = true}
    local phone, retired = service.directory:claim(fresh)
    service.messages:purge(retired)
    assert(retired == number and not service.messages.books[phone.number] and not service.messages.books[number])
    s.stop()
    assert(count("owner = " .. number) == 0 and count("owner = " .. phone.number) == 0 and count("peer = " .. number) == Messages.most)
    admin.link:reset()
end
