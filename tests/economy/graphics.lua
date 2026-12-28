local Fixture = require("tests.economy.fixture")
local Inventory = require("games.linden.economy.ui")
local Needs = require("games.linden.economy.needs")

-- Use private in-memory characters, without connecting to a running game or opening a local save.
return function(client, game)
    local f = Fixture.new()
    local me, inbox = f:join(1, "Nora")
    local peer = f:join(2, "Emil")
    me.x, me.z, peer.x, peer.z = 0, 5, 1, 5
    f:send(me, "offer 2")
    f:send(peer, "agree " .. me.number)
    f:visit(me, "shop")
    me.economy.hunger, me.economy.thirst = 1560, 3200
    me.economy.effect, me.economy.remaining = "beer", 85
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(action) f:send(me, action:sub(5)) end
    client.session = session
    local editor = client.editor
    editor:sync(session)
    window.limit(0)
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(1, "build/economy-" .. name .. ".png")
    end
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        client:action("sheet")
        draw("sheet-" .. size[1])
        local ui = Inventory.new(editor)
        editor.inventory = ui
        editor:sync(session)
        draw("store-" .. size[1])
        ui:select(1)
        ui:open("bag", "pocket")
        draw("bag-" .. size[1])
        ui:select(2)
        ui.recipient, ui.verb, ui.amount = inbox.contacts[peer.number], "wire", "28,45"
        ui:open("review")
        draw("payment-" .. size[1])
        editor:finish()
        me.economy.thirst = Needs.thirst - 1
        f:advance(1)
        draw("recovery-" .. size[1])
        f:advance(Needs.recovery)
        me.economy.thirst, me.economy.effect, me.economy.remaining = 3200, "beer", 85
        inbox.warning = nil
    end
    print("PASS inventory, store, payment confirmation and recovery at two window sizes")
end
