-- Usage: check3d telefonzellen. Public telephones on both islands, the keys, a call from both sides and the log.
local Booths = require("games.linden.payphone.booths")
local Sites = require("games.linden.payphone.sites")
local test = require("tests.device_client")
local client, me, guest, step = test.client, test.me, test.guest, test.step
local hud, inbox, world, service = client.hud, client.session.inbox, test.sim.world, test.sim.world.exchange
local folder = "payphone/"
assert(os.ensureDirectory("build/payphone"))
me.created = true

-- In front of a telephone, with the eyes on it.
local function stand(player, site, ahead, aside)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    player.x, player.z = site.x + ahead*s + (aside or 0)*c, site.z + ahead*c - (aside or 0)*s
    player.yaw, player.state.floor = site.yaw, 0
    test.sim.interest:update(player)
    world.occupants:update(player)
end

-- The camera turns behind a figure that has just moved far. Only then can it look past the shoulder, "aside" in radians.
local function look(aside, capture)
    step(nil, folder .. capture)
    client.camera.yaw = aside - me.yaw
    step(nil, folder .. capture)
end

-- The light of the sky follows only a changing hour. Draw the night before every picture of the day.
local preview, render = require("games.linden").environment.preview, client.render
local hour = 14.5
function client:render(time, capture)
    if capture then
        self.world.environment = preview(hour == 23 and 14.5 or 23)
        render(self, time)
    end
    self.world.environment = preview(hour)
    render(self, time, capture)
end

for i, booth in ipairs(Booths) do
    stand(me, booth, 1.1)
    stand(guest, booth, 6, 3)
    look(0.45, "ort-" .. i)
    stand(me, booth, 7)
    look(0.1, "ort-" .. i .. "-weit")
end
if arg[3] == "orte" then return end
for i, site in ipairs({Sites.walls[1], Sites.walls[2], Sites.walls[5]}) do
    stand(me, site, 1.1)
    look(0.6, "wand-" .. i)
end
local klint
for _, item in ipairs(world.grid:at(-240, 11712).furniture) do if item.kind == "phone" then klint = item end end
stand(me, klint, 1.1)
look(0.5, "klint")
hour = 23
look(0.5, "klint-nacht")
hour = 14.5

-- The keys, a wrong number and a call.
step({key = string.byte("E")})
step(nil, folder .. "tasten")
step({chars = {49, 48, 48, 48, 48, 48}})
step({key = key.enter})
step(nil, folder .. "niemand")
window.resize(560, 420)
step(nil, folder .. "klein")
window.resize(1280, 800)
step({key = key.escape})
assert(not hud.counter)
-- The server of this test knows no money.
require("games.linden.payphone.terms").price = 0
service:receive(me, "booth dial " .. guest.number)
step(nil, folder .. "klingelt")
test.remote("pick " .. test.peer.call.key)
look(2.2, "gespraech")
window.resize(560, 420)
step(nil, folder .. "gespraech-klein")
window.resize(1280, 800)
step({key = string.byte("E")})
step(nil, folder .. "aufgelegt")
assert(not me.call)

-- The other side, with the own phone: a call from a booth, the list, and the same at a hotline.
test.shift(me, 1)
service:receive(me, "desk 1")
stand(guest, klint, 1.1)
stand(me, Booths[1], 9)
test.remote("booth dial " .. me.number)
step()
step(nil, folder .. "angerufen")
step({key = string.byte("I")}, folder .. "angerufen-telefon")
service:receive(me, "hang " .. inbox.call.key)
hud:show("calls", client.style.view(client))
step(nil, folder .. "liste")
test.button("@booths")
step(nil, folder .. "liste-aus")
assert(inbox.boothless)
test.remote("booth dial 1")
service:receive(me, "pick " .. inbox.call.key)
hud:show("call", client.style.view(client))
step(nil, folder .. "hotline")
test.button("spot")
step(nil, folder .. "hotline-karte")
assert(hud.app == "map")
