local Game = require("games.linden")
local Alleys = require("games.linden.island.alleys")
local site = assert(require("games.linden.island.atlas").targets.zweitfaden)
local venue = require("games.linden.character.venues")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local sim = require("engine.simulation").new(Game)
local world, origin = sim.world, site.origin
local player = assert(sim:join(1, "Mira"))
local start = "start 28 " .. Look.encode(Look.neutral()) .. " Mira West"
assert(Holdings.start(sim, player, start) == "saved")
player = sim.players[1]
require("tests.zweitfaden_plan")(world, origin)

-- Walk the whole route through the actual colliders. Positive depth points into the shop.
local function walk(x, depth, paved)
    local tx, tz = origin.x+x, origin.z-depth
    local dx, dz = tx-player.x, tz-player.z
    if paved then
        local n = math.ceil(math.sqrt(dx*dx+dz*dz)*5)
        for i = 0, n do
            assert(Alleys.near(player.x+dx*i/n, player.z+dz*i/n), "Gap in the pavement")
        end
    end
    world:move(player, dx, dz, Game.radius)
    assert(math.abs(player.x-tx)+math.abs(player.z-tz) < .001,
        ("Blocked en route to %.2f / %.2f at %.2f / %.2f"):format(x, depth, player.x-origin.x, origin.z-player.z))
end

local function use(action)
    local kind, object = Game.interaction(world, player, sim.players)
    assert(kind == action, ("Expected %s, got %s"):format(action, tostring(kind)))
    assert(Game.action(world, player, sim.players, "use"))
    Game.updateDoors(world, sim.players, .8, Game.radius)
    return object
end

local function sit()
    use("sit")
    assert(player.state.sitting)
    use("stand")
    assert(not player.state.sitting and not world:blocked(player.x, player.z, Game.radius))
end

local function cross(x, side)
    walk(x, 10.65-side*.75)
    use("open")
    walk(x, 10.65+side*.75)
    use("close")
end

-- Take a piece from the rail, buy it and wear it.
local function fit(index)
    local editor = Editor.new({name = "Mira", hidden = true}, {})
    editor:sync({managed = true, id = 1, players = sim.players, inbox = {closet = player.closet},
                 profile = assert(Game.characters.parse(Game.characters.packet(player, "ready")))})
    editor:open(player)
    assert(editor.mode == "shop" and select(2, venue(player)) == site)
    local item = editor.rack.items[index]
    editor.rack:toggle(item)
    assert(#editor:orders() == 1 and editor:orders()[1].id == item.id)
    sim.tick = sim.tick + 9
    local change = "ch:" .. Look.encode(editor.draft)
    assert(Game.characters.request(sim, player, change) == "denied")
    player.closet, sim.tick = Holdings.add(player.closet, editor.draft), sim.tick + 9
    assert(Game.characters.request(sim, player, change) == "saved")
end

-- The shopping route starts on the public side of the airport and takes the ferry.
player.x, player.z = 84, 13053
world.occupants:update(player)
assert(not Game.action(world, player, sim.players, "travel:zweitfaden"))
assert(Game.action(world, player, sim.players, "travel:klint"))
local pier = require("games.linden.klint.ferry")[2]
player.x, player.z = pier.x, pier.z - pier.sea
assert(Game.action(world, player, sim.players, "use"))
assert(Game.action(world, player, sim.players, "travel:zweitfaden"))
assert(player.z > origin.z and not venue(player))
player.x, player.z = -69.6, 24.2
walk(-15.6, 20.5, true)
walk(-12.5, 20.5, true)
walk(-12.5, -1.85, true)
walk(0, -1.85, true)
walk(0, -.45, true)
player.move = {x = 0, z = -1}
Game.updateDoors(world, sim.players, .4, Game.radius)
walk(0, 2.2)
player.move = nil
Game.updateDoors(world, sim.players, 3, Game.radius)
assert(world:blocked(origin.x, origin.z-.51, Game.radius))
walk(0, 6.17)
walk(4.81, 6.17)
fit(2)
walk(1.62, 6.17)
walk(1.62, 9.31)
walk(4.81, 9.31)
walk(-7.1, 9.31)
cross(-7.1, 1)
assert(not venue(player))
walk(-6.48, 13.12)
walk(-8.1, 13.12)
walk(-8.1, 15.07)
sit()
walk(-7.1, 12.02)
cross(-7.1, -1)
walk(-3.1, 9.9)
cross(-3.1, 1)
walk(-3.1, 14.27)
fit(3)
walk(-3.97, 14.97)
sit()
walk(-3.1, 12.13)
cross(-3.1, -1)
walk(1.07, 9.9)
cross(1.07, 1)
walk(1.285, 13.51)
sit()
walk(4.04, 13.45)
assert(venue(player) == "tailor")
local look = Look.decode(player.state.look)
look.hat = 4
assert(not Game.characters.equip(player, Look.encode(look)))

-- The closed cabinet covers the whole opening. In motion its solid follows the stock.
local function sight(depth)
    local y = world:height(origin.x, origin.z)+1.61
    return world:trace({x = origin.x+4, y = y, z = origin.z-depth},
                       {x = origin.x+5.73, y = y, z = origin.z-depth})
end
for d = 12.75, 14.18, .1 do assert(sight(d) < 1) end
local passer = Game.spawn(2, "Lea")
passer.x, passer.z = origin.x+4.41, origin.z-15.23
assert(not world:blocked(passer.x, passer.z, Game.radius))
assert(not Game.action(world, player, {player, passer}, "use"))
local shelf = use("open")
assert(shelf.object.shape.id == "zweitfaden_sortierregal" and sight(13.45) == 1)
assert(world:blocked(passer.x, passer.z, Game.radius))
walk(4.8, 13.45)
assert(not Game.action(world, player, sim.players, "use"))
walk(5.58, 13.45)
use("close")
assert(sight(13.45) < 1 and not world:blocked(passer.x, passer.z, Game.radius))
walk(7.13, 13.45)
assert(not venue(player))
walk(7.13, 14.93)
walk(7.13, 12.02)
walk(5.58, 13.45)
use("open")
walk(4.04, 13.45)
use("close")
walk(1.07, 12.17)
cross(1.07, -1)
walk(0, 6.13)
walk(0, 1.41)
use("open")
walk(0, -site.distance)
assert(not venue(player))
