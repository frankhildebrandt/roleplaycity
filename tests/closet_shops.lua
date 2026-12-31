local Basics = require("games.linden.closet.basics")
local Catalog = require("games.linden.closet.catalog")
local Characters = require("games.linden.character.service")
local Closet = require("games.linden.closet")
local Commission = require("games.linden.closet.commission")
local Finish = require("games.linden.closet.finish")
local Game = require("games.linden")
local Houses = require("games.linden.closet.catalog.houses")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Makers = require("games.linden.closet.makers")
local Money = require("games.linden.economy.money")
local Motifs = require("games.linden.closet.motifs")
local Piece = require("games.linden.closet.piece")
local Prices = require("games.linden.closet.catalog.prices")
local Season = require("games.linden.closet.catalog.season")
local Service = require("games.linden.economy.service")
local Sets = require("games.linden.closet.sets")
local venue = require("games.linden.character.venues")

local day = 86400
local function date(year, month, number)
    return os.time({year = year, month = month, day = number, hour = 12})
end

-- Every shop has a real address, a style of its own and enough to look through.
local count = 0
for _, house in ipairs(Houses) do
    local stock = #Catalog.shops[house.site]
    assert(Makers[house.maker], house.site)
    if house.site == "thornbuckle" then assert(stock == 30, house.site)
    else assert(stock >= 40, house.site) end
end
for id, article in pairs(Catalog.articles) do
    local kind = assert(Piece.decode(article.content))
    assert(kind == article.kind and Makers[article.maker] and Money.valid(article.price) and article.price > 0, id)
    assert(id:match("^[%w%-]+$") and #id <= 40, id)
    assert(article.price < Prices.tailor(kind, article.cut, 0), id)
    count = count + 1
end

-- The tailor uses triple the price on each Corvane label, including the most expensive cuts.
for slot, cuts in pairs(require("games.linden.character.corvane").cuts) do
    for cut, item in pairs(cuts) do
        local id = "corvane-" .. slot .. cut
        local article = assert(Catalog.sold("corvane", id, date(2026, 12, 30)), id)
        assert(article.price == item.price and Commission.price(article.content) == 3 * item.price, id)
        local kind, fields = Piece.decode(article.content)
        fields[Finish.field[slot]] = Finish.encode({main = {cloth = 15}})
        assert(Commission.price(Piece.encode(kind, fields)) == 3 * item.price + 1500, id)
    end
end
local sold = {}
for _, article in pairs(Catalog.articles) do sold[article.kind.key .. article.cut] = true end
for _, kind in ipairs(Kinds) do
    for cut = 1, Look.limits[kind.key] do
        if not Kinds.free(kind, cut) then assert(Prices.base(kind, cut) > 0, kind.key) end
        -- Whatever the tailor cannot make has to be on sale all year round.
        if not Commission.sews(kind) and not Kinds.free(kind, cut) then assert(sold[kind.key .. cut], kind.key .. cut) end
    end
end

-- Some old cuts split into layers when worn. Those must never lie in a shop as a single piece.
local separates = require("games.linden.character.separates")
for id, article in pairs(Catalog.articles) do
    local look = Look.neutral()
    Piece.wear(look, article.content)
    assert(Piece.worn(separates.view(look), article.kind, article.kind.key) == article.content, id .. " " .. article.name)
end

-- Yearly seasons cross New Year. A dated one never returns.
local winter, once = {from = "11-15", to = "02-28"}, {from = "2027-06-01", to = "2027-06-30"}
assert(Season.open(winter, date(2026, 12, 31)) and Season.open(winter, date(2027, 2, 28)))
assert(not Season.open(winter, date(2027, 3, 2)) and not Season.open(winter, date(2026, 11, 13)))
assert(Season.open(once, date(2027, 6, 30)) and not Season.open(once, date(2028, 6, 10)))
assert(not Season.valid({from = "11-15", to = "2027-01-01"}) and Season.valid(nil))

-- New characters are fully dressed on both bodies and own just what they chose.
for body = 1, 2 do
    for seed = 1, 30 do
        local look = Look.neutral()
        look.body = body
        Basics.dress(look, function(n) return seed % n + 1 end)
        local closet = assert(Basics.closet(Look.encode(look)))
        local worn = {}
        Piece.each(look, function(kind, _, content) if content then worn[kind.key] = true end end)
        assert((worn.outfit or worn.top) and worn.bottom and worn.briefs and worn.socks and (worn.shoes or worn.shoeCut))
        assert(body == 1 or worn.bra)
        assert(#closet >= 5 and Closet.accepts(closet, look, look))
    end
end
assert(not Basics.closet(Look.encode(Look.neutral())))

-- Stand on the floor of a shop and trade through the real economy service.
local sites = {}
for _, site in ipairs(require("games.linden.island.venues")) do sites[site.id] = site end
local klint = {}
for _, site in ipairs(require("games.linden.klint.stores")) do klint[site.id] = site end
for _, site in ipairs(require("games.linden.klint.community.stores")) do klint[site.id] = site end
local function place(player, site, x, z)
    local a = math.rad(site.origin.yaw)
    player.x = site.origin.x + math.cos(a) * x + math.sin(a) * z
    player.z = site.origin.z - math.sin(a) * x + math.cos(a) * z
end

local saved, sent, broken = 0, {}, false
local world = Game.world and Game.world() or {}
local player = Game.spawn(1, "Kundin")
player.created, player.managed, player.id = true, true, 1
Characters.join(player)
local sim = {players = {player}, tick = 0, world = world, game = Game,
    profiles = {save = function() saved = saved + 1 return not broken end}}
local exchange = {sim = sim, send = function(_, message) sent[#sent + 1] = message end}
local real = clock.unix
local today = date(2026, 12, 30)
clock.unix = function() return today end

local function ask(action, revision)
    sim.tick = sim.tick + 60
    Service.receive(exchange, player, (revision or player.economy.revision) .. " " .. action)
    return sent[#sent]:match("^econ state (%a+)")
end

local article = Catalog.shops.zweitfaden[1]
local buy = ("buy bank %d %s"):format(article.price, article.id)
local start, owned = player.economy.bank, #player.closet
player.x, player.z = 0, 0
assert(ask(buy) == "far")
place(player, sites.zweitfaden, 0, -5)
local service, site = venue(player)
assert(service == "shop" and site.id == "zweitfaden")
local worn = Look.decode(player.state.look)
Piece.wear(worn, article.content)
assert(not Characters.equip(player, Look.encode(worn)))
for _, bad in ipairs({"buy bank 0 " .. article.id, "buy bank 1 " .. article.id}) do assert(ask(bad) == "changed") end
for _, bad in ipairs({"buy gold 1 x", "buy bank 1 nothing", "buy bank 5 " .. Catalog.shops.havn[1].id, "buy", "sew bank 1 x y"}) do
    assert(ask(bad) == "invalid", bad)
end
assert(player.economy.bank == start and #player.closet == owned)

-- A failed save leaves money and closet alone. The same packet sent twice buys once.
broken = true
assert(ask(buy) == "error" and player.economy.bank == start and #player.closet == owned)
broken = false
local revision = player.economy.revision
assert(ask(buy, revision) == "dressed" and ask(buy, revision) == "changed")
assert(ask(buy) == "owned")
assert(player.economy.bank == start - article.price and #player.closet == owned + 1)
assert(Characters.equip(player, Look.encode(worn)))
player.economy.cash = 3
assert(ask((buy:gsub("bank", "cash"))) == "owned")
local other = Catalog.shops.zweitfaden[2]
assert(ask(("buy cash %d %s"):format(other.price, other.id)) == "funds")

-- A set is one order at a discount. Owned parts are left out and a repeat costs nothing.
player.x, player.z = 0, 0
local set = Sets.byId["set-closing-bell"]
local missing, full = Sets.quote(set, player.closet)
local single = 0
for _, item in ipairs(set.articles) do single = single + item.price end
assert(#missing == 5 and full == 35090 and single == 38950)
for _, list in pairs(Sets.shops) do
    for _, item in ipairs(list) do
        local shown = Look.neutral()
        for _, part in ipairs(item.articles) do Piece.wear(shown, part.content) end
        local view = separates.view(shown)
        for _, part in ipairs(item.articles) do
            assert(Piece.worn(view, part.kind, part.kind.key) == part.content, item.name .. " " .. part.name)
        end
    end
end
local suit = "buy bank %d " .. set.id
player.economy.bank = 200000
place(player, sites.zweitfaden, 0, -5)
assert(ask(suit:format(full)) == "invalid")
place(player, klint[set.shop], 0, -5)
assert(ask(suit:format(single)) == "changed" and ask(suit:format(0)) == "changed")
broken = true
local before = #player.closet
assert(ask(suit:format(full)) == "error" and #player.closet == before and player.economy.bank == 200000)
broken = false
local first = set.articles[1]
assert(ask(("buy bank %d %s"):format(first.price, first.id)) == "dressed")
local rest, reduced = Sets.quote(set, player.closet)
assert(#rest == 4 and reduced == Prices.set(single - first.price) and ask(suit:format(full)) == "changed")
local orders = Sets.bundle(set.shop, rest, player.closet)
assert(#orders == 1 and orders[1].id == set.id and orders[1].price == reduced)
assert(#Sets.bundle(set.shop, {rest[1]}, player.closet) == 1 and Sets.bundle(set.shop, {rest[1]}, player.closet)[1] == rest[1])
revision = player.economy.revision
assert(ask(suit:format(reduced), revision) == "dressed" and ask(suit:format(reduced), revision) == "changed")
assert(ask(suit:format(reduced)) == "owned" and #player.closet == before + 5)
assert(player.economy.bank == 200000 - first.price - reduced)
place(player, sites.zweitfaden, 0, -5)

-- Seasonal goods leave the shop but stay in the closet.
local tulip
for _, item in ipairs(Catalog.shops.zweitfaden) do if item.season then tulip = item end end
local seasonal = ("buy bank %d %s"):format(tulip.price, tulip.id)
assert(ask(seasonal) == "invalid")
today = date(2027, 4, 10)
assert(#Catalog.offers("zweitfaden", today) == #Catalog.offers("zweitfaden", date(2026, 12, 30)) + 1)
assert(ask(seasonal) == "dressed")
today = today + 90 * day
assert(ask(seasonal) == "invalid")
Piece.wear(worn, tulip.content)
assert(Characters.equip(player, Look.encode(worn)))

-- The tailor works in the sewing room only, checks the name and never repeats a commission.
local design = Piece.encode(Kinds.byField.coat, {coat = 25, coatColor = 30})
local price = Commission.price(design)
assert(price == 3 * Prices.coat)
local sew = ("sew bank %d %s Nachtblauer Kurzblazer"):format(price, design)
assert(ask(sew) == "invalid")
place(player, sites.zweitfaden, 1.2, -13.5)
assert(venue(player) == "tailor" and ask(buy) == "invalid")
assert(ask((sew:gsub("Kurzblazer", "Nazi"))) == "invalid" and ask((sew:gsub(" Nacht.*", " x"))) == "invalid")
assert(ask((sew:gsub(tostring(price), "1", 1))) == "changed")
local balance = player.economy.bank
assert(ask(sew) == "dressed" and ask(sew) == "owned" and player.economy.bank == balance - price)
local piece = player.closet[#player.closet]
assert(piece.maker == "nadeloehr" and piece.name == "Nachtblauer Kurzblazer" and piece.content == design)

-- The second tailor in Klint signs the same cut with an own label.
place(player, klint.thimble, 0, -5)
assert(ask(buy) == "invalid" and ask(sew) == "dressed" and ask(sew) == "owned")
assert(player.closet[#player.closet].maker == "thimble")
place(player, sites.zweitfaden, 1.2, -13.5)

-- A custom Corvane cut has the same base whatever the dye. A material change and an applique cost extra.
local top = Catalog.articles["corvane-top230"]
local custom = Piece.encode(top.kind, {top = top.cut, topColor = 30, topFinish = Finish.encode({
    main = {cloth = 15}, back = {motif = Motifs.index.fox, color = 9, cloth = 18},
})})
local quote = top.price * 3 + 3000
assert(Commission.price(custom) == quote)
local order = "sew bank %d " .. custom .. " Nachtfuchs"
balance = player.economy.bank
assert(ask(order:format(quote - 1500)) == "changed" and player.economy.bank == balance)
assert(ask(order:format(quote)) == "dressed" and ask(order:format(quote)) == "owned")
assert(player.economy.bank == balance - quote)

local store = assert(klint.corvane)
local regular = Catalog.articles["corvane-bra113"]
local sale = ("buy bank %d %s"):format(regular.price, regular.id)
place(player, store, 0, -21)
assert(ask(sale) == "far")
place(player, store, 0, -5)
balance = player.economy.bank
assert(ask(sale) == "dressed" and ask(sale) == "owned")
assert(player.economy.bank == balance - regular.price)

-- The owner's client rebuilds the same closet from the pages it was sent.
local inbox = {}
for _, message in ipairs(sent) do
    if message:sub(1, 7) == "closet " then Closet.receive(inbox, message:sub(8)) end
end
assert(Closet.encode(inbox.closet) == Closet.encode(player.closet))
player.closetSent, sent = nil, {}
for i = 1, 200 do
    player.closet = Closet.with(player.closet, {content = design, maker = "nadeloehr", name = "Serie " .. i})
end
Service.join(exchange, player)
for _, message in ipairs(sent) do
    assert(#message < 16000)
    if message:sub(1, 7) == "closet " then Closet.receive(inbox, message:sub(8)) end
end
assert(Closet.encode(inbox.closet) == Closet.encode(player.closet))
assert(#Closet.encode(player.closet) * 5 < require("engine.profiles").limit)
clock.unix = real
print(count .. " articles in " .. #Houses .. " shops")
