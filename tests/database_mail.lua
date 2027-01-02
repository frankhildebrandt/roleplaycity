-- Mailboxes in PostgreSQL. `connect` opens another connection to the same empty schema, as every server run does.
local Mail = require("games.linden.social.mail")
local Schema = require("games.linden.social.schema")
local run = require("tests.phone_server")
local text = "Hallo Mira,\n\n'); DROP TABLE mails; -- \\ $1 %s\nGrüße"

-- The server before this step keeps working with the new tables, and so does its deletion of a phone.
local function migrate(connect)
    local database, steps = connect(), {}
    for i, step in ipairs(Schema) do
        if step == require("games.linden.social.mail.schema") then break end
        steps[i] = step
    end
    database:migrate(steps)
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Ada:0'), (100002, 'Bea:0')")
    database:migrate(Schema)
    database:migrate(steps)
    database:read([[INSERT INTO mail_accounts VALUES ('ada', 100001), ('bea', 100002);
        INSERT INTO mail_blocks VALUES (100001, 'bea'), (100002, 'ada');
        INSERT INTO mails VALUES (100001, 1, 'bea', true, false, 'Hi', 'x', now()), (100002, 1, 'ada', false, true, 'Hi', 'x', now())]])
    database:write("DELETE FROM phones WHERE number = $1", 100001)
    assert(database:flush(5))
    local rows = database:read("SELECT owner, address FROM mails")
    assert(#rows == 1 and rows[1][1] == "100002" and rows[1][2] == "ada")
    assert(database:read("SELECT count(*) FROM mail_blocks")[1][1] == "1")
    assert(database:read("SELECT number IS NULL FROM mail_accounts WHERE address = 'ada'")[1][1] == "t")
    database:read("DELETE FROM phones; DELETE FROM mail_accounts")
    database.link:reset()
end

return function(connect)
    migrate(connect)
    local s = run(connect)
    local frank, mira = s.join("Frank"), s.join("Mira")

    -- The budget and the pause between mails are tested elsewhere.
    local function ask(client, data)
        local service = s.server.sim.service
        s.server.sim.players[client.id].credits, service.mail.sent = 6, {}
        client:action("app mail " .. data)
    end
    local function list(client, folder)
        client.inbox.mail.answers = {}
        ask(client, "list " .. folder)
        s.await(function() return client.inbox.mail.answers["list " .. folder] end, folder)
        return client.inbox.mail.answers["list " .. folder]
    end
    local function open(client, id)
        ask(client, "open " .. id)
        s.await(function() return client.inbox.mail.answers["open " .. id] end, "mail")
        return client.inbox.mail.answers["open " .. id]
    end
    local function send(client, to, subject)
        local draft = {}
        client.inbox.mail.pending = draft
        ask(client, ("send %s\t%s\n%s"):format(to, subject, text))
        return draft
    end

    frank:action("app mail claim kutter")
    mira:action("app mail claim moewe")
    s.await(function() return frank.inbox.mail.address and mira.inbox.mail.address end, "addresses")

    -- Mira loses the connection. The mail waits for her through a restart, and so does her address.
    s.cut("Mira")
    local draft = send(frank, "moewe", "Für Mira")
    s.await(function() return draft.sent end, "mail to somebody who is away")
    s.stop()
    for _ = 1, 2 do
        s = run(connect)
        mira = s.join("Mira")
        s.await(function() return mira.inbox.mail.address == "moewe" and mira.inbox.mail.unread == 1 end, "mailbox after the restart")
        s.stop()
    end
    s = run(connect)
    mira, frank = s.join("Mira"), s.join("Frank")
    local mail = open(mira, list(mira, "in")[1].id)
    assert(mail.body == text and mail.subject == "Für Mira" and mail.address == "kutter")
    assert(open(frank, list(frank, "out")[1].id).body == text)

    -- The database closes the connection while mails are on their way. None is lost and none is doubled.
    local admin, stderr = connect(), io.stderr
    io.stderr = {write = function() end}
    for i = 1, 3 do
        local backend = s.database:read("SELECT pg_backend_pid()")[1][1]
        send(frank, "moewe", "Nr. " .. i)
        admin:read("SELECT pg_terminate_backend(" .. backend .. ")")
        s.await(function() return mira.inbox.mail.unread == i end, "mail " .. i)
    end
    io.stderr = stderr
    ask(mira, "delete " .. list(mira, "in")[4].id)
    open(mira, list(mira, "in")[3].id)
    ask(mira, "block 1 kutter")
    ask(mira, "blocks")
    s.await(function() return mira.inbox.mail.answers.blocks end, "deletion and block")
    assert(mira.inbox.mail.answers.blocks[1] == "kutter" and #list(mira, "in") == 3)
    s.stop()

    local function count(from) return tonumber(admin:read("SELECT count(*) FROM " .. from)[1][1]) end
    assert(count("mails WHERE NOT outgoing") == 3 and count("mails WHERE outgoing") == 4 and count("mails WHERE unread") == 2)

    -- A crash between two statements leaves too many rows. The next start removes the oldest.
    local owner = admin:read("SELECT number FROM mail_accounts WHERE address = 'moewe'")[1][1]
    admin:read(("INSERT INTO mails SELECT %s, n, 'kutter', false, true, 'alt', 'x', now() FROM generate_series(-60, 0) n"):format(owner))
    s = run(connect)
    assert(count("mails WHERE owner = " .. owner) == Mail.most)
    mira, frank = s.join("Mira"), s.join("Frank")
    local inbox = list(mira, "in")
    assert(inbox[1].subject == "Nr. 3" and inbox[1].unread and inbox[2].unread and not inbox[3].unread, "What has been read stays read")
    draft = send(frank, "moewe", "Blockiert")
    s.await(function() return draft.sent end, "mail to somebody who blocked its author")
    assert(count("mails WHERE subject = 'Blockiert'") == 1 and count("mails WHERE subject = 'Blockiert' AND outgoing") == 1)

    -- A new figure has nothing of the old mailbox, and nobody can take over the address.
    s.cut("Mira")
    local service = s.server.sim.service
    service:join({id = 9, name = "Mira", resetUsed = true, state = {}, x = 0, z = 0, managed = false})
    s.stop()
    assert(count("mails WHERE owner = " .. owner) == 0 and count("mail_blocks") == 0 and count("mails WHERE address = 'moewe'") == 5)
    s = run(connect)
    mira = s.join("Gast")
    mira:action("app mail claim moewe")
    s.await(function() return mira.inbox.alert and mira.inbox.alert.failed end, "address is taken")
    assert(mira.inbox.mail.address == false)
    s.stop()
    admin.link:reset()
end
