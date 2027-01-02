local Protocol = require("engine.protocol")
local Recovery = require("games.linden.economy.recovery")
local Tickets = require("games.linden.tickets")
-- A call for help from the key to the gateway. The client only adds a picture and a text.
local f, p, _, server = require("tests.admin.fixture")()
local picture = "\255\216" .. ("\0\255abc \n"):rep(3500) .. "\255\217"
local lines, answer = {}, ""
local journal = net.journal
net.journal = function()
    return {
        begin = function(_, data)
            lines[#lines + 1] = data
            return true
        end,
        poll = function() return answer end,
        reset = function() end,
    }
end
local service, line, now = Tickets.new(), Tickets.sender(), clock.now()
server.tickets = service
server.sim.players[p.id] = p
local client = {id = p.id}
function client:action(data)
    assert(#data < 16384 and data:sub(1, 7) == "ticket ")
    server:receive(p.id, Protocol.events, data)
end
server.host = {send = function(_, id, channel, reliable, data)
    if id ~= p.id then return end
    assert(channel == Protocol.events and reliable and data:sub(1, 7) == "ticket ")
    line:receive(data:sub(8), now)
end}
local clockNow = clock.now
clock.now = function() return now end

local function step(seconds)
    now = now + (seconds or 0.1)
    line:update(client, now)
    service:update(server, now)
end

local function send(text)
    assert(line:send(client, text, picture, now))
    for _ = 1, 20 do
        step()
        if line.upload.status == "posting" or not line.upload.key then break end
    end
end

local function place(player, x, z)
    player.x, player.z = x, z
    f.sim.interest:update(player)
end

-- The circle ends at 25 m, the closest first. Somebody without a figure is nobody yet.
local near, edge, far = f:join(2, "Emil"), f:join(3, "Nora"), f:join(4, "Mika")
local draft = f:join(5, "Neu", true)
place(p, -108, 80)
place(near, -108, 77)
place(edge, -83.001, 80)
place(far, -82.99, 80)
place(draft, -108, 79)
local ground = f.sim.world.groundHeight
f.sim.world.groundHeight = function() return 2 end
line:open(client)
assert(line.answer == "open" and #p.ticket.near == 2)
assert(p.ticket.near[1].account == "Emil" and p.ticket.near[2].account == "Nora")
assert(p.ticket.near[1].distance == 3 and p.ticket.near[2].distance < 25)

-- The scene stays as it was when the key went down, whatever happens or arrives afterwards.
place(p, 0, 0)
place(near, 300, 300)
client:action('ticket near Nora 3')
client:action('ticket open 1 2 3')
send('Hilfe "x":1,"place":"Mond"')
assert(line.upload.status == "posting" and #lines == 1)
local event, rest = lines[1]:match("^([^\n]+)\n(.*)$")
assert(rest == picture and event:find('"x":-108', 1, true) and event:find('"z":80', 1, true))
assert(event:find('"account":"Emil"', 1, true) and event:find('"kind":"ticket"', 1, true))
assert(event:find('"text":"Hilfe \\"x\\":1,\\"place\\":\\"Mond\\""', 1, true), event)
answer = "sent"
step()
assert(line.upload.status == "sent" and not p.ticket and not next(service.uploads))

-- The next ticket has to wait, also after a new connection of the same account.
line:open(client)
assert(line.answer == "wait" and line.wait - now > 110 and not p.ticket)
step(121)
line:open(client)
assert(line.answer == "open")

-- While Discord is away the ticket stays open and can go out again later.
answer = "offline"
send("")
assert(line.upload.status == "offline" and p.ticket and p.ticket.text == "")
assert(line:send(client, "", picture, now) and line.upload.status == "busy" and not next(service.uploads))
step(6)
answer = ""
send("")
assert(line.upload.status == "posting" and next(service.uploads))
answer = "sent"
step()
assert(line.upload.status == "sent" and not p.ticket)
step(121)

-- A ticket that was sent never grows too old. Once the gateway keeps it, it is done for the player.
line:open(client)
answer = "offline"
send("Warten")
step(3600)
answer = "kept"
send("Warten")
assert(line.upload.status == "kept" or not step() and line.upload.status == "kept")
assert(not p.ticket)
step(121)

-- Nothing goes out without an open ticket, after it was dropped or when it is too old.
local count = #lines
client:action("ticket 1 start 24503")
assert(not next(service.uploads))
line:open(client)
client:action("ticket 2 start 24503")
assert(not next(service.uploads), "Only a text completes a ticket")
line:drop(client)
assert(not p.ticket)
line:open(client)
step(601)
client:action("ticket text Hallo")
assert(line.answer == "expired" and not p.ticket and #lines == count)
for _, junk in ipairs({"", "text", "text ", "x", "9 start", "9 start 99999999", "9 0 abc", "open\0", ("a"):rep(9000)}) do
    client:action("ticket " .. junk)
    assert(not next(service.uploads))
end

-- A text the fonts cannot show is left out. A limited number of uploads runs at the same time.
line:open(client)
client:action("ticket text a\nb")
assert(p.ticket.text == "")
for i = 1, service.most do service.uploads[i] = {job = true, update = function() end} end
assert(line:send(client, "", picture, now) and line.upload.status == "busy")
for i = 1, service.most do service.uploads[i] = nil end

-- It works for somebody who lies unconscious.
Recovery.asleep(f.sim.service, p, "hunger")
step(1)
line:open(client)
assert(line.answer == "open")
answer = ""
send("")
assert(line.upload.status == "posting" and #lines == count + 1)

-- Whoever leaves takes the upload along.
f.sim.players[p.id] = nil
step()
assert(not next(service.uploads))
f.sim.world.groundHeight, clock.now, net.journal = ground, clockNow, journal
