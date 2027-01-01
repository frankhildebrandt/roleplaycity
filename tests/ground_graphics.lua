local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Gear = require("games.linden.gear")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Luggage = require("games.linden.economy.luggage")

-- A person with a backpack and something in both hands stands before one bag of each kind. Pictures go to build/ground.
return function(client, game)
    assert(os.ensureDirectory("build/ground"))
    local f = Fixture.new()
    local me, inbox = f:join(1, "Nora")
    me.x, me.z, me.yaw = 0, 5, 0
    Kit.pack(me.economy)
    Kit.wear(me.economy, "hip", Bags.new("holster"))
    Kit.wear(me.economy, "left", Bags.article("coffee"))
    me.dressed = nil
    Gear.update(me)
    for index, bag in ipairs(Luggage) do
        local thing = Bags.new(bag.id)
        local spot = {x = -2.4 + .8*(index-1), z = index == 4 and 3.6 or 2.4, yaw = index*.5, floor = 0}
        assert(not f.sim.service.ground:book(me, me.economy, thing.key, spot, thing))
    end
    f.sim.service:look()
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox, world = f.sim.world}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session, client.world.belongings = session, inbox.ground
    client.editor:sync(session)
    local focused = window.focused
    window.focused = function() return true end
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        for name, yaw in pairs({behind = 0, side = 1.1}) do
            client.camera.yaw, client.camera.pitch = yaw, .3
            client.actors:update(session.players, 1)
            client:render(1, ("build/ground/%s-%d.png"):format(name, size[1]))
        end
    end
    window.focused = focused
    print("PASS " .. #Luggage .. " bags on the ground before " .. Goods.pack.name .. " and hands")
end
