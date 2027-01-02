-- Pictures of the economy page with a month of invented trade, in a large and a small window.
local Book = require("games.linden.treasury.book")
local Catalog = require("games.linden.admin.catalog")
local Fixture = require("tests.admin.fixture")
local Menu = require("games.linden.admin.menu")
local Protocol = require("engine.protocol")
local City = require("games.linden.treasury.city")

-- A month that ends with the circulation there really is.
local function history(store)
    local book, now = store:books(), clock.unix()
    local days = {}
    for back = 29, 0, -1 do
        local wave = 1 + math.sin(back * 1.3) * 0.4
        for source, cents in pairs({basic = 900000, parcels = 350000, shops = -520000, clothes = -210000, service = -130000,
                                    pawn = 90000, dealer = back % 6 == 0 and -3200000 or 0, welcome = back % 4 == 0 and 1100000 or 0,
                                    minimum = back < 3 and 60000 or 0}) do
            days[#days + 1] = {source, math.floor(cents * wave), now - back * 86400}
        end
    end
    local fresh, sum = Book.new(), store:circulation()
    for _, entry in ipairs(days) do Book.add(fresh, unpack(entry)) end
    Book.add(fresh, "parcels", 2600000, now)
    fresh.all.opening = {0, 0}
    fresh.all.opening[1] = sum.cash + sum.bank + sum.till - Book.net(fresh.all)
    book.all, book.days = fresh.all, fresh.days
end

return function(client, game)
    local f, me, inbox, server = Fixture()
    for id, name in ipairs({"", "Mila", "Cem"}) do if id > 1 then f:join(id, name) end end
    local treasury = f.sim.service.treasury
    for name, worth in pairs({A = 91234500, B = 64000000}) do
        f.sim.profiles.store.worth[name] = {cash = worth / 10, bank = worth, till = 0}
        table.insert(f.sim.profiles.store.names, name)
    end
    history(f.sim.profiles.store)
    f.sim.service.accounts:book(City.key, function(account)
        local Record = require("games.linden.accounts.record")
        for i = 1, 30 do
            Record.post(account, 3500 * i, {figure = "Mila:0", name = "Mila West"}, i % 3 == 0 and "Abschlepphof LI 204" or "Bußgeld " .. i)
        end
        Record.earn(account, "Cem", "Cem West", 30 * 60 * 2400000)
    end)
    history(f.sim.profiles.store)
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(data)
        f.sim.tick = f.sim.tick + 15
        server:receive(me.id, Protocol.events, data)
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(16.5, 7254)
    local hud = client.hud
    window.limit(0)
    local position = input.position
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and "build/wirtschaft/" .. name .. ".png")
    end
    for i, call in ipairs({{"Slate Row", "Mila West", "Mila", "284113", "1", "Emil Brandt", 74},
        {"Westhafen", "Cem West", "Cem", "551902", "284113", "Mila West", -1},
        {"Ironhook Field", "Cem West", "Cem", "551902", "730418", "Nora Falk", 312}}) do
        local entry = {}
        for j, column in ipairs({"place", "name", "account", "number", "dialled", "reached", "seconds"}) do entry[column] = call[j] end
        f.sim.service.payphones.log:add(entry)
    end
    f:admin(me, "money set basic 10000 12000")
    f:admin(me, "money set parcel 3600 5000")
    f:admin(me, "money undo 2")
    for _, size in ipairs({{1280, 800}, {560, 420}, {1920, 1080}}) do
        window.resize(unpack(size))
        draw()
        hud.device, hud.app = "admin", "admin"
        hud.admin = Menu.new(hud, client.style.view(client))
        local function section(number, name, prepare)
            hud.admin.economy = {section = number, scroll = 0, amount = "", asked = {}}
            for _, page in ipairs({"view", "log", "book", "phones"}) do f:admin(me, "money " .. page) end
            if prepare then prepare(hud.admin.economy) end
            draw(name .. "-" .. size[1])
            assert(hud.admin.economy.section == number and inbox.money.pages.view)
        end
        draw()
        for i, title in ipairs(Catalog.tabs) do if title == "Wirtschaft" then hud.admin:select(i) end end
        assert(Catalog.tabs[hud.admin.tab] == "Wirtschaft")
        section(1, "uebersicht")
        input.position = function() return size[1] * 0.6, size[2] * 0.62 end
        section(1, "tag")
        input.position = position
        section(2, "quellen", function(page) page.span = 3 end)
        section(3, "betraege", function(page) page.index, page.amount = 2, "150" end)
        section(4, "stadtkasse", function(page) page.amount = "-250" end)
        section(5, "protokoll", function(page) page.index = 1 end)
        section(6, "telefonzellen")
        local book = f.sim.profiles.store:books()
        book.all.unknown, book.days[#book.days].flows.unknown = {123400, 0}, {123400, 0}
        section(1, "alarm")
        history(f.sim.profiles.store)
        hud:dismiss()
    end
    print("PASS economy page at three sizes")
end
