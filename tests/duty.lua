local Holdings = require("tests.holdings")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Rooms = require("games.linden.duty.rooms")
local Roster = require("games.linden.jobs.roster")
local Save = require("games.linden.character.save")
local Protocol = require("engine.protocol")
local sim = Simulation.new(Game)
local world = sim.world
local actor = sim:join(1, "Nora")
actor.created, actor.characterName, actor.characterAge = true, "Nora West", 35
Game.characters.join(actor)
local path = os.tmpname()
local function roster(text)
    local file = assert(io.open(path, "wb"))
    assert(file:write("# Local test roster\n", text) and file:close())
    world.roster = Roster.new(world.jobs, path)
    world.roster:check(actor)
end

local function enter(player, n)
    local spot = Rooms.center(n)
    player.x, player.z, player.yaw, player.state.floor = spot.x, spot.z, spot.yaw, spot.floor
end
local function toggle(player)
    return Game.action(world, player, sim.players, "duty")
end

local outfit, ownership = actor.state.look, actor.closet
assert(not toggle(actor))
for id = 1, 10 do
    local site = id <= 5 and 1 or 2
    roster("Nora:0 " .. (site == 1 and "polizei " or "klinik ") .. (id-(site-1)*5))
    enter(actor, 3-site)
    assert(not toggle(actor) and not actor.state.duty)
    enter(actor, site)
    assert(toggle(actor) and actor.state.duty == id)
    local packed = Game.state.encode(actor.state)
    assert(#packed <= Protocol.stateLimit and Game.state.decode(packed).duty == id)
    assert(not Game.characters.equip(actor, outfit) and not Game.action(world, actor, sim.players, "ch:" .. outfit))
    actor.x, actor.z, actor.state.floor = -1, 5, 0
    assert(not toggle(actor) and actor.state.duty == id)
    local data = assert(Save.encode(actor))
    local returned = Game.spawn(2, "Nora")
    assert(Save.restore(world, returned, {}, data, Game.radius))
    assert(returned.state.duty == id and returned.state.look == outfit and Holdings.same(returned.closet, ownership))
    enter(actor, site)
    assert(toggle(actor) and not actor.state.duty and actor.state.look == outfit)
end
assert(toggle(actor))
roster("Nora:0 klinik 3")
assert(actor.state.duty == 8)
roster("Nora:0 polizei 5")
assert(not actor.state.duty and not toggle(actor))
require("tests.kcpd_duty")(sim, actor, roster)
actor.resetUsed = true
enter(actor, 1)
assert(not toggle(actor))
roster("Ida:12 klinik 1\nNora:1 polizei 2")
assert(toggle(actor) and actor.state.duty == 2)
local record = assert(Save.encode(actor))
os.remove(path)
world.roster = Roster.new(world.jobs, path)
world.roster:check(actor)
assert(not actor.state.duty and not toggle(actor))
local fresh = Game.spawn(1, "Nora")
assert(Save.restore(world, fresh, {}, record, Game.radius))
assert(not fresh.state.duty and fresh.state.look == outfit)
