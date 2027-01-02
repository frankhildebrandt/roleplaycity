-- The list on the board of Bulkhead Freight, the signs on the way and the handover at the station. See errands_places.lua for
-- the board itself.
local Board = require("games.linden.errands.board")
local Goals = require("games.linden.errands.goals")
local Gear = require("games.linden.gear")
local test = require("tests.device_client")
local client, me, sim, step = test.client, test.me, test.sim, test.step
local hud, inbox, world = client.hud, client.session.inbox, sim.world
local folder = "errands/"
assert(os.ensureDirectory("build/errands"))
me.created = true

local function stand(player, x, z, yaw)
    player.x, player.z, player.yaw, player.state.floor = x, z, yaw or 0, 0
    sim.interest:update(player)
    world.occupants:update(player)
end

local function press(code, capture)
    step({key = type(code) == "string" and string.byte(code) or code})
    step(nil, capture and folder .. capture)
end

local function look(yaw, capture)
    Gear.update(me)
    client.camera.yaw = yaw
    step(nil, folder .. capture)
end

stand(me, Board.x - 0.2, Board.z + 1.3)
-- The light of the sky follows only a changing hour. Draw the night before every picture of the day.
local preview, render = require("games.linden").environment.preview, client.render
function client:render(time, capture)
    if capture then
        self.world.environment = preview(23)
        render(self, time)
    end
    self.world.environment = preview(14.5)
    render(self, time, capture)
end
press("E", "auswahl")
assert(hud.counter and #inbox.errands.offers == 4)
press(key.enter, "angenommen")
press(key.down)
press(key.enter, "zwei")
window.resize(560, 420)
step(nil, folder .. "klein")
window.resize(1280, 800)
press(key.escape)
assert(not hud.counter and #inbox.errands.goals == 2)
stand(me, 84, 13040, 0)
look(0.5, "unterwegs")
press("M", "karte")
press(key.escape)
press(key.escape)
local goal = inbox.errands.goals[1]
stand(me, goal.x, goal.z + 1.2)
if goal.id == "kcpd" then stand(me, goal.x, goal.z - 1.4, math.pi) end
assert(Goals.at(world, me, {goal}) == goal)
look(math.pi, "empfang")
press("F", "bezahlt")
assert(#inbox.errands.goals == 1)
