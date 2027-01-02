local Journal = require("engine.journal")
local Stays = require("engine.stays")
-- Reports for the team leave the server one by one. A gateway or Discord that is away costs reports and never time.
local pipe = {sent = {}, answer = "ok"}
function pipe:begin(text)
    if self.away then return false end
    self.sent[#self.sent + 1] = text
    return true
end
function pipe:poll() return self.answer end
function pipe:reset() end

local function texts()
    local all = table.concat(pipe.sent, "\n")
    pipe.sent = {}
    return all
end

-- JSON keeps every byte of a name in its place and leaves out what is empty.
assert(Journal.encode("a\"b\\c\n\1ä") == '"a\\"b\\\\c\\n\\u0001ä"')
assert(Journal.encode({{count = 2}, {count = 0.5}}) == '[{"count":2},{"count":0.500}]')
assert(Journal.encode({near = {}, down = true}) == '{"down":true}')
assert(not pcall(Journal.encode, 0 / 0) and not pcall(Journal.encode, math.huge))

-- Without a gateway nothing waits.
local silent = Journal.new()
silent:post({kind = "login"})
silent:update(0)
silent:flush(1)
assert(#silent.queue == 0)

local journal = Journal.new(pipe)
journal:post({kind = "login", at = 1})
journal:post({kind = "login", at = 2})
journal:update(0)
journal:update(0)
journal:update(0)
assert(#pipe.sent == 2 and pipe.sent[1]:find('"at":1', 1, true) and pipe.sent[2]:find('"at":2', 1, true))
texts()

-- An outage keeps the order, waits between two attempts and never fills the memory.
pipe.answer = "offline"
journal:post({kind = "collapse", at = 3})
journal:update(1)
assert(#pipe.sent == 1 and #journal.queue == 1)
journal:update(2)
assert(#pipe.sent == 1, "A server that is away gets a rest")
local started = clock.now()
for i = 1, Journal.most + 40 do journal:post({kind = "logout", at = 1000 + i}) end
for i = 1, 20000 do journal:update(2 + i / 10000) end
assert(clock.now() - started < 1 and #journal.queue == Journal.most)
assert(journal.missing.collapse == 1 and journal.missing.logout == 40)
texts()

-- Afterwards the team reads what is missing before the reports that remain.
pipe.answer = "ok"
for i = 1, Journal.most + 10 do journal:update(100 + i) end
local first, second, third = pipe.sent[1], pipe.sent[2], pipe.sent[3]
assert((first .. second):find('"of":"collapse"', 1, true) and (first .. second):find('"count":40', 1, true))
assert(third:find('"at":1041', 1, true) and #pipe.sent == Journal.most + 2 and not next(journal.missing))
texts()

-- No answer at all is an outage as well. A report nobody can read is counted and not repeated.
pipe.answer = ""
journal:post({kind = "death"})
journal:update(1000)
journal:update(1000 + Journal.patience - 1)
assert(journal.sending)
journal:update(1000 + Journal.patience)
assert(not journal.sending and #journal.queue == 1)
pipe.answer = "invalid"
journal:update(2000)
assert(#journal.queue == 0 and journal.missing.death == 1)
journal.missing = {}
texts()

-- Logins and every way to leave. The gateway completes "gone", because only it knows why it ended a connection.
pipe.answer = "ok"
local stays, tick = Stays.new(journal), 3000
local function leave(reason)
    local player = {id = 7, name = "u-7", characterName = "Mika Vogt"}
    stays:arrive(player)
    stays:depart(player, reason)
    stays:depart(player, "fault")
    for _ = 1, 4 do
        tick = tick + 1
        journal:update(tick)
    end
    assert(#pipe.sent == 2, "A logout counts once")
    local session = pipe.sent[1]:match('"session":"([^"]+)"')
    assert(session and pipe.sent[2]:find(session, 1, true) and pipe.sent[2]:find('"figure":"Mika Vogt"', 1, true))
    return texts():match('"reason":"(%a+)"')
end
for reason, expected in pairs({[0] = "timeout", "quit", "unheard", "broken", gone = "gone", fault = "fault", restart = "restart"}) do
    assert(leave(reason) == expected, expected)
end
stays:depart(nil, "gone")
assert(#journal.queue == 0)

-- A real connection carries the code of the client, and a lost one carries none.
local host = net.listen("127.0.0.1", 0, 4)
local function ending(close)
    local client = net.connect("127.0.0.1", host:port())
    local limit, seen, ready = clock.now() + 4, nil, nil
    while clock.now() < limit do
        local event, id, code = host:poll(1)
        if event == "connect" then seen = id end
        if event == "disconnect" then return code end
        if client:poll(0) == "connect" then ready = true end
        if ready and seen then
            close(client)
            ready = nil
        end
    end
    error("No end of the connection")
end
if dedicated then
    for code = 1, 3 do
        assert(ending(function(client)
            client:disconnect(1, code)
            client:flush()
        end) == code)
    end
end
