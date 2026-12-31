local Game = require("games.linden")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local inbox = {}
local service = Game.service.new(sim, function(id, data) inbox[id]:receive(data) end)
sim.service = service
local function join(id, name)
    local player = sim:join(id, name)
    inbox[id] = Game.inbox.new()
    service:join(player)
    return player, inbox[id]
end
local function send(player, data, ticks)
    sim.tick = sim.tick + (ticks or 30)
    service:receive(player, data)
end
local later = 30 * 60
local a, one = join(1, "Jo")
local b, two = join(2, "Bo")
local c, three = join(3, "Mo")

-- Readers with the app open see a post at once, everybody else learns that there is one.
send(a, "board news")
assert(one.boards.news.ready and #one.boards.news.list == 0 and not two.boards.news.ready)
one.boards.news.pending = true
send(a, "write news   Fischbrötchen am Südhafen!  ")
local post = one.boards.news.list[1]
assert(post.text == "Fischbrötchen am Südhafen!" and post.mine and post.name == "Jo" and not post.number)
assert(not one.boards.news.pending and two.boards.news.fresh and #two.boards.news.list == 0)
send(b, "board news")
local seen = two.boards.news.list[1]
assert(seen.id == post.id and not seen.mine and not two.boards.news.fresh)
send(b, "like " .. post.id .. " 1")
send(b, "like " .. post.id .. " 1")
assert(seen.liked and seen.count == 1 and post.count == 1 and not post.liked)
send(b, "like " .. post.id .. " 0")
assert(not seen.liked and post.count == 0)

-- One post at a time, and only the author or the team may delete.
send(a, "write news Zu schnell")
assert(one.alert.detail == "Bitte kurz warten" and #one.boards.news.list == 1)
send(b, "delete " .. post.id)
assert(#one.boards.news.list == 1)
c.admin = {}
send(c, "delete " .. post.id)
assert(#one.boards.news.list == 0 and #two.boards.news.list == 0)
send(b, "device 0")
send(a, "write news Noch jemand wach?", later)
assert(#one.boards.news.list == 1 and #two.boards.news.list == 0 and two.boards.news.fresh)

-- Ads show the number of the author, five per figure, and end after two weeks.
send(b, "board ads")
for i = 1, 6 do send(b, "write ads Boot " .. i, later) end
assert(#two.boards.ads.list == 5 and two.alert.detail == "Du hast schon fünf Anzeigen")
assert(two.boards.ads.list[1].text == "Boot 5" and two.boards.ads.list[1].number == b.number)
local unix = clock.unix
clock.unix = function() return unix() + 15 * 24 * 3600 end
send(c, "board ads")
assert(three.boards.ads.ready and #three.boards.ads.list == 0 and #two.boards.ads.list == 0)
clock.unix = unix

-- A full board loses its oldest posts and still arrives complete.
for i = 1, 205 do send(a, "write news Meldung " .. i, later) end
send(c, "board news")
assert(#three.boards.news.list == 200 and three.boards.news.list[1].text == "Meldung 205")
assert(#one.boards.news.list == 200 and one.boards.news.list[200].text == "Meldung 6")

-- An emergency call reaches the crew on duty, and the caller learns who is coming.
send(a, "cases")
assert(one.crew[1] == 0 and one.crew[2] == 0 and #one.cases == 0)
send(a, "alarm 1 Einbruch am Kai", later)
assert(one.alert.title == "Polizei" and one.alert.detail == "Gerade ist niemand im Dienst.")
for duty, player in pairs({[1] = b, [6] = c}) do player.state.duty = duty end
local Ranks = require("games.linden.duty.ranks")
assert(Ranks.department(b.state.duty) == 1 and Ranks.department(c.state.duty) == 2)
send(b, "cases")
assert(two.crew[1] == 1 and two.crew[2] == 1 and #two.cases == 1 and two.cases[1].text == "Einbruch am Kai")
a.x, a.z = 12.4, -30.6
send(a, "alarm 1 Er ist noch da", later)
assert(#two.cases == 2 and two.cases[1].x == 12 and two.cases[1].z == -31 and two.cases[1].number == a.number)
assert(two.alert.title == "Notruf · Jo" and #three.cases == 0 and one.alert.detail == "Dein Notruf ist angekommen.")
send(a, "alarm 2 Verletzter", 0)
assert(#three.cases == 0 and one.alert.detail == "Bitte kurz warten")
send(c, "take " .. two.cases[1].id)
assert(not two.cases[1].helper)
send(b, "take " .. two.cases[1].id)
assert(two.cases[1].helper == "Bo" and one.alert.detail == "Bo ist unterwegs")
send(a, "solve " .. two.cases[1].id)
assert(#two.cases == 2)
send(b, "solve " .. two.cases[1].id)
assert(#two.cases == 1)
print("Posts, likes, limits, team, ads, emergency calls and crews passed")
