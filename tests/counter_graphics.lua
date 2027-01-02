-- check3d counter. A customer looks at a shop that a business runs: nobody on duty, goods in the store, few pieces left
-- and one offer sold out, in the usual and in the smallest window.
local Holdings = require("games.linden.accounts.holdings")
local Inventory = require("games.linden.economy.ui")
local Rights = require("games.linden.jobs.rights")
local Shop = require("games.linden.economy.ui.shop")
local Fixture = require("tests.economy.fixture")

return function(client, Game)
    local f = Fixture.new()
    local world, service = f.sim.world, f.sim.service
    local customer, inbox = f:join(1, "Nora")
    local seller = f:join(2, "Emil")
    local by = {name = "Ada", account = "Ada"}
    local firm = world.jobs:create("Café am Kai", 0, by)
    local rank = world.jobs:saveRank(firm, nil, {title = "Bedienung", pay = 0, grade = 1, rights = Rights.read("duty", 0)}, by)
    service.jobs:assign(seller.name .. ":0", rank, "Emil West", by)
    assert(not service.companies:book(firm, function(account)
        account.company, account.shops = true, {cafe = true}
        return Holdings.move(account, "coffee", 9) or Holdings.move(account, "water", 2)
    end))
    assert(service.companies:at("cafe") == firm)

    local session = {game = Game, managed = true, id = 1, count = 1, players = {customer}, inbox = inbox, world = world}
    session.profile = Game.characters.parse(Game.characters.packet(customer, "ready"))
    function session:action(action) f:send(customer, action:sub(5)) end
    client.session = session
    client.editor:sync(session)
    window.limit(0)

    -- Open the counter as the customer sees it right now.
    local function look(name, cart)
        client.editor:finish()
        client:action("sheet")
        local ui = Inventory.new(client.editor)
        client.editor.inventory, ui.request = ui, "view"
        client.editor:sync(session)
        ui:select(4)
        for id, count in pairs(cart or {}) do for _ = 1, count do Shop.add(ui, id) end end
        client.actors:update(session.players, 1)
        client:render(1, "build/" .. name .. ".png")
        assert(not window.visible())
        return ui
    end

    f:visit(customer, "cafe")
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        service.jobs:assign(seller.name .. ":0", rank, "Emil West", by)
        seller.state.duty = nil
        local ui = look("theke-zu-" .. size[1], {coffee = 1})
        assert(next(ui.cart) == nil and ui.note == "Hier bedient gerade niemand.")
        seller.state.duty = seller.rank:dress()
        ui = look("theke-offen-" .. size[1], {coffee = 1, water = 3, pastry = 1})
        assert(ui.cart.coffee == 1 and ui.cart.water == 2 and not ui.cart.pastry)
    end
    print("PASS counter | closed, open, few pieces and sold out")
end
