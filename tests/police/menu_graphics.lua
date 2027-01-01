-- check3d polizeimenue. An officer works through the menu on a street. The pictures go to build/polizeiarbeit.
os.ensureDirectory("build/polizeiarbeit")
local Kit = require("tests.luggage")
local Condition = require("games.linden.replication.condition")
local Fleet = require("games.linden.admin.fleet")
local Road = require("games.linden.ownership.road")
local Tuning = require("games.linden.vehicles.tuning")
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local hud, inbox = client.hud, client.session.inbox
local police = client.world.exchange.police
local now, real = clock.now(), clock.now
clock.now = function() return now end

local function step(options, capture)
    now = now + 0.4
    test.step(options, capture and "polizeiarbeit/" .. capture or nil)
end

local function choose(text, capture)
    for _ = 1, 30 do
        local menu = hud.counter
        if menu.list[menu.at].text == text then
            step({key = key.enter})
            return step(nil, capture)
        end
        step({key = key.down})
    end
    error("No row " .. text)
end

-- The rooms behind the windows arrive over the first frames.
for _ = 1, 60 do step() end
test.shift(me, 5)
guest.characterAge, guest.created, me.created = 29, true, true
guest.x, guest.z, guest.yaw = me.x - 1.0 * math.sin(me.yaw), me.z - 1.0 * math.cos(me.yaw), me.yaw + math.pi
guest.x = guest.x + 0.5
guest.economy = require("games.linden.economy.record").new()
guest.economy.pocket, guest.economy.cash = Kit.fill("pocket", {apple = 1, water = 2}), 12550
Kit.wear(guest.economy, "hip", Kit.fill("holster", {pistol = 1}))
Kit.wear(guest.economy, "left", Kit.fill("suitcase", {knife = 1, haze = 6}))
client.camera.yaw = -me.yaw
police.records.units:update()
police.traces:blood(guest)
police.traces:casing(me, "TV-00001")
police.traces:update()
step(nil, "menue-hinweis")
step({key = string.byte("Y")})
assert(hud.counter and hud.counter.person == guest)
step(nil, "menue-person")
choose("Handschellen, Hände auf dem Rücken")
choose("Ausweis prüfen", "menue-ausweis")
choose("Durchsuchen", "menue-taschen")
choose("Koffer samt Inhalt")
assert(#police.exhibits.list == 1 and not Kit.worn(guest.economy, "left"))
choose("Zurück")
choose("Elektronische Fußfessel", "menue-fussfessel")
choose("250 m")
assert(guest.state.monitor == 1)
choose("Akte öffnen")
for _ = 1, 4 do step() end
step(nil, "akte-fussfessel")
inbox.files.pages = {{name = "overview"}, {name = "exhibits"}}
for _ = 1, 4 do step() end
step(nil, "asservate")
inbox.files.pages[3] = {name = "exhibit", id = police.exhibits.list[1].id}
for _ = 1, 4 do step() end
step(nil, "asservat-koffer")
while hud.device do step({key = key.escape}) end
step({key = string.byte("Y")})
choose("Absperrgitter aufstellen", "menue-absperrung")
step({key = key.escape})
assert(not hud.device)
inbox.police.task = {title = "tow", at = now - 2, seconds = 6}
step(nil, "menue-abschleppen")
inbox.police.task = nil

-- A private car asks for the reason, which sets the fee, and whether the police keeps it.
local world = sim.world
local deed = world.deeds:issue(require("games.linden.jobs.roster").figure(guest), 2, Tuning.stock, Condition.new, "osttor")
local id = Fleet.available(world.vehicles, nil, 2)
Road.bring(world, deed, {id = id, pose = {x = me.x + 2.4, y = me.y or 0, z = me.z, yaw = me.yaw}})
guest.x = guest.x - 1
step({key = string.byte("Y")})
choose("Abschleppen lassen", "menue-grund")
choose("Bis zur Freigabe sperren", "menue-grund-gesperrt")
choose("Fluchtfahrzeug", "menue-hookline-unterwegs")
for _ = 1, 70 do police:update() end
step(nil, "menue-hookline")
assert(deed.impound and deed.impound.locked and deed.impound.reason == "flucht" and not deed.car)
step({key = key.escape})

-- The smallest window still reaches every row.
window.resize(560, 420)
step({key = string.byte("Y")})
step(nil, "menue-klein")
step({key = key.escape})
window.resize(1280, 800)

-- Colleagues and an open emergency on the map.
inbox.hotline = true
inbox.cases = {{id = 1, x = me.x + 1700, z = me.z - 700, name = "Nora", text = "Hilfe", at = now}}
inbox:receive(("police crew\n7 2 1 %d %d\n8 3 3 %d %d"):format(me.x - 1500, me.z + 700, me.x + 900, me.z + 1500))
inbox:receive(("police monitors\n9\t2\t%d\t%d\t%d\t%d\t500\tBen West"):format(me.x - 500, me.z - 900, me.x - 300, me.z - 300))
assert(inbox.alert.alarm)
step(nil, "alarm")
step({key = string.byte("M")})
step(nil, "karte")
clock.now = real
print("PASS polizeimenue")
