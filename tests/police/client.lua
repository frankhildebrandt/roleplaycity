-- The client of an officer: the menu, the keys, what the inbox keeps and what the map shows.
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local Barriers = require("games.linden.police.barriers")
local Chart = require("games.linden.police.chart")
local Hud = require("games.linden.hud")
local Inbox = require("games.linden.social.inbox")
local Surroundings = require("games.linden.police.surroundings")
local s = Scene.new()
local sim, f, officer, chief, ben = s.sim, s.f, s.officer, s.chief, s.ben
-- The client has its own barriers in an otherwise equal world.
local world = setmetatable({}, {__index = sim.world})
world.barriers = Barriers.new(world)
local inboxes = {}
for _, player in ipairs({officer, chief, ben}) do inboxes[player.id] = Inbox.new() end
inboxes[officer.id]:enter(world)

local function pump()
    for _, entry in ipairs(f.sent) do
        if inboxes[entry[1]] then inboxes[entry[1]]:receive(entry[2]) end
    end
    f.sent = {}
end

local function look(player)
    local inbox = inboxes[player.id]
    inbox.job = player.rank and {base = player.rank.job.base, rights = player.rank.rights, doors = {}}
    return {me = player, players = sim.players, world = world, inbox = inbox}
end

local hud = setmetatable({dispatch = function(action) f:send(officer, action:gsub("^app ", "", 1)) pump() end, map = {cancel = function() end}}, Hud)
local pressed
local original, focused = input, window.focused
window.focused = function() return true end
input = setmetatable({pressed = function(code) return code == pressed end, wheel = function() return 0 end,
                      clicked = function() return false end}, {__index = original})

local function press(code)
    pressed = code
    sim.tick = sim.tick + 30
    hud:control(look(officer), 1 / 60)
    pressed = nil
    if hud.counter then hud.counter:look(look(officer)) end
end

-- Walk to the row with this text and confirm it.
local function choose(text)
    for _ = 1, 30 do
        local menu = hud.counter
        if menu.list[menu.at].text == text then return press(key.enter) end
        press(key.down)
    end
    error("No row " .. text)
end

local function offers(text)
    for _, row in ipairs(hud.counter.rows) do if row.text == text then return true end end
    return false
end

-- Nobody but the police gets a menu, and an officer of the lowest rank neither tows nor closes roads.
assert(not Surroundings.ready(look(ben)))
local away = {x = ben.x, z = ben.z}
s:put(ben, away.x, away.z + 200)
hud:launch("police", look(officer))
assert(not hud.counter and inboxes[officer.id].police:current())
s:put(ben, away.x, away.z)
s:face(officer, ben)
hud:launch("police", look(officer))
assert(hud.counter and hud.counter.person == ben and not offers("Absperrung") and not offers("Durchsuchen"))

-- Whoever was tied by civilians is a victim. The police may only open the tie or put cuffs in its place.
ben.state.cuffs, ben.state.tie = 2, 1
hud.counter:look(look(officer))
assert(offers("Fesseln durchtrennen") and offers("Handschellen, Hände vorne"))
assert(not offers("Handschellen abnehmen") and not offers("Durchsuchen") and not offers("Ins Auto setzen"))
ben.state.cuffs, ben.state.tie = nil, nil
hud.counter:look(look(officer))

-- Cuffs, papers and bags, all without leaving the menu.
s:pocket(ben, {pistol = 1, water = 2})
ben.economy.cash = 4500
choose("Handschellen, Hände auf dem Rücken")
assert(ben.state.cuffs == 2 and inboxes[ben.id].alert.detail:find("Rücken"))
assert(offers("Handschellen abnehmen") and offers("Durchsuchen") and offers("Ins Auto setzen"))
choose("Ausweis prüfen")
local card = inboxes[officer.id].police.card
assert(card.id == ben.id and card.drive and not card.arms and offers("Ben West") and offers("Akte öffnen"))
assert(not offers("Bescheid ausstellen"))
choose("Durchsuchen")
assert(hud.counter.page == "bags" and offers("Bargeld") and offers("2 × Mineralwasser") and offers("Pistole"))
choose("Pistole")
assert(Kit.count(ben.economy.pocket, "pistol") == 0 and not offers("Pistole") and #s.police.exhibits.list == 1)
choose("Zurück")
assert(hud.counter.page == "main")

-- The monitor asks for a radius, sounds on the tablet when somebody leaves the area and shows on the map.
choose("Elektronische Fußfessel")
assert(hud.counter.page == "tag" and not offers("Fußfessel abnehmen"))
choose("25 m")
assert(ben.state.monitor == 1 and hud.counter.page == "main" and inboxes[ben.id].alert.detail:find("25 m"))
s:run(1)
pump()
local entry = inboxes[officer.id].police:monitors()[1]
assert(entry.id == ben.id and not entry.out and entry.zone.radius == 25)
s:put(ben, ben.x + 30, ben.z)
inboxes[officer.id].alert = nil
s:run(1)
pump()
assert(ben.state.monitor == 2 and inboxes[officer.id].alert.alarm and inboxes[officer.id].alert.detail:find("verlassen"))
assert(inboxes[ben.id].alert.alarm and inboxes[chief.id].alert ~= nil)
inboxes[officer.id].alert = nil
s:run(1)
pump()
assert(not inboxes[officer.id].alert, "One alarm is enough")
s:put(ben, ben.x - 30, ben.z)
s:run(1)
pump()
assert(ben.state.monitor == 1 and inboxes[officer.id].alert.detail:find("wieder im Bereich"))
press()
choose("Fußfessel einstellen")
choose("Fußfessel abnehmen")
assert(not ben.state.monitor and hud.counter.page == "main")
s:run(1)
pump()
assert(#inboxes[officer.id].police:monitors() == 0)

-- A cuffed person cannot open a phone. An open menu ends as soon as the officer is in cuffs themselves.
local other = setmetatable({dispatch = function() end, map = hud.map}, Hud)
other:launch("phone", look(ben))
assert(not other.device and inboxes[ben.id].police:current():find("Handschellen"))
officer.state.cuffs = 1
press()
assert(not hud.counter)
officer.state.cuffs = nil
hud:launch("police", look(officer))
press(string.byte("Y"))
assert(not hud.counter and not hud.device)

-- A notice without an app of its own leads to the home screen of the phone.
local reader = setmetatable({dispatch = function() end, map = hud.map, notifications = true, sheets = {}}, Hud)
reader.alert = {title = "Werkstatt", body = "Halte zuerst an.", at = clock.now()}
reader:launch("phone", look(officer))
assert(reader.device == "phone" and reader.app == "home")

-- The tab key has nowhere to go while somebody writes a message.
local pen = look(officer)
pen.inbox.contacts["100001"] = {number = "100001", name = "Ben West", history = {}, unread = 0}
reader:show("thread", pen, "100001")
pressed = key.tab
reader:control(pen, 1 / 60)
pressed = nil
assert(reader.app == "thread" and reader.number == "100001")
reader:dismiss(true)

-- Every sentence of the server has an answer on the screen.
local Police = require("games.linden.police.inbox")
for _, reason in ipairs({"far", "person", "running", "armed", "invalid", "rights", "cuffs", "gone", "room", "error", "car", "moving",
    "medic", "awake", "busy", "left", "stopped", "ground", "barriers", "nothing", "impounded", "free", "occupied", "yard",
    "doorway", "watched"}) do
    assert(Police.reasons[reason], reason)
end

-- Traces, barriers and colleagues. The chief may place barriers, the officer sees them.
s.police.traces:blood(ben)
s:run(0.6)
pump()
assert(#inboxes[officer.id].police.traces == 1 and Surroundings.found(look(officer)))
s:put(chief, Scene.field.x + 6, Scene.field.z + 40)
f:send(chief, "police barrier 2")
pump()
local id, item = next(world.barriers.list)
assert(item.kind == 2 and world:blocked(item.x, item.z, 0.3))
f:send(chief, "police barrier 0")
pump()
assert(not next(world.barriers.list) and id)
inboxes[officer.id]:receive("police barriers\n1 1 5.00 5.00 0.00\n2 3 9.00 5.00 0.00")
assert(world.barriers.list[2].kind == 3)
inboxes[officer.id]:enter(world)
assert(not next(world.barriers.list), "A new connection keeps no barrier of the last one")
s:run(2.1)
pump()
local points = Chart.collect(look(officer))
assert(#points == 1 and points[1].name:match("^Linde %d+$") and not Chart.collect(look(ben)))
inboxes[officer.id]:receive("police nonsense 1")
inboxes[officer.id]:receive("police card\nbroken")

-- The keys: Z opens the menu, cuffed hands open nothing.
local actions = {}
local controls, camera = require("games.linden.controls"), require("engine.client.camera").new()
input.down = function() return false end
input.delta = function() return 0, 0 end
input.mouse = input.down
local function keys(code, player)
    pressed, actions = code, {}
    local view = look(player)
    controls(camera, 1 / 60, function(action) actions[#actions + 1] = action end, player, view.inbox, view)
    pressed = nil
    return actions[1]
end
assert(keys(string.byte("Y"), officer) == "police" and keys(key.tab, officer) == "pockets" and not keys(key.tab, ben))
input, window.focused = original, focused
s:close()
