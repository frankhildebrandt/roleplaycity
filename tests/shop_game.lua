-- Run inside the native test root created by examples/shop/render.py --check.
package.path = "../../../?.lua;../../../?/init.lua"
local Game = require("games.shop")
local Benchmark = require("tests.bench_objects")
local Server = require("engine.server")
local Client = require("engine.client")
local Session = require("engine.client.session")

local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local port = server.host:port()
local client = Client.new(Game, {host = host, port = port, name = "Lina", slot = 0, hidden = true})
client:connect()
local cashier, visitor = client.session, nil

local function await(message, condition)
    local deadline = clock.now() + 6
    repeat
        server:poll(2)
        server:update()
        client:poll(1 / 60)
        if visitor then visitor:poll() end
        if condition() then return end
    until clock.now() >= deadline
    error(message)
end

await("First join", function() return cashier.count == 1 end)
visitor = Session.new(Game, {host = host, port = port, name = "Mats"})
await("Second join", function() return cashier.count == 2 and visitor.count == 2 end)
local player = server.sim.players[cashier.id]
local entrance = Game.entrance
assert(not server.sim.world:blocked(player.x, player.z, Game.radius))

local function walk(x, z)
    await("Cannot reach " .. x .. ", " .. z, function()
        local dx, dz = x + entrance.x - player.x, z + entrance.z - player.z
        local distance = math.sqrt(dx * dx + dz * dz)
        if distance < 0.075 then
            cashier:move(0, 0, false)
            return true
        end
        cashier:move(dx / distance, dz / distance, distance > 0.45)
    end)
end

local function use()
    await("Action cooldown", function() return server.sim.tick >= (player.nextAction or 0) end)
    cashier:action("use")
end

local function seated(value)
    use()
    await("Seat state did not replicate", function()
        return cashier.players[cashier.id].state.sitting == value
            and visitor.players[cashier.id].state.sitting == value
    end)
end

local time = 2
local function door(id, open)
    local verb, box = Game.interaction(server.sim.world, player, server.sim.players)
    assert(verb == (open and "open" or "close") and box.object.shape.id == id)
    use()
    await(id .. " state did not replicate", function()
        return (cashier.open[box.id] == true) == open and (visitor.open[box.id] == true) == open
    end)
    time = time + 1
    client.scene:update(player, {}, time)
    local dz = box.object.z - box.z
    assert(math.abs(dz + (open and 1.41 or 0)) < 0.001)
end

local function visit(side, leaf, seatX, seatZ)
    walk(side * 0.67, -11.96)
    door(leaf, true)
    walk(side * 2.11, -11.96)
    door(leaf, false)
    walk(seatX, seatZ)
    seated(true)
    seated(false)
    walk(side * 2.11, -11.96)
    door(leaf, true)
    walk(side * 0.67, -11.96)
    door(leaf, false)
end

local finish = Benchmark.measure(client.scene)
client:render(1, "../screens/start.png")
local stats = finish()
assert(stats.instances > 500 and stats.batches < stats.instances / 5)
walk(-0.5, -3.08)
walk(3, -3.08)
seated(true)
client:action("camera")
client:render(2, "../screens/sitzblick.png")
seated(false)
walk(0, -3.08)
walk(0, -11.96)
visit(-1, "shop_buerotuer", -3.55, -11.96)
visit(1, "shop_wctuer", 2.72, -13.26)
walk(0, -11.96)
walk(0, -16.3)
await("Rear exit did not replicate", function()
    return visitor.players[cashier.id].z < entrance.z - 16
end)

-- Force each actual GLB through the native mesh and texture upload path at every detail level.
local scene, loaded = client.scene, 0
window.begin()
scene.renderer:beginShadow(0, 0, -.68, 1, .76, 46, 0)
for _, id in ipairs(storage.folders("assets/objects")) do
    if id:match("^shop_") then
        local shape = assert(Game.layout.objects.library[id], id .. " is absent from the demo")
        local model = assert(scene.objects:asset(shape).model)
        for level = 0, 2 do
            assert(model:prepare(level, false))
            scene.renderer:objects(model, level, {0, 0, 0, 0, 1})
        end
        loaded = loaded + 1
    end
end
scene.renderer:endShadow()
window.finish()
visitor:close("OK")
client:close()
assert(loaded > 0)
print(("PASS shop_game • two sessions, both doors and three seats, %d GLBs × 3 LODs, spawn view %d instances / %d batches / %d triangles")
      :format(loaded, stats.instances, stats.batches, stats.triangles))
