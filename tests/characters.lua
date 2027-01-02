local Consent = require("games.linden.character.consent")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Characters = Game.characters
local Editor = require("games.linden.editor")
local Basics = require("games.linden.closet.basics")
local Closet = require("games.linden.closet")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Registration = require("games.linden.character.registration")
local Atlas = require("games.linden.island.atlas")
local store = {records = {}}

function store:read(name) return self.records[name] end
function store:write(name, data)
    if self.failed then return false end
    self.records[name] = data
    return true
end

local editor, sim, player
local session = {managed = true, id = 1}
local function sync(status)
    player = sim.players[1]
    session.inbox = {closet = player.closet}
    session.profile = assert(Characters.parse(Characters.packet(player, status)))
    editor:sync(session)
end

local function ask(data)
    sim.tick = sim.tick + 9
    local status = Characters.request(sim, player, data)
    sync(status)
    return status
end

-- Keep real client confirmation separate from the mock server's receipt of the request.
function session:action(data) self.sent = data end
local function apply(expected)
    session.sent = nil
    editor:save()
    editor:sync(session)
    assert(editor.pending and editor.active and session.sent)
    assert(ask(session.sent) == expected)
end

local function login()
    sim = Simulation.new(Game, store)
    sim.service = Game.service.new(sim, function() end)
    session.players = sim.players
    player = assert(sim:join(1, "Test"))
    Characters.join(player)
    sim.service:join(player)
    editor = Editor.new({name = "Test", hidden = true}, {})
    sync("ready")
end

-- On the public server the rules come first, for a new and for an existing figure. The answer survives a new login.
local function consent()
    login()
    Characters.join(player, sim.service)
    sync("ready")
    assert(editor.active and editor.mode == "terms" and not Characters.ready(player))
    editor:agree()
    editor:sync(session)
    assert(session.sent == "agree " .. Consent.version and ask("start 29 " .. player.state.look .. " Mia Albers") == "denied")
    assert(ask("agree 1") == "denied" and editor.error and not editor.pending)
    editor:agree()
    editor:sync(session)
    assert(ask(session.sent) == "agreed" and editor.mode == "start" and not Characters.ready(player))
    assert(Holdings.start(sim, player, "start 29 " .. player.state.look .. " Mia Albers") == "saved")
    Characters.join(player, sim.service)
    sync("ready")
    assert(not player.consentDue and Characters.ready(player) and not editor.active)
    sim.service.consent.accounts = {}
    Characters.join(player, sim.service)
    sync("ready")
    assert(editor.mode == "terms" and not Characters.ready(player))
    assert(ask("agree " .. Consent.version) == "agreed" and not editor.active and Characters.ready(player))
    store.records = {}
end
consent()

local function enter(id)
    local o = Atlas.targets[id].origin
    player.x = o.x - 3.2 * math.sin(math.rad(o.yaw))
    player.z = o.z - 3.2 * math.cos(math.rad(o.yaw))
    assert(not sim.world:blocked(player.x, player.z, Game.radius), id)
end

login()
for _, name in ipairs({"Anne  Müller", "O' Neil", " Anna", "x", "N0ra", "A\nB", "x_11", "a-"}) do
    assert(not Registration.valid(name, 19))
end
assert(Registration.valid("Alva Dünen-Witt", 47) and Registration.valid("María O'Neil", 99))
assert(not Registration.valid("Maja", 17) and not Registration.valid("Maja", 100))
assert(editor.active and editor.form and not player.created)
assert(not Game.action(sim.world, player, sim.players, "wave"))
assert(ask("ch:" .. player.state.look) == "denied")
local form = editor.form
form.name, form.age = "Mia Hafen", "12"
form:next()
assert(form.error and editor.form)
form.age = "28"
form:next()
assert(not editor.form and editor.registration and editor.draft.age == 1)
local first = Look.encode(editor.draft)
apply("saved")
assert(player.created and not editor.active and player.characterName == "Mia Hafen")
assert(ask("start 32 " .. first .. " Test Person") == "denied")
local original = Look.decode(first)
local changed = Look.decode(first)
changed.hat = 3
assert(ask("ch:" .. Look.encode(changed)) == "denied")
assert(not Game.action(sim.world, player, sim.players, "ch:" .. Look.encode(changed)))

local bought
for _, id in ipairs({"fundstueck", "wind", "seide", "havn"}) do
    enter(id)
    editor:open(player)
    assert(editor.mode == "shop" and editor.page == 5)
    editor:select(1)
    assert(editor.page == 5)
    changed.hair = original.hair % Look.limits.hair + 1
    assert(ask("ch:" .. Look.encode(changed)) == "denied")
    local item = editor.rack.items[1]
    editor.rack:toggle(item)
    assert(#editor:orders() == 1 and editor:orders()[1].id == item.id)
    player.closet = Holdings.add(player.closet, editor.draft)
    editor:sync(session)
    session.inbox.closet = player.closet
    editor:sync(session)
    assert(#editor:orders() == 0)
    apply("saved")
    bought = item
end
local trip = Atlas.targets.wind
player.x, player.z = trip.x, trip.z
-- A uniform can be inspected without offering a second way out of duty.
player.state.duty = 2
editor:open(player, true)
assert(editor.preview.player.state.duty == 2 and editor.sheet.duty == 2)
assert(not editor.rack)
editor:save()
assert(not editor.active and not editor.pending)
player.z, player.state.vest = 12008.5, 2
editor:open(player, true)
assert(editor.preview.player.kcpd == 2 and editor.sheet.duty == 2)
editor:save()
player.z, player.state.duty, player.state.vest = trip.z, nil, nil
editor:open(player, true)
assert(not editor.preview.player.kcpd)
local rack = assert(editor.rack)
rack:visit(require("games.linden.editor.slots").of(8))
for _, worn in ipairs({false, true}) do
    for _, item in ipairs(rack.items) do
        if item.content == bought.content then rack:toggle(item) end
    end
    assert(rack:wears(bought) == worn)
end
rack:toggle(bought)
apply("saved")
editor:open(player, true)
assert(not editor.rack:wears(bought))
editor.rack:toggle(bought)
apply("saved")
assert(ask("ch:" .. Look.encode(changed)) == "denied")

enter("friseur")
editor:open(player)
assert(editor.mode == "salon")
editor:select(5)
assert(editor.page == 4)
editor:select(1)
editor:randomize()
for _, field in ipairs(Look.fields) do
    if Kinds.garment(field) then assert(editor.draft[field] == Look.decode(player.state.look)[field]) end
end
editor:set("hair", changed.hair)
local haircut = Look.encode(editor.draft)
apply("saved")
assert(player.state.look == haircut)
local outfit = Look.decode(haircut)
outfit.hat = 4
assert(ask("ch:" .. Look.encode(outfit)) == "denied")
local x, z = player.x, player.z
sim:leave(1)
login()
assert(not editor.active and player.created and player.state.look == haircut)
assert(math.abs(x-player.x) + math.abs(z-player.z) < 0.01 and Closet.owns(player.closet, bought.content))

local reset = "reset 46 " .. first .. " Ida Fischer"
assert(ask(reset) == "denied")
player.resetGranted = true
sync("permission")
editor:open(player, true)
editor:confirmReset()
assert(editor.form.confirm)
editor.form:back()
assert(editor.rack and not editor.form and player.characterName == "Mia Hafen")
editor:confirmReset()
editor.form:next()
editor.form.name, editor.form.age = "Ida Fischer", "46"
editor.form:next()
editor.draft = Look.decode(first)
local before = store.records.Test
store.failed = true
apply("error")
assert(editor.active and editor.error and not player.resetUsed and store.records.Test == before)
store.failed = false
apply("reset")
assert(not editor.active and not session.profile.reset and player.resetUsed)
assert(player.characterName == "Ida Fischer" and player.characterAge == 46)
assert(Holdings.same(player.closet, Basics.closet(first)) and player.x == 79.25 and player.z == 13086)
assert(not Closet.owns(player.closet, bought.content))
sim:leave(1)
login()
player.resetGranted = true
assert(ask(reset) == "denied" and player.resetUsed and not session.profile.reset)
assert(player.characterName == "Ida Fischer" and #store.records.Test < 512)
